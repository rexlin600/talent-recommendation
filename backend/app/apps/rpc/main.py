from fastapi import FastAPI

from app.apps.rpc.api.router import api_router
from app.core.http import create_http_app


def create_app() -> FastAPI:
    return create_http_app("人才推荐系统 RPC", api_router, rpc=True)


app = create_app()
