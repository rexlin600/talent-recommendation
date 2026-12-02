"""Store language ability dimensions and explicitly disclosed award expiry dates."""

from alembic import op
from sqlalchemy import Column, Date, String, inspect

revision = "20261209_credential_fields"
down_revision = "20261208_workflow_table_comments"
branch_labels = None
depends_on = None


def upgrade() -> None:
    inspector = inspect(op.get_bind())
    additions = (
        ("resume_language", Column("ability_name", String(64), comment="原文标注的语言能力维度")),
        ("resume_award", Column("valid_until", Date(), comment="原文标注的奖项有效期截止日期")),
    )
    for table, column in additions:
        if not any(existing["name"] == column.name for existing in inspector.get_columns(table)):
            op.add_column(table, column)


def downgrade() -> None:
    op.drop_column("resume_award", "valid_until")
    op.drop_column("resume_language", "ability_name")
