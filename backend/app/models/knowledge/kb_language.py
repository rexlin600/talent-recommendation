"""实体映射，语言知识库。"""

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

kb_language = Table(
    "kb_language",
    metadata,
    primary_id(comment="主键"),
    Column(
        "concept_code",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        nullable=False,
        comment="标准概念编码",
    ),
    Column("concept_name", mysql.VARCHAR(192), nullable=False, comment="标准名称"),
    aliases_column(),
    Column("language_kind", mysql.VARCHAR(32), comment="语种或方言类别"),
    origin_column(),
    Column(
        "parent_code",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        comment="上级概念编码",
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
    comment="语言知识库",
    **MYSQL_TABLE_OPTIONS,
)
Index("idx_kb_language_revision", kb_language.c.catalog_revision)
Index("uk_kb_language_code", kb_language.c.concept_code, unique=True)
Index("idx_kb_language_name", kb_language.c.concept_name, kb_language.c.is_deleted)
Index("idx_kb_language_parent", kb_language.c.parent_code, kb_language.c.is_deleted)
