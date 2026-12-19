"""Redis holds short-lived calculation batches. The receipt store remains independent."""

import zlib
from contextlib import contextmanager, suppress
from datetime import datetime
from time import monotonic, sleep, time
from uuid import uuid4

from pydantic_core import from_json, to_json
from redis.exceptions import RedisError

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.core.redis.connection import create_redis
from app.core.vector.schema import embedding_model
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError, MissingSetting
from app.services.recommendation.decision import DECISION_VERSION
from app.services.recommendation.parallel_funnel import DISPLAY_LIMIT
from app.services.recommendation.plan import VERSION, digest


@contextmanager
def capacity(store, resource, slots, *, wait_seconds, lease_seconds):
    """Share foreground, task and bulk capacity across all processes of one deployment."""
    if getattr(store, "fact_engine", None) is None:
        # Standalone replay has its own local search semaphore.
        yield
        return
    cfg = store.settings
    key = f"{cfg.recommendation_es_prefix}:recommend:capacity:{resource}"
    until = monotonic() + wait_seconds
    with create_redis(cfg, timeout=min(2, wait_seconds)) as redis:
        while True:
            for index in slots:
                permit = redis.lock(key + str(index), timeout=lease_seconds)
                if permit.acquire(blocking=False):
                    try:
                        yield
                    finally:
                        with suppress(RedisError):
                            permit.release()
                    return
            left = until - monotonic()
            if left <= 0:
                raise TimeoutError("推荐计算繁忙，稍后自动重试")
            sleep(min(0.025, left))


def now():
    return datetime.now(DATABASE_TIME_ZONE).isoformat(timespec="seconds")


def _encode(data):
    return zlib.compress(to_json(data), level=3)


def _decode(raw):
    return from_json(zlib.decompress(raw)) if raw else None


def unavailable():
    return BusinessError(
        ErrorCode.DEPENDENCY_UNAVAILABLE,
        "推荐批次缓存暂不可用，请稍后重试。",
        retryable=True,
    )


def conflict():
    return BusinessError(
        ErrorCode.VERSION_CONFLICT, "该批次已过期或推荐依据发生变化，请重新选岗。"
    )


def scope_of(settings):
    return digest(
        [
            settings.recommendation_es_prefix,
            settings.resume_actor,
            settings.milvus_database,
            settings.milvus_talent_collection,
            settings.milvus_job_collection,
        ]
    )


def model_key(settings):
    return digest(
        [
            DECISION_VERSION,
            embedding_model(settings),
            settings.dashscope_embedding_dimension,
            settings.vector_embedding_version,
            settings.recommendation_vector_enabled,
        ]
    )


def time_sensitive(doc):
    return any(
        (
            c.get("use_gate")
            and any(
                term.get("kind") in {"age_declaration", "work_years"}
                for term in (c.get("terms") or [c])
            )
        )
        or c.get("scoped_years")
        or any(
            p.get("path") in ("credentials", "job_intents", "match_scopes")
            for p in c.get("predicates", ())
        )
        or any(
            (c.get("check") or {}).get(key) for key in ("min_months", "recency_months")
        )
        for c in [
            *doc["execution_plan"].get("condition_routes", ()),
            *doc["execution_plan"].get("checks", ()),
        ]
    )


def dependencies(store, doc, roster, excluded, *, progress=None):
    settings = store.settings
    judgment = digest(
        [
            scope_of(settings),
            doc["job_id"],
            doc["execution_plan"]["plan_digest"],
            doc["lexicon_version"],
            store.today if time_sensitive(doc) else None,
            model_key(settings),
        ]
    )
    query = digest(
        [
            judgment,
            settings.milvus_talent_index,
            settings.milvus_hnsw_ef,
            settings.milvus_ivf_nprobe,
            settings.recommendation_vector_max_depth,
            settings.recommendation_condition_queries_enabled,
            settings.recommendation_temporary_vectors_enabled,
            settings.recommendation_query_timeout_ms,
        ]
    )
    recall = digest([query, roster, progress])
    signature = digest(
        [
            recall,
            sorted(excluded),
            doc["policy_version"],
            doc["policy_digest"],
            doc.get("source_key"),
        ]
    )
    return {
        "read_version": digest(
            [query, sorted(excluded), doc["policy_digest"], doc.get("source_key")]
        ),
        "query": query,
        "judgment": judgment,
        "recall": recall,
        "signature": signature,
        "roster": roster,
        "progress": progress,
        "excluded": sorted(excluded),
    }


