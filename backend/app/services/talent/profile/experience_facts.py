"""Preserve the occupational context and date evidence of each published experience."""

from collections import defaultdict
from datetime import datetime
from unicodedata import normalize

from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.project_industry_context import (
    career_industry_contexts,
    employer_nature_label,
    resolved_project_contexts,
    work_industry_contexts,
)
from app.common.util.resume_contact_mask import ResumeContactMask
from app.services.talent.profile.career import _months
from app.services.talent.profile.dimensions import PROJECT, WORK, _date_text
from app.services.talent.profile.experience_classification import (
    experience_classification,
)
from app.services.talent.profile.risk import _conflicts, _periods
from app.services.talent.profile.work_proof import employment_proof

_MASK = ResumeContactMask([])
_DURATION_RELATIONSHIPS = {"work_industry", "employer_industry"}
_STATEMENT_RELATIONSHIPS = {
    "employer": "employer_industry",
    "client": "customer_industry",
    "business": "direct_business",
}


def _masked(value, max_length=None):
    if value and (cleaned := _MASK.text(value.strip())):
        return mask_credential_identifiers(cleaned, mask_bare=False)[:max_length]
    return None


def _source(period, revisions):
    row = period.row
    return {
        "resumeId": str(row["resume_id"]),
        "revision": revisions.get(str(row["resume_id"])),
        "sourceType": period.table,
        "recordId": str(row["id"]),
        "supplementId": str(key) if (key := row.get("supplement_id")) else None,
    }


def _dimension_items(items):
    by_experience = defaultdict(list)
    for item in items:
        if ref := item.get("facts", {}).get("experience_ref"):
            by_experience[ref].append(item)
    return by_experience


def _claims(period, items, knowledge, archived, *, backfill=False):
    row = period.row
    is_work = period.table == WORK
    terms = knowledge.get("industry", {})
    resolved_contexts = row.get("context_industry_codes", {})
    work_terms = knowledge.get("work_industry_terms", {})
    career_terms = knowledge.get("career_industry_terms", {})
    raw_industry = row.get("industry_name")
    structured_industry = (
        raw_industry if not employer_nature_label(raw_industry) else None
    ) or row.get("industry_concept_code")
    claims = {}

    def context_reference(raw, inferred):
        if backfill:
            return resolved_contexts.get(raw, inferred)
        return resolved_contexts.get(raw) or inferred

    def remember(relationship, origin, raw, snippet, code=None, label=None):
        name = _masked(label or terms.get(code, {}).get("label") or raw)
        evidence = _masked(snippet, 500)
        if (
            not name
            or not evidence
            or employer_nature_label(name)
            or employer_nature_label(raw)
        ):
            return
        key = relationship, origin, code or name, evidence
        claims.setdefault(
            key,
            {
                "relationship": relationship,
                "origin": origin,
                "name": name,
                "rawName": _masked(raw),
                "conceptCode": code,
                "evidence": evidence,
            },
        )

    contextual_quotes = set()
    if archived is None or backfill:
        for lane, quote, raw in career_industry_contexts(row):
            if lane == "employer" and not is_work:
                continue
            contextual_quotes.add(quote)
            remember(
                _STATEMENT_RELATIONSHIPS[lane],
                "resume_statement",
                raw,
                quote,
                context_reference(raw, career_terms.get(raw)),
            )
    if is_work and (archived is None or backfill):
        for quote, raw in work_industry_contexts(row):
            remember(
                "direct_business",
                "resume_statement",
                raw,
                quote,
                context_reference(raw, work_terms.get(raw) or career_terms.get(raw)),
            )
    if backfill and not is_work:
        project_terms = knowledge.get("project_industry_terms", {})
        for quote, raw, code, label in resolved_project_contexts(
            row, project_terms, terms
        ):
            if (
                quote[:500] not in contextual_quotes
                and code
                and context_reference(raw, code) == code
            ):
                remember(
                    "project_context",
                    "resume_statement",
                    raw,
                    quote,
                    code,
                    label,
                )

    for item in items:
        if item["kind"] != "industry":
            continue
        facts = item["facts"]
        source_origin = facts.get("origin")
        quote = item["evidence"][0]["snippet"]
        if source_origin in ("archive_semantic", "talent_semantic"):
            relationship = facts["relationship"]
            if facts.get("inferred") and relationship in _DURATION_RELATIONSHIPS:
                continue
            origin = source_origin
        elif source_origin == "company_directory":
            relationship = "employer_industry" if is_work else "project_context"
            origin = "company_directory"
        elif source_origin == "experience" and structured_industry:
            relationship = "work_industry" if is_work else "project_context"
            origin = "resume_field"
        elif source_origin == "project_context" and quote not in contextual_quotes:
            relationship, origin = "project_context", "resume_statement"
        else:
            continue
        remember(
            relationship,
            origin,
            facts.get("raw"),
            quote,
            item.get("concept_code"),
            item["label"],
        )
    return list(claims.values())


