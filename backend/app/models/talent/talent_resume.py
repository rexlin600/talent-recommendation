from sqlalchemy import Column, Table
from sqlalchemy.dialects import mysql

from ._metadata import metadata

talent_resume = Table(
    "talent_resume",
    metadata,
    Column("id", mysql.BIGINT(), primary_key=True),
    Column("resume_id", mysql.BIGINT()),
    Column("talent_id", mysql.BIGINT()),
    Column("bind_method", mysql.TINYINT(unsigned=True)),
    Column("bind_reason", mysql.JSON(none_as_null=True)),
    Column("created_by", mysql.VARCHAR(64)),
    Column("updated_by", mysql.VARCHAR(64)),
    Column("is_deleted", mysql.BIGINT(unsigned=True)),
)
