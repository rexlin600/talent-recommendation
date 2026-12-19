"""Bind portrait terms to the same active catalogs as talent evidence."""

import json
import re
from collections import defaultdict
from hashlib import sha256

from sqlalchemy import select, update

from app.common.facets import FACETS
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key
from app.models.knowledge import (
    CATALOGS,
    JOB_MAPPING_SUBJECT,
    ops_kb_mapping_occurrence,
)
from app.services.job.knowledge import JobRegions
from app.services.job.portrait.occupational_terms import (
    skill_thresholds,
    typed_qualification,
)
from app.services.job.portrait.rules import normalized_label, strip_leading_recency
from app.services.knowledge.occupational_terms import role_label, term_parts
from app.services.knowledge.ops_occurrence import sync as sync_operations
from app.services.resume.dictionary import _catalog_entries

_CATALOG_BY_KIND = {
    "skill": ("skill", "SKILL"),
    "tool": ("skill", "TOOL"),
    "method": ("skill", "METHOD"),
    "experience": ("skill", "EXPERIENCE"),
    "language": ("language", None),
    "certificate": ("certificate", None),
    "industry": ("industry", None),
    "role": ("position", None),
    "major": ("major", None),
    "company": ("company", None),
}

_HEADING_OR_BOILERPLATE = re.compile(
    r"[【\[]?(?:任职要求|岗位要求|岗位职责|任职资格|工作职责|工作内容)[】\]]?|"
    r"(?:完成)?(?:其他|其它)?(?:上级|主管|领导|上级领导)(?:交办|安排)的?"
    r"(?:其他|其它|相关|基础|支持|临时)*(?:事项|事宜|任务|工作)"
)
_EMPLOYER_PREFERENCE = re.compile(
    r"(?:有|具备|具有)?(?P<sector>[㐀-鿿]{2,18}(?:公司|企业|行业))"
    r"(?:的)?(?:从业|工作|任职)(?:经历|经验)(?:者)?(?:优先(?:考虑|录用)?)?"
)


def refine_soft_requirement(connection, row, protected=()):
    """Keep evidence and explicit thresholds. Only refine single automatic soft terms."""
    if (
        row.get("tier") not in {"preferred", "tag"}
        or not row.get("enabled", True)
        or row.get("term_id") in protected
        or not row.get("evidence")
        or any(
            row.get(key) is not None
            for key in (
                "adjustment",
                "rule",
                "concept_code",
                "certificate_id",
                "experience_group",
                "min_value",
                "max_value",
                "min_proficiency_code",
                "recency_months",
            )
        )
    ):
        return row
    label = normalized_label(row["label"]).strip("。.:")
    if _HEADING_OR_BOILERPLATE.fullmatch(label):
        return None
    if row["kind"] != "experience" or not (
        match := _EMPLOYER_PREFERENCE.fullmatch(label)
    ):
        return row
    sector = match["sector"]
    if not any(label in normalized_label(p["quote"]) for p in row["evidence"]):
        return row
    # Keep the exact employer type. Neither selling to that sector nor
    # having attended a course counts as employment in the sector.
    term = {"kind": "industry", "label": sector}
    resolve_portrait_terms(connection, [term])
    if not term.get("concept_code"):
        return row
    return row | term | {"catalog": "industry", "concept_ref": term["concept_code"]}


def reviewed_job_terms(connection, job_id):
    t = ops_kb_mapping_occurrence.c
    return {
        str(key)
        for key in connection.scalars(
            select(t.job_requirement_term_id).where(
                t.subject_type == JOB_MAPPING_SUBJECT,
                t.subject_id == job_id,
                t.is_active.is_(True),
                t.review_id.is_not(None) | t.auto_revision.is_not(None),
            )
        )
    }


