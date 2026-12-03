"""Freeze structured résumé facts for a portrait. All operations share the caller's transaction."""

import json
from collections import defaultdict
from datetime import date, datetime
from decimal import Decimal
from hashlib import sha256
from unicodedata import normalize

from sqlalchemy import JSON, column, func, or_, select, table, update
from sqlalchemy.engine import Connection

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.util.database_util import database_now, one
from app.common.util.project_industry_context import (
    career_industry_contexts,
    project_contexts,
    resolve_catalog_terms,
    work_industry_contexts,
)
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_skill_levels import (
    backfilled_skill_indexes,
    matched_skill_disclosures,
)
from app.dao.talent_construction import available_talent
from app.models import resume as r
from app.models.knowledge import CATALOGS, kb_entity_listing
from app.models.talent import talent, talent_profile_supplement, talent_resume
from app.services.talent.profile_coverage import (
    basic_field_count,
    coverage_scores,
    intent_count,
)
from app.services.talent.profile_terms import resolve_fact_fields

# A new résumé column does not become a generator input until explicitly selected.
_FACT_COLUMNS = {
    r.resume_basic: "ethnicity ethnicity_raw work_start_year work_start_month work_start_year_inferred total_work_months",
    r.resume_work_experience: (
        "sort_no start_date end_date start_precision end_precision is_ongoing company_id "
        "company_name position_title role_name industry_name function_name employment_type "
        "department_name work_city team_size responsibilities work_content work_achievements "
        "position_concept_code industry_concept_code function_concept_code"
    ),
    r.resume_project_experience: (
        "sort_no work_experience_id start_date end_date start_precision end_precision is_ongoing "
        "project_name company_id company_name position_title role_name industry_name function_name "
        "responsibilities project_content project_achievements tech_stack position_concept_code "
        "industry_concept_code function_concept_code"
    ),
    r.resume_education: (
        "sort_no start_date end_date start_precision end_precision is_ongoing school_id school_name "
        "major_name major_concept_code degree_name education_level is_full_time coursework activity_description"
    ),
    r.resume_skill: (
        "sort_no skill_type skill_name concept_code proficiency_code years_of_experience last_used_date"
    ),
    r.resume_language: "sort_no language_name ability_name concept_code proficiency_code proficiency_text valid_until",
    r.resume_certificate: "sort_no certificate_id certificate_name issuer_name issued_on valid_from valid_until",
    r.resume_award: "sort_no award_name issuer_name awarded_on valid_until description",
    r.resume_self_evaluation: "strengths specialties summary",
    r.resume_intent: (
        "sort_no is_primary expected_title expected_city expected_industry expected_function "
        "expected_job_type salary_text salary_min salary_max salary_currency salary_period salary_months "
        "notice_period_days expected_position_concept_code expected_industry_concept_code "
        "expected_function_concept_code expected_city_code"
    ),
}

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
    "function_concept_code": "function",
    "expected_position_concept_code": "position",
    "expected_industry_concept_code": "industry",
    "expected_function_concept_code": "function",
    "certificate_id": "certificate",
    "ethnicity_code": "ethnicity",
    "management_concept_code": "skill",
}
_CONTACT_MASK = ResumeContactMask([])
_COVERAGE_BASIC_FIELDS = (
    "name",
    "gender_code",
    "birth_year",
    "birth_month",
    "highest_education_level",
    "highest_degree_name",
    "graduated_school_name",
    "current_location",
)
_COVERAGE_INTENT_FIELDS = (
    "expected_title",
    "expected_position_concept_code",
    "expected_city",
    "expected_city_code",
    "expected_city_raw",
    "expected_industry",
    "expected_industry_concept_code",
    "expected_function",
    "expected_function_concept_code",
    "expected_job_type",
    "salary_text",
    "salary_min",
    "salary_max",
    "notice_period_days",
)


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
    return input_digest(
        {key: _json_value(row.get(key)) for key in fields.split() if key != "sort_no"}
    )


