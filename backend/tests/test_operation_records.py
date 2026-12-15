"""Public operation history contract."""

from unittest import TestCase
from unittest.mock import Mock

from fastapi.testclient import TestClient

from app.apps.web.main import create_app
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.common.operation_records import OperationRecord
from app.schemas.job.archive import JobActivity


class OperationRecordsTests(TestCase):
    def test_scope_selects_domain_and_returns_common_fields(self):
        row = {
            "id": "9",
            "action": "审核",
            "reason": "已核对",
            "created_at": "2026-12-15T00:00:00Z",
            "created_by": "tester",
        }
        resume = Mock()
        job = Mock()
        resume.activity.return_value = [OperationRecord.model_validate(row)]
        job.activity.return_value = [JobActivity.model_validate(row)]
        with TestClient(create_app(resume, job_service=job)) as client:
            root = "/v1/operation-records"
            paths = (root + "/resume/7", root + "/job/7")
            res, jobs = (client.get(path) for path in paths)
            self.assertEqual(res.status_code, 200, res.text)
            self.assertEqual(jobs.status_code, 200, jobs.text)
            self.assertEqual(res.json()["data"], jobs.json()["data"])
            self.assertEqual(res.json()["data"][0]["id"], "9")
            self.assertEqual(client.get(root + "/unknown/7").status_code, 422)
            resume.activity.assert_called_once_with("7")
            job.activity.assert_called_once_with(7)

    def test_missing_archive_is_not_an_empty_history(self):
        resume = Mock()
        resume.activity.side_effect = BusinessError(ErrorCode.NOT_FOUND)
        with TestClient(create_app(resume)) as client:
            result = client.get("/v1/operation-records/resume/7")
        self.assertEqual(result.status_code, 404, result.text)
