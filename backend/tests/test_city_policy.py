"""Either city source needs positive evidence through bitmap filtering and replay."""

import unittest
from datetime import timedelta

from sqlalchemy import create_engine

from app.common.enums.recommendation_enums import RecommendationDecision
from app.schemas.talent.occupational_facts import OccupationalIntent
from app.services.knowledge.major_scope import major_scopes
from app.services.recommendation.es_bitmaps import BitmapEngine
from app.services.recommendation.es_gates import GATE_VERSION, gate_projection
from app.services.recommendation.es_live import _merge_counts, filters
from app.services.recommendation.funnel import FunnelCounts, HardRejection
from app.services.recommendation.job_fit import compare_criteria
from app.services.recommendation.opportunity import assess_opportunities
from app.services.recommendation.rule_policy import unknown_ids
from app.services.recommendation.rules import (
    cached_qualification_is_supported,
    city_rank,
    expected_hard_ids,
    match_order,
    qualification_decision,
    recommendation_criteria,
)
from app.services.talent.profile.residence import normalize_residence
from tests.test_location_travel import publish
from tests.test_recommendation_residence import DAY, facts


def option(code, **kwargs):
    return OccupationalIntent(
        location={"code": code, "raw": "成都" if code is None else code},
        source={
            "resume_id": "10",
            "revision": 2,
            "source_type": "resume_intent",
            "record_id": "71",
        },
        **kwargs,
    )


