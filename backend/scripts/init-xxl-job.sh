# Sourced by the MySQL image after 30-xxl-job.sql on a new volume.
initialize_xxl_job() {
    local db_user=${MYSQL_USER//\'/\'\'}
    local admin_password=${XXL_JOB_ADMIN_PASSWORD//\'/\'\'}
    local app_name=${XXL_JOB_APP_NAME//\'/\'\'}

    docker_process_sql --default-character-set=utf8mb4 <<SQL
SET SESSION sql_mode = CONCAT_WS(',', @@SESSION.sql_mode, 'NO_BACKSLASH_ESCAPES');
GRANT ALL PRIVILEGES ON xxl_job.* TO '${db_user}'@'%';

USE xxl_job;
INSERT INTO xxl_job_user (username, password, role)
VALUES ('admin', SHA2('${admin_password}', 256), 1);
INSERT INTO xxl_job_lock (lock_name) VALUES ('schedule_lock');

INSERT INTO xxl_job_group (app_name, title, address_type, update_time)
VALUES ('${app_name}', '人才推荐执行器', 0, NOW());

INSERT INTO xxl_job_info (
    job_group, job_desc, add_time, update_time, author, schedule_type, schedule_conf,
    misfire_strategy, executor_route_strategy, executor_handler, executor_param,
    executor_block_strategy, executor_timeout, executor_fail_retry_count,
    glue_type, glue_source, glue_remark, glue_updatetime, child_jobid
) VALUES (
    LAST_INSERT_ID(), '【手动】检查执行器连通性', NOW(), NOW(), 'local', 'NONE', '',
    'DO_NOTHING', 'FIRST', 'talentRecommendationSmoke', '', 'SERIAL_EXECUTION', 10,
    0, 'BEAN', '', '', NOW(), ''
);
SQL
}

initialize_xxl_job
