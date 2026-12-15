"""Assess a published job's opportunity against a single candidate intent option."""

from dataclasses import dataclass
from datetime import timedelta
from decimal import Decimal

from app.common.enums.job_enums import WorkMode
from app.common.facets import aggregate_verdict
from app.common.util.region_util import regions_agree
from app.common.util.residence_util import (
    named_residence,
    residence_key,
    same_residence_name,
)
from app.schemas.recommendation.fit import RequirementResult
from app.schemas.talent.occupational_facts import OccupationalSource
from app.schemas.talent.profile import ProfileEvidence
from app.services.job.portrait.rules import (
    OPPORTUNITY_FIELDS,
    calibrated_opportunity,
    normalized_label,
    opportunity_values,
    work_pattern_values,
)

_NAMES = {
    "work_city": "地点",
    "employment_type": "用工类型",
    "work_mode": "办公方式",
    "availability": "到岗日期",
    "salary": "薪资",
    "work_schedule": "班次",
    "travel": "出差与驻场",
}
_ARRANGEMENTS = {
    "现场": WorkMode.ON_SITE,
    "现场办公": WorkMode.ON_SITE,
    "到岗办公": WorkMode.ON_SITE,
    "坐班": WorkMode.ON_SITE,
    "混合": WorkMode.HYBRID,
    "混合办公": WorkMode.HYBRID,
    "远程": WorkMode.REMOTE,
    "远程办公": WorkMode.REMOTE,
}
_MODE_NAMES = {
    WorkMode.ON_SITE: "现场",
    WorkMode.HYBRID: "混合",
    WorkMode.REMOTE: "远程",
}
_EMPLOYMENT = {1: "全职", 2: "兼职", 3: "实习", 4: "合同用工"}
_PERIODS = {1: "月", 2: "年", 3: "日", 4: "小时"}


@dataclass(slots=True)
class OpportunityAssessment:
    status: str
    fields: list[str]
    source: OccupationalSource | None
    results: list[RequirementResult]


def _salary_check(intent, supply, job_salary_months):
    low, high, currency, period = supply
    salary = intent.salary
    if not salary or salary.flexible or not salary.currency or not salary.period:
        return None, None
    if currency != salary.currency or not period:
        return None, None
    low = Decimal(str(low)) if low is not None else None
    high = Decimal(str(high)) if high is not None else None
    target_low, target_high = salary.min, salary.max
    if period != salary.period:
        if (period, salary.period) == (2, 1) and salary.months:
            target_low = target_low * salary.months if target_low is not None else None
            target_high = (
                target_high * salary.months if target_high is not None else None
            )
        elif (period, salary.period) == (1, 2) and job_salary_months:
            low = low * job_salary_months if low is not None else None
            high = high * job_salary_months if high is not None else None
        else:
            return None, None
    if (
        period == salary.period == 1
        and salary.months
        and salary.months != job_salary_months
    ):
        if not job_salary_months:
            return None, None
        low = low * job_salary_months if low is not None else None
        high = high * job_salary_months if high is not None else None
        target_low = target_low * salary.months if target_low is not None else None
        target_high = target_high * salary.months if target_high is not None else None
    if (target_low is not None and high is not None and target_low > high) or (
        target_high is not None and low is not None and target_high < low
    ):
        matches = False
    elif None not in (target_low, target_high, low, high):
        matches = True
    else:
        return None, None
    bounds = "–".join(
        str(value) for value in (salary.min, salary.max) if value is not None
    )
    return (
        matches,
        f"记录的期望薪资为 {bounds} {salary.currency}/{_PERIODS[salary.period]}",
    )


