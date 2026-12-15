from sqlalchemy import Column, Index, select
from sqlalchemy.dialects import mysql

from ._metadata import _ascii, _job_id, _table
from .job import job

job_work_address = _table(
    "job_work_address",
    _job_id(),
    Column(
        "sort_order",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        comment="地址展示顺序，首条地址用作列表摘要",
    ),
    Column("work_city", mysql.VARCHAR(386), comment="用于检索的省市区组合展示名"),
    Column("province_name", mysql.VARCHAR(128), comment="工作省份"),
    Column("city_name", mysql.VARCHAR(128), comment="工作城市"),
    Column("district_name", mysql.VARCHAR(128), comment="工作区县"),
    Column("province_code", _ascii(12), comment="省级行政区划代码"),
    Column("city_code", _ascii(12), comment="市级行政区划代码"),
    Column("district_code", _ascii(12), comment="区县级行政区划代码"),
    Column("location_text", mysql.VARCHAR(300), comment="工作地点原文"),
    Column("address_detail", mysql.VARCHAR(300), comment="详细工作地址"),
    comment="岗位的有序工作地址",
)
Index(
    "uk_job_work_address_job",
    job_work_address.c.job_id,
    job_work_address.c.sort_order,
    unique=True,
)
Index(
    "idx_job_work_address_city",
    job_work_address.c.city_code,
    job_work_address.c.is_deleted,
    job_work_address.c.job_id,
)
Index(
    "idx_job_work_address_district",
    job_work_address.c.district_code,
    job_work_address.c.is_deleted,
    job_work_address.c.job_id,
)

job_primary_address = job_work_address.alias("job_primary_address")


def primary_job_address_id():
    return (
        select(job_work_address.c.id)
        .where(
            job_work_address.c.job_id == job.c.id, job_work_address.c.is_deleted == 0
        )
        .order_by(job_work_address.c.sort_order)
        .limit(1)
        .correlate(job)
        .scalar_subquery()
    )
