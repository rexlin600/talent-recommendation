"""Persist recommendation windows and transactional search invalidation."""

from pathlib import Path

from alembic import op
from sqlalchemy import Column, inspect
from sqlalchemy.dialects.mysql import VARCHAR

revision = "20261226_recommendation_windows"
down_revision = "20261225_talent_profile_signals"
branch_labels = None
depends_on = None


def upgrade() -> None:
    ddl = Path(__file__).with_suffix(".sql").read_text(encoding="utf-8")
    for statement in ddl.split(";"):
        if statement.strip():
            op.execute(statement)
    if "experience_group" not in {
        column["name"]
        for column in inspect(op.get_bind()).get_columns("job_requirement")
    }:
        op.add_column(
            "job_requirement",
            Column(
                "experience_group",
                VARCHAR(64, charset="ascii", collation="ascii_bin"),
                comment="同组要求须在同一经历内成立",
            ),
        )
    op.execute("""
        INSERT IGNORE INTO sys_talent_search_refresh (talent_id)
        SELECT id FROM talent WHERE is_deleted = 0
    """)


def downgrade() -> None:
    raise RuntimeError(
        "推荐窗口和检索投影队列包含版本与发布状态，请从升级前的备份恢复。"
    )
