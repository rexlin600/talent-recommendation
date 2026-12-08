from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.common.enums.talent_enums import ProfileState
from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_portrait = Table(
    "talent_portrait",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    Column("published_resume_id", mysql.BIGINT()),
    Column("published_resume_revision", mysql.INTEGER(unsigned=True)),
    Column(
        "profile_version",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("input_digest", mysql.BINARY(32)),
    Column("generator_version", mysql.VARCHAR(64)),
    Column("facet_version", mysql.INTEGER(unsigned=True)),
    Column("lexicon_version", mysql.INTEGER(unsigned=True)),
    Column(
        "state",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=ProfileState.__doc__,
    ),
    Column("generated_at", mysql.DATETIME(fsp=3)),
    Column("failure_code", mysql.VARCHAR(64, charset="ascii", collation="ascii_bin")),
    Column("failure_reason", mysql.VARCHAR(500)),
    Column("summary_text", mysql.TEXT()),
    Column("summary_method", mysql.VARCHAR(16, charset="ascii", collation="ascii_bin")),
    Column("seniority_level", mysql.TINYINT(unsigned=True)),
    Column("total_work_months", mysql.INTEGER(unsigned=True)),
    Column(
        "total_work_basis", mysql.VARCHAR(32, charset="ascii", collation="ascii_bin")
    ),
    Column("management_months", mysql.INTEGER(unsigned=True)),
    Column("avg_tenure_months", mysql.DECIMAL(5, 1)),
    Column("job_change_count", mysql.SMALLINT(unsigned=True)),
    Column("assessed_at", mysql.DATETIME(fsp=3)),
    Column("next_recheck_on", mysql.DATE()),
    Column("source_manifest", mysql.JSON(none_as_null=True)),
    Column("build_meta", mysql.JSON(none_as_null=True)),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_talent_profile_talent",
    talent_portrait.c.talent_id,
    unique=True,
)
Index(
    "idx_talent_profile_state",
    talent_portrait.c.is_deleted,
    talent_portrait.c.state,
    talent_portrait.c.talent_id,
)
Index(
    "idx_talent_profile_filter",
    talent_portrait.c.is_deleted,
    talent_portrait.c.state,
    talent_portrait.c.total_work_months,
    talent_portrait.c.seniority_level,
)
