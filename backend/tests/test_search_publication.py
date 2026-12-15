"""Crash boundaries between MySQL, ES refresh/alias switch and Milvus delivery."""

from datetime import datetime, timedelta
from unittest import TestCase
from unittest.mock import Mock, patch

from sqlalchemy import create_engine

from app.services.search import publication as pub
from app.services.search import vector_sync
from app.services.search.es_sync import _material_hash, _same_edition


class SearchPublicationTests(TestCase):
    now = datetime(2026, 12, 14, 12)

    def setUp(self):
        self.engine = create_engine("sqlite://")
        self.addCleanup(self.engine.dispose)
        with self.engine.begin() as conn:
            conn.exec_driver_sql("""CREATE TABLE sys_search_publication (
                domain TEXT,tenant_id INTEGER,entity_id INTEGER,source_key TEXT,
                observed_key TEXT,material_hash TEXT,source_generation INTEGER,
                generation INTEGER,withdrawn INTEGER,es_status TEXT,vector_status TEXT,
                es_generation INTEGER DEFAULT 0,vector_generation INTEGER DEFAULT 0,
                vector_count INTEGER,failures INTEGER,retry_at DATETIME,last_error TEXT,
                updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (domain,tenant_id,entity_id))""")
            conn.exec_driver_sql("""CREATE TABLE sys_talent_search_refresh (
                talent_id INTEGER PRIMARY KEY, generation INTEGER, applied_generation INTEGER,
                vector_applied_generation INTEGER)""")
            conn.exec_driver_sql(
                "INSERT INTO sys_talent_search_refresh VALUES(1,3,0,0)"
            )

    def stage(
        self,
        generation,
        *,
        withdraw=False,
        count=1,
        enabled=True,
        ack=True,
        domain="talent",
    ):
        items = pub.stage(
            self.engine,
            domain,
            {}
            if withdraw
            else {1: {"source_key": str(generation), "vector_count": count}},
            {1} if withdraw else set(),
            generation,
            {1: 3},
            {1: "material"},
        )
        if ack:
            pub.acknowledge_es(self.engine, items, enabled=enabled)
        return items[0]

    def record(self, domain="talent"):
        with self.engine.connect() as conn:
            return pub.records(conn, domain, [1])[1]

    def due(self, delta=0):
        with self.engine.connect() as c:
            return pub.pending(c, self.now + timedelta(seconds=delta), 20)

    def test_only_refreshed_es_editions_enable_async_publication(self):
        item = self.stage(7, ack=False)
        self.assertFalse(self.due())
        pub.acknowledge_es(self.engine, [item], enabled=True)
        self.assertEqual(self.due()[0].generation, 7)
        with self.engine.connect() as c:
            self.assertEqual(
                c.exec_driver_sql(
                    "SELECT applied_generation,vector_applied_generation FROM sys_talent_search_refresh"
                ).one(),
                (3, 0),
            )
        self.stage(8, enabled=False)
        self.assertFalse(self.due())
        self.assertEqual(self.record().vector_status, "disabled")

    def test_retries_keep_the_lexical_edition_and_never_store_exception_text(self):
        self.stage(2)
        old = self.record()
        with self.engine.begin() as c:
            pub.failed(c, old, self.now, RuntimeError("secret source text"))
        row = self.record()
        self.assertEqual(
            (row.es_status, row.es_generation, row.vector_status, row.last_error),
            ("ready", 2, "failed", "RuntimeError"),
        )
        self.assertEqual(self.due(9), [])
        self.assertEqual(self.due(10)[0].generation, 2)
        with self.engine.begin() as c:
            self.assertTrue(pub.complete(c, row))
        self.assertEqual(self.record().vector_generation, 2)
        self.assertIsNone(self.record().retry_at)

    def test_dragging_old_ack_and_retry_cannot_resurrect_a_withdrawn_owner(self):
        self.stage(2)
        old = self.record()
        self.stage(3, withdraw=True)
        pub.acknowledge_es(self.engine, [old], enabled=True)
        with self.engine.begin() as c:
            self.assertFalse(pub.complete(c, old))
            pub.failed(c, old, self.now, ValueError())
        [current] = self.due()
        self.assertTrue(current.withdrawn)
        self.assertEqual(current.es_status, "withdrawn")
        self.assertEqual(current.vector_count, 0)
        with self.engine.begin() as c:
            pub.complete(c, current)
        self.assertEqual(self.record().vector_status, "withdrawn")

    def test_equal_numeric_ids_are_disjoint_and_dirty_new_editions_stay_due(self):
        item = self.stage(1, ack=False)
        self.stage(4, domain="job")
        with self.engine.begin() as c:
            c.exec_driver_sql("UPDATE sys_talent_search_refresh SET generation=4")
        pub.acknowledge_es(self.engine, [item], enabled=True)
        with self.engine.begin() as c:
            pub.complete(c, item)
            self.assertEqual(
                c.exec_driver_sql(
                    "SELECT applied_generation,vector_applied_generation FROM sys_talent_search_refresh"
                ).one(),
                (0, 0),
            )
        self.assertEqual([r.domain for r in self.due()], ["job"])

    def test_empty_publication_retires_only_older_rows_without_embedding(self):
        self.stage(8, count=0)
        v = Mock()
        v.query.return_value = [
            {"talent_id": 1, "generation": 7},
            {"talent_id": 1, "generation": 9},
        ]
        counters = {"vector_owners": 0, "vector_scopes": 0, "deferred": 0}
        vector_sync._deliver(self.engine, Mock(), v, "talent", 0, self.due(), counters)
        v.upsert.assert_not_called()
        v.withdraw.assert_called_once_with("talent", 0, 1, before=8)
        self.assertEqual(self.record().vector_status, "empty")

    def test_late_encoder_cannot_overwrite_a_superseding_edition(self):
        self.stage(4)
        vectors = Mock()

        def finish_encoding(domain, rows, *, guard):
            self.stage(5)
            guard()
            self.fail("stale publisher was allowed to write")

        vectors.upsert.side_effect = finish_encoding
        with (
            patch.object(vector_sync, "source_inputs", return_value={1: [{}]}),
            patch.object(vector_sync, "prepare_row", return_value={"id": "stable"}),
            self.assertRaisesRegex(vector_sync.VectorError, "superseded"),
        ):
            vector_sync._deliver(
                self.engine, Mock(), vectors, "talent", 0, self.due(), {}
            )
        vectors.withdraw.assert_not_called()
        self.assertEqual(self.record().generation, 5)
        self.assertEqual(self.record().vector_status, "pending")

    def test_incomplete_detail_or_milvus_readback_is_never_acknowledged(self):
        self.stage(4)
        vectors = Mock()
        counters = {"failed": 0}
        with (
            patch.object(vector_sync, "source_inputs", return_value={}),
            patch.object(vector_sync, "database_now", return_value=self.now),
            self.assertLogs(vector_sync.logger),
        ):
            vector_sync._deliver(
                self.engine, Mock(), vectors, "talent", 0, self.due(), counters
            )
        self.assertEqual(self.record().vector_status, "failed")
        vectors.upsert.assert_not_called()
        vectors.query.return_value = []
        vectors.upsert.return_value = 1
        with (
            patch.object(vector_sync, "source_inputs", return_value={1: [{}]}),
            patch.object(vector_sync, "prepare_row", return_value={"id": "required"}),
            self.assertRaises(vector_sync.VectorError),
        ):
            vector_sync._deliver(
                self.engine, Mock(), vectors, "talent", 0, self.due(11), counters
            )
        self.assertEqual(self.record().vector_generation, 0)
        vectors.withdraw.assert_not_called()

    def test_repeated_missing_es_details_request_source_republication(self):
        self.stage(4)
        vectors = Mock()
        with (
            patch.object(vector_sync, "source_inputs", return_value={}),
            patch.object(vector_sync, "database_now", return_value=self.now),
            self.assertLogs(vector_sync.logger),
        ):
            for delay in (0, 11):
                vector_sync._deliver(
                    self.engine,
                    Mock(),
                    vectors,
                    "talent",
                    0,
                    self.due(delay),
                    {"failed": 0},
                )
        row = self.record()
        self.assertEqual((row.es_status, row.vector_status), ("pending", "waiting"))
        self.assertFalse(self.due(3600))
        vectors.withdraw.assert_not_called()
        self.stage(5)
        self.assertEqual(self.due()[0].generation, 5)

    def test_knowledge_only_recheck_preserves_receipt_if_material_unchanged(self):
        self.stage(3)
        pub.observe(self.engine, {1: self.record()}, {1: "new-input"})
        current = self.record()
        self.assertEqual(
            (current.generation, current.source_key, current.observed_key),
            (3, "3", "new-input"),
        )
        self.assertTrue(
            _same_edition(
                {"status": 2, "facts_token": 3}, {"status": 2, "facts_token": 3}
            )
        )
        self.assertFalse(
            _same_edition(
                {"status": 2, "facts_token": 3}, {"status": 2, "facts_token": 4}
            )
        )
        self.assertFalse(_same_edition({"status": 2}, None))

    def test_content_digest_keeps_model_terms_sources_and_actual_quoted_text(self):
        def key(version=1, token=1, text="a", fmt="model"):
            return _material_hash(
                "job",
                {
                    "facts_token": token,
                    "generation": version,
                    "lexicon_version": version,
                    "header": {"comparison_lexicon_version": version},
                    "execution_plan": {"seal": str(version)},
                    "duties": [{"text": text}],
                },
                fmt,
            )

        self.assertEqual(key(), key(2))
        self.assertNotEqual(key(), key(text="b"))
        self.assertNotEqual(key(), key(token=2))
        self.assertNotEqual(key(), key(fmt="new-model"))
