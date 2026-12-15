"""实体映射，院校主数据。"""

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

kb_school = Table(
    "kb_school",
    metadata,
    primary_id(comment="主键"),
    Column(
        "school_code",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        nullable=False,
        comment="学校标识码",
    ),
    Column("school_name", mysql.VARCHAR(192), nullable=False, comment="院校标准名称"),
    aliases_column(),
    origin_column(),
    Column(
        "country_code",
        mysql.CHAR(2, charset="ascii", collation="ascii_bin"),
        comment="国家或地区代码",
    ),
    Column(
        "province_code",
        mysql.VARCHAR(12, charset="ascii", collation="ascii_bin"),
        comment="省级行政区划代码",
    ),
    Column(
        "city_code",
        mysql.VARCHAR(12, charset="ascii", collation="ascii_bin"),
        comment="城市行政区划代码",
    ),
    Column("school_category", mysql.VARCHAR(32), comment="院校类别"),
    Column("school_level", mysql.VARCHAR(32), comment="院校办学层次"),
    Column(
        "is_985",
        mysql.TINYINT(unsigned=True),
        comment="是否 985 院校 0 否、1 是、NULL 未知或不适用",
    ),
    Column(
        "is_211",
        mysql.TINYINT(unsigned=True),
        comment="是否 211 院校 0 否、1 是、NULL 未知或不适用",
    ),
    Column(
        "is_double",
        mysql.TINYINT(unsigned=True),
        comment="是否双一流建设高校 0 否、1 是、NULL 未知或不适用",
    ),
    Column("qs_rank", mysql.VARCHAR(16), comment="QS 世界大学排名，等号前缀表示并列"),
    Column("qs_year", mysql.SMALLINT(unsigned=True), comment="QS 世界大学排名年度"),
    state_column(),
    *audit_columns(),
    standard_code_column(),
    related_json_column(),
    relation_rules_column(),
    catalog_revision_column(),
    comment="院校主数据",
    **MYSQL_TABLE_OPTIONS,
)
Index("idx_kb_school_revision", kb_school.c.catalog_revision)
Index("uk_kb_school_code", kb_school.c.school_code, kb_school.c.is_deleted, unique=True)
Index(
    "idx_kb_school_name",
    kb_school.c.school_name,
    kb_school.c.is_deleted,
    kb_school.c.state,
    kb_school.c.id,
)
Index(
    "idx_kb_school_filter",
    kb_school.c.province_code,
    kb_school.c.school_level,
    kb_school.c.is_deleted,
)
