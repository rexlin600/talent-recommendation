"""Exercise benchmark reporting without contacting or changing an ES cluster."""

import unittest
from types import SimpleNamespace
from unittest.mock import patch

from app.services.recommendation import es_live
from app.services.recommendation.es_rank import Checks
from tools.benchmark_recommendation_es import _measure, _summary, _timings


class BenchmarkTests(unittest.TestCase):
    def test_first_is_independent_and_only_off_bypasses_memo(self):
        cache = Checks()
        args = SimpleNamespace(
            job_id=1,
            jobs=[],
            pages=[1],
            page_size=20,
            clients=2,
            rounds=1,
            sets=["focus"],
        )

        def post(*args, **kwargs):
            found = cache.get("token") is not es_live.MISS
            cache.put("token", "hard")
            funnel = {
                "elapsedMs": 4,
                "reusedCount": int(found),
                "checkedCount": int(not found),
                "phaseMs": {"match": 2.5},
                "searchMs": {"recall": 1.25},
                "earlyHardCount": 5,
                "earlyOccupationCount": 3,
                "rankInputCount": 2,
                "proofCount": int(not found),
            }
            data = {"items": [], "total": 0, "pageNo": 1, "funnel": funnel}
            return SimpleNamespace(status_code=200, json=lambda: {"data": data})

        api = SimpleNamespace(post=post)
        with patch.object(es_live, "memo", cache):
            args.memo = "off"
            report = _measure(api, args)
            self.assertIs(cache.get("token"), es_live.MISS)
            self.assertEqual(report["memo"], "off")
            first = report["first"]["timings"]
            self.assertEqual(first["early_hard_count"], 5)
            self.assertEqual(first["early_occupation_count"], 3)
            self.assertEqual(first["rank_input_count"], 2)
            self.assertEqual(first["outside_funnel_ms"], first["end_to_end_ms"] - 4)
            group = report["sets"]["focus"]["timings"]
            self.assertEqual(group["proof_count"], {"n": 3, "p50": 1, "p95": 1})
            self.assertEqual(group["reused_count"]["p95"], 0)
            self.assertEqual(group["phase_ms"]["match"]["p50"], 2.5)
            self.assertEqual(group["search_ms"]["recall"]["p95"], 1.25)
            args.memo = "on"
            report = _measure(api, args)
            self.assertEqual(report["first"]["timings"]["reused_count"], 0)
            self.assertEqual(
                report["sets"]["focus"]["timings"]["reused_count"]["p50"], 1
            )
            self.assertEqual(cache.get("token"), "hard")

    def test_off_rejects_reused_or_unverifiable_samples(self):
        for fields in ({"reused_count": 1}, {}):
            with self.assertRaisesRegex(RuntimeError, "reused_count"):
                _timings({"elapsed_ms": 1, **fields}, 2, "off")

    def test_optional_phases_and_nearest_rank(self):
        rows = [{"phase_ms": {"read": i}} for i in range(1, 21)]
        rows.append({"phase_ms": {}})
        self.assertEqual(
            _summary(rows)["phase_ms"]["read"], {"n": 20, "p50": 10.5, "p95": 19}
        )
