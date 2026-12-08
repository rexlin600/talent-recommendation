"""Typed outputs for an independently generated, source-pinned job portrait."""

from datetime import datetime
from decimal import Decimal
from typing import Literal

from pydantic import Field, field_validator, model_validator

from app.common.enums.job_enums import JobPortraitState
from app.common.facets import FACETS, facet_for_job_kind
from app.schemas.job import JobData, JobNotice
from app.schemas.resume.profile import RecordId

PortraitTier = Literal["hard", "preferred", "tag"]
LegacyPortraitTier = Literal["required", "bonus", "requirement"]
JobPortraitDimensionKey = Literal[
    "basic",
    "intent",
    "industry_role",
    "skill_method",
    "certificate",
    "language",
    "risk",
]

_LEGACY_TIERS: dict[str, PortraitTier] = {
    "required": "hard",
    "bonus": "preferred",
    "requirement": "tag",
}


def canonical_portrait_tier(value: PortraitTier | LegacyPortraitTier) -> PortraitTier:
    if value in ("hard", "preferred", "tag"):
        return value
    return _LEGACY_TIERS[value]


PortraitBasis = Literal["explicit", "inferred"]
PortraitKind = Literal[
    "education",
    "education_mode",
    "school_tier",
    "current_location",
    "candidate_stage",
    "work_years",
    "major",
    "skill",
    "tool",
    "method",
    "language",
    "certificate",
    "industry",
    "company",
    "business_domain",
    "client_sector",
    "role",
    "function",
    "responsibility_scope",
    "experience",
    "project",
    "achievement",
    "work_city",
    "work_mode",
    "work_schedule",
    "availability",
    "employment_type",
    "salary",
    "risk",
    "other",
]


class JobPortraitEvidence(JobData):
    source_table: str
    source_id: RecordId
    field: str
    quote: str
    line_no: int | None = Field(default=None, ge=1)

    @field_validator("source_id", mode="before")
    @classmethod
    def serialize_source_id(cls, value):
        return str(value) if isinstance(value, int) else value


class JobPortraitType(JobData):
    kind: PortraitKind
    label: str
    facet_code: str
    facet_name: str


class JobPortraitDimension(JobData):
    key: JobPortraitDimensionKey
    label: str
    types: list[JobPortraitType]


_JOB_DIMENSION_LABELS: dict[JobPortraitDimensionKey, str] = {
    "basic": "基本信息",
    "intent": "求职意向",
    "industry_role": "行业与岗位",
    "skill_method": "技能与方法",
    "certificate": "证书",
    "language": "语言",
    "risk": "风险",
}
_JOB_TYPES_BY_DIMENSION: dict[JobPortraitDimensionKey, dict[PortraitKind, str]] = {
    "basic": {
        "education": "最低学历",
        "major": "专业",
        "education_mode": "学历形式",
        "school_tier": "院校目录属性",
        "current_location": "当前居住地",
        "work_years": "工作年限",
        "candidate_stage": "候选人阶段",
    },
    "intent": {
        "work_city": "工作地点",
        "work_mode": "办公方式",
        "employment_type": "用工类型",
        "work_schedule": "工作时间",
        "availability": "到岗时间",
        "salary": "薪资",
    },
    "industry_role": {
        "industry": "从事行业",
        "role": "从事岗位",
        "company": "从事企业",
        "business_domain": "业务与产品",
        "client_sector": "客户与服务场景",
        "function": "职责与职能",
        "responsibility_scope": "责任与管理范围",
        "experience": "相关经历",
        "project": "项目经历",
        "achievement": "个人成果",
        "other": "其他岗位要求",
    },
    "skill_method": {
        "skill": "专业技能",
        "tool": "工具",
        "method": "方法",
    },
    "certificate": {"certificate": "证书与执业资格"},
    "language": {"language": "语种与等级"},
    "risk": {"risk": "风险核验"},
}
PORTRAIT_DIMENSIONS = tuple(
    JobPortraitDimension(
        key=dimension,
        label=label,
        types=[
            JobPortraitType(
                kind=kind,
                label=type_label,
                facet_code=code,
                facet_name=FACETS[code].name,
            )
            for kind, type_label in _JOB_TYPES_BY_DIMENSION[dimension].items()
            for code in (facet_for_job_kind(kind),)
        ],
    )
    for dimension, label in _JOB_DIMENSION_LABELS.items()
)
PORTRAIT_KIND_DIMENSIONS = {
    kind: dimension
    for dimension, types in _JOB_TYPES_BY_DIMENSION.items()
    for kind in types
}
RECENCY_KINDS = {
    "industry",
    "role",
    "function",
    "project",
    "experience",
    "skill",
    "tool",
    "method",
}


PortraitPriority = Literal[1, 2, 3]
PortraitUse = Literal["qualification", "recall", "ranking", "opportunity", "review"]


