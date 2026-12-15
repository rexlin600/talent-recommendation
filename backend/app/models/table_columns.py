"""Shared MySQL column declarations for table mappings."""

from sqlalchemy import Column, text
from sqlalchemy.dialects import mysql

MYSQL_TABLE_OPTIONS = {
    "mysql_engine": "InnoDB",
    "mysql_charset": "utf8mb4",
    "mysql_collate": "utf8mb4_0900_ai_ci",
}


def primary_id(*, comment="记录主键"):
    return Column(
        "id", mysql.BIGINT(), primary_key=True, autoincrement=True, comment=comment
    )


def created_by_column(*, server_default=None, comment="创建人标识"):
    return Column(
        "created_by",
        mysql.VARCHAR(64),
        nullable=False,
        server_default=server_default,
        comment=comment,
    )


def created_at_column(*, comment="创建时间"):
    return Column(
        "created_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3)"),
        comment=comment,
    )


def updated_at_column(*, comment="最后修改时间"):
    return Column(
        "updated_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)"),
        comment=comment,
    )


def audit_columns():
    return (
        created_by_column(server_default="9527"),
        created_at_column(),
        Column(
            "updated_by",
            mysql.VARCHAR(64),
            nullable=False,
            server_default="9527",
            comment="最后修改人标识",
        ),
        updated_at_column(),
        Column(
            "is_deleted",
            mysql.BIGINT(unsigned=True),
            nullable=False,
            server_default=text("0"),
            comment="逻辑删除标记，0 表示有效，删除后为原记录主键",
        ),
    )


def state_column(name, *, comment=None):
    return Column(
        name,
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment=comment,
    )
