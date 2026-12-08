"""Typed publication data with a source locator on every occupational fact."""

from datetime import date
from typing import Literal

from pydantic import Field, field_validator, model_validator

from app.common.constants.talent_constants import (
    EXPERIENCE_CLASSIFICATION_MAX_CANDIDATES,
    EXPERIENCE_CLASSIFICATION_MIN_CONFIDENCE,
)
from app.schemas.resume.profile import (
    IntentPreference,
    Precision,
    RecordId,
    ResumeData,
    Salary,
)

IndustryRelationship = Literal[
    "work_industry",
    "direct_business",
    "employer_industry",
    "customer_industry",
    "project_context",
]
RoleRelationship = Literal["stated_role", "owned_role", "assisted_role"]
SkillRelationship = Literal[
    "practiced_skill", "team_environment", "self_reported_skill"
]
OccupationalRelationship = IndustryRelationship | RoleRelationship | SkillRelationship


class OccupationalSource(ResumeData):
    resume_id: RecordId
    revision: int = Field(ge=0)
    source_type: Literal[
        "resume_basic",
        "resume_work_experience",
        "resume_project_experience",
        "resume_certificate",
        "resume_self_evaluation",
        "resume_skill",
        "resume_award",
        "resume_intent",
    ]
    record_id: RecordId
    supplement_id: RecordId | None = None
    snippet: str | None = Field(default=None, max_length=500)


class ExperienceIndustry(ResumeData):
    relationship: IndustryRelationship
    origin: Literal[
        "resume_field",
        "resume_statement",
        "company_directory",
        "archive_semantic",
        "talent_semantic",
    ]
    name: str
    raw_name: str | None = None
    concept_code: str | None = None
    evidence: str = Field(min_length=1, max_length=500)


class ExperienceSkill(ResumeData):
    name: str
    concept_code: str | None = None
    evidence: str = Field(min_length=1, max_length=500)


class ExperienceClassificationEvidence(ResumeData):
    basis: Literal[
        "industry_claim",
        "position_reference",
        "title",
        "role",
        "project_title",
        "responsibility",
        "activity",
        "achievement",
        "position_industry",
        "skill_industry",
        "archive_semantic",
        "talent_semantic",
        "unclassified",
    ]
    snippet: str = Field(min_length=1, max_length=500)
    relationship: OccupationalRelationship | Literal["possible_context"] | None = None
    source_field: str | None = Field(default=None, max_length=64)
    location: str | None = Field(default=None, max_length=256)
    origin: Literal["resume_field", "resume_statement", "company_directory"] | None = (
        None
    )
    raw_name: str | None = None
    match: Literal["exact", "context"] | None = None
    via_concept_code: str | None = Field(default=None, max_length=64)


class _ExperienceCandidate(ResumeData):
    concept_code: str = Field(min_length=1, max_length=64)
    name: str = Field(min_length=1)
    relationship: OccupationalRelationship | None = None
    inferred: Literal[True] | None = None
    evidence: list[ExperienceClassificationEvidence] = Field(min_length=1)


class ExperienceConfidenceCandidate(_ExperienceCandidate):
    concept_code: str | None = Field(default=None, min_length=1, max_length=64)
    evidence: list[ExperienceClassificationEvidence]
    confidence: float = Field(ge=0, le=1, description="证据置信度")

    @model_validator(mode="after")
    def _validate_evidence(self):
        if self.concept_code and not self.evidence:
            raise ValueError("标准分类需要可追溯依据")
        if self.concept_code is None and self.confidence != 0:
            raise ValueError("待确认分类的置信度必须为 0")
        return self


class ExperienceClassificationCandidate(_ExperienceCandidate):
    weight: float = Field(
        ge=0, le=1, description="现行兼容展示权重。语义候选使用已存相关性"
    )
    relevance: float | None = Field(default=None, ge=0, le=1, description="概念相关性")
    confidence: float | None = Field(default=None, ge=0, le=1, description="证据置信度")


