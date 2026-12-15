"""Synchronize knowledge-base fields with the active résumé profile."""

import json
from hashlib import sha256

from sqlalchemy import select, update

from app.common.constants.resume_constants import SEMANTIC_OCCURRENCE_PREFIX
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key
from app.models.knowledge import RESUME_MAPPING_SUBJECT, audit_kb_mapping_occurrence
from app.services.knowledge.ops_occurrence import sync as sync_operations
from app.services.resume.dictionary import _links, _source_value

_CONTEXT_FIELDS = {
    "education": ("school_name", "major_name", "degree_name"),
    "work": ("company_name", "position_title", "department_name"),
    "projects": ("project_name", "company_name", "role_name"),
    "intents": ("expected_title", "expected_city"),
    "certificates": ("certificate_name", "issuer_name"),
}


def occurrence_values(profile, *, keep_originals=False):
    secrets = tuple(
        contact.value for contact in profile.contacts if len(contact.value.strip()) >= 4
    )
    candidate = redact_resume_text(profile.basic.name, secrets) or ""
    for link in _links(profile):
        original = redact_resume_text(link.original, secrets) or ""
        key = resume_lookup_key(original)
        if len(key) > 512:
            key = key[:447] + "…" + sha256(key.encode()).hexdigest()
        section = link.path.split(".", 1)[0]
        context_values = [
            _source_value(link.item, field)
            if field == "expected_city"
            else getattr(link.item, field)
            for field in _CONTEXT_FIELDS.get(section, ())
        ]
        source_text = " / ".join(filter(None, context_values)) or (link.original or "")
        context = (
            redact_resume_text(" / ".join(filter(None, context_values)), secrets) or ""
        )
        qualifiers = sorted(
            {redact_resume_text(value, secrets) for value in link.qualifier or ()}
        )
        source = [link.source_field, link.catalog, original, qualifiers, context]
        reference = getattr(link.item, link.field)
        yield {
            "path": link.path,
            "source_field": link.source_field,
            **(
                {
                    "_ops_originals": {
                        "source": source_text[:256],
                        "term": (link.original or "")[:192],
                    }
                }
                if keep_originals
                else {}
            ),
            "catalog": link.catalog,
            "original": original[:192],
            "term_key": key,
            "context": context[:256],
            "qualifiers": qualifiers,
            "candidate_name": candidate[:128],
            "status": "mapped" if reference else "pending",
            "reference": reference,
            "source_hash": sha256(
                json.dumps(source, ensure_ascii=False).encode()
            ).hexdigest(),
        }


def _active_occurrences(connection, resume_id, *, lock=False):
    table = audit_kb_mapping_occurrence
    statement = select(table).where(
        table.c.subject_type == RESUME_MAPPING_SUBJECT,
        table.c.subject_id == resume_id,
        table.c.is_active.is_(True),
        ~table.c.path.startswith(SEMANTIC_OCCURRENCE_PREFIX),
    )
    if lock:
        statement = statement.with_for_update()
    return {row["path"]: row for row in connection.execute(statement).mappings()}


def same_occurrence(previous, current):
    if previous["source_hash"] is not None:
        return previous["source_hash"] == current["source_hash"]
    # Rows copied from the previous schema only contain the displayed excerpts.
    return all(
        previous[key] == current[key]
        for key in (
            "path",
            "source_field",
            "catalog",
            "original",
            "qualifiers",
            "context",
        )
    )


def reviewed_references(connection, resume_id, profile):
    previous = _active_occurrences(connection, resume_id)
    return {
        current["path"]: inherited["reference"]
        for current in occurrence_values(profile)
        if (inherited := previous.get(current["path"]))
        and (inherited["review_id"] is not None or inherited.get("auto_revision"))
        and inherited["status"] in ("mapped", "ignored")
        and same_occurrence(inherited, current)
    }


def sync_resume_mappings(
    connection,
    resume_id,
    profile,
    *,
    parse_task_id=None,
    backfill_parse_task_id=None,
    actor="system:kb",
):
    """Keep directly matched fields, unresolved fields and applicable decisions under the parent résumé lock."""
    table = audit_kb_mapping_occurrence
    previous = _active_occurrences(connection, resume_id, lock=True)
    additions, retired = [], []
    for current in occurrence_values(profile, keep_originals=True):
        prior = previous.pop(current["path"], None)
        if prior is not None and (
            not same_occurrence(prior, current)
            or current["reference"] != prior["reference"]
        ):
            retired.append(prior["id"])
            prior = None
        if prior is None:
            additions.append(
                {
                    **current,
                    "subject_type": RESUME_MAPPING_SUBJECT,
                    "subject_id": resume_id,
                    "parse_task_id": parse_task_id
                    if parse_task_id is not None
                    else backfill_parse_task_id,
                }
            )
            continue

        updates = {}
        for key in ("candidate_name", "source_hash"):
            if current[key] != prior[key]:
                updates[key] = current[key]
        if parse_task_id is not None and parse_task_id != prior["parse_task_id"]:
            updates["parse_task_id"] = parse_task_id
        if updates:
            connection.execute(
                update(table).where(table.c.id == prior["id"]).values(**updates)
            )
    retired.extend(row["id"] for row in previous.values())
    if retired:
        connection.execute(
            update(table).where(table.c.id.in_(retired)).values(is_active=False)
        )
        sync_operations(connection, ids=retired, actor=actor)
    if additions:
        from app.services.knowledge.locators import publish

        publish(connection, additions, actor=actor)
    return len(additions)
