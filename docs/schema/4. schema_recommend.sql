-- 推荐域表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 审计时间和应用连接统一使用东八区（UTC+08:00）。逻辑删除时将 is_deleted 更新为该行 ID。
-- 首期 tenant_id 固定为 0。应用在写入事务中校验岗位、人才、匹配结果的归属及数据范围。
-- 连接时选择目标业务库。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 每组岗位事实、画像构建、人才画像和匹配模型保留一条有效结果。
-- 推荐结果首次对使用方可见时填写 first_recommended_at 同一结果再次提供时沿用首次时间。
-- 人工评价针对该条岗位与人才匹配结果。修订反馈时一并更新结论、说明、评价人和时间。
CREATE TABLE talent_job_match (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '岗位 ID',
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  job_facts_token INT UNSIGNED NOT NULL COMMENT '岗位事实变更令牌',
  job_portrait_id BIGINT NOT NULL DEFAULT 0 COMMENT '生成时固定的岗位画像 ID，0 表示历史记录',
  profile_version INT UNSIGNED NOT NULL COMMENT '人才画像版本',
  model_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '匹配规则或模型版本',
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
  UNIQUE KEY uk_talent_job_match (job_id, talent_id, job_facts_token, job_portrait_id, profile_version, model_version, is_deleted),
  KEY idx_talent_job_match_rank (job_id, is_deleted, job_facts_token, status, score, id),
  KEY idx_talent_job_match_talent (talent_id, is_deleted, status),
  KEY idx_talent_job_match_recommended (first_recommended_at, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位与人才的推荐匹配结果';

CREATE TABLE recommend_window (
  id BIGINT NOT NULL AUTO_INCREMENT,
  job_id BIGINT NOT NULL,
  job_facts_token INTEGER UNSIGNED NOT NULL,
  job_portrait_id BIGINT NOT NULL DEFAULT 0 COMMENT '固定的岗位画像 ID，0 表示历史窗口',
  replacement_window_id BIGINT NULL COMMENT '同一档案按新生效画像重算的推荐窗口 ID',
  model_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL,
  upper_talent_id BIGINT NOT NULL,
  after_talent_id BIGINT NOT NULL DEFAULT 0,
  scan_complete TINYINT UNSIGNED NOT NULL DEFAULT 0,
  window_size SMALLINT UNSIGNED NOT NULL,
  unknown_count INTEGER UNSIGNED NOT NULL DEFAULT 0,
  excluded_count INTEGER UNSIGNED NOT NULL DEFAULT 0,
  created_by VARCHAR(64) NOT NULL DEFAULT '9527',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY idx_recommend_window_job (job_id, job_facts_token, is_deleted, id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='固定岗位档案和岗位画像版本的推荐窗口、资格扫描游标' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE recommend_window_item (
  id BIGINT NOT NULL AUTO_INCREMENT,
  window_id BIGINT NOT NULL,
  talent_id BIGINT NOT NULL,
  match_id BIGINT,
  decision VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '资格核验 eligible 已通过、unknown 待核验、excluded 不符合',
  position INTEGER UNSIGNED,
  PRIMARY KEY (id),
  CONSTRAINT uk_recommend_window_talent UNIQUE (window_id, talent_id),
  CONSTRAINT uk_recommend_window_position UNIQUE (window_id, position),
  KEY idx_recommend_window_item_match (match_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='推荐窗口的人才去重、匹配结果和可见状态' COLLATE utf8mb4_0900_ai_ci;
