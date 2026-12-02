"""Build current lookup rows and their source links from the same edition as the UI."""

from sqlalchemy import update

from app.common.util.database_util import actor_fields, inserted
from app.models.talent import (
    talent_profile_capability,
    talent_profile_evidence,
    talent_profile_finding,
    talent_profile_qualification,
    talent_profile_tag,
)

_MODELS = {
    "capability": talent_profile_capability,
    "qualification": talent_profile_qualification,
    "tag": talent_profile_tag,
    "finding": talent_profile_finding,
}


def _key(kind, values):
    if kind == "qualification":
        return tuple(
            values.get(field)
            for field in (
                "qualification_type",
                "qualification_name",
                "issuer_name",
                "issued_on",
                "valid_from",
                "valid_until",
            )
        )
    return values[kind + "_type"], values.get("concept_code") or values[
        kind + "_name"
    ].casefold()


def collect_projections(dimensions, summary):
    groups = {}
    for items in dimensions.values():
        for item in items:
            for projection in item.get("projections", []):
                kind, values = projection["kind"], projection["values"]
                key = kind, _key(kind, values)
                group = groups.setdefault(
                    key, {"kind": kind, "values": values, "evidence": []}
                )
                if (
                    kind == "capability"
                    and group["values"].get("is_historical")
                    and not values.get("is_historical")
                ):
                    group["values"] = values
                group["evidence"].extend(item["evidence"])
    rows = list(groups.values())
    for name, finding_type in (("strengths", 1), ("risks", 2)):
        for item in summary[name]:
            rows.append(
                {
                    "kind": "finding",
                    "values": {
                        "finding_type": finding_type,
                        "finding_code": item["code"],
                        "severity": 1,
                        "title": item["title"][:192],
                        "finding_text": item["detail"],
                    },
                    "evidence": item["evidence"],
                }
            )
    return rows


def replace_current(connection, frozen, dimensions, summary, actor):
    owner = frozen["talent_id"]
    sources = {
        (name, row["resume_id"], row["id"]): row.get("supplement_id")
        for name, rows in frozen["facts"].items()
        for row in rows
    }
    for table in (talent_profile_evidence, *_MODELS.values()):
        connection.execute(
            update(table)
            .where(table.c.talent_id == owner, table.c.is_deleted == 0)
            .values(is_deleted=table.c.id, updated_by=actor)
        )
    evidence = []
    for group in collect_projections(dimensions, summary):
        table = _MODELS[group["kind"]]
        item_id = inserted(
            connection, table, talent_id=owner, **group["values"], **actor_fields(actor)
        )
        seen = set()
        for ref in group["evidence"]:
            location = (
                ref["source_type"],
                ref["source_resume_id"],
                ref["source_record_id"],
            )
            if location in seen:
                continue
            seen.add(location)
            adoption = sources[location]
            evidence.append(
                {
                    "talent_id": owner,
                    "item_type": table.name,
                    "item_id": item_id,
                    "evidence_origin": 2 if adoption else 1,
                    "supplement_id": adoption,
                    "source_type": location[0],
                    "source_resume_id": location[1],
                    "source_record_id": location[2],
                    "evidence_snippet": ref["snippet"],
                    **actor_fields(actor),
                }
            )
    if evidence:
        connection.execute(talent_profile_evidence.insert(), evidence)
