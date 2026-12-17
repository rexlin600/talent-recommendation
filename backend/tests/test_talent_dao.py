import os
import unittest
from concurrent.futures import ThreadPoolExecutor
from contextlib import nullcontext
from datetime import datetime
from queue import Queue
from time import monotonic, sleep
from unittest.mock import patch

from sqlalchemy import insert, inspect, select, text, update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.exc import TimeoutError as DatabaseTimeout
from sqlalchemy.pool import NullPool

from app.common.enums.resume_enums import ResumeChannel, ResumeStatus
from app.common.enums.talent_enums import BindingMethod, CandidateBindType, MatchStatus
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.resume.archive import ResumeDAO
from app.dao.talent import construction as talent_construction
from app.models.resume import resume, resume_archive_state
from app.models.talent import (
    talent,
    talent_identity,
    talent_match_candidate,
    talent_resume,
)
from tests.test_resume_dao import assert_mysql_table_matches

TALENT_TABLES = {
    "talent_fact_review",
    "talent",
    "talent_contact_preference",
    "talent_identity",
    "talent_match_candidate",
    "talent_portrait",
    "talent_portrait_evidence",
    "talent_portrait_finding",
    "talent_portrait_signal",
    "talent_portrait_supplement",
    "talent_resume",
}


@unittest.skipUnless(
    os.environ.get("RESUME_DAO_MYSQL_TEST") == "1",
    "Set RESUME_DAO_MYSQL_TEST=1 to verify against the configured MySQL schema.",
)
class TalentDAOMySQLTests(unittest.TestCase):
    def setUp(self):
        engine = database_engine(Settings(), poolclass=NullPool)
        self.addCleanup(engine.dispose)
        self.connection = self.enterContext(engine.connect())

    @staticmethod
    def temporary_candidate_ddl(ddl):
        lines = ddl.replace("CREATE TABLE", "CREATE TEMPORARY TABLE", 1).splitlines()
        return "\n".join(
            line for line in lines if "ck_talent_match_" not in line
        ).replace(",\n)", "\n)")

    @staticmethod
    def seed_historical_rejection(connection, resume_id, talent_id):
        c = talent_match_candidate.c
        connection.execute(
            update(talent_match_candidate)
            .where(
                c.resume_id == resume_id, c.talent_id == talent_id, c.is_deleted == 0
            )
            .values(
                status=MatchStatus.REJECTED,
                bind_type=CandidateBindType.MANUAL,
                reviewed_by="reviewer",
                reviewed_at=datetime(2026, 12, 1),
                updated_by="reviewer",
            )
        )

    def test_all_talent_models_match_the_live_schema(self):
        inspector = inspect(self.connection)
        metadata = talent.metadata
        self.assertEqual(set(metadata.tables), TALENT_TABLES)
        db_tables = inspector.get_table_names()
        self.assertTrue(TALENT_TABLES.issubset(db_tables))
        self.assertNotIn("talent_identity_lock", db_tables)
        for table in metadata.sorted_tables:
            with self.subTest(table=table.name):
                assert_mysql_table_matches(self, inspector, table)

    def test_candidate_refresh_preserves_review_and_reopens_expired_candidate(self):
        connection = self.connection
        ddl = connection.exec_driver_sql(
            "SHOW CREATE TABLE talent_match_candidate"
        ).one()[1]
        connection.exec_driver_sql(self.temporary_candidate_ddl(ddl))
        resume_id, reviewed_owner, expired_owner = 100, 101, 102
        reviewed_evidence = {"basis": "original review"}
        talent_construction.refresh_candidates(
            connection,
            resume_id,
            [(reviewed_owner, 80, reviewed_evidence), (expired_owner, 70, {})],
            "rule-1",
            "worker",
        )
        reviewed, expired = talent_construction.candidate_rows(connection, resume_id)
        self.assertEqual(
            (reviewed["status"], expired["status"]), (MatchStatus.PENDING,) * 2
        )
        self.seed_historical_rejection(connection, resume_id, reviewed_owner)

        talent_construction.refresh_candidates(
            connection, resume_id, [(reviewed_owner, 99, {})], "rule-2", "worker"
        )
        (kept,) = talent_construction.candidate_rows(connection, resume_id)
        self.assertEqual(
            (
                kept["id"],
                kept["status"],
                kept["reviewed_by"],
                kept["matched_evidence"],
                kept["rule_version"],
            ),
            (
                reviewed["id"],
                MatchStatus.REJECTED,
                "reviewer",
                reviewed_evidence,
                "rule-1",
            ),
        )
        self.assertIsNotNone(kept["reviewed_at"])
        new_evidence = {"basis": "new evidence"}
        talent_construction.refresh_candidates(
            connection,
            resume_id,
            [(expired_owner, 95, new_evidence)],
            "rule-2",
            "worker",
        )
        reopened, kept = talent_construction.candidate_rows(connection, resume_id)
        self.assertEqual(kept["status"], MatchStatus.REJECTED)
        self.assertNotEqual(reopened["id"], expired["id"])
        self.assertEqual(
            (reopened["talent_id"], reopened["status"], reopened["matched_evidence"]),
            (expired_owner, MatchStatus.PENDING, new_evidence),
        )
        previous = (
            connection.execute(
                select(talent_match_candidate).where(
                    talent_match_candidate.c.id == expired["id"]
                )
            )
            .mappings()
            .one()
        )
        self.assertEqual(
            (previous["status"], previous["is_deleted"]),
            (MatchStatus.PENDING, expired["id"]),
        )

    def test_empty_proposals_and_legacy_unassigned_review_slot(self):
        connection = self.connection
        ddl = connection.exec_driver_sql(
            "SHOW CREATE TABLE talent_match_candidate"
        ).one()[1]
        connection.exec_driver_sql(self.temporary_candidate_ddl(ddl))
        # The current matcher does not fabricate a person or a pending slot.
        resume_id = 989
        c = talent_match_candidate.c
        for _ in range(2):
            talent_construction.refresh_candidates(
                connection, resume_id, [], "match", "worker"
            )
        self.assertEqual(connection.execute(select(c.id)).all(), [])
        # Historical unassigned slots remain protected by the generated key.
        connection.execute(
            insert(talent_match_candidate).values(
                resume_id=resume_id, score=0, matched_evidence={}, rule_version="review"
            )
        )
        (unassigned,) = (
            connection.execute(select(talent_match_candidate)).mappings().all()
        )
        self.assertEqual(
            (unassigned["talent_id"], unassigned["status"]), (None, MatchStatus.PENDING)
        )
        self.assertEqual(talent_construction.candidate_rows(connection, resume_id), [])
        with self.assertRaises(IntegrityError):
            connection.execute(
                insert(talent_match_candidate).values(
                    resume_id=resume_id,
                    score=0,
                    matched_evidence={},
                    rule_version="review",
                )
            )
        talent_construction.refresh_candidates(
            connection, resume_id, [(997, 60, {})], "match", "worker"
        )
        # Expiring a historical slot must leave the current proposal intact.
        talent_construction.expire_candidates(
            connection, resume_id, [unassigned["id"]], "worker"
        )
        (real,) = talent_construction.candidate_rows(connection, resume_id)
        self.assertEqual(real["talent_id"], 997)
        self.assertEqual(
            connection.scalar(select(c.is_deleted).where(c.id == unassigned["id"])),
            unassigned["id"],
        )

    def test_auto_manual_and_historical_bindings_stay_in_one_ledger(self):
        connection = self.connection
        for table in (
            "talent_resume",
            "talent_match_candidate",
            "talent_portrait_supplement",
        ):
            ddl = connection.exec_driver_sql(f"SHOW CREATE TABLE {table}").one()[1]
            connection.exec_driver_sql(
                self.temporary_candidate_ddl(ddl)
                if table == "talent_match_candidate"
                else ddl.replace("CREATE TABLE", "CREATE TEMPORARY TABLE", 1)
            )
        resume_id, first, second = 990, 991, 992
        talent_construction.refresh_candidates(
            connection,
            resume_id,
            [(first, 75, {"can_confirm": True}), (second, 50, {})],
            "candidate-v1",
            "parser",
        )
        history = talent_construction.candidate_rows(connection, resume_id)
        original_candidate_id = history[0]["id"]
        binding = talent_construction.add_binding(
            connection,
            resume_id,
            first,
            BindingMethod.AUTOMATIC,
            {"outcome": "existing", "ruleVersion": "binding-v2"},
            "parser",
            score=97,
            evidence={"contact_types": ["EMAIL"]},
        )
        (auto,) = talent_construction.candidate_rows(connection, resume_id)
        self.assertEqual(
            (auto["id"], auto["status"], auto["bind_type"], auto["score"]),
            (original_candidate_id, MatchStatus.BOUND, CandidateBindType.AUTOMATIC, 97),
        )
        self.assertEqual(auto["matched_evidence"]["contact_types"], ["EMAIL"])
        self.assertEqual(auto["matched_evidence"]["bindingId"], binding)
        self.assertIsNone(auto["reviewed_at"])
        self.assertEqual(
            binding,
            talent_construction.add_binding(
                connection,
                resume_id,
                first,
                BindingMethod.MANUAL,
                {"outcome": "existing"},
                "retry",
            ),
        )
        self.assertEqual(
            [auto], talent_construction.candidate_rows(connection, resume_id)
        )
        self.assertTrue(
            talent_construction.close_binding(connection, binding, "operator")
        )
        self.assertEqual([], talent_construction.candidate_rows(connection, resume_id))

        talent_construction.refresh_candidates(
            connection, resume_id, [(first, 70, {})], "candidate-v3", "parser"
        )
        self.seed_historical_rejection(connection, resume_id, first)
        rebound = talent_construction.add_binding(
            connection,
            resume_id,
            first,
            BindingMethod.MANUAL,
            {"outcome": "existing"},
            "operator",
        )
        current, *others = talent_construction.candidate_rows(connection, resume_id)
        self.assertFalse(others)
        self.assertEqual(
            (current["status"], current["bind_type"], current["reviewed_by"]),
            (MatchStatus.BOUND, CandidateBindType.MANUAL, "operator"),
        )
        self.assertEqual(current["matched_evidence"]["bindingId"], rebound)
        retained = talent_construction.candidate_rows(
            connection, resume_id, include_rejected_history=True
        )
        self.assertCountEqual(
            [row["status"] for row in retained],
            [MatchStatus.BOUND, MatchStatus.REJECTED],
        )

        # Automatic creation has no identified match/score, but the result
        # still records the same transaction's authoritative ownership row.
        other_binding = talent_construction.add_binding(
            connection,
            resume_id + 1,
            second,
            BindingMethod.AUTOMATIC,
            {"outcome": "new", "ruleVersion": "binding-v2"},
            "parser",
        )
        (created,) = talent_construction.candidate_rows(connection, resume_id + 1)
        self.assertEqual(
            (created["status"], created["bind_type"], created["score"]),
            (MatchStatus.BOUND, CandidateBindType.AUTOMATIC, 0),
        )
        self.assertEqual(created["matched_evidence"]["bindingId"], other_binding)


