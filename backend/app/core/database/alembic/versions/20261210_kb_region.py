"""Create the administrative division knowledge base."""

from alembic import context, op
from sqlalchemy import DDL, inspect

revision = "20261210_kb_region"
down_revision = "20261209_credential_fields"
branch_labels = None
depends_on = None

# Kept identical to the definition in docs/schema/5. schema_kb.sql.
_CREATE = DDL(
    """\
CREATE TABLE kb_region (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  region_code CHAR(6) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '行政区划代码',
  region_name VARCHAR(192) NOT NULL COMMENT '行政区划标准名称',
  aliases JSON NULL COMMENT '别名',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  parent_code CHAR(6) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '上级行政区划代码',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '区划层级 1 省级、2 地级、3 县级',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_region_code (region_code),
  KEY idx_kb_region_name (region_name, is_deleted),
  KEY idx_kb_region_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_region_code_format CHECK (REGEXP_LIKE(region_code, '^[0-9]{6}$', 'c')),
  CONSTRAINT ck_kb_region_level CHECK (
    (level_no = 1 AND parent_code IS NULL AND RIGHT(region_code, 4) = '0000') OR
    (level_no = 2 AND parent_code IS NOT NULL AND parent_code <> region_code AND RIGHT(region_code, 2) = '00') OR
    (level_no = 3 AND parent_code IS NOT NULL AND parent_code <> region_code AND RIGHT(region_code, 2) <> '00')
  ),
  CONSTRAINT ck_kb_region_parent CHECK (
    parent_code IS NULL OR
    parent_code = CONCAT(LEFT(region_code, 2), '0000') OR
    parent_code = CONCAT(LEFT(region_code, 4), '00')
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='地区知识库'
"""
)

_COLUMNS = (
    ("id", "BIGINT", False),
    ("region_code", "CHAR(6) CHARACTER SET ascii COLLATE ascii_bin", False),
    ("region_name", "VARCHAR(192)", False),
    ("aliases", "JSON", True),
    ("origin", "TINYINT UNSIGNED", False),
    ("parent_code", "CHAR(6) CHARACTER SET ascii COLLATE ascii_bin", True),
    ("level_no", "TINYINT UNSIGNED", False),
    ("state", "TINYINT UNSIGNED", False),
    ("created_by", "VARCHAR(64)", False),
    ("created_at", "DATETIME(3)", False),
    ("updated_by", "VARCHAR(64)", False),
    ("updated_at", "DATETIME(3)", False),
    ("is_deleted", "BIGINT UNSIGNED", False),
)


def upgrade() -> None:
    inspector = None if context.is_offline_mode() else inspect(op.get_bind())
    if inspector is not None and inspector.has_table("kb_region"):
        columns = inspector.get_columns("kb_region")
        actual = [
            (column["name"], column["type"].compile(dialect=inspector.bind.dialect), column["nullable"])
            for column in columns
        ]
        if actual != list(_COLUMNS) or inspector.get_pk_constraint("kb_region")[
            "constrained_columns"
        ] != ["id"]:
            raise RuntimeError("Existing knowledge base table kb_region has a different schema.")
        return
    op.execute(_CREATE)


def downgrade() -> None:
    op.drop_table("kb_region")
