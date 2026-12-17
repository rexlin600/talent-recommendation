"""Online, read-only Milvus recall using the same whole scopes as ES."""

import logging
import os
from concurrent.futures import Future, ThreadPoolExecutor, wait
from contextlib import suppress
from datetime import datetime
from hashlib import sha256
from math import isfinite
from threading import Lock
from time import perf_counter

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.common.util.work_duration import possible_work_months
from app.core.vector import VectorError, VectorStore, field_names, vector_id
from app.core.vector.schema import AUXILIARY_FIELDS
from app.services.recommendation import latency
from app.services.search.vector_inputs import job_conditions, talent_conditions

logger = logging.getLogger(__name__)

_FIRST = 100
# The query passage is only needed for an optional, local text verifier. Never
# fetch the candidate text or source JSON again for each nearest neighbour.
_JOB_FIELDS = [k for k in field_names("job") if k not in AUXILIARY_FIELDS]
_TALENT_FIELDS = [
    k for k in field_names("talent") if k not in {"content", *AUXILIARY_FIELDS}
]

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


def _job_current(row, doc, settings, conditions):
    text = row.get("content")
    return (
        doc.get("ready") is True
        and doc.get("input_state") == "eligible"
        and row.get("job_id") == doc["job_id"]
        and doc.get("scope_id") == f"job/{doc['job_id']}"
        and isinstance(text, str)
        and bool(text)
        and doc.get("input_hash") == sha256(text.encode()).hexdigest()
        and row.get("id") == vector_id(settings, "job", row, doc["input_hash"])
        and all(k in row and row[k] == value for k, value in conditions.items())
    )


def current_hit(settings, row, person):
    """Bind a neighbor to its current adopted ES experience before giving it a vote."""
    if (
        not person.get("active")
        or row["resume_id"] not in person.get("source_resume_ids", ())
        or any(
            k not in row or row[k] != v for k, v in talent_conditions(person).items()
        )
    ):
        return None
    scope = f"{row['resume_id']}/resume_{row['scope_type']}_experience/{row['experience_id']}"
    for unit in person.get("experiences", ()):
        if (
            unit.get("scope_id") == scope
            and unit.get("kind") == row["scope_type"]
            and unit.get("input_state") == "eligible"
            and unit.get("input_hash")
            and row["id"] == vector_id(settings, "talent", row, unit["input_hash"])
        ):
            return row | {
                "scope_id": scope,
                "input_hash": unit["input_hash"],
                "generation": person["generation"],
            }
    return None


def receipt(row):
    """Persist the ES witnesses and nearest-neighbor rank, without source text."""
    return {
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
    } | {"talent_segment_id": row["id"], "vector_type": row["scope_type"]}


class Batch:
    """Use one deadline across the job read, batched searches and optional expansion."""

    def __init__(self, settings, doc, as_of):
        self.start = self.finished = perf_counter()
        self._timing = Lock()
        self.deadline = self.start + settings.recommendation_vector_timeout_ms / 1000
        self.max_depth = settings.recommendation_vector_max_depth
        self.settings = settings
        self.as_of = as_of or datetime.now(DATABASE_TIME_ZONE).date()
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
            [doc["job_id"]],
            include_embedding=True,
            expected_count=doc["vector_count"],
            output_fields=_JOB_FIELDS,
            timeout=self._timeout(),
        )
        self._timeout()
        conditions = job_conditions(doc)
        if (
            len(rows) != 1
            or doc["vector_count"] != 1
            or not _job_current(rows[0], doc, self.settings, conditions)
        ):
            return {}, 0
        source = rows[0] | {
            "conditions": conditions,
            "job_scope_id": doc["scope_id"],
            "job_generation": doc["generation"],
            "job_input_hash": doc["input_hash"],
        }
        return self._submit(source, min(self.max_depth, _FIRST)), 1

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
            [source["embedding"]],
            limit=limit,
            conditions=source["conditions"],
            as_of=self.as_of,
            output_fields=_TALENT_FIELDS,
            timeout=self._timeout(),
        )
        minimum = source["conditions"].get("min_work_months")
        rows = [
            hit
            | {
                "job_segment_id": source["id"],
                "job_scope_id": source["job_scope_id"],
                "job_generation": source["job_generation"],
                "job_input_hash": source["job_input_hash"],
                "segment_id": hit["id"],
                "query_text": source["content"],
                "query_type": hit["scope_type"],
            }
            for hit in hits
            if hit.get("scope_type") in ("work", "project")
            and type(hit.get("resume_id")) is int
            and type(hit.get("experience_id")) is int
            and isinstance(hit.get("id"), str)
            and isfinite(hit["score"])
            and (
                minimum is None
                or hit.get("work_months") is None
                or possible_work_months(
                    hit["work_months"], hit.get("ongoing_confirmed_ym"), self.as_of
                )
                >= minimum
            )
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


def begin(settings, doc, *, as_of=None):
    return Batch(settings, doc, as_of)
