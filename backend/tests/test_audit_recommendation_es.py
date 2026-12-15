from collections import Counter
from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import Mock

from tools.audit_recommendation_es import _CHANNELS, _compare, _failed, _ids


class ESRecommendationAuditTests(TestCase):
    def setUp(self):
        self.reference = {
            "base": {1, 2, 3},
            "hard": {1, 2},
            "occupation": {1, 2, 3},
            "position": {1, 2},
            "industry": {2, 3},
            "work_content": {3},
            "fallback": set(),
            "hard_exact": {1},
            "occupation_exact": {1, 3},
            "combined": {1, 2},
            "qualified": {1: (1, b"first")},
        }
        self.counts = Counter()

    def test_equal_sizes_cannot_hide_a_changed_identity_or_dropped_channel(self):
        actual = self.reference | {"position": {1, 3}, "qualified": {2: (1, b"second")}}
        _compare(self.reference, actual, set(), self.counts)
        self.assertEqual(self.counts["position_missing"], 1)
        self.assertEqual(self.counts["position_extra"], 1)
        self.assertEqual(self.counts["qualified_missing"], 1)
        self.assertEqual(self.counts["qualified_extra"], 1)
        self.assertTrue(_failed(self.counts))

    def test_evidence_mismatch_and_absent_controls_fail_the_audit(self):
        self.assertTrue(_failed(Counter()))
        self.assertTrue(_failed(Counter(reference_base=5, reference_fallback=5)))
        _compare(
            self.reference,
            self.reference | {"qualified": {1: (2, b"first")}},
            set(),
            self.counts,
        )
        self.assertEqual(self.counts["evidence_mismatches"], 1)
        self.assertTrue(_failed(self.counts))

    def test_coverage_counts_jobs_and_distinct_people_separately(self):
        people = set()
        for _ in range(2):
            _compare(self.reference, self.reference, set(), self.counts, people)
        self.assertEqual(self.counts["jobs_with_results"], 2)
        self.assertEqual(people, set(self.reference["qualified"]))

    def test_current_feedback_is_applied_to_the_full_reference_too(self):
        actual = {k: v - {1} for k, v in self.reference.items() if isinstance(v, set)}
        actual["qualified"] = {}
        _compare(self.reference, actual, {1}, self.counts)
        self.assertEqual(self.counts["matched_exclusions"], 1)
        self.assertFalse(_failed(self.counts))

    def test_named_queries_preserve_overlap_and_timeout_never_passes(self):
        store = SimpleNamespace(client=Mock(), talents="test")
        store.client.search.return_value = {
            "hits": {
                "total": {"value": 2},
                "hits": [
                    {"sort": [1], "matched_queries": ["position", "industry"]},
                    {"sort": [2], "matched_queries": ["fallback"]},
                ],
            }
        }
        channels = {k: set() for k in _CHANNELS}
        self.assertEqual(_ids(store, {}, channels), {1, 2})
        self.assertEqual(
            channels,
            {"position": {1}, "industry": {1}, "fallback": {2}, "work_content": set()},
        )
        store.client.search.return_value = {"timed_out": True}
        with self.assertRaises(TimeoutError):
            _ids(store, {})

    def test_replay_does_not_repeat_provider_or_lose_expansion_stats(self):
        from unittest.mock import patch

        from app.services.recommendation import milvus_live
        from app.services.recommendation.funnel import FunnelCounts
        from tools.audit_recommendation_es import _same_neighbors

        config = SimpleNamespace(
            recommendation_vector_enabled=True,
            recommendation_vector_backend="milvus",
        )
        store = SimpleNamespace(settings=config)
        doc = {"vector_count": 2}

        def collect(stats, _doc):
            stats.vector_expansions = 1
            stats.vector_queries = 2
            stats.vector_succeeded = 1
            stats.vector_status = "partial"
            stats.vector_stop = "deadline"
            return [["from-original-read"]]

        batch = Mock(start=0)
        batch.collect.side_effect = collect
        with (
            patch.object(milvus_live, "begin", return_value=batch) as begin,
            _same_neighbors(store, doc, self.counts),
        ):
            for _ in range(3):
                replay = milvus_live.begin(config, doc)
                stats = FunnelCounts()
                lanes = replay.collect(stats, doc)
                self.assertEqual(lanes, [["from-original-read"]])
                self.assertEqual(stats.vector_expansions, 1)
                self.assertEqual(stats.vector_stop, "deadline")
        begin.assert_called_once()
        batch.collect.assert_called_once()
        self.assertEqual(self.counts["routes_vector_degraded"], 1)
        self.assertEqual(self.counts["routes_vector_queries"], 2)
