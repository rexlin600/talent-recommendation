-- 简历域建表脚本 适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 在同一新库按文件编号执行建表脚本。审计时间和应用连接统一使用 UTC+08:00。
-- 一行 resume 表示从一个来源取得的一版输入文档。输入为文件或冻结的结构化记录 来源和内容在建档后固定。
-- 相同渠道、来源键和内容摘要的重放复用原记录。输入变更另建文档 人员归属由人才域维护。
-- 应用枚举沿用下列稳定编码。平台已知时 具名渠道使用同名平台码 自动化渠道 401、402、403 分别对应 201、203、202。
-- 手动导入和其他类渠道（100、209、306、500）的平台留空。接入方式单独记录。标记无效时须填写原因。
-- 逻辑删除时将 is_deleted 更新为该行 ID。基本信息和自我评价每份简历最多各一条未删除记录。
-- 经历日期与精度成对填写。年精度存 1 月 1 日 月精度存当月 1 日 日精度存实际日期。
-- 比较经历区间时 开始端取所示期间的首日 结束端取末日。至今的结束日期和精度均留空。
-- 院校、公司和证书保留原文名称 确认归一后再填写对应主数据 ID。
SET NAMES utf8mb4;
SET time_zone = '+08:00';

CREATE TABLE resume (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  channel_code SMALLINT UNSIGNED NOT NULL
    COMMENT '建档渠道 100 手动导入 201 BOSS直聘 202 智联招聘 203 58同城 204 鱼泡网 205 拉勾网 206 猎聘 207 前程无忧 208 赶集网 209 其他招聘平台 300 小红书 301 快手 302 抖音 303 微信公众号 304 微博 305 知乎 306 其他新媒体 401 BOSS自动化 402 58同城自动化 403 智联招聘自动化 500 其他',
  platform_code SMALLINT UNSIGNED NULL
    COMMENT '来源平台 未知或无对应平台时为空 201 BOSS直聘 202 智联招聘 203 58同城 204 鱼泡网 205 拉勾网 206 猎聘 207 前程无忧 208 赶集网 300 小红书 301 快手 302 抖音 303 微信公众号 304 微博 305 知乎',
  ingest_method TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '接入方式 1 手动上传 2 平台下载 3 自动化抓取 4 新媒体线索 5 其他',
  source_key VARCHAR(256) COLLATE utf8mb4_bin NOT NULL COMMENT '渠道内稳定来源键 平台使用来源账号和外部文档或投递 ID 手动导入使用批次及条目 ID',
  source_url VARCHAR(1024) NULL COMMENT '来源页面链接 禁止存放访问凭据',
  fetched_at DATETIME(3) NULL COMMENT '从渠道取得内容的时间 UTC+08:00',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '文件管理系统中的原件 ID 纯结构化来源为空',
  file_name VARCHAR(256) NULL COMMENT '原始文件名称',
  mime_type VARCHAR(128) NULL COMMENT '原件 MIME 类型',
  file_extension VARCHAR(32) NULL COMMENT '不含点的文件后缀',
  size_bytes BIGINT UNSIGNED NULL COMMENT '原件字节数',
  structured_content JSON NULL COMMENT '冻结的渠道结构化原文 用于解析与重放',
  sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '文件原始字节或规范化结构化原文的 SHA-256 小写十六进制',
  credentials JSON NULL COMMENT '来源业务引用 如投递单号、拆分前的原件 ID 和页码或行号 禁止存放访问凭据',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1
    COMMENT '1 待解析 2 解析中 3 已解析 4 解析失败 5 待复核 6 无效；根据解析任务结果或人工复核推进',
  invalid_reason VARCHAR(1000) NULL COMMENT '标记无效时的说明 status=6 时必填',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_document (channel_code, source_key, sha256),
  KEY idx_resume_status (is_deleted, status, created_at, id),
  KEY idx_resume_file (file_id),
  KEY idx_resume_channel (channel_code, is_deleted, id),
  CONSTRAINT ck_resume_channel CHECK (channel_code IN (
    100, 201, 202, 203, 204, 205, 206, 207, 208, 209,
    300, 301, 302, 303, 304, 305, 306, 401, 402, 403, 500
  )),
  CONSTRAINT ck_resume_channel_platform CHECK (
    platform_code IS NULL
    OR (channel_code IN (201, 202, 203, 204, 205, 206, 207, 208, 300, 301, 302, 303, 304, 305)
        AND platform_code = channel_code)
    OR (channel_code = 401 AND platform_code = 201)
    OR (channel_code = 402 AND platform_code = 203)
    OR (channel_code = 403 AND platform_code = 202)
  ),
  CONSTRAINT ck_resume_input CHECK (
    (file_id IS NOT NULL AND CHAR_LENGTH(TRIM(file_id)) > 0 AND structured_content IS NULL)
    OR (file_id IS NULL AND structured_content IS NOT NULL AND JSON_TYPE(structured_content) IN ('OBJECT', 'ARRAY'))
  ),
  CONSTRAINT ck_resume_source_key CHECK (CHAR_LENGTH(TRIM(source_key)) > 0),
  CONSTRAINT ck_resume_sha256 CHECK (REGEXP_LIKE(sha256, '^[0-9a-f]{64}$', 'c'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历文档及其接入来源 一版输入一行';

-- 调度只领取未删除的待执行任务 或关闭租约过期的执行中尝试。重试使用下一尝试序号。
-- 任务完成时校验当前租约 在同一事务中更新任务和简历状态 解析成功时一并写入快照。
CREATE TABLE resume_parse_task (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  attempt_no SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '同一文档的尝试序号 从 1 开始',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 待执行 2 执行中 3 成功 4 失败 5 已取消',
  parser_version VARCHAR(64) NULL COMMENT '解析器或模型版本',
  locked_by VARCHAR(64) NULL COMMENT '持有租约的工作节点',
  lease_expire_at DATETIME(3) NULL COMMENT '租约到期时间 UTC+08:00 过期且仍为执行中的任务由调度回收',
  started_at DATETIME(3) NULL COMMENT '开始时间 UTC+08:00',
  finished_at DATETIME(3) NULL COMMENT '结束时间 UTC+08:00',
  failure_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '失败原因编码',
  failure_reason VARCHAR(1000) NULL COMMENT '失败说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_parse_task_attempt (resume_id, attempt_no),
  KEY idx_resume_parse_task_resume (resume_id, is_deleted, id),
  KEY idx_resume_parse_task_pick (status, is_deleted, lease_expire_at, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历解析任务 每次尝试一行';

CREATE TABLE resume_parse_snapshot (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  parse_task_id BIGINT NOT NULL COMMENT '产出该快照的 resume_parse_task.id',
  parser_version VARCHAR(64) NOT NULL COMMENT '解析器或模型版本',
  raw_text MEDIUMTEXT NULL COMMENT '提取出的纯文本',
  parsed_json JSON NULL COMMENT '解析器结构化输出',
  field_confidence JSON NULL COMMENT '字段路径到置信度的映射',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_parse_snapshot_task (parse_task_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历解析原始输出快照';

CREATE TABLE resume_basic (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  name VARCHAR(128) NULL COMMENT '姓名',
  gender_code TINYINT UNSIGNED NULL COMMENT '性别 1 男 2 女 3 其他 NULL 未披露',
  ethnicity VARCHAR(64) NULL COMMENT '简历中注明的民族',
  birth_year SMALLINT UNSIGNED NULL COMMENT '出生年份',
  birth_month TINYINT UNSIGNED NULL COMMENT '出生月份 仅披露年份时为空',
  current_location VARCHAR(128) NULL COMMENT '当前所在地',
  current_city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '由当前所在地规范化得到的城市行政区划代码',
  work_start_year SMALLINT UNSIGNED NULL COMMENT '首次参加工作年份 简历明示或由最早经历推算',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_basic_owner (resume_id, is_deleted),
  KEY idx_resume_basic_name (is_deleted, name, resume_id),
  KEY idx_resume_basic_location (current_location, is_deleted, resume_id),
  KEY idx_resume_basic_city (current_city_code, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历基本信息 每份文档最多一条有效记录';

CREATE TABLE resume_contact (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在该文档中的展示顺序',
  contact_type TINYINT UNSIGNED NOT NULL COMMENT '联系方式类型 1 手机号 2 邮箱 3 微信号',
  value_cipher VARBINARY(2048) NOT NULL COMMENT '联系方式密文 展示时由应用脱敏',
  value_hash BINARY(32) NOT NULL COMMENT '按类型规范化后的 HMAC-SHA256 二进制摘要',
  key_version SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '联系方式检索密钥版本',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_contact_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_contact_value (contact_type, key_version, value_hash, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历联系方式 每种联系方式可以有多条';

CREATE TABLE resume_education (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在该文档中的展示顺序',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '该段教育是否仍在读 0 已结束 1 至今 NULL 未披露',
  start_date DATE NULL COMMENT '开始日期',
  start_precision TINYINT UNSIGNED NULL COMMENT '开始日期精度 1 年 2 月 3 日',
  end_date DATE NULL COMMENT '结束日期 至今为空',
  end_precision TINYINT UNSIGNED NULL COMMENT '结束日期精度 1 年 2 月 3 日',
  school_id BIGINT NULL COMMENT '已归一的 kb_school.id 未确认时为空',
  school_name VARCHAR(192) NULL COMMENT '简历中的院校名称',
  major_name VARCHAR(192) NULL COMMENT '专业名称',
  major_concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '已归一的 kb_major.concept_code 未确认时为空',
  degree_name VARCHAR(80) NULL COMMENT '学位名称',
  education_level TINYINT UNSIGNED NULL COMMENT '学历层次 1 高中及以下 2 大专 3 本科 4 硕士 5 博士 6 其他',
  is_full_time TINYINT UNSIGNED NULL COMMENT '是否全日制 0 否 1 是 NULL 未披露',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_education_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_education_school (school_name, is_deleted, resume_id),
  KEY idx_resume_education_school_id (school_id, is_deleted, resume_id),
  KEY idx_resume_education_major (major_name, is_deleted, resume_id),
  KEY idx_resume_education_major_concept (major_concept_code, is_deleted, resume_id),
  KEY idx_resume_education_degree (degree_name, is_deleted, resume_id),
  KEY idx_resume_education_level (education_level, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历教育经历';

CREATE TABLE resume_intent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在该文档中的展示顺序',
  is_primary TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否主意向 0 否 1 是；应用保证每份简历最多一条有效主意向',
  expected_title VARCHAR(192) NULL COMMENT '期望职位',
  expected_city VARCHAR(128) NULL COMMENT '期望城市',
  expected_industry VARCHAR(128) NULL COMMENT '期望行业',
  expected_job_type TINYINT UNSIGNED NULL COMMENT '工作性质 1 全职 2 兼职 3 实习 4 不限',
  salary_text VARCHAR(128) NULL COMMENT '原文描述 例如面议',
  salary_min DECIMAL(12,2) NULL COMMENT '期望薪资下限',
  salary_max DECIMAL(12,2) NULL COMMENT '期望薪资上限',
  salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '币种代码',
  salary_period TINYINT UNSIGNED NULL COMMENT '薪资计价周期 1 按月 2 按年 3 按日 4 按小时 NULL 未知',
  salary_months TINYINT UNSIGNED NULL COMMENT '年薪月数 如 13、16 仅适用于月薪口径',
  notice_period_days SMALLINT UNSIGNED NULL COMMENT '到岗所需天数 0 表示随时',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_intent_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_intent_city_title (expected_city, expected_title, is_deleted, resume_id),
  KEY idx_resume_intent_title (expected_title, is_deleted, resume_id),
  KEY idx_resume_intent_salary (salary_currency, salary_period, is_deleted, salary_min, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历求职意向';

CREATE TABLE resume_work_experience (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在该文档中的展示顺序',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '该段任职是否持续至今 0 已结束 1 至今 NULL 未披露',
  start_date DATE NULL COMMENT '开始日期',
  start_precision TINYINT UNSIGNED NULL COMMENT '开始日期精度 1 年 2 月 3 日',
  end_date DATE NULL COMMENT '结束日期 至今为空',
  end_precision TINYINT UNSIGNED NULL COMMENT '结束日期精度 1 年 2 月 3 日',
  company_id BIGINT NULL COMMENT '已归一的雇主 kb_company.id 未确认时为空',
  company_name VARCHAR(192) NULL COMMENT '简历中的公司名称',
  position_title VARCHAR(192) NULL COMMENT '职位名称',
  role_name VARCHAR(192) NULL COMMENT '实际承担的角色',
  industry_name VARCHAR(128) NULL COMMENT '原文所述行业',
  employment_type TINYINT UNSIGNED NULL COMMENT '雇佣类型 1 全职 2 兼职 3 实习 4 外包或派遣 5 自由职业',
  department_name VARCHAR(128) NULL COMMENT '部门',
  work_city VARCHAR(128) NULL COMMENT '工作城市',
  team_size INT UNSIGNED NULL COMMENT '所带团队人数 非管理岗为空',
  responsibilities TEXT NULL COMMENT '职责',
  work_content TEXT NULL COMMENT '工作内容',
  work_achievements TEXT NULL COMMENT '工作成果',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_work_experience_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_work_company (company_name, is_deleted, resume_id),
  KEY idx_resume_work_company_id (company_id, is_deleted, resume_id),
  KEY idx_resume_work_position (position_title, is_deleted, resume_id),
  KEY idx_resume_work_industry (industry_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历工作经历';

CREATE TABLE resume_project_experience (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  work_experience_id BIGINT NULL COMMENT '同一简历的 resume_work_experience.id 无法判断时为空',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在该文档中的展示顺序',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '该项目是否仍在进行 0 已结束 1 至今 NULL 未披露',
  start_date DATE NULL COMMENT '开始日期',
  start_precision TINYINT UNSIGNED NULL COMMENT '开始日期精度 1 年 2 月 3 日',
  end_date DATE NULL COMMENT '结束日期 至今为空',
  end_precision TINYINT UNSIGNED NULL COMMENT '结束日期精度 1 年 2 月 3 日',
  project_name VARCHAR(192) NULL COMMENT '项目名称',
  company_id BIGINT NULL COMMENT '简历所述项目相关公司的 kb_company.id 未确认时为空',
  company_name VARCHAR(192) NULL COMMENT '简历中与该项目相关的公司名称',
  position_title VARCHAR(192) NULL COMMENT '职位名称',
  role_name VARCHAR(192) NULL COMMENT '实际承担的角色',
  industry_name VARCHAR(128) NULL COMMENT '原文所述行业',
  responsibilities TEXT NULL COMMENT '职责',
  project_content TEXT NULL COMMENT '项目内容',
  project_achievements TEXT NULL COMMENT '项目成果',
  tech_stack TEXT NULL COMMENT '原文所述技术栈或工具 规范化后可用于构建画像能力',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_project_experience_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_project_name (project_name, is_deleted, resume_id),
  KEY idx_resume_project_company_id (company_id, is_deleted, resume_id),
  KEY idx_resume_project_industry (industry_name, is_deleted, resume_id),
  KEY idx_resume_project_work (work_experience_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历项目经历';

CREATE TABLE resume_certificate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在该文档中的展示顺序',
  certificate_id BIGINT NULL COMMENT '已归一的 kb_certificate.id 未确认时为空',
  certificate_name VARCHAR(192) NOT NULL COMMENT '简历中的证书名称',
  issuer_name VARCHAR(192) NULL COMMENT '简历中的颁发机构名称',
  issued_on DATE NULL COMMENT '取得日期 不完整时为空',
  valid_from DATE NULL COMMENT '有效期起始日期',
  valid_until DATE NULL COMMENT '证书到期日期',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_certificate_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_certificate_name (certificate_name, valid_until, is_deleted, resume_id),
  KEY idx_resume_certificate_id (certificate_id, is_deleted, valid_until, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历证书';

CREATE TABLE resume_award (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在该文档中的展示顺序',
  award_name VARCHAR(192) NOT NULL COMMENT '奖项或荣誉名称',
  issuer_name VARCHAR(192) NULL COMMENT '授予单位',
  awarded_on DATE NULL COMMENT '获奖日期 不完整时为空',
  description VARCHAR(1000) NULL COMMENT '说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_award_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_award_name (award_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历奖项荣誉';

CREATE TABLE resume_language (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在该文档中的展示顺序',
  language_name VARCHAR(96) NOT NULL COMMENT '语言名称',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '已匹配的 kb_language.concept_code 未匹配时为空',
  proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0
    COMMENT '熟练度 0 未知 1 了解 2 掌握 3 熟练 4 精通 5 专家',
  proficiency_text VARCHAR(64) NULL COMMENT '原简历填写的语言等级 例如 B2',
  valid_until DATE NULL COMMENT '语言等级或成绩到期日期',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_language_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_language_name (language_name, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历语言能力';

-- skill_type 为简历技能和工具的分类。两类都从 kb_skill 查编码 分别核对技能子类 SKILL 和 TOOL。
CREATE TABLE resume_skill (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在该文档中的展示顺序',
  skill_type TINYINT UNSIGNED NOT NULL COMMENT '类型 1 专业技能 2 工具',
  skill_name VARCHAR(192) NOT NULL COMMENT '技能或工具名称',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '已匹配的 kb_skill.concept_code 未匹配时为空',
  proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0
    COMMENT '熟练度 0 未知 1 了解 2 掌握 3 熟练 4 精通 5 专家',
  years_of_experience DECIMAL(4,1) NULL COMMENT '使用年限 简历明示或由经历推算',
  last_used_date DATE NULL COMMENT '最近使用日期 精度到月时取月初',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_skill_order (resume_id, is_deleted, sort_no, id),
  KEY idx_resume_skill_name (skill_type, skill_name, is_deleted, resume_id),
  KEY idx_resume_skill_concept (concept_code, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历技能与工具';

CREATE TABLE resume_self_evaluation (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  strengths TEXT NULL COMMENT '简历中本人自述的优点',
  weaknesses TEXT NULL COMMENT '简历中本人自述的缺点',
  specialties TEXT NULL COMMENT '简历中本人自述的特长',
  hobbies TEXT NULL COMMENT '简历中本人自述的兴趣爱好',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_self_evaluation_owner (resume_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历自我评价 每份文档最多一条有效记录';

CREATE TABLE resume_link (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '所属简历文档 ID',
  sort_no INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '在该文档中的展示顺序',
  link_type TINYINT UNSIGNED NOT NULL COMMENT '1 个人主页 2 GitHub 3 作品集 4 论文或专利 5 其他',
  title VARCHAR(192) NULL COMMENT '标题',
  url VARCHAR(1024) NOT NULL COMMENT '链接地址',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_resume_link_order (resume_id, is_deleted, sort_no, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历外部链接';
