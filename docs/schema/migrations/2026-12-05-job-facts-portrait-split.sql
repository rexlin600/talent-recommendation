-- 迁移前暂停使用旧职位结构的 API 和任务进程。
-- 在 2026-12-05 导入台账和事实章节增量已执行的库运行。
-- 解析原表在交换后归档，原有事实、来源、成功快照与批次 ID 保留。
-- 本迁移可重跑。新建的画像表等待独立构建任务填充。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

DROP PROCEDURE IF EXISTS migrate_job_fact_portrait_split;
DELIMITER //
CREATE PROCEDURE migrate_job_fact_portrait_split()
BEGIN
  DECLARE lock_name VARCHAR(64);
  DECLARE legacy_batches DECIMAL(20,0) DEFAULT 0;
  DECLARE legacy_snapshots DECIMAL(20,0) DEFAULT 0;
  DECLARE expected_batches BIGINT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    DO RELEASE_LOCK(lock_name);
    RESIGNAL;
  END;

  SET lock_name = CONCAT('job-fact-split-', LEFT(SHA2(DATABASE(), 256), 40));
  IF COALESCE(GET_LOCK(lock_name, 0), 0) <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '另一进程正在迁移职位事实、画像及解析结构。';
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_parse_task'
      AND COLUMN_NAME = 'job_source_id'
  ) THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_source'
        AND COLUMN_NAME = 'import_batch_id'
    ) OR EXISTS (
      SELECT 1 FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE()
        AND TABLE_NAME IN (
          'archive_job_parse_task_attempt_20261205',
          'archive_job_parse_snapshot_20261205'
        )
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '无法识别待替换的职位解析旧结构，请核对前置迁移及归档。';
    END IF;

    IF EXISTS (
      SELECT 1 FROM job_parse_task t
      LEFT JOIN job_source s ON s.id = t.job_source_id
      LEFT JOIN job j ON j.id = s.job_id
      WHERE s.id IS NULL OR j.id IS NULL
    ) OR EXISTS (
      SELECT 1 FROM job_parse_snapshot s
      LEFT JOIN job_parse_task t ON t.id = s.parse_task_id
      WHERE t.id IS NULL
    ) OR EXISTS (
      SELECT 1 FROM job_source s
      LEFT JOIN job j ON j.id = s.job_id
      WHERE s.import_batch_id IS NOT NULL AND j.id IS NULL
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '旧解析记录缺少来源或职位，原表保留供核查。';
    END IF;

    IF EXISTS (
      SELECT s.import_batch_id FROM job_source s JOIN job j ON j.id = s.job_id
      WHERE s.import_batch_id IS NOT NULL
      GROUP BY s.import_batch_id
      HAVING COUNT(DISTINCT j.tenant_id) > 1
        OR COUNT(DISTINCT s.import_batch_key) <> 1
        OR COUNT(DISTINCT BINARY s.import_batch_label) + MAX(s.import_batch_label IS NULL) > 1
        OR COUNT(DISTINCT s.import_submitted_at) <> 1
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '同一历史批次的来源分组元数据不一致。';
    END IF;

    SELECT COALESCE(MAX(import_batch_id), 0) INTO legacy_batches FROM job_source;
    SELECT COALESCE(MAX(id), 0) INTO legacy_snapshots FROM job_parse_snapshot;
    IF legacy_batches + (
      SELECT COALESCE(MAX(s.id), 0) FROM job_source s
      WHERE s.import_batch_id IS NULL
        AND EXISTS (SELECT 1 FROM job_parse_task t WHERE t.job_source_id = s.id)
    ) >= 9223372036854775807 OR legacy_snapshots + (
      SELECT COALESCE(MAX(t.id), 0) FROM job_parse_task t
      WHERE NOT EXISTS (SELECT 1 FROM job_parse_snapshot s WHERE s.parse_task_id = t.id)
    ) >= 9223372036854775807 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '旧批次或快照 ID 过大，无法无冲突分配迁移编号。';
    END IF;

    SELECT COUNT(DISTINCT import_batch_id) + (
      SELECT COUNT(*) FROM job_source s
      WHERE s.import_batch_id IS NULL
        AND EXISTS (SELECT 1 FROM job_parse_task t WHERE t.job_source_id = s.id)
    ) INTO expected_batches FROM job_source;

    CREATE TABLE IF NOT EXISTS migrate_job_parse_task_20261205 (
      id BIGINT NOT NULL AUTO_INCREMENT COMMENT '解析批次主键',
      tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户 ID',
      batch_key VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '上传幂等键，单份录入可为空',
      batch_label VARCHAR(192) NULL COMMENT '批次展示名称',
      submitted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '批次提交时间',
      created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
      created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
      updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
      updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
      is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
      PRIMARY KEY (id),
      UNIQUE KEY uk_job_parse_task_key (tenant_id, batch_key),
      KEY idx_job_parse_task_submitted (tenant_id, is_deleted, submitted_at, id)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位解析批次任务';

    CREATE TABLE IF NOT EXISTS migrate_job_parse_snapshot_20261205 (
      id BIGINT NOT NULL AUTO_INCREMENT COMMENT '单份职位解析快照主键',
      parse_task_id BIGINT NOT NULL COMMENT '解析批次 ID',
      job_source_id BIGINT NOT NULL COMMENT '单份职位来源 ID',
      attempt_no SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '来源内尝试序号',
      status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '执行状态 1 待执行、2 执行中、3 成功、4 失败、5 已取消',
      parser_version VARCHAR(64) NOT NULL COMMENT '职位原文抽取或映射规则版本',
      model_version VARCHAR(64) NULL COMMENT '映射模型版本',
      locked_by VARCHAR(64) NULL COMMENT '租约持有者',
      lease_expire_at DATETIME(3) NULL COMMENT '租约到期时间',
      started_at DATETIME(3) NULL COMMENT '开始时间',
      finished_at DATETIME(3) NULL COMMENT '结束时间',
      failure_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '失败原因编码',
      failure_reason VARCHAR(1000) NULL COMMENT '失败说明',
      raw_text MEDIUMTEXT NULL COMMENT '该次提取的职位原文',
      parsed_json JSON NULL COMMENT '该次解析结果，未完成时可为空',
      field_confidence JSON NULL COMMENT '字段置信度',
      quality_status TINYINT UNSIGNED NULL COMMENT '质量状态 1 通过、2 待复核、3 阻断',
      quality_findings JSON NULL COMMENT '质量问题',
      created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
      created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
      updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
      updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
      is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
      PRIMARY KEY (id),
      UNIQUE KEY uk_job_parse_snapshot_attempt (job_source_id, attempt_no),
      KEY idx_job_parse_snapshot_task (parse_task_id, is_deleted, job_source_id, attempt_no),
      KEY idx_job_parse_snapshot_pick (status, is_deleted, lease_expire_at, id),
      CONSTRAINT ck_job_parse_snapshot_status CHECK (status IN (1, 2, 3, 4, 5)),
      CONSTRAINT ck_job_parse_snapshot_quality CHECK (quality_status IN (1, 2, 3))
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='单份职位的解析快照和执行详情';

    START TRANSACTION;
    DELETE FROM migrate_job_parse_snapshot_20261205;
    DELETE FROM migrate_job_parse_task_20261205;

    INSERT INTO migrate_job_parse_task_20261205
      (id, tenant_id, batch_key, batch_label, submitted_at,
       created_by, created_at, updated_by, updated_at)
    SELECT s.import_batch_id, j.tenant_id, s.import_batch_key, s.import_batch_label,
           s.import_submitted_at, s.created_by, s.import_submitted_at,
           s.created_by, s.import_submitted_at
    FROM (
      SELECT import_batch_id, MIN(id) AS representative_id FROM job_source
      WHERE import_batch_id IS NOT NULL GROUP BY import_batch_id
    ) cohort
    JOIN job_source s ON s.id = cohort.representative_id
    JOIN job j ON j.id = s.job_id;

    INSERT INTO migrate_job_parse_task_20261205
      (id, tenant_id, batch_key, batch_label, submitted_at,
       created_by, created_at, updated_by, updated_at)
    SELECT legacy_batches + s.id, j.tenant_id, NULL, NULL, s.received_at,
           s.created_by, s.created_at, s.created_by, s.created_at
    FROM job_source s JOIN job j ON j.id = s.job_id
    WHERE s.import_batch_id IS NULL
      AND EXISTS (SELECT 1 FROM job_parse_task t WHERE t.job_source_id = s.id);

    INSERT INTO migrate_job_parse_snapshot_20261205
      (id, parse_task_id, job_source_id, attempt_no, status, parser_version, model_version,
       locked_by, lease_expire_at, started_at, finished_at, failure_code, failure_reason,
       raw_text, parsed_json, field_confidence, quality_status, quality_findings,
       created_by, created_at, updated_by, updated_at, is_deleted)
    SELECT COALESCE(r.id, legacy_snapshots + t.id),
           COALESCE(s.import_batch_id, legacy_batches + s.id),
           t.job_source_id, t.attempt_no, t.status, t.parser_version, t.model_version,
           t.locked_by, t.lease_expire_at, t.started_at, t.finished_at,
           t.failure_code, t.failure_reason,
           r.raw_text, r.parsed_json, r.field_confidence, r.quality_status, r.quality_findings,
           t.created_by, t.created_at, COALESCE(r.updated_by, t.updated_by),
           GREATEST(t.updated_at, COALESCE(r.updated_at, t.updated_at)),
           GREATEST(t.is_deleted, COALESCE(r.is_deleted, 0))
    FROM job_parse_task t
    JOIN job_source s ON s.id = t.job_source_id
    LEFT JOIN job_parse_snapshot r ON r.parse_task_id = t.id;

    IF expected_batches <> (SELECT COUNT(*) FROM migrate_job_parse_task_20261205)
      OR (SELECT COUNT(*) FROM job_parse_task) <>
         (SELECT COUNT(*) FROM migrate_job_parse_snapshot_20261205)
      OR EXISTS (
        SELECT 1 FROM job_parse_snapshot existing
        LEFT JOIN migrate_job_parse_snapshot_20261205 staged ON staged.id = existing.id
        WHERE staged.id IS NULL
           OR NOT (BINARY staged.raw_text <=> BINARY existing.raw_text)
           OR NOT (staged.parsed_json <=> existing.parsed_json)
      ) OR EXISTS (
        SELECT 1 FROM migrate_job_parse_snapshot_20261205 d
        LEFT JOIN migrate_job_parse_task_20261205 t ON t.id = d.parse_task_id
        WHERE t.id IS NULL
      ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '批次或快照未完整迁移，保留旧表。';
    END IF;
    COMMIT;

    RENAME TABLE
      job_parse_task TO archive_job_parse_task_attempt_20261205,
      job_parse_snapshot TO archive_job_parse_snapshot_20261205,
      migrate_job_parse_task_20261205 TO job_parse_task,
      migrate_job_parse_snapshot_20261205 TO job_parse_snapshot;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_profile'
  ) THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_profile'
        AND COLUMN_NAME = 'job_category_path'
    ) OR EXISTS (
      SELECT 1 FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_fact'
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '旧职位明细缺少前置章节迁移或存在重名事实表。';
    END IF;

    ALTER TABLE job_profile
      CHANGE COLUMN profile_version fact_version INT UNSIGNED NOT NULL COMMENT '事实版本',
      CHANGE COLUMN base_profile_version base_fact_version INT UNSIGNED NULL COMMENT '基准事实版本',
      MODIFY COLUMN valid_until DATETIME(3) NULL COMMENT '职位事实有效截止时间',
      RENAME INDEX uk_job_profile_version TO uk_job_fact_version,
      RENAME INDEX idx_job_profile_snapshot TO idx_job_fact_snapshot,
      RENAME INDEX idx_job_profile_city_title TO idx_job_fact_city_title,
      DROP CHECK ck_job_profile_urgency,
      DROP CHECK ck_job_profile_recruitment_purpose,
      DROP CHECK ck_job_profile_employment_type,
      DROP CHECK ck_job_profile_work_mode,
      DROP CHECK ck_job_profile_position_coefficient,
      DROP CHECK ck_job_profile_performance_coefficient,
      DROP CHECK ck_job_profile_category_path,
      DROP CHECK ck_job_profile_keywords,
      ADD CONSTRAINT ck_job_fact_urgency CHECK (urgency IN (1, 2, 3)),
      ADD CONSTRAINT ck_job_fact_recruitment_purpose CHECK (recruitment_purpose IN (1, 2)),
      ADD CONSTRAINT ck_job_fact_employment_type CHECK (employment_type IN (1, 2, 3, 4)),
      ADD CONSTRAINT ck_job_fact_work_mode CHECK (work_mode IN (1, 2, 3)),
      ADD CONSTRAINT ck_job_fact_position_coefficient CHECK (position_coefficient >= 0),
      ADD CONSTRAINT ck_job_fact_performance_coefficient CHECK (performance_coefficient >= 0),
      ADD CONSTRAINT ck_job_fact_category_path CHECK (JSON_TYPE(job_category_path) = 'ARRAY'),
      ADD CONSTRAINT ck_job_fact_keywords CHECK (JSON_TYPE(keywords) = 'ARRAY'),
      COMMENT='职位原始事实版本，确认后冻结',
      RENAME TO job_fact;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job'
      AND COLUMN_NAME = 'current_profile_version'
  ) THEN
    ALTER TABLE job
      CHANGE COLUMN current_profile_version current_fact_version INT UNSIGNED NULL COMMENT '当前已确认事实版本',
      COMMENT='岗位及当前已确认事实指针';
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_requirement'
      AND COLUMN_NAME = 'job_profile_id'
  ) THEN
    ALTER TABLE job_requirement
      CHANGE COLUMN job_profile_id job_fact_id BIGINT NOT NULL COMMENT '职位事实 ID',
      COMMENT='原始职位资料明示或人工登记的结构化要求';
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_qualification'
      AND COLUMN_NAME = 'job_profile_id'
  ) THEN
    ALTER TABLE job_qualification
      CHANGE COLUMN job_profile_id job_fact_id BIGINT NOT NULL COMMENT '职位事实 ID',
      COMMENT='原始职位事实的补充任职条件',
      RENAME INDEX uk_job_qualification_profile TO uk_job_qualification_fact;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_work_location'
      AND COLUMN_NAME = 'job_profile_id'
  ) THEN
    ALTER TABLE job_work_location
      CHANGE COLUMN job_profile_id job_fact_id BIGINT NOT NULL COMMENT '职位事实 ID',
      COMMENT='原始职位事实的工作地点',
      RENAME INDEX uk_job_work_location_profile TO uk_job_work_location_fact;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_compensation_item'
      AND COLUMN_NAME = 'job_profile_id'
  ) THEN
    ALTER TABLE job_compensation_item
      CHANGE COLUMN job_profile_id job_fact_id BIGINT NOT NULL COMMENT '职位事实 ID',
      COMMENT='原始职位事实的薪资组成与福利',
      RENAME INDEX uk_job_compensation_item_profile TO uk_job_compensation_item_fact;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_employment_stage'
      AND COLUMN_NAME = 'job_profile_id'
  ) THEN
    ALTER TABLE job_employment_stage
      CHANGE COLUMN job_profile_id job_fact_id BIGINT NOT NULL COMMENT '职位事实 ID',
      COMMENT='原始职位事实的试用、试岗与培训条件',
      RENAME INDEX uk_job_employment_stage_profile TO uk_job_employment_stage_fact;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_onboarding'
      AND COLUMN_NAME = 'job_profile_id'
  ) THEN
    ALTER TABLE job_onboarding
      CHANGE COLUMN job_profile_id job_fact_id BIGINT NOT NULL COMMENT '职位事实 ID',
      COMMENT='原始职位事实的入职条件与材料',
      RENAME INDEX uk_job_onboarding_profile TO uk_job_onboarding_fact;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_interview_round'
      AND COLUMN_NAME = 'job_profile_id'
  ) THEN
    ALTER TABLE job_interview_round
      CHANGE COLUMN job_profile_id job_fact_id BIGINT NOT NULL COMMENT '职位事实 ID',
      COMMENT='原始职位事实的面试轮次',
      RENAME INDEX uk_job_interview_round_profile TO uk_job_interview_round_fact;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_recruiting_contact'
      AND COLUMN_NAME = 'job_profile_id'
  ) THEN
    ALTER TABLE job_recruiting_contact
      CHANGE COLUMN job_profile_id job_fact_id BIGINT NOT NULL COMMENT '职位事实 ID',
      MODIFY COLUMN interview_round_no SMALLINT UNSIGNED NULL COMMENT '同一事实版本下关联的面试轮次',
      COMMENT='原始职位事实的招聘联系人',
      RENAME INDEX uk_job_recruiting_contact_profile TO uk_job_recruiting_contact_fact;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_client'
      AND COLUMN_NAME = 'job_profile_id'
  ) THEN
    ALTER TABLE job_client
      CHANGE COLUMN job_profile_id job_fact_id BIGINT NOT NULL COMMENT '职位事实 ID',
      COMMENT='原始职位事实的客户与发布信息',
      RENAME INDEX uk_job_client_profile TO uk_job_client_fact;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_work_schedule'
      AND COLUMN_NAME = 'job_profile_id'
  ) THEN
    ALTER TABLE job_work_schedule
      CHANGE COLUMN job_profile_id job_fact_id BIGINT NOT NULL COMMENT '职位事实 ID',
      COMMENT='原始职位事实的工作时间和休息安排',
      RENAME INDEX uk_job_work_schedule_profile TO uk_job_work_schedule_fact;
  END IF;

  CREATE TABLE IF NOT EXISTS job_portrait (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '职位画像主键',
    job_id BIGINT NOT NULL COMMENT '职位 ID',
    job_fact_id BIGINT NOT NULL COMMENT '构建所用已确认事实版本 ID',
    portrait_version INT UNSIGNED NOT NULL COMMENT '同一职位内画像版本',
    input_digest BINARY(32) NOT NULL COMMENT '构建输入 SHA-256 摘要',
    model_version VARCHAR(96) NOT NULL COMMENT '独立画像推理模型版本',
    producer_version VARCHAR(64) NOT NULL COMMENT '画像提示词及校验版本',
    state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 排队、2 推理中、3 可用、4 失败、5 已替代',
    attempt_no SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '推理尝试次数',
    locked_by VARCHAR(64) NULL COMMENT '推理租约持有者',
    lease_expire_at DATETIME(3) NULL COMMENT '推理租约到期时间',
    started_at DATETIME(3) NULL COMMENT '推理开始时间',
    finished_at DATETIME(3) NULL COMMENT '推理结束时间',
    failure_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '推理失败编码',
    failure_reason VARCHAR(512) NULL COMMENT '推理失败说明',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_portrait_version (job_id, portrait_version),
    UNIQUE KEY uk_job_portrait_input (job_fact_id, input_digest),
    KEY idx_job_portrait_pick (state, is_deleted, lease_expire_at, id),
    KEY idx_job_portrait_fact_current (job_fact_id, state, is_deleted, portrait_version),
    CONSTRAINT ck_job_portrait_state CHECK (state IN (1, 2, 3, 4, 5))
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='由独立 LLM 构建的职位画像版本';

  CREATE TABLE IF NOT EXISTS job_portrait_condition (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像条件主键',
    job_portrait_id BIGINT NOT NULL COMMENT '职位画像版本 ID',
    sort_order SMALLINT UNSIGNED NOT NULL COMMENT '同版条件顺序',
    tier VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '硬性 hard、必要 required、要求 requirement、优先 preferred、加分 bonus',
    dimension VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '与人才画像对齐的能力或约束维度',
    kind VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '条件类型',
    label VARCHAR(192) NOT NULL COMMENT '标准化条件描述',
    concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '已校验知识库概念编码',
    certificate_id BIGINT NULL COMMENT '已校验证书 ID',
    min_value DECIMAL(10,2) NULL COMMENT '可比对阈值下限',
    max_value DECIMAL(10,2) NULL COMMENT '可比对阈值上限',
    unit VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '阈值单位',
    min_proficiency_code TINYINT UNSIGNED NULL COMMENT '最低熟练度编码',
    experience_group VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '要求在同段经历命中的条件分组',
    basis VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '事实明示 explicit、合理推理 inferred',
    evidence JSON NOT NULL COMMENT '可定位到事实版本的证据',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_portrait_condition_order (job_portrait_id, sort_order),
    KEY idx_job_portrait_condition_concept (dimension, concept_code, tier, job_portrait_id),
    CONSTRAINT ck_job_portrait_condition_tier CHECK (tier IN ('hard', 'required', 'requirement', 'preferred', 'bonus')),
    CONSTRAINT ck_job_portrait_condition_basis CHECK (basis IN ('explicit', 'inferred')),
    CONSTRAINT ck_job_portrait_condition_hard CHECK (tier <> 'hard' OR basis = 'explicit'),
    CONSTRAINT ck_job_portrait_condition_range CHECK (min_value <= max_value),
    CONSTRAINT ck_job_portrait_condition_evidence CHECK (JSON_TYPE(evidence) = 'ARRAY' AND JSON_LENGTH(evidence) > 0)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位画像条件、人才召回信号与事实证据';

  DO RELEASE_LOCK(lock_name);
END//
DELIMITER ;
CALL migrate_job_fact_portrait_split();
DROP PROCEDURE migrate_job_fact_portrait_split;
