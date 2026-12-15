"""File operations shared across the résumé and job workspaces."""

from typing import Annotated
from urllib.parse import quote

from fastapi import APIRouter, Path, Query, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import Response, StreamingResponse

from app.apps.web.api.dependencies import get_job_service, get_resume_service
from app.apps.web.api.files.upload import router as upload_router
from app.apps.web.api.parameters import DocumentPurpose
from app.common.util.file_util import upload_name
from app.schemas.common.identifiers import RecordId

router = APIRouter(prefix="/files", tags=["文件管理"])
router.include_router(upload_router)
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


_SAFE_PREVIEWS = {
    "pdf": "application/pdf",
    "png": "image/png",
    "jpg": "image/jpeg",
    "jpeg": "image/jpeg",
    "gif": "image/gif",
    "bmp": "image/bmp",
    "txt": "text/plain",
}


@router.get(
    "/originals/{purpose}/{record_id}",
    operation_id="readOriginalFile",
    summary="预览或下载原件",
    response_class=StreamingResponse,
    responses=Original,
)
def original_file(
    purpose: Annotated[DocumentPurpose, Path(description="原件所属的业务类型")],
    record_id: Annotated[RecordId, Path(description="简历或岗位 ID")],
    request: Request,
    source_id: Annotated[
        RecordId | None,
        Query(alias="sourceId", description="岗位原件必填：岗位来源 ID"),
    ] = None,
    preview: Annotated[bool, Query(description="是否预览受支持的文件格式")] = False,
) -> Response:
    """通过所属档案读取原件，保持来源归属校验；不允许按存储键直接访问。"""
    if purpose == "resume" and source_id is None:
        service = get_resume_service(request)
        return (
            service.original(record_id, preview=True)
            if preview
            else service.original(record_id)
        )
    if purpose != "job" or source_id is None:
        raise RequestValidationError(
            [
                {
                    "loc": ("query", "sourceId"),
                    "msg": "仅岗位原件需要来源 ID",
                    "type": "value_error",
                }
            ]
        )
    content, name = get_job_service(request).intake.original(
        int(record_id), int(source_id)
    )
    name = upload_name(name)
    media = _SAFE_PREVIEWS.get(name.rpartition(".")[2].lower()) if preview else None
    disposition = "inline" if media else "attachment"
    return Response(
        content,
        media_type=media or "application/octet-stream",
        headers={
            "Content-Disposition": f"{disposition}; filename*=UTF-8''{quote(name, safe='')}",
            "Cache-Control": "no-store",
            "X-Content-Type-Options": "nosniff",
            "Content-Security-Policy": "sandbox; default-src 'none'",
        },
    )
