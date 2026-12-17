"""In-process failure boundaries and optional real Redis consumer-group replay."""

import os
from collections import Counter
from unittest import TestCase, skipUnless
from unittest.mock import Mock, patch
from urllib.parse import urlsplit
from uuid import uuid4

from sqlalchemy import create_engine, event

from app.core.config import Settings
from app.core.redis.connection import create_redis
from app.core.search.events import changed, publish, search_transaction, stream_key
from app.core.vector import prepare_row
from app.services.search import streams, vector_sync
from app.services.search.es_sync import _material_hash, _same_edition
from tests.test_milvus_store import segment


class CommitTests(TestCase):
    def setUp(self):
        self.sender = Mock()
        self.engine = create_engine(
            "sqlite://", execution_options={"search_sender": self.sender}
        )
        self.addCleanup(self.engine.dispose)

    def test_only_after_successful_commit_and_coalesced(self):
        order = []
        event.listen(self.engine, "commit", lambda c: order.append("commit"))
        self.sender.side_effect = lambda changes: order.append(changes)
        with search_transaction(self.engine) as conn:
            changed(conn, "job", 1)
            changed(conn, "talent", 1)
            changed(conn, "job", 1)
            self.assertFalse(order)
        self.assertEqual(order, ["commit", {("job", 1), ("talent", 1)}])

    def test_rollback_and_commit_failure_do_not_leak_into_pooled_connections(self):
        with self.engine.connect() as conn:
            with self.assertRaises(ValueError), search_transaction(conn):
                changed(conn, "talent", 1)
                raise ValueError
            with search_transaction(conn):
                pass
        event.listen(self.engine, "commit", Mock(side_effect=ValueError()))
        with self.assertRaises(ValueError), search_transaction(self.engine) as conn:
            changed(conn, "job", 1)
        self.sender.assert_not_called()

    def test_redis_failure_cannot_undo_a_successful_write(self):
        self.sender.side_effect = RuntimeError("secret")
        with (
            self.assertLogs("app.core.search.events") as logs,
            search_transaction(self.engine) as conn,
        ):
            conn.exec_driver_sql("CREATE TABLE t(id)")
            conn.exec_driver_sql("INSERT INTO t VALUES (1)")
            changed(conn, "job", 1)
        self.assertNotIn("secret", str(logs.output))
        with self.engine.connect() as conn:
            self.assertEqual(conn.exec_driver_sql("SELECT id FROM t").scalar(), 1)


class ConsumerTests(TestCase):
    def setUp(self):
        self.settings = Settings(
            _env_file=None,
            recommendation_es_prefix="test",
            redis_url="redis://localhost",
            elasticsearch_url="local",
            vector_index_enabled=True,
        )
        self.redis = self.enterContext(
            patch.object(streams, "create_redis")
        ).return_value.__enter__.return_value
        self.pipe = self.redis.pipeline.return_value.__enter__.return_value
        self.redis.xautoclaim.side_effect = [[b"0-0", [], []], [b"0-0", [], []]]
        self.redis.xreadgroup.side_effect = [
            [(b"test:search:job", [(b"1-0", {b"id": b"5"}), (b"2-0", {b"id": b"5"})])],
            [],
        ]
        self.es = self.enterContext(
            patch.object(streams.es_sync, "sync", return_value={})
        )
        self.vector = self.enterContext(
            patch.object(streams.vector_sync, "sync", return_value={})
        )
        self.pipe.execute.return_value = [2, 2]

    def test_duplicate_owners_use_one_fresh_read_and_ack_both(self):
        self.assertEqual(streams.consume(None, self.settings)["acknowledged"], 2)
        self.es.assert_called_once_with(None, self.settings, domain="job", owners=[5])
        self.vector.assert_called_once_with(
            None, self.settings, domain="job", owners=[5], previous_resume_ids=()
        )
        self.pipe.xack.assert_called_once_with(
            "test:search:job", streams.GROUP, b"1-0", b"2-0"
        )

    def test_vector_error_retains_pending(self):
        self.vector.return_value = {"failed": 1}
        self.assertEqual(streams.consume(None, self.settings)["deferred"], 2)
        self.pipe.xack.assert_not_called()

    def test_superseded_es_does_not_deliver(self):
        self.es.return_value = {"es_deferred": 1}
        streams.consume(None, self.settings)
        self.vector.assert_not_called()
        self.pipe.xack.assert_not_called()

    def test_no_vector_backend(self):
        self.settings.vector_index_enabled = False
        streams.consume(None, self.settings)
        self.vector.assert_not_called()
        self.pipe.xack.assert_called_once()


