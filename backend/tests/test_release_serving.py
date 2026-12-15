"""Guard the same-PIT fast path and receipt boundary without a running cluster."""

import unittest
from types import SimpleNamespace
from unittest.mock import Mock, patch

from app.exception.errors import BusinessError
from app.schemas.recommendation.workspace import RecommendationCandidate
from app.services.recommendation import es_bitmaps as bm
from app.services.recommendation import es_publication as pub
from app.services.recommendation import es_windows
from app.services.recommendation.es_live import _extra
from tests.test_compiled_serving import page, record
from tests.test_recommendation_es_windows import _candidate


class RosterTests(unittest.TestCase):
    def test_increment_requires_contiguous_edition_and_no_unreported_write(self):
        old = pub.Publication("physical-7", "v1", None, None, 2, 5, 1)
        new = pub.Publication("physical-7", "v2", "v1", (2, 3), 2, 8, 1)
        snap = bm.Snapshot([record(1) | {"_seq_no": 4}, record(2)], publication=old)
        client = Mock()
        client.search.return_value = page(record(3) | {"_seq_no": 8})
        updated = bm._increment(client, {"id": "pit"}, snap, new)
        self.assertEqual(updated.owners, [1, 3])
        self.assertEqual(updated.witness, ("physical-7", "3", 8, 1))
        self.assertEqual(snap.owners, [1, 2])
        self.assertEqual(client.search.call_args.kwargs["size"], 2)
        client.search.return_value = page(
            record(1) | {"_seq_no": 7}, record(3) | {"_seq_no": 8}
        )
        self.assertIsNone(bm._increment(client, {"id": "pit"}, snap, new))
        missing = pub.Publication("physical-7", "v3", "v2", (3,), 2, 10, 1)
        self.assertIsNone(bm._increment(client, {"id": "pit"}, snap, missing))
        self.assertEqual(client.search.call_count, 2)

    def test_skills_match_distinct_code_then_practice_then_owner_order(self):
        snap = bm.Snapshot(
            [
                record(5, skills=["b", "a", "a"], skill_hints=["s"]),
                record(3, skills=["a"], practiced_skills=["a"], skill_hints=["s"]),
                record(2, skills=["a"], practiced_skills=["a"], skill_hints=["s"]),
                record(1, skills=["a", "b"], practiced_skills=["b"], active=False),
                record(4, skills=["b"], skill_hints=["s"]),
            ]
        )
        q = {"term": {"active": True}}
        self.assertEqual(
            snap.skills(q, ["a", "b"], ["s"]),
            {"skill": [5, 2, 3, 4], "skill_hint": [2, 3, 4, 5]},
        )
        self.assertEqual(snap.skills(q, [], ["missing"]), {"skill_hint": []})

    def test_stale_probe_discards_local_skill_votes_before_fusion(self):
        client = Mock()
        client.msearch.side_effect = [
            {"responses": [page()]},
            {"responses": [page(record(2))]},
        ]
        store = SimpleNamespace(
            client=client, settings=SimpleNamespace(recommendation_vector_enabled=False)
        )
        snap = bm.Snapshot([record(1, skills=["a"])])
        local = [snap]
        with patch("app.services.recommendation.es_live.registry.get") as refresh:
            votes, scores = _extra(
                store,
                {"skill_refs": ["a"], "lexical_terms": [], "concepts": []},
                {"id": "pit"},
                {"term": {"active": True}},
                local=local,
            )
        refresh.assert_called_once_with(store, stale=snap)
        self.assertEqual(votes, {"skill": [2]})
        self.assertEqual(set(scores), {2})
        self.assertFalse(local)

    def test_mid_query_marker_change_is_a_conflict_in_existing_mget(self):
        client = Mock()
        store = SimpleNamespace(client=client, jobs="jobs", talents="talents")
        for marker in (
            {"found": False},
            {
                "found": True,
                "_index": "people",
                "_id": "3",
                "_seq_no": 9,
                "_primary_term": 1,
            },
        ):
            client.mget.return_value = {"docs": [{}, marker]}
            with self.assertRaises(BusinessError):
                es_windows._validate_page(
                    store,
                    {},
                    {"job_id": 1, "snapshot": {"items": []}},
                    witness=("people", "3", 8, 1),
                )
            self.assertEqual(
                client.mget.call_args.kwargs["docs"][-1],
                {"_index": "talents", "_id": "3", "_source": False},
            )

    def test_typed_receipt_round_trip_and_privacy(self):
        item = _candidate(42)
        compact = es_windows._snapshot_item(item, compact=True)
        complete = es_windows._snapshot_item(item)
        self.assertLess(len(str(compact)), len(str(complete)))
        self.assertEqual(
            RecommendationCandidate.model_validate(compact),
            RecommendationCandidate.model_validate(complete),
        )
        self.assertFalse(
            {"display_name", "profile_summary", "feedback"}.intersection(compact)
        )
