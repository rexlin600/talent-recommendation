"""Reconcile Milvus with the visible ES edition, with or without Redis."""

import logging
from collections import Counter
from itertools import batched, islice

from elasticsearch.helpers import scan

from app.common.util.database_util import database_lock
from app.core.search.connection import create_elasticsearch
from app.core.search.events import DOMAINS
from app.core.search.indices import SearchStore, document_id, owner_id
from app.core.vector import VectorError, VectorStore, prepare_row
from app.core.vector.schema import SOURCE, source_key
from app.services.search.es_sync import _check_targets
from app.services.search.vector_inputs import vector_inputs

logger = logging.getLogger(__name__)


def _index(store, domain):
    return store.jobs if domain == "job" else store.talents


def indexed_owners(store, domain):
    """Include documents with zero scopes so revoked material is checked too."""
    for hit in scan(
        store.client,
        index=_index(store, domain),
        query={"query": {"match_all": {}}, "_source": False},
        allow_partial_search_results=False,
        size=500,
    ):
        yield owner_id(hit["_id"])


def documents(store, domain, owners, *, versions_only=False):
    ids = [document_id(i) for i in owners]
    fields = [f"{domain}_id", "generation", "source_key", "vector_count"]
    if domain == "talent":
        fields.extend(["active", "source_resume_ids"])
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
        owner = owner_id(key)
        doc = hit["_source"]
        if (
            doc.get(f"{domain}_id") != owner
            or not doc.get("generation")
            or not doc.get("source_key")
            or doc.get("vector_count", -1) < 0
        ):
            raise VectorError("Invalid ES vector source")
        docs[owner] = doc
    return docs


def source_owners(domain, docs):
    """ES owns the mapping from adopted resumes to people, including supplements."""
    if domain == "job":
        return {owner: owner for owner in docs}
    sources = {}
    for owner, doc in docs.items():
        if not doc.get("active"):
            continue
        for resume in doc.get("source_resume_ids", ()):
            if sources.setdefault(int(resume), owner) != owner:
                raise VectorError("Ambiguous resume ownership")
    return sources


def previous_resumes(settings, owners):
    """Capture sources before the stream worker replaces or removes a document."""
    with create_elasticsearch(settings) as client:
        store = SearchStore(client, settings)
        if not client.indices.exists_alias(name=store.talents):
            return set()
        docs = documents(store, "talent", owners, versions_only=True)
        return set(source_owners("talent", docs))


def expected_rows(settings, domain, docs):
    expected = {}
    seen = set()
    sources = source_owners(domain, docs)
    for owner, doc in docs.items():
        if doc["vector_count"] and not doc.get(
            "active" if domain == "talent" else "ready"
        ):
            raise VectorError("Ineligible semantic source")
        scopes = list(vector_inputs(domain, doc))
        if len(scopes) != doc["vector_count"]:
            raise VectorError("Incomplete semantic input")
        for scope in scopes:
            row = prepare_row(settings, domain, scope)
            if sources.get(row[SOURCE[domain]]) != owner:
                raise VectorError("Unbound vector source")
            origin = source_key(domain, row)
            if origin in seen:
                raise VectorError("Duplicate scope identity")
            seen.add(origin)
            expected[row["id"]] = row
    return expected


def matches(expected, actual):
    return all(
        key in actual and actual[key] == value for key, value in expected.items()
    )


