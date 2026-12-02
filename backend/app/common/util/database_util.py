from collections.abc import Iterator
from contextlib import contextmanager
from datetime import datetime
from hashlib import sha256

from sqlalchemy import DateTime, Engine, func, insert, select, text
from sqlalchemy.dialects.mysql import insert as mysql_insert
from sqlalchemy.engine import Connection
from sqlalchemy.exc import SQLAlchemyError


def actor_fields(actor: str) -> dict:
    return {"created_by": actor, "updated_by": actor}


def one(connection, statement):
    return connection.execute(statement).mappings().one_or_none()


def inserted(connection, table, **values) -> int:
    return connection.execute(insert(table).values(**values)).inserted_primary_key[0]


def locked_insert(connection, table, **values) -> None:
    statement = mysql_insert(table).values(**values)
    key = next(iter(values))
    connection.execute(statement.on_duplicate_key_update(**{key: table.c[key]}))


def database_now(connection: Connection) -> datetime:
    return connection.scalar(select(func.current_timestamp(3, type_=DateTime)))


@contextmanager
def database_lock(engine: Engine, purpose: str) -> Iterator[bool]:
    identity = sha256((engine.url.database or "").encode()).hexdigest()[:32]
    name = f"talent:{purpose}:{identity}"
    with engine.connect() as connection:
        acquired = (
            connection.scalar(text("SELECT GET_LOCK(:name, 0)"), {"name": name}) == 1
        )
        try:
            yield acquired
        finally:
            if acquired:
                try:
                    connection.execute(
                        text("SELECT RELEASE_LOCK(:name)"), {"name": name}
                    )
                except SQLAlchemyError:
                    connection.invalidate()
