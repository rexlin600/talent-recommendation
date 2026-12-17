import unittest
from unittest.mock import patch

from app.core.config import Settings
from app.schemas.job.portrait import JobOccupationalTarget
from app.services.job.portrait.occupational_target import build_occupational_target
from app.services.knowledge.work_activities import work_activity_terms
from app.services.recommendation import windows
from app.services.talent.profile.practice_labels import indexed_practice_labels


class JobOccupationalTargetTests(unittest.TestCase):
    def test_three_dimensions_are_cited_and_reach_search_even_without_a_gate(self):
        target = build_occupational_target(
            {
                "basic_id": 71,
                "title": "商务专员",
                "duty_id": 43,
                "snapshot_id": 12,
                "input_text": "岗位登记\n所属行业\t消费品/批发/零售\n职责",
                "responsibilities": [
                    "负责拓展新客户，定期拜访客户。",
                    "任职要求：",
                    "熟悉软件需求分析",
                ],
            },
            [],
        )
        model = JobOccupationalTarget.model_validate(target)
        self.assertEqual(
            [s.label for s in model.industries], ["消费品", "批发", "零售"]
        )
        self.assertEqual(model.industries[0].evidence.line_no, 2)
        self.assertEqual(
            [s.label for s in model.work_content], ["客户开发", "客户拜访"]
        )
        self.assertEqual(model.work_content[0].evidence.source_id, "43")
        with (
            patch.object(windows, "lexical_candidates", return_value=[]) as es,
        ):
            windows._recall_lanes(
                Settings(_env_file=None, recommendation_vector_enabled=True),
                [],
                job_context={"occupational_target": target},
            )
        self.assertIn("客户拜访", es.call_args.args[1])
        self.assertTrue(
            {"商务专员", "消费品", "客户开发"}.issubset(es.call_args.args[1])
        )

    def test_roles_and_duties_of_other_vacancies_are_not_comparison_targets(self):
        quote = "收银员（女）160以上"
        requirement = {
            "tier": "tag",
            "kind": "role",
            "label": "收银员",
            "evidence": [
                {
                    "source_table": "job_duty",
                    "source_id": "2",
                    "field": "responsibilities",
                    "quote": quote,
                }
            ],
        }
        archive = {
            "basic_id": 1,
            "title": "服务员",
            "duty_id": 2,
            "responsibilities": [
                "服务员（不限）",
                "负责餐台清洁",
                quote,
                "负责收银结算",
            ],
        }
        target = build_occupational_target(archive, [requirement])
        self.assertEqual([s["label"] for s in target["positions"]], ["服务员"])
        self.assertEqual([s["label"] for s in target["work_content"]], ["餐台清洁"])
        self.assertFalse(
            build_occupational_target({"basic_id": 3, "title": "岗位"}, [])["positions"]
        )

    def test_appended_recruitment_attributes_do_not_become_occupational_targets(self):
        target = build_occupational_target(
            {"basic_id": 9, "title": "品检员（女）160以上"}, []
        )
        self.assertEqual(target["positions"][0]["label"], "品检员")
        self.assertEqual(target["positions"][0]["evidence"]["quote"], "品检员")

    def test_indexed_activities_require_a_real_action_on_the_matching_object(self):
        for no in (
            "收获客户好评",
            "开发客户管理系统",
            "团队负责客户开发",
            "参加客户开发培训课程",
        ):
            self.assertNotIn("客户开发", indexed_practice_labels(no))
        self.assertIn("客户开发", indexed_practice_labels("负责拓展新客户"))
        self.assertNotIn("客户开发", work_activity_terms("开发客户管理系统"))
        for text in (
            "开发客户投诉处理系统",
            "客服系统用于处理客户投诉",
            "负责客户投诉处理系统开发",
        ):
            self.assertNotIn("客户开发", work_activity_terms(text))
            self.assertNotIn("客户投诉处理", work_activity_terms(text))
        self.assertIn("设备检修", work_activity_terms("检修机械设备"))
        self.assertEqual(
            work_activity_terms("账目核对等工作"), work_activity_terms("核对账目")
        )
        self.assertEqual(
            work_activity_terms("上架陈列摆放"), work_activity_terms("陈列商品")
        )

    def test_specific_maintenance_and_customer_service_actions(self):
        for phrase, expected in (
            ("项目基础设施设备巡查", "设备巡检"),
            ("配电室高压设备的巡视监控", "设备巡检"),
            ("负责设备日常维护", "设备检修"),
            ("负责设备保全工作", "设备检修"),
            ("跟进工程维修单台账", "维修工单处理"),
            ("处理客户意见和\n投诉", "客户投诉处理"),
            ("做好工单、数据记录", "工单记录"),
        ):
            self.assertIn(expected, work_activity_terms(phrase))
        for phrase in ("未处理客户投诉", "不受理投诉", "处理客户意见\n投诉"):
            self.assertNotIn("客户投诉处理", work_activity_terms(phrase))
        self.assertNotIn("设备检修", work_activity_terms("整理设备维护记录"))
        self.assertNotIn("工单处理", work_activity_terms("做好工单、数据记录"))
