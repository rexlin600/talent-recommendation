"""Per-domain outbox. Holds only version, delivery state and sanitized failure codes."""

from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, updated_at_column

from ._metadata import metadata

sys_search_publication = Table(
    "sys_search_publication",
    metadata,
    Column(
        "domain", mysql.VARCHAR(16), primary_key=True, comment="发布域，job 或 talent"
    ),
    Column(
        "tenant_id",
        mysql.BIGINT(unsigned=True),
        primary_key=True,
        comment="业务所属租户 ID",
    ),
    Column(
        "entity_id",
        mysql.BIGINT(),
        primary_key=True,
        autoincrement=False,
        comment="本域内的岗位或人才 ID",
    ),
    Column(
        "source_key", mysql.CHAR(64), nullable=False, comment="当前已发布文档的来源摘要"
    ),
    Column("observed_key", mysql.CHAR(64), comment="最近一次已核对的来源摘要"),
    Column("material_hash", mysql.CHAR(64), comment="排除发布标记后的有效内容摘要"),
    Column(
        "source_generation",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        comment="对应源数据的刷新代次",
    ),
    Column(
        "generation", mysql.BIGINT(), nullable=False, comment="本次发布分配的目标代次"
    ),
    Column(
        "withdrawn", mysql.BOOLEAN(), nullable=False, comment="是否已撤回主体的检索资格"
    ),
    Column(
        "es_generation",
        mysql.BIGINT(),
        nullable=False,
        server_default=text("0"),
        comment="ES 已确认可见的代次",
    ),
    Column("es_status", mysql.VARCHAR(16), nullable=False, comment="ES 写入或撤回状态"),
    Column(
        "vector_generation",
        mysql.BIGINT(),
        nullable=False,
        server_default=text("0"),
        comment="Milvus 已确认交付的代次",
    ),
    Column(
        "vector_status",
        mysql.VARCHAR(16),
        nullable=False,
        comment="向量交付、重试或撤回状态",
    ),
    Column(
        "vector_count",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        comment="该主体本代待交付的有效向量行数",
    ),
    Column(
        "failures",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="当前任务连续失败次数",
    ),
    Column("retry_at", mysql.DATETIME(fsp=3), comment="下次允许重试的时间"),
    Column("last_error", mysql.VARCHAR(96), comment="上次失败类型，不含输入原文"),
    updated_at_column(),
    comment="各域检索发布进度和可重试的向量交付记录",
    **MYSQL_TABLE_OPTIONS,
)
c = sys_search_publication.c
Index("idx_search_pending", c.vector_status, c.retry_at, c.updated_at)
