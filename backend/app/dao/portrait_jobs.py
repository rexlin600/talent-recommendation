"""Read the confirmed, currently recruiting positions used in a portrait comparison."""

from sqlalchemy import JSON, and_, column, func, or_, select, table
from sqlalchemy.engine import Connection

from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError

_JOB = table(
    "job",
    *(
        column(k)
        for k in ["id", "tenant_id", "current_profile_version", "status", "is_deleted"]
    ),
)
_PROFILE = table(
    "job_profile",
    *(
        column(k)
        for k in [
            "id",
            "job_id",
            "profile_version",
            "state",
            "title",
            "title_concept_code",
            "company_id",
            "company_name",
            "work_city",
            "work_city_code",
            "salary_min",
            "salary_max",
            "salary_currency",
            "salary_period",
            "education_level_min",
            "work_years_min",
            "work_years_max",
            "industry_concept_code",
            "confirmed_at",
            "valid_until",
            "is_deleted",
        ]
    ),
)
_REQUIREMENT = table(
    "job_requirement",
    *(
        column(k)
        for k in [
            "id",
            "job_profile_id",
            "requirement_type",
            "concept_code",
            "certificate_id",
            "requirement_name",
            "evidence_origin",
            "evidence_text",
            "experience_group",
            "is_must_have",
            "min_proficiency_code",
            "min_years",
            "weight",
            "is_deleted",
        ]
    ),
    column("evidence_locator", JSON),
)


def _current_profiles():
    j, p = _JOB.c, _PROFILE.c
    return _JOB.join(
        _PROFILE,
        and_(
            p.job_id == j.id,
            p.profile_version == j.current_profile_version,
            j.tenant_id == 0,
            j.status == 2,
            j.is_deleted == 0,
            p.state == 2,
            p.is_deleted == 0,
            or_(p.valid_until.is_(None), p.valid_until > func.now(3)),
        ),
    )


def lock_current_job(connection, job_id, version):
    j = _JOB.c
    row = connection.scalar(select(j.id).select_from(_current_profiles()).where(
        j.id == job_id, j.current_profile_version == version,
    ).with_for_update())
    if row is None:
        raise BusinessError(ErrorCode.VERSION_CONFLICT, "所选岗位已更新或不再招聘，请刷新后重新选择。")


def list_job_options(connection: Connection, search: str = "") -> list[dict]:
    j, p = _JOB.c, _PROFILE.c
    query = select(j.id, p.profile_version, p.title, p.company_name).select_from(
        _current_profiles()
    )
    if term := search.strip():
        query = query.where(
            or_(
                p.title.contains(term, autoescape=True),
                p.company_name.contains(term, autoescape=True),
            )
        )
    rows = connection.execute(
        query.order_by(p.confirmed_at.desc(), j.id.desc()).limit(50)
    )
    return [
        {
            "id": str(row.id),
            "version": row.profile_version,
            "title": row.title or f"岗位 #{row.id}",
            "company": row.company_name,
        }
        for row in rows
    ]


def read_job_requirements(
    connection: Connection, job_id: int, version: int
) -> tuple[dict, list[dict]]:
    p, r = _PROFILE.c, _REQUIREMENT.c
    # Read the selected revision and all its requirements in a single snapshot.
    statement = (
        select(_PROFILE, _REQUIREMENT)
        .select_from(
            _current_profiles().outerjoin(
                _REQUIREMENT, and_(r.job_profile_id == p.id, r.is_deleted == 0)
            )
        )
        .where(_JOB.c.id == job_id, p.profile_version == version)
        .order_by(r.id)
    )
    rows = connection.execute(statement).mappings().all()
    if not rows:
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "所选岗位已更新或不再招聘，请刷新后重新选择。"
        )
    header = {col.name: rows[0][col] for col in p}
    requirements = []
    for row in rows:
        if row[r.id] is not None:
            item = {col.name: row[col] for col in r}
            # Model suggestions remain identifiable even when imported with a mandatory flag.
            item["effective_must_have"] = (
                item["evidence_origin"] in (1, 2) and item["is_must_have"] == 1
            )
            requirements.append(item)
    return header, requirements
