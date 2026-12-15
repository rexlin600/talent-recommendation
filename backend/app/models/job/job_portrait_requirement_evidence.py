from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _ascii, _table

job_portrait_requirement_evidence = _table(
    "job_portrait_requirement_evidence",
    Column(
        "requirement_id", mysql.BIGINT(), nullable=False, comment="关联的岗位条件 ID"
    ),
    Column(
        "sort_order",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        comment="同一父记录下的稳定排序序号",
    ),
    Column(
        "source_table", _ascii(64), nullable=False, comment="该条引文对应的数据来源表"
    ),
    Column(
        "source_id", mysql.BIGINT(), nullable=False, comment="该条证据对应的来源记录 ID"
    ),
    Column(
        "source_field",
        _ascii(64),
        nullable=False,
        comment="证据在来源记录中对应的字段或字段路径",
    ),
    Column(
        "line_no",
        mysql.INTEGER(unsigned=True),
        comment="引文所在的原文行号，不能定位时为空",
    ),
    Column("quote", mysql.TEXT(), nullable=False, comment="岗位原始资料的证据引文"),
    Column(
        "source_hash",
        mysql.BINARY(32),
        nullable=False,
        comment="来源信息与引文内容的摘要，用于比对和去重",
    ),
    comment="岗位条件与原始资料的引文及定位证据",
)
Index(
    "uk_job_requirement_evidence_order",
    job_portrait_requirement_evidence.c.requirement_id,
    job_portrait_requirement_evidence.c.sort_order,
    unique=True,
)
