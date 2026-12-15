from fastapi import APIRouter, FastAPI

from app.core.middleware.request_id import register_request_id_middleware
from app.core.openapi import TAGS, DocumentedAPI, register_docs
from app.exception.handlers import register_exception_handlers
from app.schemas.common.response import ApiResponse, ErrorDetails


def create_http_app(title: str, router: APIRouter, *, rpc: bool = False) -> FastAPI:
    """Assemble the shared HTTP contract for Web and RPC workers."""
    app = DocumentedAPI(
        docs_url=None,
        redoc_url=None,
        swagger_ui_oauth2_redirect_url=None,
        description="响应头 X-Request-ID 可用于定位日志。JSON 响应通过 status 区分成功和失败，成功的数据位于 data，失败原因见 errorCode 与 errorMsg。记录 ID 使用十进制字符串传输。",
        openapi_tags=[
            {"name": k, "description": v}
            for k, v in TAGS.items()
            if not rpc or k == "系统"
        ],
        title=title,
        version="0.1.0",
        responses={
            code: {"model": ApiResponse[ErrorDetails]}
            for code in (400, 403, 404, 409, 422, 500, 503)
        },
    )
    app.include_router(router)
    register_docs(app, rpc=rpc)
    register_exception_handlers(app)
    register_request_id_middleware(app)
    return app
