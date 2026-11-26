from sqlalchemy import Engine, create_engine
from sqlalchemy.pool import Pool

from app.core.config import Settings


def database_engine(settings: Settings, *, poolclass: type[Pool] | None = None) -> Engine:
    return create_engine(
        settings.require_database_url(),
        poolclass=poolclass,
        pool_pre_ping=True,
        connect_args={"connect_timeout": 5, "read_timeout": 5, "write_timeout": 5},
    )
