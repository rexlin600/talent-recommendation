import json
import unittest
from unittest.mock import Mock, patch

from app.services.recommendation.compiled_match import MatchPlan, prepare_facts
from tests.test_compiled_match import JOB, SECTOR, TODAY, person
from tests.test_recommendation_experience_proof import work
from tools.profile_recommendation_rules import RuleStats, _ready_jobs


class ProfileTests(unittest.TestCase):
    def test_metrics_aggregate_without_evidence_or_names(self):
        stats = RuleStats([SECTOR])
        plan = MatchPlan(JOB, [SECTOR], set(), observe=stats.observe)
        for label in ("快消品", "其他"):
            facts = person(work(role="销售", sector=label))
            plan.evaluate(prepare_facts(facts), None, TODAY)
        (row,) = stats.report()
        self.assertEqual(row["calls"], 2)
        self.assertEqual(row["supported_with_source"], 1)
        self.assertEqual(row["hard_fail"], 1)
        self.assertGreaterEqual(row["elapsed_ms"], 0)
        self.assertFalse({"talent_id", "evidence", "name", "record_id"} & row.keys())
        self.assertNotIn("快消品", json.dumps(row, ensure_ascii=False))

    def test_all_ready_jobs_scroll_past_first_page(self):
        store = Mock()
        store.now = None
        pages = [
            {"hits": [{"_id": str(i), "sort": [i]} for i in range(1, 501)]},
            {"hits": [{"_id": "501", "sort": [501]}]},
        ]
        with patch(
            "tools.profile_recommendation_rules.es_jobs._search", side_effect=pages
        ) as search:
            self.assertEqual(list(_ready_jobs(store)), list(range(1, 502)))
            self.assertEqual(search.call_args.kwargs["search_after"], [500])
