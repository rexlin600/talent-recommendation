from sqlalchemy import Column, Index, text
from sqlalchemy.dialects import mysql

from app.common.enums.job_enums import (
    EmploymentType,
    JobStatus,
    JobUrgency,
    RecruitmentPurpose,
    WorkMode,
)

from ._metadata import _job_id, _table

job_basic = _table(
    "job_basic",
    _job_id(),
    Column("title", mysql.VARCHAR(192), comment="原始岗位名称"),
    Column(
        "title_concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        comment="标准岗位编码，关联 kb_position；标准名称实时查询",
    ),
    Column(
        "source_job_no",
        mysql.VARCHAR(128, collation="utf8mb4_bin"),
        comment="来源岗位编号",
    ),
    Column(
        "company_name",
        mysql.VARCHAR(192),
        nullable=False,
        server_default=text("'未提及'"),
        comment="原始用人单位名称",
    ),
    Column("industry_name", mysql.VARCHAR(192), comment="原始行业名称"),
    Column(
        "industry_concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        comment="标准行业编码，关联 kb_industry；标准名称实时查询",
    ),
    Column(
        "employment_type",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="雇佣类型 1 全职、2 兼职、3 实习、4 合同用工",
    ),
    Column(
        "work_mode",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="办公方式 1 现场、2 混合、3 远程",
    ),
    Column(
        "position_coefficient",
        mysql.DECIMAL(8, 4),
        nullable=False,
        server_default=text("1.0"),
        comment="岗位系数",
    ),
    Column(
        "performance_coefficient",
        mysql.DECIMAL(8, 4),
        nullable=False,
        server_default=text("1.0"),
        comment="绩效系数",
    ),
    Column("planned_headcount", mysql.INTEGER(unsigned=True), comment="计划招聘人数"),
    Column(
        "urgency",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="紧急程度 1 普通、2 紧急、3 特急",
    ),
    Column(
        "recruitment_purpose",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="招聘性质 1 实际需求、2 人才储备",
    ),
    Column("expected_start_date", mysql.DATE(), comment="预计到岗日期"),
    Column(
        "status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=JobStatus.__doc__,
    ),
    Column("open_headcount", mysql.INTEGER(unsigned=True), comment="当前待招人数"),
    Column("headcount_change_note", mysql.TEXT(), comment="最近一次待招人数调整说明"),
    Column("recruiting_started_on", mysql.DATE(), comment="本轮招聘开始日期"),
    Column("recruiting_ends_on", mysql.DATE(), comment="本轮招聘截止日期"),
    comment="岗位基本信息、用工方式、招聘计划与当前缺口",
)
Index("uk_job_basic_job", job_basic.c.job_id, unique=True)
Index("idx_job_basic_title", job_basic.c.title, job_basic.c.is_deleted)
Index(
    "idx_job_basic_status",
    job_basic.c.status,
    job_basic.c.is_deleted,
    job_basic.c.job_id,
)
Index(
    "idx_job_basic_industry",
    job_basic.c.industry_concept_code,
    job_basic.c.is_deleted,
    job_basic.c.job_id,
)


JOB_BASIC_FACT_DEFAULTS = {
    "company_name": "未提及",
    "employment_type": EmploymentType.FULL_TIME,
    "work_mode": WorkMode.ON_SITE,
    "position_coefficient": 1,
    "performance_coefficient": 1,
    "urgency": JobUrgency.NORMAL,
    "recruitment_purpose": RecruitmentPurpose.DEMAND,
}
