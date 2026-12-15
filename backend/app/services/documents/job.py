"""Job strategy for shared file and parsing operations."""

from collections.abc import Callable
from functools import cached_property
from json import dumps
from urllib.parse import quote

from starlette.datastructures import UploadFile
from starlette.responses import Response

from app.common.constants.resume_constants import MAX_PREVIEW_LENGTH
from app.common.util.file_util import upload_name
from app.common.util.text_util import scrub
from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page
from app.schemas.job.archive import (
    JobBatch,
    JobBatchSummary,
    JobRetry,
    JobSnapshot,
    JobSource,
)
from app.schemas.parsing.request import (
    CancelJobParse,
    ResolveJobParseReview,
    RetryJobRequest,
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
    EvidenceItem,
    ParseEvidence,
    ParseSource,
    SourceEvidence,
)
from app.services.documents.contracts import InvalidDocumentField, Schedule
from app.services.job import parse_management
from app.services.job.intake import MAX_BATCH_FILES
from app.services.job.service import JobService

_SAFE_PREVIEWS = {
    "pdf": "application/pdf",
    "png": "image/png",
    "jpg": "image/jpeg",
    "jpeg": "image/jpeg",
    "gif": "image/gif",
    "bmp": "image/bmp",
    "txt": "text/plain",
}


class JobDocumentStrategy:
    def __init__(self, get_service: Callable[[], JobService]):
        self._get_service = get_service

    @cached_property
    def service(self) -> JobService:
        return self._get_service()

    def batches(self, page: PageRequest) -> Page[JobBatchSummary]:
        return Page[JobBatchSummary].model_validate(
            self.service.intake.list_batches(page.page_no, page.page_size)
        )

    def batch(self, batch_id: str) -> JobBatch:
        return JobBatch.model_validate(self.service.intake.batch(int(batch_id)))

    def history(self, record_id: str, *, sources_only: bool = False) -> list[JobSource]:
        return (
            self.service.sources(int(record_id), sources_only=True)
            if sources_only
            else self.service.sources(int(record_id))
        )

    def evidence(self, record_id: str, task_id: str) -> ParseEvidence:
        snapshot = self.service.parse_snapshot(int(record_id), int(task_id))
        raw = scrub(snapshot.raw_text) if snapshot.raw_text else None
        return ParseEvidence(
            attempt_id=task_id,
            evidence=[
                EvidenceItem(
                    field=field,
                    quote=scrub(quote),
                    location=scrub(location) if location else None,
                )
                for field, quote, location in _field_evidence(snapshot)
            ],
            warnings=[scrub(message) for message in _warnings(snapshot)],
            redacted_text=raw[:MAX_PREVIEW_LENGTH] if raw else None,
            text_truncated=bool(raw and len(raw) > MAX_PREVIEW_LENGTH),
        )

    def source(
        self, record_id: str, task_id: str, *, mask_contacts: bool
    ) -> ParseSource:
        snapshot = self.service.parse_snapshot(int(record_id), int(task_id))

        def show(text: str | None) -> str | None:
            return scrub(text) if mask_contacts and text is not None else text

        return ParseSource(
            attempt_id=task_id,
            raw_text=show(snapshot.raw_text),
            evidence=[
                SourceEvidence(field=field, quote=show(quote), location=show(location))
                for field, quote, location in _field_evidence(snapshot)
            ],
            warnings=[
                scrub(message) if mask_contacts else message
                for message in _warnings(snapshot)
            ],
            contacts_masked_in_text=mask_contacts,
            contacts_masked_in_evidence=mask_contacts,
        )

    def review(self, record_id: str, *, mask_contacts: bool) -> JobParseReview:
        return parse_management.review(self.service.engine, int(record_id))

    def resolve_review(
        self, record_id: str, body: ResolveReparseReview | ResolveJobParseReview
    ) -> JobParseReviewResult:
        if not isinstance(body, ResolveJobParseReview):
            raise InvalidDocumentField(
                "purpose", "岗位复核需指定解析尝试和岗位编辑版本。"
            )
        return parse_management.resolve(
            self.service.write_engine, int(record_id), body, self.service.actor
        )

    def cancel(
        self, record_id: str, body: ResumeAction | CancelJobParse
    ) -> JobParseCancelled:
        if not isinstance(body, CancelJobParse):
            raise InvalidDocumentField("purpose", "岗位取消解析需指定解析尝试。")
        return parse_management.cancel(
            self.service.write_engine,
            int(record_id),
            int(body.task_id),
            self.service.actor,
        )

    def retry(
        self, record_id: str, body: RetryParseRequest, schedule: Schedule
    ) -> JobRetry:
        if not isinstance(body, RetryJobRequest):
            raise TypeError("Expected a job retry request")
        intake = self.service.intake
        result = JobRetry.model_validate(
            intake.retry(int(record_id), int(body.source_id))
        )
        schedule(intake.kick, task_id=int(result.task_id))
        return result

    def upload(
        self,
        files: list[UploadFile],
        metadata: IntakeMetadata | None,
        batch_key: str | None,
        schedule: Schedule,
    ) -> JobBatch:
        if batch_key is None:
            raise InvalidDocumentField("batchKey", "请提供岗位批次标识")
        if metadata is not None:
            raise InvalidDocumentField("metadata", "岗位上传不使用简历接入信息")
        if len(files) > MAX_BATCH_FILES:
            raise InvalidDocumentField(
                "files", f"岗位文件每批最多 {MAX_BATCH_FILES} 份"
            )
        intake = self.service.intake
        result = JobBatch.model_validate(intake.upload_batch(batch_key, files))
        schedule(intake.kick, batch_id=int(result.id))
        return result

    def original(
        self, record_id: str, source_id: str | None, preview: bool
    ) -> Response:
        if source_id is None:
            raise InvalidDocumentField("sourceId", "仅岗位原件需要来源 ID")
        content, name = self.service.intake.original(int(record_id), int(source_id))
        name = upload_name(name)
        media = _SAFE_PREVIEWS.get(name.rpartition(".")[2].lower()) if preview else None
        disposition = "inline" if media else "attachment"
        return Response(
            content,
            media_type=media or "application/octet-stream",
            headers={
                "Content-Disposition": f"{disposition}; filename*=UTF-8''{quote(name, safe='')}",
                "Cache-Control": "no-store",
                "X-Content-Type-Options": "nosniff",
                "Content-Security-Policy": "sandbox; default-src 'none'",
            },
        )


def _field_evidence(snapshot: JobSnapshot):
    parsed = snapshot.parsed_json
    groups = parsed.get("evidence") if isinstance(parsed, dict) else None
    if not isinstance(groups, dict):
        return
    for field, items in groups.items():
        if not isinstance(items, list):
            continue
        for item in items:
            if not isinstance(item, dict):
                continue
            quote = item.get("quote")
            if not isinstance(quote, str) or not quote.strip():
                continue
            locator = item.get("locator")
            if isinstance(locator, dict) and "retainedFrom" in locator:
                locator = locator.get("locator")
            location = (
                locator
                if isinstance(locator, str)
                else (
                    dumps(locator, ensure_ascii=False, separators=(",", ":"))
                    if locator
                    else None
                )
            )
            yield field, quote, location


def _warnings(snapshot: JobSnapshot) -> list[str]:
    findings = snapshot.quality_findings
    if not isinstance(findings, list):
        return []
    return [
        message
        for item in findings
        if isinstance(
            message := item.get("message") if isinstance(item, dict) else item, str
        )
        and message.strip()
    ]
