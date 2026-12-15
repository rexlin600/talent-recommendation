"""Review the deduplicated occupational vocabulary and propagate precise bindings."""

from collections import defaultdict

from sqlalchemy import String, case, cast, func, select, update

from app.common.enums.job_enums import JobPortraitState
from app.common.util.resume_text_util import resume_lookup_key
from app.dao.job.portrait import JobPortraitDAO, _recruiting_job
from app.dao.job.published import _current_facts
from app.dao.knowledge.catalog import catalog_table
from app.dao.talent.construction import mark_profile_pending
from app.exception.resume_errors import resume_conflict, resume_not_found
from app.models.job import job, job_portrait
from app.models.knowledge import audit_kb_mapping_occurrence
from app.models.talent import talent_portrait
from app.schemas.common.response import Page
from app.schemas.knowledge.skill_candidates import (
    SkillCandidate,
    SkillDecisionReceipt,
    SkillSource,
)
from app.services.knowledge.mapping_catalog import (
    next_revision,
    publish_alias,
    resolve_target,
)
from app.services.knowledge.skill_mappings import all_mentions, skill_mentions


def current_skill_sources(connection, code=None, *, include_ignored=False):
    # Validate the entire source manifest before returning any of its quotations.
    from app.services.recommendation.search_projection import candidate_rows
    from app.services.talent.profile.visibility import current_publications

    mentions = (
        all_mentions.subquery("skill_mentions") if include_ignored else skill_mentions
    )
    src = mentions.c
    owners = select(src.subject_id).where(src.subject_type == "talent").distinct()
    if code is not None:
        owners = owners.where(src.concept_code == code)
    rows = candidate_rows(connection, func.current_date(), owners=owners)
    people = current_publications(
        connection, rows, for_directory=True, sources_only=True
    )
    p, j = job_portrait.c, job.c
    jobs = (
        select(mentions, p.change_token.label("portrait_version"))
        .select_from(
            mentions.join(job, src.subject_id == j.id).join(
                job_portrait, p.job_id == j.id
            )
        )
        .where(
            src.subject_type == "job",
            *_current_facts(),
            _recruiting_job(),
            p.facts_token == j.facts_token,
            p.is_deleted == 0,
            p.change_token.is_not(None),
            p.state == JobPortraitState.READY,
        )
    )
    talents = (
        select(
            mentions,
            cast(talent_portrait.c.profile_version, String).label("portrait_version"),
        )
        .select_from(
            mentions.join(
                talent_portrait, talent_portrait.c.talent_id == src.subject_id
            )
        )
        .where(
            src.subject_type == "talent",
            src.subject_id.in_(list(people)),
            talent_portrait.c.is_deleted == 0,
        )
    )
    if code is not None:
        jobs = jobs.where(src.concept_code == code)
        talents = talents.where(src.concept_code == code)
    return jobs.union_all(talents).subquery()


def skill_candidates(connection, query):
    _, kb, _ = catalog_table("skill")
    visible = current_skill_sources(connection, query.code)
    src = visible.c
    filters = [kb.c.is_deleted == 0, kb.c.state == query.state]
    if query.code:
        filters.append(kb.c.concept_code == query.code)
    if query.q:
        filters.append(kb.c.concept_name.contains(query.q.strip(), autoescape=True))
    if query.kind:
        filters.append(kb.c.skill_kind == query.kind)
    if query.state == 3:
        states = ("manual",) if query.manual_only else ("pending", "manual")
        filters.append(
            select(src.concept_code)
            .where(src.concept_code == kb.c.concept_code, src.status.in_(states))
            .exists()
        )
    total = connection.scalar(select(func.count()).select_from(kb).where(*filters))
    counts = (
        select(
            src.concept_code,
            func.sum(case((src.subject_type == "job", 1), else_=0)).label("jobs"),
            func.sum(case((src.subject_type == "talent", 1), else_=0)).label("talents"),
            func.count().label("subjects"),
        )
        .group_by(src.concept_code)
        .subquery()
    )
    rows = connection.execute(
        select(
            kb.c.concept_code,
            kb.c.concept_name,
            kb.c.skill_kind,
            kb.c.state,
            kb.c.review_note,
            counts.c.jobs,
            counts.c.talents,
        )
        .select_from(kb.outerjoin(counts, counts.c.concept_code == kb.c.concept_code))
        .where(*filters)
        .order_by(counts.c.subjects.desc(), kb.c.concept_name, kb.c.id)
        .offset(query.offset)
        .limit(query.page_size)
    ).all()
    examples = defaultdict(list)
    if rows:
        ranked = (
            select(
                visible,
                func.row_number()
                .over(
                    partition_by=(src.concept_code, src.subject_type),
                    order_by=src.subject_id,
                )
                .label("n"),
            )
            .where(src.concept_code.in_([r.concept_code for r in rows]))
            .subquery()
        )
        for r in connection.execute(
            select(ranked)
            .where(ranked.c.n <= 2)
            .order_by(ranked.c.concept_code, ranked.c.subject_type, ranked.c.n)
        ).mappings():
            examples[r["concept_code"]].append(
                SkillSource(
                    subject_type=r["subject_type"],
                    subject_id=str(r["subject_id"]),
                    source_field=r["source_field"],
                    portrait_version=r["portrait_version"],
                    excerpt=r["excerpt"],
                )
            )
    items = [
        SkillCandidate(
            code=r.concept_code,
            review_note=r.review_note,
            label=r.concept_name,
            state=r.state,
            kind=r.skill_kind,
            job_count=r.jobs or 0,
            talent_count=r.talents or 0,
            sources=examples[r.concept_code],
        )
        for r in rows
    ]
    return Page[SkillCandidate].from_request(query, items, total)


