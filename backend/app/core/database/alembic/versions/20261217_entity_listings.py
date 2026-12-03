"""Tie dated third-party listings to specific knowledge-base entities."""

from alembic import op
from sqlalchemy import DDL

revision = "20261217_entity_listings"
down_revision = "20261216_profile_versions"
branch_labels = None
depends_on = None

_CREATE = """
CREATE TABLE IF NOT EXISTS kb_entity_listing (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  catalog VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'school 或 company',
  entity_id BIGINT NOT NULL COMMENT '对应院校或企业的精确实体 ID',
  listing_key VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '具名榜单代码',
  listing_name VARCHAR(128) NOT NULL COMMENT '发布机构使用的榜单名',
  edition_year SMALLINT UNSIGNED NOT NULL COMMENT '榜单届次',
  rank_no INT UNSIGNED NOT NULL COMMENT '该届次确切名次',
  is_tied TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否并列名次',
  source_url VARCHAR(512) NOT NULL COMMENT '发布机构可核验的来源',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 有效',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_entity_listing (catalog, entity_id, listing_key, edition_year, is_deleted),
  CONSTRAINT ck_kb_entity_listing_rank CHECK (rank_no > 0 AND edition_year >= 1900 AND is_tied IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校和企业具名榜单归属及原始来源'
"""


def upgrade():
    op.execute(DDL(_CREATE))


def downgrade():
    op.drop_table("kb_entity_listing")
