"""Read mapping groups and occurrences from current résumé fields."""

from sqlalchemy import String, and_, cast, func, or_, select
from sqlalchemy.engine import Engine

from app.common.enums.resume_enums import ResumeStatus
from app.common.util.datetime_util import api_time
from app.models.knowledge import (
    RESUME_MAPPING_SUBJECT,
    kb_mapping_occurrence,
    kb_mapping_review,
)
from app.models.resume import resume
from app.schemas.common.response import Page
from app.schemas.resume.mapping import (
    MappingGroup,
    MappingGroups,
    MappingOccurrence,
    MappingQuery,
)


def _selection(params: MappingQuery):
    o, r = kb_mapping_occurrence.c, resume.c
    source = kb_mapping_occurrence.join(resume, r.id == o.subject_id)
    filters = [
        o.subject_type == RESUME_MAPPING_SUBJECT,
        o.is_active.is_(True),
        or_(o.status != "mapped", o.review_id.is_not(None)),
        r.is_deleted == 0,
        r.status != ResumeStatus.INVALID,
    ]
    if params.status != "all":
        filters.append(o.status == params.status)
    if params.catalog:
        filters.append(o.catalog == params.catalog)
    if params.resume_id:
        filters.append(o.subject_id == int(params.resume_id))
    if params.parse_task_id:
        filters.append(o.parse_task_id == int(params.parse_task_id))
    if params.term_key:
        filters.append(o.term_key == params.term_key)
    if params.path:
        filters.append(o.path == params.path)
    if params.q:
        fields = [o.original, o.candidate_name, r.file_name]
        matches = [field.contains(params.q, autoescape=True) for field in fields]
        if (
            params.q.isascii()
            and params.q.isdecimal()
            and len(params.q) <= 19
            and int(params.q) < 2**63
        ):
            matches.append(o.subject_id == int(params.q))
        filters.append(or_(*matches))
    name = func.coalesce(
        func.nullif(o.candidate_name, ""), r.file_name, cast(o.subject_id, String)
    )
    return source, filters, name


def mapping_groups(engine: Engine, params: MappingQuery) -> MappingGroups:
    source, filters, name = _selection(params)
    o = kb_mapping_occurrence.c
    count = func.count()
    people = func.count(func.distinct(o.subject_id))
    if params.view == "resume":
        keys = (o.subject_id,)
        columns = (o.subject_id.label("resume_id"), func.max(name).label("label"))
    else:
        keys = (o.catalog, o.term_key)
        columns = (*keys, func.min(o.original).label("label"))
    grouped = (
        select(*columns, count.label("occurrence_count"), people.label("resume_count"))
        .select_from(source)
        .where(*filters)
        .group_by(*keys)
    )
    with engine.connect() as connection:
        total = connection.scalar(
            select(func.count()).select_from(grouped.order_by(None).subquery())
        )
        occurrence_count, resume_count = connection.execute(
            select(count, people).select_from(source).where(*filters)
        ).one()
        rows = connection.execute(
            grouped.order_by(count.desc(), *keys)
            .offset(params.offset)
            .limit(params.page_size)
        ).mappings()
        items = []
        for row in rows:
            values = dict(row)
            if "resume_id" in values:
                values["resume_id"] = str(values["resume_id"])
            items.append(MappingGroup(**values))
    return MappingGroups(
        list=items,
        total=total,
        pageNo=params.page_no,
        pageSize=params.page_size,
        occurrenceCount=occurrence_count,
        resumeCount=resume_count,
    )


def mapping_occurrences(
    engine: Engine, params: MappingQuery
) -> Page[MappingOccurrence]:
    source, filters, name = _selection(params)
    o = kb_mapping_occurrence.c
    review = kb_mapping_review.c
    query = (
        select(
            o.id,
            o.subject_id.label("resume_id"),
            resume.c.revision,
            o.is_active.label("current"),
            and_(
                resume.c.status.not_in((ResumeStatus.PENDING, ResumeStatus.PARSING)),
                o.status.in_(("pending", "deferred", "ignored")),
            ).label("editable"),
            resume.c.confirmed_at.is_not(None).label("confirmed"),
            name.label("candidate_name"),
            o.catalog,
            o.path,
            o.source_field,
            o.original,
            o.term_key,
            o.context,
            o.qualifiers,
            o.status,
            o.reference,
            o.parse_task_id,
            review.reason.label("decision_reason"),
            review.created_by.label("reviewed_by"),
            review.created_at.label("reviewed_at"),
        )
        .select_from(
            source.outerjoin(
                kb_mapping_review,
                and_(review.id == o.review_id, review.subject_type == o.subject_type),
            )
        )
        .where(*filters)
    )
    with engine.connect() as connection:
        total = connection.scalar(
            select(func.count()).select_from(source).where(*filters)
        )
        rows = connection.execute(
            query.order_by(o.subject_id.desc(), o.id)
            .offset(params.offset)
            .limit(params.page_size)
        ).mappings()
        items = []
        for row in rows:
            values = dict(row)
            for key in ("id", "resume_id", "parse_task_id"):
                if values[key] is not None:
                    values[key] = str(values[key])
            values["qualifiers"] = values["qualifiers"] or []
            values["reviewed_at"] = api_time(values["reviewed_at"])
            items.append(MappingOccurrence(**values))
    return Page[MappingOccurrence].from_request(params, items, total)
