"""Snapshot the match method when publishing a locator, before aliases can change."""

from collections import defaultdict

from sqlalchemy import insert

from app.common.util.knowledge_util import match_method
from app.models.knowledge import CATALOGS, audit_kb_mapping_occurrence


def publish(c, rows):
    from app.services.resume.dictionary import _catalog_entries

    refs = defaultdict(set)
    for row in rows:
        if row.get("reference") and not row.get("mapping_method"):
            refs[row["catalog"]].add(str(row["reference"]))
    labels = {}
    for category, values in refs.items():
        spec = CATALOGS[category]
        for item in _catalog_entries(c, spec, references=values):
            labels[category, str(item[spec.reference])] = (
                item[spec.label],
                item["aliases"] or (),
            )
    for row in rows:
        target = labels.get((row["catalog"], str(row.get("reference"))), (None, ()))
        row["mapping_method"] = match_method(row, *target)
    c.execute(insert(audit_kb_mapping_occurrence), rows)
