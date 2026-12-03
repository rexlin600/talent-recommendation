from sqlalchemy import Engine, and_, func, or_, select

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import ProfileState, TalentState
from app.common.util.database_util import one
from app.common.util.datetime_util import api_time, database_time
from app.common.util.resume_contact_mask import ResumeContactMask
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.resume import resume, resume_basic, resume_intent
from app.models.talent import talent, talent_profile, talent_resume
from app.schemas.talent import (
    TalentDetail,
    TalentDirectorySearch,
    TalentList,
    TalentSource,
    TalentSummary,
)
from app.services.resume.dictionary import region_dictionary_labels
from app.services.talent.profile_visibility import published_previews

_SOURCE_FILENAME_MASK = ResumeContactMask([])
_INTENT_PREVIEW_FIELDS = (
    "expected_title",
    "expected_city",
    "salary_text",
    "salary_min",
    "salary_max",
    "salary_currency",
    "salary_period",
    "notice_period_days",
)


def _select_sources(*columns):
    r, b = resume.c, talent_resume.c
    return (
        select(*columns)
        .select_from(talent_resume.join(resume, r.id == b.resume_id))
        .where(
            b.is_deleted == 0,
            r.is_deleted == 0,
            r.confirmed_at.is_not(None),
            r.status != ResumeStatus.INVALID,
        )
    )


def _select_summary(*extra_columns):
    t, p = talent.c, talent_profile.c
    primary_resume_id = (
        _select_sources(resume.c.id)
        .where(talent_resume.c.talent_id == t.id, resume.c.id == t.resume_primary_id)
        .correlate(talent)
        .scalar_subquery()
    )
    return select(
        t.id,
        t.name,
        t.current_location,
        primary_resume_id.label("primary_resume_id"),
        t.latest_company_name.label("company"),
        t.latest_position_title.label("position"),
        t.graduated_school_name.label("school"),
        t.highest_degree_name.label("degree"),
        t.highest_education_level.label("education_level"),
        t.work_start_year,
        t.latest_job_start_date,
        t.latest_job_start_precision,
        t.latest_job_end_date,
        t.latest_job_end_precision,
        t.latest_job_is_ongoing,
        t.expected_title,
        t.expected_city,
        t.job_search_status,
        t.salary_text,
        t.salary_min,
        t.salary_max,
        t.salary_currency,
        t.salary_period,
        t.notice_period_days,
        t.updated_at,
        t.created_at,
        t.last_active_at,
        t.version,
        t.state,
        p.state.label("profile_state"),
        p.profile_version,
        p.total_work_years,
        *extra_columns,
    ).select_from(
        talent.outerjoin(talent_profile, and_(p.talent_id == t.id, p.is_deleted == 0))
    )


def _visible_talents():
    t = talent.c
    return (
        t.tenant_id == 0,
        t.is_deleted == 0,
        or_(t.retention_until.is_(None), t.retention_until >= func.current_date()),
    )


def _meaningful_intents(connection, resume_ids):
    intent = resume_intent.c
    # Keep one coherent preview. A marked preference wins, followed by résumé order.
    preferred = (
        select(
            intent.resume_id,
            *(intent[key] for key in _INTENT_PREVIEW_FIELDS),
            intent.expected_city_code,
            intent.expected_city_raw,
            func.row_number()
            .over(
                partition_by=intent.resume_id,
                order_by=(intent.is_primary.desc(), intent.sort_no, intent.id),
            )
            .label("preview_order"),
        )
        .where(
            intent.resume_id.in_(resume_ids),
            intent.is_deleted == 0,
            or_(
                *(
                    func.nullif(func.trim(field), "").is_not(None)
                    for field in (
                        intent.expected_title,
                        intent.expected_city,
                        intent.expected_city_raw,
                        intent.salary_text,
                    )
                ),
                intent.expected_city_code.is_not(None),
                intent.salary_min.is_not(None),
                intent.salary_max.is_not(None),
                intent.notice_period_days.is_not(None),
            ),
        )
        .subquery()
    )
    return {
        row["resume_id"]: row
        for row in connection.execute(
            select(preferred).where(preferred.c.preview_order == 1)
        ).mappings()
    }


def _resume_directory_fields(connection, rows):
    resume_ids = {row["primary_resume_id"] for row in rows} - {None}
    if not resume_ids:
        return {}

    basic = resume_basic.c
    locations = dict(
        connection.execute(
            select(basic.resume_id, basic.current_city_code).where(
                basic.resume_id.in_(resume_ids), basic.is_deleted == 0
            )
        ).all()
    )
    intents = _meaningful_intents(connection, resume_ids)
    region_codes = {code for code in locations.values() if code}
    region_codes.update(
        row["expected_city_code"]
        for row in intents.values()
        if row["expected_city_code"]
    )
    paths = region_dictionary_labels(connection, region_codes).get("regionPath", {})

    fields = {}
    for resume_id in resume_ids:
        enriched = {}
        if location := paths.get(locations.get(resume_id)):
            enriched["current_location"] = location
        if intent := intents.get(resume_id):
            enriched.update({key: intent[key] for key in _INTENT_PREVIEW_FIELDS})
            enriched["expected_city"] = (
                paths.get(intent["expected_city_code"])
                or intent["expected_city"]
                or intent["expected_city_raw"]
            )
        fields[resume_id] = enriched
    return fields


