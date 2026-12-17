import unittest
from datetime import date

from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.util.resume_response_util import _age_on, resume_issue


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

    def test_success_ignores_historical_review_and_failure_reasons(self):
        self.assertIsNone(
            resume_issue(
                {
                    "status": ResumeStatus.PARSED,
                    "parse_status": ParseStatus.SUCCEEDED,
                    "parse_issue": "历史解析失败",
                    "invalid_reason": "历史作废理由",
                    "review_warnings": ["请核对同页多份档案的归属"],
                    "manual_review_issue": "需要核对教育年份",
                }
            )
        )

    def test_invalid_resume_explains_failure_without_exposing_contacts_or_paths(self):
        row = {
            "status": ResumeStatus.FAILED,
            "invalid_reason": "非简历 13800138000 test@example.org",
        }
        self.assertEqual(resume_issue(row), "无效简历，非简历 [电话] [邮箱]")
        self.assertEqual(
            resume_issue({**row, "invalid_reason": "请查看/Users/private/原件.pdf"}),
            "无效简历",
        )

    def test_failure_uses_only_the_failed_attempt_and_redacts_contact_values(self):
        row = {
            "status": ResumeStatus.FAILED,
            "parse_status": ParseStatus.FAILED,
            "parse_issue": "解析失败：test@example.org 13800138000",
            "manual_review_issue": "历史审核理由",
        }
        self.assertEqual(resume_issue(row), "解析失败：[邮箱] [电话]")
        self.assertEqual(
            resume_issue({**row, "parse_status": ParseStatus.CANCELLED}),
            "已取消解析，可重新解析。",
        )
        self.assertEqual(
            resume_issue({**row, "parse_issue": "  "}),
            "未能解析简历，请检查原文后重试。",
        )
        self.assertIsNone(resume_issue({**row, "status": ResumeStatus.PARSED}))
