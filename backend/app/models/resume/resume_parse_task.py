from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.common.enums.resume_enums import ParseStatus
from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_parse_task = Table(
    "resume_parse_task",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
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
        comment=ParseStatus.__doc__,
    ),
    Column("parser_version", mysql.VARCHAR(64)),
    Column("locked_by", mysql.VARCHAR(64)),
    Column("lease_expire_at", mysql.DATETIME(fsp=3)),
    Column("retry_at", mysql.DATETIME(fsp=3), comment="最早重试时间"),
    Column(
        "target_revision", mysql.INTEGER(unsigned=True), comment="重试目标简历修订号"
    ),
    Column("started_at", mysql.DATETIME(fsp=3)),
    Column("finished_at", mysql.DATETIME(fsp=3)),
    Column("failure_code", mysql.VARCHAR(64, charset="ascii", collation="ascii_bin")),
    Column("failure_reason", mysql.VARCHAR(1000)),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_resume_parse_task_attempt",
    resume_parse_task.c.resume_id,
    resume_parse_task.c.attempt_no,
    unique=True,
)
Index(
    "idx_resume_parse_task_resume",
    resume_parse_task.c.resume_id,
    resume_parse_task.c.is_deleted,
    resume_parse_task.c.id,
)
Index(
    "idx_resume_parse_task_pick",
    resume_parse_task.c.status,
    resume_parse_task.c.is_deleted,
    resume_parse_task.c.lease_expire_at,
    resume_parse_task.c.id,
)
