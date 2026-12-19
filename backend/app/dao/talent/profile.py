"""Freeze structured résumé facts for a portrait. All operations share the caller's transaction."""

import json
import re
from collections import defaultdict
from datetime import date, datetime
from decimal import Decimal
from hashlib import sha256
from unicodedata import normalize

from sqlalchemy import (
    JSON,
    BigInteger,
    cast,
    column,
    func,
    or_,
    select,
    table,
    update,
)
from sqlalchemy.engine import Connection

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.database_util import database_now, one
from app.common.util.experience_catalog import (
    ExperienceClue,
    canonical_catalog_entry,
    catalog_term_index,
    industry_clues,
    industry_pattern,
    position_clues,
)
from app.common.util.project_industry_context import (
    career_industry_contexts,
    employer_nature_label,
    project_contexts,
    resolve_catalog_terms,
    work_industry_contexts,
)
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_platform_work import platform_descriptions, platform_export
from app.common.util.resume_skill_levels import (
    backfilled_skill_indexes,
    matched_skill_disclosures,
)
from app.common.util.resume_study import education_misreads
from app.common.util.resume_text_util import resume_lookup_key
from app.dao.resume.contacts import resume_contact_rows
from app.dao.resume.skill_levels import proficiency_evidence
from app.dao.talent.construction import available_talent, current_binding
from app.models import resume as r
from app.models.knowledge import CATALOGS
from app.models.parsing import parse_snapshot
from app.models.talent import (
    talent,
    talent_portrait,
    talent_portrait_supplement,
    talent_resume,
)
from app.services.knowledge.occupational_terms import same_skill_spelling
from app.services.knowledge.school_ownership import school_ownership
from app.services.resume.dictionary import _catalog_entries, region_dictionary_labels
from app.services.talent.profile.coverage import (
    basic_field_count,
    coverage_scores,
    intent_count,
)
from app.services.talent.profile.dimensions import PROJECT, WORK, skill_mentions
from app.services.talent.profile.terms import resolve_fact_fields

# Preserve historical source kinds and record IDs for accepted supplements
# and published evidence while reading the consolidated archive tables.
_award = r.resume_award.c
_awards = select(*_award).where(_award.kind == 1).subquery("resume_award")
_certificates = (
    select(
        func.coalesce(_award.source_certificate_id, _award.id).label("id"),
        _award.resume_id,
        _award.sort_no,
        _award.is_deleted,
        _award.certificate_id,
        _award.award_name.label("certificate_name"),
        _award.issuer_name,
        _award.awarded_on.label("issued_on"),
        _award.valid_from,
        _award.valid_until,
        _award.credential_scope,
        _award.validity_note,
    )
    .where(_award.kind == 2)
    .subquery("resume_certificate")
)
_basic = r.resume_basic.c
_evaluation_meta = r.resume_archive_state.c.evaluation_metadata
_evaluations = (
    select(
        func.coalesce(
            cast(_evaluation_meta["source_id"].as_string(), BigInteger), _basic.id
        ).label("id"),
        _basic.resume_id,
        _basic.is_deleted,
        _basic.self_evaluation.label("summary"),
        _evaluation_meta["strengths"].as_string().label("strengths"),
        _evaluation_meta["specialties"].as_string().label("specialties"),
    )
    .select_from(
        r.resume_basic.outerjoin(
            r.resume_archive_state,
            r.resume_archive_state.c.resume_id == _basic.resume_id,
        )
    )
    .where(or_(_basic.self_evaluation.is_not(None), _evaluation_meta.is_not(None)))
    .subquery("resume_self_evaluation")
)

# A new résumé column does not become a generator input until explicitly selected.
_FACT_COLUMNS = {
    r.resume_basic: (
        "ethnicity ethnicity_raw ethnicity_code current_city_code current_location_raw current_location "
        "work_start_year work_start_month "
        "work_start_year_inferred total_work_months"
    ),
    r.resume_work_experience: (
        "sort_no start_date end_date start_precision end_precision is_ongoing company_id "
        "company_name position_title role_name industry_name employment_type "
        "department_name work_city team_size responsibilities work_content work_achievements "
        "position_concept_code industry_concept_code"
    ),
    r.resume_project_experience: (
        "sort_no work_experience_id start_date end_date start_precision end_precision is_ongoing "
        "project_name company_id company_name position_title role_name industry_name "
        "responsibilities project_content project_achievements tech_stack position_concept_code "
        "industry_concept_code"
    ),
    r.resume_education: (
        "sort_no start_date end_date start_precision end_precision is_ongoing school_id school_name "
        "major_name major_concept_code degree_name education_level is_full_time "
        "is_unified_admission coursework activity_description"
    ),
    r.resume_skill: (
        "sort_no skill_type skill_name concept_code proficiency_code years_of_experience last_used_date"
    ),
    r.resume_language: "sort_no language_name ability_name concept_code proficiency_code proficiency_text valid_until",
    _certificates: (
        "sort_no certificate_id certificate_name issuer_name issued_on valid_from valid_until "
        "credential_scope validity_note"
    ),
    _awards: "sort_no award_name issuer_name awarded_on valid_until description",
    _evaluations: "strengths specialties summary",
    r.resume_intent: (
        "sort_no is_primary expected_title expected_city expected_industry "
        "expected_job_type salary_text salary_min salary_max salary_currency salary_period salary_months "
        "notice_period_days expected_position_concept_code expected_industry_concept_code "
        "expected_city_code expected_city_raw "
        "work_arrangement preference_note available_on reported_on preference night_shift_acceptance "
        "rotating_shift_acceptance travel_acceptance on_site_assignment_acceptance max_travel_days_per_month"
    ),
}


def _fact_fields(model, fields):
    return [
        proficiency_evidence(model.c)
        if model is r.resume_skill and key == "proficiency_code"
        else model.c[key]
        for key in fields.split()
    ]


_SUPPLEMENT_KIND = {
    "resume_certificate": 1,
    "resume_award": 1,
    "resume_skill": 2,
    "resume_language": 2,
    "resume_education": 3,
    "resume_work_experience": 4,
    "resume_project_experience": 5,
}

_CATALOG_FIELDS = {
    "company_id": "company",
    "school_id": "school",
    "major_concept_code": "major",
    "position_concept_code": "position",
    "industry_concept_code": "industry",
    "expected_position_concept_code": "position",
    "expected_industry_concept_code": "industry",
    "certificate_id": "certificate",
    "ethnicity_code": "ethnicity",
    "management_concept_code": "skill",
}
_CONTACT_MASK = ResumeContactMask([])
_COVERAGE_INTENT_FIELDS = (
    "expected_title",
    "expected_position_concept_code",
    "expected_city",
    "expected_city_code",
    "expected_city_raw",
    "expected_industry",
    "expected_industry_concept_code",
    "expected_job_type",
    "salary_text",
    "salary_min",
    "salary_max",
    "notice_period_days",
    "preference",
    "night_shift_acceptance",
    "rotating_shift_acceptance",
    "travel_acceptance",
    "on_site_assignment_acceptance",
    "max_travel_days_per_month",
)
_KNOWLEDGE_SNAPSHOT_FORMAT = 1
_DIRECTORY_BUSINESS_PREFIX = re.compile(
    r"\s*(?:(?:本?公司|本?企业)?(?:主营(?:业务)?|主要从事|从事|经营|专注于?|开展|提供)"
    r"\s*(?:为|是|[:：])?)?\s*"
)
_DIRECTORY_BUSINESS_CONTEXT = re.compile(r"客户|面向|对接|服务于|针对|外包")
_DIRECTORY_BUSINESS_DOMAIN = re.compile(
    r"^\s*(?:行业|领域|产业)?的?\s*(?:项目|系统|软件|平台|信息化|解决方案)"
)
_DIRECTORY_CONTACT_MASK = ResumeContactMask(())
_ORIGINAL_EXPERIENCE_FIELDS = {
    "positionTitle": "position_title",
    "roleName": "role_name",
    "responsibilities": "responsibilities",
    "workContent": "work_content",
    "projectContent": "project_content",
    "workAchievements": "work_achievements",
    "projectAchievements": "project_achievements",
    "techStack": "tech_stack",
}


