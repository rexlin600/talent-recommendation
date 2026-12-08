"""Prepare one evidence-backed option for each recorded job intent."""

import re

from app.common.util.credential_privacy import mask_credential_identifiers
from app.services.talent.profile_dimensions import (
    INTENT_ACCEPTANCE_LABELS,
    intent_detail,
)

_SOURCE = "resume_intent"
_SALARY_CLAUSE = re.compile(r"[()（），,；;。]\s*")
_FLEXIBLE_SALARY = re.compile(
    r"(?:(?:薪资|薪酬|待遇)\s*[：:]?\s*)?(?:面议|可面议|可议|可协商|可商议|可谈|不限)"
)


def _fields(**values):
    return {
        key: value
        for key, value in values.items()
        if value is not None
        and value != {}
        and (not isinstance(value, str) or value.strip())
    }


def _amount(value):
    return str(value) if value is not None else None


def _salary(row):
    text = row.get("salary_text")
    flexible = text and any(
        _FLEXIBLE_SALARY.fullmatch(clause.strip())
        for clause in _SALARY_CLAUSE.split(text)
    )
    return _fields(
        text=text,
        min=_amount(row.get("salary_min")),
        max=_amount(row.get("salary_max")),
        currency=row.get("salary_currency"),
        period=row.get("salary_period"),
        months=row.get("salary_months"),
        flexible=True if flexible else None,
    )


def _option(row):
    return _fields(
        role=_fields(
            name=row.get("expected_title"),
            conceptCode=row.get("expected_position_concept_code"),
        ),
        function=_fields(
            name=row.get("expected_function"),
            conceptCode=row.get("expected_function_concept_code"),
        ),
        location=_fields(
            name=row.get("expected_city"),
            raw=row.get("expected_city_raw"),
            code=row.get("expected_city_code"),
        ),
        industry=_fields(
            name=row.get("expected_industry"),
            conceptCode=row.get("expected_industry_concept_code"),
        ),
        salary=_salary(row),
        noticePeriodDays=row.get("notice_period_days"),
        workType=row.get("expected_job_type"),
        preferenceNote=_optional_text(row.get("preference_note")),
        workArrangement=_optional_text(row.get("work_arrangement")),
        availableOn=row.get("available_on"),
        nightShiftAcceptance=row.get("night_shift_acceptance"),
        preference=row.get("preference"),
        rotatingShiftAcceptance=row.get("rotating_shift_acceptance"),
        travelAcceptance=row.get("travel_acceptance"),
        onSiteAssignmentAcceptance=row.get("on_site_assignment_acceptance"),
        maxTravelDaysPerMonth=row.get("max_travel_days_per_month"),
    )


def _optional_text(value):
    return mask_credential_identifiers(value, mask_bare=False) if value else None


def _source(row, revision):
    # Frozen source text has passed contact masking. Cite a single recorded field.
    snippet = next(
        (
            _optional_text(row[key].strip())[:500]
            for key in (
                "preference_note",
                "work_arrangement",
                "expected_title",
                "expected_city_raw",
                "salary_text",
                "expected_industry",
                "expected_function",
            )
            if row.get(key) and row[key].strip()
        ),
        None,
    )
    if snippet is None and any(
        row.get(key) is not None
        for key in (*INTENT_ACCEPTANCE_LABELS, "max_travel_days_per_month")
    ):
        snippet = (_optional_text(intent_detail(row)) or "")[:500] or None
    return _fields(
        resumeId=str(row["resume_id"]),
        revision=revision,
        sourceType=_SOURCE,
        recordId=str(row["id"]),
        snippet=snippet,
    )


def intent_facts(frozen: dict) -> list[dict]:
    """Keep each primary résumé option intact with its original evidence."""
    primary = frozen["primary_resume_id"]
    revision = next(
        (
            source["revision"]
            for source in frozen.get("sources", ())
            if source["resume_id"] == primary
        ),
        None,
    )
    if revision is None:
        return []

    options = []
    for row in frozen["facts"].get(_SOURCE, ()):
        if row["resume_id"] != primary or not (option := _option(row)):
            continue
        # The database default 0 does not identify an explicitly ranked option.
        if row.get("is_primary") == 1:
            option["isPrimary"] = True
        if reported := row.get("reported_on"):
            option["reportedOn"] = reported
        option["source"] = _source(row, revision)
        options.append(option)
    return options
