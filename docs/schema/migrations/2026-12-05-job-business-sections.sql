-- 继 2026-12-05-job-direct-data.sql 执行。先暂停应用写入并备份职位业务表。
-- 将当前档案业务数据分入职位直属明细，保留主档及现行快照编号。验证后以单次 RENAME TABLE 切换。
-- 旧主表、资格明细和解析快照归档。已经完成的迁移可以重跑。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

DROP PROCEDURE IF EXISTS migrate_job_business_sections;
DELIMITER //
CREATE PROCEDURE migrate_job_business_sections()
migration: BEGIN
  DECLARE lock_name VARCHAR(64);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    DO RELEASE_LOCK(lock_name);
    RESIGNAL;
  END;
  SET lock_name = CONCAT('job-sections-', LEFT(SHA2(DATABASE(), 256), 40));
  IF COALESCE(GET_LOCK(lock_name, 0), 0) <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '同一职位库正在迁移。';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'job' AND COLUMN_NAME = 'title'
  ) THEN
    IF (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME IN ('job_basic', 'job_duty', 'job_compensation', 'job_recruiting')) = 4 THEN
      UPDATE job_portrait_build SET state = 5, locked_by = NULL, lease_expire_at = NULL,
        finished_at = COALESCE(finished_at, CURRENT_TIMESTAMP(3))
      WHERE state IN (1, 2) AND is_deleted = 0 AND producer_version <> 'job-portrait-v4';
      DO RELEASE_LOCK(lock_name);
      LEAVE migration;
    END IF;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '缺少待迁移的职位主表业务字段。';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'job' AND COLUMN_NAME = 'data_version'
  ) OR EXISTS (
    SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME IN ('job_basic', 'job_duty', 'job_compensation', 'job_recruiting',
                         'archive_sections_job_20261205', 'archive_sections_job_parse_snapshot_20261205',
                         'archive_sections_job_qualification_20261205')
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '请核对职位主档直连迁移或旧表归档状态。';
  END IF;

  IF EXISTS (
    SELECT 1 FROM job j LEFT JOIN job_parse_snapshot s ON s.id = j.parse_snapshot_id AND s.job_id = j.id
    WHERE j.data_version IS NOT NULL AND (s.id IS NULL OR COALESCE(
      JSON_CONTAINS_PATH(s.fact_revisions, 'one', CONCAT('$."', j.data_version, '".profile')), 0
    ) <> 1)
  ) OR EXISTS (
    SELECT 1 FROM job_qualification q LEFT JOIN job j ON j.id = q.job_id
    WHERE q.is_deleted = 0 AND j.id IS NULL
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '现行职位版本、资格明细或快照归属不完整。';
  END IF;

  DROP TABLE IF EXISTS
    stage_sections_job, stage_sections_job_parse_snapshot, stage_sections_job_qualification,
    stage_sections_job_basic, stage_sections_job_duty, stage_sections_job_compensation,
    stage_sections_job_recruiting;
  CREATE TABLE stage_sections_job (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '职位主键',
    tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户 ID',
    source_system VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源连接标识',
    source_job_key VARCHAR(256) COLLATE utf8mb4_bin NOT NULL COMMENT '来源岗位键',
    current_input_id BIGINT NULL COMMENT '当前输入编号，与其历史解析快照归为一组',
    source_version VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '当前来源版本',
    source_sequence BIGINT UNSIGNED NULL COMMENT '来源序号',
    ingest_method TINYINT UNSIGNED NULL COMMENT '接入方式 1 手工录入、2 上传文件、3 按外部 ID 拉取、4 API 推送、5 批量导入',
    source_url VARCHAR(1024) NULL COMMENT '来源链接',
    source_locator JSON NULL COMMENT '来源定位',
    source_updated_at DATETIME(3) NULL COMMENT '来源更新时间',
    received_at DATETIME(3) NULL COMMENT '接收时间',
    jd_text MEDIUMTEXT NULL COMMENT '当前 JD 原文或完整提取检查点',
    file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '当前文件 ID',
    file_name VARCHAR(256) NULL COMMENT '原始文件名称',
    mime_type VARCHAR(128) NULL COMMENT '原件 MIME 类型',
    file_extension VARCHAR(32) NULL COMMENT '文件后缀',
    size_bytes BIGINT UNSIGNED NULL COMMENT '原件字节数',
    structured_content JSON NULL COMMENT '手工结构化输入或提取检查点元数据',
    sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '当前输入的 SHA-256 摘要',
    current_fact_version INT UNSIGNED NULL COMMENT '当前已确认事实版本',
    data_version INT UNSIGNED NULL COMMENT '当前业务明细存储的结构化档案版本',
    draft_fact_version INT UNSIGNED NULL COMMENT '当前输入和基版下可编辑的最新草稿版本',
    parse_snapshot_id BIGINT NULL COMMENT '当前结构化档案对应的解析快照 ID',
    fact_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本职位已分配的最大档案版本号',
    confirmed_by VARCHAR(64) NULL COMMENT '确认人',
    confirmed_at DATETIME(3) NULL COMMENT '确认时间',
    review_note VARCHAR(1000) NULL COMMENT '复核说明',
    valid_until DATETIME(3) NULL COMMENT '职位事实有效截止时间',
    version INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本号',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_source_identity (tenant_id, source_system, source_job_key),
    KEY idx_job_tenant (tenant_id, is_deleted, id),
    KEY idx_job_file (file_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位档案主表、当前来源及原文和档案版本';

  CREATE TABLE stage_sections_job_parse_snapshot LIKE job_parse_snapshot;

  CREATE TABLE stage_sections_job_qualification (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    education_level_min TINYINT UNSIGNED NULL COMMENT '最低学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士',
    work_years_min DECIMAL(4,1) NULL COMMENT '最低工作年限',
    work_years_max DECIMAL(4,1) NULL COMMENT '最高工作年限',
    accepts_self_study TINYINT UNSIGNED NULL COMMENT '接收自考学历 0 否、1 是、2 不限',
    accepts_interns TINYINT UNSIGNED NULL COMMENT '接收实习生 0 否、1 是、2 不限',
    accepts_fresh_graduates TINYINT UNSIGNED NULL COMMENT '接收应届生 0 否、1 是、2 不限',
    related_experience TEXT NULL COMMENT '相关经验要求',
    other_requirements TEXT NULL COMMENT '其他任职要求',
    bonus_notes TEXT NULL COMMENT '加分项说明',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_qualification_job (job_id),
    CONSTRAINT ck_job_section_qualification_self_study CHECK (accepts_self_study IN (0, 1, 2)),
    CONSTRAINT ck_job_section_qualification_interns CHECK (accepts_interns IN (0, 1, 2)),
    CONSTRAINT ck_job_section_qualification_fresh_graduates CHECK (accepts_fresh_graduates IN (0, 1, 2))
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始职位事实的补充任职条件';

  CREATE TABLE stage_sections_job_basic (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    title VARCHAR(192) NULL COMMENT '职位名称',
    title_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准职位编码',
    source_job_no VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '来源职位编号',
    job_category_path JSON NULL COMMENT '职位类型层级路径，字符串数组',
    company_id BIGINT NULL COMMENT '用人单位 ID',
    company_name VARCHAR(192) NULL COMMENT '用人单位名称',
    work_city VARCHAR(128) NULL COMMENT '工作城市',
    work_city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '工作城市行政区划代码',
    industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准行业编码',
    employment_type TINYINT UNSIGNED NULL COMMENT '雇佣类型 1 全职、2 兼职、3 实习、4 合同用工',
    work_mode TINYINT UNSIGNED NULL COMMENT '办公方式 1 现场、2 混合、3 远程',
    position_coefficient DECIMAL(8,4) NULL COMMENT '职位系数',
    performance_coefficient DECIMAL(8,4) NULL COMMENT '绩效系数',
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
    CONSTRAINT ck_job_basic_employment_type CHECK (employment_type IN (1, 2, 3, 4)),
    CONSTRAINT ck_job_basic_work_mode CHECK (work_mode IN (1, 2, 3)),
    CONSTRAINT ck_job_basic_position_coefficient CHECK (position_coefficient >= 0),
    CONSTRAINT ck_job_basic_performance_coefficient CHECK (performance_coefficient >= 0),
    CONSTRAINT ck_job_basic_category_path CHECK (JSON_TYPE(job_category_path) = 'ARRAY'),
    CONSTRAINT ck_job_basic_keywords CHECK (JSON_TYPE(keywords) = 'ARRAY'),
    KEY idx_job_basic_city_title (work_city_code, title, is_deleted)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位基本信息与用工方式';

  CREATE TABLE stage_sections_job_duty (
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

  CREATE TABLE stage_sections_job_compensation (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    salary_min DECIMAL(12,2) NULL COMMENT '薪资下限',
    salary_max DECIMAL(12,2) NULL COMMENT '薪资上限',
    salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '币种代码',
    salary_period TINYINT UNSIGNED NULL COMMENT '计薪周期 1 按月、2 按年、3 按日、4 按小时',
    salary_notes TEXT NULL COMMENT '薪资补充说明',
    benefit_notes TEXT NULL COMMENT '福利补充说明',
    created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
      ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_job_compensation_job (job_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位薪资区间、计薪及福利说明';

  CREATE TABLE stage_sections_job_recruiting (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    job_id BIGINT NOT NULL COMMENT '所属职位 ID',
    planned_headcount INT UNSIGNED NULL COMMENT '本版本计划招聘人数',
    urgency TINYINT UNSIGNED NULL COMMENT '紧急程度 1 普通、2 紧急、3 特急',
    recruitment_purpose TINYINT UNSIGNED NULL COMMENT '招聘性质 1 实际需求、2 人才储备',
    expected_start_date DATE NULL COMMENT '预计到岗日期',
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
    CONSTRAINT ck_job_recruiting_urgency CHECK (urgency IN (1, 2, 3)),
    CONSTRAINT ck_job_recruiting_recruitment_purpose CHECK (recruitment_purpose IN (1, 2)),
    KEY idx_job_recruiting_status (status, is_deleted, job_id),
    CONSTRAINT ck_job_recruiting_status CHECK (status IN (1, 2, 3, 4, 5))
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位招聘计划与当前执行状态';

  START TRANSACTION WITH CONSISTENT SNAPSHOT;

  INSERT INTO stage_sections_job (
    id, tenant_id, source_system, source_job_key, current_input_id, source_version, source_sequence,
    ingest_method, source_url, source_locator, source_updated_at, received_at, jd_text, file_id,
    file_name, mime_type, file_extension, size_bytes, structured_content, sha256, current_fact_version,
    data_version, draft_fact_version, parse_snapshot_id, fact_revision, confirmed_by, confirmed_at,
    review_note, valid_until, version, created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    j.id, j.tenant_id, j.source_system, j.source_job_key, j.current_input_id, j.source_version,
    j.source_sequence, j.ingest_method, j.source_url, j.source_locator, j.source_updated_at,
    j.received_at, j.jd_text, j.file_id, j.file_name, j.mime_type, j.file_extension, j.size_bytes,
    j.structured_content, j.sha256, j.current_fact_version, j.data_version, j.draft_fact_version,
    j.parse_snapshot_id, j.fact_revision, j.confirmed_by, j.confirmed_at, j.review_note, j.valid_until,
    j.version, j.created_by, j.created_at, j.updated_by, j.updated_at, j.is_deleted
  FROM job j;

  INSERT INTO stage_sections_job_basic (
    id, job_id, title, title_concept_code, source_job_no, job_category_path, company_id, company_name,
    work_city, work_city_code, industry_concept_code, employment_type, work_mode, position_coefficient,
    performance_coefficient, job_notes, keywords, created_by, created_at, updated_by, updated_at,
    is_deleted
  )
  SELECT
    j.id, j.id, j.title, j.title_concept_code, j.source_job_no, j.job_category_path, j.company_id,
    j.company_name, j.work_city, j.work_city_code, j.industry_concept_code, j.employment_type,
    j.work_mode, j.position_coefficient, j.performance_coefficient, j.job_notes, j.keywords,
    j.created_by, j.created_at, j.updated_by, j.updated_at, j.is_deleted
  FROM job j
  WHERE j.data_version IS NOT NULL;

  INSERT INTO stage_sections_job_duty (
    id, job_id, summary_text, responsibilities, work_context, created_by, created_at, updated_by,
    updated_at, is_deleted
  )
  SELECT
    j.id, j.id, j.summary_text, j.responsibilities, j.work_context, j.created_by, j.created_at,
    j.updated_by, j.updated_at, j.is_deleted
  FROM job j
  WHERE j.data_version IS NOT NULL;

  INSERT INTO stage_sections_job_compensation (
    id, job_id, salary_min, salary_max, salary_currency, salary_period, salary_notes, benefit_notes,
    created_by, created_at, updated_by, updated_at, is_deleted
  )
  SELECT
    j.id, j.id, j.salary_min, j.salary_max, j.salary_currency, j.salary_period, j.salary_notes,
    j.benefit_notes, j.created_by, j.created_at, j.updated_by, j.updated_at, j.is_deleted
  FROM job j
  WHERE j.data_version IS NOT NULL;

  INSERT INTO stage_sections_job_recruiting (
    id, job_id, planned_headcount, urgency, recruitment_purpose, expected_start_date, status,
    open_headcount, headcount_change_note, recruiting_started_on, created_by, created_at, updated_by,
    updated_at, is_deleted
  )
  SELECT
    j.id, j.id, j.planned_headcount, j.urgency, j.recruitment_purpose, j.expected_start_date, j.status,
    j.open_headcount, j.headcount_change_note, j.recruiting_started_on, j.created_by, j.created_at,
    j.updated_by, j.updated_at, j.is_deleted
  FROM job j;

  INSERT INTO stage_sections_job_qualification (
    id, job_id, education_level_min, work_years_min, work_years_max, accepts_self_study, accepts_interns,
    accepts_fresh_graduates, related_experience, other_requirements, bonus_notes, created_by, created_at,
    updated_by, updated_at, is_deleted
  )
  SELECT
    q.id, q.job_id, j.education_level_min, j.work_years_min, j.work_years_max, q.accepts_self_study,
    q.accepts_interns, q.accepts_fresh_graduates, q.related_experience, q.other_requirements,
    q.bonus_notes, q.created_by, q.created_at, q.updated_by, q.updated_at, q.is_deleted
  FROM job_qualification q JOIN job j ON j.id = q.job_id
  WHERE q.is_deleted = 0;

  INSERT INTO stage_sections_job_qualification (
    id, job_id, education_level_min, work_years_min, work_years_max, created_by, created_at, updated_by,
    updated_at, is_deleted
  )
  SELECT
    old.max_id + ROW_NUMBER() OVER (ORDER BY j.id), j.id, j.education_level_min, j.work_years_min,
    j.work_years_max, j.created_by, j.created_at, j.updated_by, j.updated_at, j.is_deleted
  FROM job j
  CROSS JOIN (SELECT COALESCE(MAX(id), 0) AS max_id FROM job_qualification) old
  LEFT JOIN job_qualification q ON q.job_id = j.id AND q.is_deleted = 0
  WHERE q.id IS NULL AND (j.education_level_min IS NOT NULL OR j.work_years_min IS NOT NULL OR j.work_years_max IS NOT NULL);

  INSERT INTO stage_sections_job_parse_snapshot SELECT * FROM job_parse_snapshot;
  UPDATE stage_sections_job_parse_snapshot s
  JOIN stage_sections_job j ON j.parse_snapshot_id = s.id AND j.id = s.job_id
  JOIN stage_sections_job_basic b ON b.job_id = j.id
  JOIN stage_sections_job_duty d ON d.job_id = j.id
  JOIN stage_sections_job_compensation c ON c.job_id = j.id
  JOIN stage_sections_job_recruiting r ON r.job_id = j.id
  LEFT JOIN stage_sections_job_qualification q ON q.job_id = j.id
  SET s.fact_revisions = JSON_SET(
    s.fact_revisions, CONCAT('$."', j.data_version, '".field_source_ids'),
    JSON_MERGE_PATCH(JSON_OBJECT(), JSON_OBJECT('job_basic', b.id, 'job_duty', d.id,
      'job_compensation', c.id, 'job_recruiting', r.id, 'job_qualification', q.id))
  ), s.updated_at = s.updated_at;

  IF (SELECT COUNT(*) FROM stage_sections_job) <> (SELECT COUNT(*) FROM job)
    OR (SELECT COUNT(*) FROM stage_sections_job_parse_snapshot) <> (SELECT COUNT(*) FROM job_parse_snapshot)
    OR (SELECT COUNT(*) FROM stage_sections_job_recruiting) <> (SELECT COUNT(*) FROM job)
    OR (SELECT COUNT(*) FROM stage_sections_job_basic) <> (SELECT COUNT(*) FROM job WHERE data_version IS NOT NULL)
    OR (SELECT COUNT(*) FROM stage_sections_job_duty) <> (SELECT COUNT(*) FROM job WHERE data_version IS NOT NULL)
    OR (SELECT COUNT(*) FROM stage_sections_job_compensation) <> (SELECT COUNT(*) FROM job WHERE data_version IS NOT NULL)
    OR EXISTS (
    SELECT 1 FROM job_qualification q LEFT JOIN stage_sections_job_qualification n ON n.id = q.id AND n.job_id = q.job_id
    WHERE q.is_deleted = 0 AND n.id IS NULL
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '职位档案业务明细迁移验证失败。';
  END IF;
  COMMIT;

  RENAME TABLE
    job TO archive_sections_job_20261205,
    job_parse_snapshot TO archive_sections_job_parse_snapshot_20261205,
    job_qualification TO archive_sections_job_qualification_20261205,
    stage_sections_job TO job,
    stage_sections_job_parse_snapshot TO job_parse_snapshot,
    stage_sections_job_qualification TO job_qualification,
    stage_sections_job_basic TO job_basic,
    stage_sections_job_duty TO job_duty,
    stage_sections_job_compensation TO job_compensation,
    stage_sections_job_recruiting TO job_recruiting;

  -- 已发布版本及关联记录继续使用原构建 ID。后台按新版提示词证据输入重新登记未完成构建。
  UPDATE job_portrait_build
  SET state = 5, locked_by = NULL, lease_expire_at = NULL, finished_at = COALESCE(finished_at, CURRENT_TIMESTAMP(3))
  WHERE state IN (1, 2) AND is_deleted = 0 AND producer_version <> 'job-portrait-v4';
  DO RELEASE_LOCK(lock_name);
END//
DELIMITER ;

CALL migrate_job_business_sections();
DROP PROCEDURE migrate_job_business_sections;
