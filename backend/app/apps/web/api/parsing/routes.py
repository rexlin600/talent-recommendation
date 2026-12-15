"""Shared parsing management routes for batches and source-level work."""

from typing import Annotated

from fastapi import APIRouter, BackgroundTasks, Path, Query, Request

from app.apps.web.api.dependencies import (
    ResumeServiceDependency as ResumeService,
)
from app.apps.web.api.dependencies import (
    get_job_service,
    get_resume_service,
)
from app.apps.web.api.parameters import (
    BatchId,
    DocumentPurpose,
    ParseTaskId,
    ResumeId,
)
from app.common.util.request_util import RequestId
from app.schemas.common.identifiers import RecordId
from app.schemas.common.request import PageRequest
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
from app.schemas.job.archive import JobBatch, JobBatchSummary, JobRetry, JobSource
from app.schemas.parsing.request import RetryParseRequest, RetryResumeRequest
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

router = APIRouter(
    prefix="/parsing",
    tags=["解析管理"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)
Paging = Annotated[PageRequest, Query()]
Purpose = Annotated[DocumentPurpose, Path(description="批次归属：简历或岗位")]
ReviewErrors = {
    404: {"model": ApiResponse[ErrorDetails]},
    409: {"model": ApiResponse[ErrorDetails]},
}


@router.get(
    "/batches/{purpose}", operation_id="listParseBatches", summary="分页查询批次"
)
def list_batches(
    purpose: Purpose, page: Paging, request: Request, request_id: RequestId
) -> ApiResponse[Page[BatchSummary] | Page[JobBatchSummary]]:
    """按业务类型分页读取解析批次及处理状态。"""
    if purpose == "resume":
        data = get_resume_service(request).batches(page)
    else:
        result = get_job_service(request).intake.list_batches(
            page.page_no, page.page_size
        )
        data = Page[JobBatchSummary].model_validate(result)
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
    if purpose == "resume":
        data = get_resume_service(request).batch(batch_id)
    else:
        data = JobBatch.model_validate(
            get_job_service(request).intake.batch(int(batch_id))
        )
    return ApiResponse[BatchDetail | JobBatch].ok(data, request_id)


@router.get(
    "/resumes/{resume_id}/parse-tasks/{task_id}/evidence",
    operation_id="getResumeParseEvidence",
    summary="查看字段证据",
)
def get_resume_parse_evidence(
    resume_id: ResumeId,
    task_id: ParseTaskId,
    service: ResumeService,
    request_id: RequestId,
) -> ApiResponse[ParseEvidence]:
    """按简历和解析任务定位字段证据，可选择遮盖联系方式。"""
    return ApiResponse[ParseEvidence].ok(
        service.evidence(resume_id, task_id), request_id
    )


@router.get(
    "/resumes/{resume_id}/parse-tasks/{task_id}/source",
    operation_id="getResumeParseSource",
    summary="查看解析原文",
)
def get_resume_parse_source(
    resume_id: ResumeId,
    task_id: ParseTaskId,
    service: ResumeService,
    request_id: RequestId,
    mask_contacts: Annotated[
        bool, Query(alias="maskContacts", description="是否遮盖原文中的联系方式")
    ] = False,
) -> ApiResponse[ParseSource]:
    """核对指定任务保存的原文与引文，按请求选择是否遮盖联系方式。"""
    return ApiResponse[ParseSource].ok(
        service.parse_source(resume_id, task_id, mask_contacts=mask_contacts),
        request_id,
    )


@router.get(
    "/resumes/{resume_id}/reparse-review",
    operation_id="getReparseReview",
    summary="查看解析冲突",
    responses=ReviewErrors,
)
def get_reparse_review(
    resume_id: ResumeId,
    service: ResumeService,
    request_id: RequestId,
    mask_contacts: Annotated[
        bool, Query(alias="maskContacts", description="是否遮盖原文中的联系方式")
    ] = True,
) -> ApiResponse[ReparseReview]:
    """查看重新解析后需要人工裁决的字段差异。"""
    return ApiResponse[ReparseReview].ok(
        service.reparse_review(resume_id, mask_contacts=mask_contacts), request_id
    )


@router.post(
    "/resumes/{resume_id}/reparse-review",
    operation_id="resolveReparseReview",
    summary="提交冲突复核",
    responses=ReviewErrors,
)
def resolve_reparse_review(
    resume_id: ResumeId,
    body: ResolveReparseReview,
    service: ResumeService,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """提交各处冲突的处理选择，确认后返回最新入库结果。"""
    return ApiResponse[ResumeDetail].ok(
        service.resolve_reparse_review(resume_id, body), request_id
    )


@router.post(
    "/resumes/{resume_id}/cancel-parse",
    operation_id="cancelResumeParse",
    summary="取消解析",
)
def cancel_resume_parse(
    resume_id: ResumeId,
    body: ResumeAction,
    service: ResumeService,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """请求停止当前解析任务，结果以返回的简历状态为准。"""
    return ApiResponse[ResumeDetail].ok(service.cancel(resume_id, body), request_id)


@router.get(
    "/records/{purpose}/{record_id}/history",
    operation_id="getParseHistory",
    summary="查看解析记录",
)
def parse_history(
    purpose: Purpose,
    record_id: Annotated[RecordId, Path(description="简历或岗位 ID")],
    request: Request,
    request_id: RequestId,
) -> ApiResponse[list[ParseAttempt] | list[JobSource]]:
    """按类型读取同一档案的解析历史，岗位保留来源与各次解析的归属。"""
    if purpose == "resume":
        history = get_resume_service(request).attempts(record_id)
    else:
        history = get_job_service(request).sources(int(record_id))
    return ApiResponse[list[ParseAttempt] | list[JobSource]].ok(history, request_id)


@router.post(
    "/records/{record_id}/retry",
    operation_id="retryParse",
    summary="重新解析",
    status_code=202,
    responses=ReviewErrors,
)
def retry_parse(
    record_id: Annotated[RecordId, Path(description="简历或岗位 ID")],
    body: RetryParseRequest,
    request: Request,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[ResumeDetail | JobRetry]:
    """按用途重新解析：简历核对修订号，岗位核对档案与来源的关联。"""
    if isinstance(body, RetryResumeRequest):
        result = get_resume_service(request).retry(record_id, body)
    else:
        intake = get_job_service(request).intake
        receipt = intake.retry(int(record_id), int(body.source_id))
        result = JobRetry.model_validate(receipt)
        background.add_task(intake.kick, task_id=int(result.task_id))
    return ApiResponse[ResumeDetail | JobRetry].ok(result, request_id)
