from fastapi import APIRouter, Query

from app.apps.web.api.resume_api import Service
from app.common.util.request_util import RequestId
from app.dao.portrait_jobs import list_job_options
from app.schemas.common.response import ApiResponse
from app.schemas.portrait_fit import JobOption
from app.schemas.recommendation import OpenRecommendationWindow, RecommendationWindow
from app.schemas.resume.profile import RecordId
from app.services.talent.recommendation import open_window, read_window

router = APIRouter(prefix="/recommendations", tags=["人才推荐"])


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
    window_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[RecommendationWindow]:
    return ApiResponse[RecommendationWindow].ok(
        read_window(service.engine, int(window_id), settings=service.settings),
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
