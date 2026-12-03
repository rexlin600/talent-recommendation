from sqlalchemy import Engine, and_, func, or_, select

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import ProfileState, TalentState
from app.common.util.database_util import one
from app.common.util.datetime_util import api_time, database_time
from app.common.util.resume_contact_mask import ResumeContactMask
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.resume import resume
from app.models.talent import talent, talent_profile, talent_resume
from app.schemas.talent import (
    TalentDetail,
    TalentDirectorySearch,
    TalentList,
    TalentSource,
    TalentSummary,
)
from app.services.talent.profile_visibility import current_editions

_SOURCE_FILENAME_MASK = ResumeContactMask([])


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


def _summary(row, edition=None):
    published = edition["summary"] if edition else {}
    preview = published.get("directory") or {}
    primary = row["primary_resume_id"]
    return TalentSummary.model_validate(
        {key: row[key] for key in TalentSummary.model_fields if key in row}
        | {
            "id": str(row["id"]),
            "profile_state": (
                ProfileState.UPDATE_PENDING
                if row["state"] == TalentState.ACTIVE and primary
                else ProfileState.WITHDRAWN
            )
            if row["profile_state"] == ProfileState.AVAILABLE and not edition
            else row["profile_state"],
            "profile_highlights": [
                item["title"] for item in published.get("strengths", [])[:2]
            ],
            "profile_skills": published.get("skills", [])[:3],
            "profile_facets": preview.get("facets", []),
            "profile_risk_summary": preview.get("risk"),
            "total_work_years": row.get("total_work_years") if edition else None,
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
        editions = current_editions(connection, rows, directory=True)
        return TalentList(
            items=[_summary(row, editions.get(row["id"])) for row in rows],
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
            _select_sources(r.id, r.file_name, r.status, r.revision)
            .where(b.talent_id == talent_id)
            .order_by((r.id == primary).desc(), r.id.desc())
        )
        return TalentDetail(
            **_summary(
                row, current_editions(connection, [row], directory=True).get(talent_id)
            ).model_dump(),
            gender_code=row["gender_code"],
            birth_year=row["birth_year"],
            birth_month=row["birth_month"],
            sources=[
                TalentSource(
                    resume_id=str(source.id),
                    file_name=_SOURCE_FILENAME_MASK.text(source.file_name),
                    status=source.status,
                    revision=source.revision,
                    is_primary=source.id == primary,
                )
                for source in sources
            ],
        )
