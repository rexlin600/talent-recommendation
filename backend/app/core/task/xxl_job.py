import logging
from hmac import compare_digest

from aiohttp import web
from pyxxl import ExecutorConfig, PyxxlRunner
from pyxxl.executor import JobHandler

from app.core.config import Settings
from app.core.task.job_logging import TaskDiskLog, configure_task_logging
from app.exception.errors import MissingSetting


class TaskRunner(PyxxlRunner):
    def _get_log(self) -> TaskDiskLog:
        return TaskDiskLog(
            log_path=self.config.log_local_dir,
            expired_days=self.config.log_expired_days,
            logger=self.config.executor_logger,
        )


def run_executor(settings: Settings, *, handler: JobHandler) -> None:
    if settings.xxl_job_access_token is None:
        raise MissingSetting("XXL_JOB_ACCESS_TOKEN")
    token = settings.xxl_job_access_token.get_secret_value()
    if not settings.xxl_job_admin_url:
        raise MissingSetting("XXL_JOB_ADMIN_URL")

    log_dir = settings.xxl_job_log_dir
    log_dir.mkdir(parents=True, exist_ok=True, mode=0o700)
    executor_logger = configure_task_logging()
    # pyxxl logs its full configuration at debug level, including the token.
    logging.getLogger("pyxxl.setting").disabled = True
    runner = TaskRunner(
        ExecutorConfig(
            xxl_admin_baseurl=f"{settings.xxl_job_admin_url.rstrip('/')}/api/",
            executor_app_name=settings.xxl_job_app_name,
            access_token=token,
            executor_url=settings.xxl_job_advertise_url or "",
            executor_listen_host=settings.xxl_job_listen_host,
            executor_listen_port=settings.xxl_job_listen_port,
            executor_log_path=str(log_dir / "executor.log"),
            executor_logger=executor_logger,
            log_local_dir=str(log_dir / "tasks"),
            http_timeout=5,
            dotenv_try=False,
        ),
        handler=handler,
    )

    @web.middleware
    async def verify_scheduler(request: web.Request, handler):
        supplied = request.headers.get("XXL-JOB-ACCESS-TOKEN") or request.headers.get(
            "XXL-RPC-ACCESS-TOKEN", ""
        )
        if not compare_digest(supplied.encode(), token.encode()):
            return web.json_response(
                {"code": 500, "msg": "Invalid executor token"}, status=401
            )
        return await handler(request)

    app = runner.create_server_app()
    app.middlewares.append(verify_scheduler)

    def log_startup(_banner: str) -> None:
        executor_logger.info(
            "Executor listening app_name=%s host=%s port=%d handler_count=%d",
            runner.config.executor_app_name,
            runner.config.executor_listen_host,
            runner.config.executor_listen_port,
            len(handler.handlers_info()),
        )

    web.run_app(
        app,
        host=runner.config.executor_listen_host,
        port=runner.config.executor_listen_port,
        print=log_startup,
    )
    executor_logger.info(
        "Executor stopped app_name=%s", runner.config.executor_app_name
    )
