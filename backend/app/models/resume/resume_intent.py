from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_intent = Table(
    "resume_intent",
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
        "is_primary",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("expected_title", mysql.VARCHAR(192)),
    Column("expected_city", mysql.VARCHAR(128)),
    Column("expected_industry", mysql.VARCHAR(128)),
    Column("expected_job_type", mysql.TINYINT(unsigned=True)),
    Column("salary_text", mysql.VARCHAR(128)),
    Column("salary_min", mysql.DECIMAL(12, 2)),
    Column("salary_max", mysql.DECIMAL(12, 2)),
    Column("salary_currency", mysql.CHAR(3, charset="ascii", collation="ascii_bin")),
    Column("salary_period", mysql.TINYINT(unsigned=True)),
    Column("salary_months", mysql.TINYINT(unsigned=True)),
    Column("notice_period_days", mysql.SMALLINT(unsigned=True)),
    *audit_columns(),
    Column("expected_position_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("expected_industry_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("expected_function", mysql.VARCHAR(128)),
    Column("expected_function_concept_code", mysql.CHAR(8, collation="utf8mb4_bin")),
    Column("expected_city_code", mysql.CHAR(6, charset="ascii", collation="ascii_bin")),
    Column("expected_city_raw", mysql.VARCHAR(128)),
    Column("work_arrangement", mysql.VARCHAR(128)),
    Column("preference_note", mysql.VARCHAR(500)),
    Column("available_on", mysql.DATE()),
    Column("reported_on", mysql.DATE()),
    Column("preference", mysql.VARCHAR(16, charset="ascii", collation="ascii_bin")),
    Column("night_shift_acceptance", mysql.TINYINT(unsigned=True)),
    Column("rotating_shift_acceptance", mysql.TINYINT(unsigned=True)),
    Column("travel_acceptance", mysql.TINYINT(unsigned=True)),
    Column("on_site_assignment_acceptance", mysql.TINYINT(unsigned=True)),
    Column("max_travel_days_per_month", mysql.TINYINT(unsigned=True)),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_resume_intent_order",
    resume_intent.c.resume_id,
    resume_intent.c.is_deleted,
    resume_intent.c.sort_no,
    resume_intent.c.id,
)
Index(
    "idx_resume_intent_city_title",
    resume_intent.c.expected_city,
    resume_intent.c.expected_title,
    resume_intent.c.is_deleted,
    resume_intent.c.resume_id,
)
Index(
    "idx_resume_intent_title",
    resume_intent.c.expected_title,
    resume_intent.c.is_deleted,
    resume_intent.c.resume_id,
)
Index(
    "idx_resume_intent_salary",
    resume_intent.c.salary_currency,
    resume_intent.c.salary_period,
    resume_intent.c.is_deleted,
    resume_intent.c.salary_min,
    resume_intent.c.resume_id,
)
