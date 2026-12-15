import unittest

from app.dao.job.requirements import requirement_uses
from app.services.job.portrait.basic_requirements import basic_requirements
from app.services.job.portrait.declarations import demographic_requirement
from app.services.job.portrait.rules import condition_metadata
from app.services.recommendation.rules import (
    expected_hard_ids,
    recommendation_criteria,
    summarize_criteria,
)


def published(kind, label, tier="hard", **fields):
    row = {
        "kind": kind,
        "tier": tier,
        "basis": "explicit",
        "label": label,
        "use_gate": tier == "hard",
        "use_rank": tier != "hard",
        **fields,
    }
    return row | condition_metadata(row)


class JobBasicRequirementTests(unittest.TestCase):
    def test_experience_field_headings_and_waivers_do_not_create_ranked_conditions(
        self,
    ):
        for label in ("岗位要求:", "职位要求：", "0", "无要求", "经验不限"):
            with self.subTest(label=label):
                row = published("business_domain", label, "preferred", id=1)
                self.assertEqual(requirement_uses(row), (False, False, False))
                self.assertEqual(recommendation_criteria([row]), [])
        real = published("business_domain", "3C 数码零售", "preferred", id=2)
        self.assertTrue(requirement_uses(real)[1])

    def test_unpublished_and_unrestricted_are_distinct(self):
        self.assertEqual(basic_requirements(None), [])
        rows = [
            published("education", "学历不限"),
            published("work_years", "无工作经验要求"),
            published(
                "work_years", "最低 0 年工作经验", id=4, unit="year", min_value=0
            ),
            published("age_declaration", "年龄不限"),
            published("gender_declaration", "性别无要求"),
            published("education", "硕士", enabled=False),
            published("work_years", "三年", basis="inferred"),
            published("role", "销售经验", unit="year", min_value=5),
        ]
        self.assertEqual(
            [(fact.kind, fact.entries) for fact in basic_requirements(rows)],
            [
                ("gender", []),
                ("age", []),
                ("education", []),
                ("work_years", []),
                ("expected_city", []),
                ("current_location", []),
            ],
        )
        self.assertEqual(expected_hard_ids([rows[2]]), set())
        self.assertEqual(recommendation_criteria([rows[2]]), [])

    def test_multiple_strengths_and_provenance_survive_public_summary(self):
        proof = {
            "source_table": "job_parse_snapshot",
            "source_id": 13,
            "field": "input_text",
            "line_no": 3,
            "quote": "工作年限 2–4 年，上限可放宽",
        }
        rows = [
            published(
                "education", "本科优先", "preferred", id=12, unit="degree", min_value=3
            ),
            published("education", "高中", id=11, unit="degree", min_value=1),
            published(
                "work_years",
                "经验",
                id=13,
                unit="year",
                min_value=2,
                max_value=4,
                max_soft=True,
                evidence=[proof],
            ),
            published(
                "work_years",
                "5 年经验加分",
                "tag",
                id=14,
                unit="year",
                min_value=5,
                adjustment={"operation": "added"},
            ),
            published("gender_declaration", "性别要求 女", "preferred", id=15),
            published("age_declaration", "年龄要求 18–35岁", id=16),
        ]
        facts = {item.kind: item.entries for item in basic_requirements(rows)}
        self.assertEqual(
            [(entry.tier, entry.use, entry.label) for entry in facts["education"]],
            [
                ("hard", "qualification", "高中及以上"),
                ("preferred", "ranking", "本科及以上"),
            ],
        )
        self.assertEqual(facts["work_years"][0].label, "2–4 年工作经验（上限可放宽）")
        self.assertEqual(facts["work_years"][0].evidence[0].source_id, "13")
        self.assertEqual(facts["work_years"][0].evidence[0].line_no, 3)
        self.assertTrue(facts["work_years"][1].adjusted)
        self.assertEqual(
            (facts["work_years"][1].tier, facts["work_years"][1].use),
            ("tag", "ranking"),
        )
        for key, code in (("age", "16"), ("gender", "15")):
            self.assertEqual(
                (facts[key][0].tier, facts[key][0].use, facts[key][0].requirement_id),
                ("hard", "qualification", code),
            )
        summary = summarize_criteria(recommendation_criteria(rows), requirements=rows)
        self.assertEqual(summary.basic_requirements, basic_requirements(rows))
        self.assertEqual(expected_hard_ids(rows), {"11", "13", "15", "16"})
        self.assertIn("性别要求 女", summary.hard)
        self.assertIn("年龄要求 18–35岁", summary.hard)

    def test_demographic_age_bounds_and_legacy_tiers(self):
        for label, bounds in (
            ("年龄要求 18–35岁", (18, 35)),
            ("年龄不超过35岁", (None, 35)),
            ("年龄未满35岁", (None, 34)),
            ("年龄18岁及以上", (18, None)),
            ("年龄至少18周岁", (18, None)),
            ("年龄高于18岁", (19, None)),
            ("年龄要求 25岁", (25, 25)),
        ):
            with self.subTest(label=label):
                legacy = {
                    "id": 5,
                    "kind": "age_declaration",
                    "tier": "preferred",
                    "basis": "explicit",
                    "label": label,
                    "use_gate": False,
                    "use_rank": False,
                }
                requirement = demographic_requirement(legacy)
                self.assertEqual((requirement.min_age, requirement.max_age), bounds)
                self.assertEqual(requirement_uses(legacy), (True, False, False))
                self.assertEqual(expected_hard_ids([legacy]), {"5"})
                self.assertEqual(condition_metadata(legacy)["tier"], "hard")
        for label in ("年龄不限", "35–18岁", "年龄35岁以外"):
            self.assertIsNone(
                demographic_requirement(published("age_declaration", label))
            )
            self.assertEqual(
                requirement_uses(published("age_declaration", label)),
                (False, False, False),
            )

    def test_cross_field_alternatives_share_one_clause_and_one_id(self):
        row = published(
            "education",
            "学历或经历任一满足",
            id=48,
            rule={
                "operator": "any",
                "same_experience": False,
                "terms": [
                    {
                        "kind": "education",
                        "label": "本科",
                        "unit": "degree",
                        "min_value": 3,
                    },
                    {
                        "kind": "work_years",
                        "label": "3年工作经验",
                        "unit": "year",
                        "min_value": 3,
                    },
                ],
            },
        )
        facts = {item.kind: item.entries for item in basic_requirements([row])}
        self.assertEqual(facts["education"], facts["work_years"])
        self.assertEqual(facts["education"][0].label, "本科及以上 或 至少 3 年工作经验")
        self.assertEqual(facts["education"][0].requirement_id, "48")
        self.assertEqual(expected_hard_ids([row]), {"48"})

    def test_unverifiable_degree_note_cannot_block_a_recommendation(self):
        row = published("education", "必须取得学士学位", id=42, use_gate=False)
        self.assertEqual(row["use"], "review")
        self.assertEqual(recommendation_criteria([row]), [])
        self.assertEqual(expected_hard_ids([row]), set())

    def test_a_scoped_duration_in_a_group_keeps_its_subject(self):
        row = published(
            "education",
            "学历或特定工作经历",
            id=50,
            rule={
                "operator": "any",
                "same_experience": False,
                "terms": [
                    {
                        "kind": "education",
                        "label": "本科",
                        "unit": "degree",
                        "min_value": 3,
                    },
                    {"kind": "role", "label": "销售", "unit": "year", "min_value": 2},
                ],
            },
        )
        facts = {item.kind: item.entries for item in basic_requirements([row])}
        self.assertEqual(
            facts["education"][0].label, "本科及以上 或 销售（至少 2 年工作经验）"
        )
        self.assertEqual(facts["work_years"], [])

    def test_legacy_group_containing_review_declaration_cannot_gate_or_rank(self):
        for tier in ("hard", "preferred"):
            row = published(
                "education",
                "组合条件",
                tier,
                id=49,
                rule={
                    "operator": "all",
                    "same_experience": False,
                    "terms": [
                        {"kind": "education", "label": "本科"},
                        {"kind": "age_declaration", "label": "年龄要求 30岁以下"},
                    ],
                },
            )
            self.assertEqual(row["use"], "review")
            self.assertFalse(row["use_recall"] or row["use_gate"] or row["use_rank"])
            self.assertEqual(expected_hard_ids([row]), set())
            self.assertEqual(recommendation_criteria([row]), [])
            facts = {item.kind: item.entries for item in basic_requirements([row])}
            self.assertEqual(facts["age"][0].use, "review")
