"""Read mapping groups and occurrences from current résumé fields."""

from sqlalchemy import String, and_, case, cast, func, literal, or_, select
from sqlalchemy.engine import Connection, Engine

from app.common.constants.resume_constants import SEMANTIC_OCCURRENCE_PREFIX
from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import ProfileState
from app.common.util.datetime_util import api_time
from app.dao.talent.construction import available_talent
from app.dao.talent.sources import primary_resume_source
from app.models.job import job, job_basic, job_portrait
from app.models.knowledge import (
    JOB_MAPPING_SUBJECT,
    RESUME_MAPPING_SUBJECT,
    TALENT_MAPPING_SUBJECT,
    ops_kb_mapping_occurrence,
    ops_kb_mapping_review_event,
)
from app.models.resume import (
    resume,
    resume_archive_source,
    resume_archive_state,
    resume_basic,
)
from app.models.talent import talent, talent_portrait, talent_resume
from app.schemas.common.response import Page
from app.schemas.knowledge.mapping import (
    MappingGroup,
    MappingGroups,
    MappingOccurrence,
    MappingQuery,
)
from app.services.knowledge.source_review_routing import (
    PROTECTED_REASON,
    protected_business_source,
)


def _protected_pending(o):
    return and_(o.status == "pending", protected_business_source())


def _review_status(o):
    return case((_protected_pending(o), "manual"), else_=o.status)


def mapping_selection(params: MappingQuery, *, complete=False):
    o, r = ops_kb_mapping_occurrence.c, resume.c
    portrait = o.subject_type == TALENT_MAPPING_SUBJECT
    job_occurrence = o.subject_type == JOB_MAPPING_SUBJECT
    primary = resume.alias("primary_resume")
    primary_basic = resume_basic.alias("primary_resume_basic")
    source = (
        primary_resume_source(
            ops_kb_mapping_occurrence.outerjoin(
                resume_archive_source,
                and_(
                    ~job_occurrence,
                    r.id == func.coalesce(o.source_resume_id, o.subject_id),
                ),
            )
            .outerjoin(
                talent,
                and_(portrait, talent.c.id == o.subject_id, talent.c.is_deleted == 0),
            )
            .outerjoin(
                talent_portrait,
                and_(
                    talent_portrait.c.talent_id == talent.c.id,
                    talent_portrait.c.is_deleted == 0,
                ),
            )
            .outerjoin(
                talent_resume,
                and_(
                    talent_resume.c.talent_id == talent.c.id,
                    talent_resume.c.resume_id == r.id,
                    talent_resume.c.is_deleted == 0,
                ),
            ),
            document=primary,
            basic=primary_basic,
        )
        .outerjoin(
            job,
            and_(
                job_occurrence,
                job.c.id == o.subject_id,
                job.c.is_deleted == 0,
            ),
        )
        .outerjoin(
            job_basic, and_(job_basic.c.job_id == job.c.id, job_basic.c.is_deleted == 0)
        )
        .outerjoin(
            job_portrait,
            and_(
                job_portrait.c.job_id == job.c.id,
                job_portrait.c.is_deleted == 0,
                job_portrait.c.facts_token == job.c.facts_token,
                job_portrait.c.change_token == o.job_portrait_token,
            ),
        )
    )
    filters = [
        or_(
            and_(
                r.is_deleted == 0,
                r.status != ResumeStatus.FAILED,
                or_(
                    o.subject_type == RESUME_MAPPING_SUBJECT,
                    and_(
                        portrait,
                        available_talent(),
                        talent_resume.c.id.is_not(None),
                        resume_archive_state.c.confirmed_at.is_not(None),
                        talent_portrait.c.state == ProfileState.AVAILABLE,
                    ),
                ),
            ),
            and_(job_occurrence, job_portrait.c.id.is_not(None)),
        ),
        o.is_active.is_(True),
        o.catalog != "ethnicity",
        ~o.path.startswith("mention."),
        or_(
            complete,
            o.status != "mapped",
            o.review_id.is_not(None),
            o.auto_revision.is_not(None),
        ),
    ]
    if params.subject_type:
        filters.append(o.subject_type == params.subject_type)
    if params.issue:
        filters.append(o.issue_type == params.issue)
    if params.status != "all":
        filters.append(_review_status(o) == params.status)
    if params.selected_catalogs:
        filters.append(o.catalog.in_(params.selected_catalogs))
    if params.resume_id:
        filters.append(r.id == int(params.resume_id))
    if params.job_id:
        filters.append(job.c.id == int(params.job_id))
    if params.parse_task_id:
        filters.append(o.parse_task_id == int(params.parse_task_id))
    if params.term_key:
        filters.append(o.term_key == params.term_key)
    if params.path:
        filters.append(o.path == params.path)
    if params.q:
        fields = [
            o.original,
            o.candidate_name,
            primary_basic.c.name,
            r.file_name,
            job_basic.c.title,
        ]
        matches = [field.contains(params.q, autoescape=True) for field in fields]
        if (
            params.q.isascii()
            and params.q.isdecimal()
            and len(params.q) <= 19
            and int(params.q) < 2**63
        ):
            matches.append(r.id == int(params.q))
            matches.append(job.c.id == int(params.q))
        filters.append(or_(*matches))
    if complete:
        # The operations directory links to the business subject itself, not its
        # historical candidate-name snapshot (or the résumé behind a portrait).
        return source, filters, case(
            (job_occurrence, func.nullif(func.trim(job_basic.c.title), "")),
            (
                portrait,
                func.coalesce(
                    func.nullif(func.trim(primary_basic.c.name), ""),
                    func.nullif(func.trim(o.candidate_name), ""),
                ),
            ),
            else_=func.coalesce(
                func.nullif(func.trim(r.file_name), ""),
                func.nullif(func.trim(o.candidate_name), ""),
            ),
        )
    name = func.coalesce(
        job_basic.c.title,
        func.nullif(o.candidate_name, ""),
        primary_basic.c.name,
        r.file_name,
        cast(r.id, String),
        cast(job.c.id, String),
    )
    return source, filters, name


