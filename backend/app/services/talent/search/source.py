"""Locate approved experience quotations within the exact adopted résumé snapshot."""

from collections import Counter, defaultdict

from sqlalchemy import select

from app.common.enums.resume_enums import ParseStatus
from app.common.util.resume_text_util import resume_compact_key
from app.common.util.search_document import clean_text
from app.dao.talent.profile import _ORIGINAL_EXPERIENCE_FIELDS
from app.models.parsing import ParseBatchType, parse_snapshot
from app.models.resume import resume, resume_archive_state
from app.services.knowledge.work_tags import attach

_SECTIONS = {"resume_work_experience": "work", "resume_project_experience": "projects"}
_IDENTITY = (
    "company_name",
    "position_title",
    "role_name",
    "project_name",
    "start_date",
    "end_date",
)


def _identity(section, record):
    return section, *(record.get(key) or None for key in _IDENTITY)


def _snapshot_quotes(records, work, projects, evidence):
    """Import order can change. Match both sides uniquely before reading a field path."""
    parsed = defaultdict(list)
    for section, entries in (("work", work), ("projects", projects)):
        for i, entry in enumerate(entries or ()):
            if isinstance(entry, dict):
                parsed[_identity(section, entry)].append((i, entry))
    counts = Counter(_identity(_SECTIONS[table], row) for table, row in records)
    by_path = {}
    for table, row in records:
        key = _identity(_SECTIONS[table], row)
        if not any(key[1:5]) or counts[key] != 1 or len(parsed[key]) != 1:
            continue
        index, item = parsed[key][0]
        by_path[key[0], str(index)] = (table, row, item)

    quotes = defaultdict(list)
    for entry in evidence or ():
        if not isinstance(entry, dict) or not isinstance(entry.get("field"), str):
            continue
        section, _, tail = entry["field"].partition(".")
        index, _, name = tail.partition(".")
        field = _ORIGINAL_EXPERIENCE_FIELDS.get(name)
        match = by_path.get((section, index))
        if not field or not match:
            continue
        table, row, parsed_row = match
        value, parsed_value = row.get(field), parsed_row.get(field)
        if not isinstance(value, str) or not isinstance(parsed_value, str):
            continue
        if resume_compact_key(value) == resume_compact_key(parsed_value):
            quotes[table, row["id"]].append(
                {"field": field, "quote": entry.get("quote")}
            )
    return quotes


def _field_lines(quote, position, length):
    """Limit a multi-line citation to the lines that contain this field."""
    offset = seen = 0
    start = None
    for line in quote.splitlines(keepends=True):
        seen += len(resume_compact_key(line))
        if start is None and seen > position:
            start = offset
        if start is not None and seen >= position + length:
            return start, offset + len(line.rstrip("\r\n"))
        offset += len(line)
    return None


def _source_excerpt(raw, row, clips):
    """Recover only the original spans attributed to this particular record."""
    from app.common.util.resume_platform_work import literal_description

    spans = []
    for clip in clips:
        field = clip.get("field")
        if field not in _ORIGINAL_EXPERIENCE_FIELDS.values() or not isinstance(
            clip.get("quote"), str
        ):
            continue
        value = row.get(field)
        if not isinstance(value, str) or not value.strip():
            continue
        value = clean_text(value)
        quote = clean_text(clip.get("quote"))
        if not quote:
            continue
        start = raw.find(quote)
        if start < 0 or raw.find(quote, start + 1) >= 0:
            continue
        end = start + len(quote)
        if field == "responsibilities" and literal_description(quote, value):
            spans.append((start, end))
            continue
        key = resume_compact_key(value)
        if not key:
            continue
        position = resume_compact_key(quote).find(key)
        if position < 0:
            # Frozen evidence is capped at 500 characters. Extend a clipped
            # quote only when the complete approved field is literally present.
            offset = raw.find(value, start)
            if len(quote) != 500 or offset < start or offset >= end:
                continue
            end = offset + len(value)
        elif "\n" in quote or "\r" in quote:
            # A parser can quote a whole paragraph or adjacent experiences.
            # Keep the original characters, never emit a normalized field.
            bounds = _field_lines(quote, position, len(key))
            if not bounds:
                continue
            start, end = start + bounds[0], start + bounds[1]
        spans.append((start, end))

    # Preserve the source order and spacing, including overlapping citations.
    # Never include uncited paragraphs between two disjoint spans.
    parts = []
    previous = 0
    for start, end in sorted(spans):
        if end <= previous:
            continue
        if parts and start > previous:
            gap = raw[previous:start]
            parts.append(gap if gap.isspace() else "\n")
        parts.append(raw[max(start, previous) : end])
        previous = end
    return "".join(parts)


def load_sources(conn, docs, materials):
    """Read the adopted snapshot once per résumé. Never publish a whole résumé."""
    records = defaultdict(list)
    for owner, data in materials.items():
        if not docs[owner].get("active"):
            continue
        for table in _SECTIONS:
            for row in data["archive"].get(table, ()):
                records[row["resume_id"]].append((table, row))
    if not records:
        return
    state, snapshot = resume_archive_state.c, parse_snapshot.c
    query = (
        select(
            state.resume_id,
            state.revision,
            snapshot.id,
            snapshot.raw_text,
            state.portrait_knowledge_snapshot["original_evidence"],
            state.portrait_knowledge_snapshot["work_tag_keys"],
            state.manual_profile_protection,
            resume.c.sha256,
            snapshot.parsed_json["profile"]["work"],
            snapshot.parsed_json["profile"]["projects"],
            snapshot.parsed_json["evidence"],
        )
        .select_from(
            resume_archive_state.join(resume, resume.c.id == state.resume_id).join(
                parse_snapshot, state.profile_parse_task_id == snapshot.id
            )
        )
        .where(
            state.resume_id.in_(records.keys()),
            snapshot.instance_id == state.resume_id,
            snapshot.batch_type == ParseBatchType.RESUME,
            snapshot.status == ParseStatus.SUCCEEDED,
            snapshot.has_result == 1,
            snapshot.is_deleted == 0,
            snapshot.raw_text.is_not(None),
        )
    )
    for (
        rid,
        revision,
        snapshot_id,
        raw,
        frozen,
        tag_keys,
        protected,
        sha256,
        work,
        projects,
        evidence,
    ) in conn.execute(query):
        safe = clean_text(raw)
        quotes = _snapshot_quotes(records[rid], work, projects, evidence)
        tags = {} if protected else attach(tag_keys, sha256, records[rid])
        for table, row in records[rid]:
            if row["source_revision"] != revision:
                raise ValueError("经历原文和已采纳档案的修订不一致")
            key = f"{rid}/{table}/{row['id']}"
            clips = [
                clip
                for clip in (frozen or {}).get(key, ())
                if clip.get("parse_snapshot_id") == snapshot_id
            ]
            clips.extend(quotes.get((table, row["id"]), ()))
            row["source_content"] = _source_excerpt(safe, row, clips)
            if table == "resume_work_experience" and row["id"] in tags:
                row["_tag_keys"] = tags[row["id"]]
