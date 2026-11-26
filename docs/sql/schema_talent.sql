-- 人才域建表脚本，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 与 schema_resume.sql 配套，在选定的新库中执行。审计时间和应用连接统一使用东八区（UTC+08:00）。
-- 首期按单一数据范围设计。应用负责枚举、状态流转、时间区间和 JSON 结构校验。
-- 应用在事务内校验人才、简历与证据明细的归属和有效状态。
-- 逻辑删除时将 is_deleted 更新为该行 ID。解绑或撤回线索通过 state 表示。
SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 人才检索宽表保存当前采用的汇总事实。主简历须已有效归属到该人才，联系方式可以从其他有效归属的简历独立选用。
-- 基础资料、教育摘要、最近任职和主求职意向整组取自主简历。切换主简历时同时更新这些值，缺失项留空。
-- 来源明细变化、解绑或撤回时，应用同步更新受影响的值及来源 ID。求职状态和最近活跃时间各自维护。
CREATE TABLE talent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '人才主键，简历归属和画像使用此 ID',
  -- 主简历与独立采用的联系方式来源，用于追溯与同步。
  resume_primary_id BIGINT NULL COMMENT '当前采用的主简历 resume.id，未选定时为空',
  resume_contact_phone_id BIGINT NULL COMMENT '主手机号所依据的 resume_contact.id',
  resume_contact_email_id BIGINT NULL COMMENT '主邮箱所依据的 resume_contact.id',
  resume_contact_wechat_id BIGINT NULL COMMENT '主微信号所依据的 resume_contact.id',
  -- 当前事实值按资料分组，字段名和类型沿用对应的简历明细。
  name VARCHAR(128) NULL COMMENT '当前采用的姓名，取自主简历的 resume_basic.name',
  gender_code TINYINT UNSIGNED NULL COMMENT '性别，1 男，2 女，3 其他，NULL 未披露',
  birth_year SMALLINT UNSIGNED NULL COMMENT '已知的出生年份',
  birth_month TINYINT UNSIGNED NULL COMMENT '已知的出生月份，未披露时为空',
  current_location VARCHAR(128) NULL COMMENT '当前确认的所在地',
  -- 按联系方式类型展开 resume_contact.value_cipher。
  phone_cipher VARBINARY(2048) NULL COMMENT '当前采用的规范化主手机号密文',
  email_cipher VARBINARY(2048) NULL COMMENT '当前采用的规范化主邮箱密文',
  wechat_cipher VARBINARY(2048) NULL COMMENT '当前采用的规范化主微信号密文',
  school_name VARCHAR(192) NULL COMMENT '采用的毕业院校名称',
  degree_name VARCHAR(80) NULL COMMENT '采用的已完成学历或学位名称',
  company_name VARCHAR(192) NULL COMMENT '最近任职公司',
  position_title VARCHAR(192) NULL COMMENT '最近任职职位',
  start_month INT UNSIGNED NULL COMMENT '最近任职开始年月 YYYYMM，仅有年份时用 YYYY00',
  end_month INT UNSIGNED NULL COMMENT '最近任职结束年月 YYYYMM，仅有年份时用 YYYY00',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '最近任职是否至今，0 已结束，1 至今，NULL 未披露',
  expected_title VARCHAR(192) NULL COMMENT '主意向的期望职位',
  expected_city VARCHAR(128) NULL COMMENT '主意向的期望城市',
  salary_text VARCHAR(128) NULL COMMENT '主意向的薪资描述，例如面议',
  salary_min DECIMAL(12,2) NULL COMMENT '主意向的期望薪资下限',
  salary_max DECIMAL(12,2) NULL COMMENT '主意向的期望薪资上限',
  salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '主意向的薪资币种代码',
  salary_period TINYINT UNSIGNED NULL COMMENT '主意向的计薪周期，1 按月，2 按年，3 按日，4 按小时，NULL 未知',
  job_search_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '求职状态，0 未知，1 求职中，2 在看机会，3 暂不考虑，由候选人表达或经人工确认',
  last_active_at DATETIME(3) NULL COMMENT '最近一次确认的人才活动时间 UTC+08:00，用于查询及计算展示活跃度',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '档案状态，1 正常，2 停用，3 已归档',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_talent_state (is_deleted, state, id),
  KEY idx_talent_name (is_deleted, state, name, id),
  KEY idx_talent_location (is_deleted, state, current_location, id),
  KEY idx_talent_expected_city_title (is_deleted, state, expected_city, expected_title, id),
  KEY idx_talent_active (is_deleted, state, last_active_at, id),
  KEY idx_talent_job_search (is_deleted, state, job_search_status, last_active_at, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才检索宽表，保存当前汇总事实及来源明细';

-- 一份简历最多有一条未删除的归属。没有未删除记录时，简历未归属。
-- 解绑或撤权时逻辑删除当前记录，保留当初的绑定依据。改绑时在同一事务内关闭旧关联并插入新关联。
-- 应用在写入事务内锁定主简历并复查当前归属。同一关联的重复请求返回已有记录。
-- 绑定时间和操作人由 created_at、created_by 记录。自动绑定的规则版本保存在 bind_reason 中。
CREATE TABLE talent_resume (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '归属记录主键',
  talent_id BIGINT NOT NULL COMMENT '本次绑定的 talent.id',
  resume_id BIGINT NOT NULL COMMENT '关联 resume.id',
  bind_method TINYINT UNSIGNED NOT NULL COMMENT '绑定方式，1 人工，2 自动',
  bind_reason JSON NOT NULL COMMENT '绑定理由、证据引用及适用的规则版本，联系值使用脱敏内容',
  created_by VARCHAR(64) NOT NULL COMMENT '绑定操作人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '绑定时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '最近更新操作人或系统账号，解绑或撤权时更新',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 当前关联，解绑或撤权后取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_resume_current (resume_id, is_deleted),
  KEY idx_talent_resume_owner (talent_id, is_deleted, resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才与简历的绑定关系及依据';

-- 一行记录某个人才从一条简历明细取得的一种指纹。同一摘要允许来自多个来源，也允许命中不同人才。
-- 应用按相同证据合并计分。例如同一邮箱明细可保存 EXACT 和 CASEFOLD 两个指纹，匹配时只计一条邮箱证据。
-- 应用校验线索类型、指纹变体与来源表的对应关系。联系方式从 resume_contact 读取，不填时间区间。
-- 学校、公司、项目分别从 resume_education、resume_work_experience、resume_project_experience 读取。
-- 经历线索至少填写一个已知端点，年月须有效，可比较的开始时间不得晚于结束时间。
-- 三种经历由名称和时间共同匹配。按名称摘要找候选行后，比较起止区间，只有可比较且重叠的行才算命中。
-- YYYY00 在开始端按 YYYY01 比较，在结束端按 YYYY12 比较，库中保留 YYYY00。
-- 至今的结束端留空，比较时取该条线索 observed_at 所在月份。未知的时间端点保留 NULL。
CREATE TABLE talent_identity (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '身份线索记录主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent.id，只写入归属已确认的人才线索',
  key_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '手机号 PHONE，邮箱 EMAIL，微信号 WECHAT，学校 SCHOOL_NAME，公司 COMPANY_NAME，项目 PROJECT_NAME',
  key_variant VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '手机号 E164，邮箱 EXACT 或 CASEFOLD，微信号 EXACT，名称 TEXT_EXACT',
  key_version SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '指纹生成规则版本，包含标准化和 HMAC 配置',
  key_hash BINARY(32) NOT NULL COMMENT 'HMAC-SHA256 二进制摘要，经历类型的摘要只包含规范化名称，时间分列保存',
  period_start INT UNSIGNED NULL COMMENT '经历开始年月 YYYYMM，仅有年份用 YYYY00，年份未知为空',
  period_end INT UNSIGNED NULL COMMENT '经历结束年月 YYYYMM，仅有年份用 YYYY00，至今或年份未知为空',
  is_ongoing TINYINT UNSIGNED NULL COMMENT '经历状态，0 已结束，1 至今，NULL 未说明或不适用',
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证据明细的实际表名',
  source_record_id BIGINT NOT NULL COMMENT 'source_type 对应表的主键 ID',
  source_resume_id BIGINT NOT NULL COMMENT '证据明细所属的 resume.id，用于按简历失效线索',
  verification_state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '线索核验状态，1 来源记录，2 人工核对，3 本人或可信渠道已核验',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '线索状态，1 有效，2 已替代，3 已撤回',
  observed_at DATETIME(3) NOT NULL COMMENT '来源实际观察时间 UTC+08:00，重建指纹时沿用原证据时间',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_identity_evidence
    (talent_id, key_type, key_variant, key_version, key_hash, source_type, source_record_id, is_deleted),
  KEY idx_talent_identity_lookup
    (key_type, key_variant, key_version, key_hash, is_deleted, state, talent_id),
  KEY idx_talent_identity_talent (talent_id, is_deleted, state),
  KEY idx_talent_identity_resume (source_resume_id, is_deleted, state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='已归属人才的可检索身份指纹和明细来源';

-- 每人一条当前画像主记录。应用在同一事务内发布画像明细、证据、实际采用的主简历和主表状态。
-- 主简历切换或有效输入变化时重新生成。发布前复查主简历、有效归属及采纳证据内容，旧结果不得覆盖新输入。
-- 受来源变化影响的画像先撤下或转待生成，没有有效主简历时撤下画像。
CREATE TABLE talent_profile (
  talent_id BIGINT NOT NULL COMMENT '主键，关联 talent.id',
  resume_primary_id BIGINT NULL COMMENT '本次画像生成实际采用的主简历 resume.id，首次生成前为空',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '画像状态，1 待生成，2 可用，3 已撤下，4 生成失败',
  generated_at DATETIME(3) NULL COMMENT '最近一次成功生成时间 UTC+08:00，首次生成前为空',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已撤下，取 talent_id',
  PRIMARY KEY (talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才当前画像主表';

-- 同一人才的同一项能力由应用规范化并汇总。技能标签从本表生成，历史证据仅支持曾经使用。
-- 当前熟练度由主简历的有效证据给出，仅有补充证据时保留未知。
CREATE TABLE talent_profile_capability (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像能力主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent_profile.talent_id',
  capability_type TINYINT UNSIGNED NOT NULL COMMENT '能力类型，1 专业技能，2 工具，3 方法，4 语言',
  capability_name VARCHAR(192) NOT NULL COMMENT '规整后的能力名称',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '已匹配的标准概念编码',
  proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '熟练度，0 未知，1 了解，2 掌握，3 熟练，4 精通，5 专家',
  proficiency_text VARCHAR(64) NULL COMMENT '有明确来源的等级或分数，例如 B2',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_talent_profile_capability_owner (talent_id, is_deleted, capability_type, id),
  KEY idx_talent_profile_capability_concept (capability_type, concept_code, is_deleted, talent_id),
  KEY idx_talent_profile_capability_name (capability_type, capability_name, is_deleted, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像能力明细';

CREATE TABLE talent_profile_qualification (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像资质主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent_profile.talent_id',
  qualification_type TINYINT UNSIGNED NOT NULL COMMENT '资质类型，1 职业资格，2 专业认证，3 其他证书，4 奖励',
  qualification_name VARCHAR(192) NOT NULL COMMENT '规整后的资质或奖励名称',
  issuer_name VARCHAR(192) NULL COMMENT '颁发机构或授予单位',
  issued_on DATE NULL COMMENT '取得证书或获奖日期，日期不完整时留空',
  valid_from DATE NULL COMMENT '适用的有效期起始日期',
  valid_until DATE NULL COMMENT '适用的有效期截止日期',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_talent_profile_qualification_owner (talent_id, is_deleted, qualification_type, id),
  KEY idx_talent_profile_qualification_name (qualification_type, qualification_name, is_deleted, valid_until, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像资质与荣誉明细';

CREATE TABLE talent_profile_tag (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像标签主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent_profile.talent_id',
  tag_type TINYINT UNSIGNED NOT NULL COMMENT '标签类型，1 兴趣爱好，2 职业名称，3 职位类型，4 经历所属行业，5 公司行业，6 职能',
  tag_name VARCHAR(192) NOT NULL COMMENT '显示名称',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '已匹配的标准概念编码，层级从对应词典读取',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_talent_profile_tag_owner (talent_id, is_deleted, tag_type, id),
  KEY idx_talent_profile_tag_concept (tag_type, concept_code, is_deleted, talent_id),
  KEY idx_talent_profile_tag_name (tag_type, tag_name, is_deleted, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像兴趣与职业标签';

CREATE TABLE talent_profile_finding (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像分析条目主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent_profile.talent_id',
  finding_type TINYINT UNSIGNED NOT NULL COMMENT '分析类型，1 亮点，2 待核实项或风险提示',
  finding_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '分析原因编码，例如 WORK_PERIOD_CONFLICT',
  title VARCHAR(192) NOT NULL COMMENT '展示标题',
  finding_text TEXT NOT NULL COMMENT '可追溯原始证据的说明',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  KEY idx_talent_profile_finding_owner (talent_id, is_deleted, finding_type, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像亮点与待核实项';

-- 每行是一项已采纳的补充事实，独立于画像生成。待核实线索与未采纳结果留在原简历或复核流程。
-- 其他简历只补充可核实的资质与荣誉、历史能力、历史教育、历史任职和历史项目。有冲突时转人工核对。
-- 规则采纳仅用于已核实且无冲突的资质与荣誉。历史能力和历史经历由人工采纳，展示时标明历史。
-- 历史补充可提供履历证据，当前事实和主求职意向由主简历决定。过期或有效期未知的资质不满足有效资质筛选。
-- 同一事实可由多份原件支持。应用生成一条画像明细，并保留各自的证据引用。
-- 生成画像时校验采纳记录、有效归属和证据摘要。内容实质变更、解绑或来源撤回时撤销受影响的采纳并重建画像。
CREATE TABLE talent_profile_supplement (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '补充事实采纳记录主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent.id，画像重建时继续引用该采纳记录',
  supplement_type TINYINT UNSIGNED NOT NULL COMMENT '补充类型，1 资质与荣誉，2 历史能力，3 历史教育，4 历史任职，5 历史项目',
  fact_key VARCHAR(192) COLLATE utf8mb4_bin NOT NULL COMMENT '同条明细中所采纳事实的稳定标识，例如技能概念编码',
  fact_label VARCHAR(192) NOT NULL COMMENT '当时采纳的事实名称或摘要',
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '该事实所依据的简历明细实际表名',
  source_record_id BIGINT NOT NULL COMMENT 'source_type 所指明细表的主键 ID',
  source_resume_id BIGINT NOT NULL COMMENT '证据明细所属的 resume.id',
  source_content_hash BINARY(32) NOT NULL COMMENT '采纳时该事实相关证据字段的规范化内容摘要',
  adoption_method TINYINT UNSIGNED NOT NULL COMMENT '采纳方式，1 人工采纳，2 规则采纳',
  adopted_by VARCHAR(64) NOT NULL COMMENT '作出采纳决定的操作人或系统账号',
  adopted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '采纳时间 UTC+08:00',
  adoption_reason VARCHAR(500) NOT NULL COMMENT '采纳理由，人工填写或由应用记录规则依据',
  updated_by VARCHAR(64) NOT NULL COMMENT '最近更新操作人或系统账号，撤销时记录实际操作人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 已采纳，撤销后取该行 ID，保留原采纳记录',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_profile_supplement_fact
    (talent_id, supplement_type, source_type, source_record_id, fact_key, is_deleted),
  KEY idx_talent_profile_supplement_owner (talent_id, is_deleted, supplement_type, id),
  KEY idx_talent_profile_supplement_source (source_resume_id, is_deleted, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='其他简历补充事实的持久采纳记录';

-- 应用使用固定表名映射回查，校验画像明细归属及证据所在简历与该人才的有效关联。
-- 主简历证据的来源须等于画像的 resume_primary_id，且补充采纳 ID 为空。
-- 补充证据须指向有效采纳记录，且采纳记录的归属、明细和内容摘要一致。来源升为主简历时按主简历证据发布。
CREATE TABLE talent_profile_evidence (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像证据关系主键',
  talent_id BIGINT NOT NULL COMMENT '关联 talent_profile.talent_id，和画像明细中的人才一致',
  item_type VARCHAR(40) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '画像明细实际表名，talent_profile_capability、talent_profile_qualification、talent_profile_tag 或 talent_profile_finding',
  item_id BIGINT NOT NULL COMMENT 'item_type 对应画像明细表的主键 ID',
  evidence_origin TINYINT UNSIGNED NOT NULL COMMENT '证据类别，1 主简历证据，2 其他简历的补充证据',
  supplement_id BIGINT NULL COMMENT '补充证据关联 talent_profile_supplement.id，主简历证据为空',
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证据所在的简历明细实际表名',
  source_record_id BIGINT NOT NULL COMMENT 'source_type 对应简历明细表的主键 ID',
  source_resume_id BIGINT NOT NULL COMMENT '证据明细所属的 resume.id，用于按简历撤回证据',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_profile_evidence_item (item_type, item_id, source_type, source_record_id, is_deleted),
  KEY idx_talent_profile_evidence_owner (talent_id, is_deleted, item_type, item_id),
  KEY idx_talent_profile_evidence_supplement (supplement_id, is_deleted),
  KEY idx_talent_profile_evidence_source (source_resume_id, is_deleted, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像明细与原始简历证据的关联';
