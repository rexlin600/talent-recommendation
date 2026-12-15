from typing import Annotated

from fastapi import APIRouter, Query, Request

from app.apps.web.api.parameters import JobId, TalentId, WindowId
from app.apps.web.api.recommendation.dependencies import Service
from app.common.util.request_util import RequestId
from app.schemas.common.request import PageRequest
from app.schemas.common.response import ApiResponse, Page
from app.schemas.recommendation.selection import (
    RecommendationSelection,
    RecommendationSelectionRequest,
)
from app.schemas.recommendation.workspace import (
    JobIndexRefreshResult,
    LiveRecommendationPage,
    RecommendationFeedback,
    RecommendationFeedbackInput,
    RecommendationProject,
    RecommendationProjectSearch,
)
from app.services.recommendation.service import sync_workspace_jobs

router = APIRouter(prefix="/recommendations", tags=["人才推荐"])


@router.get(
    "/desk-projects",
    operation_id="listRecommendationDeskProjects",
    summary="分页查询招聘岗位",
)
def desk_projects(
    params: Annotated[RecommendationProjectSearch, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[Page[RecommendationProject]]:
    """按关键字分页查询以岗找人工作台的招聘岗位，并返回推荐就绪状态。"""
    rows, total = service.desk_projects(params)
    return ApiResponse[Page[RecommendationProject]].ok(
        Page[RecommendationProject].from_request(params, rows, total), request_id
    )


@router.post(
    "/jobs/{job_id}/select",
    operation_id="selectRecommendationProject",
    summary="选岗并查看推荐",
)
def select_project(
    job_id: JobId,
    body: RecommendationSelectionRequest,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationSelection]:
    """同时返回所选岗位和当页推荐；画像未就绪时只返回岗位信息。"""
    return ApiResponse[RecommendationSelection].ok(
        service.select_project(int(job_id), body), request_id
    )


@router.post(
    "/jobs/{job_id}/live",
    operation_id="getLiveRecommendations",
    summary="分页查询实时推荐",
)
def live_page(
    job_id: JobId,
    body: PageRequest,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[LiveRecommendationPage]:
    """仅返回指定岗位当页的实时推荐，不重复返回岗位信息。"""
    result = service.live_page(int(job_id), body)
    return ApiResponse[LiveRecommendationPage].ok(result, request_id)


@router.post(
    "/windows/{window_id}/candidates/{talent_id}/feedback",
    operation_id="recordRecommendationFeedback",
    summary="提交推荐反馈",
)
def candidate_feedback(
    window_id: WindowId,
    talent_id: TalentId,
    body: RecommendationFeedbackInput,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationFeedback]:
    """记录对推荐人才或单条匹配条件的反馈。"""
    result = service.feedback(int(window_id), int(talent_id), body)
    return ApiResponse[RecommendationFeedback].ok(result, request_id)


@router.post(
    "/desk-projects/refresh",
    operation_id="refreshRecommendationDeskProjects",
    summary="同步招聘岗位",
)
def refresh_desk_projects(
    request: Request, request_id: RequestId
) -> ApiResponse[JobIndexRefreshResult]:
    """从业务数据库增量同步岗位搜索索引，完成后可重新读取招聘列表。"""
    return ApiResponse[JobIndexRefreshResult].ok(
        sync_workspace_jobs(request.app.state.recommendation_settings), request_id
    )
