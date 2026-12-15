from sqlalchemy import Column, Index, Table, UniqueConstraint, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_portrait_evidence = Table(
    "talent_portrait_evidence",
    metadata,
    primary_id(),
    Column("profile_id", mysql.BIGINT(), nullable=False, comment="所属人才画像 ID"),
    Column(
        "profile_version",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        comment="该记录绑定的人才画像版本",
    ),
    Column(
        "target_kind",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="证据目标类型：metric 画像指标、signal 职业信号、finding 画像结论",
    ),
    Column(
        "target_id",
        mysql.BIGINT(),
        nullable=False,
        comment="证据目标记录 ID；无独立记录的指标使用相应占位值",
    ),
    Column(
        "target_key",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        nullable=False,
        server_default=text("''"),
        comment="证据目标子键，如需定位到单个指标时使用",
    ),
    Column(
        "evidence_origin",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="证据来源方式：1 直接来自冻结的简历事实、2 来自已采纳的补充事实",
    ),
    Column("supplement_id", mysql.BIGINT(), comment="关联的人才画像补充采纳记录 ID"),
    Column(
        "source_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="来源记录类型，通常对应简历明细或原始材料",
    ),
    Column(
        "source_record_id",
        mysql.BIGINT(),
        nullable=False,
        comment="证据对应的来源记录 ID",
    ),
    Column(
        "source_resume_id", mysql.BIGINT(), nullable=False, comment="证据来源的简历 ID"
    ),
    Column(
        "source_revision",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        comment="证据所采用的来源简历修订号",
    ),
    Column(
        "source_field",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        comment="证据在来源记录中对应的字段或字段路径",
    ),
    Column("parse_snapshot_id", mysql.BIGINT(), comment="证据关联的简历解析快照 ID"),
    Column(
        "source_locator",
        mysql.VARCHAR(256),
        comment="证据在源文档中的位置，如页码、行号或字段路径",
    ),
    Column(
        "redacted_snippet", mysql.VARCHAR(500), comment="用于支持结论的脱敏证据片段"
    ),
    Column(
        "source_content_hash",
        mysql.BINARY(32),
        nullable=False,
        comment="来源内容摘要，用于检测证据对应内容是否变化",
    ),
    Column(
        "evidence_role",
        mysql.VARCHAR(24, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="证据用途：original 原文证据、support 支持依据、comparison 比较或交叉核验依据",
    ),
    Column(
        "evidence_key",
        mysql.BINARY(32),
        nullable=False,
        comment="同一目标下用于证据去重的摘要键",
    ),
    *audit_columns(),
    UniqueConstraint(
        "profile_id",
        "profile_version",
        "target_kind",
        "target_id",
        "target_key",
        "evidence_key",
        name="uk_talent_profile_evidence_item",
    ),
    comment="画像结论与简历修订及原文证据的关联",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_talent_profile_evidence_owner",
    talent_portrait_evidence.c.profile_id,
    talent_portrait_evidence.c.profile_version,
    talent_portrait_evidence.c.target_kind,
    talent_portrait_evidence.c.target_id,
    talent_portrait_evidence.c.is_deleted,
)
Index(
    "idx_talent_profile_evidence_supplement",
    talent_portrait_evidence.c.supplement_id,
    talent_portrait_evidence.c.is_deleted,
)
Index(
    "idx_talent_profile_evidence_source",
    talent_portrait_evidence.c.source_resume_id,
    talent_portrait_evidence.c.source_revision,
    talent_portrait_evidence.c.is_deleted,
    talent_portrait_evidence.c.profile_id,
)
