from sqlalchemy import CheckConstraint, Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_education = Table(
    "resume_education",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column(
        "sort_no",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column(
        "is_ongoing",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("2"),
    ),
    Column("start_date", mysql.DATE()),
    Column("start_precision", mysql.TINYINT(unsigned=True)),
    Column("end_date", mysql.DATE()),
    Column("end_precision", mysql.TINYINT(unsigned=True)),
    Column("school_id", mysql.BIGINT()),
    Column("school_name", mysql.VARCHAR(192)),
    Column("major_name", mysql.VARCHAR(192)),
    Column("major_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("degree_name", mysql.VARCHAR(80)),
    Column("education_level", mysql.TINYINT(unsigned=True)),
    Column(
        "is_full_time",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("2"),
    ),
    Column(
        "is_unified_admission",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("2"),
        comment="招生方式 0 非统招、1 统招、2 未知",
    ),
    *audit_columns(),
    Column("coursework", mysql.TEXT()),
    Column("activity_description", mysql.TEXT()),
    CheckConstraint("is_ongoing IN (0, 1, 2)", name="ck_resume_education_is_ongoing"),
    CheckConstraint(
        "is_full_time IN (0, 1, 2)", name="ck_resume_education_is_full_time"
    ),
    CheckConstraint(
        "is_unified_admission IN (0, 1, 2)",
        name="ck_resume_education_is_unified_admission",
    ),
    **MYSQL_TABLE_OPTIONS,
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
