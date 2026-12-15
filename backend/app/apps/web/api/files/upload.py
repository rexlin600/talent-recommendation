"""Shared multipart entry point; domain admission and processing remain separate."""

from typing import Annotated

from fastapi import APIRouter, BackgroundTasks, File, Form, Path, Request, UploadFile
from fastapi.exceptions import RequestValidationError
from fastapi.routing import APIRoute
from pydantic import Json

from app.apps.web.api.document_dependencies import document_strategy
from app.apps.web.api.files.job_upload import job_upload_handler
from app.apps.web.api.files.resume_upload import resume_upload_handler
from app.apps.web.api.parameters import DocumentPurpose
from app.common.constants.resume_constants import UPLOAD_MAX_FILES
from app.common.util.request_util import RequestId
from app.schemas.common.response import ApiResponse, ErrorDetails
from app.schemas.job.archive import JobBatch
from app.schemas.resume.request import IntakeMetadata
from app.schemas.resume.response import BatchDetail
from app.services.documents.contracts import InvalidDocumentField


def invalid_upload(
    field: str, message: str, *, source: str = "body"
) -> RequestValidationError:
    return RequestValidationError(
        [{"loc": (source, field), "msg": message, "type": "value_error"}]
    )


class FileUploadRoute(APIRoute):
    def get_route_handler(self):
        handler = super().get_route_handler()
        guarded = {
            "resume": resume_upload_handler(handler),
            "job": job_upload_handler(handler),
        }

        async def upload(request: Request):
            purpose = request.path_params.get("purpose")
            guard = guarded.get(purpose)
            if guard is None:
                raise invalid_upload("purpose", "不支持的上传用途", source="path")
            return await guard(request)

        return upload


router = APIRouter(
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
    purpose: Annotated[DocumentPurpose, Path(description="文件用途：简历或岗位")],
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
    try:
        result = document_strategy(request, purpose).upload(
            files, metadata, batch_key, background.add_task
        )
    except InvalidDocumentField as error:
        raise invalid_upload(error.field, error.message) from error
    return ApiResponse[BatchDetail | JobBatch].ok(result, request_id)
