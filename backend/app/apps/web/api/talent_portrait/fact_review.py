"""Human review of independently sourced personal facts."""

from typing import Annotated

from fastapi import APIRouter, Path, Query

from app.apps.web.api.dependencies import TalentServiceDependency as Service
from app.common.util.request_util import RequestId
from app.schemas.common.identifiers import RecordId
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.talent.fact_review import (
    FactReviewAction,
    FactReviewItem,
    FactReviewPage,
    ReviewState,
)
from app.services.talent.profile.fact_review import act, list_reviews

router = APIRouter(
    prefix="/talent-fact-reviews",
    tags=["人才画像"],
    responses={
        403: {"model": ApiResponse[ErrorDetails]},
        422: {"model": ApiResponse[ErrorDetails]},
    },
)


@router.get("", operation_id="listTalentFactReviews", summary="查看个人事实审核记录")
def queue(
    service: Service,
    request_id: RequestId,
    state: Annotated[ReviewState | None, Query(description="按审核状态查询")] = None,
    talent_id: Annotated[
        RecordId | None, Query(alias="talentId", description="所属人才编号")
    ] = None,
    cursor: Annotated[
        RecordId | None, Query(description="继续查询的审核记录游标")
    ] = None,
    size: Annotated[int, Query(ge=1, le=50, description="每页记录数")] = 20,
) -> ApiResponse[FactReviewPage]:
    """仅授权审核人可查看脱敏证据与登记属性。"""
    return ApiResponse[FactReviewPage].ok(
        list_reviews(
            service, state=state, talent_id=talent_id, cursor=cursor, size=size
        ),
        request_id,
    )


@router.post(
    "/{id}/actions",
    operation_id="reviewTalentFact",
    summary="核准、驳回或撤回个人事实",
    responses={
        404: {"model": ApiResponse[ErrorDetails]},
        409: {"model": ApiResponse[ErrorDetails]},
    },
)
def action(
    id: Annotated[RecordId, Path(description="审核记录编号")],
    body: FactReviewAction,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[FactReviewItem]:
    """校验证据修订与审核版本，通过画像发布链路生效。"""
    return ApiResponse[FactReviewItem].ok(act(service, int(id), body), request_id)
