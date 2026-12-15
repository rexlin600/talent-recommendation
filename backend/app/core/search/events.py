"""Commit-scoped search hints. Lost hints are repaired by independent scans."""

import logging
from contextlib import contextmanager

from sqlalchemy import Connection

from app.core.redis.connection import create_redis

logger = logging.getLogger(__name__)
DOMAINS = ("job", "talent")
_CHANGES = "search_changes"


def stream_key(settings, domain):
    return f"{settings.recommendation_es_prefix}:search:{domain}"


def publish(settings, changes):
    # Only IDs leave the application. Always reconstruct the latest state on read.
    with (
        create_redis(settings, timeout=0.5) as redis,
        redis.pipeline(transaction=False) as pipe,
    ):
        for domain, owner in sorted(changes):
            pipe.xadd(stream_key(settings, domain), {"id": owner}, maxlen=100_000)
        pipe.execute()


@contextmanager
def search_transaction(resource):
    """Collect hints on one outer transaction, including its savepoints.

    SQLAlchemy's Core commit event fires *before* DBAPI commit. Exit the
    transaction first. A rolled back savepoint can at most cause a recheck.
    """
    changes = set()
    with resource.begin() as opened:
        conn = resource if isinstance(resource, Connection) else opened
        sender = (
            conn.get_execution_options().get("search_sender")
            if isinstance(conn, Connection)
            else None
        )
        if sender:
            info = conn.info
            info[_CHANGES] = changes
        try:
            yield conn
        finally:
            if sender:
                info.pop(_CHANGES, None)
    if changes and sender:
        try:
            sender(changes)
        except Exception as exc:  # noqa: BLE001 - never fail an already committed transaction
            # The database commit has succeeded. Never ask the caller to repeat it.
            logger.warning(
                "Search notification deferred to reconciliation (%s)",
                type(exc).__name__,
            )


def changed(conn, domain, owner):
    if (
        isinstance(conn, Connection)
        and (changes := conn.info.get(_CHANGES)) is not None
    ):
        changes.add((domain, int(owner)))
