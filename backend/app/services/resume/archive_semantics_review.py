"""Reuse the existing knowledge-review queue for résumé-derived semantic terms."""

import json
from hashlib import sha256

from sqlalchemy import Integer, cast, func, or_, select, update

from app.common.constants.resume_constants import SEMANTIC_OCCURRENCE_PREFIX
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.database_util import database_lock, one
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key
from app.dao.resume.archive import ResumeDAO
from app.dao.talent.construction import (
    current_binding,
    lock_talents,
    mark_revised_source_pending,
    matching_transaction,
)
from app.models.knowledge import RESUME_MAPPING_SUBJECT, audit_kb_mapping_occurrence
from app.models.resume import resume, resume_archive_source, resume_archive_state
from app.services.knowledge.ops_occurrence import sync as sync_operations
from app.services.resume.archive_semantics import bind_reviewed_candidate

_TABLES = {"resume_work_experience", "resume_project_experience"}
_CATALOGS = {"industry", "position", "function", "skill"}
_REVIEWABLE = {"no_match", "ambiguous_mapping"}
_BLOCKED = (ResumeStatus.INVALID, ResumeStatus.PENDING, ResumeStatus.PARSING)


def is_archive_semantic_path(path: str) -> bool:
    return path.startswith(SEMANTIC_OCCURRENCE_PREFIX)


def _digest(value) -> str:
    return sha256(
        json.dumps(value, ensure_ascii=False, sort_keys=True).encode()
    ).hexdigest()


def _occurrence_rows(semantic, *, include_mapped=False):
    """Yield one current record per experience, raw term, catalog and relationship."""
    seen = set()
    for experience in (semantic or {}).get("experiences", ()):
        table = experience["sourceTable"]
        row_id = str(experience["sourceRowId"])
        if table not in _TABLES or not row_id.isascii() or not row_id.isdecimal():
            continue
        # Preserve the identity of a reviewable occurrence when the snapshot
        # also carries its adjudicated candidate.
        items = [
            (item, None)
            for item in experience.get("unresolved", ())
            if item["status"] in _REVIEWABLE
        ]
        if include_mapped:
            items.extend(
                (item, str(item["conceptCode"]))
                for item in experience.get("candidates", ())
                if item.get("conceptCode")
            )
        for item, reference in items:
            if item["catalog"] not in _CATALOGS:
                continue
            raw = (
                redact_resume_text(item.get("rawTerm") or item.get("lookupTerm")) or ""
            )
            key = resume_lookup_key(raw)
            evidence = [
                (entry["field"], redact_resume_text(entry["snippet"]) or "")
                for entry in item.get("evidence", ())
                if entry.get("field") and entry.get("snippet")
            ]
            if not key or not evidence:
                continue
            qualifiers = sorted(set(item.get("qualifiers") or ()))
            term_key = key if len(key) <= 512 else key[:447] + "…" + _digest(key)
            relation = item["relation"]
            identity = _digest([item["catalog"], key, relation, qualifiers])
            path = f"{SEMANTIC_OCCURRENCE_PREFIX}{table}.{row_id}.{identity}"
            if path in seen:
                continue
            seen.add(path)
            yield (
                experience,
                item,
                {
                    "path": path,
                    "reference": reference,
                    "source_field": f"{table}.{row_id}.{evidence[0][0]}",
                    "catalog": item["catalog"],
                    "original": raw[:192],
                    "term_key": term_key,
                    "qualifiers": qualifiers,
                    "context": " / ".join(dict.fromkeys(snip for _, snip in evidence))[
                        :256
                    ],
                    "source_hash": _digest(
                        [experience["sourceHash"], identity, sorted(evidence)]
                    ),
                },
            )


def current_archive_semantic_fields(document):
    """Resolve current reviewed paths from the locked confirmed résumé snapshot."""
    if document["confirmed_at"] is None:
        return {}
    semantic = (document.get("portrait_knowledge_snapshot") or {}).get("semantic")
    return {field["path"]: field for _, _, field in _occurrence_rows(semantic)}


