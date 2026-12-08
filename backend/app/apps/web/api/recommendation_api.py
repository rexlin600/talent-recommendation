from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.resume_api import Service
from app.common.util.request_util import RequestId
from app.dao.portrait_jobs import (
    get_recommendation_project,
    list_job_options,
    list_recommendation_history,
    list_recommendation_projects,
)
from app.schemas.common.response import ApiResponse, Page
from app.schemas.portrait_fit import JobOption
from app.schemas.recommendation import (
    OpenRecommendationWindow,
    RecommendationFeedback,
    RecommendationFeedbackInput,
    RecommendationHistoryEntry,
    RecommendationHistorySearch,
    RecommendationProject,
    RecommendationProjectSearch,
    RecommendationReview,
    RecommendationReviewPage,
    RecommendationReviewQuery,
    RecommendationWindow,
)
from app.schemas.resume.profile import RecordId
from app.services.talent.recommendation import (
    exclusion_details,
    open_window,
    read_window,
    window_reviews,
)
from app.services.talent.recommendation_feedback import record_feedback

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
    with service.engine.connect() as connection:
        rows, total = list_recommendation_projects(
            connection, params.search, params.offset, params.page_size
        )
    return ApiResponse[Page[RecommendationProject]].ok(
        Page[RecommendationProject].from_request(params, rows, total), request_id
    )


@router.get(
    "/projects/{job_id}",
    operation_id="getRecommendationProject",
    summary="读取单个招聘中项目及推荐就绪状态",
)
def get_project(
    job_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[RecommendationProject]:
    with service.engine.connect() as connection:
        project = get_recommendation_project(connection, int(job_id))
    return ApiResponse[RecommendationProject].ok(
        RecommendationProject.model_validate(project), request_id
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
    with service.engine.connect() as connection:
        rows, total = list_recommendation_history(
            connection,
            params.search,
            int(params.job_id) if params.job_id else None,
            params.offset,
            params.page_size,
        )
    return ApiResponse[Page[RecommendationHistoryEntry]].ok(
        Page[RecommendationHistoryEntry].from_request(params, rows, total), request_id
    )


@router.get(
    "/jobs", operation_id="listRecommendationJobs", summary="列出可用于推荐的已确认岗位"
)
def list_jobs(
    service: Service,
    request_id: RequestId,
    search: str = Query(default="", max_length=128),
) -> ApiResponse[list[JobOption]]:
    with service.engine.connect() as connection:
        jobs = list_job_options(connection, search)
    return ApiResponse[list[JobOption]].ok(jobs, request_id)


@router.post(
    "/jobs/{job_id}/windows",
    operation_id="openRecommendationWindow",
    summary="按已确认岗位生成推荐窗口",
)
def create_window(
    job_id: RecordId,
    body: OpenRecommendationWindow,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationWindow]:
    result = open_window(
        service.engine,
        service.settings,
        int(job_id),
        body.size,
        service.settings.resume_actor,
    )
    return ApiResponse[RecommendationWindow].ok(result, request_id)


@router.get(
    "/windows/{window_id}",
    operation_id="getRecommendationWindow",
    summary="读取当前有效的推荐席位",
)
def get_window(
    window_id: RecordId,
    service: Service,
    request_id: RequestId,
    historical: bool = False,
) -> ApiResponse[RecommendationWindow]:
    return ApiResponse[RecommendationWindow].ok(
        read_window(
            service.engine,
            int(window_id),
            settings=service.settings,
            historical=historical,
        ),
        request_id,
    )


@router.post(
    "/windows/{window_id}/refill",
    operation_id="refillRecommendationWindow",
    summary="从同一基础池继续核验并补齐席位",
)
def refill_window(
    window_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[RecommendationWindow]:
    result = read_window(
        service.engine,
        int(window_id),
        actor=service.settings.resume_actor,
        settings=service.settings,
    )
    return ApiResponse[RecommendationWindow].ok(result, request_id)


@router.post(
    "/windows/{window_id}/candidates/{talent_id}/feedback",
    operation_id="recordRecommendationFeedback",
    summary="记录该次推荐或某条条件的反馈",
)
def candidate_feedback(
    window_id: RecordId,
    talent_id: RecordId,
    body: RecommendationFeedbackInput,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationFeedback]:
    result = record_feedback(
        service.engine,
        int(window_id),
        int(talent_id),
        body,
        service.settings.resume_actor,
    )
    return ApiResponse[RecommendationFeedback].ok(result, request_id)


@router.get(
    "/windows/{window_id}/reviews",
    operation_id="listRecommendationReviews",
    summary="按条件分页查看当前可复核的待核验或排除证据",
)
def review_page(
    window_id: RecordId,
    query: Annotated[RecommendationReviewQuery, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[RecommendationReviewPage]:
    return ApiResponse[RecommendationReviewPage].ok(
        window_reviews(service.engine, int(window_id), query), request_id
    )


@router.get(
    "/windows/{window_id}/exclusions/{requirement_id}",
    operation_id="listRecommendationExclusionDetails",
    summary="查看同一硬门槛的有效排除明细",
)
def exclusions(
    window_id: RecordId,
    requirement_id: RecordId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[list[RecommendationReview]]:
    result = exclusion_details(service.engine, int(window_id), int(requirement_id))
    return ApiResponse[list[RecommendationReview]].ok(result, request_id)
