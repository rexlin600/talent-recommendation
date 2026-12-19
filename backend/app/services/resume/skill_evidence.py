"""Project evidence from exactly one résumé into the read-only skills panel."""

from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_disclosures import literal_span, missing_disclosures
from app.common.util.resume_text_util import resume_compact_key, resume_lookup_key
from app.dao.talent.profile import (
    disclosure_snapshot,
    resume_label_inputs,
    resume_label_publication,
)
from app.schemas.resume.response import ResumeOriginalDisclosure
from app.services.knowledge.fragments import FIELDS, visible_skills
from app.services.talent.profile.dimensions import WORK, _skill_blockers
from app.services.talent.profile.display import (
    published_labels,
    restore_published_semantics,
)
from app.services.talent.profile.labels import extract_labels
from app.services.talent.profile.visibility import current_publications


def original_disclosures(connection, owner, revision, skills, languages):
    """Read-only proof. Never restore removed or manually cleared disclosures."""
    source = disclosure_snapshot(connection, owner, revision)
    if not source:
        return []
    guard = source["manual_profile_protection"] or {}
    if guard.get("unknownHistory"):
        return []
    blocked = set((guard.get("deleted") or {}).keys()) | {
        path.split(".")[0] for path in guard.get("fields", ())
    }
    if "evaluation" in blocked:
        return []
    existing = {
        (section, resume_compact_key(name))
        for section, rows, field in (
            ("languages", languages, "language_name"),
            ("skills", skills, "skill_name"),
        )
        for row in rows
        if (name := row.get(field) if isinstance(row, dict) else getattr(row, field))
    }
    result = []
    mask = ResumeContactMask([])
    for hit in missing_disclosures(source["raw_text"], existing):
        if hit.section in blocked or len(hit.quote) > 420:
            continue
        quote = mask_credential_identifiers(mask.text(hit.quote))
        if literal_span(quote, hit.name) is None:
            continue
        language = hit.section == "languages"
        result.append(
            ResumeOriginalDisclosure(
                kind="language"
                if language
                else "tool"
                if hit.row.skill_type == 2
                else "skill",
                name=hit.name,
                ability=hit.row.ability_name if language else None,
                level=hit.row.proficiency_text if language else None,
                snapshot_id=str(source["id"]),
                quote=quote,
            )
        )
    return result[:250]


def _key(entry):
    return (
        entry["source_table"],
        str(entry["source_record_id"]),
        entry["source_field"],
        entry["start"],
        entry["end"],
        entry["relation"],
        entry["label"],
    )


def merge_evidence(inputs, existing, labels):
    """Retain each disclosure's grade/duration. Extra tags cannot supply either."""
    owner = inputs["primary_resume_id"]
    rows = {
        (table, str(row["id"])): row
        for table, group in inputs["facts"].items()
        for row in group
        if row["resume_id"] == owner
    }
    result = {}
    blockers = {key: _skill_blockers(inputs, key[0], row) for key, row in rows.items()}
    for entry in existing:
        table, record = entry["source_table"], str(entry["source_record_id"])
        row = rows.get((table, record))
        if not row or resume_lookup_key(entry["label"]) in blockers[table, record]:
            continue
        value = row.get(entry["source_field"]) or ""
        if value[entry["start"] : entry["end"]] == entry["label"]:
            result[_key(entry)] = entry.copy()
    for label in labels:
        clip = label.clip
        if (
            label.kind not in {"skill", "method", "tool"}
            or label.inferred
            or clip.resume != owner
            or (span := literal_span(clip.text, label.name)) is None
        ):
            continue
        source = clip.table, str(clip.record)
        row = rows.get(source)
        if not row or resume_lookup_key(label.name) in blockers[source]:
            continue
        if clip.restored:
            proof = inputs.get("label_work_proofs", {}).get(clip.scope, {})
            if (
                clip.table != WORK
                or clip.field != "responsibilities"
                or any(row.get(field) for field in FIELDS[WORK])
                or not clip.snapshot_id
                or clip.snapshot_id != proof.get("parse_snapshot_id")
                or clip.text not in (proof.get("quote") or "")
            ):
                continue
            value = clip.text
        else:
            value = row.get(clip.field) or ""
        anchor = value.find(clip.text)
        if anchor < 0:
            continue
        start = anchor + span[0]
        entry = {
            "label": label.name,
            "kind": label.kind,
            "concept_code": label.reference,
            "source_table": clip.table,
            "source_record_id": str(clip.record),
            "source_field": clip.field,
            "start": start,
            "end": anchor + span[1],
            "relation": label.relation,
            "proficiency_code": None,
            "months": None,
        }
        if clip.restored:
            entry["source_excerpt"] = clip.text
            entry["source_snapshot_id"] = str(clip.snapshot_id)
        previous = result.setdefault(_key(entry), entry)
        previous["kind"] = label.kind
        previous["concept_code"] = label.reference or previous["concept_code"]
    return list(result.values())


def resume_skill_evidence(connection, archive, talent_id, profile, record_ids):
    inputs = resume_label_inputs(connection, archive, profile, record_ids)
    fields = (archive.get("portrait_knowledge_snapshot") or {}).get(
        "skill_fragments", {}
    )
    existing = visible_skills(connection, archive["id"], fields=fields)
    current = (
        resume_label_publication(connection, talent_id, archive) if talent_id else None
    )
    publication = (
        current_publications(
            connection, [current], for_directory=True, sources_only=True
        ).get(talent_id)
        if current
        else None
    )
    if publication:
        publication["build_meta"] = {"labels": current["label_metadata"]}
        inputs = restore_published_semantics(connection, publication, inputs)
        labels = published_labels(connection, publication, inputs)
    else:
        labels = extract_labels(inputs)
    return merge_evidence(inputs, existing, labels)
