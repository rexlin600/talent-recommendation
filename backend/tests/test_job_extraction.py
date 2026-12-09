import json
import unittest
from datetime import datetime
from io import BytesIO
from time import monotonic
from unittest.mock import Mock, patch
from zipfile import ZipFile

import httpx
from PIL import Image
from pypdf import PdfReader, PdfWriter
from pypdf.generic import DecodedStreamObject, DictionaryObject, NameObject
from sqlalchemy import create_engine

from app.core.config import Settings
from app.exception.resume_errors import CloudError
from app.services.job.document import JobDocument, JobParseError
from app.services.job.extraction import JobCloud, extract_job_document


class JobExtractionTests(unittest.TestCase):
    def test_recognized_text_and_email_use_local_content(self):
        cloud = Mock()
        for filename, source in (
            ("job.md", "职位需求\n平台开发".encode()),
            ("job.xml", "<job><title>平台开发</title></job>".encode()),
            (
                "job.eml",
                b"MIME-Version: 1.0\r\nContent-Type: text/plain\r\n\r\nPlatform developer",
            ),
        ):
            with self.subTest(filename=filename):
                doc = extract_job_document(source, filename, {}, 3, cloud)
                self.assertTrue(doc.raw_text)
                self.assertEqual(doc.locator["extraction_method"], "native")
        self.assertEqual(cloud.mock_calls, [])

    def test_sparse_word_with_picture_saves_local_text_before_cloud(self):
        blob = BytesIO()
        with ZipFile(blob, "w") as archive:
            archive.writestr(
                "word/document.xml",
                '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
                "<w:body><w:p><w:r><w:t>职位：工程师</w:t></w:r></w:p></w:body></w:document>",
            )
            archive.writestr("word/media/image1.png", b"embedded image")
        cloud = Mock()
        cloud.transcribe_document.side_effect = CloudError("CLOUD_BUSY", transient=True)
        checkpoint = Mock(return_value=True)
        with self.assertRaises(CloudError) as error:
            extract_job_document(
                blob.getvalue(),
                "job.docx",
                {"file_ordinal": 2},
                3,
                cloud,
                on_incomplete=checkpoint,
            )
        self.assertEqual(error.exception.code, "CLOUD_BUSY")
        local = checkpoint.call_args.args[0]
        self.assertEqual(local.raw_text, "职位：工程师")
        self.assertFalse(local.extraction_complete)
        restored = JobDocument.from_checkpoint(
            local.raw_text, local.extraction_metadata(), {}
        )
        self.assertFalse(restored.extraction_complete)
        self.assertEqual(restored.locator["file_ordinal"], 2)

    def test_image_routes_directly_to_vision_with_page_locator(self):
        source = BytesIO()
        Image.new("RGB", (40, 30), "#eeeeee").save(source, "PNG")
        cloud = Mock()
        cloud.vision.return_value = ("职位名称：工程师\n上海", False)
        document = extract_job_document(source.getvalue(), "job.png", {}, 11, cloud)
        self.assertEqual(document.raw_text, "职位名称：工程师\n上海")
        self.assertEqual(document.evidence_location(2)["page"], 1)
        self.assertEqual(document.locator["extraction_method"], "vision")
        self.assertEqual(cloud.vision.call_args.args[0], 11)
        self.assertTrue(cloud.vision.call_args.args[1].startswith(b"\xff\xd8"))
        cloud.transcribe_document.assert_not_called()

    def test_truncated_vision_preserves_incomplete_transcription(self):
        source = BytesIO()
        Image.new("RGB", (40, 30)).save(source, "PNG")
        cloud = Mock()
        cloud.vision.return_value = ("职位名称：工程师", True)
        checkpoint = Mock(return_value=True)
        with self.assertRaises(JobParseError) as error:
            extract_job_document(
                source.getvalue(), "job.png", {}, 11, cloud, on_incomplete=checkpoint
            )
        self.assertEqual(error.exception.code, "EXTRACTION_TRUNCATED")
        partial = checkpoint.call_args.args[0]
        self.assertFalse(partial.extraction_complete)
        self.assertEqual(partial.raw_text, "职位名称：工程师")

    def test_empty_file_transcription_falls_back_to_scan_image(self):
        original = BytesIO()
        Image.new("RGB", (1100, 420), "white").save(original, format="PDF")
        cloud = Mock()
        cloud.transcribe_document.return_value = ("[[NO_TEXT]]", False)
        cloud.vision.return_value = (
            "Position: Platform developer\nLocation: Hangzhou",
            False,
        )
        doc = extract_job_document(original.getvalue(), "job.pdf", {}, 19, cloud)
        self.assertEqual(
            doc.raw_text, "Position: Platform developer\nLocation: Hangzhou"
        )
        self.assertEqual(doc.locator["format"], "pdf")
        self.assertEqual(doc.locator["extraction_method"], "vision")
        self.assertEqual(doc.locator["vision_pages"], [1])
        self.assertEqual(doc.evidence_location(2)["page"], 1)
        cloud.transcribe_document.assert_called_once_with(
            19, original.getvalue(), "pdf"
        )
        self.assertTrue(cloud.vision.call_args.args[1].startswith(b"\xff\xd8"))

    def test_failed_scan_page_saves_previous_vision_text_without_completing(self):
        original = BytesIO()
        first = Image.new("RGB", (1100, 420), "white")
        second = Image.new("RGB", (800, 420), "white")
        first.save(original, format="PDF", save_all=True, append_images=[second])
        cloud = Mock()
        cloud.transcribe_document.return_value = ("[[NO_TEXT]]", False)
        cloud.vision.side_effect = [
            ("Position: Platform developer", False),
            ("[[NO_TEXT]]", False),
        ]
        checkpoint = Mock(return_value=True)
        with self.assertRaises(JobParseError) as error:
            extract_job_document(
                original.getvalue(), "job.pdf", {}, 20, cloud, on_incomplete=checkpoint
            )
        self.assertEqual(error.exception.code, "TEXT_EMPTY")
        retained = checkpoint.call_args.args[0]
        self.assertFalse(retained.extraction_complete)
        self.assertEqual(retained.raw_text, "Position: Platform developer")
        self.assertEqual(retained.locator["vision_pages"], [1])

    def test_mixed_pdf_saves_native_pages_and_validates_cloud_page_markers(self):
        writer = PdfWriter()
        first = writer.add_blank_page(width=100, height=100)
        first[NameObject("/Resources")] = DictionaryObject(
            {
                NameObject("/Font"): DictionaryObject(
                    {
                        NameObject("/F1"): DictionaryObject(
                            {
                                NameObject("/Type"): NameObject("/Font"),
                                NameObject("/Subtype"): NameObject("/Type1"),
                                NameObject("/BaseFont"): NameObject("/Helvetica"),
                            }
                        ),
                    }
                ),
            }
        )
        stream = DecodedStreamObject()
        stream.set_data(b"BT /F1 12 Tf 8 30 Td (Platform developer vacancy) Tj ET")
        first[NameObject("/Contents")] = stream
        second = writer.add_blank_page(width=100, height=100)
        second[NameObject("/Resources")] = DictionaryObject(
            {
                NameObject("/XObject"): DictionaryObject(
                    {
                        NameObject("/Scan"): DictionaryObject(),
                    }
                )
            }
        )
        output = BytesIO()
        writer.write(output)
        cloud = Mock()
        cloud.transcribe_document.return_value = (
            "[[PAGE 1]]\nPlatform developer vacancy\n[[PAGE 2]]\n岗位职责\n维护平台",
            False,
        )
        checkpoint = Mock(return_value=True)
        doc = extract_job_document(
            output.getvalue(), "job.pdf", {}, 2, cloud, on_incomplete=checkpoint
        )
        self.assertFalse(checkpoint.call_args.args[0].extraction_complete)
        self.assertIn(
            "Platform developer vacancy", checkpoint.call_args.args[0].raw_text
        )
        self.assertEqual(doc.evidence_location(3)["page"], 2)
        self.assertEqual(doc.evidence_location(3)["line"], 2)
        self.assertEqual(doc.locator["extraction_method"], "cloud-document")
        cloud.transcribe_document.assert_called_once_with(2, output.getvalue(), "pdf")
        cloud.transcribe_document.return_value = ("[[PAGE 1]]\n两页合并转写", False)
        unpaginated = extract_job_document(output.getvalue(), "job.pdf", {}, 3, cloud)
        self.assertEqual(unpaginated.raw_text, "两页合并转写")
        self.assertEqual(unpaginated.evidence_location(1)["line"], 1)
        self.assertNotIn("page", unpaginated.evidence_location(1))

        scan = BytesIO()
        Image.new("RGB", (1100, 420), "white").save(scan, format="PDF")
        mixed = PdfWriter()
        mixed.add_page(PdfReader(output).pages[0])
        mixed.add_page(PdfReader(scan).pages[0])
        mixed_bytes = BytesIO()
        mixed.write(mixed_bytes)
        cloud.transcribe_document.return_value = (
            "Platform developer vacancy\nUnlocated extra text",
            False,
        )
        cloud.vision.return_value = ("岗位职责：维护平台", False)
        supplemented = extract_job_document(
            mixed_bytes.getvalue(), "mixed.pdf", {}, 4, cloud
        )
        self.assertEqual(
            supplemented.raw_text, "Platform developer vacancy\n岗位职责：维护平台"
        )
        self.assertEqual(supplemented.locator["vision_pages"], [2])
        self.assertEqual(supplemented.evidence_location(1)["page"], 1)
        self.assertEqual(supplemented.evidence_location(2)["page"], 2)


