"""HTTP endpoints for the job management workbench."""

from typing import Annotated
from urllib.parse import quote

from fastapi import (
    APIRouter,
    BackgroundTasks,
    File,
    Form,
    Query,
    UploadFile,
)
from fastapi.responses import Response

from app.apps.web.api.dependencies import JobServiceDependency as Service
from app.apps.web.api.job.upload import JobUploadRoute
from app.apps.web.api.parameters import BatchId, ConditionId, JobId, JobSourceId
from app.common.util.file_util import upload_name
from app.common.util.request_util import RequestId
from app.schemas.common.request import PageRequest
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
from app.schemas.job.archive import (
    CreateJob,
    EditJob,
    JobActivity,
    JobBatch,
    JobBatchSummary,
    JobDetail,
    JobEditRequest,
    JobPage,
    JobPasteReceipt,
    JobPublishResult,
    JobRetry,
    JobSearch,
    JobSource,
    PasteJob,
    PublishJobs,
    ReplaceJobSource,
    UpdateRecruiting,
)
from app.schemas.job.portrait import JobPortraitView, UpdateJobPortrait
from app.services.job.intake import MAX_BATCH_FILES

router = APIRouter(
    prefix="/jobs",
    tags=["岗位管理"],
    route_class=JobUploadRoute,
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


Paging = Annotated[PageRequest, Query()]


@router.get("", operation_id="searchJobs", summary="查询岗位和招聘状态数量")
def search_jobs(
    params: Annotated[JobSearch, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobPage]:
    """分页检索岗位，同时返回不同招聘状态的统计。"""
    return ApiResponse[JobPage].ok(service.search(params), request_id)


@router.post("", operation_id="createJob", summary="录入岗位草稿", status_code=201)
def create_job(
    body: CreateJob, service: Service, request_id: RequestId
) -> ApiResponse[JobDetail]:
    """录入岗位资料并保存为草稿，后续可单独发布。"""
    return ApiResponse[JobDetail].ok(service.create(body), request_id)


@router.post(
    "/paste", operation_id="pasteJob", summary="粘贴岗位描述并提交解析", status_code=202
)
def paste_job(
    body: PasteJob, service: Service, request_id: RequestId, background: BackgroundTasks
) -> ApiResponse[JobPasteReceipt]:
    """提交岗位描述文本，受理后可跟踪其解析状态。"""
    result = service.intake.paste(body.request_key, body.text)
    background.add_task(service.intake.kick, task_id=int(result["task_id"]))
    return ApiResponse[JobPasteReceipt].ok(
        JobPasteReceipt.model_validate(result), request_id
    )


@router.get("/batches", operation_id="listJobBatches", summary="分页查看岗位解析批次")
def list_batches(
    page: Paging, service: Service, request_id: RequestId
) -> ApiResponse[Page[JobBatchSummary]]:
    """按分页参数返回文件接入批次及其处理情况。"""
    result = service.intake.list_batches(page.page_no, page.page_size)
    return ApiResponse[Page[JobBatchSummary]].ok(
        Page[JobBatchSummary].model_validate(result), request_id
    )


@router.post(
    "/batches", operation_id="uploadJobBatch", summary="上传岗位文件", status_code=202
)
def upload_batch(
    service: Service,
    request_id: RequestId,
    background: BackgroundTasks,
    files: Annotated[
        list[UploadFile],
        File(
            description="待接入的岗位文件，按上传顺序逐份处理",
            min_length=1,
            max_length=MAX_BATCH_FILES,
        ),
    ],
    batch_key: Annotated[
        str,
        Form(
            alias="batchKey",
            description="调用方提供的批次标识，用于识别重复提交",
            min_length=1,
            max_length=128,
        ),
    ],
) -> ApiResponse[JobBatch]:
    """使用 multipart/form-data 同时提交批次标识和岗位文件。"""
    result = service.intake.upload_batch(batch_key, files)
    background.add_task(service.intake.kick, batch_id=int(result["id"]))
    return ApiResponse[JobBatch].ok(JobBatch.model_validate(result), request_id)


@router.get(
    "/batches/{batch_id}", operation_id="getJobBatch", summary="查看批次的解析结果"
)
def get_batch(
    batch_id: BatchId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobBatch]:
    """按批次 ID 查看各份岗位文件的解析结果。"""
    result = service.intake.batch(int(batch_id))
    return ApiResponse[JobBatch].ok(JobBatch.model_validate(result), request_id)


@router.post("/publish", operation_id="publishJobs", summary="批量发布岗位")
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


@router.get("/{job_id}", operation_id="getJob", summary="查看当前岗位档案")
def get_job(
    job_id: JobId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobDetail]:
    """按岗位 ID 读取最新资料、招聘状态及版本信息。"""
    return ApiResponse[JobDetail].ok(service.detail(int(job_id)), request_id)


@router.get(
    "/{job_id}/history", operation_id="listJobActivity", summary="查看近期岗位管理操作"
)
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
    summary="保存当前岗位档案",
)
def edit(
    job_id: JobId,
    body: EditJob,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobDetail]:
    """按当前修订保存岗位资料，防止覆盖其他人的更新。"""
    return ApiResponse[JobDetail].ok(service.edit(int(job_id), body), request_id)


@router.post(
    "/{job_id}/publish", operation_id="publishJob", summary="发布岗位并提交画像构建"
)
def publish_job(
    job_id: JobId,
    body: JobEditRequest,
    service: Service,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[JobDetail]:
    """发布当前岗位，随后可查询岗位画像构建状态。"""
    detail, queued = service.publish(int(job_id), body.edit_token)
    if queued:
        background.add_task(service.dispatch_portraits, int(job_id))
    return ApiResponse[JobDetail].ok(detail, request_id)


@router.get(
    "/{job_id}/portrait", operation_id="getJobPortrait", summary="读取独立岗位画像"
)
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
    summary="提交或重试岗位画像",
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
    summary="校准并即时生效岗位画像",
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
    summary="移除当前版本中的岗位画像条件",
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


@router.post(
    "/{job_id}/portrait/conditions/{condition_id}/restore",
    operation_id="restoreJobPortraitCondition",
    summary="恢复已从岗位画像移除的条件",
)
def restore_portrait_condition(
    job_id: JobId,
    condition_id: ConditionId,
    expected_change_token: PortraitChangeToken,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobPortraitView]:
    """以最新的变更令牌重新启用此前移除的条件。"""
    result = service.set_portrait_condition_enabled(
        int(job_id), int(condition_id), expected_change_token, enabled=True
    )
    return ApiResponse[JobPortraitView].ok(result, request_id)


@router.patch(
    "/{job_id}/recruiting",
    operation_id="updateJobRecruiting",
    summary="调整招聘状态与待招人数",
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


@router.get(
    "/{job_id}/sources",
    operation_id="listJobSources",
    summary="查看岗位原文和解析尝试",
)
def list_sources(
    job_id: JobId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[list[JobSource]]:
    """按岗位查看可追溯的输入来源与各次解析结果。"""
    return ApiResponse[list[JobSource]].ok(service.sources(int(job_id)), request_id)


@router.post(
    "/{job_id}/sources",
    operation_id="replaceJobSource",
    summary="补交手工来源并创建岗位草稿",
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


@router.post(
    "/{job_id}/sources/{source_id}/retry",
    operation_id="retryJobParse",
    summary="重新解析原始岗位来源",
    status_code=202,
)
def retry(
    job_id: JobId,
    source_id: JobSourceId,
    service: Service,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[JobRetry]:
    """对选定的岗位来源重新发起解析，保留来源以便追溯。"""
    result = service.intake.retry(int(job_id), int(source_id))
    background.add_task(service.intake.kick, task_id=int(result["task_id"]))
    return ApiResponse[JobRetry].ok(JobRetry.model_validate(result), request_id)


@router.get(
    "/{job_id}/sources/{source_id}/original",
    operation_id="downloadJobOriginal",
    summary="下载岗位来源文件",
    response_class=Response,
    responses={
        200: {
            "content": {
                "application/octet-stream": {
                    "schema": {"type": "string", "format": "binary"}
                }
            }
        }
    },
)
def download(
    job_id: JobId,
    source_id: JobSourceId,
    service: Service,
) -> Response:
    """按岗位和来源 ID 获取附件，响应体为文件内容。"""
    content, name = service.intake.original(int(job_id), int(source_id))
    return Response(
        content,
        media_type="application/octet-stream",
        headers={
            "Content-Disposition": f"attachment; filename*=UTF-8''{quote(upload_name(name), safe='')}",
            "Cache-Control": "no-store",
            "X-Content-Type-Options": "nosniff",
        },
    )
