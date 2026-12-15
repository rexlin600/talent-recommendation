import os
import re
import unittest
from datetime import date, datetime, timedelta
from unittest.mock import Mock

from sqlalchemy import UniqueConstraint, func, inspect, select, update
from sqlalchemy.dialects import mysql
from sqlalchemy.pool import NullPool

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.common.enums.resume_enums import (
    IngestMethod,
    ParseStatus,
    ResumeChannel,
    ResumeStatus,
)
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.parsing.batches import add_progress
from app.dao.resume.archive import ResumeDAO
from app.dao.resume.contacts import resume_contact_rows
from app.dao.resume.projection import resume_search_filters
from app.models.parsing import parse_snapshot, parse_task
from app.models.resume import (
    baseline_metadata,
    resume,
    resume_archive_state,
    resume_basic,
    resume_parse_task,
    resume_work_experience,
)
from app.schemas.resume.parsing import ParseStageConsumption
from app.schemas.resume.request import ResumeSearch


def assert_mysql_table_matches(test, inspector, table):
    # Incremental migrations can append columns to a different physical position.
    reflected = {column["name"]: column for column in inspector.get_columns(table.name)}
    test.assertEqual(set(table.columns.keys()), set(reflected))
    dialect = mysql.dialect()
    for model in table.columns:
        live = reflected[model.name]
        test.assertEqual(model.nullable, live["nullable"], model.name)
        test.assertEqual(
            model.type.compile(dialect=dialect).upper(),
            live["type"]
            .compile(dialect=dialect)
            .upper()
            .replace(" CHARACTER SET UTF8MB4 COLLATE UTF8MB4_", " COLLATE UTF8MB4_"),
            model.name,
        )
    test.assertEqual(
        list(table.primary_key.columns.keys()),
        inspector.get_pk_constraint(table.name)["constrained_columns"],
    )
    indexes = {
        idx.name: (tuple(idx.columns.keys()), bool(idx.unique)) for idx in table.indexes
    }
    # MySQL exposes UNIQUE constraints as unique indexes on reflection.
    indexes.update(
        (constraint.name, (tuple(constraint.columns.keys()), True))
        for constraint in table.constraints
        if isinstance(constraint, UniqueConstraint)
    )
    test.assertEqual(
        indexes,
        {
            idx["name"]: (tuple(idx["column_names"]), bool(idx["unique"]))
            for idx in inspector.get_indexes(table.name)
        },
    )


class ResumeDAOGuardTests(unittest.TestCase):
    def test_invalid_detail_ownership_and_singleton_cardinality_are_rejected(self):
        connection = Mock()
        dao = ResumeDAO(connection)
        for table, rows in (
            (resume, []),
            (resume_basic, [{"name": "甲"}, {"name": "乙"}]),
            (resume_basic, [{"name": "甲", "resume_id": 99}]),
            (resume_basic, [{"name": "甲", "is_deleted": 12}]),
        ):
            with (
                self.subTest(table=table.name, rows=rows),
                self.assertRaises(ValueError),
            ):
                dao.sync_details(table, 1, "test", rows)
        connection.execute.assert_not_called()

    def test_active_and_cancelled_states_are_not_worker_outcomes(self):
        connection = Mock()
        dao = ResumeDAO(connection)
        for status in (ParseStatus.RUNNING, ParseStatus.PENDING, ParseStatus.CANCELLED):
            with self.subTest(status=status), self.assertRaises(ValueError):
                dao.finish_task(1, "worker", datetime(2026, 12, 1), status)
        connection.execute.assert_not_called()

    def test_invalid_status_requires_reason_and_other_statuses_reject_it(self):
        connection = Mock()
        dao = ResumeDAO(connection)
        for status, reason in (
            (ResumeStatus.INVALID, None),
            (ResumeStatus.INVALID, ""),
            (ResumeStatus.INVALID, "  \t "),
            (ResumeStatus.INVALID, "重" * 1001),
            (ResumeStatus.PARSED, "不应存入"),
        ):
            with (
                self.subTest(status=status, reason=reason),
                self.assertRaises(ValueError),
            ):
                dao.change_status(1, status, "test", invalid_reason=reason)
        connection.execute.assert_not_called()


