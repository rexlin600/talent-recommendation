CREATE TABLE IF NOT EXISTS talent_profile_build (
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

CREATE TABLE IF NOT EXISTS talent_profile_dimension_task (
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

CREATE TABLE IF NOT EXISTS talent_profile_version (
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

CREATE TABLE IF NOT EXISTS talent_profile_position_function (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='岗位与职能逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS talent_profile_industry_company (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='行业与企业逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS talent_profile_skill_method (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='技能与方法逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS talent_profile_experience (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='经历与项目逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS talent_profile_education (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='教育与专业逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS talent_profile_credential_language (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='证书与语言逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS talent_profile_intent (
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  item_no INTEGER UNSIGNED NOT NULL,
  payload JSON NOT NULL,
  PRIMARY KEY (talent_id, profile_version, item_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='求职意向逐版条目' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS talent_profile_version_evidence (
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

CREATE TABLE IF NOT EXISTS talent_profile_outbox (
  id BIGINT NOT NULL AUTO_INCREMENT,
  talent_id BIGINT NOT NULL,
  profile_version INTEGER UNSIGNED NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (id),
  CONSTRAINT uk_profile_published_event UNIQUE (talent_id, profile_version)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='画像成功发布事件' COLLATE utf8mb4_0900_ai_ci;
