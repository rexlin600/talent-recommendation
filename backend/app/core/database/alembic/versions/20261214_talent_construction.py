"""Record identity comparison permission and serialize concurrent contact matches."""

from alembic import op
from sqlalchemy import Column, inspect, text
from sqlalchemy.dialects import mysql

revision = "20261214_talent_construction"
down_revision = "20261213_resume_parse_retry"
branch_labels = None
depends_on = None


def upgrade() -> None:
    db = inspect(op.get_bind())
    if "identity_match_allowed" not in {c["name"] for c in db.get_columns("resume")}:
        op.add_column(
            "resume",
            Column(
                "identity_match_allowed",
                mysql.TINYINT(unsigned=True),
                nullable=False,
                server_default=text("0"),
                comment="已获准用于身份比对 0 否、1 是",
            ),
        )
    if not db.has_table("talent_identity_lock"):
        op.create_table(
            "talent_identity_lock",
            Column(
                "bucket",
                mysql.TINYINT(unsigned=True),
                primary_key=True,
                autoincrement=False,
            ),
            mysql_engine="InnoDB",
            mysql_charset="utf8mb4",
            mysql_collate="utf8mb4_0900_ai_ci",
            comment="联系方式指纹事务锁桶",
        )
    _profile_state_comment(
        "画像状态 1 待生成、2 可用、3 已撤下、4 生成失败、5 生成中、6 待更新"
    )


def _profile_state_comment(comment: str) -> None:
    op.alter_column(
        "talent_profile",
        "state",
        existing_type=mysql.TINYINT(unsigned=True),
        existing_nullable=False,
        existing_server_default=text("1"),
        comment=comment,
    )


def downgrade() -> None:
    op.execute("UPDATE talent_profile SET state=1 WHERE state=6")
    _profile_state_comment("画像状态 1 待生成、2 可用、3 已撤下、4 生成失败、5 生成中")
    op.drop_table("talent_identity_lock")
    op.drop_column("resume", "identity_match_allowed")
