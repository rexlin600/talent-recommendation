"""Shared multipart entry point; domain admission and processing remain separate."""

from typing import Annotated, Literal

from fastapi import APIRouter, BackgroundTasks, File, Form, Path, Request, UploadFile
from fastapi.exceptions import RequestValidationError
from fastapi.routing import APIRoute
from pydantic import Json

from app.apps.web.api.dependencies import get_job_service, get_resume_service
from app.apps.web.api.job.upload import job_upload_handler
from app.apps.web.api.resume.upload import resume_upload_handler
from app.common.constants.resume_constants import UPLOAD_MAX_FILES
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.job.archive import JobBatch
from app.schemas.resume.request import IntakeMetadata
from app.schemas.resume.response import BatchDetail
from app.services.job.intake import MAX_BATCH_FILES

UploadPurpose = Literal["resume", "job"]


def invalid_upload(
    field: str, message: str, *, source: str = "body"
) -> RequestValidationError:
    return RequestValidationError(
        [{"loc": (source, field), "msg": message, "type": "value_error"}]
    )


class FileUploadRoute(APIRoute):
    def get_route_handler(self):
        handler = super().get_route_handler()
        resume = resume_upload_handler(handler)
        job = job_upload_handler(handler)

        async def upload(request: Request):
            purpose = request.path_params.get("purpose")
            if purpose == "resume":
                return await resume(request)
            if purpose == "job":
                return await job(request)
            raise invalid_upload("purpose", "不支持的上传用途", source="path")

        return upload


router = APIRouter(
    prefix="/files",
    tags=["文件管理"],
    route_class=FileUploadRoute,
    responses={422: {"model": ApiResponse[ErrorDetails]}},
)


@router.post(
    "/uploads/{purpose}",
    operation_id="uploadFiles",
    summary="上传文件",
    status_code=202,
    responses={413: {"model": ApiResponse[ErrorDetails]}},
)
def upload_files(
    purpose: Annotated[UploadPurpose, Path(description="文件用途：简历或岗位")],
    request: Request,
    request_id: RequestId,
    background: BackgroundTasks,
    files: Annotated[
        list[UploadFile],
        File(
            description="按顺序处理的文件；简历最多 100 份，岗位最多 10 份",
            min_length=1,
            max_length=UPLOAD_MAX_FILES,
        ),
    ],
    metadata: Annotated[
        Json[IntakeMetadata] | None,
        Form(description="简历上传必填：批次接入信息的 JSON 字符串"),
    ] = None,
    batch_key: Annotated[
        str | None,
        Form(
            alias="batchKey",
            min_length=1,
            max_length=128,
            description="岗位上传必填：用于识别重复提交的批次标识",
        ),
    ] = None,
) -> ApiResponse[BatchDetail | JobBatch]:
    """按用途接入简历或岗位文件，返回对应领域的解析批次。"""
    if purpose == "resume":
        if metadata is None:
            raise invalid_upload("metadata", "请提供简历接入信息")
        if batch_key is not None:
            raise invalid_upload("batchKey", "简历批次标识应写在 metadata 中")
        result = get_resume_service(request).upload_batch(metadata, files)
    else:
        if batch_key is None:
            raise invalid_upload("batchKey", "请提供岗位批次标识")
        if metadata is not None:
            raise invalid_upload("metadata", "岗位上传不使用简历接入信息")
        if len(files) > MAX_BATCH_FILES:
            raise invalid_upload("files", f"岗位文件每批最多 {MAX_BATCH_FILES} 份")
        intake = get_job_service(request).intake
        receipt = intake.upload_batch(batch_key, files)
        result = JobBatch.model_validate(receipt)
        background.add_task(intake.kick, batch_id=int(result.id))
    return ApiResponse[BatchDetail | JobBatch].ok(result, request_id)
