"""Persist explicitly disclosed personal, education and evaluation details."""

from alembic import context, op
from sqlalchemy import Column, inspect
from sqlalchemy.dialects.mysql import TEXT, TINYINT, VARCHAR

revision = "20261203_resume_profile"
down_revision = "20261202_resume_dictionary"
branch_labels = None
depends_on = None

_FIELDS = {
    "resume_basic": (
        ("birth_day", TINYINT(unsigned=True), "出生日期的日"),
        ("native_place", VARCHAR(128), "籍贯原文"),
        ("political_status", VARCHAR(64), "政治面貌原文"),
        ("source_location_note", VARCHAR(128), "未标注用途的地点原文"),
    ),
    "resume_education": (
        ("coursework", TEXT(), "主修课程原文"),
        ("activity_description", TEXT(), "学习和校园经历"),
    ),
    "resume_self_evaluation": (("summary", TEXT(), "自我评价及总结原文"),),
}


def upgrade() -> None:
    inspector = None if context.is_offline_mode() else inspect(op.get_bind())
    for table, fields in _FIELDS.items():
        current = (
            {column["name"]: column for column in inspector.get_columns(table)}
            if inspector
            else {}
        )
        for name, type_, description in fields:
            if name not in current:
                op.add_column(
                    table, Column(name, type_, nullable=True, comment=description)
                )
            elif not current[name]["nullable"] or (
                current[name]["type"].compile(dialect=inspector.bind.dialect)
                != type_.compile(dialect=inspector.bind.dialect)
            ):
                raise RuntimeError(
                    f"{table}.{name} differs from the resume profile migration"
                )


def downgrade() -> None:
    for table, fields in reversed(_FIELDS.items()):
        for name, _, _ in reversed(fields):
            op.drop_column(table, name)
