"""Persist search invalidation with the transaction that changes its source."""

from sqlalchemy.dialects.mysql import insert as mysql_insert
from sqlalchemy.dialects.sqlite import insert as sqlite_insert

from app.models.system import sys_talent_search_refresh


def mark_search_dirty(connection, talent_id: int) -> None:
    queue = sys_talent_search_refresh
    changes = {
        "generation": queue.c.generation + 1,
        "retry_at": None,
        "failures": 0,
        "vector_retry_at": None,
        "vector_failures": 0,
    }
    if connection.dialect.name == "sqlite":
        statement = sqlite_insert(queue).values(talent_id=talent_id)
        statement = statement.on_conflict_do_update(
            index_elements=[queue.c.talent_id], set_=changes
        )
    else:
        statement = mysql_insert(queue).values(talent_id=talent_id)
        statement = statement.on_duplicate_key_update(**changes)
    connection.execute(statement)
