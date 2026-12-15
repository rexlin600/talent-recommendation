from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_intent = Table(
    "resume_intent",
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
        "is_primary",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="是否主意向 0 否、1 是",
    ),
    Column("expected_title", mysql.VARCHAR(192), comment="期望职位"),
    Column(
        "expected_city", mysql.VARCHAR(128), comment="期望城市对应的地区知识库标准名称"
    ),
    Column("expected_industry", mysql.VARCHAR(128), comment="期望行业"),
    Column(
        "expected_job_type",
        mysql.TINYINT(unsigned=True),
        comment="期望工作性质 1 全职、2 兼职、3 实习、4 不限、NULL 未记录或不能确认",
    ),
    Column("salary_text", mysql.VARCHAR(128), comment="期望薪资原文"),
    Column("salary_min", mysql.DECIMAL(12, 2), comment="期望薪资下限"),
    Column("salary_max", mysql.DECIMAL(12, 2), comment="期望薪资上限"),
    Column(
        "salary_currency",
        mysql.CHAR(3, charset="ascii", collation="ascii_bin"),
        comment="币种代码",
    ),
    Column(
        "salary_period",
        mysql.TINYINT(unsigned=True),
        comment="计薪周期 1 按月、2 按年、3 按日、4 按小时、NULL 未知",
    ),
    Column("salary_months", mysql.TINYINT(unsigned=True), comment="年薪月数"),
    Column(
        "notice_period_days",
        mysql.SMALLINT(unsigned=True),
        comment="到岗所需天数 0 随时",
    ),
    *audit_columns(),
    Column(
        "expected_position_concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        comment="期望岗位对应的标准职位编码",
    ),
    Column(
        "expected_industry_concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        comment="期望行业对应的标准行业编码",
    ),
    Column("expected_function", mysql.VARCHAR(128), comment="简历所述期望职能名称"),
    Column(
        "expected_function_concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        comment="期望职能对应的标准职能编码",
    ),
    Column(
        "expected_city_code",
        mysql.CHAR(6, charset="ascii", collation="ascii_bin"),
        comment="期望城市对应的地区知识库行政区划代码",
    ),
    Column("expected_city_raw", mysql.VARCHAR(128), comment="期望城市原文"),
    Column("work_arrangement", mysql.VARCHAR(128), comment="候选人明确说明的工作安排"),
    Column("preference_note", mysql.VARCHAR(500), comment="属于该意向的限制或偏好原文"),
    Column("available_on", mysql.DATE(), comment="候选人明确说明的最早到岗日期"),
    Column("reported_on", mysql.DATE(), comment="候选人明确注明的该意向日期"),
    Column(
        "preference",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        comment="意向倾向：preferred 首选、acceptable 可接受、excluded 明确排除、unspecified 未表态、NULL 未记录",
    ),
    Column(
        "night_shift_acceptance",
        mysql.TINYINT(unsigned=True),
        comment="夜班接受度：0 不接受、1 接受、NULL 未说明",
    ),
    Column(
        "rotating_shift_acceptance",
        mysql.TINYINT(unsigned=True),
        comment="轮班接受度：0 不接受、1 接受、NULL 未说明",
    ),
    Column(
        "travel_acceptance",
        mysql.TINYINT(unsigned=True),
        comment="出差接受度：0 不接受、1 接受、NULL 未说明",
    ),
    Column(
        "on_site_assignment_acceptance",
        mysql.TINYINT(unsigned=True),
        comment="驻场接受度：0 不接受、1 接受、NULL 未说明",
    ),
    Column(
        "max_travel_days_per_month",
        mysql.TINYINT(unsigned=True),
        comment="每月可接受出差天数上限",
    ),
    **MYSQL_TABLE_OPTIONS,
    comment="简历求职意向",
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
