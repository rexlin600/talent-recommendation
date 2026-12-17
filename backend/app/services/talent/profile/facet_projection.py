"""Project confirmed résumé facts into the edition used for job comparison."""

from dataclasses import dataclass, replace
from itertools import chain

from sqlalchemy import select, tuple_

from app.common.facets import (
    FACETS,
    OPPORTUNITY,
    QUALIFICATION,
    RANKING,
    RECALL,
)
from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.people_actions import people_actions
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.work_duration import ongoing_confirmed_ym
from app.dao.talent.profile import input_digest
from app.models.talent import talent_portrait_evidence, talent_portrait_signal
from app.schemas.talent.occupational_facts import OccupationalFacts
from app.schemas.talent.profile import (
    ProfileEvidence,
    ProfileFeature,
    ProfileFeatureGroup,
)
from app.services.talent.profile.residence import normalize_residence
from app.services.talent.profile.stage import StageFacts, stage_facts_batch

FACET_FACT = "facet_fact"
FACET_COVERAGE = "facet_coverage"
MATCH_INPUT = "match_input"
_MASK = ResumeContactMask([])

_EDUCATION = {
    "education_level": "BASIC.EDU_LEVEL",
    "degree_name": "BASIC.EDU_DEGREE",
    "major_name": "BASIC.EDU_MAJOR",
    "is_full_time": "BASIC.EDU_STUDY_MODE",
    "is_unified_admission": "BASIC.EDU_ADMISSION",
    "school_name": "BASIC.SCHOOL",
}
_INTENT = {
    "role": ("INTENT.POSITION", "position"),
    "function": ("INTENT.FUNCTION", "function"),
    "industry": ("INTENT.INDUSTRY", "industry"),
    "location": ("INTENT.CITY", "region"),
    "salary": ("INTENT.SALARY", None),
    "workType": ("INTENT.EMPLOYMENT", None),
    "workArrangement": ("INTENT.WORK_MODE", None),
}
_RELATION_FACETS = {
    "employer_industry": "INDUSTRY.EMPLOYER",
    "work_industry": "INDUSTRY.EMPLOYER",
    "direct_business": "INDUSTRY.BUSINESS",
    "customer_industry": "INDUSTRY.CUSTOMER",
    "project_context": "EXP.PROJECT",
}
_SKILL_TYPES = {
    "SKILL": "SKILL.USED",
    "TOOL": "SKILL.TOOL",
    "METHOD": "SKILL.METHOD",
    "EXPERIENCE": "EXP.EMPLOYMENT_HISTORY",
}


def _safe(value):
    return mask_credential_identifiers(_MASK.text(str(value)), mask_bare=False)


def _proof(source, field=None, snippet=None):
    return {
        "source_type": source["sourceType"],
        "source_resume_id": int(source["resumeId"]),
        "source_record_id": int(source["recordId"]),
        "source_field": field,
        "snippet": snippet if snippet is not None else source.get("snippet"),
    }


def _scope(source):
    return f"{source['resumeId']}/{source['sourceType']}/{source['recordId']}"


def _direct(
    code,
    source,
    scope_type,
    value,
    *,
    catalog=None,
    concept=None,
    field=None,
    details=None,
    method="DIRECT",
):
    scope = _scope(source)
    if isinstance(value, str):
        value = _safe(value)
    values = {
        "signal_key": input_digest(
            [FACET_FACT, code, scope, catalog, concept, value, field]
        ),
        "signal_type": FACET_FACT,
        "facet_code": code,
        "scope_type": scope_type,
        "scope_key": scope,
        "catalog_type": catalog,
        "concept_code": str(concept) if concept else None,
        "relation_type": "facet_value",
        "value_num": value if isinstance(value, int) else None,
        "value_code": str(value)[:64] if isinstance(value, (str, int)) else None,
        "details_json": {"value": value, **(details or {})},
        "method": method,
        "producer_key": method,
        "publish_status": "published",
    }
    excerpt = _safe(value)[:500] if isinstance(value, (str, int)) else None
    return values, [_proof(source, field, excerpt)]


def _rows(frozen, table):
    for row in frozen["facts"].get(table, ()):
        yield (
            row,
            {
                "sourceType": table,
                "resumeId": str(row["resume_id"]),
                "recordId": str(row["id"]),
            },
        )