def _pattern_check(intent, supply):
    declarations = {
        "night_shift": (intent.night_shift_acceptance, "夜班"),
        "rotating_shift": (intent.rotating_shift_acceptance, "轮班"),
        "travel": (intent.travel_acceptance, "出差"),
        "assignment": (intent.on_site_assignment_acceptance, "驻场"),
    }
    checks = [declarations[name] for name in supply if name in declarations]
    statements = [
        f"{'接受' if value else '不接受'}{name}"
        for value, name in checks
        if value is not None
    ]
    outcomes = {
        value
        for value, label in checks
        if not (
            label == "出差"
            and value is None
            and intent.max_travel_days_per_month is not None
        )
    }
    if "travel" in supply and intent.max_travel_days_per_month is not None:
        days = intent.max_travel_days_per_month
        outcomes.add(days >= supply.get("travel_days", 1))
        statements.append(f"每月最多可出差 {days} 天")
    elif "travel_days" in supply:
        outcomes.add(None)
    aligned = False if False in outcomes else True if outcomes == {True} else None
    return aligned, "、".join(statements) or None


def _check(kind, intent, supply, header, as_of):
    if kind == "work_city":
        region = intent.location
        if (
            region
            and region.code
            and supply[0]
            and header.get("work_mode") != WorkMode.REMOTE
        ):
            # The vacancy specifies the required precision. A district can
            # prove its city, but a province cannot prove a particular city.
            return regions_agree(
                supply[0], region.code
            ), f"记录的期望地点为 {region.name or region.raw or region.code}"
    elif kind == "employment_type":
        if intent.work_type == 4 and supply[0] in _EMPLOYMENT:
            return True, "候选人已注明用工类型不限"
        if intent.work_type in _EMPLOYMENT and supply[0] in _EMPLOYMENT:
            return intent.work_type == supply[
                0
            ], f"记录的期望用工类型为 {_EMPLOYMENT[intent.work_type]}"
    elif kind == "work_mode":
        mode = _ARRANGEMENTS.get(normalized_label(intent.work_arrangement or ""))
        if mode and supply[0] in _MODE_NAMES:
            return mode == supply[0], f"记录的期望办公方式为 {_MODE_NAMES[mode]}"
    elif kind == "availability":
        start_on = supply[0]
        available_from = intent.available_on
        if available_from is None and intent.notice_period_days is not None:
            available_from = as_of + timedelta(days=intent.notice_period_days)
        if start_on and available_from and min(start_on, available_from) >= as_of:
            return (
                available_from <= start_on,
                f"记录的最早可到岗日为 {available_from:%Y-%m-%d}",
            )
    elif kind == "salary":
        return _salary_check(intent, supply, header.get("salary_months"))
    elif kind in {"work_schedule", "travel"}:
        return _pattern_check(intent, supply)
    return None, None


def _choice_checks(intent, offerings, header, as_of):
    tests = {}
    for name, own, provided in (
        ("岗位", intent.role, header.get("title_concept_code")),
        ("行业", intent.industry, header.get("industry_concept_code")),
    ):
        if own and own.concept_code and provided:
            tests[name] = own.concept_code == provided
    checks = [
        _check(kind, intent, supply, header, as_of) for _, kind, supply in offerings
    ]
    # Some jobs list more than one acceptable value for an opportunity field.
    for kind, name in _NAMES.items():
        values = [
            result[0]
            for (_, offered_kind, _), result in zip(offerings, checks, strict=True)
            if kind == offered_kind
        ]
        if True in values:
            tests[name] = True
        elif values and all(value is False for value in values):
            tests[name] = False
    return tests, checks


def _result(row, kind, intent, match, recorded):
    name = _NAMES[kind]
    proof = []
    if recorded and intent:
        source = intent.source
        proof.append(
            ProfileEvidence(
                resume_id=source.resume_id,
                revision=source.revision,
                source_type=source.source_type,
                record_id=source.record_id,
                snippet=recorded,
            )
        )
    state = "unknown" if match is None else "supported" if match else "gap"
    observation = {
        "unknown": f"当前求职意向中的{name}资料不足。",
        "supported": f"{recorded}，与岗位安排兼容。",
        "gap": f"{recorded}，与岗位安排存在差异。",
    }[state]
    return RequirementResult(
        requirement_id=str(row["id"]) if row.get("id") is not None else None,
        term_id=str(row["term_id"]) if row.get("term_id") is not None else None,
        facet_code=row.get("facet_code"),
        facet_name=row.get("facet_name"),
        requirement=row["label"],
        required=False,
        tier="tag",
        use="opportunity",
        priority=row.get("priority", 2),
        state=state,
        observation=observation,
        evidence=proof,
        job_evidence=row.get("evidence", []),
    )


