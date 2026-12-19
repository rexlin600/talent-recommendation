"""Synchronize knowledge-base fields with the active résumé profile."""

import json
from hashlib import sha256

from pydantic.alias_generators import to_camel
from sqlalchemy import select, update

from app.common.constants.resume_constants import SEMANTIC_OCCURRENCE_PREFIX
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key
from app.common.util.term_text import is_filler
from app.models.knowledge import RESUME_MAPPING_SUBJECT, ops_kb_mapping_occurrence
from app.services.knowledge.occupational_terms import (
    component_path,
    directional_values,
    episode_declarations,
)
from app.services.knowledge.ops_occurrence import sync as sync_operations
from app.services.resume.dictionary import _links, _source_value

_CONTEXT_FIELDS = {
    "education": ("school_name", "major_name", "degree_name"),
    "work": ("company_name", "position_title", "department_name"),
    "projects": ("project_name", "company_name", "role_name"),
    "intents": ("expected_title", "expected_city"),
    "certificates": ("certificate_name", "issuer_name"),
}


def occurrence_values(profile, *, protected=()):
    """Index independent directions without changing the single-value archive field."""
    for item in _source_fields(profile):
        parts = ()
        if (
            item["path"].startswith("intents.")
            and not item["reference"]
            and item["path"] not in protected
        ):
            parts = directional_values(item["original"], item["catalog"])
        if not parts:
            yield item
            continue
        for index, label in enumerate(parts):
            path = f"{item['path']}.part.{index}"
            digest = sha256(
                f"{item['source_hash']}/{index}/{label}".encode()
            ).hexdigest()
            yield dict(
                item,
                path=path,
                original=label,
                term_key=resume_lookup_key(label),
                source_hash=digest,
            )
    yield from _declared(profile, protected)


def _declared(profile, protected):
    secrets = tuple(c.value for c in profile.contacts if len(c.value.strip()) >= 4)
    candidate = redact_resume_text(profile.basic.name, secrets) or ""
    for section in ("work", "projects"):
        for offset, row in enumerate(getattr(profile, section)):
            data = row.model_dump()
            data.update(position=row.position_title, industry=row.industry_name)
            for i, (cat, field, label) in enumerate(episode_declarations(data)):
                root = f"{section}.{offset}.{cat}ConceptCode"
                if root in protected or redact_resume_text(label, secrets) != label:
                    continue
                path = f"{root}.declared.{i}"
                source = f"{section}.{offset}.{to_camel(field)}"
                # A changed source field or ownership invalidates the old decision,
                # including when the visible excerpt of the role stayed identical.
                identity = (
                    source,
                    cat,
                    label,
                    data[field],
                    row.industry_name,
                    row.position_title,
                    row.company_name,
                    getattr(row, "project_name", None),
                )
                yield {
                    "path": path,
                    "source_field": source,
                    "catalog": cat,
                    "original": label,
                    "term_key": resume_lookup_key(label),
                    "context": label,
                    "qualifiers": [],
                    "candidate_name": candidate[:128],
                    "status": "pending",
                    "reference": None,
                    "source_hash": sha256(
                        json.dumps(identity, ensure_ascii=False).encode()
                    ).hexdigest(),
                }


def _source_fields(profile):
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
    table = ops_kb_mapping_occurrence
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
    table = ops_kb_mapping_occurrence
    previous = _active_occurrences(connection, resume_id, lock=True)
    additions, retired = [], []
    protected = {
        path
        for path, row in previous.items()
        if row["review_id"] is not None or row["mapping_method"] == "manual"
    }
    for current in occurrence_values(profile, protected=protected):
        prior = previous.pop(current["path"], None)
        if prior is not None and (
            not same_occurrence(prior, current)
            or (
                not component_path(current["path"])
                and current["reference"] != prior["reference"]
            )
        ):
            retired.append(prior["id"])
            prior = None
        if prior is None:
            if not current["reference"] and is_filler(current["original"]):
                continue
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
