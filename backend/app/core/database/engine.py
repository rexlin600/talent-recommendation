from functools import partial

from sqlalchemy import Engine, create_engine
from sqlalchemy.pool import Pool

from app.common.constants.database_constants import MYSQL_TIME_ZONE
from app.core.config import Settings
from app.core.search.events import publish


def check_database_connection(engine: Engine) -> None:
    with engine.connect() as connection:
        connection.exec_driver_sql("SELECT 1")


def database_engine(
    settings: Settings, *, poolclass: type[Pool] | None = None
) -> Engine:
    return create_engine(
        settings.require_database_url(),
        poolclass=poolclass,
        execution_options={"search_sender": partial(publish, settings)}
        if settings.redis_url
        and settings.recommendation_es_prefix
        and settings.elasticsearch_url
        else {},
        pool_pre_ping=True,
        connect_args={
            "connect_timeout": 5,
            "read_timeout": 5,
            "write_timeout": 5,
            "init_command": f"SET SESSION time_zone = '{MYSQL_TIME_ZONE}'",
        },
    )
