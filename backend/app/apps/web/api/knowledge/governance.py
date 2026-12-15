"""Directory, current business references and catalog decisions."""

from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.dependencies import KnowledgeServiceDependency as Service
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse
from app.schemas.knowledge.directory import (
    ChangedTerm,
    CreatedTerm,
    DirectoryDetail,
    DirectoryResult,
    DirectorySources,
    GovernanceOverview,
    PairReceipt,
    PendingPairs,
)
from app.schemas.knowledge.management import (
    ChangeTerm,
    CreateEntry,
    DirectoryQuery,
    PairQuery,
    ResolvePair,
    SourcesQuery,
)
from app.schemas.knowledge.mapping import CatalogName, ShortText

router = APIRouter(prefix="/knowledge", tags=["知识库运营"])


@router.get(
    "/governance/overview",
    operation_id="knowledgeOverview",
    summary="查看词库运营统计",
    response_model_exclude_unset=True,
)
def overview(
    service: Service, request_id: RequestId
) -> ApiResponse[GovernanceOverview]:
    """按审核状态与词库汇总当前来源的处理进度。"""
    return ApiResponse[GovernanceOverview].ok(service.overview(), request_id)


@router.get(
    "/directory",
    operation_id="knowledgeDirectory",
    summary="分页检索标准词条",
    response_model_exclude_unset=True,
)
def list_directory(
    params: Annotated[DirectoryQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[DirectoryResult]:
    """按词库和筛选条件查询标准词，同时返回各目录的规模。"""
    return ApiResponse[DirectoryResult].ok(service.list_directory(params), request_id)


@router.get(
    "/entry",
    operation_id="knowledgeEntry",
    summary="读取标准词条详情及维护历史",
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
    "/sources",
    operation_id="knowledgeSources",
    summary="查询词条的业务来源",
    response_model_exclude_unset=True,
)
def source_list(
    params: Annotated[SourcesQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[DirectorySources]:
    """按词条或原词条件检索业务出处，可选择分组显示。"""
    return ApiResponse[DirectorySources].ok(service.sources(params), request_id)


@router.post(
    "/entry",
    operation_id="changeKnowledgeEntry",
    summary="变更标准词条",
    response_model_exclude_unset=True,
)
def change_entry(
    body: ChangeTerm, service: Service, request_id: RequestId
) -> ApiResponse[ChangedTerm]:
    """根据修订号提交维护操作，返回受影响字段的前后值。"""
    return ApiResponse[ChangedTerm].ok(service.change_entry(body), request_id)


@router.post(
    "/directory",
    operation_id="createKnowledgeEntry",
    summary="新建标准词条",
    response_model_exclude_unset=True,
)
def create_entry(
    body: CreateEntry, service: Service, request_id: RequestId
) -> ApiResponse[CreatedTerm]:
    """在指定词库新增标准词，返回引用及更新后的知识库版本。"""
    return ApiResponse[CreatedTerm].ok(service.create_entry(body), request_id)


@router.get(
    "/pairs",
    operation_id="knowledgePendingPairs",
    summary="分页查询待审核词对",
    response_model_exclude_unset=True,
)
def pairs(
    params: Annotated[PairQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[PendingPairs]:
    """只展示仍待处理且两侧词条版本有效的候选词对。"""
    return ApiResponse[PendingPairs].ok(service.pending_pairs(params), request_id)


@router.post(
    "/pairs",
    operation_id="resolveKnowledgePair",
    summary="提交词对审核结果",
    response_model_exclude_unset=True,
)
def resolve_pair(
    body: ResolvePair, service: Service, request_id: RequestId
) -> ApiResponse[PairReceipt]:
    """提交词对判定，发生变更时同时返回字段差异和知识库版本。"""
    return ApiResponse[PairReceipt].ok(service.resolve_pair(body), request_id)