def mapping_groups(engine: Engine, params: MappingQuery) -> MappingGroups:
    source, filters, name = mapping_selection(params)
    o = ops_kb_mapping_occurrence.c
    count = func.count()
    people = func.count(func.distinct(resume.c.id))
    jobs = func.count(func.distinct(job.c.id))
    if params.view == "resume":
        keys = (resume.c.id, job.c.id)
        columns = (
            resume.c.id.label("resume_id"),
            job.c.id.label("job_id"),
            func.max(name).label("label"),
        )
    else:
        keys = (o.catalog, o.term_key)
        columns = (*keys, func.min(o.original).label("label"))
    grouped = (
        select(
            *columns,
            count.label("occurrence_count"),
            people.label("resume_count"),
            jobs.label("job_count"),
        )
        .select_from(source)
        .where(*filters)
        .group_by(*keys)
    )
    with engine.connect() as connection:
        total = connection.scalar(
            select(func.count()).select_from(grouped.order_by(None).subquery())
        )
        occurrence_count, resume_count, job_count = connection.execute(
            select(count, people, jobs).select_from(source).where(*filters)
        ).one()
        rows = connection.execute(
            grouped.order_by(count.desc(), *keys)
            .offset(params.offset)
            .limit(params.page_size)
        ).mappings()
        items = []
        for row in rows:
            values = dict(row)
            for key in ("resume_id", "job_id"):
                if values.get(key) is not None:
                    values[key] = str(values[key])
            items.append(MappingGroup(**values))
    return MappingGroups(
        list=items,
        total=total,
        pageNo=params.page_no,
        pageSize=params.page_size,
        occurrenceCount=occurrence_count,
        resumeCount=resume_count,
        jobCount=job_count,
    )


def mapping_occurrences(
    connection: Connection, params: MappingQuery
) -> Page[MappingOccurrence]:
    source, filters, name = mapping_selection(params)
    o = ops_kb_mapping_occurrence.c
    review = ops_kb_mapping_review_event.c
    query = (
        select(
            o.id,
            o.subject_type,
            resume.c.id.label("resume_id"),
            job.c.id.label("job_id"),
            o.job_requirement_id.label("requirement_id"),
            talent.c.id.label("talent_id"),
            case(
                (
                    or_(
                        o.subject_type == TALENT_MAPPING_SUBJECT,
                        o.subject_type == JOB_MAPPING_SUBJECT,
                        o.path.startswith(SEMANTIC_OCCURRENCE_PREFIX),
                    ),
                    func.coalesce(o.review_id, 0),
                ),
                else_=func.coalesce(resume_archive_state.c.revision, 0),
            ).label("revision"),
            o.is_active.label("current"),
            and_(
                or_(
                    job.c.id.is_not(None),
                    resume.c.status.not_in(
                        (ResumeStatus.PENDING, ResumeStatus.PARSING)
                    ),
                ),
                or_(
                    o.status.in_(("pending", "manual", "deferred", "ignored")),
                    o.auto_revision.is_not(None),
                ),
            ).label("editable"),
            or_(
                job.c.id.is_not(None), resume_archive_state.c.confirmed_at.is_not(None)
            ).label("confirmed"),
            name.label("candidate_name"),
            o.catalog,
            o.path,
            o.source_field,
            o.original,
            o.term_key,
            o.context,
            o.qualifiers,
            _review_status(o).label("status"),
            o.reference,
            o.auto_revision,
            o.parse_task_id,
            case(
                (_protected_pending(o), literal(PROTECTED_REASON)),
                else_=func.coalesce(review.reason, o.review_note),
            ).label("decision_reason"),
            review.created_by.label("reviewed_by"),
            review.created_at.label("reviewed_at"),
        )
        .select_from(
            source.outerjoin(
                ops_kb_mapping_review_event,
                review.id == o.review_id,
            )
        )
        .where(*filters)
    )
    total = connection.scalar(select(func.count()).select_from(source).where(*filters))
    rows = connection.execute(
        query.order_by(job.c.id.desc(), resume.c.id.desc(), o.id)
        .offset(params.offset)
        .limit(params.page_size)
    ).mappings()
    items = []
    for row in rows:
        values = dict(row)
        for key in (
            "id",
            "resume_id",
            "job_id",
            "requirement_id",
            "talent_id",
            "parse_task_id",
            "auto_revision",
        ):
            if values[key] is not None:
                values[key] = str(values[key])
        values["qualifiers"] = values["qualifiers"] or []
        values["reviewed_at"] = api_time(values["reviewed_at"])
        items.append(MappingOccurrence(**values))
    return Page[MappingOccurrence].from_request(params, items, total)
