"""Store derived work duration and standardized expected cities."""

from alembic import context, op
from sqlalchemy import Column, inspect
from sqlalchemy.dialects import mysql

revision = "20261211_resume_work_and_city"
down_revision = "20261210_kb_region"
branch_labels = None
depends_on = None


def upgrade() -> None:
    additions = (
        (
            "resume_basic",
            Column(
                "work_start_year_inferred",
                mysql.TINYINT(unsigned=True),
                comment="首次工作年份由工作经历推算",
            ),
        ),
        (
            "resume_basic",
            Column(
                "total_work_months",
                mysql.SMALLINT(unsigned=True),
                comment="保存档案时由有效任职区间合并计算的累计整月数",
            ),
        ),
        (
            "resume_intent",
            Column(
                "expected_city_code",
                mysql.CHAR(6, charset="ascii", collation="ascii_bin"),
                comment="期望城市对应的地区知识库行政区划代码",
            ),
        ),
    )
    inspector = None if context.is_offline_mode() else inspect(op.get_bind())
    for table, column in additions:
        if inspector is None or not any(
            item["name"] == column.name for item in inspector.get_columns(table)
        ):
            op.add_column(table, column)


def downgrade() -> None:
    op.drop_column("resume_intent", "expected_city_code")
    op.drop_column("resume_basic", "total_work_months")
    op.drop_column("resume_basic", "work_start_year_inferred")