def _education(frozen):
    for row, source in _rows(frozen, "resume_education"):
        context = {
            "ongoing": row.get("is_ongoing"),
            "startDate": row.get("start_date"),
            "endDate": row.get("end_date"),
            "startPrecision": row.get("start_precision"),
            "endPrecision": row.get("end_precision"),
        }
        if context["ongoing"] == 1:
            yield _direct(
                "BASIC.STAGE",
                source,
                "education",
                "在读",
                field="is_ongoing",
                details=context,
            )
        for field, facet in _EDUCATION.items():
            value = row.get(field)
            catalog, ref = {
                "major_name": ("major", row.get("major_concept_code")),
                "school_name": ("school", row.get("school_id")),
            }.get(field, (None, None))
            if value is None and ref is None:
                continue
            if field in {"is_full_time", "is_unified_admission"} and value not in (
                0,
                1,
            ):
                continue
            if field == "education_level" and value not in (1, 2, 3, 4, 5, 6):
                continue
            yield _direct(
                facet,
                source,
                "education",
                value,
                catalog=catalog,
                concept=ref,
                field=field,
                details=context,
            )


def _intents(frozen, occupation):
    regions = frozen.get("knowledge", {}).get("region_paths", {})
    for option in occupation["jobIntentOptions"]:
        source = option["source"]
        context = {
            "isPrimary": option.get("isPrimary"),
            "reportedOn": option.get("reportedOn"),
            "preference": option.get("preference"),
        }
        for field, (facet, catalog) in _INTENT.items():
            value = option.get(field)
            if value is None:
                continue
            code = (value.get("conceptCode") or value.get("code")) if catalog else None
            details = context
            if facet == "INTENT.CITY" and (display := regions.get(code)):
                details = context | {"displayName": display}
            yield _direct(
                facet,
                source,
                "intent",
                value,
                catalog=catalog,
                concept=code,
                details=details,
            )
        availability = {
            name: option[name]
            for name in ("availableOn", "noticePeriodDays")
            if name in option
        }
        if availability:
            yield _direct(
                "INTENT.AVAILABLE", source, "intent", availability, details=context
            )
        for code, fields in (
            (
                "INTENT.SCHEDULE",
                {
                    "nightShiftAcceptance": "night_shift_acceptance",
                    "rotatingShiftAcceptance": "rotating_shift_acceptance",
                },
            ),
            (
                "INTENT.TRAVEL",
                {
                    "travelAcceptance": "travel_acceptance",
                    "onSiteAssignmentAcceptance": "on_site_assignment_acceptance",
                    "maxTravelDaysPerMonth": "max_travel_days_per_month",
                },
            ),
        ):
            provided = {key: option[key] for key in fields if key in option}
            if not provided:
                continue
            values, _ = _direct(code, source, "intent", provided, details=context)
            yield values, [_proof(source, fields[field]) for field in provided]


def _skill_details(item):
    facts = item["facts"]
    if item.get("historical"):
        return {}
    return {
        k: v
        for k, v in (
            ("proficiencyCode", facts.get("proficiency_code")),
            ("monthsDisclosed", facts.get("months")),
        )
        if v
    }


def _declared_skills(frozen, items):
    """Keep declarations in narrative fields separate from personal practice."""
    for item in items:
        if item["kind"] != "skill_declared":
            continue
        evidence = item["evidence"][0]
        source = {
            "sourceType": evidence["source_type"],
            "resumeId": str(evidence["source_resume_id"]),
            "recordId": str(evidence["source_record_id"]),
        }
        ref = item.get("concept_code")
        term = frozen.get("knowledge", {}).get("skill", {}).get(ref, {})
        facet = _SKILL_TYPES.get(term.get("qualifier"), "SKILL.USED")
        values, proofs = _direct(
            facet,
            source,
            "talent",
            item["label"],
            catalog="skill",
            concept=ref,
            details={
                "relationship": "self_reported_skill",
                "historical": bool(item.get("historical")),
                **_skill_details(item),
            },
            method="RULE",
        )
        # A source row may separately disclose a grade and an action for the same skill.
        values["signal_key"] = input_digest(
            [
                FACET_FACT,
                facet,
                _scope(source),
                ref,
                item["label"],
                "self_reported_skill",
            ]
        )
        proofs[0]["snippet"] = _safe(evidence["snippet"])[:500]
        yield values, proofs