class OccupationalExperience(ResumeData):
    kind: Literal["work", "project"]
    source: OccupationalSource
    parent_work: OccupationalSource | None = None
    historical: bool
    company: str | None = None
    company_id: RecordId | None = None
    company_code: str | None = None
    project: str | None = None
    position: str | None = None
    position_code: str | None = None
    function_name: str | None = None
    function_code: str | None = None
    role: str | None = None
    employment_type: Literal[1, 2, 3, 4, 5] | None = None
    start_date: str | None = Field(
        default=None, pattern=r"^\d{4}(?:-\d{2}(?:-\d{2})?)?$"
    )
    end_date: str | None = Field(default=None, pattern=r"^\d{4}(?:-\d{2}(?:-\d{2})?)?$")
    start_precision: Precision | None = None
    end_precision: Precision | None = None
    ongoing: bool | None = None
    responsibilities: str | None = None
    activity: str | None = None
    achievements: str | None = None
    tech_stack: str | None = None
    department: str | None = None
    employer_nature: str | None = None
    work_city: str | None = None
    team_size: int | None = Field(default=None, ge=0)
    industries: list[ExperienceIndustry]
    skills: list[ExperienceSkill]
    industry_candidates: list[ExperienceConfidenceCandidate] = Field(
        default_factory=list
    )
    position_candidates: list[ExperienceConfidenceCandidate] = Field(
        default_factory=list
    )
    function_candidates: list[ExperienceClassificationCandidate] = Field(
        default_factory=list
    )
    skill_candidates: list[ExperienceClassificationCandidate] = Field(
        default_factory=list
    )

    @field_validator("industry_candidates", "position_candidates", mode="before")
    @classmethod
    def _restore_legacy_scores(cls, candidates):
        if not isinstance(candidates, (list, tuple)):
            return candidates
        restored = [
            ExperienceClassificationCandidate.model_validate(item)
            if isinstance(item, dict) and "weight" in item
            else item
            for item in candidates
        ]
        # Older rule-only snapshots relied on display filtering at read time.
        if all(
            isinstance(item, ExperienceClassificationCandidate)
            and item.relevance is None
            for item in restored
        ):
            restored = [
                item
                for item in restored
                if item.weight >= EXPERIENCE_CLASSIFICATION_MIN_CONFIDENCE
            ][:EXPERIENCE_CLASSIFICATION_MAX_CANDIDATES]
        return [
            item.model_dump(exclude={"weight", "relevance"})
            | {
                "confidence": item.confidence
                if item.relevance is not None and item.confidence is not None
                else item.weight
            }
            if isinstance(item, ExperienceClassificationCandidate)
            else item
            for item in restored
        ]


class IndustryDuration(ResumeData):
    name: str
    concept_code: str | None = None
    relationship: Literal["work_industry", "employer_industry"]
    employment_type: Literal[1, 2, 3, 4, 5] | None = None
    min_months: int | None = Field(
        default=None, ge=0, description="按可核对日期合并的累计任职月数下界"
    )
    partial: bool
    sources: list[OccupationalSource] = Field(min_length=1)


class OccupationalCredential(ResumeData):
    family: Literal["driver_license", "other"]
    license_classes: list[str]
    name: str
    certificate_id: RecordId | None = None
    issuer_name: str | None = None
    issued_on: date | None = None
    valid_from: date | None = None
    valid_until: date | None = None
    credential_scope: str | None = None
    validity_note: str | None = None
    possession_status: Literal["reported", "historical"]
    validity_status: Literal[
        "valid", "expired", "not_yet_valid", "unknown", "revoked", "suspended"
    ]
    verification_status: Literal["unverified"]
    source: OccupationalSource


class IntentConcept(ResumeData):
    name: str | None = None
    concept_code: str | None = None


class IntentLocation(ResumeData):
    name: str | None = None
    raw: str | None = None
    code: str | None = None


class IntentSalary(ResumeData):
    text: str | None = None
    min: Salary | None = None
    max: Salary | None = None
    currency: str | None = None
    period: Literal[1, 2, 3, 4] | None = None
    months: int | None = Field(default=None, ge=1, le=255)
    flexible: Literal[True] | None = None


class OccupationalIntent(ResumeData):
    role: IntentConcept | None = None
    function: IntentConcept | None = None
    location: IntentLocation | None = None
    industry: IntentConcept | None = None
    salary: IntentSalary | None = None
    notice_period_days: int | None = Field(default=None, ge=0, le=65535)
    work_type: Literal[1, 2, 3, 4] | None = None
    is_primary: Literal[True] | None = None
    work_arrangement: str | None = None
    preference_note: str | None = None
    available_on: date | None = None
    reported_on: date | None = None
    preference: IntentPreference | None = None
    night_shift_acceptance: bool | None = None
    rotating_shift_acceptance: bool | None = None
    travel_acceptance: bool | None = None
    on_site_assignment_acceptance: bool | None = None
    max_travel_days_per_month: int | None = Field(default=None, ge=0, le=31)
    source: OccupationalSource


class OccupationalLocation(ResumeData):
    code: str
    label: str
    source: OccupationalSource


class OccupationalFacts(ResumeData):
    classification_rule_version: str | None = None
    experiences: list[OccupationalExperience]
    industry_durations: list[IndustryDuration]
    credentials: list[OccupationalCredential]
    job_intent_options: list[OccupationalIntent]
    current_location: OccupationalLocation | None = None
