from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _job_id, _table

job_qualification = _table(
    "job_qualification",
    _job_id(),
    Column("qualification_summary", mysql.VARCHAR(100), comment="任职资格摘要"),
    Column(
        "qualifications",
        mysql.JSON(none_as_null=True),
        comment="有序任职资格，字符串数组",
    ),
    Column("qualification_notes", mysql.TEXT(), comment="任职资格其他说明"),
    comment="岗位任职资格的摘要、结构化条目与说明",
)
Index("uk_job_qualification_job", job_qualification.c.job_id, unique=True)
