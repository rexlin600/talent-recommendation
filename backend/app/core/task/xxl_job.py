import asyncio
import logging
import os
import signal
import socket
from hmac import compare_digest
from threading import Event

from aiohttp import ClientError, web
from pyxxl import ExecutorConfig, PyxxlRunner
from pyxxl.error import XXLClientError
from pyxxl.executor import JobHandler
from pyxxl.xxl_client import XXL
from sqlalchemy import Engine

from app.core.config import Settings
from app.core.task.job_logging import TaskDiskLog, configure_task_logging
from app.core.task.presence import hold_presence
from app.exception.errors import MissingSetting


class TaskClient(XXL):
    async def callback(self, log_id, timestamp, code=200, msg=None):
        # A lost callback must not become a second, contradictory failure result.
        # Retry delivery of the same result, never execution of the business job.
        try:
            async with asyncio.timeout(90):
                while True:
                    try:
                        return await super().callback(log_id, timestamp, code, msg)
                    except (ClientError, TimeoutError, XXLClientError):
                        self.logger.warning(
                            "调度中心未确认回调，重试 log_id=%d", log_id
                        )
                        await asyncio.sleep(2)
        except TimeoutError:
            self.logger.error("回调未送达 log_id=%d code=%d", log_id, code)

    async def registryRemove(self, key, value):
        # pyxxl otherwise skips draining running jobs when the admin is offline.
        try:
            await super().registryRemove(key, value)
        except (ClientError, TimeoutError, XXLClientError):
            self.logger.warning("调度中心未确认注销，执行器将继续完成退出流程")


class TaskRunner(PyxxlRunner):
    def _get_xxl_clint(self) -> TaskClient:
        # Method spelling is part of pyxxl 0.4.8's runner interface.
        return TaskClient(
            self.config.xxl_admin_baseurl,
            token=self.config.access_token,
            logger=self.config.executor_logger,
            retry_duration=1,
            http_timeout=self.config.http_timeout,
        )

    def _get_log(self) -> TaskDiskLog:
        return TaskDiskLog(
            log_path=self.config.log_local_dir,
            expired_days=self.config.log_expired_days,
            logger=self.config.executor_logger,
        )


async def serve(app, config, local_engine: Engine | None, handler_count: int) -> None:
    stop = Event()
    loop = asyncio.get_running_loop()
    for sig in (signal.SIGINT, signal.SIGTERM):
        loop.add_signal_handler(sig, stop.set)
    host, port = config.executor_listen_host, config.executor_listen_port
    logger = config.executor_logger
    server = web.AppRunner(app)
    # Bind before pyxxl starts registering. A duplicate startup must not remove
    # the original executor's registration during cleanup.
    family = socket.AF_INET6 if ":" in host else socket.AF_INET
    with socket.create_server((host, port), family=family) as sock:
        await server.setup()
        try:
            await web.SockSite(server, sock).start()
            logger.info(
                "Executor listening app_name=%s host=%s port=%d handler_count=%d pid=%d",
                config.executor_app_name,
                host,
                port,
                handler_count,
                os.getpid(),
            )
            if local_engine is None:
                await asyncio.to_thread(stop.wait)
            else:
                await asyncio.to_thread(
                    hold_presence,
                    local_engine,
                    config.executor_app_name,
                    config.executor_baseurl,
                    stop,
                )
                # XXL-JOB 3.4.2 pre-reads five seconds of cron triggers. Keep the
                # listener and registration up until the last bucket has fired.
                logger.info("已暂停新调度，等待预读任务和正在执行的任务完成")
                await asyncio.sleep(7)
        finally:
            stop.set()
            await server.cleanup()


def run_executor(
    settings: Settings, *, handler: JobHandler, local_engine: Engine | None = None
) -> None:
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
            graceful_close=True,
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

    asyncio.run(serve(app, runner.config, local_engine, len(handler.handlers_info())))
    executor_logger.info(
        "Executor stopped app_name=%s", runner.config.executor_app_name
    )
