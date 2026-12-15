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
        with patch("app.apps.web.api.job.upload.MAX_REQUEST_BYTES", 100):
            reply = self.client.post(
                self.path + "job", data={"batchKey": "job-test"}, files=[self.file]
            )
        self.assertEqual(reply.status_code, 413)
        self.job.intake.upload_batch.assert_not_called()
