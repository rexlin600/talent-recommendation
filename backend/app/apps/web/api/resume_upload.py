"""Admit one multipart request at a time and cap spooling per file."""

from collections.abc import AsyncGenerator
from contextlib import aclosing
from hashlib import sha256

from fastapi import Request
from fastapi.exceptions import RequestValidationError
from fastapi.routing import APIRoute
from starlette.formparsers import MultiPartException, MultiPartParser

from app.common.constants.resume_constants import UPLOAD_MAX_BYTES, UPLOAD_MAX_FILES
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError

MAX_BODY_BYTES = UPLOAD_MAX_FILES * UPLOAD_MAX_BYTES + 1024 * 1024
MAX_PART_HEADER_BYTES = 16 * 1024


async def bounded_body(request: Request) -> AsyncGenerator[bytes, None]:
    received = 0
    async with aclosing(request.stream()) as stream:
        async for chunk in stream:
            received += len(chunk)
            if received > MAX_BODY_BYTES:
                raise BusinessError(ErrorCode.RESOURCE_LIMIT)
            yield chunk


class ResumeMultipartParser(MultiPartParser):
    def on_part_begin(self) -> None:
        super().on_part_begin()
        self.part_size = 0
        self.part_digest = sha256()
        self.part_header_bytes = 0

    def _count_header(self, size: int) -> None:
        self.part_header_bytes += size
        if self.part_header_bytes > MAX_PART_HEADER_BYTES:
            raise MultiPartException("Multipart file headers are too large.")

    def on_header_field(self, data: bytes, start: int, end: int) -> None:
        self._count_header(end - start)
        super().on_header_field(data, start, end)

    def on_header_value(self, data: bytes, start: int, end: int) -> None:
        self._count_header(end - start)
        super().on_header_value(data, start, end)

    def on_part_data(self, data: bytes, start: int, end: int) -> None:
        if self._current_part.file is None:
            super().on_part_data(data, start, end)
        else:
            self.part_digest.update(memoryview(data)[start:end])
            remaining = max(0, UPLOAD_MAX_BYTES - self.part_size)
            if remaining:
                self._file_parts_to_write.append(
                    (self._current_part, data[start : min(end, start + remaining)])
                )
            self.part_size += end - start

    def on_part_end(self) -> None:
        file = self._current_part.file
        if file is not None:
            file.resume_source_size = self.part_size
            file.resume_sha256 = self.part_digest.hexdigest()
        super().on_part_end()

    def on_end(self) -> None:
        self.complete = True


class ResumeUploadRoute(APIRoute):
    def get_route_handler(self):
        route_handler = super().get_route_handler()
        if self.endpoint.__name__ != "upload_resume_batch":
            return route_handler

        async def upload(request: Request):
            guard = getattr(request.app.state, "resume_upload_guard", None)
            if guard is None:
                return await route_handler(request)
            content_type = (
                request.headers.get("content-type", "")
                .partition(";")[0]
                .strip()
                .lower()
            )
            if content_type != "multipart/form-data":
                raise RequestValidationError(
                    [
                        {
                            "loc": ("body", "files"),
                            "msg": "上传必须使用 multipart/form-data",
                            "type": "value_error",
                        }
                    ]
                )
            length = request.headers.get("content-length", "")
            if (
                length.isascii()
                and length.isdecimal()
                and (
                    len(length.lstrip("0")) > 18
                    or int(length.lstrip("0") or "0") > MAX_BODY_BYTES
                )
            ):
                raise BusinessError(ErrorCode.RESOURCE_LIMIT)
            with guard():
                async with aclosing(bounded_body(request)) as stream:
                    parser = ResumeMultipartParser(
                        request.headers,
                        stream,
                        max_files=UPLOAD_MAX_FILES,
                        max_fields=1,
                        max_part_size=16 * 1024,
                    )
                    try:
                        form = await parser.parse()
                    except MultiPartException:
                        raise RequestValidationError(
                            [
                                {
                                    "loc": ("body", "files"),
                                    "msg": "上传文件数量或表单格式有误",
                                    "type": "value_error",
                                }
                            ]
                        ) from None
                try:
                    if not getattr(parser, "complete", False):
                        raise RequestValidationError(
                            [
                                {
                                    "loc": ("body", "files"),
                                    "msg": "上传传输不完整",
                                    "type": "value_error",
                                }
                            ]
                        )
                    request._form = form
                    return await route_handler(request)
                finally:
                    await form.close()

        return upload
