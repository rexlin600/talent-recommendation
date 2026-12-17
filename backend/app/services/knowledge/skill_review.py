"""Review the occupational vocabulary without deciding business occurrences."""

from collections import defaultdict

from sqlalchemy import String, case, cast, func, select

from app.common.enums.job_enums import JobPortraitState
from app.dao.job.portrait import _recruiting_job
from app.dao.job.published import _current_facts
from app.dao.knowledge.catalog import catalog_table
from app.models.job import job, job_portrait
from app.models.talent import talent_portrait
from app.schemas.common.response import Page
from app.schemas.knowledge.skill_candidates import (
    SkillCandidate,
    SkillDecisionReceipt,
    SkillSource,
)
from app.services.knowledge.skill_mappings import all_mentions, skill_mentions


def current_skill_sources(connection, code=None, *, include_ignored=False, occurrence_id=None):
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
    if occurrence_id is not None:
        owners = owners.where(src.occurrence_id == occurrence_id)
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
    if occurrence_id is not None:
        jobs = jobs.where(src.occurrence_id == occurrence_id)
        talents = talents.where(src.occurrence_id == occurrence_id)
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
    if query.state == 3 and (query.manual_only or not query.include_unlinked):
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
    from app.services.knowledge.candidate_batches import decide_one

    state, target = decide_one(
        connection, "skill", code, body.action, actor,
        target=body.target_code, kind=body.kind,
    )
    return SkillDecisionReceipt(
        code=code, state=state, target_code=target,
        jobs_updated=0, talents_queued=0,
    )
