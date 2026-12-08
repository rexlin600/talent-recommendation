from datetime import datetime
from typing import Literal
from uuid import UUID

from pydantic import Field, model_validator

from app.schemas.portrait_fit import RequirementResult
from app.schemas.resume.profile import Reason, RecordId, ResumeData

FeedbackKind = Literal["fit", "follow_up", "mapping", "calibration"]


class RecommendationFeedbackInput(ResumeData):
    request_key: UUID
    kind: FeedbackKind
    requirement_id: RecordId | None = None
    verdict: Literal[1, 2, 3] | None = None
    reason: Reason = Field(max_length=500)

    @model_validator(mode="after")
    def validate_target(self):
        if self.kind == "fit" and (
            self.verdict is None or self.requirement_id is not None
        ):
            raise ValueError("整体验证须选择评价结论")
        if self.kind != "fit" and (
            self.requirement_id is None or self.verdict is not None
        ):
            raise ValueError("逐条反馈须指定岗位条件")
        return self


class RecommendationFeedback(ResumeData):
    id: RecordId
    kind: FeedbackKind
    requirement_id: RecordId | None = None
    verdict: Literal[1, 2, 3] | None = None
    reason: str
    created_at: datetime


class OpenRecommendationWindow(ResumeData):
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
    feedback: list[RecommendationFeedback] = Field(default_factory=list)


class RecommendationReview(ResumeData):
    talent_id: RecordId
    profile_version: int
    requirements: list[RequirementResult]
    feedback: list[RecommendationFeedback] = Field(default_factory=list)


class RecommendationExclusion(ResumeData):
    requirement_id: RecordId
    label: str
    count: int


class RecommendationWindow(ResumeData):
    id: RecordId
    job_id: RecordId
    title: str
    items: list[RecommendationCandidate]
    size: int
    unknown_count: int
    excluded_count: int
    has_more: bool
    pending: list[RecommendationReview] = Field(default_factory=list)
    exclusion_reasons: list[RecommendationExclusion] = Field(default_factory=list)
    facet_version: int | None = None
    lexicon_version: int | None = None
    archived: bool = False
