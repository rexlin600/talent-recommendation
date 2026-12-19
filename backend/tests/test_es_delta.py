"""Projection changes are detected without querying any recommendation result."""

import unittest
from datetime import date
from unittest.mock import Mock, call, patch

from pyxxl.executor import JobHandler
from sqlalchemy import create_engine

from app.apps.task import main
from app.apps.task.jobs import search_jobs
from app.core.config import Settings
from app.models.knowledge import CATALOGS
from app.services.search import es_delta


class SourceVersionTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.connection = engine.connect()
        self.addCleanup(self.connection.close)
        self.sql = self.connection.exec_driver_sql
        for key, spec in CATALOGS.items():
            if key != "skill":
                self.sql(f"CREATE TABLE {spec.name} (catalog_revision INTEGER)")

    def test_embedding_space_invalidates_jobs_and_talents_without_source_changes(self):
        self.sql(
            "CREATE TABLE ops_kb_mapping_occurrence (id INTEGER PRIMARY KEY,subject_type,subject_id,reference,source_field,context,path DEFAULT 'mention.raw',catalog DEFAULT 'skill',is_active DEFAULT 1,status DEFAULT 'mapped',source_hash)"
        )
        self.sql(
            "CREATE TABLE kb_skill (concept_code,concept_name,aliases,skill_kind,state,updated_at,is_deleted,catalog_revision DEFAULT 0)"
        )
        # Exercise the remote-model signature independently of local BGE settings.
        settings = Settings(
            _env_file=None, vector_local_bge_dir=None, vector_index_enabled=False
        )
        with (
            patch.object(es_delta, "_job_keys", return_value={1: "job"}),
            patch.object(es_delta, "_talent_keys", return_value={2: "person"}),
        ):

            def keys():
                return es_delta.source_keys(
                    self.connection, date(2026, 12, 12), settings
                )

            previous = keys()
            for name, value in (
                ("vector_index_enabled", True),
                ("dashscope_embedding_model", "test-model"),
                ("vector_embedding_version", "v2"),
                ("milvus_talent_collection", "test_collection"),
                ("milvus_job_collection", "changed"),
            ):
                settings = settings.model_copy(update={name: value})
                current = keys()
                self.assertNotEqual(previous[0], current[0])
                self.assertNotEqual(previous[1], current[1])
                self.assertEqual(current, keys())
                previous = current
            self.sql("INSERT INTO kb_position VALUES (1)")
            released = keys()
            self.assertNotEqual(previous[0], released[0])
            self.assertNotEqual(previous[1], released[1])
            for statement in (
                "INSERT INTO ops_kb_mapping_occurrence(subject_type,subject_id,reference,source_field,context) VALUES ('talent',2,'S','work','销售')",
                "INSERT INTO kb_skill VALUES ('S','销售',NULL,'SKILL',3,NULL,0,0)",
                "UPDATE kb_skill SET state=1",
                "UPDATE kb_skill SET aliases='[\"销售顾问\"]'",
                "UPDATE ops_kb_mapping_occurrence SET context='渠道销售'",
            ):
                before = keys()
                self.sql(statement)
                self.assertEqual(before[0], keys()[0])
                self.assertNotEqual(before[1], keys()[1])

    def test_job_rules_lexicon_and_approved_skills_invalidate_only_affected_versions(
        self,
    ):
        for statement in (
            (
                "CREATE TABLE job (id,is_deleted,facts_token,change_token,"
                "parse_snapshot_id,confirmed_at,valid_until,status)"
            ),
            (
                "CREATE TABLE job_basic (job_id,is_deleted,updated_at,"
                "planned_headcount,open_headcount)"
            ),
            (
                "CREATE TABLE job_portrait (id,job_id,facts_token,change_token,facet_version,"
                "lexicon_version,is_deleted,updated_at)"
            ),
            "CREATE TABLE job_recommend_policy (job_id,policy_version,is_deleted)",
            "CREATE TABLE job_portrait_requirement (id,job_profile_id,portrait_token,is_deleted)",
            (
                "CREATE TABLE job_portrait_requirement_term (requirement_id,catalog,kind,"
                "concept_ref,concept_code,is_deleted)"
            ),
            "CREATE TABLE ops_kb_mapping_occurrence (id INTEGER PRIMARY KEY,subject_type,subject_id,reference,source_field,context,path DEFAULT 'mention.raw',catalog DEFAULT 'skill',is_active DEFAULT 1,status DEFAULT 'mapped',source_hash)",
            "CREATE TABLE kb_skill (concept_code,state,is_deleted,updated_at,catalog_revision DEFAULT 0)",
            (
                "INSERT INTO job VALUES (1,0,3,1,10,NULL,NULL,2), (2,0,4,2,11,NULL,NULL,3),"
                "(3,1,1,1,12,NULL,NULL,1)"
            ),
            "INSERT INTO job_basic VALUES (1,0,NULL,5,3),(2,0,NULL,6,4)",
            "INSERT INTO job_portrait VALUES (6,1,3,'alpha',1,1,0,NULL)",
            "INSERT INTO job_portrait_requirement VALUES (5,6,'alpha',0)",
            "INSERT INTO job_portrait_requirement_term VALUES (5,'skill','tool','X',NULL,0)",
            "INSERT INTO ops_kb_mapping_occurrence(subject_type,subject_id,reference) VALUES ('job',1,'Y')",
            "INSERT INTO kb_skill VALUES ('X',3,0,NULL,0),('Y',3,0,NULL,0)",
        ):
            self.sql(statement)

        def keys():
            return es_delta._job_keys(self.connection)

        original = keys()
        self.assertEqual(set(original), {1, 2})
        self.assertEqual(original, keys())
        for statement in (
            "UPDATE kb_skill SET state=1 WHERE concept_code='X'",
            "UPDATE kb_skill SET state=1 WHERE concept_code='Y'",
            "UPDATE kb_skill SET state=2 WHERE concept_code='X'",
            "DELETE FROM ops_kb_mapping_occurrence",
            "UPDATE job_portrait SET updated_at='2026-01-01 00:00:00'",
            "UPDATE job_portrait SET change_token='beta'",
            "INSERT INTO job_recommend_policy VALUES (1,1,0)",
            "UPDATE job SET status=3 WHERE id=1",
        ):
            before = keys()
            self.sql(statement)
            current = keys()
            self.assertNotEqual(current[1], before[1], statement)
            self.assertEqual(current[2], original[2])
        self.sql("INSERT INTO kb_position VALUES (1)")
        self.assertNotEqual(keys()[1], current[1])
        self.sql("UPDATE job SET is_deleted=2 WHERE id=2")
        self.assertEqual(set(keys()), {1})

    def test_talent_visibility_expiry_and_business_version(self):
        for statement in (
            (
                "CREATE TABLE talent (id,version,updated_at,job_search_status,"
                "state,retention_until,resume_primary_id,is_deleted,do_not_contact)"
            ),
            (
                "CREATE TABLE talent_portrait (id,talent_id,state,profile_version,"
                "next_recheck_on,is_deleted)"
            ),
            "CREATE TABLE talent_fact_review (id,talent_id,is_deleted,state)",
            "CREATE TABLE talent_contact_preference (talent_id,consent_status)",
            "INSERT INTO talent VALUES (1,2,NULL,1,1,'2026-12-12',99,0,0)",
            "INSERT INTO talent_portrait VALUES (3,1,2,1,NULL,0)",
            "CREATE TABLE resume (id,is_deleted,status)",
            "CREATE TABLE resume_archive_state (resume_id,revision,confirmed_at)",
            "CREATE TABLE talent_resume (id,talent_id,resume_id,is_deleted)",
            "CREATE TABLE resume_basic (id,resume_id,is_deleted)",
            "INSERT INTO resume VALUES (99,0,3)",
            "INSERT INTO resume_archive_state VALUES (99,1,'2026-12-12')",
            "INSERT INTO talent_resume VALUES(6,1,99,0)",
        ):
            self.sql(statement)
        publication = {
            "facet_version": 1,
            "lexicon_version": 1,
            "source_manifest": {"primary_resume_id": 99, "sources": []},
        }

        def keys(day=12):
            return es_delta._talent_keys(self.connection, date(2026, 12, day))

        with patch.object(
            es_delta, "current_publications", return_value={1: publication}
        ) as visible:
            original = keys()
            self.assertEqual(set(original), {1})
            self.assertEqual(keys(13), {})
            for statement in (
                "UPDATE talent SET version=3",
                "UPDATE talent_portrait SET profile_version=2",
                "UPDATE talent SET job_search_status=2",
            ):
                before = keys()
                self.sql(statement)
                self.assertNotEqual(keys()[1], before[1])
            visible.return_value = {}
            self.assertIn(1, keys())  # confirmed archive, management only
            self.sql("UPDATE resume_archive_state SET confirmed_at=NULL")
            self.assertEqual(keys(), {})
            self.sql("UPDATE resume_archive_state SET confirmed_at='2026-12-12'")
            visible.return_value = {1: publication}
            self.sql("INSERT INTO talent_contact_preference VALUES (1,2)")
            self.assertEqual(keys(), {})


