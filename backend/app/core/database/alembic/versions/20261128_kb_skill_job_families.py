"""Add job family applicability and origin to the skill dictionary.

Revision ID: 20261128_kb_skill_job_families
Revises: 20261127_audit_defaults
Create Date: 2026-11-28
"""

from alembic import op

revision = "20261128_kb_skill_job_families"
down_revision = "20261127_audit_defaults"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute(
        "ALTER TABLE `kb_skill` "
        "ADD COLUMN `job_families_json` JSON NULL "
        "COMMENT '适用职能序列名称数组，为空表示通用' "
        "AFTER `evidence_rules_json`, "
        "ADD COLUMN `origin` VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL "
        "DEFAULT 'MANUAL' COMMENT '词条来源：STANDARD 公开标准, LLM_GEN 模型生成, MINED 数据抽取, MANUAL 人工' "
        "AFTER `job_families_json`, "
        "ADD CONSTRAINT `ck_kb_skill_job_families` "
        "CHECK (`job_families_json` IS NULL OR JSON_TYPE(`job_families_json`) = 'ARRAY')"
    )


def downgrade() -> None:
    op.execute(
        "ALTER TABLE `kb_skill` "
        "DROP CHECK `ck_kb_skill_job_families`, "
        "DROP COLUMN `origin`, "
        "DROP COLUMN `job_families_json`"
    )
