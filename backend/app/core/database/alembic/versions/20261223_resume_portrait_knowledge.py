"""Freeze the knowledge used by each applied résumé profile."""

from alembic import op
from sqlalchemy import Column
from sqlalchemy.dialects.mysql import JSON

revision = "20261223_resume_knowledge"
down_revision = "20261222_portrait_source_facts"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column(
        "resume",
        Column(
            "portrait_knowledge_snapshot",
            JSON(none_as_null=True),
            comment="简历档案确认入库时冻结的画像词库依据",
        ),
    )


def downgrade() -> None:
    op.drop_column("resume", "portrait_knowledge_snapshot")
