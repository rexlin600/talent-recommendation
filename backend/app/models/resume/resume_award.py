from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_award = Table(
    "resume_award",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column(
        "sort_no",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("award_name", mysql.VARCHAR(192), nullable=False),
    Column("issuer_name", mysql.VARCHAR(192)),
    Column("awarded_on", mysql.DATE()),
    Column("valid_until", mysql.DATE(), comment="原文标注的奖项有效期截止日期"),
    Column("description", mysql.VARCHAR(1000)),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_resume_award_order",
    resume_award.c.resume_id,
    resume_award.c.is_deleted,
    resume_award.c.sort_no,
    resume_award.c.id,
)
Index(
    "idx_resume_award_name",
    resume_award.c.award_name,
    resume_award.c.is_deleted,
    resume_award.c.resume_id,
)
