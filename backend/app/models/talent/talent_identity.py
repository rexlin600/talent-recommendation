from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_identity = Table(
    "talent_identity",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False, comment="人才 ID"),
    Column(
        "key_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="线索类型 PHONE 手机号、EMAIL 邮箱、WECHAT 微信号、SCHOOL_NAME 学校、COMPANY_NAME 公司、PROJECT_NAME 项目",
    ),
    Column(
        "key_variant",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="指纹变体 E164 手机号、EXACT 邮箱或微信号、CASEFOLD 邮箱、TEXT_EXACT 名称",
    ),
    Column(
        "strength",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("2"),
        comment="线索强度 1 强、2 中、3 弱",
    ),
    Column(
        "key_version",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="指纹规则版本",
    ),
    Column(
        "key_hash", mysql.BINARY(32), nullable=False, comment="指纹 HMAC-SHA256 摘要"
    ),
    Column("period_start", mysql.INTEGER(unsigned=True), comment="经历开始年月"),
    Column("period_end", mysql.INTEGER(unsigned=True), comment="经历结束年月"),
    Column(
        "is_ongoing",
        mysql.TINYINT(unsigned=True),
        comment="经历状态 0 已结束、1 至今、NULL 未说明或不适用",
    ),
    Column(
        "source_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="来源表名",
    ),
    Column("source_record_id", mysql.BIGINT(), nullable=False, comment="来源记录 ID"),
    Column("source_resume_id", mysql.BIGINT(), nullable=False, comment="来源简历 ID"),
    Column(
        "verification_state",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="线索核验状态 1 来源记录、2 人工核对、3 本人或可信渠道已核验",
    ),
    Column(
        "state",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment="线索状态 1 有效、2 已替代、3 已撤回",
    ),
    Column(
        "observed_at", mysql.DATETIME(fsp=3), nullable=False, comment="来源观察时间"
    ),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
    comment="已归属人才的可检索身份指纹和明细来源",
)
Index(
    "uk_talent_identity_evidence",
    talent_identity.c.talent_id,
    talent_identity.c.key_type,
    talent_identity.c.key_variant,
    talent_identity.c.key_version,
    talent_identity.c.key_hash,
    talent_identity.c.source_type,
    talent_identity.c.source_record_id,
    talent_identity.c.is_deleted,
    unique=True,
)
Index(
    "idx_talent_identity_lookup",
    talent_identity.c.key_type,
    talent_identity.c.key_variant,
    talent_identity.c.key_version,
    talent_identity.c.key_hash,
    talent_identity.c.is_deleted,
    talent_identity.c.state,
    talent_identity.c.talent_id,
)
Index(
    "idx_talent_identity_talent",
    talent_identity.c.talent_id,
    talent_identity.c.is_deleted,
    talent_identity.c.state,
)
Index(
    "idx_talent_identity_resume",
    talent_identity.c.source_resume_id,
    talent_identity.c.is_deleted,
    talent_identity.c.state,
)