def align_skill_requirements(rows, protected=()):
    """Refine only source-backed automated terms. Never create a new hard gate."""
    targets = []
    for row in rows:
        if not row.get("enabled", True) or row.get("adjustment"):
            continue
        quotes = [p["quote"] for p in row.get("evidence", ()) if p.get("quote")]
        if not quotes:
            continue
        terms = row["rule"]["terms"] if row.get("rule") else (row,)
        if (
            not row.get("rule")
            and row["kind"] in {"skill", "method", "tool"}
            and not row.get("concept_code")
            and row.get("term_id") not in protected
            and not any(
                row.get(k)
                for k in (
                    "min_proficiency_code",
                    "min_value",
                    "max_value",
                    "recency_months",
                )
            )
        ):
            label = row["label"]
            parsed = (
                typed_qualification(label, label)
                if any(label in q for q in quotes)
                else None
            )
            if parsed:
                atoms, operator = parsed
                if all(t["kind"] in {"skill", "tool", "method"} for t in atoms):
                    if (
                        len(atoms) == 1
                        and atoms[0]["kind"] == row["kind"]
                        and atoms[0]["label"] != label
                    ):
                        row.update(atoms[0])
                    elif 1 < len(atoms) <= 8 and row.get("tier") != "hard":
                        row["rule"] = {
                            "operator": operator,
                            "same_experience": False,
                            "terms": atoms,
                        }
                        terms = atoms
        for term in terms:
            if term.get("term_id") in protected or term["kind"] not in {
                "skill",
                "tool",
                "method",
                "experience",
            }:
                continue
            if term["kind"] != "experience":
                explicit = skill_thresholds(term["label"], quotes)
                if explicit.get("min_proficiency_code") and not term.get(
                    "min_proficiency_code"
                ):
                    term["min_proficiency_code"] = explicit["min_proficiency_code"]
                if explicit.get("min_value") and not any(
                    term.get(k)
                    for k in ("min_value", "max_value", "recency_months", "unit")
                ):
                    term.update(min_value=explicit["min_value"], unit=explicit["unit"])
            targets.append(term)
    return targets


def resolve_portrait_terms(connection, terms):
    targets = defaultdict(list)
    regions = None
    for term in terms:
        if term["kind"] in {"work_city", "expected_city", "current_location"}:
            if not term.get("concept_code"):
                regions = regions or JobRegions(connection)
                label = re.sub(
                    r"^(?:必须|须|需)?(?:现居|现住|(?:目前|当前)?居住地(?:在)?|(?:目前|当前)居住在?|常驻)[：:\s]*",
                    "",
                    term["label"],
                )
                row = {"location_text": label}
                regions.resolve(row)
                term["concept_code"] = (
                    (
                        row.get("district_code")
                        if term["kind"] == "current_location"
                        else None
                    )
                    or row.get("city_code")
                    or row.get("province_code")
                )
            continue
        spec = _CATALOG_BY_KIND.get(term["kind"])
        if spec is None:
            continue
        name, qualifier = spec
        field = "certificate_id" if name == "certificate" else "concept_code"
        if not term.get(field):
            label = term["label"]
            if term.get("recency_months"):
                label = strip_leading_recency(label)
            targets[name].append((term, qualifier, field, label))

    for name, matches in targets.items():
        catalog = CATALOGS[name]
        entries = _catalog_entries(
            connection, catalog, names={label for _, _, _, label in matches}
        )
        for term, qualifier, field, label in matches:
            key = resume_lookup_key(label)
            options = {
                str(entry[catalog.reference])
                for entry in entries
                if (qualifier is None or entry[catalog.qualifier] == qualifier)
                and key
                in {
                    resume_lookup_key(value)
                    for value in (entry[catalog.label], *(entry["aliases"] or []))
                    if isinstance(value, str)
                }
            }
            if len(options) == 1:
                term[field] = options.pop()


def basic_directions(connection, job_id, existing):
    """Explicit job directions are independent of user scoring or qualification rows."""
    from app.dao.knowledge.automatic_review import vacancy_context

    source = vacancy_context(connection, [job_id]).get(job_id)
    if not source:
        return
    # Do not duplicate an already addressed requirement. A combined title
    # may still contain multiple independently searchable occupations.
    covered = {
        (i.get("catalog"), resume_lookup_key(i["label"]))
        for i in existing
        if i.get("label")
    }
    for field, category, raw in (
        ("industry_name", "industry", source.industry_name),
        ("title", "position", source.title),
    ):
        text = role_label(raw, workplace=source.work_city) if field == "title" else raw
        if not text:
            continue
        labels = term_parts(text)
        if field == "title" and re.search(
            r"(?:C/|UI/UX|B/S|C/S|Java/|AI/|web/)", text, re.IGNORECASE
        ):
            labels = (text,)
        if len(labels) == 1 and (category, resume_lookup_key(raw)) in covered:
            continue
        for n, label in enumerate(labels[:24]):
            if (
                len(label) < 2
                or (category, resume_lookup_key(label)) in covered
                or label == "Al"
            ):
                continue
            yield {
                "label": label,
                "catalog": category,
                "requirement_id": None,
                "term_id": None,
                "direction_path": f"job.basic.{field}.{n}",
                "evidence": [
                    {
                        "field": field,
                        "source_table": "job_basic",
                        "quote": raw,
                        "ordinal": n,
                    }
                ],
            }


