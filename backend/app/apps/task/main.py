from asyncio import to_thread

from pyxxl.executor import JobHandler

from app.apps.task.jobs.resume_jobs import (
    CLOUD_CLEANUP,
    EXPORT_DISPATCH,
    INTAKE_RECOVERY,
    PARSE_DISPATCH,
    PARSE_RECOVERY,
)
from app.apps.task.jobs.smoke_job import smoke_job
from app.apps.task.jobs.talent_jobs import (
    PROFILE_DISPATCH,
    PROFILE_PUBLISH,
    PROFILE_RECOVERY,
)
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.task.job_contract import bind_job
from app.core.task.xxl_job import run_executor
from app.exception.errors import MissingSetting
from app.services.resume.service import ResumeService
from app.services.talent.profile_worker import ProfileWorker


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

    portraits = ProfileWorker(service.engine, service.settings.resume_actor)
    bind_job(
        handler,
        PROFILE_DISPATCH,
        lambda p: to_thread(portraits.dispatch, p.limit, p.lease_seconds),
    )
    bind_job(
        handler,
        PROFILE_RECOVERY,
        lambda p: to_thread(portraits.recover, p.limit, p.max_attempts),
    )
    bind_job(handler, PROFILE_PUBLISH, lambda p: to_thread(portraits.publish, p.limit))


def main() -> None:
    handler = JobHandler()
    handler.register(name="talentRecommendationSmoke")(smoke_job)
    service = None
    try:
        settings = Settings()
        if settings.database_url:
            service = ResumeService(database_engine(settings), settings)
            register_business_jobs(handler, service)
        run_executor(settings, handler=handler)
    except MissingSetting as error:
        raise SystemExit(str(error)) from None
    finally:
        if service is not None:
            service.close()


if __name__ == "__main__":
    main()
