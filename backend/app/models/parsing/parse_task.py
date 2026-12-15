from enum import IntEnum

from sqlalchemy import CheckConstraint, Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata


class ParseBatchType(IntEnum):
    RESUME = 1
    JOB = 2


def _batch_tables(md):
    task = Table(
        "parse_task",
        md,
        primary_id(),
        Column(
            "batch_type",
            mysql.TINYINT(unsigned=True),
            nullable=False,
            comment="批次类型 1 简历、2 岗位",
        ),
        Column(
            "tenant_id",
            mysql.BIGINT(unsigned=True),
            nullable=False,
            server_default=text("0"),
            comment="租户 ID",
        ),
        Column(
            "batch_key",
            mysql.VARCHAR(128, collation="utf8mb4_bin"),
            comment="上传幂等键，单份录入可为空",
        ),
        Column("batch_label", mysql.VARCHAR(192), comment="批次展示名称"),
        Column(
            "submitted_at",
            mysql.DATETIME(fsp=3),
            nullable=False,
            server_default=text("CURRENT_TIMESTAMP(3)"),
            comment="批次提交时间",
        ),
        Column(
            "batch_status",
            mysql.TINYINT(unsigned=True),
            nullable=False,
            server_default=text("1"),
            comment="批次状态 1 已提交、2 处理中、3 全部成功、4 全部失败、5 部分成功或有取消、6 全部取消",
        ),
        *(
            Column(
                n,
                mysql.INTEGER(unsigned=True),
                nullable=False,
                server_default=text("0"),
                comment={
                    "total_count": "计入批次的输入数",
                    "succeeded_count": "最近尝试成功数",
                    "failed_count": "最近尝试失败数，不含取消",
                    "running_count": "用于计算批次进度的执行中数量",
                    "cancelled_count": "用于区分失败和取消的执行已取消数量",
                }[n],
            )
            for n in (
                "total_count",
                "succeeded_count",
                "failed_count",
                "running_count",
                "cancelled_count",
            )
        ),
        *audit_columns(),
        CheckConstraint("batch_type IN (1, 2)", name="ck_parse_task_type"),
        **MYSQL_TABLE_OPTIONS,
        comment="简历与岗位的解析批次任务",
    )
    Index("uk_parse_task_type_id", task.c.batch_type, task.c.id, unique=True)
    Index(
        "uk_parse_task_key",
        task.c.batch_type,
        task.c.tenant_id,
        task.c.batch_key,
        unique=True,
    )
    Index(
        "idx_parse_task_submitted",
        task.c.batch_type,
        task.c.tenant_id,
        task.c.is_deleted,
        task.c.submitted_at,
        task.c.id,
    )
    return task


parse_task = _batch_tables(metadata)
