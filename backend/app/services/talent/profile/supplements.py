"""Review individual confirmed secondary résumé rows for inclusion in a portrait."""

from sqlalchemy import select, update

from app.common.util.database_util import actor_fields, database_now, inserted
from app.common.util.resume_contact_mask import ResumeContactMask
from app.dao.system.operations import write_operation_log
from app.dao.talent.construction import (
    active_sources,
    available_talent,
    lock_talents,
    mark_profile_pending,
)
from app.dao.talent.profile import _FACT_COLUMNS, _SUPPLEMENT_KIND, source_content_hash
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.resume import resume
from app.models.talent import talent
from app.models.talent import talent_portrait_supplement as supplement
from app.schemas.talent.profile_supplement import SupplementCandidate

_TABLES = {
    table.name: table for table in _FACT_COLUMNS if table.name in _SUPPLEMENT_KIND
}
_LABELS = {
    "resume_certificate": (
        "certificate_name",
        "issuer_name",
        "issued_on",
        "valid_from",
        "valid_until",
    ),
    "resume_award": ("award_name", "issuer_name", "awarded_on", "description"),
    "resume_skill": ("skill_name", "years_of_experience", "last_used_date"),
    "resume_language": ("language_name", "ability_name", "proficiency_text"),
    "resume_education": (
        "school_name",
        "major_name",
        "degree_name",
        "start_date",
        "end_date",
    ),
    "resume_work_experience": (
        "company_name",
        "position_title",
        "start_date",
        "end_date",
        "responsibilities",
        "work_content",
    ),
    "resume_project_experience": (
        "project_name",
        "role_name",
        "start_date",
        "end_date",
        "project_content",
    ),
}
_MASK = ResumeContactMask([])


def _sources(connection, owner):
    primary = connection.scalar(
        select(talent.c.resume_primary_id).where(
            talent.c.id == owner,
            talent.c.tenant_id == 0,
            talent.c.is_deleted == 0,
            available_talent(),
        )
    )
    if not primary:
        raise BusinessError(ErrorCode.TALENT_PROFILE_INELIGIBLE)
    sources = {r["id"]: r["revision"] for r in active_sources(connection, owner)}
    if sources.pop(primary, None) is None:
        raise BusinessError(ErrorCode.TALENT_PROFILE_INELIGIBLE)
    return sources


def _live(connection, owner, documents):
    c = supplement.c
    return list(
        connection.execute(
            select(supplement)
            .where(
                c.talent_id == owner,
                c.source_resume_id.in_(documents),
                c.is_deleted == 0,
                c.revoked_at.is_(None),
            )
            .order_by(c.id)
        ).mappings()
    )


def _candidate(table, row, revision, decisions, file_name=None):
    digest = source_content_hash(table.name, row)
    values = [
        str(row[field]) for field in _LABELS[table.name] if row.get(field) is not None
    ]
    adoption = next(
        (d["id"] for d in decisions if d["source_content_hash"] == digest), None
    )
    return SupplementCandidate(
        source_type=table.name,
        resume_id=str(row["resume_id"]),
        record_id=str(row["id"]),
        revision=revision,
        content_hash=digest.hex(),
        supplement_id=str(adoption) if adoption is not None else None,
        source_file_name=_MASK.text(file_name),
        label=_MASK.text(values[0])[:192] if values else "未命名明细",
        detail=_MASK.text(" · ".join(values[1:]))[:500],
    )


def list_supplements(connection, owner, resume_id=None):
    documents = _sources(connection, owner)
    if resume_id is not None:
        documents = {resume_id: documents[resume_id]} if resume_id in documents else {}
    if not documents:
        return []
    filenames = dict(
        connection.execute(
            select(resume.c.id, resume.c.file_name).where(resume.c.id.in_(documents))
        ).all()
    )
    by_source = {}
    for d in _live(connection, owner, documents):
        key = d["source_resume_id"], d["source_type"], d["source_record_id"]
        by_source.setdefault(key, []).append(d)
    result = []
    for table in _TABLES.values():
        c = table.c
        for row in connection.execute(
            select(table)
            .where(c.resume_id.in_(documents), c.is_deleted == 0)
            .order_by(c.resume_id, c.sort_no, c.id)
        ).mappings():
            key = row["resume_id"], table.name, row["id"]
            result.append(
                _candidate(
                    table,
                    row,
                    documents[row["resume_id"]],
                    by_source.get(key, ()),
                    filenames.get(row["resume_id"]),
                )
            )
    return result


def decide_supplement(connection, owner, decision, actor):
    # Match the résumé-edit lock order (résumé, then owner), before taking a snapshot.
    rid = int(decision.resume_id)
    source = connection.execute(
        select(resume.c.file_name).where(resume.c.id == rid).with_for_update()
    ).one_or_none()
    lock_talents(connection, [owner])
    documents = _sources(connection, owner)
    if source is None or rid not in documents or documents[rid] != decision.revision:
        raise BusinessError(ErrorCode.VERSION_CONFLICT, "补充来源或修订已变化，请刷新")
    table = _TABLES[decision.source_type]
    row = (
        connection.execute(
            select(table).where(
                table.c.id == int(decision.record_id),
                table.c.resume_id == rid,
                table.c.is_deleted == 0,
            )
        )
        .mappings()
        .one_or_none()
    )
    if not row:
        raise BusinessError(ErrorCode.VERSION_CONFLICT, "来源明细已变化，请刷新")
    decisions = [
        d
        for d in _live(connection, owner, [rid])
        if d["source_type"] == table.name and d["source_record_id"] == row["id"]
    ]
    candidate = _candidate(table, row, documents[rid], decisions, source.file_name)
    if (
        decision.content_hash != candidate.content_hash
        or decision.supplement_id != candidate.supplement_id
    ):
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "来源内容或采纳状态已变化，请刷新"
        )
    if bool(candidate.supplement_id) == decision.adopt:
        return candidate
    reason = _MASK.text(decision.reason)[:500]
    if decisions:
        c = supplement.c
        connection.execute(
            update(supplement)
            .where(c.id.in_([d["id"] for d in decisions]))
            .values(
                is_deleted=c.id,
                revoked_at=database_now(connection),
                revoked_by=actor,
                revoke_reason="来源内容已更新" if decision.adopt else reason,
                updated_by=actor,
            )
        )
    adopted_id = None
    if decision.adopt:
        adopted_id = inserted(
            connection,
            supplement,
            talent_id=owner,
            supplement_type=_SUPPLEMENT_KIND[table.name],
            fact_key="row",
            source_type=table.name,
            source_record_id=row["id"],
            source_resume_id=rid,
            source_content_hash=bytes.fromhex(candidate.content_hash),
            adoption_method=1,
            adopted_by=actor,
            adoption_reason=reason,
            **actor_fields(actor),
        )
    mark_profile_pending(connection, owner, actor)
    write_operation_log(
        connection,
        "talent",
        owner,
        action="采纳画像补充事实" if decision.adopt else "撤销画像补充事实",
        reason=reason,
        actor=actor,
    )
    return candidate.model_copy(
        update={"supplement_id": str(adopted_id) if adopted_id else None}
    )
