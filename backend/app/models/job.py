"""MySQL table mappings for job inputs, facts and parse batches."""

from sqlalchemy import CheckConstraint, Column, Index, MetaData, Table, text
from sqlalchemy.dialects import mysql

from app.common.enums.job_enums import (
    Acceptance,
    CompensationItem,
    DurationUnit,
    EmploymentStage,
    EmploymentType,
    InterviewMode,
    JobContactType,
    JobParseStatus,
    JobQualityStatus,
    JobStatus,
    JobUrgency,
    PayPolicy,
    RecruitmentPurpose,
    WorkMode,
)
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


def _check_codes(name, column, codes):
    allowed = ", ".join(str(int(code)) for code in codes)
    return CheckConstraint(f"{column} IN ({allowed})", name=name)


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

job_parse_task = _table(
    "job_parse_task",
    Column(
        "tenant_id",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("batch_key", mysql.VARCHAR(128, collation="utf8mb4_bin")),
    Column("batch_label", mysql.VARCHAR(192)),
    Column(
        "submitted_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3)"),
    ),
)
Index(
    "uk_job_parse_task_key",
    job_parse_task.c.tenant_id,
    job_parse_task.c.batch_key,
    unique=True,
)
Index(
    "idx_job_parse_task_submitted",
    job_parse_task.c.tenant_id,
    job_parse_task.c.is_deleted,
    job_parse_task.c.submitted_at,
    job_parse_task.c.id,
)

