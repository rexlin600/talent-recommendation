"""实体映射，院校专业知识库。"""

from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import (
    aliases_column,
    catalog_revision_column,
    metadata,
    origin_column,
    related_json_column,
    relation_rules_column,
    standard_code_column,
    state_column,
)

kb_major = Table(
    "kb_major",
    metadata,
    primary_id(comment="主键"),
    Column(
        "major_code",
        mysql.CHAR(8, collation="utf8mb4_bin"),
        nullable=False,
        comment="专业编码",
    ),
    Column("major_name", mysql.VARCHAR(192), nullable=False, comment="专业标准名称"),
    aliases_column(),
    Column("school_json", mysql.JSON(none_as_null=True), comment="开设院校编码"),
    Column("catalog_kind", mysql.VARCHAR(32), comment="教育目录类别"),
    origin_column(),
    Column(
        "parent_code", mysql.CHAR(8, collation="utf8mb4_bin"), comment="上级概念编码"
    ),
    Column(
        "level_no",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="层级",
    ),
    state_column(),
    *audit_columns(),
    standard_code_column(),
    related_json_column(),
    relation_rules_column(),
    catalog_revision_column(),
    comment="院校专业知识库",
    **MYSQL_TABLE_OPTIONS,
)
Index("idx_kb_major_revision", kb_major.c.catalog_revision)
Index("uk_kb_major_code", kb_major.c.major_code, unique=True)
Index("idx_kb_major_name", kb_major.c.major_name, kb_major.c.is_deleted)
Index("idx_kb_major_parent", kb_major.c.parent_code, kb_major.c.is_deleted)
