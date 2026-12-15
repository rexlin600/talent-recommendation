"""Deliver the exact ES semantic inputs, independently of ES availability at query time."""

import logging
from collections import defaultdict
from hashlib import sha256
from itertools import batched

from sqlalchemy import select

from app.common.util.database_util import database_lock, database_now
from app.core.search.connection import create_elasticsearch
from app.core.search.indices import SearchStore, document_id, owner_id
from app.core.vector import VectorError, VectorStore, prepare_row
from app.services.search import publication as outbox
from app.services.search.vector_inputs import vector_inputs

logger = logging.getLogger(__name__)


def source_inputs(store, domain, tenant, items):
    """Rebuild the exact ES inputs for this generation. Withdrawals need no text."""
    expected = {r["entity_id"]: r for r in items if r["vector_count"]}
    if not expected:
        return {}
    main = store.jobs if domain == "job" else store.talents
    hits = store.client.mget(
        index=main, ids=[document_id(i, tenant) for i in expected]
    )["docs"]
    result = {}
    for hit in hits:
        i = owner_id(hit["_id"], tenant)
        doc = hit.get("_source") or {}
        if (
            doc.get(f"{domain}_id") != i
            or doc.get("tenant_id") != tenant
            or not doc.get("active" if domain == "talent" else "ready")
            or not all(
                doc.get(k) == expected[i][k]
                for k in ("source_key", "generation", "vector_count")
            )
        ):
            continue
        rows = list(vector_inputs(domain, doc))
        if all(
            r["input_hash"] == sha256(r["embedding_text"].encode()).hexdigest()
            for r in rows
        ):
            result[i] = rows
    return result


def _current(engine, domain, tenant, items):
    c = outbox.c
    with engine.connect() as conn:
        current = dict(
            conn.execute(
                select(c.entity_id, c.generation).where(
                    c.domain == domain,
                    c.tenant_id == tenant,
                    c.entity_id.in_([r["entity_id"] for r in items]),
                    c.es_generation == c.generation,
                    c.vector_status.in_(("pending", "failed")),
                )
            ).all()
        )
    return [r for r in items if current.get(r["entity_id"]) == r["generation"]]


def _reject(engine, items, exc, counters, *, missing_source=False):
    logger.warning(
        "Milvus delivery failed domain=%s owners=%d missing_source=%s exception=%s",
        items[0]["domain"],
        len(items),
        missing_source,
        type(exc).__name__,
    )
    with engine.begin() as conn:
        now = database_now(conn)
        for row in items:
            outbox.failed(conn, row, now, exc, missing_source=missing_source)
    counters["failed"] += len(items)


def _deliver(engine, store, vectors, domain, tenant, items, counters):
    valid = _current(engine, domain, tenant, items)
    counters["deferred"] = counters.get("deferred", 0) + len(items) - len(valid)
    items = valid
    groups = source_inputs(store, domain, tenant, items)
    ready = []
    batch = []
    identities = {}
    for row in items:
        scopes = groups.get(row["entity_id"], [])
        if len(scopes) != row["vector_count"]:
            _reject(
                engine,
                [row],
                VectorError("Missing current semantic input"),
                counters,
                missing_source=True,
            )
            continue
        try:
            ids = {
                r["id"]: r
                for r in (prepare_row(store.settings, domain, s) for s in scopes)
            }
            if len(ids) != len(scopes):
                raise VectorError("Duplicate semantic input")
        except VectorError as exc:
            _reject(engine, [row], exc, counters)
            continue
        ready.append(row)
        batch.extend(scopes)
        identities.update(ids)
    if not ready:
        return

    # Encoding may outlive a new ES publication. Check again immediately
    # before each write because every edition reuses the same row keys.
    def guard():
        if len(_current(engine, domain, tenant, ready)) != len(ready):
            raise VectorError("Publication was superseded during embedding")

    if batch and vectors.upsert(domain, batch, guard=guard) != len(batch):
        raise VectorError("Milvus delivery incomplete")
    owners = {item["entity_id"]: item for item in ready}
    found = vectors.query(domain, tenant, list(owners))
    current = set()
    old = set()
    for v in found:
        owner = v[f"{domain}_id"]
        generation = owners[owner]["generation"]
        if v["generation"] == generation:
            expected = identities.get(v["id"])
            if not expected or any(v.get(k) != value for k, value in expected.items()):
                raise VectorError("Milvus read-back mismatch")
            current.add(v["id"])
        elif v["generation"] < generation:
            old.add(owner)
    if current != identities.keys():
        raise VectorError("Milvus read-back mismatch")
    for owner in old:
        vectors.withdraw(domain, tenant, owner, before=owners[owner]["generation"])
    superseded = []
    with engine.begin() as conn:
        for item in ready:
            if outbox.complete(conn, item):
                counters["vector_owners"] += 1
                counters["vector_scopes"] += item["vector_count"]
            else:
                superseded.append(item)
    # A concurrent new edition supersedes only this generation. Its own
    # scopes must never be removed by the late writer.
    for item in superseded:
        vectors.withdraw(
            domain, tenant, item["entity_id"], generation=item["generation"]
        )
        counters["deferred"] += 1


def sync(engine, settings, limit=32):
    if (
        not settings.vector_index_enabled
        or not settings.elasticsearch_url
        or not settings.recommendation_es_prefix
    ):
        return {}
    with database_lock(engine, "milvus-publication") as acquired:
        if not acquired:
            return {"deferred": 1}
        with engine.connect() as conn:
            pending = outbox.pending(conn, database_now(conn), limit)
        counters = {
            "vector_owners": 0,
            "vector_scopes": 0,
            "failed": 0,
            "deferred": 0,
        }
        if not pending:
            return counters
        grouped = defaultdict(list)
        for row in pending:
            grouped[(row.domain, row.tenant_id)].append(row)
        with create_elasticsearch(settings) as client, VectorStore(settings) as vectors:
            store = SearchStore(client.options(request_timeout=60), settings)
            vectors.ensure()
            for (domain, tenant), items in grouped.items():
                for group in batched(items, 32):
                    try:
                        _deliver(
                            engine, store, vectors, domain, tenant, group, counters
                        )
                    except Exception as exc:  # noqa: BLE001 - retry the failed group independently
                        _reject(engine, group, exc, counters)
        logger.info(
            "Milvus delivery owners=%d scopes=%d failed=%d deferred=%d",
            counters["vector_owners"],
            counters["vector_scopes"],
            counters["failed"],
            counters["deferred"],
        )
        return counters
