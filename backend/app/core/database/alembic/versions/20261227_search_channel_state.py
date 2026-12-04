"""Track lexical and vector delivery independently in the search outbox."""

from alembic import op
from sqlalchemy import Column, inspect, text
from sqlalchemy.dialects.mysql import BIGINT, DATETIME, SMALLINT

revision = "20261227_search_channel_state"
down_revision = "20261226_recommendation_windows"
branch_labels = None
depends_on = None

_TABLE = "sys_talent_search_refresh"
_INDEX = "idx_sys_talent_vector_retry"


def upgrade() -> None:
    db = inspect(op.get_bind())
    existing = {item["name"] for item in db.get_columns(_TABLE)}
    for column in (
        Column(
            "vector_applied_generation",
            BIGINT(unsigned=True),
            nullable=False,
            server_default=text("0"),
            comment="向量索引已应用的代次",
        ),
        Column("vector_retry_at", DATETIME(fsp=3)),
        Column(
            "vector_failures",
            SMALLINT(unsigned=True),
            nullable=False,
            server_default=text("0"),
        ),
    ):
        if column.name not in existing:
            op.add_column(_TABLE, column)
    if _INDEX not in {item["name"] for item in db.get_indexes(_TABLE)}:
        op.create_index(_INDEX, _TABLE, ["vector_retry_at", "updated_at"])


def downgrade() -> None:
    db = inspect(op.get_bind())
    if _INDEX in {item["name"] for item in db.get_indexes(_TABLE)}:
        op.drop_index(_INDEX, table_name=_TABLE)
    existing = {item["name"] for item in db.get_columns(_TABLE)}
    for name in ("vector_failures", "vector_retry_at", "vector_applied_generation"):
        if name in existing:
            op.drop_column(_TABLE, name)
