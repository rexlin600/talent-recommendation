"""Read the current published job portrait for talent recall."""

from sqlalchemy import and_, case, func, or_, select
from sqlalchemy.engine import Connection

from app.common.enums.job_enums import JobStatus
from app.common.util.datetime_util import api_time
from app.dao.job.occupational_target import read_occupational_target
from app.dao.job.requirements import read_job_requirements_version
from app.dao.knowledge.catalog import current_lexicon_version
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job import (
    JOB_ARCHIVE_FIELD_TABLES,
    job,
    job_basic,
    job_compensation,
    job_portrait,
    job_primary_address,
    primary_job_address_id,
)
from app.models.recommendation import recommend_window
from app.services.job.portrait.rules import condition_metadata
from app.services.knowledge.concepts import (
    concept_expansions,
    position_equivalent_codes,
    position_family_codes,
)
from app.services.knowledge.role_specializations import attach_specializations

_FACT_FIELDS = (
    "title",
    "title_concept_code",
    "company_name",
    "work_mode",
    "employment_type",
    "expected_start_date",
    "salary_min",
    "salary_max",
    "salary_currency",
    "salary_period",
    "industry_name",
    "industry_concept_code",
    "confirmed_at",
    "valid_until",
)


def _active_job_filters():
    j = job.c
    return (
        j.is_deleted == 0,
        j.status == JobStatus.RECRUITING,
        or_(j.valid_until.is_(None), j.valid_until > func.now(3)),
    )


def visible_window_owner(job_id):
    """History may outlive recruiting status, but deleted jobs remain hidden."""
    j = job.c
    return select(j.id).where(j.id == job_id, j.is_deleted == 0).exists()


def _current_facts(expected_token=None):
    j = job.c
    filters = (
        *_active_job_filters(),
        j.parse_snapshot_id.is_not(None),
        j.confirmed_at.is_not(None),
    )
    if expected_token is not None:
        filters += (j.facts_token == expected_token,)
    return filters


def _fact_fields():
    j = job.c
    return (
        j.id,
        j.id.label("job_id"),
        j.facts_token,
        *(JOB_ARCHIVE_FIELD_TABLES.get(name, job).c[name] for name in _FACT_FIELDS),
        job_primary_address.c.work_city,
        func.coalesce(
            job_primary_address.c.city_code, job_primary_address.c.province_code
        ).label("work_city_code"),
    )


def _current_archive(*, include_compensation=True):
    basic = job_basic.c
    archived = job.join(
        job_basic,
        and_(
            basic.job_id == job.c.id,
            basic.is_deleted == 0,
        ),
    )
    if not include_compensation:
        return archived
    compensation = job_compensation.c
    return archived.outerjoin(
        job_compensation,
        and_(compensation.job_id == job.c.id, compensation.is_deleted == 0),
    ).outerjoin(
        job_primary_address,
        and_(
            job_primary_address.c.job_id == job.c.id,
            job_primary_address.c.id == primary_job_address_id(),
        ),
    )


def _published_portrait_join():
    j, p = job.c, job_portrait.c
    return and_(
        p.job_id == j.id,
        p.facts_token == j.facts_token,
        p.change_token.is_not(None),
        p.facet_version.is_not(None),
        p.lexicon_version.is_not(None),
        p.is_deleted == 0,
    )


def _current_portraits(*, include_compensation=True):
    return _current_archive(include_compensation=include_compensation).join(
        job_portrait, _published_portrait_join()
    )


def _changed():
    return BusinessError(
        ErrorCode.VERSION_CONFLICT,
        "所选岗位的信息已更新或已停止招聘，请刷新后重新选择。",
    )


def lock_window_job(connection, window_id):
    """Take the parent lock before locking a window, match or feedback receipt."""
    owner = (
        select(recommend_window.c.job_id)
        .where(recommend_window.c.id == window_id, recommend_window.c.is_deleted == 0)
        .scalar_subquery()
    )
    if (
        connection.scalar(
            select(job.c.id)
            .where(job.c.id == owner, job.c.is_deleted == 0)
            .with_for_update()
        )
        is None
    ):
        raise BusinessError(ErrorCode.NOT_FOUND, "推荐窗口不存在")


