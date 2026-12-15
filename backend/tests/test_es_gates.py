"""A rejection is safe only if the same exact hard check would fail."""

import unittest
from dataclasses import replace
from datetime import date
from decimal import Decimal

from app.common.enums.recommendation_enums import RecommendationDecision
from app.services.recommendation.es_gates import (
    GATE_FIELDS,
    GATE_VERSION,
    gate_projection,
    reject_queries,
)
from app.services.recommendation.job_fit import Criterion, compare_criteria
from app.services.recommendation.rules import qualification_decision
from app.services.talent.profile.stage import StageFacts
from app.services.talent.search.documents import _FACTS
from tests.test_es_plan_b import document

TODAY = date(2024, 1, 1)


def source(table):
    return {"source_type": table, "resume_id": "1", "record_id": "1", "revision": 1}


def graduate(**fields):
    row = document(1)["facts"]
    defaults = {
        "degree": "本科",
        "period": "2020-01 — 2023-06",
        "educationStatus": "毕业",
    }
    record = {
        "group_key": "education",
        "label": "学历",
        "value": "本科",
        "basis": "education_record",
        "historical": False,
        "fields": [
            {"key": k, "label": k, "value": v} for k, v in (defaults | fields).items()
        ],
        "catalog_refs": [],
        "evidence": [source("resume_education") | {"snippet": "学历本科"}],
    }
    row["feature_groups"] = [{"key": "education", "label": "教育", "items": [record]}]
    occupation = row["occupational_facts"]
    occupation["experiences"][0].update(
        start_date="2024-01-01", start_precision=3, ongoing=True
    )
    occupation["job_intent_options"] = [
        {"work_type": 1, "source": source("resume_intent")}
    ]
    return _FACTS.validate_python(row)


def strict_pass(facts, rule, day):
    result = compare_criteria(
        facts,
        [rule],
        facts.total_work_months,
        day,
        strict=True,
        work_evidence=facts.work_evidence,
    )
    return qualification_decision(result) == RecommendationDecision.ELIGIBLE


def conditions(*rules):
    (query,) = reject_queries(rules, TODAY)
    assert query["bool"]["filter"] == [{"term": {"gate_version": GATE_VERSION}}]
    assert query["bool"]["minimum_should_match"] == 1
    return query["bool"]["should"]


