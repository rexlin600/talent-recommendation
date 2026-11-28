"""Slim the knowledge base tables and add review fields to the industry dictionary.

Revision ID: 20261128_kb_slim_fields
Revises: 20261128_kb_skill_job_families
Create Date: 2026-11-28

Each step checks information_schema first, so a database created from the current
DDL is left alone and an interrupted run can be restarted.
"""

import json

import sqlalchemy as sa
from alembic import op

revision = "20261128_kb_slim_fields"
down_revision = "20261128_kb_skill_job_families"
branch_labels = None
depends_on = None

TABLES = (
    "kb_skill",
    "kb_language",
    "kb_position",
    "kb_industry",
    "kb_function",
    "kb_company",
    "kb_school",
    "kb_major",
    "kb_certificate",
)
ALIAS_COMMENT = "别名字符串数组"
ALIAS_OBJECT_COMMENT = "别名对象数组 含 alias_name 和可选 source_ids"
# Restricts the object-to-string conversion to rows that are not converted yet.
ALIAS_OBJECT_ROWS = "JSON_TYPE(JSON_EXTRACT(`aliases_json`, '$[0]')) = 'OBJECT'"
DEFINITION = "`definition` TEXT NULL COMMENT '经核对的概念定义和适用范围'"
PLATFORM_NODE = (
    "`is_platform_taxonomy` TINYINT UNSIGNED NOT NULL DEFAULT 0 "
    "COMMENT '平台目录标识 0 标准或本地词条 1 平台原分类节点'"
)

# table -> removed columns as (name, definition, position), in DDL order.
REMOVED_COLUMNS = {
    "kb_skill": (("definition", DEFINITION, "AFTER `aliases_json`"),),
    "kb_language": (
        ("definition", DEFINITION, "AFTER `aliases_json`"),
        ("region", "`region` VARCHAR(64) NULL COMMENT '有依据的语言或方言适用地区'", "AFTER `language_kind`"),
    ),
    "kb_position": (
        ("definition", DEFINITION, "AFTER `aliases_json`"),
        ("is_platform_taxonomy", PLATFORM_NODE, "AFTER `definition`"),
    ),
    "kb_industry": (
        ("definition", DEFINITION, "AFTER `aliases_json`"),
        (
            "is_platform_taxonomy",
            "`is_platform_taxonomy` TINYINT UNSIGNED NOT NULL DEFAULT 0 "
            "COMMENT '平台目录标识 0 标准或本地词条 1 平台原分类、筛选项或行业标签'",
            "AFTER `definition`",
        ),
    ),
    "kb_function": (
        ("definition", DEFINITION, "AFTER `aliases_json`"),
        ("is_platform_taxonomy", PLATFORM_NODE, "AFTER `definition`"),
    ),
    "kb_company": (
        (
            "country_code",
            "`country_code` CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NULL "
            "COMMENT '登记国家或地区的两位代码'",
            "AFTER `unified_social_credit_code`",
        ),
        (
            "registration_status",
            "`registration_status` VARCHAR(64) NULL COMMENT '登记机关公布的状态 如存续、注销、吊销'",
            "AFTER `registered_city_code`",
        ),
        ("established_on", "`established_on` DATE NULL COMMENT '登记成立日期'", "AFTER `registration_status`"),
        ("business_scope", "`business_scope` TEXT NULL COMMENT '工商登记经营范围原文或可定位摘要'", "AFTER `established_on`"),
        (
            "industry_concept_code",
            "`industry_concept_code` VARCHAR(64) COLLATE utf8mb4_bin NULL "
            "COMMENT '经核对的主行业 引用 kb_industry.concept_code'",
            "AFTER `main_business`",
        ),
        (
            "business_industry_codes",
            "`business_industry_codes` JSON NULL COMMENT '经核对的 kb_industry.concept_code 数组 用于候选召回'",
            "AFTER `industry_concept_code`",
        ),
    ),
    "kb_major": (("definition", DEFINITION, "AFTER `aliases_json`"),),
}
# table -> removed CHECK constraints and indexes as (kind, name, clause that restores it).
REMOVED_OBJECTS = {
    "kb_position": (
        ("CHECK", "ck_kb_position_platform_taxonomy",
         "ADD CONSTRAINT `ck_kb_position_platform_taxonomy` CHECK (`is_platform_taxonomy` IN (0, 1))"),
    ),
    "kb_industry": (
        ("CHECK", "ck_kb_industry_platform_taxonomy",
         "ADD CONSTRAINT `ck_kb_industry_platform_taxonomy` CHECK (`is_platform_taxonomy` IN (0, 1))"),
    ),
    "kb_function": (
        ("CHECK", "ck_kb_function_platform_taxonomy",
         "ADD CONSTRAINT `ck_kb_function_platform_taxonomy` CHECK (`is_platform_taxonomy` IN (0, 1))"),
    ),
    "kb_company": (
        ("CHECK", "ck_kb_company_business_industries",
         "ADD CONSTRAINT `ck_kb_company_business_industries` CHECK ("
         "`business_industry_codes` IS NULL OR JSON_TYPE(`business_industry_codes`) = 'ARRAY')"),
        ("INDEX", "idx_kb_company_industry",
         "ADD INDEX `idx_kb_company_industry` (`industry_concept_code`, `is_deleted`, `state`, `id`)"),
    ),
}
# table -> added columns as (name, definition, position).
ADDED_COLUMNS = {
    "kb_industry": (
        (
            "origin",
            "`origin` VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'MANUAL' "
            "COMMENT '词条来源 公开标准-STANDARD AI生成-LLM_GEN 数据提取-MINED 人工-MANUAL'",
            "AFTER `aliases`",
        ),
        ("review_status", "`review_status` TINYINT UNSIGNED NOT NULL DEFAULT 0 "
         "COMMENT '0 待审 1 通过 2 驳回'", "AFTER `state`"),
    ),
}


