import io
import os
import unittest
from concurrent.futures import ThreadPoolExecutor
from datetime import timedelta
from hashlib import sha256
from threading import Barrier
from unittest.mock import Mock, patch
from uuid import uuid4

from fastapi.testclient import TestClient
from sqlalchemy import select, update
from starlette.datastructures import UploadFile

from app.apps.web.main import create_app
from app.common.constants.job_constants import (
    JOB_CLOUD_PARSER_VERSION,
    MAX_JOB_TEXT,
)
from app.common.enums.job_enums import (
    JobIngestMethod,
    JobParseStatus,
    JobQualityStatus,
    JobStatus,
)
from app.common.util.database_util import database_now
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job.archive import JobDAO
from app.exception.resume_errors import CloudError
from app.models.job import job, job_parse_snapshot
from app.services.job.document import JobDocument
from app.services.job.intake import JobIntake
from app.services.job.parsing import parse_job_document
from app.services.job.service import JobService
from app.services.job.worker import JobWorker


class MemoryStore:
    def __init__(self):
        self.objects = {}

    def put(self, key, stream, size):
        self.objects[key] = stream.read(size)

    def read(self, key, limit):
        if key not in self.objects:
            raise FileNotFoundError
        return self.objects[key][:limit]

    def delete(self, key):
        self.objects.pop(key, None)