def _published_offerings(conditions):
    for row in conditions:
        if not row.get("enabled", True) or row.get("use") != "opportunity":
            continue
        if row["kind"] == "work_schedule":
            if pattern := work_pattern_values(row):
                kind = (
                    "travel"
                    if pattern.keys() & {"travel", "assignment"}
                    else "work_schedule"
                )
                yield row, kind, pattern
        elif row["kind"] in OPPORTUNITY_FIELDS:
            yield row, row["kind"], opportunity_values(row)


def _intent_dimensions(intent):
    fields = {
        "岗位": intent.role,
        "职能": intent.function,
        "行业": intent.industry,
        "地点": intent.location,
        "用工类型": None if intent.work_type == 4 else intent.work_type,
        "办公方式": intent.work_arrangement,
        "到岗日期": intent.available_on
        if intent.available_on
        else intent.notice_period_days,
        "薪资": intent.salary,
    }
    return {name for name, value in fields.items() if value is not None}


def _acceptance_applies(intent, header, as_of):
    """An answer tied to a different job/location cannot decide this vacancy."""
    if intent.preference == "excluded" or (
        intent.reported_on and intent.reported_on > as_of
    ):
        return False
    dimensions = _intent_dimensions(intent)
    if not dimensions:
        return True
    offerings = [
        (None, kind, tuple(header.get(field) for field in fields))
        for kind, fields in OPPORTUNITY_FIELDS.items()
    ]
    checks, _ = _choice_checks(intent, offerings, header, as_of)
    # This only scopes an explicit travel/shift answer. It cannot prove residence.
    if (
        "地点" not in checks
        and intent.location
        and (city := header.get("work_city"))
        and (not intent.location.code or not header.get("work_city_code"))
    ):
        checks["地点"] = named_residence(city) and residence_key(city) == residence_key(
            intent.location.raw or intent.location.name
        )
    for name, concept, target in (
        ("岗位", intent.role, header.get("title")),
        ("行业", intent.industry, header.get("industry_name")),
    ):
        if name not in checks and concept and concept.name and target:
            checks[name] = normalized_label(concept.name) == normalized_label(target)
    return all(checks.get(name) is True for name in dimensions)


def expected_city_evidence(rule, intents, as_of):
    """A declared destination may match any current, non-excluded intent."""
    conflicts = []
    for intent in intents:
        location = intent.location
        if (
            not location
            or intent.preference == "excluded"
            or intent.reported_on
            and intent.reported_on > as_of
        ):
            continue
        label = location.raw or location.name or location.code
        if rule.ref and location.code:
            matches = regions_agree(rule.ref, location.code)
        elif label and same_residence_name(rule.subject, label):
            matches = True
        else:
            matches = None
        if matches is None:
            continue
        note = f"期望城市 · {label}"
        proof = ProfileEvidence(
            **intent.source.model_dump(exclude={"snippet"}), snippet=note[:500]
        )
        if matches:
            return "supported", note, [proof]
        conflicts.append(proof)
    if conflicts:
        return "gap", "已记录的期望城市与要求不符", conflicts
    return "unknown", "缺少可核对的期望城市", []


