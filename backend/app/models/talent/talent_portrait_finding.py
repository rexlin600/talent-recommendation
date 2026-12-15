from sqlalchemy import Column, Index, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_portrait_finding = Table(
    "talent_portrait_finding",
    metadata,
    primary_id(),
    Column("profile_id", mysql.BIGINT(), nullable=False, comment="所属人才画像 ID"),
    Column(
        "profile_version",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        comment="该记录绑定的人才画像版本",
    ),
    Column(
        "facet_code",
        mysql.VARCHAR(48, charset="ascii", collation="ascii_bin"),
        comment="对应的画像字段编码",
    ),
    Column(
        "finding_key",
        mysql.BINARY(32),
        nullable=False,
        comment="同一画像版本内用于标识结论的摘要键",
    ),
    Column(
        "evidence_digest",
        mysql.BINARY(32),
        comment="支持该结论的证据集合摘要，用于比对复核依据是否变化",
    ),
    Column(
        "method",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="结论产出方式：RULE 规则判定、LLM 模型辅助",
    ),
    Column(
        "producer_key",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="产出该记录的规则、生成器或处理模块标识",
    ),
    Column(
        "verdict",
        mysql.VARCHAR(24, charset="ascii", collation="ascii_bin"),
        comment="随结论类型记录风险判定、风险规则键或待核实标记",
    ),
    Column(
        "display_order", mysql.SMALLINT(unsigned=True), comment="结论在画像中的显示顺序"
    ),
    Column(
        "finding_type",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="结论类型：1 人才亮点、2 风险提示条目、3 风险规则判定、4 模型辅助提出的待核实事项",
    ),
    Column(
        "finding_code",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="结论使用的业务或规则编码",
    ),
    Column(
        "severity",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="结论严重程度编码：1 为当前默认值；其他取值预留，未定义业务含义",
    ),
    Column(
        "review_status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="人工复核状态 0 未复核",
    ),
    Column("reviewed_by", mysql.VARCHAR(64), comment="复核人标识"),
    Column("reviewed_at", mysql.DATETIME(fsp=3), comment="最近复核时间"),
    Column("title", mysql.VARCHAR(192), nullable=False, comment="结论标题"),
    Column("finding_text", mysql.TEXT(), nullable=False, comment="画像结论正文"),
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
