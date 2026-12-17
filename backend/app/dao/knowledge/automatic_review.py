"""Safe, durable last-attempt receipts. These records are not binding decisions."""

import json
from hashlib import sha256
from uuid import NAMESPACE_URL, uuid5

from sqlalchemy import String, case, cast, func, literal, select
from sqlalchemy.dialects.mysql import insert

from app.models.knowledge import ops_kb_mapping_review_event as audit
from app.models.resume import resume_archive_state
from app.models.talent import talent_portrait

SUBJECT = "judge_attempt"
ACTOR = "kb-judge"
ACTION = "retry"


def receipt_rows(term, *, code, attempted_at, retry_at=None, http_status=None):
    """One current receipt per occurrence+input, with no prompts or provider body."""
    at = attempted_at.isoformat(timespec="seconds")
    retry = retry_at.isoformat(timespec="seconds") if retry_at else None
    for row in term.rows:
        if row.status != "pending":
            continue
        data = {
            "sourceHash": row.hash,
            "sourceVersion": row.version,
            "code": code,
            "httpStatus": http_status,
            "attemptedAt": at,
            "retryAt": retry,
        }
        yield {
            "subject_type": SUBJECT,
            "request_key": str(
                uuid5(
                    NAMESPACE_URL,
                    f"knowledge-attempt:{term.catalog}:{row.id}:{row.hash}",
                )
            ),
            "request_hash": sha256(
                json.dumps(data, sort_keys=True).encode()
            ).hexdigest(),
            "catalog": term.catalog,
            "action": ACTION,
            "reason": code,
            "result": data,
            "decision_source": "judge",
            "decision_scope": "local",
            "target_reference": f"occ:{row.id}",
            "created_by": ACTOR,
        }


def save(c, rows):
    for start in range(0, len(rows), 400):
        stmt = insert(audit).values(rows[start : start + 400])
        c.execute(
            stmt.on_duplicate_key_update(
                request_hash=stmt.inserted.request_hash,
                reason=stmt.inserted.reason,
                result=stmt.inserted.result,
            )
        )


def summarize(c, members):
    """Aggregate only members of the current page; a grouped row may have mixed outcomes."""
    member = members.subquery("pending_attempt_member")
    archive = resume_archive_state.c
    a = audit.c
    protected = (
        (member.c.subject_type != "job")
        & ~member.c.path.startswith("mention.")
        & archive.confirmed_at.is_not(None)
        & func.coalesce(cast(archive.manual_profile_protection, String), "null").not_in(
            ("null", "{}")
        )
    )
    code = case((protected, literal("protected")), else_=a.result["code"].as_string())
    http = case((~protected, a.result["httpStatus"].as_integer()))
    attempt = case((~protected, a.result["attemptedAt"].as_string()))
    retry = case((~protected, a.result["retryAt"].as_string()))
    portrait = talent_portrait.c
    portrait_version = (
        select(portrait.profile_version)
        .where(
            portrait.talent_id == member.c.subject_id,
            portrait.is_deleted == 0,
            portrait.state == 2,
        )
        .order_by(portrait.id.desc())
        .limit(1)
        .correlate(member)
        .scalar_subquery()
    )
    version = case(
        (member.c.path.startswith("mention."), member.c.mention_version),
        (member.c.subject_type == "job", member.c.job_version),
        (
            member.c.subject_type == "talent",
            cast(portrait_version, String)
            + literal("/")
            + cast(archive.revision, String),
        ),
        else_=cast(archive.revision, String),
    )
    joined = member.outerjoin(
        resume_archive_state, archive.resume_id == member.c.resume_id
    ).outerjoin(
        audit,
        (a.catalog == member.c.catalog)
        & (a.target_reference == literal("occ:") + cast(member.c.id, String))
        & (a.subject_type == SUBJECT)
        & (a.result["sourceHash"].as_string() == member.c.source_hash)
        & (a.result["sourceVersion"].as_string() == version),
    )
    grouped = (
        select(
            member.c.display_id,
            code.label("code"),
            http.label("http"),
            func.max(attempt).label("attempted_at"),
            func.max(retry).label("retry_at"),
            func.count().label("count"),
        )
        .select_from(joined)
        .group_by(member.c.display_id, code, http)
        .order_by(member.c.display_id, func.max(attempt).desc())
    )
    output = {}
    for row in c.execute(grouped):
        output.setdefault(row.display_id, []).append(
            {
                "code": row.code or "not_recorded",
                "count": row.count,
                "httpStatus": row.http,
                "attemptedAt": row.attempted_at,
                "retryAt": row.retry_at,
            }
        )
    return output
