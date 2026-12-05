from fastapi import APIRouter

from app.apps.web.api.health_api import router as health_router
from app.apps.web.api.job_api import router as job_router
from app.apps.web.api.mapping_api import router as mapping_router
from app.apps.web.api.recommendation_api import router as recommendation_router
from app.apps.web.api.resume_api import router as resume_router
from app.apps.web.api.talent_api import router as talent_router

api_router = APIRouter(prefix="/v1")
api_router.include_router(health_router)
api_router.include_router(resume_router)
api_router.include_router(job_router)
api_router.include_router(talent_router)
api_router.include_router(recommendation_router)
api_router.include_router(mapping_router)
