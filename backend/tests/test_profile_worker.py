import unittest
from datetime import datetime, timedelta
from unittest.mock import MagicMock, Mock, patch

from pyxxl.executor import JobHandler

from app.apps.task.jobs.talent_jobs import TALENT_JOBS
from app.apps.task.main import register_business_jobs
from app.services.talent import profile_worker as worker
from app.services.talent.profile_career import _work_years


class ProfileWorkerRules(unittest.TestCase):
    def test_digest_is_stable_within_day_and_tracks_knowledge_and_assessment_date(self):
        now = datetime(2026, 12, 2, 10)
        base = {"knowledge": {"skill": {"ref": "SQL"}}}
        digest = worker.build_digest(base, now)
        self.assertEqual(digest, worker.build_digest(base, now + timedelta(hours=1)))
        self.assertNotEqual(digest, worker.build_digest(base, now + timedelta(days=1)))
        self.assertNotEqual(digest, worker.build_digest({"knowledge": {}}, now))

    def test_work_years_uses_only_primary_months_and_preserves_unknown(self):
        basic = [
            {"id": 1, "resume_id": 2, "total_work_months": 150},
            {"id": 2, "resume_id": 1, "total_work_months": 30},
        ]
        inputs = {"primary_resume_id": 1, "facts": {"resume_basic": basic}}
        self.assertEqual(_work_years(inputs), 2.5)
        basic[1]["total_work_months"] = None
        self.assertIsNone(_work_years(inputs))
        basic[1]["total_work_months"] = 0
        self.assertEqual(_work_years(inputs), 0)
        basic[1]["total_work_months"] = 65535
        self.assertIsNone(_work_years(inputs))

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
            (spec,) = TALENT_JOBS
            instance.build.return_value = {"published": 0}
            # start(2) is the handler's sleep budget, not the batch limit; defaults apply.
            self.assertEqual(await handler.get(spec.name).start(2), "published=0")
            instance.build.assert_called_once_with(20)
