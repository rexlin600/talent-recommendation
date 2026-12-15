"""Residence evidence, independent city requirements and lossless early filters."""

import unittest
from dataclasses import replace
from datetime import date
from types import SimpleNamespace
from unittest.mock import patch

from sqlalchemy import create_engine

from app.dao.talent.profile import _primary_residence
from app.services.recommendation.demographic_qualification import PublishedDemographics
from app.services.recommendation.es_bitmaps import BitmapEngine
from app.services.recommendation.es_gates import (
    GATE_VERSION,
    gate_projection,
    reject_queries,
    residence_groups,
)
from app.services.recommendation.es_live import filters
from app.services.recommendation.job_fit import Criterion, compare_criteria
from app.services.recommendation.rules import ranking_hits
from app.services.talent.profile.residence import (
    normalize_residence,
    residence_code,
    stated_current_city,
)
from app.services.talent.search.documents import _FACTS
from tests.test_es_gates import strict_pass
from tests.test_es_plan_b import document

DAY = date(2026, 12, 14)


def facts(label, code=None):
    data = document(1)["facts"]
    data["occupational_facts"]["current_location"] = PublishedDemographics(
        1, 3, 8, current_location_raw=label, current_city_code=code
    ).residence()
    return _FACTS.validate_python(data)


def residence(label, code):
    return Criterion(label, True, label, "current_location", ref=code, tier="hard")


class ConfirmedResidenceTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.connection = engine.connect()
        self.addCleanup(self.connection.close)
        self.connection.exec_driver_sql(
            """CREATE TABLE kb_region (
                region_code, region_name, parent_code, aliases, is_deleted, state
            )"""
        )
        self.connection.exec_driver_sql(
            "INSERT INTO kb_region VALUES (?,?,?,?,0,1)",
            [
                ("440000", "广东省", None, '["广东"]'),
                ("440300", "深圳市", "440000", '["深圳","重名"]'),
                ("440304", "福田区", "440300", '["福田"]'),
                ("440100", "广州市", "440000", '["广州","重名"]'),
                ("110000", "北京市", None, '["北京"]'),
            ],
        )

    def test_only_a_unique_personal_residence_cell_can_recover_a_missing_city(self):
        read = lambda value: stated_current_city(self.connection, value)
        self.assertEqual(
            read("基本信息\n学历 本科 现居地 深圳 联系电话 123"),
            {"code": "440300", "label": "深圳", "quote": "现居地 深圳", "line": 2},
        )
        for label in (
            "户口所在地 深圳",
            "家庭住址 深圳",
            "住址 深圳",
            "期望城市 深圳",
            "现居地 重名",
            "公司 现居地 深圳",
            "现居地 深圳路",
            "现居地 深圳或广州",
            "现居地 福田区",
            "现居地 深圳\n现居地 广州",
            "现居地 深圳 | 现居地 广州",
            "现居地：\n深圳",
            "工作经历\n现居地 深圳",
            "现居地 深圳 临时",
        ):
            with self.subTest(label=label):
                self.assertIsNone(read(label))

    def test_explicit_municipality_and_province_county_paths(self):
        self.assertEqual(residence_code(self.connection, "北京 朝阳区"), "110000")
        self.assertEqual(residence_code(self.connection, "广东省福田区"), "440300")
        self.assertIsNone(residence_code(self.connection, "北京 深圳市福田区"))

    @patch("app.dao.talent.profile.one")
    def test_only_initial_primary_can_recover_a_missing_field(self, source):
        source.return_value = SimpleNamespace(id=17, raw_text="现居地 深圳")
        primary = {"resume_id": 1}
        secondary = {"resume_id": 2, "current_location": "广州"}
        for row, revision in (
            (primary, 2),
            (secondary, 1),
            (dict(primary, current_city_code="440100"), 1),
            (dict(primary, current_location_raw="重名"), 1),
        ):
            self.assertIsNone(_primary_residence(self.connection, 1, revision, [row]))
        source.assert_not_called()
        result = _primary_residence(self.connection, 1, 1, [secondary, primary])
        self.assertEqual((result["code"], result["snapshot_id"]), ("440300", 17))
        self.assertEqual(result["quote"], "现居地 深圳")

    def test_primary_only_derives_city_not_district_and_keeps_source(self):
        raw = facts("广东省/深圳市/福田区").occupational_facts
        normalized = normalize_residence(self.connection, raw)
        self.assertEqual(
            normalized.current_location,
            raw.current_location.model_copy(update={"code": "440300"}),
        )
        self.assertIsNone(raw.current_location.code)
        for label, code in (
            ("深圳", "440300"),
            ("北京", "110000"),
            ("广东省深圳市福田区", "440300"),
        ):
            self.assertEqual(residence_code(self.connection, label), code)
        for value in (facts(None), facts("深圳市", "440304")):
            current = value.occupational_facts
            self.assertIs(normalize_residence(self.connection, current), current)
        raw.current_location.source.source_type = "resume_intent"
        self.assertIs(normalize_residence(self.connection, raw), raw)

    def test_ambiguous_or_non_city_does_not_create_evidence(self):
        for label in (
            None,
            "广东省",
            "福田区",
            "重名",
            "深圳市、广州市",
            "深圳市广州市",
            "深圳市/广州市",
            "深圳路",
            "深圳市备选，期望广州",
            "深圳市出差",
        ):
            with self.subTest(label=label):
                self.assertIsNone(residence_code(self.connection, label))

    def test_region_cache_is_scoped_to_read_transaction(self):
        self.assertEqual(residence_code(self.connection, "深圳"), "440300")
        self.connection.commit()
        self.connection.exec_driver_sql("UPDATE kb_region SET state=0")
        self.assertIsNone(residence_code(self.connection, "深圳"))


