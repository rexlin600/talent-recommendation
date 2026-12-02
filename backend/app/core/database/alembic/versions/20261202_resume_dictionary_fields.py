"""Persist verified position, industry and function dictionary references."""

from alembic import context, op
from sqlalchemy import Column, inspect
from sqlalchemy.dialects.mysql import CHAR, VARCHAR

revision = "20261202_resume_dictionary"
down_revision = "20261201_resume_management"
branch_labels = None
depends_on = None

_INTENT = (
    "expected_position_concept_code",
    "expected_industry_concept_code",
    "expected_function",
    "expected_function_concept_code",
)
_EXPERIENCE = (
    "position_concept_code",
    "industry_concept_code",
    "function_name",
    "function_concept_code",
)
_FIELDS = {
    "resume_intent": _INTENT,
    "resume_work_experience": _EXPERIENCE,
    "resume_project_experience": _EXPERIENCE,
}


def upgrade() -> None:
    inspector = None if context.is_offline_mode() else inspect(op.get_bind())
    for table, fields in _FIELDS.items():
        existing = (
            {item["name"]: item for item in inspector.get_columns(table)}
            if inspector
            else {}
        )
        for name in fields:
            kind = (
                CHAR(8, collation="utf8mb4_bin")
                if name.endswith("_code")
                else VARCHAR(128)
            )
            if name not in existing:
                op.add_column(table, Column(name, kind, nullable=True))
            elif not existing[name]["nullable"] or (
                type(existing[name]["type"]) is not type(kind)
                or existing[name]["type"].length != kind.length
                or (
                    name.endswith("_code")
                    and existing[name]["type"].collation != kind.collation
                )
            ):
                raise RuntimeError(
                    f"{table}.{name} differs from the resume dictionary migration"
                )


def downgrade() -> None:
    for table, fields in reversed(_FIELDS.items()):
        for name in reversed(fields):
            op.drop_column(table, name)
