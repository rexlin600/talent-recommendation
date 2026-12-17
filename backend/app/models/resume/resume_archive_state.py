"""Internal workflow state kept outside the immutable résumé document."""

from sqlalchemy import Column, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS

from ._metadata import baseline_metadata
from .resume import resume

resume_archive_state = Table(
    "resume_archive_state",
    baseline_metadata,
    Column(
        "resume_id",
        mysql.BIGINT(),
        primary_key=True,
        autoincrement=False,
        comment="简历 ID",
    ),
    Column(
        "revision",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="当前简历档案修订号，用于并发校验",
    ),
    Column(
        "confirmed_at",
        mysql.DATETIME(fsp=3),
        comment="简历档案最近确认时间，未确认时为空",
    ),
    Column(
        "work_confirmed_at",
        mysql.DATETIME(fsp=3),
        comment="工作经历最近确认时间，累计工龄的计算截止时间",
    ),
    Column(
        "profile_parse_task_id", mysql.BIGINT(), comment="当前简历档案采用的解析详情 ID"
    ),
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
        comment="已获准用于身份比对 0 否、1 是",
    ),
    Column(
        "contact_sequence",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="档案内新建联系方式的不可复用序号",
    ),
    Column(
        "evaluation_metadata",
        mysql.JSON(none_as_null=True),
        comment="旧版独立自评字段留存，用于历史证据及既有画像展示",
    ),
    **MYSQL_TABLE_OPTIONS,
    comment="简历档案工作流状态，不属于来源文档",
)
resume_archive_fields = tuple(c for c in resume_archive_state.c if c.key != "resume_id")
resume_archive_source = resume.outerjoin(
    resume_archive_state, resume_archive_state.c.resume_id == resume.c.id
)
