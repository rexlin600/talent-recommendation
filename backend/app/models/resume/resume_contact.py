from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_contact = Table(
    "resume_contact",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column(
        "sort_no",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("contact_type", mysql.TINYINT(unsigned=True), nullable=False),
    Column("value_cipher", mysql.VARBINARY(2048), nullable=False),
    Column("value_hash", mysql.BINARY(32), nullable=False),
    Column(
        "key_version",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
    ),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_resume_contact_order",
    resume_contact.c.resume_id,
    resume_contact.c.is_deleted,
    resume_contact.c.sort_no,
    resume_contact.c.id,
)
Index(
    "idx_resume_contact_value",
    resume_contact.c.contact_type,
    resume_contact.c.key_version,
    resume_contact.c.value_hash,
    resume_contact.c.is_deleted,
    resume_contact.c.resume_id,
)
