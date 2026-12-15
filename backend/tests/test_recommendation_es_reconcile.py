"""Run only on a disposable MySQL database and an isolated ES prefix."""

import os
import unittest
from unittest.mock import patch
from urllib.parse import urlsplit
from uuid import uuid4

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.search.connection import create_elasticsearch
from app.services.recommendation.es_store import RecommendationStore
from app.services.search import es_delta, es_sync, publication

_DB = os.getenv("REC_DELTA_TEST_DB", "")


@unittest.skipUnless(_DB.startswith("rec_delta_"), "Needs disposable local MySQL")
class IncrementalTests(unittest.TestCase):
    def setUp(self):
        self.prefix = "test_rec_compare_" + uuid4().hex
        self.settings = Settings(
            recommendation_es_prefix=self.prefix,
            recommendation_vector_enabled=False,
            recommendation_es_batch_size=1,
            recommendation_es_shards=2,
        )
        url = self.settings.require_database_url()
        self.assertEqual(url.database, _DB)
        self.assertIn(url.host, {"127.0.0.1", "localhost", "::1"})
        self.engine = database_engine(self.settings)
        self.addCleanup(self.engine.dispose)

    def sql(self, *statements):
        with self.engine.begin() as conn:
            for sql in statements:
                conn.exec_driver_sql(sql)

    def test_keyset_build_idle_tick_skill_approval_expiry_and_hard_delete(self):
        self.assertIn(
            urlsplit(self.settings.elasticsearch_url).hostname,
            {"127.0.0.1", "localhost", "::1"},
        )
        client = self.enterContext(create_elasticsearch(self.settings))
        store = RecommendationStore(client, self.settings)

        def cleanup():
            for name in client.indices.get(index=self.prefix + "_*"):
                self.assertTrue(name.startswith(self.prefix + "_"))
                client.indices.delete(index=name)

        self.addCleanup(cleanup)
        self.sql(
            "INSERT INTO job (id,source_system,source_job_key) VALUES "
            "(40,'synthetic','40'),(41,'synthetic','41'),(42,'synthetic','42')",
            "INSERT INTO kb_skill (concept_code,concept_name,skill_kind,state) VALUES ('S','销售','SKILL',3)",
            "INSERT INTO audit_kb_mapping_occurrence(subject_type,subject_id,path,source_field,catalog,original,term_key,qualifiers,context,status,reference)"
            " VALUES ('job',41,'mention.S','work','skill','销售','销售',JSON_ARRAY('SKILL'),'销售','mapped','S')",
        )
        self.addCleanup(
            self.sql,
            "DELETE FROM sys_search_publication WHERE domain='job' AND tenant_id=0 AND entity_id IN (40,41,42)",
            "DELETE FROM audit_kb_mapping_occurrence WHERE subject_type='job' AND subject_id=41 AND path='mention.S'",
            "DELETE FROM kb_skill WHERE concept_code='S' AND concept_name='销售'",
            "DELETE FROM job WHERE source_system='synthetic' AND id IN (40,41,42)",
        )
        real_scan = es_sync.scan

        def scoped_scan(*args, **kwargs):
            self.assertIn("terms", str(kwargs["query"]))
            return real_scan(*args, **kwargs)

        self.enterContext(patch.object(es_sync, "scan", side_effect=scoped_scan))
        keys = self.enterContext(
            patch.object(es_delta, "source_keys", wraps=es_delta.source_keys)
        )
        rebuilt = es_sync.sync(self.engine, self.settings, rebuild=True)
        self.assertEqual(rebuilt["es_jobs"], 3)
        for call in keys.call_args_list:
            self.assertLessEqual(
                len(call.kwargs["job_ids"]) + len(call.kwargs["talent_ids"]), 1
            )
        for index in (store.jobs, store.talents):
            settings = next(iter(client.indices.get_settings(index=index).values()))
            self.assertEqual(settings["settings"]["index"]["number_of_shards"], "2")

        def tick():
            return es_sync.sync(self.engine, self.settings, limit=50)

        self.assertEqual(tick()["es_jobs"], 0)
        keys.reset_mock()
        self.assertEqual(tick()["es_jobs"], 0)
        self.assertTrue(keys.called)
        self.sql("UPDATE kb_skill SET state=1 WHERE concept_code='S'")
        changed = tick()
        # These drafts do not publish skills. A reviewed hint triggers comparison,
        # but identical output must not invalidate a whole Milvus collection.
        self.assertEqual(changed["es_jobs"], 0)
        self.assertEqual(changed["es_reused"], 1)
        self.assertTrue(any(41 in c.kwargs["job_ids"] for c in keys.call_args_list))
        self.sql("UPDATE kb_skill SET catalog_revision=1 WHERE concept_code='S'")
        unchanged = tick()
        self.assertEqual(unchanged["es_jobs"], 0)
        self.assertEqual(unchanged["es_reused"], 3)
        # Change a fact *after* reading the job and before the fresh read view.
        project = es_sync.job_search.project_many

        def update_during_build(conn, docs):
            result = project(conn, docs)
            self.sql("UPDATE job SET facts_token=2 WHERE id=41")
            return result

        self.sql("UPDATE job SET facts_token=1 WHERE id=41")
        with patch.object(
            es_sync.job_search, "project_many", side_effect=update_during_build
        ):
            self.assertEqual(tick()["es_jobs"], 0)
        self.assertFalse(client.exists(index=store.jobs, id="0:41"))
        self.assertEqual(tick()["es_jobs"], 1)
        self.assertEqual(store.get(store.jobs, 41)["facts_token"], 2)
        # Expired documents may have no triggering transaction and must disappear anyway.
        client.index(
            index=store.talents,
            id="0:99",
            document={
                "talent_id": 99,
                "active": True,
                "retention_until": "2000-01-01",
                "proof_key": "x",
            },
            refresh=True,
        )
        self.sql("DELETE FROM job WHERE id=40")
        self.assertEqual(tick()["es_withdrawn"], 2)
        for index, owner in (
            (store.jobs, 40),
            (store.talents, 99),
        ):
            self.assertFalse(client.exists(index=index, id=f"0:{owner}"))
        with self.engine.connect() as conn:
            row = publication.records(conn, "job", [40])[40]
            self.assertEqual(row.es_status, "withdrawn")
            self.assertEqual(row.vector_count, 0)
