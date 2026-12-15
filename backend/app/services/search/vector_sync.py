"""Reconcile Milvus with the visible ES edition, with or without Redis."""

import logging
from collections import Counter
from itertools import islice

from elasticsearch.helpers import scan

from app.common.util.database_util import database_lock
from app.core.search.connection import create_elasticsearch
from app.core.search.events import DOMAINS
from app.core.search.indices import SearchStore, document_id, owner_id
from app.core.vector import VectorError, VectorStore, prepare_row
from app.services.search.es_sync import _check_targets
from app.services.search.vector_inputs import vector_inputs

logger = logging.getLogger(__name__)


def _index(store, domain):
    return store.jobs if domain == "job" else store.talents


def indexed_owners(store, domain, tenant=0):
    """Include documents with zero scopes so revoked material is checked too."""
    for hit in scan(
        store.client,
        index=_index(store, domain),
        query={"query": {"term": {"tenant_id": tenant}}, "_source": False},
        allow_partial_search_results=False,
        size=500,
    ):
        yield owner_id(hit["_id"], tenant)


def documents(store, domain, owners, tenant=0, *, versions_only=False):
    ids = [document_id(i, tenant) for i in owners]
    fields = ["tenant_id", f"{domain}_id", "generation", "source_key", "vector_count"]
    response = store.client.mget(
        index=_index(store, domain),
        ids=ids,
        realtime=False,
        **({"source_includes": fields} if versions_only else {}),
    )
    docs = {}
    for key, hit in zip(ids, response["docs"], strict=True):
        # Never treat a partial read or shard error as a withdrawal.
        if hit.get("_id") != key or "error" in hit or "found" not in hit:
            raise VectorError("Incomplete ES vector source page")
        if not hit["found"]:
            continue
        owner = owner_id(key, tenant)
        doc = hit["_source"]
        if (
            doc.get("tenant_id") != tenant
            or doc.get(f"{domain}_id") != owner
            or not doc.get("generation")
            or not doc.get("source_key")
            or doc.get("vector_count", -1) < 0
        ):
            raise VectorError("Invalid ES vector source")
        docs[owner] = doc
    return docs


def expected_rows(settings, domain, docs):
    expected = {}
    for doc in docs.values():
        if doc["vector_count"] and not doc.get(
            "active" if domain == "talent" else "ready"
        ):
            raise VectorError("Ineligible semantic source")
        scopes = list(vector_inputs(domain, doc))
        if len(scopes) != doc["vector_count"]:
            raise VectorError("Incomplete semantic input")
        for scope in scopes:
            row = prepare_row(settings, domain, scope)
            if row["id"] in expected:
                raise VectorError("Duplicate scope identity")
            expected[row["id"]] = row
    return expected


def matches(expected, actual):
    return all(actual.get(key) == value for key, value in expected.items())


def _deliver(store, vectors, domain, owners, counters):
    docs = documents(store, domain, owners)
    expected = expected_rows(store.settings, domain, docs)
    actual = {r["id"]: r for r in vectors.query(domain, 0, owners)}
    different = {
        k for k, row in expected.items() if not matches(row, actual.get(k, {}))
    }
    extra = actual.keys() - expected.keys()
    if not different and not extra:
        return
    owner_key = f"{domain}_id"
    # Retire only observed generations. If a corrupt extra scope shares a
    # generation with a good scope, restore that entire owner in the same pass.
    retire = {(actual[k][owner_key], actual[k]["generation"]) for k in extra}
    rewrite = {
        owner for owner, gen in retire if docs.get(owner, {}).get("generation") == gen
    }
    batch = [
        row
        for k, row in expected.items()
        if k in different or row[owner_key] in rewrite
    ]
    affected = {owner for owner, _ in retire} | {row[owner_key] for row in batch}

    def guard():
        live = documents(store, domain, affected, versions_only=True)
        for owner in affected:
            for field in ("generation", "source_key", "vector_count"):
                if live.get(owner, {}).get(field) != docs.get(owner, {}).get(field):
                    raise VectorError("ES edition superseded during vector delivery")

    if rewrite:
        guard()
        for owner, generation in retire:
            if owner in rewrite and generation == docs[owner]["generation"]:
                vectors.withdraw(domain, 0, owner, generation=generation)
    if batch and vectors.upsert(domain, batch, guard=guard) != len(batch):
        raise VectorError("Milvus delivery incomplete")
    guard()
    for owner, generation in retire:
        if generation != docs.get(owner, {}).get("generation"):
            vectors.withdraw(domain, 0, owner, generation=generation)
    found = vectors.query(domain, 0, owners)
    if (
        len(found) != len(expected)
        or {r["id"] for r in found} != expected.keys()
        or any(not matches(expected[row["id"]], row) for row in found)
    ):
        raise VectorError("Milvus read-back mismatch")
    guard()
    counters["vector_owners"] += len(affected)
    counters["vector_scopes"] += len(batch)


def sync(engine, settings, limit=32, *, domain=None, owners=None, max_changes=None):
    if (
        not settings.vector_index_enabled
        or not settings.elasticsearch_url
        or not settings.recommendation_es_prefix
    ):
        return {}
    if owners is not None and domain not in DOMAINS:
        raise ValueError("Targeted vector delivery requires a domain")
    with database_lock(engine, "milvus-publication") as acquired:
        if not acquired:
            return {"deferred": 1}
        counters = Counter(vector_owners=0, vector_scopes=0, failed=0, deferred=0)
        with create_elasticsearch(settings) as client, VectorStore(settings) as vectors:
            store = SearchStore(client.options(request_timeout=60), settings)
            _check_targets(store.client, (store.jobs, store.talents))
            vectors.ensure()
            for kind in (domain,) if domain else DOMAINS:
                if owners is None:
                    # Scan BOTH stores. A hard deletion or lost stream must
                    # not leave Milvus-only owners behind indefinitely.
                    ids = vectors.owner_ids(kind, 0)
                    ids.update(indexed_owners(store, kind))
                else:
                    ids = set(owners)
                remaining = iter(sorted(ids))
                while True:
                    size = (
                        limit
                        if max_changes is None
                        else min(limit, max_changes - counters["vector_owners"])
                    )
                    if size <= 0:
                        return dict(counters)
                    page = list(islice(remaining, size))
                    if not page:
                        break
                    try:
                        _deliver(store, vectors, kind, page, counters)
                    except Exception as exc:  # noqa: BLE001 - isolate independent batches for retry
                        logger.warning(
                            "Milvus reconciliation failed (%s, %s)",
                            kind,
                            type(exc).__name__,
                        )
                        counters["failed"] += len(page)
        return dict(counters)
