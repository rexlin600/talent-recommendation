from sqlalchemy import Column, Index, Table
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_self_evaluation = Table(
    "resume_self_evaluation",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("strengths", mysql.TEXT()),
    Column("weaknesses", mysql.TEXT()),
    Column("specialties", mysql.TEXT()),
    Column("hobbies", mysql.TEXT()),
    *audit_columns(),
    Column("summary", mysql.TEXT()),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_resume_self_evaluation_owner",
    resume_self_evaluation.c.resume_id,
    resume_self_evaluation.c.is_deleted,
    unique=True,
)
