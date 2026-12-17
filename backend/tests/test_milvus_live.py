"""No network access, real service contracts, isolated published and stale rows."""

import unittest
from datetime import date
from hashlib import sha256
from threading import Event
from types import SimpleNamespace
from unittest.mock import Mock, patch

from app.core.vector import VectorError, prepare_row
from app.schemas.recommendation.workspace import SemanticSegmentHit
from app.services.recommendation import es_bitmaps, es_live, latency, milvus_live
from app.services.recommendation.funnel import FunnelCounts


def page(*people):
    return {
        "hits": {
            "hits": [
                {
                    "_id": str(person["talent_id"]),
                    "_source": person,
                    "fields": {
                        key: val if isinstance(val, list) else [val]
                        for key, val in person.items()
                    },
                }
                for person in people
            ]
        }
    }


class MilvusRecallTests(unittest.TestCase):
    def setUp(self):
        settings = self.settings = SimpleNamespace(
            recommendation_vector_enabled=True,
            recommendation_vector_backend="milvus",
            recommendation_vector_timeout_ms=1000,
            recommendation_vector_workers=8,
            recommendation_vector_max_depth=400,
            dashscope_embedding_model="model",
            vector_embedding_version="version",
        )
        self.store = SimpleNamespace(
            settings=settings, client=Mock(), today=date(2026, 1, 1)
        )
        self.constructor = self.enterContext(patch.object(milvus_live, "VectorStore"))
        self.milvus = self.constructor.return_value
        self.addCleanup(milvus_live.close, settings)
        self.doc = {
            "job_id": 123,
            "generation": 42,
            "proof_key": "a" * 64,
            "facts_token": 14,
            "portrait_token": "portrait",
            "lexicon_version": 5,
            "header": {"job_profile_id": 3},
            "ready": True,
            "vector_count": 1,
            "title": "分拣员",
            "skill_refs": [],
            "concepts": [],
            "lexical_terms": [],
            "boosts": {},
        }
        self.person = {
            "talent_id": 7,
            "generation": 53,
            "proof_key": "b" * 64,
            "profile_version": 2,
            "profile_id": 19,
            "lexicon_version": 3,
            "resume_id": 11,
            "resume_revision": 4,
            "source_resume_ids": [11, 12],
            "active": True,
        }
        self.doc.update(
            scope_id="job/123",
            input_state="eligible",
            input_hash=sha256("分拣包裹".encode()).hexdigest(),
            requirements=[
                {
                    "id": 1,
                    "kind": "education",
                    "tier": "hard",
                    "basis": "explicit",
                    "label": "本科",
                    "use_gate": True,
                }
            ],
        )
        self.query = prepare_row(
            settings,
            "job",
            {
                "job_id": 123,
                "content": "分拣包裹",
                "min_education_level": 3,
                "city_codes": [],
            },
        ) | {"embedding": [1.0, 0.0]}
        self.person["experiences"] = []
        self.person["education_level"] = 4

        def entry(kind, number, resume=11):
            scope = f"{resume}/resume_{kind}_experience/{number}"
            self.person["experiences"].append(
                {
                    "scope_id": scope,
                    "kind": kind,
                    "input_hash": sha256(scope.encode()).hexdigest(),
                    "input_state": "eligible",
                }
            )
            row = prepare_row(
                settings,
                "talent",
                {
                    "resume_id": resume,
                    "experience_id": number,
                    "scope_type": kind,
                    "content": scope,
                    "education_level": 4,
                },
            )
            row.pop("content")
            return row | {"rank": number, "score": 0.9 - number / 100}

        self.hit = entry("work", 1)
        self.project = entry("project", 2, resume=12)
        self.other = entry("work", 3)
        self.milvus.query.return_value = [self.query]
        self.milvus.search.return_value = [[self.hit]]
        self.store.client.search.return_value = page(self.person)
        self.counts = FunnelCounts()

    def collect(self):
        return milvus_live.begin(self.settings, self.doc).collect(self.counts, self.doc)

    def extra(self):
        return es_live._extra(self.store, self.doc, {"id": "pit"}, counts=self.counts)

    def test_one_query_keeps_all_current_work_and_project_evidence_but_votes_once(self):
        self.milvus.search.return_value = [[self.other, self.project, self.hit]]
        events = []
        with latency.observe(events.append):
            lanes, scores = self.extra()
        self.assertEqual(self.milvus.query.call_count, 1)
        request = self.milvus.query.call_args
        self.assertEqual(request.args, ("job", [123]))
        self.assertTrue(request.kwargs["include_embedding"])
        self.assertNotIn("expanded_content", request.kwargs["output_fields"])
        self.assertNotIn("source_content", request.kwargs["output_fields"])
        self.assertNotIn("generation", request.kwargs)
        self.assertEqual(self.milvus.search.call_count, 1)
        request = self.milvus.search.call_args
        self.assertEqual(request.args, ("talent", [[1.0, 0.0]]))
        self.assertNotIn("content", request.kwargs["output_fields"])
        self.assertNotIn("expanded_content", request.kwargs["output_fields"])
        self.assertNotIn("source_content", request.kwargs["output_fields"])
        self.assertEqual(request.kwargs["conditions"]["min_education_level"], 3)
        self.assertNotIn("talent_id", request.kwargs["output_fields"])
        self.assertEqual(self.counts.vector_succeeded, 1)
        self.assertEqual(lanes["vector"], [7])
        self.assertAlmostEqual(scores[7], 1 / 21)
        pointer = es_live._pointer(
            {"_id": "7", "matched_queries": ["vector"]}, self.counts, scores
        )
        hits = [SemanticSegmentHit(**r) for r in pointer["semantic_hits"]]
        self.assertEqual([h.scope_type for h in hits], ["work", "project", "work"])
        self.assertEqual(hits[0].job_scope_id, "job/123")
        self.assertEqual(
            hits[0].input_hash, self.person["experiences"][0]["input_hash"]
        )
        self.assertNotIn("分拣包裹", str(pointer["semantic_hits"]))
        self.assertTrue(scores.scopes[7][0].job_segment_id)
        self.assertEqual({e["kind"] for e in events}, {"job", "experience"})
        self.assertNotIn("分拣包裹", str(events))

    def test_only_reachable_minimum_earns_a_vector_vote(self):
        from tests.test_job_basic_requirements import published

        self.doc["requirements"] = [
            published("work_years", "工作经验", id=2, min_value="5", unit="year")
        ]
        self.query.update(min_work_months=60, min_education_level=None)
        for confirmed, expected in ((202501, [7]), (202502, []), (None, [])):
            with self.subTest(confirmed=confirmed):
                self.person.update(work_months=48, ongoing_confirmed_ym=confirmed)
                self.hit.update(work_months=48, ongoing_confirmed_ym=confirmed)
                self.store.client.search.return_value = page(self.person)
                lanes, _ = self.extra()
                self.assertEqual(lanes.get("vector", []), expected)

    def test_wrong_or_duplicate_job_edition_never_searches(self):
        for key in (
            "job_id",
            "min_age",
            "max_age",
            "gender_code",
            "min_education_level",
            "city_codes",
            "content",
            "id",
        ):
            with self.subTest(key=key):
                self.milvus.query.return_value = [self.query | {key: "old"}]
                self.assertFalse(self.collect())
        self.milvus.query.return_value = [self.query, self.query]
        self.assertFalse(self.collect())
        self.milvus.search.assert_not_called()

    def test_invalid_scopes_never_vote(self):
        for key in (
            "resume_id",
            "experience_id",
            "scope_type",
            "birth_year",
            "birth_month",
            "gender_code",
            "expected_city_codes",
            "current_city_codes",
            "education_level",
            "id",
        ):
            with self.subTest(key=key):
                self.milvus.search.return_value = [[self.hit | {key: "old"}]]
                self.assertFalse(self.extra()[0].get("vector"))
        self.milvus.search.return_value = [[self.hit]]
        for attr in (
            {"experiences": []},
            {"active": False},
            {"source_resume_ids": [12]},
        ):
            self.store.client.search.return_value = page(self.person | attr)
            self.assertFalse(self.extra()[0].get("vector"))

    def test_es_resolves_current_owner_and_edition_after_transfer(self):
        moved = self.person | {"talent_id": 28, "generation": 99, "profile_version": 3}
        self.store.client.search.return_value = page(moved)
        channels, scores = self.extra()
        self.assertEqual(channels["vector"], [28])
        self.assertEqual(scores.traces[28][0]["generation"], 99)
        self.store.client.search.return_value = page(self.person, moved)
        self.assertFalse(self.extra()[0].get("vector"))

    def test_wrong_model_or_changed_input_cannot_supply_a_vote(self):
        self.settings.vector_embedding_version = "new"
        self.assertFalse(self.collect())
        self.milvus.search.assert_not_called()
        self.settings.vector_embedding_version = "version"
        self.person["experiences"][0]["input_hash"] = "0" * 64
        self.assertFalse(self.extra()[0].get("vector"))

    def test_stale_experience_is_counted(self):
        self.milvus.search.return_value = [[self.hit | {"id": "0" * 64}]]
        self.assertFalse(self.extra()[0].get("vector"))
        self.assertEqual(self.counts.vector_stale_count, 1)
        self.assertEqual(self.counts.vector_status, "partial")

    def test_milvus_error_still_recalls_current_nested_experience(self):
        self.doc["lexical_terms"] = ["分拣"]
        self.milvus.query.side_effect = VectorError("busy")
        self.store.client.msearch.return_value = {"responses": [page(self.person)]}
        lanes, scores = self.extra()
        self.assertEqual(lanes, {"lexical": [7]})
        self.assertFalse(scores.traces)
        self.assertEqual(self.counts.vector_status, "unavailable")
        self.assertIn(
            "experiences.activities", str(self.store.client.msearch.call_args)
        )
        self.milvus.search.assert_not_called()

    def test_expansion_is_dispatched_while_es_is_still_reading(self):
        started = Event()

        def read(*args, limit, **kwargs):
            if limit > 100:
                started.set()
            return [[self.hit] * limit]

        self.milvus.search.side_effect = read
        pending = milvus_live.begin(self.settings, self.doc)
        self.assertTrue(started.wait(0.5))
        self.assertEqual(len(pending.collect(self.counts, self.doc)[0]), 400)
        self.assertEqual(self.counts.vector_status, "ok")

    def test_failed_expansion_keeps_initial_results_and_reports_degradation(self):
        self.milvus.search.side_effect = [[[self.hit] * 100], VectorError("busy")]
        self.assertEqual(len(self.collect()[0]), 100)
        self.assertEqual(
            [c.kwargs["limit"] for c in self.milvus.search.call_args_list], [100, 400]
        )
        self.assertTrue(
            all(
                c.kwargs["conditions"]["min_education_level"] == 3
                for c in self.milvus.search.call_args_list
            )
        )
        self.assertEqual(self.counts.vector_expansions, 1)
        self.assertEqual(self.counts.vector_status, "partial")

    def test_shared_timeout_allows_es_to_return_before_slow_reader(self):
        event = Event()
        self.addCleanup(event.set)
        self.settings.recommendation_vector_timeout_ms = 20

        def slow_query(*_args, **_kwargs):
            event.wait(2)
            return [self.query]

        self.milvus.query.side_effect = slow_query
        self.assertFalse(self.collect())
        self.assertFalse(event.is_set())
        self.assertEqual(self.counts.vector_status, "unavailable")
        self.assertEqual(self.counts.vector_stop, "deadline")

    def test_local_snapshot_only_accepts_current_active_editions(self):
        snapshot = es_bitmaps.Snapshot(
            [
                {
                    "_index": "talents",
                    "_id": str(owner),
                    "_seq_no": owner,
                    "_primary_term": 1,
                    "_source": self.person | {"talent_id": owner, "active": owner == 7},
                }
                for owner in (7, 8)
            ]
        )
        editions = snapshot.editions(
            es_live._active(self.store.today), [7, 8], provenance=True
        )
        resolved = es_live._editions(
            self.store.client,
            {},
            es_live._active(self.store.today),
            [snapshot],
            {11, 12, 15},
        )
        self.assertEqual(
            {k: v["talent_id"] for k, v in resolved.items()}, {11: 7, 12: 7}
        )
        self.store.client.search.assert_not_called()
        self.assertEqual(set(editions), {7})
        self.assertTrue(milvus_live.current_hit(self.settings, self.hit, editions[7]))
        self.assertFalse(
            milvus_live.current_hit(
                self.settings, self.hit | {"id": "stale"}, editions[7]
            )
        )

    def test_initialization_failure_allows_project_list_and_lexical_fallback(self):
        self.constructor.side_effect = VectorError("unavailable")
        milvus_live.preconnect(self.settings)
        self.doc["lexical_terms"] = ["分拣"]
        self.store.client.msearch.return_value = {"responses": [page(self.person)]}
        self.assertEqual(self.extra()[0], {"lexical": [7]})
        self.assertEqual(self.counts.vector_status, "unavailable")

    def test_disabled_and_no_segments_skip_all_milvus_reads(self):
        self.settings.recommendation_vector_enabled = False
        self.extra()
        self.assertEqual(self.counts.vector_status, "disabled")
        self.settings.recommendation_vector_enabled = True
        self.doc["vector_count"] = 0
        self.extra()
        self.assertEqual(self.counts.vector_status, "no_query")
        self.milvus.query.assert_not_called()
