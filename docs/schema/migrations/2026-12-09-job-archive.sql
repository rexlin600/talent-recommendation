-- Run once on the prior local schema with backend and workers stopped,
-- after creating a verified backup. MySQL DDL implicitly commits.
-- This migration does not touch parse tasks, portraits, or recommendation rows.
SET SESSION lock_wait_timeout = 5;
SET NAMES utf8mb4;

ALTER TABLE job_basic
  ADD COLUMN industry_name VARCHAR(192) NULL COMMENT '原始行业名称' AFTER company_name,
  ADD COLUMN recruiting_ends_on DATE NULL COMMENT '本轮招聘截止日期' AFTER recruiting_started_on,
  MODIFY COLUMN title VARCHAR(192) NULL COMMENT '原始岗位名称',
  MODIFY COLUMN company_name VARCHAR(192) NOT NULL DEFAULT '未提及' COMMENT '原始用人单位名称',
  MODIFY COLUMN title_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准岗位编码，关联 kb_position；标准名称实时查询',
  MODIFY COLUMN industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准行业编码，关联 kb_industry；标准名称实时查询';

-- Keep the legacy notes as duty notes. Preserve original audit times on UPDATE.
ALTER TABLE job_duty ADD COLUMN job_notes TEXT NULL COMMENT '其他岗位职责补充说明' AFTER work_context,
  MODIFY COLUMN work_context JSON NULL COMMENT '其他作业场景说明，字符串数组';
INSERT INTO job_duty (job_id, job_notes, created_by, created_at, updated_by, updated_at, is_deleted)
SELECT b.job_id, b.job_notes, b.created_by, b.created_at, b.updated_by, b.updated_at, b.is_deleted
FROM job_basic b LEFT JOIN job_duty d ON d.job_id = b.job_id
WHERE b.job_notes IS NOT NULL AND d.id IS NULL;
UPDATE job_duty d JOIN job_basic b ON d.job_id = b.job_id
SET d.job_notes = b.job_notes, d.updated_at = d.updated_at
WHERE b.job_notes IS NOT NULL;
ALTER TABLE job_basic DROP COLUMN job_notes;

ALTER TABLE job_qualification
  ADD COLUMN qualification_summary VARCHAR(100) NULL COMMENT '任职资格摘要',
  ADD COLUMN qualifications JSON NULL COMMENT '有序任职资格，字符串数组',
  ADD COLUMN qualification_notes TEXT NULL COMMENT '任职资格其他说明',
  COMMENT = '岗位任职资格的摘要、结构化条目与说明';
-- Use a JSON array with the original text as its one item. Multiline source
-- wording remains intact, including as evidence for historical requirements.
UPDATE job_qualification
SET qualifications = JSON_ARRAY(qualification_text), updated_at = updated_at
WHERE qualification_text IS NOT NULL AND CHAR_LENGTH(TRIM(qualification_text)) > 0;
ALTER TABLE job_qualification DROP COLUMN qualification_text;

ALTER TABLE job_work_address
  ADD COLUMN province_name VARCHAR(128) NULL COMMENT '工作省份' AFTER work_city,
  ADD COLUMN city_name VARCHAR(128) NULL COMMENT '工作城市' AFTER province_name,
  ADD COLUMN district_name VARCHAR(128) NULL COMMENT '工作区县' AFTER city_name,
  MODIFY COLUMN work_city VARCHAR(386) NULL COMMENT '用于检索的省市区组合展示名';
UPDATE job_work_address
SET province_name = CASE
      WHEN work_city LIKE '%/%' THEN SUBSTRING_INDEX(work_city, '/', 1)
      WHEN district_code IS NULL AND city_code IS NULL
        AND (province_code IS NOT NULL OR work_city REGEXP '(省|自治区)$') THEN work_city END,
    city_name = CASE
      WHEN work_city LIKE '%/%' THEN SUBSTRING_INDEX(SUBSTRING_INDEX(work_city, '/', 2), '/', -1)
      WHEN district_code IS NULL AND (city_code IS NOT NULL OR (province_code IS NULL
        AND work_city NOT REGEXP '(省|自治区|区|县|旗)$')) THEN work_city END,
    district_name = CASE
      WHEN work_city LIKE '%/%/%' THEN SUBSTRING_INDEX(work_city, '/', -1)
      WHEN work_city NOT LIKE '%/%' AND (district_code IS NOT NULL OR work_city REGEXP '(区|县|旗)$')
        AND work_city NOT REGEXP '(自治区)$' THEN work_city END,
    updated_at = updated_at
WHERE work_city IS NOT NULL AND CHAR_LENGTH(work_city) <= 128;
-- Import paths resolve current names via kb_region; retain original combined
-- labels and raw location in migration rather than guessing unknown place names.

RENAME TABLE job_employment_plan TO job_plan, job_work_schedule TO job_work_time;
ALTER TABLE job_plan
  RENAME INDEX uk_job_employment_plan_job TO uk_job_plan_job,
  ADD COLUMN assessment_items JSON NULL COMMENT '有序考核标准，字符串数组' AFTER pay_description,
  MODIFY COLUMN duration_unit TINYINT UNSIGNED NULL COMMENT '时长单位 1 小时、2 天、3 周、4 月、NULL 未记录或不能确认',
  MODIFY COLUMN pay_policy TINYINT UNSIGNED NULL COMMENT '薪酬方式 1 无薪、2 有薪、3 按正式薪资、NULL 未记录或不能确认',
  MODIFY COLUMN off_job_training TINYINT UNSIGNED NULL COMMENT '是否脱产培训 0 否、1 是、NULL 未记录或不能确认';
