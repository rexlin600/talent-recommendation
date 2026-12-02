from sqlalchemy import Column, Index, Table
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_resume = Table(
    "talent_resume",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("bind_method", mysql.TINYINT(unsigned=True), nullable=False),
    Column("bind_reason", mysql.JSON(none_as_null=True), nullable=False),
    *audit_columns(),
    Index("uk_talent_resume_current", "resume_id", "is_deleted", unique=True),
    Index("idx_talent_resume_owner", "talent_id", "is_deleted", "resume_id"),
    **MYSQL_TABLE_OPTIONS,
)
