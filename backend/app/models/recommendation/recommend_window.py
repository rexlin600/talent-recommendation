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
    *audit_columns(),
    Index("idx_recommend_window_job", "job_id", "job_facts_token", "is_deleted", "id"),
    comment="岗位推荐窗口、画像变更校验和资格扫描游标",
    **MYSQL_TABLE_OPTIONS,
)
