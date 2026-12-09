"""Knowledge mapping fields and decisions shared by business domains."""

from dataclasses import dataclass

from sqlalchemy import (
    Column,
    Computed,
    Index,
    MetaData,
    Table,
    UniqueConstraint,
    text,
)
from sqlalchemy.dialects import mysql

from app.models.table_columns import (
    MYSQL_TABLE_OPTIONS,
    created_at_column,
    created_by_column,
    primary_id,
    state_column,
)


@dataclass(frozen=True)
class Catalog:
    name: str
    reference: str
    label: str
    qualifier: str | None = None


CATALOGS = {
    "region": Catalog("kb_region", "region_code", "region_name"),
    "ethnicity": Catalog("kb_ethnicity", "ethnicity_code", "ethnicity_name"),
    "school": Catalog("kb_school", "id", "school_name"),
    "major": Catalog("kb_major", "major_code", "major_name", "catalog_kind"),
    "company": Catalog("kb_company", "id", "company_name"),
    "position": Catalog("kb_position", "concept_code", "concept_name"),
    "industry": Catalog("kb_industry", "concept_code", "concept_name"),
    "function": Catalog("kb_function", "concept_code", "concept_name"),
    "skill": Catalog("kb_skill", "concept_code", "concept_name", "skill_kind"),
    "language": Catalog("kb_language", "concept_code", "concept_name"),
    "certificate": Catalog("kb_certificate", "id", "certificate_name", "issuer_name"),
}

metadata = MetaData()
RESUME_MAPPING_SUBJECT = "resume"
TALENT_MAPPING_SUBJECT = "talent"
JOB_MAPPING_SUBJECT = "job"
_SUBJECT_TYPE_COMMENT = "业务对象类型，resume 简历、talent 人才画像、job 岗位画像"
_CATALOG_COMMENT = (
    "词库类型，school 院校、major 专业、company 企业、position 职位、"
    "industry 行业、function 职能、skill 技能、language 语言、certificate 证书资质、"
    "ethnicity 民族、region 地区"
)


def _ascii(length):
    return mysql.VARCHAR(length, charset="ascii", collation="ascii_bin")


