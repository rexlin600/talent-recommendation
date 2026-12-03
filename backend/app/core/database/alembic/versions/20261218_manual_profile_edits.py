"""Remember which résumé facts an editor intentionally cleared."""

from alembic import op
from sqlalchemy import Column, inspect
from sqlalchemy.dialects import mysql

revision = "20261218_manual_profile_edits"
down_revision = "20261217_entity_listings"
branch_labels = None
depends_on = None


def _columns():
    return {c["name"] for c in inspect(op.get_bind()).get_columns("resume")}


def upgrade():
    existing = _columns()
    if "manual_profile_protection" not in existing:
        op.add_column(
            "resume",
            Column(
                "manual_profile_protection",
                mysql.JSON(none_as_null=True),
                nullable=True,
                comment="人工清空字段与删除明细的回补保护",
            ),
        )
    if "backfill_review_task_id" not in existing:
        op.add_column(
            "resume",
            Column(
                "backfill_review_task_id",
                mysql.BIGINT(),
                comment="待复核的回补解析任务",
            ),
        )


def downgrade():
    existing = _columns()
    for name in ("backfill_review_task_id", "manual_profile_protection"):
        if name in existing:
            op.drop_column("resume", name)
