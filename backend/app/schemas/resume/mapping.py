"""API contracts for reviewing individual occurrences of knowledge-base terms."""

from datetime import datetime
from typing import Annotated, Literal
from uuid import UUID

from pydantic import Field, StringConstraints, model_validator

from app.schemas.common.identifiers import RecordId
from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page
from app.schemas.resume.profile import Reason, RequiredName, ResumeData

CatalogName = Literal[
    "region",
    "ethnicity",
    "school",
    "major",
    "company",
    "position",
    "industry",
    "function",
    "skill",
    "language",
    "certificate",
]
ReviewStatus = Literal["pending", "deferred", "ignored", "mapped"]
MappingSubject = Literal["resume", "talent", "job"]
ShortText = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=256)
]


class MappingQuery(PageRequest, ResumeData):
    view: Literal["resume", "term"] = "resume"
    status: ReviewStatus | Literal["all"] = "pending"
    catalog: CatalogName | None = None
    q: ShortText | None = None
    resume_id: RecordId | None = None
    job_id: RecordId | None = None
    subject_type: MappingSubject | None = None
    parse_task_id: RecordId | None = None
    term_key: Annotated[str, StringConstraints(min_length=1, max_length=512)] | None = (
        None
    )
    path: ShortText | None = None


class TermSearch(PageRequest, ResumeData):
    catalog: CatalogName
    q: ShortText | None = None


class StandardTerm(ResumeData):
    reference: str
    label: str
    qualifier: str | None = None


class NewTerm(ResumeData):
    label: RequiredName
    code: (
        Annotated[
            str, StringConstraints(strip_whitespace=True, min_length=1, max_length=64)
        ]
        | None
    ) = None
    qualifier: RequiredName | None = None
    industry_code: str | None = Field(default=None, pattern=r"^HY[0-9]{6}$")
    certificate_type: int | None = Field(default=None, ge=1, le=255)


class MappingGroup(ResumeData):
    label: str
    resume_id: RecordId | None = None
    job_id: RecordId | None = None
    catalog: CatalogName | None = None
    term_key: str | None = None
    occurrence_count: int
    resume_count: int
    job_count: int = 0


class MappingGroups(Page[MappingGroup]):
    occurrence_count: int = Field(alias="occurrenceCount")
    resume_count: int = Field(alias="resumeCount")
    job_count: int = Field(default=0, alias="jobCount")


class MappingOccurrence(ResumeData):
    talent_id: RecordId | None = None
    id: RecordId
    resume_id: RecordId | None = None
    subject_type: MappingSubject = "resume"
    job_id: RecordId | None = None
    requirement_id: RecordId | None = None
    revision: int
    current: bool
    editable: bool
    confirmed: bool
    candidate_name: str
    catalog: CatalogName
    path: str
    source_field: str
    original: str
    term_key: str
    context: str | None = None
    qualifiers: list[str]
    status: ReviewStatus
    reference: str | None = None
    parse_task_id: RecordId | None = None
    decision_reason: str | None = None
    reviewed_by: str | None = None
    reviewed_at: datetime | None = None


class MappingSelection(ResumeData):
    id: RecordId
    revision: int = Field(ge=0)


class MappingDecision(ResumeData):
    request_key: UUID
    action: Literal["bind", "create", "ignore", "defer"]
    catalog: CatalogName
    items: list[MappingSelection] = Field(min_length=1, max_length=200)
    target_reference: ShortText | None = None
    new_term: NewTerm | None = None
    publish_alias: bool = False
    reason: Reason

    @model_validator(mode="after")
    def valid_decision(self):
        if len({item.id for item in self.items}) != len(self.items):
            raise ValueError("每个字段仅可提交一次")
        if (self.action == "bind") != bool(self.target_reference):
            raise ValueError("绑定已有词条时须选择目标词条")
        if (self.action == "create") != bool(self.new_term):
            raise ValueError("新增并绑定时须填写新词条")
        if self.catalog == "region" and self.action == "create":
            raise ValueError("行政区划须绑定已登记的标准代码")
        if self.publish_alias and self.action not in ("bind", "create"):
            raise ValueError("只有新增或绑定时可登记别名")
        return self


class MappingConflict(ResumeData):
    id: RecordId
    reason: str


class MappingResume(ResumeData):
    resume_id: RecordId
    revision: int | None


class MappingJob(ResumeData):
    job_id: RecordId
    portrait_token: str | None = None


class MappingReceipt(ResumeData):
    request_key: UUID
    applied: int
    conflicts: list[MappingConflict]
    reference: str | None = None
    resume_count: int
    resumes: list[MappingResume] = Field(default_factory=list)
    job_count: int = 0
    jobs: list[MappingJob] = Field(default_factory=list)
