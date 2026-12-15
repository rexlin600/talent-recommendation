from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_project_experience = Table(
    "resume_project_experience",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False, comment="简历 ID"),
    Column("work_experience_id", mysql.BIGINT(), comment="工作经历 ID"),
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
        comment="进行状态 0 已结束、1 至今、NULL 未披露",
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
    Column("project_name", mysql.VARCHAR(192), comment="项目名称"),
    Column("company_id", mysql.BIGINT(), comment="项目相关公司 ID"),
    Column("company_name", mysql.VARCHAR(192), comment="项目相关公司名称"),
    Column("position_title", mysql.VARCHAR(192), comment="职位名称"),
    Column("role_name", mysql.VARCHAR(192), comment="角色名称"),
    Column("industry_name", mysql.VARCHAR(128), comment="行业名称"),
    Column("responsibilities", mysql.TEXT(), comment="职责"),
    Column("project_content", mysql.TEXT(), comment="项目内容"),
    Column("project_achievements", mysql.TEXT(), comment="项目成果"),
    Column("tech_stack", mysql.TEXT(), comment="技术栈"),
    *audit_columns(),
    Column(
        "position_concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        comment="该段经历对应的标准职位编码",
    ),
    Column(
        "industry_concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        comment="该段经历对应的标准行业编码",
    ),
    Column("function_name", mysql.VARCHAR(128), comment="该段经历所述的实际职能名称"),
    Column(
        "function_concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        comment="该段经历对应的标准职能编码",
    ),
    **MYSQL_TABLE_OPTIONS,
    comment="简历项目经历",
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
