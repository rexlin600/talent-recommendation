import json
import unittest
from io import BytesIO
from unittest.mock import Mock
from zipfile import ZipFile

from PIL import Image
from sqlalchemy import create_engine

from app.common.constants.resume_parser_constants import (
    IMAGE_ENCODING_NOTICE,
    LOCAL_VERSION,
)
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
