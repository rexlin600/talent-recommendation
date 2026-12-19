"""Bounded background refresh and vacancy scans. A new résumé is never a job trigger."""

from concurrent.futures import ThreadPoolExecutor
from contextlib import suppress
from datetime import datetime, timedelta
from itertools import batched
from time import monotonic
from uuid import uuid4

from elasticsearch import ApiError, TransportError
from redis.exceptions import RedisError
from sqlalchemy.exc import SQLAlchemyError

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.core.recommendation_access import require_rollout
from app.core.redis.connection import create_redis
from app.dao.recommendation import windows
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.services.recommendation import (
    es_jobs,
    parallel_engine,
    parallel_search,
    progress,
    run_cache,
)
from app.services.recommendation.es_store import RecommendationStore, online_store
from app.services.recommendation.plan import digest, valid_plan

_BULK = ThreadPoolExecutor(max_workers=1, thread_name_prefix="recommend-jobs")
_JOBS = ThreadPoolExecutor(max_workers=3, thread_name_prefix="recommend-background")
_CATEGORIES = ("completed", "unchanged", "skipped", "pending", "partial", "failed")
_RETENTION = 86400
_ERRORS = (
    BusinessError,
    RedisError,
    SQLAlchemyError,
    TransportError,
    ApiError,
    RuntimeError,
    ValueError,
    KeyError,
    TypeError,
)


def _allowed(cfg, jid):
    return cfg.recommendation_parallel_job_ids == "*" or str(
        jid
    ) in cfg.recommendation_parallel_job_ids.split(",")


def recruiting(store):
    """Freeze the list using the exact rail predicate; never use a user-supplied id range."""
    pit = store.client.open_point_in_time(
        index=store.jobs, keep_alive="2m", allow_partial_search_results=False
    )["id"]
    try:
        after = None
        while True:
            response = parallel_search.checked(
                store.client.search(
                    pit={"id": pit, "keep_alive": "2m"},
                    query={"bool": {"filter": es_jobs._filters(store, "")}},
                    size=250,
                    sort=[{"job_id": "asc"}],
                    search_after=after,
                    track_total_hits=False,
                    source_includes=[
                        "job_id",
                        "ready",
                        "policy_state",
                        "source_key",
                        "facts_token",
                        "portrait_token",
                    ],
                    allow_partial_search_results=False,
                )
            )
            pit = response.get("pit_id", pit)
            hits = response["hits"]["hits"]
            yield [
                hit["_source"]
                for hit in hits
                if _allowed(store.settings, hit["_source"]["job_id"])
            ]
            if len(hits) < 250:
                break
            after = hits[-1]["sort"]
    finally:
        with suppress(TransportError, ApiError):
            store.client.close_point_in_time(id=pit)


def refresh_one(store, jid, request, *, batch_key=None, attempts=0, force=True):
    """Recheck authorization, eligibility and all version fences at execution time."""
    active = RecommendationStore(store.client, store.settings)
    active.fact_engine = store.fact_engine
    try:
        require_rollout(active.settings, jid)
        doc = es_jobs.require_job(active, jid, ready=False)
    except BusinessError as exc:
        return "skipped" if exc.status_code in (404, 409) else "failed"
    if not valid_plan(doc):
        return "pending"
    deps = parallel_engine.current_deps(active, doc)
    with run_cache.for_store(active, doc) as cache:
        state, claimed = cache.claim(
            deps, request, batch_key=batch_key, attempts=attempts
        )
        run_id = state["progress"]["run_id"]
        if claimed:
            parallel_engine.run(
                active,
                doc,
                state,
                deps,
                force=force,
                engine=active.fact_engine,
                background=True,
            )
        row = cache.dao.lookup(run_id)
        if not row or row["run_state"] in ("failed", "invalid"):
            return "failed"
        if row["run_state"] == "partial":
            return "partial"
        if row["run_state"] == "completed":
            return "completed" if row["progress"]["changed"] else "unchanged"
        return "skipped"


