"""Stored matches and recommendation window state."""

from sqlalchemy import Column, Index, MetaData, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

metadata = MetaData()

talent_job_match = Table(
    "talent_job_match",
    metadata,
    primary_id(),
    Column("job_id", mysql.BIGINT(), nullable=False),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    Column("job_facts_token", mysql.INTEGER(unsigned=True), nullable=False),
    Column("job_portrait_id", mysql.BIGINT(), nullable=False, server_default=text("0")),
    Column("profile_version", mysql.INTEGER(unsigned=True), nullable=False),
    Column("model_version", mysql.VARCHAR(64, collation="utf8mb4_bin"), nullable=False),
    Column("score", mysql.DECIMAL(6, 3), nullable=False),
    Column("score_detail", mysql.JSON(none_as_null=True)),
    Column("reason_summary", mysql.VARCHAR(1000)),
    Column(
        "status", mysql.TINYINT(unsigned=True), nullable=False, server_default=text("1")
    ),
    Column("first_recommended_at", mysql.DATETIME(fsp=3)),
    Column("fit_verdict", mysql.TINYINT(unsigned=True)),
    Column("feedback_reason", mysql.VARCHAR(500)),
    Column("reviewed_by", mysql.VARCHAR(64)),
    Column("reviewed_at", mysql.DATETIME(fsp=3)),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
)

recommend_window = Table(
    "recommend_window",
    metadata,
    primary_id(),
    Column("job_id", mysql.BIGINT(), nullable=False),
    Column("job_facts_token", mysql.INTEGER(unsigned=True), nullable=False),
    Column("job_portrait_id", mysql.BIGINT(), nullable=False, server_default=text("0")),
    Column("model_version", mysql.VARCHAR(64, collation="utf8mb4_bin"), nullable=False),
    Column("upper_talent_id", mysql.BIGINT(), nullable=False),
    Column("after_talent_id", mysql.BIGINT(), nullable=False, server_default=text("0")),
    Column(
        "scan_complete",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("window_size", mysql.SMALLINT(unsigned=True), nullable=False),
    Column(
        "unknown_count",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column(
        "excluded_count",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    *audit_columns(),
    Index("idx_recommend_window_job", "job_id", "job_facts_token", "is_deleted", "id"),
    comment="绑定岗位当前事实和画像构建的推荐窗口、资格扫描游标",
    **MYSQL_TABLE_OPTIONS,
)

recommend_window_item = Table(
    "recommend_window_item",
    metadata,
    primary_id(),
    Column("window_id", mysql.BIGINT(), nullable=False),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    Column("match_id", mysql.BIGINT()),
    Column(
        "decision",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column("position", mysql.INTEGER(unsigned=True)),
    UniqueConstraint("window_id", "talent_id", name="uk_recommend_window_talent"),
    UniqueConstraint("window_id", "position", name="uk_recommend_window_position"),
    Index("idx_recommend_window_item_match", "match_id"),
    comment="推荐窗口的人才去重、匹配结果和可见状态",
    **MYSQL_TABLE_OPTIONS,
)