job_parse_snapshot = _table(
    "job_parse_snapshot",
    Column("parse_task_id", mysql.BIGINT(), nullable=False),
    Column("job_id", mysql.BIGINT(), nullable=False),
    Column("input_id", mysql.BIGINT(), nullable=False),
    *_input_columns("input_text", required=True),
    Column(
        "attempt_no",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column(
        "status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=JobParseStatus.__doc__,
    ),
    Column("parser_version", mysql.VARCHAR(64), nullable=False),
    Column("model_version", mysql.VARCHAR(64)),
    Column("locked_by", mysql.VARCHAR(64)),
    Column("lease_expire_at", mysql.DATETIME(fsp=3)),
    Column("started_at", mysql.DATETIME(fsp=3)),
    Column("finished_at", mysql.DATETIME(fsp=3)),
    Column("failure_code", _ascii(64)),
    Column("failure_reason", mysql.VARCHAR(1000)),
    Column("raw_text", mysql.MEDIUMTEXT()),
    Column("parsed_json", mysql.JSON(none_as_null=True)),
    Column("field_confidence", mysql.JSON(none_as_null=True)),
    Column("quality_status", mysql.TINYINT(unsigned=True), comment=JobQualityStatus.__doc__),
    Column("quality_findings", mysql.JSON(none_as_null=True)),
    _check_codes("ck_current_job_parse_snapshot_status", "status", JobParseStatus),
    _check_codes("ck_current_job_parse_snapshot_quality", "quality_status", JobQualityStatus),
)
Index(
    "uk_job_parse_snapshot_attempt",
    job_parse_snapshot.c.job_id,
    job_parse_snapshot.c.input_id,
    job_parse_snapshot.c.attempt_no,
    unique=True,
)
Index(
    "idx_job_parse_snapshot_task",
    job_parse_snapshot.c.parse_task_id,
    job_parse_snapshot.c.is_deleted,
    job_parse_snapshot.c.input_id,
    job_parse_snapshot.c.attempt_no,
)
Index(
    "idx_job_parse_snapshot_pick",
    job_parse_snapshot.c.status,
    job_parse_snapshot.c.is_deleted,
    job_parse_snapshot.c.lease_expire_at,
    job_parse_snapshot.c.id,
)
Index(
    "idx_job_parse_snapshot_input_version",
    job_parse_snapshot.c.job_id,
    job_parse_snapshot.c.source_version,
    job_parse_snapshot.c.attempt_no,
)
Index(
    "idx_job_parse_snapshot_input",
    job_parse_snapshot.c.input_id,
    job_parse_snapshot.c.is_deleted,
    job_parse_snapshot.c.attempt_no,
)

job_basic = _table(
    "job_basic",
    _job_id(),
    Column("title", mysql.VARCHAR(192)),
    Column("title_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("source_job_no", mysql.VARCHAR(128, collation="utf8mb4_bin")),
    Column("job_category_path", mysql.JSON(none_as_null=True)),
    Column("company_id", mysql.BIGINT()),
    Column("company_name", mysql.VARCHAR(192)),
    Column("industry_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("employment_type", mysql.TINYINT(unsigned=True)),
    Column("work_mode", mysql.TINYINT(unsigned=True)),
    Column("position_coefficient", mysql.DECIMAL(8, 4)),
    Column("performance_coefficient", mysql.DECIMAL(8, 4)),
    Column("planned_headcount", mysql.INTEGER(unsigned=True)),
    Column("urgency", mysql.TINYINT(unsigned=True)),
    Column("recruitment_purpose", mysql.TINYINT(unsigned=True)),
    Column("expected_start_date", mysql.DATE()),
    Column("job_notes", mysql.TEXT()),
    Column("keywords", mysql.JSON(none_as_null=True)),
    _check_codes("ck_current_job_basic_urgency", "urgency", JobUrgency),
    _check_codes(
        "ck_current_job_basic_recruitment_purpose",
        "recruitment_purpose",
        RecruitmentPurpose,
    ),
    _check_codes("ck_current_job_basic_employment_type", "employment_type", EmploymentType),
    _check_codes("ck_current_job_basic_work_mode", "work_mode", WorkMode),
    CheckConstraint(
        "position_coefficient >= 0", name="ck_current_job_basic_position_coefficient"
    ),
    CheckConstraint(
        "performance_coefficient >= 0", name="ck_current_job_basic_performance_coefficient"
    ),
    CheckConstraint(
        "JSON_TYPE(job_category_path) = 'ARRAY'", name="ck_current_job_basic_category_path"
    ),
    CheckConstraint("JSON_TYPE(keywords) = 'ARRAY'", name="ck_current_job_basic_keywords"),
)
Index("uk_job_basic_job", job_basic.c.job_id, unique=True)
Index(
    "idx_job_basic_title",
    job_basic.c.title,
    job_basic.c.is_deleted,
)

job_duty = _table(
    "job_duty",
    _job_id(),
    Column("summary_text", mysql.TEXT()),
    Column("responsibilities", mysql.TEXT()),
    Column("work_context", mysql.JSON(none_as_null=True)),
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
)
Index("uk_job_compensation_job", job_compensation.c.job_id, unique=True)

job_recruiting = _table(
    "job_recruiting",
    _job_id(),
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
    _check_codes("ck_current_job_recruiting_status", "status", JobStatus),
)
Index("uk_job_recruiting_job", job_recruiting.c.job_id, unique=True)
Index(
    "idx_job_recruiting_status",
    job_recruiting.c.status,
    job_recruiting.c.is_deleted,
    job_recruiting.c.job_id,
)

job_requirement = _table(
    "job_requirement",
    _job_id(),
    Column("requirement_type", mysql.TINYINT(unsigned=True), nullable=False),
    Column("concept_code", mysql.VARCHAR(64, collation="utf8mb4_bin")),
    Column("certificate_id", mysql.BIGINT()),
    Column("requirement_name", mysql.VARCHAR(192), nullable=False),
    Column("evidence_origin", mysql.TINYINT(unsigned=True), nullable=False),
    Column("evidence_text", mysql.VARCHAR(1000)),
    Column("evidence_locator", mysql.JSON(none_as_null=True)),
    Column("experience_group", _ascii(64)),
    Column(
        "is_must_have",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column(
        "min_proficiency_code",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("min_years", mysql.DECIMAL(4, 1)),
    Column(
        "weight", mysql.TINYINT(unsigned=True), nullable=False, server_default=text("1")
    ),
)
Index(
    "idx_job_requirement_owner",
    job_requirement.c.job_id,
    job_requirement.c.is_deleted,
    job_requirement.c.requirement_type,
    job_requirement.c.id,
)
Index(
    "idx_job_requirement_concept",
    job_requirement.c.requirement_type,
    job_requirement.c.concept_code,
    job_requirement.c.is_deleted,
    job_requirement.c.job_id,
)
Index(
    "idx_job_requirement_certificate",
    job_requirement.c.certificate_id,
    job_requirement.c.is_deleted,
    job_requirement.c.job_id,
)

job_qualification = _table(
    "job_qualification",
    _job_id(),
    Column("education_level_min", mysql.TINYINT(unsigned=True)),
    Column("work_years_min", mysql.DECIMAL(4, 1)),
    Column("work_years_max", mysql.DECIMAL(4, 1)),
    Column("accepts_self_study", mysql.TINYINT(unsigned=True)),
    Column("accepts_interns", mysql.TINYINT(unsigned=True)),
    Column("accepts_fresh_graduates", mysql.TINYINT(unsigned=True)),
    Column("related_experience", mysql.TEXT()),
    Column("other_requirements", mysql.TEXT()),
    Column("bonus_notes", mysql.TEXT()),
    _check_codes("ck_current_job_qualification_self_study", "accepts_self_study", Acceptance),
    _check_codes("ck_current_job_qualification_interns", "accepts_interns", Acceptance),
    _check_codes(
        "ck_current_job_qualification_fresh_graduates", "accepts_fresh_graduates", Acceptance
    ),
)
Index("uk_job_qualification_job", job_qualification.c.job_id, unique=True)

job_work_address = _table(
    "job_work_address",
    _job_id(),
    Column("work_city", mysql.VARCHAR(128)),
    Column("work_city_code", _ascii(12)),
)
Index("uk_job_work_address_job", job_work_address.c.job_id, unique=True)
Index(
    "idx_job_work_address_city",
    job_work_address.c.work_city_code,
    job_work_address.c.is_deleted,
    job_work_address.c.job_id,
)

job_work_location = _table(
    "job_work_location",
    _job_id(),
    Column("sort_order", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("province_code", _ascii(12)),
    Column("city_code", _ascii(12)),
    Column("district_code", _ascii(12)),
    Column("location_text", mysql.VARCHAR(300), nullable=False),
    Column("address_detail", mysql.VARCHAR(300)),
)
Index(
    "uk_job_work_location_job",
    job_work_location.c.job_id,
    job_work_location.c.sort_order,
    unique=True,
)
Index(
    "idx_job_work_location_city",
    job_work_location.c.city_code,
    job_work_location.c.is_deleted,
    job_work_location.c.job_id,
)

job_compensation_item = _table(
    "job_compensation_item",
    _job_id(),
    Column("item_code", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("description", mysql.VARCHAR(500)),
    _check_codes("ck_current_job_compensation_item_code", "item_code", CompensationItem),
)
Index(
    "uk_job_compensation_item_job",
    job_compensation_item.c.job_id,
    job_compensation_item.c.item_code,
    unique=True,
)

job_employment_plan = _table(
    "job_employment_plan",
    _job_id(),
    Column("summary_text", mysql.TEXT()),
)
Index("uk_job_employment_plan_job", job_employment_plan.c.job_id, unique=True)

job_employment_stage = _table(
    "job_employment_stage",
    _job_id(),
    Column("stage_type", mysql.TINYINT(unsigned=True), nullable=False),
    Column("duration_value", mysql.DECIMAL(6, 2)),
    Column("duration_unit", mysql.TINYINT(unsigned=True)),
    Column("pay_policy", mysql.TINYINT(unsigned=True)),
    Column("off_job_training", mysql.TINYINT(unsigned=True)),
    Column("pay_description", mysql.VARCHAR(500)),
    Column("assessment_text", mysql.TEXT()),
    Column("notes", mysql.TEXT()),
    _check_codes("ck_current_job_employment_stage_type", "stage_type", EmploymentStage),
    _check_codes(
        "ck_current_job_employment_stage_duration_unit", "duration_unit", DurationUnit
    ),
    CheckConstraint(
        "(duration_value IS NULL AND duration_unit IS NULL) "
        "OR (duration_value IS NOT NULL AND duration_unit IS NOT NULL AND duration_value > 0)",
        name="ck_current_job_employment_stage_duration",
    ),
    _check_codes("ck_current_job_employment_stage_pay_policy", "pay_policy", PayPolicy),
    CheckConstraint(
        f"off_job_training IS NULL OR (stage_type = {EmploymentStage.TRAINING} AND off_job_training IN (0, 1))",
        name="ck_current_job_employment_stage_training",
    ),
)
Index(
    "uk_job_employment_stage_job",
    job_employment_stage.c.job_id,
    job_employment_stage.c.stage_type,
    unique=True,
)

job_interview = _table(
    "job_interview",
    _job_id(),
    Column("process_summary", mysql.TEXT()),
)
Index("uk_job_interview_job", job_interview.c.job_id, unique=True)

job_interview_round = _table(
    "job_interview_round",
    _job_id(),
    Column("round_no", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("mode", mysql.TINYINT(unsigned=True)),
    Column("interviewer_role", mysql.VARCHAR(128)),
    Column("location_text", mysql.VARCHAR(300)),
    Column("schedule_text", mysql.VARCHAR(300)),
    Column("feedback_days", mysql.SMALLINT(unsigned=True)),
    Column("materials", mysql.TEXT()),
    Column("notes", mysql.TEXT()),
    CheckConstraint("round_no > 0", name="ck_current_job_interview_round_no"),
    _check_codes("ck_current_job_interview_round_mode", "mode", InterviewMode),
)
Index(
    "uk_job_interview_round_job",
    job_interview_round.c.job_id,
    job_interview_round.c.round_no,
    unique=True,
)

job_onboarding = _table(
    "job_onboarding",
    _job_id(),
    Column("need_offer", mysql.TINYINT(unsigned=True)),
    Column("materials", mysql.TEXT()),
    Column("notes", mysql.TEXT()),
    _check_codes("ck_current_job_onboarding_need_offer", "need_offer", (0, 1)),
)
Index("uk_job_onboarding_job", job_onboarding.c.job_id, unique=True)

job_recruiting_contact = _table(
    "job_recruiting_contact",
    _job_id(),
    Column("sort_order", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("interview_round_no", mysql.SMALLINT(unsigned=True)),
    Column("contact_type", mysql.TINYINT(unsigned=True)),
    Column("name", mysql.VARCHAR(128), nullable=False),
    Column("department", mysql.VARCHAR(128)),
    Column("role_name", mysql.VARCHAR(128)),
    Column("phone_ciphertext", mysql.VARCHAR(512)),
    Column("wechat_ciphertext", mysql.VARCHAR(512)),
    Column("notes", mysql.VARCHAR(500)),
    CheckConstraint("interview_round_no > 0", name="ck_current_job_recruiting_contact_round"),
    _check_codes("ck_current_job_recruiting_contact_type", "contact_type", JobContactType),
)
Index(
    "uk_job_recruiting_contact_job",
    job_recruiting_contact.c.job_id,
    job_recruiting_contact.c.sort_order,
    unique=True,
)

job_client = _table(
    "job_client",
    _job_id(),
    Column("project_name", mysql.VARCHAR(192)),
    Column("customer_name", mysql.VARCHAR(192)),
    Column("group_tag", mysql.VARCHAR(128)),
    Column("store_info", mysql.VARCHAR(256)),
    Column("public_display", mysql.TINYINT(unsigned=True)),
    Column("display_customer_name", mysql.TINYINT(unsigned=True)),
    Column("introduction", mysql.TEXT()),
    _check_codes("ck_current_job_client_public_display", "public_display", (0, 1)),
    _check_codes("ck_current_job_client_display_customer", "display_customer_name", (0, 1)),
)
Index("uk_job_client_job", job_client.c.job_id, unique=True)

job_work_schedule = _table(
    "job_work_schedule",
    _job_id(),
    Column("schedule_text", mysql.TEXT()),
    Column("start_time", mysql.TIME()),
    Column("end_time", mysql.TIME()),
    Column("break_text", mysql.TEXT()),
    Column("rest_text", mysql.TEXT()),
    CheckConstraint(
        "TIME_TO_SEC(start_time) >= 0 AND TIME_TO_SEC(start_time) < 86400",
        name="ck_current_job_work_schedule_start_time",
    ),
    CheckConstraint(
        "TIME_TO_SEC(end_time) >= 0 AND TIME_TO_SEC(end_time) < 86400",
        name="ck_current_job_work_schedule_end_time",
    ),
)
Index("uk_job_work_schedule_job", job_work_schedule.c.job_id, unique=True)


# Flat archive fields retain their API and snapshot names while typed values live in sections.
JOB_ARCHIVE_FIELD_TABLES = {
    "title": job_basic,
    "title_concept_code": job_basic,
    "source_job_no": job_basic,
    "job_category_path": job_basic,
    "company_id": job_basic,
    "company_name": job_basic,
    "work_city": job_work_address,
    "work_city_code": job_work_address,
    "industry_concept_code": job_basic,
    "employment_type": job_basic,
    "work_mode": job_basic,
    "position_coefficient": job_basic,
    "performance_coefficient": job_basic,
    "job_notes": job_basic,
    "keywords": job_basic,
    "summary_text": job_duty,
    "responsibilities": job_duty,
    "work_context": job_duty,
    "salary_min": job_compensation,
    "salary_max": job_compensation,
    "salary_currency": job_compensation,
    "salary_period": job_compensation,
    "salary_notes": job_compensation,
    "benefit_notes": job_compensation,
    "education_level_min": job_qualification,
    "work_years_min": job_qualification,
    "work_years_max": job_qualification,
    "planned_headcount": job_basic,
    "urgency": job_basic,
    "recruitment_purpose": job_basic,
    "expected_start_date": job_basic,
}
