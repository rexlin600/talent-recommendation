"""Stored matches and recommendation window state."""

from sqlalchemy import Column, Index, MetaData, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.common.enums.recommendation_enums import (
    RecommendationDecision,
    RecommendationStatus,
)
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
        "status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=RecommendationStatus.__doc__,
    ),
    Column("first_recommended_at", mysql.DATETIME(fsp=3)),
    Column(
        "fit_verdict",
        mysql.TINYINT(unsigned=True),
        comment="人工匹配评价 1 匹配、2 不匹配、3 信息不足、NULL 尚未评价",
    ),
    Column("feedback_reason", mysql.VARCHAR(500)),
    Column("reviewed_by", mysql.VARCHAR(64)),
    Column("reviewed_at", mysql.DATETIME(fsp=3)),
    *audit_columns(),
    UniqueConstraint(
        "job_id",
        "talent_id",
        "job_facts_token",
        "job_portrait_id",
        "profile_version",
        "model_version",
        "is_deleted",
        name="uk_talent_job_match",
    ),
    Index(
        "idx_talent_job_match_rank",
        "job_id",
        "is_deleted",
        "job_facts_token",
        "status",
        "score",
        "id",
    ),
    Index("idx_talent_job_match_talent", "talent_id", "is_deleted", "status"),
    Index("idx_talent_job_match_recommended", "first_recommended_at", "is_deleted"),
    comment="岗位与人才的推荐匹配结果",
    **MYSQL_TABLE_OPTIONS,
)

recommend_window = Table(
    "recommend_window",
    metadata,
    primary_id(),
    Column("job_id", mysql.BIGINT(), nullable=False),
    Column("job_facts_token", mysql.INTEGER(unsigned=True), nullable=False),
    Column("job_portrait_id", mysql.BIGINT(), nullable=False, server_default=text("0")),
    Column(
        "replacement_window_id",
        mysql.BIGINT(),
        comment="同一档案按新生效画像重算的推荐窗口 ID",
    ),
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
    comment="固定岗位档案和岗位画像版本的推荐窗口、资格扫描游标",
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
        comment=RecommendationDecision.__doc__,
    ),
    Column("position", mysql.INTEGER(unsigned=True)),
    UniqueConstraint("window_id", "talent_id", name="uk_recommend_window_talent"),
    UniqueConstraint("window_id", "position", name="uk_recommend_window_position"),
    Index("idx_recommend_window_item_match", "match_id"),
    comment="推荐窗口的人才去重、匹配结果和可见状态",
    **MYSQL_TABLE_OPTIONS,
)
