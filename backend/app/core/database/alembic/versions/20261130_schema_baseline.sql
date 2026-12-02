-- 当前建表基线，取自 docs/schema 下的五份建表脚本。
-- 通过数据库连接选择目标库。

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
  KEY idx_resume_channel (channel_code, is_deleted, id)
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
  major_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '已归一的 kb_major.major_code 未确认时为空',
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

-- 人才域建表脚本 适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 在同一新库按文件编号执行建表脚本。
-- 审计时间和应用连接统一使用 UTC+08:00。
-- 首期按单一数据范围设计 tenant_id 固定为 0。应用负责数据范围、枚举、状态流转、时间区间和 JSON 结构校验。
-- 应用在事务内校验人才、简历与证据明细的归属和有效状态。
-- 逻辑删除时将 is_deleted 更新为该行 ID。解绑或撤回线索通过 state 表示。


-- 一个人才可关联多份独立文档。主简历指该人才选定的一份有效文档 联系方式可以从其他有效归属的文档独立选用。
-- 基础资料、教育摘要、最近任职和主求职意向整组取自主简历。切换主简历时同时更新这些值 缺失项留空。
-- 主求职意向取该简历中 is_primary=1 的有效记录 无主意向时相关字段留空。
-- 来源明细变化、解绑或撤回时 应用同步更新受影响的值及来源 ID。求职状态和最近活跃时间各自维护。
CREATE TABLE talent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '人才主键 简历归属和画像使用此 ID',
  tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户或数据范围 ID 首期固定为 0',
  -- 主简历与独立采用的联系方式来源 用于追溯与同步。
  resume_primary_id BIGINT NULL COMMENT '当前采用的主简历 resume.id 未选定时为空',
  resume_contact_phone_id BIGINT NULL COMMENT '主手机号所依据的 resume_contact.id',
  resume_contact_email_id BIGINT NULL COMMENT '主邮箱所依据的 resume_contact.id',
  resume_contact_wechat_id BIGINT NULL COMMENT '主微信号所依据的 resume_contact.id',
  -- 当前事实值按资料分组 字段名和类型沿用对应的简历明细。
  name VARCHAR(128) NULL COMMENT '当前采用的姓名 取自主简历的 resume_basic.name',
  gender_code TINYINT UNSIGNED NULL COMMENT '性别 1 男 2 女 3 其他 NULL 未披露',
  birth_year SMALLINT UNSIGNED NULL COMMENT '已知的出生年份',
  birth_month TINYINT UNSIGNED NULL COMMENT '已知的出生月份 未披露时为空',
  current_location VARCHAR(128) NULL COMMENT '当前确认的所在地',
  -- 按联系方式类型展开 resume_contact.value_cipher。
  phone_cipher VARBINARY(2048) NULL COMMENT '当前采用的规范化主手机号密文',
  email_cipher VARBINARY(2048) NULL COMMENT '当前采用的规范化主邮箱密文',
  wechat_cipher VARBINARY(2048) NULL COMMENT '当前采用的规范化主微信号密文',
  graduated_school_id BIGINT NULL COMMENT '毕业院校 kb_school.id 取自所采用教育经历',
  graduated_school_name VARCHAR(192) NULL COMMENT '所采用教育经历中的院校名称',
  highest_degree_name VARCHAR(80) NULL COMMENT '采用的最高已完成学历或学位名称',
  highest_education_level TINYINT UNSIGNED NULL COMMENT '最高学历层次 1 高中及以下 2 大专 3 本科 4 硕士 5 博士 6 其他',
  work_start_year SMALLINT UNSIGNED NULL COMMENT '首次参加工作年份 可用于估算工作年限',
  latest_company_id BIGINT NULL COMMENT '最近任职的 kb_company.id 取自所采用工作经历',
  latest_company_name VARCHAR(192) NULL COMMENT '所采用工作经历中的公司名称',
  latest_position_title VARCHAR(192) NULL COMMENT '最近任职职位',
  latest_job_start_date DATE NULL COMMENT '最近任职开始日期 与简历工作经历使用同一存储规则',
  latest_job_start_precision TINYINT UNSIGNED NULL COMMENT '开始日期精度 1 年 2 月 3 日',
  latest_job_end_date DATE NULL COMMENT '最近任职结束日期 至今为空',
  latest_job_end_precision TINYINT UNSIGNED NULL COMMENT '结束日期精度 1 年 2 月 3 日',
  latest_job_is_ongoing TINYINT UNSIGNED NULL COMMENT '最近任职是否至今 0 已结束 1 至今 NULL 未披露',
  expected_title VARCHAR(192) NULL COMMENT '主意向的期望职位',
  expected_city VARCHAR(128) NULL COMMENT '主意向的期望城市',
  salary_text VARCHAR(128) NULL COMMENT '主意向的薪资描述 例如面议',
  salary_min DECIMAL(12,2) NULL COMMENT '主意向的期望薪资下限',
  salary_max DECIMAL(12,2) NULL COMMENT '主意向的期望薪资上限',
  salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '期望薪资与当前月薪共用的币种代码',
  salary_period TINYINT UNSIGNED NULL COMMENT '主意向的计薪周期 1 按月 2 按年 3 按日 4 按小时 NULL 未知',
  current_salary_monthly DECIMAL(12,2) NULL COMMENT '当前月薪 需有明确来源且币种与 salary_currency 一致',
  notice_period_days SMALLINT UNSIGNED NULL COMMENT '主意向的到岗所需天数 0 表示随时',
  job_search_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '人才当前求职意向 0 未知 1 求职中 2 在看机会 3 暂不考虑',
  job_search_status_source TINYINT UNSIGNED NULL COMMENT '求职状态来源 1 候选人表达 2 人工确认 3 系统推断',
  job_search_status_at DATETIME(3) NULL COMMENT '求职状态最近确认或推断时间 UTC+08:00',
  last_active_at DATETIME(3) NULL COMMENT '最近一次确认的人才活动时间 UTC+08:00 用于查询及计算展示活跃度',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '档案状态 1 正常 2 停用 3 已归档 4 已合并',
  merged_into_talent_id BIGINT NULL COMMENT 'state=4 时指向同一数据范围内保留的 talent.id',
  contact_consent_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '联系授权 0 未知 1 已同意 2 已撤回',
  contact_consent_at DATETIME(3) NULL COMMENT '授权或撤回时间 UTC+08:00',
  do_not_contact TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '禁止联系 0 否 1 是',
  retention_until DATE NULL COMMENT '数据保留截止日期 到期由任务归档或清理',
  version INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本号 每次更新加 1',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示误建档案已移除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_talent_tenant_state (tenant_id, is_deleted, state, id),
  KEY idx_talent_merged (merged_into_talent_id),
  KEY idx_talent_name (is_deleted, state, name, id),
  KEY idx_talent_location (is_deleted, state, current_location, id),
  KEY idx_talent_expected_city_title (is_deleted, state, expected_city, expected_title, id),
  KEY idx_talent_active (is_deleted, state, last_active_at, id),
  KEY idx_talent_job_search (is_deleted, state, job_search_status, last_active_at, id),
  KEY idx_talent_work_start (is_deleted, state, work_start_year, id),
  KEY idx_talent_graduated_school (tenant_id, is_deleted, state, graduated_school_id, id),
  KEY idx_talent_latest_company (tenant_id, is_deleted, state, latest_company_id, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才检索宽表 保存当前汇总事实及来源明细';

-- 一份简历最多有一条未删除的归属。没有未删除记录时 简历未归属。
-- 解绑或撤权时逻辑删除当前记录 保留当初的绑定依据。改绑时在同一事务内关闭旧关联并插入新关联。
-- 应用在写入事务内锁定待绑定的简历文档并复查当前归属。同一关联的重复请求返回已有记录。
-- 绑定时间和操作人由 created_at、created_by 记录。自动绑定的规则版本保存在 bind_reason 中。
CREATE TABLE talent_resume (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '归属记录主键',
  talent_id BIGINT NOT NULL COMMENT '本次绑定的 talent.id',
  resume_id BIGINT NOT NULL COMMENT '关联 resume.id',
  bind_method TINYINT UNSIGNED NOT NULL COMMENT '绑定方式 1 人工 2 自动',
  bind_reason JSON NOT NULL COMMENT '绑定理由、证据引用及适用的规则版本 联系值使用脱敏内容',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '绑定操作人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '绑定时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '最近更新操作人或系统账号 解绑或撤权时更新',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 当前关联 解绑或撤权后取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_resume_current (resume_id, is_deleted),
  KEY idx_talent_resume_owner (talent_id, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才与简历的绑定关系及依据';

-- 一行记录某个人才从一条简历明细取得的一种指纹。同一摘要允许来自多个来源 也允许命中不同人才。
-- 应用按相同证据合并计分。例如同一邮箱明细可保存 EXACT 和 CASEFOLD 两个指纹 匹配时只计一条邮箱证据。
-- 应用校验线索类型、指纹变体与来源表的对应关系。联系方式从 resume_contact 读取 不填时间区间。
-- 学校、公司、项目分别从 resume_education、resume_work_experience、resume_project_experience 读取。
-- 经历线索至少填写一个已知端点 年月须有效 可比较的开始时间不得晚于结束时间。
-- 三种经历由名称和时间共同匹配。按名称摘要找候选行后 比较起止区间 只有可比较且重叠的行才算命中。
-- 身份匹配按年月比较。年精度的来源日期投影为 YYYY00 月或日精度投影为 YYYYMM。
-- YYYY00 在开始端按 YYYY01 比较 在结束端按 YYYY12 比较。
-- 至今的结束端留空 比较时取该条线索 observed_at 所在月份。未知的时间端点保留 NULL。
CREATE TABLE talent_identity (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '身份线索记录主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent.id 只写入归属已确认的人才线索',
  key_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '手机号 PHONE 邮箱 EMAIL 微信号 WECHAT 学校 SCHOOL_NAME 公司 COMPANY_NAME 项目 PROJECT_NAME',
  key_variant VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '手机号 E164 邮箱 EXACT 或 CASEFOLD 微信号 EXACT 名称 TEXT_EXACT',
  strength TINYINT UNSIGNED NOT NULL DEFAULT 2 COMMENT '线索强度 1 强（手机、邮箱、微信） 2 中（项目名加时间） 3 弱（学校、公司名加时间）',
  key_version SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '指纹生成规则版本 包含标准化和 HMAC 配置',
  key_hash BINARY(32) NOT NULL COMMENT 'HMAC-SHA256 二进制摘要 经历类型的摘要只包含规范化名称 时间分列保存',
  period_start INT UNSIGNED NULL COMMENT '经历开始年月 YYYYMM 仅有年份用 YYYY00 年份未知为空',
  period_end INT UNSIGNED NULL COMMENT '经历结束年月 YYYYMM 仅有年份用 YYYY00 至今或年份未知为空',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '经历状态 0 已结束 1 至今 NULL 未说明或不适用',
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证据明细的实际表名',
  source_record_id BIGINT NOT NULL COMMENT 'source_type 对应表的主键 ID',
  source_resume_id BIGINT NOT NULL COMMENT '证据明细所属的 resume.id 用于按简历失效线索',
  verification_state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '线索核验状态 1 来源记录 2 人工核对 3 本人或可信渠道已核验',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '线索状态 1 有效 2 已替代 3 已撤回',
  observed_at DATETIME(3) NOT NULL COMMENT '来源实际观察时间 UTC+08:00 重建指纹时沿用原证据时间',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示误建线索已移除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_identity_evidence
    (talent_id, key_type, key_variant, key_version, key_hash, source_type, source_record_id, is_deleted),
  KEY idx_talent_identity_lookup
    (key_type, key_variant, key_version, key_hash, is_deleted, state, talent_id),
  KEY idx_talent_identity_talent (talent_id, is_deleted, state),
  KEY idx_talent_identity_resume (source_resume_id, is_deleted, state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='已归属人才的可检索身份指纹和明细来源';

-- 人工确认时在同一事务内复查有效归属、更新候选状态并写入绑定关系。
CREATE TABLE talent_match_candidate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '待归属的 resume.id',
  talent_id BIGINT NOT NULL COMMENT '疑似同一人的 talent.id',
  score DECIMAL(5,2) NOT NULL COMMENT '匹配得分',
  matched_evidence JSON NOT NULL COMMENT '命中的线索类型、变体与来源引用 联系值使用脱敏内容',
  rule_version VARCHAR(32) NOT NULL COMMENT '匹配规则版本',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 待审 2 已确认并绑定 3 已拒绝 4 已过期',
  reviewed_by VARCHAR(64) NULL COMMENT '复核人',
  reviewed_at DATETIME(3) NULL COMMENT '复核时间 UTC+08:00',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_match_pair (resume_id, talent_id, is_deleted),
  KEY idx_talent_match_review (status, is_deleted, score, id),
  KEY idx_talent_match_talent (talent_id, is_deleted, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历与人才的疑似匹配待审队列';

-- 每人一条当前画像主记录。应用在同一事务内发布画像明细、证据、实际采用的主简历和主表状态。
-- 主简历切换或有效输入变化时重新生成。发布前复查主简历、有效归属及采纳证据内容 旧结果不得覆盖新输入。
-- 受来源变化影响的画像先撤下或转待生成 没有有效主简历时撤下画像。
CREATE TABLE talent_profile (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent.id 每个人才对应一条画像主记录',
  resume_primary_id BIGINT NULL COMMENT '本次画像生成实际采用的主简历 resume.id 首次生成前为空',
  profile_version INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '画像版本 每次成功发布加 1',
  input_digest BINARY(32) NULL COMMENT '已发布画像所依据输入的规范化摘要 用于判断是否过期',
  generator_version VARCHAR(64) NULL COMMENT '已发布画像使用的规则、词典与模型版本',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '画像状态 1 待生成 2 可用 3 已撤下 4 生成失败 5 生成中',
  generated_at DATETIME(3) NULL COMMENT '最近一次成功生成时间 UTC+08:00 首次生成前为空',
  failure_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '最近一次失败原因编码',
  failure_reason VARCHAR(500) NULL COMMENT '最近一次失败说明',
  summary_text TEXT NULL COMMENT '画像摘要 由模型生成 可通过 talent_profile_evidence 追溯',
  seniority_level TINYINT UNSIGNED NULL COMMENT '资历层级 1 初级 2 中级 3 高级 4 专家 5 管理',
  total_work_years DECIMAL(4,1) NULL COMMENT '总工作年限 由有效任职区间合并计算',
  management_years DECIMAL(4,1) NULL COMMENT '管理经验年限',
  avg_tenure_months DECIMAL(5,1) NULL COMMENT '平均单段任职月数',
  job_change_count SMALLINT UNSIGNED NULL COMMENT '换工作次数',
  embedding_ref VARCHAR(128) NULL COMMENT '向量库中该画像向量的引用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示误建画像已移除 取该行 ID 撤下用 state=3',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_profile_talent (talent_id),
  KEY idx_talent_profile_state (is_deleted, state, talent_id),
  KEY idx_talent_profile_filter (is_deleted, state, total_work_years, seniority_level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才当前画像主表';

-- 同一人才的同一项能力由应用规范化并汇总。技能标签从本表生成 历史证据仅支持曾经使用。
-- 当前熟练度由主简历的有效证据给出 仅有补充证据时保留未知。
-- capability_type 1、2、3 指向 kb_skill 分别核对 SKILL、TOOL、METHOD 类型 4 指向 kb_language。
CREATE TABLE talent_profile_capability (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像能力主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent_profile.talent_id',
  capability_type TINYINT UNSIGNED NOT NULL COMMENT '能力类型 1 专业技能 2 工具 3 方法 4 语言',
  capability_name VARCHAR(192) NOT NULL COMMENT '规整后的能力名称',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '由能力类型定位词典后匹配的 concept_code 未匹配时为空',
  proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '熟练度 0 未知 1 了解 2 掌握 3 熟练 4 精通 5 专家',
  proficiency_text VARCHAR(64) NULL COMMENT '有明确来源的等级或分数 例如 B2',
  is_historical TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1 表示仅有历史证据 展示时标明历史',
  years_of_experience DECIMAL(4,1) NULL COMMENT '使用年限 由有效证据区间推算',
  last_used_on DATE NULL COMMENT '最近使用日期 精度到月时取月初',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_talent_profile_capability_owner (talent_id, is_deleted, capability_type, id),
  KEY idx_talent_profile_capability_concept (capability_type, concept_code, is_deleted, talent_id),
  KEY idx_talent_profile_capability_name (capability_type, capability_name, is_deleted, talent_id),
  KEY idx_talent_profile_capability_recent (capability_type, concept_code, is_deleted, is_historical, last_used_on)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像能力明细';

CREATE TABLE talent_profile_qualification (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像资质主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent_profile.talent_id',
  qualification_type TINYINT UNSIGNED NOT NULL COMMENT '资质类型 1 职业资格 2 专业认证 3 其他证书 4 奖励',
  certificate_id BIGINT NULL COMMENT '已归一的 kb_certificate.id 奖励或未确认的证书为空',
  qualification_name VARCHAR(192) NOT NULL COMMENT '规整后的资质或奖励名称',
  issuer_name VARCHAR(192) NULL COMMENT '颁发机构或授予单位',
  issued_on DATE NULL COMMENT '取得证书或获奖日期 日期不完整时留空',
  valid_from DATE NULL COMMENT '适用的有效期起始日期',
  valid_until DATE NULL COMMENT '适用的有效期截止日期',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_talent_profile_qualification_owner (talent_id, is_deleted, qualification_type, id),
  KEY idx_talent_profile_qualification_name (qualification_type, qualification_name, is_deleted, valid_until, talent_id),
  KEY idx_talent_profile_qualification_cert (certificate_id, is_deleted, valid_until, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像资质与荣誉明细';

-- 按 tag_type 定位词典。2、3 用 kb_position 4、5 用 kb_industry 6 用 kb_function。
-- 类型 7 用 kb_skill 的 EXPERIENCE 子类。兴趣爱好类型 1 保留名称 概念编码为空。
CREATE TABLE talent_profile_tag (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像标签主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent_profile.talent_id',
  tag_type TINYINT UNSIGNED NOT NULL COMMENT '标签类型 1 兴趣爱好 2 职业名称 3 职位类型 4 工作或项目经历涉及的行业 5 任职公司的所属行业 6 职能 7 经验标签',
  tag_name VARCHAR(192) NOT NULL COMMENT '显示名称',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '已匹配的标准概念编码 层级从对应词典读取',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_talent_profile_tag_owner (talent_id, is_deleted, tag_type, id),
  KEY idx_talent_profile_tag_concept (tag_type, concept_code, is_deleted, talent_id),
  KEY idx_talent_profile_tag_name (tag_type, tag_name, is_deleted, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像兴趣与职业标签';

CREATE TABLE talent_profile_finding (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像分析条目主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent_profile.talent_id',
  finding_type TINYINT UNSIGNED NOT NULL COMMENT '分析类型 1 亮点 2 待核实项或风险提示',
  finding_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '分析原因编码 例如 WORK_PERIOD_CONFLICT',
  severity TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '重要程度 1 提示 2 关注 3 严重；亮点固定为 1',
  review_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '处理状态 0 未处理 1 已核实 2 已忽略',
  reviewed_by VARCHAR(64) NULL COMMENT '处理人',
  reviewed_at DATETIME(3) NULL COMMENT '处理时间 UTC+08:00',
  title VARCHAR(192) NOT NULL COMMENT '展示标题',
  finding_text TEXT NOT NULL COMMENT '可追溯原始证据的说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_talent_profile_finding_owner (talent_id, is_deleted, finding_type, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像亮点与待核实项';

-- 每行是一项已采纳的补充事实 独立于画像生成。待核实线索与未采纳结果留在原简历或复核流程。
-- 其他简历只补充可核实的资质与荣誉、历史能力、历史教育、历史任职和历史项目。有冲突时转人工核对。
-- 规则采纳仅用于已核实且无冲突的资质与荣誉。历史能力和历史经历由人工采纳 展示时标明历史。
-- 历史补充可提供履历证据 当前事实和主求职意向由主简历决定。过期或有效期未知的资质不满足有效资质筛选。
-- 同一事实可由多份原件支持。应用生成一条画像明细 并保留各自的证据引用。
-- 生成画像时校验采纳记录、有效归属和证据摘要。内容实质变更、解绑或来源撤回时撤销受影响的采纳并重建画像。
-- 撤销时在同一事务内写入撤销信息和删除令牌。
CREATE TABLE talent_profile_supplement (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '补充事实采纳记录主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent.id 画像重建时继续引用该采纳记录',
  supplement_type TINYINT UNSIGNED NOT NULL COMMENT '补充类型 1 资质与荣誉 2 历史能力 3 历史教育 4 历史任职 5 历史项目',
  fact_key VARCHAR(192) COLLATE utf8mb4_bin NOT NULL COMMENT '同条明细中所采纳事实的稳定标识 例如技能概念编码',
  fact_label VARCHAR(192) NOT NULL COMMENT '当时采纳的事实名称或摘要',
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '该事实所依据的简历明细实际表名',
  source_record_id BIGINT NOT NULL COMMENT 'source_type 所指明细表的主键 ID',
  source_resume_id BIGINT NOT NULL COMMENT '证据明细所属的 resume.id',
  source_content_hash BINARY(32) NOT NULL COMMENT '采纳时该事实相关证据字段的规范化内容摘要',
  adoption_method TINYINT UNSIGNED NOT NULL COMMENT '采纳方式 1 人工采纳 2 规则采纳',
  adopted_by VARCHAR(64) NOT NULL COMMENT '作出采纳决定的操作人或系统账号',
  adopted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '采纳时间 UTC+08:00',
  adoption_reason VARCHAR(500) NOT NULL COMMENT '采纳理由 人工填写或由应用记录规则依据',
  revoked_at DATETIME(3) NULL COMMENT '撤销时间 UTC+08:00',
  revoked_by VARCHAR(64) NULL COMMENT '撤销操作人或系统账号',
  revoke_reason VARCHAR(500) NULL COMMENT '撤销原因 如来源撤回、内容变更、人工撤销',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '最近更新操作人或系统账号 撤销时记录实际操作人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 已采纳 撤销后取该行 ID 保留原采纳记录',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_profile_supplement_fact
    (talent_id, supplement_type, source_type, source_record_id, fact_key, is_deleted),
  KEY idx_talent_profile_supplement_owner (talent_id, is_deleted, supplement_type, id),
  KEY idx_talent_profile_supplement_source (source_resume_id, is_deleted, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='其他简历补充事实的持久采纳记录';

-- 应用使用固定表名映射回查 校验画像明细归属及证据所在简历与该人才的有效关联。
-- 主简历证据的来源须等于画像的 resume_primary_id 且补充采纳 ID 为空。
-- 补充证据须指向有效采纳记录 且采纳记录的归属、明细和内容摘要一致。来源升为主简历时按主简历证据发布。
CREATE TABLE talent_profile_evidence (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像证据关系主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent_profile.talent_id 和画像明细中的人才一致',
  item_type VARCHAR(40) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证据目标表 talent_profile、talent_profile_capability、talent_profile_qualification、talent_profile_tag 或 talent_profile_finding',
  item_id BIGINT NOT NULL COMMENT '画像摘要使用 talent_profile.talent_id 其他画像明细使用对应表的 id',
  evidence_origin TINYINT UNSIGNED NOT NULL COMMENT '证据类别 1 主简历证据 2 其他简历的补充证据',
  supplement_id BIGINT NULL COMMENT '补充证据关联 talent_profile_supplement.id 主简历证据为空',
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证据所在的简历明细实际表名',
  source_record_id BIGINT NOT NULL COMMENT 'source_type 对应简历明细表的主键 ID',
  source_resume_id BIGINT NOT NULL COMMENT '证据明细所属的 resume.id 用于按简历撤回证据',
  evidence_snippet VARCHAR(500) NULL COMMENT '支持画像条目的原文片段 联系值与敏感信息须脱敏',
  confidence DECIMAL(4,3) NULL COMMENT '该证据支持画像条目的置信度 取值 0 到 1',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_profile_evidence_item (item_type, item_id, source_type, source_record_id, is_deleted),
  KEY idx_talent_profile_evidence_owner (talent_id, is_deleted, item_type, item_id),
  KEY idx_talent_profile_evidence_supplement (supplement_id, is_deleted),
  KEY idx_talent_profile_evidence_source (source_resume_id, is_deleted, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像明细与原始简历证据的关联';

-- 岗位域建表脚本 适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 在同一新库按文件编号执行建表脚本。审计时间和应用连接统一使用 UTC+08:00。
-- 应用在事务内校验来源、解析任务、画像和要求的岗位归属及有效状态。


-- 同一来源岗位跨修订共用 job.id。多岗位输入拆成稳定单元后分别接入。
CREATE TABLE job (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '职位主键',
  tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户或数据范围 ID 首期固定为 0',
  source_system VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '接入连接标识 区分来源系统及其账号 本地录入使用 LOCAL',
  source_job_key VARCHAR(256) COLLATE utf8mb4_bin NOT NULL COMMENT '来源中的稳定职位 ID 批量文件使用稳定岗位单元键 本地创建使用内部 UUID',
  latest_source_id BIGINT NULL COMMENT '最近接受为当前输入的 job_source.id 乱序或待核对输入仅留存',
  current_profile_version INT UNSIGNED NULL COMMENT '当前已确认的 job_profile.profile_version 首次确认前为空',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 草稿 2 招聘中 3 暂停 4 已关闭 5 已满员',
  version INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '岗位行乐观锁 接受新输入、切换画像或修改招聘状态时递增',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_source_identity (tenant_id, source_system, source_job_key),
  KEY idx_job_status (tenant_id, is_deleted, status, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位及当前生效画像指针';

-- 同一来源版本重放先比对摘要。一致时复用回执 不一致时报告冲突。原文在接入时冻结。
CREATE TABLE job_source (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '来源快照主键',
  job_id BIGINT NOT NULL COMMENT '所属 job.id',
  source_version VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源不透明版本 缺省时由接入端使用内容摘要',
  source_sequence BIGINT UNSIGNED NULL COMMENT '上游提供的单调序号 无可靠顺序时为空',
  ingest_method TINYINT UNSIGNED NOT NULL COMMENT '1 手工录入 2 上传文件 3 按外部 ID 拉取 4 API 推送 5 批量导入',
  source_url VARCHAR(1024) NULL COMMENT '无访问凭据的来源链接',
  source_locator JSON NULL COMMENT '用于回查的来源定位 如原件 ID、工作表和行号',
  source_updated_at DATETIME(3) NULL COMMENT '上游记录的修订时间 UTC+08:00',
  received_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '本系统取得该版内容的时间 UTC+08:00',
  jd_text MEDIUMTEXT NULL COMMENT '接入的 JD 原文',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '本系统可重读的不可变岗位文件 ID',
  file_name VARCHAR(256) NULL COMMENT '原始文件名称',
  structured_content JSON NULL COMMENT '冻结的单岗位结构化原文',
  sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '文本 UTF-8 字节、文件字节或规范化 JSON 的 SHA-256 小写十六进制',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_source_version (job_id, source_version),
  KEY idx_job_source_sequence (job_id, is_deleted, source_sequence)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位接入原文 一版一行';

-- 每次重试或重新解析创建一条尝试。工作节点完成时 需持有该任务的有效租约。
CREATE TABLE job_parse_task (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '解析任务主键',
  job_source_id BIGINT NOT NULL COMMENT '输入的 job_source.id',
  attempt_no SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '同一输入的解析尝试序号 从 1 开始',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 待执行 2 执行中 3 成功 4 失败 5 已取消',
  parser_version VARCHAR(64) NOT NULL COMMENT '解析器或抽取规则版本',
  model_version VARCHAR(64) NULL COMMENT '本次使用的模型版本',
  locked_by VARCHAR(64) NULL COMMENT '持有租约的工作节点',
  lease_expire_at DATETIME(3) NULL COMMENT '租约到期时间 UTC+08:00',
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
  UNIQUE KEY uk_job_parse_attempt (job_source_id, attempt_no),
  KEY idx_job_parse_pick (status, is_deleted, lease_expire_at, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位解析任务';

CREATE TABLE job_parse_snapshot (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '解析结果主键',
  parse_task_id BIGINT NOT NULL COMMENT '产出结果的 job_parse_task.id',
  raw_text MEDIUMTEXT NULL COMMENT '从输入提取出的 JD 文本',
  parsed_json JSON NOT NULL COMMENT '岗位元信息、职责、任职条件、候选规则及其原文定位',
  field_confidence JSON NULL COMMENT '字段路径到置信度的映射',
  quality_status TINYINT UNSIGNED NOT NULL COMMENT '1 通过 2 待复核 3 阻断',
  quality_findings JSON NULL COMMENT '缺失字段、冲突、证据位置和复核原因',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_parse_snapshot_task (parse_task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位解析结果与质量快照';

-- JD 或要求修订在新版本上编辑。确认时锁定岗位 校验来源、基版和质量后切换当前指针。
CREATE TABLE job_profile (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像记录主键',
  job_id BIGINT NOT NULL COMMENT '所属 job.id',
  profile_version INT UNSIGNED NOT NULL COMMENT '该岗位的画像版本 从 1 开始 创建草稿时分配',
  base_profile_version INT UNSIGNED NULL COMMENT '起草时的已确认画像版本 用于发布时检测并发变更',
  parse_snapshot_id BIGINT NOT NULL COMMENT '原始依据 job_parse_snapshot.id 经解析任务追溯到对应岗位的来源版本',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 草稿 2 已确认 3 已驳回',
  title VARCHAR(192) NULL COMMENT '职位名称 待复核草稿可暂缺',
  title_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准职位的 kb_position.concept_code',
  company_id BIGINT NULL COMMENT '已归一的用人单位 kb_company.id 未确认时为空',
  company_name VARCHAR(192) NULL COMMENT '画像采用的用人单位名称',
  work_city VARCHAR(128) NULL COMMENT '工作城市',
  work_city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '工作城市行政区划代码',
  salary_min DECIMAL(12,2) NULL COMMENT '薪资下限',
  salary_max DECIMAL(12,2) NULL COMMENT '薪资上限',
  salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '币种代码',
  salary_period TINYINT UNSIGNED NULL COMMENT '计薪周期 1 按月 2 按年 3 按日 4 按小时',
  education_level_min TINYINT UNSIGNED NULL COMMENT '最低学历层次 使用 resume_education.education_level 的 1 至 5 档',
  work_years_min DECIMAL(4,1) NULL COMMENT '最低工作年限',
  work_years_max DECIMAL(4,1) NULL COMMENT '最高工作年限',
  industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '岗位涉及的 kb_industry.concept_code',
  summary_text TEXT NULL COMMENT '岗位定位及主要职责摘要',
  responsibilities TEXT NULL COMMENT '工作职责与任务',
  work_context JSON NULL COMMENT '工作场景、协作对象、班次、出差和工作方式',
  confirmed_by VARCHAR(64) NULL COMMENT '确认画像与要求的招聘负责人',
  confirmed_at DATETIME(3) NULL COMMENT '确认时间 UTC+08:00',
  review_note VARCHAR(1000) NULL COMMENT '对歧义、质量提示或驳回原因的复核说明',
  valid_until DATETIME(3) NULL COMMENT '画像有效截止时间 UTC+08:00',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_profile_version (job_id, profile_version),
  KEY idx_job_profile_snapshot (parse_snapshot_id, is_deleted),
  KEY idx_job_profile_city_title (work_city_code, title, is_deleted, state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像版本 确认后冻结';

-- 按 requirement_type 定位词典。1、2、3、8 查 kb_skill 分别核对 SKILL、TOOL、METHOD、EXPERIENCE。
-- 4 查 kb_language 6 查 kb_industry 7 查 kb_function 9 查 kb_major.major_code。类型 5 通过 certificate_id 引用 kb_certificate.id。
CREATE TABLE job_requirement (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '所属岗位画像版本 job_profile.id 随该版本确认并冻结',
  requirement_type TINYINT UNSIGNED NOT NULL COMMENT '1 专业技能 2 工具 3 方法 4 语言 5 证书 6 行业 7 职能 8 经验标签 9 专业',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '由要求类型定位词典后匹配的编码 类型 9 引用 kb_major.major_code 证书要求或未匹配时为空',
  certificate_id BIGINT NULL COMMENT '证书要求匹配的 kb_certificate.id 未确认时为空',
  requirement_name VARCHAR(192) NOT NULL COMMENT '要求名称',
  evidence_origin TINYINT UNSIGNED NOT NULL COMMENT '1 JD 明示 2 招聘方补充或确认 3 模型建议',
  evidence_text VARCHAR(1000) NULL COMMENT '支持要求的原文或招聘方补充说明',
  evidence_locator JSON NULL COMMENT '解析输入中支持该项的段落、页码或字段路径',
  is_must_have TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否硬性要求 0 加分项 1 必须',
  min_proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '最低熟练度 0 无门槛 其余编码同画像能力',
  min_years DECIMAL(4,1) NULL COMMENT '最低使用年限',
  weight TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '匹配权重 由应用定义取值范围',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_job_requirement_owner (job_profile_id, is_deleted, requirement_type, id),
  KEY idx_job_requirement_concept (requirement_type, concept_code, is_deleted, job_profile_id),
  KEY idx_job_requirement_certificate (certificate_id, is_deleted, job_profile_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位结构化要求';

-- 推荐域建表脚本 适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 在同一新库按文件编号执行建表脚本。
-- 审计时间和应用连接统一使用东八区（UTC+08:00）。逻辑删除时将 is_deleted 更新为该行 ID。
-- 首期 tenant_id 固定为 0。应用在写入事务中校验职位、人才、匹配结果的归属及数据范围。


-- 每组职位、画像和模型版本保留一条有效结果。排序按招聘中岗位的当前已确认画像版本筛选 并校验人才画像和模型版本。
-- 版本记录用于定位计算依据 完整重算需要对应的历史输入。
-- 推荐结果首次对使用方可见时填写 first_recommended_at 同一结果再次提供时沿用首次时间。
-- 人工评价针对该版本的岗位与人才匹配程度。修订反馈时一并更新结论、说明、评价人和时间。
CREATE TABLE talent_job_match (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '关联 job.id',
  talent_id BIGINT NOT NULL COMMENT '关联 talent.id',
  job_version INT UNSIGNED NOT NULL COMMENT '计算时使用的已确认 job_profile.profile_version 与 job_id 共同定位岗位画像',
  profile_version INT UNSIGNED NOT NULL COMMENT '计算时使用的 talent_profile.profile_version',
  model_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '召回与排序的规则或模型版本',
  score DECIMAL(6,3) NOT NULL COMMENT '综合得分',
  score_detail JSON NULL COMMENT '分项得分 如技能、经验、地点、薪资、学历',
  reason_summary VARCHAR(1000) NULL COMMENT '推荐理由 可引用所用画像证据',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '推荐结果处理状态 1 待查看 2 已查看 3 已采纳 4 已忽略 5 已过期',
  first_recommended_at DATETIME(3) NULL COMMENT '首次正式提供该结果的时间 UTC+08:00 预计算候补为空',
  fit_verdict TINYINT UNSIGNED NULL COMMENT '最近一次人工匹配评价 1 匹配 2 不匹配 3 信息不足 NULL 尚未评价',
  feedback_reason VARCHAR(500) NULL COMMENT '评价依据 如缺少岗位要求的项目经验',
  reviewed_by VARCHAR(64) NULL COMMENT '最近一次评价的操作人',
  reviewed_at DATETIME(3) NULL COMMENT '最近一次评价时间 UTC+08:00',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_job_match (job_id, talent_id, job_version, profile_version, model_version, is_deleted),
  KEY idx_talent_job_match_rank (job_id, is_deleted, job_version, status, score, id),
  KEY idx_talent_job_match_talent (talent_id, is_deleted, status),
  KEY idx_talent_job_match_recommended (first_recommended_at, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位与人才的推荐匹配结果';

-- 知识库建表脚本 适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 知识库保存标准概念和实体。职位、技能和证书以 industry_json 关联行业词典。
-- 应用校验概念层级、行业编码存在与别名归属。逻辑删除时将 is_deleted 更新为该行 ID。


-- 同一词典内编码永久唯一，停用或删除后仍可供历史业务引用。
CREATE TABLE kb_skill (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  skill_kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '技能子类 SKILL、TOOL、METHOD 或 EXPERIENCE',
  industry_json JSON NULL COMMENT '适用行业的 kb_industry.concept_code 数组 为空表示通用',
  position_json JSON NULL COMMENT '适用职位的 kb_position.concept_code 数组 为空表示通用',
  function_json JSON NULL COMMENT '适用职能的 kb_function.concept_code 数组 为空表示通用',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_skill_code (concept_code),
  KEY idx_kb_skill_name (concept_name, is_deleted),
  KEY idx_kb_skill_parent (parent_code, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='技能知识库';

CREATE TABLE kb_language (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  language_kind VARCHAR(32) NULL COMMENT '语种或方言类别 如语种、方言区、地方方言',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_language_code (concept_code),
  KEY idx_kb_language_name (concept_name, is_deleted),
  KEY idx_kb_language_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_language_concept_code
    CHECK (REGEXP_LIKE(CONCAT(concept_code, '-'), '^(lang-[a-z]{2,3}|([a-z0-9]+-){0,2}[0-9]+)-$', 'c'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='语言知识库';

CREATE TABLE kb_position (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '标准职位编码 ZW 加六位数字',
  source TINYINT UNSIGNED NULL COMMENT '招聘渠道编号 10 至 99 NULL 表示非招聘渠道或未知
    10-BOSS 直聘 | 11-58 同城 | 12-智联招聘 | 13-鱼泡直聘
    14-拉勾网 | 15-猎聘 | 16-前程无忧 | 17-赶集网
    18-Job Radar | 19-JobResearchHub | 20-中华英才网 | 21-中智招聘网
    22-DAIJOB | 23-店长直聘 | 24-597 直聘 | 25-中国公共招聘网
    26-国聘 | 27-高校人才网 | 28-汇博招聘 | 29-Indeed
    30-卓博人才网 | 31-兼职猫 | 32-就业在线 | 33-LinkedIn
    34-脉脉 | 35-MYNAVI | 36-南方人才网 | 37-牛客
    38-国家大学生就业服务平台 | 39-齐鲁人才网 | 40-SEEK | 41-实习僧
    42-应届生求职网 | 43-一览英才网 | 44-智通直聘',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  industry_json JSON NOT NULL COMMENT '适用行业的 kb_industry.concept_code 非空数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级职位编码 引用本表 concept_code 顶级为空',
  standard_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '归一到的标准职位编码 引用本表 concept_code 为空表示标准词条或尚未归一',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 职位族 2 具体职位',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_position_code (concept_code),
  KEY idx_kb_position_name (concept_name, is_deleted),
  KEY idx_kb_position_parent (parent_code, is_deleted),
  KEY idx_kb_position_standard (standard_code, is_deleted),
  CONSTRAINT ck_kb_position_code_format CHECK (REGEXP_LIKE(concept_code, '^ZW[0-9]{6}$', 'c')),
  CONSTRAINT ck_kb_position_level CHECK (
    (level_no = 1 AND parent_code IS NULL) OR
    (level_no = 2 AND parent_code IS NOT NULL AND parent_code <> concept_code)
  ),
  CONSTRAINT ck_kb_position_industries CHECK (JSON_TYPE(industry_json) = 'ARRAY' AND JSON_LENGTH(industry_json) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位知识库';

CREATE TABLE kb_industry (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '标准行业编码 HY 加六位数字',
  source TINYINT UNSIGNED NULL COMMENT '唯一可归属的招聘渠道编号 10 至 99 多渠道或未知为空
    10-BOSS 直聘 | 11-58 同城 | 12-智联招聘 | 13-鱼泡直聘
    14-拉勾网 | 15-猎聘 | 16-前程无忧 | 17-赶集网
    18-Job Radar | 19-JobResearchHub | 20-中华英才网 | 21-中智招聘网
    22-DAIJOB | 23-店长直聘 | 24-597 直聘 | 25-中国公共招聘网
    26-国聘 | 27-高校人才网 | 28-汇博招聘 | 29-Indeed
    30-卓博人才网 | 31-兼职猫 | 32-就业在线 | 33-LinkedIn
    34-脉脉 | 35-MYNAVI | 36-南方人才网 | 37-牛客
    38-国家大学生就业服务平台 | 39-齐鲁人才网 | 40-SEEK | 41-实习僧
    42-应届生求职网 | 43-一览英才网 | 44-智通直聘',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 行业门类 2 门类下的行业',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  review_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 待审 1 通过 2 驳回',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_industry_code (concept_code),
  KEY idx_kb_industry_name (concept_name, is_deleted),
  KEY idx_kb_industry_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_industry_code_format CHECK (REGEXP_LIKE(concept_code, '^HY[0-9]{6}$', 'c')),
  CONSTRAINT ck_kb_industry_source CHECK (source BETWEEN 10 AND 99),
  CONSTRAINT ck_kb_industry_level CHECK (
    (level_no = 1 AND parent_code IS NULL) OR
    (level_no = 2 AND parent_code IS NOT NULL AND parent_code <> concept_code)
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='行业知识库';

CREATE TABLE kb_function (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '8 位职能编码 仅允许数字 0-9 和大写字母 A-Z',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  standard_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '归一到的标准职能编码 引用本表 concept_code 为空表示标准词条或尚未归一',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_function_code (concept_code),
  KEY idx_kb_function_name (concept_name, is_deleted),
  KEY idx_kb_function_parent (parent_code, is_deleted),
  KEY idx_kb_function_standard (standard_code, is_deleted),
  CONSTRAINT ck_kb_function_code_format CHECK (
    (CHAR_LENGTH(concept_code) = 8 AND NOT REGEXP_LIKE(concept_code, '[^0-9A-Z]', 'c'))
    AND (parent_code IS NULL OR (CHAR_LENGTH(parent_code) = 8 AND NOT REGEXP_LIKE(parent_code, '[^0-9A-Z]', 'c')))
    AND (standard_code IS NULL OR (CHAR_LENGTH(standard_code) = 8 AND NOT REGEXP_LIKE(standard_code, '[^0-9A-Z]', 'c')))
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职能知识库';

-- 应用校验实体及别名归属。同名实体和别名可以并存 归一时结合企业编码或颁发机构消歧。
CREATE TABLE kb_company (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  company_code CHAR(18) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '企业编码 取统一社会信用代码 不加前缀 在用记录必填',
  company_name VARCHAR(192) NOT NULL COMMENT '公司标准名称 有登记信息时使用登记名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  unified_code CHAR(18) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '中国统一社会信用代码 采用大写形式 与企业编码一致',
  industry_json JSON NULL COMMENT '所属行业的 kb_industry.concept_code 数组 为空表示尚未关联',
  main_business TEXT NULL COMMENT '正式披露的主营业务描述',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '主数据状态 1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_company_code (company_code, is_deleted),
  KEY idx_kb_company_name (company_name, is_deleted, state, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='公司主数据';

CREATE TABLE kb_school (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  school_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '学校标识码 无标识码时使用内部编号',
  school_name VARCHAR(192) NOT NULL COMMENT '院校标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  country_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在国家或地区的两位代码',
  province_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在省级行政区代码 由名单省份分组规范化',
  city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在城市行政区划代码',
  school_category VARCHAR(32) NULL COMMENT '院校类别 如普通高校、成人高校',
  school_level VARCHAR(32) NULL COMMENT '院校办学层次 如本科、专科 来源未披露时为空',
  is_985 TINYINT UNSIGNED NULL COMMENT '是否 985 院校 0 否 1 是 NULL 未知或不适用',
  is_211 TINYINT UNSIGNED NULL COMMENT '是否 211 院校 0 否 1 是 NULL 未知或不适用',
  is_double TINYINT UNSIGNED NULL COMMENT '是否双一流建设高校 0 否 1 是 NULL 未知或不适用',
  qs_rank VARCHAR(16) NULL COMMENT 'QS 世界大学排名原始显示名次 保留并列标记和区间 种子取 2027 版',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_school_code (school_code, is_deleted),
  KEY idx_kb_school_name (school_name, is_deleted, state, id),
  KEY idx_kb_school_filter (province_code, school_level, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校主数据';

CREATE TABLE kb_major (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  major_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '8 位专业编码 仅允许数字 0-9 和大写字母 A-Z',
  major_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  school_json JSON NULL COMMENT '有该专业备案审批记录的院校编码数组 引用 kb_school.school_code 无记录时为空',
  catalog_kind VARCHAR(32) NULL COMMENT '所属教育目录 如本科、研究生学术学位',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_major_code (major_code),
  KEY idx_kb_major_name (major_name, is_deleted),
  KEY idx_kb_major_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_major_code_format CHECK (REGEXP_LIKE(major_code, '^[0-9A-Z]{8}$', 'c'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校专业知识库';

CREATE TABLE kb_certificate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  certificate_name VARCHAR(192) NOT NULL COMMENT '证书标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  certificate_type TINYINT UNSIGNED NOT NULL COMMENT '1 职业资格 2 专业认证 3 其他证书 与画像资质类型对应',
  issuer_name VARCHAR(192) NOT NULL COMMENT '颁发机构标准名称',
  validity_months SMALLINT UNSIGNED NULL COMMENT '标准有效期月数 0 长期有效 NULL 未知或因发证批次而异',
  usage_scope TINYINT UNSIGNED NULL COMMENT '推荐适用范围 1 通用 2 特定行业 NULL 待核',
  industry_json JSON NULL COMMENT '适用行业的 kb_industry.concept_code 数组',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_kb_certificate_name (certificate_name, is_deleted, issuer_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='证书主数据';
