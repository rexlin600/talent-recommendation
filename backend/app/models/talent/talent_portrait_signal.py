from sqlalchemy import Column, Index, Table, UniqueConstraint
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_portrait_signal = Table(
    "talent_portrait_signal",
    metadata,
    primary_id(),
    Column("profile_id", mysql.BIGINT(), nullable=False),
    Column("profile_version", mysql.INTEGER(unsigned=True), nullable=False),
    Column("facet_code", mysql.VARCHAR(48, charset="ascii", collation="ascii_bin")),
    Column("facet_version", mysql.INTEGER(unsigned=True)),
    Column("lexicon_version", mysql.INTEGER(unsigned=True)),
    Column("signal_key", mysql.BINARY(32), nullable=False),
    Column(
        "signal_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column(
        "scope_type",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column("scope_key", mysql.VARCHAR(192, collation="utf8mb4_bin"), nullable=False),
    Column("catalog_type", mysql.VARCHAR(32, charset="ascii", collation="ascii_bin")),
    Column("concept_code", mysql.VARCHAR(64, collation="utf8mb4_bin")),
    Column(
        "relation_type",
        mysql.VARCHAR(40, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column("value_code", mysql.VARCHAR(64, collation="utf8mb4_bin")),
    Column("value_num", mysql.DECIMAL(10, 2)),
    Column("unit", mysql.VARCHAR(16, charset="ascii", collation="ascii_bin")),
    Column("details_json", mysql.JSON(none_as_null=True)),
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
        "publish_status",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="信号发布状态 published 已发布、context 上下文",
    ),
    Column("relevance", mysql.DECIMAL(4, 3)),
    Column("confidence", mysql.DECIMAL(4, 3)),
    *audit_columns(),
    UniqueConstraint(
        "profile_id", "profile_version", "signal_key", name="uk_profile_signal_key"
    ),
    comment="画像发布版本的职业信号与计算结果",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_profile_signal_owner",
    talent_portrait_signal.c.profile_id,
    talent_portrait_signal.c.profile_version,
    talent_portrait_signal.c.signal_type,
    talent_portrait_signal.c.id,
)
Index(
    "idx_profile_signal_recall",
    talent_portrait_signal.c.catalog_type,
    talent_portrait_signal.c.concept_code,
    talent_portrait_signal.c.relation_type,
    talent_portrait_signal.c.publish_status,
    talent_portrait_signal.c.profile_id,
    talent_portrait_signal.c.profile_version,
)
Index(
    "idx_profile_signal_facet",
    talent_portrait_signal.c.facet_code,
    talent_portrait_signal.c.catalog_type,
    talent_portrait_signal.c.concept_code,
    talent_portrait_signal.c.publish_status,
    talent_portrait_signal.c.profile_id,
    talent_portrait_signal.c.profile_version,
)
