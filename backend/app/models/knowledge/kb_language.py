"""实体映射，语言知识库。"""

from sqlalchemy import CheckConstraint, Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import (
    aliases_column,
    catalog_revision_column,
    concept_code_check,
    metadata,
    origin_column,
    state_column,
)

kb_language = Table(
    "kb_language",
    metadata,
    primary_id(comment="主键"),
    Column(
        "concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        nullable=False,
        comment="标准概念编码",
    ),
    Column("concept_name", mysql.VARCHAR(192), nullable=False, comment="标准名称"),
    Column("description", mysql.VARCHAR(512), comment="语种、方言或地区检索称谓说明"),
    aliases_column(),
    Column("language_tag", mysql.VARCHAR(16), nullable=False, comment="大语种、小语种、方言或标准语"),
    Column("lookup_only", mysql.TINYINT(unsigned=True), nullable=False,
           server_default=text("0"), comment="仅作地区称谓检索"),
    origin_column(),
    Column(
        "parent_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        comment="上级概念编码",
    ),
    state_column(),
    concept_code_check("language"),
    CheckConstraint("language_tag IN ('大语种', '小语种', '方言', '标准语')", name="ck_kb_language_tag"),
    CheckConstraint("lookup_only IN (0, 1) AND (lookup_only = 0 OR language_tag = '方言')",
                    name="ck_kb_language_lookup"),
    *audit_columns(),
    catalog_revision_column(),
    comment="语言知识库",
    **MYSQL_TABLE_OPTIONS,
)
Index("idx_kb_language_revision", kb_language.c.catalog_revision)
Index("uk_kb_language_code", kb_language.c.concept_code, unique=True)
Index("idx_kb_language_name", kb_language.c.concept_name, kb_language.c.is_deleted)
Index("idx_kb_language_parent", kb_language.c.parent_code, kb_language.c.is_deleted)
