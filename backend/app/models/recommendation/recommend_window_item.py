from sqlalchemy import Column, Index, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.common.enums.recommendation_enums import RecommendationDecision
from app.models.table_columns import MYSQL_TABLE_OPTIONS, primary_id

from ._metadata import metadata

recommend_window_item = Table(
    "recommend_window_item",
    metadata,
    primary_id(),
    Column("window_id", mysql.BIGINT(), nullable=False, comment="所属推荐窗口 ID"),
    Column("talent_id", mysql.BIGINT(), nullable=False, comment="所属人才档案 ID"),
    Column(
        "match_id",
        mysql.BIGINT(),
        comment="关联的人岗匹配结果 ID，旧版未通过的核验记录可为空",
    ),
    Column(
        "profile_version",
        mysql.INTEGER(unsigned=True),
        comment="该记录绑定的人才画像版本",
    ),
    Column(
        "decision",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment=RecommendationDecision.__doc__,
    ),
    Column(
        "position",
        mysql.INTEGER(unsigned=True),
        comment="窗口内正式展示席位序号，无席位时为空",
    ),
    Column(
        "recall_score",
        mysql.DOUBLE(asdecimal=False),
        nullable=False,
        server_default=text("0"),
        comment="旧版融合分，新版固定为 0，不参与排序",
    ),
    Column(
        "full_rank",
        mysql.INTEGER(unsigned=True),
        comment="所有符合关键要求的人选的完整名次，含候补",
    ),
    Column(
        "evidence_digest",
        mysql.BINARY(32),
        comment="本人已采纳证据、岗位判据与适用期限摘要",
    ),
    Column(
        "route_hits",
        mysql.JSON(none_as_null=True),
        comment="同人各路命中、来源定位与路内名次",
    ),
    Column(
        "check_summary",
        mysql.JSON(none_as_null=True),
        comment="资格、缺件、待核原因和证据版本",
    ),
    Index("idx_rec_item_reverse", "talent_id", "window_id"),
    Index("idx_rec_item_reserve", "window_id", "decision", "full_rank"),
    UniqueConstraint("window_id", "talent_id", name="uk_recommend_window_talent"),
    UniqueConstraint("window_id", "position", name="uk_recommend_window_position"),
    Index("idx_recommend_window_item_match", "match_id"),
    comment="推荐窗口的人才去重、匹配结果和可见状态",
    **MYSQL_TABLE_OPTIONS,
)
