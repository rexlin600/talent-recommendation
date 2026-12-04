from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_certificate = Table(
    "resume_certificate",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column(
        "sort_no",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("certificate_id", mysql.BIGINT()),
    Column("certificate_name", mysql.VARCHAR(192), nullable=False),
    Column("issuer_name", mysql.VARCHAR(192)),
    Column("issued_on", mysql.DATE()),
    Column("valid_from", mysql.DATE()),
    Column("valid_until", mysql.DATE()),
    Column("credential_scope", mysql.VARCHAR(128)),
    Column("validity_note", mysql.VARCHAR(128)),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_resume_certificate_order",
    resume_certificate.c.resume_id,
    resume_certificate.c.is_deleted,
    resume_certificate.c.sort_no,
    resume_certificate.c.id,
)
Index(
    "idx_resume_certificate_name",
    resume_certificate.c.certificate_name,
    resume_certificate.c.valid_until,
    resume_certificate.c.is_deleted,
    resume_certificate.c.resume_id,
)
Index(
    "idx_resume_certificate_id",
    resume_certificate.c.certificate_id,
    resume_certificate.c.is_deleted,
    resume_certificate.c.valid_until,
    resume_certificate.c.resume_id,
)
