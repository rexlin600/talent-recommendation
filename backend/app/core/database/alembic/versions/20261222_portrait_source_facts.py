"""Retain the résumé evidence behind intent options and qualification scope."""

from alembic import op
from sqlalchemy import Column
from sqlalchemy.dialects.mysql import DATE, VARCHAR

revision = "20261222_portrait_source_facts"
down_revision = "20261221_profile_tag_attributes"
branch_labels = None
depends_on = None

_COLUMNS = {
    "resume_intent": (
        Column("work_arrangement", VARCHAR(128), comment="候选人明确说明的工作安排"),
        Column("preference_note", VARCHAR(500), comment="属于该意向的限制或偏好原文"),
        Column("available_on", DATE(), comment="候选人明确说明的最早到岗日期"),
        Column("reported_on", DATE(), comment="候选人明确注明的该意向日期"),
    ),
    "resume_certificate": (
        Column("credential_scope", VARCHAR(128), comment="证照地域或许可范围原文"),
        Column("validity_note", VARCHAR(128), comment="证照有效期或状态原文"),
    ),
}


def upgrade() -> None:
    for table, columns in _COLUMNS.items():
        for column in columns:
            op.add_column(table, column)


def downgrade() -> None:
    for table, columns in reversed(_COLUMNS.items()):
        for column in reversed(columns):
            op.drop_column(table, column.name)
