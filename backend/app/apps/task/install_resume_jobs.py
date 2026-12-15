"""Install missing business schedules and sync task titles in the selected XXL-JOB group."""

from argparse import ArgumentParser

from sqlalchemy import bindparam, text

from app.apps.task.jobs.job_jobs import JOB_JOBS
from app.apps.task.jobs.knowledge_jobs import KNOWLEDGE_JOBS, RETIRED_KNOWLEDGE_JOBS
from app.apps.task.jobs.resume_jobs import RESUME_JOBS
from app.apps.task.jobs.search_jobs import SEARCH_JOBS
from app.apps.task.jobs.talent_jobs import RETIRED_TALENT_JOBS, TALENT_JOBS
from app.common.util.database_util import database_lock
from app.core.config import Settings
from app.core.database.engine import database_engine

INSERT_GROUP = text("""
    INSERT INTO xxl_job_group (app_name, title, address_type, update_time)
    VALUES (:app_name, :title, 0, NOW())
""")

# XXL-JOB initializes the first cron time from a zero next trigger with DO_NOTHING.
INSERT_JOB = text("""
    INSERT INTO xxl_job_info (
        job_group, job_desc, add_time, update_time, author, schedule_type, schedule_conf,
        misfire_strategy, executor_route_strategy, executor_handler, executor_param,
        executor_block_strategy, executor_timeout, executor_fail_retry_count,
        glue_type, glue_source, glue_remark, glue_updatetime, child_jobid, trigger_status
    ) VALUES (
        :group_id, :title, NOW(), NOW(), 'talent-recommendation', 'CRON', :cron,
        :misfire, :route, :handler, :params, :block, :timeout, :retries,
        'BEAN', '', '', NOW(), '', :trigger_status
    )
""")

UPDATE_JOB_TITLE = text("""
    UPDATE xxl_job_info
    SET job_desc = :title
    WHERE job_group = :group_id AND glue_type = 'BEAN'
      AND CAST(executor_handler AS BINARY) = :handler
      AND CAST(job_desc AS BINARY) <> :title
""").bindparams(bindparam("handler"))

DELETE_RETIRED_JOB = text("""
    DELETE FROM xxl_job_info
    WHERE job_group = :group_id
      AND CAST(executor_handler AS BINARY) IN :handlers
""").bindparams(bindparam("handlers", expanding=True))


def install(engine, app_name: str) -> dict[str, int]:
    added = enabled = existing = 0
    # The smoke check is seeded by MySQL initialization.
    existing_titles = {"talentRecommendationSmoke": "【手动】检查执行器连通性"}
    with database_lock(engine, "resume-xxl-install") as acquired:
        if not acquired:
            raise RuntimeError("另一安装程序正在维护调度项，请稍后重试")
        with engine.begin() as connection:
            groups = list(
                connection.scalars(
                    text(
                        "SELECT id FROM xxl_job_group WHERE app_name = :name ORDER BY id FOR UPDATE"
                    ),
                    {"name": app_name},
                )
            )
            if len(groups) > 1:
                raise RuntimeError("调度中心存在多个同名执行器分组")
            group_id = (
                groups[0]
                if groups
                else connection.execute(
                    INSERT_GROUP, {"app_name": app_name, "title": "人才推荐执行器"}
                ).lastrowid
            )
            for job in (
                *RESUME_JOBS,
                *TALENT_JOBS,
                *JOB_JOBS,
                *KNOWLEDGE_JOBS,
                *SEARCH_JOBS,
            ):
                query = text("""
                    SELECT id FROM xxl_job_info
                    WHERE job_group = :group_id AND executor_handler = :handler
                    ORDER BY id FOR UPDATE
                """)
                values = {"group_id": group_id, "handler": job.name}
                ids = list(connection.scalars(query, values))
                if len(ids) > 1:
                    raise RuntimeError(f"执行器已包含多条 {job.name} 调度记录")
                if ids:
                    existing += 1
                    existing_titles[job.name] = job.title
                    continue
                trigger_status = int(job.enabled_on_install)
                connection.execute(
                    INSERT_JOB,
                    values
                    | {
                        "title": job.title,
                        "cron": job.cron,
                        "misfire": job.misfire_strategy,
                        "route": job.route_strategy,
                        "params": job.default_params(),
                        "block": job.block_strategy,
                        "timeout": job.timeout_seconds,
                        "retries": job.scheduler_retries,
                        "trigger_status": trigger_status,
                    },
                )
                added += 1
                enabled += trigger_status
            renamed = connection.execute(
                UPDATE_JOB_TITLE,
                [
                    {"group_id": group_id, "handler": handler, "title": title}
                    for handler, title in existing_titles.items()
                ],
            ).rowcount
            # A handler the executor no longer registers would fail on every trigger.
            removed = connection.execute(
                DELETE_RETIRED_JOB,
                {
                    "group_id": group_id,
                    "handlers": [*RETIRED_TALENT_JOBS, *RETIRED_KNOWLEDGE_JOBS],
                },
            ).rowcount
    return {
        "added": added,
        "enabled": enabled,
        "existing": existing,
        "renamed": renamed,
        "removed": removed,
    }


def main() -> None:
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--app-name", help="defaults to XXL_JOB_APP_NAME")
    args = parser.parse_args()
    settings = Settings()
    scheduler_url = settings.require_database_url().set(database="xxl_job")
    scheduler_settings = settings.model_copy(
        update={
            "database_url": type(settings.database_url)(
                scheduler_url.render_as_string(hide_password=False)
            )
        }
    )
    engine = database_engine(scheduler_settings)
    try:
        result = install(engine, args.app_name or settings.xxl_job_app_name)
        print(
            f"安装 {result['added']} 条业务任务，其中 {result['enabled']} 条默认启用，"
            f"保留 {result['existing']} 条业务任务的调度配置，"
            f"更新 {result['renamed']} 条任务名称，"
            f"清理 {result['removed']} 条已下线任务。"
        )
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
