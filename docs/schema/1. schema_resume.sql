-- 简历域表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 审计时间和应用连接统一使用 UTC+08:00。
-- 一行 resume 表示从一个来源取得的一版输入文档。输入为文件或冻结的结构化记录 来源和内容在建档后固定。
-- 相同渠道、来源键和内容摘要的重放复用原记录。输入变更另建文档 人员归属由人才域维护。
-- 当前档案写入简历明细；并发修订、确认、回补、身份比对授权及画像证据指针写入 resume_archive_state。
-- 应用枚举沿用下列稳定编码。平台已知时 具名渠道使用同名平台码 自动化渠道 401、402、403 分别对应 201、203、202。
-- 手动导入和其他类渠道（100、209、306、500）的平台码为 500。接入方式单独记录。标记无效时须填写原因。
-- 状态 3 对应当前档案已确认入库，解析任务成功后仍可能进入待复核。
-- 逻辑删除时将 is_deleted 更新为该行 ID。基本信息每份简历最多一条未删除记录。
-- 经历日期与精度成对填写。年精度存 1 月 1 日 月精度存当月 1 日 日精度存实际日期。
-- 比较经历区间时 开始端取所示期间的首日 结束端取末日。至今的结束日期和精度均留空。
-- 院校、公司和证书保留原文名称 确认归一后再填写对应主数据 ID。
-- 连接时选择目标业务库。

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
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_document (channel_code, source_key, sha256),
  KEY idx_resume_status (is_deleted, status, created_at, id),
  KEY idx_resume_file (file_id),
  KEY idx_resume_channel (channel_code, is_deleted, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历文档及其接入来源 一版输入一行';

CREATE TABLE resume_archive_state (
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '当前简历档案修订号，用于并发校验',
  confirmed_at DATETIME(3) NULL COMMENT '简历档案最近确认时间，未确认时为空',
  profile_parse_task_id BIGINT NULL COMMENT '当前简历档案采用的解析详情 ID',
  portrait_knowledge_snapshot JSON NULL COMMENT '当前档案的词库依据、确定性引用及可用原文证据',
  manual_profile_protection JSON NULL COMMENT '人工清空字段与删除明细的回补保护',
  backfill_review_task_id BIGINT NULL COMMENT '待复核的回补解析详情',
  identity_match_allowed TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '已获准用于身份比对 0 否、1 是',
  contact_sequence INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '档案内新建联系方式的不可复用序号',
  evaluation_metadata JSON NULL COMMENT '旧版独立自评字段留存，用于历史证据及既有画像展示',
  PRIMARY KEY (resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历档案工作流状态，不属于来源文档';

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
  work_start_year_inferred TINYINT UNSIGNED NULL COMMENT '首次工作年份是否推算：0 原文明确、1 根据工作经历推算、NULL 未说明',
  total_work_months SMALLINT UNSIGNED NULL COMMENT '保存档案时由有效任职区间合并计算的累计整月数',
  work_start_month TINYINT UNSIGNED NULL COMMENT '首次工作月份 缺失时取1月',
  ethnicity_raw VARCHAR(64) NULL COMMENT '民族原文',
  ethnicity_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '民族知识库标准编码',
  current_location_raw VARCHAR(128) NULL COMMENT '当前所在地原文',
  work_duration_years DECIMAL(4,1) NULL COMMENT '人工维护的档案工作年限，单位年，保留一位小数',
  self_evaluation TEXT NULL COMMENT '自我评价',
  contact_entries JSON NULL COMMENT '联系方式记录：类型 1 手机号、2 邮箱、3 微信；只存密文与摘要',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_basic_owner (resume_id, is_deleted),
  KEY idx_resume_basic_name (is_deleted, name, resume_id),
  KEY idx_resume_basic_location (current_location, is_deleted, resume_id),
  KEY idx_resume_basic_city (current_city_code, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历基本信息 每份文档最多一条有效记录';

CREATE TABLE resume_education (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  is_ongoing TINYINT UNSIGNED NOT NULL DEFAULT 2 COMMENT '就读状态 0 已结束、1 至今、2 未知',
  start_date DATE NULL COMMENT '开始日期',
  start_precision TINYINT UNSIGNED NULL COMMENT '开始日期精度 1 年、2 月、3 日、NULL 未记录或不能确认',
  end_date DATE NULL COMMENT '结束日期',
  end_precision TINYINT UNSIGNED NULL COMMENT '结束日期精度 1 年、2 月、3 日、NULL 未记录或不能确认',
  school_id BIGINT NULL COMMENT '院校 ID',
  school_name VARCHAR(192) NULL COMMENT '院校名称',
  major_name VARCHAR(192) NULL COMMENT '专业名称',
  major_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT 'kb_major.major_code 标准专业编码',
  degree_name VARCHAR(80) NULL COMMENT '学位名称',
  education_level TINYINT UNSIGNED NULL COMMENT '学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他、NULL 未记录或不能确认',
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
  expected_job_type TINYINT UNSIGNED NULL COMMENT '期望工作性质 1 全职、2 兼职、3 实习、4 不限、NULL 未记录或不能确认',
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
  expected_position_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '期望岗位对应的标准职位编码',
  expected_industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '期望行业对应的标准行业编码',
  expected_function VARCHAR(128) NULL COMMENT '简历所述期望职能名称',
  expected_function_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '期望职能对应的标准职能编码',
  expected_city_code CHAR(6) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '期望城市对应的地区知识库行政区划代码',
  expected_city_raw VARCHAR(128) NULL COMMENT '期望城市原文',
  work_arrangement VARCHAR(128) NULL COMMENT '候选人明确说明的工作安排',
  preference_note VARCHAR(500) NULL COMMENT '属于该意向的限制或偏好原文',
  available_on DATE NULL COMMENT '候选人明确说明的最早到岗日期',
  reported_on DATE NULL COMMENT '候选人明确注明的该意向日期',
  preference VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '意向倾向：preferred 首选、acceptable 可接受、excluded 明确排除、unspecified 未表态、NULL 未记录',
  night_shift_acceptance TINYINT UNSIGNED NULL COMMENT '夜班接受度：0 不接受、1 接受、NULL 未说明',
  rotating_shift_acceptance TINYINT UNSIGNED NULL COMMENT '轮班接受度：0 不接受、1 接受、NULL 未说明',
  travel_acceptance TINYINT UNSIGNED NULL COMMENT '出差接受度：0 不接受、1 接受、NULL 未说明',
  on_site_assignment_acceptance TINYINT UNSIGNED NULL COMMENT '驻场接受度：0 不接受、1 接受、NULL 未说明',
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
  start_precision TINYINT UNSIGNED NULL COMMENT '开始日期精度 1 年、2 月、3 日、NULL 未记录或不能确认',
  end_date DATE NULL COMMENT '结束日期',
  end_precision TINYINT UNSIGNED NULL COMMENT '结束日期精度 1 年、2 月、3 日、NULL 未记录或不能确认',
  company_id BIGINT NULL COMMENT '公司 ID',
  company_name VARCHAR(192) NULL COMMENT '公司名称',
  position_title VARCHAR(192) NULL COMMENT '职位名称',
  role_name VARCHAR(192) NULL COMMENT '角色名称',
  industry_name VARCHAR(128) NULL COMMENT '行业名称',
  employment_type TINYINT UNSIGNED NULL COMMENT '雇佣类型 1 全职、2 兼职、3 实习、4 外包或派遣、5 自由职业、NULL 未记录或不能确认',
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
  position_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '该段经历对应的标准职位编码',
  industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '该段经历对应的标准行业编码',
  function_name VARCHAR(128) NULL COMMENT '该段经历所述的实际职能名称',
  function_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '该段经历对应的标准职能编码',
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
  start_precision TINYINT UNSIGNED NULL COMMENT '开始日期精度 1 年、2 月、3 日、NULL 未记录或不能确认',
  end_date DATE NULL COMMENT '结束日期',
  end_precision TINYINT UNSIGNED NULL COMMENT '结束日期精度 1 年、2 月、3 日、NULL 未记录或不能确认',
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
  position_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '该段经历对应的标准职位编码',
  industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '该段经历对应的标准行业编码',
  function_name VARCHAR(128) NULL COMMENT '该段经历所述的实际职能名称',
  function_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '该段经历对应的标准职能编码',
  PRIMARY KEY (id),
  KEY idx_resume_project_experience_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_project_name (project_name, is_deleted, resume_id),
  KEY idx_resume_project_company_id (company_id, is_deleted, resume_id),
  KEY idx_resume_project_industry (industry_name, is_deleted, resume_id),
  KEY idx_resume_project_work (work_experience_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历项目经历';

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
  kind TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '记录类型 1 奖项、2 证书',
  perpetual TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '有效期 0 非长期、1 长期',
  valid_from DATE NULL COMMENT '有效期起始日期',
  certificate_id BIGINT NULL COMMENT '标准证书 ID',
  source_certificate_id BIGINT NULL COMMENT '迁入证书的旧来源记录 ID，保留画像证据引用',
  credential_scope VARCHAR(128) NULL COMMENT '证照地域或许可范围原文',
  validity_note VARCHAR(128) NULL COMMENT '历史证照有效期或状态原文',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_award_source_certificate (source_certificate_id),
  KEY idx_resume_award_certificate (kind, certificate_id, is_deleted, valid_until, resume_id),
  KEY idx_resume_award_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_award_name (award_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历奖项与证书';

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
    COMMENT '档案熟练度 0 未知、1 了解、2 熟悉、3 精通',
  years_of_experience DECIMAL(4,1) NULL COMMENT '使用年限',
  last_used_date DATE NULL COMMENT '最近使用日期',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  source_proficiency_code TINYINT UNSIGNED NULL COMMENT '来源证据等级：0 未知、1 了解、2 掌握、3 熟练、4 精通、5 专家，NULL 未另存',
  PRIMARY KEY (id),
  KEY idx_resume_skill_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_skill_name (skill_type, skill_name, is_deleted, resume_id),
  KEY idx_resume_skill_concept (concept_code, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历技能与工具';

CREATE TABLE resume_link (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '展示顺序',
  link_type TINYINT UNSIGNED NOT NULL COMMENT '链接类型 1 个人主页、2 GitHub、3 作品集、4 论文或专利、5 其他',
  title VARCHAR(192) NULL COMMENT '标题',
  url VARCHAR(1024) NULL COMMENT '链接地址',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '作品文件 ID',
  file_name VARCHAR(256) NULL COMMENT '作品文件名称',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_resume_link_order (resume_id, is_deleted, sort_no, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历外部链接';
