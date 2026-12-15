from fastapi import APIRouter, Response

from app.apps.web.api.dependencies import ResumeServiceDependency as Service
from app.common.util.request_util import RequestId
from app.core.database.engine import check_database_connection
from app.schemas.health.response import HealthResponse

router = APIRouter(tags=["系统"])


@router.get("/health", operation_id="getHealth", summary="健康检查")
async def get_health(request_id: RequestId) -> HealthResponse:
    """仅检查进程是否响应，不访问数据库。"""
    return HealthResponse.ok(None, request_id)


@router.get("/ready", operation_id="getReadiness", summary="就绪检查")
def get_readiness(
    service: Service, request_id: RequestId, response: Response
) -> HealthResponse:
    """通过数据库连接检查就绪状态，响应禁止缓存。"""
    check_database_connection(service.engine)
    response.headers["Cache-Control"] = "no-store"
    return HealthResponse.ok(None, request_id)
