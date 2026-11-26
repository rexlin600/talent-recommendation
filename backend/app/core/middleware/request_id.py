from fastapi import FastAPI, Request

from app.common.constants.http_constants import REQUEST_ID_HEADER
from app.common.util.request_util import request_id


def register_request_id_middleware(app: FastAPI) -> None:
    @app.middleware("http")
    async def add_request_id(request: Request, call_next):
        identifier = request_id(request)
        response = await call_next(request)
        response.headers[REQUEST_ID_HEADER] = identifier
        return response