class MissingResumeKnowledgeSnapshot(ValueError):
    """A confirmed source still needs an archive-side snapshot before publication."""


def _json_value(value):
    if isinstance(value, (datetime, date)):
        return value.isoformat()
    if isinstance(value, Decimal):
        return str(value)
    if isinstance(value, str):
        return _CONTACT_MASK.text(value)
    return value


def input_digest(value: dict) -> bytes:
    material = json.dumps(
        value,
        ensure_ascii=False,
        sort_keys=True,
        separators=(",", ":"),
        allow_nan=False,
    )
    return sha256(material.encode()).digest()


def source_content_hash(source_type: str, row: dict) -> bytes:
    """Hash the adopted business fields; reordering or touching an audit field is immaterial."""
    fields = next(
        (cols for model, cols in _FACT_COLUMNS.items() if model.name == source_type),
        None,
    )
    if fields is None:
        raise ValueError("Unsupported portrait evidence source.")
    material = {
        key: _json_value(row.get(key)) for key in fields.split() if key != "sort_no"
    }
    if source_type == "resume_certificate":
        # Existing decisions were made before these optional disclosures were stored.
        for key in ("credential_scope", "validity_note"):
            if material[key] is None:
                del material[key]
    if source_type == "resume_education" and material["is_unified_admission"] in (
        None,
        2,
    ):
        # Preserve approvals issued before the admissions field was recorded.
        del material["is_unified_admission"]
    return input_digest(material)


def revoke_changed_supplements(connection, resume_id, actor):
    """After a source edit, retire decisions whose adopted row changed or disappeared."""
    s = talent_portrait_supplement.c
    decisions = defaultdict(list)
    for row in connection.execute(
        select(s.id, s.source_type, s.source_record_id, s.source_content_hash).where(
            s.source_resume_id == resume_id, s.is_deleted == 0, s.revoked_at.is_(None)
        )
    ).mappings():
        decisions[row["source_type"]].append(row)
    stale = []
    for model, columns in _FACT_COLUMNS.items():
        rows = decisions.get(model.name)
        if not rows:
            continue
        c = model.c
        hashes = {
            record["id"]: source_content_hash(model.name, record)
            for record in connection.execute(
                select(c.id, *_fact_fields(model, columns)).where(
                    c.id.in_([r["source_record_id"] for r in rows]),
                    c.resume_id == resume_id,
                    c.is_deleted == 0,
                )
            ).mappings()
        }
        stale.extend(
            row["id"]
            for row in rows
            if hashes.get(row["source_record_id"]) != row["source_content_hash"]
        )
    if stale:
        connection.execute(
            update(talent_portrait_supplement)
            .where(s.id.in_(stale))
            .values(
                is_deleted=s.id,
                revoked_at=database_now(connection),
                revoked_by=actor,
                revoke_reason="采纳的来源明细已变更或撤回",
                updated_by=actor,
            )
        )


_SCHOOL_ATTRIBUTES = (
    "school_level",
    "is_985",
    "is_211",
    "is_double",
    "qs_rank",
    "qs_year",
)


def _read_catalog(
    connection: Connection,
    name: str,
    references: set,
    *,
    hierarchy=False,
    related_industries=False,
) -> dict:
    if not references:
        return {}
    if name == "ethnicity":
        from app.common.enums.ethnicity import NAMES

        return {
            k: {"reference": k, "label": NAMES[k]} for k in references if k in NAMES
        }
    spec = CATALOGS[name]
    keys = {"id", spec.reference, spec.label, "state", "is_deleted"}
    if spec.qualifier:
        keys.add(spec.qualifier)
    if name == "school":
        keys.update(_SCHOOL_ATTRIBUTES)
        if connection.dialect.name == "mysql":
            keys.add("school_code")
    if name == "certificate":
        keys.add("certificate_type")
    if name == "industry":
        keys.add("level_no")
    hierarchy_fields = {"level_no", "parent_code"} if hierarchy else set()
    keys.update(hierarchy_fields)
    extra = []
    if name == "company" or related_industries:
        extra.append(column("industry_json", JSON))
    if name == "company":
        extra.append(column("aliases", JSON))
        keys.add("main_business")
    model = table(spec.name, *(column(key) for key in sorted(keys)), *extra)
    c = model.c
    rows = connection.execute(
        select(model)
        .where(c[spec.reference].in_(references), c.state == 1, c.is_deleted == 0)
        .order_by(c.id)
    ).mappings()
    entries = {}
    for row in rows:
        ref = str(row[spec.reference])
        item = {"id": row["id"], "reference": ref, "label": row[spec.label]}
        if spec.qualifier:
            item["qualifier"] = row[spec.qualifier]
        if name == "school":
            item.update(school_ownership(row.get("school_code"), item["label"]))
            item.update({key: row[key] for key in _SCHOOL_ATTRIBUTES})
        if name == "company" or related_industries:
            item["industry_json"] = row["industry_json"]
        if name == "company":
            item["aliases"] = row["aliases"]
            business = _DIRECTORY_CONTACT_MASK.text(row["main_business"])
            if business:
                safe_business = mask_credential_identifiers(business).strip()[:1200]
                if safe_business:
                    item["main_business"] = safe_business
        if name == "certificate":
            item["certificate_type"] = row["certificate_type"]
        if name == "industry":
            item["level_no"] = row["level_no"]
        item.update({key: row[key] for key in hierarchy_fields})
        entries[ref] = item
    return entries


def _exact_work_employers(connection, rows):
    names = {
        row["company_name"]
        for row in rows
        if row.get("company_name") and not row.get("company_id")
    }
    if not names:
        return {}
    # Database collation can equate more than legal names. Only equivalent
    # full spellings (including width variants of parentheses) identify an employer.
    spellings = {normalize("NFKC", name).strip() for name in names}
    variants = spellings | {
        name.replace("(", "（").replace(")", "）") for name in spellings
    }
    model = table(
        "kb_company",
        *(column(n) for n in ("id", "company_name", "state", "is_deleted")),
    )
    c = model.c
    matches = defaultdict(set)
    for entity, label in connection.execute(
        select(c.id, c.company_name).where(
            c.company_name.in_(variants), c.state == 1, c.is_deleted == 0
        )
    ):
        matches[normalize("NFKC", label).strip()].add(entity)
    return {
        name: next(iter(ids))
        for name in sorted(names)
        if len(ids := matches[normalize("NFKC", name).strip()]) == 1
    }


def _industry_terms(connection, names):
    if not names:
        return {}
    industry = table(
        CATALOGS["industry"].name,
        column("concept_code"),
        column("concept_name"),
        column("aliases", JSON),
        column("state"),
        column("is_deleted"),
    )
    cols = industry.c
    aliases = sorted(names | {name + "行业" for name in names})
    rows = connection.execute(
        select(cols.concept_code, cols.concept_name, cols.aliases).where(
            cols.state == 1,
            cols.is_deleted == 0,
            or_(
                cols.concept_name.in_(sorted(names)),
                func.json_overlaps(
                    cols.aliases, json.dumps(aliases, ensure_ascii=False)
                ),
            ),
        )
    ).mappings()
    return resolve_catalog_terms(names, rows)


def _enabled_industry_rows(connection):
    industry = table(
        CATALOGS["industry"].name,
        column("concept_code"),
        column("concept_name"),
        column("aliases", JSON),
        column("state"),
        column("is_deleted"),
    ).c
    return (
        connection.execute(
            select(
                industry.concept_code, industry.concept_name, industry.aliases
            ).where(
                industry.state == 1,
                industry.is_deleted == 0,
            )
        )
        .mappings()
        .all()
    )


