from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _job_id, _table

job_work_time = _table(
    "job_work_time",
    _job_id(),
    Column("schedule_text", mysql.TEXT(), comment="工作时间摘要"),
    Column("start_time", mysql.TIME(), comment="本地上班时刻"),
    Column("end_time", mysql.TIME(), comment="本地下班时刻，早于上班时刻表示跨午夜"),
    Column("break_text", mysql.TEXT(), comment="午休或工间休息时段说明"),
    Column("rest_text", mysql.TEXT(), comment="休息安排说明"),
    comment="原始岗位事实的工作时间和休息安排",
)
Index("uk_job_work_time_job", job_work_time.c.job_id, unique=True)
