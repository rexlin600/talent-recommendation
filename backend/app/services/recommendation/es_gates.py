"""Lossless ES rejection predicates over evidence from one published edition.

These are necessary conditions only. The exact matcher still decides admission.
An absent field never means that a candidate failed to supply evidence: only a
current projection can explicitly assert that the evidence was insufficient.
"""

from datetime import date
from math import ceil, floor

from app.common.enums.recommendation_enums import RecommendationDecision
from app.common.util.region_util import MUNICIPALITIES, regions_agree
from app.common.util.work_duration import year_month
from app.services.job.portrait.facts import MINIMUM_EDUCATION
from app.services.recommendation.demographic_qualification import PublishedDemographics
from app.services.recommendation.early_proof import (
    DATED,
    DAY_MARKER,
    day_marker,
    predicates,
)
from app.services.recommendation.job_fit import (
    _ACADEMIC,
    Criterion,
    compare_criteria,
    has_source_evidence,
    norm,
    unrestricted_requirement,
)
from app.services.recommendation.rule_policy import city_choice
from app.services.recommendation.rules import qualification_decision
from app.services.talent.profile.facet_projection import PublishedMatchFacts

# Bump on changes to the predicates or their evidence semantics. Old editions
# keep their normal live check while the projections are republished.
GATE_VERSION = 6
_STAGES = {
    "实习生": "intern",
    "应届生": "graduate",
    "在校生": "student",
}
_DEGREES = {name: f"degree_{level}" for level, name in MINIMUM_EDUCATION.items()}
_SKIP_BASICS = object()
GATE_FIELDS = {
    "gate_version": {"type": "integer"},
    "gate_denials": {"type": "keyword"},
    "gate_months": {"type": "integer"},
    "ongoing_confirmed_ym": {"type": "integer"},
    "gate_travel_days": {"type": "integer"},
    "gate_regions": {"type": "keyword"},
    "gate_intent_regions": {"type": "keyword"},
    "gate_city_complete": {"type": "boolean"},
    **{f"gate_{key}_from": {"type": "date"} for key in _STAGES.values()},
}


def _probe(facts, rules, day):
    results = compare_criteria(
        facts,
        rules,
        facts.total_work_months,
        day,
        strict=True,
        work_evidence=facts.work_evidence,
    )
    # Missing evidence may fail the final gate. Only an evidenced contradiction
    # can safely remove an otherwise relevant person before a lane is capped.
    gaps = {
        r.requirement_id
        for r in results
        if r.state == "gap" and has_source_evidence(r.evidence)
    }
    failures = gaps | {
        r.requirement_id
        for r in results
        if r.facet_code != "BASIC.STAGE"
        and qualification_decision([r]) != RecommendationDecision.ELIGIBLE
    }
    return failures, gaps


_STAGE_RULES = {
    key: Criterion(
        "不接受" + name,
        True,
        "不接受" + name,
        "candidate_stage",
        tier="hard",
        requirement_id=str(i),
        facet_code="BASIC.STAGE",
    )
    for i, (name, key) in enumerate(_STAGES.items(), 1)
}
_DEGREE_RULES = {
    key: Criterion(
        name + "及以上",
        True,
        name,
        "degree",
        tier="hard",
        requirement_id=str(i),
        facet_code="BASIC.EDU_LEVEL",
    )
    for i, (name, key) in enumerate(_DEGREES.items(), len(_STAGES) + 1)
}
_PROBES = _STAGE_RULES | _DEGREE_RULES


def _location(facts, basics):
    residence = facts.occupational_facts.current_location
    if residence is None and basics is _SKIP_BASICS:
        return None
    if residence is None and basics:
        if isinstance(basics, dict):
            basics = PublishedDemographics(**basics)
        residence = basics.residence()
    if residence is None:
        return []
    code = residence.code
    if not code or len(code) != 6 or not code.isdigit():
        # Uncoded locations require the exact literal comparison.
        return None
    return _variants(code)


