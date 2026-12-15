import base64
import json
import unittest
import zlib
from types import SimpleNamespace
from unittest.mock import patch

from app.exception.errors import BusinessError
from app.services.recommendation import es_bitmaps, es_projections
from app.services.recommendation.compiled_match import MatchPlan, publication_schedule
from app.services.recommendation.es_evidence import RANK_VERSION, fingerprint
from app.services.recommendation.funnel import FunnelCounts
from app.services.recommendation.job_fit import Criterion


def page(*hits):
    return {
        "_shards": {"failed": 0},
        "hits": {"hits": hits, "total": {"relation": "eq", "value": len(hits)}},
    }


def record(owner, **fields):
    return {
        "_index": "physical-7",
        "_id": str(owner),
        "_primary_term": 1,
        "_seq_no": 5,
        "_source": {
            "talent_id": owner,
            "profile_version": 1,
            "generation": 4,
            "active": True,
            **fields,
        },
    }


class SnapshotTests(unittest.TestCase):
    def test_revision_barrier_rejects_partial_duplicate_republished_and_swapped(self):
        x, y = record(6), record(11)
        s = es_bitmaps.Snapshot([x, y])
        self.assertTrue(s.matches(page(y, x)))
        for p in (
            page(x),
            page(x, x),
            page(x, y, record(12)),
            page(x, y) | {"timed_out": True},
            page(x, y) | {"_shards": {"failed": 1}},
            *(
                page(x, y | change)
                for change in (
                    {"_index": "other"},
                    {"_seq_no": 6},
                    {"_primary_term": 2},
                )
            ),
        ):
            self.assertFalse(s.matches(p))

    def test_fresh_feedback_and_ranges_apply_to_the_same_snapshot(self):
        s = es_bitmaps.Snapshot(
            [
                record(2, gate_days=3),
                record(1, work_months=9),
                record(3, work_months=18),
            ]
        )
        active = {
            "bool": {
                "filter": [{"term": {"active": True}}],
                "must_not": [{"range": {"work_months": {"lt": 12}}}],
            }
        }
        self.assertEqual(set(s.editions(active, {1, 2, 3})), {2, 3})
        active["bool"]["must_not"].append({"terms": {"talent_id": [3]}})
        self.assertEqual(
            s.editions(active, {1, 2, 3}), {2: {"generation": 4, "profile_version": 1}}
        )

    def test_routes_intersect_negative_predicates_and_preserve_overlaps(self):
        s = es_bitmaps.Snapshot(
            [
                record(3, skills=["sql", "crm"], gate_denials=["p"]),
                record(9, skills=["crm"], position_tokens=["sales"]),
                record(41, skills=[]),
            ]
        )
        lanes = [
            {"terms": {"skills": ["crm"], "_name": "skill"}},
            {"terms": {"position_tokens": ["sales"], "_name": "position"}},
        ]
        union = {
            "bool": {
                "filter": [{"term": {"active": True}}],
                "should": lanes,
                "minimum_should_match": 1,
            }
        }
        denied = {"terms": {"gate_denials": ["p"]}}
        q = {"bool": {"filter": [union], "must_not": [denied]}}
        aggs = {
            "roster": {
                "aggs": {
                    "early_hard": {
                        "filter": denied,
                        "aggs": {"by": {"filters": {"filters": {"skill": lanes[0]}}}},
                    }
                }
            }
        }
        result = s.scan((q, {}, aggs))
        hits = result["hits"]["hits"]
        self.assertEqual([h["_id"] for h in hits], ["0:9"])
        self.assertEqual(hits[0]["matched_queries"], ["skill", "position"])
        self.assertEqual(
            result["aggregations"]["roster"]["early_hard"]["by"]["buckets"]["skill"][
                "doc_count"
            ],
            1,
        )
        with self.assertRaises(es_bitmaps.Unsupported):
            s.engine.mask({"bool": {"must": [{"term": {"active": True}}]}})

    def test_unavailable_background_thread_does_not_disable_live_es(self):
        s = es_bitmaps.Registry()
        cfg = SimpleNamespace(
            recommendation_bitmap_limit=25, recommendation_funnel_enabled=True
        )
        with patch.object(es_bitmaps.Thread, "start", side_effect=RuntimeError()):
            self.assertIsNone(s.get(SimpleNamespace(settings=cfg, talents="test")))
        self.assertFalse(s.busy)
        self.assertIsNone(s.value)


class ProjectionTests(unittest.TestCase):
    def test_cache_is_bounded_and_expiring(self):
        cache = es_projections.ProjectionCache(10, 2, ttl=5)
        with patch.object(es_projections, "monotonic", return_value=2) as clock:
            cache.put("a", 1, 5)
            cache.put("b", 2, 5)
            cache.put("c", 3, 4)
            self.assertIsNone(cache.get("a"))
            self.assertEqual(cache.get("b"), 2)
            clock.return_value = 7
            self.assertIsNone(cache.get("b"))
            self.assertEqual(cache.used, 4)

    def test_bad_optional_projection_does_not_bypass_identity_or_escape_in_pointer(
        self,
    ):
        src = {"talent_id": 7, "profile_version": 2, "tenant_id": 0, "proof_key": "d"}

        def packet(doc):
            return src | {
                "rank_version": RANK_VERSION,
                "rank_input": base64.b64encode(
                    zlib.compress(json.dumps(doc).encode())
                ).decode(),
            }

        for p in (
            packet(src),
            packet(src | {"facts": None}),
            packet(src) | {"rank_version": 0},
        ):
            self.assertIsNone(es_projections.typed_packet("idx", p, FunnelCounts()))
            self.assertNotIn("rank_input", p)
        with self.assertRaises(BusinessError):
            es_projections.typed_packet(
                "idx", packet(src | {"talent_id": 8}), FunnelCounts()
            )

    def test_malformed_or_old_schedule_recompiles(self):
        doc = {"header": {}, "requirements": [], "expansions": []}
        schedule = publication_schedule(doc)
        digest = fingerprint([{}, [], []])
        empty = MatchPlan({}, [], [], schedule=schedule, digest=digest)
        self.assertEqual(empty.size, 0)
        c = Criterion("销售", True, "销售", "role", requirement_id="1")
        for bad in (
            schedule | {"order": [0], "stages": [3]},
            schedule | {"seal": "old"},
        ):
            m = MatchPlan({}, [c], ["1"], schedule=bad, digest=digest)
            self.assertEqual(m.hard.slots, (0,))
