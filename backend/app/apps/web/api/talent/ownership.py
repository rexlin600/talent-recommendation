"""Talent ownership controls over ingested résumé archives."""

from fastapi import APIRouter

from app.apps.web.api.dependencies import ResumeServiceDependency as Service
from app.apps.web.api.parameters import ResumeId
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.resume.request import (
    CreateLinkedTalent,
    IdentityMatchPermission,
    LinkTalent,
    ResumeAction,
)
from app.schemas.resume.response import ResumeDetail

router = APIRouter(
    prefix="/talents/resume-ownership",
    tags=["人才管理"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)

ReviewErrors = {
    404: {"model": ApiResponse[ErrorDetails]},
    409: {"model": ApiResponse[ErrorDetails]},
}


@router.put(
    "/{resume_id}/identity-match-permission",
    operation_id="setResumeIdentityMatchPermission",
    summary="设置比对许可",
    description="撤回许可会停止身份比对并关闭待审候选。已确认的档案归属继续有效。",
    responses=ReviewErrors,
)
def set_resume_identity_match_permission(
    resume_id: ResumeId,
    body: IdentityMatchPermission,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(
        service.set_identity_match_permission(resume_id, body), request_id
    )


@router.put(
    "/{resume_id}/link", operation_id="linkResumeTalent", summary="更改人才归属"
)
def link_resume_talent(
    resume_id: ResumeId,
    body: LinkTalent | CreateLinkedTalent,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """传 talentId 关联已有档案，或传 mode=new 新建人才并转移当前简历。"""
    return ApiResponse[ResumeDetail].ok(
        service.link_talent(resume_id, body), request_id
    )


@router.post(
    "/{resume_id}/recheck",
    operation_id="recheckResumeTalent",
    summary="重新匹配人才",
    description="基于当前修订与有效身份线索重新判断，并返回最新简历详情。",
    responses=ReviewErrors,
)
def recheck_resume_talent(
    resume_id: ResumeId,
    body: ResumeAction,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(
        service.recheck_talent(resume_id, body), request_id
    )