kb_entity_listing = Table(
    "kb_entity_listing",
    metadata,
    primary_id(),
    Column("catalog", _ascii(16), nullable=False),
    Column("entity_id", mysql.BIGINT(), nullable=False),
    Column("listing_key", _ascii(48), nullable=False),
    Column("listing_name", mysql.VARCHAR(128), nullable=False),
    Column("edition_year", mysql.SMALLINT(unsigned=True), nullable=False),
    Column("rank_no", mysql.INTEGER(unsigned=True), nullable=False),
    Column(
        "is_tied",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    Column("source_url", mysql.VARCHAR(512), nullable=False),
    Column(
        "state", mysql.TINYINT(unsigned=True), nullable=False, server_default=text("1")
    ),
    Column(
        "is_deleted",
        mysql.BIGINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
    ),
    UniqueConstraint(
        "catalog",
        "entity_id",
        "listing_key",
        "edition_year",
        "is_deleted",
        name="uk_kb_entity_listing",
    ),
    **MYSQL_TABLE_OPTIONS,
)


audit_kb_mapping_occurrence = Table(
    "audit_kb_mapping_occurrence",
    metadata,
    primary_id(comment="主键"),
    Column("subject_type", _ascii(24), nullable=False, comment=_SUBJECT_TYPE_COMMENT),
    Column("subject_id", mysql.BIGINT(), nullable=False, comment="所属业务对象 ID"),
    Column("source_resume_id", mysql.BIGINT(), comment="人才画像词条的证据简历 ID"),
    Column("job_portrait_token", _ascii(32)),
    Column("job_requirement_id", mysql.BIGINT()),
    Column("job_requirement_term_id", mysql.BIGINT()),
    Column(
        "path",
        _ascii(128),
        nullable=False,
        comment="字段映射路径，semantic. 前缀用于兼容历史候选记录",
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
        comment="处理状态，pending 待审、deferred 暂缓、ignored 忽略、mapped 已映射",
    ),
    Column("reference", _ascii(64), comment="命中的词条编码或 ID"),
    Column("candidate_name", mysql.VARCHAR(128), comment="候选人显示名称，经脱敏处理"),
    Column("review_id", mysql.BIGINT(), comment="关联的人工审核决定 ID"),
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
    comment="知识库词条映射出现项及其来源和处理状态",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_kb_mapping_active_path",
    audit_kb_mapping_occurrence.c.subject_type,
    audit_kb_mapping_occurrence.c.subject_id,
    audit_kb_mapping_occurrence.c.path,
    audit_kb_mapping_occurrence.c.active_key,
    unique=True,
)
Index(
    "idx_kb_mapping_queue",
    audit_kb_mapping_occurrence.c.subject_type,
    audit_kb_mapping_occurrence.c.is_active,
    audit_kb_mapping_occurrence.c.status,
    audit_kb_mapping_occurrence.c.catalog,
    audit_kb_mapping_occurrence.c.term_key,
    audit_kb_mapping_occurrence.c.id,
)
Index("idx_kb_mapping_review", audit_kb_mapping_occurrence.c.review_id)

kb_facet = Table(
    "kb_facet",
    metadata,
    Column("version", mysql.INTEGER(unsigned=True), primary_key=True),
    Column("facet_code", _ascii(48), primary_key=True),
    Column("facet_name", mysql.VARCHAR(64), nullable=False),
    Column("dimension", _ascii(32), nullable=False),
    Column("pair_kind", _ascii(16), nullable=False),
    Column("value_kind", _ascii(20), nullable=False),
    Column("comparator", _ascii(24), nullable=False),
    Column("catalogs", mysql.JSON(), nullable=False),
    Column("allowed_uses", mysql.JSON(), nullable=False),
    Column("qualifier", _ascii(32)),
    Column("unit", _ascii(16)),
    **MYSQL_TABLE_OPTIONS,
)

kb_release = Table(
    "kb_release",
    metadata,
    Column(
        "version", mysql.INTEGER(unsigned=True), primary_key=True, autoincrement=True
    ),
    Column("change_summary", mysql.JSON(), nullable=False),
    created_by_column(),
    created_at_column(),
    **MYSQL_TABLE_OPTIONS,
)

kb_concept_edge = Table(
    "kb_concept_edge",
    metadata,
    Column("from_catalog", _ascii(32), primary_key=True),
    Column("from_ref", mysql.VARCHAR(64, collation="utf8mb4_bin"), primary_key=True),
    Column("relation", _ascii(24), primary_key=True),
    Column("to_catalog", _ascii(32), primary_key=True),
    Column("to_ref", mysql.VARCHAR(64, collation="utf8mb4_bin"), primary_key=True),
    Column("origin", _ascii(16), nullable=False),
    Column("allow_gate", mysql.BOOLEAN(), nullable=False, server_default=text("0")),
    Column("enabled", mysql.BOOLEAN(), nullable=False, server_default=text("1")),
    **MYSQL_TABLE_OPTIONS,
)

kb_concept_expansion = Table(
    "kb_concept_expansion",
    metadata,
    Column("lexicon_version", mysql.INTEGER(unsigned=True), primary_key=True),
    Column("req_catalog", _ascii(32), primary_key=True),
    Column("req_ref", mysql.VARCHAR(64, collation="utf8mb4_bin"), primary_key=True),
    Column("cand_catalog", _ascii(32), primary_key=True),
    Column("cand_ref", mysql.VARCHAR(64, collation="utf8mb4_bin"), primary_key=True),
    Column("grade", _ascii(16), nullable=False),
    Column("allow_gate", mysql.BOOLEAN(), nullable=False),
    **MYSQL_TABLE_OPTIONS,
)

audit_kb_mapping_review = Table(
    "audit_kb_mapping_review",
    metadata,
    primary_id(comment="主键"),
    Column("subject_type", _ascii(24), nullable=False, comment=_SUBJECT_TYPE_COMMENT),
    Column(
        "request_key",
        _ascii(36),
        nullable=False,
        comment="按业务对象类型去重的请求 UUID",
    ),
    Column(
        "request_hash",
        _ascii(64),
        nullable=False,
        comment="审核请求参数的 SHA-256 摘要",
    ),
    Column("catalog", _ascii(32), nullable=False, comment=_CATALOG_COMMENT),
    state_column(
        "action",
        comment="审核动作，bind 绑定已有词条、create 新增并绑定、ignore 忽略、defer 暂缓",
    ),
    Column("reason", mysql.VARCHAR(1000), nullable=False, comment="脱敏审核理由"),
    Column(
        "result",
        mysql.JSON(none_as_null=True),
        comment="审核回执、所选出现项及别名发布选项",
    ),
    created_by_column(comment="审核操作人"),
    created_at_column(comment="创建时间"),
    comment="知识库词条映射审核决定及幂等回执",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_kb_mapping_request_key",
    audit_kb_mapping_review.c.subject_type,
    audit_kb_mapping_review.c.request_key,
    unique=True,
)
