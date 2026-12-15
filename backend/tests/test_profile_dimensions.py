import unittest
from datetime import datetime

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.services.talent.profile.dimensions import generate_dimension

AS_OF = datetime(2026, 12, 3)


def frozen(facts, knowledge=None):
    return {
        "primary_resume_id": 1,
        "talent_id": 8,
        "facts": facts,
        "knowledge": knowledge or {},
    }


class PortraitDimensionsTests(unittest.TestCase):
    def test_generic_tools_and_section_headings_remain_experience_only(self):
        text = (
            "通过各种工具制作宣传视频。使用多种作图软件记录状态。采用仓储管理系统跟踪货物。"
            "研发部分：协助进行产品研究。设计部分工作：协助完成方案评审。"
        )
        inputs = frozen(
            {
                "resume_project_experience": [
                    {
                        "id": 3,
                        "resume_id": 1,
                        "project_name": "素材管理",
                        "project_content": text,
                        "tech_stack": "相关工具、Figma",
                    }
                ]
            }
        )
        skills = generate_dimension("skill_method", inputs, AS_OF)
        self.assertEqual([item["label"] for item in skills], ["Figma", "仓储管理系统"])
        experience = generate_dimension("experience", inputs, AS_OF)
        self.assertIn(text, experience[0]["facts"].values())

    def test_all_dimensions_empty_and_unknown_dimension_rejected(self):
        for key in DIMENSION_KEYS:
            self.assertEqual(generate_dimension(key, frozen({}), AS_OF), [])
        with self.assertRaises(ValueError):
            generate_dimension("secret", frozen({}), AS_OF)

    def test_unsupported_skill_code_historical_grade_and_negative_usage(self):
        inputs = frozen(
            {
                "resume_skill": [
                    {
                        "id": 1,
                        "resume_id": 2,
                        "supplement_id": 7,
                        "skill_type": 2,
                        "skill_name": "工具A",
                        "concept_code": "WRONG",
                        "proficiency_code": 5,
                    }
                ],
                "resume_project_experience": [
                    {
                        "id": 5,
                        "resume_id": 1,
                        "project_name": "实验",
                        "tech_stack": "Python、Python",
                        "responsibilities": "未使用PowerBI。使用Python分析。希望使用Ruby提速。",
                    }
                ],
                "resume_certificate": [
                    {"id": 3, "resume_id": 1, "certificate_name": "驾驶证"}
                ],
            },
            {
                "skill": {
                    "WRONG": {
                        "label": "职业倾向",
                        "reference": "WRONG",
                        "qualifier": "CONDITION",
                    }
                }
            },
        )
        old, python = generate_dimension("skill_method", inputs, AS_OF)
        self.assertEqual(
            (old["label"], old["historical"], old["concept_code"]),
            ("工具A", True, None),
        )
        self.assertEqual(old["projections"][0]["values"]["proficiency_code"], 0)
        self.assertEqual(
            (
                python["label"],
                python["kind"],
                python["evidence"][0]["source_record_id"],
            ),
            ("Python", "skill_use", 5),
        )
        inputs["facts"]["resume_project_experience"][0]["responsibilities"] = (
            "驾驶轻型货车配送物料。"
        )
        self.assertIn(
            "驾驶轻型货车",
            [i["label"] for i in generate_dimension("skill_method", inputs, AS_OF)],
        )

    def test_same_episode_and_cross_resume_parent_links_and_industry_provenance(self):
        inputs = frozen(
            {
                "resume_work_experience": [
                    {
                        "id": 1,
                        "resume_id": 1,
                        "position_title": "销售",
                        "company_id": 9,
                        "company_name": "甲公司",
                        "industry_concept_code": "MANUF",
                        "start_date": "2020-01-01",
                        "start_precision": 1,
                        "is_ongoing": 1,
                    }
                ],
                "resume_project_experience": [
                    {
                        "id": 6,
                        "resume_id": 1,
                        "work_experience_id": 1,
                        "project_name": "项目甲",
                        "project_achievements": "交付20套",
                    },
                    {
                        "id": 7,
                        "resume_id": 2,
                        "supplement_id": 2,
                        "work_experience_id": 1,
                        "project_name": "历史项目",
                    },
                ],
            },
            {
                "company": {
                    "9": {
                        "id": 9,
                        "reference": "9",
                        "label": "甲企业",
                        "industry_json": ["AUTO"],
                    }
                },
                "industry": {
                    "MANUF": {"reference": "MANUF", "label": "制造业"},
                    "AUTO": {"reference": "AUTO", "label": "汽车业"},
                },
            },
        )
        job, proj, older = generate_dimension("experience", inputs, AS_OF)
        self.assertEqual(
            job["facts"]["experience_ref"], proj["facts"]["parent_experience_ref"]
        )
        self.assertNotIn("parent_experience_ref", older["facts"])
        self.assertEqual(proj["facts"]["parent_company_name"], "甲公司")
        self.assertNotIn("parent_company_name", older["facts"])
        self.assertEqual(proj["evidence"][0]["snippet"], "交付20套")
        self.assertIn("2020 — 至今", job["detail"])
        company, actual, directory = generate_dimension(
            "industry_company", inputs, AS_OF
        )
        self.assertEqual(company["label"], "甲企业")
        self.assertEqual(
            (actual["facts"]["origin"], directory["facts"]["origin"]),
            ("experience", "company_directory"),
        )
        self.assertEqual(
            [
                item["projections"][0]["values"]["tag_type"]
                for item in [actual, directory]
            ],
            [4, 5],
        )

    def test_high_school_needs_explicit_degree_and_origin_eligibility(self):
        inputs = frozen(
            {
                "resume_education": [
                    {
                        "id": 1,
                        "resume_id": 1,
                        "school_name": "甲校",
                        "education_level": 1,
                    },
                    {
                        "id": 2,
                        "resume_id": 1,
                        "education_level": 1,
                        "degree_name": "普通高中",
                    },
                    {"id": 3, "resume_id": 9, "school_name": "未采纳"},
                ]
            }
        )
        broad, high = generate_dimension("education", inputs, AS_OF)
        self.assertIsNone(broad["facts"]["education_rank"])
        self.assertEqual(high["facts"]["education_rank"], "HIGH_SCHOOL")

    def test_credential_types_expiry_today_and_historical_intents(self):
        inputs = frozen(
            {
                "resume_certificate": [
                    {
                        "id": 8,
                        "resume_id": 1,
                        "certificate_id": 33,
                        "certificate_name": "资格证",
                        "valid_until": "2026-12-03",
                    },
                    {
                        "id": 9,
                        "resume_id": 1,
                        "certificate_name": "资质B",
                        "valid_until": "2026-12-02",
                    },
                ],
                "resume_language": [
                    {
                        "id": 10,
                        "resume_id": 1,
                        "language_name": "法语",
                        "proficiency_text": "B2",
                    }
                ],
                "resume_intent": [
                    {
                        "id": 1,
                        "resume_id": 1,
                        "is_primary": 0,
                        "expected_title": "候选方向",
                    },
                    {
                        "id": 2,
                        "resume_id": 2,
                        "supplement_id": 8,
                        "is_primary": 1,
                        "expected_title": "其他方向",
                    },
                    {
                        "id": 3,
                        "resume_id": 1,
                        "is_primary": 1,
                        "expected_title": "工程师",
                        "notice_period_days": 0,
                        "salary_min": "15000.00",
                        "salary_currency": "CNY",
                        "salary_period": 1,
                    },
                ],
            },
            {
                "certificate": {
                    "33": {
                        "id": 33,
                        "reference": "33",
                        "label": "标准资格证",
                        "certificate_type": 1,
                    }
                }
            },
        )
        cert, expired, language = generate_dimension(
            "credential_language", inputs, AS_OF
        )
        self.assertEqual(cert["projections"][0]["values"]["qualification_type"], 1)
        self.assertNotIn("已到期", cert["detail"])
        self.assertIn("已到期", expired["detail"])
        self.assertIn("B2", language["detail"])
        intent, alternative = generate_dimension("intent", inputs, AS_OF)
        self.assertEqual(intent["label"], "工程师")
        self.assertIn("0 天可到岗", intent["detail"])
        self.assertEqual(alternative["label"], "候选方向")
        self.assertFalse(alternative["facts"]["is_primary"])
