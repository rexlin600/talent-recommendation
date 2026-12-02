from fastapi import APIRouter

from app.apps.web.api.health_api import router as health_router
from app.apps.web.api.mapping_api import router as mapping_router
from app.apps.web.api.resume_api import router as resume_router

api_router = APIRouter(prefix="/v1")
api_router.include_router(health_router)
api_router.include_router(resume_router)
api_router.include_router(mapping_router)
