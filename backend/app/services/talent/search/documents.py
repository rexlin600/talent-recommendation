"""Materialize one searchable document per eligible, published talent.

All data access is confined to the projection side. A search hit carries both
the cheap retrieval fields and the exact, edition-bound evidence for scoring.
"""

from collections import defaultdict
from dataclasses import asdict
from datetime import date
from itertools import batched

from pydantic import TypeAdapter
from sqlalchemy import select, tuple_

from app.common.util.resume_response_util import _age_on
from app.models.system import sys_talent_search_refresh
from app.models.talent import talent_portrait_evidence, talent_portrait_signal
from app.schemas.recommendation.workspace import RecommendationProfileSummary
from app.services.recommendation.candidates import _profile_label, _visible_profiles
from app.services.recommendation.demographic_qualification import (
    PublishedDemographics,
    read_published_demographics_batch,
)
from app.services.recommendation.kb_hints import talent_hints
from app.services.recommendation.kb_projection import catalog, normalize_occupations
from app.services.recommendation.occupational_index import (
    OCCUPATIONAL_INDEX_VERSION,
    posting_tokens,
)
from app.services.recommendation.portrait_recall import _education_level
from app.services.recommendation.search_projection import (
    _INDEX_MAPPING,
    candidate_rows,
    published_labels_batch,
)
from app.services.talent.profile.facet_projection import (
    FACET_FACT,
    PublishedMatchFacts,
    read_match_facts_batch,
)
from app.services.talent.profile.visibility import current_publications

_FACTS = TypeAdapter(PublishedMatchFacts)
_SIGNALS = _INDEX_MAPPING["properties"]["signals"]
_KEYWORD = {"type": "keyword"}
_INTEGER = {"type": "integer"}
_STORED = {"type": "object", "enabled": False}

TALENT_MAPPING = {
    "dynamic": "strict",
    "properties": {
        **_INDEX_MAPPING["properties"],
        "lexicon_version": {"type": "long"},
        "facet_version": {"type": "long"},
        "tenant_id": {"type": "long"},
        "profile_id": {"type": "long"},
        "source_resume_ids": {"type": "long"},
        "index_version": _INTEGER,
        "retention_until": {"type": "date"},
        "next_recheck_on": {"type": "date"},
        "gender_code": _INTEGER,
        "birth_year": _INTEGER,
        "birth_month": _INTEGER,
        "birth_day": _INTEGER,
        "education_level": _INTEGER,
        "work_months": _INTEGER,
        "current_city_code": _KEYWORD,
        "position_tokens": _KEYWORD,
        "industry_tokens": _KEYWORD,
        "work_content_tokens": _KEYWORD,
        "skills": _KEYWORD,
        "practice_refs": _KEYWORD,
        "skill_hints": _KEYWORD,
        "business_refs": _KEYWORD,
        "kb_evidence": _STORED,
        "practiced_skills": _KEYWORD,
        "signals": {
            **_SIGNALS,
            "properties": {**_SIGNALS["properties"], "catalog": _KEYWORD},
        },
        # Keep travel answers bound to the intent they were given for.
        "intents": {
            "type": "nested",
            "properties": {
                "city_code": _KEYWORD,
                "role_code": _KEYWORD,
                "travel_acceptance": {"type": "boolean"},
                "max_travel_days_per_month": _INTEGER,
            },
        },
        # Evidence and display fields are retrievable but never searchable.
        # The matching payload is a typed projection, not a raw résumé.
        "facts": _STORED,
        "basics": _STORED,
        "card": _STORED,
    },
}


def _skill_codes(connection, editions, approved=None):
    """Only source-backed practices and explicit self-reports count for recall."""
    signal, proof = talent_portrait_signal.c, talent_portrait_evidence.c
    relationship = signal.details_json["relationship"].as_string()
    source = (
        select(proof.id)
        .where(
            proof.profile_id == signal.profile_id,
            proof.profile_version == signal.profile_version,
            proof.target_kind == "signal",
            proof.target_id == signal.id,
            proof.redacted_snippet.is_not(None),
            proof.redacted_snippet != "",
            proof.is_deleted == 0,
        )
        .exists()
    )
    rows = connection.execute(
        select(
            signal.profile_id,
            signal.profile_version,
            signal.concept_code,
            signal.details_json["value"].as_string(),
            relationship,
        ).where(
            tuple_(signal.profile_id, signal.profile_version).in_(editions),
            signal.signal_type == FACET_FACT,
            signal.catalog_type == "skill",
            signal.publish_status == "published",
            signal.details_json["historical"].as_boolean().is_not(True),
            signal.is_deleted == 0,
            relationship.in_(("practiced_skill", "self_reported_skill")),
            source,
        )
    )
    codes = defaultdict(set)
    practiced = defaultdict(set)
    for profile, version, code, label, relation in rows:
        if approved is not None:
            code = code or approved.resolve(label)
            if code not in approved.labels:
                continue
        if not code:
            continue
        codes[profile, version].add(code)
        if relation == "practiced_skill":
            practiced[profile, version].add(code)
    return codes, practiced


