-- 在已经有六张岗位表的目标业务库中执行，适用 MySQL 8.0。
-- 每张旧表的新增字段、索引与约束在同一条 ALTER 内提交。中断后可在同一库重跑。
-- 保留历史快照与已确认画像的原值。新增字段和批次关联保持 NULL，直至有可靠数据。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

SET @job_management_ddl = IF(
  EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job' AND COLUMN_NAME = 'open_headcount'
  ),
  'DO 0',
  'ALTER TABLE job
    ADD COLUMN open_headcount INT UNSIGNED NULL COMMENT ''当前待招人数'' AFTER status,
    ADD COLUMN recruiting_started_on DATE NULL COMMENT ''本轮招聘开始日期'' AFTER open_headcount'
);
PREPARE job_management_stmt FROM @job_management_ddl;
EXECUTE job_management_stmt;
DEALLOCATE PREPARE job_management_stmt;

SET @job_management_ddl = IF(
  EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_source' AND COLUMN_NAME = 'mime_type'
  ),
  'DO 0',
  'ALTER TABLE job_source
    ADD COLUMN mime_type VARCHAR(128) NULL COMMENT ''原件 MIME 类型'' AFTER file_name,
    ADD COLUMN file_extension VARCHAR(32) NULL COMMENT ''文件后缀'' AFTER mime_type,
    ADD COLUMN size_bytes BIGINT UNSIGNED NULL COMMENT ''原件字节数'' AFTER file_extension'
);
PREPARE job_management_stmt FROM @job_management_ddl;
EXECUTE job_management_stmt;
DEALLOCATE PREPARE job_management_stmt;

SET @job_management_ddl = IF(
  EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_parse_task' AND COLUMN_NAME = 'batch_id'
  ),
  'DO 0',
  'ALTER TABLE job_parse_task
    ADD COLUMN batch_id BIGINT NULL COMMENT ''所属解析批次 ID'' AFTER job_source_id,
    ADD KEY idx_job_parse_task_batch (batch_id, is_deleted, id)'
);
PREPARE job_management_stmt FROM @job_management_ddl;
EXECUTE job_management_stmt;
DEALLOCATE PREPARE job_management_stmt;

SET @job_management_ddl = IF(
  EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_profile' AND COLUMN_NAME = 'planned_headcount'
  ),
  'DO 0',
  'ALTER TABLE job_profile
    ADD COLUMN planned_headcount INT UNSIGNED NULL COMMENT ''本版本计划招聘人数'' AFTER work_context,
    ADD COLUMN urgency TINYINT UNSIGNED NULL COMMENT ''紧急程度 1 普通、2 紧急、3 特急'' AFTER planned_headcount,
    ADD COLUMN recruitment_purpose TINYINT UNSIGNED NULL COMMENT ''招聘性质 1 实际需求、2 人才储备'' AFTER urgency,
    ADD COLUMN employment_type TINYINT UNSIGNED NULL COMMENT ''雇佣类型 1 全职、2 兼职、3 实习、4 合同用工'' AFTER recruitment_purpose,
    ADD COLUMN work_mode TINYINT UNSIGNED NULL COMMENT ''办公方式 1 现场、2 混合、3 远程'' AFTER employment_type,
    ADD COLUMN expected_start_date DATE NULL COMMENT ''预计到岗日期'' AFTER work_mode,
    ADD COLUMN schedule_text TEXT NULL COMMENT ''工作排班说明'' AFTER expected_start_date,
    ADD COLUMN salary_notes TEXT NULL COMMENT ''薪资补充说明'' AFTER schedule_text,
    ADD COLUMN benefit_notes TEXT NULL COMMENT ''福利补充说明'' AFTER salary_notes,
    ADD CONSTRAINT ck_job_profile_urgency CHECK (urgency IN (1, 2, 3)),
    ADD CONSTRAINT ck_job_profile_recruitment_purpose CHECK (recruitment_purpose IN (1, 2)),
    ADD CONSTRAINT ck_job_profile_employment_type CHECK (employment_type IN (1, 2, 3, 4)),
    ADD CONSTRAINT ck_job_profile_work_mode CHECK (work_mode IN (1, 2, 3))'
);
PREPARE job_management_stmt FROM @job_management_ddl;
EXECUTE job_management_stmt;
DEALLOCATE PREPARE job_management_stmt;