def _experiences(frozen, occupation, items):
    thresholds = {
        (item["facts"]["experience_ref"], _safe(item["label"])): _skill_details(item)
        for item in items
        if item.get("kind") == "skill_use" and item["facts"].get("experience_ref")
    }
    for row in occupation["experiences"]:
        source = row["source"]
        period = {
            key: row.get(key)
            for key in (
                "startDate",
                "endDate",
                "startPrecision",
                "endPrecision",
                "ongoing",
                "employmentType",
                "historical",
            )
        }
        if row.get("parentWork"):
            period["parentScopeKey"] = _scope(row["parentWork"])
        scope = "experience"
        if row["kind"] == "work":
            yield _direct(
                "EXP.EMPLOYMENT_HISTORY",
                source,
                scope,
                row.get("employmentType"),
                details=period,
            )
            if row.get("company") or row.get("companyId"):
                yield _direct(
                    "COMPANY.EMPLOYER",
                    source,
                    scope,
                    row.get("company"),
                    catalog="company",
                    concept=row.get("companyId"),
                    field="company_name",
                    details=period,
                )
            if nature := row.get("employerNature"):
                yield _direct(
                    "COMPANY.ATTR",
                    source,
                    scope,
                    nature,
                    catalog="company",
                    concept=row.get("companyId"),
                    field="industry_name",
                    details=period | {"origin": "resume_statement"},
                )
        elif row.get("project"):
            yield _direct(
                "EXP.PROJECT",
                source,
                scope,
                row["project"],
                field="project_name",
                details=period,
            )
        for field, code, catalog in (
            ("position", "ROLE.POSITION", "position"),
            ("function", "ROLE.FUNCTION", "function"),
        ):
            ref = row.get(f"{field}Code")
            value = row.get("functionName" if field == "function" else "position")
            if ref or value:
                yield _direct(
                    code,
                    source,
                    scope,
                    value,
                    catalog=catalog,
                    concept=ref,
                    details=period,
                )
        for claim in row["industries"]:
            code = _RELATION_FACETS.get(claim["relationship"])
            if not code:
                continue
            yield _direct(
                code,
                source,
                scope,
                claim["name"],
                catalog="industry",
                concept=claim.get("conceptCode"),
                details=period
                | {
                    "relationship": claim["relationship"],
                    "origin": claim["origin"],
                    "rawName": claim.get("rawName"),
                },
                method="RULE_LLM" if claim["origin"] == "talent_semantic" else "RULE",
            )
        for field, facet in (
            ("responsibilities", "ROLE.RESPONSIBILITY"),
            ("achievements", "EXP.ACHIEVEMENT"),
        ):
            if value := row.get(field):
                yield _direct(facet, source, scope, value, details=period)
        for item in row["skills"]:
            ref = item.get("conceptCode")
            term = frozen.get("knowledge", {}).get("skill", {}).get(ref, {})
            facet = _SKILL_TYPES.get(term.get("qualifier"), "SKILL.USED")
            values, refs = _direct(
                facet,
                source,
                scope,
                item["name"],
                catalog="skill",
                concept=ref,
                details=period
                | {"relationship": "practiced_skill"}
                | thresholds.get((_scope(source), item["name"]), {}),
                method="RULE",
            )
            refs[0]["snippet"] = item["evidence"]
            yield values, refs


