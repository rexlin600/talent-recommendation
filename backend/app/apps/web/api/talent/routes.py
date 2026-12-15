from typing import Annotated

from fastapi import APIRouter, Query

from app.apps.web.api.dependencies import TalentServiceDependency as Service
from app.apps.web.api.parameters import TalentId
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
from app.schemas.resume.response import TalentOption
from app.schemas.talent.directory import (
    TalentDetail,
    TalentList,
    TalentPageRequest,
    TalentSource,
    UpdateTalentDirectory,
    UpdateTalentPrimaryResume,
)
from app.schemas.talent.profile import TalentEvidenceView

router = APIRouter(
    prefix="/talents",
    tags=["人才管理"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


@router.get("", operation_id="listTalents", summary="分页查询")
def search(
    params: Annotated[TalentPageRequest, Query()],
    service: Service,
    request_id: RequestId,
) -> ApiResponse[TalentList | Page[TalentOption]]:
    """分页查询人才目录或基础字段，可只筛选可关联的人才。"""
    return ApiResponse[TalentList | Page[TalentOption]].ok(
        service.search(params), request_id
    )


@router.get(
    "/{talent_id}",
    operation_id="getTalent",
    summary="查看详情",
    responses={
        404: {"model": ApiResponse[ErrorDetails], "description": "人才档案不存在"}
    },
)
def detail(
    talent_id: TalentId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[TalentDetail]:
    """按人才 ID 获取档案详情，不返回关联简历和字段证据。"""
    return ApiResponse[TalentDetail].ok(service.detail(int(talent_id)), request_id)


@router.get(
    "/{talent_id}/resumes", operation_id="listTalentResumes", summary="查看关联简历"
)
def linked_resumes(
    talent_id: TalentId, service: Service, request_id: RequestId
) -> ApiResponse[list[TalentSource]]:
    """查询当前具有有效关联的简历及原文件元数据。"""
    return ApiResponse[list[TalentSource]].ok(
        service.linked_resumes(int(talent_id)), request_id
    )


@router.get(
    "/{talent_id}/evidence", operation_id="getTalentEvidence", summary="查看来源与证据"
)
def source_evidence(
    talent_id: TalentId, service: Service, request_id: RequestId
) -> ApiResponse[TalentEvidenceView]:
    """查询当前发布画像的字段证据和可访问来源。"""
    return ApiResponse[TalentEvidenceView].ok(
        service.source_evidence(int(talent_id)), request_id
    )


@router.patch(
    "/{talent_id}", operation_id="updateTalentDirectory", summary="更新人才档案"
)
def patch_directory(
    talent_id: TalentId,
    body: UpdateTalentDirectory | UpdateTalentPrimaryResume,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[TalentDetail]:
    """更新人才管理信息或修订当前主简历，分别保留原有并发和归属校验。"""
    return ApiResponse[TalentDetail].ok(
        service.update_archive(int(talent_id), body), request_id
    )
