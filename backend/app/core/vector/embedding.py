"""Embed only previously unseen text, keeping query and document models separate."""

import json
from array import array
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from itertools import batched

import httpx

from app.cli.bailian_cli import BailianClient

from .schema import KEY_PART_LENGTH, SOURCE, Domain, VectorError, vector_id
from .store import _validate_vector

# Bound this working set to 2 MiB of FLOAT_VECTOR data per publisher at 1024
# dimensions. Keep neither source text nor identity/provenance in the cache.
_CACHE_ENTRIES = 512
_BATCH = 256
_CANDIDATES = 4096


def _encode(settings, domain, texts):
    """Respect the provider's ten-input limit and the order of each response."""
    if getattr(settings, "vector_local_bge_dir", None) is not None:
        from .local_bge import encode

        yield from encode(settings, domain, texts)
        return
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


def _published(store, domain, keys, texts):
    """Resolve one reusable vector per input without sending source text in filters."""
    expression = " or ".join(f'id like "{key}%"' for key in keys)
    candidates = store.client.query(
        store.collections[domain],
        filter=expression,
        output_fields=["id"],
        limit=_CANDIDATES,
        consistency_level="Strong",
        timeout=store.timeout,
    )
    selected = {row["id"][:KEY_PART_LENGTH]: row["id"] for row in candidates}
    if len(candidates) == _CANDIDATES and len(selected) < len(keys):
        for row in store._rows(domain, expression, ["id"]):
            selected.setdefault(row["id"][:KEY_PART_LENGTH], row["id"])
            if len(selected) == len(keys):
                break
    if not selected:
        return
    fields = ["id", SOURCE[domain], "content", "embedding"]
    if domain == "talent":
        fields.extend(["scope_type", "experience_id"])
    rows = store.client.query(
        store.collections[domain],
        filter=f"id in {json.dumps(list(selected.values()))}",
        output_fields=fields,
        consistency_level="Strong",
        timeout=store.timeout,
    )
    for row in rows:
        key = row["id"][:KEY_PART_LENGTH]
        digest = sha256(row["content"].encode()).hexdigest()
        if (
            row["content"] != texts.get(key)
            or vector_id(store.settings, domain, row, digest) != row["id"]
            or selected.pop(key, None) != row["id"]
        ):
            raise VectorError("Milvus embedding provenance mismatch")
        yield key, row["embedding"]
    if selected:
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
    texts = {r["id"][:KEY_PART_LENGTH]: r["content"] for r in rows}
    prefix = domain, store.dimension
    cached = {}
    with store._lock:
        cache = store._embedding_cache
        for key in texts:
            if (prefix, key) in cache:
                cached[key] = cache[prefix, key].tolist()
                cache.move_to_end((prefix, key))
    for source in (store, store.embedding_source):
        if source is None:
            continue
        for hashes in batched((k for k in texts if k not in cached), _BATCH):
            for key, vector in _published(source, domain, hashes, texts):
                _remember(store, (prefix, key), vector)
                cached[key] = vector
    missing = [key for key in texts if key not in cached]
    if missing:
        if store.embedding_source is not None:
            raise VectorError(
                "No verified embedding for one or more inputs in reuse-only mode"
            )
        vectors = _encode(store.settings, domain, [texts[key] for key in missing])
        for key, vector in zip(missing, vectors, strict=True):
            _remember(store, (prefix, key), vector)
            cached[key] = vector
    for row in rows:
        row["embedding"] = cached[row["id"][:KEY_PART_LENGTH]]
