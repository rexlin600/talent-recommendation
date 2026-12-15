"""Qualification and ordering rules shared by window creation and live reads."""

from collections.abc import Iterable

from app.common.enums.recommendation_enums import RecommendationDecision
from app.schemas.recommendation.fit import RequirementResult
from app.schemas.recommendation.workspace import (
    RecommendationCriteria,
    RecommendationCriterion,
)
from app.services.job.portrait.basic_requirements import basic_requirements
from app.services.job.portrait.rules import (
    is_recommendation_condition,
    published_hard_requirement,
    selection_rows,
)
from app.services.recommendation.job_fit import (
    Criterion,
    has_source_evidence,
    portrait_criteria,
)
from app.services.recommendation.relevance import occupational_rank
from app.services.recommendation.rule_policy import policy_for


def expected_hard_ids(requirements) -> set[str]:
    return {
        str(row["id"])
        for row in selection_rows(requirements)
        if published_hard_requirement(row)
    }


def recommendation_criteria(
    requirements, *, expansions=None, header=None
) -> list[Criterion]:
    return list(
        portrait_criteria(
            (row for row in requirements if is_recommendation_condition(row)),
            expansions,
            enforce_published_hard=True,
        )
    )


def _contributes_to_ranking(rule: Criterion | RequirementResult) -> bool:
    return (
        rule.use_rank is not False
        and rule.tier in {"preferred", "tag"}
        and rule.use not in {"opportunity", "review"}
    )


def has_effective_criteria(criteria: Iterable[Criterion]) -> bool:
    return any(rule.required or _contributes_to_ranking(rule) for rule in criteria)


def summarize_criteria(
    criteria: Iterable[Criterion], occupational_target=None, *, requirements=None
) -> RecommendationCriteria:
    if requirements is not None:
        requirements = list(requirements)
    by_id = {str(row.get("id")): row for row in requirements or ()}
    summary = RecommendationCriteria(
        hard=[],
        preferred=[],
        bonus=[],
        occupational_target=occupational_target or {},
        basic_requirements=basic_requirements(requirements),
    )
    for rule in criteria:
        if rule.required:
            tier, labels = "hard", summary.hard
        elif not _contributes_to_ranking(rule):
            continue
        elif rule.tier == "preferred":
            tier, labels = "preferred", summary.preferred
        else:
            tier, labels = "tag", summary.bonus
        labels.append(rule.text)
        row = by_id.get(rule.requirement_id, {})
        summary.rules.append(
            RecommendationCriterion(
                requirement_id=rule.requirement_id,
                text=rule.text,
                tier=tier,
                project_requirement=bool(row.get("project_requirement")),
                review_reason=row.get("review_reason"),
                policy=policy_for(rule) if rule.required else None,
            )
        )
    return summary


def _qualifies(state, evidence, allow_unknown):
    if state == "unknown" and allow_unknown is True:
        return True
    return state == "supported" and has_source_evidence(evidence)


def qualification_decision(
    results: Iterable[RequirementResult], expected_ids: Iterable[str] = ()
) -> RecommendationDecision:
    """Reject known gaps and require proof for hard conditions unless unknown is allowed."""
    hard = [result for result in results if result.required]
    if any(
        result.state == "gap" and has_source_evidence(result.evidence)
        for result in hard
    ):
        return RecommendationDecision.EXCLUDED
    if any(
        not _qualifies(result.state, result.evidence, result.allow_unknown)
        for result in hard
    ) or not set(expected_ids).issubset(result.requirement_id for result in hard):
        return RecommendationDecision.UNKNOWN
    return RecommendationDecision.ELIGIBLE


def cached_qualification_is_supported(
    detail, expected_ids: set[str], *, allowed_unknown=()
) -> bool:
    # A stale or incomplete evaluation must never become a live seat merely
    # because its stored decision says eligible. Old history is separate.
    if not isinstance(detail, dict) or not isinstance(detail.get("requirements"), list):
        return False
    hard_ids = set()
    for result in detail["requirements"]:
        if not isinstance(result, dict):
            return False
        identifier = result.get("requirementId") or result.get("requirement_id")
        required = result.get("required") is True
        if required or identifier in expected_ids:
            if not (
                required
                and _qualifies(
                    result.get("state"),
                    result.get("evidence"),
                    identifier in allowed_unknown
                    and result.get("allowUnknown", result.get("allow_unknown")),
                )
            ):
                return False
            hard_ids.add(identifier)
    return expected_ids.issubset(hard_ids)


def ranking_hits(
    results: Iterable[RequirementResult],
) -> tuple[list[RequirementResult], list[int], list[int]]:
    """Count a supported experience group once at its highest priority."""
    ranked = [
        item for item in results if not item.required and _contributes_to_ranking(item)
    ]
    incomplete_groups = {
        (item.tier, item.experience_group)
        for item in ranked
        if item.experience_group
        and (item.state != "supported" or not has_source_evidence(item.evidence))
    }
    verified = [
        item
        for item in ranked
        if item.state == "supported"
        and has_source_evidence(item.evidence)
        and (item.tier, item.experience_group) not in incomplete_groups
    ]
    group_priorities = {}
    hits = {"preferred": [0, 0, 0], "tag": [0, 0, 0]}
    for item in verified:
        if item.experience_group:
            key = item.tier, item.experience_group
            group_priorities[key] = max(group_priorities.get(key, 0), item.priority)
        else:
            hits[item.tier][3 - item.priority] += 1
    for (tier, _), priority in group_priorities.items():
        hits[tier][3 - priority] += 1
    return verified, hits["preferred"], hits["tag"]


def city_rank(results, opportunity=None):
    """Rank a confirmed local intent only after residence itself was proven.

    Only the selected compatible intent may support this tie-break. Never
    borrow the city from an excluded, conflicting or unrelated option.
    """
    if (
        opportunity is None
        or opportunity.status != "aligned"
        or "地点" not in opportunity.fields
        or opportunity.source is None
    ):
        return 2
    return best_city_rank(results)


def best_city_rank(results):
    """Before evaluating intents, improvement is possible only with residence proof."""
    for row in results:
        if not row.required or row.state != "supported":
            continue
        terms = row.terms or (row,)
        if any(
            term.facet_code == "BASIC.LOCATION"
            and term.state == "supported"
            and has_source_evidence(term.evidence)
            for term in terms
        ):
            return 0
    return 2


def rank_prefix(occupational_hits, preferred, bonus, city=2):
    """Exact leading keys shared by the full sort and the ES top-k bound."""
    return _prefix(occupational_rank(occupational_hits or {}), preferred, bonus, city)


def _prefix(occupational, preferred, bonus, city):
    return (-occupational[0], -occupational[2], city, -sum(preferred), -sum(bonus))


def match_order(row):
    """Only compare preferences within the same grade and same-episode strength."""
    detail = row["score_detail"] or {}
    intent = {"aligned": 0, "unknown": 1, "different": 2}.get(
        detail.get("intent_status"), 1
    )
    preferred = detail.get("preferred_hits", detail.get("priority_hits", (0, 0, 0)))
    bonus = detail.get("tag_hits", (0, 0, 0))
    hits = detail.get("occupational_hits", {})
    occupational = occupational_rank(hits)
    return (
        *_prefix(occupational, preferred, bonus, detail.get("city_rank", 2)),
        tuple(-count for count in preferred),
        tuple(-count for count in bonus),
        tuple(-value for value in occupational),
        intent,
        -row.get("recall_score", 0),
        row["talent_id"],
    )