def _skill_language_and_credentials(frozen, occupation):
    for row, source in _rows(frozen, "resume_skill"):
        name = row.get("skill_name")
        ref = row.get("concept_code")
        if not (name or ref):
            continue
        term = frozen.get("knowledge", {}).get("skill", {}).get(ref, {})
        kind = term.get("qualifier") or {1: "SKILL", 2: "TOOL", 3: "METHOD"}.get(
            row.get("skill_type")
        )
        facet = _SKILL_TYPES.get(kind, "SKILL.USED")
        details = {
            "relationship": "self_reported_skill",
            "proficiencyCode": (
                row.get("proficiency_code")
                or (row.get("disclosed_skill") or {}).get("level")
            )
            if row["resume_id"] == frozen["primary_resume_id"]
            else None,
            "yearsDisclosed": row.get("years_of_experience")
            if row["resume_id"] == frozen["primary_resume_id"]
            else None,
            "lastUsedOn": row.get("last_used_date"),
        }
        yield _direct(
            facet,
            source,
            "talent",
            name,
            catalog="skill",
            concept=ref,
            field="skill_name",
            details=details,
        )
    for row, source in _rows(frozen, "resume_language"):
        if name := row.get("language_name"):
            details = {
                key: row.get(key)
                for key in (
                    "ability_name",
                    "proficiency_code",
                    "proficiency_text",
                    "valid_until",
                )
            }
            yield _direct(
                "CRED.LANGUAGE",
                source,
                "credential",
                name,
                catalog="language",
                concept=row.get("concept_code"),
                field="language_name",
                details=details,
            )
    for item in occupation["credentials"]:
        yield _direct(
            "CRED.CERTIFICATE",
            item["source"],
            "credential",
            item["name"],
            catalog="certificate",
            concept=item.get("certificateId"),
            details={key: value for key, value in item.items() if key != "source"},
        )
    for row, source in _rows(frozen, "resume_award"):
        if name := row.get("award_name"):
            details = {
                key: row.get(key)
                for key in ("issuer_name", "awarded_on", "valid_until")
            }
            yield _direct(
                "CRED.HONOR",
                source,
                "credential",
                name,
                field="award_name",
                details=details,
            )


def _work_refs(frozen, occupation, metrics):
    if metrics.get("total_work_basis") == "RESUME_ARCHIVE":
        return [
            _proof(source, "total_work_months")
            for row, source in _rows(frozen, "resume_basic")
            if row["resume_id"] == frozen["primary_resume_id"]
        ]
    return [
        _proof(item["source"])
        for item in occupation["experiences"]
        if item["kind"] == "work"
    ]


def _derived(code, value, refs, *, details=None):
    return {
        "signal_key": input_digest([FACET_FACT, code, "talent"]),
        "signal_type": FACET_FACT,
        "facet_code": code,
        "scope_type": "talent",
        "scope_key": "talent",
        "relation_type": "facet_value",
        "value_num": value,
        "unit": "month" if code.endswith("MONTHS") else None,
        "details_json": {"value": value, **(details or {})},
        "method": "RULE",
        "producer_key": "facet_rules",
        "publish_status": "published",
    }, refs


def _coverage(code, scope_type, scope_key, status):
    return {
        "signal_key": input_digest([FACET_COVERAGE, code, scope_type, scope_key]),
        "signal_type": FACET_COVERAGE,
        "facet_code": code,
        "scope_type": scope_type,
        "scope_key": scope_key,
        "relation_type": "coverage",
        "value_code": status,
        "method": "RULE",
        "producer_key": "facet_coverage",
        "publish_status": "published",
    }, []


def _feature_signals(summary):
    for group in summary.get("feature_groups", ()):
        for item in group["items"]:
            code, catalog = {
                "people_management": ("ROLE.MANAGEMENT", None),
                "school_directory": ("BASIC.SCHOOL_ATTR", "school"),
                "employer_distinction": ("COMPANY.ATTR", "company"),
            }.get(item["basis"], (None, None))
            if not code:
                continue
            evidence = item["evidence"]
            ref = evidence[0]
            source = {
                "sourceType": ref["source_type"],
                "resumeId": ref["source_resume_id"],
                "recordId": ref["source_record_id"],
            }
            reference = next(
                (
                    term["reference"]
                    for term in item["catalog_refs"]
                    if term["catalog"] == catalog
                ),
                None,
            )
            scope = "education" if code == "BASIC.SCHOOL_ATTR" else "experience"
            fields = {field["key"]: field["value"] for field in item["fields"]}
            values, _ = _direct(
                code,
                source,
                scope,
                item["value"],
                catalog=catalog,
                concept=reference,
                details=fields,
                method="RULE",
            )
            yield values, evidence


