"""Shared parsing management routes for batches and source-level work."""

from typing import Annotated, Literal

from fastapi import APIRouter, BackgroundTasks, Path, Query, Request
from fastapi.exceptions import RequestValidationError

from app.apps.web.api.document_dependencies import document_strategy
from app.apps.web.api.parameters import (
    BatchId,
    DocumentPurpose,
    ParseTaskId,
)
from app.common.util.request_util import RequestId
from app.schemas.common.identifiers import RecordId
from app.schemas.common.request import PageRequest
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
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
from app.services.documents.contracts import InvalidDocumentField

router = APIRouter(
    prefix="/parsing",
    tags=["解析管理"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)
Paging = Annotated[PageRequest, Query()]
Purpose = Annotated[DocumentPurpose, Path(description="解析对象类型：简历或岗位")]
ParseRecordId = Annotated[RecordId, Path(description="简历或岗位 ID")]
ReviewErrors = {
    404: {"model": ApiResponse[ErrorDetails]},
    409: {"model": ApiResponse[ErrorDetails]},
}


def _invalid_field(error: InvalidDocumentField) -> RequestValidationError:
    return RequestValidationError(
        [{"loc": ("body", error.field), "msg": error.message, "type": "value_error"}]
    )


@router.get(
    "/batches/{purpose}", operation_id="listParseBatches", summary="分页查询批次"
)
def list_batches(
    purpose: Purpose, page: Paging, request: Request, request_id: RequestId
) -> ApiResponse[Page[BatchSummary] | Page[JobBatchSummary]]:
    """按业务类型分页读取解析批次及处理状态。"""
    data = document_strategy(request, purpose).batches(page)
    return ApiResponse[Page[BatchSummary] | Page[JobBatchSummary]].ok(data, request_id)


@router.get(
    "/batches/{purpose}/{batch_id}",
    operation_id="getParseBatch",
    summary="查看批次详情",
)
def get_batch(
    purpose: Purpose, batch_id: BatchId, request: Request, request_id: RequestId
) -> ApiResponse[BatchDetail | JobBatch]:
    """按业务类型和批次 ID 查询文件、任务与处理结果。"""
    data = document_strategy(request, purpose).batch(batch_id)
    return ApiResponse[BatchDetail | JobBatch].ok(data, request_id)


@router.get(
    "/records/{purpose}/{record_id}/history",
    operation_id="getParseHistory",
    summary="查看解析记录",
)
def parse_history(
    purpose: Purpose,
    record_id: ParseRecordId,
    request: Request,
    request_id: RequestId,
    view: Annotated[
        Literal["history", "sources"], Query(description="查询完整历史或仅岗位来源")
    ] = "history",
) -> ApiResponse[list[ParseAttempt] | list[JobSource]]:
    """按类型读取同一档案的解析历史，岗位保留来源与各次解析的归属。"""
    if view == "sources" and purpose != "job":
        raise RequestValidationError(
            [
                {
                    "loc": ("query", "view"),
                    "msg": "仅岗位支持来源视图",
                    "type": "value_error",
                }
            ]
        )
    strategy = document_strategy(request, purpose)
    history = (
        strategy.history(record_id, sources_only=True)
        if view == "sources"
        else strategy.history(record_id)
    )
    return ApiResponse[list[ParseAttempt] | list[JobSource]].ok(history, request_id)


@router.get(
    "/records/{purpose}/{record_id}/attempts/{task_id}/source",
    operation_id="getParseSource",
    summary="查看解析原文",
)
def get_parse_source(
    purpose: Purpose,
    record_id: ParseRecordId,
    task_id: ParseTaskId,
    request: Request,
    request_id: RequestId,
    mask_contacts: Annotated[
        bool, Query(alias="maskContacts", description="是否遮盖原文中的联系方式")
    ] = False,
) -> ApiResponse[ParseSource]:
    """核对指定任务保存的原文与引文，按请求选择是否遮盖联系方式。"""
    return ApiResponse[ParseSource].ok(
        document_strategy(request, purpose).source(
            record_id, task_id, mask_contacts=mask_contacts
        ),
        request_id,
    )


@router.get(
    "/records/{purpose}/{record_id}/attempts/{task_id}/evidence",
    operation_id="getParseEvidence",
    summary="查看字段证据",
)
def get_parse_evidence(
    purpose: Purpose,
    record_id: ParseRecordId,
    task_id: ParseTaskId,
    request: Request,
    request_id: RequestId,
) -> ApiResponse[ParseEvidence]:
    """按简历或岗位与解析任务定位字段证据，返回脱敏引文。"""
    return ApiResponse[ParseEvidence].ok(
        document_strategy(request, purpose).evidence(record_id, task_id), request_id
    )


@router.get(
    "/records/{purpose}/{record_id}/reparse-review",
    operation_id="getReparseReview",
    summary="查看解析冲突",
    responses=ReviewErrors,
)
def get_reparse_review(
    purpose: Purpose,
    record_id: ParseRecordId,
    request: Request,
    request_id: RequestId,
    mask_contacts: Annotated[
        bool, Query(alias="maskContacts", description="是否遮盖原文中的联系方式")
    ] = True,
) -> ApiResponse[ReparseReview | JobParseReview]:
    """查看重新解析后需要人工裁决的字段差异。"""
    review = document_strategy(request, purpose).review(
        record_id, mask_contacts=mask_contacts
    )
    return ApiResponse[ReparseReview | JobParseReview].ok(review, request_id)


@router.post(
    "/records/{purpose}/{record_id}/reparse-review",
    operation_id="resolveReparseReview",
    summary="提交冲突复核",
    responses=ReviewErrors,
)
def resolve_reparse_review(
    purpose: Purpose,
    record_id: ParseRecordId,
    body: ResolveReparseReview | ResolveJobParseReview,
    request: Request,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail | JobParseReviewResult]:
    """提交当前解析冲突的复核决定；按对象类型校验档案版本。"""
    try:
        result = document_strategy(request, purpose).resolve_review(record_id, body)
    except InvalidDocumentField as error:
        raise _invalid_field(error) from error
    return ApiResponse[ResumeDetail | JobParseReviewResult].ok(result, request_id)


@router.post(
    "/records/{record_id}/retry",
    operation_id="retryParse",
    summary="重新解析",
    status_code=202,
    responses=ReviewErrors,
)
def retry_parse(
    record_id: ParseRecordId,
    body: RetryParseRequest,
    request: Request,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[ResumeDetail | JobRetry]:
    """按用途重新解析：简历核对修订号，岗位核对档案与来源的关联。"""
    result = document_strategy(request, body.purpose).retry(
        record_id, body, background.add_task
    )
    return ApiResponse[ResumeDetail | JobRetry].ok(result, request_id)


@router.post(
    "/records/{purpose}/{record_id}/cancel",
    operation_id="cancelParse",
    summary="取消解析",
    responses=ReviewErrors,
)
def cancel_parse(
    purpose: Purpose,
    record_id: ParseRecordId,
    body: ResumeAction | CancelJobParse,
    request: Request,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail | JobParseCancelled]:
    """取消待执行或执行中的解析，岗位需明确指定一次尝试。"""
    try:
        result = document_strategy(request, purpose).cancel(record_id, body)
    except InvalidDocumentField as error:
        raise _invalid_field(error) from error
    return ApiResponse[ResumeDetail | JobParseCancelled].ok(result, request_id)
