from typing import Annotated

from fastapi import (
    APIRouter,
    BackgroundTasks,
    File,
    Form,
    Query,
    UploadFile,
)
from fastapi.responses import Response, StreamingResponse
from pydantic import Json

from app.apps.web.api.dependencies import ResumeServiceDependency as Service
from app.apps.web.api.parameters import BatchId, ParseTaskId, ResumeId, TalentId
from app.apps.web.api.resume.upload import ResumeUploadRoute
from app.common.constants.resume_constants import UPLOAD_MAX_FILES
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.request_util import RequestId
from app.schemas.common.request import PageRequest
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
from app.schemas.resume.request import (
    ConfirmResume,
    IdentityMatchPermission,
    IntakeMetadata,
    LinkTalent,
    PastedResume,
    ResolveReparseReview,
    ResumeAction,
    ResumeSearch,
    RetryResumeParse,
    SaveResume,
    StructuredIntake,
    TalentSearch,
)
from app.schemas.resume.response import (
    BatchDetail,
    BatchSummary,
    IntakeReceipt,
    ParseAttempt,
    ParseEvidence,
    ParseSource,
    ReparseReview,
    ResumeDetail,
    ResumeList,
    TalentOption,
)

router = APIRouter(
    prefix="/resumes",
    tags=["简历管理"],
    responses={422: {"model": ApiResponse[ErrorDetails]}},
    route_class=ResumeUploadRoute,
)


Paging = Annotated[PageRequest, Query()]
ReviewErrors = {
    404: {"model": ApiResponse[ErrorDetails]},
    409: {"model": ApiResponse[ErrorDetails]},
}
Binary = {"schema": {"type": "string", "format": "binary"}}
Original = {
    200: {
        "content": {
            "application/octet-stream": Binary,
            **dict.fromkeys(
                (
                    "application/pdf",
                    "image/jpeg",
                    "image/png",
                    "image/gif",
                    "image/bmp",
                ),
                Binary,
            ),
            "text/html": {"schema": {"type": "string"}},
            "text/plain": {"schema": {"type": "string"}},
        }
    }
}


@router.get("", operation_id="searchResumes", summary="查询简历和状态数量")
def search_resumes(
    params: Annotated[ResumeSearch, Query()], service: Service, request_id: RequestId
) -> ApiResponse[ResumeList]:
    """按筛选条件分页返回简历，并提供各状态下的数量。"""
    return ApiResponse[ResumeList].ok(service.search(params), request_id)


@router.post(
    "/batches",
    operation_id="uploadResumeBatch",
    summary="批量接入简历文件",
    status_code=202,
    responses={413: {"model": ApiResponse[ErrorDetails]}},
)
def upload_resume_batch(
    service: Service,
    request_id: RequestId,
    files: Annotated[
        list[UploadFile],
        File(
            description="待接入的简历文件，按上传顺序逐份处理",
            min_length=1,
            max_length=UPLOAD_MAX_FILES,
        ),
    ],
    metadata: Annotated[
        Json[IntakeMetadata],
        Form(description="批次接入信息的 JSON 字符串"),
    ],
) -> ApiResponse[BatchDetail]:
    """使用 multipart/form-data 提交多份文件和批次信息，返回批次接入结果。"""
    return ApiResponse[BatchDetail].ok(
        service.upload_batch(metadata, files), request_id
    )


@router.get("/batches", operation_id="listResumeBatches", summary="分页查看接入批次")
def list_resume_batches(
    page: Paging, service: Service, request_id: RequestId
) -> ApiResponse[Page[BatchSummary]]:
    """按页列出接入批次，可凭批次 ID 查询单份文件的处理结果。"""
    return ApiResponse[Page[BatchSummary]].ok(service.batches(page), request_id)


