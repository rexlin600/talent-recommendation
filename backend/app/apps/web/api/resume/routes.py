from typing import Annotated

from fastapi import (
    APIRouter,
    BackgroundTasks,
    Query,
)

from app.apps.web.api.dependencies import ResumeServiceDependency as Service
from app.apps.web.api.parameters import ResumeId
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.resume.request import (
    ConfirmResumeReview,
    InvalidateResumeReview,
    PastedResume,
    ResumeReviewDecision,
    ResumeSearch,
    SaveResume,
)
from app.schemas.resume.response import (
    IntakeReceipt,
    ResumeDetail,
    ResumeList,
)

router = APIRouter(
    prefix="/resumes",
    tags=["简历管理"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


ReviewErrors = {
    404: {"model": ApiResponse[ErrorDetails]},
    409: {"model": ApiResponse[ErrorDetails]},
}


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


@router.get("", operation_id="searchResumes", summary="分页查询")
def search_resumes(
    params: Annotated[ResumeSearch, Query()], service: Service, request_id: RequestId
) -> ApiResponse[ResumeList]:
    """按筛选条件分页返回简历，并提供各状态下的数量。"""
    return ApiResponse[ResumeList].ok(service.search(params), request_id)


@router.get("/{resume_id}", operation_id="getResume", summary="查看详情")
def get_resume(
    resume_id: ResumeId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """按简历 ID 获取当前档案、处理状态及人才归属。"""
    return ApiResponse[ResumeDetail].ok(service.detail(resume_id), request_id)


@router.put(
    "/{resume_id}/profile",
    operation_id="saveResumeProfile",
    summary="保存档案",
    responses=ReviewErrors,
)
def save_resume_profile(
    resume_id: ResumeId,
    body: SaveResume | ResumeReviewDecision,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """保存简历内容或处理决定；待复核状态由解析或档案校验自动产生。"""
    if isinstance(body, SaveResume):
        detail = service.save_profile(resume_id, body)
    elif isinstance(body, ConfirmResumeReview):
        detail = service.confirm(resume_id, body)
    elif isinstance(body, InvalidateResumeReview):
        detail = service.invalidate(resume_id, body)
    else:
        detail = service.retain_review(resume_id, body)
    return ApiResponse[ResumeDetail].ok(detail, request_id)
