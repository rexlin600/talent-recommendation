from decimal import ROUND_HALF_UP, Decimal

from sqlalchemy import (
    Engine,
    String,
    and_,
    case,
    cast,
    func,
    literal,
    or_,
    select,
    update,
)

from app.common.enums.talent_enums import ProfileState, TalentState
from app.common.facets import FACET_VERSION
from app.common.util.database_util import database_now, one
from app.common.util.datetime_util import api_time, database_time
from app.common.util.experience_catalog import canonical_catalog_entry
from app.common.util.project_industry_context import employer_nature_label
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_education_order import education_recency_order
from app.common.util.resume_profile_util import redact_resume_text
from app.core.search.events import changed, search_transaction
from app.dao.system.operations import write_operation_log
from app.dao.talent import construction
from app.dao.talent.contact_preferences import consent_at, consent_status
from app.dao.talent.sources import (
    confirmed_resume,
    primary_resume_city,
    primary_resume_source,
)
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.resume import (
    resume,
    resume_archive_source,
    resume_archive_state,
    resume_basic,
    resume_education,
    resume_intent,
    resume_work_experience,
)
from app.models.talent import (
    talent,
    talent_portrait,
    talent_portrait_signal,
    talent_resume,
)
from app.schemas.common.response import Page
from app.schemas.resume.response import TalentOption
from app.schemas.talent.directory import (
    TalentDetail,
    TalentDirectorySearch,
    TalentList,
    TalentPageRequest,
    TalentSource,
    TalentSummary,
    UpdateTalentDirectory,
)
from app.services.talent.profile.facet_projection import FACET_FACT
from app.services.talent.profile.visibility import (
    current_publications,
    published_previews,
)

_MASK = ResumeContactMask([])
_INTENT_PREVIEW_FIELDS = (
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
        .select_from(talent_resume.join(resume_archive_source, r.id == b.resume_id))
        .where(b.is_deleted == 0, confirmed_resume())
    )


def _selected_row(model, order, *, where=None):
    candidates = model.alias()
    c = candidates.c
    selection = select(c.id).where(c.resume_id == resume.c.id, c.is_deleted == 0)
    if where is not None:
        selection = selection.where(where(c))
    return (
        selection.order_by(*order(c), c.sort_no, c.id)
        .limit(1)
        .correlate(resume)
        .scalar_subquery()
    )


def _meaningful_intent(intent, extra_fields=()):
    return or_(
        *(
            func.nullif(func.trim(intent[key]), "").is_not(None)
            for key in (
                "expected_title",
                "expected_city",
                "expected_city_raw",
                "salary_text",
                *extra_fields,
            )
        ),
        intent.expected_city_code.is_not(None),
        intent.salary_min.is_not(None),
        intent.salary_max.is_not(None),
        intent.notice_period_days.is_not(None),
    )


def directory_resume_source(*, with_intent=True, intent_extra_fields=()):
    # Match the résumé ordering used to choose the education and work summaries.
    education = resume_education
    work = resume_work_experience
    intent = resume_intent
    source = (
        primary_resume_source()
        .outerjoin(
            education,
            and_(
                education.c.resume_id == resume.c.id,
                education.c.id == _selected_row(education, education_recency_order),
            ),
        )
        .outerjoin(
            work,
            and_(
                work.c.resume_id == resume.c.id,
                work.c.id
                == _selected_row(
                    work,
                    lambda c: (
                        case((c.is_ongoing == 1, 1), else_=0).desc(),
                        c.start_date.desc(),
                    ),
                ),
            ),
        )
    )
    if not with_intent:
        return source
    return source.outerjoin(
        intent,
        and_(
            intent.c.resume_id == resume.c.id,
            intent.c.id
            == _selected_row(
                intent,
                lambda c: (c.is_primary.desc(),),
                where=lambda c: _meaningful_intent(c, intent_extra_fields),
            ),
        ),
    )


def _directory_cities():
    basic, intent = resume_basic.c, resume_intent.c
    return (
        primary_resume_city(
            basic.current_city_code, basic.current_location_raw, basic.current_location
        ),
        primary_resume_city(
            intent.expected_city_code, intent.expected_city_raw, intent.expected_city
        ),
    )


