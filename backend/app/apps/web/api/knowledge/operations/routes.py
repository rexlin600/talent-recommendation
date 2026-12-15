"""Automatic review visibility and human decisions for vocabulary operations."""

from typing import Annotated

from fastapi import APIRouter, Path, Query

from app.apps.web.api.dependencies import KnowledgeServiceDependency as Service
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
from app.schemas.knowledge.directory import (
    DirectorySources,
    GovernanceOverview,
    PairReceipt,
    PendingPairs,
)
from app.schemas.knowledge.management import PairQuery, ResolvePair, SourcesQuery
from app.schemas.knowledge.mapping import (
    MappingDecision,
    MappingGroups,
    MappingOccurrence,
    MappingQuery,
    MappingReceipt,
)
from app.schemas.knowledge.skill_candidates import (
    BatchSkillDecision,
    BatchSkillDecisionReceipt,
    SkillCandidate,
    SkillCandidateQuery,
    SkillDecision,
    SkillDecisionReceipt,
)

router = APIRouter(prefix="/knowledge/operations", tags=["知识库运营"])


@router.get(
    "/overview",
    operation_id="knowledgeOverview",
    summary="查看运营概览",
    response_model_exclude_unset=True,
)
def overview(
    service: Service, request_id: RequestId
) -> ApiResponse[GovernanceOverview]:
    """按审核状态与词库汇总当前来源的处理进度。"""
    return ApiResponse[GovernanceOverview].ok(service.overview(), request_id)


@router.get(
    "/sources",
    operation_id="knowledgeSources",
    summary="分页查询词条来源",
    response_model_exclude_unset=True,
)
def source_list(
    params: Annotated[SourcesQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[DirectorySources]:
    """按词条或原词条件检索业务出处，可选择分组显示。"""
    return ApiResponse[DirectorySources].ok(service.sources(params), request_id)


@router.get(
    "/pairs",
    operation_id="knowledgePendingPairs",
    summary="分页查询待审词对",
    response_model_exclude_unset=True,
)
def pairs(
    params: Annotated[PairQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[PendingPairs]:
    """只展示仍待处理且两侧词条版本有效的候选词对。"""
    return ApiResponse[PendingPairs].ok(service.pending_pairs(params), request_id)


@router.get(
    "/mappings/groups",
    operation_id="mappingGroups",
    summary="查询审核分组",
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)
def groups(
    params: Annotated[MappingQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[MappingGroups]:
    """按分组维度和审核状态查找需要核对的业务原词。"""
    return ApiResponse[MappingGroups].ok(service.groups(params), request_id)


@router.get(
    "/mappings/occurrences",
    operation_id="mappingOccurrences",
    summary="分页查询词条出现记录",
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)
def occurrences(
    params: Annotated[MappingQuery, Query()], service: Service, request_id: RequestId
) -> ApiResponse[Page[MappingOccurrence]]:
    """定位原词在业务档案中的字段、上下文与解析来源。"""
    return ApiResponse[Page[MappingOccurrence]].ok(
        service.occurrences(params), request_id
    )


@router.get(
    "/skill-candidates", operation_id="skillCandidates", summary="分页查询技能候选"
)
def list_skills(
    query: Annotated[SkillCandidateQuery, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[Page[SkillCandidate]]:
    """按条件查看待处理技能及其在画像中的来源。"""
    return ApiResponse[Page[SkillCandidate]].ok(service.skills(query), request_id)


@router.post(
    "/pairs",
    operation_id="resolveKnowledgePair",
    summary="审核词对",
    response_model_exclude_unset=True,
)
def resolve_pair(
    body: ResolvePair, service: Service, request_id: RequestId
) -> ApiResponse[PairReceipt]:
    """提交词对判定，发生变更时同时返回字段差异和知识库版本。"""
    return ApiResponse[PairReceipt].ok(service.resolve_pair(body), request_id)


@router.post(
    "/mappings/decisions",
    operation_id="decideMapping",
    summary="提交映射审核",
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)
def decide(
    body: MappingDecision, service: Service, request_id: RequestId
) -> ApiResponse[MappingReceipt]:
    """针对选定来源提交映射决定和审核依据。"""
    return ApiResponse[MappingReceipt].ok(service.decide_mapping(body), request_id)


@router.post(
    "/skill-candidates/{code}/decisions",
    operation_id="reviewSkillCandidate",
    summary="审核技能候选",
)
def review(
    code: Annotated[str, Path(description="待审核的技能候选编码")],
    body: SkillDecision,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[SkillDecisionReceipt]:
    """通过候选编码提交审核动作及对应的目标信息。"""
    return ApiResponse[SkillDecisionReceipt].ok(
        service.review_skill(code, body), request_id
    )


@router.post(
    "/skill-candidates/batch-decisions",
    operation_id="reviewSkillCandidateBatch",
    summary="批量审核技能候选",
)
def review_batch(
    body: BatchSkillDecision, service: Service, request_id: RequestId
) -> ApiResponse[BatchSkillDecisionReceipt]:
    """只审核显式选择的候选；已被处理的词条不会被覆盖。"""
    return ApiResponse[BatchSkillDecisionReceipt].ok(service.review_skill_batch(body), request_id)
