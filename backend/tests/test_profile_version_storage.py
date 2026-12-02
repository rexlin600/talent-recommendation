"""Exercise edition identity and rollback against the deployed MySQL table definitions."""

import os
import unittest
from dataclasses import replace
from datetime import datetime

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao import profile_work
from app.models.talent.profile_versioning import (
    DIMENSION_TABLES,
    talent_profile_build,
    talent_profile_dimension_task,
    talent_profile_outbox,
    talent_profile_version,
    talent_profile_version_evidence,
)
from sqlalchemy import func, insert, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.pool import NullPool


@unittest.skipUnless(os.getenv("RESUME_DAO_MYSQL_TEST") == "1", "Requires MySQL")
class ProfileVersionStorageTests(unittest.TestCase):
    def setUp(self):
        engine = database_engine(Settings(), poolclass=NullPool)
        self.addCleanup(engine.dispose)
        self.db = self.enterContext(engine.connect())

    def shadow(self, *tables):
        for table in tables:
            ddl = self.db.exec_driver_sql(f"SHOW CREATE TABLE `{table.name}`").one()[1]
            self.db.exec_driver_sql(
                ddl.replace("CREATE TABLE", "CREATE TEMPORARY TABLE", 1)
            )
        self.db.commit()

    def test_lease_identity_is_scoped_to_build_and_dimension(self):
        table = talent_profile_dimension_task
        self.shadow(table)
        for build_id, dimension in ((1, "education"), (1, "intent"), (2, "education")):
            self.db.execute(
                insert(table).values(
                    build_id=build_id, dimension=dimension, status="pending"
                )
            )
        with self.assertRaises(IntegrityError):
            self.db.execute(
                insert(table).values(
                    build_id=1, dimension="education", status="running"
                )
            )
        self.assertEqual(self.db.scalar(select(func.count()).select_from(table)), 3)

    def test_claim_finish_token_deadline_and_superseding_build(self):
        self.shadow(talent_profile_build, talent_profile_dimension_task)
        now = datetime(2026, 12, 2)
        first = profile_work.create_build(self.db, 5, {}, b"a" * 32, "v1", now)
        self.assertEqual(profile_work.completed_build_ids(self.db, 1), [])
        claims = profile_work.claim_dimensions(self.db, 7, 120)
        self.assertEqual({c.dimension for c in claims}, set(DIMENSION_TABLES))
        self.assertEqual(profile_work.claim_dimensions(self.db, 1, 120), [])
        self.assertFalse(
            profile_work.finish_dimension(
                self.db,
                replace(claims[0], token="wrong"),
                result={},
            )
        )
        for claim in claims:
            self.assertTrue(profile_work.finish_dimension(self.db, claim, result={}))
            self.assertFalse(profile_work.finish_dimension(self.db, claim, result={}))
        self.assertEqual(profile_work.completed_build_ids(self.db, 1), [first])
        second = profile_work.create_build(self.db, 5, {}, b"b" * 32, "v2", now)
        self.assertEqual(profile_work.completed_build_ids(self.db, 1), [])
        stale, pending = profile_work.claim_dimensions(self.db, 2, 120)
        self.assertEqual(stale.build_id, second)
        task = talent_profile_dimension_task
        self.db.execute(
            task.update()
            .where(
                task.c.build_id == second,
                task.c.dimension == stale.dimension,
            )
            .values(lease_until=datetime(2000, 1, 1))
        )
        self.assertFalse(profile_work.finish_dimension(self.db, stale, result={}))
        profile_work.create_build(self.db, 5, {}, b"c" * 32, "v3", now)
        self.assertFalse(profile_work.finish_dimension(self.db, pending, result={}))

    def test_publish_rejection_rolls_back_header_all_dimensions_evidence_and_event(
        self,
    ):
        header = talent_profile_version
        evidence = talent_profile_version_evidence
        event = talent_profile_outbox
        tables = (header, *DIMENSION_TABLES.values(), evidence, event)
        self.shadow(*tables)
        version = {"talent_id": 3, "profile_version": 1}
        fields = {
            "build_id": 7,
            "assessed_at": datetime(2026, 12, 2),
            "source_manifest": {},
            "summary": {},
            "input_digest": b"a" * 32,
        }
        with self.assertRaises(IntegrityError), self.db.begin():
            self.db.execute(insert(header).values(**version, **fields))
            for table in DIMENSION_TABLES.values():
                self.db.execute(insert(table).values(**version, item_no=1, payload={}))
            self.db.execute(
                insert(evidence).values(
                    **version,
                    dimension="education",
                    item_no=1,
                    evidence_no=1,
                    source_resume_id=11,
                    source_type="resume_education",
                    source_record_id=21,
                    snippet="synthetic",
                )
            )
            self.db.execute(insert(event).values(**version))
            self.db.execute(insert(event).values(**version))
        for table in tables:
            with self.subTest(table=table.name):
                self.assertEqual(
                    self.db.scalar(select(func.count()).select_from(table)), 0
                )

        self.db.execute(insert(header).values(**version, **fields))
        with self.assertRaises(IntegrityError):
            self.db.execute(
                insert(header).values(talent_id=3, profile_version=2, **fields)
            )
        with self.assertRaises(IntegrityError):
            self.db.execute(
                insert(header).values(**version, **(fields | {"build_id": 8}))
            )
        for table in DIMENSION_TABLES.values():
            with self.subTest(table=table.name):
                for owner, revision in ((3, 1), (4, 1), (3, 2)):
                    self.db.execute(
                        insert(table).values(
                            talent_id=owner,
                            profile_version=revision,
                            item_no=1,
                            payload={},
                        )
                    )
                with self.assertRaises(IntegrityError):
                    self.db.execute(
                        insert(table).values(**version, item_no=1, payload={})
                    )