def sync_archive_semantic_occurrences(
    connection, resume_id, semantic, *, parse_task_id=None, candidate_name=None
):
    """Index grounded terms while the archive owns the résumé row lock."""
    table = audit_kb_mapping_occurrence
    active = {
        row["path"]: row
        for row in connection.execute(
            select(table)
            .where(
                table.c.subject_type == RESUME_MAPPING_SUBJECT,
                table.c.subject_id == resume_id,
                table.c.path.startswith(SEMANTIC_OCCURRENCE_PREFIX),
                table.c.is_active.is_(True),
            )
            .with_for_update()
        ).mappings()
    }
    retired = []
    additions = []
    safe_name = (redact_resume_text(candidate_name) or "")[:128]
    for _, source_item, values in _occurrence_rows(semantic, include_mapped=True):
        previous = active.pop(values["path"], None)
        if (
            previous
            and previous["source_hash"] == values["source_hash"]
            and (
                previous["reference"] == values["reference"]
                or previous["review_id"]
                or previous["auto_revision"]
            )
        ):
            updates = {}
            if parse_task_id is not None and parse_task_id != previous["parse_task_id"]:
                updates["parse_task_id"] = parse_task_id
            if safe_name and safe_name != previous["candidate_name"]:
                updates["candidate_name"] = safe_name
            if updates:
                connection.execute(
                    update(table).where(table.c.id == previous["id"]).values(**updates)
                )
            continue
        if previous:
            retired.append(previous["id"])
        additions.append(
            {
                **values,
                "_ops_originals": {
                    "source": next(
                        (
                            e["snippet"][:256]
                            for e in source_item.get("evidence", ())
                            if e.get("snippet")
                        ),
                        values["context"],
                    ),
                    "term": (
                        source_item.get("rawTerm")
                        or source_item.get("lookupTerm")
                        or values["original"]
                    )[:192],
                },
                "subject_type": RESUME_MAPPING_SUBJECT,
                "subject_id": resume_id,
                "parse_task_id": parse_task_id,
                "candidate_name": safe_name,
                "status": "mapped" if values["reference"] else "pending",
            }
        )
    retired.extend(row["id"] for row in active.values())
    if retired:
        connection.execute(
            update(table).where(table.c.id.in_(retired)).values(is_active=False)
        )
        sync_operations(connection, ids=retired)
    if additions:
        from app.services.knowledge.locators import publish

        publish(connection, additions)
    return len(additions)


def _candidate_key(candidate):
    return candidate["catalog"], candidate["conceptCode"], candidate["relation"]


def _score_order(candidate):
    return candidate["confidence"], candidate["relevance"]


def _add_candidate(experience, candidate):
    candidates = experience.setdefault("candidates", [])
    key = _candidate_key(candidate)
    for index, current in enumerate(candidates):
        if _candidate_key(current) == key:
            if _score_order(candidate) > _score_order(current):
                candidates[index] = candidate
            return
    candidates.append(candidate)
    candidates.sort(key=_candidate_key)


def carry_archive_semantic_reviews(previous, current):
    """Preserve decisions and reviewed scores only for unchanged grounded sources."""
    if not previous or not current:
        return current
    review_results = previous.get("reviewResults", {})
    for experience, _, field in _occurrence_rows(current):
        path = field["path"]
        result = review_results.get(path)
        if not result or result["sourceHash"] != field["source_hash"]:
            continue
        current.setdefault("reviewResults", {})[path] = result
        if result["status"] == "scored":
            _add_candidate(experience, result["candidate"])
    return current


