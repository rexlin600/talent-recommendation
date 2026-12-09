"""MySQL table mappings for job inputs, facts and parse batches."""

from sqlalchemy import Column, Index, MetaData, Table, select, text
from sqlalchemy.dialects import mysql

from app.common.enums.job_enums import (
    EmploymentType,
    JobStatus,
    JobUrgency,
    RecruitmentPurpose,
    WorkMode,
)
from app.models.parsing import domain_snapshot, parse_task
from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

baseline_metadata = MetaData()


def _table(name, *columns):
    return Table(
        name,
        baseline_metadata,
        primary_id(),
        *columns,
        *audit_columns(),
        **MYSQL_TABLE_OPTIONS,
    )


def _ascii(length):
    return mysql.VARCHAR(length, charset="ascii", collation="ascii_bin")


def _job_id():
    return Column("job_id", mysql.BIGINT(), nullable=False)


def _input_columns(text_column, *, required=False):
    received_default = text("CURRENT_TIMESTAMP(3)") if required else None
    return (
        Column(
            "source_version",
            mysql.VARCHAR(128, collation="utf8mb4_bin"),
            nullable=not required,
        ),
        Column("source_sequence", mysql.BIGINT(unsigned=True)),
        Column("ingest_method", mysql.TINYINT(unsigned=True), nullable=not required),
        Column("source_url", mysql.VARCHAR(1024)),
        Column("source_locator", mysql.JSON(none_as_null=True)),
        Column("source_updated_at", mysql.DATETIME(fsp=3)),
        Column(
            "received_at",
            mysql.DATETIME(fsp=3),
            nullable=not required,
            server_default=received_default,
        ),
        Column(text_column, mysql.MEDIUMTEXT()),
        Column("file_id", mysql.VARCHAR(128, collation="utf8mb4_bin")),
        Column("file_name", mysql.VARCHAR(256)),
        Column("mime_type", mysql.VARCHAR(128)),
        Column("file_extension", mysql.VARCHAR(32)),
        Column("size_bytes", mysql.BIGINT(unsigned=True)),
        Column("structured_content", mysql.JSON(none_as_null=True)),
        Column(
            "sha256",
            mysql.CHAR(64, charset="ascii", collation="ascii_bin"),
            nullable=not required,
        ),
    )


