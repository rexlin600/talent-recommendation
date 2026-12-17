"""Consume bounded batches of post-commit hints. Full scans never depend on Redis."""

import logging
from collections import Counter

from redis.exceptions import ResponseError

from app.core.redis.connection import create_redis
from app.core.search.events import DOMAINS, stream_key
from app.services.search import es_sync, vector_sync

logger = logging.getLogger(__name__)
GROUP = "projection"
CONSUMER = "xxl-job"
RETRY_MS = 60_000


def _read(redis, key, limit):
    try:
        redis.xgroup_create(key, GROUP, id="0-0", mkstream=True)
    except ResponseError as exc:
        if "BUSYGROUP" not in str(exc):
            raise
    # Reserve capacity for new writes even when an older batch keeps failing.
    cursor_key = key + ":retry-cursor"
    cursor, claimed, *_ = redis.xautoclaim(
        key,
        GROUP,
        CONSUMER,
        RETRY_MS,
        start_id=redis.get(cursor_key) or "0-0",
        count=max(1, limit // 2),
    )
    # Restart at the beginning only after visiting the whole pending list.
    # Expiration merely restarts a scan, it never acknowledges a message.
    if cursor not in (b"0-0", "0-0"):
        redis.set(cursor_key, cursor, ex=600)
    else:
        redis.delete(cursor_key)
    if len(claimed) < limit:
        for _, rows in redis.xreadgroup(
            GROUP, CONSUMER, {key: ">"}, count=limit - len(claimed)
        ):
            claimed.extend(rows)
    return claimed


def consume(engine, settings, limit=50):
    if not (
        settings.redis_url
        and settings.elasticsearch_url
        and settings.recommendation_es_prefix
    ):
        return {}
    counters = Counter()
    with create_redis(settings) as redis:
        for domain in DOMAINS:
            key = stream_key(settings, domain)
            entries = _read(redis, key, limit)
            if not entries:
                continue
            try:
                owners = sorted(
                    {int(fields.get(b"id", fields.get("id"))) for _, fields in entries}
                )
                previous = ()
                if domain == "talent" and settings.vector_index_enabled:
                    previous = vector_sync.previous_resumes(settings, owners)
                result = es_sync.sync(engine, settings, domain=domain, owners=owners)
                if result.get("es_deferred") or result.get("es_failed"):
                    counters["deferred"] += len(entries)
                    continue
                if settings.vector_index_enabled:
                    vectors = vector_sync.sync(
                        engine,
                        settings,
                        domain=domain,
                        owners=owners,
                        previous_resume_ids=previous,
                    )
                    if vectors.get("deferred") or vectors.get("failed"):
                        counters["deferred"] += len(entries)
                        continue
            except Exception as exc:  # noqa: BLE001 - isolate independent batches for retry
                logger.warning(
                    "Search delivery deferred (%s, %s)", domain, type(exc).__name__
                )
                counters["failed"] += len(entries)
                continue
            # Single consumer group, so ACK and removal can share one transaction.
            ids = [entry for entry, _ in entries]
            with redis.pipeline() as pipe:
                pipe.xack(key, GROUP, *ids)
                pipe.xdel(key, *ids)
                counters["acknowledged"] += pipe.execute()[0]
            counters["owners"] += len(owners)
    return dict(counters)
