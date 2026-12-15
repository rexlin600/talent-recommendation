"""HTTP contract for the shared upload entry point without using real storage."""

import unittest
from contextlib import contextmanager
from unittest.mock import Mock, patch

from fastapi.testclient import TestClient

from app.apps.web.main import create_app
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.job.archive import JobSnapshot
from app.schemas.parsing.response import (
    JobParseCancelled,
    JobParseReview,
    JobParseReviewResult,
)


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

    def test_invalid_document_fields_are_checked_before_loading_domain_services(self):
        self.app.state.resume_service = None
        self.app.state.job_service = None
        for purpose in ("resume", "job"):
            with self.subTest(purpose=purpose):
                self.assertEqual(
                    self.client.post(
                        self.path + purpose, files=[self.file]
                    ).status_code,
                    422,
                )
        self.assertEqual(self.client.get("/v1/files/originals/job/5").status_code, 422)
        self.assertEqual(
            self.client.get("/v1/files/originals/resume/5?sourceId=7").status_code,
            422,
        )

    def test_parse_history_only_resolves_the_selected_domain_service(self):
        self.app.state.job_service = None
        self.resume.attempts.return_value = []
        reply = self.client.get("/v1/parsing/records/resume/5/history")
        self.assertEqual(reply.status_code, 200, reply.text)
        self.resume.attempts.assert_called_once_with("5")
        self.app.state.job_service = self.job
        self.app.state.resume_service = None
        self.job.sources.return_value = []
        reply = self.client.get("/v1/parsing/records/job/5/history")
        self.assertEqual(reply.status_code, 200, reply.text)
        self.job.sources.assert_called_once_with(5)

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

    def test_review_and_cancel_reject_unknown_purposes(self):
        self.app.state.resume_service = None
        self.app.state.job_service = None
        for purpose in ("unknown",):
            base = f"/v1/parsing/records/{purpose}/5"
            for method, suffix in (
                ("GET", "/reparse-review"),
                ("POST", "/reparse-review"),
                ("POST", "/cancel"),
            ):
                with self.subTest(purpose=purpose, method=method, suffix=suffix):
                    response = self.client.request(method, base + suffix, json={})
                    self.assertEqual(response.status_code, 422, response.text)
                    self.assertIn("purpose", response.text)
        self.assertEqual(self.resume.mock_calls, [])
        self.assertEqual(self.job.mock_calls, [])

    def test_job_cancel_and_review_use_shared_routes(self):
        base = "/v1/parsing/records/job/5"
        with (
            patch(
                "app.services.job.parse_management.cancel",
                return_value=JobParseCancelled(task_id="7"),
            ) as cancel,
            patch(
                "app.services.job.parse_management.review",
                return_value=JobParseReview(
                    task_id="7", edit_token=2, can_apply=True, changes=[]
                ),
            ) as review,
            patch(
                "app.services.job.parse_management.resolve",
                return_value=JobParseReviewResult(task_id="7", decision="retain"),
            ) as resolve,
        ):
            self.assertEqual(
                self.client.post(base + "/cancel", json={"taskId": "7"}).status_code,
                200,
            )
            self.assertEqual(
                self.client.get(base + "/reparse-review").json()["data"]["editToken"], 2
            )
            response = self.client.post(
                base + "/reparse-review",
                json={
                    "taskId": "7",
                    "expectedEditToken": 2,
                    "decision": "retain",
                },
            )
            self.assertEqual(response.status_code, 200, response.text)
            cancel.assert_called_once_with(self.job.write_engine, 5, 7, self.job.actor)
            review.assert_called_once_with(self.job.engine, 5)
            self.assertEqual(resolve.call_args.args[2].decision, "retain")
        self.assertEqual(self.resume.mock_calls, [])

    def test_cross_domain_cancel_body_is_not_executed(self):
        self.assertEqual(
            self.client.post(
                "/v1/parsing/records/job/5/cancel",
                json={"expectedRevision": 2, "reason": "取消"},
            ).status_code,
            422,
        )
        self.assertEqual(
            self.client.post(
                "/v1/parsing/records/resume/5/cancel", json={"taskId": "7"}
            ).status_code,
            422,
        )
        self.resume.cancel.assert_not_called()

    def test_job_reads_saved_original_and_normalized_evidence_by_attempt(self):
        self.job.parse_snapshot.return_value = JobSnapshot(
            id="7",
            raw_text="负责客户投诉，联系 qa@example.test",
            parsed_json={
                "evidence": {
                    "responsibility": [
                        {"quote": "联系 qa@example.test", "locator": {"page": 2}}
                    ]
                }
            },
            field_confidence=None,
            quality_status=None,
            quality_findings=[{"message": "联系 qa@example.test"}],
        )
        path = "/v1/parsing/records/job/5/attempts/7"
        full = self.client.get(path + "/source")
        self.assertEqual(full.status_code, 200, full.text)
        self.assertIn("qa@example.test", full.json()["data"]["rawText"])
        masked = self.client.get(path + "/source", params={"maskContacts": "true"})
        self.assertTrue(masked.json()["data"]["contactsMaskedInEvidence"])
        self.assertNotIn("qa@example.test", masked.text)
        evidence = self.client.get(path + "/evidence")
        self.assertEqual(evidence.status_code, 200, evidence.text)
        self.assertNotIn("qa@example.test", evidence.text)
        self.assertEqual(evidence.json()["data"]["attemptId"], "7")
        item = evidence.json()["data"]["evidence"][0]
        self.assertEqual(item["field"], "responsibility")
        self.assertEqual(item["location"], '{"page":2}')
        self.job.parse_snapshot.assert_called_with(5, 7)
        self.assertEqual(self.resume.mock_calls, [])

    def test_job_parse_read_does_not_fall_back_to_another_record(self):
        self.job.parse_snapshot.side_effect = BusinessError(ErrorCode.NOT_FOUND)
        for suffix in ("source", "evidence"):
            response = self.client.get("/v1/parsing/records/job/6/attempts/7/" + suffix)
            self.assertEqual(response.status_code, 404, response.text)
            self.job.parse_snapshot.assert_called_with(6, 7)
        self.assertEqual(self.resume.mock_calls, [])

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
