from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import baseline_metadata

resume_award = Table(
    "resume_award",
    baseline_metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False, comment="简历 ID"),
    Column(
        "sort_no",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="展示顺序",
    ),
    Column("award_name", mysql.VARCHAR(192), nullable=False, comment="奖项或荣誉名称"),
    Column("issuer_name", mysql.VARCHAR(192), comment="授予单位"),
    Column("awarded_on", mysql.DATE(), comment="获奖日期"),
    Column("valid_until", mysql.DATE(), comment="原文标注的奖项有效期截止日期"),
    Column("description", mysql.VARCHAR(1000), comment="说明"),
    *audit_columns(),
    Column(
        "kind",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="记录类型 1 奖项、2 证书",
    ),
    Column(
        "perpetual",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="有效期 0 非长期、1 长期",
    ),
    Column("valid_from", mysql.DATE(), comment="有效期起始日期"),
    Column("certificate_id", mysql.BIGINT(), comment="标准证书 ID"),
    Column(
        "source_certificate_id",
        mysql.BIGINT(),
        comment="迁入证书的旧来源记录 ID，保留画像证据引用",
    ),
    Column("credential_scope", mysql.VARCHAR(128), comment="证照地域或许可范围原文"),
    Column("validity_note", mysql.VARCHAR(128), comment="历史证照有效期或状态原文"),
    **MYSQL_TABLE_OPTIONS,
    comment="简历奖项与证书",
)
Index(
    "idx_resume_award_order",
    resume_award.c.resume_id,
    resume_award.c.is_deleted,
    resume_award.c.sort_no,
    resume_award.c.id,
)
Index(
    "idx_resume_award_name",
    resume_award.c.award_name,
    resume_award.c.is_deleted,
    resume_award.c.resume_id,
)

Index(
    "uk_resume_award_source_certificate",
    resume_award.c.source_certificate_id,
    unique=True,
)
Index(
    "idx_resume_award_certificate",
    resume_award.c.kind,
    resume_award.c.certificate_id,
    resume_award.c.is_deleted,
    resume_award.c.valid_until,
    resume_award.c.resume_id,
)
