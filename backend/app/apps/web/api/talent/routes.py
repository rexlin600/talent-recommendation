from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.dependencies import TalentServiceDependency as Service
from app.apps.web.api.parameters import ResumeId, TalentId
from app.common.util.request_util import RequestId
from app.schemas.common.request import BaseRequest
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.recommendation.fit import JobComparison, JobOption, Target
from app.schemas.resume.response import ResumeDetail
from app.schemas.talent.directory import (
    TalentDetail,
    TalentDirectorySearch,
    TalentList,
    UpdateTalentDirectory,
    UpdateTalentPrimaryResume,
)
from app.schemas.talent.profile import RebuildPortrait, TalentPortrait
from app.schemas.talent.profile_supplement import (
    SupplementCandidate,
    SupplementDecision,
)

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
    """按管理条件分页检索人才，返回当前页与总数。"""
    return ApiResponse[TalentList].ok(service.search(params), request_id)


@router.get(
    "/{talent_id}",
    operation_id="getTalent",
    summary="查看人才及其有效关联简历",
    responses={
        404: {"model": ApiResponse[ErrorDetails], "description": "人才档案不存在"}
    },
)
def detail(
    talent_id: TalentId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[TalentDetail]:
    """按人才 ID 获取档案和当前有效的关联简历。"""
    return ApiResponse[TalentDetail].ok(service.detail(int(talent_id)), request_id)


@router.patch(
    "/{talent_id}", operation_id="updateTalentDirectory", summary="原地修改人才管理字段"
)
def patch_directory(
    talent_id: TalentId,
    body: UpdateTalentDirectory,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[TalentDetail]:
    """保存人才管理信息，返回修改后的档案。"""
    return ApiResponse[TalentDetail].ok(
        service.update_directory(int(talent_id), body), request_id
    )


@router.put(
    "/{talent_id}/primary-resume/{resume_id}/profile",
    operation_id="updateTalentPrimaryResume",
    summary="在人才详情中修订当前主简历",
)
def revise_primary(
    talent_id: TalentId,
    resume_id: ResumeId,
    body: UpdateTalentPrimaryResume,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """按人才 ID 与简历 ID 定位当前主简历并提交修订。"""
    return ApiResponse[ResumeDetail].ok(
        service.revise_primary(int(talent_id), resume_id, body), request_id
    )


@router.get(
    "/{talent_id}/profile",
    operation_id="getTalentProfile",
    summary="查看当前人才画像与来源证据",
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
    talent_id: TalentId,
    body: RebuildPortrait,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[TalentPortrait]:
    """提交画像重建请求，后续可查询生成进度和结果。"""
    return ApiResponse[TalentPortrait].ok(
        service.rebuild(int(talent_id), body), request_id
    )


@router.get(
    "/{talent_id}/profile/job-options",
    operation_id="portraitJobOptions",
    summary="查询可用于对照的招聘中已确认岗位",
)
def job_options(
    talent_id: TalentId,
    service: Service,
    request_id: RequestId,
    search: Annotated[
        str, Query(max_length=192, description="用于查找对照岗位的关键词")
    ] = "",
) -> ApiResponse[list[JobOption]]:
    """按关键词查找可用于当前人才画像对照的岗位。"""
    return ApiResponse[list[JobOption]].ok(
        service.job_options(int(talent_id), search), request_id
    )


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
    talent_id: TalentId,
    body: Target,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[JobComparison]:
    """以当前画像核对所选岗位，返回每条要求的匹配情况。"""
    return ApiResponse[JobComparison].ok(
        service.compare(int(talent_id), body), request_id
    )


@router.get(
    "/{talent_id}/profile/supplements",
    operation_id="listProfileSupplements",
    summary="查看其他简历可补充的事实",
)
def supplements(
    talent_id: TalentId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[list[SupplementCandidate]]:
    """查看来自其他关联简历、可补充到当前画像的事实。"""
    return ApiResponse[list[SupplementCandidate]].ok(
        service.supplements(int(talent_id)), request_id
    )


@router.post(
    "/{talent_id}/profile/supplements",
    operation_id="reviewProfileSupplement",
    summary="采纳或撤销一条补充事实",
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
