import json
import unittest
from dataclasses import replace
from unittest.mock import AsyncMock, Mock, patch

from pyxxl.ctx import g
from pyxxl.executor import JobHandler
from pyxxl.schema import RunData

from app.apps.task.jobs.resume_jobs import RESUME_JOBS
from app.apps.task.jobs.search_jobs import SEARCH_JOBS
from app.apps.task.jobs.search_jobs import TALENT as SEARCH_REFRESH
from app.apps.task.jobs.talent_jobs import PROFILE_BUILD, TALENT_JOBS
from app.core.task.job_contract import bind_job, parse_job_params

BOUNDS = {"limit": (1, 200)}


class TalentJobContractTests(unittest.TestCase):
    def test_handler_schedule_does_not_overlap_resume_handlers(self):
        self.assertCountEqual(TALENT_JOBS, [PROFILE_BUILD])
        self.assertCountEqual(
            [j.name for j in SEARCH_JOBS],
            [
                "talentSearchRefresh",
                "resumeSearchRefresh",
                "jobSearchRefresh",
                "vectorSearchRefresh",
                "searchStreamConsume",
                "recommendationWindowRefresh",
            ],
        )
        self.assertEqual(json.loads(SEARCH_REFRESH.default_params()), {"limit": 50})
        self.assertEqual(
            (PROFILE_BUILD.name, PROFILE_BUILD.cron, PROFILE_BUILD.timeout_seconds),
            ("talentProfileBuild", "20/30 * * * * ?", 180),
        )
        self.assertEqual(PROFILE_BUILD.title, "【人才】生成人才画像")
        self.assertFalse(
            {job.name for job in TALENT_JOBS} & {job.name for job in RESUME_JOBS}
        )
        self.assertEqual(
            (
                PROFILE_BUILD.route_strategy,
                PROFILE_BUILD.block_strategy,
                PROFILE_BUILD.misfire_strategy,
                PROFILE_BUILD.scheduler_retries,
            ),
            ("FIRST", "DISCARD_LATER", "DO_NOTHING", 0),
        )

    def test_parameters_have_camel_case_defaults_and_strict_integer_bounds(self):
        defaults = {"limit": 20}
        self.assertEqual(json.loads(PROFILE_BUILD.default_params()), defaults)
        for raw in (None, "", " \t  ", "{}"):
            self.assertEqual(
                parse_job_params(PROFILE_BUILD.params_type, raw).model_dump(
                    by_alias=True
                ),
                defaults,
            )
        for field, (lower, upper) in BOUNDS.items():
            for value in (lower, upper):
                parsed = parse_job_params(
                    PROFILE_BUILD.params_type, json.dumps({field: value})
                )
                self.assertEqual(parsed.model_dump(by_alias=True)[field], value)
            for value in (lower - 1, upper + 1, True, str(upper), float(lower), None):
                with self.assertRaises(ValueError):
                    parse_job_params(
                        PROFILE_BUILD.params_type, json.dumps({field: value})
                    )

    def test_invalid_json_and_unknown_fields_are_rejected(self):
        for raw in (
            "{",
            "null",
            "[]",
            '"text"',
            '{"talentId": "9223372036854775807"}',
            '{"profileId": 123}',
            '{"resumeIds": ["8"]}',
            '{"unknown": 9}',
        ):
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                parse_job_params(PROFILE_BUILD.params_type, raw)


class TalentJobBindingTests(unittest.IsolatedAsyncioTestCase):
    async def test_async_handler_validates_trigger_before_invoking_worker(self):
        handler = JobHandler(logger=Mock())
        worker = AsyncMock(return_value={"skipped": 0, "published": 2})
        bind_job(handler, PROFILE_BUILD, worker)
        entry = handler.get(PROFILE_BUILD.name)
        self.assertTrue(entry.is_async)
        params = {key: maximum for key, (_minimum, maximum) in BOUNDS.items()}
        trigger = RunData.from_dict(
            {
                "executorHandler": PROFILE_BUILD.name,
                "executorBlockStrategy": PROFILE_BUILD.block_strategy,
                "executorParams": json.dumps(params),
                "jobId": 1,
                "logId": 1,
            }
        )
        with patch.object(g, "try_get_run_data", return_value=trigger):
            self.assertEqual(await entry.start(5), "published=2, skipped=0")
        worker.assert_awaited_once_with(
            PROFILE_BUILD.params_type.model_validate(params)
        )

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
