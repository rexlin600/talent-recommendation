import logging
from collections.abc import Mapping

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from sqlalchemy.exc import DBAPIError, SQLAlchemyError
from starlette.exceptions import HTTPException

from app.common.constants.http_constants import REQUEST_ID_HEADER
from app.common.util.request_util import request_id
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError, MissingSetting
from app.schemas.common.response import ApiResponse, ErrorDetails

logger = logging.getLogger(__name__)


def register_exception_handlers(app: FastAPI) -> None:
    app.add_exception_handler(BusinessError, business_error)
    app.add_exception_handler(MissingSetting, dependency_error)
    app.add_exception_handler(SQLAlchemyError, dependency_error)
    app.add_exception_handler(RequestValidationError, validation_error)
    app.add_exception_handler(HTTPException, http_error)
    app.add_exception_handler(Exception, internal_error)


def error_response(
    request: Request,
    code: ErrorCode,
    *,
    message: str | None = None,
    status_code: int | None = None,
    data: ErrorDetails | None = None,
    headers: Mapping[str, str] | None = None,
) -> JSONResponse:
    identifier = request_id(request)
    body = ApiResponse[ErrorDetails].error(
        code, code.description if message is None else message, identifier, data
    )
    return JSONResponse(
        body.model_dump(mode="json", by_alias=True, exclude_unset=True),
        status_code=code.http_status if status_code is None else status_code,
        headers={
            **(headers or {}),
            "Cache-Control": "no-store",
            REQUEST_ID_HEADER: identifier,
        },
    )


async def business_error(request: Request, error: BusinessError):
    return error_response(
        request,
        error.code,
        message=str(error),
        status_code=error.status_code,
        data=ErrorDetails(retryable=error.retryable),
    )


async def dependency_error(request: Request, error: Exception):
    driver_code = None
    if isinstance(error, DBAPIError) and error.orig.args:
        code = error.orig.args[0]
        if type(code) is int:
            driver_code = code
    route = getattr(request.scope.get("route"), "name", None)
    logger.warning(
        "Dependency unavailable request_id=%s method=%s route=%s exception=%s driver_code=%s",
        request_id(request),
        request.method,
        route,
        type(error).__name__,
        driver_code,
    )
    return error_response(request, ErrorCode.DEPENDENCY_UNAVAILABLE)


async def validation_error(request: Request, error: RequestValidationError):
    return error_response(
        request,
        ErrorCode.INVALID_REQUEST,
        data=ErrorDetails(fields=[list(item["loc"]) for item in error.errors()]),
    )


async def http_error(request: Request, error: HTTPException):
    code = {404: ErrorCode.NOT_FOUND, 405: ErrorCode.METHOD_NOT_ALLOWED}.get(
        error.status_code, ErrorCode.HTTP_ERROR
    )
    message = error.detail if isinstance(error.detail, str) else None
    return error_response(
        request,
        code,
        message=message,
        status_code=error.status_code,
        headers=error.headers,
    )


async def internal_error(request: Request, error: Exception):
    # Exception arguments can include provider payloads or SQL parameters.
    logger.error(
        "Unexpected error request_id=%s method=%s route=%s exception=%s",
        request_id(request),
        request.method,
        getattr(request.scope.get("route"), "name", "unmatched"),
        type(error).__name__,
    )
    return error_response(request, ErrorCode.INTERNAL_ERROR)
