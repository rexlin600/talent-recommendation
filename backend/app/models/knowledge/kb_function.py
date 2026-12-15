"""实体映射，职能知识库。"""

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
    state_column,
)

kb_function = Table(
    "kb_function",
    metadata,
    primary_id(comment="主键"),
    Column(
        "concept_code",
        mysql.CHAR(8, collation="utf8mb4_bin"),
        nullable=False,
        comment="职能编码",
    ),
    Column("concept_name", mysql.VARCHAR(192), nullable=False, comment="标准名称"),
    aliases_column(),
    origin_column(),
    Column(
        "parent_code", mysql.CHAR(8, collation="utf8mb4_bin"), comment="上级概念编码"
    ),
    Column(
        "standard_code", mysql.CHAR(8, collation="utf8mb4_bin"), comment="归一职能编码"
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
    related_json_column(),
    relation_rules_column(),
    catalog_revision_column(),
    comment="职能知识库",
    **MYSQL_TABLE_OPTIONS,
)
Index("idx_kb_function_revision", kb_function.c.catalog_revision)
Index("uk_kb_function_code", kb_function.c.concept_code, unique=True)
Index("idx_kb_function_name", kb_function.c.concept_name, kb_function.c.is_deleted)
Index("idx_kb_function_parent", kb_function.c.parent_code, kb_function.c.is_deleted)
Index("idx_kb_function_standard", kb_function.c.standard_code, kb_function.c.is_deleted)
