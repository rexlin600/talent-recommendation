"""Evidence boundaries for explicit recruitment-stage exclusions."""

import unittest
from dataclasses import replace
from datetime import date

from app.common.enums.recommendation_enums import RecommendationDecision
from app.services.recommendation.es_gates import gate_projection
from app.services.recommendation.job_fit import Criterion, compare_criteria
from app.services.recommendation.rules import qualification_decision
from app.services.talent.profile.stage import StageFacts, _claims, _identity_claims
from app.services.talent.search.documents import _FACTS
from tests.test_es_gates import graduate
from tests.test_es_plan_b import document

TODAY = date(2026, 12, 13)


def compare(facts, name, day=TODAY):
    text = "不接受" + name
    rule = Criterion(
        text,
        True,
        text,
        "candidate_stage",
        tier="hard",
        facet_code="BASIC.STAGE",
        requirement_id="15",
    )
    (result,) = compare_criteria(
        facts, [rule], facts.total_work_months, day, strict=True
    )
    decision = qualification_decision([result], {"15"})
    return result, decision


def binding(facts, **fields):
    row = {
        "resume_id": 1,
        "revision": 1,
        "basic_id": 2,
        "self_evaluation": None,
        "raw_text": None,
        "source_updated_at": None,
        "fetched_at": TODAY,
        "education_id": None,
        "start_date": None,
        "end_date": None,
        **fields,
    }
    claims = tuple(_claims(row, facts.feature_groups))
    bound = replace(
        facts,
        stage_facts=StageFacts(row["source_updated_at"] or row["fetched_at"], claims),
    )
    return _FACTS.validate_json(_FACTS.dump_json(bound))


class CandidateStageEvidenceTests(unittest.TestCase):
    def test_graduation_year_is_not_a_declaration(self):
        base = graduate(period="2022-09 — 2026-06")
        result, decision = compare(binding(base), "应届生")
        self.assertEqual(result.state, "unknown")
        self.assertEqual(decision, RecommendationDecision.ELIGIBLE)
        self.assertTrue(result.allow_unknown)
        self.assertFalse(result.evidence)

    def test_source_statement_and_current_cohort_agree(self):
        base = graduate(period="2022-09 — 2026-06")
        for evidence in (
            {"raw_text": "26年应届生"},
            {"self_evaluation": "本人为应届毕业生。"},
        ):
            facts = binding(base, **evidence)
            result, decision = compare(facts, "应届生")
            self.assertEqual(
                (result.state, decision), ("gap", RecommendationDecision.EXCLUDED)
            )
            self.assertEqual(result.evidence[0].record_id, "2")
            self.assertEqual(
                gate_projection(facts, TODAY)["gate_graduate_from"], "2027-01-01"
            )
            self.assertEqual(
                compare(facts, "应届生", date(2027, 1, 1))[1],
                RecommendationDecision.ELIGIBLE,
            )
            self.assertNotIn(
                "gate_graduate_from", gate_projection(facts, date(2027, 1, 1))
            )
        old = graduate(period="2020-09 — 2024-06")
        self.assertFalse(
            binding(old, self_evaluation="本人为应届毕业生。").stage_facts.claims
        )

    def test_declaration_date_is_not_the_import_date(self):
        base = _FACTS.validate_python(document(1)["facts"])
        self.assertFalse(binding(base, raw_text="工作年限：应届生").stage_facts.claims)
        facts = binding(
            base, raw_text="工作年限：应届生", source_updated_at=date(2026, 3, 1)
        )
        self.assertEqual(compare(facts, "应届生")[0].state, "gap")
        self.assertEqual(compare(facts, "应届生", date(2026, 2, 1))[0].state, "unknown")

    def test_no_identity_from_old_text_hiring_or_job_preference(self):
        for text in (
            "期望岗位：销售实习生",
            "2024年应届生",
            "负责招聘2026年应届生",
            "计划录用应届毕业生",
            "面向应届生的培训",
            "我不是在校生",
            "曾为实习生",
            "在读学员的维护",
            "非实习生",
            "求职意向\n2026年应届生",
            "指导实习生",
            "实习生导师",
            "项目经历\n在校生",
            "工作内容：负责培训实习生",
        ):
            with self.subTest(text=text):
                self.assertEqual(
                    list(
                        _identity_claims(
                            text,
                            raw=True,
                            observed_on=TODAY,
                            declared_on=TODAY,
                            graduate_year=TODAY.year,
                        )
                    ),
                    [],
                )

    def test_enrolled_source_without_school_name_and_expired_record(self):
        base = _FACTS.validate_python(document(1)["facts"])
        facts = binding(base, education_id=12)
        result, decision = compare(facts, "在校生")
        self.assertEqual(decision, RecommendationDecision.EXCLUDED)
        self.assertEqual(
            (result.evidence[0].source_type, result.evidence[0].record_id),
            ("resume_education", "12"),
        )
        for changes in (
            {"end_date": date(2025, 12, 1)},
            {"start_date": date(2027, 1, 1)},
            {"fetched_at": date(2025, 12, 1)},
        ):
            result, decision = compare(
                binding(base, education_id=12, **changes), "在校生"
            )
            self.assertEqual(
                (result.state, decision), ("unknown", RecommendationDecision.ELIGIBLE)
            )

    def test_only_current_personal_internship_conflicts(self):
        for role, change, gap in (
            ("销售实习生", {}, True),
            ("销售", {"employment_type": 3}, True),
            ("实习生导师", {}, False),
            ("实习生 导师", {"employment_type": 3}, False),
            ("求职意向：销售实习生", {}, False),
            ("应聘实习生", {}, False),
            ("曾任销售实习生", {}, False),
            ("实习指导老师", {}, False),
            ("销售实习生", {"ongoing": False}, False),
            ("销售实习生", {"historical": True}, False),
            ("销售实习生", {"end_date": "2025-06", "end_precision": 2}, False),
            ("销售实习生", {"start_date": "2027-01", "start_precision": 2}, False),
        ):
            with self.subTest(role=role, change=change):
                raw = document(1, title=role)["facts"]
                exp = raw["occupational_facts"]["experiences"][0]
                exp.update({"ongoing": True, **change})
                facts = binding(_FACTS.validate_python(raw))
                result, decision = compare(facts, "实习生")
                self.assertEqual(result.state == "gap", gap)
                self.assertEqual(decision == RecommendationDecision.EXCLUDED, gap)
                self.assertEqual(
                    "gate_intern_from" in gate_projection(facts, TODAY), gap
                )
