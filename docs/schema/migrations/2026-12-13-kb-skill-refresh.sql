CREATE TABLE IF NOT EXISTS kb_skill_refresh (
  subject_type VARCHAR(8) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '重新匹配的对象 resume、job、talent',
  subject_id BIGINT NOT NULL COMMENT '业务主键',
  release_version INT UNSIGNED NOT NULL COMMENT '等待应用的最新词库版本',
  attempts INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本版连续失败次数',
  due_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '最早可重试时间',
  PRIMARY KEY (subject_type, subject_id),
  KEY idx_skill_refresh_due (due_at, release_version)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='技能词库变更影响的对象，按对象合并、版本确认';
