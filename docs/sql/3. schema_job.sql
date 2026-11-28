-- 岗位域建表脚本，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 在同一新库按文件编号执行建表脚本。审计时间和应用连接统一使用 UTC+08:00。
-- 应用在事务内校验来源、解析任务、画像和要求的岗位归属及有效状态。
SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 同一来源岗位跨修订共用 job.id。多岗位输入拆成稳定单元后分别接入。
CREATE TABLE job (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '职位主键',
  tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户或数据范围 ID，首期固定为 0',
  source_system VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '接入连接标识，区分来源系统及其账号，本地录入使用 LOCAL',
  source_job_key VARCHAR(256) COLLATE utf8mb4_bin NOT NULL COMMENT '来源中的稳定职位 ID，批量文件使用稳定岗位单元键，本地创建使用内部 UUID',
  latest_source_id BIGINT NULL COMMENT '最近接受为当前输入的 job_source.id，乱序或待核对输入仅留存',
  current_profile_version INT UNSIGNED NULL COMMENT '当前已确认的 job_profile.profile_version，首次确认前为空',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 草稿，2 招聘中，3 暂停，4 已关闭，5 已满员',
  version INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '岗位行乐观锁，接受新输入、切换画像或修改招聘状态时递增',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_source_identity (tenant_id, source_system, source_job_key),
  KEY idx_job_status (tenant_id, is_deleted, status, id),
  CONSTRAINT ck_job_source_identity CHECK (CHAR_LENGTH(TRIM(source_system)) > 0 AND CHAR_LENGTH(TRIM(source_job_key)) > 0),
  CONSTRAINT ck_job_open_profile CHECK (status <> 2 OR current_profile_version IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位及当前生效画像指针';

-- 同一来源版本重放先比对摘要。一致时复用回执，不一致时报告冲突。原文在接入时冻结。
CREATE TABLE job_source (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '来源快照主键',
  job_id BIGINT NOT NULL COMMENT '所属 job.id',
  source_version VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源不透明版本，缺省时由接入端使用内容摘要',
  source_sequence BIGINT UNSIGNED NULL COMMENT '上游提供的单调序号，无可靠顺序时为空',
  ingest_method TINYINT UNSIGNED NOT NULL COMMENT '1 手工录入，2 上传文件，3 按外部 ID 拉取，4 API 推送，5 批量导入',
  source_url VARCHAR(1024) NULL COMMENT '无访问凭据的来源链接',
  source_locator JSON NULL COMMENT '用于回查的来源定位，如原件 ID、工作表和行号',
  source_updated_at DATETIME(3) NULL COMMENT '上游记录的修订时间 UTC+08:00',
  received_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '本系统取得该版内容的时间 UTC+08:00',
  jd_text MEDIUMTEXT NULL COMMENT '接入的 JD 原文',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '本系统可重读的不可变岗位文件 ID',
  file_name VARCHAR(256) NULL COMMENT '原始文件名称',
  structured_content JSON NULL COMMENT '冻结的单岗位结构化原文',
  sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '文本 UTF-8 字节、文件字节或规范化 JSON 的 SHA-256，小写十六进制',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_source_version (job_id, source_version),
  KEY idx_job_source_sequence (job_id, is_deleted, source_sequence),
  CONSTRAINT ck_job_source_version CHECK (CHAR_LENGTH(TRIM(source_version)) > 0),
  CONSTRAINT ck_job_source_sha256 CHECK (REGEXP_LIKE(sha256, '^[0-9a-f]{64}$', 'c')),
  CONSTRAINT ck_job_source_input CHECK (
    (jd_text IS NOT NULL) + (file_id IS NOT NULL) + (structured_content IS NOT NULL) = 1
    AND (jd_text IS NULL OR CHAR_LENGTH(TRIM(jd_text)) > 0)
    AND (file_id IS NULL OR CHAR_LENGTH(TRIM(file_id)) > 0)
    AND (structured_content IS NULL OR JSON_TYPE(structured_content) = 'OBJECT')
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位接入原文，一版一行';

-- 每次重试或重新解析创建一条尝试。工作节点完成时，需持有该任务的有效租约。
CREATE TABLE job_parse_task (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '解析任务主键',
  job_source_id BIGINT NOT NULL COMMENT '输入的 job_source.id',
  attempt_no SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '同一输入的解析尝试序号，从 1 开始',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 待执行，2 执行中，3 成功，4 失败，5 已取消',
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
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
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
  quality_status TINYINT UNSIGNED NOT NULL COMMENT '1 通过，2 待复核，3 阻断',
  quality_findings JSON NULL COMMENT '缺失字段、冲突、证据位置和复核原因',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_parse_snapshot_task (parse_task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位解析结果与质量快照';

-- JD 或要求修订在新版本上编辑。确认时锁定岗位，校验来源、基版和质量后切换当前指针。
CREATE TABLE job_profile (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像记录主键',
  job_id BIGINT NOT NULL COMMENT '所属 job.id',
  profile_version INT UNSIGNED NOT NULL COMMENT '该岗位的画像版本，从 1 开始，创建草稿时分配',
  base_profile_version INT UNSIGNED NULL COMMENT '起草时的已确认画像版本，用于发布时检测并发变更',
  parse_snapshot_id BIGINT NOT NULL COMMENT '原始依据 job_parse_snapshot.id，经解析任务追溯到对应岗位的来源版本',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 草稿，2 已确认，3 已驳回',
  title VARCHAR(192) NULL COMMENT '职位名称，待复核草稿可暂缺',
  title_concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '标准职位的 kb_position.concept_code',
  company_id BIGINT NULL COMMENT '已归一的用人单位 kb_company.id，未确认时为空',
  company_name VARCHAR(192) NULL COMMENT '画像采用的用人单位名称',
  work_city VARCHAR(128) NULL COMMENT '工作城市',
  work_city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '工作城市行政区划代码',
  salary_min DECIMAL(12,2) NULL COMMENT '薪资下限',
  salary_max DECIMAL(12,2) NULL COMMENT '薪资上限',
  salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '币种代码',
  salary_period TINYINT UNSIGNED NULL COMMENT '计薪周期，1 按月，2 按年，3 按日，4 按小时',
  education_level_min TINYINT UNSIGNED NULL COMMENT '最低学历层次，使用 resume_education.education_level 的 1 至 5 档',
  work_years_min DECIMAL(4,1) NULL COMMENT '最低工作年限',
  work_years_max DECIMAL(4,1) NULL COMMENT '最高工作年限',
  industry_concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '岗位涉及的 kb_industry.concept_code',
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
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_profile_version (job_id, profile_version),
  KEY idx_job_profile_snapshot (parse_snapshot_id, is_deleted),
  KEY idx_job_profile_city_title (work_city_code, title, is_deleted, state),
  CONSTRAINT ck_job_profile_version CHECK (profile_version > 0),
  CONSTRAINT ck_job_profile_confirmed CHECK (
    state <> 2 OR (title IS NOT NULL AND CHAR_LENGTH(TRIM(title)) > 0 AND confirmed_by IS NOT NULL AND confirmed_at IS NOT NULL)
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位画像版本，确认后冻结';

-- 按 requirement_type 定位词典。1、2、3、8 查 kb_skill，分别核对 SKILL、TOOL、METHOD、EXPERIENCE。
-- 4 查 kb_language，6 查 kb_industry，7 查 kb_function，9 查 kb_major。类型 5 通过 certificate_id 引用 kb_certificate.id。
CREATE TABLE job_requirement (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_profile_id BIGINT NOT NULL COMMENT '所属岗位画像版本 job_profile.id，随该版本确认并冻结',
  requirement_type TINYINT UNSIGNED NOT NULL COMMENT '1 专业技能，2 工具，3 方法，4 语言，5 证书，6 行业，7 职能，8 经验标签，9 专业',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '由要求类型定位词典后匹配的 concept_code，证书要求或未匹配时为空',
  certificate_id BIGINT NULL COMMENT '证书要求匹配的 kb_certificate.id，未确认时为空',
  requirement_name VARCHAR(192) NOT NULL COMMENT '要求名称',
  evidence_origin TINYINT UNSIGNED NOT NULL COMMENT '1 JD 明示，2 招聘方补充或确认，3 模型建议',
  evidence_text VARCHAR(1000) NULL COMMENT '支持要求的原文或招聘方补充说明',
  evidence_locator JSON NULL COMMENT '解析输入中支持该项的段落、页码或字段路径',
  is_must_have TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否硬性要求，0 加分项，1 必须',
  min_proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '最低熟练度，0 无门槛，其余编码同画像能力',
  min_years DECIMAL(4,1) NULL COMMENT '最低使用年限',
  weight TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '匹配权重，由应用定义取值范围',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_job_requirement_owner (job_profile_id, is_deleted, requirement_type, id),
  KEY idx_job_requirement_concept (requirement_type, concept_code, is_deleted, job_profile_id),
  KEY idx_job_requirement_certificate (certificate_id, is_deleted, job_profile_id),
  CONSTRAINT ck_job_requirement_evidence CHECK (evidence_origin IN (1, 2, 3) AND (evidence_origin <> 3 OR is_must_have = 0)),
  CONSTRAINT ck_job_requirement_reference CHECK (
    (requirement_type = 5 AND concept_code IS NULL)
    OR (requirement_type <> 5 AND certificate_id IS NULL)
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位结构化要求';
