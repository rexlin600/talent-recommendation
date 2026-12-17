from sqlalchemy import Column, Computed, Index, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import (
    MYSQL_TABLE_OPTIONS,
    created_at_column,
    primary_id,
    state_column,
)

from ._metadata import _ascii, metadata
from .catalog import _CATALOG_COMMENT, _SUBJECT_TYPE_COMMENT

ops_kb_mapping_occurrence = Table(
    "ops_kb_mapping_occurrence",
    metadata,
    primary_id(comment="主键"),
    Column("subject_type", _ascii(24), nullable=False, comment=_SUBJECT_TYPE_COMMENT),
    Column("subject_id", mysql.BIGINT(), nullable=False, comment="所属业务对象 ID"),
    Column("source_resume_id", mysql.BIGINT(), comment="人才画像词条的证据简历 ID"),
    Column("job_portrait_token", _ascii(32), comment="该记录关联的岗位画像版本令牌"),
    Column("job_requirement_id", mysql.BIGINT(), comment="关联的岗位画像条件 ID"),
    Column(
        "job_requirement_term_id", mysql.BIGINT(), comment="关联的岗位画像条件子项 ID"
    ),
    Column(
        "path",
        _ascii(128),
        nullable=False,
        comment="字段路径，semantic. 语义片段，mention. 画像技能原词",
    ),
    Column(
        "source_field",
        _ascii(128),
        nullable=False,
        comment="原值字段路径或来源经历表、行及证据字段",
    ),
    Column("parse_task_id", mysql.BIGINT(), comment="来源解析任务 ID"),
    Column("catalog", _ascii(32), nullable=False, comment=_CATALOG_COMMENT),
    Column("original", mysql.VARCHAR(192), nullable=False, comment="脱敏原词"),
    Column(
        "term_key",
        mysql.VARCHAR(512, collation="utf8mb4_bin"),
        nullable=False,
        comment="原词规范化键，用于分组和检索",
    ),
    Column(
        "qualifiers",
        mysql.JSON(none_as_null=True),
        nullable=False,
        comment="词条适用限定，如学历层次、技能类型或发证机构",
    ),
    Column(
        "context", mysql.VARCHAR(256), nullable=False, comment="来源字段的脱敏上下文"
    ),
    state_column(
        "status",
        comment="处理状态，pending 待自动处理、manual 待人工、deferred 暂缓、ignored 忽略、mapped 已映射",
    ),
    Column("reference", _ascii(64), comment="命中的词条编码或 ID"),
    Column("candidate_name", mysql.VARCHAR(128), comment="候选人显示名称，经脱敏处理"),
    Column("review_id", mysql.BIGINT(), comment="关联的人工审核决定 ID"),
    Column(
        "effective_review_id",
        mysql.BIGINT(),
        comment="最近生效的审核事件 ID；历史未知时留空",
    ),
    Column("decision_action", mysql.VARCHAR(16), comment="最终决定动作快照"),
    Column("decision_source", mysql.VARCHAR(16), comment="最终决定来源快照"),
    Column("decided_at", mysql.DATETIME(fsp=3), comment="最终决定生效时间快照"),
    Column("target_name_snapshot", mysql.VARCHAR(192), comment="决定时的目标词条名称"),
    Column(
        "decision_reason_snapshot",
        mysql.VARCHAR(512),
        comment="生效决定或兼容历史原因快照",
    ),
    Column(
        "publish_alias",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="该决定是否发布正式别名",
    ),
    Column(
        "source_hash",
        _ascii(64),
        comment="来源字段、词库、原词、限定和上下文的 SHA-256 摘要，旧数据可为空",
    ),
    Column(
        "is_active",
        mysql.BOOLEAN(),
        nullable=False,
        server_default=text("1"),
        comment="记录有效标记，1 当前活动、0 历史记录",
    ),
    Column(
        "active_key",
        mysql.TINYINT(),
        Computed("IF(is_active, 1, NULL)"),
        comment="活动行取 1，历史行取 NULL，保证同一对象的同一路径最多一条活动记录",
    ),
    created_at_column(comment="创建时间"),
    Column("auto_revision", mysql.BIGINT(), comment="自动处理版本，人工处理后清空"),
    Column("review_note", mysql.VARCHAR(256), comment="处理结论或待人工原因"),
    Column(
        "mapping_method",
        mysql.VARCHAR(24),
        comment="归一方式 name alias rule judge manual 或历史未知",
    ),
    Column("issue_type", mysql.VARCHAR(32), comment="待决策原因分类"),
    Column("sense_key", _ascii(64), comment="适用范围与词义摘要"),
    Column(
        "suggestion_json",
        mysql.JSON(none_as_null=True),
        comment="待核实的同库目标与动作，不是生效映射",
    ),
    Column(
        "updated_at",
        mysql.DATETIME(fsp=3),
        nullable=False,
        server_default=text("CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)"),
        comment="最近更新",
    ),
    Index(
        "idx_mapping_reference",
        "catalog",
        "reference",
        "is_active",
        "subject_type",
        "subject_id",
    ),
    Index(
        "idx_mapping_issue", "is_active", "status", "issue_type", "catalog", "sense_key"
    ),
    comment="知识库词条映射出现项及其来源和处理状态",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_kb_mapping_active_path",
    ops_kb_mapping_occurrence.c.subject_type,
    ops_kb_mapping_occurrence.c.subject_id,
    ops_kb_mapping_occurrence.c.path,
    ops_kb_mapping_occurrence.c.active_key,
    unique=True,
)
Index(
    "idx_kb_mapping_queue",
    ops_kb_mapping_occurrence.c.subject_type,
    ops_kb_mapping_occurrence.c.is_active,
    ops_kb_mapping_occurrence.c.status,
    ops_kb_mapping_occurrence.c.catalog,
    ops_kb_mapping_occurrence.c.term_key,
    ops_kb_mapping_occurrence.c.id,
)
Index("idx_kb_mapping_review", ops_kb_mapping_occurrence.c.review_id)
Index("idx_kb_mapping_effective_review", ops_kb_mapping_occurrence.c.effective_review_id)

Index(
    "idx_mapping_terms",
    ops_kb_mapping_occurrence.c.is_active,
    ops_kb_mapping_occurrence.c.status,
    ops_kb_mapping_occurrence.c.catalog,
    ops_kb_mapping_occurrence.c.term_key,
    mysql_length={"term_key": 128},
)
