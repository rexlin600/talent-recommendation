from fastapi import APIRouter

from app.apps.web.api.files.routes import router as file_router
from app.apps.web.api.health.routes import router as health_router
from app.apps.web.api.job.routes import router as job_router
from app.apps.web.api.knowledge.governance import router as governance_router
from app.apps.web.api.knowledge.regions import router as regions_router
from app.apps.web.api.knowledge.routes import router as mapping_router
from app.apps.web.api.knowledge.skill_candidates import (
    router as skill_candidates_router,
)
from app.apps.web.api.parsing.routes import router as parsing_router
from app.apps.web.api.recommendation.routes import router as recommendation_router
from app.apps.web.api.resume.routes import router as resume_router
from app.apps.web.api.talent.routes import router as talent_router

api_router = APIRouter(prefix="/v1")
api_router.include_router(health_router)
api_router.include_router(file_router)
api_router.include_router(parsing_router)
api_router.include_router(resume_router)
api_router.include_router(job_router)
api_router.include_router(talent_router)
api_router.include_router(recommendation_router)
api_router.include_router(mapping_router)
api_router.include_router(regions_router)

api_router.include_router(skill_candidates_router)
api_router.include_router(governance_router)
