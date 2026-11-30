"""Create the reviewed MySQL schema for a new application database."""

from pathlib import Path
import re

from alembic import context, op
from sqlalchemy import DDL, inspect


revision = "20261130_schema_baseline"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    sql = Path(__file__).with_suffix(".sql").read_text(encoding="utf-8")
    # The frozen DDL marks the end of each CREATE TABLE with a trailing semicolon.
    statements = [statement.strip() for statement in re.split(r";[ \t]*$", sql, flags=re.M) if statement.strip()]

    if not context.is_offline_mode():
        table_names = set(re.findall(r"^CREATE TABLE (\w+) \(", sql, flags=re.M))
        inspector = inspect(op.get_bind())
        existing = table_names.intersection(inspector.get_table_names() + inspector.get_view_names())
        if existing:
            names = ", ".join(sorted(existing))
            raise RuntimeError(
                f"The schema baseline requires a new application database. Existing objects: {names}. "
                "For an existing database, verify it matches the baseline before stamping the revision."
            )

    for statement in statements:
        op.execute(DDL(statement.replace("%", "%%")))


def downgrade() -> None:
    raise RuntimeError("The schema baseline has no previous schema to restore.")