CREATE TABLE IF NOT EXISTS job_parse_batch (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '解析批次主键',
  tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户 ID',
  batch_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '租户内批次幂等键',
  label VARCHAR(192) NULL COMMENT '批次名称',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_parse_batch_key (tenant_id, batch_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位解析执行批次';

CREATE TABLE IF NOT EXISTS job_qualification (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '岗位画像 ID',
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
  UNIQUE KEY uk_job_qualification_profile (job_profile_id),
  CONSTRAINT ck_job_qualification_self_study CHECK (accepts_self_study IN (0, 1, 2)),
  CONSTRAINT ck_job_qualification_interns CHECK (accepts_interns IN (0, 1, 2)),
  CONSTRAINT ck_job_qualification_fresh_graduates CHECK (accepts_fresh_graduates IN (0, 1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像的补充任职条件';

CREATE TABLE IF NOT EXISTS job_work_location (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '岗位画像 ID',
  sort_order SMALLINT UNSIGNED NOT NULL COMMENT '展示顺序',
  province_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '省级行政区划代码',
  city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '市级行政区划代码',
  district_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '区县级行政区划代码',
  location_text VARCHAR(300) NOT NULL COMMENT '地点原文或展示名称',
  address_detail VARCHAR(300) NULL COMMENT '详细工作地址',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_work_location_profile (job_profile_id, sort_order),
  KEY idx_job_work_location_city (city_code, is_deleted, job_profile_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像的工作地点';

CREATE TABLE IF NOT EXISTS job_compensation_item (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '岗位画像 ID',
  item_code SMALLINT UNSIGNED NOT NULL COMMENT '薪酬福利项 101 底薪、102 绩效、103 提成、104 全勤、105 奖金、199 其他薪资、201 社保、202 公积金、203 餐食、204 住宿、205 带薪休假、206 交通、207 补充保险、299 其他福利',
  description VARCHAR(500) NULL COMMENT '该项条件或说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_compensation_item_profile (job_profile_id, item_code),
  CONSTRAINT ck_job_compensation_item_code
    CHECK (item_code IN (101, 102, 103, 104, 105, 199, 201, 202, 203, 204, 205, 206, 207, 299))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像的薪资组成与福利';

CREATE TABLE IF NOT EXISTS job_employment_stage (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '岗位画像 ID',
  stage_type TINYINT UNSIGNED NOT NULL COMMENT '阶段 1 试用、2 试岗、3 培训',
  duration_value DECIMAL(6,2) NULL COMMENT '时长数值',
  duration_unit TINYINT UNSIGNED NULL COMMENT '时长单位 1 小时、2 天、3 周、4 月',
  pay_policy TINYINT UNSIGNED NULL COMMENT '薪酬方式 1 无薪、2 有薪、3 按正式薪资',
  off_job_training TINYINT UNSIGNED NULL COMMENT '是否脱产培训 0 否、1 是',
  pay_description VARCHAR(500) NULL COMMENT '该阶段薪酬说明',
  assessment_text TEXT NULL COMMENT '考核说明',
  notes TEXT NULL COMMENT '阶段补充说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_employment_stage_profile (job_profile_id, stage_type),
  CONSTRAINT ck_job_employment_stage_type CHECK (stage_type IN (1, 2, 3)),
  CONSTRAINT ck_job_employment_stage_duration_unit CHECK (duration_unit IN (1, 2, 3, 4)),
  CONSTRAINT ck_job_employment_stage_duration CHECK (
    (duration_value IS NULL AND duration_unit IS NULL)
    OR (duration_value IS NOT NULL AND duration_unit IS NOT NULL AND duration_value > 0)
  ),
  CONSTRAINT ck_job_employment_stage_pay_policy CHECK (pay_policy IN (1, 2, 3)),
  CONSTRAINT ck_job_employment_stage_training CHECK (
    off_job_training IS NULL OR (stage_type = 3 AND off_job_training IN (0, 1))
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像的试用、试岗与培训条件';

CREATE TABLE IF NOT EXISTS job_onboarding (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '岗位画像 ID',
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
  UNIQUE KEY uk_job_onboarding_profile (job_profile_id),
  CONSTRAINT ck_job_onboarding_need_offer CHECK (need_offer IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像的入职条件与材料';

CREATE TABLE IF NOT EXISTS job_interview_round (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '岗位画像 ID',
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
  UNIQUE KEY uk_job_interview_round_profile (job_profile_id, round_no),
  CONSTRAINT ck_job_interview_round_no CHECK (round_no > 0),
  CONSTRAINT ck_job_interview_round_mode CHECK (mode IN (1, 2, 3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像的面试轮次';

CREATE TABLE IF NOT EXISTS job_recruiting_contact (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '岗位画像 ID',
  sort_order SMALLINT UNSIGNED NOT NULL COMMENT '展示顺序',
  interview_round_no SMALLINT UNSIGNED NULL COMMENT '同一画像下关联的面试轮次',
  name VARCHAR(128) NOT NULL COMMENT '联系人名称',
  department VARCHAR(128) NULL COMMENT '部门',
  role_name VARCHAR(128) NULL COMMENT '招聘角色',
  phone_ciphertext VARCHAR(512) NULL COMMENT '电话密文',
  wechat_ciphertext VARCHAR(512) NULL COMMENT '微信密文',
  notes VARCHAR(500) NULL COMMENT '联系说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_recruiting_contact_profile (job_profile_id, sort_order),
  CONSTRAINT ck_job_recruiting_contact_round CHECK (interview_round_no > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像的招聘联系人';
