"""Index names and atomic bulk operations shared by domain publishers."""

from datetime import datetime

from elasticsearch.helpers import streaming_bulk

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.exception.errors import MissingSetting


def document_id(owner):
    return str(int(owner))


def owner_id(identifier):
    return int(identifier)


class SearchStore:
    def __init__(self, client, settings):
        self.client = client
        self.settings = settings
        prefix = settings.recommendation_es_prefix
        if not prefix:
            raise MissingSetting("RECOMMENDATION_ES_PREFIX")
        self.resumes = f"{prefix}_resume"
        self.jobs = f"{prefix}_job"
        self.talents = f"{prefix}_talent"
        self.windows = f"{prefix}_recommend_window"
        self.feedback = f"{prefix}_recommend_feedback"


def _write(client, index, docs, remove=(), *, require_alias=True):
    def operations():
        for owner in remove:
            yield {"_op_type": "delete", "_index": index, "_id": document_id(owner)}
        for owner, doc in docs.items():
            yield {
                "_index": index,
                "_id": document_id(owner),
                "_source": doc,
            }

    for ok, result in streaming_bulk(
        client,
        operations(),
        chunk_size=80,
        max_chunk_bytes=5 * 1024**2,
        raise_on_error=False,
        require_alias=require_alias,
    ):
        if not ok and result.get("delete", {}).get("result") != "not_found":
            issue = next(iter(result.values()))
            raise RuntimeError(
                f"Indexing {index} failed: {issue.get('status')} / {issue.get('error', {}).get('type')}"
            )


def index_body(mapping, shards, *, order=None):
    return {
        "mappings": mapping,
        "settings": {
            "number_of_shards": shards,
            "auto_expand_replicas": "0-1",
            **({"index.sort.field": order, "index.sort.order": "asc"} if order else {}),
        },
    }


def rebuild_names(client, *aliases):
    """Allocate one daily batch under the publishers' existing database locks."""
    day = datetime.now(DATABASE_TIME_ZONE).strftime("%Y%m%d")
    prefixes = tuple(f"{alias}-{day}-" for alias in aliases)
    # Include closed, retired and interrupted builds, even without a live alias.
    existing = client.indices.get_settings(
        index=[prefix + "*" for prefix in prefixes],
        name="index.provided_name",
        expand_wildcards="all",
        allow_no_indices=True,
    )
    last = 0
    for name in existing:
        prefix, _, suffix = name.rpartition("-")
        if prefix + "-" in prefixes and suffix.isdecimal():
            last = max(last, int(suffix))
    return tuple(f"{prefix}{last + 1:03d}" for prefix in prefixes)


def _new_index(client, name, mapping, shards, *, order=None):
    client.indices.create(index=name, **index_body(mapping, shards, order=order))


def _publish_aliases(client, aliases, *, retire=()):
    actions = []
    for name in retire:
        if client.indices.exists_alias(name=name):
            for old in client.indices.get_alias(name=name):
                actions.append({"remove": {"index": old, "alias": name}})
    for name, index in aliases.items():
        if client.indices.exists_alias(name=name):
            for old in client.indices.get_alias(name=name):
                actions.append({"remove": {"index": old, "alias": name}})
        actions.append({"add": {"index": index, "alias": name, "is_write_index": True}})
    client.indices.update_aliases(actions=actions)


def _refresh(client, index):
    if client.indices.refresh(index=index)["_shards"]["failed"]:
        raise RuntimeError("Incomplete recommendation projection refresh")
