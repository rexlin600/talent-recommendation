from fastapi import APIRouter

from app.apps.rpc.api.health.routes import router as health_router

api_router = APIRouter(prefix="/rpc/v1")
api_router.include_router(health_router)
