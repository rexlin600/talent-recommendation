"""Redis holds short-lived calculation batches. The receipt store remains independent."""

import zlib
from contextlib import contextmanager
from datetime import datetime
from time import time
from uuid import uuid4

from pydantic_core import from_json, to_json
from redis.exceptions import RedisError

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.core.redis.connection import create_redis
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError, MissingSetting
from app.services.recommendation.decision import DECISION_VERSION
from app.services.recommendation.plan import VERSION, digest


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
            settings.dashscope_chat_model,
            settings.dashscope_embedding_model,
            settings.dashscope_embedding_dimension,
            settings.vector_embedding_version,
            settings.recommendation_vector_enabled,
        ]
    )


def dependencies(store, doc, roster, excluded):
    settings = store.settings
    judgment = digest(
        [
            scope_of(settings),
            doc["job_id"],
            doc["execution_plan"]["plan_digest"],
            doc["lexicon_version"],
            store.today,
            model_key(settings),
        ]
    )
    recall = digest(
        [
            judgment,
            roster,
            settings.recommendation_vector_max_depth,
            settings.recommendation_condition_queries_enabled,
            settings.recommendation_temporary_vectors_enabled,
            settings.recommendation_query_timeout_ms,
        ]
    )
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
        "judgment": judgment,
        "recall": recall,
        "signature": signature,
        "roster": roster,
        "excluded": sorted(excluded),
    }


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
        self.prefix = f"{settings.recommendation_es_prefix}:rec:{VERSION}:{{{self.scope}:{int(job_id)}}}:"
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
                "stage": "四组八路并行检索",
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
                for key, decision in decisions.items():
                    tx.set(self._key("decision", key), _encode(decision), ex=self.ttl)
                tx.execute()
        return True
