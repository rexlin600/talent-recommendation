import json
import unittest
from dataclasses import replace
from unittest.mock import AsyncMock, Mock, patch

from app.apps.task.jobs.resume_jobs import RESUME_JOBS
from app.apps.task.jobs.talent_jobs import (
    PROFILE_DISPATCH,
    PROFILE_PUBLISH,
    PROFILE_RECOVERY,
    TALENT_JOBS,
)
from app.core.task.job_contract import bind_job, parse_job_params
from pyxxl.ctx import g
from pyxxl.executor import JobHandler
from pyxxl.schema import RunData

JOB_PARAMS = (
    (
        PROFILE_DISPATCH,
        {"limit": 5, "leaseSeconds": 120},
        {"limit": (1, 20), "leaseSeconds": (30, 150)},
    ),
    (
        PROFILE_RECOVERY,
        {"limit": 50, "maxAttempts": 3},
        {"limit": (1, 500), "maxAttempts": (1, 10)},
    ),
    (PROFILE_PUBLISH, {"limit": 10}, {"limit": (1, 100)}),
)


class TalentJobContractTests(unittest.TestCase):
    def test_handler_schedules_do_not_overlap_resume_handlers(self):
        self.assertCountEqual(
            TALENT_JOBS, [job for job, _defaults, _bounds in JOB_PARAMS]
        )
        self.assertCountEqual(
            [(job.name, job.cron, job.timeout_seconds) for job in TALENT_JOBS],
            [
                ("talentProfileDispatch", "20/30 * * * * ?", 180),
                ("talentProfileRecover", "40 * * * * ?", 60),
                ("talentProfilePublish", "25/30 * * * * ?", 90),
            ],
        )
        self.assertEqual(PROFILE_PUBLISH.title, "【人才】发布画像")
        self.assertFalse(
            {job.name for job in TALENT_JOBS} & {job.name for job in RESUME_JOBS}
        )
        for job in TALENT_JOBS:
            self.assertEqual(
                (
                    job.route_strategy,
                    job.block_strategy,
                    job.misfire_strategy,
                    job.scheduler_retries,
                ),
                ("FIRST", "DISCARD_LATER", "DO_NOTHING", 0),
            )
        self.assertGreater(
            PROFILE_DISPATCH.timeout_seconds, JOB_PARAMS[0][2]["leaseSeconds"][1]
        )

    def test_parameters_have_camel_case_defaults_and_strict_integer_bounds(self):
        for job, defaults, options in JOB_PARAMS:
            with self.subTest(job=job.name):
                self.assertEqual(json.loads(job.default_params()), defaults)
            for raw in (None, "", " \t  ", "{}"):
                with self.subTest(job=job.name, raw=raw):
                    self.assertEqual(
                        parse_job_params(job.params_type, raw).model_dump(
                            by_alias=True
                        ),
                        defaults,
                    )
            for field, (lower, upper) in options.items():
                for value in (lower, upper):
                    with self.subTest(job=job.name, field=field, value=value):
                        parsed = parse_job_params(
                            job.params_type, json.dumps({field: value})
                        )
                        self.assertEqual(parsed.model_dump(by_alias=True)[field], value)
                for value in (
                    lower - 1,
                    upper + 1,
                    True,
                    str(upper),
                    float(lower),
                    None,
                ):
                    with (
                        self.subTest(job=job.name, field=field, value=value),
                        self.assertRaises(ValueError),
                    ):
                        parse_job_params(job.params_type, json.dumps({field: value}))

    def test_invalid_json_and_target_identifiers_are_rejected(self):
        for job in TALENT_JOBS:
            for raw in (
                {"limit": 1},
                "{",
                "null",
                "[]",
                '"text"',
                '{"talentId": "9223372036854775807"}',
                '{"profileId": 123}',
                '{"resumeIds": ["8"]}',
                '{"tenantId": 1}',
                '{"unknown": 9}',
            ):
                with self.subTest(job=job.name, raw=raw), self.assertRaises(ValueError):
                    parse_job_params(job.params_type, raw)


class TalentJobBindingTests(unittest.IsolatedAsyncioTestCase):
    async def test_async_handlers_validate_trigger_before_invoking_worker(self):
        handler = JobHandler(logger=Mock())
        for job, _defaults, bounds in JOB_PARAMS:
            with self.subTest(job=job.name):
                worker = AsyncMock(return_value={"skipped": 0, "claimed": 2})
                bind_job(handler, job, worker)
                entry = handler.get(job.name)
                self.assertTrue(entry.is_async)
                params = {key: maximum for key, (_minimum, maximum) in bounds.items()}
                trigger = RunData.from_dict(
                    {
                        "executorHandler": job.name,
                        "executorBlockStrategy": job.block_strategy,
                        "executorParams": json.dumps(params),
                        "jobId": 1,
                        "logId": 1,
                    }
                )
                with patch.object(g, "try_get_run_data", return_value=trigger):
                    self.assertEqual(await entry.start(5), "claimed=2, skipped=0")
                worker.assert_awaited_once_with(job.params_type.model_validate(params))

                worker.reset_mock()
                invalid = replace(
                    trigger, executorParams='{"talentId": "test-only-private-value"}'
                )
                with (
                    patch.object(g, "try_get_run_data", return_value=invalid),
                    self.assertRaises(ValueError) as raised,
                ):
                    await entry.start(5)
                worker.assert_not_awaited()
                self.assertNotIn("test-only-private-value", str(raised.exception))
                self.assertIn("画像任务参数", str(raised.exception))
