"""Build a revocable recommendation index from the current MySQL publication."""

from itertools import groupby

from elasticsearch import ApiError, TransportError
from sqlalchemy import (
    and_,
    case,
    distinct,
    func,
    or_,
    select,
    tuple_,
)

from app.common.constants.talent_constants import RECALL_LABEL_SIGNAL
from app.common.enums.talent_enums import ContactConsent, ProfileState, TalentState
from app.common.facets import FACETS, RECALL
from app.common.util.resume_text_util import resume_lookup_key
from app.core.search.connection import create_elasticsearch
from app.dao.talent.contact_preferences import consent_status
from app.exception.errors import MissingSetting
from app.models.knowledge import CATALOGS
from app.models.talent import (
    talent,
    talent_portrait,
    talent_portrait_evidence,
    talent_portrait_signal,
)
from app.services.knowledge.skill_mappings import skill_mentions
from app.services.recommendation.vector_recall import safe_recall_label
from app.services.resume.dictionary import _catalog_entries
from app.services.talent.profile.facet_projection import FACET_FACT
from app.services.talent.profile.practice_labels import indexed_practice_labels

_KEYWORD = {"type": "keyword"}
_IDENTIFIERS = (
    "talent_id",
    "profile_version",
    "generation",
    "resume_id",
    "resume_revision",
)
_INDEX_MAPPING = {
    "dynamic": "strict",
    "properties": {
        **{name: {"type": "long"} for name in _IDENTIFIERS},
        "facet_version": {"type": "integer"},
        "lexicon_version": {"type": "integer"},
        "active": {"type": "boolean"},
        "signals": {
            "type": "nested",
            "properties": {
                "concept": _KEYWORD,
                "facet_concept": _KEYWORD,
                "scope": _KEYWORD,
                "relation": _KEYWORD,
                "label": {"type": "text", "analyzer": "smartcn"},
            },
        },
    },
}
_CATALOGS = {
    "industry",
    "function",
    "position",
    "skill",
    "experience",
    "language",
    "major",
    "certificate",
}
_LEXICAL_ERRORS = (ApiError, TransportError, MissingSetting, ValueError)


def can_recommend(today):
    t, p = talent.c, talent_portrait.c
    return and_(
        t.state == TalentState.ACTIVE,
        t.is_deleted == 0,
        t.do_not_contact == 0,
        consent_status() != int(ContactConsent.REVOKED),
        t.job_search_status != 3,
        or_(t.retention_until.is_(None), t.retention_until >= today),
        p.is_deleted == 0,
        p.state == ProfileState.AVAILABLE,
        p.profile_version > 0,
        or_(p.next_recheck_on.is_(None), p.next_recheck_on > today),
    )


def candidate_rows(
    connection, today, *, owners=None, after=None, upper=None, limit=None, lock=False
):
    t, p = talent.c, talent_portrait.c
    statement = (
        select(
            t.id,
            t.version,
            t.state,
            t.retention_until,
            t.resume_primary_id.label("primary_resume_id"),
            p.id.label("profile_id"),
            p.state.label("profile_state"),
            p.profile_version,
            p.total_work_months,
            p.next_recheck_on,
        )
        .select_from(talent.join(talent_portrait, p.talent_id == t.id))
        .where(can_recommend(today))
    )
    if owners is not None:
        statement = statement.where(t.id.in_(owners))
    if after is not None:
        statement = statement.where(t.id > after, t.id <= upper)
    if limit is not None:
        statement = statement.limit(limit)
    if lock:
        statement = statement.with_for_update(skip_locked=True)
    return connection.execute(statement.order_by(t.id)).mappings().all()