def _company_business_industry(business, index, pattern):
    """Accept a single catalog industry stated as the company's own business."""
    matches = {}
    for clue in industry_clues({"work_content": business}, pattern):
        clause = resume_lookup_key(clue.snippet)
        prefix, _, suffix = clause.partition(clue.term)
        if (
            not _DIRECTORY_BUSINESS_PREFIX.fullmatch(prefix)
            or _DIRECTORY_BUSINESS_CONTEXT.search(clause)
            or _DIRECTORY_BUSINESS_DOMAIN.match(suffix)
        ):
            continue
        for code in index[clue.term]:
            matches.setdefault(code, clue.snippet[:500])
    if len(matches) == 1:
        code, snippet = next(iter(matches.items()))
        return {"concept_code": code, "snippet": snippet}
    return None


def _experience_catalog_clues(connection, facts, refs, industry_index, pattern):
    positions = [
        (table, row, tuple(position_clues(row)))
        for table in (WORK, PROJECT)
        for row in facts.get(table, ())
    ]
    names = {clue.term for _, _, clues in positions for clue in clues}
    position_index = catalog_term_index(
        _catalog_entries(connection, CATALOGS["position"], names=names) if names else ()
    )
    by_experience = {}
    for source_table, row, titles in positions:
        match_groups = (
            ("position", titles, position_index),
            ("industry", industry_clues(row, pattern), industry_index),
        )
        matches = []
        for catalog, clues, index in match_groups:
            for clue in dict.fromkeys(clues):
                if codes := index.get(clue.term):
                    refs[catalog].update(codes)
                    matches.append((catalog, codes, clue))
        by_experience[_experience_catalog_key(source_table, row)] = (
            source_table,
            row,
            matches,
        )
    return by_experience


def _experience_catalog_key(table, row):
    return f"{row['resume_id']}/{table}/{row['id']}"


def _related_industry_codes(entry, *, maximum):
    values = entry.get("industry_json") or []
    if not isinstance(values, list):
        return ()
    codes = tuple(dict.fromkeys(code for code in values if isinstance(code, str)))
    return codes if len(codes) <= maximum else ()


def _add_experience_candidate(
    candidates, catalog, entry, clue, *, ambiguous=False, via_concept=None
):
    name = entry["label"]
    if catalog == "industry" and employer_nature_label(name):
        return
    concept = entry["reference"]
    identity = catalog, concept, clue.basis, clue.snippet, via_concept
    if identity in candidates and candidates[identity]["match"] == "exact":
        return
    evidence = {
        "catalog": catalog,
        "conceptCode": concept,
        "name": name,
        "basis": clue.basis,
        "snippet": mask_credential_identifiers(clue.snippet, mask_bare=False)[:500],
        "rawName": clue.term,
        "match": "context" if ambiguous else clue.match,
    }
    if catalog == "industry":
        evidence["relationship"] = clue.relationship or "possible_context"
    if via_concept:
        evidence["viaConceptCode"] = via_concept
    candidates[identity] = evidence


def _experience_catalog_candidates(
    connection, result, frozen, rows, enabled_industries
):
    positions = result.get("position", {})
    skills = result.get("skill", {})
    industry_refs = (
        set().union(
            *(
                _related_industry_codes(entry, maximum=limit)
                for catalog, limit in ((positions, 3), (skills, 2))
                for entry in catalog.values()
            )
        )
        & enabled_industries
    )
    industries = result.setdefault("industry", {})
    industries.update(
        _read_catalog(
            connection, "industry", industry_refs - industries.keys(), hierarchy=True
        )
    )
    skill_evidence = defaultdict(list)
    for source_table, row, name, quote, _, _ in skill_mentions(frozen):
        code = row.get("practice_skill_codes", {}).get(resume_lookup_key(name))
        entry = skills.get(code, {})
        if entry.get("qualifier") in {"SKILL", "METHOD"}:
            skill_evidence[_experience_catalog_key(source_table, row)].append(
                (entry, quote)
            )

    snapshots = {}
    for key, (source_table, row, matches) in rows.items():
        candidates = {}
        linked_positions = {}
        contextual_positions = {}
        ambiguous_title = False

        for catalog, codes, clue in matches:
            entries = result.get(catalog, {})
            targets = {
                entry["reference"]: entry
                for code in codes
                if (entry := canonical_catalog_entry(code, entries))
            }
            position_basis = catalog == "position" and clue.basis in {"title", "role"}
            if position_basis and clue.match == "exact" and len(targets) > 1:
                ambiguous_title = True
            for reference, entry in targets.items():
                _add_experience_candidate(
                    candidates, catalog, entry, clue, ambiguous=len(targets) > 1
                )
                if position_basis and len(targets) == 1:
                    target = (
                        linked_positions
                        if clue.match == "exact"
                        else contextual_positions
                    )
                    target.setdefault(reference, (entry, clue.snippet))
        if position := canonical_catalog_entry(
            row.get("position_concept_code"), positions
        ):
            source = (
                row.get("position_title") or row.get("role_name") or position["label"]
            )
            linked_positions[position["reference"]] = position, source
        # A platform category alone cannot identify the employer's industry.
        if (
            source_table == PROJECT
            and not linked_positions
            and not ambiguous_title
            and len(contextual_positions) == 1
        ):
            linked_positions = contextual_positions

        for basis, links, maximum in (
            ("position_industry", linked_positions.values(), 3),
            ("skill_industry", skill_evidence[key], 2),
        ):
            for entry, snippet in links:
                if basis == "position_industry" and entry.get("level_no") != 2:
                    continue
                for code in _related_industry_codes(entry, maximum=maximum):
                    if code in enabled_industries and (
                        industry := industries.get(code)
                    ):
                        _add_experience_candidate(
                            candidates,
                            "industry",
                            industry,
                            ExperienceClue(basis, snippet, entry["label"], "context"),
                            via_concept=entry["reference"],
                        )
        if candidates:
            snapshots[key] = list(candidates.values())[:48]
    return snapshots


