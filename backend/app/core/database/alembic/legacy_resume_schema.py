"""Frozen tables used only by the historical résumé migrations."""

from sqlalchemy import Column, Index, MetaData, Table, text
from sqlalchemy.dialects import mysql

workflow_metadata = MetaData()


MYSQL_TABLE_OPTIONS = {
    "mysql_engine": "InnoDB",
    "mysql_charset": "utf8mb4",
    "mysql_collate": "utf8mb4_0900_ai_ci",
}


def primary_id():
    return Column("id", mysql.BIGINT(), primary_key=True, autoincrement=True)


def created_by_column(*, server_default=None):
    return Column(
        "created_by", mysql.VARCHAR(64), nullable=False, server_default=server_default
    )


def created_at_column():
    return Column(
        "created_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3)"),
    )


def updated_at_column():
    return Column(
        "updated_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)"),
    )


def state_column(name):
    return Column(
        name, mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"), nullable=False
    )


resume_ingest_batch = Table(
    "resume_ingest_batch",
    workflow_metadata,
    primary_id(),
    Column(
        "batch_key",
        mysql.CHAR(36, charset="ascii", collation="ascii_bin"),
        nullable=False,
    ),
    Column("channel_code", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("ingest_method", mysql.TINYINT(unsigned=True), nullable=False),
    Column("source_label", mysql.VARCHAR(192)),
    Column("file_count", mysql.SMALLINT(unsigned=True), nullable=False),
    state_column("state"),
    created_by_column(),
    created_at_column(),
    updated_at_column(),
    **MYSQL_TABLE_OPTIONS,
)
Index("uk_resume_ingest_batch_key", resume_ingest_batch.c.batch_key, unique=True)
Index(
    "idx_resume_ingest_batch_state",
    resume_ingest_batch.c.state,
    resume_ingest_batch.c.updated_at,
)


resume_ingest_item = Table(
    "resume_ingest_item",
    workflow_metadata,
    primary_id(),
    Column("batch_id", mysql.BIGINT(), nullable=False),
    Column("ordinal", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("file_name", mysql.VARCHAR(256), nullable=False),
    Column("sha256", mysql.CHAR(64, charset="ascii", collation="ascii_bin")),
    Column("size_bytes", mysql.BIGINT(unsigned=True), nullable=False),
    Column("file_id", mysql.VARCHAR(128, collation="utf8mb4_bin")),
    Column("resume_id", mysql.BIGINT()),
    Column("replayed", mysql.BOOLEAN(), nullable=False, server_default=text("0")),
    Column("error_code", mysql.VARCHAR(64, charset="ascii", collation="ascii_bin")),
    Column("error_message", mysql.VARCHAR(1000)),
    created_at_column(),
    updated_at_column(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_resume_ingest_item_ordinal",
    resume_ingest_item.c.batch_id,
    resume_ingest_item.c.ordinal,
    unique=True,
)


resume_archive = Table(
    "resume_archive",
    workflow_metadata,
    Column("resume_id", mysql.BIGINT(), primary_key=True, autoincrement=False),
    Column(
        "revision",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("draft_version_id", mysql.BIGINT()),
    Column("confirmed_version_id", mysql.BIGINT()),
    updated_at_column(),
    **MYSQL_TABLE_OPTIONS,
)


resume_archive_version = Table(
    "resume_archive_version",
    workflow_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("version_no", mysql.INTEGER(unsigned=True), nullable=False),
    state_column("source"),
    Column("parse_task_id", mysql.BIGINT()),
    Column("profile_cipher", mysql.MEDIUMBLOB(), nullable=False),
    Column("reason", mysql.VARCHAR(1000), nullable=False),
    created_by_column(),
    created_at_column(),
    Column("confirmed_at", mysql.DATETIME(fsp=3)),
    Column("confirmed_by", mysql.VARCHAR(64)),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_resume_archive_version_no",
    resume_archive_version.c.resume_id,
    resume_archive_version.c.version_no,
    unique=True,
)
Index("idx_resume_archive_parse_task", resume_archive_version.c.parse_task_id)


resume_operation_log = Table(
    "resume_operation_log",
    workflow_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("action", mysql.VARCHAR(64), nullable=False),
    Column("reason", mysql.VARCHAR(1000)),
    created_by_column(),
    created_at_column(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_resume_operation_order",
    resume_operation_log.c.resume_id,
    resume_operation_log.c.id,
)


resume_export = Table(
    "resume_export",
    workflow_metadata,
    primary_id(),
    state_column("kind"),
    state_column("status"),
    Column("retry_of", mysql.BIGINT()),
    Column("item_count", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("locked_by", mysql.CHAR(32, charset="ascii", collation="ascii_bin")),
    Column("lease_expire_at", mysql.DATETIME(fsp=3)),
    Column("file_id", mysql.VARCHAR(128, collation="utf8mb4_bin")),
    Column("size_bytes", mysql.BIGINT(unsigned=True)),
    Column("finished_at", mysql.DATETIME(fsp=3)),
    Column("error_message", mysql.VARCHAR(1000)),
    created_by_column(),
    created_at_column(),
    updated_at_column(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_resume_export_pick",
    resume_export.c.status,
    resume_export.c.lease_expire_at,
    resume_export.c.id,
)


resume_export_item = Table(
    "resume_export_item",
    workflow_metadata,
    primary_id(),
    Column("export_id", mysql.BIGINT(), nullable=False),
    Column("ordinal", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("version_id", mysql.BIGINT(), nullable=False),
    Column("file_id", mysql.VARCHAR(128, collation="utf8mb4_bin")),
    Column("file_name", mysql.VARCHAR(256)),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_resume_export_item_ordinal",
    resume_export_item.c.export_id,
    resume_export_item.c.ordinal,
    unique=True,
)


resume_cloud_file = Table(
    "resume_cloud_file",
    workflow_metadata,
    primary_id(),
    Column("parse_task_id", mysql.BIGINT(), nullable=False),
    Column("remote_name", mysql.VARCHAR(128, collation="utf8mb4_bin"), nullable=False),
    Column("remote_id", mysql.VARCHAR(192, collation="utf8mb4_bin")),
    state_column("state"),
    Column(
        "attempts",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column(
        "next_attempt_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3)"),
    ),
    updated_at_column(),
    created_at_column(),
    **MYSQL_TABLE_OPTIONS,
)
Index("uk_resume_cloud_file_name", resume_cloud_file.c.remote_name, unique=True)
Index(
    "idx_resume_cloud_file_pick",
    resume_cloud_file.c.state,
    resume_cloud_file.c.next_attempt_at,
    resume_cloud_file.c.id,
)
Index(
    "idx_resume_cloud_file_task",
    resume_cloud_file.c.parse_task_id,
    resume_cloud_file.c.state,
)


resume_draft_list_projection = Table(
    "resume_draft_list_projection",
    workflow_metadata,
    Column("version_id", mysql.BIGINT(), primary_key=True, autoincrement=False),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("profile_index", mysql.JSON(none_as_null=True), nullable=False),
    **MYSQL_TABLE_OPTIONS,
)


def _ascii(length):
    return mysql.VARCHAR(length, charset="ascii", collation="ascii_bin")


resume_mapping_occurrence = Table(
    "resume_mapping_occurrence",
    workflow_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("version_id", mysql.BIGINT(), nullable=False),
    Column("path", _ascii(128), nullable=False),
    Column("source_field", _ascii(128), nullable=False),
    Column("parse_task_id", mysql.BIGINT()),
    Column("catalog", _ascii(32), nullable=False),
    Column("original", mysql.VARCHAR(192), nullable=False),
    Column("term_key", mysql.VARCHAR(512, collation="utf8mb4_bin"), nullable=False),
    Column("qualifiers", mysql.JSON(none_as_null=True), nullable=False),
    Column("context", mysql.VARCHAR(256), nullable=False),
    state_column("status"),
    Column("reference", _ascii(64)),
    Column("candidate_name", mysql.VARCHAR(128)),
    Column("review_id", mysql.BIGINT()),
    created_at_column(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_resume_mapping_version_path",
    resume_mapping_occurrence.c.version_id,
    resume_mapping_occurrence.c.path,
    unique=True,
)
Index(
    "idx_resume_mapping_queue",
    resume_mapping_occurrence.c.status,
    resume_mapping_occurrence.c.catalog,
    resume_mapping_occurrence.c.term_key,
    resume_mapping_occurrence.c.id,
)
Index("idx_resume_mapping_review", resume_mapping_occurrence.c.review_id)

resume_mapping_review = Table(
    "resume_mapping_review",
    workflow_metadata,
    primary_id(),
    Column("request_key", _ascii(36), nullable=False),
    Column("request_hash", _ascii(64), nullable=False),
    Column("catalog", _ascii(32), nullable=False),
    state_column("action"),
    Column("reason", mysql.VARCHAR(1000), nullable=False),
    Column("result", mysql.JSON(none_as_null=True)),
    created_by_column(),
    created_at_column(),
    **MYSQL_TABLE_OPTIONS,
)
Index("uk_resume_mapping_request_key", resume_mapping_review.c.request_key, unique=True)

kb_mapping_catalog_lock = Table(
    "kb_mapping_catalog_lock",
    workflow_metadata,
    Column("catalog", _ascii(32), primary_key=True),
    **MYSQL_TABLE_OPTIONS,
)
