"""Build a revocable recommendation index from the current MySQL publication."""

from contextlib import ExitStack
from datetime import timedelta
from time import monotonic

from elasticsearch import ApiError, TransportError
from sqlalchemy import and_, or_, select, update

from app.common.constants.talent_constants import RECALL_LABEL_SIGNAL
from app.common.enums.talent_enums import ContactConsent, ProfileState, TalentState
from app.common.facets import FACETS, RECALL
from app.common.util.database_util import database_now
from app.core.search.connection import create_elasticsearch
from app.dao.talent_contact_preferences import consent_status
from app.exception.errors import MissingSetting
from app.models.system import sys_talent_search_refresh
from app.models.talent import talent, talent_portrait, talent_portrait_signal
from app.services.talent.profile_visibility import current_publications
from app.services.talent.vector_recall import (
    VectorProjectionError,
    safe_recall_label,
    sync_vector,
)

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
        t.tenant_id == 0,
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


def _labels(connection, profile):
    signal = talent_portrait_signal.c
    recall_only = signal.signal_type == RECALL_LABEL_SIGNAL
    rows = connection.execute(
        select(
            signal.signal_type,
            signal.catalog_type,
            signal.concept_code,
            signal.facet_code,
            signal.scope_key,
            signal.relation_type,
            signal.details_json,
        )
        .where(
            signal.profile_id == profile["profile_id"],
            signal.profile_version == profile["profile_version"],
            signal.catalog_type.in_(_CATALOGS),
            or_(signal.concept_code.is_not(None), recall_only),
            signal.is_deleted == 0,
            signal.publish_status == "published",
        )
        .order_by(recall_only, signal.id)
    ).mappings()
    seen = set()
    for row in rows:
        details = row["details_json"] or {}
        if details.get("preference") == "excluded":
            continue
        facet = FACETS.get(row["facet_code"])
        if facet and RECALL not in facet.uses:
            continue
        value = details.get("value")
        if isinstance(value, dict):
            value = value.get("name")
        name = safe_recall_label(details.get("name") or details.get("label") or value)
        if row["signal_type"] == RECALL_LABEL_SIGNAL and not name:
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
            "scope": row["scope_key"],
            "relation": row["relation_type"],
            "label": name,
            **(
                {"facet_concept": f"{row['facet_code']}|{concept}"}
                if row["facet_code"] and concept
                else {}
            ),
        }


def _projection(connection, owner, generation, today):
    rows = candidate_rows(connection, today, owners=(owner,))
    publication = current_publications(connection, rows, for_directory=True).get(owner)
    document = {
        "talent_id": owner,
        "generation": generation,
        "active": publication is not None,
    }
    if publication is None:
        return document, None
    row = rows[0]
    dates = [
        row["retention_until"] + timedelta(days=1) if row["retention_until"] else None,
        row["next_recheck_on"],
    ]
    document.update(
        profile_version=publication["profile_version"],
        resume_id=publication["published_resume_id"],
        resume_revision=publication["published_resume_revision"],
        signals=list(_labels(connection, publication)),
    )
    if publication.get("facet_version"):
        document.update(
            facet_version=publication["facet_version"],
            lexicon_version=publication["lexicon_version"],
        )
    return document, min((day for day in dates if day is not None), default=None)


def _ensure_index(client, index, engine):
    if not client.indices.exists(index=index):
        queue = sys_talent_search_refresh
        # Reset acknowledgements before creating an empty index, so a process
        # interruption cannot leave it empty while MySQL considers it current.
        with engine.begin() as connection:
            connection.execute(
                update(queue)
                .where(queue.c.applied_generation > 0)
                .values(applied_generation=0, retry_at=None, failures=0)
            )
        try:
            client.indices.create(index=index, mappings=_INDEX_MAPPING)
        except ApiError as error:
            if error.error != "resource_already_exists_exception":
                raise


def _write_document(client, index, owner, document):
    client.index(
        index=index,
        id=str(owner),
        document=document,
        version=document["generation"],
        version_type="external_gte",
    )


