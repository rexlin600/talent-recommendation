import unittest
from datetime import datetime

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.services.talent.profile.dimensions import generate_dimensions
from app.services.talent.profile.display import portrait_tags
from app.services.talent.profile.findings import summarize


def ref(table, record=1, resume=11, snippet="原料溯源"):
    return {
        "source_type": table,
        "source_record_id": record,
        "source_resume_id": resume,
        "snippet": snippet,
    }


def item(label, *refs, **extra):
    return {
        "label": label,
        "detail": label,
        "historical": False,
        "evidence": list(refs),
    } | extra


def generate(*, dims=None, facts=None):
    dimensions = {key: [] for key in DIMENSION_KEYS} | (dims or {})
    return summarize(
        {"primary_resume_id": 11, "facts": facts or {}, "knowledge": {}},
        dimensions,
        datetime(2026, 12, 2, 15),
    )


class ProfileFindingsTests(unittest.TestCase):
    def test_counts_distinct_rows_and_keeps_unknown_separate(self):
        single = item(
            "一条记录重复引用",
            ref("resume_work_experience"),
            ref("resume_work_experience"),
        )
        multiple = item("多个来源", *(ref("resume_education", i) for i in range(6)))
        result = generate(
            dims={"experience": [single, single], "education": [multiple]}
        )
        self.assertEqual(result["dimensions"]["experience"]["score"], 1)
        self.assertEqual(result["dimensions"]["education"]["score"], 5)
        self.assertIn("6 条", result["dimensions"]["education"]["basis"])
        self.assertIsNone(result["dimensions"]["intent"]["score"])
        self.assertIn("主意向", result["dimensions"]["intent"]["basis"])
        self.assertEqual(result["risks"], [])

    def test_achievement_preserves_scope_and_supplement_is_explicit(self):
        row = {
            "id": 3,
            "resume_id": 11,
            "position_title": "质检员",
            "work_achievements": "将返工率从 4% 降到 2%",
        }
        result = generate(
            facts={
                "resume_work_experience": [
                    row,
                    row
                    | {"id": 4, "resume_id": 12, "work_achievements": "未采纳的成果"},
                    row | {"id": 5, "resume_id": 12, "supplement_id": 9},
                ]
            }
        )
        (first,) = result["strengths"]
        self.assertIn("4% 降到 2%", first["title"])
        self.assertEqual(
            first["evidence"],
            [
                ref("resume_work_experience", 3, snippet=row["work_achievements"]),
                ref("resume_work_experience", 5, 12, snippet=row["work_achievements"]),
            ],
        )
        self.assertNotIn("未采纳", str(result))

    def test_skill_without_usage_and_current_vs_historical_levels(self):
        current = item(
            "批次追溯",
            ref("resume_skill"),
            facts={"proficiency_code": 3},
            concept_code="SK1",
        )
        historical = item(
            "只在过去使用",
            ref("resume_skill", 2, 12),
            historical=True,
            facts={"proficiency_code": 5},
        )
        practice = item(
            "批次追溯",
            ref("resume_project_experience", 6, snippet="实施批次追溯"),
            concept_code="SK1",
        )
        alone = generate(dims={"skill_method": [current, current, historical]})
        self.assertEqual(
            [r["code"] for r in alone["risks"]], ["SKILL_PRACTICE_TO_VERIFY"]
        )
        self.assertEqual(len(alone["risks"][0]["evidence"]), 1)
        used = generate(dims={"skill_method": [current, practice]})
        self.assertFalse(used["risks"])
        self.assertIn("熟练", used["strengths"][0]["detail"])
        self.assertEqual(len(used["strengths"][0]["evidence"]), 2)
        self.assertEqual(used["skills"], ["批次追溯"])

    def test_certificates_expiry_on_assessment_day_and_undisclosed_term(self):
        base = {"resume_id": 11, "certificate_name": "设备操作证"}
        result = generate(
            facts={
                "resume_certificate": [
                    base | {"id": 1, "valid_until": "2026-12-01"},
                    base
                    | {
                        "id": 2,
                        "certificate_name": "技术认证",
                        "valid_until": "2026-12-02",
                    },
                    base | {"id": 3, "certificate_name": "特种作业证"},
                    base | {"id": 4, "certificate_name": "课程结业证书"},
                ]
            },
        )
        self.assertEqual(
            [r["code"] for r in result["risks"]],
            ["CERTIFICATE_EXPIRED", "CERTIFICATE_VALIDITY_TO_VERIFY"],
        )
        self.assertEqual(
            [r["evidence"][0]["source_record_id"] for r in result["risks"]], [1, 3]
        )
        self.assertEqual(
            {r["evidence"][0]["source_record_id"] for r in result["strengths"]},
            {2, 3, 4},
        )

    def test_duration_only_is_not_a_demonstrated_strength(self):
        result = generate(
            facts={
                "resume_work_experience": [
                    {
                        "id": 3,
                        "resume_id": 11,
                        "position_title": "操作员",
                        "work_content": "工作1个月",
                    }
                ]
            }
        )
        self.assertEqual(result["strengths"], [])

    def test_occupational_labels_include_distinct_roles_and_supported_practice(self):
        table = "resume_work_experience"
        work = {
            "id": 1,
            "resume_id": 11,
            "position_title": "采购专员",
            "role_name": "供应商管理负责人",
            "responsibilities": (
                "负责供应商评估、合同谈判；协助库存盘点、编制盘点报告；未曾参与设备检验；"
                "团队负责质量审核；岗位要求：掌握成本核算"
            ),
            "work_content": "供应商评估；编制采购预算",
        }
        frozen = {
            "primary_resume_id": 11,
            "facts": {
                table: [
                    work,
                    {
                        "id": 2,
                        "resume_id": 12,
                        "responsibilities": "负责供应商评估",
                        "supplement_id": 5,
                    },
                    {
                        "id": 3,
                        "resume_id": 13,
                        "responsibilities": "负责原材料检验",
                    },
                ]
            },
            "knowledge": {},
        }
        assessed = datetime(2026, 12, 4)
        dimensions = generate_dimensions(frozen, assessed)
        tags = portrait_tags(
            None,
            1,
            {
                "sources": [
                    {"resume_id": 11, "revision": 1},
                    {"resume_id": 12, "revision": 2},
                ]
            },
            dimensions,
            summarize(frozen, dimensions, assessed),
            {(table, 12, 2): "5"},
        )
        self.assertEqual(
            {tag.name for tag in tags if tag.tag_type == 2},
            {"采购专员", "供应商管理负责人"},
        )
        practices = {tag.name: tag for tag in tags if tag.tag_type == 20}
        self.assertEqual(
            practices.keys(),
            {"供应商评估", "合同谈判", "协助库存盘点、编制盘点报告", "编制采购预算"},
        )
        evidence = practices["供应商评估"].evidence
        self.assertEqual(len(evidence), 2)
        self.assertEqual(evidence[0].snippet, "负责供应商评估、合同谈判")
        self.assertEqual((evidence[1].revision, evidence[1].supplement_id), (2, "5"))

    def test_work_duties_become_distinct_experience_statements_with_original_evidence(
        self,
    ):
        work = (
            "1、负责邀约患者 2、种植配台\n"
            "3、正畸复诊（粘托槽、附件、换丝、制作保持器等）\n"
            "4、拔牙、拔牙、简单根管；5、病例书写\n"
            "未曾参与团队管理\n不擅长混合牙列评估\n不会操作X线检查设备\n"
            "熟练操作数字化设备\n岗位要求：\n熟练操作新设备"
        )
        result = generate(
            facts={
                "resume_work_experience": [
                    {
                        "id": 6,
                        "resume_id": 11,
                        "position_title": "口腔助理医生（口腔科医生）",
                        "company_name": "某门诊部",
                        "start_date": "2024-10-01",
                        "start_precision": 2,
                        "is_ongoing": 1,
                        "responsibilities": work,
                        "work_content": work,
                    }
                ]
            },
        )
        titles = {row["title"]: row for row in result["strengths"]}
        self.assertEqual(
            list(titles),
            [
                "超2年口腔科工作经验",
                "具备口腔科患者邀约经验",
                "具备种植配台经验",
                "具备正畸复诊经验",
                "具备拔牙、简单根管经验",
            ],
        )
        self.assertEqual(len(titles), len(result["strengths"]))
        self.assertEqual(
            titles["具备种植配台经验"]["evidence"],
            [ref("resume_work_experience", 6, snippet="种植配台")],
        )
        self.assertIn(
            "某门诊部", titles["超2年口腔科工作经验"]["evidence"][0]["snippet"]
        )

    def test_related_appointments_are_not_double_counted(self):
        shared = {
            "resume_id": 11,
            "position_title": "售后工程师",
            "start_precision": 2,
            "end_precision": 2,
        }
        jobs = [
            shared | {"id": 1, "start_date": "2024-01-01", "end_date": "2024-12-01"},
            shared | {"id": 2, "start_date": "2024-07-01", "end_date": "2025-06-01"},
        ]
        (tenure,) = generate(facts={"resume_work_experience": jobs})["strengths"]
        self.assertEqual(tenure["title"], "超1年售后工程师工作经验")
        self.assertIn("累计1年6个月", tenure["detail"])
        self.assertEqual(
            [row["source_record_id"] for row in tenure["evidence"]], [1, 2]
        )

    def test_partial_dates_prevent_spurious_chronology_conflicts(self):
        row = {
            "id": 1,
            "resume_id": 11,
            "position_title": "生产专员",
            "start_date": "2025-08-01",
            "start_precision": 2,
            "end_date": "2025-01-01",
            "end_precision": 1,
        }
        result = generate(
            facts={
                "resume_work_experience": [
                    row,
                    row | {"id": 2, "end_date": "2024-01-01"},
                    row | {"id": 3, "end_precision": None},
                ]
            }
        )
        self.assertEqual(len(result["risks"]), 1)
        self.assertEqual(result["risks"][0]["evidence"][0]["source_record_id"], 2)

    def test_practice_compaction_preserves_the_claimed_role_scope(self):
        result = generate(
            facts={
                "resume_work_experience": [
                    {
                        "id": 4,
                        "resume_id": 11,
                        "responsibilities": "进行牙周评估（协助主诊医生）",
                    }
                ]
            }
        )
        self.assertEqual(
            result["strengths"][0]["title"], "具备进行牙周评估（协助主诊医生）经验"
        )

    def test_private_demographics_and_language_dimension_are_not_ability_facts(self):
        result = generate(
            facts={
                "resume_basic": [
                    {"id": 1, "resume_id": 11, "gender_code": 2, "birth_year": 1980}
                ],
                "resume_language": [
                    {
                        "id": 2,
                        "resume_id": 11,
                        "language_name": "英语",
                        "ability_name": "听力",
                    },
                    {
                        "id": 3,
                        "resume_id": 12,
                        "supplement_id": 9,
                        "language_name": "法语",
                        "proficiency_text": "C1",
                    },
                ],
                "resume_work_experience": [
                    {
                        "id": 4,
                        "resume_id": 11,
                        "work_content": "调试设备 联系电话 13800138000",
                    }
                ],
            }
        )
        self.assertEqual(len(result["strengths"]), 1)
        self.assertNotIn("13800138000", str(result))
        self.assertNotIn("1980", str(result))
        self.assertFalse(result["risks"])
