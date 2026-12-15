from sqlalchemy import Column, Index, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_portrait_supplement = Table(
    "talent_portrait_supplement",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False, comment="人才 ID"),
    Column(
        "supplement_type",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="补充类型 1 资质与荣誉、2 历史能力、3 历史教育、4 历史任职、5 历史项目",
    ),
    Column(
        "fact_key",
        mysql.VARCHAR(192, collation="utf8mb4_bin"),
        nullable=False,
        comment="事实标识",
    ),
    Column(
        "source_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="来源表名",
    ),
    Column("source_record_id", mysql.BIGINT(), nullable=False, comment="来源记录 ID"),
    Column("source_resume_id", mysql.BIGINT(), nullable=False, comment="来源简历 ID"),
    Column(
        "source_content_hash", mysql.BINARY(32), nullable=False, comment="来源内容摘要"
    ),
    Column(
        "adoption_method",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="采纳方式 1 人工采纳、2 规则采纳",
    ),
    Column("adopted_by", mysql.VARCHAR(64), nullable=False, comment="采纳人"),
    Column(
        "adopted_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3)"),
        comment="采纳时间",
    ),
    Column("adoption_reason", mysql.VARCHAR(500), nullable=False, comment="采纳理由"),
    Column("revoked_at", mysql.DATETIME(fsp=3), comment="撤销时间"),
    Column("revoked_by", mysql.VARCHAR(64), comment="撤销人"),
    Column("revoke_reason", mysql.VARCHAR(500), comment="撤销原因"),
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
