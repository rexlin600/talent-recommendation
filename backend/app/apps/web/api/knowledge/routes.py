from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.dependencies import KnowledgeServiceDependency as Service
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
from app.schemas.knowledge.mapping import (
    MappingDecision,
    MappingGroups,
    MappingOccurrence,
    MappingQuery,
    MappingReceipt,
    StandardTerm,
    TermSearch,
)

router = APIRouter(
    prefix="/knowledge/mappings",
    tags=["词条映射审核"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


@router.get("/groups", operation_id="mappingGroups", summary="按简历或原词分组查询")
def groups(
    params: Annotated[MappingQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[MappingGroups]:
    """按分组维度和审核状态查找需要核对的业务原词。"""
    return ApiResponse[MappingGroups].ok(service.groups(params), request_id)


@router.get(
    "/occurrences",
    operation_id="mappingOccurrences",
    summary="查看原词的出现位置与解析来源",
)
def occurrences(
    params: Annotated[MappingQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[Page[MappingOccurrence]]:
    """定位原词在业务档案中的字段、上下文与解析来源。"""
    return ApiResponse[Page[MappingOccurrence]].ok(
        service.occurrences(params), request_id
    )


@router.get("/terms", operation_id="mappingTerms", summary="搜索启用的知识库标准词条")
def terms(
    params: Annotated[TermSearch, Query()], service: Service, request_id: RequestId
) -> ApiResponse[Page[StandardTerm]]:
    """按词库和关键词检索可用于绑定的标准词。"""
    return ApiResponse[Page[StandardTerm]].ok(service.terms(params), request_id)


@router.post(
    "/decisions",
    operation_id="decideMapping",
    summary="提交简历字段或语义候选的词条审核决定",
)
def decide(
    body: MappingDecision, service: Service, request_id: RequestId
) -> ApiResponse[MappingReceipt]:
    """针对选定来源提交映射决定和审核依据。"""
    return ApiResponse[MappingReceipt].ok(service.decide_mapping(body), request_id)
