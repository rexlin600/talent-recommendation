import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request

from app.apps.web.api.router import api_router
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.http import create_http_app
from app.services.job.service import JobService
from app.services.resume.service import ResumeService


def _contains_resume_data(path: str) -> bool:
    return any(
        path == base or path.startswith(base + "/")
        for base in (
            "/v1/resumes",
            "/v1/jobs",
            "/v1/talents",
            "/v1/knowledge/mappings",
            "/v1/recommendations",
        )
    )


class ResumeAccessLogFilter(logging.Filter):
    def filter(self, record: logging.LogRecord) -> bool:
        if isinstance(record.args, tuple) and len(record.args) == 5:
            client, method, target, version, status = record.args
            if not isinstance(target, str):
                return True
            path = target.partition("?")[0]
            if _contains_resume_data(path):
                record.args = (client, method, path, version, status)
        return True


_ACCESS_FILTER = ResumeAccessLogFilter()


def create_app(
    service: ResumeService | None = None, *, job_service: JobService | None = None
) -> FastAPI:
    owns_service = service is None
    if service is None:
        settings = Settings()
        if settings.database_url:
            engine = database_engine(settings)
            service = ResumeService(engine, settings)
            if job_service is None:
                job_service = JobService(engine, settings)
    app = create_http_app("人才推荐系统 API", api_router)
    if service is not None:
        app.state.resume_service = service
        app.state.resume_upload_guard = service.admit_upload
    if job_service is not None:
        app.state.job_service = job_service

    @asynccontextmanager
    async def lifespan(application):
        try:
            yield
        finally:
            if owns_service and service is not None:
                service.close()

    app.router.lifespan_context = lifespan
    logging.getLogger("uvicorn.access").addFilter(_ACCESS_FILTER)

    @app.middleware("http")
    async def disable_resume_caching(request: Request, call_next):
        response = await call_next(request)
        path = request.url.path
        if _contains_resume_data(path):
            response.headers["Cache-Control"] = "no-store"
        return response

    return app


app = create_app()
