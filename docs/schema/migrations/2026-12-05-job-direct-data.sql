-- 自 2026-12-05-job-input-consolidation.sql 升级。先暂停应用写入并备份职位业务表。
-- 新表在副本中构建并验证，单次 RENAME TABLE 切换。旧表保留作归档。本迁移可安全重跑。
-- 当前已确认档案优先落在职位主表。历史、草稿和明细修订保留于关联的解析快照。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

DROP PROCEDURE IF EXISTS migrate_direct_job_data;
DELIMITER //
CREATE PROCEDURE migrate_direct_job_data()
migration: BEGIN
  DECLARE lock_name VARCHAR(64);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    DO RELEASE_LOCK(lock_name);
    RESIGNAL;
  END;
  SET lock_name = CONCAT('job-direct-', LEFT(SHA2(DATABASE(), 256), 40));
  IF COALESCE(GET_LOCK(lock_name, 0), 0) <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '职位数据已经在迁移。';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_fact') THEN
    IF (
      SELECT COUNT(*) FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('job_profile', 'job_portrait_build')
    ) = 2 AND EXISTS (
      SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job' AND COLUMN_NAME = 'data_version'
    ) THEN
      DO RELEASE_LOCK(lock_name);
      LEAVE migration;
    END IF;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '缺少可迁移的旧版职位档案。';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job' AND COLUMN_NAME = 'current_input_id')
    OR EXISTS (SELECT 1 FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN ('job_profile', 'job_portrait_build'))
    OR EXISTS (SELECT 1 FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME IN (
        'archive_direct_job_20261205', 'archive_direct_job_parse_snapshot_20261205',
        'archive_direct_job_requirement_20261205', 'archive_direct_job_qualification_20261205',
        'archive_direct_job_work_location_20261205', 'archive_direct_job_compensation_item_20261205',
        'archive_direct_job_employment_stage_20261205', 'archive_direct_job_onboarding_20261205',
        'archive_direct_job_interview_round_20261205', 'archive_direct_job_recruiting_contact_20261205',
        'archive_direct_job_client_20261205', 'archive_direct_job_work_schedule_20261205',
        'archive_direct_job_portrait_condition_20261205', 'archive_direct_job_portrait_20261205',
        'archive_direct_job_fact_20261205'
      )) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '请核对职位输入合并迁移及旧表归档状态。';
  END IF;

  -- 在创建新表前核对现有归属和可发布版本。
  IF EXISTS (
    SELECT 1 FROM job_fact f LEFT JOIN job j ON j.id = f.job_id
    LEFT JOIN job_parse_snapshot s ON s.id = f.parse_snapshot_id AND s.job_id = f.job_id
    WHERE f.is_deleted = 0 AND (j.id IS NULL OR s.id IS NULL)
  ) OR EXISTS (
    SELECT 1 FROM job j LEFT JOIN job_fact f
      ON f.job_id = j.id AND f.fact_version = j.current_fact_version AND f.state = 2 AND f.is_deleted = 0
    WHERE j.current_fact_version IS NOT NULL AND f.id IS NULL
  ) OR EXISTS (
    SELECT 1 FROM job_portrait p LEFT JOIN job_fact f ON f.id = p.job_fact_id AND f.job_id = p.job_id
    LEFT JOIN job j ON j.id = p.job_id WHERE f.id IS NULL OR j.id IS NULL
  ) OR EXISTS (
    SELECT 1 FROM job_portrait_condition c LEFT JOIN job_portrait p ON p.id = c.job_portrait_id
    WHERE p.id IS NULL
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '职位档案、解析快照或画像归属不完整。';
  END IF;

  DROP TABLE IF EXISTS
    stage_job_direct, stage_job_parse_snapshot_direct, stage_job_requirement_direct,
    stage_job_qualification_direct, stage_job_work_location_direct, stage_job_compensation_item_direct,
    stage_job_employment_stage_direct, stage_job_onboarding_direct, stage_job_interview_round_direct,
    stage_job_recruiting_contact_direct, stage_job_client_direct, stage_job_work_schedule_direct,
    stage_job_portrait_condition_direct, stage_job_portrait_build_direct, stage_job_profile_direct;
  CREATE TABLE stage_job_direct LIKE job;
  CREATE TABLE stage_job_parse_snapshot_direct LIKE job_parse_snapshot;
  CREATE TABLE stage_job_requirement_direct LIKE job_requirement;
  CREATE TABLE stage_job_qualification_direct LIKE job_qualification;
  CREATE TABLE stage_job_work_location_direct LIKE job_work_location;
  CREATE TABLE stage_job_compensation_item_direct LIKE job_compensation_item;
  CREATE TABLE stage_job_employment_stage_direct LIKE job_employment_stage;
  CREATE TABLE stage_job_onboarding_direct LIKE job_onboarding;
  CREATE TABLE stage_job_interview_round_direct LIKE job_interview_round;
  CREATE TABLE stage_job_recruiting_contact_direct LIKE job_recruiting_contact;
  CREATE TABLE stage_job_client_direct LIKE job_client;
  CREATE TABLE stage_job_work_schedule_direct LIKE job_work_schedule;
  CREATE TABLE stage_job_portrait_condition_direct LIKE job_portrait_condition;
  CREATE TABLE stage_job_portrait_build_direct LIKE job_portrait;
  CREATE TABLE stage_job_profile_direct (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '岗位画像主档 ID',
    job_id BIGINT NOT NULL COMMENT '职位 ID，每岗一条',
    current_build_id BIGINT NULL COMMENT '当前已发布的画像构建 ID',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_profile_job (job_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='一岗一条的独立岗位画像主档';

  ALTER TABLE stage_job_direct
    ADD COLUMN data_version INT UNSIGNED NULL COMMENT '主表和业务明细当前存储的结构化档案版本',
    ADD COLUMN draft_fact_version INT UNSIGNED NULL COMMENT '当前输入和基版下可编辑的最新草稿版本',
    ADD COLUMN parse_snapshot_id BIGINT NULL COMMENT '当前结构化档案对应的解析快照 ID',
    ADD COLUMN fact_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本职位已分配的最大档案版本号',
    ADD COLUMN title_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准职位编码',
    ADD COLUMN source_job_no VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '来源职位编号',
    ADD COLUMN job_category_path JSON NULL COMMENT '职位类型层级路径，字符串数组',
    ADD COLUMN company_id BIGINT NULL COMMENT '用人单位 ID',
    ADD COLUMN work_city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '工作城市行政区划代码',
    ADD COLUMN salary_min DECIMAL(12,2) NULL COMMENT '薪资下限',
    ADD COLUMN salary_max DECIMAL(12,2) NULL COMMENT '薪资上限',
    ADD COLUMN salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '币种代码',
    ADD COLUMN salary_period TINYINT UNSIGNED NULL COMMENT '计薪周期 1 按月、2 按年、3 按日、4 按小时',
    ADD COLUMN education_level_min TINYINT UNSIGNED NULL COMMENT '最低学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士',
    ADD COLUMN work_years_min DECIMAL(4,1) NULL COMMENT '最低工作年限',
    ADD COLUMN work_years_max DECIMAL(4,1) NULL COMMENT '最高工作年限',
    ADD COLUMN industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准行业编码',
    ADD COLUMN summary_text TEXT NULL COMMENT '岗位摘要',
    ADD COLUMN responsibilities TEXT NULL COMMENT '工作职责',
    ADD COLUMN work_context JSON NULL COMMENT '工作场景',
    ADD COLUMN planned_headcount INT UNSIGNED NULL COMMENT '本版本计划招聘人数',
    ADD COLUMN urgency TINYINT UNSIGNED NULL COMMENT '紧急程度 1 普通、2 紧急、3 特急',
    ADD COLUMN recruitment_purpose TINYINT UNSIGNED NULL COMMENT '招聘性质 1 实际需求、2 人才储备',
    ADD COLUMN employment_type TINYINT UNSIGNED NULL COMMENT '雇佣类型 1 全职、2 兼职、3 实习、4 合同用工',
    ADD COLUMN work_mode TINYINT UNSIGNED NULL COMMENT '办公方式 1 现场、2 混合、3 远程',
    ADD COLUMN expected_start_date DATE NULL COMMENT '预计到岗日期',
    ADD COLUMN position_coefficient DECIMAL(8,4) NULL COMMENT '职位系数',
    ADD COLUMN performance_coefficient DECIMAL(8,4) NULL COMMENT '绩效系数',
    ADD COLUMN job_notes TEXT NULL COMMENT '其他职位备注',
    ADD COLUMN keywords JSON NULL COMMENT '职位关键词，字符串数组',
    ADD COLUMN salary_notes TEXT NULL COMMENT '薪资补充说明',
    ADD COLUMN benefit_notes TEXT NULL COMMENT '福利补充说明',
    ADD COLUMN confirmed_by VARCHAR(64) NULL COMMENT '确认人',
    ADD COLUMN confirmed_at DATETIME(3) NULL COMMENT '确认时间',
    ADD COLUMN review_note VARCHAR(1000) NULL COMMENT '复核说明',
    ADD COLUMN valid_until DATETIME(3) NULL COMMENT '职位事实有效截止时间',
    ADD KEY idx_job_city_title (work_city_code, title, is_deleted),
    ADD CONSTRAINT ck_job_urgency CHECK (urgency IN (1, 2, 3)),
    ADD CONSTRAINT ck_job_recruitment_purpose CHECK (recruitment_purpose IN (1, 2)),
    ADD CONSTRAINT ck_job_employment_type CHECK (employment_type IN (1, 2, 3, 4)),
    ADD CONSTRAINT ck_job_work_mode CHECK (work_mode IN (1, 2, 3)),
    ADD CONSTRAINT ck_job_position_coefficient CHECK (position_coefficient >= 0),
    ADD CONSTRAINT ck_job_performance_coefficient CHECK (performance_coefficient >= 0),
    ADD CONSTRAINT ck_job_category_path CHECK (JSON_TYPE(job_category_path) = 'ARRAY'),
    ADD CONSTRAINT ck_job_keywords CHECK (JSON_TYPE(keywords) = 'ARRAY'),
    COMMENT = '岗位主档、当前输入原文与当前结构化档案';
  ALTER TABLE stage_job_parse_snapshot_direct
    ADD COLUMN fact_revisions JSON NULL COMMENT '同源档案修订，按版本号保存事实及业务明细副本',
    ADD CONSTRAINT ck_job_parse_snapshot_fact_revisions CHECK (JSON_TYPE(fact_revisions) = 'OBJECT');
  ALTER TABLE stage_job_requirement_direct
    CHANGE COLUMN job_fact_id job_id BIGINT NOT NULL COMMENT '所属职位 ID';
  ALTER TABLE stage_job_qualification_direct
    CHANGE COLUMN job_fact_id job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    RENAME INDEX uk_job_qualification_fact TO uk_job_qualification_job;
  ALTER TABLE stage_job_work_location_direct
    CHANGE COLUMN job_fact_id job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    RENAME INDEX uk_job_work_location_fact TO uk_job_work_location_job;
  ALTER TABLE stage_job_compensation_item_direct
    CHANGE COLUMN job_fact_id job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    RENAME INDEX uk_job_compensation_item_fact TO uk_job_compensation_item_job;
  ALTER TABLE stage_job_employment_stage_direct
    CHANGE COLUMN job_fact_id job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    RENAME INDEX uk_job_employment_stage_fact TO uk_job_employment_stage_job;
  ALTER TABLE stage_job_onboarding_direct
    CHANGE COLUMN job_fact_id job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    RENAME INDEX uk_job_onboarding_fact TO uk_job_onboarding_job;
  ALTER TABLE stage_job_interview_round_direct
    CHANGE COLUMN job_fact_id job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    RENAME INDEX uk_job_interview_round_fact TO uk_job_interview_round_job;
  ALTER TABLE stage_job_recruiting_contact_direct
    CHANGE COLUMN job_fact_id job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    RENAME INDEX uk_job_recruiting_contact_fact TO uk_job_recruiting_contact_job;
  ALTER TABLE stage_job_client_direct
    CHANGE COLUMN job_fact_id job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    RENAME INDEX uk_job_client_fact TO uk_job_client_job;
  ALTER TABLE stage_job_work_schedule_direct
    CHANGE COLUMN job_fact_id job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    RENAME INDEX uk_job_work_schedule_fact TO uk_job_work_schedule_job;
  ALTER TABLE stage_job_portrait_build_direct
    CHANGE COLUMN job_id job_profile_id BIGINT NOT NULL COMMENT '画像主档 ID',
    DROP INDEX uk_job_portrait_version,
    DROP INDEX uk_job_portrait_input,
    DROP INDEX idx_job_portrait_pick,
    DROP INDEX idx_job_portrait_fact_current,
    DROP COLUMN job_fact_id,
    ADD COLUMN fact_version INT UNSIGNED NOT NULL COMMENT '构建使用的已确认职位档案版本' AFTER job_profile_id,
    ADD UNIQUE KEY uk_job_portrait_build_version (job_profile_id, portrait_version),
    ADD UNIQUE KEY uk_job_portrait_build_input (job_profile_id, fact_version, input_digest),
    ADD KEY idx_job_portrait_build_pick (state, is_deleted, lease_expire_at, id),
    ADD KEY idx_job_portrait_build_current (job_profile_id, fact_version, state, is_deleted, portrait_version);
  ALTER TABLE stage_job_portrait_condition_direct
    CHANGE COLUMN job_portrait_id job_portrait_build_id BIGINT NOT NULL COMMENT '画像构建 ID',
    ADD COLUMN job_profile_id BIGINT NOT NULL COMMENT '画像主档 ID' AFTER id,
    DROP INDEX idx_job_portrait_condition_concept,
    ADD KEY idx_job_portrait_condition_concept (dimension, concept_code, tier, job_profile_id),
    ADD KEY idx_job_portrait_condition_profile (job_profile_id, job_portrait_build_id);

  DROP TEMPORARY TABLE IF EXISTS migrate_job_active_versions;
  CREATE TEMPORARY TABLE migrate_job_active_versions (
    job_id BIGINT NOT NULL PRIMARY KEY,
    data_version INT UNSIGNED NULL,
    draft_version INT UNSIGNED NULL,
    latest_version INT UNSIGNED NOT NULL
  ) ENGINE = InnoDB;

  START TRANSACTION WITH CONSISTENT SNAPSHOT;
  INSERT INTO migrate_job_active_versions (job_id, data_version, draft_version, latest_version)
  SELECT j.id, COALESCE(j.current_fact_version, drafts.version), drafts.version,
    COALESCE(latest.version, 0)
  FROM job j
  LEFT JOIN (
    SELECT f.job_id, MAX(f.fact_version) AS version
    FROM job_fact f
    JOIN job j ON j.id = f.job_id AND j.current_fact_version <=> f.base_fact_version
    JOIN job_parse_snapshot s ON s.id = f.parse_snapshot_id AND s.job_id = j.id AND s.input_id = j.current_input_id
    JOIN job_parse_task t ON t.id = s.parse_task_id
    WHERE f.state = 1 AND f.is_deleted = 0 AND s.is_deleted = 0 AND t.is_deleted = 0
    GROUP BY f.job_id
  ) drafts ON drafts.job_id = j.id
  LEFT JOIN (
    SELECT job_id, MAX(fact_version) AS version FROM job_fact GROUP BY job_id
  ) latest ON latest.job_id = j.id;

  INSERT INTO stage_job_direct (
    id, tenant_id, source_system, source_job_key, current_input_id, source_version, source_sequence,
    ingest_method, source_url, source_locator, source_updated_at, received_at, jd_text, file_id, file_name,
    mime_type, file_extension, size_bytes, structured_content, sha256, current_fact_version, data_version,
    draft_fact_version, parse_snapshot_id, fact_revision, title, title_concept_code, source_job_no,
    job_category_path, company_id, company_name, work_city, work_city_code, salary_min, salary_max,
    salary_currency, salary_period, education_level_min, work_years_min, work_years_max,
    industry_concept_code, summary_text, responsibilities, work_context, planned_headcount, urgency,
    recruitment_purpose, employment_type, work_mode, expected_start_date, position_coefficient,
    performance_coefficient, job_notes, keywords, salary_notes, benefit_notes, confirmed_by, confirmed_at,
    review_note, valid_until, status, open_headcount, headcount_change_note, recruiting_started_on, version,
    created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    j.id, j.tenant_id, j.source_system, j.source_job_key, j.current_input_id, j.source_version,
    j.source_sequence, j.ingest_method, j.source_url, j.source_locator, j.source_updated_at, j.received_at,
    j.jd_text, j.file_id, j.file_name, j.mime_type, j.file_extension, j.size_bytes, j.structured_content,
    j.sha256, j.current_fact_version, v.data_version, v.draft_version, f.parse_snapshot_id, v.latest_version,
    f.title, f.title_concept_code, f.source_job_no, f.job_category_path, f.company_id, f.company_name,
    f.work_city, f.work_city_code, f.salary_min, f.salary_max, f.salary_currency, f.salary_period,
    f.education_level_min, f.work_years_min, f.work_years_max, f.industry_concept_code, f.summary_text,
    f.responsibilities, f.work_context, f.planned_headcount, f.urgency, f.recruitment_purpose,
    f.employment_type, f.work_mode, f.expected_start_date, f.position_coefficient, f.performance_coefficient,
    f.job_notes, f.keywords, f.salary_notes, f.benefit_notes, f.confirmed_by, f.confirmed_at, f.review_note,
    f.valid_until, j.status, j.open_headcount, j.headcount_change_note, j.recruiting_started_on, j.version,
    j.created_by, j.created_at, j.updated_by, j.updated_at, j.is_deleted
  FROM job j JOIN migrate_job_active_versions v ON v.job_id = j.id
  LEFT JOIN job_fact f ON f.job_id = j.id AND f.fact_version = v.data_version;

  INSERT INTO stage_job_parse_snapshot_direct (
    id, parse_task_id, job_id, input_id, source_version, source_sequence, ingest_method, source_url,
    source_locator, source_updated_at, received_at, input_text, file_id, file_name, mime_type, file_extension,
    size_bytes, structured_content, sha256, attempt_no, status, parser_version, model_version, locked_by,
    lease_expire_at, started_at, finished_at, failure_code, failure_reason, raw_text, parsed_json,
    fact_revisions, field_confidence, quality_status, quality_findings, created_by, created_at, updated_by,
    updated_at, is_deleted
  )
  SELECT
    s.id, s.parse_task_id, s.job_id, s.input_id, s.source_version, s.source_sequence, s.ingest_method,
    s.source_url, s.source_locator, s.source_updated_at, s.received_at, s.input_text, s.file_id, s.file_name,
    s.mime_type, s.file_extension, s.size_bytes, s.structured_content, s.sha256, s.attempt_no, s.status,
    s.parser_version, s.model_version, s.locked_by, s.lease_expire_at, s.started_at, s.finished_at,
    s.failure_code, s.failure_reason, s.raw_text, s.parsed_json, r.revisions, s.field_confidence,
    s.quality_status, s.quality_findings, s.created_by, s.created_at, s.updated_by, s.updated_at, s.is_deleted
  FROM job_parse_snapshot s LEFT JOIN (
    SELECT f.parse_snapshot_id, JSON_OBJECTAGG(CAST(f.fact_version AS CHAR), JSON_OBJECT(
             'profile', JSON_OBJECT(
                'id', f.id, 'job_id', f.job_id, 'fact_version', f.fact_version, 'base_fact_version',
                f.base_fact_version, 'parse_snapshot_id', f.parse_snapshot_id, 'state', f.state, 'title',
                f.title, 'title_concept_code', f.title_concept_code, 'source_job_no', f.source_job_no,
                'job_category_path', f.job_category_path, 'company_id', f.company_id, 'company_name',
                f.company_name, 'work_city', f.work_city, 'work_city_code', f.work_city_code, 'salary_min',
                CAST(f.salary_min AS CHAR), 'salary_max', CAST(f.salary_max AS CHAR), 'salary_currency',
                f.salary_currency, 'salary_period', f.salary_period, 'education_level_min',
                f.education_level_min, 'work_years_min', CAST(f.work_years_min AS CHAR), 'work_years_max',
                CAST(f.work_years_max AS CHAR), 'industry_concept_code', f.industry_concept_code,
                'summary_text', f.summary_text, 'responsibilities', f.responsibilities, 'work_context',
                f.work_context, 'planned_headcount', f.planned_headcount, 'urgency', f.urgency,
                'recruitment_purpose', f.recruitment_purpose, 'employment_type', f.employment_type,
                'work_mode', f.work_mode, 'expected_start_date', CAST(f.expected_start_date AS CHAR),
                'position_coefficient', CAST(f.position_coefficient AS CHAR), 'performance_coefficient',
                CAST(f.performance_coefficient AS CHAR), 'job_notes', f.job_notes, 'keywords', f.keywords,
                'salary_notes', f.salary_notes, 'benefit_notes', f.benefit_notes, 'confirmed_by',
                f.confirmed_by, 'confirmed_at', CAST(f.confirmed_at AS CHAR), 'review_note', f.review_note,
                'valid_until', CAST(f.valid_until AS CHAR), 'created_by', f.created_by, 'created_at',
                CAST(f.created_at AS CHAR), 'updated_by', f.updated_by, 'updated_at', CAST(f.updated_at AS
                CHAR), 'is_deleted', f.is_deleted
              ),
             'details', JSON_OBJECT(
              'job_requirement', COALESCE((
                SELECT JSON_ARRAYAGG(JSON_OBJECT(
                'id', d.id, 'job_id', f.job_id, 'requirement_type', d.requirement_type, 'concept_code',
                d.concept_code, 'certificate_id', d.certificate_id, 'requirement_name', d.requirement_name,
                'evidence_origin', d.evidence_origin, 'evidence_text', d.evidence_text, 'evidence_locator',
                d.evidence_locator, 'experience_group', d.experience_group, 'is_must_have', d.is_must_have,
                'min_proficiency_code', d.min_proficiency_code, 'min_years', CAST(d.min_years AS CHAR),
                'weight', d.weight, 'created_by', d.created_by, 'created_at', CAST(d.created_at AS CHAR),
                'updated_by', d.updated_by, 'updated_at', CAST(d.updated_at AS CHAR), 'is_deleted',
                d.is_deleted
              ))
                FROM job_requirement d WHERE d.job_fact_id = f.id AND d.is_deleted = 0
              ), JSON_ARRAY()),
              'job_qualification', COALESCE((
                SELECT JSON_ARRAYAGG(JSON_OBJECT(
                'id', d.id, 'job_id', f.job_id, 'accepts_self_study', d.accepts_self_study, 'accepts_interns',
                d.accepts_interns, 'accepts_fresh_graduates', d.accepts_fresh_graduates, 'related_experience',
                d.related_experience, 'other_requirements', d.other_requirements, 'bonus_notes',
                d.bonus_notes, 'created_by', d.created_by, 'created_at', CAST(d.created_at AS CHAR),
                'updated_by', d.updated_by, 'updated_at', CAST(d.updated_at AS CHAR), 'is_deleted',
                d.is_deleted
              ))
                FROM job_qualification d WHERE d.job_fact_id = f.id AND d.is_deleted = 0
              ), JSON_ARRAY()),
              'job_work_location', COALESCE((
                SELECT JSON_ARRAYAGG(JSON_OBJECT(
                'id', d.id, 'job_id', f.job_id, 'sort_order', d.sort_order, 'province_code', d.province_code,
                'city_code', d.city_code, 'district_code', d.district_code, 'location_text', d.location_text,
                'address_detail', d.address_detail, 'created_by', d.created_by, 'created_at',
                CAST(d.created_at AS CHAR), 'updated_by', d.updated_by, 'updated_at', CAST(d.updated_at AS
                CHAR), 'is_deleted', d.is_deleted
              ))
                FROM job_work_location d WHERE d.job_fact_id = f.id AND d.is_deleted = 0
              ), JSON_ARRAY()),
              'job_compensation_item', COALESCE((
                SELECT JSON_ARRAYAGG(JSON_OBJECT(
                'id', d.id, 'job_id', f.job_id, 'item_code', d.item_code, 'description', d.description,
                'created_by', d.created_by, 'created_at', CAST(d.created_at AS CHAR), 'updated_by',
                d.updated_by, 'updated_at', CAST(d.updated_at AS CHAR), 'is_deleted', d.is_deleted
              ))
                FROM job_compensation_item d WHERE d.job_fact_id = f.id AND d.is_deleted = 0
              ), JSON_ARRAY()),
              'job_employment_stage', COALESCE((
                SELECT JSON_ARRAYAGG(JSON_OBJECT(
                'id', d.id, 'job_id', f.job_id, 'stage_type', d.stage_type, 'duration_value',
                CAST(d.duration_value AS CHAR), 'duration_unit', d.duration_unit, 'pay_policy', d.pay_policy,
                'off_job_training', d.off_job_training, 'pay_description', d.pay_description,
                'assessment_text', d.assessment_text, 'notes', d.notes, 'created_by', d.created_by,
                'created_at', CAST(d.created_at AS CHAR), 'updated_by', d.updated_by, 'updated_at',
                CAST(d.updated_at AS CHAR), 'is_deleted', d.is_deleted
              ))
                FROM job_employment_stage d WHERE d.job_fact_id = f.id AND d.is_deleted = 0
              ), JSON_ARRAY()),
              'job_onboarding', COALESCE((
                SELECT JSON_ARRAYAGG(JSON_OBJECT(
                'id', d.id, 'job_id', f.job_id, 'need_offer', d.need_offer, 'materials', d.materials, 'notes',
                d.notes, 'created_by', d.created_by, 'created_at', CAST(d.created_at AS CHAR), 'updated_by',
                d.updated_by, 'updated_at', CAST(d.updated_at AS CHAR), 'is_deleted', d.is_deleted
              ))
                FROM job_onboarding d WHERE d.job_fact_id = f.id AND d.is_deleted = 0
              ), JSON_ARRAY()),
              'job_interview_round', COALESCE((
                SELECT JSON_ARRAYAGG(JSON_OBJECT(
                'id', d.id, 'job_id', f.job_id, 'round_no', d.round_no, 'mode', d.mode, 'interviewer_role',
                d.interviewer_role, 'location_text', d.location_text, 'schedule_text', d.schedule_text,
                'feedback_days', d.feedback_days, 'materials', d.materials, 'notes', d.notes, 'created_by',
                d.created_by, 'created_at', CAST(d.created_at AS CHAR), 'updated_by', d.updated_by,
                'updated_at', CAST(d.updated_at AS CHAR), 'is_deleted', d.is_deleted
              ))
                FROM job_interview_round d WHERE d.job_fact_id = f.id AND d.is_deleted = 0
              ), JSON_ARRAY()),
              'job_recruiting_contact', COALESCE((
                SELECT JSON_ARRAYAGG(JSON_OBJECT(
                'id', d.id, 'job_id', f.job_id, 'sort_order', d.sort_order, 'interview_round_no',
                d.interview_round_no, 'contact_type', d.contact_type, 'name', d.name, 'department',
                d.department, 'role_name', d.role_name, 'phone_ciphertext', d.phone_ciphertext,
                'wechat_ciphertext', d.wechat_ciphertext, 'notes', d.notes, 'created_by', d.created_by,
                'created_at', CAST(d.created_at AS CHAR), 'updated_by', d.updated_by, 'updated_at',
                CAST(d.updated_at AS CHAR), 'is_deleted', d.is_deleted
              ))
                FROM job_recruiting_contact d WHERE d.job_fact_id = f.id AND d.is_deleted = 0
              ), JSON_ARRAY()),
              'job_client', COALESCE((
                SELECT JSON_ARRAYAGG(JSON_OBJECT(
                'id', d.id, 'job_id', f.job_id, 'project_name', d.project_name, 'customer_name',
                d.customer_name, 'group_tag', d.group_tag, 'store_info', d.store_info, 'public_display',
                d.public_display, 'display_customer_name', d.display_customer_name, 'introduction',
                d.introduction, 'created_by', d.created_by, 'created_at', CAST(d.created_at AS CHAR),
                'updated_by', d.updated_by, 'updated_at', CAST(d.updated_at AS CHAR), 'is_deleted',
                d.is_deleted
              ))
                FROM job_client d WHERE d.job_fact_id = f.id AND d.is_deleted = 0
              ), JSON_ARRAY()),
              'job_work_schedule', COALESCE((
                SELECT JSON_ARRAYAGG(JSON_OBJECT(
                'id', d.id, 'job_id', f.job_id, 'schedule_text', d.schedule_text, 'start_time',
                CAST(d.start_time AS CHAR), 'end_time', CAST(d.end_time AS CHAR), 'break_text', d.break_text,
                'rest_text', d.rest_text, 'created_by', d.created_by, 'created_at', CAST(d.created_at AS
                CHAR), 'updated_by', d.updated_by, 'updated_at', CAST(d.updated_at AS CHAR), 'is_deleted',
                d.is_deleted
              ))
                FROM job_work_schedule d WHERE d.job_fact_id = f.id AND d.is_deleted = 0
              ), JSON_ARRAY())
             )
           )) AS revisions
    FROM job_fact f WHERE f.is_deleted = 0
    GROUP BY f.parse_snapshot_id
  ) r ON r.parse_snapshot_id = s.id;

  INSERT INTO stage_job_requirement_direct (
    id, job_id, requirement_type, concept_code, certificate_id, requirement_name, evidence_origin,
    evidence_text, evidence_locator, experience_group, is_must_have, min_proficiency_code, min_years, weight,
    created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    d.id, f.job_id, d.requirement_type, d.concept_code, d.certificate_id, d.requirement_name,
    d.evidence_origin, d.evidence_text, d.evidence_locator, d.experience_group, d.is_must_have,
    d.min_proficiency_code, d.min_years, d.weight, d.created_by, d.created_at, d.updated_by, d.updated_at,
    d.is_deleted
  FROM job_requirement d JOIN job_fact f ON f.id = d.job_fact_id
  JOIN migrate_job_active_versions v ON v.job_id = f.job_id AND v.data_version = f.fact_version
  WHERE d.is_deleted = 0;

  INSERT INTO stage_job_qualification_direct (
    id, job_id, accepts_self_study, accepts_interns, accepts_fresh_graduates, related_experience,
    other_requirements, bonus_notes, created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    d.id, f.job_id, d.accepts_self_study, d.accepts_interns, d.accepts_fresh_graduates, d.related_experience,
    d.other_requirements, d.bonus_notes, d.created_by, d.created_at, d.updated_by, d.updated_at, d.is_deleted
  FROM job_qualification d JOIN job_fact f ON f.id = d.job_fact_id
  JOIN migrate_job_active_versions v ON v.job_id = f.job_id AND v.data_version = f.fact_version
  WHERE d.is_deleted = 0;

  INSERT INTO stage_job_work_location_direct (
    id, job_id, sort_order, province_code, city_code, district_code, location_text, address_detail,
    created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    d.id, f.job_id, d.sort_order, d.province_code, d.city_code, d.district_code, d.location_text,
    d.address_detail, d.created_by, d.created_at, d.updated_by, d.updated_at, d.is_deleted
  FROM job_work_location d JOIN job_fact f ON f.id = d.job_fact_id
  JOIN migrate_job_active_versions v ON v.job_id = f.job_id AND v.data_version = f.fact_version
  WHERE d.is_deleted = 0;

  INSERT INTO stage_job_compensation_item_direct (
    id, job_id, item_code, description, created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    d.id, f.job_id, d.item_code, d.description, d.created_by, d.created_at, d.updated_by, d.updated_at,
    d.is_deleted
  FROM job_compensation_item d JOIN job_fact f ON f.id = d.job_fact_id
  JOIN migrate_job_active_versions v ON v.job_id = f.job_id AND v.data_version = f.fact_version
  WHERE d.is_deleted = 0;

  INSERT INTO stage_job_employment_stage_direct (
    id, job_id, stage_type, duration_value, duration_unit, pay_policy, off_job_training, pay_description,
    assessment_text, notes, created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    d.id, f.job_id, d.stage_type, d.duration_value, d.duration_unit, d.pay_policy, d.off_job_training,
    d.pay_description, d.assessment_text, d.notes, d.created_by, d.created_at, d.updated_by, d.updated_at,
    d.is_deleted
  FROM job_employment_stage d JOIN job_fact f ON f.id = d.job_fact_id
  JOIN migrate_job_active_versions v ON v.job_id = f.job_id AND v.data_version = f.fact_version
  WHERE d.is_deleted = 0;

  INSERT INTO stage_job_onboarding_direct (
    id, job_id, need_offer, materials, notes, created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    d.id, f.job_id, d.need_offer, d.materials, d.notes, d.created_by, d.created_at, d.updated_by,
    d.updated_at, d.is_deleted
  FROM job_onboarding d JOIN job_fact f ON f.id = d.job_fact_id
  JOIN migrate_job_active_versions v ON v.job_id = f.job_id AND v.data_version = f.fact_version
  WHERE d.is_deleted = 0;

  INSERT INTO stage_job_interview_round_direct (
    id, job_id, round_no, mode, interviewer_role, location_text, schedule_text, feedback_days, materials,
    notes, created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    d.id, f.job_id, d.round_no, d.mode, d.interviewer_role, d.location_text, d.schedule_text, d.feedback_days,
    d.materials, d.notes, d.created_by, d.created_at, d.updated_by, d.updated_at, d.is_deleted
  FROM job_interview_round d JOIN job_fact f ON f.id = d.job_fact_id
  JOIN migrate_job_active_versions v ON v.job_id = f.job_id AND v.data_version = f.fact_version
  WHERE d.is_deleted = 0;

  INSERT INTO stage_job_recruiting_contact_direct (
    id, job_id, sort_order, interview_round_no, contact_type, name, department, role_name, phone_ciphertext,
    wechat_ciphertext, notes, created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    d.id, f.job_id, d.sort_order, d.interview_round_no, d.contact_type, d.name, d.department, d.role_name,
    d.phone_ciphertext, d.wechat_ciphertext, d.notes, d.created_by, d.created_at, d.updated_by, d.updated_at,
    d.is_deleted
  FROM job_recruiting_contact d JOIN job_fact f ON f.id = d.job_fact_id
  JOIN migrate_job_active_versions v ON v.job_id = f.job_id AND v.data_version = f.fact_version
  WHERE d.is_deleted = 0;

  INSERT INTO stage_job_client_direct (
    id, job_id, project_name, customer_name, group_tag, store_info, public_display, display_customer_name,
    introduction, created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    d.id, f.job_id, d.project_name, d.customer_name, d.group_tag, d.store_info, d.public_display,
    d.display_customer_name, d.introduction, d.created_by, d.created_at, d.updated_by, d.updated_at,
    d.is_deleted
  FROM job_client d JOIN job_fact f ON f.id = d.job_fact_id
  JOIN migrate_job_active_versions v ON v.job_id = f.job_id AND v.data_version = f.fact_version
  WHERE d.is_deleted = 0;

  INSERT INTO stage_job_work_schedule_direct (
    id, job_id, schedule_text, start_time, end_time, break_text, rest_text, created_by, created_at,
    updated_by, updated_at, is_deleted
  )
  SELECT
    d.id, f.job_id, d.schedule_text, d.start_time, d.end_time, d.break_text, d.rest_text, d.created_by,
    d.created_at, d.updated_by, d.updated_at, d.is_deleted
  FROM job_work_schedule d JOIN job_fact f ON f.id = d.job_fact_id
  JOIN migrate_job_active_versions v ON v.job_id = f.job_id AND v.data_version = f.fact_version
  WHERE d.is_deleted = 0;

  INSERT INTO stage_job_profile_direct (
    id, job_id, current_build_id, created_by, created_at, updated_by, updated_at
  )
  SELECT
    j.id, j.id, published.id, j.created_by, j.created_at, j.updated_by, j.updated_at
  FROM job j LEFT JOIN job_portrait published ON published.id = (
    SELECT p.id FROM job_portrait p
    JOIN job_fact f ON f.id = p.job_fact_id AND f.job_id = j.id AND f.fact_version = j.current_fact_version
    WHERE p.job_id = j.id AND p.is_deleted = 0 AND p.state = 3
    ORDER BY p.portrait_version DESC LIMIT 1
  );

  INSERT INTO stage_job_portrait_build_direct (
    id, job_profile_id, fact_version, portrait_version, input_digest, model_version, producer_version, state,
    attempt_no, locked_by, lease_expire_at, started_at, finished_at, failure_code, failure_reason, created_by,
    created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    p.id, p.job_id, f.fact_version, p.portrait_version, p.input_digest, p.model_version, p.producer_version,
    IF(p.state IN (1, 2) AND p.is_deleted = 0, 5, p.state), p.attempt_no, IF(p.state IN (1, 2) AND
    p.is_deleted = 0, NULL, p.locked_by), IF(p.state IN (1, 2) AND p.is_deleted = 0, NULL, p.lease_expire_at),
    p.started_at, p.finished_at, p.failure_code, p.failure_reason, p.created_by, p.created_at, p.updated_by,
    p.updated_at, p.is_deleted
  FROM job_portrait p JOIN job_fact f ON f.id = p.job_fact_id AND f.job_id = p.job_id;

  INSERT INTO stage_job_portrait_condition_direct (
    id, job_profile_id, job_portrait_build_id, sort_order, tier, dimension, kind, label, concept_code,
    certificate_id, min_value, max_value, unit, min_proficiency_code, experience_group, basis, evidence,
    created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    c.id, p.job_id, c.job_portrait_id, c.sort_order, c.tier, c.dimension, c.kind, c.label, c.concept_code,
    c.certificate_id, c.min_value, c.max_value, c.unit, c.min_proficiency_code, c.experience_group, c.basis,
    c.evidence, c.created_by, c.created_at, c.updated_by, c.updated_at, c.is_deleted
  FROM job_portrait_condition c JOIN job_portrait p ON p.id = c.job_portrait_id;


  IF (SELECT COUNT(*) FROM stage_job_direct) <> (SELECT COUNT(*) FROM job)
    OR (SELECT COUNT(*) FROM stage_job_profile_direct) <> (SELECT COUNT(*) FROM job)
    OR (SELECT COUNT(*) FROM stage_job_parse_snapshot_direct) <> (SELECT COUNT(*) FROM job_parse_snapshot)
    OR (SELECT COUNT(*) FROM stage_job_portrait_build_direct) <> (SELECT COUNT(*) FROM job_portrait)
    OR (SELECT COUNT(*) FROM stage_job_portrait_condition_direct) <> (SELECT COUNT(*) FROM job_portrait_condition)
    OR EXISTS (
      SELECT 1 FROM job_fact f
      LEFT JOIN stage_job_parse_snapshot_direct s ON s.id = f.parse_snapshot_id AND s.job_id = f.job_id
      WHERE f.is_deleted = 0 AND NOT (f.id <=> CAST(JSON_UNQUOTE(JSON_EXTRACT(
        s.fact_revisions, CONCAT('$."', f.fact_version, '".profile.id')
      )) AS UNSIGNED))
    ) OR EXISTS (
      SELECT 1 FROM stage_job_profile_direct p
      LEFT JOIN stage_job_portrait_build_direct b ON b.id = p.current_build_id AND b.job_profile_id = p.id
      WHERE p.current_build_id IS NOT NULL AND b.id IS NULL
    ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '职位当前档案、快照修订或岗位画像迁移校验失败。';
  END IF;
  COMMIT;
  DROP TEMPORARY TABLE migrate_job_active_versions;

  -- 原子切换，旧表中保留全部字段、历史行及编号供回溯。
  RENAME TABLE
    job TO archive_direct_job_20261205,
    job_parse_snapshot TO archive_direct_job_parse_snapshot_20261205,
    job_requirement TO archive_direct_job_requirement_20261205,
    job_qualification TO archive_direct_job_qualification_20261205,
    job_work_location TO archive_direct_job_work_location_20261205,
    job_compensation_item TO archive_direct_job_compensation_item_20261205,
    job_employment_stage TO archive_direct_job_employment_stage_20261205,
    job_onboarding TO archive_direct_job_onboarding_20261205,
    job_interview_round TO archive_direct_job_interview_round_20261205,
    job_recruiting_contact TO archive_direct_job_recruiting_contact_20261205,
    job_client TO archive_direct_job_client_20261205,
    job_work_schedule TO archive_direct_job_work_schedule_20261205,
    job_portrait_condition TO archive_direct_job_portrait_condition_20261205,
    job_portrait TO archive_direct_job_portrait_20261205,
    job_fact TO archive_direct_job_fact_20261205,
    stage_job_direct TO job,
    stage_job_parse_snapshot_direct TO job_parse_snapshot,
    stage_job_requirement_direct TO job_requirement,
    stage_job_qualification_direct TO job_qualification,
    stage_job_work_location_direct TO job_work_location,
    stage_job_compensation_item_direct TO job_compensation_item,
    stage_job_employment_stage_direct TO job_employment_stage,
    stage_job_onboarding_direct TO job_onboarding,
    stage_job_interview_round_direct TO job_interview_round,
    stage_job_recruiting_contact_direct TO job_recruiting_contact,
    stage_job_client_direct TO job_client,
    stage_job_work_schedule_direct TO job_work_schedule,
    stage_job_portrait_condition_direct TO job_portrait_condition,
    stage_job_portrait_build_direct TO job_portrait_build,
    stage_job_profile_direct TO job_profile;
  DO RELEASE_LOCK(lock_name);
END//
DELIMITER ;

CALL migrate_direct_job_data();
DROP PROCEDURE migrate_direct_job_data;
