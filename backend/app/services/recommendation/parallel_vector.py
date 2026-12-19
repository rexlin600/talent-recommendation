"""D2. Read-only whole job and temporary query searches, no vector upserts."""

from array import array
from concurrent.futures import wait
from math import isfinite
from threading import BoundedSemaphore
from time import perf_counter

from elasticsearch import ApiError, TransportError
from redis.exceptions import RedisError

from app.core.redis.connection import create_redis
from app.core.vector import VectorError, embedding
from app.core.vector.schema import embedding_model
from app.core.vector.store import _validate_vector
from app.exception.errors import MissingSetting
from app.services.recommendation import milvus_live, run_cache
from app.services.recommendation.plan import BUDGET, VERSION, digest
from app.services.search.vector_inputs import job_conditions


def _remaining(deadline):
    seconds = deadline - perf_counter()
    if seconds <= 0:
        raise TimeoutError
    return seconds


def _temporary(settings, scope, sentence, deadline, encode):
    """Cache only an embedding, keyed by grant and model space. No condition text in Redis."""
    dimension = settings.dashscope_embedding_dimension
    key = (
        settings.recommendation_es_prefix
        + ":d2:"
        + digest(
            [
                VERSION,
                scope,
                "query",
                "experience-1",
                sentence,
                embedding_model(settings),
                dimension,
                settings.vector_embedding_version,
                settings.milvus_database,
                settings.milvus_talent_collection,
            ]
        )
    )
    try:
        with create_redis(settings, timeout=min(0.4, _remaining(deadline))) as redis:
            if raw := redis.get(key):
                vector = array("f", raw).tolist()
                _validate_vector(vector, dimension)
                return vector
    except (RedisError, MissingSetting, VectorError, ValueError):
        pass
    cfg = settings.model_copy(
        update={
            "dashscope_timeout_seconds": min(
                _remaining(deadline), settings.dashscope_timeout_seconds
            )
        }
    )
    (vector,) = encode(cfg, "job", [sentence])
    _validate_vector(vector, dimension)
    try:
        with create_redis(settings, timeout=min(0.4, _remaining(deadline))) as redis:
            redis.set(key, array("f", vector).tobytes(), ex=1800)
    except (RedisError, MissingSetting):
        pass
    return vector


def _search(store, doc, q, scope, vector_store, conditions, deadline, encode):
    cfg = store.settings
    if q.semantic:
        vector = _temporary(cfg, scope, q.semantic, deadline, encode)
    else:
        rows = vector_store.query(
            "job",
            [doc["job_id"]],
            include_embedding=True,
            expected_count=1,
            output_fields=milvus_live._JOB_FIELDS,
            timeout=_remaining(deadline),
        )
        if len(rows) != 1 or not milvus_live._job_current(
            rows[0], doc, cfg, conditions
        ):
            raise VectorError("Stale job vector")
        vector = rows[0]["embedding"]
    return _segments(
        store,
        vector_store,
        vector,
        conditions,
        deadline,
        min(cfg.recommendation_vector_max_depth, q.limit + 1),
    ), vector


_SEARCH_SLOTS = BoundedSemaphore(2)


def _segments(store, vector_store, vector, conditions, deadline, depth):
    if not _SEARCH_SLOTS.acquire(timeout=_remaining(deadline)):
        raise TimeoutError
    try:
        with run_cache.capacity(
            store,
            "d2:",
            range(2),
            wait_seconds=_remaining(deadline),
            lease_seconds=5 + BUDGET["timeout_ms"] / 1000,
        ):
            return _nearest(store, vector_store, vector, conditions, deadline, depth)
    finally:
        _SEARCH_SLOTS.release()


def _nearest(store, vector_store, vector, conditions, deadline, depth):
    _remaining(deadline)
    (hits,) = vector_store.search(
        "talent",
        [vector],
        limit=depth,
        conditions=conditions,
        as_of=store.today,
        output_fields=milvus_live._TALENT_FIELDS,
        timeout=min(_remaining(deadline), BUDGET["timeout_ms"] / 1000),
    )
    return (
        [
            row
            for row in hits
            if row.get("scope_type") in ("work", "project")
            and type(row.get("resume_id")) is int
            and type(row.get("experience_id")) is int
            and isfinite(row["score"])
            and isinstance(row.get("id"), str)
        ],
        len(hits),
        len(hits) == depth,
    )


