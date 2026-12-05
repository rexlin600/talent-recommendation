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
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_talent_identity_evidence",
    talent_identity.c.talent_id,
    talent_identity.c.key_type,
    talent_identity.c.key_variant,
    talent_identity.c.key_version,
    talent_identity.c.key_hash,
    talent_identity.c.source_type,
    talent_identity.c.source_record_id,
    talent_identity.c.is_deleted,
    unique=True,
)
Index(
    "idx_talent_identity_lookup",
    talent_identity.c.key_type,
    talent_identity.c.key_variant,
    talent_identity.c.key_version,
    talent_identity.c.key_hash,
    talent_identity.c.is_deleted,
    talent_identity.c.state,
    talent_identity.c.talent_id,
)
Index(
    "idx_talent_identity_talent",
    talent_identity.c.talent_id,
    talent_identity.c.is_deleted,
    talent_identity.c.state,
)
Index(
    "idx_talent_identity_resume",
    talent_identity.c.source_resume_id,
    talent_identity.c.is_deleted,
    talent_identity.c.state,
)
