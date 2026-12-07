import os
import unittest
from concurrent.futures import ThreadPoolExecutor
from datetime import date, time, timedelta
from decimal import Decimal
from hashlib import sha256
from threading import Barrier
from uuid import uuid4

from sqlalchemy import delete, select, update

from app.common.enums.job_enums import (
    JobIngestMethod,
    JobParseStatus,
    JobQualityStatus,
    JobStatus,
)
from app.common.util.database_util import database_now
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job import JobDAO
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job import (
    JOB_ARCHIVE_FIELD_TABLES,
    job,
    job_basic,
    job_compensation,
    job_duty,
    job_employment_plan,
    job_interview,
    job_interview_round,
    job_onboarding,
    job_parse_snapshot,
    job_parse_task,
    job_qualification,
    job_recruiting,
    job_work_address,
)
from app.models.job_portrait import job_profile


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires an isolated migrated MySQL schema"
)
class JobDAOMySQLTests(unittest.TestCase):
    actor = "job-dao-test"

    def setUp(self):
        settings = Settings(database_url=os.environ["RESUME_WORKFLOW_TEST_URL"])
        url = settings.require_database_url()
        self.assertIn(url.host, {"127.0.0.1", "localhost", "::1"})
        local = Settings()
        if local.database_url is not None:
            self.assertNotEqual(url.database, local.require_database_url().database)
        engine = database_engine(settings)
        self.addCleanup(engine.dispose)
        self.connection = self.enterContext(engine.connect())
        transaction = self.connection.begin()
        self.addCleanup(transaction.rollback)
        self.dao = JobDAO(self.connection)
        self.source_key = uuid4().hex

    def ingest(self, sequence, *, jd_text=None, source_key=None, batch_id=None):
        jd_text = jd_text or f"职位来源版本 {sequence}"
        return self.dao.ingest(
            "dao-integration",
            source_key or self.source_key,
            f"revision-{sequence}",
            sha256(jd_text.encode()).hexdigest(),
            1,
            "test-parser-v1",
            self.actor,
            batch_id=batch_id,
            source_sequence=sequence,
            jd_text=jd_text,
        )

    def finish_parse(
        self, task_id, *, now=None, quality=JobQualityStatus.PASSED, findings=None
    ):
        now = now or database_now(self.connection)
        self.assertTrue(
            self.dao.claim_task(task_id, "worker", now, now + timedelta(minutes=1))
        )
        self.assertTrue(
            self.dao.finish_task(
                task_id,
                "worker",
                now + timedelta(seconds=1),
                parsed_json={"title": "质量工程师"},
                quality_status=quality,
                quality_findings=findings,
            )
        )
        return self.dao.snapshot(task_id)["id"]

    def test_replay_preserves_source_and_expired_lease_cannot_write_snapshot(self):
        batch_key = uuid4().hex
        batch_id = self.dao.create_import_batch(
            batch_key,
            database_now(self.connection),
            self.actor,
            label="一批职位",
        )
        original = self.ingest(1, batch_id=batch_id)
        replay = self.ingest(1)
        for key in ("job_id", "source_id", "task_id", "batch_id"):
            self.assertEqual(replay[key], original[key])
        with self.assertRaises(BusinessError) as conflict:
            self.ingest(1, jd_text="旧版本号下的新内容")
        self.assertEqual(conflict.exception.code, ErrorCode.VERSION_CONFLICT)
        source = self.dao.read_source(original["source_id"])
        self.assertEqual(self.dao.batch_for_snapshot(original["task_id"]), batch_id)
        self.assertEqual(self.dao.import_batch_by_key(batch_key).label, "一批职位")
        self.assertEqual(source.jd_text, "职位来源版本 1")
        self.assertEqual(source.sha256, sha256(source.jd_text.encode()).hexdigest())
        other_tenant = JobDAO(self.connection, tenant_id=1)
        self.assertIsNone(other_tenant.read_source(source.id))
        self.assertEqual(self.dao.batch_status(batch_id), {JobParseStatus.PENDING: 1})

        task_id = original["task_id"]
        start = database_now(self.connection)
        expires = start + timedelta(minutes=1)
        self.assertTrue(self.dao.claim_task(task_id, "expired-worker", start, expires))
        self.assertFalse(self.dao.claim_task(task_id, "another-worker", start, expires))
        for worker, finished in (
            ("another-worker", start),
            ("expired-worker", expires),
        ):
            with self.subTest(worker=worker):
                self.assertFalse(
                    self.dao.finish_task(
                        task_id,
                        worker,
                        finished,
                        parsed_json={"title": "过期写入"},
                        quality_status=JobQualityStatus.PASSED,
                    )
                )
        self.assertIsNone(self.dao.snapshot(task_id))

        self.assertTrue(self.dao.expire_task(task_id, expires, self.actor))
        retry_id = self.dao.retry_parse(
            original["source_id"], "test-parser-v2", self.actor
        )
        self.assertNotEqual(retry_id, task_id)
        self.finish_parse(retry_id, now=expires)
        self.assertFalse(
            self.dao.finish_task(
                retry_id,
                "worker",
                expires + timedelta(seconds=1),
                parsed_json={"title": "重复写入"},
                quality_status=JobQualityStatus.PASSED,
            )
        )
        self.assertEqual(
            self.dao.snapshot(retry_id)["parsed_json"], {"title": "质量工程师"}
        )
        self.assertEqual(
            self.dao.batch_status(batch_id),
            {JobParseStatus.SUCCEEDED: 1},
        )
        page = self.dao.batch_tasks(batch_id, limit=1)
        self.assertEqual([(row.id, row.attempt_no) for row in page], [(task_id, 1)])
        page = self.dao.batch_tasks(batch_id, after_id=task_id)
        self.assertEqual([(row.id, row.attempt_no) for row in page], [(retry_id, 2)])

    def test_current_archive_preserves_chapter_integrity_and_recruiting(self):
        first = self.ingest(1)
        job_id = first["job_id"]
        findings = [{"field": "salary_period", "message": "原件未填写计薪周期"}]
        snapshot_id = self.finish_parse(
            first["task_id"], quality=JobQualityStatus.REVIEW, findings=findings
        )
        another_job = self.ingest(1, source_key=uuid4().hex)
        with self.assertRaises(BusinessError) as wrong_owner:
            self.dao.materialize_current(
                another_job["job_id"],
                snapshot_id,
                self.actor,
                fields={"title": "跨职位"},
            )
        self.assertEqual(wrong_owner.exception.code, ErrorCode.VERSION_CONFLICT)

        self.dao.materialize_current(
            job_id,
            snapshot_id,
            self.actor,
            fields={
                "title": "初版职位",
                "company_name": "测试企业",
                "work_city": "测试城市",
                "responsibilities": "维护职位档案",
                "salary_min": Decimal("12345.67"),
                "education_level_min": 3,
                "work_years_min": Decimal("2.5"),
                "expected_start_date": date(2027, 2, 1),
            },
            details={
                "job_work_schedule": [{"start_time": time(9, 15)}],
                "job_interview_round": [
                    {"round_no": 1, "mode": 1},
                    {"round_no": 2, "mode": 2},
                ],
                "job_onboarding": [{"need_offer": 1, "materials": "初始入职材料"}],
                "job_recruiting_contact": [
                    {"sort_order": 1, "interview_round_no": 2, "name": "招聘测试联系"}
                ],
            },
        )
        head = self.dao.get(job_id)
        self.assertEqual(
            (head.title, head.company_name, head.work_city),
            ("初版职位", "测试企业", "测试城市"),
        )
        self.assertEqual(
            (head.facts_token, head.parse_snapshot_id, head.salary_min),
            (1, snapshot_id, Decimal("12345.67")),
        )
        self.assertFalse(JOB_ARCHIVE_FIELD_TABLES.keys() & job.c.keys())
        for table, field, value in (
            (job_basic, "title", "初版职位"),
            (job_compensation, "salary_min", Decimal("12345.67")),
            (job_work_address, "work_city", "测试城市"),
            (job_duty, "responsibilities", "维护职位档案"),
            (job_qualification, "work_years_min", Decimal("2.5")),
            (job_basic, "expected_start_date", date(2027, 2, 1)),
        ):
            self.assertEqual(
                self.connection.scalar(
                    select(table.c[field]).where(table.c.job_id == job_id)
                ),
                value,
            )
        self.assertEqual(
            self.dao.read_current_fact(job_id)["details"]["job_qualification"],
            [],
        )
        self.assertIn(
            "job_basic", self.dao.read_current_fact(job_id)["field_source_ids"]
        )
        self.assertIsNotNone(
            self.connection.scalar(
                select(job_interview.c.id).where(job_interview.c.job_id == job_id)
            )
        )
        self.assertEqual(
            self.dao.read_current_fact(job_id)["details"]["job_interview"], []
        )
        rounds = job_interview_round.c
        live_rounds = (
            select(rounds.id, rounds.round_no, rounds.materials)
            .where(rounds.job_id == job_id)
            .order_by(rounds.round_no)
        )
        live_onboarding = select(job_onboarding).where(
            job_onboarding.c.job_id == job_id
        )
        saved_rounds = self.connection.execute(live_rounds).all()
        self.assertEqual([row.round_no for row in saved_rounds], [1, 2])
        self.assertEqual(
            self.connection.execute(live_onboarding).one().materials, "初始入职材料"
        )
        self.dao.save_current(
            job_id,
            self.dao.get(job_id).change_token,
            self.actor,
            fields={},
            details={
                "job_onboarding": [{"need_offer": 0, "materials": "确认入职材料"}]
            },
        )
        edited_onboarding = self.connection.execute(live_onboarding).one()
        self.assertEqual(self.connection.execute(live_rounds).all(), saved_rounds)
        self.assertEqual(edited_onboarding.materials, "确认入职材料")
        self.dao.save_current(
            job_id,
            self.dao.get(job_id).change_token,
            self.actor,
            fields={},
            details={
                "job_interview_round": [
                    {"round_no": 1, "mode": 1, "materials": "面试材料"},
                    {"round_no": 2, "mode": 2},
                ]
            },
        )
        self.assertEqual(
            self.connection.execute(live_onboarding).one(), edited_onboarding
        )
        with self.assertRaises(BusinessError) as onboarding_as_interview:
            self.dao.save_current(
                job_id,
                self.dao.get(job_id).change_token,
                self.actor,
                fields={},
                details={
                    "job_interview_round": [],
                    "job_recruiting_contact": [
                        {
                            "sort_order": 1,
                            "interview_round_no": 1,
                            "name": "无对应面试轮次",
                        }
                    ],
                },
            )
        self.assertEqual(
            onboarding_as_interview.exception.code, ErrorCode.INVALID_REQUEST
        )
        self.dao.save_current(
            job_id,
            self.dao.get(job_id).change_token,
            self.actor,
            fields={},
            details={"job_qualification": [{"accepts_interns": 1}]},
        )
        self.dao.save_current(
            job_id,
            self.dao.get(job_id).change_token,
            self.actor,
            fields={"education_level_min": 4},
        )
        qualification = self.dao.read_current_fact(job_id)
        section = qualification["details"]["job_qualification"][0]
        self.assertEqual(section["accepts_interns"], 1)
        self.assertNotIn("education_level_min", section)
        self.assertEqual(qualification["profile"]["education_level_min"], 4)
        self.assertEqual(qualification["profile"]["work_years_min"], Decimal("2.5"))
        self.assertEqual(
            qualification["field_source_ids"]["job_qualification"], section["id"]
        )
        self.assertEqual(
            len(
                self.connection.scalars(
                    select(job_profile.c.id).where(job_profile.c.job_id == job_id)
                ).all()
            ),
            1,
        )
        self.dao.update_recruiting(
            job_id,
            self.dao.get(job_id).change_token,
            self.actor,
            status=JobStatus.RECRUITING,
            open_headcount=5,
            headcount_change_note="启动本轮招聘",
        )
        published = self.dao.get(job_id)
        self.assertEqual(published.confirmed_by, self.actor)
        self.assertIsNotNone(published.confirmed_at)
        started_on = published.recruiting_started_on
        self.assertIsNotNone(started_on)
        self.assertEqual(self.dao.snapshot(first["task_id"]).quality_findings, findings)
        current = self.dao.read_current_fact(job_id, include_recruiting_contacts=True)
        self.assertIsNone(current["profile"]["review_note"])
        self.assertEqual(
            current["details"]["job_work_schedule"][0]["start_time"], time(9, 15)
        )
        self.assertEqual(
            [
                (row["name"], row["interview_round_no"])
                for row in current["details"]["job_recruiting_contact"]
            ],
            [("招聘测试联系", 2)],
        )
        before = self.dao.get(job_id)
        with self.assertRaisesRegex(BusinessError, "暂停招聘"):
            self.dao.save_current(
                job_id, before.change_token, self.actor, fields={"title": "招聘中修订"}
            )
        self.dao.update_recruiting(
            job_id,
            before.change_token,
            self.actor,
            status=JobStatus.PAUSED,
            open_headcount=5,
        )
        before = self.dao.get(job_id)
        self.assertFalse(
            self.dao.save_current(job_id, before.change_token, self.actor, fields={})
        )
        self.assertEqual(self.dao.get(job_id).confirmed_at, before.confirmed_at)
        self.dao.save_current(
            job_id,
            before.change_token,
            self.actor,
            fields={"title": "立即更新当前岗位"},
        )
        self.assertIsNone(self.dao.get(job_id).confirmed_at)
        self.assertEqual(self.dao.get(job_id).facts_token, before.facts_token + 1)
        self.assertEqual(self.dao.summary(job_id).title, "立即更新当前岗位")
        with self.assertRaises(BusinessError) as stale_edit:
            self.dao.save_current(
                job_id, before.change_token, self.actor, fields={"title": "过期修改"}
            )
        self.assertEqual(stale_edit.exception.code, ErrorCode.VERSION_CONFLICT)

        stale = self.ingest(2)
        latest = self.ingest(3)
        self.assertEqual(latest["job_id"], job_id)
        with self.assertRaises(BusinessError) as wrong_source:
            self.dao.materialize_current(
                job_id,
                self.finish_parse(stale["task_id"]),
                self.actor,
                fields={"title": "旧来源结果"},
            )
        self.assertEqual(wrong_source.exception.code, ErrorCode.VERSION_CONFLICT)
        self.assertEqual(self.dao.summary(job_id).title, "立即更新当前岗位")

        edit_token = self.dao.get(job_id).change_token
        with self.assertRaisesRegex(BusinessError, "等待当前来源解析完成"):
            self.dao.update_recruiting(
                job_id,
                edit_token,
                self.actor,
                status=JobStatus.RECRUITING,
                open_headcount=5,
            )
        latest_snapshot = self.finish_parse(latest["task_id"])
        with self.assertRaisesRegex(BusinessError, "暂无当前来源对应的可用档案"):
            self.dao.update_recruiting(
                job_id,
                edit_token,
                self.actor,
                status=JobStatus.RECRUITING,
                open_headcount=5,
            )
        self.dao.materialize_current(
            job_id,
            latest_snapshot,
            self.actor,
            fields={"title": "新岗位数据", "planned_headcount": 7},
            details={"job_interview_round": [{"round_no": 1, "mode": 2}]},
        )
        self.assertEqual(self.dao.get(job_id).title, "新岗位数据")
        self.assertIsNone(self.dao.get(job_id).confirmed_at)
        round_rows = (
            select(rounds.id, rounds.mode)
            .where(rounds.job_id == job_id)
            .order_by(rounds.round_no)
        )
        self.assertEqual([row.mode for row in self.connection.execute(round_rows)], [2])
        with self.assertRaises(BusinessError) as foreign_round:
            self.dao.save_current(
                job_id,
                self.dao.get(job_id).change_token,
                self.actor,
                fields={"title": "无效修改不应写入"},
                details={
                    "job_recruiting_contact": [
                        {"sort_order": 1, "interview_round_no": 2, "name": "旧面试轮次"}
                    ]
                },
            )
        self.assertEqual(foreign_round.exception.code, ErrorCode.INVALID_REQUEST)
        self.assertEqual(self.dao.get(job_id).parse_snapshot_id, latest_snapshot)
        self.assertEqual(self.dao.summary(job_id).title, "新岗位数据")
        live_recruiting = self.connection.execute(
            select(job_recruiting).where(job_recruiting.c.job_id == job_id)
        ).one()
        self.assertEqual(live_recruiting.status, JobStatus.PAUSED)
        self.assertEqual(live_recruiting.open_headcount, 5)
        self.assertEqual(live_recruiting.headcount_change_note, "启动本轮招聘")
        self.assertEqual(live_recruiting.recruiting_started_on, started_on)
        self.assertEqual(self.dao.summary(job_id).planned_headcount, 7)
        self.assertEqual(
            self.connection.scalar(
                select(job_basic.c.planned_headcount).where(
                    job_basic.c.job_id == job_id
                )
            ),
            7,
        )
        self.assertEqual([row.mode for row in self.connection.execute(round_rows)], [2])

        previous_attempt = self.dao.snapshot(snapshot_id)
        self.assertEqual(previous_attempt.parsed_json, {"title": "质量工程师"})
        self.assertEqual(previous_attempt.input_text, "职位来源版本 1")
        current = self.dao.read_current_fact(job_id, include_recruiting_contacts=True)
        self.assertEqual(current["profile"]["title"], "新岗位数据")
        self.assertEqual(current["details"]["job_onboarding"], [])
        self.assertEqual(current["details"]["job_recruiting_contact"], [])
        self.assertIsNone(current["profile"]["salary_min"])
        self.assertIsNone(current["profile"]["education_level_min"])

    def test_materializes_chapter_rows_for_details_without_explicit_summary_fields(
        self,
    ):
        imported = self.ingest(1)
        job_id = imported["job_id"]
        detail_to_chapter = {
            "job_work_location": (
                job_work_address,
                {"sort_order": 1, "location_text": "分部"},
            ),
            "job_requirement": (
                job_qualification,
                {
                    "requirement_type": 1,
                    "requirement_name": "Python",
                    "evidence_origin": 1,
                },
            ),
            "job_compensation_item": (job_compensation, {"item_code": 101}),
            "job_interview_round": (job_interview, {"round_no": 1}),
            "job_employment_stage": (job_employment_plan, {"stage_type": 1}),
        }
        self.dao.materialize_current(
            job_id,
            self.finish_parse(imported["task_id"]),
            self.actor,
            fields={"title": "仅有明细的职位"},
            details={name: [row] for name, (_, row) in detail_to_chapter.items()},
        )
        chapter_queries = {
            name: select(chapter.c.id).where(chapter.c.job_id == job_id)
            for name, (chapter, _) in detail_to_chapter.items()
        }
        for name, query in chapter_queries.items():
            with self.subTest(section=name):
                self.assertIsNotNone(self.connection.scalar(query))
        displayed = self.dao.read_current_fact(job_id)["details"]
        for name in ("job_qualification", "job_interview", "job_employment_plan"):
            self.assertEqual(displayed[name], [])
        self.dao.save_current(
            job_id,
            self.dao.get(job_id).change_token,
            self.actor,
            fields={},
            details={"job_interview_round": []},
        )
        for name, query in chapter_queries.items():
            with self.subTest(section=name):
                self.assertEqual(
                    self.connection.scalar(query) is None, name == "job_interview_round"
                )

    def test_snapshot_checkpoints_preserve_historical_input_and_current_job_original(
        self,
    ):
        first = self.dao.ingest(
            "dao-integration",
            self.source_key,
            "revision-1",
            sha256(b"test file").hexdigest(),
            JobIngestMethod.FILE,
            "test-parser-v1",
            self.actor,
            source_sequence=1,
            file_id="test-original",
            file_name="岗位.pdf",
            source_locator={"page": 1},
        )
        job_id, old_id, task_id = first["job_id"], first["source_id"], first["task_id"]
        now = database_now(self.connection)
        self.assertTrue(
            self.dao.claim_task(task_id, "worker", now, now + timedelta(minutes=1))
        )
        self.assertTrue(
            self.dao.checkpoint_extraction(
                job_id,
                old_id,
                task_id,
                "worker",
                "第一行",
                {"extraction_complete": False, "pages": [[0, 3, 1]]},
            )
        )
        head = self.dao.get(job_id)
        self.assertEqual(
            (head.current_input_id, head.jd_text, head.file_id, head.file_name),
            (old_id, "第一行", "test-original", "岗位.pdf"),
        )

        newer = self.ingest(2, jd_text="更新的职位原文")
        self.assertTrue(
            self.dao.checkpoint_extraction(
                job_id,
                old_id,
                task_id,
                "worker",
                "第一行\n第二行",
                {"extraction_complete": True, "pages": [[0, 3, 1], [4, 7, 2]]},
            )
        )
        self.assertTrue(
            self.dao.finish_task(
                task_id,
                "worker",
                now,
                parsed_json={},
                quality_status=JobQualityStatus.PASSED,
                raw_text="职位解析预览",
            )
        )
        head = self.dao.get(job_id)
        self.assertEqual(
            (head.current_input_id, head.jd_text, head.file_id),
            (newer["source_id"], "更新的职位原文", None),
        )
        self.assertEqual(self.dao.snapshot(task_id).raw_text, "职位解析预览")
        self.assertEqual(self.dao.read_attempt_input(task_id).jd_text, "第一行\n第二行")
        self.assertEqual(self.dao.read_source(old_id).jd_text, "第一行\n第二行")

        retry = self.dao.retry_parse(old_id, "test-parser-v2", self.actor)
        self.assertEqual(self.dao.read_attempt_input(retry).jd_text, "第一行\n第二行")
        self.assertEqual(self.dao.batch_for_snapshot(retry), first["batch_id"])
        self.connection.execute(
            update(job_parse_snapshot)
            .where(job_parse_snapshot.c.id == retry)
            .values(input_text=None)
        )
        self.assertIsNone(self.dao.read_attempt_input(retry).jd_text)
        self.assertEqual(self.dao.read_source(old_id).jd_text, "第一行\n第二行")
        self.dao.select_source(job_id, old_id, head.change_token, self.actor)
        head = self.dao.get(job_id)
        self.assertEqual(
            (head.current_input_id, head.jd_text, head.file_id, head.source_locator),
            (old_id, "第一行\n第二行", "test-original", {"page": 1}),
        )
        self.assertEqual(len(self.dao.sources(job_id)), 2)

    def test_concurrent_source_replay_and_retry_have_one_attempt_each(self):
        engine = self.connection.engine
        source_key = self.source_key
        barrier = Barrier(2)

        def first_attempt():
            barrier.wait(timeout=10)
            with engine.begin() as connection:
                return JobDAO(connection).ingest(
                    "dao-integration",
                    source_key,
                    "revision-1",
                    sha256("同一份职位原文".encode()).hexdigest(),
                    JobIngestMethod.MANUAL,
                    "test-parser",
                    self.actor,
                    jd_text="同一份职位原文",
                )

        def retry(input_id):
            barrier.wait(timeout=10)
            with engine.begin() as connection:
                try:
                    return JobDAO(connection).retry_parse(
                        input_id, "test-parser", self.actor
                    )
                except BusinessError as error:
                    self.assertEqual(error.code, ErrorCode.VERSION_CONFLICT)
                    return None

        receipt = None
        try:
            with ThreadPoolExecutor(max_workers=2) as pool:
                receipts = [pool.submit(first_attempt) for _ in range(2)]
                receipt, duplicate = [future.result(timeout=20) for future in receipts]
                self.assertEqual(receipt, duplicate)
                with engine.begin() as connection:
                    dao = JobDAO(connection)
                    now = database_now(connection)
                    self.assertTrue(
                        dao.claim_task(
                            receipt["task_id"],
                            "worker",
                            now,
                            now + timedelta(minutes=1),
                        )
                    )
                    self.assertTrue(
                        dao.finish_task(
                            receipt["task_id"], "worker", now, failure_code="TEST_RETRY"
                        )
                    )
                attempts = [pool.submit(retry, receipt["source_id"]) for _ in range(2)]
                results = [future.result(timeout=20) for future in attempts]

            self.assertEqual(sum(result is None for result in results), 1)
            with engine.connect() as connection:
                dao = JobDAO(connection)
                snapshots = dao.batch_tasks(receipt["batch_id"])
                self.assertEqual([row.attempt_no for row in snapshots], [1, 2])
                self.assertEqual(
                    {row.input_id for row in snapshots}, {receipt["source_id"]}
                )
                self.assertEqual(
                    {row.input_text for row in snapshots}, {"同一份职位原文"}
                )
        finally:
            with engine.begin() as connection:
                record = connection.scalar(
                    select(job.c.id).where(
                        job.c.source_system == "dao-integration",
                        job.c.source_job_key == source_key,
                    )
                )
                batches = list(
                    connection.scalars(
                        select(job_parse_snapshot.c.parse_task_id)
                        .where(job_parse_snapshot.c.job_id == record)
                        .distinct()
                    )
                )
                connection.execute(
                    delete(job_parse_snapshot).where(
                        job_parse_snapshot.c.job_id == record
                    )
                )
                connection.execute(
                    delete(job_profile).where(job_profile.c.job_id == record)
                )
                connection.execute(
                    delete(job_recruiting).where(job_recruiting.c.job_id == record)
                )
                connection.execute(delete(job).where(job.c.id == record))
                connection.execute(
                    delete(job_parse_task).where(job_parse_task.c.id.in_(batches))
                )
