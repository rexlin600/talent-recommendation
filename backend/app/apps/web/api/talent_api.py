from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.resume_api import Service
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.resume.profile import RecordId
from app.schemas.talent import TalentDetail, TalentDirectorySearch, TalentList
from app.services.talent.directory import get_talent, list_talents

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
