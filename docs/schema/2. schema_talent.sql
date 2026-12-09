-- 人才域表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 审计时间和应用连接统一使用 UTC+08:00。
-- 首期按单一数据范围设计 tenant_id 固定为 0。应用负责数据范围、枚举、状态流转、时间区间和 JSON 结构校验。
-- 应用在事务内校验人才、简历与证据明细的归属和有效状态。
-- 逻辑删除时将 is_deleted 更新为该行 ID。解绑或撤回线索通过 state 表示。
-- 连接时选择目标业务库。

-- 人才主档保存当前主简历、联系方式来源和独立业务状态。
-- 页面字段直接读取当前有效主简历，联系方式按选定的简历联系方式记录取值。
-- 本域共十张表。原文、已确认基本资料、教育、任职、求职意向和证书归简历域。
CREATE TABLE talent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '人才主键',
  tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户 ID',
  resume_primary_id BIGINT COMMENT '主简历 ID',
  resume_contact_phone_id BIGINT COMMENT '主手机号记录 ID',
  resume_contact_email_id BIGINT COMMENT '主邮箱记录 ID',
  resume_contact_wechat_id BIGINT COMMENT '主微信号记录 ID',
  job_search_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '求职状态 0 未知、1 求职中、2 在看机会、3 暂不考虑',
  job_search_status_source TINYINT UNSIGNED COMMENT '求职状态来源 1 候选人表达、2 人工确认、3 系统推断、NULL 未记录或不能确认',
  job_search_status_at DATETIME(3) COMMENT '求职状态确认或推断时间',
  last_active_at DATETIME(3) COMMENT '最近活跃时间',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '档案状态 1 正常、2 停用、3 已归档、4 已合并',
  merged_into_talent_id BIGINT COMMENT '合并目标人才 ID',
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

