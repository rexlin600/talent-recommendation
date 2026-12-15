import unittest
from datetime import datetime, timedelta
from threading import Barrier, Event, Lock
from unittest.mock import MagicMock, Mock, patch

from pyxxl.executor import JobHandler

from app.apps.task.jobs.talent_jobs import PROFILE_BUILD
from app.apps.task.main import register_business_jobs
from app.services.talent.profile import worker
from app.services.talent.profile.career import _archived_work_months


class ProfileWorkerRules(unittest.TestCase):
    def test_parallel_generation_serializes_signal_replacement(self):
        service = worker.ProfileWorker(MagicMock(), "tester", workers=2)
        connection = service.engine.connect.return_value.__enter__.return_value
        connection.scalars.return_value.all.return_value = [1, 2]
        start = Barrier(2)
        writing = Lock()
        overlap = Event()

        def generate(owner):
            start.wait(timeout=5)
            return owner

        def publish(owner, result):
            self.assertEqual(owner, result)
            if not writing.acquire(blocking=False):
                overlap.set()
                return "errors"
            try:
                self.assertFalse(overlap.wait(0.05))
                return "published"
            finally:
                writing.release()

        with (
            patch.object(worker, "database_lock"),
            patch.object(worker, "database_now", return_value=datetime(2026, 12, 2)),
            patch.object(service, "_stage", side_effect=lambda owner: (None, owner)),
            patch.object(service, "_generate", side_effect=generate),
            patch.object(service, "_publish", side_effect=publish),
        ):
            self.assertEqual(service.build(2)["published"], 2)

    def test_digest_is_stable_within_day_and_tracks_knowledge_and_assessment_date(self):
        now = datetime(2026, 12, 2, 10)
        base = {"knowledge": {"skill": {"ref": "SQL"}}}
        digest = worker.build_digest(base, now)
        self.assertEqual(digest, worker.build_digest(base, now + timedelta(hours=1)))
        self.assertNotEqual(digest, worker.build_digest(base, now + timedelta(days=1)))
        self.assertNotEqual(digest, worker.build_digest({"knowledge": {}}, now))

    def test_archived_work_months_uses_only_the_primary_source_and_preserves_unknown(
        self,
    ):
        basic = [
            {"id": 1, "resume_id": 2, "total_work_months": 150},
            {"id": 2, "resume_id": 1, "total_work_months": 30},
        ]
        inputs = {"primary_resume_id": 1, "facts": {"resume_basic": basic}}
        self.assertEqual(_archived_work_months(inputs), 30)
        basic[1]["total_work_months"] = None
        self.assertIsNone(_archived_work_months(inputs))
        basic[1]["total_work_months"] = 0
        self.assertEqual(_archived_work_months(inputs), 0)
        basic[1]["total_work_months"] = 65535
        self.assertIsNone(_archived_work_months(inputs))

    def test_invalid_dimensions_are_rejected_before_publication(self):
        with (
            patch.object(
                worker,
                "generate_dimensions",
                return_value={"skill_method": "not-a-list"},
            ),
            self.assertRaisesRegex(ValueError, "不完整"),
        ):
            worker.ProfileWorker(MagicMock(), "tester")._generate(
                worker._Staged(1, {}, b"d", datetime(2026, 12, 2))
            )


class ProfileWorkerBindingTests(unittest.IsolatedAsyncioTestCase):
    async def test_executor_routes_the_build_job_with_validated_limits(self):
        service = Mock()
        handler = JobHandler(logger=Mock())
        with patch("app.apps.task.main.ProfileWorker") as factory:
            instance = factory.return_value
            register_business_jobs(handler, service)
            factory.assert_called_once_with(
                service.engine, service.settings.resume_actor
            )
            instance.build.return_value = {"published": 0}
            # start(2) is the handler's sleep budget, not the batch limit; defaults apply.
            self.assertEqual(
                await handler.get(PROFILE_BUILD.name).start(2), "published=0"
            )
            instance.build.assert_called_once_with(20)
