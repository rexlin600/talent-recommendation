"""ES serves the current roster, job inputs, feedback and recommendation receipts."""

import os
from contextlib import contextmanager
from datetime import datetime
from threading import RLock
from weakref import finalize

from elasticsearch import ApiError, NotFoundError, TransportError

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.core.search.connection import create_elasticsearch
from app.core.search.indices import SearchStore, document_id
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError, MissingSetting


class RecommendationStore(SearchStore):
    def __init__(self, client, settings, *, local_experience_model=None):
        # Dependency injection only. The optional on-device scorer cannot
        # bypass eligibility checks or turn an uncited passage into a match.
        self.local_experience_model = local_experience_model
        super().__init__(client, settings)
        self.now = datetime.now(DATABASE_TIME_ZONE)
        self.today = self.now.date()

    def get(self, index, identifier):
        try:
            key = (
                document_id(identifier)
                if index in (self.talents, self.jobs, self.resumes)
                else str(identifier)
            )
            # Original excerpts are for vector delivery and inspection only.
            return self.client.get(
                index=index,
                id=key,
                source_excludes=["source_content", "experiences.source_content"],
            )["_source"]
        except NotFoundError as exc:
            if exc.body.get("found") is False:
                return None
            raise


_lock = RLock()
_clients = {}


def _release(identity):
    with _lock:
        client = _clients.pop(identity, None)
    if client is not None:
        client.close()


def close_online_store(settings):
    from app.services.recommendation import milvus_live

    milvus_live.close(settings)
    _release((os.getpid(), id(settings)))


def _shared_client(settings):
    # Web Settings live for one application lifespan. Never share credentials
    # across app instances or inherit a socket pool after a worker fork.
    identity = (os.getpid(), id(settings))
    with _lock:
        if identity not in _clients:
            client = create_elasticsearch(settings)
            finalize(settings, _release, identity)
            _clients[identity] = client
        return _clients[identity]


@contextmanager
def online_store(settings, *, local_experience_model=None):
    try:
        yield RecommendationStore(
            _shared_client(settings),
            settings,
            local_experience_model=local_experience_model,
        )
    except (ApiError, TransportError, MissingSetting) as exc:
        raise BusinessError(
            ErrorCode.DEPENDENCY_UNAVAILABLE, "推荐索引暂不可用，请稍后重试"
        ) from exc
