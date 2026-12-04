from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent = Table(
    "talent",
    metadata,
    primary_id(),
    Column(
        "tenant_id",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("resume_primary_id", mysql.BIGINT()),
    Column("resume_contact_phone_id", mysql.BIGINT()),
    Column("resume_contact_email_id", mysql.BIGINT()),
    Column("resume_contact_wechat_id", mysql.BIGINT()),
    Column(
        "job_search_status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("job_search_status_source", mysql.TINYINT(unsigned=True)),
    Column("job_search_status_at", mysql.DATETIME(fsp=3)),
    Column("last_active_at", mysql.DATETIME(fsp=3)),
    Column(
        "state", mysql.TINYINT(unsigned=True), nullable=False, server_default=text("1")
    ),
    Column("merged_into_talent_id", mysql.BIGINT()),
    Column(
        "contact_consent_status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("contact_consent_at", mysql.DATETIME(fsp=3)),
    Column(
        "do_not_contact",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("retention_until", mysql.DATE()),
    Column(
        "version",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    *audit_columns(),
    Index("idx_talent_tenant_state", "tenant_id", "is_deleted", "state", "id"),
    Index("idx_talent_merged", "merged_into_talent_id"),
    Index("idx_talent_active", "is_deleted", "state", "last_active_at", "id"),
    Index(
        "idx_talent_job_search",
        "is_deleted",
        "state",
        "job_search_status",
        "last_active_at",
        "id",
    ),
    **MYSQL_TABLE_OPTIONS,
)