def _knowledge(
    connection: Connection,
    facts: dict,
    *,
    resolved_fields=False,
    primary_resume_id=None,
    include_context=True,
    confirmed_companies=None,
) -> dict:
    refs = defaultdict(set)
    for source_type, rows in facts.items():
        for row in rows:
            for field, catalog in (
                ("practice_skill_codes", "skill"),
                ("context_industry_codes", "industry"),
            ):
                refs[catalog].update(ref for ref in row.get(field, {}).values() if ref)
            for field, name in _CATALOG_FIELDS.items():
                if row.get(field):
                    refs[name].add(row[field])
            if row.get("concept_code"):
                name = {"resume_skill": "skill", "resume_language": "language"}[
                    source_type
                ]
                refs[name].add(row["concept_code"])
    work = facts.get("resume_work_experience", ())
    employers = {} if resolved_fields else _exact_work_employers(connection, work)
    refs["company"].update(employers.values())
    result = {
        "company": _read_catalog(connection, "company", refs.pop("company", set()))
    }
    if employers:
        result["work_employer_ids"] = employers
    work_employer_ids = {
        str(company_id)
        for row in work
        if (
            company_id := row.get("company_id")
            or employers.get(row.get("company_name"))
        )
    }
    companies = result["company"]
    if confirmed_companies:
        for company_id in work_employer_ids & confirmed_companies.keys():
            companies[company_id] = (
                companies.get(company_id, {}) | confirmed_companies[company_id]
            )
    if include_context:
        project_names = {
            name
            for project in facts.get(PROJECT, ())
            for _, names in project_contexts(project)
            for name in names
        }
        work_names = set()
        if not resolved_fields:
            work_names = {
                row["industry_name"].strip()
                for row in work
                if row.get("industry_name") and not row.get("industry_concept_code")
            }
            work_names.update(
                name
                for row in work
                if not row.get("industry_name") and not row.get("industry_concept_code")
                for _, name in work_industry_contexts(row)
            )
        career_names = {
            name
            for rows in (work, facts.get(PROJECT, ()))
            for row in rows
            for _, _, name in career_industry_contexts(row)
        }
        terms = _industry_terms(connection, project_names | work_names | career_names)
        for key, names in (
            ("project_industry_terms", project_names),
            ("work_industry_terms", work_names),
            ("career_industry_terms", career_names),
        ):
            matched = {name: code for name, code in terms.items() if name in names}
            if matched:
                result[key] = matched
        refs["industry"].update(terms.values())
    for company in companies.values():
        items = company["industry_json"]
        if isinstance(items, list):
            refs["industry"].update(code for code in items if isinstance(code, str))
    contextual_catalogs = resolved_fields and include_context
    directory_businesses = {
        company_id: company["main_business"]
        for company_id in sorted(work_employer_ids)
        if include_context
        and (company := companies.get(company_id))
        and company.get("main_business")
    }
    experience_rows = {}
    if directory_businesses or (contextual_catalogs and (work or facts.get(PROJECT))):
        industry_rows = _enabled_industry_rows(connection)
        enabled_industries = {item["concept_code"] for item in industry_rows}
        industry_index = catalog_term_index(industry_rows)
        pattern = industry_pattern(industry_index)
        for company_id, business in directory_businesses.items():
            company = companies[company_id]
            codes = company["industry_json"]
            if isinstance(codes, list) and any(
                isinstance(code, str) and code in enabled_industries for code in codes
            ):
                continue
            if match := _company_business_industry(business, industry_index, pattern):
                company["main_business_industry"] = match
                refs["industry"].add(match["concept_code"])
        if contextual_catalogs:
            experience_rows = _experience_catalog_clues(
                connection, facts, refs, industry_index, pattern
            )
    related_catalogs = {"position"} if contextual_catalogs else set()
    for name, values in sorted(refs.items()):
        # A target comparison needs the enabled canonical families in this edition.
        hierarchy = name in {"industry", "position"} and (
            resolved_fields
            or any(
                row.get(f"expected_{name}_concept_code")
                for row in facts.get("resume_intent", ())
            )
        )
        related = name in related_catalogs
        entries = _read_catalog(
            connection, name, values, hierarchy=hierarchy, related_industries=related
        )
        if hierarchy:
            queried = set(values)
            batch = entries
            while parents := {
                code
                for term in batch.values()
                for key in ("parent_code", "canonical_ref")
                if (code := term.get(key)) and code not in queried
            }:
                queried.update(parents)
                batch = _read_catalog(
                    connection,
                    name,
                    parents,
                    hierarchy=True,
                    related_industries=related,
                )
                entries.update(batch)
        result[name] = entries
    if contextual_catalogs and experience_rows:
        result["experience_classification"] = _experience_catalog_candidates(
            connection,
            result,
            {"primary_resume_id": primary_resume_id, "facts": facts},
            experience_rows,
            enabled_industries,
        )
    return result


def _adopted(connection: Connection, talent_id: int, other_sources: set) -> dict:
    if not other_sources:
        return {}
    s = talent_portrait_supplement.c
    query = (
        select(talent_portrait_supplement)
        .where(
            s.talent_id == talent_id,
            s.source_resume_id.in_(other_sources),
            s.is_deleted == 0,
            s.revoked_at.is_(None),
        )
        .order_by(s.id)
    )
    by_table = defaultdict(dict)
    for row in connection.execute(query).mappings():
        kind = row["supplement_type"]
        if kind != _SUPPLEMENT_KIND.get(row["source_type"]):
            continue
        if row["adoption_method"] != 1 and not (
            kind == 1 and row["adoption_method"] == 2
        ):
            continue
        key = (row["source_resume_id"], row["source_record_id"])
        by_table[row["source_type"]].setdefault(key, []).append(row)
    return by_table


def _freeze_skill_disclosures(connection: Connection, primary: int, rows: list) -> None:
    current = [row for row in rows if row["resume_id"] == primary]
    if not any(not row["proficiency_code"] for row in current):
        return
    doc, state, snapshot, skill = (
        r.resume.c,
        r.resume_archive_state.c,
        parse_snapshot.c,
        r.resume_skill.c,
    )
    archive = one(
        connection,
        select(state.profile_parse_task_id, state.confirmed_at)
        .select_from(r.resume_archive_source)
        .where(doc.id == primary, doc.is_deleted == 0),
    )
    if (
        not archive
        or not archive["profile_parse_task_id"]
        or not archive["confirmed_at"]
    ):
        return
    updated = dict(
        connection.execute(
            select(skill.id, skill.updated_at).where(
                skill.resume_id == primary, skill.is_deleted == 0
            )
        ).all()
    )
    query = select(
        snapshot.id,
        snapshot.finished_at,
        snapshot.parsed_json["profile"]["skills"].label("skills"),
        snapshot.parsed_json["evidence"].label("evidence"),
        snapshot.parsed_json["backfill"].label("backfill"),
        snapshot.raw_text,
    ).where(
        snapshot.batch_type == 1,
        snapshot.instance_id == primary,
        snapshot.status == ParseStatus.SUCCEEDED,
        snapshot.is_deleted == 0,
        snapshot.has_result == 1,
    )
    task_id = archive["profile_parse_task_id"]
    while task_id:
        parsed = one(connection, query.where(snapshot.id == task_id))
        if not parsed or not parsed["finished_at"]:
            break
        backfill = parsed["backfill"]
        indexes = None
        source_rows = current
        previous = None
        if backfill:
            # An accepted skill may have been appended at a different position.
            # Never derive a grade from an unapplied or disputed field.
            indexes = backfilled_skill_indexes(backfill)
            previous = backfill.get("previousProfileTaskId")
        elif parsed["finished_at"] == archive["confirmed_at"] and isinstance(
            parsed["skills"], list
        ):
            # Older archives were confirmed as a whole. Later backfills append
            # records. Their new rows do not invalidate the original collection.
            if task_id != archive["profile_parse_task_id"]:
                source_rows = current[: len(parsed["skills"])]
        else:
            break

        eligible = [
            row
            for row in source_rows
            if row["id"] in updated and updated[row["id"]] <= parsed["finished_at"]
        ]
        if indexes is None and len(eligible) != len(source_rows):
            break
        quotes = matched_skill_disclosures(
            eligible,
            parsed["skills"],
            parsed["evidence"],
            parsed["raw_text"],
            backfilled_indexes=indexes,
        )
        for row in eligible:
            if "disclosed_skill" not in row and (proof := quotes.get(row["id"])):
                row["disclosed_skill"] = {
                    "parse_task_id": parsed["id"],
                    "level": proof["level"],
                    "quote": _json_value(proof["quote"]),
                    "location": _json_value(proof["location"]),
                }
        token = str(previous or "")
        if not (
            0 < len(token) <= 20
            and token.isascii()
            and token.isdecimal()
            and 0 < int(token) < task_id
        ):
            break
        task_id = int(token)