def _experience(period, source, parent, primary, knowledge, dimensions, ref):
    row = period.row
    is_work = period.table == WORK
    roles = {
        item["kind"]: item
        for item in dimensions["position_function"][ref]
        if item["facts"].get("origin") not in ("archive_semantic", "talent_semantic")
    }
    industries = dimensions["industry_company"][ref]
    archive = (
        knowledge.get("archived_semantics", {}).get(ref)
        if ref not in knowledge.get("partial_archive_semantics", ())
        else None
    )
    company = next((item for item in industries if item["kind"] == "company"), {})
    skill_items = [
        item for item in dimensions["skill_method"][ref] if item["kind"] == "skill_use"
    ]
    skills = [
        {
            "name": _masked(item["label"]),
            "conceptCode": item.get("concept_code"),
            "evidence": _masked(item["evidence"][0]["snippet"], 500),
        }
        for item in skill_items
    ]
    experience = {
        "kind": "work" if is_work else "project",
        "source": source,
        "parentWork": parent,
        "historical": row["resume_id"] != primary,
        "company": _masked(company.get("label") or row.get("company_name")),
        "companyId": str(key)
        if (key := company.get("facts", {}).get("company_id"))
        else None,
        "companyCode": company.get("concept_code"),
        "project": _masked(row.get("project_name")),
        "position": _masked(
            roles.get("position", {}).get("label") or row.get("position_title")
        ),
        "positionCode": roles.get("position", {}).get("concept_code"),
        "functionName": _masked(
            roles.get("function", {}).get("label") or row.get("function_name")
        ),
        "functionCode": roles.get("function", {}).get("concept_code"),
        "role": _masked(row.get("role_name")),
        "employmentType": row.get("employment_type"),
        "startDate": _date_text(row, "start_date"),
        "endDate": _date_text(row, "end_date"),
        "startPrecision": row.get("start_precision"),
        "endPrecision": row.get("end_precision"),
        "ongoing": {0: False, 1: True}.get(row.get("is_ongoing")),
        "department": _masked(row.get("department_name")),
        "employerNature": employer_nature_label(row.get("industry_name")),
        "workCity": _masked(row.get("work_city")),
        "teamSize": row.get("team_size"),
        "responsibilities": _masked(row.get("responsibilities")),
        "activity": _masked(row.get("work_content" if is_work else "project_content")),
        "achievements": _masked(
            row.get("work_achievements" if is_work else "project_achievements")
        ),
        "techStack": _masked(row.get("tech_stack")),
        "industries": _claims(period, industries, knowledge, archive),
        "skills": skills,
    }
    classification_input = experience
    if archive is not None and (
        is_work or not any(item["catalog"] == "industry" for item in archive)
    ):
        classification_input = experience | {
            "industries": _claims(period, industries, knowledge, archive, backfill=True)
        }
    experience.update(
        experience_classification(
            classification_input,
            row,
            knowledge,
            experience_ref=ref,
            standard_skills=[
                skill
                for skill, item in zip(skills, skill_items, strict=True)
                if skill["conceptCode"]
                and item["facts"].get("origin")
                not in ("archive_semantic", "talent_semantic")
            ],
        )
    )
    if is_work:
        employer = row.get("company_id") or knowledge.get("work_employer_ids", {}).get(
            row.get("company_name")
        )
        proof = employment_proof(
            row, knowledge.get("company", {}).get(str(employer), {})
        )
        proof["employerNames"] = [
            name for raw in proof["employerNames"] if (name := _masked(raw))
        ]
        experience.update(proof)
    return experience


def _known_span(period, disputed, assessed):
    if (
        period.source_key in disputed
        or not period.start
        or not period.end
        or (period.row.get("is_ongoing") and period.row.get("end_date"))
    ):
        return None, True
    latest_start, earliest_end = period.start[1], min(period.end[0], assessed)
    if latest_start > earliest_end:
        return None, True
    uncertain = period.start[0] != period.start[1] or period.end[0] != period.end[1]
    return (latest_start, earliest_end), uncertain


def _add_durations(groups, period, experience, disputed, assessed):
    if period.table != WORK:
        return
    span, partial = _known_span(period, disputed, assessed)
    employment_type = experience["employmentType"]
    source = experience["source"]
    for claim in experience["industries"]:
        relationship = claim["relationship"]
        if relationship not in _DURATION_RELATIONSHIPS:
            continue
        code, name = claim["conceptCode"], claim["name"]
        identity = (
            ("code", code) if code else ("name", normalize("NFKC", name).casefold())
        )
        group = groups.setdefault(
            (relationship, employment_type, identity),
            {
                "name": name,
                "conceptCode": code,
                "relationship": relationship,
                "employmentType": employment_type,
                "partial": False,
                "sources": {},
                "spans": [],
            },
        )
        if period.source_key in group["sources"]:
            continue
        group["sources"][period.source_key] = source
        group["partial"] |= partial
        if span:
            group["spans"].append(span)


def experience_facts(frozen, dimensions, assessed_at):
    """Keep role/project facts and lower-bound job durations separate by industry relationship.

    Month/year precision uses the latest possible start and earliest possible end.
    Customer, project and isolated business activity claims do not date back to hire.
    """
    assessed = assessed_at.date() if isinstance(assessed_at, datetime) else assessed_at
    primary = frozen["primary_resume_id"]
    knowledge = frozen.get("knowledge", {})
    revisions = {
        str(row["resume_id"]): row["revision"] for row in frozen.get("sources", ())
    }
    periods = list(_periods(frozen, assessed))
    disputed, _ = _conflicts(periods)
    sources = {period.source_key: _source(period, revisions) for period in periods}
    by_experience = {
        key: _dimension_items(dimensions.get(key, ()))
        for key in ("position_function", "industry_company", "skill_method")
    }
    experiences, durations = [], {}
    for period in periods:
        table, resume_id, record_id = period.source_key
        parent = (
            sources.get((WORK, resume_id, period.row.get("work_experience_id")))
            if table == PROJECT
            else None
        )
        experience = _experience(
            period,
            sources[period.source_key],
            parent,
            primary,
            knowledge,
            by_experience,
            f"{resume_id}/{table}/{record_id}",
        )
        experiences.append(experience)
        _add_durations(durations, period, experience, disputed, assessed)

    industry_durations = []
    for group in durations.values():
        spans = group.pop("spans")
        group["minMonths"] = _months(spans) if spans else None
        group["sources"] = list(group["sources"].values())
        industry_durations.append(group)
    return {"experiences": experiences, "industryDurations": industry_durations}
