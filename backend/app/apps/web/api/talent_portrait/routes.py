from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.dependencies import TalentServiceDependency as Service
from app.apps.web.api.parameters import TalentId
from app.common.util.request_util import RequestId
from app.schemas.common.identifiers import RecordId
from app.schemas.common.request import BaseRequest
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.talent.profile import RebuildPortrait, TalentPortrait
from app.schemas.talent.profile_supplement import (
    SupplementCandidate,
    SupplementDecision,
)

router = APIRouter(
    prefix="/talent-portraits",
    tags=["人才画像"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


@router.get(
    "/{talent_id}",
    operation_id="getTalentProfile",
    summary="查看画像",
    responses={404: {"model": ApiResponse[ErrorDetails]}},
)
def profile(
    talent_id: TalentId,
    params: Annotated[BaseRequest, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[TalentPortrait]:
    """获取当前画像及支持画像结论的来源信息。"""
    return ApiResponse[TalentPortrait].ok(service.profile(int(talent_id)), request_id)


@router.get(
    "/{talent_id}/supplements",
    operation_id="listProfileSupplements",
    summary="查看补充事实",
)
def supplements(
    talent_id: TalentId,
    service: Service,
    request_id: RequestId,
    resume_id: Annotated[
        RecordId | None,
        Query(alias="resumeId", description="限定到已确认的非主简历 ID"),
    ] = None,
) -> ApiResponse[list[SupplementCandidate]]:
    """查看来自其他关联简历、可补充到当前画像的事实。"""
    return ApiResponse[list[SupplementCandidate]].ok(
        service.supplements(int(talent_id), int(resume_id) if resume_id else None),
        request_id,
    )


@router.post(
    "/{talent_id}/supplements",
    operation_id="reviewProfileSupplement",
    summary="审核补充事实",
)
def review_supplement(
    talent_id: TalentId,
    body: SupplementDecision,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[SupplementCandidate]:
    """提交单条补充事实的采纳或撤销决定。"""
    return ApiResponse[SupplementCandidate].ok(
        service.review_supplement(int(talent_id), body), request_id
    )


@router.post(
    "/{talent_id}/rebuild",
    operation_id="rebuildTalentProfile",
    summary="重建画像",
    responses={
        404: {"model": ApiResponse[ErrorDetails]},
        409: {"model": ApiResponse[ErrorDetails]},
    },
)
def rebuild(
    talent_id: TalentId,
    body: RebuildPortrait,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[TalentPortrait]:
    """提交画像重建请求，后续可查询生成进度和结果。"""
    return ApiResponse[TalentPortrait].ok(
        service.rebuild(int(talent_id), body), request_id
    )
