import logging
from asyncio import CancelledError
from pathlib import Path
from time import perf_counter

from pyxxl.ctx import g
from pyxxl.logger import DiskLog

_LEVEL_COLORS = {
    logging.DEBUG: "\x1b[36m",
    logging.INFO: "\x1b[32m",
    logging.WARNING: "\x1b[33m",
    logging.ERROR: "\x1b[31m",
    logging.CRITICAL: "\x1b[1;31m",
}
_LOG_FORMATTER = logging.Formatter(
    "%(asctime)s.%(msecs)03d %(level_color)s%(levelname)-8s%(color_reset)s "
    "%(message)s%(job_context)s",
    datefmt="%Y-%m-%d %H:%M:%S",
    defaults={"level_color": "", "color_reset": "", "job_context": ""},
)


class ExecutorLogFilter(logging.Filter):
    def filter(self, record: logging.LogRecord) -> bool:
        # pyxxl 0.4.8 embeds full trigger data in routine and queue messages.
        message = str(record.msg)
        if message.startswith(
            (
                "Get task request.",
                "Finish task ",
                "Get data from queue ",
                "create logdir ",
                "register with handlers ",
                "start executor server with pid ",
                "stop executor server.",
                "RegistryRemove successful.",
                "http session is closed.",
                "cleanup executor success.",
                "expired_loop exit...",
                "Register task is exit.",
            )
        ):
            return False
        if message == "Search expired logs, found %s" and record.args == (0,):
            return False

        for marker in (" current_task=", ", data: RunData(", ". Job RunData("):
            if marker in message:
                record.msg = message.partition(marker)[0]
                break
        return True


class JobLogFilter(logging.Filter):
    def filter(self, record: logging.LogRecord) -> bool:
        record.is_task_run = True
        if (run := g.try_get_run_data()) is not None:
            record.job_context = (
                f" handler={run.executorHandler} job_id={run.jobId} log_id={run.logId}"
            )

        if isinstance(record.msg, CancelledError):
            record.msg = "Job cancelled"
            record.levelno = logging.WARNING
            record.levelname = "WARNING"
            record.exc_info = None
        elif isinstance(record.msg, TimeoutError):
            record.msg = "Job timed out"
            record.exc_info = None
        elif str(record.msg).startswith("Start job jobId="):
            record.msg = "Job started"
        elif str(record.msg).startswith("Job finished jobId="):
            record.msg = "Job finished"
        return True


class ConsoleLogFilter(logging.Filter):
    def __init__(self, *, color: bool = False) -> None:
        super().__init__()
        self.color = color

    def filter(self, record: logging.LogRecord) -> bool | logging.LogRecord:
        is_task_run = getattr(record, "is_task_run", False)
        if (
            is_task_run
            and record.levelno < logging.WARNING
            and not getattr(record, "show_on_console", False)
        ):
            return False

        updates = {}
        if is_task_run and record.exc_info:
            message = record.getMessage().partition("\n")[0]
            updates.update(
                msg=message or record.exc_info[0].__name__,
                args=(),
                exc_info=None,
                exc_text=None,
            )
        if self.color and (color := _LEVEL_COLORS.get(record.levelno)):
            updates.update(level_color=color, color_reset="\x1b[0m")
        return logging.makeLogRecord(vars(record) | updates) if updates else True


_JOB_LOG_FILTER = JobLogFilter()
_EXECUTOR_LOG_FILTER = ExecutorLogFilter()


class JobFileHandler(logging.Handler):
    """Append records from the handler and any work it starts in the background."""

    def __init__(self, path: Path) -> None:
        super().__init__()
        self.path = path

    def emit(self, record: logging.LogRecord) -> None:
        try:
            with self.path.open("a", encoding="utf-8") as stream:
                stream.write(self.format(record) + "\n")
        except (OSError, ValueError):
            self.handleError(record)


class TaskDiskLog(DiskLog):
    def get_logger(
        self, log_id: int, *, stdout: bool = True, level: int = logging.INFO
    ) -> logging.Logger:
        # Keep each short-lived run out of the global logger registry. Reusing a
        # named logger would retain one handler for every historical run.
        logger = logging.Logger(f"app.task.run.{log_id}", level=level)  # noqa: LOG001
        logger.parent = logging.getLogger()
        handler = JobFileHandler(Path(self.key(log_id)))
        handler.setFormatter(_LOG_FORMATTER)
        logger.addHandler(handler)
        logger.addFilter(_JOB_LOG_FILTER)
        logger.propagate = stdout
        return logger


def configure_task_logging() -> logging.Logger:
    console = logging.StreamHandler()
    console.setFormatter(_LOG_FORMATTER)
    console.addFilter(ConsoleLogFilter(color=console.stream.isatty()))
    logging.basicConfig(level=logging.WARNING, handlers=[console])
    logging.getLogger("app.services.search").setLevel(logging.INFO)
    logging.getLogger("app.services.resume.cloud").setLevel(logging.INFO)
    logging.getLogger("app.services.resume.service").setLevel(logging.INFO)

    executor_logger = logging.getLogger("app.task.executor")
    executor_logger.setLevel(logging.INFO)
    executor_logger.addFilter(_EXECUTOR_LOG_FILTER)
    return executor_logger


def log_job_result(
    started_at: float,
    summary: str,
    *,
    level: int = logging.INFO,
    show_on_console: bool = True,
) -> None:
    try:
        logger = g.logger
    except LookupError:
        return
    logger.log(
        level,
        "Job result duration_ms=%d %s",
        round((perf_counter() - started_at) * 1000),
        summary,
        extra={"show_on_console": show_on_console},
    )


def log_job_step(message: str, *args: object, level: int = logging.INFO) -> None:
    try:
        logger = g.logger
    except LookupError:
        return
    logger.log(level, "Job step " + message, *args)