def _coverage_input_counts(connection: Connection, primary, facts):
    basic, intent = r.resume_basic.c, r.resume_intent.c
    basic_fields = (
        "name",
        "gender_code",
        "birth_year",
        "birth_month",
        "current_location",
        "current_location_raw",
    )
    basic_row = (
        connection.execute(
            select(*(basic[key] for key in basic_fields)).where(
                basic.resume_id == primary, basic.is_deleted == 0
            )
        )
        .mappings()
        .one_or_none()
    )
    education = max(
        (row for row in facts["resume_education"] if row["resume_id"] == primary),
        key=lambda row: row["education_level"] or 0,
        default={},
    )
    basic_values = {key: None for key in basic_fields}
    basic_values.update(basic_row or {})
    raw_location = basic_values.pop("current_location_raw")
    if not basic_values["current_location"]:
        basic_values["current_location"] = raw_location
    basic_values.update(
        highest_education_level=education.get("education_level"),
        highest_degree_name=education.get("degree_name"),
        graduated_school_name=education.get("school_name"),
    )
    # Only the number of present contact types enters the portrait snapshot.
    contact_count = len(
        {
            row["contact_type"]
            for row in resume_contact_rows(connection, primary)
            if row["contact_type"] in (1, 2, 3) and row["value_cipher"]
        }
    )
    intents = connection.execute(
        select(*(intent[key] for key in _COVERAGE_INTENT_FIELDS)).where(
            intent.resume_id == primary,
            intent.is_deleted == 0,
        )
    ).mappings()
    return {
        "basic": basic_field_count(basic_values, contact_count),
        "intent": intent_count(intents),
    }


def _match_original_experience_evidence(
    facts, parsed_work, parsed_projects, evidence, contact_mask=_CONTACT_MASK
):
    from app.common.util.resume_platform_work import literal_description

    if not isinstance(evidence, list):
        return {}
    sections = {
        "work": (WORK, facts.get(WORK, ()), parsed_work),
        "projects": (PROJECT, facts.get(PROJECT, ()), parsed_projects),
    }
    accepted = defaultdict(list)
    for item in evidence:
        if not isinstance(item, dict) or not isinstance(item.get("field"), str):
            continue
        section, _, tail = item["field"].partition(".")
        index, _, field = tail.partition(".")
        quote = item.get("quote")
        if (
            section not in sections
            or field not in _ORIGINAL_EXPERIENCE_FIELDS
            or not index.isascii()
            or not index.isdecimal()
            or len(index) > 3
            or not isinstance(quote, str)
        ):
            continue
        table, applied, parsed = sections[section]
        index = int(index)
        if (
            not isinstance(parsed, list)
            or index >= len(applied)
            or index >= len(parsed)
        ):
            continue
        row = applied[index]
        original = parsed[index]
        if not isinstance(original, dict):
            continue
        identity = ("company_name", "position_title", "role_name", "project_name")
        if not any(row.get(anchor) for anchor in identity):
            continue
        anchors = (*identity, "start_date", "end_date")
        if any(row.get(anchor) != original.get(anchor) for anchor in anchors):
            continue
        field_name = _ORIGINAL_EXPERIENCE_FIELDS[field]
        value, original_value = row.get(field_name), original.get(field_name)
        if not isinstance(value, str) or not isinstance(original_value, str):
            continue
        value = contact_mask.text(value)
        quote = contact_mask.text(quote)
        if (
            not value
            or value != contact_mask.text(original_value)
            or (
                value not in quote
                and not (
                    field_name == "responsibilities"
                    and literal_description(quote, value)
                )
            )
        ):
            continue
        key = _experience_catalog_key(table, row)
        if len(accepted[key]) < 8:
            accepted[key].append(
                {
                    "field": field_name,
                    "quote": mask_credential_identifiers(quote)[:500],
                    "location": contact_mask.text(item.get("location"))
                    if isinstance(item.get("location"), str)
                    else None,
                }
            )
    return dict(accepted)


def _capture_original_evidence(connection, resume_id, facts, contact_mask):
    if not (facts.get(WORK) or facts.get(PROJECT)):
        return {}
    d, state, snapshot = r.resume.c, r.resume_archive_state.c, parse_snapshot.c
    parsed = one(
        connection,
        select(
            snapshot.id.label("parse_snapshot_id"),
            snapshot.parsed_json["profile"]["work"].label("work"),
            snapshot.parsed_json["profile"]["projects"].label("projects"),
            snapshot.parsed_json["evidence"].label("evidence"),
        )
        .select_from(
            r.resume_archive_source.join(
                parse_snapshot, state.profile_parse_task_id == snapshot.id
            )
        )
        .where(
            d.id == resume_id,
            snapshot.batch_type == 1,
            snapshot.instance_id == resume_id,
            snapshot.status == ParseStatus.SUCCEEDED,
            snapshot.has_result == 1,
            snapshot.is_deleted == 0,
        ),
    )
    if not parsed:
        return {}
    evidence = _match_original_experience_evidence(
        facts, parsed["work"], parsed["projects"], parsed["evidence"], contact_mask
    )
    return {
        key: [
            clip | {"parse_snapshot_id": parsed["parse_snapshot_id"]} for clip in clips
        ]
        for key, clips in evidence.items()
    }


def refresh_resume_portrait_knowledge(
    connection: Connection,
    resume_id: int,
    *,
    contacts=(),
    candidate_name=None,
) -> dict:
    """Freeze direct source facts and redacted evidence under the résumé lock."""
    facts = {}
    for model, fields in _FACT_COLUMNS.items():
        c = model.c
        order = [c.sort_no] if "sort_no" in c else []
        rows = connection.execute(
            select(c.id, c.resume_id, *_fact_fields(model, fields))
            .where(c.resume_id == resume_id, c.is_deleted == 0)
            .order_by(*order, c.id)
        ).mappings()
        facts[model.name] = [
            {key: _json_value(value) for key, value in row.items()} for row in rows
        ]
    binding = current_binding(connection, resume_id)
    frozen = {
        "talent_id": binding["talent_id"] if binding else None,
        "primary_resume_id": resume_id,
        "sources": [],
        "facts": facts,
    }
    from app.services.knowledge.fragments import compile_fields

    state = r.resume_archive_state.c
    source = one(
        connection,
        select(
            state.portrait_knowledge_snapshot,
            state.confirmed_at,
            state.profile_parse_task_id,
        ).where(state.resume_id == resume_id),
    )
    frozen["skill_fragments"] = compile_fields(
        facts,
        (source["portrait_knowledge_snapshot"] or {}).get("skill_fragments", {}),
        secrets=tuple(
            v for v in (candidate_name, *(contact.value for contact in contacts)) if v
        ),
    )
    resolve_fact_fields(connection, frozen, include_context=False)
    knowledge = _knowledge(
        connection, facts, resolved_fields=True, include_context=False
    )
    regions = {
        row[field]
        for source, field in (
            ("resume_basic", "current_city_code"),
            ("resume_intent", "expected_city_code"),
        )
        for row in facts[source]
        if row.get(field)
    }
    knowledge["region_paths"] = region_dictionary_labels(connection, regions).get(
        "regionPath", {}
    )
    frozen["knowledge"] = knowledge
    manifest = source_manifest(frozen)
    contact_mask = ResumeContactMask(contacts)
    model_redactions = {}
    if contact_mask.known:
        for table_name in (WORK, PROJECT, "resume_certificate", "resume_skill"):
            for row in facts.get(table_name, ()):
                redacted = {
                    field: safe
                    for field, value in row.items()
                    if isinstance(value, str)
                    and (safe := contact_mask.text(value)) != value
                }
                if redacted:
                    model_redactions[_experience_catalog_key(table_name, row)] = (
                        redacted
                    )
    snapshot = {
        "format": _KNOWLEDGE_SNAPSHOT_FORMAT,
        "skill_fragments": frozen["skill_fragments"],
        "knowledge": knowledge,
        "catalog_fields": manifest["catalog_fields"],
        "portrait_terms": frozen["portrait_terms"],
        "portrait_references": frozen["portrait_references"],
        "resume_review_sources": frozen["resume_review_sources"],
        "original_evidence": _capture_original_evidence(
            connection, resume_id, facts, contact_mask
        ),
        "model_redactions": model_redactions,
    }
    old_snapshot = source["portrait_knowledge_snapshot"] or {}
    if work_tags := old_snapshot.get("work_tag_keys"):
        snapshot["work_tag_keys"] = work_tags
    previous = old_snapshot.get("semantic")
    if previous:
        from app.services.resume.archive_semantics_review import (
            carry_archive_semantic_reviews,
            sync_archive_semantic_occurrences,
        )
        from app.services.resume.archive_semantics_store import (
            bind_semantic_experiences,
        )

        semantics = bind_semantic_experiences(facts, previous, None)
        if semantics is not None:
            carry_archive_semantic_reviews(previous, semantics)
            snapshot["semantic"] = semantics
        if source["confirmed_at"] is not None:
            sync_archive_semantic_occurrences(
                connection,
                resume_id,
                semantics,
                parse_task_id=source["profile_parse_task_id"],
                candidate_name=candidate_name,
            )
    connection.execute(
        update(r.resume_archive_state)
        .where(state.resume_id == resume_id)
        .values(portrait_knowledge_snapshot=snapshot)
    )
    return snapshot


