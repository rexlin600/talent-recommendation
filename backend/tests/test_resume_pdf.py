"""Native page reading and bounded visual supplementation for mixed PDFs."""

import unittest
from io import BytesIO
from unittest.mock import Mock, patch

from PIL import Image
from pypdf import PdfWriter
from pypdf.generic import (
    DecodedStreamObject,
    DictionaryObject,
    NameObject,
    NumberObject,
)

from app.common.util.resume_mapping_util import map_local_profile
from app.common.util.resume_pdf import _merge_header, pdf_source
from app.exception.resume_errors import CloudError, ParseFailure


def native_pdf(text, *, image_height=140, scan_second=False, blank_first=False):
    stream = BytesIO()
    Image.new("RGB", (850, 230), "white").save(stream, "JPEG")
    image = DecodedStreamObject()
    image.set_data(stream.getvalue())
    image.update(
        {
            NameObject(key): NameObject(value)
            for key, value in (
                ("/Type", "/XObject"),
                ("/Subtype", "/Image"),
                ("/Filter", "/DCTDecode"),
                ("/ColorSpace", "/DeviceRGB"),
            )
        }
    )
    image.update(
        {
            NameObject(key): NumberObject(value)
            for key, value in (
                ("/Width", 850),
                ("/Height", 230),
                ("/BitsPerComponent", 8),
            )
        }
    )
    writer = PdfWriter()
    if blank_first:
        writer.add_blank_page(width=610, height=800)
    image_object = writer._add_object(image)
    for number, line in enumerate([text] + ([""] if scan_second else [])):
        page = writer.add_blank_page(width=610, height=800)
        font = DictionaryObject(
            {
                NameObject("/Type"): NameObject("/Font"),
                NameObject("/Subtype"): NameObject("/Type1"),
                NameObject("/BaseFont"): NameObject("/Helvetica"),
            }
        )
        page[NameObject("/Resources")] = DictionaryObject(
            {
                NameObject("/XObject"): DictionaryObject(
                    {NameObject("/Header"): image_object}
                ),
                NameObject("/Font"): DictionaryObject({NameObject("/F1"): font}),
            }
        )
        content = DecodedStreamObject()
        height = 760 if number else image_height
        content.set_data(
            (
                f"q 550 0 0 {height} 30 {775 - height} cm /Header Do Q\nBT /F1 11 Tf 30 420 Td ({line}) Tj ET"
            ).encode()
        )
        page[NameObject("/Contents")] = content
    result = BytesIO()
    writer.write(result)
    return result.getvalue()


_TEXT = "Work experience with a city logistics provider. Planned the depot schedule and kept shipment records."


class PDFSourceTests(unittest.TestCase):
    def test_watermarked_scans_are_transcribed_as_visible_pages(self):
        callback = Mock(
            side_effect=[
                ("姓名：林样例\n电话：13800000001", False),
                ("工作经历\n示例企业", False),
            ]
        )
        result = pdf_source(
            native_pdf("a7" * 26, image_height=760, scan_second=True), callback
        )
        self.assertEqual(callback.call_count, 2)
        for call in callback.call_args_list:
            with Image.open(BytesIO(call.args[0])) as page:
                self.assertEqual(page.format, "JPEG")
                self.assertGreater(page.height, page.width)
                self.assertLessEqual(max(page.size), 3000)
        self.assertEqual(
            result.value, "姓名：林样例\n电话：13800000001\n工作经历\n示例企业"
        )
        self.assertEqual(
            result.evidence("work.0.companyName", "示例企业").location, "第 2 页"
        )

    def test_scan_never_uses_incomplete_pages_or_loses_cloud_lease_errors(self):
        pdf = native_pdf("", image_height=760, scan_second=True)
        callback = Mock(
            side_effect=[("姓名：林样例", False), ("文档无可读文字", False)]
        )
        self.assertIsNone(pdf_source(pdf, callback))
        with self.assertRaises(CloudError):
            pdf_source(pdf, Mock(side_effect=CloudError("CLOUD_LEASE_ENDED")))
        with patch("app.common.util.resume_pdf._MAX_SCAN_PAGES", 1):
            callback = Mock()
            self.assertIsNone(pdf_source(pdf, callback))
            callback.assert_not_called()

    def test_native_resume_keeps_body_and_joins_one_page_header_to_evidence(self):
        callback = Mock(
            return_value=(
                "◆姓\n◈\n名：林样例\n邮箱：pdf@example.invalid\n求职意向：运输调度",
                False,
            )
        )
        result = pdf_source(native_pdf(_TEXT), callback)
        callback.assert_called_once()
        self.assertTrue(callback.call_args.args[0].startswith(b"\xff\xd8"))
        self.assertIn(_TEXT, result.value)
        profile, evidence, _ = map_local_profile(result)
        self.assertEqual(profile.basic.name, "林样例")
        self.assertEqual(profile.contacts[0].value, "pdf@example.invalid")
        self.assertTrue(
            any(
                e.field == "basic.name"
                and e.location == "第 1 页"
                and e.quote in result.value
                for e in evidence
            )
        )

    def test_footer_or_thin_decorative_bar_is_not_an_identity_source(self):
        callback = Mock()
        result = pdf_source(native_pdf(_TEXT, image_height=20), callback)
        callback.assert_not_called()
        self.assertEqual(result.value, _TEXT)

    def test_scan_only_page_preserves_full_document_fallback(self):
        callback = Mock()
        self.assertIsNone(pdf_source(native_pdf(_TEXT, scan_second=True), callback))
        callback.assert_not_called()

    def test_conflicting_name_contact_referee_or_truncated_transcript_keeps_native(
        self,
    ):
        current = "姓名：陈样例\n电话：13800000001"
        for contents in (
            "姓名：林样例\n求职意向：会计\n邮箱：x@example.invalid",
            "姓名：陈样例\n电话：13800000002",
            "推荐人\n姓名：张样例\n邮箱：x@example.invalid",
        ):
            with self.subTest(contents=contents):
                self.assertEqual(_merge_header(current, contents), current)
        incomplete = Mock(return_value=("姓名：林样例\n电话：13800000002", True))
        self.assertEqual(pdf_source(native_pdf(_TEXT), incomplete).value, _TEXT)

    def test_visual_outage_keeps_native_and_lost_lease_aborts(self):
        result = pdf_source(
            native_pdf(_TEXT),
            Mock(side_effect=CloudError("CLOUD_TIMEOUT", transient=True)),
        )
        self.assertEqual(result.value, _TEXT)
        self.assertTrue(result.warnings)
        with self.assertRaises(CloudError):
            pdf_source(
                native_pdf(_TEXT), Mock(side_effect=CloudError("CLOUD_LEASE_ENDED"))
            )

    def test_blank_cover_page_preserves_physical_evidence_location_and_invalid_pdf_fails(
        self,
    ):
        result = pdf_source(native_pdf(_TEXT, blank_first=True))
        self.assertEqual(
            result.evidence("work.0.workContent", "logistics").location, "第 2 页"
        )
        with self.assertRaises(ParseFailure) as failure:
            pdf_source(b"not a PDF")
        self.assertEqual(failure.exception.code, "FILE_DAMAGED")
