from sqlalchemy import Column, Index, text
from sqlalchemy.dialects import mysql

from app.common.enums.job_enums import JobStatus

from ._metadata import _table


def _input_columns(text_column, *, required=False):
    received_default = text("CURRENT_TIMESTAMP(3)") if required else None
    return (
        Column(
            "source_version",
            mysql.VARCHAR(128, collation="utf8mb4_bin"),
            nullable=not required,
            comment="当前来源版本",
        ),
        Column("source_sequence", mysql.BIGINT(unsigned=True), comment="来源序号"),
        Column(
            "ingest_method",
            mysql.TINYINT(unsigned=True),
            nullable=not required,
            comment="接入方式 1 手工录入、2 上传文件、3 按外部 ID 拉取、4 API 推送、5 批量导入、NULL 未记录或不能确认",
        ),
        Column("source_url", mysql.VARCHAR(1024), comment="来源链接"),
        Column("source_locator", mysql.JSON(none_as_null=True), comment="来源定位"),
        Column("source_updated_at", mysql.DATETIME(fsp=3), comment="来源更新时间"),
        Column(
            "received_at",
            mysql.DATETIME(fsp=3),
            nullable=not required,
            server_default=received_default,
            comment="接收时间",
        ),
        Column(text_column, mysql.MEDIUMTEXT(), comment="当前 JD 原文或完整提取检查点"),
        Column(
            "file_id",
            mysql.VARCHAR(128, collation="utf8mb4_bin"),
            comment="当前文件 ID",
        ),
        Column("file_name", mysql.VARCHAR(256), comment="原始文件名称"),
        Column("mime_type", mysql.VARCHAR(128), comment="原件 MIME 类型"),
        Column("file_extension", mysql.VARCHAR(32), comment="文件后缀"),
        Column("size_bytes", mysql.BIGINT(unsigned=True), comment="原件字节数"),
        Column(
            "structured_content",
            mysql.JSON(none_as_null=True),
            comment="手工结构化输入或提取检查点元数据",
        ),
        Column(
            "sha256",
            mysql.CHAR(64, charset="ascii", collation="ascii_bin"),
            nullable=not required,
            comment="当前输入的 SHA-256 摘要",
        ),
    )


job = _table(
    "job",
    Column(
        "status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text(str(JobStatus.PENDING.value)),
        comment=JobStatus.__doc__,
    ),
    Column(
        "source_system",
        mysql.VARCHAR(128, collation="utf8mb4_bin"),
        nullable=False,
        comment="来源连接标识",
    ),
    Column(
        "source_job_key",
        mysql.VARCHAR(256, collation="utf8mb4_bin"),
        nullable=False,
        comment="来源岗位键",
    ),
    Column(
        "current_input_id",
        mysql.BIGINT(),
        comment="当前输入编号，与其历史解析快照归为一组",
    ),
    *_input_columns("jd_text"),
    Column(
        "parse_snapshot_id", mysql.BIGINT(), comment="当前结构化档案对应的解析快照 ID"
    ),
    Column(
        "facts_token",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="结构化事实变更令牌，用于拒绝过期画像和推荐计算",
    ),
    Column("confirmed_by", mysql.VARCHAR(64), comment="确认人"),
    Column("confirmed_at", mysql.DATETIME(fsp=3), comment="确认时间"),
    Column("review_note", mysql.VARCHAR(1000), comment="复核说明"),
    Column("valid_until", mysql.DATETIME(fsp=3), comment="岗位事实有效截止时间"),
    Column(
        "change_token",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="岗位更新并发令牌",
    ),
    comment="岗位当前档案、来源和原文",
)
Index(
    "uk_job_source_identity",
    job.c.source_system,
    job.c.source_job_key,
    unique=True,
)
Index("idx_job_status", job.c.status, job.c.is_deleted, job.c.id)
Index("idx_job_deleted", job.c.is_deleted, job.c.id)
Index("idx_job_file", job.c.file_id)
