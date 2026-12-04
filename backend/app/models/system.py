"""Shared MySQL persistence for exports and operation logs."""

from sqlalchemy import Column, Index, MetaData, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import (
    MYSQL_TABLE_OPTIONS,
    created_at_column,
    created_by_column,
    primary_id,
    state_column,
    updated_at_column,
)

metadata = MetaData()
_DOMAIN_COMMENT = "业务域 resume 简历，预留 job 职位、talent 人才"

sys_export = Table(
    "sys_export",
    metadata,
    primary_id(comment="主键"),
    state_column("domain", comment=_DOMAIN_COMMENT),
    state_column("kind", comment="导出格式 xlsx Excel 表格、zip 原件压缩包"),
    state_column(
        "status",
        comment="任务状态 pending 待执行、running 执行中、ready 已生成、failed 失败",
    ),
    Column("retry_of", mysql.BIGINT(), comment="原导出任务 ID"),
    Column(
        "item_count",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        comment="导出条目数",
    ),
    Column(
        "locked_by",
        mysql.CHAR(32, charset="ascii", collation="ascii_bin"),
        comment="领取任务的租约令牌",
    ),
    Column("lease_expire_at", mysql.DATETIME(fsp=3), comment="租约到期时间"),
    Column(
        "file_id",
        mysql.VARCHAR(128, collation="utf8mb4_bin"),
        comment="导出产物的对象存储键",
    ),
    Column("size_bytes", mysql.BIGINT(unsigned=True), comment="导出产物字节数"),
    Column("finished_at", mysql.DATETIME(fsp=3), comment="任务结束时间"),
    Column("error_message", mysql.VARCHAR(1000), comment="失败说明"),
    created_by_column(comment="申请人"),
    created_at_column(comment="申请时间"),
    updated_at_column(comment="最近更新时间"),
    comment="跨业务域异步导出任务",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_sys_export_pick",
    sys_export.c.domain,
    sys_export.c.status,
    sys_export.c.lease_expire_at,
    sys_export.c.id,
)
Index("idx_sys_export_domain", sys_export.c.domain, sys_export.c.id)

sys_export_item = Table(
    "sys_export_item",
    metadata,
    primary_id(comment="主键"),
    Column("export_id", mysql.BIGINT(), nullable=False, comment="导出任务 ID"),
    Column(
        "ordinal",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        comment="导出顺序 从 1 开始",
    ),
    Column(
        "subject_id", mysql.BIGINT(), nullable=False, comment="所属业务域内的对象 ID"
    ),
    Column("payload_cipher", mysql.MEDIUMBLOB(), comment="受理时固定的结构化资料密文"),
    Column(
        "file_id", mysql.VARCHAR(128, collation="utf8mb4_bin"), comment="原件文件 ID"
    ),
    Column("file_name", mysql.VARCHAR(256), comment="原件名称"),
    comment="导出任务的有序输入清单",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_sys_export_item_ordinal",
    sys_export_item.c.export_id,
    sys_export_item.c.ordinal,
    unique=True,
)

sys_operation_log = Table(
    "sys_operation_log",
    metadata,
    primary_id(comment="主键"),
    state_column("domain", comment=_DOMAIN_COMMENT),
    Column(
        "subject_id", mysql.BIGINT(), nullable=False, comment="所属业务域内的对象 ID"
    ),
    Column(
        "action",
        mysql.VARCHAR(64),
        nullable=False,
        comment="操作动作名称，如修改简历资料、确认档案并归属人才",
    ),
    Column("reason", mysql.VARCHAR(1000), comment="操作原因"),
    created_by_column(comment="操作人"),
    created_at_column(comment="操作时间"),
    comment="跨业务域操作日志",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_sys_operation_subject",
    sys_operation_log.c.domain,
    sys_operation_log.c.subject_id,
    sys_operation_log.c.id,
)

sys_talent_search_refresh = Table(
    "sys_talent_search_refresh",
    metadata,
    Column("talent_id", mysql.BIGINT(), primary_key=True, autoincrement=False),
    Column(
        "generation",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    Column(
        "applied_generation",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column(
        "vector_applied_generation",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("next_check_on", mysql.DATE()),
    Column("retry_at", mysql.DATETIME(fsp=3)),
    Column(
        "failures",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("vector_retry_at", mysql.DATETIME(fsp=3)),
    Column(
        "vector_failures",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    updated_at_column(),
    comment="人才检索索引同步状态，记录待办版本、失败重试和到期复查",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_sys_talent_search_retry",
    sys_talent_search_refresh.c.retry_at,
    sys_talent_search_refresh.c.updated_at,
)
Index(
    "idx_sys_talent_vector_retry",
    sys_talent_search_refresh.c.vector_retry_at,
    sys_talent_search_refresh.c.updated_at,
)
Index("idx_sys_talent_search_due", sys_talent_search_refresh.c.next_check_on)