def _restore_source_knowledge(frozen, snapshots):
    facts = frozen["facts"]
    selected = {
        (table_name, row["id"]) for table_name, rows in facts.items() for row in rows
    }
    experience_keys = {
        _experience_catalog_key(table_name, row)
        for table_name in (WORK, PROJECT)
        for row in facts.get(table_name, ())
    }
    knowledge, bindings, terms, references, review_sources = {}, {}, [], [], {}
    archived_semantics = {}
    partial_semantics = set()
    original_evidence, model_redactions = {}, {}
    primary = frozen["primary_resume_id"]
    source_ids = sorted(
        (source["resume_id"] for source in frozen["sources"]),
        key=lambda key: (key != primary, key),
    )
    for resume_id in source_ids:
        snapshot = snapshots.get(resume_id)
        if (
            not isinstance(snapshot, dict)
            or snapshot.get("format") != _KNOWLEDGE_SNAPSHOT_FORMAT
        ):
            raise MissingResumeKnowledgeSnapshot(str(resume_id))
        for key, fragment in snapshot.get("skill_fragments", {}).items():
            table, record, _ = key.split(".", 2)
            if (table, int(record)) in selected:
                frozen.setdefault("skill_fragments", {})[key] = fragment
        for category, entries in snapshot["knowledge"].items():
            target = knowledge.setdefault(category, {})
            for key, entry in entries.items():
                if category != "experience_classification" or key in experience_keys:
                    target.setdefault(key, entry)
        semantic = snapshot.get("semantic")
        if isinstance(semantic, dict) and semantic.get("version") == 1:
            for episode in semantic.get("experiences", ()):
                key = f"{resume_id}/{episode.get('sourceTable')}/{episode.get('sourceRowId')}"
                candidates = episode.get("candidates", [])
                if key in experience_keys and (
                    episode.get("status") == "completed" or candidates
                ):
                    archived_semantics[key] = candidates
                    if episode.get("status") != "completed":
                        partial_semantics.add(key)
        for table_name, rows in snapshot["catalog_fields"].items():
            bindings.setdefault(table_name, {}).update(rows)
        for term, reference in zip(
            snapshot["portrait_terms"], snapshot["portrait_references"], strict=True
        ):
            if term["catalog"] == "ethnicity":
                continue  # Legacy derived field, migrated to the résumé's disclosure.
            key = f"{resume_id}/{term['source_type']}/{term['source_record_id']}"
            if (
                key in archived_semantics
                and key not in partial_semantics
                and term["catalog"] in {"industry", "position", "skill"}
                and "EXPERIENCE" not in term["qualifiers"]
            ):
                continue  # The résumé's semantic pipeline owns these review entries.
            if (term["source_type"], term["source_record_id"]) in selected:
                terms.append(term)
                references.append(reference)
        review_sources.update(snapshot.get("resume_review_sources", {}))
        original_evidence.update(snapshot.get("original_evidence", {}))
        model_redactions.update(snapshot.get("model_redactions", {}))
    if archived_semantics:
        knowledge["archived_semantics"] = archived_semantics
        if partial_semantics:
            knowledge["partial_archive_semantics"] = sorted(partial_semantics)
        for candidates in archived_semantics.values():
            for candidate in candidates:
                code = candidate["conceptCode"]
                knowledge.setdefault(candidate["catalog"], {}).setdefault(
                    code,
                    {
                        "label": candidate["name"],
                        "reference": code,
                        "qualifier": candidate.get("qualifier"),
                    },
                )
    _restore_catalog_fields(facts, {"catalog_fields": bindings})
    for table_name in (WORK, PROJECT, "resume_certificate", "resume_skill"):
        for row in facts.get(table_name, ()):
            locator = _experience_catalog_key(table_name, row)
            if evidence := original_evidence.get(locator):
                row["original_evidence"] = evidence
            if redacted := model_redactions.get(locator):
                row["model_redactions"] = redacted
    locators = {f"{table_name}.{record_id}" for table_name, record_id in selected}
    frozen.update(
        knowledge=knowledge,
        portrait_terms=terms,
        portrait_references=references,
        resume_review_sources={
            occurrence: locator
            for occurrence, locator in review_sources.items()
            if locator in locators
        },
    )


def _freeze_skill_kinds(connection, frozen):
    """Preserve the raw type. Only a unique, still active binding may refine it."""
    pending = []
    terms = frozen["knowledge"].get("skill", {})
    for row in frozen["facts"].get("resume_skill", ()):
        term = terms.get(row.get("concept_code"))
        expected = {"TOOL"} if row.get("skill_type") == 2 else {"SKILL", "METHOD"}
        if not term or term.get("qualifier") in expected:
            continue
        original = row.get("skill_name")
        if same_skill_spelling(
            original, term["label"], term.get("qualifier"), expected
        ):
            pending.append((row, term, resume_lookup_key(original)))
    if not pending:
        return
    matches = defaultdict(set)
    for entry in _catalog_entries(
        connection,
        CATALOGS["skill"],
        names={row["skill_name"] for row, _, _ in pending},
    ):
        for name in (entry["concept_name"], *(entry["aliases"] or ())):
            if isinstance(name, str):
                matches[resume_lookup_key(name)].add(
                    (entry["concept_code"], entry["skill_kind"], entry["concept_name"])
                )
    for row, term, key in pending:
        if matches[key] == {(row["concept_code"], term["qualifier"], term["label"])}:
            row["resolved_skill_kind"] = term["qualifier"]


def _enrich_selected_experiences(connection, frozen):
    """Extract deterministic contextual clues only after talent source selection."""
    # Previously unmatched skill names can acquire an unambiguous alias after confirmation.
    if not any(
        frozen["facts"].get(key) for key in (WORK, PROJECT, "resume_self_evaluation")
    ) and not any(
        row.get("skill_name") and not row.get("concept_code")
        for row in frozen["facts"].get("resume_skill", ())
    ):
        return
    resolve_fact_fields(connection, frozen)
    knowledge = frozen["knowledge"]
    context = _knowledge(
        connection,
        frozen["facts"],
        resolved_fields=True,
        primary_resume_id=frozen["primary_resume_id"],
        confirmed_companies=knowledge.get("company"),
    )
    for category in (
        "experience_classification",
        "career_industry_terms",
        "project_industry_terms",
        "work_industry_terms",
    ):
        knowledge.pop(category, None)
    for category, entries in context.items():
        target = knowledge.setdefault(category, {})
        for key, entry in entries.items():
            if category in CATALOGS and key in target:
                # New context attributes can supplement a standard reference.
                # The confirmed source owns the reference's observed fields.
                target[key] = entry | target[key]
            else:
                target.setdefault(key, entry)

    complete = knowledge.get("archived_semantics", {}).keys() - set(
        knowledge.get("partial_archive_semantics", ())
    )
    if complete:
        covered_skills = {
            (scope, resume_lookup_key(term[name]))
            for scope in complete
            for term in knowledge["archived_semantics"][scope]
            if term["catalog"] == "skill"
            for name in ("rawTerm", "lookupTerm", "name")
            if term.get(name)
        }
        pending = [
            (term, reference)
            for term, reference in zip(
                frozen["portrait_terms"], frozen["portrait_references"], strict=True
            )
            if (
                f"{term['source_resume_id']}/{term['source_type']}/{term['source_record_id']}"
                not in complete
                or term["catalog"] not in {"industry", "position", "skill"}
                or "EXPERIENCE" in term["qualifiers"]
                or (
                    term["catalog"] == "skill"
                    and (
                        f"{term['source_resume_id']}/{term['source_type']}/{term['source_record_id']}",
                        resume_lookup_key(term["original"]),
                    )
                    not in covered_skills
                )
            )
        ]
        frozen["portrait_terms"] = [term for term, _ in pending]
        frozen["portrait_references"] = [reference for _, reference in pending]


