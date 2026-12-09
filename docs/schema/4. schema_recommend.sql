-- 推荐域表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 审计时间和应用连接统一使用东八区（UTC+08:00）。逻辑删除时将 is_deleted 更新为该行 ID。
-- 首期 tenant_id 固定为 0。应用在写入事务中校验岗位、人才、匹配结果的归属及数据范围。
-- 以岗找人工作台：左栏项目沿用岗位域 job.id，并非独立的项目表。
-- 招聘状态在 job_basic.status；可用画像在 job_portrait；两者的 DDL 见 3. schema_job.sql。
-- 项目列表只查询窗口，不在每次选岗时创建窗口；右栏经岗位 ID 与事实令牌恢复未替代窗口。
-- 连接时选择目标业务库。

-- 由岗位事实与画像变更令牌、人才画像和匹配模型标识一条有效结果。
-- 推荐结果首次对使用方可见时填写 first_recommended_at 同一结果再次提供时沿用首次时间。
-- 人工评价针对该条岗位与人才匹配结果。修订反馈时一并更新结论、说明、评价人和时间。
-- 本域存放匹配结果、窗口席位、核验快照与反馈；不改写人才或岗位事实。
CREATE TABLE recommend_match (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '岗位 ID',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  job_facts_token INT UNSIGNED NOT NULL COMMENT '岗位事实变更令牌',
  job_portrait_token VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT ''
    COMMENT '匹配时的岗位画像变更令牌，空值表示早期记录',
  profile_version INT UNSIGNED NOT NULL COMMENT '人才画像版本',
  model_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '匹配规则或模型版本',
  facet_version INTEGER UNSIGNED NULL COMMENT '生成或匹配时使用的字段字典版本',
  lexicon_version INTEGER UNSIGNED NULL COMMENT '生成或匹配时使用的知识词库版本',
  assessed_on DATE NULL COMMENT '本次核验日期，作为时效类条件的判断基准',
  score DECIMAL(6,3) NOT NULL COMMENT '综合得分',
  score_detail JSON NULL COMMENT '分项得分',
  reason_summary VARCHAR(1000) NULL COMMENT '推荐理由',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '推荐状态 1 待查看、2 已查看、3 已采纳、4 已忽略、5 已过期',
  first_recommended_at DATETIME(3) NULL COMMENT '首次推荐时间',
  fit_verdict TINYINT UNSIGNED NULL COMMENT '人工匹配评价 1 匹配、2 不匹配、3 信息不足、NULL 尚未评价',
  feedback_reason VARCHAR(500) NULL COMMENT '评价依据',
  reviewed_by VARCHAR(64) NULL COMMENT '评价人',
  reviewed_at DATETIME(3) NULL COMMENT '评价时间',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_job_match (job_id, talent_id, job_facts_token, job_portrait_token, profile_version, model_version, facet_version, lexicon_version, assessed_on, is_deleted),
  KEY idx_talent_job_match_rank (job_id, is_deleted, job_facts_token, status, score, id),
  KEY idx_talent_job_match_talent (talent_id, is_deleted, status),
  KEY idx_talent_job_match_recommended (first_recommended_at, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位与人才的推荐匹配结果';

CREATE TABLE recommend_window (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  job_id BIGINT NOT NULL COMMENT '招聘中项目对应的岗位档案 job.id',
  job_title VARCHAR(192) NULL COMMENT '创建窗口时的岗位名称，历史回看使用',
  job_facts_token INTEGER UNSIGNED NOT NULL COMMENT '创建窗口时的岗位事实版本，不跨版本恢复窗口',
  job_portrait_token VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT ''
    COMMENT '打开窗口时的岗位画像变更令牌，空值表示早期窗口',
  replacement_window_id BIGINT NULL COMMENT '重算后的窗口 ID，NULL 表示尚未被替代',
  model_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL
    COMMENT '窗口采用的匹配规则版本，版本变化时另建替代窗口',
  facet_version INTEGER UNSIGNED NULL COMMENT '生成或匹配时使用的字段字典版本',
  lexicon_version INTEGER UNSIGNED NULL COMMENT '生成或匹配时使用的知识词库版本',
  assessed_on DATE NULL COMMENT '本次核验日期，作为时效类条件的判断基准',
  upper_talent_id BIGINT NOT NULL COMMENT '创建窗口时确定的候选人才 ID 扫描上界',
  after_talent_id BIGINT NOT NULL DEFAULT 0 COMMENT '候选池已扫过的最后一个人才 ID',
  scan_complete TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '基础候选池扫描状态：0 未完成、1 已完成',
  window_size SMALLINT UNSIGNED NOT NULL COMMENT '该窗口正式席位上限，满席时不补位',
  unknown_count INTEGER UNSIGNED NOT NULL DEFAULT 0 COMMENT '窗口中资格证据不足、尚不能确认的候选人数',
  excluded_count INTEGER UNSIGNED NOT NULL DEFAULT 0 COMMENT '窗口中确认不满足硬条件的候选人数',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人标识',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '最后更新人标识',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最后更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0 未删除，非 0 已删除',
  PRIMARY KEY (id),
  -- 工作台在同岗位、同事实版本的活动窗口中按 id 取最新，再核对 replacement_window_id。
  KEY idx_recommend_window_job (job_id, job_facts_token, is_deleted, id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='岗位推荐窗口、画像变更校验和资格扫描游标' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE recommend_window_item (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  window_id BIGINT NOT NULL COMMENT '所属推荐窗口 ID',
  talent_id BIGINT NOT NULL COMMENT '所属人才档案 ID',
  match_id BIGINT COMMENT '关联的人岗匹配结果 ID，未生成时为空',
  profile_version INTEGER UNSIGNED NULL COMMENT '该记录绑定的人才画像版本',
  decision VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '资格核验 eligible 已通过、unknown 待核验、excluded 不符合',
  position INTEGER UNSIGNED COMMENT '窗口内正式展示席位序号，无席位时为空',
  PRIMARY KEY (id),
  UNIQUE KEY uk_recommend_window_talent (window_id, talent_id),
  UNIQUE KEY uk_recommend_window_position (window_id, position),
  -- 复核列表在该窗口内按 id 游标翻页，并按 decision 与资格证据过滤。
  KEY idx_recommend_window_item_match (match_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='推荐窗口的人才去重、匹配结果和可见状态' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE recommend_match_item (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  window_item_id BIGINT NOT NULL COMMENT '所属推荐窗口候选条目 ID',
  requirement_id BIGINT NOT NULL COMMENT '关联的岗位条件 ID',
  facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '对应的画像字段编码',
  verdict VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '条件核验结论：supported 满足、partial 部分满足、gap 不满足、unknown 证据不足',
  qualification TINYINT UNSIGNED NOT NULL COMMENT '是否为硬性资格核验项：0 否、1 是',
  label VARCHAR(192) NOT NULL COMMENT '匹配核验时的岗位条件文案快照',
  result JSON NOT NULL COMMENT '逐条匹配结果、人才事实与可追溯证据快照',
  PRIMARY KEY (id),
  UNIQUE KEY uk_window_requirement (window_item_id, requirement_id),
  KEY idx_match_item_requirement (requirement_id, verdict)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='推荐窗口中各资格结论的逐条岗位条件与证据快照' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE recommend_match_feedback (
	id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
	window_item_id BIGINT NOT NULL COMMENT '所属推荐窗口候选条目 ID',
	request_key VARCHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '反馈请求幂等键，用于防止重复写入',
	requirement_id BIGINT COMMENT '关联的岗位条件 ID',
	kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '反馈类型：fit 整体匹配评价、follow_up 后续跟进、mapping 词条映射反馈、calibration 条件校准反馈',
	verdict TINYINT UNSIGNED COMMENT '整体匹配评价：1 匹配、2 不匹配、3 信息不足；非 fit 逐条反馈必须为 NULL',
	reason VARCHAR(500) NOT NULL COMMENT '招聘人员登记的反馈理由',
	created_by VARCHAR(64) NOT NULL COMMENT '创建人标识',
	created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
	PRIMARY KEY (id),
	UNIQUE KEY uk_window_feedback_request (window_item_id, request_key)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='逐条招聘反馈与整体验证历史' COLLATE utf8mb4_0900_ai_ci;