class CityAdmission(unittest.TestCase):
    def setUp(self):
        self.rows = publish("", (("四川省/成都市", "510100"),))
        self.rules = recommendation_criteria(self.rows)

    def test_qualification_bitmap_cache_and_grade(self):
        ranks = {}
        counts = FunnelCounts()
        for home in ("510107", "440300", None):
            batch = FunnelCounts()
            for dest in ("510100", "420100", None):
                profile = facts("现居城市" if home else None, home)
                profile.occupational_facts.job_intent_options = (
                    [option(dest)] if dest else []
                )
                values = compare_criteria(profile, self.rules, None, DAY, strict=True)
                key = expected_hard_ids(self.rows)
                eligible = home == "510107" or dest == "510100"
                if not eligible:
                    batch.reject_hard(HardRejection.from_results(values))
                self.assertEqual(
                    qualification_decision(values, key)
                    == RecommendationDecision.ELIGIBLE,
                    eligible,
                )
                cached = {"requirements": [v.model_dump(by_alias=True) for v in values]}
                self.assertEqual(
                    cached_qualification_is_supported(
                        cached, key, allowed_unknown=unknown_ids(self.rules)
                    ),
                    eligible,
                )
                doc = dict(
                    tenant_id=0,
                    active=True,
                    **gate_projection(profile, DAY, basics=None),
                )
                engine = BitmapEngine([doc, doc | {"gate_version": GATE_VERSION - 1}])
                qs = filters({}, DAY, (), criteria=self.rules)
                for k in ("hard", "feasible"):
                    # The first filter only removes known conflicts. Eligibility
                    # also requires positive evidence in at least one field.
                    retained = eligible or home is None or dest is None
                    self.assertEqual(engine.mask(qs[k]), 3 if retained else 2)
                ranks[home, dest] = city_rank(values)
            _merge_counts(counts, batch)
        self.assertEqual(counts.hard_reasons, {"四川省/成都市": 4})
        self.assertEqual(
            counts.hard_reason_details["四川省/成都市"],
            {
                "city_location_unknown": 1,
                "city_intent_unknown": 1,
                "city_both_unknown": 1,
                "city_both_mismatch": 1,
            },
        )
        self.assertEqual(set(ranks.values()), {2})

        def order(rank, hits):
            return match_order(
                {
                    "talent_id": 1,
                    "score_detail": {"city_rank": rank, "preferred_hits": [hits]},
                }
            )

        self.assertLess(order(1, 0), order(2, 5))

    def test_excluded_future_and_imprecise(self):
        for dest in (
            option("510100", preference="excluded"),
            option("510100", reported_on=DAY + timedelta(days=1)),
            option("510000"),
        ):
            profile = facts("深圳", "440300")
            profile.occupational_facts.job_intent_options = [dest]
            self.assertNotIn("gate_city_complete", gate_projection(profile, DAY))
            [r] = compare_criteria(profile, self.rules, None, DAY, strict=True)
            self.assertIn(r.state, {"gap", "unknown"})
            self.assertFalse(r.allow_unknown)

    def test_tie_break_requires_both_proven_residence_and_a_compatible_intent(self):
        header = {"work_city_code": "510100"}
        for dest, expected in (
            (option("510107"), 0),
            (option("510100"), 0),
            (option("510000"), 2),
            (option("420100"), 2),
            (option("510100", preference="excluded"), 2),
            (option("510100", reported_on=DAY + timedelta(days=1)), 2),
        ):
            with self.subTest(location=dest.location.code, rank=expected):
                profile = facts("成都", "510100")
                profile.occupational_facts.job_intent_options = [dest]
                values = compare_criteria(profile, self.rules, None, DAY, strict=True)
                assessment = assess_opportunities(profile, header, None, DAY)
                self.assertEqual(city_rank(values, assessment), expected)
                self.assertEqual(city_rank([], assessment), 2)

    def test_diagnostic_alternative_is_isolated_from_published_qualification(self):
        from app.services.recommendation.compiled_match import prepare_facts
        from tests.test_recommendation_experience_proof import work
        from tools.audit_workplace_coverage import audit_job

        people = {}
        for home in ("510107", "440300", None):
            for dest in ("510100", "420100", None):
                profile = facts("现居城市" if home else None, home)
                occupation = profile.occupational_facts
                occupation.experiences = [work(role="销售")]
                occupation.job_intent_options = [option(dest)] if dest else []
                people[home, dest] = (prepare_facts(profile), None, ())
        outcome = audit_job(DAY, people, {"title": "销售"}, self.rows, {})
        self.assertEqual(outcome["strict"], 5)
        self.assertEqual(outcome["alternative"], 8)
        self.assertEqual(outcome["without_address"], 9)
        protected = [row | {"adjustment": True} for row in self.rows]
        outcome = audit_job(DAY, people, {"title": "销售"}, protected, {})
        self.assertEqual(outcome["simulated"], 0)
        self.assertEqual(outcome["strict"], outcome["alternative"])
        self.assertEqual(self.rules, recommendation_criteria(self.rows))

    def test_local_catalog_never_changes_evidence(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as db:
            db.exec_driver_sql(
                "CREATE TABLE kb_major(major_code, major_name, parent_code, state, is_deleted)"
            )
            db.exec_driver_sql(
                "INSERT INTO kb_major VALUES(?,?,?,?,?)",
                [
                    ("M", "环境科学与工程类", None, 1, 0),
                    ("X", "环境工程", "M", 1, 0),
                    ("A", "监测", "M", 1, 0),
                    ("B", "监测", "D", 1, 0),
                    ("D", "物理类", None, 1, 0),
                ],
            )
            rules = major_scopes(db, [{"kind": "major", "label": "环境类"}])
            [options] = rules.values()
            self.assertIn(("major_name", "环境工程", "NARROWER", True), options)
            self.assertNotIn(("major_name", "监测", "NARROWER", True), options)
            self.assertFalse(major_scopes(db, [{"kind": "major", "label": "环境工程"}]))
            db.exec_driver_sql(
                "CREATE TABLE kb_region(region_code,region_name,parent_code,aliases,is_deleted,state)"
            )
            db.exec_driver_sql(
                """INSERT INTO kb_region VALUES ('510000','四川省',null,'["四川"]',0,1),('510100','成都市','510000','["成都"]',0,1)"""
            )
            p = facts(None).occupational_facts
            p.job_intent_options = [option(None)]
            updated = normalize_residence(db, p)
            self.assertEqual(updated.job_intent_options[0].location.code, "510100")
            self.assertIsNone(updated.current_location)
            self.assertIsNone(p.job_intent_options[0].location.code)
