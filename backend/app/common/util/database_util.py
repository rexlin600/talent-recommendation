from sqlalchemy import insert
from sqlalchemy.dialects.mysql import insert as mysql_insert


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
