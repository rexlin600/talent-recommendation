import logging
from collections.abc import Awaitable, Callable
from dataclasses import dataclass
from time import perf_counter
from typing import Generic, TypeVar

from pydantic import BaseModel, ConfigDict, Field, ValidationError
from pydantic.alias_generators import to_camel
from pyxxl.ctx import g
from pyxxl.executor import JobHandler

from app.common.constants.resume_constants import MAX_PARSE_WORKERS
from app.core.task.job_logging import log_job_result, log_job_step


class JobParams(BaseModel):
    model_config = ConfigDict(
        extra="forbid", strict=True, alias_generator=to_camel, populate_by_name=True
    )


class ParseDispatch(JobParams):
    limit: int = Field(default=10, ge=1, le=MAX_PARSE_WORKERS)
    lease_seconds: int = Field(default=360, ge=60, le=480)


class ParseRecovery(JobParams):
    limit: int = Field(default=50, ge=1, le=500)
    max_attempts: int = Field(default=3, ge=1, le=10)


class ExportDispatch(JobParams):
    limit: int = Field(default=1, ge=1, le=3)
    lease_seconds: int = Field(default=900, ge=120, le=1200)


class CloudCleanup(JobParams):
    limit: int = Field(default=20, ge=1, le=100)


class IntakeRecovery(JobParams):
    limit: int = Field(default=20, ge=1, le=100)
    stale_seconds: int = Field(default=1800, ge=300, le=86400)


Params = TypeVar("Params", bound=JobParams)


@dataclass(frozen=True)
class JobSchedule(Generic[Params]):
    name: str
    title: str
    cron: str
    timeout_seconds: int
    params_type: type[Params]

    route_strategy: str = "FIRST"
    block_strategy: str = "DISCARD_LATER"
    misfire_strategy: str = "DO_NOTHING"
    scheduler_retries: int = 0

    def default_params(self) -> str:
        return self.params_type().model_dump_json(by_alias=True)


ResumeJob = JobSchedule


PARSE_DISPATCH = ResumeJob(
    "resumeParseDispatch", "【简历】解析并抽取简历", "0/10 * * * * ?", 540, ParseDispatch
)
PARSE_RECOVERY = ResumeJob(
    "resumeParseRecover", "【简历】回收解析超时简历", "15 * * * * ?", 60, ParseRecovery
)
EXPORT_DISPATCH = ResumeJob(
    "resumeExportDispatch", "【简历】生成导出文件", "5/10 * * * * ?", 1260, ExportDispatch
)
CLOUD_CLEANUP = ResumeJob(
    "resumeCloudFileCleanup", "【手动】清理百炼临时文件", "45 * * * * ?", 120, CloudCleanup
)
INTAKE_RECOVERY = ResumeJob(
    "resumeIntakeRecover", "【简历】清理未登记原件", "30 * * * * ?", 60, IntakeRecovery
)

RESUME_JOBS = (
    PARSE_DISPATCH,
    PARSE_RECOVERY,
    EXPORT_DISPATCH,
    CLOUD_CLEANUP,
    INTAKE_RECOVERY,
)


def parse_job_params(params_type: type[Params], raw: str | None) -> Params:
    if raw is not None and not isinstance(raw, str):
        raise ValueError("简历任务参数必须是符合任务定义的 JSON 对象")
    try:
        return params_type.model_validate_json((raw or "").strip() or "{}")
    except ValidationError:
        raise ValueError("简历任务参数必须是符合任务定义的 JSON 对象") from None


def bind_resume_job(
    handler: JobHandler,
    job: ResumeJob[Params],
    run: Callable[[Params], Awaitable[dict[str, int]]],
) -> None:
    @handler.register(name=job.name)
    async def execute() -> str:
        started_at = perf_counter()
        context = g.try_get_run_data()
        params = parse_job_params(
            job.params_type, context.executorParams if context else None
        )
        log_job_step("Parameters validated")
        try:
            counters = await run(params)
        except Exception as error:
            log_job_step(
                "Execution failed error_type=%s duration_ms=%d",
                type(error).__name__,
                round((perf_counter() - started_at) * 1000),
                level=logging.ERROR,
            )
            raise RuntimeError("简历任务执行失败，请查看执行器任务日志") from None
        fields = [f"{key}={value}" for key, value in sorted(counters.items())]
        has_warnings = any(counters.get(key, 0) for key in ("errors", "failed", "deferred"))
        log_job_result(
            started_at,
            " ".join(fields),
            level=logging.WARNING if has_warnings else logging.INFO,
            show_on_console=any(counters.values()),
        )
        return ", ".join(fields)