def _select_summary(source=None, cities=None, *, include_demographics=False):
    source = directory_resume_source() if source is None else source
    location, expected_city = _directory_cities() if cities is None else cities
    t, p, r = talent.c, talent_portrait.c, resume.c
    basic, education, work, intent = (
        resume_basic.c,
        resume_education.c,
        resume_work_experience.c,
        resume_intent.c,
    )
    return select(
        t.id,
        basic.name,
        *(
            (
                basic.gender_code,
                basic.birth_year,
                basic.birth_month,
                t.job_search_status_source,
                t.job_search_status_at,
                consent_status().label("contact_consent_status"),
                consent_at().label("contact_consent_at"),
                t.do_not_contact,
                t.retention_until,
            )
            if include_demographics
            else ()
        ),
        location.label("current_location"),
        r.id.label("primary_resume_id"),
        work.company_name.label("company"),
        work.position_title.label("position"),
        work.industry_name.label("resume_industry"),
        education.school_name.label("school"),
        education.degree_name.label("degree"),
        education.education_level,
        basic.work_start_year,
        work.start_date.label("latest_job_start_date"),
        work.start_precision.label("latest_job_start_precision"),
        work.end_date.label("latest_job_end_date"),
        work.end_precision.label("latest_job_end_precision"),
        work.is_ongoing.label("latest_job_is_ongoing"),
        intent.expected_title,
        expected_city.label("expected_city"),
        intent.expected_position_concept_code,
        resume_archive_state.c.portrait_knowledge_snapshot["knowledge"][
            "position"
        ].label("frozen_positions"),
        t.job_search_status,
        *(intent[key] for key in _INTENT_PREVIEW_FIELDS),
        t.updated_at,
        t.created_at,
        t.last_active_at,
        t.version,
        t.state,
        p.state.label("profile_state"),
        p.profile_version,
        p.total_work_months,
    ).select_from(
        source.outerjoin(talent_portrait, and_(p.talent_id == t.id, p.is_deleted == 0))
    )


def _visible_talents():
    t = talent.c
    return (
        t.tenant_id == 0,
        t.is_deleted == 0,
        or_(t.retention_until.is_(None), t.retention_until >= func.current_date()),
    )


def _summary(row, preview=None, *, current=None):
    published = preview or {}
    is_current = bool(preview) if current is None else current
    primary = row["primary_resume_id"]
    term = canonical_catalog_entry(
        row["expected_position_concept_code"], row["frozen_positions"] or {}
    )
    months = row["total_work_months"]
    industry = row["resume_industry"]
    visible_industries = [
        name
        for name in published.get("industries") or []
        if not employer_nature_label(name)
    ]
    return TalentSummary.model_validate(
        {key: row[key] for key in TalentSummary.model_fields if key in row}
        | {
            "id": str(row["id"]),
            "profile_state": (
                ProfileState.UPDATE_PENDING
                if row["state"] == TalentState.ACTIVE and primary
                else ProfileState.WITHDRAWN
            )
            if row["profile_state"] == ProfileState.AVAILABLE and not is_current
            else row["profile_state"],
            "profile_highlights": published.get("highlights", []),
            "industries": visible_industries
            or (
                [_MASK.text(industry)]
                if industry and not employer_nature_label(industry)
                else []
            ),
            "positions": published.get("positions")
            or ([row["position"]] if row["position"] else []),
            "profile_role_tags": published.get("profile_role_tags", []),
            "profile_skills": published.get("skills", []),
            "profile_facets": published.get("facets", []),
            "profile_risk_summary": published.get("risk"),
            "expected_title": (term or {}).get("label") or row["expected_title"],
            "total_work_years": float(
                (Decimal(months) / 12).quantize(Decimal("0.1"), rounding=ROUND_HALF_UP)
            )
            if is_current and months is not None
            else None,
            "primary_resume_id": str(primary) if primary is not None else None,
            "updated_at": api_time(row["updated_at"]),
            "created_at": api_time(row["created_at"]),
            "last_active_at": api_time(row["last_active_at"]),
        }
    )


