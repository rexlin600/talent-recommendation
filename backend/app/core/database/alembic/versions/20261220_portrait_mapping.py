"""Track the evidence résumé of each talent portrait mapping occurrence."""

import sqlalchemy as sa
from alembic import op

revision = "20261220_portrait_mapping"
down_revision = "20261219_profile_single_edition"
branch_labels = None
depends_on = None


def upgrade() -> None:
    # Early bootstrap revisions create the mapping table from current metadata.
    columns = sa.inspect(op.get_bind()).get_columns("kb_mapping_occurrence")
    if not any(col["name"] == "source_resume_id" for col in columns):
        op.add_column(
            "kb_mapping_occurrence",
            sa.Column(
                "source_resume_id", sa.BigInteger(), comment="人才画像词条的证据简历 ID"
            ),
        )


def downgrade() -> None:
    op.execute(
        "UPDATE kb_mapping_occurrence SET is_active=0 WHERE subject_type='talent'"
    )
    op.drop_column("kb_mapping_occurrence", "source_resume_id")
