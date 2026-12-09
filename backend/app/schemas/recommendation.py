from datetime import datetime
from typing import Literal
from uuid import UUID

from pydantic import Field, model_validator

from app.schemas.common.request import PageRequest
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


class RecommendationProjectSearch(PageRequest):
    search: str = Field(default="", max_length=128)


class RecommendationProject(ResumeData):
    id: RecordId
    title: str
    company: str | None
    open_headcount: int | None = Field(ge=0)
    ready: bool
    latest_window_id: RecordId | None


class RecommendationHistorySearch(RecommendationProjectSearch):
    job_id: RecordId | None = Field(default=None, alias="jobId")


class RecommendationHistoryEntry(ResumeData):
    id: RecordId
    job_id: RecordId
    title: str
    created_at: datetime
    recruiting: bool
    replacement_window_id: RecordId | None


class OpenRecommendationWindow(ResumeData):
    size: int = Field(default=20, ge=1, le=50)


class RecommendationProfileSummary(ResumeData):
    gender_code: Literal[1, 2] | None = None
    age: int | None = None
    age_reported: bool = False
    recent_position: str | None = None
    recent_company: str | None = None
    education_level: Literal[1, 2, 3, 4, 5, 6] | None = None
    school_name: str | None = None
    education_status: Literal["ended", "ongoing"] | None = None
    total_work_months: int | None = None
    current_location: str | None = None
    expected_title: str | None = None
    expected_city: str | None = None
    expected_industry: str | None = None
    expected_function: str | None = None
    job_search_status: Literal[1, 2, 3] | None = None
    industries: list[str] = Field(default_factory=list)
    positions: list[str] = Field(default_factory=list)


class RecommendationCandidate(ResumeData):
    match_id: RecordId
    talent_id: RecordId
    display_name: str | None = Field(default=None, max_length=128)
    profile_summary: RecommendationProfileSummary | None = None
    profile_version: int
    position: int
    score: float
    preferred_hits: list[int] = Field(default_factory=list)
    tag_hits: list[int] = Field(default_factory=list)
    reason: str
    requirements: list[RequirementResult]
    intent_status: Literal["aligned", "different", "unknown"] = "unknown"
    intent_fields: list[str] = Field(default_factory=list)
    feedback: list[RecommendationFeedback] = Field(default_factory=list)


class RecommendationReview(ResumeData):
    talent_id: RecordId
    profile_version: int
    contact_permission: Literal["confirmed", "unknown"] = "unknown"
    requirements: list[RequirementResult]
    feedback: list[RecommendationFeedback] = Field(default_factory=list)


class RecommendationReviewQuery(ResumeData):
    decision: Literal["pending", "excluded"]
    requirement_id: RecordId | None = None
    after_id: RecordId | None = None
    contact_permission: Literal["confirmed", "unknown"] | None = None
    page_size: int = Field(default=20, ge=1, le=100)


class RecommendationReviewPage(ResumeData):
    items: list[RecommendationReview]
    next_cursor: RecordId | None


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
    scan_complete: bool = False
    can_refill: bool = False
    has_qualification_rules: bool | None = None
    has_effective_criteria: bool | None = None
    pending: list[RecommendationReview] = Field(default_factory=list)
    exclusion_reasons: list[RecommendationExclusion] = Field(default_factory=list)
    pending_conditions: list[RecommendationExclusion] = Field(default_factory=list)
    facet_version: int | None = None
    lexicon_version: int | None = None
    archived: bool = False