def _delivery(row, prefix, generation, now, succeeded):
    failures_key, retry_key = f"{prefix}failures", f"{prefix}retry_at"
    if succeeded:
        return {
            f"{prefix}applied_generation": generation,
            failures_key: 0,
            retry_key: None,
        }
    failures = min(row[failures_key] + 1, 10)
    return {
        failures_key: failures,
        retry_key: now + timedelta(seconds=min(2**failures, 300)),
    }


def _pending(row, prefix, now):
    retry = row[f"{prefix}retry_at"]
    return row["generation"] > row[f"{prefix}applied_generation"] and (
        retry is None or retry <= now
    )


def sync_search_projections(engine, settings, limit):
    """Deliver and acknowledge each channel independently under the same source lock."""
    index = settings.recommendation_es_index
    lexical_enabled = bool(index and settings.elasticsearch_url)
    vector_enabled = bool(index and settings.recommendation_vector_enabled)
    counters = {
        "updated": 0,
        "withdrawn": 0,
        "failed": 0,
        "vector_updated": 0,
        "vector_withdrawn": 0,
        "vector_failed": 0,
    }
    if not (lexical_enabled or vector_enabled):
        return counters
    queue = sys_talent_search_refresh.c
    deadline = monotonic() + 95
    with ExitStack() as stack:
        client = None
        if lexical_enabled:
            try:
                lexical = stack.enter_context(create_elasticsearch(settings))
                _ensure_index(lexical, index, engine)
                client = lexical
            except _LEXICAL_ERRORS:
                pass  # The vector channel can still deliver and each ES failure is retried.
        for _ in range(limit):
            if monotonic() >= deadline:
                break
            with engine.begin() as connection:
                now = database_now(connection)
                today = now.date()
                due = [queue.next_check_on <= today]
                if lexical_enabled:
                    due.append(
                        and_(
                            queue.generation > queue.applied_generation,
                            or_(queue.retry_at.is_(None), queue.retry_at <= now),
                        )
                    )
                if vector_enabled:
                    due.append(
                        and_(
                            queue.generation > queue.vector_applied_generation,
                            or_(
                                queue.vector_retry_at.is_(None),
                                queue.vector_retry_at <= now,
                            ),
                        )
                    )
                row = (
                    connection.execute(
                        select(sys_talent_search_refresh)
                        .where(or_(*due))
                        .order_by(queue.updated_at, queue.talent_id)
                        .limit(1)
                        .with_for_update(skip_locked=True)
                    )
                    .mappings()
                    .first()
                )
                if row is None:
                    break
                owner = row["talent_id"]
                date_dirty = (
                    row["next_check_on"] is not None and row["next_check_on"] <= today
                )
                generation = row["generation"] + int(date_dirty)
                document, next_check = _projection(connection, owner, generation, today)
                values = {"generation": generation, "next_check_on": next_check}
                outcome = "updated" if document["active"] else "withdrawn"
                if lexical_enabled and (date_dirty or _pending(row, "", now)):
                    lexical_ok = False
                    if client is not None:
                        try:
                            _write_document(client, index, owner, document)
                            lexical_ok = True
                        except _LEXICAL_ERRORS:
                            pass
                    values.update(_delivery(row, "", generation, now, lexical_ok))
                    counters[outcome if lexical_ok else "failed"] += 1
                if vector_enabled and (date_dirty or _pending(row, "vector_", now)):
                    vector_ok = False
                    try:
                        sync_vector(settings, document)
                        vector_ok = True
                    except VectorProjectionError:
                        pass
                    values.update(_delivery(row, "vector_", generation, now, vector_ok))
                    counters[f"vector_{outcome}" if vector_ok else "vector_failed"] += 1
                connection.execute(
                    update(sys_talent_search_refresh)
                    .where(queue.talent_id == owner)
                    .values(**values)
                )
    return counters


def lexical_candidates(settings, terms, concepts, limit=60, *, priorities=None):
    if not settings.recommendation_es_index or not settings.elasticsearch_url:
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
                index=settings.recommendation_es_index,
                size=limit,
                source_includes=list(_IDENTIFIERS),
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
        if isinstance(source, dict) and all(
            type(source.get(name)) is int and source[name] > 0
            for name in ("talent_id", "profile_version", "generation")
        ):
            hits.append(source | {"channel": "lexical"})
    return hits
