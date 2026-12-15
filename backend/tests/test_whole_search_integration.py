"""Optional loopback integration. Only synthetic rows and disposable ES/Milvus names."""

import os
import unittest
from collections import Counter
from unittest.mock import patch
from urllib.parse import urlsplit
from uuid import uuid4

from sqlalchemy import delete

from app.core.search.connection import create_elasticsearch
from app.core.search.indices import _publish_aliases, _write
from app.core.vector import VectorStore
from app.models.job import job_duty
from app.services.job.search.documents import decode_job, job_document
from app.services.recommendation import es_live, milvus_live
from app.services.recommendation.es_store import RecommendationStore
from app.services.recommendation.funnel import FunnelCounts
from app.services.search import es_sync, vector_sync
from app.services.talent.search.documents import _FACTS, talent_documents
from tests import test_recommendation_windows


@unittest.skipUnless(
    os.getenv("RECOMMENDATION_ES_TEST") == "1"
    and os.getenv("WHOLE_MILVUS_TEST") == "1"
    and os.getenv("RESUME_WORKFLOW_TEST_URL"),
    "Needs isolated MySQL and loopback Elasticsearch/Milvus",
)
class AggregateIntegrationTests(unittest.TestCase):
    def test_project_publish_verify_replay_and_withdraw(self):
        self.maxDiff = None
        source = test_recommendation_windows.RecommendationWindowMySQLTests()
        self.addCleanup(source.doCleanups)
        source.setUp()
        prefix = "test_whole_" + uuid4().hex
        cfg = source.settings.model_copy(
            update={
                "recommendation_es_prefix": prefix,
                "milvus_talent_collection": prefix + "_talent",
                "milvus_job_collection": prefix + "_job",
                "vector_index_enabled": True,
                "recommendation_vector_enabled": True,
                "recommendation_vector_timeout_ms": 5000,
            }
        )
        for url in (cfg.elasticsearch_url, cfg.milvus_uri):
            self.assertIn(urlsplit(url).hostname, ("localhost", "127.0.0.1", "::1"))
        es = self.enterContext(create_elasticsearch(cfg))
        vectors = self.enterContext(VectorStore(cfg))
        store = RecommendationStore(es, cfg)
        self.addCleanup(milvus_live.close, cfg)

        def cleanup():
            for name in vectors.collections.values():
                if name.startswith(prefix) and vectors.client.has_collection(name):
                    vectors.client.drop_collection(name)
            for name in es.indices.get(index=prefix + "_*"):
                if name.startswith(prefix + "_"):
                    es.indices.delete(index=name)

        self.addCleanup(cleanup)
        vectors.ensure()
        aliases, physical = es_sync._targets(store, True)
        _publish_aliases(es, dict(zip(aliases, physical, strict=True)))
        jid = source.job()
        tid = source.applicant(practice="separate")

        def remove_duty():
            with source.engine.begin() as conn:
                conn.execute(delete(job_duty).where(job_duty.c.job_id == jid))

        self.addCleanup(remove_duty)
        with source.engine.begin() as conn:
            conn.execute(
                job_duty.insert().values(
                    job_id=jid, responsibilities=["整理业务数据", "编制月报"]
                )
            )
            job = job_document(conn, jid, store.today)
            talent = talent_documents(conn, [tid], store.today)[tid]
            catalog = es_sync.GateCatalog(store.today)
            docs = {
                domain: es_sync._compose(
                    conn, store, domain, {owner: "a" * 64}, 1, catalog
                )
                for domain, owner in (("job", jid), ("talent", tid))
            }

        def publish(domain, generation, withdraw=False):
            key, index = (jid, store.jobs) if domain == "job" else (tid, store.talents)
            batch = {} if withdraw else docs[domain]
            for doc in batch.values():
                doc["generation"] = generation
            removed = [key] if withdraw else []
            _write(es, index, batch, removed)
            es.indices.refresh(index=index)
            counts = Counter()
            vector_sync._deliver(store, vectors, domain, [key], counts)
            self.assertEqual(counts["vector_owners"], 1)

        def encode(settings, domain, texts):
            return [[1.0] + [0.0] * (vectors.dimension - 1) for _ in texts]

        with patch("app.core.vector.embedding._encode", side_effect=encode) as mock:
            publish("job", 1)
            publish("talent", 1)
            self.assertEqual(mock.call_count, 2)
            job_doc = store.get(store.jobs, jid)
            self.assertEqual(decode_job(job_doc), decode_job(job))
            self.assertEqual(job_doc["vector_count"], 1)
            from app.services.recommendation.es_bitmaps import load

            snapshot = load(es, store.talents, 10)
            self.assertTrue(snapshot.pointers[0]["rank_input"])
            self.assertNotIn("rank_input", docs["talent"][tid])
            person = store.get(store.talents, tid)
            self.assertEqual(person["vector_count"], 2)
            self.assertNotIn("experiences", person["facts"]["occupational_facts"])
            self.assertEqual(
                _FACTS.validate_python(
                    es_live.read_proofs(store, [person])[0]["facts"]
                ),
                _FACTS.validate_python(talent["facts"]),
            )
            pit = {
                "id": es.open_point_in_time(index=store.talents, keep_alive="30s")[
                    "id"
                ],
                "keep_alive": "30s",
            }
            try:
                channels, scores = es_live._extra(
                    store, job_doc, pit, counts=FunnelCounts()
                )
                self.assertEqual(channels["vector"], [tid])
                self.assertEqual(len(scores.traces[tid]), 2)
            finally:
                es.close_point_in_time(id=pit["id"])
            # Restart the publisher. Reuse from Milvus, not the in-process cache.
            vectors.close()
            publish("talent", 2)
            self.assertEqual(mock.call_count, 2)
            self.assertEqual(
                [v["generation"] for v in vectors.query("talent", 0, [tid])], [2, 2]
            )
            publish("talent", 3, True)
            self.assertFalse(vectors.query("talent", 0, [tid]))
            self.assertFalse(store.get(store.talents, tid))

            # Reconcile without any stream or receipt. Restore missing scopes
            # and remove Milvus-only owners after a lost withdrawal.
            _write(es, store.talents, docs["talent"])
            es.indices.refresh(index=store.talents)
            report = vector_sync.sync(source.engine, cfg, limit=1)
            self.assertEqual(report["vector_owners"], 1)
            self.assertEqual(report["failed"], 0)
            _write(es, store.talents, {}, [tid])
            es.indices.refresh(index=store.talents)
            self.assertEqual(vector_sync.sync(source.engine, cfg)["vector_owners"], 1)
            self.assertFalse(vectors.query("talent", 0, [tid]))
            if os.getenv("SEARCH_REDIS_TEST") == "1":
                self._stream_roundtrip(cfg, store, vectors, jid, tid)

    def _stream_roundtrip(self, cfg, store, vectors, jid, tid):
        from app.core.database.engine import database_engine
        from app.core.redis.connection import create_redis
        from app.core.search.events import changed, search_transaction, stream_key
        from app.services.search.streams import consume
        from tools.audit_vectors import audit, failed

        self.assertIn(
            urlsplit(cfg.redis_url.get_secret_value()).hostname,
            ("localhost", "127.0.0.1", "::1"),
        )
        redis = self.enterContext(create_redis(cfg))
        keys = [stream_key(cfg, d) for d in ("job", "talent")]
        self.addCleanup(redis.delete, *keys)
        engine = database_engine(cfg)
        self.addCleanup(engine.dispose)
        with search_transaction(engine) as conn:
            changed(conn, "job", jid)
            changed(conn, "talent", tid)
            self.assertFalse(redis.exists(*keys))
        self.assertEqual(redis.exists(*keys), 2)
        self.assertEqual(consume(engine, cfg)["acknowledged"], 2)
        self.assertEqual(store.get(store.talents, tid)["vector_count"], 2)
        for domain in ("job", "talent"):
            report = audit(store, vectors, domain)
            self.assertFalse(failed(report), report)
        self.assertEqual(vector_sync.sync(engine, cfg)["vector_owners"], 0)

        # Exercise the real business transaction and lose the notification on
        # purpose. The independent jobs must revoke the old evidence anyway.
        from app.schemas.talent.directory import UpdateTalentDirectory
        from app.services.talent.directory import update_talent_directory

        version = store.get(store.talents, tid)["source_generation"]
        update_talent_directory(
            engine,
            tid,
            UpdateTalentDirectory(
                expected_version=version, do_not_contact=True, reason="撤回测试授权"
            ),
            "test-stream-reconciliation",
        )
        self.assertEqual(redis.xlen(keys[1]), 1)
        redis.delete(keys[1])
        es_sync.sync(engine, cfg, domain="talent")
        self.assertFalse(store.get(store.talents, tid)["active"])
        self.assertEqual(vector_sync.sync(engine, cfg)["failed"], 0)
        self.assertFalse(vectors.query("talent", 0, [tid]))
