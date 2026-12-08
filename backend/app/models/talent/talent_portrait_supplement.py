from sqlalchemy import Column, Index, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_portrait_supplement = Table(
    "talent_portrait_supplement",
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
    comment="其他简历补充事实的持久采纳记录",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_talent_profile_supplement_owner",
    talent_portrait_supplement.c.talent_id,
    talent_portrait_supplement.c.is_deleted,
    talent_portrait_supplement.c.supplement_type,
    talent_portrait_supplement.c.id,
)
Index(
    "idx_talent_profile_supplement_source",
    talent_portrait_supplement.c.source_resume_id,
    talent_portrait_supplement.c.is_deleted,
    talent_portrait_supplement.c.talent_id,
)
