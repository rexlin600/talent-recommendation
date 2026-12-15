import unittest

from app.services.recommendation import latency
from tools.report_recommendation_latency import metrics, quantiles


class TransportObservabilityTests(unittest.TestCase):
    def test_operation_failure_reports_only_exception_class(self):
        events = []
        with latency.observe(events.append):
            trace = latency.attempt(1, "work", 100, "first")
        with self.assertRaises(ValueError):
            trace.run(int, "private argument")
        self.assertEqual(events[0]["outcome"], "ValueError")
        self.assertNotIn("private argument", str(events))

    def test_p95_is_nearest_rank_and_partial_attempts_count(self):
        self.assertEqual(quantiles(list(range(1, 41)))["95"], 38)
        row = {
            "queries": 3,
            "success": 2,
            "status": "partial",
            "same": False,
            "missing": 1,
            "extra": 0,
            "elapsed_ms": 320,
            "api_ms": 300,
            "vector_wait_ms": 275,
            "checked": 2,
            "reused": 0,
            "total": 1,
            "expected": 2,
        }
        skip = dict(
            row,
            queries=0,
            success=0,
            status="skipped",
            same=True,
            missing=0,
            elapsed_ms=60,
            vector_wait_ms=None,
        )
        observed = metrics([row, skip])
        self.assertEqual(
            (observed["n"], observed["active"], observed["over200"]), (2, 1, 1)
        )
        self.assertEqual(
            (observed["success"], observed["queries"], observed["missing"]), (2, 3, 1)
        )


class AuditScopeTests(unittest.TestCase):
    def test_quality_checks_order_proof_and_edition_separately_from_success(self):
        from tools.report_recommendation_latency import quality

        ref = {
            "sources": {"jobs": "one"},
            "stamp": {"day": "test"},
            "jobs": {
                "7": {
                    "status": "ok",
                    "queries": 3,
                    "success": 3,
                    "target": ["a", "b", "c"],
                    "ranking": ["a", "b"],
                    "evidence": ["x", "y"],
                    "grades": ["S", "A"],
                },
            },
        }
        row = ref["jobs"]["7"] | {
            "ranking": ["b", "a"],
            "evidence": ["y", "z"],
            "status": "partial",
        }
        changed = quality(ref, ref | {"jobs": {"7": row}})
        self.assertEqual(changed["changedTopThreeJobs"], [7])
        self.assertEqual(changed["missingJobs"], [7])
        self.assertEqual(changed["changedEvidence"], 1)
        self.assertEqual(changed["lost"], 0)
        self.assertEqual(changed["completeJobs"], 0)
        with self.assertRaises(ValueError):
            quality(ref, ref | {"sources": {"jobs": "other"}})
