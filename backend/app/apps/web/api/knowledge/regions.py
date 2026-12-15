from fastapi import APIRouter

from app.apps.web.api.dependencies import KnowledgeServiceDependency as Service
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse
from app.schemas.knowledge.region import RegionOption

router = APIRouter(prefix="/knowledge", tags=["地区词库"])


@router.get("/regions", operation_id="listRegions", summary="查询启用的行政区划选项")
def regions(service: Service, request_id: RequestId) -> ApiResponse[list[RegionOption]]:
    """返回可选择的行政区划，供地区条件录入和筛选使用。"""
    return ApiResponse[list[RegionOption]].ok(service.regions(), request_id)