class ResidenceGateTests(unittest.TestCase):
    def test_multi_city_no_false_rejection_before_top_k(self):
        a = residence("深圳市", "440300")
        b = residence("广州市", "440100")
        choice = Criterion(
            "深圳或广州", True, "所在地", "group", tier="hard", options=(a, b)
        )
        people = [
            facts("深圳市福田区", "440304"),
            facts("广州市", "440100"),
            facts("北京市", "110000"),
            facts("深圳市"),
            facts(None),
        ]
        records = [
            {"active": True, "tenant_id": 0, **gate_projection(p, DAY, basics=None)}
            for p in people
        ]
        # Stale evidence cannot veto a current claim.
        records.append({**records[2], "gate_version": GATE_VERSION - 1})
        engine = BitmapEngine(records)
        for rule in (a, choice, residence("福田区", "440304")):
            coarse = engine.mask(filters({}, DAY, [], criteria=[rule])["hard"])
            proof = engine.mask({"bool": {"must_not": reject_queries([rule], DAY)}})
            self.assertTrue(coarse & (1 << 4))
            self.assertFalse(proof & (1 << 4))
            self.assertTrue(coarse & proof & (1 << 5))
            self.assertTrue(coarse & proof & (1 << 3))
            self.assertFalse(coarse & (1 << 2))
            for i, person in enumerate(people):
                if strict_pass(person, rule, DAY):
                    self.assertTrue(coarse & proof & (1 << i))
        self.assertEqual(
            engine.mask(filters({}, DAY, [], criteria=[choice])["hard"]) & 3, 3
        )
        self.assertEqual(list(residence_groups([choice])), [{"440300", "440100"}])
        for other in (replace(a, kind="expected_city"), replace(b, ref="")):
            self.assertFalse(
                list(residence_groups([replace(choice, options=(a, other))]))
            )
        self.assertFalse(list(residence_groups([replace(a, required=False)])))

    def test_hard_city_is_not_a_ranking_bonus(self):
        rules = [residence("深圳市", "440300")]
        person = facts("深圳市", "440300")
        results = compare_criteria(person, rules, None, DAY, strict=True)
        self.assertEqual([r.state for r in results], ["supported"])
        self.assertEqual(ranking_hits(results), ([], [0, 0, 0], [0, 0, 0]))
