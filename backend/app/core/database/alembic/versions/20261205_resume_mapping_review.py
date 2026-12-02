"""Create résumé dictionary mapping occurrences and review history."""

from alembic import context, op
from app.core.database.alembic.legacy_resume_schema import (
    kb_mapping_catalog_lock,
    resume_mapping_occurrence,
    resume_mapping_review,
)
from sqlalchemy import inspect
from sqlalchemy.schema import CreateIndex, CreateTable

revision = "20261205_resume_mapping_review"
down_revision = "20261204_resume_draft_list"
branch_labels = None
depends_on = None

_TABLES = (resume_mapping_review, resume_mapping_occurrence, kb_mapping_catalog_lock)


def upgrade() -> None:
    inspector = None if context.is_offline_mode() else inspect(op.get_bind())
    for table in _TABLES:
        if inspector is None or not inspector.has_table(table.name):
            op.execute(CreateTable(table))
            existing = {}
        else:
            columns = [item["name"] for item in inspector.get_columns(table.name)]
            if columns != list(table.c.keys()) or inspector.get_pk_constraint(
                table.name
            )["constrained_columns"] != list(table.primary_key.columns.keys()):
                raise RuntimeError(
                    f"Existing review table {table.name} has a different schema."
                )
            existing = {
                index["name"]: index for index in inspector.get_indexes(table.name)
            }
        for index in sorted(table.indexes, key=lambda value: value.name):
            if index.name not in existing:
                op.execute(CreateIndex(index))
            elif (
                existing[index.name]["column_names"],
                bool(existing[index.name]["unique"]),
            ) != (list(index.columns.keys()), bool(index.unique)):
                raise RuntimeError(
                    f"Existing review index {index.name} has a different schema."
                )


def downgrade() -> None:
    for table in reversed(_TABLES):
        op.drop_table(table.name)
