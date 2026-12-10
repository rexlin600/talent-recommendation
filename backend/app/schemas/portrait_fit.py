from typing import Annotated, Literal

from pydantic import Field, model_validator

from app.schemas.common.identifiers import RecordId
from app.schemas.job_portrait import (
    JobPortraitEvidence,
    PortraitPriority,
    PortraitTier,
    PortraitUse,
)
from app.schemas.resume.profile import RequiredName, ResumeData
from app.schemas.talent_profile import ProfileEvidence


class JobOption(ResumeData):
    id: RecordId
    title: str
    company: str | None = None
    change_token: str | None = None


class FitTarget(ResumeData):
    expected_profile_version: int = Field(ge=1)


class CatalogTarget(FitTarget):
    kind: Literal["catalog"]
    job_id: RecordId
    expected_change_token: str | None = Field(default=None, min_length=1, max_length=32)


class ManualTarget(FitTarget):
    kind: Literal["manual"]
    title: RequiredName
    required: list[RequiredName] = Field(max_length=30)
    preferred: list[RequiredName] = Field(default_factory=list, max_length=30)

    @model_validator(mode="after")
    def has_requirements(self):
        if not (self.required or self.preferred):
            raise ValueError("请至少填写一项岗位要求")
        return self


Target = Annotated[CatalogTarget | ManualTarget, Field(discriminator="kind")]


FitState = Literal["supported", "partial", "gap", "unknown"]


class RequirementTermResult(ResumeData):
    term_id: RecordId | None = None
    facet_code: str | None = None
    facet_name: str | None = None
    requirement: str
    state: FitState
    observation: str
    evidence: list[ProfileEvidence] = Field(default_factory=list)
    job_evidence: list[JobPortraitEvidence] = Field(default_factory=list)
    match_grade: (
        Literal["EXACT", "NARROWER", "IMPLIES", "BROADER", "RELATED"] | None
    ) = None


class RequirementResult(RequirementTermResult):
    requirement_id: RecordId | None = None
    requirement: str
    required: bool
    tier: PortraitTier | None = None
    priority: PortraitPriority = 2
    use: PortraitUse | None = None
    use_rank: bool | None = None
    experience_group: str | None = None
    operator: Literal["all", "any"] | None = None
    same_experience: bool = False
    review_question: str | None = None
    terms: list[RequirementTermResult] = Field(default_factory=list)


class JobComparison(ResumeData):
    title: str
    profile_version: int
    job_change_token: str | None = None
    facet_version: int | None = None
    lexicon_version: int | None = None
    results: list[RequirementResult]
