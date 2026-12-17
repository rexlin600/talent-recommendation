import os
import sys
from asyncio import to_thread
from urllib.parse import urlsplit

from pyxxl.executor import JobHandler

from app.apps.task.jobs.job_jobs import register_job_jobs
from app.apps.task.jobs.knowledge_jobs import register_knowledge_jobs
from app.apps.task.jobs.resume_jobs import (
    CLOUD_CLEANUP,
    INTAKE_RECOVERY,
    PARSE_DISPATCH,
    PARSE_RECOVERY,
)
from app.apps.task.jobs.search_jobs import register_search_jobs
from app.apps.task.jobs.smoke_job import smoke_job
from app.apps.task.jobs.talent_jobs import PROFILE_BUILD
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.task.job_contract import bind_job
from app.core.task.xxl_job import run_executor
from app.exception.errors import MissingSetting
from app.services.job.intake import JobIntake
from app.services.job.portrait.service import JobPortraitWorker
from app.services.job.worker import JobWorker
from app.services.resume.service import ResumeService
from app.services.talent.profile.assistance import ProfileAssistanceService
from app.services.talent.profile.worker import ProfileWorker


def register_business_jobs(handler: JobHandler, service: ResumeService) -> None:
    register_knowledge_jobs(handler, service)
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
        options["workers"] = service.settings.talent_profile_workers
    portraits = ProfileWorker(service.engine, service.settings.resume_actor, **options)
    bind_job(
        handler,
        PROFILE_BUILD,
        lambda p: to_thread(portraits.build, p.limit),
    )
    register_search_jobs(handler, service)


def require_foreground() -> None:
    if (
        not sys.stdin.isatty()
        or not sys.stdout.isatty()
        or (
            hasattr(os, "tcgetpgrp")
            and os.tcgetpgrp(sys.stdin.fileno()) != os.getpgrp()
        )
    ):
        raise SystemExit(
            "本地 Task 需要前台终端。请在仓库根目录手动运行 ./backend/start-local.sh task"
        )


def main() -> None:
    handler = JobHandler()
    handler.register(name="talentRecommendationSmoke")(smoke_job)
    service = None
    try:
        settings = Settings()
        local = urlsplit(settings.xxl_job_admin_url or "").hostname in {
            "localhost",
            "127.0.0.1",
            "::1",
        }
        if local:
            require_foreground()
        if settings.database_url:
            service = ResumeService(database_engine(settings), settings)
            register_business_jobs(handler, service)
            register_job_jobs(
                handler,
                JobWorker(JobIntake(service.engine, settings)),
                JobPortraitWorker(service.engine, settings),
            )
        run_executor(
            settings,
            handler=handler,
            local_engine=service.engine if local and service is not None else None,
        )
    except MissingSetting as error:
        raise SystemExit(str(error)) from None
    finally:
        if service is not None:
            service.close()


if __name__ == "__main__":
    main()
