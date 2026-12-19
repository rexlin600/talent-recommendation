from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

recommend_window = Table(
    "recommend_window",
    metadata,
    primary_id(),
    Column(
        "job_id",
        mysql.BIGINT(),
        nullable=False,
        comment="招聘中项目对应的岗位档案 job.id",
    ),
    Column(
        "job_title", mysql.VARCHAR(192), comment="创建窗口时的岗位名称，历史回看使用"
    ),
    Column(
        "job_facts_token",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        comment="创建窗口时的岗位事实版本，不跨版本恢复窗口",
    ),
    Column(
        "job_portrait_token",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
        server_default=text("''"),
        comment="打开窗口时的岗位画像变更令牌，空值表示早期窗口",
    ),
    Column(
        "replacement_window_id",
        mysql.BIGINT(),
        comment="同一档案按新生效画像重算的推荐窗口 ID",
    ),
    Column(
        "model_version",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        nullable=False,
        comment="窗口采用的匹配规则版本，版本变化时另建替代窗口",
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
    Column(
        "upper_talent_id",
        mysql.BIGINT(),
        nullable=False,
        comment="创建窗口时确定的候选人才 ID 扫描上界",
    ),
    Column(
        "after_talent_id",
        mysql.BIGINT(),
        nullable=False,
        server_default=text("0"),
        comment="候选池已扫过的最后一个人才 ID",
    ),
    Column(
        "scan_complete",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="基础候选池扫描状态：0 未完成、1 已完成",
    ),
    Column(
        "window_size",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        comment="该窗口正式席位上限，满席时不补位",
    ),
    Column("scope_hash", mysql.BINARY(32), comment="授权数据范围摘要"),
    Column(
        "request_key",
        mysql.VARCHAR(96, charset="ascii", collation="ascii_bin"),
        comment="同岗同范围幂等请求编号",
    ),
    Column(
        "batch_key",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        comment="本轮批量刷新编号",
    ),
    Column("target_rev", mysql.BIGINT(), comment="同岗位递增计算目标修订"),
    Column(
        "run_state",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        comment="计算状态，空值为历史窗口",
    ),
    Column(
        "active_slot", mysql.TINYINT(), comment="当前可读窗口为 1，历史或在途为 NULL"
    ),
    Column("lease_until", mysql.DATETIME(fsp=3), comment="当前后台领取租约到期时间"),
    Column("lease_epoch", mysql.BIGINT(), comment="每次领取递增的租约令牌"),
    Column("next_check_at", mysql.DATETIME(fsp=3), comment="下次缺额检查或重试时间"),
    Column("valid_until", mysql.DATETIME(fsp=3), comment="最早需要重新核实的时间"),
    Column("content_rev", mysql.BIGINT(), comment="当前可见内容修订"),
    Column(
        "content_digest",
        mysql.BINARY(32),
        comment="已发布顺序、分值、关键结论与必要提示的摘要",
    ),
    Column(
        "progress",
        mysql.JSON(none_as_null=True),
        comment="目标依赖、检索进度、领取与发布信息",
    ),
    Column(
        "route_stats", mysql.JSON(none_as_null=True), comment="分路、整体漏斗与边界信息"
    ),
    Column(
        "missing_parts",
        mysql.JSON(none_as_null=True),
        comment="未完成请求与缺失材料摘要",
    ),
    Index("uk_rec_window_request", "scope_hash", "job_id", "request_key", unique=True),
    Index("uk_rec_window_active", "scope_hash", "job_id", "active_slot", unique=True),
    Index("idx_rec_window_due", "run_state", "next_check_at", "id"),
    Index("idx_rec_window_batch", "batch_key", "run_state"),
    Index("idx_rec_window_target", "scope_hash", "job_id", "target_rev"),
    *audit_columns(),
    Index("idx_recommend_window_job", "job_id", "job_facts_token", "is_deleted", "id"),
    comment="岗位推荐窗口、画像变更校验和资格扫描游标",
    **MYSQL_TABLE_OPTIONS,
)
