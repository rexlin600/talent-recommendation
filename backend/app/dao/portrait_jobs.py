"""Read the current published job portrait for talent recall."""

from sqlalchemy import and_, func, or_, select
from sqlalchemy.engine import Connection

from app.common.enums.job_enums import JobStatus
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job import (
    JOB_ARCHIVE_FIELD_TABLES,
    job,
    job_basic,
    job_compensation,
    job_recruiting,
    job_work_address,
)
from app.models.job_portrait import (
    job_portrait_build,
    job_portrait_condition,
    job_profile,
)
from app.schemas.job_portrait import JobPortraitState
from app.services.job.portrait_rules import project_conditions

_READY = JobPortraitState.READY
_FACT_FIELDS = (
    "title",
    "title_concept_code",
    "company_id",
    "company_name",
    "work_city",
    "work_city_code",
    "work_mode",
    "employment_type",
    "expected_start_date",
    "salary_min",
    "salary_max",
    "salary_currency",
    "salary_period",
    "industry_concept_code",
    "confirmed_at",
    "valid_until",
)


def _current_facts(expected_token=None):
    j = job.c
    filters = (
        j.tenant_id == 0,
        j.is_deleted == 0,
        j.parse_snapshot_id.is_not(None),
        j.confirmed_at.is_not(None),
        or_(j.valid_until.is_(None), j.valid_until > func.now(3)),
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
    )


def _recruiting():
    r = job_recruiting.c
    return r.job_id == job.c.id, r.is_deleted == 0, r.status == JobStatus.RECRUITING


def _current_archive(*, include_compensation=True):
    basic = job_basic.c
    archived = job.join(job_recruiting, and_(*_recruiting())).join(
        job_basic, and_(basic.job_id == job.c.id, basic.is_deleted == 0)
    )
    if not include_compensation:
        return archived
    for section in (job_compensation, job_work_address):
        c = section.c
        archived = archived.outerjoin(
            section, and_(c.job_id == job.c.id, c.is_deleted == 0)
        )
    return archived


def _current_portraits(portrait_id=None, *, include_compensation=True):
    j, q, p = job.c, job_profile.c, job_portrait_build.c
    archived = _current_archive(include_compensation=include_compensation)
    return archived.join(job_profile, and_(q.job_id == j.id, q.is_deleted == 0)).join(
        job_portrait_build,
        and_(
            p.job_profile_id == q.id,
            p.facts_token == j.facts_token,
            p.state == _READY,
            p.is_deleted == 0,
            p.id == (q.current_build_id if portrait_id is None else portrait_id),
        ),
    )


def _changed():
    return BusinessError(
        ErrorCode.VERSION_CONFLICT,
        "所选岗位的信息已更新或已停止招聘，请刷新后重新选择。",
    )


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
    recruiting = job_recruiting.c
    active = connection.scalar(
        select(recruiting.id)
        .where(
            recruiting.job_id == identity,
            recruiting.is_deleted == 0,
            recruiting.status == JobStatus.RECRUITING,
        )
        .with_for_update()
    )
    if active is None:
        raise _changed()


def list_job_options(connection: Connection, search: str = "") -> list[dict]:
    j, b = job.c, job_basic.c
    query = (
        select(j.id, b.title, b.company_name)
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
        }
        for row in rows
    ]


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


def calibrated_portrait_id(connection, job_id, expected_token):
    j, p = job.c, job_portrait_build.c
    return connection.scalar(
        select(p.id)
        .select_from(_current_portraits(include_compensation=False))
        .where(
            *_current_facts(expected_token),
            j.id == job_id,
            p.base_build_id.is_not(None),
        )
    )


def read_job_requirements(
    connection: Connection,
    job_id: int,
    *,
    expected_token: int | None = None,
    portrait_id: int | None = None,
) -> tuple[dict, list[dict]]:
    j, p, c = job.c, job_portrait_build.c, job_portrait_condition.c
    header = (
        connection.execute(
            select(
                *_fact_fields(),
                p.id.label("portrait_id"),
                p.job_profile_id,
                p.base_build_id,
            )
            .select_from(_current_portraits(portrait_id))
            .where(*_current_facts(expected_token), j.id == job_id)
        )
        .mappings()
        .first()
    )
    if header is None:
        read_current_fact(connection, job_id, expected_token)
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT,
            "岗位画像尚未就绪，请生成画像后再匹配。",
        )
    rows = connection.execute(
        select(job_portrait_condition)
        .where(
            c.job_profile_id == header["job_profile_id"],
            c.job_portrait_build_id == header["portrait_id"],
            c.is_deleted == 0,
        )
        .order_by(c.sort_order)
    ).mappings()
    return dict(header), project_conditions(
        rows, work_city=header["work_city"], work_city_code=header["work_city_code"]
    )
