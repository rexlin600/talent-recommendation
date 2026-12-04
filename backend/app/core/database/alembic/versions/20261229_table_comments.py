"""Describe the talent search queue and Alembic revision table."""

from alembic import op

revision = "20261229_table_comments"
down_revision = "20261228_supplement_source"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table_comment(
        "sys_talent_search_refresh",
        "人才检索索引同步状态，记录待办版本、失败重试和到期复查",
    )
    op.create_table_comment("alembic_version", "Alembic 当前数据库迁移版本")


def downgrade() -> None:
    op.drop_table_comment("alembic_version")
    op.create_table_comment(
        "sys_talent_search_refresh",
        "人才检索投影的持久待办、版本和撤销检查时间",
    )
