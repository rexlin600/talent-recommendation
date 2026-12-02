"""Create profile builds, leased dimension tasks and immutable publications."""

from pathlib import Path

from alembic import op
from sqlalchemy import DDL

revision = "20261216_profile_versions"
down_revision = "20261215_remove_identity_lock"
branch_labels = None
depends_on = None


def upgrade():
    # MySQL DDL commits per statement. Each CREATE can safely resume after an interruption.
    for statement in Path(__file__).with_suffix(".sql").read_text("utf-8").split(";"):
        if statement.strip():
            op.execute(DDL(statement.strip()))


def downgrade():
    for name in (
        "outbox",
        "version_evidence",
        "intent",
        "credential_language",
        "education",
        "experience",
        "skill_method",
        "industry_company",
        "position_function",
        "version",
        "dimension_task",
        "build",
    ):
        op.drop_table(f"talent_profile_{name}")
