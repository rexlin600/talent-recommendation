from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_link = Table(
    "resume_link",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False, comment="简历 ID"),
    Column(
        "sort_no",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="展示顺序",
    ),
    Column(
        "link_type",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="链接类型 1 个人主页、2 GitHub、3 作品集、4 论文或专利、5 其他",
    ),
    Column("title", mysql.VARCHAR(192), comment="标题"),
    Column("url", mysql.VARCHAR(1024), comment="链接地址"),
    Column(
        "file_id", mysql.VARCHAR(128, collation="utf8mb4_bin"), comment="作品文件 ID"
    ),
    Column("file_name", mysql.VARCHAR(256), comment="作品文件名称"),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
    comment="简历外部链接",
)
Index(
    "idx_resume_link_order",
    resume_link.c.resume_id,
    resume_link.c.is_deleted,
    resume_link.c.sort_no,
    resume_link.c.id,
)
