from datetime import date, datetime
from typing import Literal

from pydantic import Field

from app.common.enums.talent_enums import ProfileState
from app.schemas.common.identifiers import RecordId
from app.schemas.resume.mapping import ReviewStatus
from app.schemas.resume.profile import Reason, ResumeData
from app.schemas.talent_occupational_facts import OccupationalFacts
from app.schemas.talent_profile_assistance import ProfileAssistance

DimensionKey = Literal[
    "position_function",
    "industry_company",
    "skill_method",
    "experience",
    "education",
    "credential_language",
    "intent",
]
SourceTable = Literal[
    "resume_basic",
    "resume_work_experience",
    "resume_project_experience",
    "resume_skill",
    "resume_language",
    "resume_award",
    "resume_certificate",
    "resume_education",
    "resume_intent",
    "resume_self_evaluation",
]


class ProfileEvidence(ResumeData):
    resume_id: RecordId
    revision: int = Field(ge=0)
    source_type: SourceTable
    record_id: RecordId
    snippet: str = Field(min_length=1, max_length=500)
    supplement_id: RecordId | None = None
    confidence: float | None = Field(
        default=None, ge=0, le=1, description="这条证据对来源原文的支持度"
    )


class ProfileTagReview(ResumeData):
    resume_id: RecordId
    path: str
    status: ReviewStatus


class ProfileAttribute(ResumeData):
    kind: str
    label: str
    detail: str | None = None
    source_url: str | None = None


class ProfileEducationSummary(ResumeData):
    school: str | None = None
    major: str | None = None
    attributes: list[ProfileAttribute] = Field(default_factory=list)


class ProfileTag(ResumeData):
    tag_type: int
    category: str
    name: str
    concept_code: str | None = None
    evidence: list[ProfileEvidence]
    review: ProfileTagReview | None = None
    attributes: list[ProfileAttribute] = Field(default_factory=list)


FeatureKey = Literal[
    "education", "industry", "role", "skill", "language", "management", "experience"
]
FeatureBasis = Literal[
    "education_record",
    "school_directory",
    "resume_industry",
    "archive_industry",
    "talent_industry",
    "project_context",
    "company_directory",
    "employer_distinction",
    "role_record",
    "skill_declared",
    "skill_practice",
    "language_record",
    "exam_certificate",
    "credential",
    "award",
    "people_management",
    "project_lead",
    "collaboration",
    "team_context",
    "work_record",
    "project_record",
    "outcome",
]


class FeatureField(ResumeData):
    key: str
    label: str
    value: str


class FeatureCatalogRef(ResumeData):
    catalog: Literal[
        "school",
        "major",
        "industry",
        "company",
        "position",
        "function",
        "skill",
        "language",
        "certificate",
    ]
    reference: str
    label: str


class ProfileFeature(ResumeData):
    group_key: FeatureKey
    label: str
    value: str
    basis: FeatureBasis
    historical: bool
    fields: list[FeatureField]
    catalog_refs: list[FeatureCatalogRef]
    evidence: list[ProfileEvidence] = Field(min_length=1)


class ProfileFeatureGroup(ResumeData):
    key: FeatureKey
    label: str
    items: list[ProfileFeature]


class ProfileItem(ResumeData):
    label: str
    detail: str
    concept_code: str | None = None
    historical: bool = False
    disclosed_level: int | None = Field(
        default=None, ge=1, le=5, description="主简历明确披露的技能或语言熟练度"
    )
    disclosed_level_text: str | None = None
    fields: list[FeatureField] = Field(default_factory=list)
    attributes: list[ProfileAttribute] = Field(default_factory=list)
    evidence: list[ProfileEvidence] = Field(min_length=1)


class ProfileDimension(ResumeData):
    key: DimensionKey
    label: str
    score: int | None = Field(
        ge=1, le=5, description="本维证据覆盖等级；无可用证据时为空。"
    )
    basis: str
    items: list[ProfileItem]


class ProfileCoverageScore(ResumeData):
    key: Literal[
        "basic",
        "intent",
        "industry_company",
        "position_function",
        "experience",
        "credential_language",
        "skill_method",
    ]
    label: str
    score: float = Field(ge=0, le=1, description="资料覆盖分值，范围 0–1")
    count: int = Field(ge=0, description="本维有值的字段数或不同资料条数")
    total: int | None = Field(default=None, ge=1, description="基本信息的字段总数")


class ProfileFinding(ResumeData):
    code: str
    title: str
    detail: str
    evidence: list[ProfileEvidence] = Field(min_length=1)


class ProfileRiskCheck(ResumeData):
    key: Literal[
        "employment_gap",
        "date_conflict",
        "industry_change",
        "frequent_moves",
        "project_period_conflict",
        "ongoing_date_conflict",
        "employment_type_conflict",
        "certificate_expired",
        "education_period_overlap",
        "career_period_overlap",
    ]
    facet_code: str | None = None
    label: str
    status: Literal["triggered", "not_triggered", "insufficient"]
    basis: str
    items: list[ProfileFinding]
    context_items: list[ProfileFinding] = Field(default_factory=list)


class ProfileRiskAssessment(ResumeData):
    rule_version: str
    assessed_on: date
    checks: list[ProfileRiskCheck]


class TalentPortrait(ResumeData):
    talent_id: RecordId
    talent_version: int
    state: ProfileState
    profile_version: int
    facet_version: int | None = None
    lexicon_version: int | None = None
    primary_resume_id: RecordId | None
    generated_at: datetime | None = None
    assessed_at: datetime | None = None
    summary_text: str | None = None
    seniority_level: Literal[1, 2, 3, 4, 5] | None = None
    total_work_years: float | None = None
    management_years: float | None = None
    avg_tenure_months: float | None = None
    job_change_count: int | None = None
    education_summary: ProfileEducationSummary | None = None
    latest_employment_attributes: list[ProfileAttribute] = Field(default_factory=list)
    tags: list[ProfileTag] = Field(default_factory=list)
    dimensions: list[ProfileDimension] = Field(default_factory=list)
    coverage_scores: list[ProfileCoverageScore] = Field(default_factory=list)
    feature_groups: list[ProfileFeatureGroup] = Field(default_factory=list)
    featured_features: list[ProfileFeature] = Field(default_factory=list, max_length=3)
    strengths: list[ProfileFinding] = Field(default_factory=list)
    risks: list[ProfileFinding] = Field(default_factory=list)
    risk_assessment: ProfileRiskAssessment | None = None
    occupational_facts: OccupationalFacts | None = None
    model_assistance: ProfileAssistance | None = None
    message: str | None = None


class RebuildPortrait(ResumeData):
    expected_talent_version: int = Field(strict=True, ge=0, le=4294967295)
    expected_profile_version: int = Field(strict=True, ge=0, le=4294967295)
    reason: Reason = "重新生成"