def _review_jobs(connection, limit):
    """A reviewed mapping is the durable queue entry, with outcomes in snapshot JSON."""
    o, r = audit_kb_mapping_occurrence.c, resume.c
    workflow = resume_archive_state.c
    reviewed = func.json_extract(
        workflow.portrait_knowledge_snapshot,
        func.concat('$.semantic.reviewResults."', o.path, '"'),
    )
    review_id = cast(
        func.json_unquote(func.json_extract(reviewed, "$.reviewId")), Integer
    )
    retry_after = cast(
        func.json_unquote(func.json_extract(reviewed, "$.retryAfter")), Integer
    )
    return (
        connection.execute(
            select(
                o.id,
                o.subject_id,
                o.path,
                o.source_hash,
                o.reference,
                o.review_id,
                workflow.revision,
            )
            .select_from(
                audit_kb_mapping_occurrence.join(
                    resume_archive_source, r.id == o.subject_id
                )
            )
            .where(
                o.subject_type == RESUME_MAPPING_SUBJECT,
                o.path.startswith(SEMANTIC_OCCURRENCE_PREFIX),
                o.is_active.is_(True),
                o.status == "mapped",
                o.reference.is_not(None),
                o.review_id.is_not(None),
                r.is_deleted == 0,
                workflow.confirmed_at.is_not(None),
                r.status.not_in(_BLOCKED),
                func.json_extract(
                    workflow.portrait_knowledge_snapshot, "$.semantic"
                ).is_not(None),
                or_(
                    review_id.is_(None),
                    review_id != o.review_id,
                    retry_after.is_not(None),
                ),
            )
            .order_by(o.id)
            .limit(limit)
        )
        .mappings()
        .all()
    )


def _current_review_input(semantic, job):
    return next(
        (
            (experience, item)
            for experience, item, field in _occurrence_rows(semantic)
            if field["path"] == job["path"]
            and field["source_hash"] == job["source_hash"]
        ),
        None,
    )


def _same_review(current, expected):
    return (
        current
        and current["is_active"]
        and current["status"] == "mapped"
        and all(
            current[key] == expected[key]
            for key in ("path", "reference", "review_id", "source_hash", "subject_id")
        )
    )


def apply_archive_semantic_review(connection, job, actor):
    """Bind current reviewed evidence under its résumé lock using the parse scores."""
    document = ResumeDAO(connection).get(job["subject_id"], lock=True)
    if (
        not document
        or document["revision"] != job["revision"]
        or document["confirmed_at"] is None
        or document["status"] in _BLOCKED
    ):
        return "skipped"
    if binding := current_binding(connection, document["id"]):
        lock_talents(connection, [binding["talent_id"]])
    table = audit_kb_mapping_occurrence
    current = one(
        connection, select(table).where(table.c.id == job["id"]).with_for_update()
    )
    if not _same_review(current, job):
        return "skipped"
    snapshot = document["portrait_knowledge_snapshot"] or {}
    semantic = snapshot.get("semantic")
    match = _current_review_input(semantic, job)
    if match is None:
        connection.execute(
            update(table).where(table.c.id == job["id"]).values(is_active=False)
        )
        sync_operations(connection, ids=[job["id"]], actor=actor)
        return "skipped"
    experience, item = match
    review_results = semantic.setdefault("reviewResults", {})
    prior = review_results.get(job["path"]) or {}
    if prior.get("reviewId") == job["review_id"] and "retryAfter" not in prior:
        return "skipped"
    status, candidate = bind_reviewed_candidate(
        connection, item, job["reference"], experience.get("thresholds") or {}
    )
    review = {
        "reviewId": job["review_id"],
        "sourceHash": job["source_hash"],
        "reference": job["reference"],
        "status": status,
    }
    if candidate is not None:
        _add_candidate(experience, candidate)
        review["candidate"] = candidate
        mark_revised_source_pending(connection, document["id"], actor)
    review_results[job["path"]] = review
    connection.execute(
        update(resume_archive_state)
        .where(resume_archive_state.c.resume_id == document["id"])
        .values(portrait_knowledge_snapshot=snapshot)
    )
    return "scored" if candidate is not None else "closed"


def recover_archive_semantic_reviews(engine, actor, *, limit):
    """Apply previously queued concept bindings using recorded parse scores."""
    counts = {"scored": 0, "closed": 0, "skipped": 0}
    if limit < 1:
        return counts
    with database_lock(engine, "resume-semantic-review") as acquired:
        if acquired:
            with engine.connect() as connection:
                jobs = _review_jobs(connection, limit)
            for job in jobs:
                with matching_transaction(engine) as connection:
                    disposition = apply_archive_semantic_review(connection, job, actor)
                counts[disposition] += 1
    return counts
