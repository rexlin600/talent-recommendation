from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_work_experience = Table(
    "resume_work_experience",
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
    Column("company_id", mysql.BIGINT(), comment="公司 ID"),
    Column("company_name", mysql.VARCHAR(192), comment="公司名称"),
    Column("position_title", mysql.VARCHAR(192), comment="职位名称"),
    Column("role_name", mysql.VARCHAR(192), comment="角色名称"),
    Column("industry_name", mysql.VARCHAR(128), comment="行业名称"),
    Column(
        "employment_type",
        mysql.TINYINT(unsigned=True),
        comment="雇佣类型 1 全职、2 兼职、3 实习、4 外包或派遣、5 自由职业、NULL 未记录或不能确认",
    ),
    Column("department_name", mysql.VARCHAR(128), comment="部门"),
    Column("work_city", mysql.VARCHAR(128), comment="工作城市"),
    Column("team_size", mysql.INTEGER(unsigned=True), comment="团队人数"),
    Column("responsibilities", mysql.TEXT(), comment="职责"),
    Column("work_content", mysql.TEXT(), comment="工作内容"),
    Column("work_achievements", mysql.TEXT(), comment="工作成果"),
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
    comment="简历工作经历",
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
