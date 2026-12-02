from unittest import TestCase

from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_demographics import HTML_GENDER_ICON_LOCATION
from app.schemas.resume.profile import Contact
from app.schemas.resume.response import SourceEvidence


class ResumeContactMaskTests(TestCase):
    def test_contact_proof_supplies_exact_value_when_original_profile_is_missing(self):
        proof = SourceEvidence(field="contacts.2.value", quote='"unindexed_wx"')
        masker = ResumeContactMask([], [proof])
        self.assertEqual(masker.text('原文 "unindexed_wx" 之后'), '原文 "****" 之后')
        self.assertEqual(masker.evidence(proof).quote, '"****"')

    def test_masks_each_value_without_removing_other_content_on_the_line(self):
        raw = "姓名：测试 手机：＋８６（１３８）００１３－８０００ | 邮箱：mail@example.org | 微信：wx_id-123 | 职位：编辑"
        self.assertEqual(
            ResumeContactMask([]).text(raw),
            "姓名：测试 手机：**** | 邮箱：**** | 微信：**** | 职位：编辑",
        )

    def test_handles_text_only_snapshots_and_preserves_line_breaks_and_context(self):
        masker = ResumeContactMask([])
        raw = "微信号：\nwx_safe_only\n电话：021-5500 2300；邮箱：例子@公司.中国\n电话 +86(138)0013—8000 2026年"
        self.assertEqual(
            masker.text(raw), "微信号：\n****\n电话：****；邮箱：****\n电话 **** 2026年"
        )
        self.assertIsNone(masker.text(None))
        self.assertEqual(
            masker.text("年份：2026\n编号：1234567890123"),
            "年份：2026\n编号：1234567890123",
        )

    def test_historical_contacts_mask_unlabeled_values_only_for_the_task(self):
        masker = ResumeContactMask([Contact(contactType=3, value="old_wx_value")])
        self.assertEqual(
            masker.text("OLD_WX_VALUE · current_wx_value · old_wx_value_suffix"),
            "**** · current_wx_value · old_wx_value_suffix",
        )
        self.assertEqual(
            masker.evidence(
                SourceEvidence(field="contacts.2.value", quote='"unindexed_wx"')
            ).quote,
            "****",
        )
        self.assertIsNone(
            masker.evidence(SourceEvidence(field="contacts.2.value", quote=None)).quote
        )
        item = SourceEvidence(
            field="basic.genderCode",
            quote="gender-female@2x.123.png",
            location=HTML_GENDER_ICON_LOCATION,
        )
        self.assertEqual(masker.evidence(item), item)

    def test_evidence_masks_contacts_even_if_the_evidence_field_is_another_kind(self):
        item = SourceEvidence(
            field="work.0.workContent",
            quote="更新站点；电话 138 0013 8000；微信 wx_alt；职位：编辑",
            location="第 2 行",
        )
        safe = ResumeContactMask([]).evidence(item)
        self.assertEqual(safe.quote, "更新站点；电话 ****；微信 ****；职位：编辑")
        self.assertEqual(safe.field, item.field)
        self.assertEqual(safe.location, item.location)
