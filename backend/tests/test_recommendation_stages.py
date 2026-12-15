"""Regression cases for versioned negative proofs and the live read boundary."""

import unittest
from dataclasses import replace
from datetime import date
from types import SimpleNamespace
from unittest.mock import Mock, patch

from app.services.recommendation import es_bitmaps, es_live
from app.services.recommendation.es_evidence import RANK_VERSION, split_talent
from app.services.recommendation.es_gates import GATE_VERSION
from app.services.recommendation.es_rank import Checks, Leaders
from app.services.recommendation.funnel import FunnelCounts
from app.services.recommendation.job_fit import Criterion
from tests.test_compiled_serving import page, record
from tests.test_es_narrow import sales_job
from tests.test_es_plan_b import document
from tests.test_semantic_scope import JOB, VOTE


class FeasibilityTests(unittest.TestCase):
    def test_only_current_confirmed_missing_evidence_excludes_before_union(self):
        rule = Criterion("现居广州", True, "广州", "current_location", ref="440100")
        day = date(2026, 1, 1)
        denied = {
            "tenant_id": 0,
            "active": True,
            "gate_version": GATE_VERSION,
            "gate_denials": ["residence"],
        }
        rows = [
            denied,
            denied | {"gate_version": GATE_VERSION - 1},
            {"tenant_id": 0, "active": True},
        ]
        engine = es_bitmaps.BitmapEngine(rows)
        _, coarse = es_live._prefilter({}, day, [], [rule])
        self.assertEqual(engine.mask(coarse), 7)
        self.assertEqual(engine.mask(es_live._feasible(coarse, [rule], day)), 6)

    def test_occupation_without_posting_cannot_skip_a_specialist_or_old_edition(self):
        any_person = {"match_all": {}}
        for version, can_skip in [(RANK_VERSION, True), (0, False)]:
            row = record(
                1, rank_version=version, index_version=sales_job()["index_version"]
            )
            roster = es_bitmaps.Snapshot([row])
            args = ([], any_person, any_person)
            self.assertEqual(es_live._empty(roster, sales_job(), *args), can_skip)
            self.assertFalse(
                es_live._empty(roster, sales_job() | {"title": JOB["title"]}, *args)
            )

    def test_same_pit_required_even_when_local_bitmap_has_no_owner(self):
        row = record(5, tenant_id=0, active=False)
        snap = es_bitmaps.Snapshot([row])
        store = SimpleNamespace(
            today=date(2026, 12, 13),
            client=Mock(),
            settings=SimpleNamespace(
                recommendation_vector_backend="milvus",
                recommendation_funnel_enabled=True,
                recommendation_vector_enabled=True,
            ),
        )
        for response, skip in [
            (page(row), True),
            (page(row, record(6)), False),
            (page(row) | {"timed_out": True}, False),
        ]:
            counts = FunnelCounts()
            store.client.msearch.return_value = {"responses": [response]}
            with (
                patch.object(es_live, "excluded_ids", return_value=[]),
                patch.object(es_live, "_extra", return_value=({}, {})) as extra,
                patch.object(es_live.registry, "get"),
            ):
                local = [snap]
                plan = es_live._plan(
                    store,
                    sales_job(),
                    [],
                    counts,
                    True,
                    {"id": "pit"},
                    optimize=True,
                    local=local,
                )
            self.assertEqual(extra.called, not skip)
            self.assertEqual(counts.empty_proven, skip)
            self.assertEqual(bool(local), skip)
            if skip:
                self.assertEqual(counts.vector_status, "skipped")
                self.assertEqual(snap.scan(plan)["hits"]["hits"], [])


class ScopeMemoTests(unittest.TestCase):
    def test_rejections_never_replace_new_scope_and_admissions_are_rechecked(self):
        self.enterContext(patch.object(es_live, "memo", Checks()))
        store = SimpleNamespace(talents="test-scope", today=date(2026, 12, 13))
        matcher = es_live._Matcher(
            store, {"job_id": 42, "header": JOB, "requirements": [], "expansions": []}
        )
        doc = document(1, title="电商拣货员", duty="负责订单扫描上架")
        light, proof = split_talent(doc, store.today)

        def run(*votes):
            counts = FunnelCounts()
            pointer = light | {
                "channels": {"vector"},
                "semantic": votes,
                "supplemental": True,
                "fallback": False,
            }
            leaders = Leaders(1, 20)
            with patch.object(es_live, "read_proofs", return_value=[proof]):
                list(matcher.process([(pointer, 0)], counts, leaders))
                es_live._complete_page(
                    matcher, leaders.selected(counts.qualified)[2], counts
                )
            return counts.checked, counts.qualified, counts.semantic_verified

        wrong = replace(VOTE, scope="1/resume_work_experience/9")
        self.assertEqual(run(), (1, 0, 0))
        self.assertEqual(run(wrong), (1, 0, 0))
        self.assertEqual(run(wrong), (0, 0, 0))
        self.assertEqual(run(replace(wrong, rank=8)), (1, 0, 0))
        self.assertEqual(run(VOTE), (1, 1, 1))
        self.assertEqual(run(VOTE), (1, 1, 1))
        self.assertEqual(run(), (0, 0, 0))
