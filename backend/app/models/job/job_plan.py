from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _job_id, _table

job_plan = _table(
    "job_plan",
    _job_id(),
    Column(
        "stage_type",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="阶段 0 通用说明、1 试用、2 试岗、3 培训",
    ),
    Column("summary_text", mysql.TEXT(), comment="跨用工阶段的统一说明"),
    Column("duration_value", mysql.DECIMAL(6, 2), comment="时长数值"),
    Column(
        "duration_unit",
        mysql.TINYINT(unsigned=True),
        comment="时长单位 1 小时、2 天、3 周、4 月、NULL 未记录或不能确认",
    ),
    Column(
        "pay_policy",
        mysql.TINYINT(unsigned=True),
        comment="薪酬方式 1 无薪、2 有薪、3 按正式薪资、NULL 未记录或不能确认",
    ),
    Column(
        "off_job_training",
        mysql.TINYINT(unsigned=True),
        comment="是否脱产培训 0 否、1 是、NULL 未记录或不能确认",
    ),
    Column("pay_description", mysql.VARCHAR(500), comment="该阶段薪酬说明"),
    Column(
        "assessment_items",
        mysql.JSON(none_as_null=True),
        comment="有序考核标准，字符串数组",
    ),
    Column("assessment_text", mysql.TEXT(), comment="考核说明"),
    Column("notes", mysql.TEXT(), comment="阶段补充说明"),
    comment="试用、试岗与培训安排",
)
Index(
    "uk_job_plan_job",
    job_plan.c.job_id,
    job_plan.c.stage_type,
    unique=True,
)
