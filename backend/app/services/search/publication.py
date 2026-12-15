"""Durable per-entity delivery. A receipt can acknowledge only its own generation."""

from datetime import timedelta
from time import time_ns

from sqlalchemy import or_, select, update
from sqlalchemy.dialects.mysql import insert as mysql_insert
from sqlalchemy.dialects.sqlite import insert as sqlite_insert

from app.models.system import sys_search_publication as queue
from app.models.system import sys_talent_search_refresh as dirty

c = queue.c


def records(connection, domain, owners):
    rows = connection.execute(
        select(queue).where(
            c.domain == domain, c.tenant_id == 0, c.entity_id.in_(owners)
        )
    ).mappings()
    return {row.entity_id: row for row in rows}


def next_generation(previous):
    # Never reuse an ID after losing an outbox or rolling the clock back.
    return max(
        time_ns() // 1000,
        1 + max((v["generation"] for v in previous.values()), default=0),
    )


def stage(engine, domain, docs, removed, generation, source_generations, hashes=None):
    items = [
        {
            "domain": domain,
            "tenant_id": 0,
            "entity_id": i,
            "source_key": docs.get(i, {}).get("source_key", ""),
            "observed_key": docs.get(i, {}).get("source_key", ""),
            "material_hash": (hashes or {}).get(i),
            "source_generation": source_generations.get(i, 0),
            "generation": generation,
            "withdrawn": i in removed,
            "es_status": "pending",
            "vector_status": "waiting",
            "vector_count": docs.get(i, {}).get("vector_count", 0),
            "failures": 0,
            "retry_at": None,
            "last_error": None,
        }
        for i in [*docs, *removed]
    ]
    if not items:
        return []
    with engine.begin() as conn:
        sqlite = conn.dialect.name == "sqlite"
        op = (sqlite_insert if sqlite else mysql_insert)(queue).values(items)
        new = op.excluded if sqlite else op.inserted
        changes = {
            name: new[name]
            for name in items[0]
            if name not in ("domain", "tenant_id", "entity_id")
        }
        conn.execute(
            op.on_conflict_do_update(
                index_elements=[c.domain, c.tenant_id, c.entity_id], set_=changes
            )
            if sqlite
            else op.on_duplicate_key_update(**changes)
        )
    return items


def current(row):
    return (
        (c.domain == row["domain"])
        & (c.tenant_id == row["tenant_id"])
        & (c.entity_id == row["entity_id"])
        & (c.generation == row["generation"])
    )


def _ack_dirty(conn, row, vector):
    if row["domain"] == "talent" and row["source_generation"]:
        q = dirty.c
        column = q.vector_applied_generation if vector else q.applied_generation
        conn.execute(
            update(dirty)
            .where(
                q.talent_id == row["entity_id"],
                q.generation == row["source_generation"],
            )
            .values({column: row["source_generation"]})
        )


def acknowledge_es(engine, items, *, enabled):
    with engine.begin() as conn:
        for item in items:
            changed = conn.execute(
                update(queue)
                .where(current(item))
                .values(
                    es_generation=item["generation"],
                    es_status="withdrawn" if item["withdrawn"] else "ready",
                    vector_status="pending" if enabled else "disabled",
                )
            )
            if changed.rowcount:
                _ack_dirty(conn, item, False)


def pending(conn, now, limit):
    return (
        conn.execute(
            select(queue)
            .where(
                c.es_generation == c.generation,
                c.vector_status.in_(("pending", "failed")),
                or_(c.retry_at.is_(None), c.retry_at <= now),
            )
            .order_by(
                c.withdrawn.desc(),
                (c.vector_count == 0).desc(),
                c.updated_at,
                c.domain,
                c.entity_id,
            )
            .limit(limit)
        )
        .mappings()
        .all()
    )


def complete(conn, row):
    state = (
        "withdrawn"
        if row["withdrawn"]
        else ("ready" if row["vector_count"] else "empty")
    )
    accepted = conn.execute(
        update(queue)
        .where(current(row))
        .values(
            vector_generation=row["generation"],
            vector_status=state,
            failures=0,
            retry_at=None,
            last_error=None,
        )
    )
    if accepted.rowcount:
        _ack_dirty(conn, row, True)
    return bool(accepted.rowcount)


def failed(conn, row, now, error, *, missing_source=False):
    n = min(row["failures"] + 1, 65535)
    # Retry one read before requesting an ES rebuild of this owner. Replaying
    # an embedding request alone cannot repair a lost detail document.
    repair = missing_source and n > 1
    conn.execute(
        update(queue)
        .where(current(row))
        .values(
            es_status="pending" if repair else row["es_status"],
            vector_status="waiting" if repair else "failed",
            failures=n,
            retry_at=now + timedelta(seconds=min(900, 5 * 2 ** min(n, 8))),
            last_error=type(error).__name__[:96],
        )
    )


def observe(engine, previous, keys):
    """The latest vocabulary yields the same document. Keep the serving edition."""
    with engine.begin() as conn:
        for i, key in keys.items():
            conn.execute(
                update(queue).where(current(previous[i])).values(observed_key=key)
            )
