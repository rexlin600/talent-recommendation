from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _job_id, _table

job_onboarding = _table(
    "job_onboarding",
    _job_id(),
    Column(
        "need_offer",
        mysql.TINYINT(unsigned=True),
        comment="是否需发 Offer 0 否、1 是、NULL 未记录或不能确认",
    ),
    Column(
        "items", mysql.JSON(none_as_null=True), comment="入职需要携带的材料，字符串数组"
    ),
    Column("notes", mysql.TEXT(), comment="入职步骤、时间节点及其他说明"),
    comment="入职要求与有序事项",
)
Index("uk_job_onboarding_job", job_onboarding.c.job_id, unique=True)
