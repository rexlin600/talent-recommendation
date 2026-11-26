from fastapi import FastAPI

from app.apps.web.api.router import api_router
from app.core.http import create_http_app


def create_app() -> FastAPI:
    return create_http_app("人才推荐系统 API", api_router)


app = create_app()
