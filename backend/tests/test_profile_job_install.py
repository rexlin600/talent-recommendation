import json
import os
import re
import unittest
from pathlib import Path

from app.apps.task.install_resume_jobs import install
from app.apps.task.jobs.job_jobs import JOB_JOBS
from app.apps.task.jobs.resume_jobs import RESUME_JOBS
from app.apps.task.jobs.talent_jobs import (
    PROFILE_BUILD,
    RETIRED_TALENT_JOBS,
    TALENT_JOBS,
)
from app.core.config import Settings
from app.core.database.engine import database_engine
from sqlalchemy import bindparam, inspect, text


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
            Path(__file__).resolve().parents[1] / "scripts/xxl-job/xxl-job-3.4.2.sql"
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

        all_jobs = (*RESUME_JOBS, *TALENT_JOBS, *JOB_JOBS)
        enabled_on_install = {"jobParseDispatch", "jobParseRecover", "jobPortraitBuild"}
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
            for handler in RETIRED_TALENT_JOBS:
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
            (0, 0, len(all_jobs), len(RETIRED_TALENT_JOBS)),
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
                    {"handlers": list(RETIRED_TALENT_JOBS)},
                ),
                0,
            )

    @staticmethod
    def drop_test_table(engine, table):
        with engine.begin() as c:
            c.exec_driver_sql(f"DROP TABLE `{table}`")
