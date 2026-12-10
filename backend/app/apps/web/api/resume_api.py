from typing import Annotated

from fastapi import (
    APIRouter,
    BackgroundTasks,
    Depends,
    File,
    Form,
    Query,
    Request,
    UploadFile,
)
from fastapi.responses import Response, StreamingResponse
from pydantic import Json

from app.apps.web.api.resume_upload import ResumeUploadRoute
from app.common.constants.resume_constants import UPLOAD_MAX_FILES
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.request_util import RequestId
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.common.identifiers import RecordId
from app.schemas.common.request import PageRequest
from app.schemas.common.response import ApiResponse, ErrorDetails, Page
from app.schemas.resume.request import (
    ConfirmResume,
    CreateExport,
    IdentityMatchPermission,
    IntakeMetadata,
    LinkTalent,
    PastedResume,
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
    ExportReceipt,
    IntakeReceipt,
    ParseAttempt,
    ParseEvidence,
    ParseSource,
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


def get_resume_service(request: Request):
    service = getattr(request.app.state, "resume_service", None)
    if service is None:
        raise BusinessError(ErrorCode.DEPENDENCY_UNAVAILABLE)
    return service


Service = Annotated[object, Depends(get_resume_service)]
Paging = Annotated[PageRequest, Query()]
ReviewErrors = {
    404: {"model": ApiResponse[ErrorDetails]},
    409: {"model": ApiResponse[ErrorDetails]},
}
Binary = {"schema": {"type": "string", "format": "binary"}}
Download = {200: {"content": {"application/octet-stream": Binary}}}
Original = {
    200: {
        "content": {
            **Download[200]["content"],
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
    files: Annotated[list[UploadFile], File(min_length=1, max_length=UPLOAD_MAX_FILES)],
    metadata: Annotated[
        Json[IntakeMetadata],
        Form(description="批次接入信息的 JSON 字符串"),
    ],
) -> ApiResponse[BatchDetail]:
    return ApiResponse[BatchDetail].ok(
        service.upload_batch(metadata, files), request_id
    )


@router.get("/batches", operation_id="listResumeBatches", summary="分页查看接入批次")
def list_resume_batches(
    page: Paging, service: Service, request_id: RequestId
) -> ApiResponse[Page[BatchSummary]]:
    return ApiResponse[Page[BatchSummary]].ok(service.batches(page), request_id)


@router.get(
    "/batches/{batch_id}",
    operation_id="getResumeBatch",
    summary="查看接入批次及文件结果",
)
def get_resume_batch(
    batch_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[BatchDetail]:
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
    return ApiResponse[IntakeReceipt].ok(service.ingest_structured(body), request_id)


@router.post(
    "/exports",
    operation_id="createResumeExport",
    summary="固定清单并提交导出",
    status_code=202,
)
def create_resume_export(
    body: CreateExport, service: Service, request_id: RequestId
) -> ApiResponse[ExportReceipt]:
    return ApiResponse[ExportReceipt].ok(service.create_export(body), request_id)


@router.get("/exports", operation_id="listResumeExports", summary="分页查看导出记录")
def list_resume_exports(
    page: Paging, service: Service, request_id: RequestId
) -> ApiResponse[Page[ExportReceipt]]:
    return ApiResponse[Page[ExportReceipt]].ok(service.exports(page), request_id)


@router.get(
    "/exports/{export_id}", operation_id="getResumeExport", summary="获取导出状态"
)
def get_resume_export(
    export_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[ExportReceipt]:
    return ApiResponse[ExportReceipt].ok(service.export(export_id), request_id)


@router.post(
    "/exports/{export_id}/retry",
    operation_id="retryResumeExport",
    summary="用原清单重试导出",
    status_code=202,
)
def retry_resume_export(
    export_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[ExportReceipt]:
    return ApiResponse[ExportReceipt].ok(service.retry_export(export_id), request_id)


@router.get(
    "/exports/{export_id}/download",
    operation_id="downloadResumeExport",
    summary="下载导出产物",
    response_class=StreamingResponse,
    responses=Download,
)
def download_resume_export(export_id: RecordId, service: Service) -> StreamingResponse:
    return service.download_export(export_id)


@router.get(
    "/talent-options",
    operation_id="listResumeTalentOptions",
    summary="查询可用于归属的活跃人才",
)
def list_resume_talent_options(
    params: Annotated[TalentSearch, Query()], service: Service, request_id: RequestId
) -> ApiResponse[Page[TalentOption]]:
    return ApiResponse[Page[TalentOption]].ok(
        service.talent_options(params), request_id
    )


@router.get("/{resume_id}", operation_id="getResume", summary="查看简历档案")
def get_resume(
    resume_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(service.detail(resume_id), request_id)


@router.get(
    "/{resume_id}/original",
    operation_id="downloadResumeOriginal",
    summary="下载或预览原件",
    response_class=StreamingResponse,
    responses=Original,
)
def download_resume_original(
    resume_id: RecordId,
    service: Service,
    preview: Annotated[bool, Query(description="在浏览器预览原件")] = False,
) -> Response:
    if preview:
        return service.original(resume_id, preview=True)
    return service.original(resume_id)


@router.get(
    "/{resume_id}/parse-tasks",
    operation_id="listResumeParseTasks",
    summary="查看解析尝试",
)
def list_resume_parse_tasks(
    resume_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[list[ParseAttempt]]:
    return ApiResponse[list[ParseAttempt]].ok(service.attempts(resume_id), request_id)


@router.get(
    "/{resume_id}/parse-tasks/{task_id}/evidence",
    operation_id="getResumeParseEvidence",
    summary="查看字段原文证据",
)
def get_resume_parse_evidence(
    resume_id: RecordId, task_id: RecordId, service: Service, request_id: RequestId
) -> ApiResponse[ParseEvidence]:
    return ApiResponse[ParseEvidence].ok(
        service.evidence(resume_id, task_id), request_id
    )


@router.get(
    "/{resume_id}/parse-tasks/{task_id}/source",
    operation_id="getResumeParseSource",
    summary="核对指定解析任务留存的原文和引文",
)
def get_resume_parse_source(
    resume_id: RecordId,
    task_id: RecordId,
    service: Service,
    request_id: RequestId,
    mask_contacts: Annotated[bool, Query(alias="maskContacts")] = False,
) -> ApiResponse[ParseSource]:
    return ApiResponse[ParseSource].ok(
        service.parse_source(resume_id, task_id, mask_contacts=mask_contacts),
        request_id,
    )


@router.post(
    "/{resume_id}/parse-tasks",
    operation_id="retryResumeParse",
    summary="提交重新解析",
    status_code=202,
)
def retry_resume_parse(
    resume_id: RecordId, body: RetryResumeParse, service: Service, request_id: RequestId
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(service.retry(resume_id, body), request_id)


@router.post(
    "/{resume_id}/cancel-parse",
    operation_id="cancelResumeParse",
    summary="取消当前解析",
)
def cancel_resume_parse(
    resume_id: RecordId, body: ResumeAction, service: Service, request_id: RequestId
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(service.cancel(resume_id, body), request_id)


@router.put(
    "/{resume_id}/profile", operation_id="saveResumeProfile", summary="保存简历资料"
)
def save_resume_profile(
    resume_id: RecordId, body: SaveResume, service: Service, request_id: RequestId
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(
        service.save_profile(resume_id, body), request_id
    )


@router.post(
    "/{resume_id}/confirm",
    operation_id="confirmResume",
    summary="确认当前简历并归属人才",
    responses=ReviewErrors,
)
def confirm_resume(
    resume_id: RecordId, body: ConfirmResume, service: Service, request_id: RequestId
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(service.confirm(resume_id, body), request_id)


@router.put(
    "/{resume_id}/identity-match-permission",
    operation_id="setResumeIdentityMatchPermission",
    summary="设置简历身份比对许可",
    description="撤回许可会停止身份比对并关闭待审候选。已确认的档案归属继续有效。",
    responses=ReviewErrors,
)
def set_resume_identity_match_permission(
    resume_id: RecordId,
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
    resume_id: RecordId, body: ResumeAction, service: Service, request_id: RequestId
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
    resume_id: RecordId,
    talent_id: RecordId,
    body: ResumeAction,
    service: Service,
    request_id: RequestId,
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(
        service.reject_match_candidate(resume_id, talent_id, body), request_id
    )


@router.post(
    "/{resume_id}/retain-review",
    operation_id="retainResumeReview",
    summary="保留待复核",
)
def retain_resume_review(
    resume_id: RecordId, body: ResumeAction, service: Service, request_id: RequestId
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(
        service.retain_review(resume_id, body), request_id
    )


@router.post(
    "/{resume_id}/invalidate", operation_id="invalidateResume", summary="标记无效"
)
def invalidate_resume(
    resume_id: RecordId, body: ResumeAction, service: Service, request_id: RequestId
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(service.invalidate(resume_id, body), request_id)


@router.put(
    "/{resume_id}/talent", operation_id="linkResumeTalent", summary="人工关联人才"
)
def link_resume_talent(
    resume_id: RecordId, body: LinkTalent, service: Service, request_id: RequestId
) -> ApiResponse[ResumeDetail]:
    return ApiResponse[ResumeDetail].ok(
        service.link_talent(resume_id, body), request_id
    )