class ProjectionTaskTests(unittest.IsolatedAsyncioTestCase):
    async def test_failed_job_publication_is_not_reported_as_scheduler_success(self):
        handler = JobHandler(logger=Mock())
        service = Mock()
        with patch.object(
            search_jobs.es_sync,
            "refresh_changed",
            side_effect=[
                {"es_failed": 1, "failed": 1},
                {"deferred": 1},
                {"es_jobs": 1},
            ],
        ):
            search_jobs.register_search_jobs(handler, service)
            job = handler.get(search_jobs.JOB.name)
            with self.assertRaisesRegex(RuntimeError, "检索任务执行失败"):
                await job.start(2)
            self.assertEqual(await job.start(2), "deferred=1")
            self.assertEqual(await job.start(2), "es_jobs=1")

    async def test_independent_domain_and_vector_handlers(self):
        service = Mock()
        handler = JobHandler(logger=Mock())
        with (
            patch.object(
                search_jobs.vector_sync, "sync", return_value={"failed": 0}
            ) as vectors,
            patch.object(
                search_jobs.resumes, "sync", return_value={"es_resumes": 1}
            ) as resumes,
            patch.object(
                search_jobs.es_sync, "refresh_changed", return_value={"es_failed": 0}
            ) as reconcile,
        ):
            main.register_business_jobs(handler, service)
            for job in (search_jobs.TALENT, search_jobs.JOB, search_jobs.RESUME):
                await handler.get(job.name).start(2)
            vectors.assert_not_called()
            await handler.get(search_jobs.VECTOR.name).start(2)
            args = service.engine, service.settings
            self.assertEqual(
                reconcile.mock_calls,
                [
                    call(*args, limit=50, domain="talent"),
                    call(*args, limit=50, domain="job"),
                ],
            )
            resumes.assert_called_once_with(*args, limit=50)
            vectors.assert_called_once_with(*args, limit=32)
