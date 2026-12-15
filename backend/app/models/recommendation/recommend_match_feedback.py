from sqlalchemy import Column, Table, UniqueConstraint
from sqlalchemy.dialects import mysql

from app.models.table_columns import (
    MYSQL_TABLE_OPTIONS,
    created_at_column,
    created_by_column,
    primary_id,
)

from ._metadata import metadata

recommend_match_feedback = Table(
    "recommend_match_feedback",
    metadata,
    primary_id(),
    Column(
        "window_item_id",
        mysql.BIGINT(),
        nullable=False,
        comment="所属推荐窗口候选条目 ID",
    ),
    Column(
        "request_key",
        mysql.VARCHAR(36, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="反馈请求幂等键，用于防止重复写入",
    ),
    Column("requirement_id", mysql.BIGINT(), comment="关联的岗位条件 ID"),
    Column(
        "kind",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="反馈类型：fit 整体匹配评价、follow_up 后续跟进、mapping 词条映射反馈、calibration 条件校准反馈",
    ),
    Column(
        "verdict",
        mysql.TINYINT(unsigned=True),
        comment="整体匹配评价：1 匹配、2 不匹配、3 信息不足；非 fit 逐条反馈必须为 NULL",
    ),
    Column(
        "reason", mysql.VARCHAR(500), nullable=False, comment="招聘人员登记的反馈理由"
    ),
    UniqueConstraint(
        "window_item_id", "request_key", name="uk_window_feedback_request"
    ),
    created_by_column(),
    created_at_column(),
    comment="逐条招聘反馈与整体验证历史",
    **MYSQL_TABLE_OPTIONS,
)