def _feature_groups(frozen, summary):
    revisions = {row["resume_id"]: row["revision"] for row in frozen["sources"]}
    supplements = {
        (table, row["resume_id"], row["id"]): str(row["supplement_id"])
        for table, rows in frozen["facts"].items()
        for row in rows
        if row.get("supplement_id")
    }

    def feature(item):
        fields = list(item.get("fields", ()))
        if item["basis"] == "people_management":
            action = next(
                (field["value"] for field in fields if field["key"] == "action"), ""
            )
            actions = people_actions(action or item["value"])
            fields = [field for field in fields if field["key"] != "peopleActions"]
            if actions:
                fields.append(
                    {
                        "key": "peopleActions",
                        "label": "人员行动",
                        "value": "、".join(actions),
                    }
                )
        evidence = [
            ProfileEvidence(
                resume_id=str(ref["source_resume_id"]),
                revision=revisions[ref["source_resume_id"]],
                source_type=ref["source_type"],
                record_id=str(ref["source_record_id"]),
                snippet=_safe(ref["snippet"]),
                confidence=ref.get("confidence"),
                supplement_id=supplements.get(
                    (
                        ref["source_type"],
                        ref["source_resume_id"],
                        ref["source_record_id"],
                    )
                ),
            )
            for ref in item["evidence"]
        ]
        return ProfileFeature.model_validate(
            item | {"fields": fields, "evidence": evidence}
        )

    return [
        ProfileFeatureGroup(
            key=row["key"],
            label=row["label"],
            items=[feature(item) for item in row["items"]],
        )
        for row in summary.get("feature_groups", [])
    ]


def projected_signals(frozen, summary, occupation, metrics, *, dimensions=None):
    """Emit typed facets and a frozen input for the shared career comparator."""
    present = set()
    complete = set()
    items = (dimensions or {}).get("skill_method", ())
    for values, refs in chain(
        _education(frozen),
        _intents(frozen, occupation),
        _experiences(frozen, occupation, items),
        _declared_skills(frozen, items),
        _skill_language_and_credentials(frozen, occupation),
        _feature_signals(summary),
    ):
        present.add(values["facet_code"])
        yield values, refs
        if values["scope_type"] != "talent":
            status = (
                "FULL"
                if values["facet_code"]
                in {"BASIC.EDU_STUDY_MODE", "BASIC.EDU_ADMISSION"}
                else "PARTIAL"
            )
            yield _coverage(
                values["facet_code"],
                values["scope_type"],
                values["scope_key"],
                status,
            )
    if (location := occupation.get("currentLocation")) and location.get("code"):
        present.add("BASIC.LOCATION")
        complete.add("BASIC.LOCATION")
        derived = frozen.get("primary_residence") or {}
        signal, refs = _direct(
            "BASIC.LOCATION",
            location["source"],
            "talent",
            location["label"],
            catalog="region",
            concept=location["code"],
            field=derived.get("field", "current_city_code"),
        )
        if derived:
            refs[0]["snippet"] = derived.get("quote") or derived["label"]
            if "snapshot_id" in derived:
                refs[0].update(
                    evidence_role="original",
                    parse_snapshot_id=derived["snapshot_id"],
                    source_locator=f"第 {derived['line']} 行",
                )
        yield signal, refs
    else:
        for row, source in _rows(frozen, "resume_basic"):
            value = row.get("current_location_raw") or row.get("current_location")
            if row["resume_id"] == frozen["primary_resume_id"] and value:
                present.add("BASIC.LOCATION")
                yield _direct(
                    "BASIC.LOCATION",
                    source,
                    "talent",
                    value,
                    field="current_location_raw"
                    if row.get("current_location_raw")
                    else "current_location",
                )
    work = metrics.get("total_work_months")
    if work is not None:
        present.add("BASIC.WORK_MONTHS")
        yield _derived(
            "BASIC.WORK_MONTHS",
            work,
            _work_refs(frozen, occupation, metrics),
            details={"basis": metrics.get("total_work_basis")},
        )
    if seniority := metrics.get("seniority_level"):
        present.add("ROLE.SENIORITY")
        yield _derived(
            "ROLE.SENIORITY", seniority, _work_refs(frozen, occupation, metrics)
        )
    if (management := metrics.get("management_months")) is not None:
        refs = [
            ref
            for group in summary.get("feature_groups", ())
            for item in group["items"]
            if item["basis"] == "people_management"
            for ref in item["evidence"]
            if ref["source_type"] == "resume_work_experience"
        ]
        if refs:
            present.add("ROLE.MANAGEMENT")
            yield _derived(
                "ROLE.MANAGEMENT", management, refs, details={"unit": "month"}
            )
    for code, facet in FACETS.items():
        if set(facet.uses).intersection({QUALIFICATION, OPPORTUNITY, RANKING, RECALL}):
            status = (
                "FULL"
                if code in complete
                else "PARTIAL"
                if code in present
                else "EMPTY"
            )
            yield _coverage(code, "talent", "talent", status)
    yield (
        {
            "signal_key": input_digest([MATCH_INPUT]),
            "signal_type": MATCH_INPUT,
            "scope_type": "talent",
            "scope_key": "talent",
            "relation_type": "published_match_input",
            "details_json": {
                "occupation": occupation,
                "features": [
                    group.model_dump(mode="json", by_alias=True)
                    for group in _feature_groups(frozen, summary)
                ],
                "totalWorkMonths": work,
                "ongoingConfirmedYm": ongoing_confirmed_ym(frozen),
            },
            "method": "RULE",
            "producer_key": "facet_match_input",
            "publish_status": "published",
        },
        [],
    )


