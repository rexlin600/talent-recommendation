"""Record when delayed résumé retries can run and which revision they target."""

from alembic import op
from sqlalchemy import Column, inspect, text
from sqlalchemy.dialects import mysql

revision = "20261213_resume_parse_retry"
down_revision = "20261212_resume_field_contract"
branch_labels = None
depends_on = None

_TABLE = "resume_parse_task"


def _set_attempt_type(current, target) -> None:
    if type(current["type"]) is type(target):
        return
    op.alter_column(
        _TABLE,
        "attempt_no",
        type_=target,
        existing_type=current["type"],
        existing_nullable=False,
        existing_server_default=text("1"),
        existing_comment=current.get("comment"),
    )


def upgrade() -> None:
    existing = {
        column["name"]: column for column in inspect(op.get_bind()).get_columns(_TABLE)
    }
    _set_attempt_type(existing["attempt_no"], mysql.INTEGER(unsigned=True))
    additions = (
        Column("retry_at", mysql.DATETIME(fsp=3), comment="最早重试时间"),
        Column(
            "target_revision",
            mysql.INTEGER(unsigned=True),
            comment="重试目标简历修订号",
        ),
    )
    for column in additions:
        if column.name not in existing:
            op.add_column(_TABLE, column)


def downgrade() -> None:
    connection = op.get_bind()
    if connection.scalar(
        text("SELECT 1 FROM resume_parse_task WHERE attempt_no > 65535 LIMIT 1")
    ):
        raise RuntimeError("Cannot narrow attempt_no with values greater than 65535.")
    existing = {
        column["name"]: column for column in inspect(connection).get_columns(_TABLE)
    }
    _set_attempt_type(existing["attempt_no"], mysql.SMALLINT(unsigned=True))
    for name in ("target_revision", "retry_at"):
        if name in existing:
            op.drop_column(_TABLE, name)
