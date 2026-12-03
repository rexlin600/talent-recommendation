"""Collapse the portrait pipeline to the eleven designed talent tables.

The version pipeline (build sheet, dimension leases, immutable editions, outbox)
is retired. The portrait keeps only its current edition: the profile row gains
the assessment columns, typed facts stay in the designed detail tables, and
display-only sentences are recomputed at read time. Derived rows are cleared so
the next build republishes them from confirmed résumé facts.
"""

from alembic import op
from sqlalchemy import inspect

revision = "20261219_profile_single_edition"
down_revision = "20261218_manual_profile_edits"
branch_labels = None
depends_on = None

# Versioned tables whose content is fully derived from résumé facts.
RETIRED_TABLES = (
    "talent_profile_build",
    "talent_profile_dimension_task",
    "talent_profile_version",
    "talent_profile_position_function",
    "talent_profile_industry_company",
    "talent_profile_skill_method",
    "talent_profile_experience",
    "talent_profile_education",
    "talent_profile_credential_language",
    "talent_profile_intent",
    "talent_profile_version_evidence",
    "talent_profile_outbox",
)


def upgrade() -> None:
    db = inspect(op.get_bind())
    columns = {c["name"] for c in db.get_columns("talent_profile")}
    additions = (
        ("assessed_at", "DATETIME(3) NULL COMMENT '画像评估时点，全部维度共用'", None),
        (
            "source_manifest",
            "JSON NULL COMMENT '发布采用的主简历、修订与补充采纳清单'",
            None,
        ),
        (
            "risk_rule_version",
            "VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '风险与冲突规则版本'",
            None,
        ),
        ("risk_assessed_on", "DATE NULL COMMENT '风险与冲突评估日'", None),
        (
            "risk_employment_gap",
            "TINYINT UNSIGNED NULL COMMENT '履历空档判定 1 触发、2 未触发、3 资料不足'",
            None,
        ),
        (
            "risk_date_conflict",
            "TINYINT UNSIGNED NULL COMMENT '时间或经历冲突判定 1 触发、2 未触发、3 资料不足'",
            None,
        ),
        (
            "risk_industry_change",
            "TINYINT UNSIGNED NULL COMMENT '跨行业判定 1 触发、2 未触发、3 资料不足'",
            None,
        ),
        (
            "risk_frequent_moves",
            "TINYINT UNSIGNED NULL COMMENT '频繁跳槽判定 1 触发、2 未触发、3 资料不足'",
            None,
        ),
    )
    for name, ddl, _ in additions:
        if name not in columns:
            op.execute(f"ALTER TABLE talent_profile ADD COLUMN {name} {ddl}")
    # Derived detail rows are rebuilt by the next publication; clear stale ones.
    op.execute("DELETE FROM talent_profile_capability")
    op.execute("DELETE FROM talent_profile_qualification")
    op.execute("DELETE FROM talent_profile_tag")
    op.execute("DELETE FROM talent_profile_finding")
    op.execute("DELETE FROM talent_profile_evidence")
    # No stored edition survives the collapse; queue every portrait for a rebuild.
    op.execute(
        "UPDATE talent_profile SET state = CASE WHEN profile_version > 0 THEN 6 ELSE 1 END, "
        "assessed_at = NULL, source_manifest = NULL, risk_rule_version = NULL, "
        "risk_assessed_on = NULL, risk_employment_gap = NULL, risk_date_conflict = NULL, "
        "risk_industry_change = NULL, risk_frequent_moves = NULL"
    )
    for table in RETIRED_TABLES:
        if db.has_table(table):
            op.drop_table(table)


def downgrade() -> None:
    raise RuntimeError(
        "此迁移下线已被替代的画像版本管线；派生数据可由画像构建重建，不支持自动回退。"
    )
