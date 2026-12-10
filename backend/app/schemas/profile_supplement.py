from typing import Annotated, Literal

from pydantic import Field, StringConstraints

from app.schemas.common.identifiers import RecordId
from app.schemas.resume.profile import ResumeData

SupplementSource = Literal[
    "resume_certificate",
    "resume_award",
    "resume_skill",
    "resume_language",
    "resume_education",
    "resume_work_experience",
    "resume_project_experience",
]


class SupplementSourceKey(ResumeData):
    source_type: SupplementSource
    resume_id: RecordId
    record_id: RecordId
    revision: int = Field(strict=True, ge=0)
    content_hash: str = Field(pattern=r"^[0-9a-f]{64}$")
    supplement_id: RecordId | None = None


class SupplementCandidate(SupplementSourceKey):
    label: str
    detail: str


class SupplementDecision(SupplementSourceKey):
    adopt: bool = Field(strict=True)
    reason: Annotated[
        str, StringConstraints(strip_whitespace=True, min_length=1, max_length=500)
    ]