@router.get(
    "/batches/{batch_id}",
    operation_id="getResumeBatch",
    summary="查看接入批次及文件结果",
)
def get_resume_batch(
    batch_id: BatchId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[BatchDetail]:
    """使用批次 ID 核对接入进度和各文件的结果。"""
    return ApiResponse[BatchDetail].ok(service.batch(batch_id), request_id)


@router.post(
    "/paste",
    operation_id="pasteResume",
    summary="粘贴简历正文并提交解析",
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
    summary="接入单份结构化简历",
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
    summary="查询可用于归属的活跃人才",
)
def list_resume_talent_options(
    params: Annotated[TalentSearch, Query()], service: Service, request_id: RequestId
) -> ApiResponse[Page[TalentOption]]:
    """按关键词和分页条件查找可供人工关联的人才。"""
    return ApiResponse[Page[TalentOption]].ok(
        service.talent_options(params), request_id
    )


@router.get("/{resume_id}", operation_id="getResume", summary="查看简历档案")
def get_resume(
    resume_id: ResumeId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """按简历 ID 获取当前档案、处理状态及人才归属。"""
    return ApiResponse[ResumeDetail].ok(service.detail(resume_id), request_id)


@router.get(
    "/{resume_id}/original",
    operation_id="downloadResumeOriginal",
    summary="下载或预览原件",
    response_class=StreamingResponse,
    responses=Original,
)
def download_resume_original(
    resume_id: ResumeId,
    service: Service,
    preview: Annotated[bool, Query(description="在浏览器预览原件")] = False,
) -> Response:
    """默认下载原件，指定 preview 时按支持的格式预览。"""
    if preview:
        return service.original(resume_id, preview=True)
    return service.original(resume_id)


@router.get(
    "/{resume_id}/parse-tasks",
    operation_id="listResumeParseTasks",
    summary="查看解析尝试",
)
def list_resume_parse_tasks(
    resume_id: ResumeId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[list[ParseAttempt]]:
    """列出同一份简历的解析任务，可按任务 ID 继续核对原文。"""
    return ApiResponse[list[ParseAttempt]].ok(service.attempts(resume_id), request_id)


@router.get(
    "/{resume_id}/parse-tasks/{task_id}/evidence",
    operation_id="getResumeParseEvidence",
    summary="查看字段原文证据",
)
def get_resume_parse_evidence(
    resume_id: ResumeId,
    task_id: ParseTaskId,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ParseEvidence]:
    """按简历和解析任务定位字段证据，可选择遮盖联系方式。"""
    return ApiResponse[ParseEvidence].ok(
        service.evidence(resume_id, task_id), request_id
    )


@router.get(
    "/{resume_id}/parse-tasks/{task_id}/source",
    operation_id="getResumeParseSource",
    summary="核对指定解析任务留存的原文和引文",
)
def get_resume_parse_source(
    resume_id: ResumeId,
    task_id: ParseTaskId,
    service: Service,
    request_id: RequestId,
    mask_contacts: Annotated[
        bool, Query(alias="maskContacts", description="是否遮盖原文中的联系方式")
    ] = False,
) -> ApiResponse[ParseSource]:
    """核对指定任务保存的原文与引文，默认遮盖联系方式。"""
    return ApiResponse[ParseSource].ok(
        service.parse_source(resume_id, task_id, mask_contacts=mask_contacts),
        request_id,
    )


@router.get(
    "/{resume_id}/reparse-review",
    operation_id="getReparseReview",
    summary="读取待复核的重新解析冲突",
    responses=ReviewErrors,
)
def get_reparse_review(
    resume_id: ResumeId,
    service: Service,
    request_id: RequestId,
    mask_contacts: Annotated[
        bool, Query(alias="maskContacts", description="是否遮盖原文中的联系方式")
    ] = True,
) -> ApiResponse[ReparseReview]:
    """查看重新解析后需要人工裁决的字段差异。"""
    return ApiResponse[ReparseReview].ok(
        service.reparse_review(resume_id, mask_contacts=mask_contacts), request_id
    )


@router.post(
    "/{resume_id}/reparse-review",
    operation_id="resolveReparseReview",
    summary="提交逐项解析复核结果并确认入库",
    responses=ReviewErrors,
)
def resolve_reparse_review(
    resume_id: ResumeId,
    body: ResolveReparseReview,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """提交各处冲突的处理选择，确认后返回最新入库结果。"""
    return ApiResponse[ResumeDetail].ok(
        service.resolve_reparse_review(resume_id, body), request_id
    )


@router.post(
    "/{resume_id}/parse-tasks",
    operation_id="retryResumeParse",
    summary="提交重新解析",
    status_code=202,
)
def retry_resume_parse(
    resume_id: ResumeId,
    body: RetryResumeParse,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """根据简历当前状态重新发起解析，提交成功后可查询任务进度。"""
    return ApiResponse[ResumeDetail].ok(service.retry(resume_id, body), request_id)


@router.post(
    "/{resume_id}/cancel-parse",
    operation_id="cancelResumeParse",
    summary="取消当前解析",
)
def cancel_resume_parse(
    resume_id: ResumeId,
    body: ResumeAction,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """请求停止当前解析任务，结果以返回的简历状态为准。"""
    return ApiResponse[ResumeDetail].ok(service.cancel(resume_id, body), request_id)


@router.put(
    "/{resume_id}/profile", operation_id="saveResumeProfile", summary="保存简历资料"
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
    "/{resume_id}/confirm",
    operation_id="confirmResume",
    summary="确认简历入库",
    responses=ReviewErrors,
)
def confirm_resume(
    resume_id: ResumeId,
    body: ConfirmResume,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """确认当前简历资料并执行入库校验。"""
    return ApiResponse[ResumeDetail].ok(service.confirm(resume_id, body), request_id)


@router.put(
    "/{resume_id}/identity-match-permission",
    operation_id="setResumeIdentityMatchPermission",
    summary="设置简历身份比对许可",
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
    summary="重新依据当前简历查找人才归属",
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
    summary="拒绝待审的简历人才候选",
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


@router.post(
    "/{resume_id}/retain-review",
    operation_id="retainResumeReview",
    summary="保留待复核",
)
def retain_resume_review(
    resume_id: ResumeId,
    body: ResumeAction,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """将当前简历保留在待复核状态，供后续人工处理。"""
    return ApiResponse[ResumeDetail].ok(
        service.retain_review(resume_id, body), request_id
    )


@router.post(
    "/{resume_id}/invalidate", operation_id="invalidateResume", summary="标记无效"
)
def invalidate_resume(
    resume_id: ResumeId,
    body: ResumeAction,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    """将简历置为无效，返回更新后的档案。"""
    return ApiResponse[ResumeDetail].ok(service.invalidate(resume_id, body), request_id)


@router.put(
    "/{resume_id}/talent", operation_id="linkResumeTalent", summary="人工关联人才"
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
