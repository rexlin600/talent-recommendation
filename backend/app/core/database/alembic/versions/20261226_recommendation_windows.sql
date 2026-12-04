CREATE TABLE IF NOT EXISTS sys_talent_search_refresh (
  talent_id BIGINT NOT NULL,
  generation BIGINT UNSIGNED NOT NULL DEFAULT 1,
  applied_generation BIGINT UNSIGNED NOT NULL DEFAULT 0,
  next_check_on DATE,
  retry_at DATETIME(3),
  failures SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (talent_id),
  KEY idx_sys_talent_search_due (next_check_on),
  KEY idx_sys_talent_search_retry (retry_at, updated_at)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='人才检索投影的持久待办、版本和撤销检查时间' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS recommend_window (
  id BIGINT NOT NULL AUTO_INCREMENT,
  job_id BIGINT NOT NULL,
  job_version INTEGER UNSIGNED NOT NULL,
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
  KEY idx_recommend_window_job (job_id, job_version, is_deleted, id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='按已确认岗位版本生成的推荐窗口和资格扫描游标' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS recommend_window_item (
  id BIGINT NOT NULL AUTO_INCREMENT,
  window_id BIGINT NOT NULL,
  talent_id BIGINT NOT NULL,
  match_id BIGINT,
  decision VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  position INTEGER UNSIGNED,
  PRIMARY KEY (id),
  CONSTRAINT uk_recommend_window_talent UNIQUE (window_id, talent_id),
  CONSTRAINT uk_recommend_window_position UNIQUE (window_id, position),
  KEY idx_recommend_window_item_match (match_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='推荐窗口的人才去重、匹配结果和可见状态' COLLATE utf8mb4_0900_ai_ci;