def _namespace(store):
    return f"{store.settings.recommendation_es_prefix}:recommend:refresh:{run_cache.scope_of(store.settings)}:"


def _require_batch(redis, key):
    data = run_cache._decode(redis.get(key))
    if not data:
        raise BusinessError(ErrorCode.NOT_FOUND, "找不到本人权限范围内的刷新批次。")
    return data


def _summary(data):
    return {k: data[k] for k in ("batch_id", "total", "running", *_CATEGORIES)}


def batch_status(store, batch_id):
    with create_redis(store.settings, timeout=2) as redis:
        return _summary(_require_batch(redis, _namespace(store) + batch_id))


def _attempt(store, jid, request, **options):
    try:
        return refresh_one(store, jid, request, **options)
    except _ERRORS:
        return "failed"


def _drain(store, batch_id, *, budget_seconds=3600):
    # Cursor advances only after a durable per-job disposition. A worker can
    # resume the same request following a restart without duplicating results.
    ns = _namespace(store)
    key = ns + batch_id
    deadline = monotonic() + budget_seconds
    with create_redis(store.settings, timeout=4) as redis:
        lock = redis.lock(
            key + ":runner", timeout=store.settings.recommendation_batch_seconds + 120
        )
        if not lock.acquire(blocking=False):
            return
        try:
            data = _require_batch(redis, key)
            if not data["running"]:
                # Older batches could finish before clearing their pointer.
                redis.eval(
                    "if redis.call('get',KEYS[1]) == ARGV[1] then return redis.call('del',KEYS[1]) end return 0",
                    1,
                    ns + "active",
                    batch_id,
                )
            while data["running"] and monotonic() < deadline:
                offset = sum(data[k] for k in _CATEGORIES)
                # Persist in the frozen order; a crash can only replay identical
                # request keys, including any results finished out of order.
                pending = [
                    (
                        jid,
                        _JOBS.submit(
                            _attempt,
                            store,
                            jid,
                            batch_id + "-" + str(jid),
                            batch_key=batch_id,
                        ),
                    )
                    for jid in data["jobs"][offset : offset + 3]
                ]
                for jid, future in pending:
                    result = future.result()
                    lock.reacquire()
                    data[result] += 1
                    if result == "failed":
                        data["failures"].append(jid)
                    offset += 1
                    data["running"] = offset < data["total"]
                    # Move the checkpoint and the active pointer together. A
                    # long-running batch must neither expire while progressing
                    # nor lose a newer owner's pointer after a restart.
                    saved = redis.eval(
                        """
                        if redis.call('get',KEYS[2]) ~= ARGV[1] then return 0 end
                        redis.call('set',KEYS[1],ARGV[2],'EX',ARGV[3])
                        if ARGV[4] == '1' then
                            redis.call('expire',KEYS[2],ARGV[3])
                        else
                            redis.call('del',KEYS[2])
                        end
                        return 1
                        """,
                        2,
                        key,
                        ns + "active",
                        batch_id,
                        run_cache._encode(data),
                        _RETENTION,
                        int(data["running"]),
                    )
                    if not saved:
                        return
        finally:
            with suppress(RedisError):
                lock.release()


def refresh_all(store, body):
    if not getattr(store, "fact_engine", None):
        raise run_cache.unavailable()
    ns = _namespace(store)
    batch_id = digest([ns, body.request_id])[:32]
    key = ns + batch_id
    with create_redis(store.settings, timeout=5) as redis:
        if redis.exists(key):
            data = _require_batch(redis, key)
            if data["retry"] != body.retry_batch:
                raise run_cache.conflict()
            return _summary(data)
        if current := redis.get(ns + "active"):
            return _summary(_require_batch(redis, ns + current.decode()))
        if body.retry_batch:
            jobs = _require_batch(redis, ns + body.retry_batch)["failures"]
        else:
            jobs = [doc["job_id"] for group in recruiting(store) for doc in group]
        data = {
            "batch_id": batch_id,
            "running": bool(jobs),
            "total": len(jobs),
            "jobs": jobs,
            "failures": [],
            "retry": body.retry_batch,
            **dict.fromkeys(_CATEGORIES, 0),
        }
        with redis.lock(ns + "claim", timeout=5, blocking_timeout=2):
            if redis.exists(key):
                existing = _require_batch(redis, key)
                if existing["retry"] != body.retry_batch:
                    raise run_cache.conflict()
                return _summary(existing)
            if current := redis.get(ns + "active"):
                return _summary(_require_batch(redis, ns + current.decode()))
            with redis.pipeline() as tx:
                tx.set(key, run_cache._encode(data), ex=_RETENTION)
                if jobs:
                    tx.set(ns + "active", batch_id, ex=_RETENTION)
                tx.execute()
        if jobs:
            _BULK.submit(_drain, store, batch_id)
    return _summary(data)


