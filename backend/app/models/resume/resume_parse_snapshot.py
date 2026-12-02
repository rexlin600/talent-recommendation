from sqlalchemy import Column, Index, Table
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_parse_snapshot = Table(
    "resume_parse_snapshot",
    baseline_metadata,
    primary_id(),
    Column("parse_task_id", mysql.BIGINT(), nullable=False),
    Column("parser_version", mysql.VARCHAR(64), nullable=False),
    Column("raw_text", mysql.MEDIUMTEXT()),
    Column("parsed_json", mysql.JSON(none_as_null=True)),
    Column("field_confidence", mysql.JSON(none_as_null=True)),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_resume_parse_snapshot_task",
    resume_parse_snapshot.c.parse_task_id,
    resume_parse_snapshot.c.is_deleted,
    unique=True,
)
