"""Verify which original contacts may participate in automatic talent assignment."""

import os
import unittest
from unittest.mock import Mock
from uuid import uuid4

from cryptography.fernet import Fernet

from app.common.constants.resume_parser_constants import (
    REVIEW_INVALID_CONTACT,
    REVIEW_MISSING,
    REVIEW_PROOF,
    REVIEW_UNSUPPORTED_FIELDS,
)
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.resume_mapping_util import parse_structured_profile
from app.common.util.resume_profile_util import identity_match_profile
from app.core.config import Settings
from app.dao.resume.archive import ResumeDAO
from app.schemas.resume.profile import Contact, ResumeProfile
from app.schemas.resume.response import EvidenceItem
from app.services.resume.archive import ArchiveService
from tests import test_talent_construction

PERSON = "证据测试候选人"
EMAIL = "Evidence@Example.Invalid"
PHONE = "13800138000"
RAW = f"姓名：{PERSON}\n通讯邮箱：{EMAIL}\n"
NAME = EvidenceItem(field="basic.name", quote=f"姓名：{PERSON}")
CONTACT = EvidenceItem(field="contacts.0.value", quote=f"通讯邮箱：{EMAIL}")


class ResumeIdentityEvidenceTests(unittest.TestCase):
    def setUp(self):
        self.profile = ResumeProfile.model_validate(
            {
                "basic": {"name": PERSON},
                "contacts": [
                    {"contactType": 2, "value": EMAIL},
                    {"contactType": 1, "value": PHONE},
                    {"contactType": 2, "value": "not-an-email"},
                ],
            }
        )

    def test_automatic_input_keeps_only_source_backed_normalized_contacts(self):
        recorded = EvidenceItem(field="contacts.1.value", quote=f"手机号：{PHONE}")
        verified, eligible = identity_match_profile(
            self.profile, [NAME, CONTACT, recorded], RAW, []
        )
        self.assertTrue(eligible)
        self.assertEqual(
            [(contact.contact_type, contact.value) for contact in verified.contacts],
            [(2, "Evidence@example.invalid")],
        )
        self.assertEqual(len(self.profile.contacts), 3)

    def test_cleanup_warning_allowlist_only_matches_known_exact_parser_values(self):
        verified, eligible = identity_match_profile(
            self.profile,
            [NAME, CONTACT],
            RAW,
            [REVIEW_PROOF, REVIEW_INVALID_CONTACT, REVIEW_UNSUPPORTED_FIELDS],
        )
        self.assertEqual(len(verified.contacts), 1)
        self.assertTrue(eligible)
        for warning in (
            REVIEW_MISSING,
            "检测到多个不同姓名，请核对是否为多人合件。",
            "内容疑似非简历，请人工核对。",
            "基本信息出现不同的年龄、性别或出生年月，请核对原件。",
            "提取原文超过解析上限，仅保留开头内容。",
            REVIEW_PROOF + " 有其他异常。",
        ):
            with self.subTest(warning=warning):
                verified, eligible = identity_match_profile(
                    self.profile, [NAME, CONTACT], RAW, [REVIEW_PROOF, warning]
                )
                self.assertEqual(len(verified.contacts), 1)
                self.assertFalse(eligible)

    def test_missing_name_or_contact_evidence_stays_in_manual_review(self):
        for evidence, raw, contacts in (
            ([CONTACT], RAW, 1),
            ([NAME], RAW, 0),
            ([NAME, CONTACT], f"姓名：{PERSON}\n", 0),
            ([NAME, CONTACT], None, 0),
        ):
            with self.subTest(evidence=evidence, raw=raw):
                verified, eligible = identity_match_profile(
                    self.profile, evidence, raw, [REVIEW_PROOF]
                )
                self.assertFalse(eligible)
                self.assertEqual(len(verified.contacts), contacts)

    def test_recheck_does_not_discard_a_manually_added_unproven_contact(self):
        settings = Settings(resume_data_key=Fernet.generate_key().decode())
        archive = ArchiveService(Mock(), settings)
        dao = Mock()
        attempt = 12
        row = {"id": 56, "profile_parse_task_id": attempt}
        original = self.profile.model_copy(
            update={"contacts": self.profile.contacts[:1]}
        )
        evidence = archive.crypto.encrypt_parse_evidence(attempt, [NAME, CONTACT])
        snapshot = {
            "id": attempt,
            "raw_text": RAW,
            "parsed_json": {
                "evidence_cipher": evidence,
                "contacts_cipher": archive.crypto.encrypt_profile(original),
                "warnings": [REVIEW_PROOF],
            },
        }
        dao.latest_successful_snapshot.return_value = snapshot
        verified, eligible = archive._current_identity_input(dao, row, self.profile)
        self.assertFalse(eligible)
        self.assertEqual(len(verified.contacts), 1)
        self.assertEqual(len(self.profile.contacts), 3)

        # Unproven contacts from the original parser snapshot may be left there.
        snapshot["parsed_json"]["contacts_cipher"] = archive.crypto.encrypt_profile(
            self.profile
        )
        verified, eligible = archive._current_identity_input(dao, row, self.profile)
        self.assertTrue(eligible)
        self.assertEqual(len(verified.contacts), 1)

        # A late, unmapped completion cannot supply identity evidence for this archive.
        dao.latest_successful_snapshot.return_value = {
            "id": attempt + 1,
            "parsed_json": {"backfill": {"previousProfileTaskId": "9", "paths": {}}},
            "raw_text": None,
        }
        dao.snapshot.return_value = snapshot
        _, eligible = archive._current_identity_input(dao, row, self.profile)
        self.assertTrue(eligible)
        dao.snapshot.assert_called_once_with(attempt)


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"),
    "Set RESUME_WORKFLOW_TEST_URL to a migrated, isolated Docker MySQL schema.",
)
class ResumeIdentityReparseTests(unittest.TestCase):
    fixture = test_talent_construction.TalentConstructionTests
    setUpClass = classmethod(fixture.setUpClass.__func__)
    delete_test_bucket = classmethod(fixture.delete_test_bucket.__func__)
    setUp = fixture.setUp
    envelope = fixture.envelope
    parse = fixture.parse
    wait_for = fixture.wait_for
    detail = fixture.detail
    action = fixture.action
    facts = fixture.facts
    upload_profile = fixture.upload_profile
    submit = fixture.submit
    process = fixture.process
    rows = fixture.rows
    active_identities = fixture.active_identities

    def test_reparse_retains_confirmed_index_when_new_contact_has_no_evidence(self):
        source = self.facts()
        before = self.process(source)
        resume_id = before["id"]
        index = self.active_identities(resume_id)
        profile_without_contact = {**source, "contacts": []}
        parsed = parse_structured_profile(profile_without_contact)
        assert parsed.profile is not None
        phone = f"139{uuid4().int % 10**8:08d}"
        parsed.profile.contacts.append(Contact(contact_type=1, value=phone))

        queued = self.action(before, "parse-tasks", want=202)
        task = int(queued["latestTask"]["id"])
        archive = self.service.archive
        claim = archive.claim(int(resume_id), task, "test-reparse-proof", 360)
        self.assertTrue(
            archive.finish(
                int(resume_id), task, "test-reparse-proof", claim["revision"], parsed
            )
        )
        after = self.detail(resume_id)
        self.assertEqual(after["status"], ResumeStatus.PARSED)
        self.assertEqual(after["talentId"], before["talentId"])
        self.assertEqual(after["profile"]["contacts"], before["profile"]["contacts"])
        self.assertEqual(after["profileParseTaskId"], before["profileParseTaskId"])
        self.assertEqual(self.active_identities(resume_id), index)

        with self.engine.connect() as connection:
            snapshot = ResumeDAO(connection).snapshot(task)
        cipher = snapshot["parsed_json"]["contacts_cipher"]
        records = ResumeProfile.model_validate_json(
            archive.crypto.decrypt(cipher, b"profile:")
        )
        self.assertEqual(records.contacts, [Contact(contact_type=1, value=phone)])
