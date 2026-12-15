"""Retrieval limits must not become eligibility decisions."""

import unittest
from datetime import date
from unittest.mock import Mock

from app.exception.errors import BusinessError
from app.services.recommendation import es_bitmaps, es_live
from app.services.recommendation.es_gates import GATE_VERSION, reject_queries
from app.services.recommendation.job_fit import Criterion
from tests.test_compiled_serving import record


class MembershipTests(unittest.TestCase):
    def test_split_owner_list_is_still_one_route_for_the_bitmap(self):
        engine = es_bitmaps.BitmapEngine(
            [{"talent_id": owner} for owner in [1, 10001, 10002]]
        )
        query = es_live._owner_lane("skill", list(range(1, 10002)))
        self.assertEqual(query["bool"]["_name"], "skill")
        self.assertEqual(len(query["bool"]["should"]), 2)
        self.assertEqual(engine.mask(query), 0b011)

    def test_local_skill_and_hint_membership_passes_old_vote_threshold(self):
        snap = es_bitmaps.Snapshot(
            [record(i, skills=["a"], skill_hints=["b"]) for i in range(1, 103)]
        )
        result = snap.skills({"match_all": {}}, ["a"], ["b"])
        self.assertEqual(
            result, {"skill": list(range(1, 103)), "skill_hint": list(range(1, 103))}
        )

    def test_pit_pages_use_the_complete_sort_tuple_and_fail_closed(self):
        client = Mock()
        first = {"pit_id": "new", "hits": {"hits": [{"_id": "1", "sort": [2, 1, 7]}]}}
        params = {
            "size": 1,
            "sort": ["_score", {"talent_id": "asc"}],
            "query": {"match_all": {}},
        }
        client.search.side_effect = [{"hits": {"hits": []}}, {"timed_out": True}]
        self.assertEqual(
            es_live._all_ranked_ids(client, {"id": "old"}, "skill", params, first), [1]
        )
        self.assertEqual(client.search.call_args.kwargs["search_after"], [2, 1, 7])
        self.assertEqual(client.search.call_args.kwargs["pit"]["id"], "new")
        with self.assertRaises(BusinessError):
            es_live._all_ranked_ids(client, {"id": "old"}, "skill", params, first)

    def test_stage_03_defers_missing_required_residence_to_05(self):
        rule = Criterion("现居广州", True, "广州", "current_location", ref="440100")
        today = date(2026, 1, 1)
        missing = {
            "tenant_id": 0,
            "active": True,
            "gate_version": GATE_VERSION,
            "gate_denials": ["residence"],
        }
        engine = es_bitmaps.BitmapEngine(
            [missing, dict(missing, gate_denials=[], gate_regions=["310000"])]
        )
        _, pre = es_live._prefilter({}, today, [], [rule])
        self.assertEqual(engine.mask(pre), 1)
        self.assertTrue(any(engine.mask(q) & 1 for q in reject_queries([rule], today)))
