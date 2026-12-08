-- 人才域表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 审计时间和应用连接统一使用 UTC+08:00。
-- 首期按单一数据范围设计 tenant_id 固定为 0。应用负责数据范围、枚举、状态流转、时间区间和 JSON 结构校验。
-- 应用在事务内校验人才、简历与证据明细的归属和有效状态。
-- 逻辑删除时将 is_deleted 更新为该行 ID。解绑或撤回线索通过 state 表示。
-- 连接时选择目标业务库。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 人才主档保存当前主简历、联系方式来源和独立业务状态。
-- 页面字段直接读取当前有效主简历，联系方式按选定的简历联系方式记录取值。
-- 本域共九张表。原文、已确认基本资料、教育、任职、求职意向和证书归简历域。
CREATE TABLE talent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '人才主键',
  tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户 ID',
  resume_primary_id BIGINT COMMENT '主简历 ID',
  resume_contact_phone_id BIGINT COMMENT '主手机号记录 ID',
  resume_contact_email_id BIGINT COMMENT '主邮箱记录 ID',
  resume_contact_wechat_id BIGINT COMMENT '主微信号记录 ID',
  job_search_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '求职状态 0 未知、1 求职中、2 在看机会、3 暂不考虑',
  job_search_status_source TINYINT UNSIGNED COMMENT '求职状态来源 1 候选人表达、2 人工确认、3 系统推断',
  job_search_status_at DATETIME(3) COMMENT '求职状态确认或推断时间',
  last_active_at DATETIME(3) COMMENT '最近活跃时间',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '档案状态 1 正常、2 停用、3 已归档、4 已合并',
  merged_into_talent_id BIGINT COMMENT '合并目标人才 ID',
  contact_consent_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '联系授权状态 0 未知、1 已同意、2 已撤回',
  contact_consent_at DATETIME(3) COMMENT '联系授权或撤回时间',
  do_not_contact TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '禁止联系 0 否、1 是',
  retention_until DATE COMMENT '数据保留截止日期',
  version INTEGER UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本号',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_talent_active (is_deleted, state, last_active_at, id),
  KEY idx_talent_job_search (is_deleted, state, job_search_status, last_active_at, id),
  KEY idx_talent_merged (merged_into_talent_id),
  KEY idx_talent_tenant_state (tenant_id, is_deleted, state, id)
)ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT='人才主档与业务状态';

