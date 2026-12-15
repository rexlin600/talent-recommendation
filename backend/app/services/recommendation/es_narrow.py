"""ES-side pruning with exact per-lane accounting on the same PIT."""

from itertools import combinations

from app.services.recommendation.es_evidence import RANK_VERSION
from app.services.recommendation.es_gates import reject_queries
from app.services.recommendation.funnel import (
    EXPERIENCE_CHANNELS,
    SUPPLEMENTAL_CHANNELS,
)
from app.services.recommendation.occupational_focus import (
    duty_targets,
    occupational_focus,
)
from app.services.recommendation.occupational_index import (
    OCCUPATIONAL_INDEX_VERSION,
    _practice_token,
    _token,
)
from app.services.recommendation.relevance import _clean, requirement_signal


def _without_names(query):
    if isinstance(query, list):
        return [_without_names(i) for i in query]
    if isinstance(query, dict):
        return {k: _without_names(v) for k, v in query.items() if k != "_name"}
    return query


def _any(queries):
    return (
        {"bool": {"should": queries, "minimum_should_match": 1}}
        if queries
        else {"match_none": {}}
    )


def _breakdown(lanes):
    by = {next(iter(l.values()))["_name"]: _without_names(l) for l in lanes}

    def union(*keys):
        return _any([by[k] for k in keys if k in by])

    return by | {
        "direct_industry": union("industry"),
        "industry": union("industry", "business"),
        "lexical": union("lexical", "lexical_proof", "skill_hint", "practice"),
        "supplemental": {
            "bool": {
                "must_not": [
                    union(
                        "position", "industry", "business", "work_content", "fallback"
                    )
                ]
            }
        },
    }


def _combinations(queries, *, excluded=()):
    """Partition up to three independent signals into disjoint sets of people."""
    for size in range(len(queries) + 1):
        for names in combinations(queries, size):
            yield (
                "+".join(names),
                {
                    "bool": {
                        "filter": [queries[k] for k in names],
                        "must_not": [
                            *excluded,
                            *(q for k, q in queries.items() if k not in names),
                        ],
                    }
                },
            )


def missed_signals(hard, lanes):
    # These fields describe the available postings, not new requirements.
    # Match the complement of the original union BEFORE qualification pruning.
    fields = {
        key: {"exists": {"field": f"{key}_tokens"}} for key in EXPERIENCE_CHANNELS
    }
    groups = {key or "none": q for key, q in _combinations(fields)}
    return {
        "filter": {"bool": {"filter": [hard], "must_not": _without_names(lanes)}},
        "aggs": {"signals": {"filters": {"filters": groups}}},
    }


def _occupation_sources(by):
    # Same precedence as occupation_source() for rows rejected during verification.
    primary = {k: by[k] for k in EXPERIENCE_CHANNELS if k in by}
    extra = {k: by[k] for k in SUPPLEMENTAL_CHANNELS if k in by}
    groups = {key: q for key, q in _combinations(primary) if key}
    for key, query in _combinations(extra, excluded=primary.values()):
        groups[key or "fallback"] = query
    return groups


# scope_grade explicitly admits these support tasks for specialist roles.
_ADJACENT = {"财税系统支持", "电气设备安装", "维修工单处理"}


def _necessary_occupation(doc, criteria, occupation):
    """Tighten only the negative check. Keep every original lane and RRF vote."""
    target = (doc.get("header") or {}).get("occupational_target")
    tokens = doc.get("query_tokens")
    if (
        not target
        or not tokens
        or doc.get("index_version") != OCCUPATIONAL_INDEX_VERSION
    ):
        return _without_names(occupation)
    focus = occupational_focus(target)
    if not (focus.specialist or focus.bank):
        return _without_names(occupation)

    # A bank complaint role needs a role or work proof. Specialist roles also
    # reject industry-only evidence. Never discard a scope_grade exception,
    # including a label that the KB has classified under another dimension.
    if focus.specialist and any(
        _clean(item["label"]) in _ADJACENT
        for dimension in ("industries", "positions")
        for item in target.get(dimension, ())
    ):
        return _without_names(occupation)

    work = tokens.get("work_content", [])
    if (
        focus.specialist
        and focus.actions
        and not any(
            signal and signal[0] in {"experience", "role_family"}
            for rule in criteria
            for term in (rule, *rule.options)
            for signal in (requirement_signal(term.facet_code, term.text, target),)
        )
    ):
        # Only a named action (or an admitted support task) can establish a
        # specialist work hit here. A literal role practice alone cannot.
        # Any possible criterion-derived path keeps the full work union.
        allowed = _ADJACENT.union(focus.actions)
        work = [
            encode("duty", item["label"])
            for item in duty_targets(target, focus)
            if _clean(item["label"]) in allowed
            for encode in (_token, _practice_token)
        ]
    probes = [
        {"terms": {field: terms}}
        for field, terms in [
            ("position_tokens", tokens.get("position")),
            ("work_content_tokens", work),
        ]
        if terms
    ]
    # An old talent edition may have no posting for a newly recognized action.
    probes.append(
        {
            "bool": {
                "must_not": [
                    {"term": {"index_version": OCCUPATIONAL_INDEX_VERSION}},
                ]
            }
        }
    )
    return _any(probes)


