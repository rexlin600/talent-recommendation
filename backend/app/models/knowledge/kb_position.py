"""实体映射，职位知识库。"""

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

kb_position = Table(
    "kb_position",
    metadata,
    primary_id(comment="主键"),
    Column(
        "concept_code",
        mysql.CHAR(8, collation="utf8mb4_bin"),
        nullable=False,
        comment="标准职位编码",
    ),
    Column(
        "source",
        mysql.TINYINT(unsigned=True),
        comment="招聘渠道编号 10 BOSS 直聘、11 58 同城、12 智联招聘、13 鱼泡直聘、 14 拉勾网、15 猎聘、16 前程无忧、17 赶集网、 18 Job Radar、19 JobResearchHub、20 中华英才网、21 中智招聘网、 22 DAIJOB、23 店长直聘、24 597 直聘、25 中国公共招聘网、 26 国聘、27 高校人才网、28 汇博招聘、29 Indeed、 30 卓博人才网、31 兼职猫、32 就业在线、33 LinkedIn、 34 脉脉、35 MYNAVI、36 南方人才网、37 牛客、 38 国家大学生就业服务平台、39 齐鲁人才网、40 SEEK、41 实习僧、 42 应届生求职网、43 一览英才网、44 智通直聘、NULL 非招聘渠道或未知",
    ),
    Column("concept_name", mysql.VARCHAR(192), nullable=False, comment="标准名称"),
    aliases_column(),
    Column(
        "industry_json",
        mysql.JSON(none_as_null=True),
        nullable=False,
        comment="适用行业编码",
    ),
    origin_column(),
    Column(
        "parent_code", mysql.CHAR(8, collation="utf8mb4_bin"), comment="上级职位编码"
    ),
    Column(
        "standard_code", mysql.CHAR(8, collation="utf8mb4_bin"), comment="归一职位编码"
    ),
    Column(
        "level_no",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="职位层级 1 职位族、2 具体职位",
    ),
    state_column(),
    *audit_columns(),
    related_json_column(),
    Column("function_json", mysql.JSON(none_as_null=True), comment="岗位适用职能编码"),
    relation_rules_column(),
    catalog_revision_column(),
    comment="职位知识库",
    **MYSQL_TABLE_OPTIONS,
)
Index("idx_kb_position_revision", kb_position.c.catalog_revision)
Index("uk_kb_position_code", kb_position.c.concept_code, unique=True)
Index("idx_kb_position_name", kb_position.c.concept_name, kb_position.c.is_deleted)
Index("idx_kb_position_parent", kb_position.c.parent_code, kb_position.c.is_deleted)
Index("idx_kb_position_standard", kb_position.c.standard_code, kb_position.c.is_deleted)