@unittest.skipUnless(
    os.environ.get("RESUME_DAO_MYSQL_CONCURRENCY_URL"),
    "Set RESUME_DAO_MYSQL_CONCURRENCY_URL to an empty disposable MySQL database.",
)
class TalentDAOConcurrencyTests(unittest.TestCase):
    def setUp(self):
        settings = Settings(database_url=os.environ["RESUME_DAO_MYSQL_CONCURRENCY_URL"])
        self.engine = database_engine(settings).execution_options(
            isolation_level="REPEATABLE READ"
        )
        self.addCleanup(self.engine.dispose)
        with self.engine.connect() as setup:
            self.assertEqual(inspect(setup).get_table_names(), [])

    def named_lock(self, digest):
        return talent_construction._identity_lock_name(self.engine.url.database, digest)

    def await_lock_wait(self, observer, connection_id, timeout=2):
        deadline = monotonic() + timeout
        while monotonic() < deadline:
            state = observer.scalar(
                text(
                    "SELECT STATE FROM information_schema.PROCESSLIST WHERE ID=:connection_id"
                ),
                {"connection_id": connection_id},
            )
            if state and state.casefold() == "user lock":
                return
            sleep(0.01)
        self.fail("The second MySQL connection did not wait on an identity lock.")

    def test_matching_waits_for_the_first_fingerprint_and_sees_its_committed_owner(
        self,
    ):
        with self.engine.begin() as ddl:
            self.assertEqual(inspect(ddl).get_table_names(), [])
            for table in (
                resume,
                resume_archive_state,
                talent,
                talent_resume,
                talent_identity,
                talent_match_candidate,
            ):
                table.create(ddl)
                self.addCleanup(table.drop, self.engine)

        digest = b"t" * 32
        fingerprints = [("EMAIL", "EXACT", digest)]
        observed_at = datetime(2026, 12, 2)
        reader_ids = Queue()

        def competing_reader():
            with talent_construction.matching_transaction(self.engine) as reader:
                self.assertEqual(reader.get_isolation_level(), "READ COMMITTED")
                self.assertEqual(
                    list(talent_construction.match_identities(reader, fingerprints)), []
                )
                reader_ids.put(reader.scalar(text("SELECT CONNECTION_ID()")))
                talent_construction.lock_buckets(reader, [digest])
                (match,) = list(
                    talent_construction.match_identities(reader, fingerprints)
                )
                return match["talent_id"], match["source_resume_id"]

        with ThreadPoolExecutor(max_workers=1) as pool:
            with talent_construction.matching_transaction(self.engine) as writer:
                talent_construction.lock_buckets(writer, [digest])
                writer_id = writer.scalar(text("SELECT CONNECTION_ID()"))
                record = ResumeDAO(writer).insert_document(
                    actor="test",
                    channel_code=ResumeChannel.MANUAL,
                    source_key="talent-concurrency-test",
                    sha256="a" * 64,
                    identity_match_allowed=True,
                )
                resume_id = record["id"]
                writer.execute(
                    update(resume)
                    .where(resume.c.id == resume_id)
                    .values(status=ResumeStatus.PARSED)
                )
                writer.execute(
                    update(resume_archive_state)
                    .where(resume_archive_state.c.resume_id == resume_id)
                    .values(confirmed_at=observed_at)
                )
                owner = writer.execute(
                    insert(talent).values(resume_primary_id=resume_id)
                ).inserted_primary_key[0]
                talent_construction.add_binding(
                    writer, resume_id, owner, BindingMethod.AUTOMATIC, {}, "test"
                )
                writer.execute(
                    insert(talent_identity).values(
                        talent_id=owner,
                        key_type="EMAIL",
                        key_variant="EXACT",
                        key_hash=digest,
                        source_type="resume_contact",
                        source_record_id=1,
                        source_resume_id=resume_id,
                        observed_at=observed_at,
                    )
                )
                claimed = pool.submit(competing_reader)
                waiting_id = reader_ids.get(timeout=3)
                self.assertNotEqual(waiting_id, writer_id)
                with self.engine.connect() as observer:
                    self.await_lock_wait(observer, waiting_id)
                    self.assertEqual(
                        observer.scalar(
                            text("SELECT IS_USED_LOCK(:lock_name)"),
                            {"lock_name": self.named_lock(digest)},
                        ),
                        writer_id,
                    )
            self.assertEqual(claimed.result(timeout=5), (owner, resume_id))

    def test_release_on_commit_and_rollback_before_reusing_the_same_connection(self):
        digest = b"t" * 32
        label = {"lock_name": self.named_lock(digest)}
        for rollback in (False, True):
            with self.subTest(rollback=rollback):
                outcome = (
                    self.assertRaisesRegex(RuntimeError, "rollback requested")
                    if rollback
                    else nullcontext()
                )
                with (
                    outcome,
                    talent_construction.matching_transaction(self.engine) as connection,
                ):
                    identifier = connection.scalar(text("SELECT CONNECTION_ID()"))
                    talent_construction.lock_buckets(connection, [digest, digest])
                    talent_construction.lock_buckets(connection, [digest])
                    self.assertEqual(
                        connection.scalar(
                            text("SELECT IS_USED_LOCK(:lock_name)"), label
                        ),
                        identifier,
                    )
                    if rollback:
                        raise RuntimeError("rollback requested")

                with self.engine.connect() as reused:
                    self.assertEqual(
                        reused.scalar(text("SELECT CONNECTION_ID()")), identifier
                    )
                    self.assertEqual(reused.get_isolation_level(), "REPEATABLE READ")
                    self.assertEqual(
                        reused.scalar(text("SELECT IS_FREE_LOCK(:lock_name)"), label), 1
                    )

    def test_timeout_releases_previously_acquired_lock_when_transaction_rolls_back(
        self,
    ):
        first, blocked = b"a" * 32, b"z" * 32
        first_label = {"lock_name": self.named_lock(first)}
        blocked_label = {"lock_name": self.named_lock(blocked)}
        waiter_ids = Queue()

        def blocked_worker():
            with talent_construction.matching_transaction(self.engine) as waiter:
                waiter_ids.put(waiter.scalar(text("SELECT CONNECTION_ID()")))
                talent_construction.lock_buckets(waiter, [blocked, first])

        with (
            patch.object(talent_construction, "IDENTITY_LOCK_WAIT_SECONDS", 1),
            ThreadPoolExecutor(max_workers=1) as pool,
            talent_construction.matching_transaction(self.engine) as holder,
        ):
            talent_construction.lock_buckets(holder, [blocked])
            holder_id = holder.scalar(text("SELECT CONNECTION_ID()"))
            attempt = pool.submit(blocked_worker)
            waiting_id = waiter_ids.get(timeout=3)
            with self.engine.connect() as observer:
                self.await_lock_wait(observer, waiting_id, timeout=0.8)
                self.assertEqual(
                    observer.scalar(
                        text("SELECT IS_USED_LOCK(:lock_name)"), first_label
                    ),
                    waiting_id,
                )
                with self.assertRaises(DatabaseTimeout):
                    attempt.result(timeout=4)
                self.assertEqual(
                    observer.scalar(
                        text("SELECT IS_FREE_LOCK(:lock_name)"), first_label
                    ),
                    1,
                )
                self.assertEqual(
                    observer.scalar(
                        text("SELECT IS_USED_LOCK(:lock_name)"), blocked_label
                    ),
                    holder_id,
                )
