"""Read episode fields for automatic review and store safe last-attempt receipts."""

import json
from hashlib import sha256
from uuid import NAMESPACE_URL, uuid5

from sqlalchemy import String, case, cast, func, literal, select, update
from sqlalchemy.dialects.mysql import insert

from app.models.knowledge import CATALOGS
from app.models.knowledge import ops_kb_mapping_occurrence as occurrence
from app.models.knowledge import ops_kb_mapping_review_event as audit
from app.models.resume import (
    resume_archive_state,
    resume_intent,
    resume_project_experience,
    resume_work_experience,
)
from app.models.talent import talent_portrait

SUBJECT = "judge_attempt"
ACTOR = "kb-judge"
ACTION = "retry"


def automatic_bindings(c, catalog, *, after=0, limit=250, ids=None, terms=()):
    """Page only machine decisions. A write re-reads its exact rows under lock."""
    spec = CATALOGS[catalog]
    t, o = spec.table.c, occurrence.c
    stmt = (
        select(
            occurrence,
            t[spec.label].label("target_label"),
            t.aliases.label("target_aliases"),
        )
        .join(spec.table, o.reference == t[spec.reference])
        .where(
            o.catalog == catalog,
            o.id > after,
            o.is_active == 1,
            o.status == "mapped",
            o.review_id.is_(None),
            o.mapping_method == "judge",
            o.decision_source == "judge",
            o.decision_action.in_(("bind", "alias")),
            o.auto_revision.is_not(None),
            o.source_hash.is_not(None),
            t.state == 1,
            t.is_deleted == 0,
        )
        .order_by(o.id)
    )
    if terms:
        stmt = stmt.where(o.term_key.in_(terms))
    if ids is not None:
        stmt = stmt.where(o.id.in_(ids)).with_for_update()
    else:
        stmt = stmt.limit(limit)
    return c.execute(stmt).mappings().all()


def requeue(c, ids, reason):
    c.execute(
        update(occurrence)
        .where(occurrence.c.id.in_(ids))
        .values(
            reference=None,
            status="pending",
            mapping_method=None,
            auto_revision=None,
            effective_review_id=None,
            review_note=reason,
            suggestion_json=None,
            issue_type=None,
            sense_key=None,
        )
    )


def vacancy_context(c, owners, *, lock=False):
    if not owners:
        return {}
    from app.dao.job.published import _current_archive
    from app.models.job import job_basic, job_primary_address

    b = job_basic.c
    statement = (
        select(
            b.job_id,
            b.title,
            b.industry_name,
            b.industry_concept_code,
            job_primary_address.c.work_city,
        )
        .select_from(_current_archive())
        .where(b.job_id.in_(owners))
        .order_by(b.job_id)
    )
    if lock:
        statement = statement.with_for_update(read=True)
    return {r.job_id: r for r in c.execute(statement)}


def archive_context(c, requested, *, lock=False):
    """Read only the selected owners. Match the zero-based order used by read_profile."""
    sections = {
        "work": (
            resume_work_experience,
            ("role_name", "department_name", "responsibilities", "work_content"),
        ),
        "projects": (
            resume_project_experience,
            ("role_name", "responsibilities", "project_content"),
        ),
        "intents": (resume_intent, ()),
    }
    for section, (table, extra) in sections.items():
        owners = requested.get(section)
        if not owners:
            continue
        t = table.c
        title, industry = (
            (t.expected_title, t.expected_industry)
            if section == "intents"
            else (t.position_title, t.industry_name)
        )
        statement = (
            select(
                t.resume_id,
                title.label("position"),
                industry.label("industry"),
                (
                    literal(None) if section == "intents" else t.industry_concept_code
                ).label("sector_ref"),
                *(func.substr(t[name], 1, 1500).label(name) for name in extra),
            )
            .where(t.resume_id.in_(owners), t.is_deleted == 0)
            .order_by(t.resume_id, t.sort_no, t.id)
        )
        last, offset = None, 0
        if lock:
            statement = statement.with_for_update(read=True)
        for values in c.execute(statement).mappings():
            owner = values["resume_id"]
            offset = offset + 1 if owner == last else 0
            last = owner
            if offset in owners[owner]:
                yield section, owner, offset, values


def receipt_rows(term, *, code, attempted_at, retry_at=None, http_status=None):
    """One current receipt per occurrence+input, with no prompts or provider body."""
    at = attempted_at.isoformat(timespec="seconds")
    retry = retry_at.isoformat(timespec="seconds") if retry_at else None
    for row in term.rows:
        if row.status != "pending" and not getattr(row, "recheck", False):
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
