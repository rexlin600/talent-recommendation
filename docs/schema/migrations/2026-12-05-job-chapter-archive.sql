-- 继 2026-12-05-job-business-sections.sql 执行。先暂停职位写入并备份。
-- 同时兼容曾执行 2026-12-05-job-merge-sections.sql 的库。
-- 先完整写入暂存表并校验，最后一次原子换表。来源、原文和档案快照无需改写。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

DROP PROCEDURE IF EXISTS migrate_job_chapter_archive;
DELIMITER //
CREATE PROCEDURE migrate_job_chapter_archive()
migration: BEGIN
  DECLARE lock_name VARCHAR(64);
  DECLARE legacy_process BOOLEAN;
  DECLARE expected_parent_count INT DEFAULT 0;
  DECLARE next_basic_id BIGINT UNSIGNED;
  DECLARE next_recruiting_id BIGINT UNSIGNED;
  DECLARE next_qualification_id BIGINT UNSIGNED;
  DECLARE next_compensation_id BIGINT UNSIGNED;
  DECLARE next_process_id BIGINT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    DO RELEASE_LOCK(lock_name);
    RESIGNAL;
  END;

  SET lock_name = CONCAT('job-chapter-', LEFT(SHA2(DATABASE(), 256), 40));
  IF COALESCE(GET_LOCK(lock_name, 0), 0) <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '同一职位库正在迁移。';
  END IF;

  SELECT COUNT(*) INTO expected_parent_count FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('job_work_address', 'job_interview', 'job_employment_plan');
  IF expected_parent_count = 3 AND NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE()
      AND ((TABLE_NAME = 'job_basic' AND COLUMN_NAME = 'work_city')
        OR (TABLE_NAME = 'job_recruiting' AND COLUMN_NAME = 'planned_headcount'))
  ) AND (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME IN ('job_duty', 'job_interview_round', 'job_onboarding')) = 3
      AND NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
        AND TABLE_NAME = 'job_process_step') THEN
    -- 上次换表成功后即使中断，仍能处理旧版本队列。
    UPDATE job_portrait_build SET state = 5, locked_by = NULL, lease_expire_at = NULL,
      finished_at = COALESCE(finished_at, CURRENT_TIMESTAMP(3))
      WHERE state IN (1, 2) AND is_deleted = 0 AND producer_version <> 'job-portrait-v6';
    DO RELEASE_LOCK(lock_name);
    LEAVE migration;
  END IF;

  SET legacy_process = EXISTS (SELECT 1 FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_process_step');
  IF expected_parent_count <> 0 OR (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND ((TABLE_NAME = 'job_basic' AND COLUMN_NAME = 'work_city')
        OR (TABLE_NAME = 'job_recruiting' AND COLUMN_NAME = 'planned_headcount'))) <> 2
    OR (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME IN ('job_duty', 'job_interview_round', 'job_onboarding')) <> IF(legacy_process, 0, 3)
    OR (legacy_process AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_basic' AND COLUMN_NAME = 'responsibilities'))
    OR EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME IN ('archive_chapter_job_basic_20261205', 'archive_chapter_job_recruiting_20261205',
        'archive_chapter_job_compensation_20261205', 'archive_chapter_job_qualification_20261205',
        'archive_chapter_job_process_step_20261205')) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '请核对职位业务明细迁移或旧表归档状态。';
  END IF;

  -- 保留仍有效的旧主键，以及旧表已使用过的自增编号范围。
  SET SESSION information_schema_stats_expiry = 0;
  SELECT COALESCE(AUTO_INCREMENT, 1) INTO next_basic_id FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_basic';
  SELECT COALESCE(AUTO_INCREMENT, 1) INTO next_recruiting_id FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_recruiting';
  SELECT COALESCE(AUTO_INCREMENT, 1) INTO next_qualification_id FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_qualification';
  SELECT COALESCE(AUTO_INCREMENT, 1) INTO next_compensation_id FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_compensation';
  IF legacy_process THEN
    SELECT COALESCE(AUTO_INCREMENT, 1) INTO next_process_id FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_process_step';
  END IF;

  DROP TABLE IF EXISTS stage_chapter_job_basic, stage_chapter_job_recruiting,
    stage_chapter_job_compensation, stage_chapter_job_qualification, stage_chapter_job_work_address,
    stage_chapter_job_interview, stage_chapter_job_employment_plan, stage_chapter_job_duty,
    stage_chapter_job_interview_round, stage_chapter_job_onboarding;
  CREATE TABLE stage_chapter_job_basic (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    title VARCHAR(192) NULL COMMENT '职位名称',
    title_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准职位编码',
    source_job_no VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '来源职位编号',
    job_category_path JSON NULL COMMENT '职位类型层级路径，字符串数组',
    company_id BIGINT NULL COMMENT '用人单位 ID',
    company_name VARCHAR(192) NULL COMMENT '用人单位名称',
    industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准行业编码',
    employment_type TINYINT UNSIGNED NULL COMMENT '雇佣类型 1 全职、2 兼职、3 实习、4 合同用工',
    work_mode TINYINT UNSIGNED NULL COMMENT '办公方式 1 现场、2 混合、3 远程',
    position_coefficient DECIMAL(8,4) NULL COMMENT '职位系数',
    performance_coefficient DECIMAL(8,4) NULL COMMENT '绩效系数',
    planned_headcount INT UNSIGNED NULL COMMENT '本版本计划招聘人数',
    urgency TINYINT UNSIGNED NULL COMMENT '紧急程度 1 普通、2 紧急、3 特急',
    recruitment_purpose TINYINT UNSIGNED NULL COMMENT '招聘性质 1 实际需求、2 人才储备',
    expected_start_date DATE NULL COMMENT '预计到岗日期',
    job_notes TEXT NULL COMMENT '其他职位备注',
    keywords JSON NULL COMMENT '职位关键词，字符串数组',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_basic_job (job_id),
    CONSTRAINT ck_chapter_basic_urgency CHECK (urgency IN (1, 2, 3)),
    CONSTRAINT ck_chapter_basic_recruitment_purpose CHECK (recruitment_purpose IN (1, 2)),
    CONSTRAINT ck_chapter_basic_employment_type CHECK (employment_type IN (1, 2, 3, 4)),
    CONSTRAINT ck_chapter_basic_work_mode CHECK (work_mode IN (1, 2, 3)),
    CONSTRAINT ck_chapter_basic_position_coefficient CHECK (position_coefficient >= 0),
    CONSTRAINT ck_chapter_basic_performance_coefficient CHECK (performance_coefficient >= 0),
    CONSTRAINT ck_chapter_basic_category_path CHECK (JSON_TYPE(job_category_path) = 'ARRAY'),
    CONSTRAINT ck_chapter_basic_keywords CHECK (JSON_TYPE(keywords) = 'ARRAY'),
    KEY idx_job_basic_title (title, is_deleted)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位基本信息、用工方式与招聘计划';

  CREATE TABLE stage_chapter_job_recruiting (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '招聘状态 1 草稿、2 招聘中、3 暂停、4 已关闭、5 已满员',
    open_headcount INT UNSIGNED NULL COMMENT '当前待招人数',
    headcount_change_note TEXT NULL COMMENT '最近一次待招人数调整说明',
    recruiting_started_on DATE NULL COMMENT '本轮招聘开始日期',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_recruiting_job (job_id),
    KEY idx_job_recruiting_status (status, is_deleted, job_id),
    CONSTRAINT ck_chapter_recruiting_status CHECK (status IN (1, 2, 3, 4, 5))
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位招聘执行状态与当前缺口';

  CREATE TABLE stage_chapter_job_compensation LIKE job_compensation;
  CREATE TABLE stage_chapter_job_qualification LIKE job_qualification;

  CREATE TABLE stage_chapter_job_work_address (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    work_city VARCHAR(128) NULL COMMENT '工作城市',
    work_city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '工作城市行政区划代码',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_work_address_job (job_id),
    KEY idx_job_work_address_city (work_city_code, is_deleted, job_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='工作地址章节主表与城市摘要';

  CREATE TABLE stage_chapter_job_interview (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    process_summary TEXT NULL COMMENT '跨轮次的统一面试说明',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_interview_job (job_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='面试流程章节主表';

  CREATE TABLE stage_chapter_job_employment_plan (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    summary_text TEXT NULL COMMENT '跨用工阶段的统一说明',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_employment_plan_job (job_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='试用、试岗和培训章节主表';

  IF legacy_process THEN
    CREATE TABLE stage_chapter_job_duty (
      id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
      job_id BIGINT NOT NULL COMMENT '所属职位 ID',
      summary_text TEXT NULL COMMENT '岗位摘要',
      responsibilities TEXT NULL COMMENT '工作职责',
      work_context JSON NULL COMMENT '工作场景',
      created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
      created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
      updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
      updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
      is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
      PRIMARY KEY (id),
      UNIQUE KEY uk_job_duty_job (job_id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位职责、摘要和工作场景';

    CREATE TABLE stage_chapter_job_interview_round (
      id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
      job_id BIGINT NOT NULL COMMENT '所属职位 ID，对应 job_interview.job_id',
      round_no SMALLINT UNSIGNED NOT NULL COMMENT '面试轮次 从 1 起算',
      mode TINYINT UNSIGNED NULL COMMENT '面试方式 1 现场、2 视频、3 电话',
      interviewer_role VARCHAR(128) NULL COMMENT '面试官角色',
      location_text VARCHAR(300) NULL COMMENT '面试地点或会议入口说明',
      schedule_text VARCHAR(300) NULL COMMENT '面试预约和时间说明',
      feedback_days SMALLINT UNSIGNED NULL COMMENT '反馈天数 0 为当天',
      materials TEXT NULL COMMENT '面试材料',
      notes TEXT NULL COMMENT '面试补充说明',
      created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
      created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
      updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
      updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
      is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
      PRIMARY KEY (id),
      UNIQUE KEY uk_job_interview_round_job (job_id, round_no),
      CONSTRAINT ck_job_interview_round_no CHECK (round_no > 0),
      CONSTRAINT ck_job_interview_round_mode CHECK (mode IN (1, 2, 3))
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始职位事实的面试轮次';

    CREATE TABLE stage_chapter_job_onboarding (
      id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
      job_id BIGINT NOT NULL COMMENT '所属职位 ID',
      need_offer TINYINT UNSIGNED NULL COMMENT '是否需发 Offer 0 否、1 是',
      materials TEXT NULL COMMENT '入职材料清单及说明',
      notes TEXT NULL COMMENT '入职补充说明',
      created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
      created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
      updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
      updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
      is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
      PRIMARY KEY (id),
      UNIQUE KEY uk_job_onboarding_job (job_id),
      CONSTRAINT ck_job_onboarding_need_offer CHECK (need_offer IN (0, 1))
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始职位事实的入职条件与材料';

  END IF;

  SET @chapter_identity_sql = CONCAT('ALTER TABLE stage_chapter_job_basic AUTO_INCREMENT = ', next_basic_id);
  PREPARE chapter_identity FROM @chapter_identity_sql;
  EXECUTE chapter_identity;
  DEALLOCATE PREPARE chapter_identity;
  SET @chapter_identity_sql = CONCAT('ALTER TABLE stage_chapter_job_recruiting AUTO_INCREMENT = ', next_recruiting_id);
  PREPARE chapter_identity FROM @chapter_identity_sql;
  EXECUTE chapter_identity;
  DEALLOCATE PREPARE chapter_identity;
  SET @chapter_identity_sql = CONCAT('ALTER TABLE stage_chapter_job_compensation AUTO_INCREMENT = ', next_compensation_id);
  PREPARE chapter_identity FROM @chapter_identity_sql;
  EXECUTE chapter_identity;
  DEALLOCATE PREPARE chapter_identity;
  SET @chapter_identity_sql = CONCAT('ALTER TABLE stage_chapter_job_qualification AUTO_INCREMENT = ', next_qualification_id);
  PREPARE chapter_identity FROM @chapter_identity_sql;
  EXECUTE chapter_identity;
  DEALLOCATE PREPARE chapter_identity;
  IF legacy_process THEN
    SET @chapter_identity_sql = CONCAT('ALTER TABLE stage_chapter_job_interview_round AUTO_INCREMENT = ', next_process_id);
    PREPARE chapter_identity FROM @chapter_identity_sql;
    EXECUTE chapter_identity;
    DEALLOCATE PREPARE chapter_identity;
    SET @chapter_identity_sql = CONCAT('ALTER TABLE stage_chapter_job_onboarding AUTO_INCREMENT = ', next_process_id);
    PREPARE chapter_identity FROM @chapter_identity_sql;
    EXECUTE chapter_identity;
    DEALLOCATE PREPARE chapter_identity;
  END IF;

  START TRANSACTION WITH CONSISTENT SNAPSHOT;

  INSERT INTO stage_chapter_job_basic (
    id, job_id, title, title_concept_code, source_job_no, job_category_path, company_id, company_name,
    industry_concept_code, employment_type, work_mode, position_coefficient, performance_coefficient,
    planned_headcount, urgency, recruitment_purpose, expected_start_date, job_notes, keywords,
    created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    b.id, b.job_id, b.title, b.title_concept_code, b.source_job_no, b.job_category_path, b.company_id,
    b.company_name, b.industry_concept_code, b.employment_type, b.work_mode, b.position_coefficient,
    b.performance_coefficient, IF(b.is_deleted = 0, r.planned_headcount, NULL), IF(b.is_deleted = 0,
    r.urgency, NULL), IF(b.is_deleted = 0, r.recruitment_purpose, NULL), IF(b.is_deleted = 0,
    r.expected_start_date, NULL), b.job_notes, b.keywords, b.created_by, b.created_at, b.updated_by,
    b.updated_at, b.is_deleted
  FROM job_basic b LEFT JOIN job_recruiting r ON r.job_id = b.job_id AND r.is_deleted = 0
  WHERE b.is_deleted = 0 OR r.id IS NULL OR NOT (r.planned_headcount IS NOT NULL OR r.urgency IS NOT NULL OR r.recruitment_purpose IS NOT NULL OR r.expected_start_date IS NOT NULL);

  INSERT INTO stage_chapter_job_basic (
    job_id, planned_headcount, urgency, recruitment_purpose, expected_start_date, created_by,
    created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    r.job_id, r.planned_headcount, r.urgency, r.recruitment_purpose, r.expected_start_date,
    r.created_by, r.created_at, r.updated_by, r.updated_at, r.is_deleted
  FROM job_recruiting r LEFT JOIN job_basic b ON b.job_id = r.job_id AND b.is_deleted = 0
  WHERE r.is_deleted = 0 AND b.id IS NULL AND (r.planned_headcount IS NOT NULL OR r.urgency IS NOT NULL OR r.recruitment_purpose IS NOT NULL OR r.expected_start_date IS NOT NULL);

  INSERT INTO stage_chapter_job_recruiting (
    id, job_id, status, open_headcount, headcount_change_note, recruiting_started_on, created_by,
    created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    r.id, r.job_id, r.status, r.open_headcount, r.headcount_change_note, r.recruiting_started_on,
    r.created_by, r.created_at, r.updated_by, r.updated_at, r.is_deleted
  FROM job_recruiting r;

  INSERT INTO stage_chapter_job_work_address (
    job_id, work_city, work_city_code, created_by, created_at, updated_by, updated_at
  )
  SELECT
    j.id, b.work_city, b.work_city_code, COALESCE(b.created_by, j.created_by), COALESCE(b.created_at,
    j.created_at), COALESCE(b.updated_by, j.updated_by), COALESCE(b.updated_at, j.updated_at)
  FROM job j LEFT JOIN job_basic b ON b.job_id = j.id AND b.is_deleted = 0
  WHERE b.work_city IS NOT NULL OR b.work_city_code IS NOT NULL OR EXISTS (
    SELECT 1 FROM job_work_location d WHERE d.job_id = j.id AND d.is_deleted = 0
  );

  INSERT INTO stage_chapter_job_compensation
  SELECT p.* FROM job_compensation p
  WHERE p.is_deleted = 0 OR NOT EXISTS (
    SELECT 1 FROM job_compensation_item d WHERE d.job_id = p.job_id AND d.is_deleted = 0
  );

  INSERT INTO stage_chapter_job_compensation (
    job_id, created_by, created_at, updated_by, updated_at
  )
  SELECT
    j.id, j.created_by, j.created_at, j.updated_by, j.updated_at
  FROM job j LEFT JOIN job_compensation p ON p.job_id = j.id AND p.is_deleted = 0
  WHERE p.id IS NULL AND EXISTS (SELECT 1 FROM job_compensation_item d WHERE d.job_id = j.id AND d.is_deleted = 0);

  INSERT INTO stage_chapter_job_qualification
  SELECT p.* FROM job_qualification p
  WHERE p.is_deleted = 0 OR NOT EXISTS (
    SELECT 1 FROM job_requirement d WHERE d.job_id = p.job_id AND d.is_deleted = 0
  );

  INSERT INTO stage_chapter_job_qualification (
    job_id, created_by, created_at, updated_by, updated_at
  )
  SELECT
    j.id, j.created_by, j.created_at, j.updated_by, j.updated_at
  FROM job j LEFT JOIN job_qualification p ON p.job_id = j.id AND p.is_deleted = 0
  WHERE p.id IS NULL AND EXISTS (SELECT 1 FROM job_requirement d WHERE d.job_id = j.id AND d.is_deleted = 0);

  INSERT INTO stage_chapter_job_employment_plan (
    job_id, created_by, created_at, updated_by, updated_at
  )
  SELECT
    j.id, j.created_by, j.created_at, j.updated_by, j.updated_at
  FROM job j WHERE EXISTS (SELECT 1 FROM job_employment_stage d WHERE d.job_id = j.id AND d.is_deleted = 0);

  IF legacy_process THEN
    -- 临时合表曾把职责压进基本信息，也把原有入职记录换到共用主键空间。
    -- 已有步骤主键沿用；历史快照和旧版证据继续用档案当时保存的键。
    INSERT INTO stage_chapter_job_duty (
      job_id, summary_text, responsibilities, work_context, created_by, created_at, updated_by,
      updated_at, is_deleted
    )
    SELECT
      b.job_id, b.summary_text, b.responsibilities, b.work_context, b.created_by, b.created_at,
      b.updated_by, b.updated_at, b.is_deleted
    FROM job_basic b WHERE b.summary_text IS NOT NULL OR b.responsibilities IS NOT NULL OR b.work_context IS NOT NULL;

    INSERT INTO stage_chapter_job_interview_round (
      id, job_id, round_no, mode, interviewer_role, location_text, schedule_text, feedback_days,
      materials, notes, created_by, created_at, updated_by, updated_at, is_deleted
    )
    SELECT
      p.id, p.job_id, p.step_no, p.mode, p.interviewer_role, p.location_text, p.schedule_text,
      p.feedback_days, p.materials, p.notes, p.created_by, p.created_at, p.updated_by, p.updated_at,
      p.is_deleted
    FROM job_process_step p WHERE p.step_type = 1;

    INSERT INTO stage_chapter_job_onboarding (
      id, job_id, need_offer, materials, notes, created_by, created_at, updated_by, updated_at,
      is_deleted
    )
    SELECT
      p.id, p.job_id, p.need_offer, p.materials, p.notes, p.created_by, p.created_at, p.updated_by,
      p.updated_at, p.is_deleted
    FROM job_process_step p WHERE p.step_type = 2;

    INSERT INTO stage_chapter_job_interview (
      job_id, created_by, created_at, updated_by, updated_at
    )
    SELECT
      j.id, j.created_by, j.created_at, j.updated_by, j.updated_at
    FROM job j WHERE EXISTS (
      SELECT 1 FROM stage_chapter_job_interview_round d WHERE d.job_id = j.id AND d.is_deleted = 0
    );

  ELSE
    -- 主迁移保留生效中的职责、面试轮次和入职表及其全部编号。
    INSERT INTO stage_chapter_job_interview (
      job_id, created_by, created_at, updated_by, updated_at
    )
    SELECT
      j.id, j.created_by, j.created_at, j.updated_by, j.updated_at
    FROM job j WHERE EXISTS (SELECT 1 FROM job_interview_round d WHERE d.job_id = j.id AND d.is_deleted = 0);

  END IF;

  IF (SELECT COUNT(*) FROM stage_chapter_job_recruiting) <> (SELECT COUNT(*) FROM job_recruiting)
    OR EXISTS (SELECT 1 FROM job_basic b LEFT JOIN stage_chapter_job_basic n ON n.job_id = b.job_id AND n.id = b.id
      WHERE b.is_deleted = 0 AND (n.id IS NULL OR NOT (BINARY n.title <=> BINARY b.title)))
    OR EXISTS (SELECT 1 FROM job_basic b LEFT JOIN stage_chapter_job_work_address a ON a.job_id = b.job_id
      WHERE b.is_deleted = 0 AND (b.work_city IS NOT NULL OR b.work_city_code IS NOT NULL)
        AND (a.id IS NULL OR NOT (BINARY a.work_city <=> BINARY b.work_city)
          OR NOT (a.work_city_code <=> b.work_city_code)))
    OR EXISTS (SELECT 1 FROM job_recruiting r LEFT JOIN stage_chapter_job_basic n
      ON n.job_id = r.job_id AND n.is_deleted = 0
      WHERE r.is_deleted = 0 AND NOT ((n.planned_headcount <=> r.planned_headcount)
        AND (n.urgency <=> r.urgency) AND (n.recruitment_purpose <=> r.recruitment_purpose)
        AND (n.expected_start_date <=> r.expected_start_date)))
    OR EXISTS (SELECT 1 FROM job_work_location d LEFT JOIN stage_chapter_job_work_address n
      ON n.job_id = d.job_id AND n.is_deleted = 0 WHERE d.is_deleted = 0 AND n.id IS NULL)
    OR EXISTS (SELECT 1 FROM job_compensation_item d LEFT JOIN stage_chapter_job_compensation n
      ON n.job_id = d.job_id AND n.is_deleted = 0 WHERE d.is_deleted = 0 AND n.id IS NULL)
    OR EXISTS (SELECT 1 FROM job_requirement d LEFT JOIN stage_chapter_job_qualification n
      ON n.job_id = d.job_id AND n.is_deleted = 0 WHERE d.is_deleted = 0 AND n.id IS NULL)
    OR EXISTS (SELECT 1 FROM job_employment_stage d LEFT JOIN stage_chapter_job_employment_plan n
      ON n.job_id = d.job_id AND n.is_deleted = 0 WHERE d.is_deleted = 0 AND n.id IS NULL)
  THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '职位章节字段或主表与明细关系校验失败。';
  END IF;

  IF legacy_process THEN
    IF (SELECT COUNT(*) FROM job_process_step WHERE step_type = 1) <> (SELECT COUNT(*) FROM stage_chapter_job_interview_round)
      OR (SELECT COUNT(*) FROM job_process_step WHERE step_type = 2) <> (SELECT COUNT(*) FROM stage_chapter_job_onboarding)
      OR EXISTS (SELECT 1 FROM stage_chapter_job_interview_round d LEFT JOIN stage_chapter_job_interview n
        ON n.job_id = d.job_id AND n.is_deleted = 0 WHERE d.is_deleted = 0 AND n.id IS NULL)
      OR EXISTS (SELECT 1 FROM job_recruiting_contact c JOIN job j ON j.id = c.job_id AND j.is_deleted = 0
        LEFT JOIN stage_chapter_job_interview_round n ON n.job_id = c.job_id AND n.round_no = c.interview_round_no
          AND n.is_deleted = 0 WHERE c.is_deleted = 0 AND c.interview_round_no IS NOT NULL AND n.id IS NULL) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '面试、入职或联系人轮次校验失败。';
    END IF;
  ELSEIF EXISTS (SELECT 1 FROM job_interview_round d LEFT JOIN stage_chapter_job_interview n
             ON n.job_id = d.job_id AND n.is_deleted = 0 WHERE d.is_deleted = 0 AND n.id IS NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '历史面试轮次找不到章节主表。';
  END IF;
  COMMIT;

  IF legacy_process THEN
    RENAME TABLE
      job_basic TO archive_chapter_job_basic_20261205,
      job_recruiting TO archive_chapter_job_recruiting_20261205,
      job_compensation TO archive_chapter_job_compensation_20261205,
      job_qualification TO archive_chapter_job_qualification_20261205,
      stage_chapter_job_basic TO job_basic,
      stage_chapter_job_recruiting TO job_recruiting,
      stage_chapter_job_compensation TO job_compensation,
      stage_chapter_job_qualification TO job_qualification,
      stage_chapter_job_work_address TO job_work_address,
      stage_chapter_job_interview TO job_interview,
      stage_chapter_job_employment_plan TO job_employment_plan,
      job_process_step TO archive_chapter_job_process_step_20261205,
      stage_chapter_job_duty TO job_duty,
      stage_chapter_job_interview_round TO job_interview_round,
      stage_chapter_job_onboarding TO job_onboarding;
  ELSE
    RENAME TABLE
      job_basic TO archive_chapter_job_basic_20261205,
      job_recruiting TO archive_chapter_job_recruiting_20261205,
      job_compensation TO archive_chapter_job_compensation_20261205,
      job_qualification TO archive_chapter_job_qualification_20261205,
      stage_chapter_job_basic TO job_basic,
      stage_chapter_job_recruiting TO job_recruiting,
      stage_chapter_job_compensation TO job_compensation,
      stage_chapter_job_qualification TO job_qualification,
      stage_chapter_job_work_address TO job_work_address,
      stage_chapter_job_interview TO job_interview,
      stage_chapter_job_employment_plan TO job_employment_plan;
  END IF;

  -- 保留已发布的画像与证据；旧链路排队和租约在恢复服务前作废。
  UPDATE job_portrait_build SET state = 5, locked_by = NULL, lease_expire_at = NULL,
    finished_at = COALESCE(finished_at, CURRENT_TIMESTAMP(3))
    WHERE state IN (1, 2) AND is_deleted = 0 AND producer_version <> 'job-portrait-v6';
  DO RELEASE_LOCK(lock_name);
END//
DELIMITER ;

CALL migrate_job_chapter_archive();
DROP PROCEDURE migrate_job_chapter_archive;
