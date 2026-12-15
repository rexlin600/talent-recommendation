"""实体映射，技能知识库。"""

from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import (
    aliases_column,
    catalog_revision_column,
    metadata,
    origin_column,
    relation_rules_column,
    standard_code_column,
)

kb_skill = Table(
    "kb_skill",
    metadata,
    primary_id(comment="主键"),
    Column(
        "concept_code",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        nullable=False,
        comment="标准概念编码",
    ),
    Column("concept_name", mysql.VARCHAR(192), nullable=False, comment="标准名称"),
    Column("description", mysql.VARCHAR(512), comment="概念释义"),
    Column("review_note", mysql.VARCHAR(256), comment="审核结论或待人工原因"),
    aliases_column(),
    Column(
        "skill_kind",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="技能子类：SKILL 专业技能、TOOL 工具、METHOD 方法、EXPERIENCE 经历能力、CONDITION 条件术语",
    ),
    Column("implies_json", mysql.JSON(none_as_null=True), comment="蕴含概念编码"),
    Column("related_json", mysql.JSON(none_as_null=True), comment="相关概念编码"),
    origin_column(),
    Column("popularity", mysql.TINYINT(unsigned=True), comment="常见度"),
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
    Column(
        "state",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="状态 1 启用、2 停用、3 待审核",
    ),
    *audit_columns(),
    standard_code_column(),
    relation_rules_column(),
    catalog_revision_column(),
    comment="技能知识库",
    **MYSQL_TABLE_OPTIONS,
)
Index("idx_kb_skill_revision", kb_skill.c.catalog_revision)
Index("uk_kb_skill_code", kb_skill.c.concept_code, unique=True)
Index("uk_kb_skill_name", kb_skill.c.concept_name, kb_skill.c.is_deleted, unique=True)
Index("idx_kb_skill_parent", kb_skill.c.parent_code, kb_skill.c.is_deleted)
Index("idx_kb_skill_state", kb_skill.c.state, kb_skill.c.origin, kb_skill.c.is_deleted)
