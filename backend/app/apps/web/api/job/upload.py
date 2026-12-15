"""Limit request spooling before the framework parses job uploads."""

from fastapi import HTTPException, Request
from fastapi.routing import APIRoute

from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.services.job.intake import MAX_BATCH_BYTES

# Allow multipart boundary, filename and field overhead.
MAX_REQUEST_BYTES = MAX_BATCH_BYTES + 1024 * 1024


class JobUploadRoute(APIRoute):
    def get_route_handler(self):
        handler = super().get_route_handler()
        if not (self.path.endswith("/batches") and "POST" in self.methods):
            return handler

        async def upload(request: Request):
            length = request.headers.get("content-length", "").lstrip("0")
            if (
                length.isascii()
                and length.isdecimal()
                and (len(length) > 10 or int(length) > MAX_REQUEST_BYTES)
            ):
                raise BusinessError(ErrorCode.RESOURCE_LIMIT)

            received = 0

            async def bounded_receive():
                nonlocal received
                message = await request.receive()
                received += len(message.get("body", b""))
                if received > MAX_REQUEST_BYTES:
                    raise HTTPException(413, "岗位文件批次超过上传大小限制。")
                return message

            return await handler(Request(request.scope, receive=bounded_receive))

        return upload
