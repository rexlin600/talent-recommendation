from datetime import datetime, time
from decimal import Decimal
from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import MagicMock, Mock, patch

from app.common.enums.job_enums import JobParseStatus, JobQualityStatus, JobStatus
from app.dao.job.archive import JobDAO
from app.exception.errors import BusinessError
from app.schemas.parsing.request import ResolveJobParseReview
from app.services.job import parse_management
from app.services.job.worker import JobWorker


class JobParseManagementTests(TestCase):
    def setUp(self):
        self.engine = MagicMock()
        self.dao = Mock()
        self.head = SimpleNamespace(
            id=5,
            current_input_id=3,
            change_token=9,
            facts_token=6,
            status=JobStatus.PAUSED,
            parse_snapshot_id=4,
        )
        self.candidate = SimpleNamespace(
            id=7,
            status=JobParseStatus.SUCCEEDED,
            parsed_json={
                "archive_review": "pending",
                "profile": {
                    "title": "新职位",
                    "salary_min": "9.00",
                    "salary_max": "10.00",
                },
                "details": {"job_work_time": [{"start_time": "09:00:00"}]},
            },
        )
        self.dao.get.return_value = self.head
        self.dao.latest_source_attempt.return_value = self.candidate
        self.enterContext(
            patch.object(parse_management, "JobDAO", return_value=self.dao)
        )
        self.log = self.enterContext(
            patch.object(parse_management, "write_operation_log")
        )
        self.materialize = self.enterContext(
            patch.object(parse_management, "materialize_current")
        )

    def test_apply_restores_typed_snapshot_and_marks_it_resolved(self):
        body = ResolveJobParseReview(
            task_id="7", expected_edit_token=9, decision="apply"
        )
        response = parse_management.resolve(self.engine, 5, body, "test")
        self.assertEqual(response.decision, "apply")
        self.dao.get.assert_called_once_with(5, lock=True)
        self.materialize.assert_called_once()
        self.assertEqual(
            self.materialize.call_args.kwargs["fields"]["salary_min"], Decimal(9)
        )
        self.assertEqual(
            self.materialize.call_args.kwargs["details"]["job_work_time"][0][
                "start_time"
            ],
            time(9),
        )
        self.assertEqual(
            self.dao.set_parse_review_decision.call_args.args[1]["archive_review"],
            "apply",
        )

    def test_retain_does_not_update_archive(self):
        body = ResolveJobParseReview(
            task_id="7", expected_edit_token=9, decision="retain"
        )
        parse_management.resolve(self.engine, 5, body, "test")
        self.materialize.assert_not_called()
        self.assertEqual(
            self.dao.set_parse_review_decision.call_args.args[1]["archive_review"],
            "retain",
        )

    def test_stale_task_or_archive_or_locked_recruitment_cannot_apply(self):
        for task, token, status in (
            ("8", 9, JobStatus.PAUSED),
            ("7", 10, JobStatus.PAUSED),
            ("7", 9, JobStatus.RECRUITING),
        ):
            with self.subTest(task=task, token=token, status=status):
                self.head.status = status
                with self.assertRaises(BusinessError):
                    parse_management.resolve(
                        self.engine,
                        5,
                        ResolveJobParseReview(
                            task_id=task, expected_edit_token=token, decision="apply"
                        ),
                        "test",
                    )
        self.materialize.assert_not_called()
        self.dao.set_parse_review_decision.assert_not_called()

    def test_worker_stages_existing_same_source_without_materializing(self):
        intake = Mock()
        intake.write_engine = self.engine
        intake.settings.job_parser_cloud_active = False
        worker = JobWorker(intake)
        self.dao.snapshot.return_value = SimpleNamespace(input_id=3)
        self.dao.finish_task.return_value = True
        result = SimpleNamespace(
            profile={"title": "新职位"},
            details={},
            snapshot={
                "parsed_json": {"evidence": {}},
                "quality_status": JobQualityStatus.PASSED,
            },
        )
        with (
            patch("app.services.job.worker.JobDAO", return_value=self.dao),
            patch(
                "app.services.job.worker.database_now",
                return_value=datetime(2026, 12, 15),
            ),
            patch("app.services.job.worker.resolve_job_fields"),
            patch("app.services.job.worker.materialize_current") as write,
        ):
            self.assertTrue(
                worker._finish(
                    SimpleNamespace(id=7, job_id=5, input_id=3, facts_token=6),
                    "worker",
                    result,
                )
            )
            write.assert_not_called()
        self.assertEqual(
            self.dao.finish_task.call_args.kwargs["parsed_json"]["archive_review"],
            "pending",
        )

    def test_cancel_changes_batch_progress_only_once_for_active_attempt(self):
        dao = JobDAO(Mock())
        with (
            patch.object(dao, "_lock_job"),
            patch(
                "app.dao.job.archive.one",
                side_effect=[
                    SimpleNamespace(status=JobParseStatus.RUNNING),
                    SimpleNamespace(status=JobParseStatus.CANCELLED),
                    SimpleNamespace(status=JobParseStatus.SUCCEEDED),
                ],
            ),
            patch(
                "app.dao.job.archive.database_now", return_value=datetime(2026, 12, 15)
            ),
            patch("app.dao.job.archive.add_progress") as progress,
        ):
            self.assertTrue(dao.cancel_attempt(5, 7, "test"))
            self.assertFalse(dao.cancel_attempt(5, 7, "test"))
            with self.assertRaises(BusinessError):
                dao.cancel_attempt(5, 7, "test")
        progress.assert_called_once_with(
            dao.connection, 7, old=JobParseStatus.RUNNING, new=JobParseStatus.CANCELLED
        )