def sync_job_portrait_occurrences(
    connection,
    job_id,
    portrait_token,
    occurrences,
    *,
    actor=None,
    directions_only=False,
):
    """Retire old condition locators and retain applicable decisions in the new release."""
    table = ops_kb_mapping_occurrence
    active = (
        table.c.subject_type == JOB_MAPPING_SUBJECT,
        table.c.subject_id == job_id,
        ~table.c.path.startswith("mention."),
        table.c.is_active.is_(True),
    )
    if directions_only:
        active += (table.c.path.startswith("job.basic."),)
    occurrences = list(occurrences)
    directions = (
        list(basic_directions(connection, job_id, occurrences))
        if portrait_token
        else []
    )
    previous = (
        connection.execute(select(table).where(*active).with_for_update())
        .mappings()
        .all()
    )
    prior = {
        (
            row["source_hash"],
            row["catalog"],
            row["term_key"],
            tuple(row["qualifiers"]),
        ): row
        for row in previous
        if row["review_id"] is not None
        or row.get("auto_revision")
        or row["status"] == "manual"
    }
    if directions_only:
        # Refreshes of an unchanged archive must keep IDs, attempts and receipts.
        if {(r["path"], r["term_key"], r["job_portrait_token"]) for r in previous} == {
            (d["direction_path"], resume_lookup_key(d["label"]), portrait_token)
            for d in directions
        }:
            return
        occurrences = []
    if previous:
        connection.execute(update(table).where(*active).values(is_active=False))
        sync_operations(
            connection, ids=[row["id"] for row in previous], actor=actor or "system:kb"
        )
    rows = []
    for item in [*occurrences, *directions]:
        facet = FACETS.get(item.get("facet_code"))
        catalog = item.get("catalog")
        direction = item.get("direction_path")
        if not direction and (
            not facet or not catalog or catalog not in facet.catalogs
        ):
            continue
        reference = (
            item.get("concept_ref")
            or item.get("certificate_id")
            or item.get("concept_code")
        )
        original = redact_resume_text(item["label"])[:192]
        term_key = resume_lookup_key(original)
        if not term_key:
            continue
        qualifiers = (facet.qualifier,) if facet and facet.qualifier else ()
        evidence = item.get("evidence") or []
        if not evidence:
            continue
        digest = sha256(
            json.dumps(
                evidence, sort_keys=True, ensure_ascii=False, default=str
            ).encode()
        ).hexdigest()
        inherited = prior.get((digest, catalog, term_key, qualifiers))
        if direction and inherited:
            reference = inherited["reference"]
        if reference is not None and inherited and inherited["status"] != "mapped":
            inherited = None
        if (
            inherited
            and inherited["status"] == "mapped"
            and str(reference) != inherited["reference"]
        ):
            inherited = None
        proof = evidence[0]
        source_field = proof.get("field") or "job.requirement"
        if not source_field.isascii():
            source_field = "job.requirement"
        rows.append(
            {
                "subject_type": JOB_MAPPING_SUBJECT,
                "subject_id": job_id,
                "job_portrait_token": portrait_token,
                "job_requirement_id": item["requirement_id"],
                "job_requirement_term_id": item["term_id"],
                "path": direction
                or f"job.requirement.{item['requirement_id']}.term.{item['term_id']}",
                "source_field": source_field[:128],
                "catalog": catalog,
                "original": original,
                "term_key": term_key[:512],
                "qualifiers": list(qualifiers),
                "context": redact_resume_text(proof.get("quote") or "")[:256],
                "status": inherited["status"]
                if inherited
                else ("mapped" if reference is not None else "pending"),
                "reference": str(reference) if reference is not None else None,
                **{
                    key: inherited.get(key) if inherited else None
                    for key in (
                        "mapping_method",
                        "issue_type",
                        "sense_key",
                        "suggestion_json",
                    )
                },
                "_ops_inherit": inherited["id"] if inherited else None,
                "review_id": inherited["review_id"] if inherited else None,
                "auto_revision": inherited.get("auto_revision") if inherited else None,
                "review_note": inherited.get("review_note") if inherited else None,
                "source_hash": digest,
            }
        )
    if rows:
        from app.services.knowledge.locators import publish

        publish(connection, rows, actor=actor or "system:kb")
