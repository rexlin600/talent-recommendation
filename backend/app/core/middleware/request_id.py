import logging
from time import perf_counter

from fastapi import FastAPI, Request

from app.common.constants.http_constants import REQUEST_ID_HEADER
from app.common.util.request_util import request_id

logger = logging.getLogger(__name__)


def register_request_id_middleware(app: FastAPI) -> None:
    @app.middleware("http")
    async def add_request_id(request: Request, call_next):
        identifier = request_id(request)
        started = perf_counter()
        response = await call_next(request)
        # Only use the route name assigned by FastAPI. The URL can contain
        # free-text searches and identifiers, even for a failed lookup.
        route = getattr(request.scope.get("route"), "name", "unmatched")
        duration = round((perf_counter() - started) * 1000)
        if (
            response.status_code >= 400
            or duration >= 1000
            or request.method not in {"GET", "HEAD", "OPTIONS"}
        ):
            logger.log(
                logging.WARNING
                if response.status_code >= 500 or duration >= 1000
                else logging.INFO,
                "HTTP request_id=%s method=%s route=%s status=%d duration_ms=%d",
                identifier,
                request.method,
                route,
                response.status_code,
                duration,
            )
        response.headers[REQUEST_ID_HEADER] = identifier
        return response
