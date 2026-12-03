from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.resume_api import Service
from app.common.enums.talent_enums import ProfileState
from app.common.util.request_util import RequestId
from app.dao.portrait_jobs import list_job_options
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.common.request import BaseRequest
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.portrait_fit import JobComparison, JobOption, Target
from app.schemas.profile_supplement import SupplementCandidate, SupplementDecision
from app.schemas.resume.profile import RecordId
from app.schemas.talent import TalentDetail, TalentDirectorySearch, TalentList
from app.schemas.talent_profile import RebuildPortrait, TalentPortrait
from app.services.talent.directory import get_talent, list_talents
from app.services.talent.job_fit import compare_job
from app.services.talent.profile import (
    get_profile,
    read_current_profile,
    rebuild_profile,
)
from app.services.talent.profile_supplements import decide_supplement, list_supplements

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


@router.get(
    "/{talent_id}/profile/job-options",
    operation_id="portraitJobOptions",
    summary="查询可用于对照的招聘中已确认岗位",
)
def job_options(
    talent_id: RecordId,
    service: Service,
    request_id: RequestId,
    search: Annotated[str, Query(max_length=192)] = "",
) -> ApiResponse[list[JobOption]]:
    with service.engine.connect() as connection:
        if (
            read_current_profile(connection, int(talent_id)).state
            != ProfileState.AVAILABLE
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "当前没有可用于岗位对照的已发布画像"
            )
        options = list_job_options(connection, search.strip())
    return ApiResponse[list[JobOption]].ok(options, request_id)


@router.post(
    "/{talent_id}/profile/job-comparison",
    operation_id="comparePortraitJob",
    summary="按当前人才画像逐条核对指定岗位要求",
    responses={
        404: {"model": ApiResponse[ErrorDetails]},
        409: {"model": ApiResponse[ErrorDetails]},
    },
)
def job_comparison(
    talent_id: RecordId,
    body: Target,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobComparison]:
    return ApiResponse[JobComparison].ok(
        compare_job(service.engine, int(talent_id), body), request_id
    )


@router.get(
    "/{talent_id}/profile/supplements",
    operation_id="listProfileSupplements",
    summary="查看其他简历可补充的事实",
)
def supplements(
    talent_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[list[SupplementCandidate]]:
    with service.engine.connect() as connection:
        rows = list_supplements(connection, int(talent_id))
    return ApiResponse[list[SupplementCandidate]].ok(rows, request_id)


@router.post(
    "/{talent_id}/profile/supplements",
    operation_id="reviewProfileSupplement",
    summary="采纳或撤销一条补充事实",
)
def review_supplement(
    talent_id: RecordId,
    body: SupplementDecision,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[SupplementCandidate]:
    with service.engine.begin() as connection:
        row = decide_supplement(
            connection, int(talent_id), body, service.settings.resume_actor
        )
    return ApiResponse[SupplementCandidate].ok(row, request_id)