@unittest.skipUnless(os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires isolated MySQL")
class JobImportTests(unittest.TestCase):
    def setUp(self):
        settings = Settings(
            database_url=os.environ["RESUME_WORKFLOW_TEST_URL"],
            recommendation_es_prefix=None,
            job_parser_cloud_enabled=False,
        )
        local = Settings().require_database_url()
        url = settings.require_database_url()
        self.assertIn(url.host, {"127.0.0.1", "localhost", "::1"})
        self.assertNotIn(url.database, {local.database, "xxl_job"})
        self.engine = database_engine(settings)
        self.addCleanup(self.engine.dispose)
        self.objects = MemoryStore()
        self.intake = JobIntake(self.engine, settings, self.objects)
        self.worker = JobWorker(self.intake)
        self.http = self.enterContext(
            TestClient(
                create_app(
                    job_service=JobService(self.engine, settings, intake=self.intake),
                )
            )
        )

    def cloud_worker(self):
        settings = self.intake.settings.model_copy(
            update={"job_parser_cloud_enabled": True}
        )
        intake = JobIntake(self.engine, settings, self.objects)
        provider = Mock()
        with patch("app.services.job.worker.JobCloud", return_value=provider):
            return JobWorker(intake), provider

    def test_shared_job_cancel_and_review_on_mysql(self):
        batch = self.intake.upload_batch(
            uuid4().hex,
            [
                UploadFile(
                    io.BytesIO(
                        "招聘岗位：现场协调员\n岗位职责：负责排班和交接。".encode()
                    ),
                    filename="协调员.txt",
                )
            ],
        )
        item = batch["items"][0]
        job_id, source_id, task_id = map(
            int, (item["job_id"], item["source_id"], item["id"])
        )
        base = f"/v1/parsing/records/job/{job_id}"
        self.assertEqual(self.worker.dispatch(1, 180, task_id=task_id)["succeeded"], 1)
        with patch.object(JobDAO, "source_attempts", side_effect=AssertionError):
            originals = self.http.get(base + "/history", params={"view": "sources"})
        self.assertEqual(originals.status_code, 200, originals.text)
        [original] = originals.json()["data"]
        self.assertEqual(original["id"], str(source_id))
        self.assertIn("现场协调员", original["jdText"])
        self.assertEqual(original["attempts"], [])
        [history] = self.http.get(base + "/history").json()["data"]
        self.assertTrue(history["attempts"][0]["snapshot"]["parsedJson"])
        with self.engine.begin() as connection:
            dao = JobDAO(connection)
            head = dao.get(job_id, lock=True)
            self.assertEqual(head.parse_snapshot_id, task_id)
            dao.save_current(
                job_id, head.change_token, "test", fields={"title": "人工修正标题"}
            )
        retry_id = int(self.intake.retry(job_id, source_id)["task_id"])
        self.assertEqual(self.worker.dispatch(1, 180, task_id=retry_id)["succeeded"], 1)
        with self.engine.connect() as connection:
            self.assertEqual(JobDAO(connection).get(job_id).title, "人工修正标题")
        review = self.http.get(base + "/reparse-review")
        self.assertEqual(review.status_code, 200, review.text)
        data = review.json()["data"]
        self.assertEqual(data["taskId"], str(retry_id))
        self.assertIn("title", [change["field"] for change in data["changes"]])
        applied = self.http.post(
            base + "/reparse-review",
            json={
                "taskId": str(retry_id),
                "expectedEditToken": data["editToken"],
                "decision": "apply",
            },
        )
        self.assertEqual(applied.status_code, 200, applied.text)
        with self.engine.connect() as connection:
            self.assertEqual(JobDAO(connection).get(job_id).parse_snapshot_id, retry_id)
        self.assertEqual(self.http.get(base + "/reparse-review").status_code, 404)
        next_id = int(self.intake.retry(job_id, source_id)["task_id"])
        for _ in range(2):
            cancel = self.http.post(base + "/cancel", json={"taskId": str(next_id)})
            self.assertEqual(cancel.status_code, 200, cancel.text)
        self.assertEqual(self.worker.dispatch(1, 180, task_id=next_id)["claimed"], 0)
        running_id = int(self.intake.retry(job_id, source_id)["task_id"])
        claimed = self.worker._claim("late-worker", 180, None, running_id)
        self.assertIsNotNone(claimed)
        response = self.http.post(base + "/cancel", json={"taskId": str(running_id)})
        self.assertEqual(response.status_code, 200, response.text)
        self.assertEqual(self.worker._parse(claimed, "late-worker"), "deferred")
        with self.engine.connect() as connection:
            row = JobDAO(connection).latest_source_attempt(job_id, source_id)
            self.assertEqual(row.status, JobParseStatus.CANCELLED)
            self.assertEqual(JobDAO(connection).get(job_id).parse_snapshot_id, retry_id)

    def test_model_runs_after_text_checkpoint_and_manual_retry_reuses_it(self):
        worker, provider = self.cloud_worker()
        original = "招聘岗位：现场协调员\n试岗两天，转正后底薪按月发放。"
        batch = worker.intake.upload_batch(
            uuid4().hex,
            [UploadFile(io.BytesIO(original.encode()), filename="协调员.txt")],
        )
        item = batch["items"][0]
        task_id, source_id = int(item["id"]), int(item["source_id"])

        def unavailable(*_args):
            with self.engine.connect() as connection:
                dao = JobDAO(connection)
                source = dao.read_source(source_id)
                self.assertEqual(source.jd_text, original)
                self.assertIs(source.structured_content["extraction_complete"], True)
                head = dao.get(int(item["job_id"]))
                self.assertEqual(head.current_input_id, source_id)
                self.assertEqual(head.jd_text, original)
                self.assertEqual(head.file_name, "协调员.txt")
            raise CloudError("CLOUD_BUSY", transient=True)

        provider.mapping.side_effect = unavailable
        outcome = worker.dispatch(1, 180, task_id=task_id)
        self.assertEqual(outcome["failed"], 1)
        with self.engine.connect() as connection:
            failed = connection.execute(
                select(job_parse_snapshot).where(job_parse_snapshot.c.id == task_id)
            ).one()
            self.assertEqual(failed.failure_code, "CLOUD_BUSY")
            self.assertEqual(failed.raw_text, original)
            self.assertEqual(failed.input_text, original)
            self.assertEqual(failed.parser_version, JOB_CLOUD_PARSER_VERSION)
            self.assertIsNone(JobDAO(connection).snapshot(task_id))

        with self.engine.begin() as connection:
            retry_id = JobDAO(connection).retry_parse(
                source_id, worker.intake.parser_version, worker.intake.actor
            )
        provider.mapping.side_effect = None
        provider.mapping.return_value = (
            '{"candidates":[{"field":"title","segment":1,"quote":"现场协调员","value":"现场协调员"}]}',
            False,
        )
        with patch.object(worker.intake, "read_original", side_effect=AssertionError):
            self.assertEqual(worker.dispatch(1, 180, task_id=retry_id)["succeeded"], 1)
        with self.engine.connect() as connection:
            snapshot = JobDAO(connection).snapshot(retry_id)
            self.assertEqual(snapshot.raw_text, original)
            self.assertEqual(
                snapshot.parsed_json["mapping"]["version"], JOB_CLOUD_PARSER_VERSION
            )

    def test_partial_extraction_survives_a_failure_then_upgrades_on_retry(self):
        worker, provider = self.cloud_worker()
        batch = worker.intake.upload_batch(
            uuid4().hex,
            [UploadFile(io.BytesIO(b"pdf fixture"), filename="协调员.pdf")],
        )
        item = batch["items"][0]
        task_id, source_id = int(item["id"]), int(item["source_id"])
        partial = JobDocument(
            "职位名称：协调员", pages=((1, 1, 1),), extraction_complete=False
        )
        improved = JobDocument(
            "首页：职位名称：协调员\n第二页：岗位职责",
            pages=((1, 1, 1), (2, 2, 2)),
            extraction_complete=False,
        )
        complete = JobDocument("职位名称：协调员\n岗位职责：交接与排班")

        def stop_after(checkpoint):
            def incomplete(*_args, on_incomplete):
                self.assertTrue(on_incomplete(checkpoint))
                raise CloudError("CLOUD_BUSY", transient=True)

            return incomplete

        with patch(
            "app.services.job.worker.extract_job_document",
            side_effect=stop_after(partial),
        ):
            self.assertEqual(worker.dispatch(1, 180, task_id=task_id)["failed"], 1)
        provider.mapping.assert_not_called()
        with self.engine.begin() as connection:
            dao = JobDAO(connection)
            source = dao.read_source(source_id)
            self.assertEqual(source.jd_text, partial.raw_text)
            self.assertIs(source.structured_content["extraction_complete"], False)
            retry_id = dao.retry_parse(
                source_id, worker.intake.parser_version, worker.intake.actor
            )

        with patch(
            "app.services.job.worker.extract_job_document",
            side_effect=stop_after(improved),
        ):
            self.assertEqual(worker.dispatch(1, 180, task_id=retry_id)["failed"], 1)
        provider.mapping.assert_not_called()
        with self.engine.begin() as connection:
            dao = JobDAO(connection)
            source = dao.read_source(source_id)
            self.assertEqual(source.jd_text, improved.raw_text)
            self.assertIs(source.structured_content["extraction_complete"], False)
            retry_id = dao.retry_parse(
                source_id, worker.intake.parser_version, worker.intake.actor
            )

        provider.mapping.return_value = (
            '{"candidates":[{"field":"title","segment":1,"quote":"协调员","value":"协调员"}]}',
            False,
        )
        with patch(
            "app.services.job.worker.extract_job_document", return_value=complete
        ):
            self.assertEqual(worker.dispatch(1, 180, task_id=retry_id)["succeeded"], 1)
        with self.engine.connect() as connection:
            source = JobDAO(connection).read_source(source_id)
            self.assertEqual(source.jd_text, complete.raw_text)
            self.assertIs(source.structured_content["extraction_complete"], True)

    def test_multipart_split_replay_review_and_original(self):
        tabular = "职位名称,公司,工作城市,需求人数\n交付经理,测试企业,上海,2\n质量工程师,测试企业,苏州,3".encode()
        jd = "职位名称：后端工程师\n工作年限：3-5年\n薪资：15K–20K/月\n学历：本科".encode()
        key = uuid4().hex

        def upload(text):
            return self.http.post(
                "/v1/files/uploads/job",
                data={"batchKey": key},
                files=[
                    ("files", ("职位.csv", tabular, "text/csv")),
                    ("files", ("JD.txt", text, "text/plain")),
                ],
            )

        first = upload(jd)
        self.assertIn(first.status_code, (200, 201, 202), first.text)
        batch_id = first.json()["data"]["id"]
        receipt = self.http.get(f"/v1/parsing/batches/job/{batch_id}").json()["data"]
        self.assertEqual(receipt["counts"]["succeeded"], 3)
        self.assertEqual(len(self.objects.objects), 2)
        ids = {row["jobId"] for row in receipt["items"]}
        self.assertEqual(len(ids), 3)
        self.assertTrue(all(row["snapshotId"] == row["id"] for row in receipt["items"]))
        with self.engine.connect() as connection:
            dao = JobDAO(connection)
            rows = {
                result["profile"]["title"]: result["profile"]
                for row in receipt["items"]
                if (result := dao.read_current_fact(int(row["jobId"])))
            }
        self.assertEqual(rows["交付经理"]["planned_headcount"], 2)
        self.assertEqual(rows["质量工程师"]["planned_headcount"], 3)
        self.assertEqual(rows["后端工程师"]["salary_min"], 15000)
        self.assertEqual(rows["后端工程师"]["salary_max"], 20000)
        item = receipt["items"][0]
        original = self.http.get(
            f"/v1/files/originals/job/{item['jobId']}?sourceId={item['sourceId']}"
        )
        self.assertEqual(original.content, tabular)
        self.assertIn("attachment", original.headers["content-disposition"])
        self.assertEqual(original.headers["cache-control"], "no-store")

        replay = upload(jd)
        self.assertEqual(replay.json()["data"]["id"], batch_id)
        self.assertEqual({row["jobId"] for row in replay.json()["data"]["items"]}, ids)
        self.assertEqual(len(self.objects.objects), 2)
        self.assertEqual(upload(jd + b"x").status_code, 409)
        self.assertEqual(len(self.objects.objects), 2)

    def test_expired_lease_preserves_history_and_requeues_once(self):
        file = UploadFile(
            io.BytesIO("职位名称：平台工程师".encode()), filename="平台.txt"
        )
        receipt = self.intake.upload_batch(uuid4().hex, [file])
        row = receipt["items"][0]
        original_task = int(row["id"])
        batch_id = int(receipt["id"])
        with self.engine.begin() as connection:
            now = database_now(connection)
            dao = JobDAO(connection)
            self.assertTrue(
                dao.claim_task(
                    original_task,
                    "timed-out",
                    now - timedelta(minutes=3),
                    now - timedelta(seconds=1),
                )
            )
        self.assertEqual(self.worker.recover(10, 3), {"expired": 1, "retried": 1})
        self.assertEqual(self.worker.recover(10, 3), {"expired": 0, "retried": 0})
        self.assertEqual(
            self.worker.dispatch(10, 180, batch_id=batch_id)["succeeded"], 1
        )
        current = self.intake.batch(batch_id)["items"][0]
        self.assertEqual(current["attempt_no"], 2)
        self.assertEqual(current["status"], JobParseStatus.SUCCEEDED)
        self.assertEqual(current["snapshot_id"], current["id"])
        with self.engine.connect() as connection:
            tasks = JobDAO(connection).batch_tasks(batch_id)
            self.assertEqual(
                [t.status for t in tasks],
                [JobParseStatus.FAILED, JobParseStatus.SUCCEEDED],
            )
            self.assertIsNone(
                connection.scalar(
                    select(job.c.confirmed_at).where(job.c.id == int(row["job_id"]))
                )
            )
            self.assertIsNone(JobDAO(connection).snapshot(original_task))

    def test_bad_document_exposes_failed_attempt_and_can_retry(self):
        receipt = self.intake.upload_batch(
            uuid4().hex,
            [
                UploadFile(io.BytesIO(b"not a readable PDF"), filename="corrupt.pdf"),
            ],
        )
        batch_id = int(receipt["id"])
        self.assertEqual(self.worker.dispatch(1, 180, batch_id=batch_id)["failed"], 1)
        item = self.intake.batch(batch_id)["items"][0]
        self.assertEqual(item["status"], JobParseStatus.FAILED)
        self.assertTrue(item["failure_code"])
        retry = self.intake.retry(int(item["job_id"]), int(item["source_id"]))
        self.assertEqual(retry["batch_id"], str(batch_id))
        self.assertEqual(self.intake.batch(batch_id)["items"][0]["attempt_no"], 2)
        self.assertEqual(
            self.worker.dispatch(1, 180, task_id=int(retry["task_id"]))["failed"], 1
        )

    def test_pasted_text_is_durable_verbatim_while_pending_and_idempotent(self):
        raw = "   职位名称： 数据工程师\r\n\r\n工作职责： 清理数据\n   "
        payload = {"requestKey": uuid4().hex, "text": raw}
        with patch.object(self.intake, "kick"):
            first = self.http.post("/v1/jobs/paste", json=payload)
            self.assertEqual(first.status_code, 202, first.text)
            receipt = first.json()["data"]
            self.assertEqual(set(receipt), {"jobId", "sourceId", "taskId", "batchId"})
            self.assertEqual(
                self.intake.batch(int(receipt["batchId"]))["items"][0]["id"],
                receipt["taskId"],
            )
            same = self.http.post("/v1/jobs/paste", json=payload)
            self.assertEqual(same.json()["data"], receipt)
            different = self.http.post(
                "/v1/jobs/paste", json={**payload, "text": raw.strip()}
            )
            self.assertEqual(different.status_code, 409)
            blank = self.http.post(
                "/v1/jobs/paste", json={"requestKey": uuid4().hex, "text": " \n"}
            )
            self.assertEqual(blank.status_code, 422)

        url = f"/v1/jobs/{receipt['jobId']}"
        [pending] = self.http.get(
            url.replace("/v1/jobs/", "/v1/parsing/records/job/") + "/history"
        ).json()["data"]
        self.assertEqual(pending["jdText"], raw)
        self.assertEqual(
            self.http.get(url).json()["data"]["job"]["status"], JobStatus.PENDING
        )
        self.assertEqual(pending["attempts"][0]["status"], JobParseStatus.PENDING)
        self.assertIsNone(pending["attempts"][0]["snapshot"])
        self.assertEqual(self.http.get(pending["originalUrl"]).content, raw.encode())
        self.assertEqual(
            self.worker.dispatch(1, 180, task_id=int(receipt["taskId"]))["succeeded"],
            1,
        )
        finished = self.http.get(url).json()["data"]
        self.assertEqual(finished["job"]["status"], JobStatus.DRAFT)
        self.assertEqual(finished["profile"]["title"], "数据工程师")
        [completed] = self.http.get(
            url.replace("/v1/jobs/", "/v1/parsing/records/job/") + "/history"
        ).json()["data"]
        self.assertEqual(completed["attempts"][0]["snapshot"]["rawText"], raw)

    def test_blocked_paste_keeps_original_text(self):
        raw = "只包含主要工作和职责。 "
        response = self.http.post(
            "/v1/jobs/paste", json={"requestKey": uuid4().hex, "text": raw}
        )
        job_id = response.json()["data"]["jobId"]
        [source] = self.http.get(f"/v1/parsing/records/job/{job_id}/history").json()[
            "data"
        ]
        self.assertEqual(source["jdText"], raw)
        self.assertEqual(
            source["attempts"][0]["snapshot"]["qualityStatus"], JobQualityStatus.BLOCKED
        )
        self.assertIsNone(self.http.get(f"/v1/jobs/{job_id}").json()["data"]["profile"])

    def test_import_initializes_explicit_gap_and_retry_preserves_live_edits(self):
        raw = "职位名称：仓储协调员\n招聘人数：20 人\n当前缺口：12 人\n缺口变更备注：首次登记"
        response = self.http.post(
            "/v1/jobs/paste", json={"requestKey": uuid4().hex, "text": raw}
        )
        self.assertEqual(response.status_code, 202)
        receipt = response.json()["data"]
        url = f"/v1/jobs/{receipt['jobId']}"
        first = self.http.get(url).json()["data"]
        self.assertEqual(first["profile"]["plannedHeadcount"], 20)
        self.assertEqual(first["job"]["openHeadcount"], 12)
        self.assertEqual(first["job"]["headcountChangeNote"], "首次登记")
        edit = self.http.put(
            f"{url}/facts",
            json={
                "editToken": first["job"]["editToken"],
                "recruiting": {
                    "status": 1,
                    "openHeadcount": 4,
                    "headcountChangeNote": "已核对缺口",
                },
            },
        )
        self.assertEqual(edit.status_code, 200, edit.text)
        retry = self.http.post(
            f"/v1/parsing/records/{receipt['jobId']}/retry",
            json={"purpose": "job", "sourceId": receipt["sourceId"]},
        )
        self.assertEqual(retry.status_code, 202, retry.text)
        after_retry = self.http.get(url).json()["data"]["job"]
        self.assertEqual(after_retry["openHeadcount"], 4)
        self.assertEqual(after_retry["headcountChangeNote"], "已核对缺口")

    def test_an_inflight_parse_preserves_newer_current_manual_facts(self):
        raw = "岗位名称：维修协调员\n岗位职责：统筹维修计划。"
        receipt = self.http.post(
            "/v1/jobs/paste", json={"requestKey": uuid4().hex, "text": raw}
        ).json()["data"]
        job_id, source_id = receipt["jobId"], receipt["sourceId"]
        url = f"/v1/jobs/{job_id}"
        originals = self.http.get(url).json()["data"]
        retry = self.intake.retry(int(job_id), int(source_id))
        owner = "fenced-worker"
        attempt = self.worker._claim(owner, 180, None, int(retry["task_id"]))
        self.assertIsNotNone(attempt)
        running = self.http.get(url).json()["data"]["job"]
        self.assertEqual(running["status"], JobStatus.PARSING)
        self.assertGreater(running["editToken"], originals["job"]["editToken"])
        changed = self.http.put(
            f"{url}/facts",
            json={
                "editToken": running["editToken"],
                "profile": {"title": "人工核对后的岗位名"},
            },
        )
        self.assertEqual(changed.status_code, 200, changed.text)
        self.assertEqual(self.worker._parse(attempt, owner), "succeeded")
        current = self.http.get(url).json()["data"]
        self.assertEqual(current["profile"]["title"], "人工核对后的岗位名")
        self.assertEqual(
            current["profile"]["parseSnapshotId"],
            originals["profile"]["parseSnapshotId"],
        )
        [source] = self.http.get(
            url.replace("/v1/jobs/", "/v1/parsing/records/job/") + "/history"
        ).json()["data"]
        self.assertEqual(source["jdText"], raw)
        self.assertEqual(source["attempts"][0]["snapshot"]["id"], retry["task_id"])

    def test_historical_originals_remain_viewable_without_switching_sources(self):
        raw = "岗位名称：网络工程师\n岗位职责：维护办公网络。"
        key = uuid4().hex
        first = self.http.post(
            "/v1/jobs/paste", json={"requestKey": key, "text": raw}
        ).json()["data"]
        second_raw = "岗位名称：实施工程师\n岗位职责：交付办公网络。"
        with self.engine.begin() as conn:
            second = JobDAO(conn).ingest(
                "text-paste",
                key,
                "2",
                sha256(second_raw.encode()).hexdigest(),
                JobIngestMethod.MANUAL,
                self.intake.parser_version,
                self.intake.actor,
                jd_text=second_raw,
            )
        job_id = first["jobId"]
        url = f"/v1/jobs/{job_id}"
        current = self.http.get(url).json()["data"]
        originals = self.http.get(
            f"/v1/parsing/records/job/{job_id}/history", params={"view": "sources"}
        )
        self.assertEqual(originals.status_code, 200, originals.text)
        self.assertEqual(
            {row["jdText"] for row in originals.json()["data"]}, {raw, second_raw}
        )
        original = self.http.get(
            f"/v1/files/originals/job/{job_id}", params={"sourceId": first["sourceId"]}
        )
        self.assertEqual(original.content, raw.encode())
        retired = self.http.post(
            f"{url}/sources/{second['source_id']}/select",
            json={"editToken": current["job"]["editToken"]},
        )
        self.assertEqual(retired.status_code, 404, retired.text)
        self.assertEqual(
            self.http.get(url).json()["data"]["selectedSourceId"],
            current["selectedSourceId"],
        )

    def test_file_text_is_visible_before_fault_and_retry_uses_checkpoint(self):
        raw = "职位名称：检测工程师\n职责：记录原件"
        receipt = self.intake.upload_batch(
            uuid4().hex, [UploadFile(io.BytesIO(raw.encode()), filename="检测.txt")]
        )
        original = receipt["items"][0]
        path = f"/v1/parsing/records/job/{original['job_id']}/history"
        observed = []

        def faulty_structuring(_document):
            [checkpoint] = self.http.get(path).json()["data"]
            observed.append(checkpoint)
            raise RuntimeError("synthetic structuring failure")

        with (
            patch(
                "app.services.job.worker.parse_job_document",
                side_effect=faulty_structuring,
            ),
            self.assertLogs("app.services.job.worker", level="ERROR"),
        ):
            result = self.worker.dispatch(1, 180, task_id=int(original["id"]))
        self.assertEqual(result["failed"], 1)
        [checkpoint] = observed
        self.assertEqual(checkpoint["jdText"], raw)
        self.assertIsNone(checkpoint["attempts"][0]["snapshot"])
        [failed] = self.http.get(path).json()["data"]
        self.assertEqual(failed["jdText"], raw)
        self.assertEqual(failed["attempts"][0]["failureCode"], "STRUCTURE_FAILED")
        self.assertIsNone(failed["attempts"][0]["snapshot"])
        self.assertEqual(self.http.get(failed["originalUrl"]).content, raw.encode())

        # Reformatting can succeed from the saved extraction even if the file is offline.
        self.objects.objects.clear()
        retry = self.http.post(
            f"/v1/parsing/records/{original['job_id']}/retry",
            json={"purpose": "job", "sourceId": str(original["source_id"])},
        )
        self.assertEqual(retry.status_code, 202, retry.text)
        [recovered] = self.http.get(path).json()["data"]
        self.assertEqual(recovered["jdText"], raw)
        self.assertEqual(
            [attempt["status"] for attempt in recovered["attempts"]],
            [JobParseStatus.SUCCEEDED, JobParseStatus.FAILED],
        )
        self.assertEqual(recovered["attempts"][0]["snapshot"]["rawText"], raw)

    def test_file_checkpoint_survives_a_lease_expiring_during_structuring(self):
        raw = "职位名称：文字编辑"
        receipt = self.intake.upload_batch(
            uuid4().hex, [UploadFile(io.BytesIO(raw.encode()), filename="租约.txt")]
        )
        original = receipt["items"][0]
        task_id = int(original["id"])

        def expire_while_mapping(document):
            with self.engine.begin() as conn:
                conn.execute(
                    update(job_parse_snapshot)
                    .where(job_parse_snapshot.c.id == task_id)
                    .values(lease_expire_at=database_now(conn) - timedelta(seconds=1))
                )
            return parse_job_document(document)

        with patch(
            "app.services.job.worker.parse_job_document",
            side_effect=expire_while_mapping,
        ):
            result = self.worker.dispatch(1, 180, task_id=task_id)
        self.assertEqual(result["deferred"], 1)
        path = f"/v1/parsing/records/job/{original['job_id']}/history"
        [source] = self.http.get(path).json()["data"]
        self.assertEqual(source["jdText"], raw)
        self.assertIsNone(source["attempts"][0]["snapshot"])
        self.assertEqual(self.worker.recover(10, 3), {"expired": 1, "retried": 1})
        self.objects.objects.clear()
        self.assertEqual(
            self.worker.dispatch(1, 180, batch_id=int(receipt["id"]))["succeeded"], 1
        )

    def test_long_file_preserves_full_checkpoint_and_original_download(self):
        first_lines = "职位名称：出版编辑\n职责：维护资料"
        tail = "预计到岗日期：2026-12-25"
        raw = f"{first_lines}\n{'补' * MAX_JOB_TEXT}\n{tail}"
        original = raw.encode("utf-8")
        response = self.http.post(
            "/v1/files/uploads/job",
            data={"batchKey": uuid4().hex},
            files=[("files", ("长正文.txt", original, "text/plain"))],
        )
        self.assertEqual(response.status_code, 202, response.text)
        job_id = response.json()["data"]["items"][0]["jobId"]
        [source] = self.http.get(f"/v1/parsing/records/job/{job_id}/history").json()[
            "data"
        ]
        self.assertEqual(source["jdText"], raw)
        self.assertTrue(source["jdText"].endswith(tail))
        self.assertEqual(self.http.get(source["originalUrl"]).content, original)
        snapshot = source["attempts"][0]["snapshot"]
        self.assertEqual(snapshot["rawText"], first_lines)
        self.assertNotIn("expected_start_date", snapshot["parsedJson"]["profile"])
        self.assertIn(
            "STRUCTURE_TEXT_LIMIT",
            {finding["code"] for finding in snapshot["qualityFindings"]},
        )

    def test_concurrent_dispatch_does_not_lose_file_rows(self):
        data = "职位名称,需求人数\n" + "\n".join(
            f"并发导入测试 {i},2" for i in range(48)
        )
        receipt = self.intake.upload_batch(
            uuid4().hex,
            [UploadFile(io.BytesIO(data.encode()), filename="并发职位.csv")],
        )
        batch_id = int(receipt["id"])
        start = Barrier(2, timeout=10)

        def dispatch():
            start.wait()
            return JobWorker(self.intake).dispatch(48, 180, batch_id=batch_id)

        with ThreadPoolExecutor(max_workers=2) as workers:
            results = [workers.submit(dispatch) for _ in range(2)]
            counters = [future.result(timeout=30) for future in results]
        self.assertEqual(sum(result["succeeded"] for result in counters), 48)
        self.assertFalse(
            any(result["deferred"] or result["failed"] for result in counters)
        )
        complete = self.intake.batch(batch_id)
        self.assertEqual(complete["counts"]["succeeded"], 48)
        self.assertTrue(
            all(row["snapshot_id"] == row["id"] for row in complete["items"])
        )

    def test_concurrent_retry_of_same_import_request_reuses_source_group(self):
        content = "职位名称,需求人数\n网络工程师,2\n平台分析师,3".encode()
        key = uuid4().hex
        start = Barrier(2, timeout=10)

        def upload(batch_key):
            start.wait()
            files = [UploadFile(io.BytesIO(content), filename="并发重放.csv")]
            return self.intake.upload_batch(batch_key, files)

        with ThreadPoolExecutor(max_workers=2) as workers:
            concurrent = (
                workers.submit(upload, key),
                workers.submit(upload, key + " "),
            )
            receipts = [future.result(timeout=30) for future in concurrent]
        self.assertEqual(receipts[0], receipts[1])
        self.assertEqual(len(self.objects.objects), 1)
        receipt = receipts[0]
        with self.engine.connect() as connection:
            dao = JobDAO(connection)
            batch = dao.import_batch_by_key(key)
            self.assertEqual(str(batch.id), receipt["id"])
            items = dao.batch_tasks(batch.id)
            self.assertEqual(
                {str(item.id) for item in items},
                {item["id"] for item in receipt["items"]},
            )
            self.assertTrue(all(item.parse_task_id == batch.id for item in items))
        history = self.http.get("/v1/parsing/batches/job").json()["data"]["list"]
        self.assertEqual(sum(row["id"] == receipt["id"] for row in history), 1)
