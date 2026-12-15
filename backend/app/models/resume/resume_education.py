from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_education = Table(
    "resume_education",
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
        "is_ongoing",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("2"),
        comment="就读状态 0 已结束、1 至今、2 未知",
    ),
    Column("start_date", mysql.DATE(), comment="开始日期"),
    Column(
        "start_precision",
        mysql.TINYINT(unsigned=True),
        comment="开始日期精度 1 年、2 月、3 日、NULL 未记录或不能确认",
    ),
    Column("end_date", mysql.DATE(), comment="结束日期"),
    Column(
        "end_precision",
        mysql.TINYINT(unsigned=True),
        comment="结束日期精度 1 年、2 月、3 日、NULL 未记录或不能确认",
    ),
    Column("school_id", mysql.BIGINT(), comment="院校 ID"),
    Column("school_name", mysql.VARCHAR(192), comment="院校名称"),
    Column("major_name", mysql.VARCHAR(192), comment="专业名称"),
    Column(
        "major_concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        comment="kb_major.major_code 标准专业编码",
    ),
    Column("degree_name", mysql.VARCHAR(80), comment="学位名称"),
    Column(
        "education_level",
        mysql.TINYINT(unsigned=True),
        comment="学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他、NULL 未记录或不能确认",
    ),
    Column(
        "is_full_time",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("2"),
        comment="是否全日制 0 否、1 是、2 未知",
    ),
    Column(
        "is_unified_admission",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("2"),
        comment="招生方式 0 非统招、1 统招、2 未知",
    ),
    *audit_columns(),
    Column("coursework", mysql.TEXT(), comment="主修课程原文"),
    Column("activity_description", mysql.TEXT(), comment="学习和校园经历"),
    **MYSQL_TABLE_OPTIONS,
    comment="简历教育经历",
)
Index(
    "idx_resume_education_order",
    resume_education.c.resume_id,
    resume_education.c.is_deleted,
    resume_education.c.sort_no,
    resume_education.c.id,
)
Index(
    "idx_resume_education_school",
    resume_education.c.school_name,
    resume_education.c.is_deleted,
    resume_education.c.resume_id,
)
Index(
    "idx_resume_education_school_id",
    resume_education.c.school_id,
    resume_education.c.is_deleted,
    resume_education.c.resume_id,
)
Index(
    "idx_resume_education_major",
    resume_education.c.major_name,
    resume_education.c.is_deleted,
    resume_education.c.resume_id,
)
Index(
    "idx_resume_education_major_concept",
    resume_education.c.major_concept_code,
    resume_education.c.is_deleted,
    resume_education.c.resume_id,
)
Index(
    "idx_resume_education_degree",
    resume_education.c.degree_name,
    resume_education.c.is_deleted,
    resume_education.c.resume_id,
)
Index(
    "idx_resume_education_level",
    resume_education.c.education_level,
    resume_education.c.is_deleted,
    resume_education.c.resume_id,
)
