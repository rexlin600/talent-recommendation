"""Mappings for the identity index, its transaction locks and the review queue."""

from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_identity = Table(
    "talent_identity",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    Column(
        "key_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column(
        "key_variant",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column(
        "strength",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("2"),
    ),
    Column(
        "key_version",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column("key_hash", mysql.BINARY(32), nullable=False),
    Column("period_start", mysql.INTEGER(unsigned=True)),
    Column("period_end", mysql.INTEGER(unsigned=True)),
    Column("is_ongoing", mysql.TINYINT(unsigned=True)),
    Column(
        "source_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column("source_record_id", mysql.BIGINT(), nullable=False),
    Column("source_resume_id", mysql.BIGINT(), nullable=False),
    Column(
        "verification_state",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column(
        "state", mysql.TINYINT(unsigned=True), nullable=False, server_default=text("1")
    ),
    Column("observed_at", mysql.DATETIME(fsp=3), nullable=False),
    *audit_columns(),
    Index(
        "uk_talent_identity_evidence",
        "talent_id",
        "key_type",
        "key_variant",
        "key_version",
        "key_hash",
        "source_type",
        "source_record_id",
        "is_deleted",
        unique=True,
    ),
    Index(
        "idx_talent_identity_lookup",
        "key_type",
        "key_variant",
        "key_version",
        "key_hash",
        "is_deleted",
        "state",
        "talent_id",
    ),
    Index("idx_talent_identity_talent", "talent_id", "is_deleted", "state"),
    Index("idx_talent_identity_resume", "source_resume_id", "is_deleted", "state"),
    **MYSQL_TABLE_OPTIONS,
)

talent_match_candidate = Table(
    "talent_match_candidate",
    metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    Column("score", mysql.DECIMAL(5, 2), nullable=False),
    Column("matched_evidence", mysql.JSON(none_as_null=True), nullable=False),
    Column("rule_version", mysql.VARCHAR(32), nullable=False),
    Column(
        "status", mysql.TINYINT(unsigned=True), nullable=False, server_default=text("1")
    ),
    Column("reviewed_by", mysql.VARCHAR(64)),
    Column("reviewed_at", mysql.DATETIME(fsp=3)),
    *audit_columns(),
    Index("uk_talent_match_pair", "resume_id", "talent_id", "is_deleted", unique=True),
    Index("idx_talent_match_review", "status", "is_deleted", "score", "id"),
    Index("idx_talent_match_talent", "talent_id", "is_deleted", "status"),
    **MYSQL_TABLE_OPTIONS,
)

talent_profile = Table(
    "talent_profile",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    Column("resume_primary_id", mysql.BIGINT()),
    Column(
        "profile_version",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("input_digest", mysql.BINARY(32)),
    Column("generator_version", mysql.VARCHAR(64)),
    Column(
        "state", mysql.TINYINT(unsigned=True), nullable=False, server_default=text("1")
    ),
    Column("generated_at", mysql.DATETIME(fsp=3)),
    Column("failure_code", mysql.VARCHAR(64, charset="ascii", collation="ascii_bin")),
    Column("failure_reason", mysql.VARCHAR(500)),
    Column("summary_text", mysql.TEXT()),
    Column("seniority_level", mysql.TINYINT(unsigned=True)),
    Column("total_work_years", mysql.DECIMAL(4, 1)),
    Column("management_years", mysql.DECIMAL(4, 1)),
    Column("avg_tenure_months", mysql.DECIMAL(5, 1)),
    Column("job_change_count", mysql.SMALLINT(unsigned=True)),
    Column("embedding_ref", mysql.VARCHAR(128)),
    Column("assessed_at", mysql.DATETIME(fsp=3)),
    Column("source_manifest", mysql.JSON(none_as_null=True)),
    Column(
        "risk_rule_version", mysql.VARCHAR(64, charset="ascii", collation="ascii_bin")
    ),
    Column("risk_assessed_on", mysql.DATE()),
    Column("risk_employment_gap", mysql.TINYINT(unsigned=True)),
    Column("risk_date_conflict", mysql.TINYINT(unsigned=True)),
    Column("risk_industry_change", mysql.TINYINT(unsigned=True)),
    Column("risk_frequent_moves", mysql.TINYINT(unsigned=True)),
    *audit_columns(),
    Index("uk_talent_profile_talent", "talent_id", unique=True),
    Index("idx_talent_profile_state", "is_deleted", "state", "talent_id"),
    Index(
        "idx_talent_profile_filter",
        "is_deleted",
        "state",
        "total_work_years",
        "seniority_level",
    ),
    **MYSQL_TABLE_OPTIONS,
)