def _primary_residence(connection, primary, revision, rows):
    """Resolve only the primary's current residence, never an intent or a former job."""
    from app.services.talent.profile.residence import (
        residence_code,
        stated_current_city,
    )

    basic = next((row for row in rows if row["resume_id"] == primary), None)
    if not basic or basic.get("current_city_code"):
        return None
    for field in ("current_location_raw", "current_location"):
        if label := basic.get(field):
            if code := residence_code(connection, label):
                return {"code": code, "label": label, "field": field}
            return None
    # Do not restore a field that a reviewer cleared, or use the most recent
    # parse attempt in place of the snapshot bound to this confirmed revision.
    if revision != 1:
        return None
    source = _original_primary(connection, primary, revision)
    if source and (cell := stated_current_city(connection, source.raw_text)):
        return cell | {"snapshot_id": source.id, "field": "raw_text"}
    return None


def _original_primary(connection, primary, revision, *, pdf_disclosures=False):
    state, document, snap = r.resume_archive_state.c, r.resume.c, parse_snapshot.c
    return one(
        connection,
        select(
            snap.id,
            snap.raw_text,
            snap.parsed_json["source_text_truncated"].as_boolean().label("truncated"),
            snap.parsed_json["warnings"].label("warnings"),
            state.manual_profile_protection,
        )
        .select_from(
            r.resume.join(r.resume_archive_state, state.resume_id == document.id).join(
                parse_snapshot, snap.id == state.profile_parse_task_id
            )
        )
        .where(
            document.id == primary,
            document.is_deleted == 0,
            state.confirmed_at.is_not(None),
            state.revision == revision,
            document.file_extension == "pdf"
            if pdf_disclosures
            else state.manual_profile_protection.is_(None),
            state.backfill_review_task_id.is_(None),
            snap.batch_type == 1,
            snap.instance_id == primary,
            snap.status == ParseStatus.SUCCEEDED,
            snap.has_result == 1,
            snap.is_deleted == 0,
            snap.sha256 == document.sha256,
        ),
    )


def disclosure_snapshot(connection, owner, revision):
    """Recheck the adopted PDF, not the latest attempt or an unconfirmed backfill."""
    row = _original_primary(connection, owner, revision, pdf_disclosures=True)
    if (
        not row
        or not row["raw_text"]
        or row["truncated"] is not False
        or any("多人" in w or "非简历" in w for w in row["warnings"] or ())
    ):
        return None
    return row


def _attach_label_proofs(connection, frozen):
    """Recover only display evidence, never change editable or matchable facts."""
    owner = frozen["primary_resume_id"]
    work = [row for row in frozen["facts"].get(WORK, ()) if row["resume_id"] == owner]
    missing = {
        row["id"]
        for row in work
        if not any(
            row.get(k)
            for k in ("responsibilities", "work_content", "work_achievements")
        )
    }
    if not missing:
        return
    revision = next(s["revision"] for s in frozen["sources"] if s["resume_id"] == owner)
    source = _original_primary(connection, owner, revision)
    if (
        not source
        or source["truncated"] is not False
        or any("多人" in w or "非简历" in w for w in source["warnings"] or ())
        or not platform_export(source["raw_text"])
    ):
        return
    for index, desc in platform_descriptions(source["raw_text"], work).items():
        row = work[index]
        if row["id"] not in missing:
            continue
        line = source["raw_text"].count("\n", 0, desc.offset) + 1
        frozen.setdefault("label_work_proofs", {})[
            _experience_catalog_key(WORK, row)
        ] = {
            "quote": mask_credential_identifiers(_CONTACT_MASK.text(desc.value)),
            "parse_snapshot_id": source["id"],
            "location": f"第 {line} 行",
        }


def resume_label_inputs(connection, archive, profile, record_ids):
    """The résumé drawer owns a single revision, never a talent's supplements."""
    owner = archive["id"]
    data = {
        "primary_resume_id": owner,
        "sources": [{"resume_id": owner, "revision": archive["revision"]}],
        "facts": {},
        "knowledge": {},
    }
    # read_profile returned these records and their IDs in the same order.
    # Reuse exactly the text displayed by the drawer for offset validation.
    for key, model in (
        ("work", r.resume_work_experience),
        ("projects", r.resume_project_experience),
    ):
        fields = set(_FACT_COLUMNS[model].split())
        items, ids = getattr(profile, key) or [], record_ids.get(key, [])
        if len(items) != len(ids):
            continue
        data["facts"][model.name] = [
            entry.model_dump(mode="json", by_alias=False, include=fields)
            | {"id": int(record_id), "resume_id": owner}
            for entry, record_id in zip(items, ids, strict=True)
        ]
    evaluation = profile.evaluation.model_dump(
        include=set(_FACT_COLUMNS[_evaluations].split()), exclude_none=True
    )
    if evaluation:
        # Self-evaluation has no public row ID. Use the same source identity
        # as the portrait, including archives predating evaluation_metadata.
        record_id = (archive.get("evaluation_metadata") or {}).get("source_id")
        if not record_id:
            c = r.resume_basic.c
            record_id = connection.scalar(
                select(c.id).where(c.resume_id == owner, c.is_deleted == 0)
            )
        if record_id:
            data["facts"][_evaluations.name] = [
                evaluation | {"id": int(record_id), "resume_id": owner}
            ]
    snapshot = archive.get("portrait_knowledge_snapshot") or {}
    if snapshot.get("format") == _KNOWLEDGE_SNAPSHOT_FORMAT:
        _restore_source_knowledge(data, {owner: snapshot})
    if archive.get("confirmed_at"):
        _attach_label_proofs(connection, data)
    return data


def resume_label_publication(connection, owner, archive):
    """Candidate for the normal publication visibility and revision checks."""
    t, p = talent.c, talent_portrait.c
    return one(
        connection,
        select(
            t.id,
            t.state,
            t.resume_primary_id.label("primary_resume_id"),
            p.state.label("profile_state"),
            p.profile_version,
            p.build_meta["labels"].label("label_metadata"),
        )
        .select_from(talent.join(talent_portrait, p.talent_id == t.id))
        .where(
            t.id == owner,
            t.is_deleted == 0,
            t.resume_primary_id == archive["id"],
            p.published_resume_id == archive["id"],
            p.published_resume_revision == archive["revision"],
            p.is_deleted == 0,
            available_talent(),
        ),
    )