CREATE TABLE talent_resume (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '归属记录主键',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  bind_method TINYINT UNSIGNED NOT NULL COMMENT '绑定方式 1 人工、2 自动',
  bind_reason JSON NOT NULL COMMENT '绑定依据',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '绑定人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '绑定时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '关联删除标记 0 当前关联、正整数 已解绑或撤权',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_resume_current (resume_id, is_deleted),
  KEY idx_talent_resume_owner (talent_id, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才与简历的绑定关系及依据';

CREATE TABLE talent_identity (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '身份线索记录主键',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  key_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '线索类型 PHONE 手机号、EMAIL 邮箱、WECHAT 微信号、SCHOOL_NAME 学校、COMPANY_NAME 公司、PROJECT_NAME 项目',
  key_variant VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '指纹变体 E164 手机号、EXACT 邮箱或微信号、CASEFOLD 邮箱、TEXT_EXACT 名称',
  strength TINYINT UNSIGNED NOT NULL DEFAULT 2 COMMENT '线索强度 1 强、2 中、3 弱',
  key_version SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '指纹规则版本',
  key_hash BINARY(32) NOT NULL COMMENT '指纹 HMAC-SHA256 摘要',
  period_start INT UNSIGNED NULL COMMENT '经历开始年月',
  period_end INT UNSIGNED NULL COMMENT '经历结束年月',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '经历状态 0 已结束、1 至今、NULL 未说明或不适用',
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '来源表名',
  source_record_id BIGINT NOT NULL COMMENT '来源记录 ID',
  source_resume_id BIGINT NOT NULL COMMENT '来源简历 ID',
  verification_state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '线索核验状态 1 来源记录、2 人工核对、3 本人或可信渠道已核验',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '线索状态 1 有效、2 已替代、3 已撤回',
  observed_at DATETIME(3) NOT NULL COMMENT '来源观察时间',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_identity_evidence
    (talent_id, key_type, key_variant, key_version, key_hash, source_type, source_record_id, is_deleted),
  KEY idx_talent_identity_lookup
    (key_type, key_variant, key_version, key_hash, is_deleted, state, talent_id),
  KEY idx_talent_identity_talent (talent_id, is_deleted, state),
  KEY idx_talent_identity_resume (source_resume_id, is_deleted, state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='已归属人才的可检索身份指纹和明细来源';

CREATE TABLE talent_match_candidate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  score DECIMAL(5,2) NOT NULL COMMENT '匹配得分',
  matched_evidence JSON NOT NULL COMMENT '匹配证据',
  rule_version VARCHAR(32) NOT NULL COMMENT '匹配规则版本',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '审核状态 1 待审、2 已确认并绑定、3 已拒绝、4 已过期',
  reviewed_by VARCHAR(64) NULL COMMENT '复核人',
  reviewed_at DATETIME(3) NULL COMMENT '复核时间',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_match_pair (resume_id, talent_id, is_deleted),
  KEY idx_talent_match_review (status, is_deleted, score, id),
  KEY idx_talent_match_talent (talent_id, is_deleted, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历与人才的疑似匹配待审队列';

-- 画像主表只提供当前发布版；主简历切换时当前选源可能与上次发布版不同。
-- 工龄以整月计，来源为 MERGED_PERIODS 或 RESUME_ARCHIVE，资料不足时为空。
-- source_manifest 保存来源修订、采纳记录与知识依据，build_meta 保存构建任务与版本。
CREATE TABLE talent_portrait (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像主键',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  published_resume_id BIGINT COMMENT '已发布画像采用的主简历 ID',
  published_resume_revision INTEGER UNSIGNED,
  profile_version INTEGER UNSIGNED NOT NULL DEFAULT 0 COMMENT '画像版本',
  input_digest BINARY(32) COMMENT '画像输入摘要',
  generator_version VARCHAR(64) COMMENT '生成器版本',
  facet_version INTEGER UNSIGNED COMMENT '发布采用的 facet 版本',
  lexicon_version INTEGER UNSIGNED COMMENT '发布采用的词库版本',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '画像状态 1 待生成、2 可用、3 已撤下、4 生成失败、5 生成中、6 待更新',
  generated_at DATETIME(3) COMMENT '最近成功生成时间',
  failure_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin COMMENT '失败原因编码',
  failure_reason VARCHAR(500) COMMENT '失败说明',
  summary_text TEXT COMMENT '画像摘要',
  summary_method VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin,
  seniority_level TINYINT UNSIGNED COMMENT '资历层级 1 初级、2 中级、3 高级、4 专家、5 管理',
  total_work_months INTEGER UNSIGNED,
  total_work_basis VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin,
  management_months INTEGER UNSIGNED,
  avg_tenure_months DECIMAL(5, 1) COMMENT '平均单段任职月数',
  job_change_count SMALLINT UNSIGNED COMMENT '换工作次数',
  assessed_at DATETIME(3) COMMENT '画像评估时点，全部维度共用',
  next_recheck_on DATE,
  source_manifest JSON COMMENT '发布采用的主简历、修订与补充采纳清单',
  build_meta JSON,
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_talent_profile_filter (is_deleted, state, total_work_months, seniority_level),
  KEY idx_talent_profile_state (is_deleted, state, talent_id),
  UNIQUE KEY uk_talent_profile_talent (talent_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT='人才当前画像发布版与规则指标';

-- 规则或模型派生信号按当前画像版本、经历范围、概念、关系去重。
-- method 区分 DIRECT、RULE、LLM、RULE_LLM；publish_status 区分 published、context。
CREATE TABLE talent_portrait_signal (
  id BIGINT NOT NULL AUTO_INCREMENT,
  profile_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin,
  facet_version INTEGER UNSIGNED,
  lexicon_version INTEGER UNSIGNED,
  signal_key BINARY(32) NOT NULL,
  signal_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  scope_type VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  scope_key VARCHAR(192) COLLATE utf8mb4_bin NOT NULL,
  catalog_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin,
  concept_code VARCHAR(64) COLLATE utf8mb4_bin,
  relation_type VARCHAR(40) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  value_code VARCHAR(64) COLLATE utf8mb4_bin,
  value_num DECIMAL(10, 2),
  unit VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin,
  details_json JSON,
  method VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  producer_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  publish_status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '信号发布状态 published 已发布、context 上下文',
  relevance DECIMAL(4, 3),
  confidence DECIMAL(4, 3),
  created_by VARCHAR(64) NOT NULL DEFAULT '9527',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  CONSTRAINT uk_profile_signal_key UNIQUE (profile_id, profile_version, signal_key),
  KEY idx_profile_signal_owner (profile_id, profile_version, signal_type, id),
  KEY idx_profile_signal_recall (catalog_type, concept_code, relation_type, publish_status, profile_id, profile_version),
  KEY idx_profile_signal_facet (facet_code, catalog_type, concept_code, publish_status, profile_id, profile_version)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='画像发布版本的职业信号与计算结果' COLLATE utf8mb4_0900_ai_ci;

-- 亮点、待核实项和风险判定。复核依据为同一结论键及同一证据摘要。
CREATE TABLE talent_portrait_finding (
  id BIGINT NOT NULL AUTO_INCREMENT,
  profile_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin,
  finding_key BINARY(32) NOT NULL,
  evidence_digest BINARY(32),
  method VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  producer_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  verdict VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin
    COMMENT '随结论类型记录风险判定、风险规则键或待核实标记',
  display_order SMALLINT UNSIGNED,
  finding_type TINYINT UNSIGNED NOT NULL,
  finding_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  severity TINYINT UNSIGNED NOT NULL DEFAULT 1,
  review_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '人工复核状态 0 未复核',
  reviewed_by VARCHAR(64),
  reviewed_at DATETIME(3),
  title VARCHAR(192) NOT NULL,
  finding_text TEXT NOT NULL,
  created_by VARCHAR(64) NOT NULL DEFAULT '9527',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  CONSTRAINT uk_profile_finding_key UNIQUE (profile_id, profile_version, finding_key),
  KEY idx_talent_profile_finding_owner (profile_id, profile_version, finding_type, is_deleted, display_order, id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='人才画像亮点与待核实项' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_portrait_supplement (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '补充事实采纳记录主键',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  supplement_type TINYINT UNSIGNED NOT NULL COMMENT '补充类型 1 资质与荣誉、2 历史能力、3 历史教育、4 历史任职、5 历史项目',
  fact_key VARCHAR(192) COLLATE utf8mb4_bin NOT NULL COMMENT '事实标识',
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '来源表名',
  source_record_id BIGINT NOT NULL COMMENT '来源记录 ID',
  source_resume_id BIGINT NOT NULL COMMENT '来源简历 ID',
  source_content_hash BINARY(32) NOT NULL COMMENT '来源内容摘要',
  adoption_method TINYINT UNSIGNED NOT NULL COMMENT '采纳方式 1 人工采纳、2 规则采纳',
  adopted_by VARCHAR(64) NOT NULL COMMENT '采纳人',
  adopted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '采纳时间',
  adoption_reason VARCHAR(500) NOT NULL COMMENT '采纳理由',
  revoked_at DATETIME(3) NULL COMMENT '撤销时间',
  revoked_by VARCHAR(64) NULL COMMENT '撤销人',
  revoke_reason VARCHAR(500) NULL COMMENT '撤销原因',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '采纳删除标记 0 已采纳、正整数 已撤销',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_profile_supplement_fact
    (talent_id, supplement_type, source_type, source_record_id, fact_key, is_deleted),
  KEY idx_talent_profile_supplement_owner (talent_id, is_deleted, supplement_type, id),
  KEY idx_talent_profile_supplement_source (source_resume_id, is_deleted, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='其他简历补充事实的持久采纳记录';

-- 每条证据对应同版本的 metric、signal 或 finding。指标由 target_key 标明。
-- 跨域来源通过简历 ID、修订和明细行或原文位置定位，补充来源带采纳 ID。
CREATE TABLE talent_portrait_evidence (
  id BIGINT NOT NULL AUTO_INCREMENT,
  profile_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  target_kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  target_id BIGINT NOT NULL,
  target_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '',
  evidence_origin TINYINT UNSIGNED NOT NULL,
  supplement_id BIGINT,
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  source_record_id BIGINT NOT NULL,
  source_resume_id BIGINT NOT NULL,
  source_revision INTEGER UNSIGNED NOT NULL,
  source_field VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin,
  parse_snapshot_id BIGINT,
  source_locator VARCHAR(256),
  redacted_snippet VARCHAR(500),
  source_content_hash BINARY(32) NOT NULL,
  evidence_role VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  evidence_key BINARY(32) NOT NULL,
  created_by VARCHAR(64) NOT NULL DEFAULT '9527',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  CONSTRAINT uk_talent_profile_evidence_item UNIQUE (profile_id, profile_version, target_kind, target_id, target_key, evidence_key),
  KEY idx_talent_profile_evidence_owner (profile_id, profile_version, target_kind, target_id, is_deleted),
  KEY idx_talent_profile_evidence_source (source_resume_id, source_revision, is_deleted, profile_id),
  KEY idx_talent_profile_evidence_supplement (supplement_id, is_deleted)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='画像结论与简历修订及原文证据的关联' COLLATE utf8mb4_0900_ai_ci;