@contextmanager
def for_store(store, doc):
    """Online workspaces persist the list in MySQL. Redis is an optional accelerator."""
    if engine := getattr(store, "fact_engine", None):
        from app.services.recommendation.materialized import Materialized

        yield Materialized(store, engine, doc)
    else:
        with connect(store.settings, doc["job_id"]) as cache:
            yield cache


def _prefix(settings, job_id, scope):
    return (
        f"{settings.recommendation_es_prefix}:rec:{VERSION}:{{{scope}:{int(job_id)}}}:"
    )


def project_count_version(doc):
    return [
        doc.get(key) for key in ("portrait_token", "policy_version", "lexicon_version")
    ]


def project_rows_with_counts(settings, documents):
    """Read only compact count snapshots for this page, never run a recommendation."""
    rows = [item["project"] for item in documents]
    eligible = [
        (i, item) for i, item in enumerate(documents) if item["project"].get("ready")
    ]
    if not eligible:
        return rows
    scope = scope_of(settings)
    try:
        with create_redis(settings, timeout=0.15) as redis:
            values = redis.mget(
                [
                    _prefix(settings, item["project"]["id"], scope) + "project_count:"
                    for _, item in eligible
                ]
            )
    except (RedisError, MissingSetting):
        return rows
    for (i, item), raw in zip(eligible, values, strict=True):
        try:
            snapshot = _decode(raw)
        except (ValueError, zlib.error):
            continue
        if not isinstance(snapshot, dict) or snapshot.get(
            "version"
        ) != project_count_version(item):
            continue
        count = snapshot.get("count")
        if type(count) is not int or not 0 <= count <= DISPLAY_LIMIT:
            continue
        rows[i] = {
            **rows[i],
            "recommended_count": count,
            "recommendation_count_at": snapshot.get("at"),
            "recommendation_count_partial": bool(snapshot.get("partial")),
        }
    return rows


@contextmanager
def connect(settings, job_id):
    try:
        with create_redis(settings, timeout=4) as redis:
            yield Cache(redis, settings, job_id)
    except (RedisError, MissingSetting, zlib.error) as exc:
        raise unavailable() from exc


