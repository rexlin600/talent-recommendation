from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.common.enums.talent_enums import TalentState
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
        comment="求职状态 0 未知、1 求职中、2 在看机会、3 暂不考虑",
    ),
    Column(
        "job_search_status_source",
        mysql.TINYINT(unsigned=True),
        comment="求职状态来源 1 候选人表达、2 人工确认、3 系统推断",
    ),
    Column(
        "job_search_status_at", mysql.DATETIME(fsp=3), comment="求职状态确认或推断时间"
    ),
    Column("last_active_at", mysql.DATETIME(fsp=3)),
    Column(
        "state",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=TalentState.__doc__,
    ),
    Column("merged_into_talent_id", mysql.BIGINT()),
    Column(
        "contact_consent_status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="联系授权状态 0 未知、1 已同意、2 已撤回",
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
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_talent_tenant_state",
    talent.c.tenant_id,
    talent.c.is_deleted,
    talent.c.state,
    talent.c.id,
)
Index("idx_talent_merged", talent.c.merged_into_talent_id)
Index(
    "idx_talent_active",
    talent.c.is_deleted,
    talent.c.state,
    talent.c.last_active_at,
    talent.c.id,
)
Index(
    "idx_talent_job_search",
    talent.c.is_deleted,
    talent.c.state,
    talent.c.job_search_status,
    talent.c.last_active_at,
    talent.c.id,
)
