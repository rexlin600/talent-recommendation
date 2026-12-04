from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.resume_api import Service
from app.common.util.request_util import RequestId
from app.dao.mapping_review import mapping_groups, mapping_occurrences
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
from app.schemas.resume.mapping import (
    MappingDecision,
    MappingGroups,
    MappingOccurrence,
    MappingQuery,
    MappingReceipt,
    StandardTerm,
    TermSearch,
)
from app.services.resume.mapping_catalog import search_terms
from app.services.resume.mapping_review import MappingReviewService

router = APIRouter(
    prefix="/knowledge/mappings",
    tags=["词条映射审核"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


@router.get("/groups", operation_id="mappingGroups", summary="按简历或原词分组查询")
def groups(
    params: Annotated[MappingQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[MappingGroups]:
    return ApiResponse[MappingGroups].ok(
        mapping_groups(service.engine, params), request_id
    )


@router.get(
    "/occurrences",
    operation_id="mappingOccurrences",
    summary="查看原词的出现位置与解析来源",
)
def occurrences(
    params: Annotated[MappingQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[Page[MappingOccurrence]]:
    return ApiResponse[Page[MappingOccurrence]].ok(
        mapping_occurrences(service.engine, params), request_id
    )


@router.get("/terms", operation_id="mappingTerms", summary="搜索启用的知识库标准词条")
def terms(
    params: Annotated[TermSearch, Query()], service: Service, request_id: RequestId
) -> ApiResponse[Page[StandardTerm]]:
    with service.engine.connect() as connection:
        page = search_terms(connection, params.catalog, params.q, params)
    return ApiResponse[Page[StandardTerm]].ok(page, request_id)


@router.post(
    "/decisions",
    operation_id="decideMapping",
    summary="提交简历字段或语义候选的词条审核决定",
)
def decide(
    body: MappingDecision, service: Service, request_id: RequestId
) -> ApiResponse[MappingReceipt]:
    receipt = MappingReviewService(service.archive).decide(body)
    return ApiResponse[MappingReceipt].ok(
        MappingReceipt.model_validate(receipt), request_id
    )
