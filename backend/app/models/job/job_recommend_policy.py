"""Immutable per-job scoring versions. One JSON document owns all item points."""

from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _ascii, _job_id, _table

job_recommend_policy = _table(
    "job_recommend_policy",
    _job_id(),
    Column("job_profile_id", mysql.BIGINT(), nullable=False, comment="所属岗位画像 ID"),
    Column(
        "portrait_token", _ascii(32), nullable=False, comment="绑定的岗位画像版本令牌"
    ),
    Column(
        "facts_token",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        comment="岗位事实版本",
    ),
    Column(
        "policy_version",
        mysql.BIGINT(),
        nullable=False,
        comment="岗位内递增的策略版本，零预留给系统默认",
    ),
    Column("parent_policy_id", mysql.BIGINT(), comment="上一版策略 ID"),
    Column(
        "policy_mode",
        _ascii(16),
        nullable=False,
        comment="分值来源 default 默认或 custom 自定义",
    ),
    Column(
        "state", _ascii(16), nullable=False, comment="active 已生效，pending 需重新确认"
    ),
    Column(
        "match_points",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="岗位匹配度满分",
    ),
    Column(
        "items",
        mysql.JSON(),
        nullable=False,
        comment="各父条件的逻辑键、语义摘要、层级、分值与顺序",
    ),
    Column(
        "condition_digest",
        mysql.BINARY(32),
        nullable=False,
        comment="条件语义与来源摘要",
    ),
    Column(
        "policy_digest",
        mysql.BINARY(32),
        nullable=False,
        comment="评分规则及条目绑定摘要",
    ),
    Column(
        "rules_version", _ascii(32), nullable=False, comment="分值换算和排序规则版本"
    ),
    Column(
        "request_id", _ascii(96), nullable=False, comment="按岗位控制重复提交的请求标识"
    ),
    Column(
        "request_digest",
        mysql.BINARY(32),
        nullable=False,
        comment="请求正文摘要，防止重复使用同一标识更改内容",
    ),
    Column("effective_at", mysql.DATETIME(fsp=3), comment="生效时间，待确认时为空"),
    comment="按岗位和画像版本追加的推荐评分策略",
)
c = job_recommend_policy.c
Index("uk_job_policy_version", c.job_id, c.policy_version, unique=True)
Index("uk_job_policy_request", c.job_id, c.request_id, unique=True)
Index("idx_job_policy_portrait", c.job_id, c.portrait_token, c.policy_version)
