from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.resume_api import Service
from app.common.util.request_util import RequestId
from app.schemas.common.request import BaseRequest
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.resume.profile import RecordId
from app.schemas.talent import TalentDetail, TalentDirectorySearch, TalentList
from app.schemas.talent_profile import RebuildPortrait, TalentPortrait
from app.services.talent.directory import get_talent, list_talents
from app.services.talent.profile import get_profile, rebuild_profile

router = APIRouter(
    prefix="/talents",
    tags=["人才管理"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


@router.get("", operation_id="listTalents", summary="查询人才档案")
def search(
    params: Annotated[TalentDirectorySearch, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[TalentList]:
    return ApiResponse[TalentList].ok(list_talents(service.engine, params), request_id)


@router.get(
    "/{talent_id}",
    operation_id="getTalent",
    summary="查看人才及其有效关联简历",
    responses={
        404: {"model": ApiResponse[ErrorDetails], "description": "人才档案不存在"}
    },
)
def detail(
    talent_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[TalentDetail]:
    return ApiResponse[TalentDetail].ok(
        get_talent(service.engine, int(talent_id)), request_id
    )


@router.get(
    "/{talent_id}/profile",
    operation_id="getTalentProfile",
    summary="查看当前人才画像与来源证据",
    responses={404: {"model": ApiResponse[ErrorDetails]}},
)
def profile(
    talent_id: RecordId,
    params: Annotated[BaseRequest, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[TalentPortrait]:
    return ApiResponse[TalentPortrait].ok(
        get_profile(service.engine, int(talent_id)), request_id
    )


@router.post(
    "/{talent_id}/profile/rebuild",
    operation_id="rebuildTalentProfile",
    summary="请求重新生成人才画像",
    responses={
        404: {"model": ApiResponse[ErrorDetails]},
        409: {"model": ApiResponse[ErrorDetails]},
    },
)
def rebuild(
    talent_id: RecordId, body: RebuildPortrait, service: Service, request_id: RequestId
) -> ApiResponse[TalentPortrait]:
    result = rebuild_profile(
        service.engine, int(talent_id), body, service.settings.resume_actor
    )
    return ApiResponse[TalentPortrait].ok(result, request_id)
