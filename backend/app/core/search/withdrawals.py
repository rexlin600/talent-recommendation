"""Short denial set for confirmed facts that the talent publisher has to retire.

Scope is the entire search alias, shared by actors. Only numeric owner/review
identifiers and a row version are stored. Never expire a denial by elapsed time.
"""

import logging

from redis.exceptions import RedisError
from sqlalchemy import select

from app.core.redis.connection import create_redis
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError, MissingSetting

_log = logging.getLogger(__name__)


def _key(settings):
    return f"{settings.recommendation_es_prefix}:search:withdrawals"


def _unavailable():
    return BusinessError(
        ErrorCode.DEPENDENCY_UNAVAILABLE,
        "暂时无法确认资料撤回状态，请稍后重试。",
        retryable=True,
    )


def block(settings, row):
    """Called under the owner and review row locks, before MySQL commit."""
    if not settings.elasticsearch_url or not settings.recommendation_es_prefix:
        return
    marker = f"{row['talent_id']}:{row['id']}:{row['row_version']}"
    try:
        with create_redis(settings, timeout=1) as redis:
            redis.sadd(_key(settings), marker)
    except (RedisError, MissingSetting) as exc:
        # Do not claim success while a previously published value is readable.
        raise _unavailable() from exc


def _read(redis, settings):
    return {
        token: tuple(map(int, token.split(b":")))
        for token in redis.smembers(_key(settings))
    }


def blocked(settings):
    try:
        with create_redis(settings, timeout=1) as redis:
            return {owner for owner, _, _ in _read(redis, settings).values()}
    except (RedisError, MissingSetting, ValueError) as exc:
        raise _unavailable() from exc


def release(engine, store, owners, versions):
    """Called under the ES writer lock only after refresh and publication.

    Never clear a concurrently revoking row. SKIP LOCKED also makes rollback
    recovery safe when a writer crashes between the Redis and MySQL writes.
    """
    from app.models.talent import talent_fact_review

    cfg = store.settings
    if not cfg.redis_url:
        return
    try:
        with create_redis(cfg, timeout=1) as redis:
            pending = _read(redis, cfg)
            keys = {
                review: (owner, version, token)
                for token, (owner, review, version) in pending.items()
                if owners is None or owner in owners
            }
            if not keys:
                return
            documents = versions(
                store.client, store.talents, {owner for owner, _, _ in keys.values()}
            )
            r = talent_fact_review.c
            with engine.begin() as conn:
                rows = conn.execute(
                    select(
                        r.id,
                        r.talent_id,
                        r.state,
                        r.row_version,
                        r.published_profile_version,
                    )
                    .where(r.id.in_(list(keys)))
                    .with_for_update(skip_locked=True)
                ).mappings()
                done = []
                for row in rows:
                    owner, version, token = keys[row["id"]]
                    if owner != row["talent_id"]:
                        continue
                    doc = documents.get(owner, {})
                    if row["row_version"] < version or (
                        row["state"] in ("revoked", "invalid")
                        and (
                            not doc.get("active")
                            or doc["profile_version"]
                            > (row["published_profile_version"] or 0)
                        )
                    ):
                        done.append(token)
                if done:
                    redis.srem(_key(cfg), *done)
    except RedisError as exc:
        # The denial outlives a delayed publication or a failed cleanup.
        _log.warning("Withdrawal confirmation deferred (%s)", type(exc).__name__)