job = _table(
    "job",
    Column(
        "tenant_id",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column(
        "source_system", mysql.VARCHAR(128, collation="utf8mb4_bin"), nullable=False
    ),
    Column(
        "source_job_key", mysql.VARCHAR(256, collation="utf8mb4_bin"), nullable=False
    ),
    Column("current_input_id", mysql.BIGINT()),
    *_input_columns("jd_text"),
    Column("parse_snapshot_id", mysql.BIGINT()),
    Column(
        "facts_token",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("confirmed_by", mysql.VARCHAR(64)),
    Column("confirmed_at", mysql.DATETIME(fsp=3)),
    Column("review_note", mysql.VARCHAR(1000)),
    Column("valid_until", mysql.DATETIME(fsp=3)),
    Column(
        "change_token",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
)
Index(
    "uk_job_source_identity",
    job.c.tenant_id,
    job.c.source_system,
    job.c.source_job_key,
    unique=True,
)
Index("idx_job_tenant", job.c.tenant_id, job.c.is_deleted, job.c.id)
Index("idx_job_file", job.c.file_id)

job_parse_task = parse_task
job_parse_snapshot = domain_snapshot("job_id")

job_basic = _table(
    "job_basic",
    _job_id(),
    Column("title", mysql.VARCHAR(192)),
    Column("title_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("source_job_no", mysql.VARCHAR(128, collation="utf8mb4_bin")),
    Column(
        "company_name",
        mysql.VARCHAR(192),
        nullable=False,
        server_default=text("'未提及'"),
    ),
    Column("industry_name", mysql.VARCHAR(192)),
    Column("industry_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column(
        "employment_type",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column(
        "work_mode",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column(
        "position_coefficient",
        mysql.DECIMAL(8, 4),
        nullable=False,
        server_default=text("1.0"),
    ),
    Column(
        "performance_coefficient",
        mysql.DECIMAL(8, 4),
        nullable=False,
        server_default=text("1.0"),
    ),
    Column("planned_headcount", mysql.INTEGER(unsigned=True)),
    Column(
        "urgency",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column(
        "recruitment_purpose",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column("expected_start_date", mysql.DATE()),
    Column(
        "status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=JobStatus.__doc__,
    ),
    Column("open_headcount", mysql.INTEGER(unsigned=True)),
    Column("headcount_change_note", mysql.TEXT()),
    Column("recruiting_started_on", mysql.DATE()),
    Column("recruiting_ends_on", mysql.DATE()),
)
Index("uk_job_basic_job", job_basic.c.job_id, unique=True)
Index("idx_job_basic_title", job_basic.c.title, job_basic.c.is_deleted)
Index(
    "idx_job_basic_status",
    job_basic.c.status,
    job_basic.c.is_deleted,
    job_basic.c.job_id,
)
Index(
    "idx_job_basic_industry",
    job_basic.c.industry_concept_code,
    job_basic.c.is_deleted,
    job_basic.c.job_id,
)

job_duty = _table(
    "job_duty",
    _job_id(),
    Column("summary_text", mysql.VARCHAR(100)),
    Column("responsibilities", mysql.JSON(none_as_null=True)),
    Column("work_context", mysql.JSON(none_as_null=True)),
    Column("job_notes", mysql.TEXT()),
)
Index("uk_job_duty_job", job_duty.c.job_id, unique=True)

job_compensation = _table(
    "job_compensation",
    _job_id(),
    Column("salary_min", mysql.DECIMAL(12, 2)),
    Column("salary_max", mysql.DECIMAL(12, 2)),
    Column("salary_currency", mysql.CHAR(3, charset="ascii", collation="ascii_bin")),
    Column("salary_period", mysql.TINYINT(unsigned=True)),
    Column("salary_notes", mysql.TEXT()),
    Column("benefit_notes", mysql.TEXT()),
    Column("benefits", mysql.JSON(none_as_null=True)),
)
Index("uk_job_compensation_job", job_compensation.c.job_id, unique=True)

job_qualification = _table(
    "job_qualification",
    _job_id(),
    Column("qualification_summary", mysql.VARCHAR(100)),
    Column("qualifications", mysql.JSON(none_as_null=True)),
    Column("qualification_notes", mysql.TEXT()),
)
Index("uk_job_qualification_job", job_qualification.c.job_id, unique=True)

job_work_address = _table(
    "job_work_address",
    _job_id(),
    Column("sort_order", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("work_city", mysql.VARCHAR(386)),
    Column("province_name", mysql.VARCHAR(128)),
    Column("city_name", mysql.VARCHAR(128)),
    Column("district_name", mysql.VARCHAR(128)),
    Column("province_code", _ascii(12)),
    Column("city_code", _ascii(12)),
    Column("district_code", _ascii(12)),
    Column("location_text", mysql.VARCHAR(300)),
    Column("address_detail", mysql.VARCHAR(300)),
)
Index(
    "uk_job_work_address_job",
    job_work_address.c.job_id,
    job_work_address.c.sort_order,
    unique=True,
)
Index(
    "idx_job_work_address_city",
    job_work_address.c.city_code,
    job_work_address.c.is_deleted,
    job_work_address.c.job_id,
)
Index(
    "idx_job_work_address_district",
    job_work_address.c.district_code,
    job_work_address.c.is_deleted,
    job_work_address.c.job_id,
)

job_primary_address = job_work_address.alias("job_primary_address")


def primary_job_address_id():
    return (
        select(job_work_address.c.id)
        .where(
            job_work_address.c.job_id == job.c.id, job_work_address.c.is_deleted == 0
        )
        .order_by(job_work_address.c.sort_order)
        .limit(1)
        .correlate(job)
        .scalar_subquery()
    )


job_plan = _table(
    "job_plan",
    _job_id(),
    Column("stage_type", mysql.TINYINT(unsigned=True), nullable=False),
    Column("summary_text", mysql.TEXT()),
    Column("duration_value", mysql.DECIMAL(6, 2)),
    Column("duration_unit", mysql.TINYINT(unsigned=True)),
    Column("pay_policy", mysql.TINYINT(unsigned=True)),
    Column("off_job_training", mysql.TINYINT(unsigned=True)),
    Column("pay_description", mysql.VARCHAR(500)),
    Column("assessment_items", mysql.JSON(none_as_null=True)),
    Column("assessment_text", mysql.TEXT()),
    Column("notes", mysql.TEXT()),
)
Index(
    "uk_job_plan_job",
    job_plan.c.job_id,
    job_plan.c.stage_type,
    unique=True,
)

job_interview = _table(
    "job_interview",
    _job_id(),
    Column("round_no", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("process_summary", mysql.TEXT()),
    Column("mode", mysql.TINYINT(unsigned=True)),
    Column("contact_id", mysql.BIGINT()),
    Column("location_text", mysql.VARCHAR(300)),
    Column("schedule_text", mysql.VARCHAR(300)),
    Column("feedback_time", mysql.VARCHAR(300)),
    Column("materials", mysql.TEXT()),
    Column("notes", mysql.TEXT()),
)
Index(
    "uk_job_interview_job",
    job_interview.c.job_id,
    job_interview.c.round_no,
    unique=True,
)

job_onboarding = _table(
    "job_onboarding",
    _job_id(),
    Column("need_offer", mysql.TINYINT(unsigned=True)),
    Column("items", mysql.JSON(none_as_null=True)),
    Column("notes", mysql.TEXT()),
)
Index("uk_job_onboarding_job", job_onboarding.c.job_id, unique=True)

job_contact = _table(
    "job_contact",
    _job_id(),
    Column("sort_order", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("interview_round_no", mysql.SMALLINT(unsigned=True)),
    Column("contact_type", mysql.TINYINT(unsigned=True)),
    Column("name", mysql.VARCHAR(128), nullable=False),
    Column("department", mysql.VARCHAR(128)),
    Column("role_name", mysql.VARCHAR(128)),
    Column("phone_ciphertext", mysql.VARCHAR(512)),
    Column("wechat_ciphertext", mysql.VARCHAR(512)),
    Column("email_ciphertext", mysql.VARCHAR(512)),
    Column("notes", mysql.VARCHAR(500)),
)
Index("uk_job_contact_job", job_contact.c.job_id, job_contact.c.sort_order, unique=True)


job_work_time = _table(
    "job_work_time",
    _job_id(),
    Column("schedule_text", mysql.TEXT()),
    Column("start_time", mysql.TIME()),
    Column("end_time", mysql.TIME()),
    Column("break_text", mysql.TEXT()),
    Column("rest_text", mysql.TEXT()),
)
Index("uk_job_work_time_job", job_work_time.c.job_id, unique=True)


job_work_content = _table(
    "job_work_content",
    _job_id(),
    Column("content_summary", mysql.VARCHAR(100)),
    Column("content_items", mysql.JSON(none_as_null=True)),
    Column("content_notes", mysql.TEXT()),
)
Index("uk_job_work_content_job", job_work_content.c.job_id, unique=True)


JOB_BASIC_FACT_DEFAULTS = {
    "company_name": "未提及",
    "employment_type": EmploymentType.FULL_TIME,
    "work_mode": WorkMode.ON_SITE,
    "position_coefficient": 1,
    "performance_coefficient": 1,
    "urgency": JobUrgency.NORMAL,
    "recruitment_purpose": RecruitmentPurpose.DEMAND,
}

# Only one-row archive chapters belong here. Ordered addresses supply list/head fields separately.
JOB_ARCHIVE_FIELD_TABLES = {
    "title": job_basic,
    "title_concept_code": job_basic,
    "source_job_no": job_basic,
    "company_name": job_basic,
    "industry_concept_code": job_basic,
    "employment_type": job_basic,
    "work_mode": job_basic,
    "position_coefficient": job_basic,
    "performance_coefficient": job_basic,
    "job_notes": job_duty,
    "industry_name": job_basic,
    "summary_text": job_duty,
    "responsibilities": job_duty,
    "work_context": job_duty,
    "salary_min": job_compensation,
    "salary_max": job_compensation,
    "salary_currency": job_compensation,
    "salary_period": job_compensation,
    "salary_notes": job_compensation,
    "benefit_notes": job_compensation,
    "benefits": job_compensation,
    "qualification_summary": job_qualification,
    "qualifications": job_qualification,
    "qualification_notes": job_qualification,
    "content_summary": job_work_content,
    "content_items": job_work_content,
    "content_notes": job_work_content,
    "planned_headcount": job_basic,
    "urgency": job_basic,
    "recruitment_purpose": job_basic,
    "expected_start_date": job_basic,
}