def _summary(row, preview=None, resume_fields=None):
    published = preview or {}
    primary = row["primary_resume_id"]
    return TalentSummary.model_validate(
        {key: row[key] for key in TalentSummary.model_fields if key in row}
        | (resume_fields or {})
        | {
            "id": str(row["id"]),
            "profile_state": (
                ProfileState.UPDATE_PENDING
                if row["state"] == TalentState.ACTIVE and primary
                else ProfileState.WITHDRAWN
            )
            if row["profile_state"] == ProfileState.AVAILABLE and not preview
            else row["profile_state"],
            "profile_highlights": published.get("highlights", []),
            "profile_skills": published.get("skills", []),
            "profile_facets": published.get("facets", []),
            "profile_risk_summary": published.get("risk"),
            "total_work_years": row.get("total_work_years") if preview else None,
            "primary_resume_id": str(primary) if primary is not None else None,
            "updated_at": api_time(row["updated_at"]),
            "created_at": api_time(row["created_at"]),
            "last_active_at": api_time(row["last_active_at"]),
        }
    )


def _directory_filters(params: TalentDirectorySearch):
    t = talent.c
    filters = list(_visible_talents())
    if term := params.q:
        fields = (
            t.name,
            t.current_location,
            t.latest_company_name,
            t.latest_position_title,
        )
        matches = [field.contains(term, autoescape=True) for field in fields]
        if (
            term.isascii()
            and term.isdecimal()
            and len(term) <= 19
            and int(term) < 2**63
        ):
            matches.append(t.id == int(term))
        filters.append(or_(*matches))
    for value, field in (
        (params.city, t.current_location),
        (params.school, t.graduated_school_name),
        (params.company, t.latest_company_name),
        (params.position, t.latest_position_title),
        (params.expected_city, t.expected_city),
    ):
        if value is not None:
            filters.append(field.contains(value, autoescape=True))
    if params.education_level is not None:
        filters.append(t.highest_education_level == params.education_level)
    if params.job_search_status is not None:
        filters.append(t.job_search_status == params.job_search_status)
    if params.updated_from is not None:
        filters.append(t.updated_at >= database_time(params.updated_from))
    if params.updated_to is not None:
        filters.append(t.updated_at < database_time(params.updated_to))
    return filters


def list_talents(engine: Engine, params: TalentDirectorySearch) -> TalentList:
    t = talent.c
    filters = _directory_filters(params)
    visible = _select_summary().where(*filters)
    if params.state is not None:
        visible = visible.where(t.state == params.state)
    with engine.connect() as connection:
        counts = dict(
            connection.execute(
                select(t.state, func.count()).where(*filters).group_by(t.state)
            ).all()
        )
        state_counts = {
            str(state.value): counts.get(state.value, 0) for state in TalentState
        }
        rows = (
            connection.execute(
                visible.order_by(t.id.desc())
                .offset(params.offset)
                .limit(params.page_size)
            )
            .mappings()
            .all()
        )
        previews = published_previews(connection, rows)
        resume_fields = _resume_directory_fields(connection, rows)
        return TalentList(
            items=[
                _summary(
                    row,
                    previews.get(row["id"]),
                    resume_fields.get(row["primary_resume_id"]),
                )
                for row in rows
            ],
            total=counts.get(params.state, 0)
            if params.state is not None
            else sum(state_counts.values()),
            page_no=params.page_no,
            page_size=params.page_size,
            state_counts=state_counts,
        )


def get_talent(engine: Engine, talent_id: int) -> TalentDetail:
    with engine.connect() as connection:
        row = one(
            connection,
            _select_summary(
                talent.c.gender_code, talent.c.birth_year, talent.c.birth_month
            ).where(*_visible_talents(), talent.c.id == talent_id),
        )
        if row is None:
            raise BusinessError(ErrorCode.NOT_FOUND, "人才档案不存在")
        r, b = resume.c, talent_resume.c
        primary = row["primary_resume_id"]
        sources = connection.execute(
            _select_sources(
                r.id,
                r.file_name,
                r.status,
                r.revision,
                r.channel_code,
                r.ingest_method,
                r.updated_by,
                r.updated_at,
                r.file_id,
            )
            .where(b.talent_id == talent_id)
            .order_by((r.id == primary).desc(), r.id.desc())
        )
        return TalentDetail(
            **_summary(
                row,
                published_previews(connection, [row]).get(talent_id),
                _resume_directory_fields(connection, [row]).get(primary),
            ).model_dump(),
            birth_year=row["birth_year"],
            birth_month=row["birth_month"],
            sources=[
                TalentSource(
                    resume_id=str(source.id),
                    file_name=_SOURCE_FILENAME_MASK.text(source.file_name),
                    status=source.status,
                    revision=source.revision,
                    is_primary=source.id == primary,
                    channel_code=source.channel_code,
                    ingest_method=source.ingest_method,
                    updated_by=source.updated_by,
                    updated_at=api_time(source.updated_at),
                    file_available=bool(source.file_id),
                )
                for source in sources
            ],
        )
