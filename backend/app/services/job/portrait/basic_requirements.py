"""Basic requirements shared by the job portrait and recommendation workspace."""

from app.common.util.work_pattern_util import work_acceptance_options
from app.schemas.job.portrait import (
    JobBasicRequirement,
    JobBasicRequirementEntry,
    canonical_portrait_tier,
)
from app.services.job.portrait.declarations import (
    contains_review_declaration,
    demographic_requirement,
)
from app.services.job.portrait.rules import (
    is_recommendation_condition,
    is_work_acceptance,
    published_hard_requirement,
    selection_rows,
    term_label,
    unrestricted_condition,
)

_BASIC_KINDS = {
    "gender_declaration": "gender",
    "age_declaration": "age",
    "education": "education",
    "work_years": "work_years",
    "expected_city": "expected_city",
    "current_location": "current_location",
    "work_schedule": "travel",
}
_TIER_ORDER = {"hard": 0, "preferred": 1, "tag": 2}
_PROFICIENCY = {1: "了解", 2: "掌握", 3: "熟练", 4: "精通", 5: "专家"}


def basic_requirements(rows) -> list[JobBasicRequirement]:
    # An unpublished portrait cannot tell us that the employer has no limits.
    if rows is None:
        return []
    facts = {kind: JobBasicRequirement(kind=kind) for kind in _BASIC_KINDS.values()}
    for row in selection_rows(rows):
        adjusted = bool(row.get("adjustment"))
        if (
            not row.get("enabled", True)
            or row.get("basis") != "explicit"
            and not adjusted
        ):
            continue
        rule = row.get("rule")
        terms = rule["terms"] if rule else [row]
        kinds = {term["kind"] for term in terms}
        # Mixed arrangements keep their complete predicate in the general list.
        if "work_schedule" in kinds and (
            not is_work_acceptance(row)
            or not all(
                branch and "travel" in branch
                for branch in work_acceptance_options(row["label"])[1]
            )
        ):
            continue
        if not (kinds & _BASIC_KINDS.keys()) or not is_recommendation_condition(row):
            continue
        if unrestricted_condition(row):
            continue
        tier = (
            "hard"
            if demographic_requirement(row)
            else canonical_portrait_tier(row["tier"])
        )
        use = "review"
        if published_hard_requirement(row):
            use = "qualification"
        elif (
            not contains_review_declaration(row)
            and tier in {"preferred", "tag"}
            and row["use"] != "review"
            and row.get("use_rank")
        ):
            use = "ranking"
        # Keep a multi-field condition intact, including an OR across facts.
        # A duration attached to a role or industry never becomes total tenure.
        if rule:
            separator = " 或 " if rule["operator"] == "any" else " 且 "
            labels = [_fact_label(term) for term in terms]
            if (
                kinds == {"current_location", "expected_city"}
                and rule["operator"] == "any"
            ):
                labels = list(dict.fromkeys(labels))
            label = separator.join(labels)
        else:
            label = _fact_label(row)
        entry = JobBasicRequirementEntry(
            label=label,
            tier=tier,
            use=use,
            requirement_id=str(row["id"]) if row.get("id") is not None else None,
            adjusted=adjusted,
            evidence=row.get("evidence") or [],
        )
        if tier == "hard" and kinds == {"expected_city", "current_location"}:
            kinds = {"current_location"}
        for kind in kinds & _BASIC_KINDS.keys():
            facts[_BASIC_KINDS[kind]].entries.append(entry)
    for fact in facts.values():
        fact.entries.sort(
            key=lambda item: (item.use != "qualification", _TIER_ORDER[item.tier])
        )
    return [fact for fact in facts.values() if fact.kind != "travel" or fact.entries]


def _fact_label(term):
    label = (
        term["label"]
        if term.get("facet_code") == "BASIC.EDU_DEGREE"
        else term_label(term)
    )
    qualifiers = []
    if (
        term["kind"] != "work_years"
        and term.get("unit") == "year"
        and term.get("min_value")
    ):
        qualifiers.append(term_label(term | {"kind": "work_years"}))
    if recency := term.get("recency_months"):
        qualifiers.append(f"近 {recency} 个月")
    if grade := _PROFICIENCY.get(term.get("min_proficiency_code")):
        qualifiers.append(f"{grade}及以上")
    if term.get("max_soft"):
        qualifiers.append("上限可放宽")
    return f"{label}（{'，'.join(qualifiers)}）" if qualifiers else label
