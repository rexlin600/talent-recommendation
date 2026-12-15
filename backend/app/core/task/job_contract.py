import logging
from collections.abc import Awaitable, Callable
from dataclasses import dataclass
from time import perf_counter
from typing import ClassVar

from pydantic import BaseModel, ConfigDict, ValidationError
from pydantic.alias_generators import to_camel
from pyxxl.ctx import g
from pyxxl.executor import JobHandler

from app.core.task.job_logging import log_job_result, log_job_step


class JobParams(BaseModel):
    """任务调度器传入的业务参数，拒绝未知字段。"""

    domain: ClassVar[str]
    model_config = ConfigDict(
        extra="forbid", strict=True, alias_generator=to_camel, populate_by_name=True
    )


@dataclass(frozen=True)
class JobSchedule[Params: JobParams]:
    name: str
    title: str
    cron: str
    timeout_seconds: int
    params_type: type[Params]

    route_strategy: str = "FIRST"
    block_strategy: str = "DISCARD_LATER"
    misfire_strategy: str = "DO_NOTHING"
    scheduler_retries: int = 0
    enabled_on_install: bool = False

    def default_params(self) -> str:
        return self.params_type().model_dump_json(by_alias=True)


def parse_job_params[Params: JobParams](
    params_type: type[Params], raw: str | None
) -> Params:
    if raw is not None and not isinstance(raw, str):
        raise ValueError(f"{params_type.domain}任务参数必须是符合任务定义的 JSON 对象")
    try:
        return params_type.model_validate_json((raw or "").strip() or "{}")
    except ValidationError:
        raise ValueError(
            f"{params_type.domain}任务参数必须是符合任务定义的 JSON 对象"
        ) from None


def bind_job[Params: JobParams](
    handler: JobHandler,
    job: JobSchedule[Params],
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
        except Exception as error:  # noqa: BLE001 - strip source data from scheduler callbacks
            log_job_step(
                "Execution failed error_type=%s duration_ms=%d",
                type(error).__name__,
                round((perf_counter() - started_at) * 1000),
                level=logging.ERROR,
            )
            raise RuntimeError(
                f"{job.params_type.domain}任务执行失败，请查看执行器任务日志"
            ) from None
        fields = [f"{key}={value}" for key, value in sorted(counters.items())]
        has_warnings = any(
            counters.get(key, 0) for key in ("errors", "failed", "deferred")
        )
        log_job_result(
            started_at,
            " ".join(fields),
            level=logging.WARNING if has_warnings else logging.INFO,
            show_on_console=any(counters.values()),
        )
        return ", ".join(fields)
