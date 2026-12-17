"""D2. Read-only whole job and temporary query searches, no vector upserts."""

from array import array
from concurrent.futures import wait
from math import isfinite
from time import perf_counter

from elasticsearch import ApiError, TransportError
from redis.exceptions import RedisError

from app.core.redis.connection import create_redis
from app.core.vector import VectorError, embedding
from app.core.vector.store import _validate_vector
from app.exception.errors import MissingSetting
from app.services.recommendation import milvus_live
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
                settings.dashscope_embedding_model,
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
    # Overfetch *segments*, not people. ES rechecks owner, permission, exclusion
    # and eligibility before the request consumes its first person slot.
    depth = min(cfg.recommendation_vector_max_depth, BUDGET["max_depth"], q.limit * 4)
    (hits,) = vector_store.search(
        "talent",
        [vector],
        limit=depth,
        conditions=conditions,
        as_of=store.today,
        output_fields=milvus_live._TALENT_FIELDS,
        timeout=_remaining(deadline),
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
        self.deadline = (
            perf_counter() + store.settings.recommendation_query_timeout_ms / 1000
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
        conditions = job_conditions(doc)
        try:
            vectors, pool = milvus_live._resources(store.settings)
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

    def collect(self, lookup):
        if not self.pending:
            return
        done, late = wait(
            list(self.pending), timeout=max(0, self.deadline - perf_counter())
        )
        for task in late:
            task.cancel()
            self.pending[task].fail("经历语义检索超时")
        batches = {}
        ids = set()
        for task in done:
            q = self.pending[task]
            try:
                rows, q.depth, q.truncated = task.result()
                batches[q.query_id] = rows
                ids.update(r["resume_id"] for r in rows)
            except Exception:  # noqa: BLE001 - isolate each provider task and never expose its payload
                q.fail(
                    "条件编码或经历检索失败"
                    if q.semantic
                    else "整岗向量未同步或经历检索失败"
                )
        if not batches:
            return
        # Never map an ambiguous résumé to either of two people.
        by_resume = {}
        try:
            for doc in lookup(sorted(ids)) if ids else ():
                for rid in doc["source_resume_ids"]:
                    if rid in by_resume and by_resume[rid] is not doc:
                        by_resume[rid] = None
                    else:
                        by_resume[rid] = doc
        except (
            ApiError,
            TransportError,
            RuntimeError,
            OSError,
            KeyError,
            TypeError,
            ValueError,
        ):
            for q in self.requests:
                if q.query_id in batches:
                    q.fail("经历归属与资格复核未完成")
            return
        for q in self.requests:
            if q.query_id not in batches:
                continue
            for row in batches[q.query_id]:
                person = by_resume.get(row["resume_id"])
                if not person or not (
                    bound := milvus_live.current_hit(self.store.settings, row, person)
                ):
                    continue
                owner = person["talent_id"]
                if owner not in q.hits and len(q.hits) >= q.limit:
                    q.truncated = True
                    continue
                entry = q.hits.setdefault(
                    owner,
                    {
                        "rank": row["rank"],
                        "score": float(row["score"]),
                        "proof_key": person["proof_key"],
                        "scope_keys": [],
                        "passage_ids": [],
                    },
                )
                if (
                    len(entry["scope_keys"]) < 4
                    and bound["scope_id"] not in entry["scope_keys"]
                ):
                    entry["scope_keys"].append(bound["scope_id"])
            q.status = "completed"
