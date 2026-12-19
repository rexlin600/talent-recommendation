import json
import os
import re
import unittest
from pathlib import Path
from unittest.mock import Mock

from pyxxl.executor import JobHandler
from sqlalchemy import bindparam, inspect, text

from app.apps.task.install_resume_jobs import install
from app.apps.task.jobs.job_jobs import JOB_JOBS, PORTRAIT_RECOVERY, register_job_jobs
from app.apps.task.jobs.knowledge_jobs import KNOWLEDGE_JOBS, RETIRED_KNOWLEDGE_JOBS
from app.apps.task.jobs.resume_jobs import RESUME_JOBS
from app.apps.task.jobs.search_jobs import SEARCH_JOBS
from app.apps.task.jobs.talent_jobs import (
    PROFILE_BUILD,
    RETIRED_TALENT_JOBS,
    TALENT_JOBS,
)
from app.core.config import Settings
from app.core.database.engine import database_engine


class JobPortraitRecoveryTests(unittest.IsolatedAsyncioTestCase):
    async def test_installed_recovery_calls_only_the_portrait_worker(self):
        self.assertIn(PORTRAIT_RECOVERY, JOB_JOBS)
        self.assertTrue(PORTRAIT_RECOVERY.enabled_on_install)
        self.assertEqual(PORTRAIT_RECOVERY.cron, "4 * * * * ?")
        handler = JobHandler(logger=Mock())
        parser, portrait = Mock(), Mock()
        portrait.recover.return_value = {"retried": 2, "failed": 0}
        register_job_jobs(handler, parser, portrait)
        result = await handler.get("jobPortraitRecover").start(5)
        self.assertEqual(result, "failed=0, retried=2")
        portrait.recover.assert_called_once_with(50, 3)
        parser.recover.assert_not_called()
        portrait.dispatch.assert_not_called()


@unittest.skipUnless(os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires isolated MySQL")
class ProfileSchedulerInstallTests(unittest.TestCase):
    def test_reinstall_preserves_user_settings_and_removes_retired_handlers(self):
        settings = Settings(database_url=os.environ["RESUME_WORKFLOW_TEST_URL"])
        url = settings.require_database_url()
        self.assertNotIn(
            url.database, {"xxl_job", Settings().require_database_url().database}
        )
        self.assertIn(url.host, {"127.0.0.1", "localhost", "::1"})
        engine = database_engine(settings)
        self.addCleanup(engine.dispose)
        ddl = (
            Path(__file__).resolve().parents[1] / "docker/xxl-job/xxl-job-3.4.2.sql"
        ).read_text()
        with engine.begin() as c:
            for table in ("xxl_job_group", "xxl_job_info"):
                if inspect(c).has_table(table):
                    c.exec_driver_sql(f"DROP TABLE `{table}`")
                statement = re.search(
                    rf"CREATE TABLE `{table}`.*?DEFAULT CHARSET = utf8mb4;",
                    ddl,
                    re.DOTALL,
                )
                self.assertIsNotNone(statement)
                c.exec_driver_sql(statement.group())
                self.addCleanup(self.drop_test_table, engine, table)

        all_jobs = (
            *RESUME_JOBS,
            *TALENT_JOBS,
            *JOB_JOBS,
            *KNOWLEDGE_JOBS,
            *SEARCH_JOBS,
        )
        enabled_on_install = {
            "resumeParseDispatch",
            "resumeParseRecover",
            "resumeIntakeRecover",
            "talentProfileBuild",
            "resumeSearchRefresh",
            "talentSearchRefresh",
            "jobSearchRefresh",
            "vectorSearchRefresh",
            "searchStreamConsume",
            "recommendationWindowRefresh",
            "jobParseDispatch",
            "jobParseRecover",
            "jobPortraitBuild",
            "jobPortraitRecover",
            "knowledgeAutoReview",
            "knowledgeRefresh",
        }
        first = install(engine, "portrait-integration-test")
        self.assertEqual(first["added"], len(all_jobs))
        self.assertEqual(first["enabled"], len(enabled_on_install))
        with engine.begin() as c:
            rows = c.execute(
                text(
                    "SELECT executor_handler, job_desc, schedule_conf, executor_param, trigger_status "
                    "FROM xxl_job_info"
                )
            ).all()
            self.assertCountEqual(
                [(row[0], row[1], row[2], json.loads(row[3]), row[4]) for row in rows],
                [
                    (
                        job.name,
                        job.title,
                        job.cron,
                        json.loads(job.default_params()),
                        int(job.name in enabled_on_install),
                    )
                    for job in all_jobs
                ],
            )
            c.execute(
                text(
                    "UPDATE xxl_job_info SET executor_param=:params, trigger_status=1, job_desc='old' "
                    "WHERE executor_handler=:name"
                ),
                {"params": '{"limit":2}', "name": PROFILE_BUILD.name},
            )
            c.execute(
                text(
                    "UPDATE xxl_job_info SET trigger_status=0, schedule_conf='17 * * * * ?' "
                    "WHERE executor_handler='jobParseDispatch'"
                )
            )
            # Seed records of the retired pipeline; the next install removes them.
            group_id = c.scalar(text("SELECT id FROM xxl_job_group LIMIT 1"))
            retired = (*RETIRED_TALENT_JOBS, *RETIRED_KNOWLEDGE_JOBS)
            for handler in retired:
                c.execute(
                    text(
                        "INSERT INTO xxl_job_info(job_group, job_desc, executor_handler, glue_type) "
                        "VALUES (:group, 'retired', :handler, 'BEAN')"
                    ),
                    {"group": group_id, "handler": handler},
                )

        again = install(engine, "portrait-integration-test")
        self.assertEqual(
            (again["added"], again["enabled"], again["existing"], again["removed"]),
            (0, 0, len(all_jobs), len(retired)),
        )
        with engine.begin() as c:
            row = c.execute(
                text(
                    "SELECT job_desc, executor_param, trigger_status FROM xxl_job_info WHERE executor_handler=:name"
                ),
                {"name": PROFILE_BUILD.name},
            ).one()
            self.assertEqual(tuple(row), (PROFILE_BUILD.title, '{"limit":2}', 1))
            paused_job = c.execute(
                text(
                    "SELECT trigger_status, schedule_conf FROM xxl_job_info "
                    "WHERE executor_handler='jobParseDispatch'"
                )
            ).one()
            self.assertEqual(tuple(paused_job), (0, "17 * * * * ?"))
            self.assertEqual(
                c.scalar(
                    text(
                        "SELECT COUNT(*) FROM xxl_job_info WHERE executor_handler IN :handlers"
                    ).bindparams(bindparam("handlers", expanding=True)),
                    {"handlers": list(retired)},
                ),
                0,
            )

    @staticmethod
    def drop_test_table(engine, table):
        with engine.begin() as c:
            c.exec_driver_sql(f"DROP TABLE `{table}`")
