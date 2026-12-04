-- 岗位域建表脚本 适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 在同一新库按文件编号执行建表脚本。审计时间和应用连接统一使用 UTC+08:00。
-- 应用在事务内校验来源、解析任务、画像和要求的岗位归属及有效状态。
-- 连接时选择目标业务库。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 同一来源岗位跨修订共用 job.id。多岗位输入拆成稳定单元后分别接入。
CREATE TABLE job (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '职位主键',
  tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户 ID',
  source_system VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源连接标识',
  source_job_key VARCHAR(256) COLLATE utf8mb4_bin NOT NULL COMMENT '来源岗位键',
  latest_source_id BIGINT NULL COMMENT '当前来源快照 ID',
  current_profile_version INT UNSIGNED NULL COMMENT '当前画像版本',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '招聘状态 1 草稿、2 招聘中、3 暂停、4 已关闭、5 已满员',
  version INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本号',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_source_identity (tenant_id, source_system, source_job_key),
  KEY idx_job_status (tenant_id, is_deleted, status, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位及当前生效画像指针';

-- 同一来源版本重放先比对摘要。一致时复用回执 不一致时报告冲突。原文在接入时冻结。
CREATE TABLE job_source (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '来源快照主键',
  job_id BIGINT NOT NULL COMMENT '岗位 ID',
  source_version VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源版本',
  source_sequence BIGINT UNSIGNED NULL COMMENT '来源序号',
  ingest_method TINYINT UNSIGNED NOT NULL COMMENT '接入方式 1 手工录入、2 上传文件、3 按外部 ID 拉取、4 API 推送、5 批量导入',
  source_url VARCHAR(1024) NULL COMMENT '来源链接',
  source_locator JSON NULL COMMENT '来源定位',
  source_updated_at DATETIME(3) NULL COMMENT '来源更新时间',
  received_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '接收时间',
  jd_text MEDIUMTEXT NULL COMMENT 'JD 原文',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '文件 ID',
  file_name VARCHAR(256) NULL COMMENT '原始文件名称',
  structured_content JSON NULL COMMENT '结构化原文',
  sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'SHA-256 摘要',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_source_version (job_id, source_version),
  KEY idx_job_source_sequence (job_id, is_deleted, source_sequence)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位接入原文 一版一行';

-- 每次重试或重新解析创建一条尝试。工作节点完成时 需持有该任务的有效租约。
CREATE TABLE job_parse_task (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '解析任务主键',
  job_source_id BIGINT NOT NULL COMMENT '岗位来源 ID',
  attempt_no SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '尝试序号',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '任务状态 1 待执行、2 执行中、3 成功、4 失败、5 已取消',
  parser_version VARCHAR(64) NOT NULL COMMENT '解析器或抽取规则版本',
  model_version VARCHAR(64) NULL COMMENT '模型版本',
  locked_by VARCHAR(64) NULL COMMENT '租约持有者',
  lease_expire_at DATETIME(3) NULL COMMENT '租约到期时间',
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
  UNIQUE KEY uk_job_parse_attempt (job_source_id, attempt_no),
  KEY idx_job_parse_pick (status, is_deleted, lease_expire_at, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位解析任务';

CREATE TABLE job_parse_snapshot (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '解析结果主键',
  parse_task_id BIGINT NOT NULL COMMENT '解析任务 ID',
  raw_text MEDIUMTEXT NULL COMMENT '提取的 JD 文本',
  parsed_json JSON NOT NULL COMMENT '解析结果',
  field_confidence JSON NULL COMMENT '字段置信度',
  quality_status TINYINT UNSIGNED NOT NULL COMMENT '质量状态 1 通过、2 待复核、3 阻断',
  quality_findings JSON NULL COMMENT '质量问题',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_parse_snapshot_task (parse_task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位解析结果与质量快照';

-- JD 或要求修订在新版本上编辑。确认时锁定岗位 校验来源、基版和质量后切换当前指针。
CREATE TABLE job_profile (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像记录主键',
  job_id BIGINT NOT NULL COMMENT '岗位 ID',
  profile_version INT UNSIGNED NOT NULL COMMENT '画像版本',
  base_profile_version INT UNSIGNED NULL COMMENT '基准画像版本',
  parse_snapshot_id BIGINT NOT NULL COMMENT '解析快照 ID',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '画像状态 1 草稿、2 已确认、3 已驳回',
  title VARCHAR(192) NULL COMMENT '职位名称',
  title_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准职位编码',
  company_id BIGINT NULL COMMENT '用人单位 ID',
  company_name VARCHAR(192) NULL COMMENT '用人单位名称',
  work_city VARCHAR(128) NULL COMMENT '工作城市',
  work_city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '工作城市行政区划代码',
  salary_min DECIMAL(12,2) NULL COMMENT '薪资下限',
  salary_max DECIMAL(12,2) NULL COMMENT '薪资上限',
  salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '币种代码',
  salary_period TINYINT UNSIGNED NULL COMMENT '计薪周期 1 按月、2 按年、3 按日、4 按小时',
  education_level_min TINYINT UNSIGNED NULL COMMENT '最低学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士',
  work_years_min DECIMAL(4,1) NULL COMMENT '最低工作年限',
  work_years_max DECIMAL(4,1) NULL COMMENT '最高工作年限',
  industry_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准行业编码',
  summary_text TEXT NULL COMMENT '岗位摘要',
  responsibilities TEXT NULL COMMENT '工作职责',
  work_context JSON NULL COMMENT '工作场景',
  confirmed_by VARCHAR(64) NULL COMMENT '确认人',
  confirmed_at DATETIME(3) NULL COMMENT '确认时间',
  review_note VARCHAR(1000) NULL COMMENT '复核说明',
  valid_until DATETIME(3) NULL COMMENT '画像有效截止时间',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_profile_version (job_id, profile_version),
  KEY idx_job_profile_snapshot (parse_snapshot_id, is_deleted),
  KEY idx_job_profile_city_title (work_city_code, title, is_deleted, state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像版本 确认后冻结';

-- 按 requirement_type 定位词典。1、2、3、8 查 kb_skill 分别核对 SKILL、TOOL、METHOD、EXPERIENCE。
-- 4 查 kb_language 6 查 kb_industry 7 查 kb_function 9 查 kb_major.major_code。类型 5 通过 certificate_id 引用 kb_certificate.id。
CREATE TABLE job_requirement (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '岗位画像 ID',
  requirement_type TINYINT UNSIGNED NOT NULL COMMENT '要求类型 1 专业技能、2 工具、3 方法、4 语言、5 证书、6 行业、7 职能、8 经验标签、9 专业',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '标准概念编码',
  certificate_id BIGINT NULL COMMENT '证书 ID',
  requirement_name VARCHAR(192) NOT NULL COMMENT '要求名称',
  evidence_origin TINYINT UNSIGNED NOT NULL COMMENT '证据来源 1 JD 明示、2 招聘方补充或确认、3 模型建议',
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
  KEY idx_job_requirement_owner (job_profile_id, is_deleted, requirement_type, id),
  KEY idx_job_requirement_concept (requirement_type, concept_code, is_deleted, job_profile_id),
  KEY idx_job_requirement_certificate (certificate_id, is_deleted, job_profile_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位结构化要求';
