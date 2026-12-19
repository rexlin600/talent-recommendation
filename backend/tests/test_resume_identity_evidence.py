"""Verify which original contacts may participate in automatic talent assignment."""

import json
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
from app.common.util.resume_file_util import source_text
from app.common.util.resume_mapping_util import (
    map_local_profile,
    parse_structured_profile,
    validate_structured_mapping,
)
from app.common.util.resume_profile_util import (
    identity_match_profile,
    profile_has_sufficient_evidence,
)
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

    def test_numeric_contact_proof_is_checked_against_its_original_context(self):
        digits = EvidenceItem(field="contacts.0.value", quote=PHONE)
        for body, expected in (
            (f"虚拟手机号码：{PHONE}\n{PHONE}", set()),
            (f"{PHONE}（该虚拟号归属地：北京）", set()),
            (f"{PHONE} \n{PERSON}的微信号：\n{PHONE}", {3}),
            (f"微信号 {PHONE}", {3}),
            (f"wechat{PHONE}", {3}),
            (f"i{PHONE}", set()),
            (f"微信号：wx_{PHONE}", set()),
            (f"{PHONE}@example.org", set()),
            (f"{PHONE}a", set()),
            (f"Tel{PHONE}", {1}),
            (f"Mobile+86{PHONE}", {1}),
            (f"Phone.{PHONE}", {1}),
            (f"手机{PHONE}（常用）", {1}),
            (f"i{PHONE}\n{PHONE}\n• {EMAIL}", {1}),
            (f"手机：{PHONE}", {1}),
            (f"手机：{PHONE}\n虚拟号码：13922222222", {1}),
            (f"手机：{PHONE}\n微信号：{PHONE}", {1, 3}),
            (f"手机号：{PHONE}\n{PERSON}的微信号：{PHONE}", {1, 3}),
        ):
            for kind in (1, 3):
                with self.subTest(body=body, kind=kind):
                    profile = ResumeProfile(
                        basic=self.profile.basic,
                        contacts=[Contact(contact_type=kind, value=PHONE)],
                    )
                    verified, eligible = identity_match_profile(
                        profile, [NAME, digits], RAW + body, []
                    )
                    self.assertEqual(eligible, kind in expected)
                    self.assertEqual(bool(verified.contacts), kind in expected)
                    self.assertEqual(
                        profile_has_sufficient_evidence(
                            profile, [NAME, digits], RAW + body
                        ),
                        kind in expected,
                    )

    def test_local_phone_extraction_excludes_account_and_email_fragments(self):
        direct = "13900139000"
        mail = f"{PHONE}@example.org"
        profile, _, _ = map_local_profile(
            source_text(f"姓名：{PERSON}\nTel{direct} i{PHONE} {mail}")
        )
        self.assertCountEqual(
            [(c.contact_type, c.value) for c in profile.contacts],
            [(1, direct), (2, mail)],
        )

    def test_cloud_phone_proof_requires_an_independent_source_occurrence(self):
        direct = "13900139000"
        for account in (f"i{PHONE}", f"{PHONE}@example.org", f"wx-{PHONE}"):
            for repeated in (False, True):
                with self.subTest(account=account, repeated=repeated):
                    line = f"{direct} {account} {EMAIL}"
                    source = source_text(
                        line + (f"\n手机：{PHONE}" if repeated else "")
                    )
                    payload = {
                        "profile": {
                            "contacts": [
                                {"contactType": 1, "value": PHONE},
                                {"contactType": 2, "value": EMAIL},
                            ]
                        },
                        "evidence": [
                            {"field": "contacts.0.contactType", "quote": line},
                            {"field": "contacts.0.value", "quote": PHONE},
                            {"field": "contacts.1.value", "quote": EMAIL},
                        ],
                    }
                    result = validate_structured_mapping(json.dumps(payload), source)
                    expected = [(1, PHONE)] if repeated else []
                    self.assertEqual(
                        [(c.contact_type, c.value) for c in result.profile.contacts],
                        [*expected, (2, EMAIL)],
                    )
                    proof = {e.field: e for e in result.evidence}
                    self.assertEqual(
                        proof[f"contacts.{len(expected)}.value"].quote, EMAIL
                    )
                    if repeated:
                        self.assertEqual(proof["contacts.0.value"].location, "第 2 行")
                    else:
                        self.assertNotIn("contacts.1.value", proof)

    def test_structured_numeric_wechat_proof_does_not_support_a_phone(self):
        original = parse_structured_profile(
            {
                "basic": {"name": PERSON},
                "contacts": [{"contactType": 3, "value": PHONE}],
            }
        )
        for kind in (1, 3):
            profile = ResumeProfile(
                basic=self.profile.basic,
                contacts=[Contact(contact_type=kind, value=PHONE)],
            )
            verified, eligible = identity_match_profile(
                profile, original.evidence, original.raw_text, []
            )
            self.assertEqual(eligible, kind == 3)
            self.assertEqual(bool(verified.contacts), kind == 3)

    def test_removing_proxy_keeps_the_surviving_email_proof_at_its_new_index(self):
        archive = ArchiveService(
            Mock(), Settings(resume_data_key=Fernet.generate_key().decode())
        )
        dao = Mock()
        original = ResumeProfile(
            contacts=[self.profile.contacts[1], self.profile.contacts[0]]
        )
        current = ResumeProfile(
            basic=self.profile.basic, contacts=[self.profile.contacts[0]]
        )
        proofs = [
            NAME,
            EvidenceItem(field="contacts.0.value", quote=PHONE),
            CONTACT.model_copy(update={"field": "contacts.1.value"}),
        ]
        dao.latest_successful_snapshot.return_value = {
            "id": 12,
            "raw_text": RAW + f"虚拟号：{PHONE}",
            "parsed_json": {
                "evidence_cipher": archive.crypto.encrypt_parse_evidence(12, proofs),
                "contacts_cipher": archive.crypto.encrypt_profile(original),
            },
        }
        verified, eligible = archive._current_identity_input(
            dao, {"id": 9, "profile_parse_task_id": 12}, current
        )
        self.assertTrue(eligible)
        self.assertEqual(
            verified.contacts,
            [Contact(contact_type=2, value="Evidence@example.invalid")],
        )
        paths = {"basic.name": "basic.name", "contacts.1.value": "contacts.2.value"}
        dao.latest_successful_snapshot.return_value["parsed_json"]["backfill"] = {
            "paths": paths
        }
        row = {"id": 9, "profile_parse_task_id": 12}
        self.assertTrue(archive._current_identity_input(dao, row, current)[1])
        del paths["contacts.1.value"]
        self.assertFalse(archive._current_identity_input(dao, row, current)[1])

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
