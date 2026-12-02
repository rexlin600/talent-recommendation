from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_link = Table(
    "resume_link",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column(
        "sort_no",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("link_type", mysql.TINYINT(unsigned=True), nullable=False),
    Column("title", mysql.VARCHAR(192)),
    Column("url", mysql.VARCHAR(1024), nullable=False),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_resume_link_order",
    resume_link.c.resume_id,
    resume_link.c.is_deleted,
    resume_link.c.sort_no,
    resume_link.c.id,
)
