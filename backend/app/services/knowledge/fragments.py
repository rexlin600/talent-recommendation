"""Reusable per-field spans. No plaintext work narratives or cross-owner decisions."""

from dataclasses import asdict
from hashlib import sha256

from app.common.util.resume_profile_util import redact_resume_text
from app.services.knowledge.mentions import Mention, extract_mentions

EXTRACTOR_VERSION = 3
FIELDS = {
    "resume_work_experience": ("responsibilities", "work_content", "work_achievements"),
    "resume_project_experience": (
        "responsibilities",
        "project_content",
        "project_achievements",
        "tech_stack",
    ),
    "resume_self_evaluation": ("summary", "specialties", "strengths"),
}


def _key(table, row, field):
    return f"{table}.{row['id']}.{field}"


def _digest(text, declared):
    return sha256(f"{EXTRACTOR_VERSION}/{int(declared)}\0{text}".encode()).hexdigest()


def compile_fields(facts, previous, *, metrics=None, secrets=()):
    fields = {}
    for table, columns in FIELDS.items():
        for row in facts.get(table, ()):
            for field in columns:
                text = row.get(field)
                if not text:
                    continue
                key = _key(table, row, field)
                digest = _digest(text, False)
                old = previous.get(key)
                if (
                    old
                    and old.get("digest") == digest
                    and all(
                        redact_resume_text(m["label"], secrets) == m["label"]
                        for m in old["spans"]
                    )
                ):
                    fields[key] = old
                    if metrics is not None:
                        metrics["reused_fields"] += 1
                    continue
                if metrics is not None:
                    metrics["extracted_fields"] += 1
                fields[key] = {
                    "digest": digest,
                    "spans": [
                        asdict(m)
                        for m in extract_mentions(text)
                        if redact_resume_text(m.label, secrets) == m.label
                    ],
                }
    return fields


def experience_mentions(frozen, table, row, field, *, declared=False):
    text = row.get(field)
    if not text:
        return ()
    cached = (
        frozen.get("skill_fragments", {}).get(_key(table, row, field))
        if "id" in row
        else None
    )
    if cached and cached.get("digest") == _digest(text, declared):
        spans = tuple(Mention(**data) for data in cached["spans"])
        if all(text[m.start : m.end] == m.label for m in spans):
            return spans
    return extract_mentions(text, declared=declared)


def visible_skills(connection, resume_id, *, fields=None):
    """Read-only projection. Never insert inferred facts into the editable archive."""
    from sqlalchemy import select

    from app.models.resume import resume_archive_state
    from app.services.recommendation.kb_projection import catalog

    state = resume_archive_state.c
    if fields is None:
        fields = (
            connection.scalar(
                select(state.portrait_knowledge_snapshot["skill_fragments"]).where(
                    state.resume_id == resume_id
                )
            )
            or {}
        )
    skills = catalog(connection, "skill") if fields else None
    result = []
    for path, entry in fields.items():
        table, record_id, field = path.split(".", 2)
        for item in entry["spans"]:
            if item["relation"] not in ("practiced_skill", "self_reported_skill"):
                continue
            code = skills.resolve(item["label"])
            if code and skills.kinds.get(code) != item["kind"].upper():
                code = None
            if not code and not item["proficiency_code"]:
                continue
            result.append(
                {
                    "label": item["label"],
                    "kind": item["kind"]
                    if item["kind"] in {"method", "tool"}
                    else "skill",
                    "concept_code": code,
                    "source_table": table,
                    "source_record_id": record_id,
                    "source_field": field,
                    "start": item["start"],
                    "end": item["end"],
                    "relation": item["relation"],
                    "proficiency_code": item["proficiency_code"],
                    "months": item["months"],
                }
            )
    return sorted(
        result,
        key=lambda x: (
            x["source_table"],
            x["source_record_id"],
            x["source_field"],
            x["start"],
        ),
    )
