"""HTTP endpoints for the job management workbench."""

from typing import Annotated

from fastapi import (
    APIRouter,
    BackgroundTasks,
    Query,
)

from app.apps.web.api.dependencies import JobServiceDependency as Service
from app.apps.web.api.parameters import ConditionId, JobId, JobSourceId
from app.common.util.request_util import RequestId
from app.schemas.common.request import PageRequest
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.job.archive import (
    CreateJob,
    EditJob,
    JobActivity,
    JobDetail,
    JobEditRequest,
    JobPage,
    JobPasteReceipt,
    JobPublishResult,
    JobSearch,
    PasteJob,
    PublishJobs,
    ReplaceJobSource,
    UpdateRecruiting,
)
from app.schemas.job.portrait import JobPortraitView, UpdateJobPortrait

router = APIRouter(
    prefix="/jobs",
    tags=["岗位管理"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


Paging = Annotated[PageRequest, Query()]


@router.get("", operation_id="searchJobs", summary="分页查询")
def search_jobs(
    params: Annotated[JobSearch, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobPage]:
    """分页检索岗位，同时返回不同招聘状态的统计。"""
    return ApiResponse[JobPage].ok(service.search(params), request_id)


@router.post("", operation_id="createJob", summary="新建岗位", status_code=201)
def create_job(
    body: CreateJob, service: Service, request_id: RequestId
) -> ApiResponse[JobDetail]:
    """录入岗位资料并保存为草稿，后续可单独发布。"""
    return ApiResponse[JobDetail].ok(service.create(body), request_id)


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


@router.get("/{job_id}", operation_id="getJob", summary="查看详情")
def get_job(
    job_id: JobId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobDetail]:
    """按岗位 ID 读取最新资料、招聘状态及版本信息。"""
    return ApiResponse[JobDetail].ok(service.detail(int(job_id)), request_id)


@router.get("/{job_id}/history", operation_id="listJobActivity", summary="查看操作记录")
def activity(
    job_id: JobId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[list[JobActivity]]:
    """返回指定岗位近期的操作记录，供维护时核对。"""
    return ApiResponse[list[JobActivity]].ok(service.activity(int(job_id)), request_id)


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
) -> ApiResponse[JobDetail]:
    """按当前修订保存岗位资料，防止覆盖其他人的更新。"""
    return ApiResponse[JobDetail].ok(service.edit(int(job_id), body), request_id)


@router.get("/{job_id}/portrait", operation_id="getJobPortrait", summary="查看画像")
def read_portrait(
    job_id: JobId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobPortraitView | None]:
    """读取岗位画像的当前状态、条件和变更令牌。"""
    return ApiResponse[JobPortraitView | None].ok(
        service.portrait(int(job_id)), request_id
    )


@router.post(
    "/{job_id}/portrait",
    operation_id="requestJobPortrait",
    summary="生成画像",
)
def request_portrait(
    job_id: JobId,
    service: Service,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[JobPortraitView]:
    """为指定岗位提交画像构建请求，通过画像接口查看进度。"""
    result = service.request_portrait(int(job_id))
    background.add_task(service.dispatch_portraits, int(job_id))
    return ApiResponse[JobPortraitView].ok(result, request_id)


@router.put(
    "/{job_id}/portrait",
    operation_id="calibrateJobPortrait",
    summary="校准画像",
)
def calibrate_portrait(
    job_id: JobId,
    body: UpdateJobPortrait,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobPortraitView]:
    """提交人工修订的画像条件，返回更新后的版本。"""
    result = service.calibrate_portrait(int(job_id), body)
    return ApiResponse[JobPortraitView].ok(result, request_id)


PortraitChangeToken = Annotated[
    str,
    Query(
        alias="expectedChangeToken",
        description="读取画像时返回的变更令牌，防止覆盖并发修改",
        pattern=r"^[0-9a-f]{32}$",
    ),
]


@router.delete(
    "/{job_id}/portrait/conditions/{condition_id}",
    operation_id="deleteJobPortraitCondition",
    summary="移除画像条件",
)
def delete_portrait_condition(
    job_id: JobId,
    condition_id: ConditionId,
    expected_change_token: PortraitChangeToken,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobPortraitView]:
    """使用最新变更令牌移除指定条件，保留恢复入口。"""
    result = service.set_portrait_condition_enabled(
        int(job_id), int(condition_id), expected_change_token, enabled=False
    )
    return ApiResponse[JobPortraitView].ok(result, request_id)


@router.patch(
    "/{job_id}/recruiting",
    operation_id="updateJobRecruiting",
    summary="更新招聘状态",
)
def update_recruiting(
    job_id: JobId,
    body: UpdateRecruiting,
    service: Service,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[JobDetail]:
    """更新岗位招聘状态与待招人数，返回保存结果。"""
    detail, queued = service.update_recruiting(int(job_id), body)
    if queued:
        background.add_task(service.dispatch_portraits, int(job_id))
    return ApiResponse[JobDetail].ok(detail, request_id)


@router.post(
    "/{job_id}/sources",
    operation_id="replaceJobSource",
    summary="新增岗位来源",
)
def replace_source(
    job_id: JobId,
    body: ReplaceJobSource,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobDetail]:
    """补录岗位内容作为新来源，并生成可编辑的草稿。"""
    return ApiResponse[JobDetail].ok(
        service.replace_source(int(job_id), body), request_id
    )


@router.post(
    "/{job_id}/sources/{source_id}/select",
    operation_id="selectJobSource",
    summary="选用岗位来源",
)
def select_source(
    job_id: JobId,
    source_id: JobSourceId,
    body: JobEditRequest,
    service: Service,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[JobDetail]:
    """按岗位 ID 和来源 ID 选用已有内容。"""
    detail, task_id = service.select_source(
        int(job_id), int(source_id), body.edit_token
    )
    if task_id is not None:
        background.add_task(service.intake.kick, task_id=task_id)
    return ApiResponse[JobDetail].ok(detail, request_id)
