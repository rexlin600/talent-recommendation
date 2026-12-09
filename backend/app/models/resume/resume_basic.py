from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_basic = Table(
    "resume_basic",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("name", mysql.VARCHAR(128)),
    Column(
        "gender_code",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("3"),
    ),
    Column("ethnicity", mysql.VARCHAR(64)),
    Column("birth_year", mysql.SMALLINT(unsigned=True)),
    Column("birth_month", mysql.TINYINT(unsigned=True)),
    Column("current_location", mysql.VARCHAR(128)),
    Column(
        "current_city_code", mysql.VARCHAR(12, charset="ascii", collation="ascii_bin")
    ),
    Column("work_start_year", mysql.SMALLINT(unsigned=True)),
    *audit_columns(),
    Column("birth_day", mysql.TINYINT(unsigned=True)),
    Column("native_place", mysql.VARCHAR(128)),
    Column("political_status", mysql.VARCHAR(64)),
    Column("source_location_note", mysql.VARCHAR(128)),
    Column("work_start_year_inferred", mysql.TINYINT(unsigned=True)),
    Column("total_work_months", mysql.SMALLINT(unsigned=True)),
    Column("work_start_month", mysql.TINYINT(unsigned=True)),
    Column("ethnicity_raw", mysql.VARCHAR(64)),
    Column(
        "ethnicity_code",
        mysql.CHAR(2, charset="ascii", collation="ascii_bin"),
        comment="民族知识库标准编码",
    ),
    Column("current_location_raw", mysql.VARCHAR(128)),
    Column("work_duration_years", mysql.DECIMAL(4, 1), comment="人工维护的档案工作年限，单位年，保留一位小数"),
    Column("self_evaluation", mysql.TEXT(), comment="自我评价"),
    Column("contact_entries", mysql.JSON(none_as_null=True), comment="手机号、邮箱、微信记录，仅存密文与摘要"),
    **MYSQL_TABLE_OPTIONS,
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
