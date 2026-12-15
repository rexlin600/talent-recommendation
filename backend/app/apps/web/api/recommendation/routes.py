from typing import Annotated

from fastapi import APIRouter, Query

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
    LiveRecommendationPage,
    RecommendationFeedback,
    RecommendationFeedbackInput,
    RecommendationProject,
    RecommendationProjectSearch,
)

router = APIRouter(prefix="/recommendations", tags=["人才推荐"])


@router.get(
    "/desk-projects",
    operation_id="listRecommendationDeskProjects",
    summary="分页查询招聘中的项目，不读取历史窗口",
)
def desk_projects(
    params: Annotated[RecommendationProjectSearch, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[Page[RecommendationProject]]:
    """返回工作台项目列表，历史窗口需通过历史接口查询。"""
    rows, total = service.desk_projects(params)
    return ApiResponse[Page[RecommendationProject]].ok(
        Page[RecommendationProject].from_request(params, rows, total), request_id
    )


@router.post(
    "/jobs/{job_id}/select",
    operation_id="selectRecommendationProject",
    summary="按同一岗位版本返回项目信息与实时推荐页，画像未就绪时仅返回项目信息",
)
def select_project(
    job_id: JobId,
    body: RecommendationSelectionRequest,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationSelection]:
    """同步读取所选岗位和实时推荐，画像未就绪时保留项目信息。"""
    return ApiResponse[RecommendationSelection].ok(
        service.select_project(int(job_id), body), request_id
    )


@router.post(
    "/jobs/{job_id}/live",
    operation_id="getLiveRecommendations",
    summary="实时推荐硬性条件全部满足且职业经历相关的人才",
)
def live_page(
    job_id: JobId,
    body: PageRequest,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[LiveRecommendationPage]:
    """按岗位和分页参数读取实时匹配结果，不创建固定推荐窗口。"""
    result = service.live_page(int(job_id), body)
    return ApiResponse[LiveRecommendationPage].ok(result, request_id)


@router.post(
    "/windows/{window_id}/candidates/{talent_id}/feedback",
    operation_id="recordRecommendationFeedback",
    summary="记录该次推荐或某条条件的反馈",
)
def candidate_feedback(
    window_id: WindowId,
    talent_id: TalentId,
    body: RecommendationFeedbackInput,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationFeedback]:
    """按窗口与人才 ID 记录反馈，支持对单条推荐条件反馈。"""
    result = service.feedback(int(window_id), int(talent_id), body)
    return ApiResponse[RecommendationFeedback].ok(result, request_id)
