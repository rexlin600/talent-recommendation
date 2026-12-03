"""Write the typed facts of one portrait for recall, listing and review."""

from sqlalchemy import delete, insert, select, update

from app.common.util.database_util import actor_fields, inserted
from app.common.util.resume_contact_mask import ResumeContactMask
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
_MASK = ResumeContactMask([])


def _key(kind, values):
    field = "certificate_id" if kind == "qualification" else "concept_code"
    reference = values.get(field)
    identity = (
        ("reference", reference)
        if reference is not None
        else ("name", values[kind + "_name"].casefold())
    )
    key = (values[kind + "_type"], *identity)
    if kind == "qualification":
        return key + tuple(
            values.get(field)
            for field in ("issuer_name", "issued_on", "valid_from", "valid_until")
        )
    return key


def collect_facts(dimensions, summary):
    """Group every conclusion of one portrait into typed rows with their evidence."""
    groups = {}
    rows = []
    for items in dimensions.values():
        for item in items:
            for projection in item.get("projections", []):
                kind, values = projection["kind"], projection["values"]
                key = kind, _key(kind, values)
                group = groups.setdefault(
                    key, {"kind": kind, "values": values, "evidence": []}
                )
                if kind == "capability" and not values.get("is_historical"):
                    if group["values"].get("is_historical"):
                        group["values"] = values
                    elif not group["values"].get("proficiency_code") and values.get(
                        "proficiency_code"
                    ):
                        group["values"] = group["values"] | {
                            "proficiency_code": values["proficiency_code"]
                        }
                refs = item["evidence"]
                if snippet := projection.get("snippet"):
                    refs = [ref | {"snippet": snippet} for ref in refs]
                group["evidence"].extend(refs)
    for tag in summary.get("derived_tags", ()):
        key = "tag", _key("tag", tag["values"])
        group = groups.setdefault(
            key, {"kind": "tag", "values": tag["values"], "evidence": []}
        )
        attributes = tag["values"].get("attribute_json", [])
        if attributes:
            existing = group["values"].get("attribute_json", [])
            group["values"] = group["values"] | {
                "attribute_json": existing
                + [attr for attr in attributes if attr not in existing]
            }
        group["evidence"].extend(tag["evidence"])
    rows.extend(groups.values())
    findings = [(summary["strengths"], 1), (summary["risks"], 2)]
    # The eighth dimension: every hit of a triggered rule is one risk finding.
    findings.extend(
        (check["items"], 2)
        for check in (summary.get("risk_assessment") or {}).get("checks", [])
        if check["status"] == "triggered"
    )
    for items, finding_type in findings:
        for item in items:
            rows.append(
                {
                    "kind": "finding",
                    "values": {
                        "finding_type": finding_type,
                        "finding_code": item["code"],
                        "severity": 1,
                        "title": item["title"],
                        "finding_text": item["detail"],
                    },
                    "evidence": item["evidence"],
                }
            )
    return rows


def _masked(values):
    return {
        key: _MASK.text(value) if isinstance(value, str) else value
        for key, value in values.items()
    }


def _evidence_rows(owner, table, item_id, values, refs, sources, seen, actor):
    # Certainty here refers only to direct textual support in a confirmed source.
    # A rule-derived conclusion or a composite excerpt has no calibrated score.
    name = next(
        (
            values.get(key)
            for key in ("tag_name", "capability_name", "qualification_name")
            if values.get(key)
        ),
        None,
    )
    rows = []
    for ref in refs:
        location = (
            ref["source_type"],
            ref["source_resume_id"],
            ref["source_record_id"],
        )
        if location in seen:
            continue
        seen.add(location)
        source = sources[location]
        supplement = source.get("supplement_id")
        snippet = str(ref["snippet"])
        disclosures = [value for value in source.values() if isinstance(value, str)]
        literal = (
            name
            and name in snippet
            and all(
                any(part in value for value in disclosures)
                for part in snippet.split(" · ")
            )
        )
        rows.append(
            {
                "talent_id": owner,
                "item_type": table.name,
                "item_id": item_id,
                "evidence_origin": 2 if supplement else 1,
                "supplement_id": supplement,
                "source_type": location[0],
                "source_resume_id": location[1],
                "source_record_id": location[2],
                "evidence_snippet": _MASK.text(snippet)[:500],
                "confidence": 1 if literal else None,
                **actor_fields(actor),
            }
        )
    return rows


def write_facts(connection, frozen, dimensions, summary, actor):
    """Replace one talent's typed facts inside the publication transaction.

    Capabilities, qualifications, tags and evidence are fully derived, so they
    are physically replaced. A finding keeps its row, and with it the review
    decision a person recorded, while the same type, code and title is found again.
    """
    owner = frozen["talent_id"]
    sources = {
        (name, row["resume_id"], row["id"]): row
        for name, rows in frozen["facts"].items()
        for row in rows
    }
    for table in (
        talent_profile_evidence,
        talent_profile_capability,
        talent_profile_qualification,
        talent_profile_tag,
    ):
        connection.execute(delete(table).where(table.c.talent_id == owner))

    finding = talent_profile_finding
    f = finding.c
    reviewed, existing = {}, set()
    for row in connection.execute(
        select(f.id, f.finding_type, f.finding_code, f.title, f.is_deleted)
        .where(f.talent_id == owner)
        .order_by(f.id)
    ).mappings():
        existing.add(row["id"])
        if row["is_deleted"] == 0:
            reviewed.setdefault(
                (row["finding_type"], row["finding_code"], row["title"]), row["id"]
            )

    kept, evidence, seen = {}, [], {}
    for group in collect_facts(dimensions, summary):
        table = _MODELS[group["kind"]]
        values = _masked(group["values"])
        if table is finding:
            identity = (values["finding_type"], values["finding_code"], values["title"])
            if identity in kept:
                # One conclusion found twice stays one reviewable row.
                item_id = kept[identity]
            else:
                item_id = reviewed.get(identity)
                if item_id is None:
                    item_id = inserted(
                        connection,
                        table,
                        talent_id=owner,
                        **values,
                        **actor_fields(actor),
                    )
                else:
                    connection.execute(
                        update(finding)
                        .where(f.id == item_id)
                        .values(
                            finding_text=values["finding_text"],
                            severity=values["severity"],
                            updated_by=actor,
                        )
                    )
                kept[identity] = item_id
                seen[(table.name, item_id)] = set()
        else:
            item_id = inserted(
                connection, table, talent_id=owner, **values, **actor_fields(actor)
            )
            seen[(table.name, item_id)] = set()
        evidence.extend(
            _evidence_rows(
                owner,
                table,
                item_id,
                values,
                group["evidence"],
                sources,
                seen[(table.name, item_id)],
                actor,
            )
        )
    stale = existing - set(kept.values())
    if stale:
        connection.execute(delete(finding).where(f.id.in_(stale)))
    if evidence:
        connection.execute(insert(talent_profile_evidence), evidence)