def _variants(code):
    variants = (code, code[:4] + "00", code[:2] + "0000")
    return sorted({v for v in variants if regions_agree(v, code)})


def _city_precision(code):
    return (
        len(code or "") == 6
        and code.isdigit()
        and (not code.endswith("0000") or code in MUNICIPALITIES)
    )


def _city_projection(doc, regions, intents, today):
    # Only a complete, comparable pair of sources can veto an OR upstream.
    # Future declarations can become valid without a new profile version.
    complete = bool(regions and any(_city_precision(c) for c in regions))
    destinations = set()
    for intent in intents:
        if intent.preference == "excluded" or not intent.location:
            continue
        code = intent.location.code
        if (
            intent.reported_on
            and intent.reported_on > today
            or not _city_precision(code)
        ):
            complete = False
            continue
        destinations.update(_variants(code))
    if destinations:
        doc["gate_intent_regions"] = sorted(destinations)
        if complete:
            doc["gate_city_complete"] = True


def gate_projection(
    facts: PublishedMatchFacts, today: date, *, basics=_SKIP_BASICS, templates=()
) -> dict:
    """Compile only job-independent negatives and conservative upper bounds."""
    denied = set()
    doc = {"gate_version": GATE_VERSION}
    failures, gaps = _probe(
        facts, [*_PROBES.values(), *(rule for _, rule in templates)], today
    )
    denied.update(token for token, rule in templates if rule.requirement_id in failures)
    if any(token.startswith(DATED) for token, _ in templates):
        denied.update((DAY_MARKER, day_marker(today)))
    for key, rule in _PROBES.items():
        if rule.requirement_id not in failures:
            continue
        if key in _STAGE_RULES:
            # Exclude only a current conflict, never a permanent absence of
            # proof. At the year boundary the exact matcher takes over.
            if today.year < date.max.year:
                doc[f"gate_{key}_from"] = date(today.year + 1, 1, 1).isoformat()
        else:
            denied.add(key)
            if key in _DEGREE_RULES and rule.requirement_id in gaps:
                denied.add(f"gap_{key}")
    if facts.total_work_months is None or not has_source_evidence(facts.work_evidence):
        denied.add("months")
    else:
        doc["gate_months"] = facts.total_work_months
    if facts.ongoing_confirmed_ym:
        doc["ongoing_confirmed_ym"] = facts.ongoing_confirmed_ym
    regions = _location(facts, basics)
    if regions == []:
        denied.add("residence")
    elif regions:
        doc["gate_regions"] = regions
    # Any scope could match the job. Keep the most generous statement; a
    # conflict, future report, or incompatible intent is resolved at runtime.
    intents = facts.occupational_facts.job_intent_options
    _city_projection(doc, regions, intents, today)
    days = max((i.max_travel_days_per_month or 0 for i in intents), default=0)
    doc["gate_travel_days"] = days
    if not days and not any(i.travel_acceptance for i in intents):
        denied.add("travel")
    doc["gate_denials"] = sorted(denied)
    return doc


def demographic_bound(rule):
    """Only independent, mandatory demographics may exclude a candidate."""
    if (
        not rule.required
        or not rule.demographic
        or rule.experience_group
        or rule.same_experience
        or rule.recency_months
        or rule.acceptance_options
        or rule.options
        or unrestricted_requirement(rule.text)
    ):
        return
    return rule.demographic


def basic_bounds(rule):
    """Yield comparable scalar conflicts for both ES and Milvus."""
    if (
        rule.experience_group
        or rule.same_experience
        or rule.recency_months
        or rule.acceptance_options
        or rule.demographic
    ):
        return
    if rule.options:
        if rule.operator == "all" and all(r.kind == "years" for r in rule.options):
            for child in rule.options:
                yield from basic_bounds(child)
        return
    if unrestricted_requirement(rule.text):
        return
    if rule.kind == "degree" and rule.facet_code in (None, "BASIC.EDU_LEVEL"):
        minimum = _ACADEMIC.get(norm(rule.subject))
        if minimum is not None:
            yield "education_level", "lt", minimum
    elif (
        rule.kind == "years"
        and rule.facet_code in (None, "BASIC.WORK_MONTHS")
        and rule.subject in {"工作经验", "总工龄"}
        and not rule.max_soft
    ):
        months = rule.months_threshold
        if months is None and rule.years is not None:
            months = rule.years * 12
        if months is not None:
            if rule.maximum:
                yield "work_months", "gt", floor(months)
            else:
                yield "work_months", "lt", ceil(months)


