"""Offline tests of the read-only three-way reconciliation and bounded publisher."""

import json
from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import Mock, patch

from app.core.config import Settings
from app.core.vector import prepare_row
from tests.test_milvus_store import segment
from tools.audit_vectors import _compare, audit, failed
from tools.sync_vectors import deliver


class VectorAuditTests(TestCase):
    def setUp(self):
        self.settings = Settings(_env_file=None)
        self.receipt = {
            "entity_id": 1,
            "generation": 1,
            "es_generation": 1,
            "vector_generation": 1,
            "es_status": "ready",
            "vector_status": "ready",
            "vector_count": 1,
            "withdrawn": False,
        }
        self.row = prepare_row(self.settings, "talent", segment())

    def compare(self, *rows, receipt=None):
        result = _compare(
            self.settings, "talent", [receipt or self.receipt], {1: [segment()]}, rows
        )
        self.assertNotIn("SQL", json.dumps(result))
        return result

    def test_replayed_provenance_can_change_only_the_timestamp(self):
        result = self.compare(self.row | {"updated_at": 10})
        self.assertFalse(failed(result))
        self.assertEqual(result["verified"], 1)
        for field in (
            "scope_id",
            "embedding_text",
            "scope_type",
            "profile_version",
            "input_hash",
        ):
            mismatch = self.compare(self.row | {field: None})
            self.assertTrue(failed(mismatch))
            self.assertEqual(mismatch["provenance_mismatch"], 1)

    def test_equal_counts_cannot_mask_old_generation_or_unacknowledged_inputs(self):
        stale = prepare_row(self.settings, "talent", segment(generation=0))
        report = self.compare(stale, receipt=self.receipt | {"vector_generation": 0})
        self.assertEqual(report["provenance_mismatch"], 1)
        self.assertEqual(report["unacknowledged"], 1)
        self.assertTrue(failed(report))
        report = self.compare(self.row, receipt=self.receipt | {"vector_count": 2})
        self.assertEqual(report["source_mismatch"], 1)

    def test_withdrawal_requires_no_live_rows(self):
        removed = self.receipt | {
            "es_status": "withdrawn",
            "vector_status": "withdrawn",
            "vector_count": 0,
            "withdrawn": True,
        }
        self.assertFalse(failed(_compare(self.settings, "talent", [removed], {}, [])))
        self.assertTrue(
            failed(_compare(self.settings, "talent", [removed], {}, [self.row]))
        )

    def test_orphan_scopes_and_concurrent_edits(self):
        connection, vectors = Mock(), Mock()
        store = SimpleNamespace(settings=self.settings)
        connection.execute.return_value.mappings.return_value = [self.receipt]
        vectors.manifest.return_value = {"known": (1,), "unknown": (2,)}
        vectors.query.return_value = [self.row]
        with patch("tools.audit_vectors.source_inputs", return_value={1: [segment()]}):
            report = audit(connection, store, vectors, "talent")
            self.assertEqual(report["orphan_scopes"], 1)
            self.assertTrue(failed(report))
            vectors.manifest.side_effect = [{}, {"changed": (2,)}]
            with self.assertRaisesRegex(RuntimeError, "changed during"):
                audit(connection, store, vectors, "talent")
        vectors.ensure.assert_not_called()
        vectors.withdraw.assert_not_called()
        vectors.upsert.assert_not_called()


class SyncVectorsTests(TestCase):
    @patch("tools.sync_vectors.sync")
    def test_bounded_delivery_uses_worker_and_stops_on_partial_batch(self, worker):
        settings = SimpleNamespace(
            vector_index_enabled=True,
            elasticsearch_url="local",
            recommendation_es_prefix="test",
        )
        worker.side_effect = [{"vector_owners": 2}, {"vector_owners": 1}]
        self.assertEqual(
            deliver(None, settings, limit=2, batches=5)["vector_owners"], 3
        )
        self.assertEqual(worker.call_count, 2)
        worker.assert_called_with(None, settings, limit=2)

    @patch("tools.sync_vectors.sync")
    def test_disabled_or_unavailable_delivery_is_never_silent(self, worker):
        settings = SimpleNamespace(vector_index_enabled=False)
        with self.assertRaises(ValueError):
            deliver(None, settings)
        worker.assert_not_called()
        settings = SimpleNamespace(
            vector_index_enabled=True,
            elasticsearch_url="local",
            recommendation_es_prefix="test",
        )
        worker.return_value = {"deferred": 1}
        self.assertEqual(deliver(None, settings, batches=5)["deferred"], 1)
        worker.assert_called_once()
