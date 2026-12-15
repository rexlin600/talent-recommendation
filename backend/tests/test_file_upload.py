"""HTTP contract for the shared upload entry point without using real storage."""

import unittest
from contextlib import contextmanager
from unittest.mock import Mock, patch

from fastapi.testclient import TestClient

from app.apps.web.main import create_app
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError


class FileUploadTests(unittest.TestCase):
    def setUp(self):
        self.resume = Mock()
        self.job = Mock()
        self.app = create_app(self.resume, job_service=self.job)
        del self.app.state.resume_upload_guard
        self.client = self.enterContext(TestClient(self.app))
        self.path = "/v1/files/uploads/"
        self.file = ("files", ("synthetic.txt", b"example", "text/plain"))

    def test_job_upload_routes_to_job_intake_and_dispatches_batch(self):
        self.job.intake.upload_batch.return_value = {
            "id": "8",
            "batch_key": "job-test",
            "label": None,
            "created_at": "2026-12-15T00:00:00Z",
            "counts": {"pending": 1},
            "items": [],
        }
        reply = self.client.post(
            self.path + "job", data={"batchKey": "job-test"}, files=[self.file]
        )
        self.assertEqual(reply.status_code, 202, reply.text)
        self.assertEqual(reply.json()["data"]["counts"]["pending"], 1)
        self.assertEqual(self.job.intake.upload_batch.call_args.args[0], "job-test")
        self.job.intake.kick.assert_called_once_with(batch_id=8)
        self.resume.upload_batch.assert_not_called()

    def test_job_limit_and_required_metadata_are_domain_specific(self):
        with self.subTest("岗位文件数量超限"):
            reply = self.client.post(
                self.path + "job", data={"batchKey": "job-test"}, files=[self.file] * 11
            )
            self.assertEqual(reply.status_code, 422)
        with self.subTest("缺少岗位批次标识"):
            self.assertEqual(
                self.client.post(self.path + "job", files=[self.file]).status_code, 422
            )
        with self.subTest("缺少简历接入信息"):
            self.assertEqual(
                self.client.post(self.path + "resume", files=[self.file]).status_code,
                422,
            )
        self.resume.upload_batch.assert_not_called()
        self.job.intake.upload_batch.assert_not_called()

    def test_wrong_purpose_and_busy_guard_do_not_read_body(self):
        seen = []

        def body():
            seen.append(True)
            yield b"--boundary--\r\n"

        @contextmanager
        def busy():
            raise BusinessError(ErrorCode.VERSION_CONFLICT)
            yield  # pragma: no cover

        self.app.state.resume_upload_guard = busy
        for purpose, status in (("other", 422), ("resume", 409)):
            with self.subTest(purpose=purpose):
                reply = self.client.post(
                    self.path + purpose,
                    headers={"Content-Type": "multipart/form-data; boundary=boundary"},
                    content=body(),
                )
                self.assertEqual(reply.status_code, status)
        self.assertFalse(seen)

    def test_job_rejects_oversize_stream_before_intake(self):
        with patch("app.apps.web.api.files.job_upload.MAX_REQUEST_BYTES", 100):
            reply = self.client.post(
                self.path + "job", data={"batchKey": "job-test"}, files=[self.file]
            )
        self.assertEqual(reply.status_code, 413)
        self.job.intake.upload_batch.assert_not_called()

    def test_job_original_only_inlines_allowed_types_with_source_scope(self):
        url = "/v1/files/originals/job/5"
        intake = self.job.intake
        self.assertEqual(self.client.get(url).status_code, 422)
        intake.original.assert_not_called()
        intake.original.return_value = (b"sample", "sample.html")
        html = self.client.get(url, params={"sourceId": "7", "preview": "true"})
        self.assertEqual(html.status_code, 200)
        self.assertIn("attachment", html.headers["Content-Disposition"])
        self.assertEqual(html.headers["Content-Type"], "application/octet-stream")
        intake.original.assert_called_once_with(5, 7)
        intake.original.return_value = (b"sample", "sample.pdf")
        pdf = self.client.get(url, params={"sourceId": "7", "preview": "true"})
        self.assertIn("inline", pdf.headers["Content-Disposition"])
        self.assertEqual(pdf.headers["Content-Type"], "application/pdf")
        self.assertEqual(pdf.headers["X-Content-Type-Options"], "nosniff")
        self.resume.original.assert_not_called()

    def test_shared_batch_routes_keep_domain_receipts(self):
        intake = self.job.intake
        receipt = {
            "id": "8",
            "batch_key": "job",
            "label": None,
            "created_at": "2026-12-15T00:00:00Z",
            "counts": {"pending": 1},
            "items": [],
        }
        intake.batch.return_value = receipt
        intake.list_batches.return_value = {
            "items": [{key: value for key, value in receipt.items() if key != "items"}],
            "total": 1,
            "page_no": 2,
            "page_size": 10,
        }
        result = self.client.get("/v1/parsing/batches/job/8")
        self.assertEqual(result.status_code, 200, result.text)
        self.assertEqual(result.json()["data"]["counts"]["pending"], 1)
        intake.batch.assert_called_once_with(8)
        page = self.client.get(
            "/v1/parsing/batches/job", params={"pageNo": 2, "pageSize": 10}
        )
        self.assertEqual(page.status_code, 200, page.text)
        self.assertEqual(page.json()["data"]["list"][0]["id"], "8")
        intake.list_batches.assert_called_once_with(2, 10)
        self.resume.batches.assert_not_called()

    def test_shared_retry_checks_purpose_and_dispatches_job_source(self):
        path = "/v1/parsing/records/5/retry"
        self.job.intake.retry.return_value = {
            "task_id": "12",
            "source_id": "8",
            "job_id": "5",
            "batch_id": None,
        }
        for body in (
            {"purpose": "job"},
            {"purpose": "resume", "sourceId": "8"},
            {"purpose": "unknown"},
        ):
            self.assertEqual(self.client.post(path, json=body).status_code, 422)
        self.job.intake.retry.assert_not_called()
        self.resume.retry.assert_not_called()
        result = self.client.post(path, json={"purpose": "job", "sourceId": "8"})
        self.assertEqual(result.status_code, 202, result.text)
        self.assertEqual(result.json()["data"]["taskId"], "12")
        self.job.intake.retry.assert_called_once_with(5, 8)
        self.job.intake.kick.assert_called_once_with(task_id=12)
