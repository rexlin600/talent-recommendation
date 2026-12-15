"""Shared metadata and column helpers for job tables."""

from sqlalchemy import Column, MetaData, Table
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

baseline_metadata = MetaData()


def _table(name, *columns, comment):
    return Table(
        name,
        baseline_metadata,
        primary_id(),
        *columns,
        *audit_columns(),
        **MYSQL_TABLE_OPTIONS,
        comment=comment,
    )


def _ascii(length):
    return mysql.VARCHAR(length, charset="ascii", collation="ascii_bin")


def _job_id():
    return Column("job_id", mysql.BIGINT(), nullable=False, comment="所属岗位 ID")
