from typing import Literal

from pydantic import Field

from app.schemas.portrait_fit import RequirementResult
from app.schemas.resume.profile import RecordId, ResumeData


class OpenRecommendationWindow(ResumeData):
    job_version: int = Field(ge=1)
    size: int = Field(default=20, ge=1, le=50)


class RecommendationCandidate(ResumeData):
    match_id: RecordId
    talent_id: RecordId
    profile_version: int
    position: int
    score: float
    reason: str
    requirements: list[RequirementResult]
    intent_status: Literal["aligned", "different", "unknown"] = "unknown"
    intent_fields: list[str] = Field(default_factory=list)


class RecommendationWindow(ResumeData):
    id: RecordId
    job_id: RecordId
    job_version: int
    title: str
    items: list[RecommendationCandidate]
    size: int
    unknown_count: int
    excluded_count: int
    has_more: bool
