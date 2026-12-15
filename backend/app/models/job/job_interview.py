from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _job_id, _table

job_interview = _table(
    "job_interview",
    _job_id(),
    Column(
        "round_no",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        comment="面试轮次从 1 起算，0 表示通用说明",
    ),
    Column("process_summary", mysql.TEXT(), comment="跨轮次的统一面试说明"),
    Column(
        "mode",
        mysql.TINYINT(unsigned=True),
        comment="面试方式 1 现场、2 视频、3 电话、NULL 未记录或不能确认",
    ),
    Column(
        "contact_id",
        mysql.BIGINT(),
        comment="招聘联系人 ID，仅可引用同一岗位 job_contact 记录",
    ),
    Column("location_text", mysql.VARCHAR(300), comment="面试地点或会议入口说明"),
    Column("schedule_text", mysql.VARCHAR(300), comment="面试预约和时间说明"),
    Column("feedback_time", mysql.VARCHAR(300), comment="面试反馈时间或相对时限"),
    Column("materials", mysql.TEXT(), comment="面试材料"),
    Column("notes", mysql.TEXT(), comment="面试补充说明"),
    comment="面试安排和轮次要求",
)
Index(
    "uk_job_interview_job",
    job_interview.c.job_id,
    job_interview.c.round_no,
    unique=True,
)
