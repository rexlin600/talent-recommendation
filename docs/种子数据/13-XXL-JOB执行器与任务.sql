-- XXL-JOB 3.4.2 / MySQL 8.0.46。在已初始化调度表的目标库中用同一连接执行。
-- 按 AppName 与 Handler 补齐 16 条业务任务。新任务默认启用 14 条，两条临时文件清理任务暂停。
-- 保留已有分组、地址、任务参数、调度时间和启停状态。标题同步与下线清理由 Python 安装器负责。
-- 任务定义见 backend/app/apps/task/jobs/。自定义执行器只需将下方 AppName 改为 XXL_JOB_APP_NAME。
SET NAMES utf8mb4;
SET @xxl_app = CONVERT('talent-recommendation' USING ascii);

-- 与 app.apps.task.install_resume_jobs 共用同一把库级安装锁。
SET @xxl_lock = CONCAT('talent:resume-xxl-install:', LEFT(SHA2(DATABASE(), 256), 32));
SET @xxl_acquired = GET_LOCK(@xxl_lock, 10);
START TRANSACTION;

INSERT INTO xxl_job_group (app_name, title, address_type, update_time)
SELECT @xxl_app, '人才推荐执行器', 0, NOW()
FROM xxl_job_group
WHERE app_name = @xxl_app
HAVING COUNT(*) = 0 AND @xxl_acquired = 1;

SELECT IF(COUNT(*) = 1, MIN(id), NULL) INTO @xxl_group
FROM xxl_job_group
WHERE app_name = @xxl_app AND @xxl_acquired = 1
FOR UPDATE;

INSERT INTO xxl_job_info (
    job_group, job_desc, add_time, update_time, author, schedule_type, schedule_conf,
    misfire_strategy, executor_route_strategy, executor_handler, executor_param,
    executor_block_strategy, executor_timeout, executor_fail_retry_count,
    glue_type, glue_source, glue_remark, glue_updatetime, child_jobid, trigger_status
)
SELECT
    @xxl_group, seed.title, NOW(), NOW(), 'talent-recommendation', 'CRON', seed.cron,
    'DO_NOTHING', 'FIRST', seed.handler, seed.params,
    'DISCARD_LATER', seed.timeout_seconds, 0,
    'BEAN', '', '', NOW(), '', seed.enabled
FROM (
    VALUES
        ROW('resumeParseDispatch', '【简历】解析并抽取简历', '0/10 * * * * ?', '{"limit":10,"leaseSeconds":360}', 540, 1),
        ROW('resumeParseRecover', '【简历】回收解析超时简历', '15 * * * * ?', '{"limit":50,"maxAttempts":3}', 60, 1),
        ROW('resumeCloudFileCleanup', '【手动】清理百炼临时文件', '45 * * * * ?', '{"limit":20}', 120, 0),
        ROW('resumeIntakeRecover', '【简历】清理未登记原件', '30 * * * * ?', '{"limit":20,"staleSeconds":1800}', 60, 1),
        ROW('talentProfileBuild', '【人才】生成人才画像', '20/30 * * * * ?', '{"limit":20}', 180, 1),
        ROW('jobParseDispatch', '【岗位】解析并生成草稿', '3/10 * * * * ?', '{"limit":10,"leaseSeconds":360}', 540, 1),
        ROW('jobParseRecover', '【岗位】回收解析超时任务', '35 * * * * ?', '{"limit":50,"maxAttempts":3}', 60, 1),
        ROW('jobCloudFileCleanup', '【岗位】清理百炼临时文件', '50 * * * * ?', '{"limit":20}', 120, 0),
        ROW('jobPortraitBuild', '【岗位】生成岗位画像', '8/15 * * * * ?', '{"limit":5,"leaseSeconds":180}', 480, 1),
        ROW('jobPortraitRecover', '【岗位】回收画像超时任务', '4 * * * * ?', '{"limit":50,"maxAttempts":3}', 60, 1),
        ROW('knowledgeAutoReview', '【知识库】自动审核与归一', '10 0/3 * * * ?', '{"limit":50}', 300, 1),
        ROW('knowledgeRefresh', '【知识库】刷新受影响对象', '50 * * * * ?', '{"limit":500}', 300, 1),
        ROW('resumeSearchRefresh', '【简历】同步已确认档案至 ES', '2/30 * * * * ?', '{"limit":50}', 120, 1),
        ROW('talentSearchRefresh', '【人才】同步档案和经历至 ES', '10 0/5 * * * ?', '{"limit":50}', 120, 1),
        ROW('jobSearchRefresh', '【岗位】同步岗位和条款至 ES', '25 0/5 * * * ?', '{"limit":50}', 120, 1),
        ROW('vectorSearchRefresh', '【检索】对账并修复 Milvus 向量', '7 1/10 * * * ?', '{"limit":32}', 300, 1),
        ROW('searchStreamConsume', '【检索】消费 Redis 变更并同步 ES 和向量', '0/5 * * * * ?', '{"limit":50}', 180, 1),
        ROW('recommendationWindowRefresh', '【推荐】刷新变更岗位、检查缺额和恢复失败批次', '37 * * * * ?', '{"limit":50}', 180, 1)
) AS seed (handler, title, cron, params, timeout_seconds, enabled)
LEFT JOIN xxl_job_info AS existing
    ON existing.job_group = @xxl_group
   AND existing.executor_handler = CONVERT(seed.handler USING ascii)
WHERE @xxl_group IS NOT NULL AND existing.id IS NULL;

SET @xxl_added = ROW_COUNT();
COMMIT;
DO RELEASE_LOCK(@xxl_lock);
SELECT CASE
    WHEN COALESCE(@xxl_acquired, 0) <> 1 THEN '未取得安装锁，请稍后重试'
    WHEN @xxl_group IS NULL THEN '执行器分组未唯一确定，请核对 AppName'
    ELSE '安装完成'
END AS result, @xxl_added AS added;
