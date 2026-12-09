import unittest
from datetime import date

from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.util.resume_response_util import _age_on, _resume_issue


class ResumeSummaryTests(unittest.TestCase):
    def test_age_uses_only_valid_birth_date_or_birth_month(self):
        today = date(2026, 12, 1)
        self.assertEqual(_age_on(2000, 12, 1, today), 26)
        self.assertEqual(_age_on(2000, 12, 2, today), 25)
        self.assertEqual(_age_on(2026, 12, 1, today), 0)
        self.assertEqual(_age_on(2000, 11, None, today), 26)
        self.assertEqual(_age_on(2000, 12, None, date(2026, 11, 30)), 25)
        self.assertIsNone(_age_on(2030, 11, None, today))
        self.assertIsNone(_age_on(2000, None, None, today))
        self.assertIsNone(_age_on(2001, 2, 29, today))
        self.assertIsNone(_age_on(2030, 1, 1, today))

    def test_review_uses_only_current_parser_review_reason(self):
        row = {
            "status": ResumeStatus.REVIEW,
            "parse_status": ParseStatus.SUCCEEDED,
            "parse_issue": "历史解析失败",
            "invalid_reason": "历史作废理由",
            "review_warnings": ["解析候选待人工复核"],
            "manual_review_issue": None,
        }
        self.assertIsNone(_resume_issue(row))
        manual = {**row, "manual_review_issue": "需要核对教育年份"}
        self.assertEqual(_resume_issue(manual), "需要核对教育年份")
        self.assertEqual(
            _resume_issue({**manual, "review_warnings": ["PDF 有页面无法读取。"]}),
            "PDF 有页面无法读取。",
        )
        self.assertEqual(
            _resume_issue({**row, "review_warnings": ["请核对同页多份档案的归属"]}),
            "请核对同页多份档案的归属",
        )

    def test_review_ignores_references_to_original_content_and_paths(self):
        row = {
            "status": ResumeStatus.REVIEW,
            "review_warnings": [
                "请查看/Users/private/原件.pdf",
                "位置 data/private/item.pdf",
                "原文：只在详情中查看",
            ],
            "manual_review_issue": "核对 13800138000 test@example.org",
        }
        self.assertEqual(_resume_issue(row), "核对 [电话] [邮箱]")

    def test_failure_uses_only_the_failed_attempt_and_redacts_contact_values(self):
        row = {
            "status": ResumeStatus.FAILED,
            "parse_status": ParseStatus.FAILED,
            "parse_issue": "解析失败：test@example.org 13800138000",
            "manual_review_issue": "历史审核理由",
            "invalid_reason": "作废理由",
        }
        self.assertEqual(_resume_issue(row), "解析失败：[邮箱] [电话]")
        self.assertIsNone(_resume_issue({**row, "parse_status": ParseStatus.CANCELLED}))
        self.assertIsNone(_resume_issue({**row, "parse_issue": "  "}))
        self.assertIsNone(_resume_issue({**row, "status": ResumeStatus.PARSED}))
        self.assertEqual(
            _resume_issue({**row, "status": ResumeStatus.INVALID}), "作废理由"
        )
