"""Embed only previously unseen text, keeping query and document models separate."""

import json
from array import array
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from itertools import batched

import httpx

from app.cli.bailian_cli import BailianClient

from .schema import Domain, VectorError
from .store import _validate_vector

# Bound this working set to 2 MiB of FLOAT_VECTOR data per publisher at 1024
# dimensions. Keep neither source text nor identity/provenance in the cache.
_CACHE_ENTRIES = 512
_BATCH = 256
_CANDIDATES = 4096


def _encode(settings, domain, texts):
    """Respect the provider's ten-input limit and the order of each response."""
    mode = "query" if domain == "job" else "document"
    with httpx.Client(
        timeout=settings.dashscope_timeout_seconds, trust_env=False
    ) as http:
        model = BailianClient(settings, http)

        def encode(batch):
            return model.embed_many(list(batch), text_type=mode, domain=domain)

        batches = batched(texts, 10)
        with ThreadPoolExecutor(max_workers=4) as workers:
            for vectors in workers.map(encode, batches):
                yield from vectors


def _published(store, domain, scope, hashes):
    """Scan only identities, then fetch at most one validated payload per digest."""
    expression = f"{scope} and input_hash in {json.dumps(hashes)}"
    fields = ["id", "input_hash"]
    candidates = store.client.query(
        store.collections[domain],
        filter=expression,
        output_fields=fields,
        limit=_CANDIDATES,
        consistency_level="Strong",
        timeout=store.timeout,
    )
    selected = {row["input_hash"]: row["id"] for row in candidates}
    if len(candidates) == _CANDIDATES and len(selected) < len(hashes):
        # A common phrase can fill an entire page. Never assume terms absent
        # until a complete scan has ruled out a reusable published embedding.
        for row in store._rows(domain, expression, fields):
            selected.setdefault(row["input_hash"], row["id"])
            if len(selected) == len(hashes):
                break
    if not selected:
        return
    rows = store.client.query(
        store.collections[domain],
        filter=f"{scope} and id in {json.dumps(list(selected.values()))}",
        output_fields=["id", "input_hash", "embedding_text", "embedding"],
        consistency_level="Strong",
        timeout=store.timeout,
    )
    for row in rows:
        digest = sha256(row["embedding_text"].encode()).hexdigest()
        if digest != row["input_hash"] or selected.pop(digest, None) != row["id"]:
            raise VectorError("Milvus embedding provenance mismatch")
        yield digest, row["embedding"]
    if selected:
        # A concurrent change must not be mistaken for a provider cache miss.
        raise VectorError("Milvus embedding changed during lookup")


def _remember(store, key, vector):
    _validate_vector(vector, store.dimension)
    compact = array("f", vector)
    with store._lock:
        cache = store._embedding_cache
        cache[key] = compact
        cache.move_to_end(key)
        if len(cache) > _CACHE_ENTRIES:
            cache.popitem(last=False)


def attach_embeddings(store, domain: Domain, rows):
    """Reuse only an exact input and model, preserving each row's own evidence."""
    by_tenant = defaultdict(list)
    for row in rows:
        by_tenant[row["tenant_id"]].append(row)
    for tenant, scopes in by_tenant.items():
        texts = {r["input_hash"]: r["embedding_text"] for r in scopes}
        # The server filter includes tenant, model and embedding version.
        scope = store._current(tenant)
        prefix = domain, scope, store.dimension
        cached = {}
        with store._lock:
            cache = store._embedding_cache
            for key in texts:
                if (prefix, key) in cache:
                    cached[key] = cache[prefix, key].tolist()
                    cache.move_to_end((prefix, key))
        for hashes in batched((k for k in texts if k not in cached), _BATCH):
            for key, vector in _published(store, domain, scope, hashes):
                _remember(store, (prefix, key), vector)
                cached[key] = vector
        missing = [key for key in texts if key not in cached]
        if missing:
            vectors = _encode(store.settings, domain, [texts[key] for key in missing])
            for key, vector in zip(missing, vectors, strict=True):
                _remember(store, (prefix, key), vector)
                cached[key] = vector
        for row in scopes:
            row["embedding"] = cached[row["input_hash"]]
