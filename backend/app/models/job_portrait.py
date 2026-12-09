"""Current job portrait and its grounded recall conditions."""

from sqlalchemy import Column, Index, literal, select, text, union_all
from sqlalchemy.dialects import mysql

from app.common.enums.job_enums import JobPortraitState
from app.models.job import _ascii, _table

job_portrait = _table(
    "job_portrait",
    Column("job_id", mysql.BIGINT(), nullable=False),
    Column("facts_token", mysql.INTEGER(unsigned=True)),
    Column("change_token", _ascii(32), comment="当前生效画像的并发校验令牌"),
    Column("facet_version", mysql.INTEGER(unsigned=True)),
    Column("lexicon_version", mysql.INTEGER(unsigned=True)),
    Column("published_producer_version", mysql.VARCHAR(64)),
    Column(
        "is_calibrated",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("input_digest", mysql.BINARY(32)),
    Column("model_version", mysql.VARCHAR(96)),
    Column("producer_version", mysql.VARCHAR(64)),
    Column(
        "state",
        mysql.TINYINT(unsigned=True),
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
)
Index("uk_job_profile_job", job_portrait.c.job_id, unique=True)
Index(
    "idx_job_profile_pick",
    job_portrait.c.state,
    job_portrait.c.is_deleted,
    job_portrait.c.lease_expire_at,
    job_portrait.c.id,
)


job_portrait_requirement = _table(
    "job_portrait_requirement",
    Column("job_profile_id", mysql.BIGINT(), nullable=False),
    Column("portrait_token", _ascii(32), nullable=False),
    Column("sort_order", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("facet_code", _ascii(48), nullable=False),
    Column("kind", _ascii(24), nullable=False),
    Column("label", mysql.VARCHAR(192), nullable=False),
    Column("tier", _ascii(16), nullable=False),
    Column("strength", _ascii(8)),
    Column("basis", _ascii(16), nullable=False),
    Column("priority", mysql.TINYINT(unsigned=True), nullable=False),
    Column("enabled", mysql.TINYINT(unsigned=True), nullable=False),
    Column("use_gate", mysql.TINYINT(unsigned=True), nullable=False),
    Column("use_rank", mysql.TINYINT(unsigned=True), nullable=False),
    Column("use_recall", mysql.TINYINT(unsigned=True), nullable=False),
    Column("experience_group", _ascii(64)),
    Column("group_operator", _ascii(3)),
    Column("same_experience", mysql.TINYINT(unsigned=True), nullable=False),
    Column("adjustment", mysql.JSON(none_as_null=True)),
    Column("legacy_table", _ascii(32)),
    Column("legacy_id", mysql.BIGINT()),
)
Index(
    "uk_job_requirement_version_order",
    job_portrait_requirement.c.job_profile_id,
    job_portrait_requirement.c.portrait_token,
    job_portrait_requirement.c.sort_order,
    unique=True,
)


job_portrait_requirement_term = _table(
    "job_portrait_requirement_term",
    Column("requirement_id", mysql.BIGINT(), nullable=False),
    Column("sort_order", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("facet_code", _ascii(48), nullable=False),
    Column("kind", _ascii(24), nullable=False),
    Column("label", mysql.VARCHAR(192), nullable=False),
    Column("catalog", _ascii(32)),
    Column("concept_ref", mysql.VARCHAR(64, collation="utf8mb4_bin")),
    Column("concept_code", mysql.VARCHAR(64, collation="utf8mb4_bin")),
    Column("certificate_id", mysql.BIGINT()),
    Column("min_value", mysql.DECIMAL(10, 2)),
    Column("max_value", mysql.DECIMAL(10, 2)),
    Column(
        "max_soft",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("recency_months", mysql.SMALLINT(unsigned=True)),
    Column("unit", _ascii(16)),
    Column("min_proficiency_code", mysql.TINYINT(unsigned=True)),
)
Index(
    "uk_job_requirement_term_order",
    job_portrait_requirement_term.c.requirement_id,
    job_portrait_requirement_term.c.sort_order,
    unique=True,
)
Index(
    "idx_job_requirement_term_concept",
    job_portrait_requirement_term.c.facet_code,
    job_portrait_requirement_term.c.catalog,
    job_portrait_requirement_term.c.concept_ref,
)


job_portrait_requirement_evidence = _table(
    "job_portrait_requirement_evidence",
    Column("requirement_id", mysql.BIGINT(), nullable=False),
    Column("sort_order", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("source_table", _ascii(64), nullable=False),
    Column("source_id", mysql.BIGINT(), nullable=False),
    Column("source_field", _ascii(64), nullable=False),
    Column("line_no", mysql.INTEGER(unsigned=True)),
    Column("quote", mysql.TEXT(), nullable=False),
    Column("source_hash", mysql.BINARY(32), nullable=False),
)
Index(
    "uk_job_requirement_evidence_order",
    job_portrait_requirement_evidence.c.requirement_id,
    job_portrait_requirement_evidence.c.sort_order,
    unique=True,
)


def _condition_table(name):
    table = _table(
        f"job_portrait_{name}",
        Column("job_profile_id", mysql.BIGINT(), nullable=False),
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
        Column(
            "rule", mysql.JSON(none_as_null=True), comment="结构化复合条件及经历范围"
        ),
        Column(
            "adjustment",
            mysql.JSON(none_as_null=True),
            comment="人工修改、原始条件及审计信息",
        ),
    )
    Index(
        f"uk_job_portrait_{name}_order",
        table.c.job_profile_id,
        table.c.sort_order,
        unique=True,
    )
    Index(
        f"idx_job_portrait_{name}_concept",
        table.c.dimension,
        table.c.concept_code,
        table.c.job_profile_id,
    )
    return table


job_portrait_fact = _condition_table("fact")
job_portrait_necessity = _condition_table("necessity")
job_portrait_preference = _condition_table("preference")
job_portrait_bonus = _condition_table("bonus")

PORTRAIT_CONDITION_TABLES = {
    "hard": job_portrait_fact,
    "required": job_portrait_necessity,
    "requirement": job_portrait_preference,
    "preferred": job_portrait_preference,
    "bonus": job_portrait_bonus,
}


def portrait_conditions(*filters):
    """Read the four old tables during the cutover backfill."""
    return union_all(
        *(
            select(table, literal(table.name).label("legacy_table")).where(
                *(criterion(table.c) for criterion in filters)
            )
            for table in dict.fromkeys(PORTRAIT_CONDITION_TABLES.values())
        )
    ).subquery("portrait_conditions")
