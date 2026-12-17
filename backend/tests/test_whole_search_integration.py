"""Optional loopback integration. Only synthetic rows and disposable ES/Milvus names."""

import os
import unittest
from collections import Counter
from datetime import date
from unittest.mock import patch
from urllib.parse import urlsplit
from uuid import uuid4

from sqlalchemy import delete

from app.core.search.connection import create_elasticsearch
from app.core.search.indices import _publish_aliases, _write
from app.core.vector import VectorStore
from app.models.job import job_duty
from app.services.job.search.content import passage as job_passage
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

        resume = source.owners[tid]

        def remove_duty():
            with source.engine.begin() as conn:
                conn.execute(delete(job_duty).where(job_duty.c.job_id == jid))

        self.addCleanup(remove_duty)
        with source.engine.begin() as conn:
            conn.execute(
                job_duty.insert().values(
                    job_id=jid,
                    responsibilities=["整理业务数据", "编制月报", "受理客诉"],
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
            if withdraw:
                counts.update(
                    vector_sync.sync(
                        source.engine,
                        cfg,
                        domain=domain,
                        owners=[key],
                        previous_resume_ids=[resume],
                    )
                )
            else:
                vector_sync._deliver(store, vectors, domain, [key], counts)
            self.assertEqual(counts["vector_owners"], 1)

        def encode(settings, domain, texts):
            return [[1.0] + [0.0] * (vectors.dimension - 1) for _ in texts]

        with patch("app.core.vector.embedding._encode", side_effect=encode) as mock:
            publish("job", 1)
            publish("talent", 1)
            self.assertEqual(mock.call_count, 2)
            (stored_job,) = vectors.query("job", [jid])
            self.assertIn("受理客诉", stored_job["content"])
            self.assertIn("客户投诉处理", stored_job["expanded_content"])
            self.assertNotIn("客户投诉处理", stored_job["content"])
            self.assertEqual(stored_job["source_content"], "模拟岗位要求")
            self.assertNotIn("content_truncated", stored_job)
            self.assertEqual(mock.call_args_list[0].args[2], [stored_job["content"]])
            job_doc = store.get(store.jobs, jid)
            self.assertNotIn("source_content", job_doc)
            self.assertEqual(decode_job(job_doc), decode_job(job))
            self.assertEqual(job_doc["vector_count"], 1)
            from app.services.recommendation.es_bitmaps import load

            snapshot = load(es, store.talents, 10)
            self.assertTrue(snapshot.pointers[0]["rank_input"])
            self.assertNotIn("rank_input", docs["talent"][tid])
            person = store.get(store.talents, tid)
            self.assertTrue(
                all("source_content" not in item for item in person["experiences"])
            )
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
            revised = docs["job"][jid]
            full_source = "中" * 21845  # 65,535 UTF-8 bytes
            job_passage(revised).publish(revised, True, full_source)
            publish("job", 2)
            (refreshed,) = vectors.query("job", [jid])
            self.assertEqual(refreshed, stored_job | {"source_content": full_source})
            self.assertEqual(mock.call_count, 2)
            docs["talent"][tid]["work_months"] = 19
            docs["talent"][tid]["ongoing_confirmed_ym"] = 202412
            publish("talent", 2)
            self.assertEqual(mock.call_count, 2)
            self.assertEqual(
                [v["work_months"] for v in vectors.query("talent", [resume])],
                [19, 19],
            )
            query = [[1.0] + [0.0] * (vectors.dimension - 1)]
            self.assertEqual(
                vectors.search(
                    "talent",
                    query,
                    conditions={"min_work_months": 20},
                    as_of=date(2024, 12, 31),
                ),
                [[]],
            )
            self.assertEqual(
                len(
                    vectors.search(
                        "talent",
                        query,
                        conditions={"min_work_months": 20},
                        as_of=date(2025, 1, 1),
                    )[0]
                ),
                2,
            )
            self.assertEqual(
                vectors.search(
                    "talent",
                    query,
                    conditions={"max_work_months": 18},
                    as_of=date(2025, 1, 1),
                ),
                [[]],
            )
            self.assertEqual(
                len(
                    vectors.search("talent", query, conditions={"max_work_months": 19})[
                        0
                    ]
                ),
                2,
            )
            publish("talent", 3, True)
            self.assertFalse(vectors.query("talent", [resume]))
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
            self.assertFalse(vectors.query("talent", [resume]))
            if os.getenv("SEARCH_REDIS_TEST") == "1":
                self._stream_roundtrip(cfg, store, vectors, jid, tid, resume)
                # The full reconciliation also imports other fixtures sharing
                # the test DB. Keep them out of the synthetic top-K assertions.
                for domain in ("talent", "job"):
                    vectors.withdraw(domain, list(vectors.manifest(domain)))

            # Force identical cosine scores. Only prefiltering can guarantee that
            # a high-scoring conflict does not displace a valid source from top K.
            conditions = {
                "min_education_level": 3,
                "min_work_months": 24,
                "max_work_months": 48,
                "city_codes": [440300],
            }
            variants = [
                (3, 24, [440300]),
                (None, None, []),
                (2, 36, []),
                (4, 49, [440300]),
                (5, 36, [310000]),
                (4, 1, []),
            ]
            rows = [
                {
                    "resume_id": i,
                    "experience_id": 1,
                    "scope_type": "work",
                    "work_months": months,
                    "education_level": education,
                    "current_city_codes": cities,
                    "expected_city_codes": cities,
                    "city_complete": bool(cities),
                    "content": "合成经历",
                }
                for i, (education, months, cities) in enumerate(variants, 1)
            ]
            vectors.upsert("talent", rows)
            (hits,) = vectors.search(
                "talent", query, entity_ids=range(1, 7), limit=2, conditions=conditions
            )
            self.assertEqual({h["resume_id"] for h in hits}, {1, 2})
            vectors.upsert(
                "job",
                [
                    {
                        "job_id": i,
                        "content": "合成岗位",
                        **conditions,
                        "min_work_months": months,
                    }
                    for i, months in enumerate([24, 25], 51)
                ],
            )
            (matches,) = vectors.search(
                "job", query, entity_ids=[51, 52], conditions=rows[0]
            )
            self.assertEqual([h["job_id"] for h in matches], [51])

            # Known mismatches are ruled out, including before the boundary month.
            conditions = {
                "gender_code": 2,
                "min_age": 18,
                "max_age": 35,
                "city_codes": [440300],
            }
            variants = [
                (2008, 7, 2),
                (1990, 6, 2),
                (1990, 5, 2),
                (None, None, None),
                (1990, None, 2),
                (1995, 8, 1),
                (2008, 6, 2),
            ]
            rows = [
                {
                    "resume_id": i,
                    "experience_id": 2,
                    "scope_type": "project",
                    "birth_year": year,
                    "birth_month": month,
                    "gender_code": gender,
                    "current_city_codes": [310000],
                    "expected_city_codes": [440300],
                    "city_complete": True,
                    "content": "合成项目",
                }
                for i, (year, month, gender) in enumerate(variants, 101)
            ]
            vectors.upsert("talent", rows)

            def matches_on(day, **changes):
                (hits,) = vectors.search(
                    "talent",
                    query,
                    entity_ids=range(101, 108),
                    as_of=day,
                    conditions=conditions | changes,
                )
                return {h["resume_id"] for h in hits}

            self.assertEqual(matches_on(date(2026, 6, 15)), {102, 104, 105, 107})
            self.assertEqual(matches_on(date(2026, 6, 30)), {104, 105, 107})
            self.assertEqual(matches_on(date(2026, 7, 1)), {101, 104, 105, 107})
            self.assertEqual(matches_on(date(2026, 12, 31)), {101, 104, 107})
            self.assertEqual(matches_on(date(2026, 6, 15), city_codes=[110000]), set())
            vectors.upsert(
                "job",
                [
                    {"job_id": i, "content": "合成岗位", **conditions, **patches}
                    for i, patches in enumerate(
                        [
                            {},
                            {"gender_code": 1},
                            {"min_age": 19},
                            {"max_age": 17},
                            {"city_codes": [110000]},
                            {"city_codes": [310000]},
                        ],
                        101,
                    )
                ],
            )
            (reverse,) = vectors.search(
                "job",
                query,
                entity_ids=range(101, 107),
                as_of=date(2026, 6, 15),
                conditions=rows[-1],
            )
            self.assertEqual({hit["job_id"] for hit in reverse}, {101, 104, 106})
            # Match both residence and intent at city precision before top K.
            districts = [
                (440305, [510107, 510700]),
                (510104, [440300]),
                (440305, [510181]),
                (510703, [510704]),
            ]
            people = [
                {
                    "resume_id": i,
                    "experience_id": 1,
                    "scope_type": "work",
                    "current_city_codes": [home],
                    "expected_city_codes": destinations,
                    "city_complete": True,
                    "content": "合成经历",
                }
                for i, (home, destinations) in enumerate(districts, 201)
            ]
            vectors.upsert("talent", people)
            (hits,) = vectors.search(
                "talent",
                query,
                entity_ids=range(201, 205),
                conditions={"city_codes": [510100]},
                limit=3,
            )
            self.assertEqual({h["resume_id"] for h in hits}, {201, 202, 203})
            vectors.upsert(
                "job",
                [
                    {"job_id": i, "content": "合成岗位", "city_codes": [code]}
                    for i, code in enumerate([510100, 510700], 201)
                ],
            )
            (reverse,) = vectors.search(
                "job", query, entity_ids=[201, 202], conditions=people[2]
            )
            self.assertEqual([h["job_id"] for h in reverse], [201])

    def _stream_roundtrip(self, cfg, store, vectors, jid, tid, resume):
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
        self.assertFalse(vectors.query("talent", [resume]))
