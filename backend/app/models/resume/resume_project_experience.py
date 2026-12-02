from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_project_experience = Table(
    "resume_project_experience",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("work_experience_id", mysql.BIGINT()),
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
    Column("project_name", mysql.VARCHAR(192)),
    Column("company_id", mysql.BIGINT()),
    Column("company_name", mysql.VARCHAR(192)),
    Column("position_title", mysql.VARCHAR(192)),
    Column("role_name", mysql.VARCHAR(192)),
    Column("industry_name", mysql.VARCHAR(128)),
    Column("responsibilities", mysql.TEXT()),
    Column("project_content", mysql.TEXT()),
    Column("project_achievements", mysql.TEXT()),
    Column("tech_stack", mysql.TEXT()),
    *audit_columns(),
    Column("position_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("industry_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("function_name", mysql.VARCHAR(128)),
    Column("function_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_resume_project_experience_order",
    resume_project_experience.c.resume_id,
    resume_project_experience.c.is_deleted,
    resume_project_experience.c.sort_no,
    resume_project_experience.c.id,
)
Index(
    "idx_resume_project_name",
    resume_project_experience.c.project_name,
    resume_project_experience.c.is_deleted,
    resume_project_experience.c.resume_id,
)
Index(
    "idx_resume_project_company_id",
    resume_project_experience.c.company_id,
    resume_project_experience.c.is_deleted,
    resume_project_experience.c.resume_id,
)
Index(
    "idx_resume_project_industry",
    resume_project_experience.c.industry_name,
    resume_project_experience.c.is_deleted,
    resume_project_experience.c.resume_id,
)
Index(
    "idx_resume_project_work",
    resume_project_experience.c.work_experience_id,
    resume_project_experience.c.is_deleted,
)
