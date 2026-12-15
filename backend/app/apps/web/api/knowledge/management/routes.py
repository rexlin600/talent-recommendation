"""Standard vocabulary queries and maintenance."""

from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.dependencies import KnowledgeServiceDependency as Service
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
from app.schemas.knowledge.directory import (
    ChangedTerm,
    CreatedTerm,
    DirectoryDetail,
    DirectoryResult,
    TermHistory,
)
from app.schemas.knowledge.management import ChangeTerm, CreateEntry, DirectoryQuery
from app.schemas.knowledge.mapping import (
    CatalogName,
    ShortText,
    StandardTerm,
    TermSearch,
)
from app.schemas.knowledge.region import RegionOption

router = APIRouter(prefix="/knowledge/management", tags=["知识库管理"])


@router.post(
    "/directory",
    operation_id="createKnowledgeEntry",
    summary="新建词条",
    response_model_exclude_unset=True,
)
def create_entry(
    body: CreateEntry, service: Service, request_id: RequestId
) -> ApiResponse[CreatedTerm]:
    """在指定词库新增标准词，返回引用及更新后的知识库版本。"""
    return ApiResponse[CreatedTerm].ok(service.create_entry(body), request_id)


@router.get(
    "/directory",
    operation_id="knowledgeDirectory",
    summary="分页查询词条",
    response_model_exclude_unset=True,
)
def list_directory(
    params: Annotated[DirectoryQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[DirectoryResult]:
    """按词库和筛选条件查询标准词，同时返回各目录的规模。"""
    return ApiResponse[DirectoryResult].ok(service.list_directory(params), request_id)


@router.get(
    "/terms",
    operation_id="mappingTerms",
    summary="搜索标准词条",
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)
def terms(
    params: Annotated[TermSearch, Query()], service: Service, request_id: RequestId
) -> ApiResponse[Page[StandardTerm]]:
    """按词库和关键词检索可用于绑定的标准词。"""
    return ApiResponse[Page[StandardTerm]].ok(service.terms(params), request_id)


@router.get("/regions", operation_id="listRegions", summary="查询行政区划")
def regions(service: Service, request_id: RequestId) -> ApiResponse[list[RegionOption]]:
    """返回可选择的行政区划，供地区条件录入和筛选使用。"""
    return ApiResponse[list[RegionOption]].ok(service.regions(), request_id)


@router.get(
    "/entry",
    operation_id="knowledgeEntry",
    summary="查看词条详情",
    response_model_exclude_unset=True,
)
def entry(
    catalog: Annotated[CatalogName, Query(description="词条所属标准词库")],
    reference: Annotated[ShortText, Query(description="词条编码或记录 ID")],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[DirectoryDetail]:
    """按词库和引用读取关系、历史与当前修订号。"""
    return ApiResponse[DirectoryDetail].ok(
        service.entry(catalog, reference), request_id
    )


@router.get(
    "/entry/history",
    operation_id="listKnowledgeTermHistory",
    summary="查看词条操作记录",
)
def entry_history(
    catalog: Annotated[CatalogName, Query(description="词条所属标准词库")],
    reference: Annotated[ShortText, Query(description="词条编码或记录 ID")],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[list[TermHistory]]:
    """独立查询词条最近 50 条审核或维护记录。"""
    return ApiResponse[list[TermHistory]].ok(
        service.term_history(catalog, reference), request_id
    )


@router.post(
    "/entry",
    operation_id="changeKnowledgeEntry",
    summary="更新词条",
    response_model_exclude_unset=True,
)
def change_entry(
    body: ChangeTerm, service: Service, request_id: RequestId
) -> ApiResponse[ChangedTerm]:
    """根据修订号提交维护操作，返回受影响字段的前后值。"""
    return ApiResponse[ChangedTerm].ok(service.change_entry(body), request_id)
