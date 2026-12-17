"""Admission policies are derived from compiled predicates, never free text."""

from app.schemas.job.portrait import QualificationPolicy
from app.services.job.portrait.executable import is_current_occupation_exclusion

_STAGES = frozenset(
    prefix + stage
    for prefix in ("不接受", "暂不接受")
    for stage in ("实习生", "应届生", "在校生")
)


def is_exclusion(rule):
    # A malformed group, a desired stage or a duration restriction must not
    # inherit permission to pass with missing evidence.
    if (
        rule.options
        or rule.experience_group
        or rule.same_experience
        or rule.acceptance_options
        or rule.recency_months
        or rule.needs_duration
        or rule.level
    ):
        return False
    return (
        rule.kind == "candidate_stage"
        and rule.subject in _STAGES
        or rule.kind in {"major_exclusion", "experience_exclusion"}
        and bool(rule.subject)
    )


def city_choice(rule):
    """An indivisible two-source location predicate, never a mixed business OR."""
    return (
        rule.required
        and rule.kind == "group"
        and rule.operator == "any"
        and not rule.same_experience
        and not rule.experience_group
        and not rule.recency_months
        and not rule.acceptance_options
        and {t.kind for t in rule.options} == {"current_location", "expected_city"}
        and all(not t.options and not t.recency_months for t in rule.options)
    )


def permits_unknown(rule):
    return rule.required and (rule.demographic is not None or is_exclusion(rule))


def total_work_range(rule):
    """Only plain total-tenure bounds may use an unconfirmed continuation."""
    if (
        rule.experience_group
        or rule.same_experience
        or rule.recency_months
        or rule.acceptance_options
        or rule.demographic
        or rule.check
    ):
        return False
    if rule.options:
        return rule.operator == "all" and all(
            not t.options and total_work_range(t) for t in rule.options
        )
    return (
        rule.kind == "years"
        and rule.facet_code in (None, "BASIC.WORK_MONTHS")
        and rule.subject in {"工作经验", "总工龄"}
        and (rule.months_threshold is not None or rule.years is not None)
    )


def _executable(rule):
    if rule.kind in {"review", "unrecognized"}:
        return False
    if not rule.options:
        return rule.kind not in {"unresolved", "group"}
    checks = (_executable(t) for t in rule.options)
    return all(checks) if rule.operator == "all" else any(checks)


def policy_for(rule):
    terms = rule.options or (rule,)
    executable = _executable(rule)
    check = getattr(rule, "check", None)
    if check:
        executable = check.automatic
    same = rule.same_experience or rule.experience_group
    if is_exclusion(rule):
        operator = "exclude"
    elif any(t.level for t in terms):
        operator = "minimum_level"
    elif rule.kind in {"age_declaration", "years", "degree"} or all(
        t.kind == "years" for t in terms
    ):
        operator = "range"
    else:
        operator = "require"
    if any(t.recency_months for t in terms) or rule.recency_months:
        scope = "recent"
    elif all(
        t.demographic
        or is_current_occupation_exclusion(t)
        or t.kind
        in {
            "candidate_stage",
            "expected_city",
            "current_location",
            "work_schedule",
            "certificate",
        }
        for t in terms
    ):
        scope = "current"
    else:
        scope = "history"
    mode = (
        "same_experience"
        if same
        else ("knowledge" if any(t.ref or t.expansions for t in terms) else "exact")
    )
    return QualificationPolicy(
        verification=check.mode
        if check
        else ("automatic" if executable else "unsupported"),
        guidance=check.guidance if check else None,
        operator=operator,
        unknown_policy=(
            "allow"
            if executable and permits_unknown(rule)
            else "verify_ongoing"
            if executable and total_work_range(rule)
            else "require_proof"
        ),
        evidence_scope=scope,
        match_mode=(
            "knowledge"
            if check and check.key in {"public", "admission", "employer"}
            else "same_experience"
            if check
            and check.key
            in {
                "duration",
                "alternative",
                "design",
                "construction",
                "pharmacy",
                "principal",
                "operations",
            }
            else mode
        ),
        executable=executable,
    )


def unknown_ids(criteria):
    """Allow cached unknowns only for rules that still grant the exception."""
    return {
        r.requirement_id
        for r in criteria
        if r.requirement_id
        and (permits_unknown(r) or (r.required and total_work_range(r)))
    }