def approved_skill_refs(connection, references, *, job_id=None, muted=()):
    """Resolve the job's active skill references once per published search edition."""
    observed = set(references)
    if job_id is not None:
        source = skill_mentions.c
        observed.update(
            connection.scalars(
                select(source.concept_code).where(
                    source.subject_type == "job",
                    source.subject_id == job_id,
                    source.status == "mapped",
                )
            )
        )
    if not observed:
        return []
    # A duty mentioned outside a condition helps recall. It must not bring
    # back a skill that a recruiter explicitly disabled in the job portrait.
    muted_codes = {
        term.get("concept_ref") or term.get("concept_code") for term in muted
    }
    muted_labels = {resume_lookup_key(term["label"]) for term in muted}
    approved = []
    for entry in _catalog_entries(connection, CATALOGS["skill"], references=observed):
        code = entry["concept_code"]
        spellings = (entry["concept_name"], *(entry["aliases"] or ()))
        if code in references or (
            code not in muted_codes
            and not any(resume_lookup_key(name) in muted_labels for name in spellings)
        ):
            approved.append(code)
    return approved


def skill_candidates(connection, today, references, limit=60, *, job_id=None, muted=()):
    """Find people by approved skills in current job conditions or evidenced job duties."""
    approved = approved_skill_refs(connection, references, job_id=job_id, muted=muted)
    if not approved:
        return []
    person, profile = talent.c, talent_portrait.c
    signal, proof = talent_portrait_signal.c, talent_portrait_evidence.c
    relationship = signal.details_json["relationship"].as_string()
    practiced = case((relationship == "practiced_skill", signal.concept_code))
    has_source = (
        select(proof.id)
        .where(
            proof.profile_id == profile.id,
            proof.profile_version == profile.profile_version,
            proof.target_kind == "signal",
            proof.target_id == signal.id,
            proof.redacted_snippet.is_not(None),
            proof.redacted_snippet != "",
            proof.is_deleted == 0,
        )
        .exists()
    )
    candidates = (
        select(person.id.label("talent_id"), profile.profile_version)
        .select_from(
            talent.join(talent_portrait, profile.talent_id == person.id).join(
                talent_portrait_signal,
                and_(
                    signal.profile_id == profile.id,
                    signal.profile_version == profile.profile_version,
                ),
            )
        )
        .where(
            can_recommend(today),
            signal.catalog_type == "skill",
            signal.concept_code.in_(approved),
            signal.signal_type == FACET_FACT,
            signal.publish_status == "published",
            signal.is_deleted == 0,
            relationship.in_(("practiced_skill", "self_reported_skill")),
            has_source,
        )
        .group_by(person.id, profile.profile_version)
        .order_by(
            func.count(distinct(signal.concept_code)).desc(),
            func.count(distinct(practiced)).desc(),
            person.id,
        )
        .limit(limit)
    )
    return [
        dict(row, channel="skill") for row in connection.execute(candidates).mappings()
    ]


def published_labels_batch(connection, editions):
    """Use identical label ordering and deduplication for single and bulk indexing."""
    if not editions:
        return {}
    signal = talent_portrait_signal.c
    recall_only = signal.signal_type == RECALL_LABEL_SIGNAL
    occupation_label = and_(
        signal.signal_type == FACET_FACT,
        signal.facet_code.in_(
            (
                "ROLE.POSITION",
                "ROLE.FUNCTION",
                "INDUSTRY.EMPLOYER",
                "INDUSTRY.BUSINESS",
                "INDUSTRY.CUSTOMER",
            )
        ),
    )
    rows = connection.execute(
        select(
            signal.profile_id,
            signal.profile_version,
            signal.signal_type,
            signal.catalog_type,
            signal.concept_code,
            signal.facet_code,
            signal.scope_key,
            signal.relation_type,
            signal.details_json,
        )
        .where(
            tuple_(signal.profile_id, signal.profile_version).in_(editions),
            or_(
                and_(
                    signal.catalog_type.in_(_CATALOGS),
                    or_(
                        signal.concept_code.is_not(None), recall_only, occupation_label
                    ),
                ),
                and_(
                    signal.signal_type == FACET_FACT,
                    signal.facet_code == "ROLE.RESPONSIBILITY",
                ),
            ),
            signal.is_deleted == 0,
            signal.publish_status == "published",
        )
        .order_by(signal.profile_id, signal.profile_version, recall_only, signal.id)
    ).mappings()
    return {
        key: list(_labels_for_rows(group))
        for key, group in groupby(
            rows, lambda row: (row["profile_id"], row["profile_version"])
        )
    }