@unittest.skipUnless(
    os.environ.get("RESUME_DAO_MYSQL_TEST") == "1",
    "Set RESUME_DAO_MYSQL_TEST=1 to verify against the configured MySQL schema.",
)
class ResumeDAOMySQLTests(unittest.TestCase):
    def setUp(self):
        engine = database_engine(Settings(), poolclass=NullPool)
        self.addCleanup(engine.dispose)
        self.connection = engine.connect()
        self.addCleanup(self.connection.close)
        self.transaction = self.connection.begin()
        self.addCleanup(self.transaction.rollback)
        self.dao = ResumeDAO(self.connection)

    def shadow(self, *tables):
        # Each connection sees its own empty copies of the live schema. Closing it
        # removes the copies and leaves the live rows and sequences untouched.
        for table in tables:
            live_ddl = self.connection.exec_driver_sql(
                f"SHOW CREATE TABLE `{table.name}`"
            ).one()[1]
            # MySQL cannot attach an InnoDB FK to a temporary table.
            if table.name == parse_snapshot.name:
                live_ddl = re.sub(
                    r",\n  CONSTRAINT `fk_parse_snapshot_batch` FOREIGN KEY[^\n]+",
                    "",
                    live_ddl,
                )
            self.connection.exec_driver_sql(
                live_ddl.replace(
                    "CREATE TABLE",
                    "CREATE TEMPORARY TABLE",
                    1,
                )
            )

    def document(self, **changes):
        values = {
            "channel_code": ResumeChannel.MANUAL,
            "source_key": "batch/item-1",
            "sha256": "a" * 64,
            "file_name": "synthetic.txt",
        } | changes
        return self.dao.insert_document(actor="test", **values)

    def test_document_uses_ingest_time_and_platform_for_manual_uploads(self):
        self.shadow(resume)
        fetched = datetime(2026, 1, 1, 9)
        for channel in (ResumeChannel.MANUAL, ResumeChannel.BOSS):
            with self.subTest(channel=channel):
                record = self.document(
                    channel_code=channel,
                    ingest_method=IngestMethod.UPLOAD,
                    fetched_at=fetched,
                )
                self.assertEqual(record["platform_code"], ResumeChannel.OTHER)
                self.assertEqual(record["fetched_at"], record["created_at"])
        record = self.document(
            channel_code=ResumeChannel.BOSS_AUTOMATED,
            ingest_method=IngestMethod.AUTOMATED,
            fetched_at=fetched,
        )
        self.assertEqual(record["platform_code"], ResumeChannel.BOSS)
        self.assertEqual(record["fetched_at"], fetched)
        replay = self.document(
            channel_code=ResumeChannel.BOSS_AUTOMATED,
            ingest_method=IngestMethod.AUTOMATED,
            fetched_at=fetched + timedelta(days=1),
        )
        self.assertEqual(replay["id"], record["id"])
        self.assertEqual(replay["fetched_at"], fetched)

        other = self.document(
            channel_code=ResumeChannel.OTHER_SOCIAL,
            ingest_method=IngestMethod.SOCIAL,
        )
        self.assertEqual(other["platform_code"], ResumeChannel.OTHER)
        self.assertEqual(other["fetched_at"], other["created_at"])

    def test_all_resume_models_match_the_live_schema(self):
        inspector = inspect(self.connection)
        for table in (*baseline_metadata.sorted_tables, parse_task, parse_snapshot):
            with self.subTest(table=table.name):
                assert_mysql_table_matches(self, inspector, table)

    def test_document_replay_reuses_identity_without_reviving_soft_deleted_document(
        self,
    ):
        self.shadow(resume)
        original = self.document()
        same = self.document(file_name="different-display-name.txt")
        self.assertEqual(same["id"], original["id"])
        self.assertEqual(same["file_name"], "synthetic.txt")
        self.assertNotEqual(self.document(sha256="b" * 64)["id"], original["id"])
        self.assertNotEqual(
            self.document(source_key="batch/item-2")["id"], original["id"]
        )
        self.assertNotEqual(
            self.document(channel_code=ResumeChannel.BOSS)["id"], original["id"]
        )

        record_id = original["id"]
        self.assertTrue(
            self.dao.change_status(
                record_id,
                ResumeStatus.INVALID,
                "reviewer",
                invalid_reason="  重复原件 \t",
            )
        )
        self.assertEqual(self.dao.get(record_id)["invalid_reason"], "重复原件")
        self.connection.execute(
            update(resume)
            .where(resume.c.id == record_id)
            .values(is_deleted=resume.c.id)
        )
        self.assertIsNone(self.dao.get(record_id))
        replay = self.document()
        self.assertEqual(replay["id"], record_id)
        self.assertEqual(replay["is_deleted"], record_id)

    def test_sync_keeps_current_ids_and_lists_active_details_in_order(self):
        self.shadow(resume, resume_basic, resume_work_experience)
        record_id = self.document()["id"]
        self.dao.get(record_id, lock=True)
        self.dao.sync_details(resume_basic, record_id, "test", [{"name": "甲"}])
        old = self.dao.details(resume_basic, record_id)[0]
        self.dao.sync_details(resume_basic, record_id, "reviewer", [{"name": "乙"}])
        current = self.dao.details(resume_basic, record_id)[0]
        self.assertEqual(old["id"], current["id"])
        self.assertEqual(current["name"], "乙")
        self.assertEqual(current["updated_by"], "reviewer")
        entries = [
            {
                "id": str(i),
                "sort_no": i,
                "contact_type": i,
                "key_version": 1,
                "value_cipher": b"test".hex().upper(),
                "value_hash": (b"x" * 32).hex().upper(),
            }
            for i in (3, 1, 2)
        ]
        self.dao.sync_details(
            resume_basic,
            record_id,
            "reviewer",
            [{"name": "乙", "contact_entries": entries}],
        )
        self.assertEqual(
            [
                row["contact_type"]
                for row in resume_contact_rows(self.connection, record_id)
            ],
            [1, 2, 3],
        )
        self.dao.sync_details(
            resume_work_experience,
            record_id,
            "test",
            [{"company_name": "合成公司", "position_title": "合成工程师"}],
        )
        joined = resume.join(
            resume_basic,
            (resume_basic.c.resume_id == resume.c.id)
            & (resume_basic.c.is_deleted == 0),
        )
        for query, phone_hash, expected in (
            ("乙", None, [record_id]),
            ("合成公司", None, [record_id]),
            ("工程师", None, [record_id]),
            ("13800138000", b"x" * 32, [record_id]),
            ("13800138000", b"y" * 32, []),
            ("8000", None, []),
            ("synthetic.txt", None, []),
            (str(record_id), None, []),
            ("%", None, []),
            ("甲", None, []),
        ):
            with self.subTest(query=query):
                filters = resume_search_filters(ResumeSearch(q=query), None, phone_hash)
                ids = self.connection.scalars(
                    select(resume.c.id).select_from(joined).where(*filters)
                )
                self.assertEqual(list(ids), expected)

        self.dao.sync_details(resume_basic, record_id, "reviewer", [])
        self.assertEqual(self.dao.details(resume_basic, record_id), [])
        removed = (
            self.connection.execute(
                select(resume_basic).where(resume_basic.c.id == old["id"])
            )
            .mappings()
            .one()
        )
        self.assertEqual(removed["is_deleted"], old["id"])

    def test_minimum_work_years_prefers_months_and_falls_back_for_older_profiles(self):
        self.shadow(resume, resume_basic, resume_work_experience)
        today = self.connection.scalar(select(func.current_date()))
        year = today.year

        def record(key, basic, work_year=None):
            record_id = self.document(source_key=key)["id"]
            if basic:
                self.dao.sync_details(resume_basic, record_id, "test", [basic])
            if work_year is not None:
                self.dao.sync_details(
                    resume_work_experience,
                    record_id,
                    "test",
                    [{"start_date": date(work_year, 1, 1), "start_precision": 3}],
                )
            return record_id

        record("35-months", {"total_work_months": 35, "work_start_year": year - 8})
        meets_threshold = record("36-months", {"total_work_months": 36})
        stated_year = record("legacy-stated", {"work_start_year": year - 3}, year - 1)
        earliest_year = record("legacy-dated", None, year - 3)
        record(
            "one-month-short",
            {
                "work_start_year": year - 3 + (today.month == 12),
                "work_start_month": today.month % 12 + 1,
            },
        )
        record("missing-year", None)
        record("future-year", None, year + 1)
        removed_experience = record("removed-experience", None, year - 8)
        self.dao.sync_details(resume_work_experience, removed_experience, "test", [])
        joined = resume.outerjoin(
            resume_basic,
            (resume_basic.c.resume_id == resume.c.id)
            & (resume_basic.c.is_deleted == 0),
        )
        filters = resume_search_filters(ResumeSearch(min_work_years=3), None, None)
        ids = self.connection.scalars(
            select(resume.c.id).select_from(joined).where(*filters)
        )
        self.assertEqual(set(ids), {meets_threshold, stated_year, earliest_year})

    def test_lease_ownership_deadline_recovery_and_deleted_attempt_number(self):
        self.shadow(resume, resume_archive_state, parse_task, parse_snapshot)
        record_id = self.document()["id"]
        self.dao.get(record_id, lock=True)
        task_id = self.dao.next_attempt(record_id, "test")
        now = datetime(2026, 12, 1, 12)
        deadline = now + timedelta(seconds=30)
        self.assertEqual([row["id"] for row in self.dao.pending_tasks(10)], [task_id])
        self.assertTrue(self.dao.claim_task(task_id, "worker-a", now, deadline))
        self.assertFalse(self.dao.claim_task(task_id, "worker-b", now, deadline))
        self.assertEqual(self.dao.pending_tasks(10), [])
        self.assertFalse(
            self.dao.finish_task(task_id, "worker-b", now, ParseStatus.SUCCEEDED)
        )
        self.assertFalse(
            self.dao.finish_task(task_id, "WORKER-A", now, ParseStatus.SUCCEEDED)
        )
        self.assertFalse(
            self.dao.finish_task(task_id, "worker-a", deadline, ParseStatus.SUCCEEDED)
        )
        self.assertFalse(self.dao.expire_task(task_id, now, "scheduler"))
        self.assertEqual(
            [row["id"] for row in self.dao.expired_tasks(deadline, 10)], [task_id]
        )
        self.assertTrue(self.dao.expire_task(task_id, deadline, "scheduler"))
        self.assertFalse(self.dao.expire_task(task_id, deadline, "scheduler"))
        self.assertEqual(self.dao.task(task_id)["failure_code"], "LEASE_EXPIRED")
        add_progress(self.connection, task_id, old=ParseStatus.FAILED)
        self.connection.execute(
            update(resume_parse_task)
            .where(resume_parse_task.c.id == task_id)
            .values(is_deleted=resume_parse_task.c.id)
        )
        self.assertIsNone(self.dao.task(task_id))
        retry_id = self.dao.next_attempt(
            record_id, "test", parser_version="test-parser"
        )
        self.assertEqual(self.dao.task(retry_id)["attempt_no"], 2)
        self.assertTrue(self.dao.claim_task(retry_id, "worker-b", now, deadline))
        parse = ParseStageConsumption(
            started_at=now.replace(tzinfo=DATABASE_TIME_ZONE),
            finished_at=(now + timedelta(seconds=1)).replace(tzinfo=DATABASE_TIME_ZONE),
        )
        mapping = ParseStageConsumption(
            started_at=parse.finished_at,
            finished_at=(now + timedelta(seconds=4)).replace(tzinfo=DATABASE_TIME_ZONE),
            input_tokens=750,
            output_tokens=250,
            total_tokens=1000,
        )
        self.assertTrue(
            self.dao.finish_task(
                retry_id,
                "worker-b",
                now + timedelta(seconds=5),
                ParseStatus.SUCCEEDED,
                parser_version="test-parser",
                parsing=parse,
                mapping=mapping,
            )
        )
        finished = (
            self.connection.execute(
                select(parse_snapshot).where(parse_snapshot.c.id == retry_id)
            )
            .mappings()
            .one()
        )
        self.assertEqual(finished["status"], ParseStatus.SUCCEEDED)
        self.assertEqual(finished["parse_started_at"], now)
        self.assertEqual(finished["parse_finished_at"], now + timedelta(seconds=1))
        self.assertEqual(finished["mapping_started_at"], now + timedelta(seconds=1))
        self.assertEqual(finished["mapping_finished_at"], now + timedelta(seconds=4))
        self.assertEqual(finished["parse_token_usage"], parse.token_usage)
        self.assertEqual(finished["mapping_token_usage"], mapping.token_usage)


