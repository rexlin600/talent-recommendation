from fastapi import APIRouter

from app.apps.web.api.files.routes import router as file_router
from app.apps.web.api.health.routes import router as health_router
from app.apps.web.api.job.routes import router as job_router
from app.apps.web.api.job_portrait.routes import router as job_portrait_router
from app.apps.web.api.knowledge.management.routes import (
    router as knowledge_management_router,
)
from app.apps.web.api.knowledge.operations.routes import (
    router as knowledge_operations_router,
)
from app.apps.web.api.operation_records.routes import router as operation_records_router
from app.apps.web.api.parsing.routes import router as parsing_router
from app.apps.web.api.recommendation.routes import router as recommendation_router
from app.apps.web.api.resume.routes import router as resume_router
from app.apps.web.api.talent.ownership import router as talent_ownership_router
from app.apps.web.api.talent.routes import router as talent_router
from app.apps.web.api.talent_portrait.fact_review import router as talent_fact_router
from app.apps.web.api.talent_portrait.routes import router as talent_portrait_router

api_router = APIRouter(prefix="/v1")
api_router.include_router(health_router)
api_router.include_router(file_router)
api_router.include_router(parsing_router)
api_router.include_router(operation_records_router)
api_router.include_router(resume_router)
api_router.include_router(job_router)
api_router.include_router(job_portrait_router)
api_router.include_router(talent_router)
api_router.include_router(talent_ownership_router)
api_router.include_router(talent_portrait_router)
api_router.include_router(talent_fact_router)
api_router.include_router(recommendation_router)
api_router.include_router(knowledge_management_router)
api_router.include_router(knowledge_operations_router)