class _FacetFields(JobData):
    facet_code: str | None = Field(default=None, max_length=48)
    facet_name: str | None = None
    catalog: str | None = None
    concept_ref: str | None = None
    term_id: RecordId | None = None


class JobPortraitTerm(_FacetFields):
    kind: PortraitKind
    label: str = Field(min_length=1, max_length=192)
    concept_code: str | None = Field(default=None, max_length=64)
    certificate_id: RecordId | None = None
    min_value: Decimal | None = Field(
        default=None, ge=0, max_digits=10, decimal_places=2
    )
    max_value: Decimal | None = Field(
        default=None, ge=0, max_digits=10, decimal_places=2
    )
    max_soft: bool = False
    recency_months: int | None = Field(default=None, ge=1, le=1200)
    unit: str | None = Field(default=None, max_length=16, pattern=r"^[A-Za-z0-9_/]+$")
    min_proficiency_code: int | None = Field(default=None, ge=0, le=5)

    @field_validator("certificate_id", mode="before")
    @classmethod
    def serialize_certificate_id(cls, value):
        return str(value) if isinstance(value, int) else value

    @model_validator(mode="after")
    def valid_range(self):
        if not self.label.strip():
            raise ValueError("请填写条件名称")
        if (
            self.min_value is not None
            and self.max_value is not None
            and self.min_value > self.max_value
        ):
            raise ValueError("条件下限不能高于上限")
        if self.max_soft and (
            self.kind != "work_years"
            or self.max_value is None
            or self.unit not in {"year", "month"}
        ):
            raise ValueError("只有填写了上限的工作年限可以设置软上限")
        if self.recency_months and self.kind not in RECENCY_KINDS:
            raise ValueError("只有带经历时间的岗位条件可以设置近期要求")
        return self


class JobPortraitRule(JobData):
    operator: Literal["all", "any"] = "all"
    same_experience: bool = False
    terms: list[JobPortraitTerm] = Field(min_length=2, max_length=8)


class JobPortraitAdjustment(JobData):
    operation: Literal["calibrated", "relaxed", "added", "disabled"]
    editor: str
    edited_at: datetime
    baseline: JobPortraitTerm | None = None
    baseline_rule: JobPortraitRule | None = None
    baseline_tier: PortraitTier | None = None
    baseline_priority: PortraitPriority | None = None
    original_differs: bool = False

    @field_validator("baseline_tier", mode="before")
    @classmethod
    def normalize_legacy_tier(cls, value):
        return _LEGACY_TIERS.get(value, value) if isinstance(value, str) else value


class JobPortraitEdit(JobPortraitTerm):
    condition_id: RecordId | None = None
    tier: PortraitTier
    priority: PortraitPriority = 2
    enabled: bool = True
    rule: JobPortraitRule | None = None

    @field_validator("tier", mode="before")
    @classmethod
    def normalize_legacy_tier(cls, value):
        return _LEGACY_TIERS.get(value, value) if isinstance(value, str) else value


class UpdateJobPortrait(JobData):
    expected_change_token: str = Field(pattern=r"^[0-9a-f]{32}$")
    condition: JobPortraitEdit


class JobPortraitCondition(_FacetFields):
    id: RecordId
    sort_order: int
    tier: PortraitTier
    dimension: JobPortraitDimensionKey
    kind: PortraitKind
    label: str
    basis: PortraitBasis
    concept_code: str | None = None
    certificate_id: RecordId | None = None
    min_value: Decimal | None = None
    max_value: Decimal | None = None
    max_soft: bool = False
    recency_months: int | None = None
    unit: str | None = None
    min_proficiency_code: int | None = None
    experience_group: str | None = None
    evidence: list[JobPortraitEvidence]
    priority: PortraitPriority = 2
    enabled: bool = True
    strength: Literal["MUST", "SHOULD", "NICE"] | None = None
    use_gate: bool = False
    use_rank: bool = False
    use_recall: bool = False
    rule: JobPortraitRule | None = None
    adjustment: JobPortraitAdjustment | None = None
    use: PortraitUse = "review"
    talent_target: str | None = None
    review_reason: str | None = None

    @field_validator("id", "certificate_id", mode="before")
    @classmethod
    def serialize_identifiers(cls, value):
        return str(value) if isinstance(value, int) else value


class JobPortraitView(JobData):
    id: RecordId
    job_id: RecordId
    job_profile_id: RecordId
    change_token: str | None
    facet_version: int | None = None
    lexicon_version: int | None = None
    state: JobPortraitState
    model_version: str
    producer_version: str
    attempt_no: int
    finished_at: datetime | None = None
    failure_code: str | None = None
    failure_reason: JobNotice | None = None
    dimensions: list[JobPortraitDimension]
    coverage_complete: bool
    refresh_available: bool
    refreshing: bool
    conditions: list[JobPortraitCondition] = Field(default_factory=list)

    @field_validator("id", "job_id", "job_profile_id", mode="before")
    @classmethod
    def serialize_identifiers(cls, value):
        return str(value) if isinstance(value, int) else value
