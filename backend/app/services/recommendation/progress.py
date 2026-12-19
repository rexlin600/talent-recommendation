"""Comparable, sealed search releases. An ES count or a résumé id is not a cursor."""

from elasticsearch import NotFoundError

from app.core.vector.schema import embedding_model
from app.services.recommendation import es_publication
from app.services.recommendation.plan import digest


def _id(store):
    s = store.settings
    return "progress-" + digest(
        [
            s.recommendation_es_prefix,
            s.milvus_database,
            s.milvus_talent_collection,
            s.vector_embedding_version,
            *([embedding_model(s)] if getattr(s, "vector_local_bge_dir", None) else []),
        ]
    )


def _record(store):
    try:
        return store.client.get(index=store.windows, id=_id(store))["_source"][
            "snapshot"
        ]
    except (NotFoundError, KeyError):
        return {}


def cursor(store):
    fence = getattr(store, "fence", None)
    if not fence or not fence.dataset:
        return None
    info = {"dataset": fence.dataset, "es_seq": fence.es_seq}
    if store.settings.recommendation_vector_enabled:
        progress = _record(store)
        info["vector_seq"] = (
            progress.get("vector_seq", 0)
            if progress.get("dataset") == fence.dataset
            else 0
        )
    return info


def advanced(before, after):
    if not after:
        return False
    if not before or before.get("dataset") != after["dataset"]:
        return True
    return any(after.get(k, 0) > before.get(k, 0) for k in ("es_seq", "vector_seq"))


def latest(store):
    return es_publication.read(
        es_publication._latest(store.client, store.talents), client=store.client
    )


def delivered(store, before, owners):
    """Called only under the Milvus writer lock after write/read-back and source checks."""
    if not before or not before.dataset:
        return
    end = latest(store)
    if not end or end.token != before.token:
        return
    previous = _record(store)
    if previous.get("token") == end.token:
        return
    # A targeted repair cannot jump over an unconfirmed earlier delivery.
    if owners is not None and not (
        end.previous
        and end.previous == previous.get("token")
        and previous.get("dataset") == end.dataset
        and end.changed
        and previous.get("vector_seq") == end.es_seq - int(bool(end.inputs))
        and end.inputs <= set(owners)
    ):
        return
    store.client.index(
        index=store.windows,
        id=_id(store),
        document={
            "record_kind": "progress",
            "snapshot": {
                "dataset": end.dataset,
                "token": end.token,
                "vector_seq": end.es_seq,
            },
        },
    )
