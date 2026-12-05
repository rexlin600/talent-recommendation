-- 继 2026-12-05-job-business-sections.sql 执行。先暂停职位写入并备份。
-- 以单次 RENAME TABLE 切换。旧基本信息、职责、面试、入职表归档，解析快照不需重写。
-- 已发布画像、旧证据和职位版本保持可追溯。迁移可重跑。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

DROP PROCEDURE IF EXISTS merge_job_business_sections;
DELIMITER //
CREATE PROCEDURE merge_job_business_sections()
BEGIN
  DECLARE lock_name VARCHAR(64);
  DECLARE first_basic_id BIGINT UNSIGNED;
  DECLARE first_process_id BIGINT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    DO RELEASE_LOCK(lock_name);
    RESIGNAL;
  END;

  SET lock_name = CONCAT('job-merge-', LEFT(SHA2(DATABASE(), 256), 40));
  IF COALESCE(GET_LOCK(lock_name, 0), 0) <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '同一职位库正在迁移。';
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_duty') THEN
    IF (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME IN ('job_basic', 'job_interview_round', 'job_onboarding')) <> 3
      OR EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
        AND TABLE_NAME IN ('job_process_step', 'archive_merged_job_basic_20261205',
          'archive_merged_job_duty_20261205', 'archive_merged_job_interview_round_20261205',
          'archive_merged_job_onboarding_20261205')) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '请核对职位业务明细迁移或旧表归档状态。';
    END IF;

    IF EXISTS (
      SELECT 1 FROM job_duty d LEFT JOIN job j ON j.id = d.job_id WHERE d.is_deleted = 0 AND j.id IS NULL
    ) OR EXISTS (
      SELECT 1 FROM job_interview_round i LEFT JOIN job j ON j.id = i.job_id
      WHERE i.is_deleted = 0 AND j.id IS NULL
    ) OR EXISTS (
      SELECT 1 FROM job_onboarding o LEFT JOIN job j ON j.id = o.job_id
      WHERE o.is_deleted = 0 AND j.id IS NULL
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '旧职责、面试或入职记录缺少所属职位。';
    END IF;

    -- 招聘环节共用主键序列。所有旧面试 ID 保留，入职步骤从两个旧序列之后分配。
    SELECT COALESCE(MAX(AUTO_INCREMENT), 1) INTO first_basic_id FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_basic';
    SELECT COALESCE(MAX(AUTO_INCREMENT), 1) INTO first_process_id FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('job_interview_round', 'job_onboarding');

    DROP TABLE IF EXISTS stage_merge_job_basic, stage_merge_job_process_step;
    CREATE TABLE stage_merge_job_basic LIKE job_basic;
    ALTER TABLE stage_merge_job_basic
      ADD COLUMN summary_text TEXT NULL COMMENT '岗位摘要' AFTER keywords,
      ADD COLUMN responsibilities TEXT NULL COMMENT '工作职责' AFTER summary_text,
      ADD COLUMN work_context JSON NULL COMMENT '工作场景' AFTER responsibilities,
      COMMENT = '职位基本信息、职责与工作场景';

    CREATE TABLE stage_merge_job_process_step (
      id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
      job_id BIGINT NOT NULL COMMENT '所属职位 ID',
      step_type TINYINT UNSIGNED NOT NULL COMMENT '招聘环节 1 面试、2 入职',
      step_no SMALLINT UNSIGNED NOT NULL COMMENT '面试轮次从 1 起，入职固定为 1',
      mode TINYINT UNSIGNED NULL COMMENT '面试方式 1 现场、2 视频、3 电话',
      interviewer_role VARCHAR(128) NULL COMMENT '面试官角色',
      location_text VARCHAR(300) NULL COMMENT '面试地点或会议入口说明',
      schedule_text VARCHAR(300) NULL COMMENT '面试预约和时间说明',
      feedback_days SMALLINT UNSIGNED NULL COMMENT '反馈天数 0 为当天',
      need_offer TINYINT UNSIGNED NULL COMMENT '入职是否需发 Offer 0 否、1 是',
      materials TEXT NULL COMMENT '面试或入职材料',
      notes TEXT NULL COMMENT '环节补充说明',
      created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
      created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
      updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
      updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
      is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
      PRIMARY KEY (id),
      UNIQUE KEY uk_job_process_step_job (job_id, step_type, step_no),
      CONSTRAINT ck_job_process_step_type CHECK (step_type IN (1, 2)),
      CONSTRAINT ck_job_process_step_no CHECK (step_no > 0 AND (step_type <> 2 OR step_no = 1)),
      CONSTRAINT ck_job_process_step_mode CHECK (mode IN (1, 2, 3)),
      CONSTRAINT ck_job_process_step_need_offer CHECK (need_offer IN (0, 1)),
      CONSTRAINT ck_job_process_step_fields CHECK (
        (step_type = 1 AND need_offer IS NULL)
        OR (step_type = 2 AND mode IS NULL AND interviewer_role IS NULL AND location_text IS NULL
          AND schedule_text IS NULL AND feedback_days IS NULL)
      )
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位的面试轮次和入职环节';

    START TRANSACTION WITH CONSISTENT SNAPSHOT;

    INSERT INTO stage_merge_job_basic (
      id, job_id, title, title_concept_code, source_job_no, job_category_path, company_id,
      company_name, work_city, work_city_code, industry_concept_code, employment_type, work_mode,
      position_coefficient, performance_coefficient, job_notes, keywords, summary_text,
      responsibilities, work_context, created_by, created_at, updated_by, updated_at, is_deleted
    )
    SELECT
      b.id, b.job_id, IF(b.is_deleted <> 0 AND d.id IS NOT NULL, NULL, b.title), IF(b.is_deleted <> 0
      AND d.id IS NOT NULL, NULL, b.title_concept_code), IF(b.is_deleted <> 0 AND d.id IS NOT NULL,
      NULL, b.source_job_no), IF(b.is_deleted <> 0 AND d.id IS NOT NULL, NULL, b.job_category_path),
      IF(b.is_deleted <> 0 AND d.id IS NOT NULL, NULL, b.company_id), IF(b.is_deleted <> 0 AND d.id
      IS NOT NULL, NULL, b.company_name), IF(b.is_deleted <> 0 AND d.id IS NOT NULL, NULL,
      b.work_city), IF(b.is_deleted <> 0 AND d.id IS NOT NULL, NULL, b.work_city_code),
      IF(b.is_deleted <> 0 AND d.id IS NOT NULL, NULL, b.industry_concept_code), IF(b.is_deleted <> 0
      AND d.id IS NOT NULL, NULL, b.employment_type), IF(b.is_deleted <> 0 AND d.id IS NOT NULL,
      NULL, b.work_mode), IF(b.is_deleted <> 0 AND d.id IS NOT NULL, NULL, b.position_coefficient),
      IF(b.is_deleted <> 0 AND d.id IS NOT NULL, NULL, b.performance_coefficient), IF(b.is_deleted <>
      0 AND d.id IS NOT NULL, NULL, b.job_notes), IF(b.is_deleted <> 0 AND d.id IS NOT NULL, NULL,
      b.keywords), d.summary_text, d.responsibilities, d.work_context, IF(b.is_deleted <> 0 AND d.id
      IS NOT NULL, d.created_by, b.created_by), IF(b.is_deleted <> 0 AND d.id IS NOT NULL,
      d.created_at, b.created_at), IF(d.updated_at > b.updated_at, d.updated_by, b.updated_by),
      COALESCE(GREATEST(b.updated_at, d.updated_at), b.updated_at), IF(d.id IS NULL, b.is_deleted, 0)
    FROM job_basic b LEFT JOIN job_duty d ON d.job_id = b.job_id AND d.is_deleted = 0;

    INSERT INTO stage_merge_job_basic (
      id, job_id, summary_text, responsibilities, work_context, created_by, created_at, updated_by,
      updated_at, is_deleted
    )
    SELECT
      first_basic_id + ROW_NUMBER() OVER (ORDER BY d.id) - 1, d.job_id, d.summary_text,
      d.responsibilities, d.work_context, d.created_by, d.created_at, d.updated_by, d.updated_at,
      d.is_deleted
    FROM job_duty d LEFT JOIN job_basic b ON b.job_id = d.job_id
    WHERE d.is_deleted = 0 AND b.id IS NULL;

    INSERT INTO stage_merge_job_process_step (
      id, job_id, step_type, step_no, mode, interviewer_role, location_text, schedule_text,
      feedback_days, need_offer, materials, notes, created_by, created_at, updated_by, updated_at,
      is_deleted
    )
    SELECT
      i.id, i.job_id, 1, i.round_no, i.mode, i.interviewer_role, i.location_text, i.schedule_text,
      i.feedback_days, NULL, i.materials, i.notes, i.created_by, i.created_at, i.updated_by,
      i.updated_at, i.is_deleted
    FROM job_interview_round i;

    INSERT INTO stage_merge_job_process_step (
      id, step_type, step_no, job_id, need_offer, materials, notes, created_by, created_at,
      updated_by, updated_at, is_deleted
    )
    SELECT
      first_process_id + ROW_NUMBER() OVER (ORDER BY o.id) - 1, 2, 1, o.job_id, o.need_offer,
      o.materials, o.notes, o.created_by, o.created_at, o.updated_by, o.updated_at, o.is_deleted
    FROM job_onboarding o;

    IF (SELECT COUNT(*) FROM stage_merge_job_process_step WHERE step_type = 1)
        <> (SELECT COUNT(*) FROM job_interview_round)
      OR (SELECT COUNT(*) FROM stage_merge_job_process_step WHERE step_type = 2)
        <> (SELECT COUNT(*) FROM job_onboarding)
      OR (SELECT COUNT(*) FROM stage_merge_job_basic)
        <> (SELECT COUNT(*) FROM job_basic) + (SELECT COUNT(*) FROM job_duty d
          LEFT JOIN job_basic b ON b.job_id = d.job_id WHERE d.is_deleted = 0 AND b.id IS NULL)
      OR EXISTS (
        SELECT 1 FROM job_duty d LEFT JOIN stage_merge_job_basic b ON b.job_id = d.job_id AND b.is_deleted = 0
        WHERE d.is_deleted = 0 AND (b.id IS NULL OR NOT (BINARY d.summary_text <=> BINARY b.summary_text)
          OR NOT (BINARY d.responsibilities <=> BINARY b.responsibilities) OR NOT (d.work_context <=> b.work_context))
      ) OR EXISTS (
        SELECT 1 FROM job_recruiting_contact c JOIN job j ON j.id = c.job_id AND j.is_deleted = 0
        LEFT JOIN stage_merge_job_process_step s ON s.job_id = c.job_id AND s.step_type = 1
          AND s.step_no = c.interview_round_no AND s.is_deleted = 0
        WHERE c.is_deleted = 0 AND c.interview_round_no IS NOT NULL AND s.id IS NULL
      ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '合并后的职责、招聘环节或联系人轮次校验失败。';
    END IF;
    COMMIT;

    -- 保持已分配过的编号不被复用，即使旧表尾部的记录已删除。
    SET @job_merge_auto_increment = CONCAT('ALTER TABLE stage_merge_job_basic AUTO_INCREMENT = ', first_basic_id);
    PREPARE job_merge_statement FROM @job_merge_auto_increment;
    EXECUTE job_merge_statement;
    DEALLOCATE PREPARE job_merge_statement;
    SET @job_merge_auto_increment = CONCAT('ALTER TABLE stage_merge_job_process_step AUTO_INCREMENT = ', first_process_id);
    PREPARE job_merge_statement FROM @job_merge_auto_increment;
    EXECUTE job_merge_statement;
    DEALLOCATE PREPARE job_merge_statement;

    RENAME TABLE
      job_basic TO archive_merged_job_basic_20261205,
      job_duty TO archive_merged_job_duty_20261205,
      job_interview_round TO archive_merged_job_interview_round_20261205,
      job_onboarding TO archive_merged_job_onboarding_20261205,
      stage_merge_job_basic TO job_basic,
      stage_merge_job_process_step TO job_process_step;
  ELSEIF NOT EXISTS (SELECT 1 FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_process_step')
    OR NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_basic' AND COLUMN_NAME = 'responsibilities')
    OR EXISTS (SELECT 1 FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('job_interview_round', 'job_onboarding')) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '缺少旧版职位子表或已合并的职位结构。';
  END IF;

  -- 新构建使用基本信息表作为职责证据。历史 READY 构建保留原证据和版本 ID。
  UPDATE job_portrait_build
  SET state = 5, locked_by = NULL, lease_expire_at = NULL, finished_at = COALESCE(finished_at, CURRENT_TIMESTAMP(3))
  WHERE state IN (1, 2) AND is_deleted = 0 AND producer_version <> 'job-portrait-v5';
  DO RELEASE_LOCK(lock_name);
END//
DELIMITER ;

CALL merge_job_business_sections();
DROP PROCEDURE merge_job_business_sections;
