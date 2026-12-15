-- 只存已发布事实的检索投影。和画像同事务替换，不缓存岗位名单。
CREATE TABLE IF NOT EXISTS recommend_candidate_index (
  talent_id BIGINT NOT NULL COMMENT '人才档案 ID',
  profile_id BIGINT NOT NULL COMMENT '已发布人才画像 ID',
  profile_version INTEGER UNSIGNED NOT NULL COMMENT '已发布画像版本',
  index_version INTEGER UNSIGNED NOT NULL COMMENT '检索规则版本，版本不符则完整核验',
  education_level TINYINT UNSIGNED NULL COMMENT '已确认非在读的最高可比较学历，无法确定时为空',
  work_months INTEGER UNSIGNED NULL COMMENT '已发布累计工作月数，未知为空',
  posting_count INTEGER UNSIGNED NOT NULL COMMENT '本次发布的职业检索键总数，缺项时需兜底',
  PRIMARY KEY (talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='推荐检索的基础事实与完整性清单';

CREATE TABLE IF NOT EXISTS recommend_candidate_posting (
  dimension VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '职业维度 position 岗位、industry 行业、work_content 工作内容',
  token BINARY(32) NOT NULL COMMENT '规则和检索词的 SHA-256 摘要',
  talent_id BIGINT NOT NULL COMMENT '人才档案 ID',
  PRIMARY KEY (dimension, token, talent_id),
  KEY idx_recommend_posting_owner (talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='未截断的职业事实倒排索引';
