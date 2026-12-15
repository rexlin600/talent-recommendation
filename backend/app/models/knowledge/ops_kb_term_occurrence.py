"""Durable knowledge operations record. Domain evidence and receipts are separate."""

from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS

from ._metadata import metadata

ops_kb_term_occurrence = Table(
    "ops_kb_term_occurrence",
    metadata,
    Column(
        "id",
        mysql.BIGINT(unsigned=True),
        primary_key=True,
        autoincrement=True,
        comment="主键",
    ),
    Column(
        "source_type",
        mysql.VARCHAR(24),
        nullable=False,
        comment="来源类型：resume 简历、job 岗位、talent 人才等",
    ),
    Column(
        "source_id", mysql.BIGINT(unsigned=True), nullable=False, comment="来源对象 ID"
    ),
    Column("source_path", mysql.VARCHAR(192), nullable=False, comment="字段或出现位置"),
    Column(
        "source_text",
        mysql.TEXT(),
        nullable=False,
        comment="原文片段，不存整份文档；仅授权可见",
    ),
    Column(
        "term_text",
        mysql.VARCHAR(192),
        nullable=False,
        comment="提取的词条原文，仅授权可见",
    ),
    Column(
        "term_text_masked",
        mysql.VARCHAR(192),
        nullable=False,
        comment="脱敏词条，用于运营列表及模型输入",
    ),
    Column(
        "catalog",
        mysql.VARCHAR(32),
        comment="待审核词库；未知时可为空，同名词不跨库合并",
    ),
    Column(
        "status",
        mysql.VARCHAR(24),
        nullable=False,
        server_default="pending_auto",
        comment="词条运营状态",
    ),
    Column("status_reason", mysql.VARCHAR(512), comment="脱敏的流转原因或结论"),
    Column(
        "decision_action",
        mysql.VARCHAR(16),
        comment="create 新增并绑定、bind 绑定现有、ignore 忽略",
    ),
    Column(
        "decision_source",
        mysql.VARCHAR(16),
        comment="direct 直接命中、judge 模型、manual 人工",
    ),
    Column(
        "target_table",
        mysql.VARCHAR(64),
        comment="目标知识库物理表名，仅从服务端注册表取值",
    ),
    Column(
        "target_ref",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        comment="标准词条编码或主键 ID",
    ),
    Column("target_name", mysql.VARCHAR(192), comment="决策时的标准词条名称快照"),
    Column(
        "publish_alias",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="绑定时是否同时发布为正式别名",
    ),
    Column("decided_at", mysql.DATETIME(fsp=3), comment="最终决策生效时间"),
    Column(
        "created_by",
        mysql.VARCHAR(64),
        nullable=False,
        comment="创建人或系统身份，由应用写入",
    ),
    Column(
        "created_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3)"),
        comment="创建时间",
    ),
    Column(
        "updated_by",
        mysql.VARCHAR(64),
        nullable=False,
        comment="最后更新人或系统身份，由应用写入",
    ),
    Column(
        "updated_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)"),
        comment="最后更新时间",
    ),
    Column(
        "is_deleted",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="逻辑删除：0 未删除，删除时写入本行 ID",
    ),
    Index("ix_ops_kb_status", "is_deleted", "status", "catalog", "id"),
    Index("ix_ops_kb_source", "source_type", "source_id", "is_deleted", "id"),
    Index("ix_ops_kb_target", "target_table", "target_ref", "is_deleted"),
    comment="知识库运营词条：来源、流转、决定及归一目标",
    **MYSQL_TABLE_OPTIONS,
)
