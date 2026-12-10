"""Qualification and ordering rules shared by window creation and live reads."""

from collections.abc import Iterable

from app.common.enums.recommendation_enums import RecommendationDecision
from app.schemas.portrait_fit import RequirementResult
from app.services.talent.job_fit import (
    Criterion,
    catalog_criteria,
    published_hard_requirement,
)


def expected_hard_ids(requirements) -> set[str]:
    return {str(row["id"]) for row in requirements if published_hard_requirement(row)}


def recommendation_criteria(
    header, requirements, *, expansions=None
) -> list[Criterion]:
    return list(
        catalog_criteria(
            header,
            requirements,
            expansions=expansions,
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


def qualification_decision(
    results: Iterable[RequirementResult], expected_ids: Iterable[str] = ()
) -> RecommendationDecision:
    """Retain gap/insufficient evidence as an internal diagnostic distinction."""
    hard = [result for result in results if result.required]
    if any(result.state == "gap" and result.evidence for result in hard):
        return RecommendationDecision.EXCLUDED
    if any(
        result.state != "supported" or not result.evidence for result in hard
    ) or not set(expected_ids).issubset(result.requirement_id for result in hard):
        return RecommendationDecision.UNKNOWN
    return RecommendationDecision.ELIGIBLE


def cached_qualification_is_supported(detail, expected_ids: set[str]) -> bool:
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
                and result.get("state") == "supported"
                and result.get("evidence")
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
        if item.experience_group and (item.state != "supported" or not item.evidence)
    }
    verified = [
        item
        for item in ranked
        if item.state == "supported"
        and item.evidence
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


def match_order(row):
    """Break ties by priority, bonus hits, intent, and finally stable talent ID."""
    detail = row["score_detail"] or {}
    intent = {"aligned": 0, "unknown": 1, "different": 2}.get(
        detail.get("intent_status"), 1
    )
    preferred = detail.get("preferred_hits", detail.get("priority_hits", (0, 0, 0)))
    return (
        -sum(preferred),
        tuple(-count for count in preferred),
        tuple(-count for count in detail.get("tag_hits", (0, 0, 0))),
        intent,
        row["talent_id"],
    )
