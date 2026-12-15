from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _job_id, _table

job_duty = _table(
    "job_duty",
    _job_id(),
    Column("summary_text", mysql.VARCHAR(100), comment="岗位摘要，最多 100 字"),
    Column(
        "responsibilities",
        mysql.JSON(none_as_null=True),
        comment="有序岗位职责，字符串数组",
    ),
    Column(
        "work_context",
        mysql.JSON(none_as_null=True),
        comment="其他作业场景说明，字符串数组",
    ),
    Column("job_notes", mysql.TEXT(), comment="其他岗位职责补充说明"),
    comment="岗位职责、摘要和特殊工作场景",
)
Index("uk_job_duty_job", job_duty.c.job_id, unique=True)
