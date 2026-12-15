"""Shared metadata and column helpers for knowledge tables."""

from sqlalchemy import CheckConstraint, Column, MetaData, text
from sqlalchemy.dialects import mysql

from app.common.util.knowledge_code import code_pattern

metadata = MetaData()


def concept_code_check(catalog: str) -> CheckConstraint:
    column = "major_code" if catalog == "major" else "concept_code"
    return CheckConstraint(
        f"REGEXP_LIKE({column}, '{code_pattern(catalog)}', 'c')",
        name=f"ck_kb_{catalog}_code",
    ).ddl_if(dialect="mysql")


def _ascii(length):
    return mysql.VARCHAR(length, charset="ascii", collation="ascii_bin")


def aliases_column() -> Column:
    return Column("aliases", mysql.JSON(none_as_null=True), comment="别名")


def origin_column() -> Column:
    return Column(
        "origin",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("4"),
        comment="词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工",
    )


def standard_code_column() -> Column:
    return Column(
        "standard_code",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        comment="同库等价组的标准引用，保留原编码",
    )


def relation_rules_column() -> Column:
    return Column(
        "relation_rules",
        mysql.JSON(none_as_null=True),
        comment="特殊关系的方向、来源、使用限制及停用覆盖",
    )


def catalog_revision_column() -> Column:
    return Column(
        "catalog_revision",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="本目录最近一次生效变更的修订号，初始词条为 0",
    )


def state_column() -> Column:
    return Column(
        "state",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="状态 1 启用、2 停用",
    )


def related_json_column() -> Column:
    return Column(
        "related_json",
        mysql.JSON(none_as_null=True),
        comment="同类关联引用，仅用于召回",
    )
