-- 推荐域表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 审计时间和应用连接统一使用东八区（UTC+08:00）。逻辑删除时将 is_deleted 更新为该行 ID。
-- 首期 tenant_id 固定为 0。应用在写入事务中校验岗位、人才、匹配结果的归属及数据范围。
-- 以岗找人工作台：左栏项目沿用岗位域 job.id，并非独立的项目表。
-- 招聘状态在 job_basic.status；可用画像在 job_portrait；两者的 DDL 见 3. schema_job.sql。
-- 项目列表只查询窗口，不在每次选岗时创建窗口；右栏经岗位 ID 与事实令牌恢复未替代窗口。
-- 本次仅补齐建库参考中的字段说明，已有库不必重跑 CREATE TABLE。
-- 连接时选择目标业务库。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 由岗位事实与画像变更令牌、人才画像和匹配模型标识一条有效结果。
-- 推荐结果首次对使用方可见时填写 first_recommended_at 同一结果再次提供时沿用首次时间。
-- 人工评价针对该条岗位与人才匹配结果。修订反馈时一并更新结论、说明、评价人和时间。
CREATE TABLE talent_job_match (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '岗位 ID',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  job_facts_token INT UNSIGNED NOT NULL COMMENT '岗位事实变更令牌',
  job_portrait_token VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT ''
    COMMENT '匹配时的岗位画像变更令牌，空值表示早期记录',
  profile_version INT UNSIGNED NOT NULL COMMENT '人才画像版本',
  model_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '匹配规则或模型版本',
  facet_version INTEGER UNSIGNED NULL,
  lexicon_version INTEGER UNSIGNED NULL,
  assessed_on DATE NULL,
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
  id BIGINT NOT NULL AUTO_INCREMENT,
  job_id BIGINT NOT NULL COMMENT '招聘中项目对应的岗位档案 job.id',
  job_title VARCHAR(192) NULL COMMENT '创建窗口时的岗位名称，历史回看使用',
  job_facts_token INTEGER UNSIGNED NOT NULL COMMENT '创建窗口时的岗位事实版本，不跨版本恢复窗口',
  job_portrait_token VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT ''
    COMMENT '打开窗口时的岗位画像变更令牌，空值表示早期窗口',
  replacement_window_id BIGINT NULL COMMENT '重算后的窗口 ID，NULL 表示尚未被替代',
  model_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL
    COMMENT '窗口采用的匹配规则版本，版本变化时另建替代窗口',
  facet_version INTEGER UNSIGNED NULL,
  lexicon_version INTEGER UNSIGNED NULL,
  assessed_on DATE NULL,
  upper_talent_id BIGINT NOT NULL,
  after_talent_id BIGINT NOT NULL DEFAULT 0,
  scan_complete TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否已扫描完该窗口的候选基础池',
  window_size SMALLINT UNSIGNED NOT NULL COMMENT '该窗口正式席位上限，满席时不补位',
  unknown_count INTEGER UNSIGNED NOT NULL DEFAULT 0,
  excluded_count INTEGER UNSIGNED NOT NULL DEFAULT 0,
  created_by VARCHAR(64) NOT NULL DEFAULT '9527',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  -- 工作台在同岗位、同事实版本的活动窗口中按 id 取最新，再核对 replacement_window_id。
  KEY idx_recommend_window_job (job_id, job_facts_token, is_deleted, id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='岗位推荐窗口、画像变更校验和资格扫描游标' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE recommend_window_item (
  id BIGINT NOT NULL AUTO_INCREMENT,
  window_id BIGINT NOT NULL,
  talent_id BIGINT NOT NULL,
  match_id BIGINT,
  profile_version INTEGER UNSIGNED NULL,
  decision VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '资格核验 eligible 已通过、unknown 待核验、excluded 不符合',
  position INTEGER UNSIGNED,
  PRIMARY KEY (id),
  CONSTRAINT uk_recommend_window_talent UNIQUE (window_id, talent_id),
  CONSTRAINT uk_recommend_window_position UNIQUE (window_id, position),
  -- 复核列表在该窗口内按 id 游标翻页，并按 decision 与资格证据过滤。
  KEY idx_recommend_window_item_match (match_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='推荐窗口的人才去重、匹配结果和可见状态' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_job_match_item (
  id BIGINT NOT NULL AUTO_INCREMENT,
  window_item_id BIGINT NOT NULL,
  requirement_id BIGINT NOT NULL,
  facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin NULL,
  verdict VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  qualification TINYINT UNSIGNED NOT NULL,
  label VARCHAR(192) NOT NULL,
  result JSON NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_window_requirement (window_item_id, requirement_id),
  KEY idx_match_item_requirement (requirement_id, verdict)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='推荐窗口中各资格结论的逐条岗位条件与证据快照' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE talent_job_match_feedback (
	id BIGINT NOT NULL AUTO_INCREMENT,
	window_item_id BIGINT NOT NULL,
	request_key VARCHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
	requirement_id BIGINT,
	kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
	verdict TINYINT UNSIGNED,
	reason VARCHAR(500) NOT NULL,
	created_by VARCHAR(64) NOT NULL,
	created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
	PRIMARY KEY (id),
	CONSTRAINT uk_window_feedback_request UNIQUE (window_item_id, request_key)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='逐条招聘反馈与整体验证历史' COLLATE utf8mb4_0900_ai_ci;
