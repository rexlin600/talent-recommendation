import gc
import logging
from contextlib import asynccontextmanager
from time import perf_counter

from fastapi import FastAPI, Request
from starlette.concurrency import run_in_threadpool

from app.apps.web.api.router import api_router
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.http import create_http_app
from app.services.job.service import JobService
from app.services.recommendation.es_store import close_online_store
from app.services.resume.service import ResumeService


def _contains_resume_data(path: str) -> bool:
    return any(
        path == base or path.startswith(base + "/")
        for base in (
            "/v1/files",
            "/v1/parsing",
            "/v1/operation-records",
            "/v1/resumes",
            "/v1/jobs",
            "/v1/job-portraits",
            "/v1/talents",
            "/v1/talent-portraits",
            "/v1/talent-fact-reviews",
            "/v1/knowledge",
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
    app.state.recommendation_settings = settings if owns_service else service.settings
    if service is not None:
        app.state.resume_service = service
        app.state.resume_upload_guard = service.admit_upload
    if job_service is not None:
        app.state.job_service = job_service

    @asynccontextmanager
    async def lifespan(application):
        try:
            # Settle the route/schema graph once before accepting requests.
            # Leave automatic GC, its thresholds and request handling alone.
            cfg = application.state.recommendation_settings
            if (
                owns_service
                and cfg.elasticsearch_url
                and cfg.recommendation_compiled_enabled
                and cfg.recommendation_preload
            ):
                from app.services.recommendation.es_startup import prepare

                await run_in_threadpool(prepare, application)
            if (
                owns_service
                and cfg.elasticsearch_url
                and cfg.recommendation_compiled_enabled
                and cfg.recommendation_collect_on_startup
            ):
                started = perf_counter()
                gc.collect()
                application.state.startup_collection_ms = (
                    perf_counter() - started
                ) * 1000
            yield
        finally:
            close_online_store(application.state.recommendation_settings)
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
