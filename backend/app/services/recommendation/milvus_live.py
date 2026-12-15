"""Online, read-only Milvus recall using the same whole scopes as ES."""

import logging
import os
from collections import defaultdict
from concurrent.futures import Future, ThreadPoolExecutor, wait
from contextlib import suppress
from hashlib import sha256
from math import isfinite
from threading import Lock
from time import perf_counter

from app.core.vector import VectorError, VectorStore, field_names, vector_id
from app.services.recommendation import latency

logger = logging.getLogger(__name__)

_FIRST = 100
# The query passage is only needed for an optional, local text verifier. Never
# fetch the candidate text or source JSON again for each nearest neighbour.
_JOB_FIELDS = field_names("job")
_TALENT_FIELDS = [k for k in field_names("talent") if k != "embedding_text"]

_LOCK = Lock()
_RESOURCES = {}


def _resources(settings):
    key = (os.getpid(), id(settings))
    with _LOCK:
        if key not in _RESOURCES:
            _RESOURCES[key] = (
                VectorStore(settings),
                ThreadPoolExecutor(
                    max_workers=settings.recommendation_vector_workers,
                    thread_name_prefix="milvus-recall",
                ),
            )
        return _RESOURCES[key]


def close(settings):
    with _LOCK:
        resources = _RESOURCES.pop((os.getpid(), id(settings)), None)
    if resources:
        store, pool = resources
        pool.shutdown(wait=True, cancel_futures=True)
        store.close()


def preconnect(settings):
    if settings.recommendation_vector_enabled:
        with suppress(VectorError, RuntimeError, OSError):
            store, pool = _resources(settings)
            pool.submit(getattr, store, "client")


def _valid(row, settings, tenant, domain):
    owner = row.get(f"{domain}_id")
    scope = row.get("scope_id")
    return (
        row.get("tenant_id") == tenant
        and owner is not None
        and bool(scope)
        and row.get("model_version") == settings.dashscope_embedding_model
        and row.get("embedding_version") == settings.vector_embedding_version
        and row.get("id") == vector_id(domain, tenant, owner, scope)
        and len(row.get("input_hash") or "") == 64
    )


def _job_current(row, doc, settings):
    text = row.get("embedding_text")
    return (
        doc.get("ready") is True
        and doc.get("input_state") == "eligible"
        and _valid(row, settings, doc["tenant_id"], "job")
        and row.get("scope_id") == f"job/{doc['job_id']}"
        and isinstance(text, str)
        and bool(text)
        and row["input_hash"] == sha256(text.encode()).hexdigest()
        and all(
            row.get(k) is not None and row[k] == doc.get(k)
            for k in (
                "job_id",
                "facts_token",
                "portrait_token",
                "scope_id",
                "input_hash",
                "generation",
            )
        )
    )


def current_hit(row, person):
    """The exact scope must still be eligible on the active ES snapshot."""
    return (
        person.get("active") is True
        and all(
            row.get(key) is not None and row[key] == person.get(key)
            for key in ("tenant_id", "talent_id", "profile_version", "generation")
        )
        and any(
            unit.get("scope_id") == row["scope_id"]
            and unit.get("kind") == row["scope_type"]
            and unit.get("input_state") == "eligible"
            and unit.get("input_hash") == row["input_hash"]
            for unit in person.get("experiences", ())
        )
    )


def receipts(rows):
    """Retain all verified scopes without text. Old receipt IDs now identify stable rows."""
    by_owner = defaultdict(dict)
    for row in rows:
        pair = {
            k: row[k]
            for k in (
                "job_segment_id",
                "scope_id",
                "job_scope_id",
                "job_input_hash",
                "job_generation",
                "input_hash",
                "generation",
                "scope_type",
                "rank",
                "score",
            )
        }
        pair.update(talent_segment_id=row["id"], vector_type=row["scope_type"])
        by_owner[row["talent_id"]].setdefault(row["scope_id"], pair)
    return {owner: list(items.values()) for owner, items in by_owner.items()}


