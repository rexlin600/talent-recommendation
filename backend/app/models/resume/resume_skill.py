from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_skill = Table(
    "resume_skill",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column(
        "sort_no",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("skill_type", mysql.TINYINT(unsigned=True), nullable=False),
    Column("skill_name", mysql.VARCHAR(192), nullable=False),
    Column("concept_code", mysql.VARCHAR(64, collation="utf8mb4_bin")),
    Column(
        "proficiency_code",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("years_of_experience", mysql.DECIMAL(4, 1)),
    Column("last_used_date", mysql.DATE()),
    *audit_columns(),
    Column("source_proficiency_code", mysql.TINYINT(unsigned=True),
           comment="来源证据等级：0 未知、1 了解、2 掌握、3 熟练、4 精通、5 专家，NULL 未另存"),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_resume_skill_order",
    resume_skill.c.resume_id,
    resume_skill.c.is_deleted,
    resume_skill.c.sort_no,
    resume_skill.c.id,
)
Index(
    "idx_resume_skill_name",
    resume_skill.c.skill_type,
    resume_skill.c.skill_name,
    resume_skill.c.is_deleted,
    resume_skill.c.resume_id,
)
Index(
    "idx_resume_skill_concept",
    resume_skill.c.concept_code,
    resume_skill.c.is_deleted,
    resume_skill.c.resume_id,
)
