"""XXL-JOB contracts for durable position parsing and lease recovery."""

from asyncio import to_thread

from pydantic import Field

from app.common.constants.job_constants import JOB_PARSE_LEASE_SECONDS
from app.core.task.job_contract import JobParams, JobSchedule, bind_job


class DispatchParams(JobParams):
    domain = "岗位"
    limit: int = Field(default=10, ge=1, le=50)
    lease_seconds: int = Field(default=JOB_PARSE_LEASE_SECONDS, ge=60, le=480)


class RecoveryParams(JobParams):
    domain = "岗位"
    limit: int = Field(default=50, ge=1, le=200)
    max_attempts: int = Field(default=3, ge=1, le=10)


class CloudCleanupParams(JobParams):
    domain = "岗位"
    limit: int = Field(default=20, ge=1, le=100)


class PortraitBuildParams(JobParams):
    domain = "岗位画像"
    limit: int = Field(default=5, ge=1, le=20)
    lease_seconds: int = Field(default=180, ge=60, le=480)


DISPATCH = JobSchedule(
    "jobParseDispatch",
    "【岗位】解析并生成草稿",
    "3/10 * * * * ?",
    540,
    DispatchParams,
    enabled_on_install=True,
)
RECOVERY = JobSchedule(
    "jobParseRecover",
    "【岗位】回收解析超时任务",
    "35 * * * * ?",
    60,
    RecoveryParams,
    enabled_on_install=True,
)
CLOUD_CLEANUP = JobSchedule(
    "jobCloudFileCleanup",
    "【岗位】清理百炼临时文件",
    "50 * * * * ?",
    120,
    CloudCleanupParams,
)
PORTRAIT_BUILD = JobSchedule(
    "jobPortraitBuild",
    "【岗位】生成岗位画像",
    "8/15 * * * * ?",
    480,
    PortraitBuildParams,
    enabled_on_install=True,
)
JOB_JOBS = (DISPATCH, RECOVERY, CLOUD_CLEANUP, PORTRAIT_BUILD)


def register_job_jobs(handler, worker, portrait_worker):
    bind_job(
        handler,
        DISPATCH,
        lambda p: to_thread(worker.dispatch, p.limit, p.lease_seconds),
    )
    bind_job(
        handler, RECOVERY, lambda p: to_thread(worker.recover, p.limit, p.max_attempts)
    )
    bind_job(handler, CLOUD_CLEANUP, lambda p: to_thread(worker.cleanup_cloud, p.limit))
    bind_job(
        handler,
        PORTRAIT_BUILD,
        lambda p: to_thread(portrait_worker.dispatch, p.limit, p.lease_seconds),
    )
