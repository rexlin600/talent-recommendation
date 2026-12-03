import logging
import unittest
from concurrent.futures import ThreadPoolExecutor
from contextlib import contextmanager, nullcontext
from contextvars import ContextVar, copy_context
from email.message import EmailMessage
from hashlib import sha256
from threading import Event, Lock
from unittest.mock import MagicMock, patch

from starlette.datastructures import Headers
from starlette.formparsers import MultiPartException

from app.apps.web.api.resume_upload import MAX_PART_HEADER_BYTES, ResumeMultipartParser
from app.apps.web.main import ResumeAccessLogFilter
from app.common.util.resume_export_util import safe_excel_value, zip_entry_name
from app.core.config import Settings
from app.schemas.resume.parsing import ParseOutcome
from app.services.resume.service import ResumeService


class ResumeRuntimeTests(unittest.TestCase):
    def test_dispatch_refills_a_slot_while_nine_workers_are_still_running(self):
        engine = MagicMock()
        settings = Settings(_env_file=None)
        service = ResumeService(engine, settings, store=MagicMock())
        other_executor = ResumeService(engine, settings, store=MagicMock())
        tick_pool = ThreadPoolExecutor(max_workers=1)
        self.addCleanup(service.close)
        self.addCleanup(other_executor.close)
        self.addCleanup(tick_pool.shutdown)
        dispatch_lock = Lock()
        workers_lock = Lock()
        complete_one = Event()
        complete_all = Event()
        ten_running = Event()
        refill_started = Event()
        active_workers = set()
        database_running = set()
        refill_workers = set()
        worker_log_ids = {}
        log_id = ContextVar("test_dispatch_log_id", default=None)
        dispatch_context = copy_context()
        dispatch_context.run(log_id.set, 101)
        self.addCleanup(complete_one.set)
        self.addCleanup(complete_all.set)

        @contextmanager
        def lock_for_dispatch(_engine, _purpose):
            acquired = dispatch_lock.acquire(blocking=False)
            try:
                yield acquired
            finally:
                if acquired:
                    dispatch_lock.release()

        def running_outside_dispatch(exclude_task_ids):
            with workers_lock:
                return len(database_running.difference(exclude_task_ids))

        def claim(_resume_id, task_id, _owner, _lease_seconds):
            with workers_lock:
                database_running.add(task_id)
            return {"revision": 0}

        def finish(_record, task_id, _owner):
            with workers_lock:
                active_workers.add(task_id)
                worker_log_ids[task_id] = log_id.get()
                if task_id == 40:
                    refill_workers.update(active_workers)
                    refill_started.set()
                if len(active_workers) == 10:
                    ten_running.set()
            try:
                (complete_one if task_id == 30 else complete_all).wait()
                return True
            finally:
                with workers_lock:
                    active_workers.remove(task_id)
                    database_running.discard(task_id)

        pending = [{"resume_id": 20 + index, "id": 30 + index} for index in range(14)]

        def take_pending(capacity):
            candidates = pending[:capacity]
            del pending[:capacity]
            return candidates

        no_work = {"claimed": 0, "completed": 0, "failed_writebacks": 0}
        with (
            patch("app.services.resume.service.database_lock", new=lock_for_dispatch),
            patch("app.services.resume.service.ResumeDAO") as dao,
            patch.object(service.archive, "claim", side_effect=claim),
            patch.object(service, "_parse_one", side_effect=finish),
            patch.object(other_executor.archive, "claim") as other_claim,
        ):
            dao.return_value.running_task_count.side_effect = running_outside_dispatch
            dao.return_value.pending_tasks.side_effect = take_pending
            dispatch = tick_pool.submit(
                dispatch_context.run, service.dispatch_parse, 50, 360
            )
            self.assertTrue(ten_running.wait(5))
            with workers_lock:
                # Cancelling a row does not stop its running worker.
                database_running.remove(31)
            self.assertEqual(other_executor.dispatch_parse(10, 360), no_work)
            other_claim.assert_not_called()
            dao.return_value.pending_tasks.assert_called_once_with(10)

            complete_one.set()
            self.assertTrue(refill_started.wait(5))
            with workers_lock:
                self.assertEqual(refill_workers, set(range(31, 41)))
            dao.return_value.pending_tasks.assert_called_with(1)

            complete_all.set()
            self.assertEqual(
                dispatch.result(timeout=5),
                {"claimed": 14, "completed": 14, "failed_writebacks": 0},
            )
            self.assertEqual(worker_log_ids, dict.fromkeys(range(30, 44), 101))

    def test_dispatch_accounts_for_running_attempts_from_another_executor(self):
        engine = MagicMock()
        service = ResumeService(engine, Settings(_env_file=None), store=MagicMock())
        self.addCleanup(service.close)
        with (
            patch(
                "app.services.resume.service.database_lock",
                return_value=nullcontext(True),
            ),
            patch("app.services.resume.service.ResumeDAO") as dao,
            patch.object(service.archive, "claim") as claim,
        ):
            dao.return_value.running_task_count.return_value = 10
            self.assertEqual(
                service.dispatch_parse(10, 360),
                {"claimed": 0, "completed": 0, "failed_writebacks": 0},
            )
            dao.return_value.pending_tasks.assert_not_called()
            claim.assert_not_called()
            dao.return_value.running_task_count.return_value = 8
            dao.return_value.pending_tasks.return_value = []
            self.assertEqual(service.dispatch_parse(10, 360)["claimed"], 0)
            dao.return_value.pending_tasks.assert_called_once_with(2)

    def test_dispatch_picks_up_new_tasks_while_other_slots_are_idle(self):
        service = ResumeService(
            MagicMock(), Settings(_env_file=None), store=MagicMock()
        )
        tick_pool = ThreadPoolExecutor(max_workers=1)
        first_started = Event()
        second_started = Event()
        queued_later = Event()
        complete = Event()
        self.addCleanup(service.close)
        self.addCleanup(tick_pool.shutdown)
        self.addCleanup(complete.set)
        pending = [{"resume_id": 1, "id": 11}]

        def take_pending(_capacity):
            if pending:
                return [pending.pop()]
            if queued_later.is_set():
                queued_later.clear()
                return [{"resume_id": 2, "id": 12}]
            return []

        def finish(_record, task_id, _owner):
            (first_started if task_id == 11 else second_started).set()
            complete.wait()
            return True

        with (
            patch(
                "app.services.resume.service.database_lock",
                return_value=nullcontext(True),
            ),
            patch("app.services.resume.service.ResumeDAO") as dao,
            patch.object(service.archive, "claim", return_value={"revision": 0}),
            patch.object(service, "_parse_one", side_effect=finish),
        ):
            dao.return_value.running_task_count.return_value = 0
            dao.return_value.pending_tasks.side_effect = take_pending
            dispatch = tick_pool.submit(service.dispatch_parse, 10, 360)
            self.assertTrue(first_started.wait(5))
            queued_later.set()
            self.assertTrue(second_started.wait(5))
            complete.set()
            self.assertEqual(dispatch.result(timeout=5)["claimed"], 2)

    def test_scheduler_returns_promptly_and_reuses_the_running_dispatch(self):
        service = ResumeService(
            MagicMock(), Settings(_env_file=None), store=MagicMock()
        )
        tick_pool = ThreadPoolExecutor(max_workers=1)
        running = Event()
        complete = Event()
        summary_logged = Event()
        log_id = ContextVar("test_dispatch_log_id", default=None)
        first_trigger = copy_context()
        first_trigger.run(log_id.set, 101)
        second_trigger = copy_context()
        second_trigger.run(log_id.set, 102)
        steps = []
        worker_log_ids = []
        self.addCleanup(service.close)
        self.addCleanup(tick_pool.shutdown)
        self.addCleanup(complete.set)

        def run_dispatch(_limit, _lease_seconds):
            worker_log_ids.append(log_id.get())
            running.set()
            complete.wait()
            return {"claimed": 0, "completed": 0, "failed_writebacks": 0}

        def record_step(message, *values):
            steps.append((log_id.get(), message % values))
            if message.startswith("Resume parse dispatch claimed="):
                summary_logged.set()

        with (
            patch.object(service, "dispatch_parse", side_effect=run_dispatch) as run,
            patch("app.services.resume.service.log_job_step", side_effect=record_step),
        ):
            job = tick_pool.submit(
                first_trigger.run, service.schedule_parse_dispatch, 10, 360
            )
            self.assertEqual(job.result(timeout=5), {"started": 1})
            self.assertTrue(running.wait(5))
            self.assertEqual(
                second_trigger.run(service.schedule_parse_dispatch, 10, 360),
                {"started": 0},
            )
            run.assert_called_once_with(10, 360)
            complete.set()
            self.assertTrue(summary_logged.wait(5))
            self.assertEqual(worker_log_ids, [101])
            self.assertEqual(
                steps,
                [
                    (102, "Resume parse dispatch skipped reason=dispatch_already_running"),
                    (101, "Resume parse dispatch claimed=0 completed=0 failed_writebacks=0"),
                ],
            )

    def test_workbook_formula_and_unsafe_zip_path_are_encoded_as_data(self):
        for raw in ("=SUM(A1:A2)", "+1+1", "-1+1", " @A1"):
            with self.subTest(raw=raw):
                self.assertEqual(safe_excel_value(raw), "'" + raw)
        self.assertEqual(safe_excel_value("普通\x01经历"), "普通经历")
        self.assertNotEqual(
            zip_entry_name(1, "../x.pdf"), zip_entry_name(2, "../x.pdf")
        )
        self.assertEqual(zip_entry_name(1, "..\\another\\x.pdf"), "001-x.pdf")

    def test_access_log_omits_resume_query_but_preserves_operation(self):
        base = ("local", "GET", "/v1/resumes?q=13800000000", "1.1", 200)
        record = logging.LogRecord(
            "uvicorn.access", logging.INFO, "", 0, "%s %s %s %s %s", base, None
        )
        self.assertTrue(ResumeAccessLogFilter().filter(record))
        self.assertEqual(record.args[2], "/v1/resumes")
        self.assertEqual(record.args[-1], 200)

    def test_mapping_retry_reuses_committed_raw_without_reading_original(self):
        store = MagicMock()
        service = ResumeService(MagicMock(), Settings(_env_file=None), store=store)
        self.addCleanup(service.close)
        record = {
            "file_id": "old",
            "file_extension": "pdf",
            "structured_content": None,
            "reusable_raw_text": "保留的原文",
        }
        with patch.object(
            service.parser, "parse", return_value=ParseOutcome()
        ) as parse:
            service._parse_record(record, 3)
        parse.assert_called_once_with(record, 3, None)
        store.read.assert_not_called()

    def test_html_and_mhtml_retry_restore_experience_rows_from_the_original(self):
        store = MagicMock()
        settings = Settings(_env_file=None, resume_parser_cloud_enabled=True)
        service = ResumeService(MagicMock(), settings, store=store)
        self.addCleanup(service.close)
        markup = """<html><body><span class="resume-basic-new__name">林样例</span>
<div class="new-education-experiences__item">
  <span class="new-education-experiences__item-name">合成学院</span>
  <span class="new-education-experiences__item-time">2017-2021</span>
</div>
<div class="new-work-experiences__item">
  <span class="new-work-experiences__work-name">合成公司</span>
  <span class="new-work-experiences__work-time">2021-2023</span>
</div></body></html>"""
        mail = EmailMessage()
        mail.set_content(markup, subtype="html", charset="utf-8")
        cloud = '{"profile":{"basic":{"name":"林样例"}},"evidence":[{"field":"basic.name","quote":"林样例"}]}'
        for suffix, blob in (("html", markup.encode()), ("mht", mail.as_bytes())):
            with (
                self.subTest(suffix=suffix),
                patch.object(
                    service.parser.cloud, "mapping", return_value=(cloud, False)
                ),
            ):
                store.read.return_value = blob
                record = {
                    "id": 1,
                    "file_id": "original",
                    "structured_content": None,
                    "file_extension": suffix,
                    "sha256": sha256(blob).hexdigest(),
                }
                normal = service._parse_record(record, 1)
                self.assertIsNone(normal.failure_code)
                retry = service._parse_record(
                    record
                    | {
                        "reusable_raw_text": normal.raw_text,
                        "reusable_warnings": ["保留的提示"],
                    },
                    2,
                )
                self.assertEqual(retry.profile.education[0].school_name, "合成学院")
                self.assertEqual(retry.profile.work[0].company_name, "合成公司")
                self.assertEqual(retry.profile, normal.profile)
                self.assertEqual(retry.evidence, normal.evidence)
                self.assertEqual(retry.raw_text, normal.raw_text)
                self.assertIn("保留的提示", retry.warnings)

    def test_html_retry_keeps_cached_text_if_original_cannot_restore_it(self):
        store = MagicMock()
        service = ResumeService(MagicMock(), Settings(_env_file=None), store=store)
        self.addCleanup(service.close)
        blob = b'<html><div class="resume-basic-new__name">Other</div></html>'
        record = {
            "file_id": "old",
            "file_extension": "html",
            "structured_content": None,
            "reusable_raw_text": "姓名：林样例",
            "reusable_warnings": ["保留的提示"],
            "sha256": sha256(blob).hexdigest(),
        }
        for original in (FileNotFoundError(), OSError(), b"inconsistent", blob):
            with self.subTest(original=original):
                store.read.side_effect = (
                    original if isinstance(original, Exception) else None
                )
                store.read.return_value = original
                result = service._parse_record(record, 3)
                self.assertIsNone(result.failure_code)
                self.assertEqual(result.profile.basic.name, "林样例")
                self.assertEqual(result.raw_text, record["reusable_raw_text"])
                self.assertIn("保留的提示", result.warnings)


class ResumeMultipartTests(unittest.IsolatedAsyncioTestCase):
    async def test_unfinished_oversized_part_header_is_bounded(self):
        async def body():
            yield b'--example\r\nContent-Disposition: form-data; name="files"; filename="'
            yield b"x" * MAX_PART_HEADER_BYTES

        parser = ResumeMultipartParser(
            Headers({"content-type": "multipart/form-data; boundary=example"}), body()
        )
        with self.assertRaises(MultiPartException):
            await parser.parse()
