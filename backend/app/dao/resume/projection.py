"""SQL projections and filters for the resume archive."""

from collections import defaultdict
from datetime import date

from sqlalchemy import (
    and_,
    case,
    exists,
    func,
    or_,
    select,
)

from app.common.constants.resume_constants import RESUME_DOMAIN
from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.util.datetime_util import database_time
from app.common.util.resume_education_order import education_recency_order
from app.dao.resume.contacts import phone_hash_matches
from app.dao.talent.sources import primary_resume_source
from app.models import resume as model
from app.models.parsing import ParseBatchType
from app.models.system import sys_operation_log
from app.models.talent import talent, talent_resume
from app.schemas.resume.request import ResumeSearch


def _summary_order(table):
    return (table.c.sort_no.asc(), table.c.id.asc())


def resume_page_previews(connection, rows):
    """Load at most two ordered previews per matching document using two bounded queries."""
    resume_ids = [row["id"] for row in rows]
    if not resume_ids:
        return {}, {}
    education = model.resume_education
    education_order = (
        *education_recency_order(education.c),
        *_summary_order(education),
    )
    work = model.resume_work_experience
    work_order = (
        case((work.c.is_ongoing == 1, 1), else_=0).desc(),
        work.c.start_date.desc(),
        *_summary_order(work),
    )
    return (
        _page_preview(
            connection,
            education,
            resume_ids,
            education_order,
            ("school_name", "major_name", "degree_name", "education_level"),
        ),
        _page_preview(
            connection, work, resume_ids, work_order, ("company_name", "position_title")
        ),
    )


def _page_preview(connection, table, resume_ids, order, fields):
    date_fields = (
        "start_date",
        "start_precision",
        "end_date",
        "end_precision",
        "is_ongoing",
    )
    ranked = (
        select(
            table.c.resume_id,
            *(table.c[key] for key in (*fields, *date_fields)),
            func.row_number()
            .over(partition_by=table.c.resume_id, order_by=order)
            .label("preview_rank"),
            func.count().over(partition_by=table.c.resume_id).label("preview_count"),
        )
        .where(table.c.resume_id.in_(resume_ids), table.c.is_deleted == 0)
        .subquery()
    )
    statement = (
        select(ranked)
        .where(ranked.c.preview_rank <= 2)
        .order_by(ranked.c.resume_id, ranked.c.preview_rank)
    )
    by_resume = defaultdict(list)
    for row in connection.execute(statement).mappings():
        by_resume[row["resume_id"]].append(row)
    return by_resume


def _has_detail(table, *criteria):
    return exists(
        select(1).where(
            table.c.resume_id == model.resume.c.id, table.c.is_deleted == 0, *criteria
        )
    ).correlate(model.resume)


def _matching_fields(columns, texts, codes):
    return [
        columns[key].contains(value, autoescape=True) for key, value in texts.items()
    ] + [columns[key] == value for key, value in codes.items()]


def _keyword_work_match(columns, query):
    return [
        or_(
            columns.company_name.contains(query, autoescape=True),
            columns.position_title.contains(query, autoescape=True),
        )
    ]


def _work_duration_months():
    basic = model.resume_basic.c
    work = model.resume_work_experience.c
    today = func.current_date()
    current_month = func.year(today) * 12 + func.month(today)
    stored_start = basic.work_start_year * 12 + func.coalesce(basic.work_start_month, 1)
    earliest_work_month = (
        select(func.min(func.year(work.start_date) * 12 + func.month(work.start_date)))
        .where(
            work.resume_id == model.resume.c.id,
            work.is_deleted == 0,
            work.start_date.between(date(1900, 1, 1), today),
        )
        .correlate(model.resume)
        .scalar_subquery()
    )
    first_work_month = func.coalesce(
        case(
            (
                and_(basic.work_start_year >= 1900, stored_start <= current_month),
                stored_start,
            ),
        ),
        earliest_work_month,
    )
    return func.coalesce(
        func.round(basic.work_duration_years * 12),
        basic.total_work_months,
        current_month - first_work_month,
    )