def _alter(table: str, clauses: list[str]) -> None:
    op.execute("ALTER TABLE `%s` %s" % (table, ", ".join(clauses)))


def _require_schema() -> None:
    # Without a default database the lookups below match nothing and every step is skipped.
    if op.get_bind().execute(sa.text("SELECT DATABASE()")).scalar() is None:
        raise RuntimeError("The Alembic connection has no default database")


def _column_names(table: str) -> set[str]:
    rows = op.get_bind().execute(sa.text(
        "SELECT COLUMN_NAME FROM information_schema.COLUMNS "
        "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = :table"
    ), {"table": table})
    return {row[0] for row in rows}


def _object_names(table: str) -> set[str]:
    """CHECK constraints and indexes currently defined on the table."""
    bind = op.get_bind()
    scope = "TABLE_SCHEMA = DATABASE() AND TABLE_NAME = :table"
    checks = bind.execute(sa.text(
        "SELECT CONSTRAINT_NAME FROM information_schema.TABLE_CONSTRAINTS "
        "WHERE " + scope + " AND CONSTRAINT_TYPE = 'CHECK'"
    ), {"table": table})
    indexes = bind.execute(sa.text(
        "SELECT DISTINCT INDEX_NAME FROM information_schema.STATISTICS WHERE " + scope
    ), {"table": table})
    return {row[0] for row in checks} | {row[0] for row in indexes}


def _restore_alias_objects(table: str) -> None:
    bind = op.get_bind()
    rows = bind.execute(sa.text(
        "SELECT `id`, `aliases_json` FROM `" + table + "` WHERE `aliases_json` IS NOT NULL"
    )).fetchall()
    updates = []
    for row_id, value in rows:
        names = json.loads(value)
        if names and all(isinstance(name, str) for name in names):
            updates.append({
                "id": row_id,
                "aliases": json.dumps([{"alias_name": name} for name in names], ensure_ascii=False),
            })
    for start in range(0, len(updates), 1000):
        bind.execute(
            sa.text("UPDATE `" + table + "` SET `aliases_json` = :aliases WHERE `id` = :id"),
            updates[start:start + 1000],
        )


def upgrade() -> None:
    _require_schema()
    for table in TABLES:
        removed = REMOVED_COLUMNS.get(table, ())
        columns = _column_names(table)
        if not columns:
            continue
        objects = _object_names(table)
        alias_check = "ck_" + table + "_aliases"
        rename = "aliases_json" in columns

        # A constraint must go before the column it references is renamed or dropped.
        head = ["DROP CHECK `" + alias_check + "`"] if rename and alias_check in objects else []
        head += ["DROP " + kind + " `" + name + "`"
                 for kind, name, _ in REMOVED_OBJECTS.get(table, ()) if name in objects]
        if head:
            _alter(table, head)

        # Convert in place before the rename. The guard keeps a repeated run from emptying aliases.
        if rename:
            op.execute(
                "UPDATE `" + table + "` SET `aliases_json` = JSON_EXTRACT(`aliases_json`, '$[*].alias_name') "
                "WHERE `aliases_json` IS NOT NULL AND " + ALIAS_OBJECT_ROWS
            )

        body = ["CHANGE COLUMN `aliases_json` `aliases` JSON NULL COMMENT '" + ALIAS_COMMENT + "'"] if rename else []
        body += ["DROP COLUMN `" + name + "`" for name, _, _ in removed if name in columns]
        if body:
            _alter(table, body)

        if (rename or "aliases" in columns) and (rename or alias_check not in objects):
            _alter(table, ["ADD CONSTRAINT `" + alias_check + "` CHECK ("
                           "`aliases` IS NULL OR JSON_TYPE(`aliases`) = 'ARRAY')"])
        added = ["ADD COLUMN " + definition + " " + position
                 for name, definition, position in ADDED_COLUMNS.get(table, ()) if name not in columns]
        if added:
            _alter(table, added)


def downgrade() -> None:
    # Restores the structure only. Values of dropped columns, the source_ids of each
    # alias and the industry review fields cannot be recovered.
    _require_schema()
    for table in TABLES:
        removed = REMOVED_COLUMNS.get(table, ())
        columns = _column_names(table)
        if not columns:
            continue
        objects = _object_names(table)
        alias_check = "ck_" + table + "_aliases"
        rename = "aliases" in columns

        head = ["DROP CHECK `" + alias_check + "`"] if rename and alias_check in objects else []
        head += ["DROP COLUMN `" + name + "`"
                 for name, _, _ in ADDED_COLUMNS.get(table, ()) if name in columns]
        if head:
            _alter(table, head)
        if rename:
            _alter(table, ["CHANGE COLUMN `aliases` `aliases_json` JSON NULL COMMENT '" + ALIAS_OBJECT_COMMENT + "'"])
            _restore_alias_objects(table)

        # One statement per column so the column named by AFTER already exists.
        for name, definition, position in removed:
            if name not in columns:
                _alter(table, ["ADD COLUMN " + definition + " " + position])

        tail = [restore for _, name, restore in REMOVED_OBJECTS.get(table, ()) if name not in objects]
        if rename:
            tail.append("ADD CONSTRAINT `" + alias_check + "` CHECK ("
                        "`aliases_json` IS NULL OR JSON_TYPE(`aliases_json`) = 'ARRAY')")
        if tail:
            _alter(table, tail)
