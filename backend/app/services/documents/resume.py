"""Résumé strategy for shared file and parsing operations."""

from collections.abc import Callable
from functools import cached_property

from starlette.datastructures import UploadFile
from starlette.responses import Response

from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page
from app.schemas.parsing.request import (
    CancelJobParse,
    ResolveJobParseReview,
    RetryParseRequest,
    RetryResumeRequest,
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
from app.services.documents.contracts import InvalidDocumentField, Schedule
from app.services.resume.service import ResumeService


class ResumeDocumentStrategy:
    def __init__(self, get_service: Callable[[], ResumeService]):
        self._get_service = get_service

    @cached_property
    def service(self) -> ResumeService:
        return self._get_service()

    def batches(self, page: PageRequest) -> Page[BatchSummary]:
        return self.service.batches(page)

    def batch(self, batch_id: str) -> BatchDetail:
        return self.service.batch(batch_id)

    def history(
        self, record_id: str, *, sources_only: bool = False
    ) -> list[ParseAttempt]:
        return self.service.attempts(record_id)

    def evidence(self, record_id: str, task_id: str) -> ParseEvidence:
        return self.service.evidence(record_id, task_id)

    def source(
        self, record_id: str, task_id: str, *, mask_contacts: bool
    ) -> ParseSource:
        return self.service.parse_source(
            record_id, task_id, mask_contacts=mask_contacts
        )

    def review(self, record_id: str, *, mask_contacts: bool) -> ReparseReview:
        return self.service.reparse_review(record_id, mask_contacts=mask_contacts)

    def resolve_review(
        self, record_id: str, body: ResolveReparseReview | ResolveJobParseReview
    ) -> ResumeDetail:
        if not isinstance(body, ResolveReparseReview):
            raise InvalidDocumentField("purpose", "简历冲突复核需使用简历复核参数。")
        return self.service.resolve_reparse_review(record_id, body)

    def cancel(
        self, record_id: str, body: ResumeAction | CancelJobParse
    ) -> ResumeDetail:
        if not isinstance(body, ResumeAction):
            raise InvalidDocumentField("purpose", "简历取消解析需提供档案修订号。")
        return self.service.cancel(record_id, body)

    def retry(
        self, record_id: str, body: RetryParseRequest, schedule: Schedule
    ) -> ResumeDetail:
        if not isinstance(body, RetryResumeRequest):
            raise TypeError("Expected a résumé retry request")
        return self.service.retry(record_id, body)

    def upload(
        self,
        files: list[UploadFile],
        metadata: IntakeMetadata | None,
        batch_key: str | None,
        schedule: Schedule,
    ) -> BatchDetail:
        if metadata is None:
            raise InvalidDocumentField("metadata", "请提供简历接入信息")
        if batch_key is not None:
            raise InvalidDocumentField("batchKey", "简历批次标识应写在 metadata 中")
        return self.service.upload_batch(metadata, files)

    def original(
        self, record_id: str, source_id: str | None, preview: bool
    ) -> Response:
        if source_id is not None:
            raise InvalidDocumentField("sourceId", "仅岗位原件需要来源 ID")
        return (
            self.service.original(record_id, preview=True)
            if preview
            else self.service.original(record_id)
        )