def resume_search_projection(*, include_talent: bool = False):
    resume = model.resume
    basic = model.resume_basic
    latest = model.resume_parse_task.alias("latest_parse_task")
    latest_id = (
        select(model.resume_parse_task.c.id)
        .where(
            model.resume_parse_task.c.resume_id == resume.c.id,
            model.resume_parse_task.c.batch_type == ParseBatchType.RESUME,
            model.resume_parse_task.c.is_deleted == 0,
        )
        .order_by(model.resume_parse_task.c.attempt_no.desc())
        .limit(1)
        .correlate(resume)
        .scalar_subquery()
    )
    parsed = latest.c.finished_at
    snapshot = model.resume_parse_snapshot.alias("resume_review_snapshot")
    operation = sys_operation_log.c
    manual_review_issue = (
        select(case((operation.action == "保留待复核", operation.reason)))
        .where(operation.domain == RESUME_DOMAIN, operation.subject_id == resume.c.id)
        .order_by(operation.id.desc())
        .limit(1)
        .correlate(resume)
        .scalar_subquery()
    )
    source = model.resume_archive_source.outerjoin(
        basic, and_(basic.c.resume_id == resume.c.id, basic.c.is_deleted == 0)
    ).outerjoin(
        latest,
        and_(
            latest.c.resume_id == resume.c.id,
            latest.c.batch_type == ParseBatchType.RESUME,
            latest.c.id == latest_id,
        ),
    )
    status_source = source.outerjoin(
        snapshot,
        and_(
            resume.c.status == ResumeStatus.REVIEW,
            snapshot.c.id
            == func.coalesce(
                model.resume_archive_state.c.backfill_review_task_id,
                case((latest.c.status == ParseStatus.SUCCEEDED, latest.c.id)),
            ),
            snapshot.c.is_deleted == 0,
            snapshot.c.batch_type == ParseBatchType.RESUME,
            snapshot.c.has_result == 1,
        ),
    ).outerjoin(
        talent_resume,
        and_(talent_resume.c.resume_id == resume.c.id, talent_resume.c.is_deleted == 0),
    )
    talent_fields = ()
    if include_talent:
        owner = talent.c
        primary_basic = basic.alias("talent_primary_basic")
        status_source = primary_resume_source(
            status_source.outerjoin(
                talent,
                and_(
                    owner.id == talent_resume.c.talent_id,
                    owner.tenant_id == 0,
                    owner.is_deleted == 0,
                    or_(
                        owner.retention_until.is_(None),
                        owner.retention_until >= func.current_date(),
                    ),
                ),
            ),
            document=resume.alias("talent_primary_resume"),
            basic=primary_basic,
        )
        talent_fields = (
            talent_resume.c.talent_id,
            primary_basic.c.name.label("talent_name"),
        )
    statement = select(
        *(
            resume.c[name]
            for name in (
                "id",
                "status",
                "channel_code",
                "platform_code",
                "ingest_method",
                "file_id",
                "file_name",
                "file_extension",
                "created_at",
                "updated_at",
                "invalid_reason",
            )
        ),
        model.resume_archive_state.c.confirmed_at,
        *(
            basic.c[key]
            for key in (
                "name",
                "current_city_code",
                "gender_code",
                "birth_year",
                "birth_month",
                "birth_day",
                "work_duration_years",
            )
        ),
        func.coalesce(basic.c.current_location, basic.c.current_location_raw).label(
            "current_location"
        ),
        _work_duration_months().label("work_duration_months"),
        parsed.label("parsed_at"),
        latest.c.parse_started_at,
        latest.c.parse_finished_at,
        latest.c.mapping_started_at,
        latest.c.mapping_finished_at,
        latest.c.parse_token_usage,
        latest.c.mapping_token_usage,
        latest.c.status.label("parse_status"),
        latest.c.failure_reason.label("parse_issue"),
        snapshot.c.parsed_json["warnings"].label("review_warnings"),
        manual_review_issue.label("manual_review_issue"),
        talent_resume.c.bind_method,
        talent_resume.c.bind_reason,
        *talent_fields,
    ).select_from(status_source)
    return statement, source, parsed


def resume_search_filters(
    params: ResumeSearch, parsed, phone_hash: bytes | None
) -> list:
    r = model.resume.c
    education = model.resume_education
    work = model.resume_work_experience
    intent = model.resume_intent
    parts = [r.is_deleted == 0]
    if params.channel_code is not None:
        parts.append(r.channel_code == params.channel_code)
    if params.city:
        parts.append(
            or_(
                model.resume_basic.c.current_location.contains(
                    params.city, autoescape=True
                ),
                model.resume_basic.c.current_location_raw.contains(
                    params.city, autoescape=True
                ),
            )
        )
    if params.min_work_years is not None:
        parts.append(_work_duration_months() >= params.min_work_years * 12)
    if params.job_search_status is not None:
        relation = talent_resume.join(talent, talent.c.id == talent_resume.c.talent_id)
        parts.append(
            exists(
                select(1)
                .select_from(relation)
                .where(
                    talent_resume.c.resume_id == r.id,
                    talent_resume.c.is_deleted == 0,
                    talent.c.is_deleted == 0,
                    talent.c.state == 1,
                    talent.c.tenant_id == 0,
                    talent.c.job_search_status == params.job_search_status,
                )
            ).correlate(model.resume)
        )
    grouped = (
        (
            education,
            {"school_name": params.school, "major_name": params.major},
            {"education_level": params.education_level},
        ),
        (
            work,
            {"company_name": params.company, "position_title": params.position},
            {},
        ),
        (
            intent,
            {
                "expected_title": params.expected_title,
                "salary_text": params.salary,
            },
            {},
        ),
        (model.resume_skill, {"skill_name": params.skill}, {}),
        (
            model.resume_project_experience,
            {"project_name": params.project},
            {},
        ),
    )
    if params.certificate:
        award = model.resume_award
        parts.append(
            _has_detail(
                award,
                award.c.kind == 2,
                award.c.award_name.contains(params.certificate, autoescape=True),
            )
        )
    for table, texts, codes in grouped:
        text_filters = {key: value for key, value in texts.items() if value}
        code_filters = {key: value for key, value in codes.items() if value is not None}
        matches = _matching_fields(table.c, text_filters, code_filters)
        if table is intent and params.expected_city:
            matches.append(
                or_(
                    intent.c.expected_city.contains(
                        params.expected_city, autoescape=True
                    ),
                    intent.c.expected_city_raw.contains(
                        params.expected_city, autoescape=True
                    ),
                )
            )
        if matches:
            parts.append(_has_detail(table, *matches))
    if params.q:
        q = params.q
        search = [
            model.resume_basic.c.name.contains(q, autoescape=True),
            _has_detail(work, *_keyword_work_match(work.c, q)),
        ]
        if phone_hash is not None:
            search.append(
                phone_hash_matches(model.resume_basic.c.contact_entries, phone_hash)
            )
        parts.append(or_(*search))
    if params.parsed_from:
        parts.append(parsed >= database_time(params.parsed_from))
    if params.parsed_to:
        parts.append(parsed < database_time(params.parsed_to))
    return parts
