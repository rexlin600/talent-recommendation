"""Read the supplement label from its accepted source row."""

from alembic import op
from sqlalchemy import Column
from sqlalchemy.dialects.mysql import VARCHAR

revision = "20261228_supplement_source"
down_revision = "20261227_search_channel_state"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.drop_column("talent_profile_supplement", "fact_label")


def downgrade() -> None:
    op.add_column(
        "talent_profile_supplement",
        Column("fact_label", VARCHAR(192), nullable=False, server_default=""),
    )
    op.alter_column(
        "talent_profile_supplement",
        "fact_label",
        existing_type=VARCHAR(192),
        server_default=None,
    )
