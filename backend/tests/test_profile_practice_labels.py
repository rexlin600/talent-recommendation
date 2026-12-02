import unittest

from app.services.talent.practice_labels import practice_labels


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
