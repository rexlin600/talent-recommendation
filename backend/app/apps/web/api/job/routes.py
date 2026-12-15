"""HTTP endpoints for the job management workbench."""

from typing import Annotated

from fastapi import (
    APIRouter,
    BackgroundTasks,
    Query,
)

from app.apps.web.api.dependencies import JobServiceDependency as Service
from app.apps.web.api.parameters import JobId
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.job.archive import (
    EditJob,
    JobDetail,
    JobPage,
    JobPasteReceipt,
    JobPublishResult,
    JobSearch,
    PasteJob,
    PublishJobs,
)

router = APIRouter(
    prefix="/jobs",
    tags=["岗位管理"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


@router.post("/paste", operation_id="pasteJob", summary="粘贴录入", status_code=202)
def paste_job(
    body: PasteJob, service: Service, request_id: RequestId, background: BackgroundTasks
) -> ApiResponse[JobPasteReceipt]:
    """提交岗位描述文本，受理后可跟踪其解析状态。"""
    result = service.intake.paste(body.request_key, body.text)
    background.add_task(service.intake.kick, task_id=int(result["task_id"]))
    return ApiResponse[JobPasteReceipt].ok(
        JobPasteReceipt.model_validate(result), request_id
    )


@router.get("", operation_id="searchJobs", summary="分页查询")
def search_jobs(
    params: Annotated[JobSearch, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobPage]:
    """分页检索岗位，同时返回不同招聘状态的统计。"""
    return ApiResponse[JobPage].ok(service.search(params), request_id)


@router.get("/{job_id}", operation_id="getJob", summary="查看详情")
def get_job(
    job_id: JobId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobDetail]:
    """按岗位 ID 读取最新资料、招聘状态及版本信息。"""
    return ApiResponse[JobDetail].ok(service.detail(int(job_id)), request_id)


@router.put(
    "/{job_id}/facts",
    operation_id="saveJobProfile",
    summary="保存档案",
)
def edit(
    job_id: JobId,
    body: EditJob,
    service: Service,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[JobDetail]:
    """按当前修订保存岗位资料与招聘状态，防止覆盖其他人的更新。"""
    detail, queued = service.edit(int(job_id), body)
    if queued:
        background.add_task(service.dispatch_portraits, int(job_id))
    return ApiResponse[JobDetail].ok(detail, request_id)


@router.post("/publish", operation_id="publishJobs", summary="发布岗位")
def publish_jobs(
    body: PublishJobs,
    service: Service,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[list[JobPublishResult]]:
    """提交待发布的岗位清单，逐项查看处理结果。"""
    results, queued = service.publish_many(body)
    if queued:
        background.add_task(service.dispatch_published_portraits, queued)
    return ApiResponse[list[JobPublishResult]].ok(results, request_id)
