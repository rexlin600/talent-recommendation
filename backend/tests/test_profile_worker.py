import unittest
from datetime import datetime, timedelta
from unittest.mock import MagicMock, Mock, patch

from app.apps.task.jobs.talent_jobs import TALENT_JOBS
from app.apps.task.main import register_business_jobs
from app.dao.profile_work import DimensionClaim
from app.services.talent import profile_worker as worker
from pyxxl.executor import JobHandler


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
        self.assertEqual(worker._work_years(inputs), 2.5)
        basic[1]["total_work_months"] = None
        self.assertIsNone(worker._work_years(inputs))
        basic[1]["total_work_months"] = 0
        self.assertEqual(worker._work_years(inputs), 0)
        basic[1]["total_work_months"] = 65535
        self.assertIsNone(worker._work_years(inputs))

    def test_dimension_errors_are_scoped_and_stale_completions_do_not_succeed(self):
        profile = worker.ProfileWorker(MagicMock(), "tester")
        claim = DimensionClaim(1, "education", "lease", {}, datetime.now())
        with (
            patch.object(
                worker, "generate_dimension", side_effect=ValueError("sensitive input")
            ),
            patch.object(
                worker.profile_work,
                "finish_dimension",
                return_value=True,
            ) as finish,
        ):
            self.assertEqual(profile._run_dimension(claim), "failed")
            self.assertEqual(
                finish.call_args.kwargs, {"failure": "结构化画像维度生成失败"}
            )
        with (
            patch.object(worker, "generate_dimension", return_value=[]),
            patch.object(
                worker.profile_work,
                "finish_dimension",
                return_value=False,
            ) as finish,
        ):
            self.assertEqual(profile._run_dimension(claim), "skipped")
            self.assertEqual(finish.call_args.kwargs, {"result": []})


class ProfileWorkerBindingTests(unittest.IsolatedAsyncioTestCase):
    async def test_executor_routes_all_three_jobs_to_real_worker_methods_with_validated_limits(
        self,
    ):
        service = Mock()
        handler = JobHandler(logger=Mock())
        with patch("app.apps.task.main.ProfileWorker") as factory:
            instance = factory.return_value
            register_business_jobs(handler, service)
            factory.assert_called_once_with(
                service.engine, service.settings.resume_actor
            )
            for spec, method, args in zip(
                TALENT_JOBS,
                ("dispatch", "recover", "publish"),
                ((5, 120), (50, 3), (10,)),
                strict=True,
            ):
                function = getattr(instance, method)
                function.return_value = {"processed": 0}
                self.assertEqual(await handler.get(spec.name).start(2), "processed=0")
                function.assert_called_once_with(*args)
