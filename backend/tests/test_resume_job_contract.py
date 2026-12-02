import asyncio
import json
import logging
import unittest
from contextvars import Context, copy_context
from io import StringIO
from tempfile import TemporaryDirectory
from unittest.mock import AsyncMock, Mock, patch

from app.apps.task.jobs.resume_jobs import (
    CLOUD_CLEANUP,
    EXPORT_DISPATCH,
    INTAKE_RECOVERY,
    MAX_PARSE_WORKERS,
    PARSE_DISPATCH,
    PARSE_RECOVERY,
    RESUME_JOBS,
    bind_resume_job,
    parse_job_params,
)
from app.core.task.job_logging import ConsoleLogFilter, TaskDiskLog, log_job_step
from pyxxl import ExecutorConfig
from pyxxl.ctx import g
from pyxxl.enum import executorBlockStrategy
from pyxxl.executor import Executor, JobHandler
from pyxxl.logger import new_logger
from pyxxl.schema import RunData

INVALID_PARAMS = "简历任务参数必须是符合任务定义的 JSON 对象"


class ResumeJobContractTests(unittest.TestCase):
    def test_schedule_profiles_have_distinct_handlers_and_safe_strategies(self):
        self.assertEqual(
            [(job.name, job.title, job.cron, job.timeout_seconds) for job in RESUME_JOBS],
            [
                ("resumeParseDispatch", "【简历】解析并抽取简历", "0/10 * * * * ?", 540),
                ("resumeParseRecover", "【简历】回收解析超时简历", "15 * * * * ?", 60),
                ("resumeExportDispatch", "【简历】生成导出文件", "5/10 * * * * ?", 1260),
                ("resumeCloudFileCleanup", "【手动】清理百炼临时文件", "45 * * * * ?", 120),
                ("resumeIntakeRecover", "【简历】清理未登记原件", "30 * * * * ?", 60),
            ],
        )
        for job in RESUME_JOBS:
            with self.subTest(job=job.name):
                self.assertEqual(job.route_strategy, "FIRST")
                self.assertEqual(
                    job.block_strategy, executorBlockStrategy.DISCARD_LATER.value
                )
                self.assertEqual(job.misfire_strategy, "DO_NOTHING")
                self.assertEqual(job.scheduler_retries, 0)
        self.assertEqual(MAX_PARSE_WORKERS, 10)

    def test_blank_or_empty_json_uses_the_camel_case_scheduler_defaults(self):
        for job, expected in (
            (PARSE_DISPATCH, {"limit": 10, "leaseSeconds": 360}),
            (PARSE_RECOVERY, {"limit": 50, "maxAttempts": 3}),
            (EXPORT_DISPATCH, {"limit": 1, "leaseSeconds": 900}),
            (CLOUD_CLEANUP, {"limit": 20}),
            (INTAKE_RECOVERY, {"limit": 20, "staleSeconds": 1800}),
        ):
            with self.subTest(job=job.name):
                self.assertEqual(json.loads(job.default_params()), expected)
            for raw in (None, "", " \t ", " {} "):
                with self.subTest(job=job.name, raw=raw):
                    parsed = parse_job_params(job.params_type, raw)
                    self.assertIsInstance(parsed, job.params_type)
                    self.assertEqual(parsed.model_dump(by_alias=True), expected)

    def test_every_field_enforces_its_inclusive_integer_range(self):
        for job, bounds in (
            (PARSE_DISPATCH, {"limit": (1, 10), "leaseSeconds": (60, 480)}),
            (PARSE_RECOVERY, {"limit": (1, 500), "maxAttempts": (1, 10)}),
            (EXPORT_DISPATCH, {"limit": (1, 3), "leaseSeconds": (120, 1200)}),
            (CLOUD_CLEANUP, {"limit": (1, 100)}),
            (INTAKE_RECOVERY, {"limit": (1, 100), "staleSeconds": (300, 86400)}),
        ):
            for field, (lower, upper) in bounds.items():
                for value in (lower, upper):
                    with self.subTest(job=job.name, field=field, value=value):
                        params = parse_job_params(
                            job.params_type, json.dumps({field: value})
                        )
                        self.assertEqual(params.model_dump(by_alias=True)[field], value)
                for value in (
                    lower - 1,
                    upper + 1,
                    str(lower),
                    float(lower),
                    True,
                    None,
                ):
                    with (
                        self.subTest(job=job.name, field=field, value=value),
                        self.assertRaisesRegex(ValueError, INVALID_PARAMS),
                    ):
                        parse_job_params(job.params_type, json.dumps({field: value}))

    def test_non_objects_malformed_json_and_unknown_fields_are_rejected(self):
        for job in RESUME_JOBS:
            for raw in ("{", "null", "[]", "true", "10", '"string"', '{"unknown": 1}'):
                with (
                    self.subTest(job=job.name, raw=raw),
                    self.assertRaisesRegex(ValueError, INVALID_PARAMS),
                ):
                    parse_job_params(job.params_type, raw)

    def test_executor_params_must_be_a_json_string_or_missing(self):
        for raw in (False, 0, [], {}, {"limit": 3}):
            with (
                self.subTest(raw=raw),
                self.assertRaisesRegex(ValueError, INVALID_PARAMS),
            ):
                parse_job_params(PARSE_DISPATCH.params_type, raw)


