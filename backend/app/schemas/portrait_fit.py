from typing import Annotated, Literal

from pydantic import Field, model_validator

from app.schemas.job_portrait import PortraitPriority, PortraitTier
from app.schemas.resume.profile import RecordId, RequiredName, ResumeData
from app.schemas.talent_profile import ProfileEvidence


class JobOption(ResumeData):
    id: RecordId
    title: str
    company: str | None = None


class FitTarget(ResumeData):
    expected_profile_version: int = Field(ge=1)


class CatalogTarget(FitTarget):
    kind: Literal["catalog"]
    job_id: RecordId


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


class RequirementResult(ResumeData):
    requirement: str
    required: bool
    tier: PortraitTier | None = None
    priority: PortraitPriority = 2
    state: Literal["supported", "gap", "unknown"]
    observation: str
    experience_group: str | None = None
    evidence: list[ProfileEvidence] = Field(default_factory=list)


class JobComparison(ResumeData):
    title: str
    profile_version: int
    results: list[RequirementResult]
