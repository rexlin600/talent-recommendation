-- 简历域表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 审计时间和应用连接统一使用 UTC+08:00。
-- 一行 resume 表示从一个来源取得的一版输入文档。输入为文件或冻结的结构化记录 来源和内容在建档后固定。
-- 相同渠道、来源键和内容摘要的重放复用原记录。输入变更另建文档 人员归属由人才域维护。
-- 当前档案写入简历明细。revision 用于并发校验 confirmed_at 记录确认时间 profile_parse_task_id 指向当前资料所据的解析尝试。
-- 应用枚举沿用下列稳定编码。平台已知时 具名渠道使用同名平台码 自动化渠道 401、402、403 分别对应 201、203、202。
-- 手动导入和其他类渠道（100、209、306、500）的平台码为 500。接入方式单独记录。标记无效时须填写原因。
-- 状态 3 对应当前档案已确认入库，解析任务成功后仍可能进入待复核。
-- 逻辑删除时将 is_deleted 更新为该行 ID。基本信息和自我评价每份简历最多各一条未删除记录。
-- 经历日期与精度成对填写。年精度存 1 月 1 日 月精度存当月 1 日 日精度存实际日期。
-- 比较经历区间时 开始端取所示期间的首日 结束端取末日。至今的结束日期和精度均留空。
-- 院校、公司和证书保留原文名称 确认归一后再填写对应主数据 ID。
-- 连接时选择目标业务库。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