class GateTests(unittest.TestCase):
    def test_education_requires_current_source_and_level(self):
        for facts in (
            graduate(),
            graduate(educationStatus="在读"),
            graduate(degree="高中及以下"),
            _FACTS.validate_python(document(1)["facts"]),
        ):
            projection = gate_projection(facts, TODAY)
            self.assertFalse(set(projection) - GATE_FIELDS.keys())
            for i, name in enumerate(("高中", "大专", "本科", "硕士", "博士"), 1):
                rule = Criterion(name + "及以上", True, name, "degree")
                token = f"degree_{i}"
                self.assertEqual(
                    conditions(rule), [{"terms": {"gate_denials": [token]}}]
                )
                self.assertEqual(
                    token not in projection["gate_denials"],
                    strict_pass(facts, rule, TODAY),
                )

    def test_unknown_exclusions_never_enter_es_denials(self):
        facts = graduate()
        day = date(2023, 12, 31)
        projected = gate_projection(facts, day)
        for name, key in (
            ("应届生", "graduate"),
            ("在校生", "student"),
            ("实习生", "intern"),
        ):
            text = "暂不接受" + name
            rule = Criterion(text, True, text, "candidate_stage")
            field = f"gate_{key}_from"
            self.assertNotIn(key, projected["gate_denials"])
            self.assertNotIn(field, projected)
            self.assertEqual(
                conditions(rule), [{"range": {field: {"gt": TODAY.isoformat()}}}]
            )
            self.assertTrue(strict_pass(facts, rule, day))

    def test_explicit_stage_conflicts_expire_without_reindex(self):
        facts = replace(graduate(), stage_facts=StageFacts(TODAY, ()))
        facts.occupational_facts.experiences[0].employment_type = 3
        rule = Criterion("不接受实习生", True, "不接受实习生", "candidate_stage")
        gate = gate_projection(facts, TODAY)
        self.assertNotIn("intern", gate["gate_denials"])
        self.assertEqual(gate["gate_intern_from"], "2025-01-01")
        self.assertFalse(strict_pass(facts, rule, date(2024, 12, 31)))
        self.assertTrue(strict_pass(facts, rule, date(2025, 1, 1)))

    def test_months_need_evidence_and_round_outwards(self):
        row = document(1)["facts"]
        facts = _FACTS.validate_python(row)
        rule = Criterion("至少1年", True, "总工龄", "years", years=Decimal(1))
        self.assertFalse(strict_pass(facts, rule, TODAY))
        self.assertIn("months", gate_projection(facts, TODAY)["gate_denials"])
        row["work_evidence"] = [source("resume_basic") | {"snippet": "从业一年"}]
        facts = _FACTS.validate_python(row)
        self.assertTrue(strict_pass(facts, rule, TODAY))
        projected = gate_projection(facts, TODAY)
        self.assertNotIn("months", projected["gate_denials"])
        self.assertEqual(projected["gate_months"], 12)
        fractional = replace(rule, months_threshold=Decimal("12.5"))
        self.assertIn({"range": {"gate_months": {"lt": 13}}}, conditions(fractional))
        self.assertIn(
            {"range": {"gate_months": {"gt": 12}}},
            conditions(replace(fractional, maximum=True)),
        )
        self.assertEqual(reject_queries([replace(rule, max_soft=True)], TODAY), [])

    def test_only_conjunctive_total_tenure_ranges_can_be_split(self):
        low = Criterion("至少1年", True, "工作经验", "years", years=Decimal(1))
        high = replace(low, text="不超过3年", years=Decimal(3), maximum=True)
        group = Criterion(
            "工作经历1至3年",
            True,
            "工作经验",
            "group",
            facet_code="BASIC.WORK_MONTHS",
            options=(low, high),
            operator="all",
        )
        self.assertEqual(conditions(group), conditions(low, high))
        self.assertEqual(reject_queries([replace(group, operator="any")], TODAY), [])
        self.assertEqual(
            reject_queries([replace(group, same_experience=True)], TODAY), []
        )

    def test_legacy_and_ambiguous_rules_require_the_live_matcher(self):
        rule = Criterion("本科及以上", True, "本科", "degree")
        for alternate in (
            replace(rule, required=False),
            replace(rule, text="学历不限"),
            replace(rule, experience_group="1"),
            replace(rule, same_experience=True),
            replace(rule, options=(rule,), operator="any"),
            replace(rule, recency_months=6),
            replace(rule, facet_code="BASIC.EDU_DEGREE"),
            Criterion("不招实习生", True, "不招实习生", "candidate_stage"),
        ):
            self.assertEqual(reject_queries([alternate], TODAY), [])
        # The strict matcher retains the first declaration for duplicate tasks.
        self.assertEqual(
            conditions(rule, replace(rule, subject="硕士")), conditions(rule)
        )

    def test_residence_keeps_uncoded_and_unloaded_evidence(self):
        facts = graduate()
        basics = {
            "resume_id": 1,
            "revision": 1,
            "record_id": 1,
            "current_location": "广州",
        }
        for projection in (
            gate_projection(facts, TODAY),
            gate_projection(facts, TODAY, basics=basics),
        ):
            self.assertNotIn("residence", projection["gate_denials"])
            self.assertNotIn("gate_regions", projection)
        self.assertIn(
            "residence", gate_projection(facts, TODAY, basics=None)["gate_denials"]
        )
        basics["current_city_code"] = "440106"
        self.assertEqual(
            gate_projection(facts, TODAY, basics=basics)["gate_regions"],
            ["440000", "440100", "440106"],
        )
        rule = Criterion("现居广州", True, "广州", "current_location", ref="440100")
        self.assertIn(
            {
                "bool": {
                    "filter": [{"exists": {"field": "gate_regions"}}],
                    "must_not": [{"term": {"gate_regions": "440100"}}],
                }
            },
            conditions(rule),
        )

    def test_travel_uses_most_generous_intent_and_preserves_alternatives(self):
        facts = graduate()
        self.assertIn("travel", gate_projection(facts, TODAY)["gate_denials"])
        intents = facts.occupational_facts.job_intent_options
        intents[0].travel_acceptance = False
        intents.append(
            intents[0].model_copy(
                update={"travel_acceptance": True, "max_travel_days_per_month": 8}
            )
        )
        projected = gate_projection(facts, TODAY)
        self.assertEqual(projected["gate_travel_days"], 8)
        self.assertNotIn("travel", projected["gate_denials"])
        rule = Criterion(
            "出差每月5天",
            True,
            "出差",
            "work_schedule",
            operator="all",
            acceptance_options=((("travel", True), ("travel_days", 5)),),
        )
        self.assertEqual(conditions(rule), [{"range": {"gate_travel_days": {"lt": 5}}}])
        self.assertEqual(reject_queries([replace(rule, operator="any")], TODAY), [])
