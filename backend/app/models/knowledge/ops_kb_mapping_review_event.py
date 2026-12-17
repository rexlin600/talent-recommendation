from sqlalchemy import Column, Index, Table
from sqlalchemy.dialects import mysql

from app.models.table_columns import (
    MYSQL_TABLE_OPTIONS,
    created_at_column,
    created_by_column,
    primary_id,
    state_column,
)

from ._metadata import _ascii, metadata
from .catalog import _CATALOG_COMMENT, _SUBJECT_TYPE_COMMENT

ops_kb_mapping_review_event = Table(
    "ops_kb_mapping_review_event",
    metadata,
    primary_id(comment="主键"),
    Column("subject_type", _ascii(24), nullable=False, comment=_SUBJECT_TYPE_COMMENT),
    Column(
        "request_key",
        _ascii(36),
        nullable=False,
        comment="按业务对象类型去重的请求 UUID",
    ),
    Column(
        "request_hash",
        _ascii(64),
        nullable=False,
        comment="审核请求参数的 SHA-256 摘要",
    ),
    Column("catalog", _ascii(32), nullable=False, comment=_CATALOG_COMMENT),
    state_column(
        "action",
        comment="单次映射、自动归一或目录维护动作",
    ),
    Column("reason", mysql.VARCHAR(1000), nullable=False, comment="脱敏审核理由"),
    Column(
        "result",
        mysql.JSON(none_as_null=True),
        comment="审核回执、所选出现项及别名发布选项",
    ),
    Column(
        "decision_source",
        mysql.VARCHAR(16),
        nullable=False,
        server_default="manual",
        comment="决策来源 rule judge manual",
    ),
    Column("target_reference", _ascii(64), comment="生效目标"),
    Column(
        "decision_scope",
        mysql.VARCHAR(16),
        nullable=False,
        server_default="local",
        comment="local 局部 catalog 全局",
    ),
    Index("idx_review_target", "catalog", "target_reference", "id"),
    created_by_column(comment="审核操作人"),
    created_at_column(comment="创建时间"),
    comment="知识库词条映射审核决定及幂等回执",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_kb_mapping_request_key",
    ops_kb_mapping_review_event.c.subject_type,
    ops_kb_mapping_review_event.c.request_key,
    unique=True,
)
