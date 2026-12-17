"""Compute recall dimensions from published facts for the offline SQL comparison."""

from app.services.recommendation.kb_projection import normalize_occupations
from app.services.recommendation.occupational_index import posting_tokens
from app.services.talent.profile.facet_projection import read_match_facts_batch


def _education_level(facts):
    # Use the same level vocabulary as exact matching. An unrecognised level is
    # not proof of a lower degree. Never infer a qualification from current study.
    from app.services.recommendation.job_fit import _EXACT_ACADEMIC, field, norm

    levels = [
        _EXACT_ACADEMIC.get(norm(field(item, "degree")))
        for group in facts.feature_groups
        for item in group.items
        if not item.historical
        and item.basis == "education_record"
        and norm(field(item, "educationStatus")) != "在读"
    ]
    return max(levels) if levels and None not in levels else None


def current_indexes(connection, rows):
    editions = {r["id"]: (r["profile_id"], r["profile_version"]) for r in rows}
    if not editions:
        return {}
    snapshots = read_match_facts_batch(
        connection, editions.values(), include_work_evidence=False
    )
    return {
        owner: {
            "education_level": _education_level(facts),
            "work_months": facts.total_work_months,
            "ongoing_confirmed_ym": facts.ongoing_confirmed_ym,
            "tokens": posting_tokens(normalize_occupations(connection, facts)),
        }
        for owner, key in editions.items()
        if (facts := snapshots.get(key)) is not None
    }


def intersect_postings(indexes, owners, tokens):
    return {
        name: {
            i
            for i in owners
            if not wanted.isdisjoint(indexes[i]["tokens"].get(name, ()))
        }
        for name, terms in tokens.items()
        for wanted in (set(terms),)
    }
