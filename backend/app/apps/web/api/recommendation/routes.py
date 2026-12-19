from typing import Annotated

from fastapi import APIRouter, Path, Query, Request

from app.apps.web.api.parameters import JobId, TalentId, WindowId
from app.apps.web.api.recommendation.dependencies import Service
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, Page
from app.schemas.recommendation.parallel import RunId
from app.schemas.recommendation.selection import (
    AcknowledgeRecommendations,
    ReadReceipt,
    RecommendationBatch,
    RecommendationPageRequest,
    RecommendationSelection,
    RecommendationSelectionRequest,
    RefreshRecruitingJobs,
    ReviewCandidate,
    ReviewCandidatesRequest,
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
    body: RecommendationPageRequest,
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


@router.post(
    "/jobs/{job_id}/review-candidates",
    operation_id="listRecommendationReviewCandidates",
    summary="分页查看关键工作待核实人才",
)
def review_candidates(
    job_id: JobId,
    body: ReviewCandidatesRequest,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[Page[ReviewCandidate]]:
    """返回当前批次已计分人才的待核职责和证据，不改变推荐席位或已读状态。"""
    rows, total = service.review_candidates(int(job_id), body)
    return ApiResponse[Page[ReviewCandidate]].ok(
        Page[ReviewCandidate].from_request(body, rows, total), request_id
    )


@router.post(
    "/jobs/{job_id}/read",
    operation_id="acknowledgeRecommendations",
    summary="确认查看推荐内容",
)
def acknowledge(
    job_id: JobId,
    body: AcknowledgeRecommendations,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ReadReceipt]:
    """只确认已经成功显示的内容版本，迟到的旧确认不会清除新版提醒。"""
    return ApiResponse[ReadReceipt].ok(
        service.acknowledge(int(job_id), body), request_id
    )


@router.post(
    "/batches",
    operation_id="refreshRecruitingRecommendations",
    summary="异步刷新全部在招岗位推荐",
)
def refresh_all(
    body: RefreshRecruitingJobs, service: Service, request_id: RequestId
) -> ApiResponse[RecommendationBatch]:
    """固定当前授权范围内的在招岗位，限流执行推荐刷新并返回进度。"""
    return ApiResponse[RecommendationBatch].ok(
        service.refresh_recruiting(body), request_id
    )


@router.get(
    "/batches/{batch_id}",
    operation_id="getRecommendationBatch",
    summary="读取刷新批次进度",
)
def batch_status(
    batch_id: Annotated[RunId, Path(description="全部刷新时返回的批次编号")],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationBatch]:
    """只读上一次批量刷新的进度，不触发新计算。"""
    return ApiResponse[RecommendationBatch].ok(
        service.refresh_status(batch_id), request_id
    )
