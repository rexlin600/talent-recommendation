"""Temporary loopback search namespaces. No SQL writes, public endpoints or worker task."""

from contextlib import closing, contextmanager
from itertools import batched
from time import monotonic, sleep
from urllib.parse import urlsplit
from uuid import uuid4

from app.core.config import Settings
from app.core.redis.connection import create_redis
from app.core.search.connection import create_elasticsearch
from app.core.search.indices import _new_index, _write
from app.core.vector import VectorStore
from app.services.recommendation import es_publication, milvus_live
from app.services.recommendation.es_store import RecommendationStore
from app.services.search.es_sync import business_mappings
from app.services.search.vector_sync import expected_rows


def isolated(kind):
    prefix = "rule_eval_" + uuid4().hex[:16]
    cfg = Settings(resume_parser_cloud_enabled=False, dashscope_api_key=None)
    endpoints = [
        cfg.elasticsearch_url,
        cfg.milvus_uri,
        cfg.redis_url.get_secret_value() if cfg.redis_url else None,
    ]
    if any(
        not u or urlsplit(u).hostname not in ("127.0.0.1", "::1", "localhost")
        for u in endpoints
    ):
        raise ValueError("离线回放仅支持本机 ES、Redis 和 Milvus")
    return cfg.model_copy(
        update={
            "recommendation_es_prefix": prefix,
            "milvus_database": prefix,
            "milvus_job_collection": "job_vector",
            "milvus_talent_collection": "talent_vector",
            "milvus_talent_index": kind,
            "milvus_ivf_nlist": 48,
            "milvus_ivf_nprobe": 12,
            "vector_index_enabled": True,
            "recommendation_vector_enabled": True,
            "recommendation_condition_queries_enabled": True,
            "recommendation_temporary_vectors_enabled": True,
            "dashscope_embedding_model": "local-bge-large-zh-1.5",
            "vector_embedding_version": "offline-bge-1",
            "dashscope_embedding_dimension": 1024,
        }
    )


def publish_vectors(vectors, domain, docs, encoder):
    # Reuse the exact source binding and normalization. Never fall through to a
    # remote encoder even on a cache miss or a malformed record.
    rows = list(expected_rows(vectors.settings, domain, docs).values())
    name = vectors.collections[domain]
    for group in batched(rows, 128):
        embeddings = encoder(vectors.settings, domain, [v["content"] for v in group])
        data = [
            value | {"embedding": e} for value, e in zip(group, embeddings, strict=True)
        ]
        if vectors.client.upsert(name, data=data, timeout=45)["upsert_count"] != len(
            data
        ):
            raise RuntimeError("临时向量写入不完整")
    if rows:
        vectors.client.flush(name, timeout=90)
    return len(rows)


def index_state(client, name, count, *, timeout=120):
    """Don't measure vector retrieval on unsealed or still-growing segments."""
    if not count:
        return {}
    deadline = monotonic() + timeout
    refreshed = False
    while monotonic() < deadline:
        meta = client.describe_index(name, "embedding", timeout=10)
        if (
            meta.get("state") == "Finished"
            and meta.get("total_rows") == count
            and meta.get("indexed_rows") == count
            and meta.get("pending_index_rows") == 0
        ):
            if not refreshed:
                client.refresh_load(name, timeout=30)
                refreshed = True
            segments = client.list_loaded_segments(name, timeout=10)
            row_count = sum(
                seg.num_rows for seg in segments if seg.state_name.lower() == "sealed"
            )
            if row_count == count:
                return {
                    "index": meta["index_type"],
                    "indexed": count,
                    "loaded": row_count,
                    "segments": len(segments),
                }
        sleep(0.5)
    raise RuntimeError("临时索引尚未全部建立或加载，禁止对照")


@contextmanager
def sandbox(kind, jobs, people, encoder, day):
    cfg = isolated(kind)
    prefix = cfg.recommendation_es_prefix
    made = []
    db = cfg.milvus_database
    with (
        create_elasticsearch(cfg) as es,
        VectorStore(cfg) as vectors,
        closing(vectors._connect("default")) as admin,
    ):
        if db in admin.list_databases():
            raise RuntimeError("无法分配临时库")
        store = RecommendationStore(es, cfg)
        store.today = day
        admin.create_database(db)
        try:
            for index, mapping, docs in zip(
                (store.jobs, store.talents),
                business_mappings(),
                (jobs, people),
                strict=True,
            ):
                _new_index(es, index, mapping, 1)
                made.append(index)
                _write(es, index, docs, require_alias=False)
                es.indices.refresh(index=index)
                if es.count(index=index)["count"] != len(docs):
                    raise RuntimeError("临时文档总数不符")
            stamp = es_publication.Publisher(es, store.talents, rebuild=True)
            stamp.touch(people)
            stamp.finish()
            vectors.ensure()
            counts = {
                k: publish_vectors(vectors, k, docs, encoder)
                for k, docs in (("job", jobs), ("talent", people))
            }
            store.replay_indexes = {
                k: index_state(vectors.client, vectors.collections[k], n)
                for k, n in counts.items()
            }
            yield store, counts
        finally:
            milvus_live.close(cfg)
            try:
                for name in vectors.client.list_collections():
                    if name in vectors.collections.values():
                        vectors.client.drop_collection(name, timeout=60)
                vectors.close()
                admin.drop_database(db, timeout=60)
                if db in admin.list_databases():
                    raise RuntimeError("临时 Milvus 库未清理")
            finally:
                for index in made:
                    es.indices.delete(index=index)
                    if es.indices.exists(index=index):
                        raise RuntimeError("临时 ES 索引未清理")
                with create_redis(cfg) as redis:
                    for keys in batched(redis.scan_iter(match=prefix + ":d2:*"), 128):
                        redis.delete(*keys)
