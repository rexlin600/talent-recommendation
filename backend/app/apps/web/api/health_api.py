from fastapi import APIRouter, Response

from app.apps.web.api.resume_api import Service
from app.common.util.request_util import RequestId
from app.core.database.engine import check_database_connection
from app.schemas.health.response import HealthResponse

router = APIRouter(tags=["系统"])


@router.get("/health", operation_id="getHealth", summary="检查 API 进程存活")
async def get_health(request_id: RequestId) -> HealthResponse:
    return HealthResponse.ok(None, request_id)


@router.get("/ready", operation_id="getReadiness", summary="检查 Web API 的 MySQL 是否可用")
def get_readiness(service: Service, request_id: RequestId, response: Response) -> HealthResponse:
    check_database_connection(service.engine)
    response.headers["Cache-Control"] = "no-store"
    return HealthResponse.ok(None, request_id)
