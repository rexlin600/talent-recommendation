from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.common.enums.resume_enums import ResumeStatus
from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume = Table(
    "resume",
    baseline_metadata,
    primary_id(),
    Column(
        "channel_code",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        comment="建档渠道 100 手动导入、201 BOSS直聘、202 智联招聘、203 58同城、204 鱼泡网、205 拉勾网、206 猎聘、207 前程无忧、208 赶集网、209 其他招聘平台、300 小红书、301 快手、302 抖音、303 微信公众号、304 微博、305 知乎、306 其他新媒体、401 BOSS自动化、402 58同城自动化、403 智联招聘自动化、500 其他",
    ),
    Column(
        "platform_code",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("500"),
        comment="来源平台 201 BOSS直聘、202 智联招聘、203 58同城、204 鱼泡网、205 拉勾网、206 猎聘、207 前程无忧、208 赶集网、300 小红书、301 快手、302 抖音、303 微信公众号、304 微博、305 知乎、500 其他（含手动导入或未知）",
    ),
    Column(
        "ingest_method",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="接入方式 1 手动上传、2 平台下载、3 自动化抓取、4 新媒体线索、5 其他",
    ),
    Column(
        "source_key",
        mysql.VARCHAR(256, collation="utf8mb4_bin"),
        nullable=False,
        comment="渠道来源键",
    ),
    Column("source_url", mysql.VARCHAR(1024), comment="来源链接"),
    Column(
        "fetched_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        comment="从渠道取得内容的时间 手动导入取登记时间 UTC+08:00",
    ),
    Column("file_id", mysql.VARCHAR(128, collation="utf8mb4_bin"), comment="文件 ID"),
    Column("file_name", mysql.VARCHAR(256), comment="原始文件名称"),
    Column("mime_type", mysql.VARCHAR(128), comment="原件 MIME 类型"),
    Column("file_extension", mysql.VARCHAR(32), comment="文件后缀"),
    Column("size_bytes", mysql.BIGINT(unsigned=True), comment="原件字节数"),
    Column(
        "structured_content",
        mysql.JSON(none_as_null=True),
        comment="没有文件原件时的加密结构化来源，用于解析与重放",
    ),
    Column(
        "sha256",
        mysql.CHAR(64, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="SHA-256 摘要",
    ),
    Column("credentials", mysql.JSON(none_as_null=True), comment="来源业务引用"),
    Column(
        "status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=ResumeStatus.__doc__,
    ),
    Column("invalid_reason", mysql.VARCHAR(1000), comment="无效原因"),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
    comment="简历文档及其接入来源 一版输入一行",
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
