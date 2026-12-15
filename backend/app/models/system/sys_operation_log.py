from sqlalchemy import Column, Index, Table
from sqlalchemy.dialects import mysql

from app.models.table_columns import (
    MYSQL_TABLE_OPTIONS,
    created_at_column,
    created_by_column,
    primary_id,
    state_column,
)

from ._metadata import _DOMAIN_COMMENT, metadata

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
