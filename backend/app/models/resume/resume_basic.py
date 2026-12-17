from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_basic = Table(
    "resume_basic",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False, comment="简历 ID"),
    Column("name", mysql.VARCHAR(128), comment="姓名"),
    Column(
        "gender_code",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("3"),
        comment="性别 1 男、2 女、3 未知",
    ),
    Column("ethnicity", mysql.VARCHAR(64), comment="民族知识库标准名称"),
    Column("birth_year", mysql.SMALLINT(unsigned=True), comment="出生年份"),
    Column("birth_month", mysql.TINYINT(unsigned=True), comment="出生月份"),
    Column("current_location", mysql.VARCHAR(128), comment="地区知识库标准名称"),
    Column(
        "current_city_code",
        mysql.VARCHAR(12, charset="ascii", collation="ascii_bin"),
        comment="当前城市行政区划代码",
    ),
    Column("work_start_year", mysql.SMALLINT(unsigned=True), comment="首次工作年份"),
    *audit_columns(),
    Column("birth_day", mysql.TINYINT(unsigned=True), comment="出生日期的日"),
    Column("native_place", mysql.VARCHAR(128), comment="籍贯原文"),
    Column("political_status", mysql.VARCHAR(64), comment="政治面貌原文"),
    Column("source_location_note", mysql.VARCHAR(128), comment="未标注用途的地点原文"),
    Column(
        "work_start_year_inferred",
        mysql.TINYINT(unsigned=True),
        comment="首次工作年份是否推算：0 原文明确、1 根据工作经历推算、NULL 未说明",
    ),
    Column(
        "total_work_months",
        mysql.SMALLINT(unsigned=True),
        comment="截至工作经历最近确认日，合并有效任职区间后的累计整月数",
    ),
    Column(
        "work_start_month",
        mysql.TINYINT(unsigned=True),
        comment="首次工作月份 缺失时取1月",
    ),
    Column("ethnicity_raw", mysql.VARCHAR(64), comment="民族原文"),
    Column(
        "ethnicity_code",
        mysql.CHAR(2, charset="ascii", collation="ascii_bin"),
        comment="民族知识库标准编码",
    ),
    Column("current_location_raw", mysql.VARCHAR(128), comment="当前所在地原文"),
    Column(
        "work_duration_years",
        mysql.DECIMAL(4, 1),
        comment="人工维护的档案工作年限，单位年，保留一位小数",
    ),
    Column("self_evaluation", mysql.TEXT(), comment="自我评价"),
    Column(
        "contact_entries",
        mysql.JSON(none_as_null=True),
        comment="手机号、邮箱、微信记录，仅存密文与摘要",
    ),
    **MYSQL_TABLE_OPTIONS,
    comment="简历基本信息 每份文档最多一条有效记录",
)
Index(
    "uk_resume_basic_owner",
    resume_basic.c.resume_id,
    resume_basic.c.is_deleted,
    unique=True,
)
Index(
    "idx_resume_basic_name",
    resume_basic.c.is_deleted,
    resume_basic.c.name,
    resume_basic.c.resume_id,
)
Index(
    "idx_resume_basic_location",
    resume_basic.c.current_location,
    resume_basic.c.is_deleted,
    resume_basic.c.resume_id,
)
Index(
    "idx_resume_basic_city",
    resume_basic.c.current_city_code,
    resume_basic.c.is_deleted,
    resume_basic.c.resume_id,
)
