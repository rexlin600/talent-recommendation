"""Temporary, write-blocked job copies for paired local recall measurements."""

from contextlib import contextmanager
from urllib.parse import urlsplit
from uuid import uuid4

from elasticsearch.helpers import scan, streaming_bulk

from app.core.search.indices import document_id


def _read(client, index):
    return {r["_id"]: r["_source"] for r in scan(client, index=index)}


@contextmanager
def job_fixture(store, reference, mode):
    """Keep all job facts identical. Never modify a business index or alias."""
    if mode == "published":
        yield {"mode": mode}
        return
    if mode != "copy" or urlsplit(store.settings.elasticsearch_url).hostname not in {
        "localhost",
        "127.0.0.1",
        "::1",
    }:
        raise ValueError("Expected a local job fixture")
    client, source = store.client, store.jobs
    docs = _read(client, source)
    if not {document_id(i) for i in reference} <= docs.keys():
        raise ValueError("Incomplete job copy")
    index = "recall_probe_jobs_" + uuid4().hex
    config = next(iter(client.indices.get_settings(index=source).values()))["settings"][
        "index"
    ]
    client.indices.create(
        index=index,
        mappings=next(iter(client.indices.get_mapping(index=source).values()))[
            "mappings"
        ],
        settings={
            "number_of_shards": int(config["number_of_shards"]),
            "auto_expand_replicas": "0-1",
        },
    )
    try:
        actions = (
            {"_op_type": "create", "_index": index, "_id": job, "_source": doc}
            for job, doc in docs.items()
        )
        for ok, _ in streaming_bulk(
            client, actions, chunk_size=60, raise_on_error=False
        ):
            if not ok:
                raise ValueError("Failed to copy jobs")
        client.indices.refresh(index=index)
        client.indices.put_settings(index=index, settings={"index.blocks.write": True})
        if _read(client, index) != docs:
            raise ValueError("Fixture does not match the expected job inputs")
        store.jobs = index
        yield {"mode": mode}
    finally:
        store.jobs = source
        client.indices.delete(index=index)
