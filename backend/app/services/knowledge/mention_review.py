"""Explicit review of one portrait skill occurrence, never an entire term."""

from sqlalchemy import select, update

from app.common.util.database_util import locked_insert
from app.common.util.resume_profile_util import redact_resume_text
from app.core.search.events import changed
from app.dao.talent.construction import lock_talents
from app.exception.resume_errors import resume_conflict
from app.models.job import job, job_portrait
from app.models.knowledge import ops_kb_mapping_occurrence as occurrence
from app.models.knowledge import ops_kb_mapping_review_event as review
from app.models.talent import talent_portrait
from app.services.knowledge import management, mapping_catalog
from app.services.knowledge.ops_occurrence import sync as sync_operations
from app.services.knowledge.skill_review import current_skill_sources


def _lock_owner(c, subject, owner):
    """Publisher/consumer lock order: business owner, portrait, occurrence."""
    if subject == "job":
        if not c.scalar(
            select(job.c.id)
            .where(job.c.id == owner, job.c.is_deleted == 0)
            .with_for_update()
        ):
            return False
        return bool(
            c.scalar(
                select(job_portrait.c.id)
                .where(job_portrait.c.job_id == owner, job_portrait.c.is_deleted == 0)
                .order_by(job_portrait.c.id)
                .limit(1)
                .with_for_update()
            )
        )
    if subject == "talent":
        person = lock_talents(c, {owner}).get(owner)
        if not person or not person.get("available"):
            return False
        return bool(
            c.scalar(
                select(talent_portrait.c.id)
                .where(
                    talent_portrait.c.talent_id == owner,
                    talent_portrait.c.is_deleted == 0,
                )
                .with_for_update()
            )
        )
    return False


def decide_mention(c, body, actor, request_hash):
    if (
        body.catalog != "skill"
        or body.group
        or len(body.items) != 1
        or not body.selected_only
        or not body.items[0].source_version
    ):
        raise mapping_catalog._invalid("画像技能须逐条按当前来源版本明确审核")
    selection = body.items[0]
    pk = int(selection.id)
    o = occurrence.c
    base = (o.id == pk, o.catalog == "skill", o.path.startswith("mention."))
    identity = c.execute(select(o.subject_type, o.subject_id).where(*base)).first()
    if not identity or identity.subject_type not in ("job", "talent"):
        raise resume_conflict("所选画像来源已不存在，请刷新后重新选择")

    request = str(body.request_key)
    r = review.c
    locked_insert(
        c,
        review,
        subject_type=identity.subject_type,
        request_key=request,
        request_hash=request_hash,
        catalog="skill",
        action=body.action,
        reason=redact_resume_text(body.reason),
        created_by=actor,
    )
    audit = (
        c.execute(
            select(review)
            .where(r.subject_type == identity.subject_type, r.request_key == request)
            .with_for_update()
        )
        .mappings()
        .one()
    )
    if audit["request_hash"] != request_hash or audit["created_by"] != actor:
        raise resume_conflict("该请求编号已用于不同的审核决定")
    if audit["result"] is not None:
        return audit["result"]["receipt"]

    if not _lock_owner(c, identity.subject_type, identity.subject_id):
        raise resume_conflict("来源画像已失效，请刷新后重新选择")
    row = (
        c.execute(
            select(occurrence).where(*base, o.is_active.is_(True)).with_for_update()
        )
        .mappings()
        .first()
    )
    if (
        not row
        or row["status"] not in ("pending", "manual", "deferred")
        or selection.revision != (row["review_id"] or 0)
        or (selection.sense and selection.sense != (row["sense_key"] or f"old-{pk}"))
        or (selection.auto_revision or "") != str(row["auto_revision"] or "")
    ):
        raise resume_conflict("来源已变化或已归一，请刷新后重新选择")

    live = current_skill_sources(c, occurrence_id=pk).c
    version = c.scalar(select(live.portrait_version).where(live.occurrence_id == pk))
    if version is None or str(version) != selection.source_version:
        raise resume_conflict("来源画像版本已变化，请刷新后重新选择")

    allowed = [set(row["qualifiers"] or ())]
    target = None
    if body.action == "bind":
        target = mapping_catalog.resolve_target(
            c, "skill", body.target_reference, allowed
        )
        if body.publish_alias:
            original = row["original"]
            if any(marker in original for marker in ("[联系方式]", "[邮箱]", "[电话]")):
                raise resume_conflict("脱敏词条不能发布为正式别名")
            mapping_catalog.publish_alias(c, "skill", target, original, allowed, actor)
    elif body.action == "create":
        target = management.create_catalog_entry(
            c,
            "skill",
            body.new_term,
            allowed,
            actor,
            attributes=body.attributes,
            relations=body.relations,
        )
    state = "mapped" if target else "ignored" if body.action == "ignore" else "deferred"
    c.execute(
        update(occurrence)
        .where(*base)
        .values(
            status=state,
            reference=target,
            review_id=audit["id"],
            auto_revision=None,
            review_note=None,
            mapping_method="manual",
            issue_type=None,
            sense_key=None,
            suggestion_json=None,
        )
    )
    jobs = (
        [{"jobId": str(identity.subject_id), "portraitToken": str(version)}]
        if identity.subject_type == "job"
        else []
    )
    result = {
        "requestKey": request,
        "applied": 1,
        "conflicts": [],
        "reference": target,
        "resumeCount": 0,
        "resumes": [],
        "jobCount": len(jobs),
        "jobs": jobs,
    }
    c.execute(
        update(review)
        .where(r.id == audit["id"])
        .values(
            target_reference=target,
            decision_scope="catalog"
            if body.publish_alias or body.action == "create"
            else "local",
            result={
                "receipt": result,
                "selection": [selection.model_dump(exclude_none=True)],
                "publishAlias": body.publish_alias,
            },
        )
    )
    sync_operations(
        c,
        ids=[pk],
        actor=actor,
        applied=(
            {pk: (body.action, "manual", bool(body.publish_alias), audit["created_at"])}
            if body.action in ("create", "bind", "ignore")
            else None
        ),
    )
    # This mention is recall evidence, not an explicit condition field.
    # Publish a search hint without rewriting any other job or talent data.
    changed(c, identity.subject_type, identity.subject_id)
    return result
