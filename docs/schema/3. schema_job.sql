-- 岗位域表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 审计时间和应用连接统一使用 UTC+08:00。
-- 应用在事务内校验来源、解析批次、岗位原始事实、画像及子表的归属和有效状态。
-- 新库使用本文件。旧库按阶段执行 migrations 中适用的增量 SQL。
-- 连接时选择目标业务库。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 同一来源岗位共用 job.id。多岗位输入拆成稳定单元后分别接入。
CREATE TABLE job (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '岗位主键',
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
  parse_snapshot_id BIGINT NULL COMMENT '当前结构化档案对应的解析快照 ID',
  facts_token INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '结构化事实变更令牌，用于拒绝过期画像和推荐计算',
  confirmed_by VARCHAR(64) NULL COMMENT '确认人',
  confirmed_at DATETIME(3) NULL COMMENT '确认时间',
  review_note VARCHAR(1000) NULL COMMENT '复核说明',
  valid_until DATETIME(3) NULL COMMENT '岗位事实有效截止时间',
  change_token INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '岗位更新并发令牌',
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位当前档案、来源和原文';

-- 一次上传、粘贴或人工接入形成一个解析批次。进度按每份输入的最新尝试汇总。
CREATE TABLE job_parse_task (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位解析批次任务';

-- 一份岗位的一次解析对应一条快照。重试沿用输入编号，历史输入及原件引用按次留存。
CREATE TABLE job_parse_snapshot (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '单份岗位解析快照主键',
  parse_task_id BIGINT NOT NULL COMMENT '解析批次 ID',
  job_id BIGINT NOT NULL COMMENT '岗位 ID',
  input_id BIGINT NOT NULL COMMENT '同一份岗位输入的稳定编号',
  source_version VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '输入版本',
  source_sequence BIGINT UNSIGNED NULL COMMENT '来源序号',
  ingest_method TINYINT UNSIGNED NOT NULL COMMENT '接入方式',
  source_url VARCHAR(1024) NULL COMMENT '来源链接',
  source_locator JSON NULL COMMENT '来源定位',
  source_updated_at DATETIME(3) NULL COMMENT '来源更新时间',
  received_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '原输入接收时间',
  input_text MEDIUMTEXT NULL COMMENT '历史输入原文或完整提取检查点',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '该输入的文件 ID',
  file_name VARCHAR(256) NULL COMMENT '原始文件名称',
  mime_type VARCHAR(128) NULL COMMENT '原件 MIME 类型',
  file_extension VARCHAR(32) NULL COMMENT '文件后缀',
  size_bytes BIGINT UNSIGNED NULL COMMENT '原件字节数',
  structured_content JSON NULL COMMENT '手工结构化输入或提取检查点元数据',
  sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '输入的 SHA-256 摘要',
  attempt_no SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '来源内尝试序号',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '执行状态 1 待执行、2 执行中、3 成功、4 失败、5 已取消',
  parser_version VARCHAR(64) NOT NULL COMMENT '岗位原文抽取或映射规则版本',
  model_version VARCHAR(64) NULL COMMENT '映射模型版本',
  locked_by VARCHAR(64) NULL COMMENT '租约持有者',
  lease_expire_at DATETIME(3) NULL COMMENT '租约到期时间',
  started_at DATETIME(3) NULL COMMENT '开始时间',
  finished_at DATETIME(3) NULL COMMENT '结束时间',
  failure_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '失败原因编码',
  failure_reason VARCHAR(1000) NULL COMMENT '失败说明',
  raw_text MEDIUMTEXT NULL COMMENT '本次解析结果留存的正文，保留历史输出原貌',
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
  UNIQUE KEY uk_job_parse_snapshot_attempt (job_id, input_id, attempt_no),
  KEY idx_job_parse_snapshot_task (parse_task_id, is_deleted, input_id, attempt_no),
  KEY idx_job_parse_snapshot_pick (status, is_deleted, lease_expire_at, id),
  KEY idx_job_parse_snapshot_input_version (job_id, source_version, attempt_no),
  KEY idx_job_parse_snapshot_input (input_id, is_deleted, attempt_no),
  CONSTRAINT ck_current_job_parse_snapshot_status CHECK (status IN (1, 2, 3, 4, 5)),
  CONSTRAINT ck_current_job_parse_snapshot_quality CHECK (quality_status IN (1, 2, 3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='单份岗位的解析快照和执行详情';

-- 一岗一行的业务章节。各章按 job_id 直接归属岗位。
CREATE TABLE job_basic (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  title VARCHAR(192) NULL COMMENT '岗位名称',
  title_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准岗位编码',
  source_job_no VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '来源岗位编号',
  job_category_path JSON NULL COMMENT '岗位类型层级路径，字符串数组',
  company_id BIGINT NULL COMMENT '用人单位 ID',
  company_name VARCHAR(192) NULL COMMENT '用人单位名称',
  industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准行业编码',
  employment_type TINYINT UNSIGNED NULL COMMENT '雇佣类型 1 全职、2 兼职、3 实习、4 合同用工',
  work_mode TINYINT UNSIGNED NULL COMMENT '办公方式 1 现场、2 混合、3 远程',
  position_coefficient DECIMAL(8,4) NULL COMMENT '岗位系数',
  performance_coefficient DECIMAL(8,4) NULL COMMENT '绩效系数',
  planned_headcount INT UNSIGNED NULL COMMENT '计划招聘人数',
  urgency TINYINT UNSIGNED NULL COMMENT '紧急程度 1 普通、2 紧急、3 特急',
  recruitment_purpose TINYINT UNSIGNED NULL COMMENT '招聘性质 1 实际需求、2 人才储备',
  expected_start_date DATE NULL COMMENT '预计到岗日期',
  job_notes TEXT NULL COMMENT '其他岗位备注',
  keywords JSON NULL COMMENT '岗位关键词，字符串数组',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_basic_job (job_id),
  CONSTRAINT ck_current_job_basic_urgency CHECK (urgency IN (1, 2, 3)),
  CONSTRAINT ck_current_job_basic_recruitment_purpose CHECK (recruitment_purpose IN (1, 2)),
  CONSTRAINT ck_current_job_basic_employment_type CHECK (employment_type IN (1, 2, 3, 4)),
  CONSTRAINT ck_current_job_basic_work_mode CHECK (work_mode IN (1, 2, 3)),
  CONSTRAINT ck_current_job_basic_position_coefficient CHECK (position_coefficient >= 0),
  CONSTRAINT ck_current_job_basic_performance_coefficient CHECK (performance_coefficient >= 0),
  CONSTRAINT ck_current_job_basic_category_path CHECK (JSON_TYPE(job_category_path) = 'ARRAY'),
  CONSTRAINT ck_current_job_basic_keywords CHECK (JSON_TYPE(keywords) = 'ARRAY'),
  KEY idx_job_basic_title (title, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位基本信息、用工方式与招聘计划';

CREATE TABLE job_duty (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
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

CREATE TABLE job_compensation (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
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

CREATE TABLE job_recruiting (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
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
  CONSTRAINT ck_current_job_recruiting_status CHECK (status IN (1, 2, 3, 4, 5))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位招聘执行状态与当前缺口';

-- 当前业务明细统一直接关联 job.id。
-- 按 requirement_type 定位词典。1、2、3、8 查 kb_skill 分别核对 SKILL、TOOL、METHOD、EXPERIENCE。
-- 4 查 kb_language 6 查 kb_industry 7 查 kb_function 9 查 kb_major.major_code。类型 5 通过 certificate_id 引用 kb_certificate.id。
CREATE TABLE job_requirement (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID，对应 job_qualification.job_id',
  requirement_type TINYINT UNSIGNED NOT NULL COMMENT '要求类型 1 专业技能、2 工具、3 方法、4 语言、5 证书、6 行业、7 职能、8 经验标签、9 专业',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '标准概念编码',
  certificate_id BIGINT NULL COMMENT '证书 ID',
  requirement_name VARCHAR(192) NOT NULL COMMENT '要求名称',
  evidence_origin TINYINT UNSIGNED NOT NULL COMMENT '证据来源 1 JD 明示、2 招聘方补充或确认、3 模型建议（历史）',
  evidence_text VARCHAR(1000) NULL COMMENT '证据文本',
  evidence_locator JSON NULL COMMENT '证据定位',
  experience_group VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '同组要求须在同一经历内成立',
  is_must_have TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否硬性要求 0 加分项、1 必须',
  min_proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '最低熟练度 0 无门槛、1 了解、2 掌握、3 熟练、4 精通、5 专家',
  min_years DECIMAL(4,1) NULL COMMENT '最低使用年限',
  weight TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '匹配权重',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_job_requirement_owner (job_id, is_deleted, requirement_type, id),
  KEY idx_job_requirement_concept (requirement_type, concept_code, is_deleted, job_id),
  KEY idx_job_requirement_certificate (certificate_id, is_deleted, job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位资料明示或人工登记的结构化要求';

CREATE TABLE job_qualification (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  education_level_min TINYINT UNSIGNED NULL COMMENT '最低学历层次 1 高中、2 大专、3 本科、4 硕士、5 博士',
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
  CONSTRAINT ck_current_job_qualification_self_study CHECK (accepts_self_study IN (0, 1, 2)),
  CONSTRAINT ck_current_job_qualification_interns CHECK (accepts_interns IN (0, 1, 2)),
  CONSTRAINT ck_current_job_qualification_fresh_graduates CHECK (accepts_fresh_graduates IN (0, 1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位事实的补充任职条件';

CREATE TABLE job_work_address (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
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

CREATE TABLE job_work_location (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID，对应 job_work_address.job_id',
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
  UNIQUE KEY uk_job_work_location_job (job_id, sort_order),
  KEY idx_job_work_location_city (city_code, is_deleted, job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位事实的工作地点';

CREATE TABLE job_compensation_item (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID，对应 job_compensation.job_id',
  item_code SMALLINT UNSIGNED NOT NULL COMMENT '薪酬福利项 101 底薪、102 绩效、103 提成、104 全勤、105 奖金、199 其他薪资、201 社保、202 公积金、203 餐食、204 住宿、205 带薪休假、206 交通、207 补充保险、299 其他福利',
  description VARCHAR(500) NULL COMMENT '该项条件或说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_compensation_item_job (job_id, item_code),
  CONSTRAINT ck_current_job_compensation_item_code
    CHECK (item_code IN (101, 102, 103, 104, 105, 199, 201, 202, 203, 204, 205, 206, 207, 299))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位事实的薪资组成与福利';

CREATE TABLE job_employment_plan (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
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

CREATE TABLE job_employment_stage (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID，对应 job_employment_plan.job_id',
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
  UNIQUE KEY uk_job_employment_stage_job (job_id, stage_type),
  CONSTRAINT ck_current_job_employment_stage_type CHECK (stage_type IN (1, 2, 3)),
  CONSTRAINT ck_current_job_employment_stage_duration_unit CHECK (duration_unit IN (1, 2, 3, 4)),
  CONSTRAINT ck_current_job_employment_stage_duration CHECK (
    (duration_value IS NULL AND duration_unit IS NULL)
    OR (duration_value IS NOT NULL AND duration_unit IS NOT NULL AND duration_value > 0)
  ),
  CONSTRAINT ck_current_job_employment_stage_pay_policy CHECK (pay_policy IN (1, 2, 3)),
  CONSTRAINT ck_current_job_employment_stage_training CHECK (
    off_job_training IS NULL OR (stage_type = 3 AND off_job_training IN (0, 1))
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位事实的试用、试岗与培训条件';

CREATE TABLE job_interview (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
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

CREATE TABLE job_interview_round (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID，对应 job_interview.job_id',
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
  CONSTRAINT ck_current_job_interview_round_no CHECK (round_no > 0),
  CONSTRAINT ck_current_job_interview_round_mode CHECK (mode IN (1, 2, 3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位事实的面试轮次';

CREATE TABLE job_onboarding (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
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
  CONSTRAINT ck_current_job_onboarding_need_offer CHECK (need_offer IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位事实的入职条件与材料';

CREATE TABLE job_recruiting_contact (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  sort_order SMALLINT UNSIGNED NOT NULL COMMENT '展示顺序',
  interview_round_no SMALLINT UNSIGNED NULL COMMENT '同一岗位面试轮次，关联 job_interview_round.round_no',
  contact_type TINYINT UNSIGNED NULL COMMENT '联系人类型 1 客户负责人、2 面试联系人、3 招聘对接',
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
  UNIQUE KEY uk_job_recruiting_contact_job (job_id, sort_order),
  CONSTRAINT ck_current_job_recruiting_contact_round CHECK (interview_round_no > 0),
  CONSTRAINT ck_current_job_recruiting_contact_type CHECK (contact_type IN (1, 2, 3))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位事实的招聘联系人';

CREATE TABLE job_client (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  project_name VARCHAR(192) NULL COMMENT '所属项目名称',
  customer_name VARCHAR(192) NULL COMMENT '客户名称，独立于用人单位',
  group_tag VARCHAR(128) NULL COMMENT '集团标签',
  store_info VARCHAR(256) NULL COMMENT '门店信息',
  public_display TINYINT UNSIGNED NULL COMMENT '是否对外展示 0 否、1 是',
  display_customer_name TINYINT UNSIGNED NULL COMMENT '是否展示客户公司名称 0 否、1 是',
  introduction TEXT NULL COMMENT '岗位介绍',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_client_job (job_id),
  CONSTRAINT ck_current_job_client_public_display CHECK (public_display IN (0, 1)),
  CONSTRAINT ck_current_job_client_display_customer CHECK (display_customer_name IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位事实的客户与发布信息';

CREATE TABLE job_work_schedule (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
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
  UNIQUE KEY uk_job_work_schedule_job (job_id),
  CONSTRAINT ck_current_job_work_schedule_start_time CHECK (TIME_TO_SEC(start_time) >= 0 AND TIME_TO_SEC(start_time) < 86400),
  CONSTRAINT ck_current_job_work_schedule_end_time CHECK (TIME_TO_SEC(end_time) >= 0 AND TIME_TO_SEC(end_time) < 86400)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位事实的工作时间和休息安排';

-- 每个岗位有一个画像主档。发布指针、构建执行和条件各自存储。
CREATE TABLE job_profile (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '岗位画像主档 ID',
  job_id BIGINT NOT NULL COMMENT '岗位 ID，每岗一条',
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

-- 构建按当前事实令牌、输入摘要和生成器标识去重。
CREATE TABLE job_portrait_build (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像构建 ID',
  job_profile_id BIGINT NOT NULL COMMENT '画像主档 ID',
  facts_token INT UNSIGNED NOT NULL COMMENT '构建开始时的岗位事实变更令牌',
  base_build_id BIGINT NULL COMMENT '人工生效版本所依据的 AI 构建 ID',
  input_digest BINARY(32) NOT NULL COMMENT '构建输入 SHA-256 摘要',
  model_version VARCHAR(96) NOT NULL COMMENT '独立画像推理模型版本',
  producer_version VARCHAR(64) NOT NULL COMMENT '画像提示词及校验版本',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '画像构建状态 1 排队、2 推理中、3 可用、4 失败、5 已替代',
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
  UNIQUE KEY uk_job_portrait_build_input (job_profile_id, facts_token, input_digest),
  KEY idx_job_portrait_build_pick (state, is_deleted, lease_expire_at, id),
  KEY idx_job_portrait_build_current (job_profile_id, facts_token, state, is_deleted, id),
  CONSTRAINT ck_current_job_portrait_build_state CHECK (state IN (1, 2, 3, 4, 5))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='独立岗位画像推理执行记录';

-- 启用的明示硬性及必要条件用于核验资格。其他条件用于召回、排序或求职意向比较。
CREATE TABLE job_portrait_condition (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像条件主键',
  job_profile_id BIGINT NOT NULL COMMENT '画像主档 ID',
  job_portrait_build_id BIGINT NOT NULL COMMENT '画像构建 ID',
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
  priority TINYINT UNSIGNED NOT NULL DEFAULT 2 COMMENT '优先级 1 补充、2 常规、3 高',
  enabled TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '条件启用状态 0 已停用、1 启用',
  rule JSON NULL COMMENT '结构化复合条件及经历范围',
  adjustment JSON NULL COMMENT '人工修改、原始条件及审计信息',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_portrait_condition_order (job_portrait_build_id, sort_order),
  KEY idx_job_portrait_condition_concept (dimension, concept_code, tier, job_profile_id),
  KEY idx_job_portrait_condition_profile (job_profile_id, job_portrait_build_id),
  CONSTRAINT ck_current_job_portrait_condition_tier CHECK (tier IN (_ascii'hard', _ascii'required', _ascii'requirement', _ascii'preferred', _ascii'bonus')),
  CONSTRAINT ck_current_job_portrait_condition_basis CHECK (basis IN (_ascii'explicit', _ascii'inferred')),
  CONSTRAINT ck_current_job_portrait_condition_hard CHECK (tier <> _ascii'hard' OR basis = _ascii'explicit'),
  CONSTRAINT ck_current_job_portrait_condition_range CHECK (min_value <= max_value),
  CONSTRAINT ck_job_portrait_condition_priority CHECK (priority IN (1, 2, 3)),
  CONSTRAINT ck_job_portrait_calibration_evidence
    CHECK (JSON_TYPE(evidence) = 'ARRAY' AND (JSON_LENGTH(evidence) > 0 OR adjustment IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像条件、人才召回信号与事实证据';