def freeze_inputs(
    connection: Connection, talent_id: int, *, published_manifest=None
) -> dict | None:
    """Read one consistent snapshot (caller uses REPEATABLE READ or serializes writers)."""
    t, b, d, state = talent.c, talent_resume.c, r.resume.c, r.resume_archive_state.c
    owners = (
        connection.execute(
            select(
                d.id.label("resume_id"),
                d.file_extension,
                state.revision,
                state.confirmed_at,
                state.work_confirmed_at,
                state.portrait_knowledge_snapshot,
                t.resume_primary_id,
            )
            .select_from(
                talent.join(talent_resume, b.talent_id == t.id).join(
                    r.resume_archive_source, d.id == b.resume_id
                )
            )
            .where(
                t.id == talent_id,
                t.is_deleted == 0,
                available_talent(),
                b.is_deleted == 0,
                d.is_deleted == 0,
                state.confirmed_at.is_not(None),
                d.status != ResumeStatus.FAILED,
            )
            .order_by(d.id)
        )
        .mappings()
        .all()
    )
    sources = {row["resume_id"]: row["revision"] for row in owners}
    primary = owners[0]["resume_primary_id"] if owners else None
    if primary not in sources:
        return None
    main = next(row for row in owners if row["resume_id"] == primary)
    work_cutoff = main["work_confirmed_at"] or main["confirmed_at"]
    adopted = _adopted(connection, talent_id, sources.keys() - {primary})
    published_supplements = (
        set(published_manifest.get("supplement_ids", ()))
        if published_manifest is not None
        else None
    )
    facts = {}
    used = {primary}
    for model, fields in _FACT_COLUMNS.items():
        c = model.c
        adoptions = adopted.get(model.name, {})
        scope = c.resume_id == primary
        if adoptions:
            scope = or_(scope, c.id.in_([item_id for _, item_id in adoptions]))
        query = select(c.id, c.resume_id, *_fact_fields(model, fields)).where(
            scope, c.is_deleted == 0
        )
        sort = [c.sort_no] if "sort_no" in c else []
        rows = connection.execute(query.order_by(c.resume_id, *sort, c.id)).mappings()
        material = []
        for row in rows:
            item = {key: _json_value(value) for key, value in row.items()}
            if row["resume_id"] != primary:
                approvals = adoptions.get((row["resume_id"], row["id"]), [])
                expected = source_content_hash(model.name, item)
                valid = [
                    entry
                    for entry in approvals
                    if entry["source_content_hash"] == expected
                    and (
                        published_supplements is None
                        or entry["id"] in published_supplements
                    )
                ]
                if not valid:
                    continue
                item["supplement_id"] = valid[0]["id"]
                item["supplement_ids"] = [entry["id"] for entry in valid]
                used.add(row["resume_id"])
            material.append(item)
        facts[model.name] = material
    # The editable archive retains its IDs. Suppress only original study
    # fragments for the same owner, before any duration, facet or label is made.
    study = education_misreads(
        facts[WORK], [e for e in facts["resume_education"] if e["resume_id"] == primary]
    )
    excluded = {i for i in study if facts[WORK][i]["resume_id"] == primary}
    if excluded:
        facts[WORK] = [row for i, row in enumerate(facts[WORK]) if i not in excluded]
    _freeze_skill_disclosures(connection, primary, facts["resume_skill"])
    frozen = {
        "talent_id": talent_id,
        "primary_resume_id": primary,
        "work_confirmed_on": work_cutoff.date().isoformat(),
        "sources": [
            {"resume_id": key, "revision": sources[key]} for key in sorted(used)
        ],
        "facts": facts,
    }
    if excluded:
        frozen["excluded_study_work"] = True
    if excluded or not (published_manifest or {}).get("coverage_scores"):
        frozen["coverage_input_counts"] = _coverage_input_counts(
            connection, primary, facts
        )
    if published_manifest is not None:
        if main["file_extension"] == "pdf":
            frozen["read_pdf_disclosures"] = True
        _restore_catalog_fields(facts, published_manifest)
        frozen["knowledge"] = published_manifest.get("knowledge", {})
        residence = published_manifest.get("primary_residence")
    else:
        _restore_source_knowledge(
            frozen,
            {row["resume_id"]: row["portrait_knowledge_snapshot"] for row in owners},
        )
        _enrich_selected_experiences(connection, frozen)
        _freeze_skill_kinds(connection, frozen)
        residence = _primary_residence(
            connection, primary, sources[primary], facts["resume_basic"]
        )
    if residence:
        frozen["primary_residence"] = residence
    _attach_label_proofs(connection, frozen)
    from app.dao.talent.reviewed_facts import freeze

    freeze(connection, frozen)
    return frozen


def _restore_catalog_fields(facts, manifest):
    """Restore only the reference fields recorded by the published generation."""
    for table_name, rows in facts.items():
        bindings = manifest.get("catalog_fields", {}).get(table_name, {})
        for row in rows:
            row.update(bindings.get(str(row["id"]), {}))


def source_manifest(frozen: dict, dimensions=None, *, occupational_facts=None) -> dict:
    """Retain source identities and the edition of the KB used for these facts."""
    fields = set(_CATALOG_FIELDS) | {
        "concept_code",
        "resolved_skill_kind",
        "practice_skill_codes",
        "context_industry_codes",
    }
    bindings = {}
    for table_name, rows in frozen["facts"].items():
        for row in rows:
            resolved = {key: row[key] for key in fields if key in row}
            if resolved:
                bindings.setdefault(table_name, {})[str(row["id"])] = resolved
    manifest = {
        "primary_resume_id": frozen["primary_resume_id"],
        "sources": frozen["sources"],
        "knowledge": frozen["knowledge"],
        "catalog_fields": bindings,
        "supplement_ids": sorted(
            {
                key
                for rows in frozen["facts"].values()
                for row in rows
                for key in row.get("supplement_ids", [])
            }
        ),
    }
    if frozen.get("reviewed_facts"):
        manifest["reviewed_fact_digest"] = input_digest(frozen["reviewed_facts"]).hex()
    if frozen.get("resume_review_sources"):
        manifest["resume_review_sources"] = frozen["resume_review_sources"]
    if frozen.get("primary_residence"):
        manifest["primary_residence"] = frozen["primary_residence"]
    if occupational_facts is not None:
        manifest["occupational_facts"] = occupational_facts
    if dimensions is not None:
        manifest["coverage_scores"] = coverage_scores(frozen, dimensions)
        facets = {}
        for key, items in dimensions.items():
            labels = dict.fromkeys(_CONTACT_MASK.text(item["label"]) for item in items)
            observed = {
                (ref["source_type"], ref["source_resume_id"], ref["source_record_id"])
                for item in items
                for ref in item["evidence"]
            }
            facets[key] = {
                "values": list(labels)[:2],
                "count": len(items),
                "score": min(len(observed), 5) or None,
            }
        manifest["preview"] = {
            "facets": facets,
            "skills": list(
                dict.fromkeys(
                    _CONTACT_MASK.text(item["label"])
                    for item in dimensions["skill_method"]
                )
            )[:3],
        }
    return manifest


def validate_evidence(frozen: dict, dimensions: dict) -> None:
    """Reject a portrait whose item lacks evidence on a frozen résumé row."""
    if set(dimensions) != set(DIMENSION_KEYS):
        raise ValueError(
            "A published portrait needs a result for each of its seven dimensions."
        )
    allowed = {
        (source_type, row["resume_id"], row["id"])
        for source_type, rows in frozen["facts"].items()
        if source_type in {model.name for model in _FACT_COLUMNS}
        for row in rows
    }
    for items in dimensions.values():
        for item in items:
            evidence = item.get("evidence", [])
            if not evidence:
                raise ValueError(
                    "Every published dimension item needs structured source evidence."
                )
            for ref in evidence:
                locator = (
                    ref["source_type"],
                    ref["source_resume_id"],
                    ref["source_record_id"],
                )
                snippet = ref["snippet"]
                if (
                    locator not in allowed
                    or not isinstance(snippet, str)
                    or not snippet.strip()
                    or len(snippet) > 500
                ):
                    raise ValueError(
                        "Evidence must refer to a frozen résumé row and contain a bounded excerpt."
                    )
