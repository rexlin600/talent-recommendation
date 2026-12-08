from sqlalchemy import Column, Index, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_portrait_evidence = Table(
    "talent_portrait_evidence",
    metadata,
    primary_id(),
    Column("profile_id", mysql.BIGINT(), nullable=False),
    Column("profile_version", mysql.INTEGER(unsigned=True), nullable=False),
    Column(
        "target_kind",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column("target_id", mysql.BIGINT(), nullable=False),
    Column(
        "target_key",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        nullable=False,
        server_default=text("''"),
    ),
    Column("evidence_origin", mysql.TINYINT(unsigned=True), nullable=False),
    Column("supplement_id", mysql.BIGINT()),
    Column(
        "source_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column("source_record_id", mysql.BIGINT(), nullable=False),
    Column("source_resume_id", mysql.BIGINT(), nullable=False),
    Column("source_revision", mysql.INTEGER(unsigned=True), nullable=False),
    Column("source_field", mysql.VARCHAR(64, charset="ascii", collation="ascii_bin")),
    Column("parse_snapshot_id", mysql.BIGINT()),
    Column("source_locator", mysql.VARCHAR(256)),
    Column("redacted_snippet", mysql.VARCHAR(500)),
    Column("source_content_hash", mysql.BINARY(32), nullable=False),
    Column(
        "evidence_role",
        mysql.VARCHAR(24, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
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
    comment="画像结论与简历修订及原文证据的关联",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_talent_profile_evidence_owner",
    talent_portrait_evidence.c.profile_id,
    talent_portrait_evidence.c.profile_version,
    talent_portrait_evidence.c.target_kind,
    talent_portrait_evidence.c.target_id,
    talent_portrait_evidence.c.is_deleted,
)
Index(
    "idx_talent_profile_evidence_supplement",
    talent_portrait_evidence.c.supplement_id,
    talent_portrait_evidence.c.is_deleted,
)
Index(
    "idx_talent_profile_evidence_source",
    talent_portrait_evidence.c.source_resume_id,
    talent_portrait_evidence.c.source_revision,
    talent_portrait_evidence.c.is_deleted,
    talent_portrait_evidence.c.profile_id,
)
