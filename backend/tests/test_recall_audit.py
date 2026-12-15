"""Integrity checks for the two-version recommendation audit."""

import json
import unittest
from types import SimpleNamespace
from unittest.mock import Mock, patch

from tools import recall_job_fixture
from tools.compare_recall_depth import compare


def observation(recommended):
    return {
        "stamp": {"day": "2026-01-01", "check": "same-secret"},
        "sources": {"jobs": "fixed"},
        "timeout_ms": 320,
        "jobs": {
            "21": {
                "base": 3,
                "passed": 2,
                "prefiltered": ["private-person", "other-person"],
                "candidate_count": 1,
                "target": ["private-person"],
                "recalled": ["private-person"],
                "ranking": ["private-person"] if recommended else [],
                "missing_visibility": [],
                "missing_hard": [],
                "missing_recall": [],
                "missing_early": [] if recommended else ["private-person"],
                "missing_final": [],
                "channels": {"lexical": 1},
                "status": "ok",
                "stop": None,
                "classified_hard": 0,
                "classified_occupation": int(not recommended),
                "hard_false": 0,
                "queries": 1,
                "success": 1,
                "expansions": 0,
                "semantic_verified": 0,
            }
        },
    }


class RecallAuditTests(unittest.TestCase):
    def test_candidate_recalled_but_not_retained_is_counted_once(self):
        audit = compare(observation(False), observation(True))
        self.assertEqual(audit["before"]["unionReference"], 1)
        self.assertEqual(audit["before"]["missing"]["missing_early"], 1)
        self.assertEqual(audit["changes"]["ranking"]["added"], 1)
        self.assertEqual(audit["changes"]["recalled"]["added"], 0)
        self.assertNotIn("private-person", json.dumps(audit))
        self.assertNotIn("same-secret", json.dumps(audit))

    def test_no_mixed_snapshots_deadlines_or_orphans(self):
        for replacement in ({"stamp": {}}, {"timeout_ms": 5000}, {"sources": {}}):
            with self.assertRaises(ValueError):
                compare(observation(False), observation(True) | replacement)
        invalid = observation(True)
        invalid["jobs"]["21"]["recalled"] = []
        with self.assertRaises(ValueError):
            compare(observation(False), invalid)

    def test_diagnostic_replay_cannot_be_reported_as_live(self):
        with self.assertRaisesRegex(ValueError, "Mixed"):
            compare(observation(False), observation(True) | {"mode": "fixed"})

    def test_copy_is_discarded_and_original_index_restored_on_failure(self):
        client = Mock()
        client.indices.get_settings.return_value = {
            "original": {"settings": {"index": {"number_of_shards": "1"}}}
        }
        client.indices.get_mapping.return_value = {"original": {"mappings": {}}}
        store = SimpleNamespace(
            client=client,
            jobs="original",
            settings=SimpleNamespace(elasticsearch_url="http://localhost:9200"),
        )
        with (
            patch.object(recall_job_fixture, "_read", return_value={"0:1": {}}),
            patch.object(
                recall_job_fixture, "streaming_bulk", return_value=[(True, {})]
            ),
            self.assertRaisesRegex(RuntimeError, "interrupted"),
            recall_job_fixture.job_fixture(store, {"1": {}}, "copy"),
        ):
            temp = store.jobs
            self.assertNotEqual(temp, "original")
            raise RuntimeError("interrupted")
        self.assertEqual(store.jobs, "original")
        client.indices.delete.assert_called_once_with(index=temp)

    def test_replay_omits_source_text_and_recovers_only_the_published_job_generation(
        self,
    ):
        from tools.audit_recall_depth import _lane_file, _load_lanes

        capture = {
            "3": {
                "generation": 7,
                "digest": "edition",
                "counters": {},
                "rows": [
                    [
                        {
                            "job_segment_id": "a",
                            "query_type": "work",
                            "job_input_hash": "b" * 64,
                            "query_text": "private job",
                            "embedding_text": "private talent",
                            "source_fields": {"locator": "private pointer"},
                            "subject_name": "private name",
                            "rank": 1,
                        }
                    ]
                ],
            }
        }
        output = _lane_file(capture)
        self.assertNotIn("private", json.dumps(output))
        settings = SimpleNamespace(
            dashscope_embedding_model="m", vector_embedding_version="v"
        )
        row = {
            "job_id": 3,
            "id": "a",
            "input_hash": "b" * 64,
            "embedding_text": "private job",
            "generation": 7,
            "model_version": "m",
            "embedding_version": "v",
        }
        with patch("app.core.vector.VectorStore") as mock:
            store = mock.return_value.__enter__.return_value
            store.query.return_value = [row | {"generation": 6}]
            with self.assertRaisesRegex(ValueError, "Unavailable"):
                _load_lanes(settings, output)
            store.query.return_value = [row]
            result = _load_lanes(settings, output)
            self.assertEqual(result["3"]["rows"][0][0]["query_text"], "private job")
            store.search.assert_not_called()