@unittest.skipUnless(
    os.environ.get("RESUME_DAO_MYSQL_CONCURRENCY_URL"),
    "Set RESUME_DAO_MYSQL_CONCURRENCY_URL to an empty disposable MySQL database.",
)
class ResumeDAOConcurrencyTests(unittest.TestCase):
    def test_attempt_allocation_reads_past_a_repeatable_read_snapshot(self):
        settings = Settings(database_url=os.environ["RESUME_DAO_MYSQL_CONCURRENCY_URL"])
        engine = database_engine(settings, poolclass=NullPool)
        self.addCleanup(engine.dispose)
        with engine.connect() as ddl:
            self.assertEqual(inspect(ddl).get_table_names(), [])
            for table in (resume, resume_archive_state, parse_task, parse_snapshot):
                table.create(ddl)
                self.addCleanup(table.drop, engine)
            ddl.commit()

        with engine.begin() as connection:
            resume_id = ResumeDAO(connection).insert_document(
                actor="test",
                channel_code=ResumeChannel.MANUAL,
                source_key="concurrency-test",
                sha256="c" * 64,
            )["id"]

        with (
            engine.connect().execution_options(
                isolation_level="REPEATABLE READ"
            ) as reader,
            reader.begin(),
        ):
            dao = ResumeDAO(reader)
            self.assertEqual(dao.tasks(resume_id), [])
            with engine.begin() as writer:
                first = ResumeDAO(writer)
                first.get(resume_id, lock=True)
                first.next_attempt(resume_id, "worker-a")
            self.assertEqual(dao.tasks(resume_id), [])
            dao.get(resume_id, lock=True)
            second = dao.next_attempt(resume_id, "worker-b")
            self.assertEqual(dao.task(second)["attempt_no"], 2)