def _labels_for_rows(rows):
    seen = set()
    for row in rows:
        details = row["details_json"] or {}
        if (
            row["facet_code"] == "ROLE.RESPONSIBILITY"
            and row["signal_type"] == FACET_FACT
        ):
            labels = indexed_practice_labels(details.get("value"))
            for label in dict.fromkeys(labels):
                yield {
                    "concept": "experience:documented_practice",
                    "catalog": "experience",
                    "scope": row["scope_key"],
                    "relation": "documented_practice",
                    "label": label,
                }
            continue
        if details.get("preference") == "excluded":
            continue
        facet = FACETS.get(row["facet_code"])
        if facet and RECALL not in facet.uses:
            continue
        value = details.get("value")
        if isinstance(value, dict):
            value = value.get("name")
        name = safe_recall_label(details.get("name") or details.get("label") or value)
        if not name and (
            not row["concept_code"] or row["signal_type"] == RECALL_LABEL_SIGNAL
        ):
            continue
        concept = (
            f"{row['catalog_type']}:{row['concept_code']}"
            if row["concept_code"]
            else ""
        )
        identity = row["scope_key"], concept, name.casefold()
        if row["signal_type"] == RECALL_LABEL_SIGNAL and identity in seen:
            continue
        seen.add(identity)
        yield {
            "concept": concept,
            "catalog": row["catalog_type"],
            "scope": row["scope_key"],
            "relation": row["relation_type"],
            "label": name,
            **(
                {"facet_concept": f"{row['facet_code']}|{concept}"}
                if row["facet_code"] and concept
                else {}
            ),
        }


def lexical_candidates(settings, terms, concepts, limit=60, *, priorities=None):
    if not settings.recommendation_es_prefix or not settings.elasticsearch_url:
        return []
    clauses = []
    for term in filter(None, terms):
        priority = (priorities or {}).get(term, 2)
        query = term if priority == 2 else {"query": term, "boost": priority / 2}
        clauses.append({"match": {"signals.label": query}})
    raw_concepts = sorted(concept for concept in concepts if "|" not in concept)
    faceted_concepts = sorted(concept for concept in concepts if "|" in concept)
    if raw_concepts:
        clauses.append({"terms": {"signals.concept": raw_concepts}})
    if faceted_concepts:
        clauses.append({"terms": {"signals.facet_concept": faceted_concepts}})
    if not clauses:
        return []
    try:
        with create_elasticsearch(settings) as client:
            result = client.search(
                index=f"{settings.recommendation_es_prefix}_talent",
                size=limit,
                source_includes=[*_IDENTIFIERS, "source_generation"],
                query={
                    "bool": {
                        "filter": [{"term": {"active": True}}],
                        "must": [
                            {
                                "nested": {
                                    "path": "signals",
                                    "query": {
                                        "bool": {
                                            "should": clauses,
                                            "minimum_should_match": 1,
                                        }
                                    },
                                }
                            }
                        ],
                    }
                },
                sort=["_score", {"talent_id": "asc"}],
            )
    except _LEXICAL_ERRORS:
        return []
    hits = []
    for hit in result["hits"]["hits"]:
        source = hit.get("_source")
        if source and "source_generation" in source:
            source["generation"] = source.pop("source_generation")
        if isinstance(source, dict) and all(
            type(source.get(name)) is int and source[name] > 0
            for name in ("talent_id", "profile_version", "generation")
        ):
            hits.append(source | {"channel": "lexical"})
    return hits
