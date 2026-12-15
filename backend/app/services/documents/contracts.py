"""Contracts for the shared file and parsing operations."""

from collections.abc import Callable
from dataclasses import dataclass
from typing import Protocol

from starlette.datastructures import UploadFile
from starlette.responses import Response

from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page
from app.schemas.job.archive import JobBatch, JobBatchSummary, JobRetry, JobSource
from app.schemas.parsing.request import (
    CancelJobParse,
    ResolveJobParseReview,
    RetryParseRequest,
)
from app.schemas.parsing.response import (
    JobParseCancelled,
    JobParseReview,
    JobParseReviewResult,
)
from app.schemas.resume.request import (
    IntakeMetadata,
    ResolveReparseReview,
    ResumeAction,
)
from app.schemas.resume.response import (
    BatchDetail,
    BatchSummary,
    ParseAttempt,
    ParseEvidence,
    ParseSource,
    ReparseReview,
    ResumeDetail,
)

BatchPage = Page[BatchSummary] | Page[JobBatchSummary]
BatchResult = BatchDetail | JobBatch
ParseHistory = list[ParseAttempt] | list[JobSource]
RetryResult = ResumeDetail | JobRetry
Schedule = Callable[..., None]


@dataclass(frozen=True)
class InvalidDocumentField(Exception):
    field: str
    message: str


class DocumentStrategy(Protocol):
    def batches(self, page: PageRequest) -> BatchPage: ...
    def batch(self, batch_id: str) -> BatchResult: ...
    def history(
        self, record_id: str, *, sources_only: bool = False
    ) -> ParseHistory: ...
    def evidence(self, record_id: str, task_id: str) -> ParseEvidence: ...
    def source(
        self, record_id: str, task_id: str, *, mask_contacts: bool
    ) -> ParseSource: ...

    def review(
        self, record_id: str, *, mask_contacts: bool
    ) -> ReparseReview | JobParseReview: ...
    def resolve_review(
        self, record_id: str, body: ResolveReparseReview | ResolveJobParseReview
    ) -> ResumeDetail | JobParseReviewResult: ...
    def cancel(
        self, record_id: str, body: ResumeAction | CancelJobParse
    ) -> ResumeDetail | JobParseCancelled: ...
    def retry(
        self, record_id: str, body: RetryParseRequest, schedule: Schedule
    ) -> RetryResult: ...
    def upload(
        self,
        files: list[UploadFile],
        metadata: IntakeMetadata | None,
        batch_key: str | None,
        schedule: Schedule,
    ) -> BatchResult: ...
    def original(
        self, record_id: str, source_id: str | None, preview: bool
    ) -> Response: ...
