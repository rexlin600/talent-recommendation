"""岗位画像接口。"""

from typing import Annotated

from fastapi import APIRouter, BackgroundTasks, Query

from app.apps.web.api.dependencies import JobServiceDependency as Service
from app.apps.web.api.parameters import ConditionId, JobId
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.job.portrait import JobPortraitView, UpdateJobPortrait
from app.schemas.job.scoring import ConfirmMigration, UpdateScorePolicy

router = APIRouter(
    prefix="/job-portraits",
    tags=["岗位画像"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


PortraitChangeToken = Annotated[
    str,
    Query(
        alias="expectedChangeToken",
        description="读取画像时返回的变更令牌，防止覆盖并发修改",
        pattern=r"^[0-9a-f]{32}$",
    ),
]


@router.post(
    "/{job_id}",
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


@router.get("/{job_id}", operation_id="getJobPortrait", summary="查看画像")
def read_portrait(
    job_id: JobId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobPortraitView | None]:
    """读取岗位画像的当前状态、条件和变更令牌。"""
    return ApiResponse[JobPortraitView | None].ok(
        service.portrait(int(job_id)), request_id
    )


@router.put(
    "/{job_id}",
    operation_id="calibrateJobPortrait",
    summary="校准画像",
)
def calibrate_portrait(
    job_id: JobId,
    body: UpdateJobPortrait | ConfirmMigration,
    background: BackgroundTasks,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobPortraitView]:
    """提交人工修订的画像条件或已预览的迁移确认，返回更新后的版本。"""
    result = service.calibrate_portrait(int(job_id), body)
    background.add_task(service.deliver_portrait, int(job_id))
    return ApiResponse[JobPortraitView].ok(result, request_id)


@router.put(
    "/{job_id}/score-policy",
    operation_id="saveJobScorePolicy",
    summary="保存岗位评分分值",
)
def save_score_policy(
    job_id: JobId,
    body: UpdateScorePolicy,
    service: Service,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[JobPortraitView]:
    """按当前画像与策略版本校验全部父条件，一次保存总计一百分的分配。"""
    result = service.save_score_policy(int(job_id), body)
    background.add_task(service.deliver_portrait, int(job_id))
    return ApiResponse[JobPortraitView].ok(result, request_id)


@router.delete(
    "/{job_id}/conditions/{condition_id}",
    operation_id="deleteJobPortraitCondition",
    summary="移除画像条件",
)
def delete_portrait_condition(
    job_id: JobId,
    condition_id: ConditionId,
    expected_change_token: PortraitChangeToken,
    background: BackgroundTasks,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobPortraitView]:
    """使用最新变更令牌移除指定条件，保留恢复入口。"""
    result = service.set_portrait_condition_enabled(
        int(job_id), int(condition_id), expected_change_token, enabled=False
    )
    background.add_task(service.deliver_portrait, int(job_id))
    return ApiResponse[JobPortraitView].ok(result, request_id)