class Cache:
    """Claim a monotone sequence per actor and job, then publish by compare-and-set."""

    def __init__(self, redis, settings, job_id):
        self.redis = redis
        self.scope = scope_of(settings)
        self.prefix = _prefix(settings, job_id, self.scope)
        self.ttl = settings.recommendation_run_ttl_seconds
        self.seconds = settings.recommendation_batch_seconds
        self.lease = max(self.ttl, self.seconds + 120)

    def _key(self, kind, name=""):
        return self.prefix + kind + ":" + str(name)

    def _get(self, kind, name=""):
        return _decode(self.redis.get(self._key(kind, name)))

    def current_id(self):
        value = self.redis.get(self._key("current"))
        return value.decode() if value else None

    def current(self):
        return self.batch(self.current_id())

    def batch(self, run_id):
        if not run_id:
            return None
        batch = self._get("batch", run_id)
        if batch:
            batch["people"] = {int(i): p for i, p in batch["people"].items()}
        return batch

    def active(self, run_id):
        return self.redis.get(self._key("latest")) == run_id.encode()

    def status(self, run_id):
        record = self._get("state", run_id)
        if record and record["progress"]["status"] == "running":
            if not self.active(run_id):
                record["progress"].update(
                    status="invalid", stage="已由更新的请求替换", finished_at=now()
                )
            elif record["deadline"] < time():
                record["progress"].update(
                    status="failed",
                    stage="计算已超过本批时限，请重试",
                    finished_at=now(),
                )
        return record

    def claim(self, deps, request_id=None):
        """No source reads or model work under the Redis lock."""
        with self.redis.lock(self._key("claim"), timeout=8, blocking_timeout=3):
            signature = deps["signature"]
            if request_id:
                previous = self._get("request", request_id)
                if previous:
                    if previous["signature"] != signature:
                        raise conflict()
                    if state := self.status(previous["run_id"]):
                        return state, False
                    raise conflict()
            else:
                if latest := self.redis.get(self._key("latest")):
                    state = self.status(latest.decode())
                    if (
                        state
                        and state["signature"] == signature
                        and state["progress"]["status"] == "running"
                    ):
                        return state, False
                if current := self.current_id():
                    state = self.status(current)
                    if (
                        state
                        and state["signature"] == signature
                        and self.redis.exists(self._key("batch", current))
                    ):
                        return state, False
            run_id = uuid4().hex
            seq = self.redis.incr(self._key("sequence"))
            progress = {
                "run_id": run_id,
                "status": "running",
                "stage": "三组六路并行检索",
                "completed": 0,
                "total": 0,
                "started_at": now(),
                "finished_at": None,
                "reused": 0,
            }
            state = {
                "signature": signature,
                "seq": seq,
                "progress": progress,
                "deadline": time() + self.seconds + 30,
            }
            with self.redis.pipeline() as tx:
                tx.expire(self._key("sequence"), self.lease * 2)
                tx.set(self._key("latest"), run_id, ex=self.lease)
                tx.set(self._key("state", run_id), _encode(state), ex=self.lease)
                if request_id:
                    tx.set(
                        self._key("request", request_id),
                        _encode({"run_id": run_id, "signature": signature}),
                        ex=self.lease,
                    )
                tx.execute()
            return state, True

    def update(self, state, **fields):
        progress = state["progress"]
        progress.update(**fields)
        if fields.get("status") in ("failed", "invalid"):
            progress["finished_at"] = now()
        self.redis.set(
            self._key("state", progress["run_id"]), _encode(state), ex=self.lease
        )

    def load_decisions(self, keys):
        if not keys:
            return {}
        values = self.redis.mget([self._key("decision", k) for k in keys.values()])
        return {
            owner: _decode(raw) for owner, raw in zip(keys, values, strict=True) if raw
        }

    def commit(self, state, batch, decisions):
        progress = state["progress"]
        run_id = progress["run_id"]
        record = _encode(batch)
        with self.redis.lock(self._key("claim"), timeout=10, blocking_timeout=4):
            if (
                not self.active(run_id)
                or state["deadline"] < time()
                or batch["deps"]["signature"] != state["signature"]
                or int(self.redis.get(self._key("sequence")) or 0) != state["seq"]
            ):
                self.update(state, status="invalid", stage="已过期或有更新请求")
                return False
            progress.update(
                finished_at=batch["generated_at"],
                stage="计算完成" if batch["complete"] else "本次为部分推荐结果",
                status="completed" if batch["complete"] else "partial",
            )
            with self.redis.pipeline() as tx:
                tx.set(self._key("batch", run_id), record, ex=self.ttl)
                tx.set(self._key("state", run_id), _encode(state), ex=self.ttl)
                tx.set(self._key("current"), run_id, ex=self.ttl)
                if "project_count_version" in batch:
                    tx.set(
                        self._key("project_count"),
                        _encode(
                            {
                                "version": batch["project_count_version"],
                                "count": min(len(batch["ordered"]), DISPLAY_LIMIT),
                                "at": batch["generated_at"],
                                "partial": not batch["complete"],
                            }
                        ),
                        ex=max(self.ttl, 7 * 86400),
                    )
                for key, decision in decisions.items():
                    tx.set(self._key("decision", key), _encode(decision), ex=self.ttl)
                tx.execute()
        return True
