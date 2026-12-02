from time import perf_counter

from app.core.task.job_logging import log_job_result


async def smoke_job() -> str:
    """Confirm that the task executor can run a registered job."""
    started_at = perf_counter()
    result = "talent-recommendation smoke ok"
    log_job_result(started_at, result)
    return result
