from urllib.parse import quote

from fastapi.responses import StreamingResponse
from starlette.background import BackgroundTask

from app.common.constants.storage_constants import (
    DOWNLOAD_CHUNK_SIZE,
    OBJECT_STORAGE_ERRORS,
)
from app.common.util.file_util import upload_name
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError


def open_stored_file(store, key: str):
    try:
        return store.open(key)
    except FileNotFoundError:
        raise BusinessError(ErrorCode.NOT_FOUND, "文件已不存在") from None
    except OBJECT_STORAGE_ERRORS:
        raise BusinessError(
            ErrorCode.DEPENDENCY_RETRY, "文件暂时无法读取", retryable=True
        ) from None


def attachment(
    store,
    key: str,
    name: str,
    *,
    media_type: str = "application/octet-stream",
    size: int | None = None,
    inline: bool = False,
):
    body = open_stored_file(store, key)

    def read_chunks():
        with body:
            while chunk := body.read(DOWNLOAD_CHUNK_SIZE):
                yield chunk

    disposition = "inline" if inline else "attachment"
    headers = {
        "Content-Disposition": f"{disposition}; filename*=UTF-8''{quote(upload_name(name), safe='')}",
        "Cache-Control": "no-store",
        "X-Content-Type-Options": "nosniff",
    }
    if size is not None:
        headers["Content-Length"] = str(size)
    return StreamingResponse(
        read_chunks(),
        media_type=media_type,
        headers=headers,
        background=BackgroundTask(body.close),
    )
