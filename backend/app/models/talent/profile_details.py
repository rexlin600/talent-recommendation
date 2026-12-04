"""SQLAlchemy mappings for published talent profile details and their sources."""

from sqlalchemy import Column, Index, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata


def _ascii(length: int):
    return mysql.VARCHAR(length, charset="ascii", collation="ascii_bin")


talent_profile_signal = Table(
    "talent_profile_signal",
    metadata,
    primary_id(),
    Column("profile_id", mysql.BIGINT(), nullable=False),
    Column("profile_version", mysql.INTEGER(unsigned=True), nullable=False),
    Column("signal_key", mysql.BINARY(32), nullable=False),
    Column("signal_type", _ascii(32), nullable=False),
    Column("scope_type", _ascii(16), nullable=False),
    Column("scope_key", mysql.VARCHAR(192, collation="utf8mb4_bin"), nullable=False),
    Column("catalog_type", _ascii(32)),
    Column("concept_code", mysql.VARCHAR(64, collation="utf8mb4_bin")),
    Column("relation_type", _ascii(40), nullable=False),
    Column("value_code", mysql.VARCHAR(64, collation="utf8mb4_bin")),
    Column("value_num", mysql.DECIMAL(10, 2)),
    Column("unit", _ascii(16)),
    Column("details_json", mysql.JSON(none_as_null=True)),
    Column("method", _ascii(16), nullable=False),
    Column("producer_key", _ascii(64), nullable=False),
    Column("publish_status", _ascii(16), nullable=False),
    Column("relevance", mysql.DECIMAL(4, 3)),
    Column("confidence", mysql.DECIMAL(4, 3)),
    *audit_columns(),
    UniqueConstraint(
        "profile_id", "profile_version", "signal_key", name="uk_profile_signal_key"
    ),
    Index(
        "idx_profile_signal_owner", "profile_id", "profile_version", "signal_type", "id"
    ),
    Index(
        "idx_profile_signal_recall",
        "catalog_type",
        "concept_code",
        "relation_type",
        "publish_status",
        "profile_id",
        "profile_version",
    ),
    comment="画像发布版本的职业信号与计算结果",
    **MYSQL_TABLE_OPTIONS,
)

talent_profile_finding = Table(
    "talent_profile_finding",
    metadata,
    primary_id(),
    Column("profile_id", mysql.BIGINT(), nullable=False),
    Column("profile_version", mysql.INTEGER(unsigned=True), nullable=False),
    Column("finding_key", mysql.BINARY(32), nullable=False),
    Column("evidence_digest", mysql.BINARY(32)),
    Column("method", _ascii(16), nullable=False),
    Column("producer_key", _ascii(64), nullable=False),
    Column("verdict", _ascii(24)),
    Column("display_order", mysql.SMALLINT(unsigned=True)),
    Column("finding_type", mysql.TINYINT(unsigned=True), nullable=False),
    Column(
        "finding_code",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column(
        "severity",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column(
        "review_status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("reviewed_by", mysql.VARCHAR(64)),
    Column("reviewed_at", mysql.DATETIME(fsp=3)),
    Column("title", mysql.VARCHAR(192), nullable=False),
    Column("finding_text", mysql.TEXT(), nullable=False),
    *audit_columns(),
    UniqueConstraint(
        "profile_id", "profile_version", "finding_key", name="uk_profile_finding_key"
    ),
    Index(
        "idx_talent_profile_finding_owner",
        "profile_id",
        "profile_version",
        "finding_type",
        "is_deleted",
        "display_order",
        "id",
    ),
    comment="人才画像亮点与待核实项",
    **MYSQL_TABLE_OPTIONS,
)

talent_profile_supplement = Table(
    "talent_profile_supplement",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    Column("supplement_type", mysql.TINYINT(unsigned=True), nullable=False),
    Column("fact_key", mysql.VARCHAR(192, collation="utf8mb4_bin"), nullable=False),
    Column(
        "source_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column("source_record_id", mysql.BIGINT(), nullable=False),
    Column("source_resume_id", mysql.BIGINT(), nullable=False),
    Column("source_content_hash", mysql.BINARY(32), nullable=False),
    Column("adoption_method", mysql.TINYINT(unsigned=True), nullable=False),
    Column("adopted_by", mysql.VARCHAR(64), nullable=False),
    Column(
        "adopted_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3)"),
    ),
    Column("adoption_reason", mysql.VARCHAR(500), nullable=False),
    Column("revoked_at", mysql.DATETIME(fsp=3)),
    Column("revoked_by", mysql.VARCHAR(64)),
    Column("revoke_reason", mysql.VARCHAR(500)),
    *audit_columns(),
    UniqueConstraint(
        "talent_id",
        "supplement_type",
        "source_type",
        "source_record_id",
        "fact_key",
        "is_deleted",
        name="uk_talent_profile_supplement_fact",
    ),
    Index(
        "idx_talent_profile_supplement_owner",
        "talent_id",
        "is_deleted",
        "supplement_type",
        "id",
    ),
    Index(
        "idx_talent_profile_supplement_source",
        "source_resume_id",
        "is_deleted",
        "talent_id",
    ),
    comment="其他简历补充事实的持久采纳记录",
    **MYSQL_TABLE_OPTIONS,
)

talent_profile_evidence = Table(
    "talent_profile_evidence",
    metadata,
    primary_id(),
    Column("profile_id", mysql.BIGINT(), nullable=False),
    Column("profile_version", mysql.INTEGER(unsigned=True), nullable=False),
    Column("target_kind", _ascii(16), nullable=False),
    Column("target_id", mysql.BIGINT(), nullable=False),
    Column("target_key", _ascii(64), nullable=False, server_default=text("''")),
    Column("evidence_origin", mysql.TINYINT(unsigned=True), nullable=False),
    Column("supplement_id", mysql.BIGINT()),
    Column("source_type", _ascii(32), nullable=False),
    Column("source_record_id", mysql.BIGINT(), nullable=False),
    Column("source_resume_id", mysql.BIGINT(), nullable=False),
    Column("source_revision", mysql.INTEGER(unsigned=True), nullable=False),
    Column("source_field", _ascii(64)),
    Column("parse_snapshot_id", mysql.BIGINT()),
    Column("source_locator", mysql.VARCHAR(256)),
    Column("redacted_snippet", mysql.VARCHAR(500)),
    Column("source_content_hash", mysql.BINARY(32), nullable=False),
    Column("evidence_role", _ascii(24), nullable=False),
    Column("evidence_key", mysql.BINARY(32), nullable=False),
    *audit_columns(),
    UniqueConstraint(
        "profile_id",
        "profile_version",
        "target_kind",
        "target_id",
        "target_key",
        "evidence_key",
        name="uk_talent_profile_evidence_item",
    ),
    Index(
        "idx_talent_profile_evidence_owner",
        "profile_id",
        "profile_version",
        "target_kind",
        "target_id",
        "is_deleted",
    ),
    Index("idx_talent_profile_evidence_supplement", "supplement_id", "is_deleted"),
    Index(
        "idx_talent_profile_evidence_source",
        "source_resume_id",
        "source_revision",
        "is_deleted",
        "profile_id",
    ),
    comment="画像结论与简历修订及原文证据的关联",
    **MYSQL_TABLE_OPTIONS,
)
