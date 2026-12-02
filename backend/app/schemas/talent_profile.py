from datetime import datetime
from typing import Literal

from pydantic import Field

from app.common.enums.talent_enums import ProfileState
from app.schemas.resume.profile import Reason, RecordId, ResumeData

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


class ProfileItem(ResumeData):
    label: str
    detail: str
    concept_code: str | None = None
    historical: bool = False
    disclosed_level: int | None = Field(
        default=None, ge=1, le=5, description="主简历明确披露的技能或语言熟练度"
    )
    disclosed_level_text: str | None = None
    evidence: list[ProfileEvidence] = Field(min_length=1)


class ProfileDimension(ResumeData):
    key: DimensionKey
    label: str
    score: int | None = Field(
        ge=1, le=5, description="本维证据覆盖等级；无可用证据时为空。"
    )
    basis: str
    items: list[ProfileItem]


class ProfileFinding(ResumeData):
    code: str
    title: str
    detail: str
    evidence: list[ProfileEvidence] = Field(min_length=1)


class TalentPortrait(ResumeData):
    talent_id: RecordId
    talent_version: int
    state: ProfileState
    profile_version: int
    primary_resume_id: RecordId | None
    generated_at: datetime | None = None
    assessed_at: datetime | None = None
    summary_text: str | None = None
    dimensions: list[ProfileDimension] = Field(default_factory=list)
    strengths: list[ProfileFinding] = Field(default_factory=list)
    risks: list[ProfileFinding] = Field(default_factory=list)
    message: str | None = None


class RebuildPortrait(ResumeData):
    expected_talent_version: int = Field(strict=True, ge=0, le=4294967295)
    expected_profile_version: int = Field(strict=True, ge=0, le=4294967295)
    reason: Reason
