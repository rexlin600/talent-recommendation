"""Store source-aware attributes alongside generated portrait labels."""

import sqlalchemy as sa
from alembic import op

revision = "20261221_profile_tag_attributes"
down_revision = "20261220_portrait_mapping"
branch_labels = None
depends_on = None


def upgrade() -> None:
    columns = sa.inspect(op.get_bind()).get_columns("talent_profile_tag")
    if not any(col["name"] == "attribute_json" for col in columns):
        op.add_column(
            "talent_profile_tag",
            sa.Column(
                "attribute_json", sa.JSON(), comment="画像标签可核验的语义属性及来源"
            ),
        )


def downgrade() -> None:
    op.drop_column("talent_profile_tag", "attribute_json")
