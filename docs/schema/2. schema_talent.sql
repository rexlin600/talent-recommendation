-- 人才域建表脚本 适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 在同一新库按文件编号执行建表脚本。
-- 审计时间和应用连接统一使用 UTC+08:00。
-- 首期按单一数据范围设计 tenant_id 固定为 0。应用负责数据范围、枚举、状态流转、时间区间和 JSON 结构校验。
-- 应用在事务内校验人才、简历与证据明细的归属和有效状态。
-- 逻辑删除时将 is_deleted 更新为该行 ID。解绑或撤回线索通过 state 表示。
use talent_recommendation;

SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 一个人才可关联多份独立文档。主简历指该人才选定的一份有效文档 联系方式可以从其他有效归属的文档独立选用。
-- 基础资料、教育摘要、最近任职和主求职意向整组取自主简历。切换主简历时同时更新这些值 缺失项留空。
-- 主求职意向取该简历中 is_primary=1 的有效记录 无主意向时相关字段留空。
-- 来源明细变化、解绑或撤回时 应用同步更新受影响的值及来源 ID。求职状态和最近活跃时间各自维护。
CREATE TABLE talent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '人才主键',
  tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户 ID',
  -- 主简历与独立采用的联系方式来源 用于追溯与同步。
  resume_primary_id BIGINT NULL COMMENT '主简历 ID',
  resume_contact_phone_id BIGINT NULL COMMENT '主手机号记录 ID',
  resume_contact_email_id BIGINT NULL COMMENT '主邮箱记录 ID',
  resume_contact_wechat_id BIGINT NULL COMMENT '主微信号记录 ID',
  -- 当前事实值按资料分组 字段名和类型沿用对应的简历明细。
  name VARCHAR(128) NULL COMMENT '姓名',
  gender_code TINYINT UNSIGNED NULL COMMENT '性别 1 男、2 女、3 其他、NULL 未披露',
  birth_year SMALLINT UNSIGNED NULL COMMENT '出生年份',
  birth_month TINYINT UNSIGNED NULL COMMENT '出生月份',
  current_location VARCHAR(128) NULL COMMENT '当前所在地',
  -- 按联系方式类型展开 resume_contact.value_cipher。
  phone_cipher VARBINARY(2048) NULL COMMENT '主手机号密文',
  email_cipher VARBINARY(2048) NULL COMMENT '主邮箱密文',
  wechat_cipher VARBINARY(2048) NULL COMMENT '主微信号密文',
  graduated_school_id BIGINT NULL COMMENT '毕业院校 ID',
  graduated_school_name VARCHAR(192) NULL COMMENT '毕业院校名称',
  highest_degree_name VARCHAR(80) NULL COMMENT '最高学历或学位名称',
  highest_education_level TINYINT UNSIGNED NULL COMMENT '最高学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他',
  work_start_year SMALLINT UNSIGNED NULL COMMENT '首次工作年份',
  latest_company_id BIGINT NULL COMMENT '最近任职公司 ID',
  latest_company_name VARCHAR(192) NULL COMMENT '最近任职公司名称',
  latest_position_title VARCHAR(192) NULL COMMENT '最近任职职位',
  latest_job_start_date DATE NULL COMMENT '最近任职开始日期',
  latest_job_start_precision TINYINT UNSIGNED NULL COMMENT '最近任职开始日期精度 1 年、2 月、3 日',
  latest_job_end_date DATE NULL COMMENT '最近任职结束日期',
  latest_job_end_precision TINYINT UNSIGNED NULL COMMENT '最近任职结束日期精度 1 年、2 月、3 日',
  latest_job_is_ongoing TINYINT UNSIGNED NULL COMMENT '最近任职状态 0 已结束、1 至今、NULL 未披露',
  expected_title VARCHAR(192) NULL COMMENT '期望职位',
  expected_city VARCHAR(128) NULL COMMENT '期望城市',
  salary_text VARCHAR(128) NULL COMMENT '期望薪资描述',
  salary_min DECIMAL(12,2) NULL COMMENT '期望薪资下限',
  salary_max DECIMAL(12,2) NULL COMMENT '期望薪资上限',
  salary_currency CHAR(3) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '币种代码',
  salary_period TINYINT UNSIGNED NULL COMMENT '计薪周期 1 按月、2 按年、3 按日、4 按小时、NULL 未知',
  current_salary_monthly DECIMAL(12,2) NULL COMMENT '当前月薪',
  notice_period_days SMALLINT UNSIGNED NULL COMMENT '到岗所需天数 0 随时',
  job_search_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '求职状态 0 未知、1 求职中、2 在看机会、3 暂不考虑',
  job_search_status_source TINYINT UNSIGNED NULL COMMENT '求职状态来源 1 候选人表达、2 人工确认、3 系统推断',
  job_search_status_at DATETIME(3) NULL COMMENT '求职状态确认或推断时间',
  last_active_at DATETIME(3) NULL COMMENT '最近活跃时间',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '档案状态 1 正常、2 停用、3 已归档、4 已合并',
  merged_into_talent_id BIGINT NULL COMMENT '合并目标人才 ID',
  contact_consent_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '联系授权状态 0 未知、1 已同意、2 已撤回',
  contact_consent_at DATETIME(3) NULL COMMENT '联系授权或撤回时间',
  do_not_contact TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '禁止联系 0 否、1 是',
  retention_until DATE NULL COMMENT '数据保留截止日期',
  version INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本号',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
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

