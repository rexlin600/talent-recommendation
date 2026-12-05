-- 在已部署 2026-12-04-job-management.sql 的目标业务库执行。
-- 迁移所有历史画像。旧排班正文先复制到独立子表，再移除原列。可重复执行。
SET NAMES utf8mb4;
SET time_zone = '+08:00';

SET @job_profile_sections_ddl = IF(
  EXISTS (SELECT 1 FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job' AND COLUMN_NAME = 'headcount_change_note'),
  'DO 0',
  'ALTER TABLE job ADD COLUMN headcount_change_note TEXT NULL COMMENT ''最近一次待招人数调整说明'' AFTER open_headcount'
);
PREPARE job_profile_sections_stmt FROM @job_profile_sections_ddl;
EXECUTE job_profile_sections_stmt;
DEALLOCATE PREPARE job_profile_sections_stmt;

SET @job_profile_sections_ddl = IF(
  EXISTS (SELECT 1 FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_profile' AND COLUMN_NAME = 'source_job_no'),
  'DO 0',
  'ALTER TABLE job_profile
    ADD COLUMN source_job_no VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT ''来源职位编号'' AFTER title_concept_code,
    ADD COLUMN job_category_path JSON NULL COMMENT ''职位类型层级路径，字符串数组'' AFTER source_job_no,
    ADD COLUMN position_coefficient DECIMAL(8,4) NULL COMMENT ''职位系数'' AFTER expected_start_date,
    ADD COLUMN performance_coefficient DECIMAL(8,4) NULL COMMENT ''绩效系数'' AFTER position_coefficient,
    ADD COLUMN job_notes TEXT NULL COMMENT ''其他职位备注'' AFTER performance_coefficient,
    ADD COLUMN keywords JSON NULL COMMENT ''职位关键词，字符串数组'' AFTER job_notes,
    ADD CONSTRAINT ck_job_profile_position_coefficient CHECK (position_coefficient >= 0),
    ADD CONSTRAINT ck_job_profile_performance_coefficient CHECK (performance_coefficient >= 0),
    ADD CONSTRAINT ck_job_profile_category_path CHECK (JSON_TYPE(job_category_path) = ''ARRAY''),
    ADD CONSTRAINT ck_job_profile_keywords CHECK (JSON_TYPE(keywords) = ''ARRAY'')'
);
PREPARE job_profile_sections_stmt FROM @job_profile_sections_ddl;
EXECUTE job_profile_sections_stmt;
DEALLOCATE PREPARE job_profile_sections_stmt;

SET @job_profile_sections_ddl = IF(
  EXISTS (SELECT 1 FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_recruiting_contact' AND COLUMN_NAME = 'contact_type'),
  'DO 0',
  'ALTER TABLE job_recruiting_contact
    ADD COLUMN contact_type TINYINT UNSIGNED NULL COMMENT ''联系人类型 1 客户负责人、2 面试联系人、3 招聘对接'' AFTER interview_round_no,
    ADD CONSTRAINT ck_job_recruiting_contact_type CHECK (contact_type IN (1, 2, 3))'
);
PREPARE job_profile_sections_stmt FROM @job_profile_sections_ddl;
EXECUTE job_profile_sections_stmt;
DEALLOCATE PREPARE job_profile_sections_stmt;

CREATE TABLE IF NOT EXISTS job_client (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '岗位画像 ID',
  project_name VARCHAR(192) NULL COMMENT '所属项目名称',
  customer_name VARCHAR(192) NULL COMMENT '客户名称，独立于用人单位',
  group_tag VARCHAR(128) NULL COMMENT '集团标签',
  store_info VARCHAR(256) NULL COMMENT '门店信息',
  public_display TINYINT UNSIGNED NULL COMMENT '是否对外展示 0 否、1 是',
  display_customer_name TINYINT UNSIGNED NULL COMMENT '是否展示客户公司名称 0 否、1 是',
  introduction TEXT NULL COMMENT '职位介绍',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_client_profile (job_profile_id),
  CONSTRAINT ck_job_client_public_display CHECK (public_display IN (0, 1)),
  CONSTRAINT ck_job_client_display_customer CHECK (display_customer_name IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像的客户与发布信息';

CREATE TABLE IF NOT EXISTS job_work_schedule (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '岗位画像 ID',
  schedule_text TEXT NULL COMMENT '工作排班说明',
  start_time TIME NULL COMMENT '本地上班时刻',
  end_time TIME NULL COMMENT '本地下班时刻，早于上班时刻表示跨午夜',
  break_text TEXT NULL COMMENT '休息间隔说明',
  rest_text TEXT NULL COMMENT '休息安排说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_work_schedule_profile (job_profile_id),
  CONSTRAINT ck_job_work_schedule_start CHECK (start_time >= '00:00:00' AND start_time < '24:00:00'),
  CONSTRAINT ck_job_work_schedule_end CHECK (end_time >= '00:00:00' AND end_time < '24:00:00')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像的工作时间和休息安排';

-- 只迁移能完整放入新字段的字符串，其他原有 JSON 仍保留在 work_context。
START TRANSACTION;

UPDATE job_profile
SET source_job_no = JSON_UNQUOTE(JSON_EXTRACT(work_context, '$.source_job_no')),
    updated_at = updated_at
WHERE source_job_no IS NULL
  AND JSON_TYPE(JSON_EXTRACT(work_context, '$.source_job_no')) = 'STRING'
  AND CHAR_LENGTH(JSON_UNQUOTE(JSON_EXTRACT(work_context, '$.source_job_no'))) BETWEEN 1 AND 128;

INSERT INTO job_client (job_profile_id, customer_name, created_by, created_at, updated_by, updated_at, is_deleted)
SELECT p.id, JSON_UNQUOTE(JSON_EXTRACT(p.work_context, '$.customer_name')),
       p.created_by, p.created_at, p.updated_by, p.updated_at, p.is_deleted
FROM job_profile p
WHERE JSON_TYPE(JSON_EXTRACT(p.work_context, '$.customer_name')) = 'STRING'
  AND CHAR_LENGTH(JSON_UNQUOTE(JSON_EXTRACT(p.work_context, '$.customer_name'))) BETWEEN 1 AND 192
  AND NOT EXISTS (SELECT 1 FROM job_client c WHERE c.job_profile_id = p.id);

UPDATE job_profile
SET work_context = JSON_REMOVE(work_context, '$.source_job_no'), updated_at = updated_at
WHERE JSON_TYPE(JSON_EXTRACT(work_context, '$.source_job_no')) = 'STRING'
  AND source_job_no = JSON_UNQUOTE(JSON_EXTRACT(work_context, '$.source_job_no'));

UPDATE job_profile p
JOIN job_client c ON c.job_profile_id = p.id AND c.is_deleted = p.is_deleted
SET p.work_context = JSON_REMOVE(p.work_context, '$.customer_name'), p.updated_at = p.updated_at
WHERE JSON_TYPE(JSON_EXTRACT(p.work_context, '$.customer_name')) = 'STRING'
  AND BINARY c.customer_name = BINARY JSON_UNQUOTE(JSON_EXTRACT(p.work_context, '$.customer_name'));

SET @job_profile_legacy_schedule = EXISTS (
  SELECT 1 FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_profile' AND COLUMN_NAME = 'schedule_text'
);
SET @job_profile_sections_ddl = IF(
  @job_profile_legacy_schedule,
  'INSERT INTO job_work_schedule
     (job_profile_id, schedule_text, created_by, created_at, updated_by, updated_at, is_deleted)
   SELECT p.id, p.schedule_text, p.created_by, p.created_at, p.updated_by, p.updated_at, p.is_deleted
   FROM job_profile p
   WHERE p.schedule_text IS NOT NULL
   ON DUPLICATE KEY UPDATE
     updated_at = job_work_schedule.updated_at,
     schedule_text = COALESCE(job_work_schedule.schedule_text, VALUES(schedule_text))',
  'DO 0'
);
PREPARE job_profile_sections_stmt FROM @job_profile_sections_ddl;
EXECUTE job_profile_sections_stmt;
DEALLOCATE PREPARE job_profile_sections_stmt;
COMMIT;

SET @job_profile_sections_ddl = IF(
  @job_profile_legacy_schedule,
  'ALTER TABLE job_profile DROP COLUMN schedule_text',
  'DO 0'
);
PREPARE job_profile_sections_stmt FROM @job_profile_sections_ddl;
EXECUTE job_profile_sections_stmt;
DEALLOCATE PREPARE job_profile_sections_stmt;