def _independent(criteria):
    """Keep only rules whose individual failure vetoes the whole requirement."""
    seen = set()
    for rule in sorted(criteria, key=lambda r: r.tier == "tag"):
        if not rule.required or unrestricted_requirement(rule.text):
            continue
        # compare_criteria keeps the first task for a repeated declaration.
        identity = (
            rule.requirement_id,
            norm(rule.text),
            rule.kind,
            rule.ref,
            rule.experience_group,
            rule.options,
        )
        if identity in seen:
            continue
        seen.add(identity)
        if (
            rule.experience_group
            or rule.same_experience
            or rule.recency_months
            or rule.demographic
            or rule.expansions
        ):
            continue
        if not rule.options:
            yield rule
        elif (
            rule.kind == "group"
            and rule.operator == "all"
            and rule.facet_code == "BASIC.WORK_MONTHS"
            and not rule.acceptance_options
            and all(
                o.kind == "years" and not o.acceptance_options for o in rule.options
            )
        ):
            # Month ranges are emitted as a conjunction of lower/upper bounds.
            yield from _independent(rule.options)


def residence_groups(criteria):
    """Yield only complete, mandatory, coded residence clauses.

    An OR of work areas is a single set. An unrelated clause or a literal
    alternative can still qualify someone and must stay in the exact matcher.
    The candidate's desired cities never establish or disprove residence.
    """
    for rule in criteria:
        if (
            not rule.required
            or rule.experience_group
            or rule.same_experience
            or rule.recency_months
            or rule.acceptance_options
            or unrestricted_requirement(rule.text)
            or (rule.options and (rule.kind != "group" or rule.operator != "any"))
        ):
            continue
        parts = rule.options or (rule,)
        if all(
            item.kind == "current_location"
            and not item.options
            and not item.recency_months
            and not item.acceptance_options
            and not item.same_experience
            and not item.experience_group
            and len(item.ref or "") == 6
            and item.ref.isdigit()
            for item in parts
        ):
            yield frozenset(item.ref for item in parts)


def city_code(code):
    return _city_precision(code) and code.endswith("00")


def city_groups(criteria):
    """Only coded city-level choices with both sources can veto a candidate."""
    for rule in criteria:
        if city_choice(rule) and all(city_code(t.ref) for t in rule.options):
            yield (
                {t.ref for t in rule.options if t.kind == "current_location"},
                {t.ref for t in rule.options if t.kind == "expected_city"},
            )


def _residence_denials(criteria):
    """03 only rejects a comparable, known conflicting residence.

    A confirmed absence of required evidence is a 05 qualification failure,
    not a known different city. Keep alternatives together.
    """
    for current, intended in city_groups(criteria):
        clauses = [
            {"terms": {"gate_regions": sorted(current)}},
            {"terms": {"gate_intent_regions": sorted(intended)}},
        ]
        yield (
            "工作城市",
            {
                "bool": {
                    "filter": [
                        {"term": {"gate_version": GATE_VERSION}},
                        {"term": {"gate_city_complete": True}},
                    ],
                    "must_not": clauses,
                }
            },
        )
    for codes in residence_groups(criteria):
        yield (
            "所在地",
            {
                "bool": {
                    "filter": [
                        {"term": {"gate_version": GATE_VERSION}},
                        {"exists": {"field": "gate_regions"}},
                    ],
                    "must_not": [{"terms": {"gate_regions": sorted(codes)}}],
                }
            },
        )


def residence_denials(criteria, *, reasons=None):
    for label, query in _residence_denials(criteria):
        if reasons is not None:
            reasons.setdefault(label, []).append(query)
        yield query


