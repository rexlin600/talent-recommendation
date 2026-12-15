from sqlalchemy import Column, Computed, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, updated_at_column

from ._metadata import metadata

sys_talent_search_refresh = Table(
    "sys_talent_search_refresh",
    metadata,
    Column(
        "talent_id",
        mysql.BIGINT(),
        primary_key=True,
        autoincrement=False,
        comment="所属人才档案 ID",
    ),
    Column(
        "generation",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="需同步到检索索引的目标代次",
    ),
    Column(
        "applied_generation",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="词法索引已应用的代次",
    ),
    Column(
        "vector_applied_generation",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="向量索引已应用的代次",
    ),
    Column(
        "next_check_on", mysql.DATE(), comment="人才检索索引下次需要按日期重查的时间"
    ),
    Column("retry_at", mysql.DATETIME(fsp=3), comment="词法索引失败后最早可重试时间"),
    Column(
        "failures",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="词法索引连续同步失败次数",
    ),
    Column(
        "vector_retry_at", mysql.DATETIME(fsp=3), comment="向量索引失败后最早可重试时间"
    ),
    Column(
        "vector_failures",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="向量索引连续同步失败次数",
    ),
    updated_at_column(),
    # 数据库从投递代次算出到期时间，写入方只更新代次和重试时间。
    Column(
        "rec_lexical_due",
        mysql.DATETIME(fsp=3),
        Computed(
            "IF(generation > applied_generation, COALESCE(retry_at,'1000-01-01 00:00:00'), NULL)",
            persisted=False,
        ),
        comment="词法索引待投递时间，已同步时为空",
    ),
    Column(
        "rec_vector_due",
        mysql.DATETIME(fsp=3),
        Computed(
            "IF(generation > vector_applied_generation, COALESCE(vector_retry_at,'1000-01-01 00:00:00'), NULL)",
            persisted=False,
        ),
        comment="向量索引待投递时间，已同步时为空",
    ),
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

Index(
    "idx_rec_lexical_due",
    sys_talent_search_refresh.c.rec_lexical_due,
    sys_talent_search_refresh.c.talent_id,
)
Index(
    "idx_rec_vector_due",
    sys_talent_search_refresh.c.rec_vector_due,
    sys_talent_search_refresh.c.talent_id,
)
