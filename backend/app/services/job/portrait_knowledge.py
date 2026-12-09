"""Bind portrait terms to the same active catalogs as talent evidence."""

import json
import re
from collections import defaultdict
from hashlib import sha256

from sqlalchemy import insert, select, update

from app.common.facets import FACETS
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key
from app.models.knowledge import CATALOGS, JOB_MAPPING_SUBJECT, audit_kb_mapping_occurrence
from app.services.job.knowledge import JobRegions
from app.services.job.portrait_rules import strip_leading_recency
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
    "function": ("function", None),
    "major": ("major", None),
    "company": ("company", None),
}


def resolve_portrait_terms(connection, terms):
    targets = defaultdict(list)
    regions = None
    for term in terms:
        if term["kind"] in {"work_city", "current_location"}:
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


def sync_job_portrait_occurrences(
    connection, job_id, portrait_token, occurrences, *, actor=None
):
    """Retire old condition locators and retain applicable decisions in the new release."""
    table = audit_kb_mapping_occurrence
    active = (
        table.c.subject_type == JOB_MAPPING_SUBJECT,
        table.c.subject_id == job_id,
        table.c.is_active.is_(True),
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
    }
    if previous:
        connection.execute(update(table).where(*active).values(is_active=False))
    rows = []
    for item in occurrences:
        facet = FACETS.get(item.get("facet_code"))
        catalog = item.get("catalog")
        if not facet or not catalog or catalog not in facet.catalogs:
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
        qualifiers = (facet.qualifier,) if facet.qualifier else ()
        evidence = item.get("evidence") or []
        if not evidence:
            continue
        digest = sha256(
            json.dumps(
                evidence, sort_keys=True, ensure_ascii=False, default=str
            ).encode()
        ).hexdigest()
        inherited = prior.get((digest, catalog, term_key, qualifiers))
        if reference is not None and not inherited:
            continue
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
                "path": f"job.requirement.{item['requirement_id']}.term.{item['term_id']}",
                "source_field": source_field[:128],
                "catalog": catalog,
                "original": original,
                "term_key": term_key[:512],
                "qualifiers": list(qualifiers),
                "context": redact_resume_text(proof.get("quote") or "")[:256],
                "status": inherited["status"] if inherited else "pending",
                "reference": inherited["reference"] if inherited else None,
                "review_id": inherited["review_id"] if inherited else None,
                "source_hash": digest,
            }
        )
    if rows:
        connection.execute(insert(table), rows)
