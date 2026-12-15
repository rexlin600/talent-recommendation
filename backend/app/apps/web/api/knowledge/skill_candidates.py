from typing import Annotated

from fastapi import APIRouter, Path, Query

from app.apps.web.api.dependencies import KnowledgeServiceDependency as Service
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, Page
from app.schemas.knowledge.skill_candidates import (
    SkillCandidate,
    SkillCandidateQuery,
    SkillDecision,
    SkillDecisionReceipt,
)

router = APIRouter(prefix="/knowledge/skill-candidates", tags=["技能词库审核"])


@router.get("", operation_id="skillCandidates", summary="查询画像抽取的技能候选和来源")
def list_skills(
    query: Annotated[SkillCandidateQuery, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[Page[SkillCandidate]]:
    """按条件查看待处理技能及其在画像中的来源。"""
    return ApiResponse[Page[SkillCandidate]].ok(service.skills(query), request_id)


@router.post(
    "/{code}/decisions",
    operation_id="reviewSkillCandidate",
    summary="审核、合并或停用技能候选",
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
