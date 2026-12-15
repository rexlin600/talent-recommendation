from sqlalchemy import Column, Index, Table, UniqueConstraint
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, primary_id

from ._metadata import metadata

recommend_match_item = Table(
    "recommend_match_item",
    metadata,
    primary_id(),
    Column(
        "window_item_id",
        mysql.BIGINT(),
        nullable=False,
        comment="所属推荐窗口候选条目 ID",
    ),
    Column(
        "requirement_id", mysql.BIGINT(), nullable=False, comment="关联的岗位条件 ID"
    ),
    Column(
        "facet_code",
        mysql.VARCHAR(48, charset="ascii", collation="ascii_bin"),
        comment="对应的画像字段编码",
    ),
    Column(
        "verdict",
        mysql.VARCHAR(12, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="条件核验结论：supported 满足、partial 部分满足、gap 不满足、unknown 证据不足",
    ),
    Column(
        "qualification",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="是否为硬性资格核验项：0 否、1 是",
    ),
    Column(
        "label",
        mysql.VARCHAR(192),
        nullable=False,
        comment="匹配核验时的岗位条件文案快照",
    ),
    Column(
        "result",
        mysql.JSON(none_as_null=True),
        nullable=False,
        comment="逐条匹配结果、人才事实与可追溯证据快照",
    ),
    UniqueConstraint("window_item_id", "requirement_id", name="uk_window_requirement"),
    Index("idx_match_item_requirement", "requirement_id", "verdict"),
    comment="推荐窗口中各资格结论的逐条岗位条件与证据快照",
    **MYSQL_TABLE_OPTIONS,
)
