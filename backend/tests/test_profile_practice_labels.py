import unittest

from app.services.talent.profile.practice_labels import (
    practice_labels,
    responsibility_practices,
)


class NamedPracticeTests(unittest.TestCase):
    def test_explicit_bullets_preserve_action_and_skip_section_labels(self):
        text = "工作内容：负责日常多种事务。\n1、合同谈判：与供方协商价格并核对交付条款。• 团队管理：组织轮值排班和月度培训。"
        results = practice_labels(text)
        self.assertEqual([key for key, _ in results], ["合同谈判", "团队管理"])
        self.assertTrue(all(quote in text for _, quote in results))

    def test_negated_and_unsupported_headings_do_not_create_capabilities(self):
        for text in (
            "数据分析：未参与该项工作",
            "项目概述：某内部工具的改造",
            "合同谈判：无",
            None,
        ):
            with self.subTest(text=text):
                self.assertFalse(practice_labels(text))

    def test_personal_work_actions_keep_exact_source_without_inferred_level(self):
        value = "工作职责：跟进工单、处理客户投诉，协商赔付。主要负责库存管理工作；完成货物入库手续"
        expected = ["客户投诉", "库存管理", "货物入库手续"]
        actual = responsibility_practices(value)
        self.assertEqual([label for label, quote in actual], expected)
        self.assertTrue(all(quote in value for label, quote in actual))

    def test_warehouse_qualifier_keeps_inventory_movement_not_role_label(self):
        for action in ("核对仓库出入库", "负责库房的出入库", "办理仓储出入库登记"):
            with self.subTest(action=action):
                label, quote = responsibility_practices(action)[0]
                self.assertIn(label, {"出入库", "出入库登记"})
                self.assertEqual(quote, action)
        for action in (
            "仓库出入库人员",
            "协助核对仓库出入库",
            "团队负责仓库出入库",
            "计划办理仓库出入库",
        ):
            with self.subTest(action=action):
                self.assertEqual(responsibility_practices(action), [])

    def test_personal_duty_separate_from_an_earlier_completed_coordination_item(self):
        unrelated = "协同项目组完成质检,整理工单,核对资料,联系供应商,处理客户投诉"
        self.assertEqual(
            responsibility_practices(unrelated), [("客户投诉", "处理客户投诉")]
        )
        for blocked in (
            "协同项目组,整理工单,核对资料,联系供应商,处理客户投诉",
            "协同项目组完成质检,处理客户投诉",
            "协同项目组处理客户投诉,整理工单,核对资料,联系供应商,处理客户投诉",
            "协助项目组完成质检,整理工单,核对资料,联系供应商,处理客户投诉",
            "协同项目组完成质检,整理工单,核对资料,联系供应商,计划处理客户投诉",
            "协同项目组完成质检,整理工单,核对资料,联系供应商,处理客户投诉,但这不属于本人职责",
        ):
            with self.subTest(blocked=blocked):
                self.assertEqual(responsibility_practices(blocked), [])

    def test_completion_adverb_preserves_registration_scope(self):
        for text in ("准确完成货物出入库登记", "本人准确地完成货物出入库登记"):
            with self.subTest(text=text):
                self.assertEqual(
                    responsibility_practices(text), [("货物出入库登记", text)]
                )
        for text in (
            "计划准确完成货物出入库登记",
            "团队负责准确完成货物出入库登记",
            "团队准确完成盘点，准确完成货物出入库登记",
            "公司准确处理客户投诉，准确完成货物出入库登记",
            "未负责准确完成货物出入库登记",
            "协助准确完成货物出入库登记",
        ):
            with self.subTest(text=text):
                self.assertEqual(responsibility_practices(text), [])

    def test_action_rules_refuse_role_and_unproven_actor_or_scope(self):
        for sentence in (
            "客户投诉专员",
            "客户投诉流程制定",
            "处理客户投诉流程制定",
            "库存管理",
            "曾未负责仓储管理",
            "团队负责接待、处理客户投诉",
            "同事处理客户咨询，我负责其他工作",
            "协助开展仓储管理",
            "负责仓储盘点培训",
            "学习处理客户投诉",
            "处理客户投诉不属于本人职责",
        ):
            with self.subTest(sentence=sentence):
                self.assertEqual(responsibility_practices(sentence), [])
