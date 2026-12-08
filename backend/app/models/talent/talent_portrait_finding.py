from sqlalchemy import Column, Index, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_portrait_finding = Table(
    "talent_portrait_finding",
    metadata,
    primary_id(),
    Column("profile_id", mysql.BIGINT(), nullable=False),
    Column("profile_version", mysql.INTEGER(unsigned=True), nullable=False),
    Column("facet_code", mysql.VARCHAR(48, charset="ascii", collation="ascii_bin")),
    Column("finding_key", mysql.BINARY(32), nullable=False),
    Column("evidence_digest", mysql.BINARY(32)),
    Column(
        "method",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column(
        "producer_key",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column(
        "verdict",
        mysql.VARCHAR(24, charset="ascii", collation="ascii_bin"),
        comment="随结论类型记录风险判定、风险规则键或待核实标记",
    ),
    Column("display_order", mysql.SMALLINT(unsigned=True)),
    Column("finding_type", mysql.TINYINT(unsigned=True), nullable=False),
    Column(
        "finding_code",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column(
        "severity",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column(
        "review_status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="人工复核状态 0 未复核",
    ),
    Column("reviewed_by", mysql.VARCHAR(64)),
    Column("reviewed_at", mysql.DATETIME(fsp=3)),
    Column("title", mysql.VARCHAR(192), nullable=False),
    Column("finding_text", mysql.TEXT(), nullable=False),
    *audit_columns(),
    UniqueConstraint(
        "profile_id", "profile_version", "finding_key", name="uk_profile_finding_key"
    ),
    comment="人才画像亮点与待核实项",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_talent_profile_finding_owner",
    talent_portrait_finding.c.profile_id,
    talent_portrait_finding.c.profile_version,
    talent_portrait_finding.c.finding_type,
    talent_portrait_finding.c.is_deleted,
    talent_portrait_finding.c.display_order,
    talent_portrait_finding.c.id,
)