def no_occupation(doc, criteria, occupation):
    """Necessary condition only. A verified semantic scope may still bypass it."""
    return {
        "bool": {
            "filter": [{"term": {"rank_version": RANK_VERSION}}],
            "must_not": [_necessary_occupation(doc, criteria, occupation)],
        }
    }


def narrow(
    doc,
    criteria,
    today,
    original,
    lanes,
    occupation,
    aggs,
    *,
    scoped=(),
    prechecked=False,
):
    # Keep old/unsupported editions on the original exact path. The occupational
    # postings are a *necessary* superset, including unbounded practice postings.
    # Never lower k or move hard exclusions into an ANN/RRF competition.
    by = _breakdown(lanes)
    checks = _any([] if prechecked else reject_queries(criteria, today))
    no_posting = no_occupation(doc, criteria, occupation)
    # Only bypass the *posting* requirement for a verified, typed scope.
    # No bypass of visibility, hard clauses, provenance, or exact occupation.
    if scoped:
        no_posting["bool"]["must_not"].append({"terms": {"talent_id": sorted(scoped)}})
    eliminated = {
        "early_hard": checks,
        "early_occupation": {"bool": {"filter": [no_posting], "must_not": [checks]}},
    }
    if prechecked:
        eliminated = {"early_occupation": no_posting}
    for key, predicate in eliminated.items():
        aggs[key] = {
            "filter": {"bool": {"filter": [_without_names(original), predicate]}},
            "aggs": {"by": {"filters": {"filters": by}}},
        }
    aggs["early_occupation"]["aggs"]["sources"] = {
        "filters": {"filters": _occupation_sources(by)}
    }
    probes = {
        k: by[k]
        for k in ("position", "industry", "work_content", "practice")
        if k in by
    }
    for name, field, refs in (
        ("skill", "skills", "skill_refs"),
        ("skill_hint", "skill_hints", "skill_hint_refs"),
    ):
        if doc.get(refs):
            probes[name] = {"terms": {field: doc[refs]}}
    if probes:
        aggs["base"]["aggs"] = {"before": {"filters": {"filters": probes}}}
    return {
        "bool": {
            "filter": [original],
            "must_not": [no_posting] if prechecked else [checks, no_posting],
        }
    }


def _buckets(stats):
    return {key: item["doc_count"] for key, item in stats["buckets"].items()}


def count_early(stats, counts):
    base = stats.get("base", {})
    if "prefilter_hits" in base:
        counts.prefilter_hits = _buckets(base["prefilter_hits"])
        counts.prefilter_first = _buckets(base["prefilter_first"])
    if "missed" in stats:
        counts.missed_signals = {
            key: n for key, n in _buckets(stats["missed"]["signals"]).items() if n
        }
    if "early_occupation" not in stats:
        return
    if "before" in stats["base"]:
        counts.pre_channels = _buckets(stats["base"]["before"])
    if "sources" in stats["early_occupation"]:
        counts.occupation_sources = {
            key: n
            for key, n in _buckets(stats["early_occupation"]["sources"]).items()
            if n
        }
    for key, dest in (
        ("early_hard", counts.hard_channels),
        ("early_occupation", counts.occupation_channels),
    ):
        if key not in stats:
            continue
        data = stats[key]
        counts.candidates += data["doc_count"]
        by = _buckets(data["by"])
        for name in (
            "fallback",
            "business",
            "direct_industry",
            "supplemental",
            "skill_hint",
        ):
            setattr(counts, name, getattr(counts, name) + by.get(name, 0))
        counts.practice_count += by.get("practice", 0)
        for name in (
            "position",
            "industry",
            "work_content",
            "lexical",
            "skill",
            "vector",
            "practice",
            "skill_hint",
        ):
            if n := by.get(name):
                dest[name] = n
                if name not in {"practice", "skill_hint"}:
                    counts.channels[name] = counts.channels.get(name, 0) + n
    counts.early_hard_count = stats.get("early_hard", {}).get("doc_count", 0)
    counts.early_occupation_count = stats["early_occupation"]["doc_count"]
    counts.hard_rejected += counts.early_hard_count
    counts.occupation_rejected += counts.early_occupation_count
