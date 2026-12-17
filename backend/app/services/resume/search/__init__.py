"""Refresh the résumé management index without using recommendation eligibility."""

import logging
from itertools import batched

from elasticsearch import ApiError, TransportError
from elasticsearch.helpers import scan

from app.common.util.database_util import database_lock
from app.common.util.value_util import fingerprint
from app.core.search.connection import create_elasticsearch
from app.core.search.indices import (
    SearchStore,
    _new_index,
    _publish_aliases,
    _refresh,
    _write,
    owner_id,
    rebuild_names,
)

from .mapping import RESUME_MAPPING
from .source import documents, headers


def _published(client, alias, *, audit):
    indices = client.indices.get_alias(name=alias)
    if (
        len(indices) != 1
        or next(iter(indices.values()))["aliases"][alias].get("is_write_index") is False
    ):
        raise RuntimeError("Expected a single writable résumé alias")
    _refresh(client, alias)
    fields = True if audit else ["source_key", "source_hash"]
    versions = {}
    for hit in scan(client, index=alias, query={"_source": fields}, size=250):
        data = hit["_source"]
        digest = data.pop("source_hash", None)
        if audit and digest != fingerprint(data):
            digest = None
        versions[owner_id(hit["_id"])] = data.get("source_key"), digest
    return versions


def _sync(engine, store, *, rebuild, limit):
    alias, client, settings = store.resumes, store.client, store.settings
    rebuild = rebuild or not client.indices.exists_alias(name=alias)
    if not rebuild:
        return _project(engine, store, alias, limit=limit)
    (target,) = rebuild_names(client, alias)
    _new_index(client, target, RESUME_MAPPING, settings.recommendation_es_shards)
    try:
        return _project(engine, store, target, limit=None)
    except Exception:
        # A lost response from update_aliases is ambiguous. Delete only the
        # private target we created and only when ES confirms it is unused.
        try:
            aliases = client.indices.get_alias(index=target)
            if aliases.get(target, {}).get("aliases") == {}:
                client.indices.delete(index=target)
        except (ApiError, TransportError):
            logging.getLogger(__name__).warning(
                "Résumé rebuild cleanup deferred for %s", target
            )
        raise


def _project(engine, store, target, *, limit):
    alias, client = store.resumes, store.client
    settings = store.settings
    size = settings.recommendation_es_batch_size
    rebuild = target != alias
    published = {} if rebuild else _published(client, alias, audit=limit is None)
    with engine.connect() as conn:
        current = headers(conn)
    # Withdrawals take priority and are never truncated by the update budget.
    removed = sorted(published.keys() - current.keys())
    if removed:
        _write(client, alias, {}, removed)
        _refresh(client, alias)
    candidates = list(current)
    if not rebuild and limit is not None:
        candidates = [
            key
            for key, doc in current.items()
            if key not in published
            or published[key][0] != doc["source_key"]
            or not published[key][1]
        ][:limit]
    count = deferred = 0
    for batch in batched(candidates, size):
        with engine.connect() as conn:
            rows = headers(conn, batch)
            docs = documents(conn, rows, settings)
        if not rebuild:
            # A second read catches a concurrent invalidation, edit or rebind.
            with engine.connect() as conn:
                live = headers(conn, batch)
            withdrawn = [key for key in batch if key not in live and key in published]
            if withdrawn:
                _write(client, alias, {}, withdrawn)
                removed.extend(withdrawn)
            for key in tuple(docs):
                if rows[key] != live.get(key):
                    deferred += 1
                    del docs[key]
                elif published.get(key) == (
                    docs[key]["source_key"],
                    docs[key]["source_hash"],
                ):
                    del docs[key]
        elif rows != {key: current[key] for key in batch}:
            raise RuntimeError("Résumé editions changed during rebuild")
        if docs:
            _write(client, target, docs, require_alias=not rebuild)
            count += len(docs)
    if rebuild or count or removed:
        _refresh(client, target)
    if rebuild:
        result = client.count(index=target)
        if result["count"] != len(current) or result["_shards"]["failed"]:
            raise RuntimeError("Incomplete résumé rebuild, retaining previous alias")
        with engine.connect() as conn:
            latest = headers(conn)
        if any(latest.get(key) != row for key, row in current.items()):
            raise RuntimeError("Résumé roster changed during rebuild")
        # Newly confirmed documents have no old evidence to withdraw.
        # Leave them to the next increment so continuous intake cannot starve a rebuild.
        deferred += len(latest) - len(current)
        _publish_aliases(client, {alias: target})
    return {
        "es_resumes": count,
        "es_resume_withdrawn": len(removed),
        "es_resume_deferred": deferred,
    }


def sync(engine, settings, *, rebuild=False, limit=None):
    """Bounded incremental refresh with a full source audit when limit is omitted."""
    if not settings.elasticsearch_url or not settings.recommendation_es_prefix:
        return {}
    with database_lock(engine, "es-resume") as acquired:
        if not acquired:
            raise RuntimeError("Résumé index publication is already running")
        with create_elasticsearch(settings) as client:
            store = SearchStore(client.options(request_timeout=60), settings)
            return _sync(engine, store, rebuild=rebuild, limit=limit)