CREATE TABLE resume (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  channel_code SMALLINT UNSIGNED NOT NULL
    COMMENT '建档渠道 100 手动导入、201 BOSS直聘、202 智联招聘、203 58同城、204 鱼泡网、205 拉勾网、206 猎聘、207 前程无忧、208 赶集网、209 其他招聘平台、300 小红书、301 快手、302 抖音、303 微信公众号、304 微博、305 知乎、306 其他新媒体、401 BOSS自动化、402 58同城自动化、403 智联招聘自动化、500 其他',
  platform_code SMALLINT UNSIGNED NOT NULL DEFAULT 500
    COMMENT '来源平台 201 BOSS直聘、202 智联招聘、203 58同城、204 鱼泡网、205 拉勾网、206 猎聘、207 前程无忧、208 赶集网、300 小红书、301 快手、302 抖音、303 微信公众号、304 微博、305 知乎、500 其他（含手动导入或未知）',
  ingest_method TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '接入方式 1 手动上传、2 平台下载、3 自动化抓取、4 新媒体线索、5 其他',
  source_key VARCHAR(256) COLLATE utf8mb4_bin NOT NULL COMMENT '渠道来源键',
  source_url VARCHAR(1024) NULL COMMENT '来源链接',
  fetched_at DATETIME(3) NOT NULL COMMENT '从渠道取得内容的时间 手动导入取登记时间 UTC+08:00',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '文件 ID',
  file_name VARCHAR(256) NULL COMMENT '原始文件名称',
  mime_type VARCHAR(128) NULL COMMENT '原件 MIME 类型',
  file_extension VARCHAR(32) NULL COMMENT '文件后缀',
  size_bytes BIGINT UNSIGNED NULL COMMENT '原件字节数',
  structured_content JSON NULL COMMENT '没有文件原件时的加密结构化来源，用于解析与重放',
  sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'SHA-256 摘要',
  credentials JSON NULL COMMENT '来源业务引用',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1
    COMMENT '简历状态 1 待解析、2 解析中、3 已入库、4 解析失败、5 待复核、6 无效',
  invalid_reason VARCHAR(1000) NULL COMMENT '无效原因',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  revision INT UNSIGNED NOT NULL DEFAULT 0,
  confirmed_at DATETIME(3) NULL,
  profile_parse_task_id BIGINT NULL,
  portrait_knowledge_snapshot JSON NULL COMMENT '当前档案的词库依据、确定性引用及可用原文证据',
  manual_profile_protection JSON NULL COMMENT '人工清空字段与删除明细的回补保护',
  backfill_review_task_id BIGINT NULL COMMENT '待复核的回补解析任务',
  identity_match_allowed TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '已获准用于身份比对 0 否、1 是',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_document (channel_code, source_key, sha256),
  KEY idx_resume_status (is_deleted, status, created_at, id),
  KEY idx_resume_file (file_id),
  KEY idx_resume_channel (channel_code, is_deleted, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历文档及其接入来源 一版输入一行';

-- 调度只领取未删除的待执行任务 或关闭租约过期的执行中尝试。重试使用下一尝试序号。
-- 任务完成时校验当前租约 在同一事务中更新任务和简历状态 解析成功时一并写入快照。
CREATE TABLE resume_parse_task (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  attempt_no INT UNSIGNED NOT NULL DEFAULT 1 COMMENT '尝试序号',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '任务状态 1 待执行、2 执行中、3 成功、4 失败、5 已取消',
  parser_version VARCHAR(64) NULL COMMENT '解析器或模型版本',
  locked_by VARCHAR(64) NULL COMMENT '租约持有者',
  lease_expire_at DATETIME(3) NULL COMMENT '租约到期时间',
  retry_at DATETIME(3) NULL COMMENT '最早重试时间',
  target_revision INT UNSIGNED NULL COMMENT '重试目标简历修订号',
  started_at DATETIME(3) NULL COMMENT '开始时间',
  finished_at DATETIME(3) NULL COMMENT '结束时间',
  failure_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '失败原因编码',
  failure_reason VARCHAR(1000) NULL COMMENT '失败说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_parse_task_attempt (resume_id, attempt_no),
  KEY idx_resume_parse_task_resume (resume_id, is_deleted, id),
  KEY idx_resume_parse_task_pick (status, is_deleted, lease_expire_at, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历解析任务 每次尝试一行';

CREATE TABLE resume_parse_snapshot (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  parse_task_id BIGINT NOT NULL COMMENT '解析任务 ID',
  parser_version VARCHAR(64) NOT NULL COMMENT '解析器或模型版本',
  raw_text MEDIUMTEXT NULL COMMENT '提取文本',
  parsed_json JSON NULL COMMENT '结构化映射结果，含明示档案字段及逐字段证据',
  field_confidence JSON NULL COMMENT '字段置信度',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_parse_snapshot_task (parse_task_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历解析原始输出快照';

CREATE TABLE resume_basic (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  name VARCHAR(128) NULL COMMENT '姓名',
  gender_code TINYINT UNSIGNED NOT NULL DEFAULT 3 COMMENT '性别 1 男、2 女、3 未知',
  ethnicity VARCHAR(64) NULL COMMENT '民族知识库标准名称',
  birth_year SMALLINT UNSIGNED NULL COMMENT '出生年份',
  birth_month TINYINT UNSIGNED NULL COMMENT '出生月份',
  current_location VARCHAR(128) NULL COMMENT '地区知识库标准名称',
  current_city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '当前城市行政区划代码',
  work_start_year SMALLINT UNSIGNED NULL COMMENT '首次工作年份',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  birth_day TINYINT UNSIGNED NULL COMMENT '出生日期的日',
  native_place VARCHAR(128) NULL COMMENT '籍贯原文',
  political_status VARCHAR(64) NULL COMMENT '政治面貌原文',
  source_location_note VARCHAR(128) NULL COMMENT '未标注用途的地点原文',
  reported_age TINYINT UNSIGNED NULL COMMENT '简历原文披露的年龄',
  work_start_year_inferred TINYINT UNSIGNED NULL COMMENT '首次工作年份由工作经历推算',
  total_work_months SMALLINT UNSIGNED NULL COMMENT '保存档案时由有效任职区间合并计算的累计整月数',
  work_start_month TINYINT UNSIGNED NULL COMMENT '首次工作月份 缺失时取1月',
  ethnicity_raw VARCHAR(64) NULL COMMENT '民族原文',
  ethnicity_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '民族知识库标准编码',
  current_location_raw VARCHAR(128) NULL COMMENT '当前所在地原文',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_basic_owner (resume_id, is_deleted),
  KEY idx_resume_basic_name (is_deleted, name, resume_id),
  KEY idx_resume_basic_location (current_location, is_deleted, resume_id),
  KEY idx_resume_basic_city (current_city_code, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历基本信息 每份文档最多一条有效记录';

CREATE TABLE resume_contact (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  contact_type TINYINT UNSIGNED NOT NULL COMMENT '联系方式类型 1 手机号、2 邮箱、3 微信号',
  value_cipher VARBINARY(2048) NOT NULL COMMENT '联系方式密文',
  value_hash BINARY(32) NOT NULL COMMENT '联系方式 HMAC-SHA256 摘要',
  key_version SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '联系方式检索密钥版本',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_resume_contact_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_contact_value (contact_type, key_version, value_hash, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历联系方式 每种联系方式可以有多条';

CREATE TABLE resume_education (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  is_ongoing TINYINT UNSIGNED NOT NULL DEFAULT 2 COMMENT '就读状态 0 已结束、1 至今、2 未知',
  start_date DATE NULL COMMENT '开始日期',
  start_precision TINYINT UNSIGNED NULL COMMENT '开始日期精度 1 年、2 月、3 日',
  end_date DATE NULL COMMENT '结束日期',
  end_precision TINYINT UNSIGNED NULL COMMENT '结束日期精度 1 年、2 月、3 日',
  school_id BIGINT NULL COMMENT '院校 ID',
  school_name VARCHAR(192) NULL COMMENT '院校名称',
  major_name VARCHAR(192) NULL COMMENT '专业名称',
  major_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT 'kb_major.major_code 标准专业编码',
  degree_name VARCHAR(80) NULL COMMENT '学位名称',
  education_level TINYINT UNSIGNED NULL COMMENT '学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他',
  is_full_time TINYINT UNSIGNED NOT NULL DEFAULT 2 COMMENT '是否全日制 0 否、1 是、2 未知',
  is_unified_admission TINYINT UNSIGNED NOT NULL DEFAULT 2 COMMENT '招生方式 0 非统招、1 统招、2 未知',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  coursework TEXT NULL COMMENT '主修课程原文',
  activity_description TEXT NULL COMMENT '学习和校园经历',
  PRIMARY KEY (id),
  KEY idx_resume_education_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_education_school (school_name, is_deleted, resume_id),
  KEY idx_resume_education_school_id (school_id, is_deleted, resume_id),
  KEY idx_resume_education_major (major_name, is_deleted, resume_id),
  KEY idx_resume_education_major_concept (major_concept_code, is_deleted, resume_id),
  KEY idx_resume_education_degree (degree_name, is_deleted, resume_id),
  KEY idx_resume_education_level (education_level, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历教育经历';

-- 求职意向中的职能保留原文 职位、行业和职能归一后填写相应概念编码。
CREATE TABLE resume_intent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  is_primary TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否主意向 0 否、1 是',
  expected_title VARCHAR(192) NULL COMMENT '期望职位',
  expected_city VARCHAR(128) NULL COMMENT '期望城市对应的地区知识库标准名称',
  expected_industry VARCHAR(128) NULL COMMENT '期望行业',
  expected_job_type TINYINT UNSIGNED NULL COMMENT '期望工作性质 1 全职、2 兼职、3 实习、4 不限',
  salary_text VARCHAR(128) NULL COMMENT '期望薪资原文',
  salary_min DECIMAL(12,2) NULL COMMENT '期望薪资下限',
  salary_max DECIMAL(12,2) NULL COMMENT '期望薪资上限',
  salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '币种代码',
  salary_period TINYINT UNSIGNED NULL COMMENT '计薪周期 1 按月、2 按年、3 按日、4 按小时、NULL 未知',
  salary_months TINYINT UNSIGNED NULL COMMENT '年薪月数',
  notice_period_days SMALLINT UNSIGNED NULL COMMENT '到岗所需天数 0 随时',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  expected_position_concept_code CHAR(8) COLLATE utf8mb4_bin NULL,
  expected_industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL,
  expected_function VARCHAR(128) NULL,
  expected_function_concept_code CHAR(8) COLLATE utf8mb4_bin NULL,
  expected_city_code CHAR(6) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '期望城市对应的地区知识库行政区划代码',
  expected_city_raw VARCHAR(128) NULL COMMENT '期望城市原文',
  work_arrangement VARCHAR(128) NULL COMMENT '候选人明确说明的工作安排',
  preference_note VARCHAR(500) NULL COMMENT '属于该意向的限制或偏好原文',
  available_on DATE NULL COMMENT '候选人明确说明的最早到岗日期',
  reported_on DATE NULL COMMENT '候选人明确注明的该意向日期',
  preference VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '首选、可接受、明确排除或未表态',
  night_shift_acceptance TINYINT UNSIGNED NULL COMMENT '是否接受夜班，NULL 表示未知',
  rotating_shift_acceptance TINYINT UNSIGNED NULL COMMENT '是否接受轮班，NULL 表示未知',
  travel_acceptance TINYINT UNSIGNED NULL COMMENT '是否接受出差，NULL 表示未知',
  on_site_assignment_acceptance TINYINT UNSIGNED NULL COMMENT '是否接受驻场，NULL 表示未知',
  max_travel_days_per_month TINYINT UNSIGNED NULL COMMENT '每月可接受出差天数上限',
  PRIMARY KEY (id),
  KEY idx_resume_intent_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_intent_city_title (expected_city, expected_title, is_deleted, resume_id),
  KEY idx_resume_intent_title (expected_title, is_deleted, resume_id),
  KEY idx_resume_intent_salary (salary_currency, salary_period, is_deleted, salary_min, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历求职意向';

-- 工作经历的职能保留原文 职位、行业和职能归一后填写相应概念编码。
CREATE TABLE resume_work_experience (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '进行状态 0 已结束、1 至今、NULL 未披露',
  start_date DATE NULL COMMENT '开始日期',
  start_precision TINYINT UNSIGNED NULL COMMENT '开始日期精度 1 年、2 月、3 日',
  end_date DATE NULL COMMENT '结束日期',
  end_precision TINYINT UNSIGNED NULL COMMENT '结束日期精度 1 年、2 月、3 日',
  company_id BIGINT NULL COMMENT '公司 ID',
  company_name VARCHAR(192) NULL COMMENT '公司名称',
  position_title VARCHAR(192) NULL COMMENT '职位名称',
  role_name VARCHAR(192) NULL COMMENT '角色名称',
  industry_name VARCHAR(128) NULL COMMENT '行业名称',
  employment_type TINYINT UNSIGNED NULL COMMENT '雇佣类型 1 全职、2 兼职、3 实习、4 外包或派遣、5 自由职业',
  department_name VARCHAR(128) NULL COMMENT '部门',
  work_city VARCHAR(128) NULL COMMENT '工作城市',
  team_size INT UNSIGNED NULL COMMENT '团队人数',
  responsibilities TEXT NULL COMMENT '职责',
  work_content TEXT NULL COMMENT '工作内容',
  work_achievements TEXT NULL COMMENT '工作成果',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  position_concept_code CHAR(8) COLLATE utf8mb4_bin NULL,
  industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL,
  function_name VARCHAR(128) NULL,
  function_concept_code CHAR(8) COLLATE utf8mb4_bin NULL,
  PRIMARY KEY (id),
  KEY idx_resume_work_experience_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_work_company (company_name, is_deleted, resume_id),
  KEY idx_resume_work_company_id (company_id, is_deleted, resume_id),
  KEY idx_resume_work_position (position_title, is_deleted, resume_id),
  KEY idx_resume_work_industry (industry_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历工作经历';

-- 项目经历的职能保留原文 职位、行业和职能归一后填写相应概念编码。
CREATE TABLE resume_project_experience (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  work_experience_id BIGINT NULL COMMENT '工作经历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '进行状态 0 已结束、1 至今、NULL 未披露',
  start_date DATE NULL COMMENT '开始日期',
  start_precision TINYINT UNSIGNED NULL COMMENT '开始日期精度 1 年、2 月、3 日',
  end_date DATE NULL COMMENT '结束日期',
  end_precision TINYINT UNSIGNED NULL COMMENT '结束日期精度 1 年、2 月、3 日',
  project_name VARCHAR(192) NULL COMMENT '项目名称',
  company_id BIGINT NULL COMMENT '项目相关公司 ID',
  company_name VARCHAR(192) NULL COMMENT '项目相关公司名称',
  position_title VARCHAR(192) NULL COMMENT '职位名称',
  role_name VARCHAR(192) NULL COMMENT '角色名称',
  industry_name VARCHAR(128) NULL COMMENT '行业名称',
  responsibilities TEXT NULL COMMENT '职责',
  project_content TEXT NULL COMMENT '项目内容',
  project_achievements TEXT NULL COMMENT '项目成果',
  tech_stack TEXT NULL COMMENT '技术栈',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  position_concept_code CHAR(8) COLLATE utf8mb4_bin NULL,
  industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL,
  function_name VARCHAR(128) NULL,
  function_concept_code CHAR(8) COLLATE utf8mb4_bin NULL,
  PRIMARY KEY (id),
  KEY idx_resume_project_experience_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_project_name (project_name, is_deleted, resume_id),
  KEY idx_resume_project_company_id (company_id, is_deleted, resume_id),
  KEY idx_resume_project_industry (industry_name, is_deleted, resume_id),
  KEY idx_resume_project_work (work_experience_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历项目经历';

CREATE TABLE resume_certificate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  certificate_id BIGINT NULL COMMENT '证书 ID',
  certificate_name VARCHAR(192) NOT NULL COMMENT '证书名称',
  issuer_name VARCHAR(192) NULL COMMENT '颁发机构名称',
  issued_on DATE NULL COMMENT '取得日期',
  valid_from DATE NULL COMMENT '有效期起始日期',
  valid_until DATE NULL COMMENT '证书到期日期',
  credential_scope VARCHAR(128) NULL COMMENT '证照地域或许可范围原文',
  validity_note VARCHAR(128) NULL COMMENT '证照有效期或状态原文',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_resume_certificate_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_certificate_name (certificate_name, valid_until, is_deleted, resume_id),
  KEY idx_resume_certificate_id (certificate_id, is_deleted, valid_until, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历证书';

CREATE TABLE resume_award (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  award_name VARCHAR(192) NOT NULL COMMENT '奖项或荣誉名称',
  issuer_name VARCHAR(192) NULL COMMENT '授予单位',
  awarded_on DATE NULL COMMENT '获奖日期',
  valid_until DATE NULL COMMENT '原文标注的奖项有效期截止日期',
  description VARCHAR(1000) NULL COMMENT '说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_resume_award_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_award_name (award_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历奖项荣誉';

CREATE TABLE resume_language (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  language_name VARCHAR(96) NOT NULL COMMENT '语言名称',
  ability_name VARCHAR(64) NULL COMMENT '原文标注的语言能力维度',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '标准语言编码',
  proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0
    COMMENT '熟练度 0 未知、1 了解、2 掌握、3 熟练、4 精通、5 专家',
  proficiency_text VARCHAR(64) NULL COMMENT '语言等级原文',
  valid_until DATE NULL COMMENT '语言等级或成绩到期日期',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_resume_language_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_language_name (language_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历语言能力';

-- skill_type 为简历技能和工具的分类。两类都从 kb_skill 查编码 分别核对技能子类 SKILL 和 TOOL。
CREATE TABLE resume_skill (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  skill_type TINYINT UNSIGNED NOT NULL COMMENT '技能类型 1 专业技能、2 工具',
  skill_name VARCHAR(192) NOT NULL COMMENT '技能或工具名称',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '标准技能编码',
  proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0
    COMMENT '熟练度 0 未知、1 了解、2 掌握、3 熟练、4 精通、5 专家',
  years_of_experience DECIMAL(4,1) NULL COMMENT '使用年限',
  last_used_date DATE NULL COMMENT '最近使用日期',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_resume_skill_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_skill_name (skill_type, skill_name, is_deleted, resume_id),
  KEY idx_resume_skill_concept (concept_code, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历技能与工具';

CREATE TABLE resume_self_evaluation (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  strengths TEXT NULL COMMENT '优点',
  weaknesses TEXT NULL COMMENT '缺点',
  specialties TEXT NULL COMMENT '特长',
  hobbies TEXT NULL COMMENT '兴趣爱好',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  summary TEXT NULL COMMENT '自我评价及总结原文',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_self_evaluation_owner (resume_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历自我评价 每份文档最多一条有效记录';

CREATE TABLE resume_link (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  link_type TINYINT UNSIGNED NOT NULL COMMENT '链接类型 1 个人主页、2 GitHub、3 作品集、4 论文或专利、5 其他',
  title VARCHAR(192) NULL COMMENT '标题',
  url VARCHAR(1024) NOT NULL COMMENT '链接地址',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_resume_link_order (resume_id, is_deleted, sort_no, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历外部链接';