-- 联系授权是独立的合规记录；未登记行视为 0 未知。
CREATE TABLE talent_contact_preference (
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  consent_status TINYINT UNSIGNED NOT NULL COMMENT '联系授权状态 0 未知、1 已同意、2 已撤回',
  consent_at DATETIME(3) COMMENT '联系授权或撤回时间',
  PRIMARY KEY (talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才联系授权与撤回记录';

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
  talent_id BIGINT NULL COMMENT '人才 ID，NULL 表示尚未选定人才',
  target_slot BIGINT GENERATED ALWAYS AS (COALESCE(talent_id, 0)) STORED
    COMMENT '唯一性索引内部键，未选定人才时为 0',
  score DECIMAL(5,2) NOT NULL COMMENT '匹配得分',
  matched_evidence JSON NOT NULL COMMENT '匹配证据',
  rule_version VARCHAR(32) NOT NULL COMMENT '匹配规则版本',
  status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '绑定状态 0 待审核、1 已绑定、3 已拒绝',
  bind_type TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '绑定类型 0 手动绑定、1 自动绑定',
  reviewed_by VARCHAR(64) NULL COMMENT '复核人',
  reviewed_at DATETIME(3) NULL COMMENT '复核时间',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '记录范围 0 当前、正整数 历史记录（过期、解除绑定或已被替代）',
  PRIMARY KEY (id),
  CONSTRAINT ck_talent_match_codes CHECK (status IN (0, 1, 3) AND bind_type IN (0, 1)),
  CONSTRAINT ck_talent_match_unassigned CHECK (talent_id IS NOT NULL OR (status = 0 AND bind_type = 0)),
  UNIQUE KEY uk_talent_match_pair (resume_id, target_slot, is_deleted),
  KEY idx_talent_match_review (status, is_deleted, score, id),
  KEY idx_talent_match_talent (talent_id, is_deleted, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历与人才绑定审核及自动、手动绑定记录';

-- 画像主表只提供当前发布版；主简历切换时当前选源可能与上次发布版不同。
-- 工龄以整月计，来源为 MERGED_PERIODS 或 RESUME_ARCHIVE，资料不足时为空。
-- source_manifest 保存来源修订、采纳记录与知识依据，build_meta 保存构建任务与版本。
CREATE TABLE talent_portrait (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像主键',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  published_resume_id BIGINT COMMENT '已发布画像采用的主简历 ID',
  published_resume_revision INTEGER UNSIGNED COMMENT '已发布画像采用的主简历修订号',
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
  summary_method VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin COMMENT '摘要生成方式：RULE 规则生成、RULE_LLM 规则结合模型生成、NULL 尚无已发布摘要方式',
  seniority_level TINYINT UNSIGNED COMMENT '资历层级 1 初级、2 中级、3 高级、4 专家、5 管理、NULL 未记录或不能确认',
  total_work_months INTEGER UNSIGNED COMMENT '累计工作时长，按月记录',
  total_work_basis VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin COMMENT '累计工龄的计算依据：MERGED_PERIODS 合并任职区间、RESUME_ARCHIVE 采用简历档案工龄、NULL 依据不足',
  management_months INTEGER UNSIGNED COMMENT '有依据的直接管理经历累计月数',
  avg_tenure_months DECIMAL(5, 1) COMMENT '平均单段任职月数',
  job_change_count SMALLINT UNSIGNED COMMENT '换工作次数',
  assessed_at DATETIME(3) COMMENT '画像评估时点，全部维度共用',
  next_recheck_on DATE COMMENT '下一次需要复查画像或索引的日期',
  source_manifest JSON COMMENT '发布采用的主简历、修订与补充采纳清单',
  build_meta JSON COMMENT '画像构建任务及生成规则的版本信息',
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
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  profile_id BIGINT NOT NULL COMMENT '所属人才画像 ID',
  profile_version INTEGER UNSIGNED NOT NULL COMMENT '该记录绑定的人才画像版本',
  facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin COMMENT '对应的画像字段编码',
  facet_version INTEGER UNSIGNED COMMENT '生成或匹配时使用的字段字典版本',
  lexicon_version INTEGER UNSIGNED COMMENT '生成或匹配时使用的知识词库版本',
  signal_key BINARY(32) NOT NULL COMMENT '版本内唯一的画像信号摘要键',
  signal_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '信号类型：occupational_relation 职业事实关系、industry_duration 行业累计经历、credential_validity 证照有效性、recall_label 召回标签、facet_fact 字段事实、facet_coverage 字段覆盖度、match_input 发布的匹配输入',
  scope_type VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '作用范围：talent 人才整体、experience 任职或项目经历、education 教育经历、intent 求职意向、credential 证照或资质',
  scope_key VARCHAR(192) COLLATE utf8mb4_bin NOT NULL COMMENT '所属经历、意向或整个人才的范围标识',
  catalog_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin COMMENT '关联词库类型：school 院校、major 专业、company 企业、industry 行业、position 职位、function 职能、skill 技能、language 语言、region 地区、certificate 证书、experience 经历标签、NULL 不关联词库',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin COMMENT '引用的标准知识词条编码',
  relation_type VARCHAR(40) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '关系编码按信号类型解释：facet_value 字段值、coverage 覆盖度、published_match_input 匹配输入、source_label 来源标签、disclosed_credential 披露的证照、possible_context 可能的场景；职业关系包括 work_industry 任职行业、direct_business 本人业务、employer_industry 雇主行业、customer_industry 客户行业、project_context 项目场景、stated_role 所述岗位、owned_role 主责岗位、assisted_role 协助角色、practiced_skill 实际应用技能、team_environment 团队环境、self_reported_skill 自述技能',
  value_code VARCHAR(64) COLLATE utf8mb4_bin COMMENT '结构化事实的枚举值或编码',
  value_num DECIMAL(10, 2) COMMENT '结构化事实的数值',
  unit VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin COMMENT '人才画像信号数值的单位',
  details_json JSON COMMENT '信号的结构化详情与派生依据',
  method VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '信号产出方式：DIRECT 直接取值、RULE 规则推导、LLM 模型提取、RULE_LLM 规则与模型结合',
  producer_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '产出该记录的规则、生成器或处理模块标识',
  publish_status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '信号发布状态 published 已发布、context 上下文',
  relevance DECIMAL(4, 3) COMMENT '信号与所属经历或职能的相关度',
  confidence DECIMAL(4, 3) COMMENT '信号判断的可信度',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人标识',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '最后更新人标识',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最后更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0 未删除，非 0 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_profile_signal_key (profile_id, profile_version, signal_key),
  KEY idx_profile_signal_owner (profile_id, profile_version, signal_type, id),
  KEY idx_profile_signal_recall (catalog_type, concept_code, relation_type, publish_status, profile_id, profile_version),
  KEY idx_profile_signal_facet (facet_code, catalog_type, concept_code, publish_status, profile_id, profile_version)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='画像发布版本的职业信号与计算结果' COLLATE utf8mb4_0900_ai_ci;

-- 亮点、待核实项和风险判定。复核依据为同一结论键及同一证据摘要。
CREATE TABLE talent_portrait_finding (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  profile_id BIGINT NOT NULL COMMENT '所属人才画像 ID',
  profile_version INTEGER UNSIGNED NOT NULL COMMENT '该记录绑定的人才画像版本',
  facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin COMMENT '对应的画像字段编码',
  finding_key BINARY(32) NOT NULL COMMENT '同一画像版本内用于标识结论的摘要键',
  evidence_digest BINARY(32) COMMENT '支持该结论的证据集合摘要，用于比对复核依据是否变化',
  method VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '结论产出方式：RULE 规则判定、LLM 模型辅助',
  producer_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '产出该记录的规则、生成器或处理模块标识',
  verdict VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin
    COMMENT '结论标记：类型2可记录风险规则键；类型3取 triggered 已触发、not_triggered 未触发、insufficient 证据不足；类型4取 needs_review 待核实；NULL 无单独判定标记',
  display_order SMALLINT UNSIGNED COMMENT '结论在画像中的显示顺序',
  finding_type TINYINT UNSIGNED NOT NULL COMMENT '结论类型：1 人才亮点、2 风险提示条目、3 风险规则判定、4 模型辅助提出的待核实事项',
  finding_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '结论使用的业务或规则编码',
  severity TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '结论严重程度编码：1 为当前默认值；其他取值预留，未定义业务含义',
  review_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '人工复核状态：0 未复核；非0保留历史复核值，当前代码未细分非0的业务状态',
  reviewed_by VARCHAR(64) COMMENT '复核人标识',
  reviewed_at DATETIME(3) COMMENT '最近复核时间',
  title VARCHAR(192) NOT NULL COMMENT '结论标题',
  finding_text TEXT NOT NULL COMMENT '画像结论正文',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人标识',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '最后更新人标识',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最后更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0 未删除，非 0 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_profile_finding_key (profile_id, profile_version, finding_key),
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
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  profile_id BIGINT NOT NULL COMMENT '所属人才画像 ID',
  profile_version INTEGER UNSIGNED NOT NULL COMMENT '该记录绑定的人才画像版本',
  target_kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证据目标类型：metric 画像指标、signal 职业信号、finding 画像结论',
  target_id BIGINT NOT NULL COMMENT '证据目标记录 ID；无独立记录的指标使用相应占位值',
  target_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '' COMMENT '证据目标子键，如需定位到单个指标时使用',
  evidence_origin TINYINT UNSIGNED NOT NULL COMMENT '证据来源方式：1 直接来自冻结的简历事实、2 来自已采纳的补充事实',
  supplement_id BIGINT COMMENT '关联的人才画像补充采纳记录 ID',
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '来源记录类型，通常对应简历明细或原始材料',
  source_record_id BIGINT NOT NULL COMMENT '证据对应的来源记录 ID',
  source_resume_id BIGINT NOT NULL COMMENT '证据来源的简历 ID',
  source_revision INTEGER UNSIGNED NOT NULL COMMENT '证据所采用的来源简历修订号',
  source_field VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin COMMENT '证据在来源记录中对应的字段或字段路径',
  parse_snapshot_id BIGINT COMMENT '证据关联的简历解析快照 ID',
  source_locator VARCHAR(256) COMMENT '证据在源文档中的位置，如页码、行号或字段路径',
  redacted_snippet VARCHAR(500) COMMENT '用于支持结论的脱敏证据片段',
  source_content_hash BINARY(32) NOT NULL COMMENT '来源内容摘要，用于检测证据对应内容是否变化',
  evidence_role VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证据用途：original 原文证据、support 支持依据、comparison 比较或交叉核验依据',
  evidence_key BINARY(32) NOT NULL COMMENT '同一目标下用于证据去重的摘要键',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人标识',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '最后更新人标识',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最后更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0 未删除，非 0 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_profile_evidence_item (profile_id, profile_version, target_kind, target_id, target_key, evidence_key),
  KEY idx_talent_profile_evidence_owner (profile_id, profile_version, target_kind, target_id, is_deleted),
  KEY idx_talent_profile_evidence_source (source_resume_id, source_revision, is_deleted, profile_id),
  KEY idx_talent_profile_evidence_supplement (supplement_id, is_deleted)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='画像结论与简历修订及原文证据的关联' COLLATE utf8mb4_0900_ai_ci;
