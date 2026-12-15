"""Test-only HTTP adapter for the SQL reference and historical window fixtures."""

from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.parameters import JobId, WindowId
from app.apps.web.api.recommendation.dependencies import Service
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, Page
from app.schemas.recommendation.fit import JobOption
from app.schemas.recommendation.workspace import (
    OpenRecommendationWindow,
    RecommendationHistoryEntry,
    RecommendationHistorySearch,
    RecommendationProject,
    RecommendationProjectDetail,
    RecommendationProjectSearch,
    RecommendationWindow,
)

router = APIRouter(prefix="/recommendations", tags=["人才推荐"])


@router.get(
    "/projects",
    operation_id="listRecommendationProjects",
    summary="分页查询招聘中的项目及推荐就绪状态",
)
def list_projects(
    params: Annotated[RecommendationProjectSearch, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[Page[RecommendationProject]]:
    """按筛选条件列出招聘中的项目及各自的可推荐状态。"""
    rows, total = service.projects(params)
    return ApiResponse[Page[RecommendationProject]].ok(
        Page[RecommendationProject].from_request(params, rows, total), request_id
    )


@router.get(
    "/projects/{job_id}",
    operation_id="getRecommendationProject",
    summary="读取单个招聘中项目及生效的推荐条件",
)
def get_project(
    job_id: JobId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationProjectDetail]:
    """按岗位 ID 读取项目详情和当前生效的推荐条件。"""
    return ApiResponse[RecommendationProjectDetail].ok(
        service.project(int(job_id)), request_id
    )


@router.get(
    "/history",
    operation_id="listRecommendationHistory",
    summary="分页查看本租户岗位的历史推荐窗口元数据",
)
def history(
    params: Annotated[RecommendationHistorySearch, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[Page[RecommendationHistoryEntry]]:
    """查询历史窗口的元数据，可凭窗口 ID 读取历史结果。"""
    rows, total = service.history(params)
    return ApiResponse[Page[RecommendationHistoryEntry]].ok(
        Page[RecommendationHistoryEntry].from_request(params, rows, total), request_id
    )


@router.get(
    "/jobs", operation_id="listRecommendationJobs", summary="列出可用于推荐的已确认岗位"
)
def list_jobs(
    service: Service,
    request_id: RequestId,
    search: str = Query(
        default="", max_length=128, description="用于查找推荐岗位的关键词"
    ),
) -> ApiResponse[list[JobOption]]:
    """按关键词筛选可作为推荐输入的岗位。"""
    jobs = service.jobs(search)
    return ApiResponse[list[JobOption]].ok(jobs, request_id)


@router.post(
    "/jobs/{job_id}/windows",
    operation_id="openRecommendationWindow",
    summary="按已确认岗位生成推荐窗口",
)
def create_window(
    job_id: JobId,
    body: OpenRecommendationWindow,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationWindow]:
    """按指定席位数量生成推荐窗口，返回窗口 ID 和候选信息。"""
    result = service.open_window(int(job_id), body.size)
    return ApiResponse[RecommendationWindow].ok(result, request_id)


@router.get(
    "/windows/{window_id}",
    operation_id="getRecommendationWindow",
    summary="读取当前有效的推荐席位",
)
def get_window(
    window_id: WindowId,
    service: Service,
    request_id: RequestId,
    historical: Annotated[
        bool, Query(description="是否按历史记录读取推荐窗口")
    ] = False,
) -> ApiResponse[RecommendationWindow]:
    """按窗口 ID 读取候选席位，查看历史窗口时请指定 historical。"""
    return ApiResponse[RecommendationWindow].ok(
        service.read_window(int(window_id), historical=historical),
        request_id,
    )


@router.post(
    "/windows/{window_id}/refill",
    operation_id="refillRecommendationWindow",
    summary="从同一基础池补齐推荐席位",
)
def refill_window(
    window_id: WindowId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationWindow]:
    """在原窗口的基础候选池内为可补席位补充人才。"""
    result = service.read_window(int(window_id), refill=True)
    return ApiResponse[RecommendationWindow].ok(result, request_id)
