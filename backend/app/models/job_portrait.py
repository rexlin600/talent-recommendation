"""Current job portrait, build executions, and grounded recall conditions."""

from sqlalchemy import CheckConstraint, Column, Index, text
from sqlalchemy.dialects import mysql

from app.common.enums.job_enums import JobPortraitState
from app.models.job import _ascii, _check_codes, _table

job_profile = _table(
    "job_profile",
    Column("job_id", mysql.BIGINT(), nullable=False),
    Column("current_build_id", mysql.BIGINT()),
)
Index("uk_job_profile_job", job_profile.c.job_id, unique=True)

job_portrait_build = _table(
    "job_portrait_build",
    Column("job_profile_id", mysql.BIGINT(), nullable=False),
    Column("facts_token", mysql.INTEGER(unsigned=True), nullable=False),
    Column("base_build_id", mysql.BIGINT(), comment="人工生效版本所依据的 AI 构建 ID"),
    Column("input_digest", mysql.BINARY(32), nullable=False),
    Column("model_version", mysql.VARCHAR(96), nullable=False),
    Column("producer_version", mysql.VARCHAR(64), nullable=False),
    Column(
        "state",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=JobPortraitState.__doc__,
    ),
    Column(
        "attempt_no",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("locked_by", mysql.VARCHAR(64)),
    Column("lease_expire_at", mysql.DATETIME(fsp=3)),
    Column("started_at", mysql.DATETIME(fsp=3)),
    Column("finished_at", mysql.DATETIME(fsp=3)),
    Column("failure_code", _ascii(64)),
    Column("failure_reason", mysql.VARCHAR(512)),
    _check_codes("ck_current_job_portrait_build_state", "state", JobPortraitState),
)
Index(
    "uk_job_portrait_build_input",
    job_portrait_build.c.job_profile_id,
    job_portrait_build.c.facts_token,
    job_portrait_build.c.input_digest,
    unique=True,
)
Index(
    "idx_job_portrait_build_pick",
    job_portrait_build.c.state,
    job_portrait_build.c.is_deleted,
    job_portrait_build.c.lease_expire_at,
    job_portrait_build.c.id,
)
Index(
    "idx_job_portrait_build_current",
    job_portrait_build.c.job_profile_id,
    job_portrait_build.c.facts_token,
    job_portrait_build.c.state,
    job_portrait_build.c.is_deleted,
    job_portrait_build.c.id,
)

job_portrait_condition = _table(
    "job_portrait_condition",
    Column("job_profile_id", mysql.BIGINT(), nullable=False),
    Column("job_portrait_build_id", mysql.BIGINT(), nullable=False),
    Column("sort_order", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("tier", _ascii(16), nullable=False),
    Column("dimension", _ascii(24), nullable=False),
    Column("kind", _ascii(24), nullable=False),
    Column("label", mysql.VARCHAR(192), nullable=False),
    Column("concept_code", mysql.VARCHAR(64, collation="utf8mb4_bin")),
    Column("certificate_id", mysql.BIGINT()),
    Column("min_value", mysql.DECIMAL(10, 2)),
    Column("max_value", mysql.DECIMAL(10, 2)),
    Column("unit", _ascii(16)),
    Column("min_proficiency_code", mysql.TINYINT(unsigned=True)),
    Column("experience_group", _ascii(64)),
    Column("basis", _ascii(16), nullable=False),
    Column("evidence", mysql.JSON(none_as_null=True), nullable=False),
    Column(
        "priority",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("2"),
        comment="优先级 1 补充、2 常规、3 高",
    ),
    Column(
        "enabled",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="条件启用状态 0 已停用、1 启用",
    ),
    Column("rule", mysql.JSON(none_as_null=True), comment="结构化复合条件及经历范围"),
    Column(
        "adjustment",
        mysql.JSON(none_as_null=True),
        comment="人工修改、原始条件及审计信息",
    ),
    CheckConstraint(
        "tier IN ('hard', 'required', 'requirement', 'preferred', 'bonus')",
        name="ck_current_job_portrait_condition_tier",
    ),
    CheckConstraint(
        "basis IN ('explicit', 'inferred')",
        name="ck_current_job_portrait_condition_basis",
    ),
    CheckConstraint(
        "tier <> 'hard' OR basis = 'explicit'",
        name="ck_current_job_portrait_condition_hard",
    ),
    CheckConstraint(
        "min_value <= max_value", name="ck_current_job_portrait_condition_range"
    ),
    CheckConstraint(
        "JSON_TYPE(evidence) = 'ARRAY' AND (JSON_LENGTH(evidence) > 0 OR adjustment IS NOT NULL)",
        name="ck_job_portrait_calibration_evidence",
    ),
    CheckConstraint("priority IN (1, 2, 3)", name="ck_job_portrait_condition_priority"),
)
Index(
    "uk_job_portrait_condition_order",
    job_portrait_condition.c.job_portrait_build_id,
    job_portrait_condition.c.sort_order,
    unique=True,
)
Index(
    "idx_job_portrait_condition_concept",
    job_portrait_condition.c.dimension,
    job_portrait_condition.c.concept_code,
    job_portrait_condition.c.tier,
    job_portrait_condition.c.job_profile_id,
)
Index(
    "idx_job_portrait_condition_profile",
    job_portrait_condition.c.job_profile_id,
    job_portrait_condition.c.job_portrait_build_id,
)
