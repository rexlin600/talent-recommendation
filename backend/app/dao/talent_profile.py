"""Structured, versioned portrait data. All operations share the caller's transaction."""

import json
from collections import defaultdict
from datetime import date, datetime
from decimal import Decimal
from hashlib import sha256
from unicodedata import normalize

from sqlalchemy import JSON, column, func, insert, or_, select, table
from sqlalchemy.engine import Connection

from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.util.database_util import one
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
from app.models.talent.profile_versioning import (
    DIMENSION_TABLES,
    talent_profile_version,
    talent_profile_version_evidence,
)

# A new résumé column does not become a generator input until explicitly selected.
_FACT_COLUMNS = {
    r.resume_basic: "work_start_year work_start_month work_start_year_inferred total_work_months",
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
}
_CONTACT_MASK = ResumeContactMask([])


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


def _read_catalog(connection: Connection, name: str, references: set) -> dict:
    if not references:
        return {}
    spec = CATALOGS[name]
    keys = {"id", spec.reference, spec.label, "state", "is_deleted"}
    if spec.qualifier:
        keys.add(spec.qualifier)
    if name == "school":
        keys.update(("is_985", "is_211", "is_double"))
    if name == "certificate":
        keys.add("certificate_type")
    if name == "industry":
        keys.add("level_no")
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
            item.update({flag: row[flag] for flag in ("is_985", "is_211", "is_double")})
        if name == "company":
            item["industry_json"] = row["industry_json"]
            item["aliases"] = row["aliases"]
        if name == "certificate":
            item["certificate_type"] = row["certificate_type"]
        if name == "industry":
            item["level_no"] = row["level_no"]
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


def _knowledge(connection: Connection, facts: dict) -> dict:
    refs = defaultdict(set)
    for source_type, rows in facts.items():
        for row in rows:
            for field, name in _CATALOG_FIELDS.items():
                if row.get(field):
                    refs[name].add(row[field])
            if row.get("concept_code"):
                name = {"resume_skill": "skill", "resume_language": "language"}[
                    source_type
                ]
                refs[name].add(row["concept_code"])
    work = facts.get("resume_work_experience", ())
    employers = _exact_work_employers(connection, work)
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
        result[name] = _read_catalog(connection, name, values)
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


def freeze_inputs(connection: Connection, talent_id: int) -> dict | None:
    """Read one consistent snapshot (caller uses REPEATABLE READ or serializes writers)."""
    t, b, d = talent.c, talent_resume.c, r.resume.c
    owners = (
        connection.execute(
            select(d.id.label("resume_id"), d.revision, t.resume_primary_id)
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
        if model is r.resume_intent:
            query = query.where(c.is_primary == 1)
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
                ]
                if not valid:
                    continue
                item["supplement_id"] = valid[0]["id"]
                item["supplement_ids"] = [entry["id"] for entry in valid]
                used.add(row["resume_id"])
            material.append(item)
        facts[model.name] = material
    _freeze_skill_disclosures(connection, primary, facts["resume_skill"])
    return {
        "talent_id": talent_id,
        "primary_resume_id": primary,
        "sources": [
            {"resume_id": key, "revision": sources[key]} for key in sorted(used)
        ],
        "facts": facts,
        "knowledge": _knowledge(connection, facts),
    }


def _version_rows(frozen: dict, dimensions: dict) -> tuple[dict, list]:
    if set(dimensions) != set(DIMENSION_TABLES):
        raise ValueError(
            "A published portrait needs a result for each of its seven dimensions."
        )
    allowed = {
        (source_type, row["resume_id"], row["id"])
        for source_type, rows in frozen["facts"].items()
        if source_type in {model.name for model in _FACT_COLUMNS}
        for row in rows
    }
    payloads = {}
    references = []
    for name, items in dimensions.items():
        payloads[name] = []
        for number, item in enumerate(items, start=1):
            payload = {key: value for key, value in item.items() if key != "evidence"}
            evidence = item.get("evidence", [])
            if not evidence:
                raise ValueError(
                    "Every published dimension item needs structured source evidence."
                )
            payloads[name].append({"item_no": number, "payload": payload})
            for index, ref in enumerate(evidence, start=1):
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
                references.append(
                    {
                        "dimension": name,
                        "item_no": number,
                        "evidence_no": index,
                        "source_type": locator[0],
                        "source_resume_id": locator[1],
                        "source_record_id": locator[2],
                        "snippet": _CONTACT_MASK.text(snippet),
                    }
                )
    return payloads, references


def write_version(
    connection: Connection,
    *,
    profile_version: int,
    build_id: int,
    digest: bytes,
    assessed_at: datetime,
    frozen: dict,
    summary: dict,
    dimensions: dict,
) -> None:
    """Append one immutable edition inside the owner's publication transaction.

    Each dimension is a list of item dictionaries with an 'evidence' list. Empty
    dimensions contain no items; their explanation belongs to the edition summary.
    """
    payloads, references = _version_rows(frozen, dimensions)
    owner = {"talent_id": frozen["talent_id"], "profile_version": profile_version}
    manifest = {
        "primary_resume_id": frozen["primary_resume_id"],
        "sources": frozen["sources"],
        "supplement_ids": sorted(
            {
                key
                for rows in frozen["facts"].values()
                for row in rows
                for key in row.get("supplement_ids", [])
            }
        ),
    }
    connection.execute(
        insert(talent_profile_version).values(
            **owner,
            build_id=build_id,
            input_digest=digest,
            assessed_at=assessed_at,
            source_manifest=manifest,
            summary=summary,
        )
    )
    for name, items in payloads.items():
        if items:
            connection.execute(
                insert(DIMENSION_TABLES[name]), [owner | item for item in items]
            )
    if references:
        connection.execute(
            insert(talent_profile_version_evidence), [owner | ref for ref in references]
        )


def read_version(
    connection: Connection, talent_id: int, profile_version: int
) -> dict | None:
    """Return a single edition for a visible, active owner, preserving frozen evidence order."""
    v, t = talent_profile_version.c, talent.c
    header = one(
        connection,
        select(talent_profile_version)
        .join(talent, t.id == v.talent_id)
        .where(
            v.talent_id == talent_id,
            v.profile_version == profile_version,
            t.tenant_id == 0,
            t.is_deleted == 0,
            available_talent(),
        ),
    )
    if header is None:
        return None

    def edition(model):
        return (
            model.c.talent_id == talent_id,
            model.c.profile_version == profile_version,
        )

    e = talent_profile_version_evidence.c
    refs = defaultdict(list)
    for row in connection.execute(
        select(
            e.dimension,
            e.item_no,
            e.source_type,
            e.source_resume_id,
            e.source_record_id,
            e.snippet,
        )
        .where(*edition(talent_profile_version_evidence))
        .order_by(e.dimension, e.item_no, e.evidence_no)
    ).mappings():
        refs[(row["dimension"], row["item_no"])].append(
            {
                key: value
                for key, value in row.items()
                if key not in {"dimension", "item_no"}
            }
        )
    dimensions = {}
    for name, model in DIMENSION_TABLES.items():
        rows = connection.execute(
            select(model.c.item_no, model.c.payload)
            .where(*edition(model))
            .order_by(model.c.item_no)
        ).mappings()
        dimensions[name] = [
            row["payload"] | {"evidence": refs[(name, row["item_no"])]} for row in rows
        ]
    return dict(header) | {"dimensions": dimensions}
