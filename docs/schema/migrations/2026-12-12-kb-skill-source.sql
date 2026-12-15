CREATE TABLE IF NOT EXISTS kb_skill_source (
  subject_type VARCHAR(8) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '画像来源 job 岗位、talent 人才',
  subject_id BIGINT NOT NULL COMMENT '岗位或人才 ID',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '技能候选或已审核词条编码',
  source_field VARCHAR(128) NOT NULL COMMENT '事实表、行及字段或已确认来源',
  excerpt VARCHAR(256) NOT NULL COMMENT '本画像中支持该术语的脱敏证据示例',
  PRIMARY KEY (subject_type, subject_id, concept_code),
  KEY idx_kb_skill_source_concept (concept_code, subject_type, subject_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='画像发布时同步的职业术语来源，每个画像每个术语保留一处证据';