def revoke_changed_supplements(connection, resume_id, actor):
    """After a source edit, retire decisions whose adopted row changed or disappeared."""
    s = talent_profile_supplement.c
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
                select(c.id, *(c[key] for key in columns.split())).where(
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
            update(talent_profile_supplement)
            .where(s.id.in_(stale))
            .values(
                is_deleted=s.id,
                revoked_at=database_now(connection),
                revoked_by=actor,
                revoke_reason="采纳的来源明细已变更或撤回",
                updated_by=actor,
            )
        )


def _read_catalog(
    connection: Connection, name: str, references: set, *, hierarchy=False
) -> dict:
    if not references:
        return {}
    spec = CATALOGS[name]
    keys = {"id", spec.reference, spec.label, "state", "is_deleted"}
    if spec.qualifier:
        keys.add(spec.qualifier)
    if name == "school":
        keys.update(("school_level", "is_985", "is_211", "is_double"))
    if name == "certificate":
        keys.add("certificate_type")
    if name == "industry":
        keys.add("level_no")
    hierarchy_fields = {"level_no", "parent_code"} if hierarchy else set()
    if hierarchy and name in {"position", "function"}:
        hierarchy_fields.add("standard_code")
    keys.update(hierarchy_fields)
    extra = (
        [column("industry_json", JSON), column("aliases", JSON)]
        if name == "company"
        else []
    )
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
            item.update(
                {
                    key: row[key]
                    for key in ("school_level", "is_985", "is_211", "is_double")
                }
            )
        if name == "company":
            item["industry_json"] = row["industry_json"]
            item["aliases"] = row["aliases"]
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


def _freeze_listings(connection, knowledge):
    entries = [(name, list(knowledge.get(name, {}))) for name in ("school", "company")]
    c = kb_entity_listing.c
    filters = [
        (c.catalog == name) & c.entity_id.in_(ids) for name, ids in entries if ids
    ]
    if not filters:
        return
    rows = connection.execute(
        select(
            c.catalog,
            c.entity_id,
            c.listing_key,
            c.listing_name,
            c.edition_year,
            c.rank_no,
            c.is_tied,
            c.source_url,
        )
        .where(or_(*filters), c.is_deleted == 0, c.state == 1)
        .order_by(c.catalog, c.entity_id, c.listing_key, c.edition_year.desc())
    ).mappings()
    for entry in rows:
        entity = knowledge[entry["catalog"]][str(entry["entity_id"])]
        listings = entity.setdefault("listings", {})
        listings.setdefault(
            entry["listing_key"],
            {
                k: entry[k]
                for k in (
                    "listing_name",
                    "edition_year",
                    "rank_no",
                    "is_tied",
                    "source_url",
                )
            },
        )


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


