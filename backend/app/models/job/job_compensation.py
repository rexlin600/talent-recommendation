from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _job_id, _table

job_compensation = _table(
    "job_compensation",
    _job_id(),
    Column("salary_min", mysql.DECIMAL(12, 2), comment="薪资下限"),
    Column("salary_max", mysql.DECIMAL(12, 2), comment="薪资上限"),
    Column(
        "salary_currency",
        mysql.CHAR(3, charset="ascii", collation="ascii_bin"),
        comment="明确币种，未指定币种的新薪资默认 CNY（历史空值表示未知）",
    ),
    Column(
        "salary_period",
        mysql.TINYINT(unsigned=True),
        comment="计薪周期 1 按月、2 按年、3 按日、4 按小时、NULL 未记录或不能确认",
    ),
    Column("salary_notes", mysql.TEXT(), comment="薪资补充说明"),
    Column("benefit_notes", mysql.TEXT(), comment="福利补充说明"),
    Column(
        "benefits",
        mysql.JSON(none_as_null=True),
        comment="福利标签字符串数组，每项为项目/说明",
    ),
    comment="岗位薪资区间、计薪及福利标签",
)
Index("uk_job_compensation_job", job_compensation.c.job_id, unique=True)
