from fastapi import APIRouter

from app.common.util.request_util import RequestId
from app.schemas.health.response import HealthResponse

router = APIRouter(tags=["系统"])


@router.get("/health", operation_id="getRpcHealth", summary="RPC 健康检查")
async def get_health(request_id: RequestId) -> HealthResponse:
    """检查内部 RPC 服务是否可响应请求。"""
    return HealthResponse.ok(None, request_id)
