-- 岗位域表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 审计时间和应用连接统一使用 UTC+08:00。
-- 应用在事务内校验来源、解析批次、岗位原始事实、画像及子表的归属和有效状态。
-- 连接时选择目标业务库。

-- 同一来源岗位共用 job.id。多岗位输入拆成稳定单元后分别接入。
CREATE TABLE job (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '岗位主键',
  tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户 ID',
  source_system VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源连接标识',
  source_job_key VARCHAR(256) COLLATE utf8mb4_bin NOT NULL COMMENT '来源岗位键',
  current_input_id BIGINT NULL COMMENT '当前输入编号，与其历史解析快照归为一组',
  source_version VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '当前来源版本',
  source_sequence BIGINT UNSIGNED NULL COMMENT '来源序号',
  ingest_method TINYINT UNSIGNED NULL COMMENT '接入方式 1 手工录入、2 上传文件、3 按外部 ID 拉取、4 API 推送、5 批量导入、NULL 未记录或不能确认',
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

-- 岗位业务信息直接归属 job.id，地址、联系人、用工阶段及面试允许每岗多行。
CREATE TABLE job_basic (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  title VARCHAR(192) NULL COMMENT '原始岗位名称',
  title_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准岗位编码，关联 kb_position；标准名称实时查询',
  source_job_no VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '来源岗位编号',
  company_name VARCHAR(192) NOT NULL DEFAULT '未提及' COMMENT '原始用人单位名称',
  industry_name VARCHAR(192) NULL COMMENT '原始行业名称',
  industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准行业编码，关联 kb_industry；标准名称实时查询',
  employment_type TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '雇佣类型 1 全职、2 兼职、3 实习、4 合同用工',
  work_mode TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '办公方式 1 现场、2 混合、3 远程',
  position_coefficient DECIMAL(8,4) NOT NULL DEFAULT 1.0 COMMENT '岗位系数',
  performance_coefficient DECIMAL(8,4) NOT NULL DEFAULT 1.0 COMMENT '绩效系数',
  planned_headcount INT UNSIGNED NULL COMMENT '计划招聘人数',
  urgency TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '紧急程度 1 普通、2 紧急、3 特急',
  recruitment_purpose TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '招聘性质 1 实际需求、2 人才储备',
  expected_start_date DATE NULL COMMENT '预计到岗日期',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '招聘状态 1 草稿、2 招聘中、3 暂停、4 已关闭、5 已满员',
  open_headcount INT UNSIGNED NULL COMMENT '当前待招人数',
  headcount_change_note TEXT NULL COMMENT '最近一次待招人数调整说明',
  recruiting_started_on DATE NULL COMMENT '本轮招聘开始日期',
  recruiting_ends_on DATE NULL COMMENT '本轮招聘截止日期',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_basic_job (job_id),
  KEY idx_job_basic_title (title, is_deleted),
  KEY idx_job_basic_status (status, is_deleted, job_id),
  KEY idx_job_basic_industry (industry_concept_code, is_deleted, job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位基本信息、用工方式、招聘计划与当前缺口';

CREATE TABLE job_duty (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  summary_text VARCHAR(100) NULL COMMENT '岗位摘要，最多 100 字',
  responsibilities JSON NULL COMMENT '有序岗位职责，字符串数组',
  work_context JSON NULL COMMENT '其他作业场景说明，字符串数组',
  job_notes TEXT NULL COMMENT '其他岗位职责补充说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_duty_job (job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位职责、摘要和特殊工作场景';

CREATE TABLE job_compensation (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  salary_min DECIMAL(12,2) NULL COMMENT '薪资下限',
  salary_max DECIMAL(12,2) NULL COMMENT '薪资上限',
  salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '明确币种，未指定币种的新薪资默认 CNY（历史空值表示未知）',
  salary_period TINYINT UNSIGNED NULL COMMENT '计薪周期 1 按月、2 按年、3 按日、4 按小时、NULL 未记录或不能确认',
  salary_notes TEXT NULL COMMENT '薪资补充说明',
  benefit_notes TEXT NULL COMMENT '福利补充说明',
  benefits JSON NULL COMMENT '福利标签字符串数组，每项为项目/说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_compensation_job (job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位薪资区间、计薪及福利标签';

CREATE TABLE job_qualification (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  qualification_summary VARCHAR(100) NULL COMMENT '任职资格摘要',
  qualifications JSON NULL COMMENT '有序任职资格，字符串数组',
  qualification_notes TEXT NULL COMMENT '任职资格其他说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_qualification_job (job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位任职资格的摘要、结构化条目与说明';

CREATE TABLE job_work_address (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  sort_order SMALLINT UNSIGNED NOT NULL COMMENT '地址展示顺序，首条地址用作列表摘要',
  work_city VARCHAR(386) NULL COMMENT '用于检索的省市区组合展示名',
  province_name VARCHAR(128) NULL COMMENT '工作省份',
  city_name VARCHAR(128) NULL COMMENT '工作城市',
  district_name VARCHAR(128) NULL COMMENT '工作区县',
  province_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '省级行政区划代码',
  city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '市级行政区划代码',
  district_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '区县级行政区划代码',
  location_text VARCHAR(300) NULL COMMENT '工作地点原文',
  address_detail VARCHAR(300) NULL COMMENT '详细工作地址',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_work_address_job (job_id, sort_order),
  KEY idx_job_work_address_city (city_code, is_deleted, job_id),
  KEY idx_job_work_address_district (district_code, is_deleted, job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位的有序工作地址';

CREATE TABLE job_plan (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  stage_type TINYINT UNSIGNED NOT NULL COMMENT '阶段 0 通用说明、1 试用、2 试岗、3 培训',
  summary_text TEXT NULL COMMENT '跨用工阶段的统一说明',
  duration_value DECIMAL(6,2) NULL COMMENT '时长数值',
  duration_unit TINYINT UNSIGNED NULL COMMENT '时长单位 1 小时、2 天、3 周、4 月、NULL 未记录或不能确认',
  pay_policy TINYINT UNSIGNED NULL COMMENT '薪酬方式 1 无薪、2 有薪、3 按正式薪资、NULL 未记录或不能确认',
  off_job_training TINYINT UNSIGNED NULL COMMENT '是否脱产培训 0 否、1 是、NULL 未记录或不能确认',
  pay_description VARCHAR(500) NULL COMMENT '该阶段薪酬说明',
  assessment_items JSON NULL COMMENT '有序考核标准，字符串数组',
  assessment_text TEXT NULL COMMENT '考核说明',
  notes TEXT NULL COMMENT '阶段补充说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_plan_job (job_id, stage_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='试用、试岗与培训安排';

CREATE TABLE job_interview (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  round_no SMALLINT UNSIGNED NOT NULL COMMENT '面试轮次从 1 起算，0 表示通用说明',
  process_summary TEXT NULL COMMENT '跨轮次的统一面试说明',
  mode TINYINT UNSIGNED NULL COMMENT '面试方式 1 现场、2 视频、3 电话、NULL 未记录或不能确认',
  contact_id BIGINT NULL COMMENT '招聘联系人 ID，仅可引用同一岗位 job_contact 记录',
  location_text VARCHAR(300) NULL COMMENT '面试地点或会议入口说明',
  schedule_text VARCHAR(300) NULL COMMENT '面试预约和时间说明',
  feedback_time VARCHAR(300) NULL COMMENT '面试反馈时间或相对时限',
  materials TEXT NULL COMMENT '面试材料',
  notes TEXT NULL COMMENT '面试补充说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_interview_job (job_id, round_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='面试安排和轮次要求';

CREATE TABLE job_onboarding (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  need_offer TINYINT UNSIGNED NULL COMMENT '是否需发 Offer 0 否、1 是、NULL 未记录或不能确认',
  items JSON NULL COMMENT '入职需要携带的材料，字符串数组',
  notes TEXT NULL COMMENT '入职步骤、时间节点及其他说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_onboarding_job (job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='入职要求与有序事项';

CREATE TABLE job_contact (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  sort_order SMALLINT UNSIGNED NOT NULL COMMENT '展示顺序',
  interview_round_no SMALLINT UNSIGNED NULL COMMENT '面试专属联系人对应本岗位轮次，空值为岗位共用',
  contact_type TINYINT UNSIGNED NULL COMMENT '联系人类型 1 客户负责人、2 面试联系人、3 招聘对接、NULL 未记录或不能确认',
  name VARCHAR(128) NOT NULL COMMENT '联系人名称',
  department VARCHAR(128) NULL COMMENT '部门',
  role_name VARCHAR(128) NULL COMMENT '招聘角色',
  phone_ciphertext VARCHAR(512) NULL COMMENT '电话密文',
  wechat_ciphertext VARCHAR(512) NULL COMMENT '微信密文',
  email_ciphertext VARCHAR(512) NULL COMMENT '邮箱密文',
  notes VARCHAR(500) NULL COMMENT '联系说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_contact_job (job_id, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位招聘流程共用联系人';

CREATE TABLE job_work_time (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  schedule_text TEXT NULL COMMENT '工作时间摘要',
  start_time TIME NULL COMMENT '本地上班时刻',
  end_time TIME NULL COMMENT '本地下班时刻，早于上班时刻表示跨午夜',
  break_text TEXT NULL COMMENT '午休或工间休息时段说明',
  rest_text TEXT NULL COMMENT '休息安排说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_work_time_job (job_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='原始岗位事实的工作时间和休息安排';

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

-- 每岗一条当前画像主档，生效条件和生成任务在同一事务内更新。
CREATE TABLE job_portrait (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '岗位画像主档 ID',
  job_id BIGINT NOT NULL COMMENT '岗位 ID，每岗一条',
  facts_token INT UNSIGNED NULL COMMENT '画像对应的岗位事实变更令牌',
  change_token VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '当前生效画像的并发校验令牌',
  facet_version INT UNSIGNED NULL COMMENT '已发布条件使用的比较面版本',
  lexicon_version INT UNSIGNED NULL COMMENT '已发布条件使用的词库版本',
  published_producer_version VARCHAR(64) NULL COMMENT '生效画像的提示词及校验版本',
  is_calibrated TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否已人工校准生效画像：0 否、1 是',
  input_digest BINARY(32) NULL COMMENT '本次推理输入 SHA-256 摘要',
  model_version VARCHAR(96) NULL COMMENT '本次推理模型版本',
  producer_version VARCHAR(64) NULL COMMENT '本次推理的提示词及校验版本',
  state TINYINT UNSIGNED NULL COMMENT '画像生成状态：1 排队、2 推理中、3 可用、4 失败、NULL 尚未开始',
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
  UNIQUE KEY uk_job_profile_job (job_id),
  KEY idx_job_profile_pick (state, is_deleted, lease_expire_at, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='一岗一条的当前画像及生成状态';

-- 条件与证据按生效令牌追加。当前条件由 job_portrait.change_token 选定。
CREATE TABLE job_portrait_requirement (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  job_profile_id BIGINT NOT NULL COMMENT '所属岗位画像 ID',
  portrait_token VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '条件发布时的岗位画像版本令牌',
  sort_order SMALLINT UNSIGNED NOT NULL COMMENT '同一父记录下的稳定排序序号',
  facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '对应的画像字段编码',
  kind VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '条件类型：education 学历、education_mode 学习或招生方式、school_tier 院校属性、current_location 当前所在地、candidate_stage 候选人阶段、work_years 工作年限、major 专业、skill 技能、tool 工具、method 方法、language 语言、certificate 证书、industry 雇主行业、company 任职企业、business_domain 业务与产品、client_sector 客户行业、role 任职岗位、function 职能、responsibility_scope 责任范围、experience 任职经历、project 项目经历、achievement 个人成果、work_city 工作地点、work_mode 办公方式、work_schedule 排班、availability 到岗时间、employment_type 用工类型、salary 薪资、risk 风险说明、other 其他',
  label VARCHAR(192) NOT NULL COMMENT '岗位条件或子项的原始业务表述',
  tier VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '条件层级：hard 硬性、preferred 优先、tag 加分或标签',
  strength VARCHAR(8) CHARACTER SET ascii COLLATE ascii_bin COMMENT '条件强度：MUST 必须满足、SHOULD 优先满足、NULL 不标记强度（tag）',
  basis VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '条件来源依据：explicit 明确声明、inferred 推断',
  priority TINYINT UNSIGNED NOT NULL COMMENT '条件排序优先级：1 补充、2 常规、3 高',
  enabled TINYINT UNSIGNED NOT NULL COMMENT '当前记录启用标记：0 停用、1 启用',
  use_gate TINYINT UNSIGNED NOT NULL COMMENT '用于硬性资格核验：0 否、1 是',
  use_rank TINYINT UNSIGNED NOT NULL COMMENT '参与优先及加分排序：0 否、1 是',
  use_recall TINYINT UNSIGNED NOT NULL COMMENT '用于召回候选人：0 否、1 是',
  experience_group VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin COMMENT '要求在同一段经历中匹配的条件组标识',
  group_operator VARCHAR(3) CHARACTER SET ascii COLLATE ascii_bin COMMENT '条件组运算：all 全部满足、any 任一满足、NULL 非组合条件',
  same_experience TINYINT UNSIGNED NOT NULL COMMENT '子项必须在同一段经历成立：0 否、1 是',
  adjustment JSON COMMENT '人工校准的变更前内容及操作审计',
  legacy_table VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin COMMENT '迁移前条件所在的历史表名',
  legacy_id BIGINT COMMENT '迁移前条件的历史记录 ID',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人标识',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '最后更新人标识',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最后更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0 未删除，非 0 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_requirement_version_order (job_profile_id, portrait_token, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='按岗位画像版本发布的岗位条件及启用用途';

CREATE TABLE job_portrait_requirement_term (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  requirement_id BIGINT NOT NULL COMMENT '关联的岗位条件 ID',
  sort_order SMALLINT UNSIGNED NOT NULL COMMENT '同一父记录下的稳定排序序号',
  facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '对应的画像字段编码',
  kind VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '条件类型：education 学历、education_mode 学习或招生方式、school_tier 院校属性、current_location 当前所在地、candidate_stage 候选人阶段、work_years 工作年限、major 专业、skill 技能、tool 工具、method 方法、language 语言、certificate 证书、industry 雇主行业、company 任职企业、business_domain 业务与产品、client_sector 客户行业、role 任职岗位、function 职能、responsibility_scope 责任范围、experience 任职经历、project 项目经历、achievement 个人成果、work_city 工作地点、work_mode 办公方式、work_schedule 排班、availability 到岗时间、employment_type 用工类型、salary 薪资、risk 风险说明、other 其他',
  label VARCHAR(192) NOT NULL COMMENT '岗位条件或子项的原始业务表述',
  catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin COMMENT '标准词库：school 院校、major 专业、company 企业、position 职位、industry 行业、function 职能、skill 技能、language 语言、certificate 证书资质、ethnicity 民族、region 地区、NULL 未绑定词库',
  concept_ref VARCHAR(64) COLLATE utf8mb4_bin COMMENT '被引用的标准词条编码或主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin COMMENT '引用的标准知识词条编码',
  certificate_id BIGINT COMMENT '关联的标准证书 ID',
  min_value DECIMAL(10, 2) COMMENT '可接受的比较下限，单位由 unit 指定',
  max_value DECIMAL(10, 2) COMMENT '可接受的比较上限，单位由 unit 指定',
  max_soft TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '工作年限上限可放宽：0 否、1 是（上限仅作提示）',
  recency_months SMALLINT UNSIGNED NULL COMMENT '近期实践须覆盖的回看月数',
  unit VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin COMMENT '比较单位：degree 学历等级、year 年、month 月；薪资采用币种/计薪周期（如 CNY/month），历史记录可仅保留币种；NULL 无单位或未说明',
  min_proficiency_code TINYINT UNSIGNED COMMENT '最低熟练度：0 无门槛、1 了解、2 掌握、3 熟练、4 精通、5 专家、NULL 未设门槛',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人标识',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '最后更新人标识',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最后更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0 未删除，非 0 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_requirement_term_order (requirement_id, sort_order),
  KEY idx_job_requirement_term_concept (facet_code, catalog, concept_ref)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位条件的比较子项、标准词条引用与比较值';

CREATE TABLE job_portrait_requirement_evidence (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  requirement_id BIGINT NOT NULL COMMENT '关联的岗位条件 ID',
  sort_order SMALLINT UNSIGNED NOT NULL COMMENT '同一父记录下的稳定排序序号',
  source_table VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '该条引文对应的数据来源表',
  source_id BIGINT NOT NULL COMMENT '该条证据对应的来源记录 ID',
  source_field VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证据在来源记录中对应的字段或字段路径',
  line_no INTEGER UNSIGNED COMMENT '引文所在的原文行号，不能定位时为空',
  quote TEXT NOT NULL COMMENT '岗位原始资料的证据引文',
  source_hash BINARY(32) NOT NULL COMMENT '来源信息与引文内容的摘要，用于比对和去重',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人标识',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '最后更新人标识',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最后更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0 未删除，非 0 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_requirement_evidence_order (requirement_id, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位条件与原始资料的引文及定位证据';
