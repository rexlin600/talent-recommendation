from asyncio import to_thread

from pyxxl.executor import JobHandler

from app.apps.task.jobs.job_jobs import register_job_jobs
from app.apps.task.jobs.resume_jobs import (
    CLOUD_CLEANUP,
    EXPORT_DISPATCH,
    INTAKE_RECOVERY,
    PARSE_DISPATCH,
    PARSE_RECOVERY,
)
from app.apps.task.jobs.smoke_job import smoke_job
from app.apps.task.jobs.talent_jobs import PROFILE_BUILD, SEARCH_REFRESH
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.task.job_contract import bind_job
from app.core.task.xxl_job import run_executor
from app.exception.errors import MissingSetting
from app.services.job.intake import JobIntake
from app.services.job.portrait import JobPortraitWorker
from app.services.job.worker import JobWorker
from app.services.resume.service import ResumeService
from app.services.talent.profile_assistance import ProfileAssistanceService
from app.services.talent.profile_worker import ProfileWorker
from app.services.talent.search_projection import sync_search_projections


def register_business_jobs(handler: JobHandler, service: ResumeService) -> None:
    bind_job(
        handler,
        PARSE_DISPATCH,
        lambda p: to_thread(
            service.schedule_parse_dispatch,
            p.limit,
            p.lease_seconds,
        ),
    )
    bind_job(
        handler,
        PARSE_RECOVERY,
        lambda p: to_thread(
            service.recover_parse,
            p.limit,
            p.max_attempts,
        ),
    )
    bind_job(
        handler,
        EXPORT_DISPATCH,
        lambda p: to_thread(
            service.dispatch_exports,
            p.limit,
            p.lease_seconds,
        ),
    )
    bind_job(
        handler, CLOUD_CLEANUP, lambda p: to_thread(service.cleanup_cloud, p.limit)
    )
    bind_job(
        handler,
        INTAKE_RECOVERY,
        lambda p: to_thread(
            service.recover_intake,
            p.limit,
            p.stale_seconds,
        ),
    )

    options = {}
    if (
        service.settings.talent_profile_model_enabled is True
        and service.settings.dashscope_api_key
    ):
        options["assistance"] = ProfileAssistanceService(service.settings)
    portraits = ProfileWorker(service.engine, service.settings.resume_actor, **options)
    bind_job(
        handler,
        PROFILE_BUILD,
        lambda p: to_thread(portraits.build, p.limit),
    )
    bind_job(
        handler,
        SEARCH_REFRESH,
        lambda p: to_thread(
            sync_search_projections, service.engine, service.settings, p.limit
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
            register_job_jobs(
                handler,
                JobWorker(JobIntake(service.engine, settings)),
                JobPortraitWorker(service.engine, settings),
            )
        run_executor(settings, handler=handler)
    except MissingSetting as error:
        raise SystemExit(str(error)) from None
    finally:
        if service is not None:
            service.close()


if __name__ == "__main__":
    main()
