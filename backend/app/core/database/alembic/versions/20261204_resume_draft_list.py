"""Store searchable excerpts of resumés awaiting confirmation."""

from alembic import context, op
from app.core.database.alembic.legacy_resume_schema import resume_draft_list_projection
from sqlalchemy import inspect
from sqlalchemy.schema import CreateTable

revision = "20261204_resume_draft_list"
down_revision = "20261203_resume_profile"
branch_labels = None
depends_on = None


def upgrade() -> None:
    table = resume_draft_list_projection
    inspector = None if context.is_offline_mode() else inspect(op.get_bind())
    if inspector is not None and inspector.has_table(table.name):
        columns = inspector.get_columns(table.name)
        actual = [
            (
                column["name"],
                column["type"].compile(dialect=inspector.bind.dialect),
                column["nullable"],
            )
            for column in columns
        ]
        expected = [
            (
                column.name,
                column.type.compile(dialect=inspector.bind.dialect),
                column.nullable,
            )
            for column in table.columns
        ]
        if actual != expected or inspector.get_pk_constraint(table.name)[
            "constrained_columns"
        ] != ["version_id"]:
            raise RuntimeError(
                f"Existing workflow table {table.name} has a different schema."
            )
        return
    op.execute(CreateTable(table))


def downgrade() -> None:
    op.drop_table(resume_draft_list_projection.name)