@dataclass(frozen=True)
class PublishedMatchFacts:
    feature_groups: list[ProfileFeatureGroup]
    occupational_facts: OccupationalFacts
    facet_version: int
    lexicon_version: int
    total_work_months: int | None
    work_evidence: list[ProfileEvidence]
    stage_facts: StageFacts | None = None
    ongoing_confirmed_ym: int | None = None


def published_work_evidence(connection, profile_id, profile_version):
    key = (profile_id, profile_version)
    return _work_evidence_batch(connection, [key]).get(key, [])


def _work_evidence_batch(connection, keys):
    evidence = talent_portrait_evidence.c
    rows = connection.execute(
        select(
            evidence.profile_id,
            evidence.profile_version,
            evidence.source_resume_id,
            evidence.source_revision,
            evidence.source_type,
            evidence.source_record_id,
            evidence.supplement_id,
            evidence.redacted_snippet,
        )
        .where(
            tuple_(evidence.profile_id, evidence.profile_version).in_(keys),
            evidence.target_kind == "metric",
            evidence.target_id == evidence.profile_id,
            evidence.target_key == "total_work_months",
            evidence.is_deleted == 0,
        )
        .order_by(evidence.id)
    ).mappings()
    grouped = {}
    for row in rows:
        key = (row["profile_id"], row["profile_version"])
        grouped.setdefault(key, []).append(
            ProfileEvidence(
                resume_id=str(row["source_resume_id"]),
                revision=row["source_revision"],
                source_type=row["source_type"],
                record_id=str(row["source_record_id"]),
                supplement_id=str(row["supplement_id"])
                if row["supplement_id"]
                else None,
                snippet=row["redacted_snippet"]
                or (
                    "已确认简历的归档工龄"
                    if row["source_type"] == "resume_basic"
                    else "累计工龄采用的任职记录"
                ),
            )
        )
    return grouped


def read_published_match_facts(
    connection, profile_id, profile_version, *, include_work_evidence=True
):
    key = (profile_id, profile_version)
    return read_match_facts_batch(
        connection, [key], include_work_evidence=include_work_evidence
    ).get(key)


def read_match_facts_batch(connection, keys, *, include_work_evidence=True):
    """Fetch only requested published editions. Never mix versions of one profile."""
    keys = list(keys)
    if not keys:
        return {}
    signal = talent_portrait_signal.c
    rows = connection.execute(
        select(
            signal.profile_id,
            signal.profile_version,
            signal.details_json,
            signal.facet_version,
            signal.lexicon_version,
        ).where(
            tuple_(signal.profile_id, signal.profile_version).in_(keys),
            signal.signal_type == MATCH_INPUT,
            signal.is_deleted == 0,
        )
    ).mappings()
    evidence = _work_evidence_batch(connection, keys) if include_work_evidence else {}
    snapshots = {}
    for row in rows:
        key = (row["profile_id"], row["profile_version"])
        if key in snapshots:
            raise ValueError("人才画像版本存在重复的匹配投影")
        details = row["details_json"]
        work = details.get("totalWorkMonths")
        snapshots[key] = PublishedMatchFacts(
            feature_groups=[
                ProfileFeatureGroup.model_validate(group)
                for group in details["features"]
            ],
            occupational_facts=normalize_residence(
                connection, OccupationalFacts.model_validate(details["occupation"])
            ),
            facet_version=row["facet_version"],
            lexicon_version=row["lexicon_version"],
            total_work_months=work,
            ongoing_confirmed_ym=details.get("ongoingConfirmedYm"),
            work_evidence=evidence.get(key, []) if work is not None else [],
        )
    for key, stage in stage_facts_batch(connection, snapshots).items():
        snapshots[key] = replace(snapshots[key], stage_facts=stage)
    return snapshots