class Batch:
    """Start all D2 calls before ES. A missing whole job never cancels a temporary query."""

    def __init__(self, store, doc, queries, scope, *, encode=None):
        self.started = perf_counter()
        self.deadline = (
            self.started + store.settings.recommendation_query_timeout_ms / 1000
        )
        self.pending = {}
        self.store = store
        self.requests = [q for q in queries if q.route == "D2" and q.status == "ready"]
        if not self.requests:
            return
        if not store.settings.recommendation_vector_enabled:
            for q in self.requests:
                q.skip("未启用 Milvus 语义召回")
            return
        conditions = self.conditions = job_conditions(doc)
        try:
            vectors, pool = milvus_live._resources(store.settings)
            self.vectors, self.pool = vectors, pool
            for q in self.requests:
                task = pool.submit(
                    _search,
                    store,
                    doc,
                    q,
                    scope,
                    vectors,
                    conditions,
                    self.deadline,
                    encode or embedding._encode,
                )
                self.pending[task] = q
        except (VectorError, RuntimeError, OSError, MissingSetting):
            for task in self.pending:
                task.cancel()
            self.pending.clear()
            for q in self.requests:
                q.fail("Milvus 连接不可用")

    def _read(self, pending, lookup, *, deeper=False):
        done, late = wait(list(pending), timeout=max(0, self.deadline - perf_counter()))
        for task in late:
            task.cancel()
            pending[task].fail("经历语义检索超时")
        batches = {}
        ids = set()
        for task in done:
            q = pending[task]
            try:
                if deeper:
                    result = task.result()
                else:
                    result, self.inputs[q.query_id] = task.result()
                rows, depth, more = result
                q.depth = max(depth, q.depth)
                q.unbound = depth - len(rows)
                self.more[q.query_id] = more
                batches[q.query_id] = rows
                ids.update(
                    r["resume_id"] for r in rows if r["resume_id"] not in self.by_resume
                )
                if rows:
                    self.tail[q.query_id] = float(rows[-1]["score"])
            except TimeoutError:
                q.fail("经历语义检索超时")
            except Exception:  # noqa: BLE001 - provider failures are isolated to the affected query
                q.fail(
                    "条件编码或经历检索失败"
                    if q.semantic
                    else "整岗向量未同步或经历检索失败"
                )
        if not batches:
            return
        try:
            for doc in lookup(sorted(ids)) if ids else ():
                for rid in doc["source_resume_ids"]:
                    existing = self.by_resume.setdefault(rid, doc)
                    if not existing or (
                        existing["talent_id"],
                        existing["proof_key"],
                    ) != (doc["talent_id"], doc["proof_key"]):
                        self.by_resume[rid] = None
        except (
            ApiError,
            TransportError,
            RuntimeError,
            OSError,
            KeyError,
            TypeError,
            ValueError,
        ):
            for q in pending.values():
                q.fail("经历归属与资格复核未完成")
            return
        for q in pending.values():
            if q.query_id not in batches:
                continue
            for row in batches[q.query_id]:
                person = self.by_resume.get(row["resume_id"])
                if not person or not (
                    bound := milvus_live.current_hit(self.store.settings, row, person)
                ):
                    q.unbound += 1
                    continue
                owner = person["talent_id"]
                entry = q.hits.setdefault(
                    owner,
                    {
                        "rank": row["rank"],
                        "score": float(row["score"]),
                        "proof_key": person["proof_key"],
                        "verification_bytes": person.get("verification_bytes"),
                        "scope_keys": [],
                        "passage_ids": [],
                    },
                )
                entry["score"] = max(entry["score"], float(row["score"]))
                if bound["scope_id"] not in entry["scope_keys"]:
                    entry["scope_keys"].append(bound["scope_id"])
            q.status = "completed"
            q.elapsed_ms = round((perf_counter() - self.started) * 1000)

    def collect(self, lookup):
        if not self.pending:
            return
        from app.common.util.search_document import recall_tie
        from app.services.recommendation.parallel_search import boundary

        self.by_resume, self.more, self.inputs, self.tail = {}, {}, {}, {}
        self._read(self.pending, lookup)
        maximum = min(
            self.store.settings.recommendation_vector_max_depth, BUDGET["max_depth"]
        )
        pending = {}
        for q in self.requests:
            if (
                q.status != "completed"
                or not self.more[q.query_id]
                or q.depth >= maximum
            ):
                continue
            # The cutoff is the 200th person. Comparing the tail with the
            # probe itself would always deepen a full, strictly ordered page.
            scores = sorted((h["score"] for h in q.hits.values()), reverse=True)
            if (
                len(scores) <= q.limit
                or self.tail.get(q.query_id, 1) >= scores[q.limit - 1]
            ):
                task = self.pool.submit(
                    _segments,
                    self.store,
                    self.vectors,
                    self.inputs[q.query_id],
                    self.conditions,
                    self.deadline,
                    maximum,
                )
                pending[task] = q
        if pending:
            self._read(pending, lookup, deeper=True)
        for q in self.requests:
            if q.status != "completed":
                continue
            q.hits = dict(
                sorted(
                    q.hits.items(),
                    key=lambda pair: (-pair[1]["score"], recall_tie(pair[0]), pair[0]),
                )
            )
            for rank, hit in enumerate(q.hits.values(), 1):
                hit["rank"] = rank
            scores = [h["score"] for h in q.hits.values()]
            more = self.more[q.query_id]
            limited = more and (
                len(scores) <= q.limit
                or self.tail.get(q.query_id, 1) >= scores[q.limit - 1]
            )
            q.truncated = more or len(q.hits) > q.limit
            q.boundary = boundary(scores, q.limit, exhausted=not more, limited=limited)