@unittest.skipUnless(os.getenv("RESUME_DAO_MYSQL_TEST") == "1", "Requires MySQL")
class DirectoryEditionTests(unittest.TestCase):
    def test_all_sources_and_supplements_must_still_be_visible(self):
        from app.models.resume import resume
        from app.models.talent import talent_profile_supplement, talent_resume
        from app.services.talent.profile_visibility import current_editions
        from sqlalchemy import update

        engine = database_engine(Settings(), poolclass=NullPool)
        self.addCleanup(engine.dispose)
        connection = self.enterContext(engine.connect())
        for model in (
            resume,
            talent_resume,
            talent_profile_version,
            talent_profile_supplement,
        ):
            ddl = connection.exec_driver_sql(f"SHOW CREATE TABLE `{model.name}`").one()[
                1
            ]
            connection.exec_driver_sql(
                ddl.replace("CREATE TABLE", "CREATE TEMPORARY TABLE", 1)
            )
        manifest = {
            "primary_resume_id": 5,
            "sources": [{"resume_id": 5, "revision": 4}],
            "supplement_ids": [],
        }
        connection.execute(
            insert(talent_profile_version).values(
                talent_id=3,
                profile_version=1,
                build_id=1,
                assessed_at=datetime(2026, 12, 2),
                input_digest=b"x" * 32,
                source_manifest=manifest,
                summary={"skills": ["SQL"]},
            )
        )
        connection.execute(
            insert(resume).values(
                id=5,
                revision=4,
                status=3,
                confirmed_at=datetime(2026, 12, 1),
                source_key="synthetic",
                channel_code=100,
                sha256="1" * 64,
                fetched_at=datetime(2026, 12, 1),
            )
        )
        connection.execute(
            insert(talent_resume).values(
                talent_id=3, resume_id=5, bind_method=2, bind_reason={}
            )
        )
        row = {
            "id": 3,
            "profile_version": 1,
            "primary_resume_id": 5,
            "state": 1,
            "profile_state": 2,
        }
        self.assertEqual(
            current_editions(connection, [row])[3]["summary"]["skills"], ["SQL"]
        )
        for overrides in (
            {"primary_resume_id": 7},
            {"profile_state": 6},
            {"state": 2},
            {"profile_version": 2},
        ):
            self.assertFalse(current_editions(connection, [row | overrides]))
        connection.execute(
            update(talent_profile_version).values(
                source_manifest=manifest | {"supplement_ids": [9]}
            )
        )
        self.assertFalse(current_editions(connection, [row]))
        connection.execute(
            update(talent_profile_version).values(source_manifest=manifest)
        )
        connection.execute(update(resume).values(revision=5))
        self.assertFalse(current_editions(connection, [row]))
