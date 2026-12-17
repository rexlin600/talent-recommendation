"""Live signal for the local XXL-JOB scheduler, scoped to one MySQL session."""

import logging
from hashlib import sha256
from threading import Event

from sqlalchemy import Engine, text
from sqlalchemy.exc import SQLAlchemyError

logger = logging.getLogger("app.task.executor")


def hold_presence(engine: Engine, app_name: str, address: str, stop: Event) -> None:
    # Keep this key in sync with docker/xxl-job/prepare_mappers.py. A dedicated
    # socket releases the lock on exit (even a crash), without changing cron rows.
    key = sha256(f"tr:task:{app_name}:{address}".encode()).hexdigest()
    while not stop.is_set():
        try:
            with engine.connect() as conn:
                conn.execution_options(isolation_level="AUTOCOMMIT")
                conn.detach()  # Never return a session holding a lock to the pool.
                if conn.scalar(text("SELECT GET_LOCK(:key, 0)"), {"key": key}) != 1:
                    raise RuntimeError("该地址已有 Task 正在运行")
                logger.info(
                    "Task 已连接 MySQL，调度中心将在执行器注册并可路由后派发任务"
                )
                while not stop.wait(5):
                    conn.exec_driver_sql("SELECT 1")
        except SQLAlchemyError as error:
            logger.warning("Task 与 MySQL 断开，3 秒后重连 (%s)", type(error).__name__)
            stop.wait(3)
