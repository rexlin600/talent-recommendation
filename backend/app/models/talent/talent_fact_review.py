"""Review queue for independently verifiable facts, separate from job verdicts."""

from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata


def _ascii(length):
    return mysql.VARCHAR(length, charset="ascii", collation="ascii_bin")


talent_fact_review = Table(
    "talent_fact_review",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False, comment="人才 ID"),
    Column(
        "profile_id", mysql.BIGINT(), nullable=False, comment="候选事实的来源画像 ID"
    ),
    Column(
        "profile_version",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        comment="提议时的画像版本",
    ),
    Column(
        "scope_type",
        _ascii(16),
        nullable=False,
        comment="证据所属的任职、项目、教育、证照或意向范围",
    ),
    Column(
        "scope_key",
        mysql.VARCHAR(192, collation="utf8mb4_bin"),
        nullable=False,
        comment="稳定的简历及记录范围键",
    ),
    Column("facet_code", _ascii(48), comment="标准事实定义编码，待归一时为空"),
    Column(
        "definition_version",
        mysql.INTEGER(unsigned=True),
        comment="已核准的标准事实定义版本",
    ),
    Column(
        "candidate_json",
        mysql.JSON(),
        nullable=False,
        comment="独立事实的描述、属性、类型值、单位与有效区间",
    ),
    Column(
        "evidence_refs",
        mysql.JSON(),
        nullable=False,
        comment="可核验的来源记录与证据位置，不保存客户条件或岗位评分",
    ),
    Column(
        "source_digest",
        mysql.BINARY(32),
        nullable=False,
        comment="来源版本及脱敏证据摘要",
    ),
    Column(
        "candidate_key",
        mysql.BINARY(32),
        nullable=False,
        comment="绑定来源、作用范围与规范事实的去重摘要",
    ),
    Column(
        "producer_version",
        _ascii(64),
        nullable=False,
        comment="提出事实的程序或模型版本",
    ),
    Column("run_id", _ascii(64), comment="提议时的受限推荐批次标识"),
    Column(
        "state",
        _ascii(16),
        nullable=False,
        comment="pending 待核、approved 待发布、published 已发布、rejected 驳回、revoked 撤回、invalid 失效",
    ),
    Column("reason", mysql.VARCHAR(512), comment="最近一次审核或失效原因"),
    Column("reviewed_by", mysql.VARCHAR(64), comment="最近一次审核人"),
    Column("reviewed_at", mysql.DATETIME(fsp=3), comment="最近一次审核时间"),
    Column(
        "published_profile_version",
        mysql.INTEGER(unsigned=True),
        comment="已写入信号的人才画像版本",
    ),
    Column("published_signal_id", mysql.BIGINT(), comment="已发布的画像信号 ID"),
    Column("revoked_at", mysql.DATETIME(fsp=3), comment="失效或撤销时间"),
    Column(
        "row_version",
        mysql.INTEGER(unsigned=True),
        server_default=text("1"),
        nullable=False,
        comment="审核并发控制版本",
    ),
    Column(
        "actions",
        mysql.JSON(),
        nullable=False,
        comment="操作人、时间、请求 ID、摘要、动作和原因的幂等审计记录",
    ),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
    comment="可跨岗位复用的独立人才事实审核与发布记录",
)
c = talent_fact_review.c
Index("uk_fact_review_key", c.talent_id, c.candidate_key, unique=True)
Index("idx_fact_review_queue", c.state, c.updated_at, c.id)
Index("idx_fact_review_source", c.talent_id, c.source_digest)
Index("idx_fact_review_publish", c.talent_id, c.state, c.id)