def work_acceptance_evidence(operator, options, intents, header, as_of):
    """Compare an entire AND/OR clause within each applicable declared intent."""
    findings = []
    for intent in intents:
        if not _acceptance_applies(intent, header, as_of):
            continue
        checks = []
        for option in options:
            pattern = dict(option or ())
            unresolved = pattern.pop("unresolved", False)
            if (
                "travel" in pattern
                and intent.travel_acceptance is not None
                and intent.max_travel_days_per_month is not None
                and intent.travel_acceptance != (intent.max_travel_days_per_month > 0)
            ):
                checks.append((None, "出差意愿与可出差天数互相矛盾"))
                continue
            accepted, note = (
                _pattern_check(intent, pattern) if pattern else (None, None)
            )
            # A blanket refusal covers the narrower arrangement. A generic
            # willingness to travel cannot prove a stated location or frequency.
            checks.append((None if unresolved and accepted else accepted, note))
        verdict = aggregate_verdict(
            [
                {True: "MET", False: "UNMET", None: "UNKNOWN"}[status]
                for status, _ in checks
            ],
            operator=operator.upper(),
        )
        notes = [note for _, note in checks if note]
        if notes:
            recorded = "、".join(dict.fromkeys(notes))[:500]
            proof = ProfileEvidence(
                **intent.source.model_dump(exclude={"snippet"}), snippet=recorded
            )
            findings.append((verdict, proof))
    outcomes = {status for status, _ in findings}
    evidence = [proof for _, proof in findings]
    if outcomes == {"MET"}:
        return "supported", evidence[0].snippet, evidence
    if outcomes == {"UNMET"}:
        return "gap", evidence[0].snippet, evidence
    if outcomes == {"PARTIAL"}:
        return "partial", "已确认部分安排，仍缺同一意向中其余要求的答复。", evidence
    if outcomes:
        return (
            "unknown",
            "现有安排声明不一致或未覆盖岗位的全部限定，请本人确认。",
            evidence,
        )
    return "unknown", "缺少本人针对该岗位安排的明确答复。", []


def assess_opportunities(portrait, header, conditions, as_of):
    """Return one intent option's results, without combining disjoint options."""
    if conditions is None:
        offerings = [
            (None, kind, tuple(header.get(field) for field in fields))
            for kind, fields in OPPORTUNITY_FIELDS.items()
        ]
    else:
        header = calibrated_opportunity(header, conditions)
        offerings = list(_published_offerings(conditions))

    facts = portrait.occupational_facts
    choices, refusals = [], []
    for intent in facts.job_intent_options if facts else ():
        if intent.reported_on and intent.reported_on > as_of:
            continue
        tests, checks = _choice_checks(intent, offerings, header, as_of)
        aligned = [name for name, value in tests.items() if value]
        conflicts = [name for name, value in tests.items() if not value]
        if intent.preference == "excluded":
            dimensions = _intent_dimensions(intent)
            if dimensions and dimensions.issubset(aligned):
                refusals.append((intent, sorted(dimensions), checks))
            continue
        choices.append((intent, aligned, conflicts, checks))

    compatible = [choice for choice in choices if choice[1] and not choice[2]]
    if refusals:
        intent, fields, checks = max(refusals, key=lambda choice: len(choice[1]))
        checks = [
            (False, "候选人已明确排除此意向")
            if match and _NAMES[kind] in fields
            else (None, None)
            for (_, kind, _), (match, _) in zip(offerings, checks, strict=True)
        ]
        status = "different"
    elif compatible:
        intent, fields, _, checks = max(
            compatible,
            key=lambda choice: (
                choice[0].preference == "preferred",
                choice[0].is_primary is True,
                len(choice[1]),
            ),
        )
        status = "aligned"
    elif choices and all(choice[2] for choice in choices):
        intent, _, fields, checks = min(
            choices, key=lambda choice: (len(choice[2]), -len(choice[1]))
        )
        status = "different"
    else:
        intent, _, _, checks = next(
            (choice for choice in choices if not choice[2]),
            (None, [], [], [(None, None)] * len(offerings)),
        )
        fields, status = [], "unknown"
    return OpportunityAssessment(
        status,
        fields,
        intent.source if intent and status != "unknown" else None,
        [
            _result(row, kind, intent, match, recorded)
            for (row, kind, _), (match, recorded) in zip(offerings, checks, strict=True)
            if row is not None
        ],
    )