def lock_current_job(connection, job_id, expected_token):
    j = job.c
    identity = connection.scalar(
        select(j.id)
        .where(*_current_facts(expected_token), j.id == job_id)
        .with_for_update()
    )
    if identity is None:
        raise _changed()
    # Writers lock the parent before updating recruitment. Use the same lock order
    # and verify the recruitment row with a current read inside the transaction.
    recruiting = job_basic.c
    active = connection.scalar(
        select(recruiting.id)
        .where(
            recruiting.job_id == identity,
            recruiting.is_deleted == 0,
        )
        .with_for_update()
    )
    if active is None:
        raise _changed()


def list_job_options(connection: Connection, search: str = "") -> list[dict]:
    j, b = job.c, job_basic.c
    query = (
        select(j.id, b.title, b.company_name, job_portrait.c.change_token)
        .select_from(_current_portraits(include_compensation=False))
        .where(*_current_facts())
    )
    if term := search.strip():
        query = query.where(
            or_(
                b.title.contains(term, autoescape=True),
                b.company_name.contains(term, autoescape=True),
            )
        )
    rows = connection.execute(
        query.order_by(j.confirmed_at.desc(), j.id.desc()).limit(50)
    )
    return [
        {
            "id": str(row.id),
            "title": row.title or f"岗位 #{row.id}",
            "company": row.company_name,
            "change_token": row.change_token,
        }
        for row in rows
    ]


def _project_query():
    """One active job is one recruiting project; no portrait is needed to list it."""
    j, b, p, w = job.c, job_basic.c, job_portrait.c, recommend_window.c
    ready = and_(
        j.parse_snapshot_id.is_not(None), j.confirmed_at.is_not(None), p.id.is_not(None)
    )
    # Reuse an unsuperseded window from this job *and* facts revision only.
    # Its normal read path handles current portrait/lexicon refresh, not this list.
    latest_window = (
        select(w.id)
        .where(
            w.job_id == j.id,
            w.job_facts_token == j.facts_token,
            w.is_deleted == 0,
            w.replacement_window_id.is_(None),
        )
        .order_by(w.id.desc())
        .limit(1)
        .correlate(job)
        .scalar_subquery()
    )
    return (
        select(
            j.id,
            b.title,
            b.company_name,
            b.planned_headcount,
            b.open_headcount,
            j.status,
            ready.label("ready"),
            case((ready, latest_window)).label("latest_window_id"),
        )
        .select_from(
            _current_archive(include_compensation=False).outerjoin(
                job_portrait, _published_portrait_join()
            )
        )
        .where(*_active_job_filters())
    )


def _project_row(row):
    return {
        "id": str(row.id),
        "title": row.title or f"岗位 #{row.id}",
        "company": row.company_name,
        "planned_headcount": row.planned_headcount,
        "open_headcount": row.open_headcount,
        "status": row.status,
        "ready": bool(row.ready),
        "latest_window_id": str(row.latest_window_id)
        if row.latest_window_id is not None
        else None,
    }


def list_recommendation_projects(
    connection: Connection, search: str, offset: int, limit: int
):
    j, b = job.c, job_basic.c
    query = _project_query()
    count = (
        select(func.count())
        .select_from(_current_archive(include_compensation=False))
        .where(*_active_job_filters())
    )
    if term := search.strip():
        matches = or_(
            b.title.contains(term, autoescape=True),
            b.company_name.contains(term, autoescape=True),
        )
        query, count = query.where(matches), count.where(matches)
    total = connection.scalar(count)
    rows = connection.execute(query.order_by(j.id.desc()).offset(offset).limit(limit))
    return [_project_row(row) for row in rows], total


def get_recommendation_project(
    connection: Connection, job_id: int
) -> tuple[dict, list[dict] | None]:
    portrait = job_portrait.c
    detail = _project_query().add_columns(
        portrait.id.label("portrait_id"), portrait.change_token, job.c.facts_token
    )
    row = connection.execute(detail.where(job.c.id == job_id)).one_or_none()
    if row is None:
        raise BusinessError(ErrorCode.NOT_FOUND, "招聘项目不存在或已不在招聘中。")
    requirements = (
        _published_requirements(connection, row.portrait_id, row.change_token)
        if row.ready
        else None
    )
    project = _project_row(row)
    if requirements is not None:
        project["occupational_target"] = read_occupational_target(
            connection, job_id, row.facts_token, requirements
        )
    return project, requirements


