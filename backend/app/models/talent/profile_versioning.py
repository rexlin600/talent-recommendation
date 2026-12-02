"""Durable work, immutable seven-dimensional editions and publication events."""

from sqlalchemy import Column, Index, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, created_at_column, primary_id

from ._metadata import metadata


def _ascii(name, size, **kwargs):
    return Column(
        name, mysql.VARCHAR(size, charset="ascii", collation="ascii_bin"), **kwargs
    )


def _edition_key():
    return (
        Column("talent_id", mysql.BIGINT(), primary_key=True, autoincrement=False),
        Column(
            "profile_version",
            mysql.INTEGER(unsigned=True),
            primary_key=True,
            autoincrement=False,
        ),
    )


talent_profile_build = Table(
    "talent_profile_build",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    _ascii(
        "status",
        16,
        nullable=False,
        comment="running / published / superseded / failed",
    ),
    Column("input_digest", mysql.BINARY(32), nullable=False),
    Column(
        "frozen_input",
        mysql.JSON(),
        nullable=False,
        comment="本次生成采用的结构化事实及知识库引用",
    ),
    _ascii("generator_version", 64, nullable=False),
    Column("assessed_at", mysql.DATETIME(fsp=3), nullable=False),
    created_at_column(),
    Index("idx_profile_build_owner", "talent_id", "status", "id"),
    Index("idx_profile_build_pick", "status", "id"),
    comment="画像构建单",
    **MYSQL_TABLE_OPTIONS,
)

talent_profile_dimension_task = Table(
    "talent_profile_dimension_task",
    metadata,
    Column("build_id", mysql.BIGINT(), primary_key=True, autoincrement=False),
    _ascii("dimension", 32, primary_key=True),
    _ascii(
        "status", 16, nullable=False, comment="pending / running / succeeded / failed"
    ),
    Column(
        "attempts",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    _ascii("lease_token", 32),
    Column("lease_until", mysql.DATETIME(fsp=3)),
    Column("result", mysql.JSON(none_as_null=True)),
    Column("failure_reason", mysql.VARCHAR(500)),
    Index("idx_profile_dimension_pick", "status", "build_id"),
    Index("idx_profile_dimension_recover", "status", "lease_until"),
    comment="画像分维任务及租约",
    **MYSQL_TABLE_OPTIONS,
)

talent_profile_version = Table(
    "talent_profile_version",
    metadata,
    *_edition_key(),
    Column("build_id", mysql.BIGINT(), nullable=False),
    Column("input_digest", mysql.BINARY(32), nullable=False),
    Column("source_manifest", mysql.JSON(), nullable=False),
    Column("assessed_at", mysql.DATETIME(fsp=3), nullable=False),
    Column("summary", mysql.JSON(), nullable=False),
    created_at_column(),
    UniqueConstraint("build_id", name="uk_profile_version_build"),
    comment="不可变的画像发布版本",
    **MYSQL_TABLE_OPTIONS,
)

DIMENSION_TABLES = {
    key: Table(
        f"talent_profile_{key}",
        metadata,
        *_edition_key(),
        Column(
            "item_no",
            mysql.INTEGER(unsigned=True),
            primary_key=True,
            autoincrement=False,
        ),
        Column("payload", mysql.JSON(), nullable=False),
        comment=label + "逐版条目",
        **MYSQL_TABLE_OPTIONS,
    )
    for key, label in (
        ("position_function", "岗位与职能"),
        ("industry_company", "行业与企业"),
        ("skill_method", "技能与方法"),
        ("experience", "经历与项目"),
        ("education", "教育与专业"),
        ("credential_language", "证书与语言"),
        ("intent", "求职意向"),
    )
}

talent_profile_version_evidence = Table(
    "talent_profile_version_evidence",
    metadata,
    *_edition_key(),
    _ascii("dimension", 32, primary_key=True),
    Column(
        "item_no", mysql.INTEGER(unsigned=True), primary_key=True, autoincrement=False
    ),
    Column(
        "evidence_no",
        mysql.INTEGER(unsigned=True),
        primary_key=True,
        autoincrement=False,
    ),
    Column("source_resume_id", mysql.BIGINT(), nullable=False),
    Column("source_record_id", mysql.BIGINT(), nullable=False),
    _ascii("source_type", 32, nullable=False),
    Column("snippet", mysql.VARCHAR(500), nullable=False),
    Index(
        "idx_version_evidence_source",
        "source_resume_id",
        "source_type",
        "source_record_id",
    ),
    comment="画像版本内证据定位",
    **MYSQL_TABLE_OPTIONS,
)

talent_profile_outbox = Table(
    "talent_profile_outbox",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    Column("profile_version", mysql.INTEGER(unsigned=True), nullable=False),
    created_at_column(),
    UniqueConstraint("talent_id", "profile_version", name="uk_profile_published_event"),
    comment="画像成功发布事件",
    **MYSQL_TABLE_OPTIONS,
)