def due_reason(row, latest, now):
    if row["run_state"] in ("failed", "partial", "running", "invalid", "queued"):
        return "retry" if row["progress"].get("attempts", 0) < 3 else None
    if row.get("valid_until") and row["valid_until"] <= now.replace(tzinfo=None):
        return "expired"
    data = row["progress"]
    if not data.get("complete") or data.get("count", 0) >= data["limit"]:
        return None
    if now - datetime.fromisoformat(data["last_searched_at"]) < timedelta(hours=6):
        return None
    return "refill" if progress.advanced(data.get("covered_progress"), latest) else None


def tick(engine, settings, limit=50):
    """One bounded scheduler tick. Reconciliation covers lost stream notifications."""
    if not settings.elasticsearch_url or not settings.recommendation_es_prefix:
        return {}
    counters = {k: 0 for k in _CATEGORIES}
    start = monotonic()
    with online_store(settings) as store:
        store.fact_engine = engine
        scope = bytes.fromhex(run_cache.scope_of(settings))
        now = datetime.now(DATABASE_TIME_ZONE)
        with create_redis(settings, timeout=2) as redis:
            active = redis.get(_namespace(store) + "active")
        if active:
            _drain(store, active.decode(), budget_seconds=10)
        work = {}
        due = windows.due(engine, scope, max(limit, 200))
        cursor = None
        if due:
            with parallel_search.snapshot(store):
                cursor = progress.cursor(store)
        for row in due:
            reason = due_reason(row, cursor, now)
            if reason and len(work) >= limit:
                continue
            if reason:
                work[row["job_id"]] = (row, reason)
            else:
                windows.next_check(
                    engine, row, 15 if row["run_state"] == "completed" else None
                )
        if len(work) < limit:
            for page in recruiting(store):
                known = windows.latest_targets(
                    engine, scope, [doc["job_id"] for doc in page]
                )
                for doc in page:
                    owner = doc["job_id"]
                    if (
                        not doc.get("ready")
                        or doc.get("policy_state") != "active"
                        or owner in work
                    ):
                        continue
                    old = known.get(owner)
                    if not old or old["progress"].get("source_key") != doc.get(
                        "source_key"
                    ):
                        work[owner] = (None, "job")
                        if len(work) >= limit:
                            break
                if len(work) >= limit:
                    break
        for group in batched(work.items(), 3):
            if monotonic() - start > 50:
                break
            pending = []
            for job_id, (row, reason) in group:
                attempts = (
                    row["progress"].get("attempts", 0) + 1 if reason == "retry" else 0
                )
                task = _JOBS.submit(
                    _attempt,
                    store,
                    job_id,
                    uuid4().hex,
                    attempts=attempts,
                    force=reason != "job",
                )
                pending.append((row, task))
            for row, task in pending:
                result = task.result()
                if row and result in ("pending", "skipped"):
                    windows.next_check(engine, row, None)
                counters[result] += 1
        if settings.recommendation_member_retention_days:
            removed = 0
            # Keep the minute budget for active work. No lock spans two pages.
            for _ in range(10):
                if monotonic() - start > 50:
                    break
                n = windows.reclaim_members(
                    engine, scope, settings.recommendation_member_retention_days
                )
                removed += n
                if n < 500:
                    break
            counters["reclaimed"] = removed
    return counters
