"""File operations shared across the résumé and job workspaces."""

from typing import Annotated

from fastapi import APIRouter, Path, Query, Request
from fastapi.responses import Response, StreamingResponse

from app.apps.web.api.document_dependencies import document_strategy
from app.apps.web.api.files.upload import invalid_upload
from app.apps.web.api.files.upload import router as upload_router
from app.apps.web.api.parameters import DocumentPurpose
from app.schemas.common.identifiers import RecordId
from app.services.documents.contracts import InvalidDocumentField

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
    try:
        return document_strategy(request, purpose).original(
            record_id, source_id, preview
        )
    except InvalidDocumentField as error:
        raise invalid_upload(error.field, error.message, source="query") from error
