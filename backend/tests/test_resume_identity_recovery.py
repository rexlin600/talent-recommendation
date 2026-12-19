import json
import unittest
from io import BytesIO
from unittest.mock import Mock
from zipfile import ZipFile

from PIL import Image
from sqlalchemy import create_engine

from app.common.constants.resume_parser_constants import (
    BIRTH_CONFLICT,
    IMAGE_ENCODING_NOTICE,
    LOCAL_VERSION,
    REVIEW_FILENAME,
    REVIEW_MISSING,
)
from app.common.util.resume_demographics import MAX_HEADER_LINES
from app.common.util.resume_file_util import html_source
from app.common.util.resume_identity_conflict import birth_conflict, identity_conflict
from app.common.util.resume_mapping_util import map_local_profile
from app.common.util.resume_profile_util import identity_match_profile
from app.core.config import Settings
from app.services.resume.parsing import Parser


class ResumeIdentityRecoveryTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.parser = Parser(
            Settings(_env_file=None, resume_parser_cloud_enabled=True), engine
        )
        self.parser.cloud = Mock()
        self.parser.cloud.mapping.return_value = (
            json.dumps(
                {
                    "profile": {"basic": {"name": "林样例"}},
                    "evidence": [{"field": "basic.name", "quote": "林样例"}],
                }
            ),
            False,
        )

    def parse(self, suffix, blob=None, **fields):
        return self.parser.parse({"id": 1, "file_extension": suffix, **fields}, 2, blob)

    def cloud_contact_only(self, kind=1, value="13900000000"):
        quote = f"微信号：\n{value}" if kind == 3 else value
        self.parser.cloud.mapping.return_value = (
            json.dumps(
                {
                    "profile": {"contacts": [{"contactType": kind, "value": value}]},
                    "evidence": [{"field": "contacts.0.value", "quote": quote}],
                }
            ),
            False,
        )

    def test_matching_salutation_filename_does_not_conflict_with_a_proven_name(self):
        for filename, expected in (
            ("林小姐.pdf", True),
            ("林先生-个人简历.pdf", True),
            ("林女士.pdf", True),
            ("林同学.pdf", True),
            ("李小姐.pdf", False),
            ("林另名.pdf", False),
        ):
            with self.subTest(filename=filename):
                result = self.parse(
                    "pdf",
                    file_name=filename,
                    reusable_raw_text="姓名：林样例\n电话：13900000000",
                )
                self.assertEqual(result.profile.basic.name, "林样例")
                self.assertEqual(REVIEW_FILENAME in result.warnings, not expected)
                self.assertEqual(
                    identity_match_profile(
                        result.profile,
                        result.evidence,
                        result.raw_text,
                        result.warnings,
                    )[1],
                    expected,
                )

    def test_embedded_biography_conflict_blocks_identity_even_without_mapped_birth(
        self,
    ):
        self.parser.cloud.mapping.return_value = (
            json.dumps(
                {
                    "profile": {
                        "basic": {"name": "林样例"},
                        "contacts": [{"contactType": 1, "value": "13900000000"}],
                    },
                    "evidence": [
                        {"field": "basic.name", "quote": "林样例"},
                        {"field": "contacts.0.value", "quote": "13900000000"},
                    ],
                }
            ),
            False,
        )
        for birth in ("1990.5", "1991年4月", "1991.05"):
            markup = f"""<html><body>
            <span class="resume-basic-new__name">林先生</span>
            <p>30岁 (1991年5月)</p><p>电话：13900000000</p>
            <p>工作经历</p><p>姓名：林样例　性别：男 出生年月：{birth}</p>
            </body></html>"""
            conflict = birth != "1991.05"
            for replay in (False, True):
                with self.subTest(birth=birth, replay=replay):
                    result = (
                        self.parse("html", reusable_raw_text=html_source(markup).value)
                        if replay
                        else self.parse("html", markup.encode())
                    )
                    self.assertEqual(
                        any("多人" in warning for warning in result.warnings), conflict
                    )
                    self.assertEqual(
                        identity_match_profile(
                            result.profile,
                            result.evidence,
                            result.raw_text,
                            result.warnings,
                        )[1],
                        not conflict,
                    )

    def test_embedded_profile_is_not_used_as_the_header_owners_work_or_contact(self):
        markup = """<html><body>
        <span class="resume-basic-new__name">林先生</span>
        <p>30岁 (1991年5月)</p><p>电话：13900000000</p>
        <p>工作经历</p>
        <div class="new-work-experiences__item">
          <div class="new-work-experiences__work-name">甲公司</div>
          <div class="new-work-experiences__work-job-title">店员</div>
          <div class="new-work-experiences__work-time">2020.03—2022.06</div>
          <div class="new-work-experiences__desc">
            <p>姓名：林样例</p><p>性别：男</p><p>出生年月：1990.05</p>
            <p>电话：13800000000</p><p>公司：内嵌公司</p>
          </div>
        </div>
        <div class="new-work-experiences__item">
          <div class="new-work-experiences__work-name">乙公司</div>
          <div class="new-work-experiences__work-job-title">仓管</div>
        </div></body></html>"""
        source = html_source(markup)
        result = self.parse("html", markup.encode())
        self.parser.cloud.mapping.assert_not_called()
        self.assertIsNone(result.failure_code)
        self.assertEqual(result.raw_text, source.value)
        self.assertIn("内嵌公司", result.raw_text)
        for profile, evidence, warnings in (
            (result.profile, result.evidence, result.warnings),
            map_local_profile(source),
        ):
            self.assertEqual(profile.basic.name, "林先生")
            self.assertEqual(
                [row.company_name for row in profile.work], ["甲公司", "乙公司"]
            )
            self.assertEqual([row.value for row in profile.contacts], ["13900000000"])
            self.assertNotIn("林样例", profile.model_dump_json())
            self.assertFalse(any("林样例" in e.quote for e in evidence))
            self.assertIn(BIRTH_CONFLICT, warnings)
        replay = self.parse("html", reusable_raw_text=result.raw_text)
        self.assertIn(BIRTH_CONFLICT, replay.warnings)
        self.assertNotIn("内嵌公司", replay.profile.model_dump_json())
        self.assertNotIn("林样例", replay.profile.model_dump_json())

    def test_header_comparison_skips_other_peoples_details_and_limits_public_text(self):
        header = "林先生今日活跃\n30岁（1991年5月）\n电话：13900000000\n"
        body = "姓名：林样例　出生年月：1990.05"
        for title in ("家庭成员", "紧急联系人：", "推荐人", "聊天记录", "模板示例"):
            with self.subTest(title):
                self.assertIsNone(birth_conflict(header + title + "\n" + body))
        self.assertIsNone(birth_conflict(header + "工作经历\n出生年月：1990.05"))
        self.assertIsNone(birth_conflict(header + body.replace("1990.05", "1991.5")))
        raw = header + "工作经历\n" + body
        self.assertIsNone(identity_conflict(raw, []).detail)
        detail = identity_conflict(raw, [], task_id=2).detail
        for value in ("第 2 行", "第 5 行", "林先生", "林样例", "1990 年 5 月"):
            self.assertIn(value, detail)
        self.assertNotIn("13900000000", detail)

    def test_header_does_not_restore_mobile_prefixes_of_accounts(self):
        for value in ("13900000000@example.org", "13900000000suffix"):
            with self.subTest(value=value):
                result = self.parse(
                    "pdf", reusable_raw_text=f"姓名：林样例\n手机：{value}"
                )
                self.assertFalse(result.profile.contacts)

    def test_html_template_recovers_missing_name_with_original_contact_proof(self):
        self.cloud_contact_only()
        headers = (
            '<span class="resume-basic-new__name">林样例</span>',
            '<div class="resume-basic__name-wrap"><span class="resume-basic__name">林样例</span></div>',
            '<div class="base-info-single-detial"><span class="name-box">林样例</span></div>',
        )
        for header in headers:
            with self.subTest(header=header):
                markup = f"<html><body>{header}<p>13900000000</p></body></html>"
                source = html_source(markup)
                for result in (
                    self.parse("html", markup.encode()),
                    self.parser.parse(
                        {
                            "id": 1,
                            "file_extension": "html",
                            "reusable_raw_text": source.value,
                        },
                        2,
                        None,
                        restored_html=source,
                    ),
                ):
                    self.assertEqual(result.profile.basic.name, "林样例")
                    self.assertNotIn(REVIEW_MISSING, result.warnings)
                    self.assertTrue(
                        identity_match_profile(
                            result.profile,
                            result.evidence,
                            result.raw_text,
                            result.warnings,
                        )[1]
                    )

    def test_html_does_not_recover_masked_or_ambiguous_names_from_filename(self):
        self.cloud_contact_only()
        for names in (
            ("林**",),
            ("林先生",),
            ("匿名",),
            ("工作经历",),
            ("林样例", "李样例"),
        ):
            with self.subTest(names=names):
                header = "".join(
                    f'<span class="resume-basic-new__name">{name}</span>'
                    for name in names
                )
                markup = f"<html><body>{header}<p>13900000000</p></body></html>"
                result = self.parse("html", markup.encode(), file_name="林样例.html")
                self.assertIsNone(result.profile.basic.name)
                self.assertIn(REVIEW_MISSING, result.warnings)

    def test_html_name_cannot_authorize_an_unrelated_contact(self):
        self.cloud_contact_only()
        for body in (
            "<p>招聘顾问电话：13900000000</p>",
            "<p>工作经历</p><p>13900000000</p>",
            "<p>13900000000</p><p>13800000000</p>",
            '<p>13900000000</p><span class="print-basic-info__name">李样例</span>',
        ):
            with self.subTest(body=body):
                markup = f'<html><body><span class="resume-basic-new__name">林样例</span>{body}</body></html>'
                result = self.parse("html", markup.encode())
                self.assertIsNone(result.profile.basic.name)
                self.assertIn(REVIEW_MISSING, result.warnings)

    def test_html_candidate_card_in_body_is_not_a_resume_header(self):
        self.cloud_contact_only()
        body = "<p>项目说明</p>" * MAX_HEADER_LINES
        markup = f"""<html><body>{body}
        <span class="resume-basic-new__name">林样例</span><p>13900000000</p></body></html>"""
        result = self.parse("html", markup.encode())
        self.assertIsNone(result.profile.basic.name)
        self.assertIn(REVIEW_MISSING, result.warnings)

    def test_html_wechat_exchange_card_must_name_the_candidate(self):
        self.cloud_contact_only(3, "wx_test_01")
        for owner in ("林样例", "李样例"):
            with self.subTest(owner=owner):
                markup = f"""<html><body>
                <div class="base-info-single-detial"><span class="name-box">林样例</span></div>
                <p>工作经历</p><p>{owner}的微信号：<br>wx_test_01</p></body></html>"""
                result = self.parse("html", markup.encode())
                _, eligible = identity_match_profile(
                    result.profile, result.evidence, result.raw_text, result.warnings
                )
                self.assertEqual(eligible, owner == "林样例")

    def test_word_uses_native_runs_and_only_recovers_candidate_header_contacts(self):
        doc = BytesIO()
        with ZipFile(doc, "w") as z:
            z.writestr(
                "word/document.xml",
                (
                    '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>'
                    "<w:p><w:r><w:t>林样例</w:t></w:r></w:p>"
                    "<w:p><w:r><w:t>邮箱：applicant</w:t></w:r><w:r><w:t>@example.invalid</w:t></w:r></w:p>"
                    "<w:p><w:r><w:t>证明人电话：13900001111</w:t></w:r></w:p>"
                    "</w:body></w:document>"
                ),
            )
        result = self.parse("docx", doc.getvalue())
        self.assertIsNone(result.failure_code)
        self.parser.cloud.document.assert_not_called()
        self.assertEqual(
            [c.value for c in result.profile.contacts], ["applicant@example.invalid"]
        )
        self.assertTrue(
            all(proof.quote in result.raw_text for proof in result.evidence)
        )
        self.assertTrue(
            identity_match_profile(
                result.profile, result.evidence, result.raw_text, result.warnings
            )[1]
        )

    def test_image_format_notice_keeps_grounded_identity_eligible(self):
        data = BytesIO()
        Image.new("RGB", (32, 32)).save(data, "PNG")
        self.parser.cloud.vision.return_value = (
            "姓名：林样例\n电话：13900000000",
            False,
        )
        result = self.parse("jpg", data.getvalue())
        self.assertIn(IMAGE_ENCODING_NOTICE, result.warnings)
        self.assertTrue(
            identity_match_profile(
                result.profile, result.evidence, result.raw_text, result.warnings
            )[1]
        )
        self.parser.cloud.vision.return_value = ("姓名：林样例", False)
        missing = self.parse("jpg", data.getvalue())
        self.assertFalse(
            identity_match_profile(
                missing.profile, missing.evidence, missing.raw_text, missing.warnings
            )[1]
        )

    def test_invalid_cloud_structure_falls_back_to_grounded_image_header(self):
        self.parser.cloud.mapping.return_value = ("invalid", False)
        raw = "林 甲\n求职意向：开发工程师\n13900000000\n工作经历\n公司：合成科技"
        result = self.parse("png", reusable_raw_text=raw)
        self.assertIsNone(result.failure_code)
        self.assertEqual(result.parser_version, LOCAL_VERSION)
        self.assertEqual(result.profile.basic.name, "林甲")
        self.assertEqual(result.profile.contacts[0].value, "13900000000")
        self.assertTrue(all(proof.quote in raw for proof in result.evidence))
        self.assertTrue(
            identity_match_profile(
                result.profile, result.evidence, raw, result.warnings
            )[1]
        )

    def test_body_contact_cannot_rescue_an_unproven_or_third_party_identity(self):
        self.parser.cloud.mapping.return_value = ("invalid", False)
        for raw in (
            "文档标题\n工作经历\n证明人：赵某\n电话：13900000000",
            "推荐人\n姓名：林样例\n电话：13900000000",
            "姓名：林样例\n工作经历\n客户电话：13900000000",
            "姓名：林样例\n曾拨打13900000000联系供方",
            "姓名：林样例\n手机：13900000000\n电话：13800000000",
        ):
            with self.subTest(raw=raw):
                result = self.parse("png", reusable_raw_text=raw)
                self.assertEqual(result.failure_code, "STRUCTURE_INVALID")
                self.assertIsNone(result.profile)
