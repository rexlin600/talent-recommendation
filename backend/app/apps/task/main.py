from asyncio import to_thread
from pathlib import Path
from tempfile import TemporaryDirectory

from pyxxl.executor import JobHandler

from app.apps.task.jobs.resume_jobs import (
    CLOUD_CLEANUP,
    EXPORT_DISPATCH,
    INTAKE_RECOVERY,
    PARSE_DISPATCH,
    PARSE_RECOVERY,
    bind_resume_job,
)
from app.apps.task.jobs.smoke_job import smoke_job
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.task.xxl_job import run_executor
from app.exception.errors import MissingSetting
from app.services.resume.service import ResumeService


def register_business_jobs(handler: JobHandler, service: ResumeService) -> None:
    bind_resume_job(
        handler,
        PARSE_DISPATCH,
        lambda p: to_thread(
            service.schedule_parse_dispatch,
            p.limit,
            p.lease_seconds,
        ),
    )
    bind_resume_job(
        handler,
        PARSE_RECOVERY,
        lambda p: to_thread(
            service.recover_parse,
            p.limit,
            p.max_attempts,
        ),
    )
    bind_resume_job(
        handler,
        EXPORT_DISPATCH,
        lambda p: to_thread(
            service.dispatch_exports,
            p.limit,
            p.lease_seconds,
        ),
    )
    bind_resume_job(
        handler, CLOUD_CLEANUP, lambda p: to_thread(service.cleanup_cloud, p.limit)
    )
    bind_resume_job(
        handler,
        INTAKE_RECOVERY,
        lambda p: to_thread(
            service.recover_intake,
            p.limit,
            p.stale_seconds,
        ),
    )


def main() -> None:
    handler = JobHandler()
    handler.register(name="talentRecommendationSmoke")(smoke_job)
    service = None
    try:
        settings = Settings()
        if settings.database_url:
            service = ResumeService(database_engine(settings), settings)
            register_business_jobs(handler, service)
        with TemporaryDirectory(prefix="talent-xxl-job-") as log_dir:
            run_executor(settings, Path(log_dir), handler=handler)
    except MissingSetting as error:
        raise SystemExit(str(error)) from None
    finally:
        if service is not None:
            service.close()


if __name__ == "__main__":
    main()
