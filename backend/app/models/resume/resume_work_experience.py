from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_work_experience = Table(
    "resume_work_experience",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column(
        "sort_no",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("is_ongoing", mysql.TINYINT(unsigned=True)),
    Column("start_date", mysql.DATE()),
    Column("start_precision", mysql.TINYINT(unsigned=True)),
    Column("end_date", mysql.DATE()),
    Column("end_precision", mysql.TINYINT(unsigned=True)),
    Column("company_id", mysql.BIGINT()),
    Column("company_name", mysql.VARCHAR(192)),
    Column("position_title", mysql.VARCHAR(192)),
    Column("role_name", mysql.VARCHAR(192)),
    Column("industry_name", mysql.VARCHAR(128)),
    Column("employment_type", mysql.TINYINT(unsigned=True)),
    Column("department_name", mysql.VARCHAR(128)),
    Column("work_city", mysql.VARCHAR(128)),
    Column("team_size", mysql.INTEGER(unsigned=True)),
    Column("responsibilities", mysql.TEXT()),
    Column("work_content", mysql.TEXT()),
    Column("work_achievements", mysql.TEXT()),
    *audit_columns(),
    Column("position_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("industry_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("function_name", mysql.VARCHAR(128)),
    Column("function_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_resume_work_experience_order",
    resume_work_experience.c.resume_id,
    resume_work_experience.c.is_deleted,
    resume_work_experience.c.sort_no,
    resume_work_experience.c.id,
)
Index(
    "idx_resume_work_company",
    resume_work_experience.c.company_name,
    resume_work_experience.c.is_deleted,
    resume_work_experience.c.resume_id,
)
Index(
    "idx_resume_work_company_id",
    resume_work_experience.c.company_id,
    resume_work_experience.c.is_deleted,
    resume_work_experience.c.resume_id,
)
Index(
    "idx_resume_work_position",
    resume_work_experience.c.position_title,
    resume_work_experience.c.is_deleted,
    resume_work_experience.c.resume_id,
)
Index(
    "idx_resume_work_industry",
    resume_work_experience.c.industry_name,
    resume_work_experience.c.is_deleted,
    resume_work_experience.c.resume_id,
)
