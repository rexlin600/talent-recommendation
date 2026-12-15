"""实体映射，公司主数据。"""

from sqlalchemy import Column, Index, Table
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

kb_company = Table(
    "kb_company",
    metadata,
    primary_id(comment="主键"),
    Column(
        "company_code",
        mysql.CHAR(18, charset="ascii", collation="ascii_bin"),
        comment="企业编码",
    ),
    Column("company_name", mysql.VARCHAR(192), nullable=False, comment="公司标准名称"),
    aliases_column(),
    origin_column(),
    Column(
        "unified_code",
        mysql.CHAR(18, charset="ascii", collation="ascii_bin"),
        comment="统一社会信用代码",
    ),
    Column("industry_json", mysql.JSON(none_as_null=True), comment="所属行业编码"),
    Column("main_business", mysql.TEXT(), comment="主营业务"),
    Column(
        "fortune_cn_year", mysql.SMALLINT(unsigned=True), comment="财富中国500强年度"
    ),
    Column(
        "fortune_cn_rank", mysql.SMALLINT(unsigned=True), comment="财富中国500强名次"
    ),
    Column(
        "fortune_global_year",
        mysql.SMALLINT(unsigned=True),
        comment="财富世界500强年度",
    ),
    Column(
        "fortune_global_rank",
        mysql.SMALLINT(unsigned=True),
        comment="财富世界500强名次",
    ),
    state_column(),
    *audit_columns(),
    standard_code_column(),
    related_json_column(),
    relation_rules_column(),
    catalog_revision_column(),
    comment="公司主数据",
    **MYSQL_TABLE_OPTIONS,
)
Index("idx_kb_company_revision", kb_company.c.catalog_revision)
Index(
    "uk_kb_company_code",
    kb_company.c.company_code,
    kb_company.c.is_deleted,
    unique=True,
)
Index(
    "idx_kb_company_name",
    kb_company.c.company_name,
    kb_company.c.is_deleted,
    kb_company.c.state,
    kb_company.c.id,
)
