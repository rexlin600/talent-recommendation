from unittest import TestCase

from cryptography.fernet import Fernet
from pydantic import SecretStr

from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import map_local_profile
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_source_util import recover_source_quotes
from app.exception.errors import BusinessError
from app.schemas.resume.response import EvidenceItem


def _masked(proof, contacts):
    secrets = tuple(contact.value for contact in contacts)
    return [
        item.model_copy(update={"quote": redact_resume_text(item.quote, secrets)})
        for item in proof
    ]


class ResumeSourceTests(TestCase):
    def test_legacy_contacts_at_same_location_keep_their_own_exact_quotes(self):
        raw = (
            "姓名：合成复核候选人\n"
            "手机号：138-0013-8000 | 邮箱：review@example.invalid | 微信号：source_wx01"
        )
        profile, evidence, _ = map_local_profile(SourceText(raw))
        old = _masked(evidence, profile.contacts)
        contacts = [item for item in old if item.field.endswith(".value")]
        self.assertEqual(len(contacts), 3)
        self.assertEqual({item.location for item in contacts}, {"第 2 行"})
        self.assertEqual(len({item.quote for item in contacts}), 1)
        recovered = recover_source_quotes(old, raw, "resume-local-v5", profile.contacts)
        self.assertEqual(
            [item.quote for item in recovered if item.field.endswith(".value")],
            [
                "手机号：138-0013-8000",
                "邮箱：review@example.invalid",
                "微信号：source_wx01",
            ],
        )
        unknown = recover_source_quotes(old, raw, "cloud-parser", [])
        self.assertEqual(
            [item.quote for item in unknown if item.field.endswith(".value")],
            [None, None, None],
        )

    def test_legacy_generic_markers_need_a_unique_in_bounds_original(self):
        raw = "回执 13800138000 已收\n回执 13900139000 已收"
        proof = EvidenceItem(field="work.0.workContent", quote="回执 [电话] 已收")
        self.assertIsNone(
            recover_source_quotes([proof], raw, "cloud-parser", [])[0].quote
        )
        first = proof.model_copy(update={"location": "第 1 行"})
        self.assertEqual(
            recover_source_quotes([first], raw, None, [])[0].quote,
            "回执 13800138000 已收",
        )
        missing = proof.model_copy(update={"location": "第 99 行"})
        self.assertIsNone(recover_source_quotes([missing], raw, None, [])[0].quote)
        self.assertIsNone(recover_source_quotes([proof], None, None, [])[0].quote)

    def test_legacy_greedy_mask_does_not_return_extra_words_as_quote(self):
        original = "联系方式见下：电话：13800138000 原来结尾的位置已被掩盖"
        proof = EvidenceItem(
            field="work.0.responsibilities",
            quote="联系方式见下：[联系方式]",
            location="第 1 行",
        )
        self.assertIsNone(recover_source_quotes([proof], original, None, [])[0].quote)

    def test_new_quote_cipher_cannot_be_reused_for_another_task(self):
        crypto = ResumeCrypto(SecretStr(Fernet.generate_key().decode()))
        evidence = [
            EvidenceItem(
                field="contacts.0.value", quote="13800138000", location="第 2 行"
            )
        ]
        encrypted = crypto.encrypt_parse_evidence(17, evidence)
        self.assertNotIn(evidence[0].quote, encrypted)
        self.assertEqual(crypto.decrypt_parse_evidence(17, encrypted), evidence)
        with self.assertRaises(BusinessError):
            crypto.decrypt_parse_evidence(18, encrypted)
