"""Guard write-only job contact channels during inline edits."""

import unittest

from app.exception.errors import BusinessError
from app.schemas.job.archive import EditJob
from app.services.job.service import JobService


class InlineJobContactTests(unittest.TestCase):
    def setUp(self):
        self.service = object.__new__(JobService)
        self.base = {
            "details": {
                "job_contact": [
                    {
                        "id": 51,
                        "sort_order": 1,
                        "name": "原联系人",
                        "contact_type": 2,
                        "phone_ciphertext": "original sealed phone",
                        "wechat_ciphertext": "original sealed wechat",
                    }
                ]
            }
        }

    def payload(self, *contacts):
        return EditJob.model_validate(
            {"editToken": 4, "details": {"contacts": contacts}}
        )

    def test_rename_and_reorder_keep_current_encrypted_channels(self):
        body = self.payload({"contactId": "51", "sortOrder": 2, "name": "新姓名"})
        result = self.service._detail_fields(1, body, base=self.base)["job_contact"][0]
        self.assertEqual(result["sort_order"], 2)
        self.assertEqual(result["name"], "新姓名")
        self.assertEqual(result["contact_type"], 2)
        self.assertEqual(result["phone_ciphertext"], "original sealed phone")
        self.assertEqual(result["wechat_ciphertext"], "original sealed wechat")
        self.assertNotIn("contact_id", result)

    def test_explicit_clear_does_not_clear_another_channel(self):
        body = self.payload(
            {"contactId": "51", "sortOrder": 2, "name": "新姓名", "phone": None}
        )
        result = self.service._detail_fields(1, body, base=self.base)["job_contact"][0]
        self.assertIsNone(result["phone_ciphertext"])
        self.assertEqual(result["wechat_ciphertext"], "original sealed wechat")

    def test_unknown_ownership_or_duplicate_reference_fail_closed(self):
        for rows in [
            [{"contactId": "90", "sortOrder": 1, "name": "外部项"}],
            [
                {"contactId": "51", "sortOrder": 1, "name": "甲"},
                {"contactId": "51", "sortOrder": 2, "name": "乙"},
            ],
            [
                {"contactId": "51", "sortOrder": 2, "name": "新姓名"},
                {"sortOrder": 1, "name": "原联系人"},
            ],
        ]:
            with self.subTest(rows=rows), self.assertRaises(BusinessError):
                self.service._detail_fields(1, self.payload(*rows), base=self.base)
