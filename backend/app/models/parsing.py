"""Common batch and per-attempt parse persistence (resume=1, job=2)."""

from enum import IntEnum

from sqlalchemy import (
    CheckConstraint,
    Column,
    ForeignKeyConstraint,
    Index,
    MetaData,
    Table,
    text,
)
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id


class ParseBatchType(IntEnum):
    RESUME = 1
    JOB = 2


metadata = MetaData()


def _ascii(length):
    return mysql.VARCHAR(length, charset="ascii", collation="ascii_bin")


def _batch_tables(md):
    task = Table(
        "parse_task",
        md,
        primary_id(),
        Column("batch_type", mysql.TINYINT(unsigned=True), nullable=False),
        Column(
            "tenant_id",
            mysql.BIGINT(unsigned=True),
            nullable=False,
            server_default=text("0"),
        ),
        Column("batch_key", mysql.VARCHAR(128, collation="utf8mb4_bin")),
        Column("batch_label", mysql.VARCHAR(192)),
        Column(
            "submitted_at",
            mysql.DATETIME(fsp=3),
            nullable=False,
            server_default=text("CURRENT_TIMESTAMP(3)"),
        ),
        Column(
            "batch_status",
            mysql.TINYINT(unsigned=True),
            nullable=False,
            server_default=text("1"),
        ),
        *(
            Column(
                n,
                mysql.INTEGER(unsigned=True),
                nullable=False,
                server_default=text("0"),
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


def _snapshot_table(md, instance_key="instance_id"):
    t = Table(
        "parse_snapshot",
        md,
        primary_id(),
        Column("batch_type", mysql.TINYINT(unsigned=True), nullable=False),
        Column("parse_task_id", mysql.BIGINT(), nullable=False),
        Column("instance_id", mysql.BIGINT(), key=instance_key, nullable=False),
        Column("input_id", mysql.BIGINT(), nullable=False),
        Column("source_version", mysql.VARCHAR(128, collation="utf8mb4_bin")),
        Column("source_sequence", mysql.BIGINT(unsigned=True)),
        Column("ingest_method", mysql.TINYINT(unsigned=True), nullable=False),
        Column("source_url", mysql.VARCHAR(1024)),
        Column("source_locator", mysql.JSON(none_as_null=True)),
        Column("source_updated_at", mysql.DATETIME(fsp=3)),
        Column(
            "received_at",
            mysql.DATETIME(fsp=3),
            nullable=False,
            server_default=text("CURRENT_TIMESTAMP(3)"),
        ),
        Column("input_text", mysql.MEDIUMTEXT()),
        Column("file_id", mysql.VARCHAR(128, collation="utf8mb4_bin")),
        Column("file_name", mysql.VARCHAR(256)),
        Column("mime_type", mysql.VARCHAR(128)),
        Column("file_extension", mysql.VARCHAR(32)),
        Column("size_bytes", mysql.BIGINT(unsigned=True)),
        Column("structured_content", mysql.JSON(none_as_null=True)),
        Column(
            "sha256",
            mysql.CHAR(64, charset="ascii", collation="ascii_bin"),
            nullable=False,
        ),
        Column(
            "attempt_no",
            mysql.INTEGER(unsigned=True),
            nullable=False,
            server_default=text("1"),
        ),
        Column(
            "status",
            mysql.TINYINT(unsigned=True),
            nullable=False,
            server_default=text("1"),
        ),
        Column("parser_version", mysql.VARCHAR(64)),
        Column("model_version", mysql.VARCHAR(64)),
        Column("locked_by", mysql.VARCHAR(64)),
        Column("lease_expire_at", mysql.DATETIME(fsp=3)),
        Column("retry_at", mysql.DATETIME(fsp=3)),
        Column("target_revision", mysql.INTEGER(unsigned=True)),
        Column("started_at", mysql.DATETIME(fsp=3)),
        Column("finished_at", mysql.DATETIME(fsp=3)),
        Column("failure_code", _ascii(64)),
        Column("failure_reason", mysql.VARCHAR(1000)),
        Column("raw_text", mysql.MEDIUMTEXT()),
        Column("parsed_json", mysql.JSON(none_as_null=True)),
        Column("field_confidence", mysql.JSON(none_as_null=True)),
        Column("quality_status", mysql.TINYINT(unsigned=True)),
        Column("quality_findings", mysql.JSON(none_as_null=True)),
        Column("evidence_context_id", mysql.BIGINT()),
        Column(
            "has_result",
            mysql.TINYINT(unsigned=True),
            nullable=False,
            server_default=text("0"),
        ),
        *audit_columns(),
        ForeignKeyConstraint(
            ["batch_type", "parse_task_id"],
            ["parse_task.batch_type", "parse_task.id"],
            name="fk_parse_snapshot_batch",
        ),
        **MYSQL_TABLE_OPTIONS,
    )
    Index(
        "uk_parse_snapshot_attempt",
        t.c.batch_type,
        t.c[instance_key],
        t.c.input_id,
        t.c.attempt_no,
        unique=True,
    )
    Index(
        "idx_parse_snapshot_task",
        t.c.batch_type,
        t.c.parse_task_id,
        t.c.is_deleted,
        t.c.input_id,
        t.c.attempt_no,
    )
    Index(
        "idx_parse_snapshot_pick",
        t.c.batch_type,
        t.c.status,
        t.c.is_deleted,
        t.c.lease_expire_at,
        t.c.id,
    )
    Index(
        "idx_parse_snapshot_input_version",
        t.c.batch_type,
        t.c[instance_key],
        t.c.source_version,
        t.c.attempt_no,
    )
    Index(
        "idx_parse_snapshot_input",
        t.c.batch_type,
        t.c.input_id,
        t.c.is_deleted,
        t.c.attempt_no,
    )
    return t


parse_task = _batch_tables(metadata)
parse_snapshot = _snapshot_table(metadata)


def domain_snapshot(instance_key):
    """Use domain API names for the shared instance_id; rows are scoped at DAO boundaries."""
    md = MetaData()
    parse_task.to_metadata(md)
    return _snapshot_table(md, instance_key)
