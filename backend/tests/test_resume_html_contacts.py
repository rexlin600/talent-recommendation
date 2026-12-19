import json
import unittest
from unittest.mock import Mock

from sqlalchemy import create_engine

from app.common.constants.resume_parser_constants import REVIEW_SALUTATION
from app.common.util.resume_backfill import backfill_profile
from app.common.util.resume_file_util import html_source
from app.common.util.resume_profile_util import identity_match_profile
from app.core.config import Settings
from app.schemas.resume.profile import Contact, ResumeProfile
from app.services.resume.parsing import Parser

HEADER = (
    '<div class="base-info-single-detial"><span class="name-box">林样例</span></div>'
)
NUMBER = "13900000000"


def card(value, *, owner="林样例", label="微信号", copy=None):
    return f"""<div class="item-system clearfix"><div class="contact-copy">
    <span class="number">{copy or value}</span>
    <h3 class="message-card-top-title">{owner}的{label}：<br>{value}</h3>
    </div></div>"""


def chat(body):
    return f'<div class="chat-message-list">{body}</div>'


class ResumeHtmlContactTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.parser = Parser(Settings(_env_file=None), engine)
        self.parser.cloud = Mock()

    def parse(
        self,
        body,
        *,
        cloud=False,
        replay=False,
        contacts=(),
        header=HEADER,
        omit_name=False,
    ):
        markup = f"<html><body>{header}{body}</body></html>"
        self.parser.settings.resume_parser_cloud_enabled = cloud
        mapping = {
            "profile": {
                "basic": {"name": "林样例"},
                "contacts": [{"contactType": k, "value": v} for k, v in contacts],
            },
            "evidence": [{"field": "basic.name", "quote": "林样例"}]
            + [
                {"field": f"contacts.{i}.value", "quote": value}
                for i, (_, value) in enumerate(contacts)
            ],
        }
        if omit_name:
            del mapping["profile"]["basic"]
            mapping["evidence"].pop(0)
        self.parser.cloud.mapping.return_value = json.dumps(mapping), False
        row = {"id": 1, "file_extension": "html"}
        if replay:
            source = html_source(markup)
            row["reusable_raw_text"] = source.value
            return self.parser.parse(row, 1, None, restored_html=source)
        return self.parser.parse(row, 1, markup.encode())

    def test_named_exchange_card_recovers_wechat_with_reusable_proof(self):
        for value in (NUMBER, "a00000009"):
            for cloud in (False, True):
                for replay in (False, True):
                    with self.subTest(value=value, cloud=cloud, replay=replay):
                        result = self.parse(
                            chat(card(value)), cloud=cloud, replay=replay
                        )
                        expected = [Contact(contact_type=3, value=value)]
                        self.assertEqual(result.profile.contacts, expected)
                        self.assertTrue(
                            identity_match_profile(
                                result.profile,
                                result.evidence,
                                result.raw_text,
                                result.warnings,
                            )[1]
                        )
                        plan = backfill_profile(
                            ResumeProfile(basic=result.profile.basic),
                            result.profile,
                            result.evidence,
                            result.raw_text,
                            allow_new_contacts=True,
                        )
                        self.assertEqual(plan.profile.contacts, expected)

    def test_mistyped_wechat_is_corrected_and_other_contact_proofs_remain_aligned(self):
        email = "candidate@example.org"
        result = self.parse(
            f"<p>邮箱：{email}</p>" + chat(card(NUMBER)),
            cloud=True,
            contacts=[(1, NUMBER), (2, email)],
        )
        self.assertEqual(
            result.profile.contacts,
            [
                Contact(contact_type=2, value=email),
                Contact(contact_type=3, value=NUMBER),
            ],
        )
        quotes = {e.field: e.quote for e in result.evidence}
        self.assertEqual(quotes["contacts.0.value"], email)
        self.assertEqual(quotes["contacts.1.value"], f"林样例的微信号：\n{NUMBER}")
        self.assertEqual(quotes["basic.name"], "林样例")

    def test_actual_mobile_card_stays_a_phone(self):
        result = self.parse(chat(card(NUMBER, label="手机号")))
        self.assertEqual(
            result.profile.contacts, [Contact(contact_type=1, value=NUMBER)]
        )

    def test_mobile_card_cannot_reinstate_a_virtual_number(self):
        result = self.parse(
            f"<p>虚拟号：{NUMBER}</p>" + chat(card(NUMBER, label="手机号"))
        )
        self.assertFalse(result.profile.contacts)

    def test_salutation_verifies_the_card_but_cannot_confirm_the_identity(self):
        name = "林女士"
        for cloud in (False, True):
            with self.subTest(cloud=cloud):
                result = self.parse(
                    chat(card(NUMBER, owner=name)),
                    header=HEADER.replace("林样例", name),
                    cloud=cloud,
                    omit_name=cloud,
                    contacts=[(1, NUMBER), (3, NUMBER)],
                )
                self.assertEqual(
                    result.profile.contacts, [Contact(contact_type=3, value=NUMBER)]
                )
                if cloud:
                    self.assertIsNone(result.profile.basic.name)
                else:
                    self.assertEqual(result.profile.basic.name, name)
                    self.assertIn(REVIEW_SALUTATION, result.warnings)
                self.assertFalse(
                    identity_match_profile(
                        result.profile, result.evidence, result.raw_text, []
                    )[1]
                )

    def test_cloud_can_miss_the_header_and_mistype_the_card(self):
        result = self.parse(
            chat(card(NUMBER)), cloud=True, omit_name=True, contacts=[(1, NUMBER)]
        )
        self.assertEqual(result.profile.basic.name, "林样例")
        self.assertEqual(
            result.profile.contacts, [Contact(contact_type=3, value=NUMBER)]
        )

    def test_numeric_wechat_requires_independent_phone_evidence_for_dual_use(self):
        wx = f"<p>微信号：{NUMBER}</p>"
        self.assertEqual(
            self.parse(wx).profile.contacts, [Contact(contact_type=3, value=NUMBER)]
        )
        for phone in (
            f"<p>手机：{NUMBER}</p>",
            f'<div class="resume-basic-new__contacts--phone">{NUMBER}</div>',
        ):
            result = self.parse(phone + wx)
            self.assertEqual({c.contact_type for c in result.profile.contacts}, {1, 3})
        # Plain-text replay has no exchange card DOM to establish account ownership.
        raw = f"<p>手机：13800000000</p><p>{NUMBER}</p><p>林样例的微信号：<br>{NUMBER}</p>"
        self.assertEqual(
            self.parse(raw).profile.contacts,
            [Contact(contact_type=1, value="13800000000")],
        )

    def test_chat_text_or_ambiguous_card_is_not_contact_evidence(self):
        for body in (
            f"<p>我的电话是{NUMBER}</p>",
            card(NUMBER, owner="李样例"),
            card(NUMBER, copy="13800000000"),
            card(NUMBER) + card("other_user"),
            card(NUMBER).replace("item-system", "item-myself"),
        ):
            for cloud in (False, True):
                with self.subTest(body=body, cloud=cloud):
                    result = self.parse(chat(body), cloud=cloud, contacts=[(1, NUMBER)])
                    self.assertFalse(result.profile.contacts)
                    self.assertFalse(
                        any(
                            item.field.startswith("contacts.")
                            for item in result.evidence
                        )
                    )

    def test_standalone_chat_export_is_not_a_resume_even_with_a_named_exchange(self):
        for css in ("chat-record-boss", "chat-message-list"):
            for replay in (False, True):
                with self.subTest(css=css, replay=replay):
                    result = self.parse(
                        f'<div class="{css}"><p>已发送附件简历</p>{card(NUMBER)}</div>',
                        cloud=True,
                        replay=replay,
                        header="",
                    )
                    self.assertEqual(result.failure_code, "NOT_RESUME")
                    self.assertIsNone(result.profile)
                    self.assertIn("已发送附件简历", result.raw_text)
        self.parser.cloud.mapping.assert_not_called()

    def test_virtual_phone_is_excluded_even_when_mapped_as_a_real_phone(self):
        for cloud in (False, True):
            for label in (
                "139 0000 0000（该虚拟号仅限今天有效）",
                "虚拟号：139 0000 0000",
                "虚拟手机号：139 0000 0000",
                f"139 0000 0000（该虚拟号仅限今天有效）</p><p>{NUMBER}",
            ):
                with self.subTest(cloud=cloud, label=label):
                    result = self.parse(
                        f"<p>{label}</p><p>139****0000</p>",
                        cloud=cloud,
                        contacts=[(1, "139 0000 0000")],
                    )
                    self.assertFalse(result.profile.contacts)
                    self.assertFalse(
                        any(
                            item.field.startswith("contacts.")
                            for item in result.evidence
                        )
                    )