def _deliver(store, vectors, domain, owners, counters):
    docs = documents(store, domain, owners)
    expected = expected_rows(store.settings, domain, docs)
    sources = source_owners(domain, docs)
    if domain == "job":
        sources.update({owner: owner for owner in owners})
    actual = {r["id"]: r for r in vectors.query(domain, sources)}
    batch = [row for k, row in expected.items() if not matches(row, actual.get(k, {}))]
    extra = actual.keys() - expected.keys()
    if not batch and not extra:
        return sources
    affected = {sources[row[SOURCE[domain]]] for row in batch}
    affected.update(sources[actual[k][SOURCE[domain]]] for k in extra)

    def guard():
        live = documents(store, domain, affected, versions_only=True)
        for owner in affected:
            for field in ("generation", "source_key", "vector_count"):
                if live.get(owner, {}).get(field) != docs.get(owner, {}).get(field):
                    raise VectorError("ES edition superseded during vector delivery")

    if batch and vectors.upsert(domain, batch, guard=guard) != len(batch):
        raise VectorError("Milvus delivery incomplete")
    guard()
    if extra:
        vectors.withdraw(domain, extra)
    found = vectors.query(domain, sources)
    if (
        len(found) != len(expected)
        or {r["id"] for r in found} != expected.keys()
        or any(not matches(expected[row["id"]], row) for row in found)
    ):
        raise VectorError("Milvus read-back mismatch")
    guard()
    counters["vector_owners"] += len(affected)
    counters["vector_scopes"] += len(batch)
    return sources


def _retire_orphans(store, vectors, resumes, counters, limit, max_changes):
    # An unlinked resume may have moved to another person since the scan.
    for batch in batched(sorted(resumes), limit):
        if max_changes is not None:
            remaining = max_changes - counters["vector_owners"]
            if remaining <= 0:
                break
            batch = batch[:remaining]
        query = {
            "bool": {
                "filter": [
                    {"term": {"active": True}},
                    {"terms": {"source_resume_ids": list(batch)}},
                ]
            }
        }
        current = store.client.search(
            index=store.talents,
            query=query,
            source_includes=["source_resume_ids"],
            size=len(batch),
            track_total_hits=True,
            allow_partial_search_results=False,
        )
        if (
            current.get("timed_out")
            or current["_shards"]["failed"]
            or current["hits"]["total"]["relation"] != "eq"
            or current["hits"]["total"]["value"] != len(current["hits"]["hits"])
        ):
            raise VectorError("Incomplete ES resume ownership check")
        unowned = set(batch)
        for hit in current["hits"]["hits"]:
            unowned.difference_update(map(int, hit["_source"]["source_resume_ids"]))
        rows = vectors.query("talent", unowned, output_fields=["id", "resume_id"])
        if rows:
            vectors.withdraw("talent", [row["id"] for row in rows])
            if vectors.query("talent", unowned, output_fields=["id"]):
                raise VectorError("Orphan vector withdrawal incomplete")
            counters["vector_owners"] += len({row["resume_id"] for row in rows})


def sync(
    engine,
    settings,
    limit=32,
    *,
    domain=None,
    owners=None,
    max_changes=None,
    previous_resume_ids=(),
    reuse_only_from=None,
):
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
        with (
            create_elasticsearch(settings) as client,
            VectorStore(settings, reuse_only_from=reuse_only_from) as vectors,
        ):
            store = SearchStore(client.options(request_timeout=60), settings)
            _check_targets(store.client, (store.jobs, store.talents))
            vectors.ensure()
            from app.services.recommendation import progress

            before = progress.latest(store) if domain != "job" else None
            for kind in (domain,) if domain else DOMAINS:
                unmatched = set(previous_resume_ids)
                if owners is None:
                    ids = set(indexed_owners(store, kind))
                    if kind == "job":
                        ids.update(vectors.source_ids(kind))
                    else:
                        unmatched = vectors.source_ids(kind)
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
                        sources = _deliver(store, vectors, kind, page, counters)
                        unmatched.difference_update(sources)
                    except Exception as exc:  # noqa: BLE001 - isolate independent batches for retry
                        logger.warning(
                            "Milvus reconciliation failed (%s, %s)",
                            kind,
                            type(exc).__name__,
                        )
                        counters["failed"] += len(page)
                if kind == "talent" and unmatched and not counters["failed"]:
                    _retire_orphans(
                        store, vectors, unmatched, counters, limit, max_changes
                    )
            if (
                before
                and not counters["failed"]
                and not counters["deferred"]
                and max_changes is None
            ):
                progress.delivered(store, before, owners)
        return dict(counters)
