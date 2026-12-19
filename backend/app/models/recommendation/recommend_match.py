from sqlalchemy import Column, Computed, Index, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.common.enums.recommendation_enums import RecommendationStatus
from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

recommend_match = Table(
    "recommend_match",
    metadata,
    primary_id(),
    Column("job_id", mysql.BIGINT(), nullable=False, comment="岗位 ID"),
    Column("talent_id", mysql.BIGINT(), nullable=False, comment="人才 ID"),
    Column(
        "job_facts_token",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        comment="岗位事实变更令牌",
    ),
    Column(
        "job_portrait_token",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
        server_default=text("''"),
        comment="匹配时的岗位画像变更令牌，空值表示早期记录",
    ),
    Column(
        "profile_version",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        comment="人才画像版本",
    ),
    Column(
        "model_version",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        nullable=False,
        comment="匹配规则或模型版本",
    ),
    Column(
        "facet_version",
        mysql.INTEGER(unsigned=True),
        comment="生成或匹配时使用的字段字典版本",
    ),
    Column(
        "lexicon_version",
        mysql.INTEGER(unsigned=True),
        comment="生成或匹配时使用的知识词库版本",
    ),
    Column(
        "assessed_on", mysql.DATE(), comment="本次核验日期，作为时效类条件的判断基准"
    ),
    Column("score", mysql.DECIMAL(6, 3), nullable=False, comment="综合得分"),
    Column("score_detail", mysql.JSON(none_as_null=True), comment="分项得分"),
    Column("reason_summary", mysql.VARCHAR(1000), comment="推荐理由"),
    Column(
        "status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=RecommendationStatus.__doc__,
    ),
    Column("first_recommended_at", mysql.DATETIME(fsp=3), comment="首次推荐时间"),
    Column(
        "fit_verdict",
        mysql.TINYINT(unsigned=True),
        comment="人工匹配评价 1 匹配、2 不匹配、3 信息不足、NULL 尚未评价",
    ),
    Column("feedback_reason", mysql.VARCHAR(500), comment="评价依据"),
    Column("reviewed_by", mysql.VARCHAR(64), comment="评价人"),
    Column("reviewed_at", mysql.DATETIME(fsp=3), comment="评价时间"),
    Column(
        "calc_key",
        mysql.BINARY(32),
        comment="人岗、证据、核实、策略版本和适用时间的唯一摘要",
    ),
    Column(
        "calc_slot",
        mysql.BINARY(32),
        Computed("coalesce(calc_key,unhex(repeat('00',32)))", persisted=True),
        comment="区分旧版全零键和新版计算结果的兼容键",
    ),
    Column("check_digest", mysql.BINARY(32), comment="不含分值的人岗核实结果版本摘要"),
    Column("policy_version", mysql.BIGINT(), comment="当前评分策略版本"),
    Column("valid_until", mysql.DATETIME(fsp=3), comment="人岗核实结论最早复核时间"),
    Index("uk_rec_match_calc", "calc_key", unique=True),
    Index("idx_rec_match_check", "job_id", "talent_id", "check_digest"),
    *audit_columns(),
    UniqueConstraint(
        "job_id",
        "talent_id",
        "job_facts_token",
        "job_portrait_token",
        "profile_version",
        "model_version",
        "facet_version",
        "lexicon_version",
        "assessed_on",
        "is_deleted",
        "calc_slot",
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
