"""Add resume intake, archive versions, export manifests and cloud cleanup."""

from alembic import context, op
from app.core.database.alembic.legacy_resume_schema import (
    resume_archive,
    resume_archive_version,
    resume_cloud_file,
    resume_export,
    resume_export_item,
    resume_ingest_batch,
    resume_ingest_item,
    resume_operation_log,
)
from sqlalchemy import inspect
from sqlalchemy.schema import CreateIndex, CreateTable

revision = "20261201_resume_management"
down_revision = "20261130_schema_baseline"
branch_labels = None
depends_on = None

WORKFLOW_TABLES = (
    resume_ingest_batch,
    resume_ingest_item,
    resume_archive,
    resume_archive_version,
    resume_operation_log,
    resume_export,
    resume_export_item,
    resume_cloud_file,
)


def upgrade() -> None:
    inspector = None if context.is_offline_mode() else inspect(op.get_bind())
    for table in WORKFLOW_TABLES:
        existing_indexes = {}
        if inspector is not None and inspector.has_table(table.name):
            # MySQL commits DDL separately. A retry may find part of this migration.
            current = inspector.get_columns(table.name)
            expected = [
                (
                    column.name,
                    _type_name(column.type, inspector.bind.dialect),
                    column.nullable,
                )
                for column in table.columns
            ]
            actual = [
                (
                    column["name"],
                    _type_name(column["type"], inspector.bind.dialect),
                    column["nullable"],
                )
                for column in current
            ]
            primary = inspector.get_pk_constraint(table.name)["constrained_columns"]
            if actual != expected or primary != list(table.primary_key.columns.keys()):
                raise RuntimeError(
                    f"Existing workflow table {table.name} has a different schema."
                )
            existing_indexes = {
                index["name"]: index for index in inspector.get_indexes(table.name)
            }
        else:
            op.execute(CreateTable(table))
        for index in sorted(table.indexes, key=lambda item: item.name or ""):
            saved = existing_indexes.get(index.name)
            if saved is None:
                op.execute(CreateIndex(index))
            elif (saved["column_names"], bool(saved["unique"])) != (
                list(index.columns.keys()),
                bool(index.unique),
            ):
                raise RuntimeError(
                    f"Existing workflow index {index.name} has a different definition."
                )


def _type_name(sql_type, dialect) -> str:
    name = (
        sql_type.compile(dialect=dialect).upper().replace(" CHARACTER SET UTF8MB4", "")
    )
    return {
        "BOOL": "TINYINT(1)",
        "BOOLEAN": "TINYINT(1)",
        "INTEGER": "INT",
        "INTEGER UNSIGNED": "INT UNSIGNED",
    }.get(name, name)


def downgrade() -> None:
    for table in reversed(WORKFLOW_TABLES):
        op.drop_table(table.name)