def _encode_talent(row, publication, generation, snapshot, basics, card):
    display_name, summary = card
    personal = asdict(basics) if basics else None
    if personal:
        for field in ("current_location", "current_location_raw"):
            personal[field] = _profile_label(personal[field])
    tokens = posting_tokens(snapshot)
    return {
        "tenant_id": 0,
        "active": True,
        "talent_id": row["id"],
        "generation": generation,
        "profile_id": publication["profile_id"],
        "profile_version": publication["profile_version"],
        "resume_id": publication["published_resume_id"],
        "resume_revision": publication["published_resume_revision"],
        "source_resume_ids": sorted(
            {s["resume_id"] for s in publication["source_manifest"]["sources"]}
        ),
        "index_version": OCCUPATIONAL_INDEX_VERSION,
        "facet_version": snapshot.facet_version,
        "lexicon_version": snapshot.lexicon_version,
        "retention_until": row["retention_until"].isoformat()
        if row["retention_until"]
        else None,
        "next_recheck_on": row["next_recheck_on"].isoformat()
        if row["next_recheck_on"]
        else None,
        "gender_code": basics.gender_code
        if basics and basics.gender_code in (1, 2)
        else None,
        "birth_year": basics.birth_year if basics else None,
        "birth_month": basics.birth_month if basics else None,
        "birth_day": basics.birth_day if basics else None,
        "current_city_code": basics.current_city_code if basics else None,
        "work_months": snapshot.total_work_months,
        "education_level": _education_level(snapshot),
        **{f"{dimension}_tokens": sorted(keys) for dimension, keys in tokens.items()},
        "intents": [
            {
                "city_code": option.location.code if option.location else None,
                "role_code": option.role.concept_code if option.role else None,
                "travel_acceptance": option.travel_acceptance,
                "max_travel_days_per_month": option.max_travel_days_per_month,
            }
            for option in snapshot.occupational_facts.job_intent_options
        ],
        "facts": _FACTS.dump_python(snapshot, mode="json", exclude_defaults=True),
        "basics": personal,
        "card": {
            "display_name": display_name,
            "profile_summary": summary.model_dump(
                mode="json", exclude={"age"}, exclude_defaults=True
            ),
        },
    }


def talent_documents(connection, owners, today: date) -> dict[int, dict]:
    """Return current documents only. Missing owners require index withdrawal."""
    documents = {}
    for batch in batched(dict.fromkeys(owners), 120):
        rows = candidate_rows(connection, today, owners=batch)
        publications = current_publications(
            connection, rows, for_directory=True, sources_only=True
        )
        if not publications:
            continue
        editions = [
            (p["profile_id"], p["profile_version"]) for p in publications.values()
        ]
        queue = sys_talent_search_refresh.c
        generations = dict(
            connection.execute(
                select(queue.talent_id, queue.generation).where(
                    queue.talent_id.in_(publications.keys())
                )
            ).all()
        )
        snapshots = {
            key: normalize_occupations(connection, facts)
            for key, facts in read_match_facts_batch(connection, editions).items()
        }
        basics = read_published_demographics_batch(connection, publications.values())
        cards = _visible_profiles(connection, publications.values(), today)
        labels = published_labels_batch(connection, editions)
        skills, practiced = _skill_codes(
            connection, editions, catalog(connection, "skill")
        )
        portraits = {
            owner: snapshots[key]
            for owner, pub in publications.items()
            if (key := (pub["profile_id"], pub["profile_version"])) in snapshots
        }
        hints = dict(talent_hints(connection, portraits))
        for row in rows:
            owner = row["id"]
            if owner not in publications:
                continue
            publication = publications[owner]
            edition = publication["profile_id"], publication["profile_version"]
            resume = (
                publication["published_resume_id"],
                publication["published_resume_revision"],
            )
            if edition not in snapshots or owner not in cards:
                raise ValueError("人才已发布版本缺少匹配投影或展示资料，需先修复画像")
            # A term reviewed after portrait publication can help retrieval.
            # Only a cited practice in that edition earns the practice boost.
            skills[edition].update(
                item["ref"]
                for item in hints[owner]["kb_evidence"]
                if item["kind"] == "skill"
            )
            documents[owner] = _encode_talent(
                row,
                publication,
                generations.get(owner, 0),
                snapshots[edition],
                basics.get(resume),
                cards[owner],
            ) | {
                "signals": labels.get(edition, []),
                "skills": sorted(skills[edition]),
                "practiced_skills": sorted(practiced[edition]),
                **hints[owner],
            }
    return documents


def decode_card(doc, today: date):
    """Recalculate the displayed age without loading the full evidence payload."""
    card = doc["card"]
    summary = RecommendationProfileSummary.model_validate(card["profile_summary"])
    if basics := doc["basics"]:
        summary.age = _age_on(
            basics.get("birth_year"),
            basics.get("birth_month"),
            basics.get("birth_day"),
            today,
        )
    return card["display_name"], summary


def decode_talent(doc, today: date):
    """Decode a single ES source without touching the business database."""
    portrait = _FACTS.validate_python(doc["facts"])
    basics = PublishedDemographics(**doc["basics"]) if doc["basics"] else None
    return portrait, basics, *decode_card(doc, today)
