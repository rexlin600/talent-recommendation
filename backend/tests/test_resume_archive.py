import os
import unittest
from datetime import datetime
from unittest.mock import MagicMock, Mock, patch
from uuid import uuid4

from cryptography.fernet import Fernet
from pydantic import SecretStr

from app.common.enums.resume_enums import ResumeStatus
from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_profile_util import (
    normalize_profile_contacts,
    profile_has_sufficient_evidence,
    redact_resume_text,
)
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.resume.archive import ResumeDAO
from app.dao.resume.profile import read_profile
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError, MissingSetting
from app.models.resume import resume_education
from app.schemas.resume.parsing import ParseOutcome
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.request import ResumeAction, SaveResume
from app.schemas.resume.response import EvidenceItem
from app.services.resume.archive import ArchiveService
from app.services.resume.service import ResumeService


class ResumeArchiveUnitTests(unittest.TestCase):
    def setUp(self):
        self.crypto = ResumeCrypto(SecretStr(Fernet.generate_key().decode()))

    def test_education_study_and_admission_flags_round_trip_independently(self):
        archive = ArchiveService(Mock(), Settings(_env_file=None))
        dao = Mock(spec=ResumeDAO)
        dao.details.return_value = []
        dao.connection = Mock()
        dao.connection.scalar.return_value = None
        profile = ResumeProfile.model_validate(
            {
                "education": [
                    {
                        "schoolName": "甲大学",
                        "isFullTime": True,
                        "isUnifiedAdmission": False,
                    },
                    {
                        "schoolName": "乙大学",
                        "isFullTime": False,
                        "isUnifiedAdmission": True,
                    },
                    {"schoolName": "丙大学"},
                ]
            }
        )
        archive._project(dao, 7, profile)
        rows = next(
            call.args[3]
            for call in dao.sync_details.call_args_list
            if call.args[0] is resume_education
        )
        self.assertEqual(
            [(row["is_full_time"], row["is_unified_admission"]) for row in rows],
            [(1, 0), (0, 1), (2, 2)],
        )
        dao.details.side_effect = lambda table, _, **options: (
            rows if table is resume_education else []
        )
        self.assertEqual(archive.current_profile(dao, {"id": 7}), profile)
        for record_id, row in zip((32, 19, 24), rows, strict=True):
            row["id"] = record_id
        record_ids = {}
        self.assertEqual(
            read_profile(dao, {"id": 7}, self.crypto, record_ids=record_ids), profile
        )
        self.assertEqual(record_ids["education"], ["32", "19", "24"])

    def test_confirmation_normalizes_and_deduplicates_contacts(self):
        profile = ResumeProfile.model_validate(
            {
                "basic": {"name": "合成测试"},
                "contacts": [
                    {"contactType": 1, "value": "+86 138-0013-8000"},
                    {"contactType": 1, "value": "13800138000"},
                    {"contactType": 2, "value": "ALIAS@EXAMPLE.com"},
                ],
            }
        )
        normalized = normalize_profile_contacts(profile, strict=True)
        self.assertEqual(
            [item.value for item in normalized.contacts],
            ["13800138000", "ALIAS@example.com"],
        )
        self.assertEqual(len(profile.contacts), 3)
        self.assertEqual(
            self.crypto.contact_hash(1, normalized.contacts[0].value),
            self.crypto.contact_hash(1, "13800138000"),
        )
        self.assertNotEqual(
            self.crypto.contact_hash(1, "13800138000"),
            self.crypto.contact_hash(3, "13800138000"),
        )

    def test_invalid_contact_is_rejected_in_review_and_downgrades_parse_quality(self):
        profile = ResumeProfile.model_validate(
            {"contacts": [{"contactType": 1, "value": "12345"}]}
        )
        with self.assertRaises(BusinessError) as error:
            normalize_profile_contacts(profile, strict=True)
        self.assertEqual(error.exception.code, ErrorCode.INVALID_REQUEST)
        self.assertEqual(
            normalize_profile_contacts(profile, strict=False).contacts,
            [],
        )

    def test_encryption_is_randomized_and_domain_separated(self):
        profile = ResumeProfile.model_validate({"basic": {"name": "合成测试"}})
        first = self.crypto.encrypt_profile(profile)
        self.assertNotEqual(first, self.crypto.encrypt_profile(profile))
        self.assertNotIn(profile.basic.name.encode(), first)
        self.assertEqual(
            ResumeProfile.model_validate_json(self.crypto.decrypt(first, b"profile:")),
            profile,
        )
        with self.assertRaises(BusinessError):
            self.crypto.decrypt(first, b"contact:")
        with self.assertRaises(BusinessError):
            self.crypto.decrypt(b"invalid", b"profile:")
        crypto = ResumeCrypto(SecretStr("无效配置"))
        with self.assertRaises(MissingSetting):
            crypto.contact_hash(1, "13800138000")

    def test_evidence_must_support_the_value_at_the_supplied_index(self):
        profile = ResumeProfile.model_validate(
            {
                "basic": {"name": "测试候选人"},
                "work": [{"companyName": "甲公司"}, {"companyName": "乙公司"}],
            }
        )
        text = "姓名：测试候选人\n公司：甲公司\n公司：乙公司"
        person = EvidenceItem(field="basic.name", quote="测试候选人")
        good = EvidenceItem(field="work[0].companyName", quote="甲公司")
        wrong_index = EvidenceItem(field="work.1.companyName", quote="甲公司")
        nonexistent = EvidenceItem(field="work.0.companyName", quote="甲公司曾获认证")
        invalid_key = EvidenceItem(field="...", quote="甲公司")
        self.assertTrue(profile_has_sufficient_evidence(profile, [person, good], text))
        for evidence in (wrong_index, nonexistent, invalid_key):
            with self.subTest(evidence=evidence):
                self.assertFalse(
                    profile_has_sufficient_evidence(profile, [person, evidence], text)
                )
        self.assertFalse(profile_has_sufficient_evidence(profile, [good], text))

    def test_contact_evidence_matches_normalized_value_and_preview_is_masked(self):
        profile = ResumeProfile.model_validate(
            {
                "basic": {"name": "测试候选人"},
                "contacts": [{"contactType": 1, "value": "13800138000"}],
            }
        )
        text = "姓名：测试候选人\n电话：+86 138-0013-8000\n明文邮箱 alias@example.com"
        person = EvidenceItem(field="basic.name", quote="测试候选人")
        public_contact = EvidenceItem(
            field="contacts.0.value", quote="+86 138-0013-8000"
        )
        other_contact = EvidenceItem(
            field="contacts.0.value", quote="alias@example.com"
        )
        self.assertTrue(
            profile_has_sufficient_evidence(profile, [person, public_contact], text)
        )
        self.assertFalse(
            profile_has_sufficient_evidence(profile, [person, other_contact], text)
        )
        public = redact_resume_text(
            text + "\n小名 resume-wechat-123", ("resume-wechat-123",)
        )
        for secret in ("138-0013-8000", "alias@example.com", "resume-wechat-123"):
            self.assertNotIn(secret, public)

    def test_confirmed_edit_saves_current_profile_and_checks_revision(self):
        engine = MagicMock()
        archive = ArchiveService(engine, Settings(_env_file=None))
        row = {
            "id": 7,
            "status": ResumeStatus.PARSED,
            "revision": 4,
            "confirmed_at": datetime(2026, 12, 1),
        }
        profile = ResumeProfile.model_validate(
            {
                "basic": {"name": "当前简历"},
                "contacts": [{"contactType": 1, "value": "+86 138-0013-8000"}],
            }
        )
        body = SaveResume(expected_revision=4, profile=profile, reason="更新联系方式")
        with (
            patch.object(archive, "_record", return_value=row) as record,
            patch.object(archive, "write_profile") as save,
            patch.object(archive, "_log") as audit,
            patch.object(archive, "_result") as result,
            patch("app.services.resume.archive.reviewed_references", return_value={}),
            patch(
                "app.services.resume.archive.normalize_resume_dictionaries",
                return_value=profile,
            ),
        ):
            self.assertIs(archive.save_profile("7", body), result.return_value)
            self.assertTrue(record.call_args.kwargs["lock"])
            self.assertEqual(save.call_args.args[2].contacts[0].value, "13800138000")
            self.assertEqual(
                audit.call_args.args[1:], (7, "修改简历资料", "更新联系方式")
            )
            with self.assertRaises(BusinessError) as error:
                archive.save_profile(
                    "7", body.model_copy(update={"expected_revision": 3})
                )
            self.assertEqual(error.exception.code, ErrorCode.VERSION_CONFLICT)
            save.assert_called_once()


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"),
    "Requires an isolated migrated local database.",
)
class ResumeArchiveRecoveryTests(unittest.TestCase):
    def test_mapping_failure_preserves_raw_evidence_and_retries_without_object_read(
        self,
    ):
        local = Settings().require_database_url()
        settings = Settings(
            database_url=os.environ["RESUME_WORKFLOW_TEST_URL"],
            recommendation_es_prefix=None,
            resume_data_key=Fernet.generate_key().decode(),
            resume_parser_cloud_enabled=False,
        )
        isolated = settings.require_database_url()
        self.assertNotEqual(isolated.database, local.database)
        self.assertIn(isolated.host, {"127.0.0.1", "localhost", "::1"})
        engine = database_engine(settings)
        store = Mock()
        service = ResumeService(engine, settings, store=store)
        self.addCleanup(service.close)
        archive = service.archive
        identifier = uuid4().hex
        with engine.begin() as connection:
            dao = ResumeDAO(connection)
            record = dao.insert_document(
                actor="archive-test",
                channel_code=100,
                source_key=identifier,
                sha256=identifier * 2,
                file_id=f"missing-{identifier}",
                file_name="resume.txt",
            )
            resume_id = record["id"]
            first = dao.next_attempt(resume_id, "archive-test")
        claimed = archive.claim(resume_id, first, "original-attempt", 360)
        raw = "姓名：测试候选人\n手机号：13800138000\n公司：测试企业"
        self.assertTrue(
            archive.finish(
                resume_id,
                first,
                "original-attempt",
                claimed["revision"],
                ParseOutcome(
                    raw_text=raw,
                    failure_code="STRUCTURE_INVALID",
                    failure_reason="结构化转换失败",
                ),
            )
        )
        failed = archive.detail(str(resume_id))
        self.assertEqual(failed.status, ResumeStatus.FAILED)
        evidence = archive.evidence(str(resume_id), str(first))
        self.assertNotIn("13800138000", evidence.redacted_text)
        waiting = archive.retry(
            str(resume_id),
            ResumeAction(expected_revision=failed.revision, reason="复用原文重试"),
        )
        next_id = int(waiting.latest_task.id)
        reclaimed = archive.claim(resume_id, next_id, "reused-attempt", 360)
        self.assertEqual(reclaimed["reusable_raw_text"], raw)
        outcome = service._parse_record(reclaimed, next_id)
        self.assertEqual(outcome.profile.basic.name, "测试候选人")
        store.read.assert_not_called()
        self.assertTrue(
            archive.finish(
                resume_id,
                next_id,
                "reused-attempt",
                reclaimed["revision"],
                outcome,
            )
        )
        current = archive.detail(str(resume_id))
        self.assertEqual(current.profile.basic.name, "测试候选人")
        self.assertEqual(current.profile_parse_task_id, str(next_id))
