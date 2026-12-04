"""Evidence-bound model suggestions kept alongside the deterministic portrait."""

from typing import Literal

from pydantic import Field

from app.schemas.resume.profile import ResumeData
from app.schemas.talent_occupational_facts import (
    IndustryRelationship,
    OccupationalSource,
)

AssistanceTask = Literal[
    "experience", "conflicts", "facts", "classification", "strengths"
]


class AssistanceEvidence(OccupationalSource):
    field: str = Field(min_length=1, max_length=64)
    snippet: str = Field(min_length=1, max_length=500)
    location: str | None = Field(default=None, max_length=256)
    relationship: IndustryRelationship | Literal["possible_context"] | None = None
    via_concept_code: str | None = Field(default=None, max_length=64)


class AssistanceItem(ResumeData):
    task: AssistanceTask
    category: str = Field(min_length=1, max_length=40)
    title: str = Field(min_length=1, max_length=96)
    detail: str = Field(min_length=1, max_length=300)
    evidence: list[AssistanceEvidence] = Field(min_length=1, max_length=4)
    concept_code: str | None = Field(default=None, pattern=r"^(HY|ZW)[0-9]{6}$")


class AssistanceRun(ResumeData):
    task: AssistanceTask
    status: Literal["completed", "partial", "insufficient", "unavailable"]
    prompt_version: str = Field(pattern=r"^[a-f0-9]{16}$")


class ProfileAssistance(ResumeData):
    model: str = Field(min_length=1, max_length=64)
    runs: list[AssistanceRun] = Field(min_length=1, max_length=4)
    items: list[AssistanceItem] = Field(default_factory=list, max_length=20)
