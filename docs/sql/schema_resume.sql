-- 简历域建表脚本，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 适用于新库。执行前先选定目标库。审计时间和应用连接统一使用东八区（UTC+08:00）。
-- 一份主简历可有多条来源和详情。主表的来源编码和名称记录建档渠道。
-- 应用负责渠道、枚举、状态和来源归属校验。
-- 逻辑删除时将 is_deleted 更新为该行 ID。基本信息和自我评价每份简历最多各一条未删除记录。
-- 来源凭据使用 MySQL 原生二进制 JSON 存储。仅保存业务引用。
SET NAMES utf8mb4;
SET time_zone = '+08:00';

CREATE TABLE resume (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  category_code TINYINT UNSIGNED NOT NULL COMMENT '来源大类编码，1 本地文件，2 招聘平台，3 新媒体，4 自动化，5 其他',
  category_name VARCHAR(32) NOT NULL COMMENT '来源大类名称，由应用根据编码写入',
  channel_code SMALLINT UNSIGNED NOT NULL COMMENT '来源渠道编码，100 手动导入，201 BOSS直聘，202 智联招聘，203 58同城，204 鱼泡网，205 拉勾网，206 猎聘，207 前程无忧，208 赶集网，209 其他招聘平台，300 小红书，301 快手，302 抖音，303 微信公众号，304 微博，305 知乎，306 其他新媒体，401 BOSS自动化，402 58同城自动化，403 智联招聘自动化，500 其他',
  channel_name VARCHAR(64) NOT NULL COMMENT '来源渠道名称，由应用根据编码写入',
  resume_status TINYINT UNSIGNED NOT NULL DEFAULT 1
    COMMENT '1 待解析，2 解析中，3 已入库，4 解析失败，5 待复核，6 无效简历',
  parse_failure_reason VARCHAR(1000) NULL COMMENT '最近一次解析失败的原因',
  invalid_reason VARCHAR(1000) NULL COMMENT '标记无效时人工填写的说明',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_status (is_deleted, resume_status, created_at, id),
  KEY idx_resume_channel (channel_code, is_deleted, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历主表，保存当前简历状态与建档来源';

CREATE TABLE resume_source (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NULL COMMENT '所属主简历 ID，尚未归入主档时为空',
  category_code TINYINT UNSIGNED NOT NULL COMMENT '来源大类编码，1 本地文件，2 招聘平台，3 新媒体，4 自动化，5 其他',
  category_name VARCHAR(32) NOT NULL COMMENT '来源大类名称，由应用根据编码写入',
  channel_code SMALLINT UNSIGNED NOT NULL COMMENT '来源渠道编码，100 手动导入，201 BOSS直聘，202 智联招聘，203 58同城，204 鱼泡网，205 拉勾网，206 猎聘，207 前程无忧，208 赶集网，209 其他招聘平台，300 小红书，301 快手，302 抖音，303 微信公众号，304 微博，305 知乎，306 其他新媒体，401 BOSS自动化，402 58同城自动化，403 智联招聘自动化，500 其他',
  channel_name VARCHAR(64) NOT NULL COMMENT '来源渠道名称，由应用根据编码写入',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '文件管理系统中的原件 ID',
  file_name VARCHAR(256) NOT NULL COMMENT '原始文件名称',
  mime_type VARCHAR(128) NULL COMMENT '原件 MIME 类型',
  file_extension VARCHAR(32) NULL COMMENT '不含点的文件后缀',
  size_bytes BIGINT UNSIGNED NOT NULL COMMENT '原件字节数',
  sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '原始字节的 SHA-256，小写十六进制',
  credentials JSON NULL COMMENT '各渠道的业务凭据信息，如投递单号或原件引用',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_source_owner (resume_id, is_deleted, id),
  KEY idx_resume_source_file (file_id),
  KEY idx_resume_source_hash (sha256, is_deleted, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历来源表，每次接入保存一行及原件引用';

CREATE TABLE resume_basic (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属主简历 ID',
  resume_source_id BIGINT NULL COMMENT '该条详情依据的原件来源 ID，无原件依据时为空',
  name VARCHAR(128) NULL COMMENT '姓名',
  gender_code TINYINT UNSIGNED NULL COMMENT '性别，1 男，2 女，3 其他，NULL 未披露',
  ethnicity VARCHAR(64) NULL COMMENT '简历中注明的民族',
  birth_year SMALLINT UNSIGNED NULL COMMENT '出生年份',
  birth_month TINYINT UNSIGNED NULL COMMENT '出生月份，仅披露年份时为空',
  current_location VARCHAR(128) NULL COMMENT '当前所在地',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_basic_owner (resume_id, is_deleted),
  KEY idx_resume_basic_name (is_deleted, name, resume_id),
  KEY idx_resume_basic_location (current_location, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历基本信息，一份主简历对应一条';

CREATE TABLE resume_contact (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属主简历 ID',
  resume_source_id BIGINT NULL COMMENT '该条详情依据的原件来源 ID，无原件依据时为空',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在主简历中的展示顺序',
  contact_type TINYINT UNSIGNED NOT NULL COMMENT '联系方式类型，1 手机号，2 邮箱，3 微信号',
  value_cipher VARBINARY(2048) NOT NULL COMMENT '联系方式密文，展示时由应用脱敏',
  value_hmac CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '按类型规范化后的 HMAC',
  key_version VARCHAR(32) COLLATE utf8mb4_bin NOT NULL COMMENT '联系方式检索密钥版本',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_contact_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_contact_value (contact_type, key_version, value_hmac, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历联系方式，每种联系方式可以有多条';

CREATE TABLE resume_education (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属主简历 ID',
  resume_source_id BIGINT NULL COMMENT '该条详情依据的原件来源 ID，无原件依据时为空',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在主简历中的展示顺序',
  start_month INT UNSIGNED NULL COMMENT '开始年月 YYYYMM，仅有年份时用 YYYY00',
  end_month INT UNSIGNED NULL COMMENT '结束年月 YYYYMM，仅有年份时用 YYYY00',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '该段教育是否仍在读，0 已结束，1 至今，NULL 未披露',
  school_name VARCHAR(192) NULL COMMENT '学校名称',
  major_name VARCHAR(192) NULL COMMENT '专业名称',
  degree_name VARCHAR(80) NULL COMMENT '学位名称',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_education_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_education_school (school_name, is_deleted, resume_id),
  KEY idx_resume_education_major (major_name, is_deleted, resume_id),
  KEY idx_resume_education_degree (degree_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历教育经历';

CREATE TABLE resume_intent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属主简历 ID',
  resume_source_id BIGINT NULL COMMENT '该条详情依据的原件来源 ID，无原件依据时为空',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在主简历中的展示顺序',
  expected_title VARCHAR(192) NULL COMMENT '期望职位',
  expected_city VARCHAR(128) NULL COMMENT '期望城市',
  salary_text VARCHAR(128) NULL COMMENT '原文描述，例如面议',
  salary_min DECIMAL(12,2) NULL COMMENT '期望薪资下限',
  salary_max DECIMAL(12,2) NULL COMMENT '期望薪资上限',
  salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '币种代码',
  salary_period TINYINT UNSIGNED NULL COMMENT '薪资计价周期，1 按月，2 按年，3 按日，4 按小时，NULL 未知',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_intent_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_intent_city_title (expected_city, expected_title, is_deleted, resume_id),
  KEY idx_resume_intent_title (expected_title, is_deleted, resume_id),
  KEY idx_resume_intent_salary (salary_currency, salary_period, is_deleted, salary_min, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历求职意向';

CREATE TABLE resume_work_experience (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属主简历 ID',
  resume_source_id BIGINT NULL COMMENT '该条详情依据的原件来源 ID，无原件依据时为空',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在主简历中的展示顺序',
  start_month INT UNSIGNED NULL COMMENT '开始年月 YYYYMM，仅有年份时用 YYYY00',
  end_month INT UNSIGNED NULL COMMENT '结束年月 YYYYMM，仅有年份时用 YYYY00',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '该段任职是否持续至今，0 已结束，1 至今，NULL 未披露',
  company_name VARCHAR(192) NULL COMMENT '公司名称',
  position_title VARCHAR(192) NULL COMMENT '职位名称',
  role_name VARCHAR(192) NULL COMMENT '实际承担的角色',
  industry_name VARCHAR(128) NULL COMMENT '原文所述行业',
  responsibilities TEXT NULL COMMENT '职责',
  work_content TEXT NULL COMMENT '工作内容',
  work_achievements TEXT NULL COMMENT '工作成果',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_work_experience_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_work_company (company_name, is_deleted, resume_id),
  KEY idx_resume_work_position (position_title, is_deleted, resume_id),
  KEY idx_resume_work_industry (industry_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历工作经历';

CREATE TABLE resume_project_experience (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属主简历 ID',
  resume_source_id BIGINT NULL COMMENT '该条详情依据的原件来源 ID，无原件依据时为空',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在主简历中的展示顺序',
  start_month INT UNSIGNED NULL COMMENT '开始年月 YYYYMM，仅有年份时用 YYYY00',
  end_month INT UNSIGNED NULL COMMENT '结束年月 YYYYMM，仅有年份时用 YYYY00',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '该项目是否仍在进行，0 已结束，1 至今，NULL 未披露',
  project_name VARCHAR(192) NULL COMMENT '项目名称',
  company_name VARCHAR(192) NULL COMMENT '公司名称',
  position_title VARCHAR(192) NULL COMMENT '职位名称',
  role_name VARCHAR(192) NULL COMMENT '实际承担的角色',
  industry_name VARCHAR(128) NULL COMMENT '原文所述行业',
  responsibilities TEXT NULL COMMENT '职责',
  project_content TEXT NULL COMMENT '项目内容',
  project_achievements TEXT NULL COMMENT '项目成果',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_project_experience_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_project_name (project_name, is_deleted, resume_id),
  KEY idx_resume_project_industry (industry_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历项目经历';

CREATE TABLE resume_certificate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属主简历 ID',
  resume_source_id BIGINT NULL COMMENT '该条详情依据的原件来源 ID，无原件依据时为空',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在主简历中的展示顺序',
  certificate_name VARCHAR(192) NOT NULL COMMENT '证书名称',
  valid_from DATE NULL COMMENT '有效期起始日期',
  valid_until DATE NULL COMMENT '证书到期日期',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_certificate_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_certificate_name (certificate_name, valid_until, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历证书';

CREATE TABLE resume_language (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属主简历 ID',
  resume_source_id BIGINT NULL COMMENT '该条详情依据的原件来源 ID，无原件依据时为空',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在主简历中的展示顺序',
  language_name VARCHAR(96) NOT NULL COMMENT '语言名称',
  proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0
    COMMENT '熟练度，0 未知，1 了解，2 掌握，3 熟练，4 精通，5 专家',
  proficiency_text VARCHAR(64) NULL COMMENT '原简历填写的语言等级，例如 B2',
  valid_until DATE NULL COMMENT '语言等级或成绩到期日期',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_language_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_language_name (language_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历语言能力';

CREATE TABLE resume_skill (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属主简历 ID',
  resume_source_id BIGINT NULL COMMENT '该条详情依据的原件来源 ID，无原件依据时为空',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在主简历中的展示顺序',
  skill_type TINYINT UNSIGNED NOT NULL COMMENT '类型，1 专业技能，2 工具',
  skill_name VARCHAR(192) NOT NULL COMMENT '技能或工具名称',
  proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0
    COMMENT '熟练度，0 未知，1 了解，2 掌握，3 熟练，4 精通，5 专家',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_skill_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_skill_name (skill_type, skill_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历技能与工具';

CREATE TABLE resume_self_evaluation (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属主简历 ID',
  resume_source_id BIGINT NULL COMMENT '该条详情依据的原件来源 ID，无原件依据时为空',
  strengths TEXT NULL COMMENT '简历中本人自述的优点',
  weaknesses TEXT NULL COMMENT '简历中本人自述的缺点',
  specialties TEXT NULL COMMENT '简历中本人自述的特长',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_self_evaluation_owner (resume_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历自我评价，一份主简历对应一条';
