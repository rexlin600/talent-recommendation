-- 已有业务库的一次性岗位画像 DDL。请在停止旧版本写入后执行。
-- 四张旧条件表留作迁移来源和回退备份。新代码只访问统一条件表。
-- 执行配套回填，验证通过后再启用新应用。

ALTER TABLE job_portrait
  ADD COLUMN facet_version INT UNSIGNED NULL COMMENT '已发布条件使用的比较面版本',
  ADD COLUMN lexicon_version INT UNSIGNED NULL COMMENT '已发布条件使用的词库版本';

-- 条件与证据按生效令牌追加。当前条件由 job_portrait.change_token 选定。
CREATE TABLE job_requirement (
  id BIGINT NOT NULL AUTO_INCREMENT,
  job_profile_id BIGINT NOT NULL,
  portrait_token VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  sort_order SMALLINT UNSIGNED NOT NULL,
  facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  kind VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  label VARCHAR(192) NOT NULL,
  tier VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  strength VARCHAR(8) CHARACTER SET ascii COLLATE ascii_bin,
  basis VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  priority TINYINT UNSIGNED NOT NULL,
  enabled TINYINT UNSIGNED NOT NULL,
  use_gate TINYINT UNSIGNED NOT NULL,
  use_rank TINYINT UNSIGNED NOT NULL,
  use_recall TINYINT UNSIGNED NOT NULL,
  experience_group VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin,
  group_operator VARCHAR(3) CHARACTER SET ascii COLLATE ascii_bin,
  same_experience TINYINT UNSIGNED NOT NULL,
  adjustment JSON,
  legacy_table VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin,
  legacy_id BIGINT,
  created_by VARCHAR(64) NOT NULL DEFAULT '9527',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE UNIQUE INDEX uk_job_requirement_version_order ON job_requirement (job_profile_id, portrait_token, sort_order);

CREATE TABLE job_requirement_term (
  id BIGINT NOT NULL AUTO_INCREMENT,
  requirement_id BIGINT NOT NULL,
  sort_order SMALLINT UNSIGNED NOT NULL,
  facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  kind VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  label VARCHAR(192) NOT NULL,
  catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin,
  concept_ref VARCHAR(64) COLLATE utf8mb4_bin,
  concept_code VARCHAR(64) COLLATE utf8mb4_bin,
  certificate_id BIGINT,
  min_value DECIMAL(10, 2),
  max_value DECIMAL(10, 2),
  max_soft TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '工作年限上限可放宽',
  recency_months SMALLINT UNSIGNED NULL COMMENT '近期实践须覆盖的回看月数',
  unit VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin,
  min_proficiency_code TINYINT UNSIGNED,
  created_by VARCHAR(64) NOT NULL DEFAULT '9527',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE INDEX idx_job_requirement_term_concept ON job_requirement_term (facet_code, catalog, concept_ref);
CREATE UNIQUE INDEX uk_job_requirement_term_order ON job_requirement_term (requirement_id, sort_order);

CREATE TABLE job_requirement_evidence (
  id BIGINT NOT NULL AUTO_INCREMENT,
  requirement_id BIGINT NOT NULL,
  sort_order SMALLINT UNSIGNED NOT NULL,
  source_table VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  source_id BIGINT NOT NULL,
  source_field VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  line_no INTEGER UNSIGNED,
  quote TEXT NOT NULL,
  source_hash BINARY(32) NOT NULL,
  created_by VARCHAR(64) NOT NULL DEFAULT '9527',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE UNIQUE INDEX uk_job_requirement_evidence_order ON job_requirement_evidence (requirement_id, sort_order);
