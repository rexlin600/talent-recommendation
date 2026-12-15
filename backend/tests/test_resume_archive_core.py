"""Regression tests for the consolidated résumé archive representation."""

import unittest
from decimal import Decimal

from cryptography.fernet import Fernet
from pydantic import SecretStr, ValidationError

from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_profile_util import (
    detail_database_fields,
    normalize_contact_value,
)
from app.dao.resume.contacts import pack_resume_contacts, unpack_resume_contacts
from app.dao.resume.skill_levels import skill_archive_code, skill_evidence_code
from app.models.resume import resume, resume_archive_state, resume_basic
from app.schemas.resume.profile import Award, Basic, Certificate, Contact, Link


class ResumeArchiveCoreTests(unittest.TestCase):
    def test_runtime_fields_do_not_live_on_the_source_document(self):
        workflow_names = {
            "revision",
            "confirmed_at",
            "profile_parse_task_id",
            "portrait_knowledge_snapshot",
            "manual_profile_protection",
            "backfill_review_task_id",
            "identity_match_allowed",
        }
        self.assertTrue(workflow_names.isdisjoint(resume.c.keys()))
        self.assertTrue(workflow_names.issubset(resume_archive_state.c.keys()))
        self.assertNotIn("reported_age", resume_basic.c)
        self.assertIn("contact_entries", resume_basic.c)
        self.assertIn("self_evaluation", resume_basic.c)

    def test_contacts_keep_cipher_and_legacy_reference_without_exposing_values(self):
        crypto = ResumeCrypto(SecretStr(Fernet.generate_key().decode()))
        phone = Contact(contact_type=1, value="13800138000")
        email = Contact(contact_type=2, value="synthetic@example.test")
        cipher = crypto.encrypt_contact(phone.value)
        old = {
            "id": 77,
            "sort_no": 0,
            "contact_type": 1,
            "key_version": 1,
            "value_cipher": cipher,
            "value_hash": crypto.contact_hash(1, phone.value),
        }
        packed, sequence = pack_resume_contacts(
            [old], 0, [email, phone], crypto, normalize_contact_value, 17
        )
        unpacked = unpack_resume_contacts(packed, 17)
        self.assertEqual(sequence, 1)
        self.assertEqual(unpacked[1]["id"], old["id"])
        self.assertEqual(unpacked[1]["value_cipher"], cipher)
        self.assertEqual(unpacked[1]["value_hash"], old["value_hash"])
        self.assertEqual(
            crypto.decrypt(unpacked[0]["value_cipher"], b"contact:"),
            email.value.encode(),
        )
        self.assertNotIn(email.value, str(packed))
        self.assertNotIn(phone.value, str(packed))
        # Delete/re-add does not revive references to a removed credential.
        active, sequence = pack_resume_contacts(
            unpacked, sequence, [phone], crypto, normalize_contact_value, 17
        )
        renewed, _ = pack_resume_contacts(
            unpack_resume_contacts(active, 17),
            sequence,
            [phone, email],
            crypto,
            normalize_contact_value,
            17,
        )
        self.assertNotEqual(renewed[1]["id"], packed[0]["id"])

    def test_skill_ui_never_promotes_manual_familiarity_to_expert(self):
        self.assertEqual(
            [skill_archive_code(level) for level in range(6)], [0, 1, 2, 2, 3, 3]
        )
        self.assertEqual(
            [skill_evidence_code(level) for level in range(4)], [0, 1, 2, 4]
        )

    def test_years_credentials_and_file_only_work_are_validated(self):
        self.assertEqual(
            Basic(work_duration_years="10.5").work_duration_years, Decimal("10.5")
        )
        with self.assertRaises(ValidationError):
            Basic(work_duration_years="10.55")
        for cls, name in ((Award, "award_name"), (Certificate, "certificate_name")):
            with self.assertRaises(ValidationError):
                cls(**{name: "合成证照"}, perpetual=1, valid_until="2027-01-01")
        link = Link(link_type=3, file_id="opaque-object-key", file_name="合成作品.pdf")
        self.assertEqual(
            detail_database_fields(link.model_dump())["file_id"], "opaque-object-key"
        )
        with self.assertRaises(ValidationError):
            Link(link_type=3)