def _directory_filters(params: TalentDirectorySearch, location, expected_city):
    t = talent.c
    work, basic, education = (
        resume_work_experience.c,
        resume_basic.c,
        resume_education.c,
    )
    filters = list(_visible_talents())
    location = _published_filter("BASIC.LOCATION", resume_basic, location)
    expected_city = _published_filter(
        "INTENT.CITY",
        resume_intent,
        expected_city,
        paths=("displayName", ("value", "raw"), ("value", "name"), ("value", "code")),
    )
    company = _published_filter(
        "COMPANY.EMPLOYER", resume_work_experience, work.company_name
    )
    position = _published_filter(
        "ROLE.POSITION", resume_work_experience, work.position_title
    )
    if term := params.q:
        fields = (
            basic.name,
            location,
            company,
            position,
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
        (params.city, location),
        (
            params.school,
            _published_filter("BASIC.SCHOOL", resume_education, education.school_name),
        ),
        (params.company, company),
        (params.position, position),
        (params.expected_city, expected_city),
    ):
        if value is not None:
            filters.append(field.contains(value, autoescape=True))
    if params.education_level is not None:
        filters.append(
            _published_filter(
                "BASIC.EDU_LEVEL",
                resume_education,
                education.education_level,
                numeric=True,
            )
            == params.education_level
        )
    if params.job_search_status is not None:
        filters.append(t.job_search_status == params.job_search_status)
    if params.updated_from is not None:
        filters.append(t.updated_at >= database_time(params.updated_from))
    if params.updated_to is not None:
        filters.append(t.updated_at < database_time(params.updated_to))
    return filters


def _published_filter(
    facet, source_model, legacy_value, *, paths=("value",), numeric=False
):
    """Use the published version of the same directory-selected source record."""
    p, r, s = talent_portrait.c, resume.c, talent_portrait_signal.c
    current = and_(
        p.state == ProfileState.AVAILABLE,
        p.facet_version == FACET_VERSION,
        p.published_resume_id == r.id,
        p.published_resume_revision == resume_archive_state.c.revision,
    )
    value = (
        s.value_num
        if numeric
        else func.coalesce(
            *(s.details_json[path].as_string() for path in paths), s.value_code
        )
    )
    scope = (
        s.scope_type == "talent"
        if source_model is resume_basic
        else s.scope_key
        == cast(r.id, String)
        + literal(f"/{source_model.name}/")
        + cast(source_model.c.id, String)
    )
    if source_model is resume_intent:
        scope = and_(
            scope,
            func.coalesce(s.details_json["preference"].as_string(), "") != "excluded",
        )
    published = (
        select(value)
        .where(
            s.profile_id == p.id,
            s.profile_version == p.profile_version,
            s.facet_version == p.facet_version,
            scope,
            s.facet_code == facet,
            s.signal_type == FACET_FACT,
            s.publish_status == "published",
            s.is_deleted == 0,
        )
        .order_by(s.id)
        .limit(1)
        .correlate(resume, talent_portrait, source_model)
        .scalar_subquery()
    )
    return case((current, published), else_=legacy_value)


def list_simple_talents(
    engine: Engine, params: TalentPageRequest
) -> Page[TalentOption]:
    """分页读取可以关联的人才，保留租户、状态和搜索范围。"""
    t, basic = talent.c, resume_basic.c
    source = primary_resume_source()
    location = primary_resume_city(
        basic.current_city_code, basic.current_location_raw, basic.current_location
    )
    filters = list(_visible_talents())
    if params.linkable_only:
        filters.append(construction.available_talent())
    if params.state is not None:
        filters.append(t.state == params.state)
    if params.q:
        lookup = [
            basic.name.contains(params.q, autoescape=True),
            location.contains(params.q, autoescape=True),
        ]
        if (
            params.q.isascii()
            and params.q.isdecimal()
            and len(params.q) <= 19
            and int(params.q) < 2**63
        ):
            lookup.append(t.id == int(params.q))
        filters.append(or_(*lookup))
    with engine.connect() as connection:
        total = connection.scalar(
            select(func.count()).select_from(source).where(*filters)
        )
        rows = connection.execute(
            select(t.id, basic.name, location.label("current_location"))
            .select_from(source)
            .where(*filters)
            .order_by(basic.name, t.id)
            .offset(params.offset)
            .limit(params.page_size)
        ).mappings()
        return Page[TalentOption].from_request(
            params,
            [
                TalentOption(
                    id=str(row["id"]),
                    name=row["name"],
                    current_location=row["current_location"],
                )
                for row in rows
            ],
            total,
        )


