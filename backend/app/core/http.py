from fastapi import APIRouter, FastAPI

from app.core.middleware.request_id import register_request_id_middleware
from app.exception.handlers import register_exception_handlers
from app.schemas.common.response import ApiResponse, ErrorDetails


def create_http_app(title: str, router: APIRouter) -> FastAPI:
    """Assemble the shared HTTP contract for Web and RPC workers."""
    app = FastAPI(
        title=title,
        version="0.1.0",
        responses={
            code: {"model": ApiResponse[ErrorDetails]} for code in (400, 403, 404, 409, 422, 500, 503)
        },
    )
    app.include_router(router)
    register_exception_handlers(app)
    register_request_id_middleware(app)
    return app
