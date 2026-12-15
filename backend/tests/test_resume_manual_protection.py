import json
import unittest
from datetime import date
from unittest.mock import Mock

from cryptography.fernet import Fernet
from pydantic import SecretStr

from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_manual_protection import ManualEditProtection
from app.core.config import Settings
from app.schemas.resume.profile import ResumeProfile
from app.services.resume.archive import ArchiveService


class ManualEditProtectionTests(unittest.TestCase):
    def setUp(self):
        self.crypto = ResumeCrypto(SecretStr(Fernet.generate_key().decode()))
        self.guard = ManualEditProtection(self.crypto, 7)

    def test_only_cleared_fields_are_protected_after_reorder_and_restore(self):
        before = ResumeProfile.model_validate(
            {
                "basic": {"currentLocation": "旧所在地"},
                "work": [
                    {
                        "companyName": "甲公司",
                        "positionTitle": "开发",
                        "departmentName": "数据部",
                    },
                    {"companyName": "乙公司", "positionTitle": "运营"},
                ],
            }
        )
        after = before.model_copy(deep=True)
        after.basic.current_location = None
        after.work[0].department_name = None
        after.work.reverse()
        self.guard.record(before, after)
        guard = ManualEditProtection(self.crypto, 7, self.guard.payload())
        self.assertTrue(guard.blocks_field("basic.currentLocation"))
        self.assertFalse(guard.blocks_field("basic.nativePlace"))
        self.assertTrue(guard.blocks_field("work.1.departmentName"))
        self.assertFalse(guard.blocks_field("work.0.departmentName"))
        original_order = after.model_copy(deep=True)
        original_order.work.reverse()
        guard.record(after, original_order)
        self.assertTrue(guard.blocks_field("work.0.departmentName"))
        self.assertFalse(guard.blocks_field("work.1.departmentName"))
        guard.record(original_order, before)
        self.assertFalse(guard.blocks_field("basic.currentLocation"))
        self.assertFalse(guard.blocks_field("work.0.departmentName"))

    def test_deleted_tenure_matches_a_richer_parse_without_plaintext_or_index(self):
        before = ResumeProfile.model_validate(
            {
                "work": [
                    {
                        "companyName": "甲公司",
                        "positionTitle": "开发",
                        "startDate": "2018-01-01",
                        "startPrecision": 1,
                    },
                    {
                        "companyName": "甲公司",
                        "positionTitle": "开发",
                        "startDate": "2023-01-01",
                        "startPrecision": 1,
                    },
                ]
            }
        )
        after = before.model_copy(deep=True)
        after.work.pop(0)
        self.guard.record(before, after)
        saved = json.dumps(self.guard.payload(), ensure_ascii=False)
        self.assertNotIn("甲公司", saved)
        self.assertNotIn("开发", saved)
        self.assertNotIn("2018", saved)
        old = {
            "companyName": "甲公司",
            "positionTitle": "开发（研发工程师）",
            "startDate": "2018-09-01",
            "startPrecision": 2,
        }
        self.assertTrue(self.guard.blocks_row("work", old))
        self.assertFalse(
            self.guard.blocks_row("work", old | {"startDate": "2023-01-01"})
        )
        self.assertFalse(self.guard.blocks_row("work", old | {"companyName": "乙公司"}))
        self.guard.record(after, before)
        self.assertFalse(self.guard.blocks_row("work", old))

    def test_removed_contact_is_scoped_to_the_normalized_private_value(self):
        before = ResumeProfile.model_validate(
            {
                "contacts": [
                    {"contactType": 1, "value": "+86 138-0013-8000"},
                ]
            }
        )
        self.guard.record(before, ResumeProfile())
        self.assertTrue(
            self.guard.blocks_row(
                "contacts", {"contactType": 1, "value": "13800138000"}
            )
        )
        self.assertFalse(
            self.guard.blocks_row(
                "contacts", {"contactType": 2, "value": "a@example.invalid"}
            )
        )
        self.assertNotIn("13800138000", str(self.guard.payload()))

    def test_empty_slot_and_replacement_do_not_protect_unrelated_missing_fields(self):
        before = ResumeProfile.model_validate(
            {
                "work": [
                    {"companyName": "甲公司", "departmentName": "数据部"},
                    {},
                ]
            }
        )
        after = ResumeProfile.model_validate({"work": [{"companyName": "乙公司"}]})
        self.guard.record(before, after)
        self.assertTrue(self.guard.blocks_row("work", {"companyName": "甲公司"}))
        self.assertFalse(self.guard.blocks_row("work", {"companyName": "丙公司"}))
        self.assertFalse(self.guard.blocks_field("work.0.departmentName"))

    def test_manual_or_confirmed_work_start_survives_earlier_new_jobs(self):
        archive = ArchiveService(Mock(), Settings(_env_file=None))
        initial = ResumeProfile.model_validate(
            {"basic": {"workStartYear": 2023, "workStartMonth": 8}}
        )
        jobs = [
            {
                "startDate": "2019-01-01",
                "startPrecision": 1,
                "endDate": "2019-01-01",
                "endPrecision": 1,
            }
        ]
        after = ResumeProfile.model_validate(
            {"work": jobs, "basic": {"workStartYear": 2022}}
        )
        row = {
            "id": 7,
            "confirmed_at": date(2025, 1, 1),
            "manual_profile_protection": {},
        }
        self.assertEqual(
            archive._derive_saved_duration(
                Mock(), row, after, date(2026, 1, 1)
            ).basic.work_start_year,
            2022,
        )
        for manual in (after, ResumeProfile.model_validate({"work": jobs})):
            self.guard.record(initial, manual)
            edited = row | {"manual_profile_protection": self.guard.payload()}
            basic = archive._derive_saved_duration(
                Mock(), edited, manual, date(2026, 1, 1)
            ).basic
            self.assertEqual(basic.work_start_year, manual.basic.work_start_year)
            self.assertIsNone(basic.work_start_month)
            self.assertEqual(basic.total_work_months, 12)

    def test_legacy_guard_uses_only_the_applied_attempt_and_survives_new_attempts(self):
        archive = ArchiveService(Mock(), Settings(_env_file=None))
        archive.crypto = self.crypto
        dao = Mock()
        dao.connection.scalar.return_value = 1
        dao.task.return_value = {"resume_id": 7}
        dao.snapshot.return_value = {
            "parsed_json": {
                "profile": {"education": [{"schoolName": "乙校"}]},
                "applied_profile": {"education": [{"schoolName": "甲校"}]},
            }
        }
        row = {"id": 7, "profile_parse_task_id": 18, "manual_profile_protection": None}
        current = ResumeProfile()
        guard = archive.manual_protection(dao, row, current)
        dao.snapshot.assert_called_once_with(18)
        self.assertTrue(guard.blocks_row("education", {"schoolName": "甲校"}))
        self.assertFalse(guard.blocks_row("education", {"schoolName": "乙校"}))
        dao.connection.execute.assert_called_once()
        previous = archive.manual_protection(
            dao,
            row
            | {
                "profile_parse_task_id": 33,
                "manual_profile_protection": guard.payload(),
            },
            current,
        )
        dao.snapshot.assert_called_once()
        self.assertTrue(previous.blocks_row("education", {"schoolName": "甲校"}))
        dao.task.return_value = {"resume_id": 8}
        unavailable = archive.manual_protection(dao, row, current)
        self.assertTrue(unavailable.blocks_field("basic.currentLocation"))
        self.assertTrue(unavailable.blocks_row("education", {"schoolName": "甲校"}))

    def test_unedited_legacy_resume_remains_eligible_for_new_facts(self):
        archive = ArchiveService(Mock(), Settings(_env_file=None))
        dao = Mock()
        dao.connection.scalar.return_value = 0
        guard = archive.manual_protection(dao, {"id": 7}, ResumeProfile())
        self.assertFalse(guard.blocks_field("basic.currentLocation"))
        self.assertFalse(guard.blocks_row("education", {"schoolName": "甲校"}))
        dao.snapshot.assert_not_called()