def months_conflict(field, op, limit, today):
    # A lower bound below the minimum is inconclusive after the last known
    # month of ongoing work. The verifier checks the exact shortfall.
    conflict = {"range": {field: {op: limit}}}
    if op != "lt":
        return conflict
    return {
        "bool": {
            "filter": [conflict],
            "must_not": [
                {"range": {"ongoing_confirmed_ym": {"lt": year_month(today)}}}
            ],
        }
    }


def _denials(criteria, today):
    """Keep each complete negative predicate with its reporting dimension."""
    for token, rule in predicates(criteria, today):
        yield rule.facet_name or rule.text or "其他硬条件", token
    if any(residence_groups(criteria)):
        yield "所在地", "residence"
    for rule in _independent(criteria):
        if rule.acceptance_options:
            if rule.operator != "all" or len(rule.acceptance_options) != 1:
                continue
            pattern = dict(rule.acceptance_options[0] or ())
            if pattern.keys() - {"travel", "travel_days"} or not pattern.get("travel"):
                continue
            if (days := pattern.get("travel_days")) is None:
                yield "出差", "travel"
            elif isinstance(days, int) and 1 <= days <= 31:
                yield "出差", {"range": {"gate_travel_days": {"lt": days}}}
        elif rule.kind == "candidate_stage":
            subject = rule.subject.removeprefix("暂不接受").removeprefix("不接受")
            if subject in _STAGES and rule.subject in (
                "不接受" + subject,
                "暂不接受" + subject,
            ):
                key = _STAGES[subject]
                yield (
                    subject,
                    {"range": {f"gate_{key}_from": {"gt": today.isoformat()}}},
                )
        elif rule.kind == "degree" and rule.facet_code in (None, "BASIC.EDU_LEVEL"):
            if key := _DEGREES.get(norm(rule.subject)):
                yield "学历", key
        elif (
            rule.kind == "years"
            and rule.facet_code in (None, "BASIC.WORK_MONTHS")
            and not rule.max_soft
            and rule.subject in {"工作经验", "总工龄"}
        ):
            months = rule.months_threshold
            if months is None and rule.years is not None:
                months = rule.years * 12
            if months is not None:
                yield "工作年限", "months"
                op, value = (
                    ("gt", floor(months)) if rule.maximum else ("lt", ceil(months))
                )
                yield "工作年限", months_conflict("gate_months", op, value, today)
        elif rule.kind == "current_location":
            yield "所在地", "residence"
            if len(rule.ref or "") == 6 and rule.ref.isdigit():
                yield (
                    "所在地",
                    {
                        "bool": {
                            "filter": [{"exists": {"field": "gate_regions"}}],
                            "must_not": [{"term": {"gate_regions": rule.ref}}],
                        }
                    },
                )


def _versioned(denials):
    tokens = {item for item in denials if isinstance(item, str)}
    queries = [item for item in denials if isinstance(item, dict)]
    if tokens:
        queries.append({"terms": {"gate_denials": sorted(tokens)}})
    if not queries:
        return []
    return [
        {
            "bool": {
                "filter": [{"term": {"gate_version": GATE_VERSION}}],
                "should": queries,
                "minimum_should_match": 1,
            }
        }
    ]


def degree_conflicts(criteria):
    """A coarse level can disprove a higher minimum without proving its own."""
    return _versioned(
        [
            f"gap_degree_{minimum}"
            for rule in _independent(criteria)
            for field, op, minimum in basic_bounds(rule)
            if field == "education_level" and op == "lt"
        ]
    )


def reject_queries(criteria, today: date, *, reasons=None) -> list[dict]:
    """Keep the compact ES must_not query and use the same gates for statistics."""
    denials = list(_denials(criteria, today))
    if reasons is not None:
        grouped = {}
        for label, item in denials:
            grouped.setdefault(label, []).append(item)
        for label, items in grouped.items():
            reasons.setdefault(label, []).extend(_versioned(items))
    return _versioned([item for _, item in denials])
