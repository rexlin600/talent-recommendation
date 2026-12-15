from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_language = Table(
    "resume_language",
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
    Column("language_name", mysql.VARCHAR(96), nullable=False, comment="语言名称"),
    Column("ability_name", mysql.VARCHAR(64), comment="原文标注的语言能力维度"),
    Column(
        "concept_code",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        comment="标准语言编码",
    ),
    Column(
        "proficiency_code",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="熟练度 0 未知、1 了解、2 掌握、3 熟练、4 精通、5 专家",
    ),
    Column("proficiency_text", mysql.VARCHAR(64), comment="语言等级原文"),
    Column("valid_until", mysql.DATE(), comment="语言等级或成绩到期日期"),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
    comment="简历语言能力",
)
Index(
    "idx_resume_language_order",
    resume_language.c.resume_id,
    resume_language.c.is_deleted,
    resume_language.c.sort_no,
    resume_language.c.id,
)
Index(
    "idx_resume_language_name",
    resume_language.c.language_name,
    resume_language.c.is_deleted,
    resume_language.c.resume_id,
)
