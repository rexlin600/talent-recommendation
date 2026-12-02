"""Keep age explicitly stated in the original résumé."""

from alembic import context, op
from sqlalchemy import Column, inspect
from sqlalchemy.dialects.mysql import TINYINT

revision = "20261206_resume_reported_age"
down_revision = "20261205_resume_mapping_review"
branch_labels = None
depends_on = None


def upgrade() -> None:
    expected = TINYINT(unsigned=True)
    if not context.is_offline_mode():
        inspector = inspect(op.get_bind())
        for column in inspector.get_columns("resume_basic"):
            if column["name"] == "reported_age":
                if not column["nullable"] or column["type"].compile(
                    dialect=inspector.bind.dialect
                ) != expected.compile(dialect=inspector.bind.dialect):
                    raise RuntimeError(
                        "resume_basic.reported_age differs from the age migration"
                    )
                return
    op.add_column(
        "resume_basic",
        Column("reported_age", expected, nullable=True, comment="简历原文披露的年龄"),
    )


def downgrade() -> None:
    op.drop_column("resume_basic", "reported_age")
