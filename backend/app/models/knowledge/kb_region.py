"""实体映射，地区知识库。"""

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

kb_region = Table(
    "kb_region",
    metadata,
    primary_id(comment="主键"),
    Column(
        "region_code",
        mysql.CHAR(6, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="行政区划代码",
    ),
    Column(
        "region_name", mysql.VARCHAR(192), nullable=False, comment="行政区划标准名称"
    ),
    aliases_column(),
    origin_column(),
    Column(
        "parent_code",
        mysql.CHAR(6, charset="ascii", collation="ascii_bin"),
        comment="上级行政区划代码",
    ),
    Column(
        "level_no",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="区划层级 1 省级、2 地级、3 县级",
    ),
    state_column(),
    *audit_columns(),
    standard_code_column(),
    related_json_column(),
    relation_rules_column(),
    catalog_revision_column(),
    comment="地区知识库",
    **MYSQL_TABLE_OPTIONS,
)
Index("idx_kb_region_revision", kb_region.c.catalog_revision)
Index("uk_kb_region_code", kb_region.c.region_code, unique=True)
Index("idx_kb_region_name", kb_region.c.region_name, kb_region.c.is_deleted)
Index("idx_kb_region_parent", kb_region.c.parent_code, kb_region.c.is_deleted)
