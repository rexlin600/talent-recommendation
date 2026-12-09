import os
from datetime import timedelta
from hashlib import sha256
from unittest import TestCase, skipUnless
from uuid import uuid4

from app.common.enums.job_enums import JobQualityStatus
from app.common.enums.resume_enums import ParseStatus, ResumeChannel
from app.common.util.database_util import database_now
from app.core.config import Settings
from app.dao.job import JobDAO
from app.dao.resume import ResumeDAO
from app.models.parsing import ParseBatchType, parse_snapshot, parse_task
from sqlalchemy import create_engine, inspect, select
from sqlalchemy.engine import make_url


class UnifiedParsingModelTests(TestCase):
    def test_archival_check_distinguishes_cleaned_from_partial(self):
        from app.cli.migrate_unified_parsing import archive_legacy_parse_tables

        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as connection:
            for name in ("parse_task", "parse_snapshot"):
                connection.exec_driver_sql(f"CREATE TABLE {name} (id INT)")
            self.assertEqual(
                archive_legacy_parse_tables(connection), {"status": "already_cleaned"}
            )
            connection.exec_driver_sql(
                "CREATE TABLE archive_20261209_resume_parse_task (id INT)"
            )
            with self.assertRaisesRegex(ValueError, "Partial archival state"):
                archive_legacy_parse_tables(connection)

    def test_domains_use_the_same_attempt_table_with_a_type_scope(self):
        from app.models.job import job_parse_snapshot
        from app.models.resume import resume_parse_snapshot, resume_parse_task

        self.assertIs(resume_parse_task, resume_parse_snapshot)
        self.assertEqual(
            (job_parse_snapshot.name, resume_parse_snapshot.name),
            ("parse_snapshot", "parse_snapshot"),
        )
        self.assertEqual(job_parse_snapshot.c.job_id.name, "instance_id")
        self.assertEqual(resume_parse_snapshot.c.resume_id.name, "instance_id")
        self.assertEqual({int(x) for x in ParseBatchType}, {1, 2})


@skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"), "Requires a disposable MySQL database"
)
class UnifiedParsingMySQLTests(TestCase):
    def setUp(self):
        url = make_url(os.environ["RESUME_WORKFLOW_TEST_URL"])
        self.assertIn(url.host, {"localhost", "127.0.0.1", "::1"})
        configured = Settings().require_database_url()
        self.assertNotEqual(url.database, configured.database)
        self.engine = create_engine(url)
        self.addCleanup(self.engine.dispose)
        self.connection = self.enterContext(self.engine.connect())
        rollback = self.connection.begin()
        self.addCleanup(rollback.rollback)
        self.assertTrue(
            {"parse_task", "parse_snapshot"}
            <= set(inspect(self.connection).get_table_names())
        )
        self.key = "unified-parse-test:" + uuid4().hex
        self.r = ResumeDAO(self.connection)
        self.j = JobDAO(self.connection)

    def test_shared_batch_isolation_checkpoint_retry_and_counters(self):
        digest = sha256(b"test").hexdigest()
        ids = [
            self.r.insert_document(
                actor="test",
                channel_code=ResumeChannel.MANUAL,
                source_key=f"{self.key}:{i}",
                sha256=digest,
            )["id"]
            for i in (1, 2)
        ]
        first, second = (
            self.r.next_attempt(rid, "test", batch_key=self.key) for rid in ids
        )
        batch_id = self.r.task(first)["parse_task_id"]
        self.assertEqual(self.r.task(second)["parse_task_id"], batch_id)

        now = database_now(self.connection)
        deadline = now + timedelta(minutes=1)
        jbatch_id = self.j.create_import_batch(self.key, now, "test")
        jjob = self.j.ingest(
            "unified-parsing-test",
            self.key,
            "v1",
            digest,
            1,
            "jtest",
            "test",
            batch_id=jbatch_id,
            jd_text="岗位原文",
        )
        jattempt = jjob["task_id"]
        self.assertNotEqual(batch_id, jbatch_id)
        self.assertIsNone(self.j.import_batch(batch_id))
        self.assertIsNone(self.j.batch_for_snapshot(first))
        self.assertFalse(self.j.claim_task(first, "test", now, deadline))
        self.assertIsNone(self.r.task(jattempt))
        self.assertFalse(self.r.claim_task(jattempt, "test", now, deadline))

        self.assertIsNone(self.r.snapshot(first))
        self.assertTrue(self.r.claim_task(first, "test", now, deadline))
        self.r.add_snapshot(
            first,
            "test",
            parser_version="rtest",
            raw_text="简历原文",
            parsed_json={"partial": True},
        )
        self.assertEqual(self.r.snapshot(first)["id"], first)
        self.assertTrue(
            self.r.finish_task(
                first, "test", now, ParseStatus.FAILED, failure_reason="retry"
            )
        )
        retry = self.r.next_attempt(ids[0], "test")
        self.assertEqual(self.r.task(retry)["parse_task_id"], batch_id)
        self.assertTrue(self.r.claim_task(retry, "test", now, deadline))
        self.assertTrue(
            self.r.finish_task(
                retry, "test", now, ParseStatus.SUCCEEDED, parser_version="rtest"
            )
        )
        self.r.cancel_active_tasks(ids[1], now, "test")
        self.assertEqual(self.r.task(second)["status"], ParseStatus.CANCELLED)

        self.assertTrue(self.j.claim_task(jattempt, "test", now, deadline))
        self.assertTrue(
            self.j.finish_task(
                jattempt,
                "test",
                now,
                parsed_json={"title": "验证"},
                quality_status=JobQualityStatus.PASSED,
            )
        )
        t = parse_task.c
        stats = self.connection.execute(
            select(
                t.total_count,
                t.succeeded_count,
                t.failed_count,
                t.cancelled_count,
                t.batch_status,
            ).where(t.id == batch_id)
        ).one()
        self.assertEqual(tuple(stats), (2, 1, 0, 1, 5))
        stats = self.connection.execute(
            select(
                t.total_count,
                t.succeeded_count,
                t.failed_count,
                t.cancelled_count,
                t.batch_status,
            ).where(t.id == jbatch_id)
        ).one()
        self.assertEqual(tuple(stats), (1, 1, 0, 0, 3))
        self.assertEqual(
            len(
                self.connection.scalars(
                    select(parse_snapshot.c.id).where(
                        parse_snapshot.c.parse_task_id == batch_id
                    )
                ).all()
            ),
            3,
        )