ALTER TABLE job_work_time
  RENAME INDEX uk_job_work_schedule_job TO uk_job_work_time_job,
  MODIFY COLUMN schedule_text TEXT NULL COMMENT '工作时间摘要',
  MODIFY COLUMN break_text TEXT NULL COMMENT '午休或工间休息时段说明';

CREATE TABLE job_work_content (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  content_summary VARCHAR(100) NULL COMMENT '工作内容摘要',
  content_items JSON NULL COMMENT '有序工作内容，字符串数组',
  content_notes TEXT NULL COMMENT '其他工作内容说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_work_content_job (job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位的结构化工作内容';

ALTER TABLE job_compensation
  MODIFY COLUMN salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '明确币种，未指定币种的新薪资默认 CNY（历史空值表示未知）',
  MODIFY COLUMN salary_period TINYINT UNSIGNED NULL COMMENT '计薪周期 1 按月、2 按年、3 按日、4 按小时、NULL 未记录或不能确认';
ALTER TABLE job_contact
  ADD COLUMN email_ciphertext VARCHAR(512) NULL COMMENT '邮箱密文' AFTER wechat_ciphertext,
  MODIFY COLUMN contact_type TINYINT UNSIGNED NULL COMMENT '联系人类型 1 客户负责人、2 面试联系人、3 招聘对接、NULL 未记录或不能确认';
ALTER TABLE job_interview
  ADD COLUMN contact_id BIGINT NULL COMMENT '招聘联系人 ID，仅可引用同一岗位 job_contact 记录' AFTER mode,
  ADD COLUMN feedback_time VARCHAR(300) NULL COMMENT '面试反馈时间或相对时限' AFTER schedule_text,
  MODIFY COLUMN mode TINYINT UNSIGNED NULL COMMENT '面试方式 1 现场、2 视频、3 电话、NULL 未记录或不能确认';
UPDATE job_interview i LEFT JOIN (
  SELECT job_id, interview_round_no, MIN(id) AS contact_id
  FROM job_contact WHERE is_deleted = 0 AND interview_round_no IS NOT NULL
  GROUP BY job_id, interview_round_no HAVING COUNT(*) = 1
) c ON i.job_id = c.job_id AND i.round_no = c.interview_round_no
SET i.contact_id = CASE WHEN i.is_deleted = 0 AND i.round_no > 0 THEN c.contact_id END,
    i.feedback_time = CASE
      WHEN i.feedback_days = 0 THEN '当天'
      WHEN i.feedback_days IS NOT NULL THEN CONCAT(i.feedback_days, ' 天内') END,
    i.notes = CASE WHEN i.interviewer_role IS NULL THEN i.notes
      ELSE CONCAT_WS(CHAR(10), NULLIF(i.notes, ''), CONCAT('面试官角色：', i.interviewer_role)) END,
    i.updated_at = i.updated_at;
ALTER TABLE job_interview DROP COLUMN interviewer_role, DROP COLUMN feedback_days;
ALTER TABLE job_onboarding
  MODIFY COLUMN items JSON NULL COMMENT '入职需要携带的材料，字符串数组',
  ADD COLUMN notes TEXT NULL COMMENT '入职步骤、时间节点及其他说明' AFTER items,
  MODIFY COLUMN need_offer TINYINT UNSIGNED NULL COMMENT '是否需发 Offer 0 否、1 是、NULL 未记录或不能确认';

-- Recover original industry wording when the current immutable source recorded it.
-- The same migration works before or after the common parse-table cutover.
SET @archive_industry_backfill = IF(
  EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_parse_snapshot'),
  'UPDATE job_basic b JOIN job j ON j.id = b.job_id JOIN job_parse_snapshot s
   ON s.id = j.parse_snapshot_id AND s.job_id = j.id
   SET b.industry_name = LEFT(COALESCE(
     NULLIF(JSON_UNQUOTE(JSON_EXTRACT(s.parsed_json, ''$.evidence.industry_name[0].value'')), ''null''),
     NULLIF(JSON_UNQUOTE(JSON_EXTRACT(s.parsed_json, ''$.evidence.industry_name[0].quote'')), ''null'')), 192),
     b.updated_at = b.updated_at
   WHERE b.industry_name IS NULL AND s.is_deleted = 0',
  'UPDATE job_basic b JOIN job j ON j.id = b.job_id JOIN parse_snapshot s
   ON s.id = j.parse_snapshot_id AND s.batch_type = 2 AND s.instance_id = j.id
   SET b.industry_name = LEFT(COALESCE(
     NULLIF(JSON_UNQUOTE(JSON_EXTRACT(s.parsed_json, ''$.evidence.industry_name[0].value'')), ''null''),
     NULLIF(JSON_UNQUOTE(JSON_EXTRACT(s.parsed_json, ''$.evidence.industry_name[0].quote'')), ''null'')), 192),
     b.updated_at = b.updated_at
   WHERE b.industry_name IS NULL AND s.is_deleted = 0'
);
PREPARE archive_industry_backfill FROM @archive_industry_backfill;
EXECUTE archive_industry_backfill;
DEALLOCATE PREPARE archive_industry_backfill;
