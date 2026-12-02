from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_language = Table(
    "resume_language",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column(
        "sort_no",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("language_name", mysql.VARCHAR(96), nullable=False),
    Column("ability_name", mysql.VARCHAR(64), comment="原文标注的语言能力维度"),
    Column("concept_code", mysql.VARCHAR(64, collation="utf8mb4_bin")),
    Column(
        "proficiency_code",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("proficiency_text", mysql.VARCHAR(64)),
    Column("valid_until", mysql.DATE()),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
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
