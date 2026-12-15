from typing import Annotated

from fastapi import (
    APIRouter,
    BackgroundTasks,
    Query,
)

from app.apps.web.api.dependencies import ResumeServiceDependency as Service
from app.apps.web.api.parameters import ResumeId, TalentId
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.request_util import RequestId
from app.schemas.common.request import PageRequest
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
from app.schemas.resume.request import (
    ConfirmResumeReview,
    IdentityMatchPermission,
    InvalidateResumeReview,
    LinkTalent,
    PastedResume,
    ResumeAction,
    ResumeReviewDecision,
    ResumeSearch,
    SaveResume,
    StructuredIntake,
    TalentSearch,
)
from app.schemas.resume.response import (
    IntakeReceipt,
    ResumeDetail,
    ResumeList,
    TalentOption,
)

router = APIRouter(
    prefix="/resumes",
    tags=["简历管理"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


Paging = Annotated[PageRequest, Query()]
ReviewErrors = {
    404: {"model": ApiResponse[ErrorDetails]},
    409: {"model": ApiResponse[ErrorDetails]},
}


@router.get("", operation_id="searchResumes", summary="分页查询")
def search_resumes(
    params: Annotated[ResumeSearch, Query()], service: Service, request_id: RequestId
) -> ApiResponse[ResumeList]:
    """按筛选条件分页返回简历，并提供各状态下的数量。"""
    return ApiResponse[ResumeList].ok(service.search(params), request_id)


@router.post(
    "/paste",
    operation_id="pasteResume",
    summary="粘贴录入",
    status_code=202,
)
def paste_resume(
    body: PastedResume,
    service: Service,
    request_id: RequestId,
    background: BackgroundTasks,
) -> ApiResponse[IntakeReceipt]:
    """提交简历正文和来源信息，解析完成后按简历 ID 查询。"""
    result = service.paste(body)
    if result.status == ResumeStatus.PENDING:
        background.add_task(service.schedule_parse_dispatch, 10, 360)
    return ApiResponse[IntakeReceipt].ok(result, request_id)


@router.post(
    "/structured",
    operation_id="ingestStructuredResume",
    summary="接入结构化简历",
    status_code=202,
)
def ingest_structured_resume(
    body: StructuredIntake, service: Service, request_id: RequestId
) -> ApiResponse[IntakeReceipt]:
    """提交已经结构化的单份简历及其接入信息。"""
    return ApiResponse[IntakeReceipt].ok(service.ingest_structured(body), request_id)


@router.get(
    "/talent-options",
    operation_id="listResumeTalentOptions",
    summary="查询人才选项",
)
def list_resume_talent_options(
    params: Annotated[TalentSearch, Query()], service: Service, request_id: RequestId
) -> ApiResponse[Page[TalentOption]]:
    """按关键词和分页条件查找可供人工关联的人才。"""
    return ApiResponse[Page[TalentOption]].ok(
        service.talent_options(params), request_id
    )


@router.get("/{resume_id}", operation_id="getResume", summary="查看详情")
def get_resume(
    resume_id: ResumeId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """按简历 ID 获取当前档案、处理状态及人才归属。"""
    return ApiResponse[ResumeDetail].ok(service.detail(resume_id), request_id)


@router.put(
    "/{resume_id}/profile", operation_id="saveResumeProfile", summary="保存档案"
)
def save_resume_profile(
    resume_id: ResumeId,
    body: SaveResume,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """按当前修订保存人工修改的简历内容。"""
    return ApiResponse[ResumeDetail].ok(
        service.save_profile(resume_id, body), request_id
    )


@router.post(
    "/{resume_id}/review",
    operation_id="reviewResume",
    summary="提交复核",
    responses=ReviewErrors,
)
def review_resume(
    resume_id: ResumeId,
    body: ResumeReviewDecision,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """按带类型的决定分派，保留复核校验和状态变化。"""
    if isinstance(body, ConfirmResumeReview):
        detail = service.confirm(resume_id, body)
    elif isinstance(body, InvalidateResumeReview):
        detail = service.invalidate(resume_id, body)
    else:
        detail = service.retain_review(resume_id, body)
    return ApiResponse[ResumeDetail].ok(detail, request_id)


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


@router.post(
    "/{resume_id}/talent-recheck",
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


@router.post(
    "/{resume_id}/match-candidates/{talent_id}/reject",
    operation_id="rejectResumeMatchCandidate",
    summary="拒绝匹配候选",
    responses=ReviewErrors,
)
def reject_resume_match_candidate(
    resume_id: ResumeId,
    talent_id: TalentId,
    body: ResumeAction,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """排除本次待审的候选关系，保留人才档案。"""
    return ApiResponse[ResumeDetail].ok(
        service.reject_match_candidate(resume_id, talent_id, body), request_id
    )


@router.put(
    "/{resume_id}/talent", operation_id="linkResumeTalent", summary="更改人才归属"
)
def link_resume_talent(
    resume_id: ResumeId,
    body: LinkTalent,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """指定要关联的人才 ID 并提交本次归属决定。"""
    return ApiResponse[ResumeDetail].ok(
        service.link_talent(resume_id, body), request_id
    )
