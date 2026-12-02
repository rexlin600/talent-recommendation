"""Drop the row-lock bucket table now that MySQL named locks serialize matching."""

from alembic import op
from sqlalchemy import Column, inspect
from sqlalchemy.dialects import mysql

revision = "20261215_remove_identity_lock"
down_revision = "20261214_talent_construction"
branch_labels = None
depends_on = None


def upgrade() -> None:
    if inspect(op.get_bind()).has_table("talent_identity_lock"):
        op.drop_table("talent_identity_lock")


def downgrade() -> None:
    op.create_table(
        "talent_identity_lock",
        Column(
            "bucket",
            mysql.TINYINT(unsigned=True),
            primary_key=True,
            autoincrement=False,
        ),
        mysql_engine="InnoDB",
        mysql_charset="utf8mb4",
        mysql_collate="utf8mb4_0900_ai_ci",
        comment="联系方式指纹事务锁桶",
    )