class ResumeJobExecutionTests(unittest.IsolatedAsyncioTestCase):
    async def test_background_step_remains_readable_after_the_trigger_finishes(self):
        log_dir = self.enterContext(TemporaryDirectory())
        factory = TaskDiskLog(log_dir, logger=Mock())
        run = RunData.from_dict(
            {
                "executorHandler": PARSE_DISPATCH.name,
                "executorBlockStrategy": PARSE_DISPATCH.block_strategy,
                "jobId": 24,
                "logId": 88,
            }
        )

        def capture_background_context():
            g.set_xxl_run_data(run)
            with new_logger(factory, run.logId):
                log_job_step("Dispatch submitted")
                return copy_context()

        background = Context().run(capture_background_context)
        await asyncio.to_thread(background.run, log_job_step, "Dispatch completed")
        reopened = TaskDiskLog(log_dir, logger=Mock())
        result = await reopened.get_logs(
            {"logId": run.logId, "fromLineNum": 1, "logDateTim": 0}
        )
        lines = result["logContent"].splitlines()
        self.assertEqual(len(lines), 2)
        self.assertIn("Dispatch submitted", lines[0])
        self.assertIn("Dispatch completed", lines[1])
        for line in lines:
            self.assertIn("handler=resumeParseDispatch job_id=24 log_id=88", line)

    async def test_all_jobs_register_as_async_and_run_with_defaults_without_context(
        self,
    ):
        handler = JobHandler(logger=Mock())
        for job in RESUME_JOBS:
            with self.subTest(job=job.name):
                run = AsyncMock(return_value={"processed": 0})
                bind_resume_job(handler, job, run)
                entry = handler.get(job.name)
                self.assertTrue(entry.is_async)
                self.assertEqual(await entry.start(1), "processed=0")
                run.assert_awaited_once_with(job.params_type())

    async def test_pyxxl_run_delivers_each_trigger_context_and_safe_callback(self):
        handler = JobHandler(logger=Mock())
        entered = asyncio.Event()
        release = asyncio.Event()

        async def run(params):
            entered.set()
            await release.wait()
            if params.limit == 1:
                return {"failed": 0, "claimed": 0}
            if params.limit == 6:
                return {"failed": 1, "claimed": 6}
            if params.limit == 7:
                raise RuntimeError("sensitive-failure-data")
            return {"failed": 0, "claimed": params.limit}

        work = AsyncMock(side_effect=run)
        bind_resume_job(handler, PARSE_DISPATCH, work)
        client = Mock(callback=AsyncMock())
        log_dir = self.enterContext(TemporaryDirectory())
        logger_factory = TaskDiskLog(log_dir, logger=Mock())
        output = StringIO()
        console = logging.StreamHandler(output)
        console.addFilter(ConsoleLogFilter())
        console.setFormatter(
            logging.Formatter(
                "%(levelname)s %(message)s%(job_context)s", defaults={"job_context": ""}
            )
        )
        logging.getLogger().addHandler(console)
        self.addCleanup(logging.getLogger().removeHandler, console)
        with patch("pyxxl.setting.setup_logging"):
            config = ExecutorConfig(
                xxl_admin_baseurl="http://127.0.0.1:18080/api/",
                executor_app_name="resume-contract-test",
                executor_listen_host="127.0.0.1",
                executor_logger=Mock(),
                dotenv_try=False,
            )
        executor = Executor(
            client, config, handler=handler, logger_factory=logger_factory
        )
        self.addCleanup(executor.thread_pool.shutdown)
        triggers = (
            (1, '{"limit": 2, "leaseSeconds": 75}'),
            (2, '{"limit": 5}'),
            (3, '{"limit": "sensitive-invalid-value"}'),
            (4, {"limit": 3}),
            (5, '{"limit": 1}'),
            (6, '{"limit": 6}'),
            (7, '{"limit": 7}'),
        )
        tasks = []
        for job_id, raw in triggers:
            trigger = RunData.from_dict(
                {
                    "executorHandler": PARSE_DISPATCH.name,
                    "executorBlockStrategy": PARSE_DISPATCH.block_strategy,
                    "executorParams": raw,
                    "executorTimeout": 2,
                    "jobId": job_id,
                    "logId": 100 + job_id,
                }
            )
            self.assertEqual(await executor.run_job(trigger), "Running")
            tasks.append(executor.tasks[job_id].task)
        await asyncio.wait_for(entered.wait(), timeout=1)
        release.set()
        await asyncio.wait_for(asyncio.gather(*tasks), timeout=1)
        self.assertEqual(
            {call.args[0]: call.kwargs for call in client.callback.await_args_list},
            {
                101: {"code": 200, "msg": "claimed=2, failed=0"},
                102: {"code": 200, "msg": "claimed=5, failed=0"},
                103: {"code": 500, "msg": INVALID_PARAMS},
                104: {"code": 500, "msg": INVALID_PARAMS},
                105: {"code": 200, "msg": "claimed=0, failed=0"},
                106: {"code": 200, "msg": "claimed=6, failed=1"},
                107: {"code": 500, "msg": "简历任务执行失败，请查看执行器任务日志"},
            },
        )
        self.assertCountEqual(
            [
                (call.args[0].limit, call.args[0].lease_seconds)
                for call in work.await_args_list
            ],
            [(2, 75), (5, 360), (1, 360), (6, 360), (7, 360)],
        )
        terminal = output.getvalue()
        self.assertRegex(terminal, r"INFO Job result duration_ms=\d+ .*log_id=101")
        self.assertRegex(terminal, r"WARNING Job result duration_ms=\d+ .*log_id=106")
        self.assertIn("log_id=103", terminal)
        self.assertNotIn("log_id=105", terminal)
        self.assertNotIn("sensitive-invalid-value", terminal)
        self.assertNotIn("Traceback", terminal)
        for log_id, expected in (
            (103, INVALID_PARAMS),
            (105, "claimed=0 failed=0"),
            (106, "claimed=6 failed=1"),
        ):
            with self.subTest(log_id=log_id):
                log = await logger_factory.read_task_logs(log_id)
                self.assertIn(
                    f"Job started handler=resumeParseDispatch job_id={log_id - 100} log_id={log_id}",
                    log,
                )
                self.assertIn(expected, log)
                self.assertNotIn("RunData(", log)
                self.assertNotIn("sensitive-invalid-value", log)
        self.assertIn("Traceback", await logger_factory.read_task_logs(103))
        failed = await logger_factory.read_task_logs(107)
        self.assertIn("Execution failed error_type=RuntimeError", failed)
        self.assertNotIn("sensitive-failure-data", failed + terminal)