def list_recommendation_history(connection, search, job_id, offset, limit):
    w, j, b = recommend_window.c, job.c, job_basic.c
    source = recommend_window.join(job, j.id == w.job_id).outerjoin(
        job_basic, and_(b.job_id == j.id, b.is_deleted == 0)
    )
    filters = [j.is_deleted == 0, w.is_deleted == 0]
    if job_id is not None:
        filters.append(j.id == job_id)
    if term := search.strip():
        filters.append(
            or_(
                w.job_title.contains(term, autoescape=True),
                b.title.contains(term, autoescape=True),
                b.company_name.contains(term, autoescape=True),
            )
        )
    active = and_(
        b.job_id.is_not(None),
        j.status == JobStatus.RECRUITING,
        or_(j.valid_until.is_(None), j.valid_until > func.now(3)),
    )
    total = connection.scalar(select(func.count()).select_from(source).where(*filters))
    rows = connection.execute(
        select(
            w.id,
            w.job_id,
            w.job_title,
            w.created_at,
            w.replacement_window_id,
            active.label("recruiting"),
            b.title.label("current_title"),
        )
        .select_from(source)
        .where(*filters)
        .order_by(w.id.desc())
        .offset(offset)
        .limit(limit)
    )
    return [
        {
            "id": str(row.id),
            "job_id": str(row.job_id),
            "title": row.job_title or row.current_title or f"岗位 #{row.job_id}",
            "created_at": api_time(row.created_at),
            "recruiting": bool(row.recruiting),
            "replacement_window_id": str(row.replacement_window_id)
            if row.replacement_window_id
            else None,
        }
        for row in rows
    ], total


def read_current_fact(connection: Connection, job_id: int, expected_token=None) -> dict:
    j = job.c
    row = (
        connection.execute(
            select(*_fact_fields())
            .select_from(_current_archive())
            .where(*_current_facts(expected_token), j.id == job_id)
        )
        .mappings()
        .first()
    )
    if row is None:
        raise _changed()
    return dict(row)


def current_portrait_token(connection, job_id, expected_token):
    return connection.scalar(
        select(job_portrait.c.change_token)
        .select_from(_current_portraits(include_compensation=False))
        .where(*_current_facts(expected_token), job.c.id == job_id)
    )


def read_job_requirements(
    connection: Connection,
    job_id: int,
    *,
    expected_token: int | None = None,
    expected_portrait_token: str | None = None,
) -> tuple[dict, list[dict]]:
    j, p = job.c, job_portrait.c
    fields = (
        *_fact_fields(),
        p.id.label("job_profile_id"),
        p.change_token.label("portrait_token"),
        p.facet_version,
        p.lexicon_version,
    )
    row = (
        connection.execute(
            select(*fields)
            .select_from(_current_portraits())
            .where(*_current_facts(expected_token), j.id == job_id)
        )
        .mappings()
        .one_or_none()
    )
    if row is None:
        read_current_fact(connection, job_id, expected_token)
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT,
            "岗位画像尚未就绪，请生成画像后再匹配。",
        )
    header = dict(row)
    if (
        expected_portrait_token is not None
        and header["portrait_token"] != expected_portrait_token
    ):
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "岗位画像已更新，请重新生成推荐。"
        )
    requirements = _published_requirements(
        connection, header["job_profile_id"], header["portrait_token"]
    )
    target = read_occupational_target(
        connection, job_id, header["facts_token"], requirements
    )
    header["occupational_target"] = target
    industry_refs = {
        ("industry", item["concept_code"])
        for item in target["industries"]
        if item["concept_code"]
    }
    version = current_lexicon_version(connection)
    attach_specializations(connection, version, requirements)
    if not industry_refs and not header.get("title_concept_code"):
        return header, requirements
    if code := header.get("title_concept_code"):
        header["position_family_codes"] = position_family_codes(
            connection, version, code
        )
        header["position_equivalent_codes"] = position_equivalent_codes(
            connection, version, code
        )
    header["industry_neighbors"] = {
        code: frozenset(
            c
            for catalog, c, grade, _ in relatives
            if catalog == "industry" and grade in {"BROADER", "NARROWER"}
        )
        for (_, code), relatives in concept_expansions(
            connection, version, industry_refs
        ).items()
    }
    return header, requirements


def _published_requirements(connection, profile_id, portrait_token):
    # An immutable version remains readable even if a new portrait activates next.
    conditions = read_job_requirements_version(connection, profile_id, portrait_token)
    from app.services.job.portrait.rules import selection_row
    from app.services.job.portrait.scoring import migration_review

    pending = migration_review(conditions, portrait_token)
    return [
        row | condition_metadata(row) | ({"migration_pending": True} if pending else {})
        for row in map(selection_row, conditions)
    ]
