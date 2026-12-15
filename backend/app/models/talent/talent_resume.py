from sqlalchemy import Column, Index, Table
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_resume = Table(
    "talent_resume",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False, comment="人才 ID"),
    Column("resume_id", mysql.BIGINT(), nullable=False, comment="简历 ID"),
    Column(
        "bind_method",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="绑定方式 1 人工、2 自动",
    ),
    Column(
        "bind_reason", mysql.JSON(none_as_null=True), nullable=False, comment="绑定依据"
    ),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
    comment="人才与简历的绑定关系及依据",
)
Index(
    "uk_talent_resume_current",
    talent_resume.c.resume_id,
    talent_resume.c.is_deleted,
    unique=True,
)
Index(
    "idx_talent_resume_owner",
    talent_resume.c.talent_id,
    talent_resume.c.is_deleted,
    talent_resume.c.resume_id,
)