def list_talents(
    engine: Engine, params: TalentDirectorySearch, *, linkable_only: bool = False
) -> TalentList:
    t = talent.c
    source = directory_resume_source()
    location, expected_city = _directory_cities()
    filters = _directory_filters(params, location, expected_city)
    if linkable_only:
        filters.append(construction.available_talent())
    visible = _select_summary(source, (location, expected_city)).where(*filters)
    if params.state is not None:
        visible = visible.where(t.state == params.state)
    with engine.connect() as connection:
        counts = dict(
            connection.execute(
                select(t.state, func.count())
                .select_from(*visible.get_final_froms())
                .where(*filters)
                .group_by(t.state)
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
        return TalentList(
            items=[_summary(row, previews.get(row["id"])) for row in rows],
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
            _select_summary(include_demographics=True).where(
                *_visible_talents(), talent.c.id == talent_id
            ),
        )
        if row is None:
            raise BusinessError(ErrorCode.NOT_FOUND, "人才档案不存在")
        current = talent_id in current_publications(
            connection, [row], for_directory=True, sources_only=True
        )
        return TalentDetail(
            **_summary(row, current=current).model_dump(),
            birth_year=row["birth_year"],
            birth_month=row["birth_month"],
            job_search_status_source=row["job_search_status_source"],
            job_search_status_at=api_time(row["job_search_status_at"]),
            contact_consent_status=row["contact_consent_status"],
            contact_consent_at=api_time(row["contact_consent_at"]),
            do_not_contact=bool(row["do_not_contact"]),
            retention_until=row["retention_until"],
        )


def get_talent_resumes(engine: Engine, talent_id: int) -> list[TalentSource]:
    with engine.connect() as connection:
        primary = _visible_primary(connection, talent_id)
        r, b = resume.c, talent_resume.c
        sources = connection.execute(
            _select_sources(
                r.id,
                r.file_name,
                r.file_extension,
                r.size_bytes,
                r.sha256,
                r.status,
                resume_archive_state.c.revision,
                r.channel_code,
                r.ingest_method,
                r.updated_by,
                r.updated_at,
                r.file_id,
            )
            .where(b.talent_id == talent_id)
            .order_by((r.id == primary).desc(), r.id.desc())
        )
        return [
            TalentSource(
                resume_id=str(source.id),
                file_name=_MASK.text(source.file_name),
                file_extension=source.file_extension,
                size_bytes=source.size_bytes,
                sha256=source.sha256,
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
        ]


def _visible_primary(connection, talent_id):
    row = one(
        connection,
        select(talent.c.id, resume.c.id.label("primary_resume_id"))
        .select_from(primary_resume_source())
        .where(*_visible_talents(), talent.c.id == talent_id),
    )
    if row is None:
        raise BusinessError(ErrorCode.NOT_FOUND, "人才档案不存在")
    return row["primary_resume_id"]


def evidence_sources(connection, talent_id):
    """Read filenames for current evidence links, not resume metadata or content."""
    _visible_primary(connection, talent_id)
    rows = connection.execute(
        _select_sources(resume.c.id, resume.c.file_name).where(
            talent_resume.c.talent_id == talent_id
        )
    ).all()
    return {str(row.id): _MASK.text(row.file_name) for row in rows}


def update_talent_directory(
    engine: Engine, talent_id: int, body: UpdateTalentDirectory, actor: str
) -> TalentDetail:
    t = talent.c
    with search_transaction(engine) as connection:
        current = one(
            connection,
            select(talent)
            .where(*_visible_talents(), t.id == talent_id)
            .with_for_update(),
        )
        if current is None:
            raise BusinessError(ErrorCode.NOT_FOUND, "人才档案不存在")
        if current["version"] != body.expected_version or current["state"] not in (
            TalentState.ACTIVE,
            TalentState.DISABLED,
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "档案已变更或已归档，请刷新后再编辑。"
            )
        fields = {
            key: value
            for key, value in body.model_dump(exclude_unset=True).items()
            if key not in {"expected_version", "reason"} and value != current[key]
        }
        if fields:
            touched_labels = {
                "state": "档案状态",
                "job_search_status": "求职状态",
                "do_not_contact": "禁止联系",
            }
            action = "更新" + "、".join(touched_labels[key] for key in fields)
            if "job_search_status" in fields:
                fields.update(
                    job_search_status_source=2,
                    job_search_status_at=database_now(connection),
                )
            connection.execute(
                update(talent)
                .where(t.id == talent_id)
                .values(
                    **fields,
                    updated_by=actor,
                    version=t.version + 1,
                )
            )
            changed(connection, "talent", talent_id)
            write_operation_log(
                connection,
                "talent",
                talent_id,
                action=action,
                reason=redact_resume_text(body.reason),
                actor=actor,
            )
    return get_talent(engine, talent_id)
