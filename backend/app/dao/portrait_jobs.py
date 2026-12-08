"""Read the current published job portrait for talent recall."""

from sqlalchemy import and_, func, or_, select
from sqlalchemy.engine import Connection

from app.common.enums.job_enums import JobStatus
from app.dao.job_requirements import read_job_requirements_version
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job import (
    JOB_ARCHIVE_FIELD_TABLES,
    job,
    job_basic,
    job_compensation,
    job_primary_address,
    primary_job_address_id,
)
from app.models.job_portrait import job_portrait
from app.services.job.portrait_rules import condition_metadata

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
            basic.status == JobStatus.RECRUITING,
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


def _current_portraits(*, include_compensation=True):
    j, p = job.c, job_portrait.c
    archived = _current_archive(include_compensation=include_compensation)
    return archived.join(
        job_portrait,
        and_(
            p.job_id == j.id,
            p.facts_token == j.facts_token,
            p.change_token.is_not(None),
            p.facet_version.is_not(None),
            p.lexicon_version.is_not(None),
            p.is_deleted == 0,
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
    recruiting = job_basic.c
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
    # An immutable version remains readable even if a new portrait activates next.
    conditions = read_job_requirements_version(
        connection, header["job_profile_id"], header["portrait_token"]
    )
    return header, [row | condition_metadata(row) for row in conditions]