class JobCloudTests(unittest.TestCase):
    def test_job_transport_uses_job_lease_models_and_inline_file_delete(self):
        requests = []

        def handler(request):
            requests.append(request)
            if request.url.path.endswith("/chat/completions"):
                return httpx.Response(
                    200, json={"choices": [{"message": {"content": "{}"}}]}
                )
            if request.method == "POST":
                return httpx.Response(200, json={"id": "file-job"})
            if request.method == "GET":
                return httpx.Response(200, json={"status": "processed"})
            return httpx.Response(200, json={"deleted": True})

        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as connection:
            connection.exec_driver_sql(
                "CREATE TABLE parse_snapshot (id INT, batch_type INT, status INT, "
                "is_deleted INT, lease_expire_at DATETIME)"
            )
            connection.exec_driver_sql(
                "INSERT INTO parse_snapshot VALUES (7, 2, 2, 0, '2026-06-01 12:05:00')"
            )
        settings = Settings(
            _env_file=None,
            dashscope_api_key="synthetic-key",
            dashscope_compatible_base_url="https://cloud.example.invalid/compatible-mode/v1",
            resume_document_model="qwen-doc-turbo",
            resume_mapping_model="qwen3.8-flash",
        )
        cloud = JobCloud(settings, engine, transport=httpx.MockTransport(handler))
        now = datetime.fromisoformat("2026-06-01T12:00:00")
        with patch("app.services.resume.cloud.database_now", return_value=now):
            self.assertGreater(cloud._deadline(7), monotonic())
            self.assertEqual(
                cloud.transcribe_document(7, b"job file", "pdf"), ("{}", False)
            )
            self.assertEqual(
                cloud.mapping(7, "map job", '{"text":"source"}'), ("{}", False)
            )
        self.assertIn(b'filename="job-', requests[0].content)
        self.assertIn(b"file-extract", requests[0].content)
        document = json.loads(requests[2].content)
        self.assertEqual(document["model"], "qwen-doc-turbo")
        self.assertIn("职位文档", document["messages"][-1]["content"])
        self.assertEqual(requests[3].method, "DELETE")
        mapping = json.loads(requests[4].content)
        self.assertEqual(mapping["model"], "qwen3.8-flash")
        self.assertEqual(mapping["messages"][-1]["content"], '{"text":"source"}')
        self.assertEqual(mapping["response_format"], {"type": "json_object"})
