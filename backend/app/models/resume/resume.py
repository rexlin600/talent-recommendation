from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.common.enums.resume_enums import ResumeStatus
from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume = Table(
    "resume",
    baseline_metadata,
    primary_id(),
    Column("channel_code", mysql.SMALLINT(unsigned=True), nullable=False),
    Column(
        "platform_code",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("500"),
    ),
    Column(
        "ingest_method",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column("source_key", mysql.VARCHAR(256, collation="utf8mb4_bin"), nullable=False),
    Column("source_url", mysql.VARCHAR(1024)),
    Column("fetched_at", mysql.DATETIME(fsp=3), nullable=False),
    Column("file_id", mysql.VARCHAR(128, collation="utf8mb4_bin")),
    Column("file_name", mysql.VARCHAR(256)),
    Column("mime_type", mysql.VARCHAR(128)),
    Column("file_extension", mysql.VARCHAR(32)),
    Column("size_bytes", mysql.BIGINT(unsigned=True)),
    Column("structured_content", mysql.JSON(none_as_null=True)),
    Column(
        "sha256", mysql.CHAR(64, charset="ascii", collation="ascii_bin"), nullable=False
    ),
    Column("credentials", mysql.JSON(none_as_null=True)),
    Column(
        "status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=ResumeStatus.__doc__,
    ),
    Column("invalid_reason", mysql.VARCHAR(1000)),
    *audit_columns(),
    Column(
        "revision",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("confirmed_at", mysql.DATETIME(fsp=3)),
    Column("profile_parse_task_id", mysql.BIGINT()),
    Column(
        "portrait_knowledge_snapshot",
        mysql.JSON(none_as_null=True),
        comment="当前档案的词库依据、确定性引用及可用原文证据",
    ),
    Column(
        "manual_profile_protection",
        mysql.JSON(none_as_null=True),
        comment="人工清空字段与删除明细的回补保护",
    ),
    Column("backfill_review_task_id", mysql.BIGINT(), comment="待复核的回补解析任务"),
    Column(
        "identity_match_allowed",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_resume_document",
    resume.c.channel_code,
    resume.c.source_key,
    resume.c.sha256,
    unique=True,
)
Index(
    "idx_resume_status",
    resume.c.is_deleted,
    resume.c.status,
    resume.c.created_at,
    resume.c.id,
)
Index("idx_resume_file", resume.c.file_id)
Index("idx_resume_channel", resume.c.channel_code, resume.c.is_deleted, resume.c.id)