def decide_skill(connection, code, body, actor):
    _, kb, _ = catalog_table("skill")
    row = (
        connection.execute(
            select(kb)
            .where(kb.c.concept_code == code, kb.c.is_deleted == 0)
            .with_for_update()
        )
        .mappings()
        .first()
    )
    if not row:
        raise resume_not_found("技能候选不存在")
    if row["state"] != 3:
        raise resume_conflict("该候选已处理，请刷新列表")
    label, kind = row["concept_name"], body.kind or row["skill_kind"]
    if body.action == "approve":
        target = code
        state = 1
    elif body.action == "merge":
        target = resolve_target(connection, "skill", body.target_code, [{kind}])
        publish_alias(connection, "skill", target, label, [{kind}], actor)
        state = 2
    else:
        target = None
        state = 2
    changes = {
        "state": state,
        "skill_kind": kind,
        "updated_by": actor,
        "review_note": "人工审核",
    }
    if body.action == "approve":
        changes["catalog_revision"] = next_revision(connection, kb)
    connection.execute(update(kb).where(kb.c.id == row["id"]).values(**changes))
    jobs_updated = talents_queued = 0
    if target:
        occ, portrait = (
            audit_kb_mapping_occurrence.c,
            job_portrait.c,
        )
        current = current_skill_sources(connection, code).c
        owners = connection.execute(
            select(current.subject_type, current.subject_id).order_by(
                current.subject_id
            )
        ).all()
        people = [owner for subject, owner in owners if subject == "talent"]
        jobs = [owner for subject, owner in owners if subject == "job"]
        for person in people:
            mark_profile_pending(connection, person, actor)
        talents_queued = len(people)
        terms = connection.execute(
            select(
                occ.subject_id,
                occ.job_portrait_token,
                occ.job_requirement_term_id,
                occ.qualifiers,
            )
            .join(
                job_portrait,
                (portrait.job_id == occ.subject_id)
                & (portrait.change_token == occ.job_portrait_token),
            )
            .where(
                occ.subject_type == "job",
                occ.subject_id.in_(jobs),
                occ.is_active.is_(True),
                occ.catalog == "skill",
                occ.status.in_(("pending", "manual")),
                occ.term_key == resume_lookup_key(label),
                occ.job_requirement_term_id.is_not(None),
                portrait.is_deleted == 0,
            )
            .order_by(occ.subject_id, occ.id)
        )
        groups = defaultdict(dict)
        for owner, token, term, qualifiers in terms:
            if not qualifiers or kind in qualifiers:
                groups[owner, token][term] = ("skill", target)
        for (owner, token), mapping in groups.items():
            JobPortraitDAO(connection).apply_mapping_review(
                owner, token, mapping, actor
            )
        jobs_updated = len(groups)
    from app.services.knowledge.management import receipt
    from app.services.knowledge.skill_mappings import resolve_mentions

    applied = resolve_mentions(connection, code, target, "人工审核")
    receipt(
        connection,
        catalog="skill",
        action=body.action,
        target=target or code,
        source="manual",
        scope="catalog",
        actor=actor,
        reason="技能候选人工决策",
        result={"source": code, "applied": applied},
    )
    return SkillDecisionReceipt(
        code=code,
        state=state,
        target_code=target,
        jobs_updated=jobs_updated,
        talents_queued=talents_queued,
    )