-- 一行记录某个人才从一条简历明细取得的一种指纹。同一摘要允许来自多个来源 也允许命中不同人才。
-- 首次建档由应用按完整联系方式指纹取得数据库连接级命名锁，事务提交或回滚后释放。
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

-- 人工确认时在同一事务内复查有效归属、更新候选状态并写入绑定关系。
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

-- 每人一条当前画像主记录。应用在同一事务内发布画像明细、证据、实际采用的主简历和主表状态。
-- 主简历切换或有效输入变化时重新生成。发布前复查主简历、有效归属及采纳证据内容 旧结果不得覆盖新输入。
-- 受来源变化影响的画像先撤下或转待生成 没有有效主简历时撤下画像。
CREATE TABLE talent_profile (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像主键',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  resume_primary_id BIGINT NULL COMMENT '主简历 ID',
  profile_version INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '画像版本',
  input_digest BINARY(32) NULL COMMENT '画像输入摘要',
  generator_version VARCHAR(64) NULL COMMENT '生成器版本',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '画像状态 1 待生成、2 可用、3 已撤下、4 生成失败、5 生成中、6 待更新',
  generated_at DATETIME(3) NULL COMMENT '最近成功生成时间',
  failure_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '失败原因编码',
  failure_reason VARCHAR(500) NULL COMMENT '失败说明',
  summary_text TEXT NULL COMMENT '画像摘要',
  seniority_level TINYINT UNSIGNED NULL COMMENT '资历层级 1 初级、2 中级、3 高级、4 专家、5 管理',
  total_work_years DECIMAL(4,1) NULL COMMENT '总工作年限',
  management_years DECIMAL(4,1) NULL COMMENT '管理经验年限',
  avg_tenure_months DECIMAL(5,1) NULL COMMENT '平均单段任职月数',
  job_change_count SMALLINT UNSIGNED NULL COMMENT '换工作次数',
  embedding_ref VARCHAR(128) NULL COMMENT '画像向量引用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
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
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  capability_type TINYINT UNSIGNED NOT NULL COMMENT '能力类型 1 专业技能、2 工具、3 方法、4 语言',
  capability_name VARCHAR(192) NOT NULL COMMENT '能力名称',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '标准概念编码',
  proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '熟练度 0 未知、1 了解、2 掌握、3 熟练、4 精通、5 专家',
  proficiency_text VARCHAR(64) NULL COMMENT '等级或分数',
  is_historical TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否仅有历史证据 0 否、1 是',
  years_of_experience DECIMAL(4,1) NULL COMMENT '使用年限',
  last_used_on DATE NULL COMMENT '最近使用日期',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_talent_profile_capability_owner (talent_id, is_deleted, capability_type, id),
  KEY idx_talent_profile_capability_concept (capability_type, concept_code, is_deleted, talent_id),
  KEY idx_talent_profile_capability_name (capability_type, capability_name, is_deleted, talent_id),
  KEY idx_talent_profile_capability_recent (capability_type, concept_code, is_deleted, is_historical, last_used_on)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像能力明细';

CREATE TABLE talent_profile_qualification (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像资质主键',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  qualification_type TINYINT UNSIGNED NOT NULL COMMENT '资质类型 1 职业资格、2 专业认证、3 其他证书、4 奖励',
  certificate_id BIGINT NULL COMMENT '证书 ID',
  qualification_name VARCHAR(192) NOT NULL COMMENT '资质或奖励名称',
  issuer_name VARCHAR(192) NULL COMMENT '颁发机构或授予单位',
  issued_on DATE NULL COMMENT '证书取得或获奖日期',
  valid_from DATE NULL COMMENT '有效期起始日期',
  valid_until DATE NULL COMMENT '有效期截止日期',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_talent_profile_qualification_owner (talent_id, is_deleted, qualification_type, id),
  KEY idx_talent_profile_qualification_name (qualification_type, qualification_name, is_deleted, valid_until, talent_id),
  KEY idx_talent_profile_qualification_cert (certificate_id, is_deleted, valid_until, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像资质与荣誉明细';

-- 按 tag_type 定位词典。2、3 用 kb_position 4、5 用 kb_industry 6 用 kb_function。
-- 类型 7 用 kb_skill 的 EXPERIENCE 子类。兴趣爱好类型 1 保留名称 概念编码为空。
CREATE TABLE talent_profile_tag (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像标签主键',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  tag_type TINYINT UNSIGNED NOT NULL COMMENT '标签类型 1 兴趣爱好、2 职业名称、3 职位类型、4 工作或项目经历涉及的行业、5 任职公司的所属行业、6 职能、7 经验标签',
  tag_name VARCHAR(192) NOT NULL COMMENT '标签名称',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '标准概念编码',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  KEY idx_talent_profile_tag_owner (talent_id, is_deleted, tag_type, id),
  KEY idx_talent_profile_tag_concept (tag_type, concept_code, is_deleted, talent_id),
  KEY idx_talent_profile_tag_name (tag_type, tag_name, is_deleted, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像兴趣与职业标签';

CREATE TABLE talent_profile_finding (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像分析条目主键',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  finding_type TINYINT UNSIGNED NOT NULL COMMENT '分析类型 1 亮点、2 待核实项或风险提示',
  finding_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '分析原因编码',
  severity TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '重要程度 1 提示、2 关注、3 严重',
  review_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '处理状态 0 未处理、1 已核实、2 已忽略',
  reviewed_by VARCHAR(64) NULL COMMENT '处理人',
  reviewed_at DATETIME(3) NULL COMMENT '处理时间',
  title VARCHAR(192) NOT NULL COMMENT '展示标题',
  finding_text TEXT NOT NULL COMMENT '分析说明',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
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
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  supplement_type TINYINT UNSIGNED NOT NULL COMMENT '补充类型 1 资质与荣誉、2 历史能力、3 历史教育、4 历史任职、5 历史项目',
  fact_key VARCHAR(192) COLLATE utf8mb4_bin NOT NULL COMMENT '事实标识',
  fact_label VARCHAR(192) NOT NULL COMMENT '事实名称或摘要',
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

-- 应用使用固定表名映射回查 校验画像明细归属及证据所在简历与该人才的有效关联。
-- 主简历证据的来源须等于画像的 resume_primary_id 且补充采纳 ID 为空。
-- 补充证据须指向有效采纳记录 且采纳记录的归属、明细和内容摘要一致。来源升为主简历时按主简历证据发布。
CREATE TABLE talent_profile_evidence (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像证据关系主键',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  item_type VARCHAR(40) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证据目标表 talent_profile、talent_profile_capability、talent_profile_qualification、talent_profile_tag、talent_profile_finding',
  item_id BIGINT NOT NULL COMMENT '证据目标记录 ID',
  evidence_origin TINYINT UNSIGNED NOT NULL COMMENT '证据类别 1 主简历证据、2 其他简历的补充证据',
  supplement_id BIGINT NULL COMMENT '补充事实采纳记录 ID',
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '来源表名',
  source_record_id BIGINT NOT NULL COMMENT '来源记录 ID',
  source_resume_id BIGINT NOT NULL COMMENT '来源简历 ID',
  evidence_snippet VARCHAR(500) NULL COMMENT '证据原文片段',
  confidence DECIMAL(4,3) NULL COMMENT '证据置信度',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_profile_evidence_item (item_type, item_id, source_type, source_record_id, is_deleted),
  KEY idx_talent_profile_evidence_owner (talent_id, is_deleted, item_type, item_id),
  KEY idx_talent_profile_evidence_supplement (supplement_id, is_deleted),
  KEY idx_talent_profile_evidence_source (source_resume_id, is_deleted, talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才画像明细与原始简历证据的关联';

-- 构建、维度租约和不可变发布版本。
CREATE TABLE talent_profile_build (
  id BIGINT NOT NULL AUTO_INCREMENT,
  talent_id BIGINT NOT NULL,
  status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'running / published / superseded / failed',
  input_digest BINARY(32) NOT NULL,
  frozen_input JSON NOT NULL COMMENT '本次生成采用的结构化事实及知识库引用',
  generator_version VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  assessed_at DATETIME(3) NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  KEY idx_profile_build_owner (talent_id, status, id),
  KEY idx_profile_build_pick (status, id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='画像构建单' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_dimension_task (
  build_id BIGINT NOT NULL,
  dimension VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'pending / running / succeeded / failed',
  attempts SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  lease_token VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin,
  lease_until DATETIME(3),
  result JSON,
  failure_reason VARCHAR(500),
  PRIMARY KEY (build_id, dimension),
  KEY idx_profile_dimension_pick (status, build_id),
  KEY idx_profile_dimension_recover (status, lease_until)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='画像分维任务及租约' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_version (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  build_id BIGINT NOT NULL,
  input_digest BINARY(32) NOT NULL,
  source_manifest JSON NOT NULL,
  assessed_at DATETIME(3) NOT NULL,
  summary JSON NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (talent_id, profile_version),
  CONSTRAINT uk_profile_version_build UNIQUE (build_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='不可变的画像发布版本' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_position_function (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='岗位与职能逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_industry_company (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='行业与企业逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_skill_method (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='技能与方法逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_experience (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='经历与项目逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_education (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='教育与专业逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_credential_language (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='证书与语言逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_intent (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='求职意向逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_version_evidence (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  dimension VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  evidence_no INTEGER UNSIGNED NOT NULL,
  source_resume_id BIGINT NOT NULL,
  source_record_id BIGINT NOT NULL,
  source_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  snippet VARCHAR(500) NOT NULL,
  PRIMARY KEY (talent_id, profile_version, dimension, item_no, evidence_no),
  KEY idx_version_evidence_source (source_resume_id, source_type, source_record_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='画像版本内证据定位' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_profile_outbox (
  id BIGINT NOT NULL AUTO_INCREMENT,
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  CONSTRAINT uk_profile_published_event UNIQUE (talent_id, profile_version)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='画像成功发布事件' COLLATE utf8mb4_0900_ai_ci;
