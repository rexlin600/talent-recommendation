from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _job_id, _table

job_work_content = _table(
    "job_work_content",
    _job_id(),
    Column("content_summary", mysql.VARCHAR(100), comment="工作内容摘要"),
    Column(
        "content_items",
        mysql.JSON(none_as_null=True),
        comment="有序工作内容，字符串数组",
    ),
    Column("content_notes", mysql.TEXT(), comment="其他工作内容说明"),
    comment="岗位的结构化工作内容",
)
Index("uk_job_work_content_job", job_work_content.c.job_id, unique=True)
