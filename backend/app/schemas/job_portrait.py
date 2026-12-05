"""Typed outputs for an independently generated, source-pinned job portrait."""

from datetime import datetime
from decimal import Decimal
from enum import IntEnum
from typing import Literal

from pydantic import Field, field_validator

from app.schemas.job import JobData, JobNotice
from app.schemas.resume.profile import RecordId

PortraitTier = Literal["hard", "requirement", "required", "preferred", "bonus"]
PortraitBasis = Literal["explicit", "inferred"]
PortraitKind = Literal[
    "education",
    "education_mode",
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
    "other",
]
PortraitDimension = Literal[
    "basic",
    "intent",
    "industry",
    "occupation",
    "experience",
    "credentials",
    "capability",
]


class JobPortraitState(IntEnum):
    QUEUED = 1
    RUNNING = 2
    READY = 3
    FAILED = 4
    SUPERSEDED = 5


class JobPortraitEvidence(JobData):
    source_table: str
    source_id: RecordId
    field: str
    quote: str
    line_no: int | None = Field(default=None, ge=1)


class JobPortraitType(JobData):
    kind: PortraitKind
    label: str


class JobPortraitDimension(JobData):
    key: PortraitDimension
    label: str
    types: list[JobPortraitType]


PORTRAIT_DIMENSIONS = (
    JobPortraitDimension(
        key="basic",
        label="基本信息 · 教育与任职基础",
        types=[
            JobPortraitType(kind="education", label="最低学历"),
            JobPortraitType(kind="major", label="专业"),
            JobPortraitType(kind="education_mode", label="学历形式"),
            JobPortraitType(kind="candidate_stage", label="候选人阶段"),
        ],
    ),
    JobPortraitDimension(
        key="intent",
        label="求职意向 · 机会适配",
        types=[
            JobPortraitType(kind="work_city", label="工作地点"),
            JobPortraitType(kind="work_mode", label="办公方式"),
            JobPortraitType(kind="employment_type", label="用工类型"),
            JobPortraitType(kind="work_schedule", label="工作时间"),
            JobPortraitType(kind="availability", label="到岗时间"),
            JobPortraitType(kind="salary", label="薪资"),
        ],
    ),
    JobPortraitDimension(
        key="industry",
        label="行业与企业",
        types=[
            JobPortraitType(kind="industry", label="行业背景"),
            JobPortraitType(kind="company", label="企业关系"),
            JobPortraitType(kind="business_domain", label="业务与产品"),
            JobPortraitType(kind="client_sector", label="客户与服务场景"),
        ],
    ),
    JobPortraitDimension(
        key="occupation",
        label="岗位与职能",
        types=[
            JobPortraitType(kind="role", label="岗位与角色"),
            JobPortraitType(kind="function", label="职责与职能"),
            JobPortraitType(kind="responsibility_scope", label="责任与管理范围"),
            JobPortraitType(kind="other", label="其他岗位要求"),
        ],
    ),
    JobPortraitDimension(
        key="experience",
        label="经历与项目",
        types=[
            JobPortraitType(kind="work_years", label="工作年限"),
            JobPortraitType(kind="experience", label="相关经历"),
            JobPortraitType(kind="project", label="项目经历"),
            JobPortraitType(kind="achievement", label="个人成果"),
        ],
    ),
    JobPortraitDimension(
        key="credentials",
        label="证书与语言",
        types=[
            JobPortraitType(kind="certificate", label="证书与执业资格"),
            JobPortraitType(kind="language", label="语言与等级"),
        ],
    ),
    JobPortraitDimension(
        key="capability",
        label="技能与方法",
        types=[
            JobPortraitType(kind="skill", label="专业技能"),
            JobPortraitType(kind="tool", label="工具"),
            JobPortraitType(kind="method", label="方法"),
        ],
    ),
)
PORTRAIT_KIND_DIMENSIONS = {
    requirement.kind: dimension.key
    for dimension in PORTRAIT_DIMENSIONS
    for requirement in dimension.types
}


class JobPortraitCondition(JobData):
    id: RecordId
    sort_order: int
    tier: PortraitTier
    dimension: PortraitDimension
    kind: PortraitKind
    label: str
    basis: PortraitBasis
    concept_code: str | None = None
    certificate_id: RecordId | None = None
    min_value: Decimal | None = None
    max_value: Decimal | None = None
    unit: str | None = None
    min_proficiency_code: int | None = None
    experience_group: str | None = None
    evidence: list[JobPortraitEvidence]

    @field_validator("id", "certificate_id", mode="before")
    @classmethod
    def serialize_identifiers(cls, value):
        return str(value) if isinstance(value, int) else value


class JobPortraitView(JobData):
    id: RecordId
    job_id: RecordId
    job_profile_id: RecordId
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