@skipUnless(os.getenv("SEARCH_REDIS_TEST") == "1", "Needs loopback Redis")
class RedisTests(TestCase):
    def test_real_retry_after_consumer_exit(self):
        cfg = Settings(
            recommendation_es_prefix="test_stream_" + uuid4().hex,
            vector_index_enabled=True,
        )
        self.assertIn(
            urlsplit(cfg.redis_url.get_secret_value()).hostname,
            ("localhost", "127.0.0.1", "::1"),
        )
        redis = self.enterContext(create_redis(cfg))
        key = stream_key(cfg, "talent")
        self.addCleanup(redis.delete, key, stream_key(cfg, "job"))
        publish(cfg, {("talent", 5)})
        publish(cfg, {("talent", 5)})
        with (
            patch.object(streams.es_sync, "sync", return_value={}),
            patch.object(
                streams.vector_sync, "sync", return_value={"failed": 1}
            ) as deliver,
        ):
            self.assertEqual(streams.consume(None, cfg)["deferred"], 2)
            self.assertEqual(redis.xpending(key, streams.GROUP)["pending"], 2)
            deliver.return_value = {}
            with patch.object(streams, "RETRY_MS", 0):
                self.assertEqual(streams.consume(None, cfg)["acknowledged"], 2)
            self.assertEqual(redis.xpending(key, streams.GROUP)["pending"], 0)
            self.assertEqual(redis.xlen(key), 0)


class VectorDeliveryTests(TestCase):
    def setUp(self):
        self.store = Mock(settings=Settings(_env_file=None))
        self.vectors = Mock()
        self.doc = {
            "talent_id": 1,
            "generation": 1,
            "source_key": "abc",
            "source_resume_ids": [11],
            "active": True,
            "vector_count": 1,
        }
        self.row = prepare_row(self.store.settings, "talent", segment())
        self.hit = {"_id": "1", "_source": self.doc, "found": True}
        self.store.client.mget.return_value = {"docs": [self.hit]}
        self.inputs = self.enterContext(
            patch.object(vector_sync, "vector_inputs", return_value=[segment()])
        )
        self.counts = Counter()

    def deliver(self):
        vector_sync._deliver(self.store, self.vectors, "talent", [1], self.counts)

    def test_unchanged_edition_skips_embedding(self):
        self.vectors.query.return_value = [self.row]
        self.deliver()
        self.vectors.upsert.assert_not_called()
        self.vectors.withdraw.assert_not_called()

    def test_late_encoder_cannot_overwrite_new_generation(self):
        self.vectors.query.return_value = []

        def encode(domain, rows, *, guard):
            self.hit["_source"] = self.doc | {"generation": 2}
            guard()
            self.fail("stale publication was allowed")

        self.vectors.upsert.side_effect = encode
        with self.assertRaisesRegex(vector_sync.VectorError, "superseded"):
            self.deliver()

    def test_incomplete_read_does_not_withdraw(self):
        self.store.client.mget.return_value = {
            "docs": [{"_id": "1", "error": "timeout"}]
        }
        with self.assertRaises(vector_sync.VectorError):
            self.deliver()
        self.vectors.withdraw.assert_not_called()

    def test_extra_experience_is_removed_without_touching_current_ones(self):
        old = prepare_row(self.store.settings, "talent", segment(experience_id=12))
        self.vectors.query.side_effect = [[self.row, old], [self.row]]
        self.deliver()
        self.vectors.withdraw.assert_called_once_with("talent", {old["id"]})
        self.vectors.upsert.assert_not_called()
        self.assertEqual(self.counts["vector_owners"], 1)

    def test_orphan_removal_preserves_transferred_resumes(self):
        self.store.client.search.return_value = {
            "_shards": {"failed": 0},
            "hits": {
                "total": {"value": 1, "relation": "eq"},
                "hits": [{"_source": {"source_resume_ids": [14]}}],
            },
        }
        self.vectors.query.side_effect = [[self.row], []]
        vector_sync._retire_orphans(
            self.store, self.vectors, {11, 14}, self.counts, 32, None
        )
        self.assertEqual(self.vectors.query.call_args_list[0].args[1], {11})
        self.vectors.withdraw.assert_called_once_with("talent", [self.row["id"]])
        self.assertEqual(self.counts["vector_owners"], 1)

    def test_partial_ownership_search_cannot_retire_orphans(self):
        self.store.client.search.return_value = {
            "_shards": {"failed": 0},
            "hits": {"total": {"relation": "gte", "value": 0}, "hits": []},
        }
        with self.assertRaises(vector_sync.VectorError):
            vector_sync._retire_orphans(
                self.store, self.vectors, {11}, self.counts, 32, None
            )
        self.vectors.withdraw.assert_not_called()

    def test_readback_mismatch_is_never_accepted(self):
        self.vectors.query.return_value = []
        self.vectors.upsert.return_value = 1
        with self.assertRaisesRegex(vector_sync.VectorError, "read-back"):
            self.deliver()
        self.assertFalse(self.counts)

    def test_invalid_source_is_not_allowed_to_erase_vectors(self):
        self.inputs.return_value = []
        with self.assertRaises(vector_sync.VectorError):
            self.deliver()
        self.vectors.withdraw.assert_not_called()

    def test_knowledge_only_recheck_preserves_editions(self):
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