class Batch:
    """Use one deadline across the job read, batched searches and optional expansion."""

    def __init__(self, settings, doc):
        self.start = self.finished = perf_counter()
        self._timing = Lock()
        self.deadline = self.start + settings.recommendation_vector_timeout_ms / 1000
        self.max_depth = settings.recommendation_vector_max_depth
        self.settings = settings
        self.tenant = doc["tenant_id"]
        try:
            self.store, self.pool = _resources(settings)
            self.pending = latency.submit(
                self.pool,
                0,
                "job",
                doc["vector_count"],
                "query",
                self._timed,
                self._dispatch,
                doc,
            )
        except (VectorError, RuntimeError, OSError) as exc:
            self.pending = Future()
            self.pending.set_exception(exc)

    def _timed(self, operation, *args):
        try:
            return operation(*args)
        finally:
            with self._timing:
                self.finished = perf_counter()

    @property
    def elapsed_ms(self):
        # A slower ES query can defer collection of already completed results.
        return 1000 * (min(self.finished, self.deadline) - self.start)

    def _timeout(self):
        remaining = self.deadline - perf_counter()
        if remaining <= 0:
            raise TimeoutError
        return remaining

    def _dispatch(self, doc):
        rows = self.store.query(
            "job",
            self.tenant,
            [doc["job_id"]],
            generation=doc["generation"],
            include_embedding=True,
            expected_count=doc["vector_count"],
            output_fields=_JOB_FIELDS,
            timeout=self._timeout(),
        )
        self._timeout()
        if (
            len(rows) != 1
            or doc["vector_count"] != 1
            or not _job_current(rows[0], doc, self.settings)
        ):
            return {}, 0
        return self._submit(rows[0], min(self.max_depth, _FIRST)), 1

    def _submit(self, source, limit):
        task = latency.submit(
            self.pool,
            0,
            "experience",
            limit,
            "first" if limit <= _FIRST else "expand",
            self._timed,
            self._search,
            source,
            limit,
        )
        return {task: 1}

    def _search(self, source, limit):
        # Work and project scopes compete together. Retain evidence before
        # owner aggregation and expand a full result within the original deadline.
        (hits,) = self.store.search(
            "talent",
            self.tenant,
            [source["embedding"]],
            limit=limit,
            output_fields=_TALENT_FIELDS,
            timeout=self._timeout(),
        )
        rows = [
            hit
            | {
                "job_segment_id": source["id"],
                "job_scope_id": source["scope_id"],
                "job_generation": source["generation"],
                "job_input_hash": source["input_hash"],
                "segment_id": hit["id"],
                "query_text": source["embedding_text"],
                "query_type": hit["scope_type"],
            }
            for hit in hits
            if hit.get("scope_type") in ("work", "project")
            and _valid(hit, self.settings, self.tenant, "talent")
            and isfinite(hit["score"])
        ]
        expand = len(hits) == limit and limit < self.max_depth
        return {source["id"]: rows}, self._submit(
            source, self.max_depth
        ) if expand else {}

    def _read(self, tasks):
        done, pending = wait(tasks, timeout=max(0, self.deadline - perf_counter()))
        for future in pending:
            future.cancel()
        result, expanded = {}, {}
        timeout = bool(pending)
        for future in tasks:
            if future not in done or future.cancelled():
                continue
            error = future.exception()
            if error is None:
                matches, followups = future.result()
                result.update(matches)
                expanded.update(followups)
            elif isinstance(error, TimeoutError):
                timeout = True
        return result, timeout, expanded

    def collect(self, counts, doc):
        expected = doc["vector_count"]
        if counts is not None:
            counts.vector_queries = expected
            counts.vector_status = "unavailable"
        try:
            tasks, valid = self.pending.result(
                timeout=max(0, self.deadline - perf_counter())
            )
        except (
            TimeoutError,
            VectorError,
            RuntimeError,
            ValueError,
            TypeError,
            KeyError,
            OSError,
        ) as exc:
            logger.warning(
                "Milvus unavailable, continuing ES recall exception=%s",
                type(exc).__name__,
            )
            self.pending.cancel()
            self.finished = perf_counter()
            if counts is not None:
                counts.vector_stop = (
                    "deadline" if isinstance(exc, TimeoutError) else "partial"
                )
            return []
        found, expired, expansions = self._read(tasks)
        partial = valid != expected or len(found) < valid
        if expansions:
            deeper, late, _ = self._read(expansions)
            expired |= late
            planned = sum(expansions.values())
            partial |= len(deeper) < planned
            found.update(deeper)
            if counts is not None:
                counts.vector_expansions = planned
        if expired:
            self.finished = perf_counter()
        if counts is not None:
            counts.vector_succeeded = len(found)
            if found:
                counts.vector_status = (
                    "partial"
                    if partial or expired
                    else ("ok" if any(found.values()) else "empty")
                )
            counts.vector_stop = (
                "deadline"
                if expired
                else "partial"
                if partial
                else "depth"
                if any(len(h) == self.max_depth for h in found.values())
                else "stable"
                if any(len(h) == _FIRST for h in found.values())
                else "exhausted"
            )
        return list(found.values())


def begin(settings, doc):
    return Batch(settings, doc)