def _knowledge(connection: Connection, facts: dict, *, resolved_fields=False) -> dict:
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
    project_names = {
        name
        for project in facts.get("resume_project_experience", ())
        for _, names in project_contexts(project)
        for name in names
    }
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
    if resolved_fields:
        work_names.clear()
    career_names = {
        name
        for rows in (work, facts.get("resume_project_experience", ()))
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
    for company in result["company"].values():
        items = company["industry_json"]
        if isinstance(items, list):
            refs["industry"].update(code for code in items if isinstance(code, str))
    for name, values in sorted(refs.items()):
        # A target comparison needs the enabled canonical families in this edition.
        hierarchy = name in {"industry", "position", "function"} and any(
            row.get(f"expected_{name}_concept_code")
            for row in facts.get("resume_intent", ())
        )
        entries = _read_catalog(connection, name, values, hierarchy=hierarchy)
        if hierarchy:
            queried = set(values)
            batch = entries
            while parents := {
                code
                for term in batch.values()
                for key in ("parent_code", "standard_code")
                if (code := term.get(key)) and code not in queried
            }:
                queried.update(parents)
                batch = _read_catalog(connection, name, parents, hierarchy=True)
                entries.update(batch)
        result[name] = entries
    _freeze_listings(connection, result)
    return result


def _adopted(connection: Connection, talent_id: int, other_sources: set) -> dict:
    if not other_sources:
        return {}
    s = talent_profile_supplement.c
    query = (
        select(talent_profile_supplement)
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
    doc, task, snapshot, skill = (
        r.resume.c,
        r.resume_parse_task.c,
        r.resume_parse_snapshot.c,
        r.resume_skill.c,
    )
    archive = one(
        connection,
        select(doc.profile_parse_task_id, doc.confirmed_at).where(
            doc.id == primary, doc.is_deleted == 0
        ),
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
    query = (
        select(
            task.id,
            task.finished_at,
            snapshot.parsed_json["profile"]["skills"].label("skills"),
            snapshot.parsed_json["evidence"].label("evidence"),
            snapshot.parsed_json["backfill"].label("backfill"),
            snapshot.raw_text,
        )
        .select_from(
            r.resume_parse_task.join(
                r.resume_parse_snapshot, snapshot.parse_task_id == task.id
            )
        )
        .where(
            task.resume_id == primary,
            task.is_deleted == 0,
            task.status == ParseStatus.SUCCEEDED,
            snapshot.is_deleted == 0,
        )
    )
    task_id = archive["profile_parse_task_id"]
    while task_id:
        parsed = one(connection, query.where(task.id == task_id))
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


def _coverage_input_counts(connection: Connection, owner, primary):
    contact, intent = r.resume_contact.c, r.resume_intent.c
    # Only the number of present contact types enters the portrait snapshot.
    contact_count = connection.scalar(
        select(func.count(contact.contact_type.distinct())).where(
            contact.resume_id == primary,
            contact.is_deleted == 0,
            contact.contact_type.in_((1, 2, 3)),
            func.length(contact.value_cipher) > 0,
        )
    )
    intents = connection.execute(
        select(*(intent[key] for key in _COVERAGE_INTENT_FIELDS)).where(
            intent.resume_id == primary,
            intent.is_deleted == 0,
        )
    ).mappings()
    return {
        "basic": basic_field_count(owner, contact_count),
        "intent": intent_count(intents),
    }


def freeze_inputs(
    connection: Connection, talent_id: int, *, published_manifest=None
) -> dict | None:
    """Read one consistent snapshot (caller uses REPEATABLE READ or serializes writers)."""
    t, b, d = talent.c, talent_resume.c, r.resume.c
    owners = (
        connection.execute(
            select(
                d.id.label("resume_id"),
                d.revision,
                t.resume_primary_id,
                *(t[key] for key in _COVERAGE_BASIC_FIELDS),
            )
            .select_from(
                talent.join(talent_resume, b.talent_id == t.id).join(
                    r.resume, d.id == b.resume_id
                )
            )
            .where(
                t.id == talent_id,
                t.tenant_id == 0,
                t.is_deleted == 0,
                available_talent(),
                b.is_deleted == 0,
                d.is_deleted == 0,
                d.confirmed_at.is_not(None),
                d.status != ResumeStatus.INVALID,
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
        query = select(c.id, c.resume_id, *(c[f] for f in fields.split())).where(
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
    _freeze_skill_disclosures(connection, primary, facts["resume_skill"])
    frozen = {
        "talent_id": talent_id,
        "primary_resume_id": primary,
        "sources": [
            {"resume_id": key, "revision": sources[key]} for key in sorted(used)
        ],
        "facts": facts,
    }
    if not (published_manifest or {}).get("coverage_scores"):
        frozen["coverage_input_counts"] = _coverage_input_counts(
            connection, owners[0], primary
        )
    if published_manifest is not None and "knowledge" in published_manifest:
        _restore_catalog_fields(facts, published_manifest)
        frozen["knowledge"] = published_manifest["knowledge"]
    else:
        if published_manifest is None:
            resolve_fact_fields(connection, frozen)
        frozen["knowledge"] = _knowledge(
            connection, facts, resolved_fields=published_manifest is None
        )
    return frozen


def _restore_catalog_fields(facts, manifest):
    """Restore only the reference fields recorded by the published generation."""
    for table_name, rows in facts.items():
        bindings = manifest.get("catalog_fields", {}).get(table_name, {})
        for row in rows:
            row.update(bindings.get(str(row["id"]), {}))


def source_manifest(frozen: dict, dimensions=None) -> dict:
    """Retain source identities and the edition of the KB used for these facts."""
    fields = set(_CATALOG_FIELDS) | {
        "concept_code",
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
    if frozen.get("resume_review_sources"):
        manifest["resume_review_sources"] = frozen["resume_review_sources"]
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
