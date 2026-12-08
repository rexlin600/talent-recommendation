-- Add versioned facet projection columns before backfilling frozen talent publications.
ALTER TABLE talent_portrait
  ADD COLUMN facet_version INTEGER UNSIGNED COMMENT '发布采用的 facet 版本',
  ADD COLUMN lexicon_version INTEGER UNSIGNED COMMENT '发布采用的词库版本';

ALTER TABLE talent_portrait_signal
  ADD COLUMN facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin,
  ADD COLUMN facet_version INTEGER UNSIGNED,
  ADD COLUMN lexicon_version INTEGER UNSIGNED,
  ADD KEY idx_profile_signal_facet (facet_code, catalog_type, concept_code, publish_status, profile_id, profile_version);

ALTER TABLE talent_portrait_finding
  ADD COLUMN facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin;

ALTER TABLE resume_intent
  ADD COLUMN preference VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NULL,
  ADD COLUMN night_shift_acceptance TINYINT UNSIGNED NULL COMMENT '是否接受夜班，NULL 表示未知',
  ADD COLUMN rotating_shift_acceptance TINYINT UNSIGNED NULL COMMENT '是否接受轮班，NULL 表示未知',
  ADD COLUMN travel_acceptance TINYINT UNSIGNED NULL COMMENT '是否接受出差，NULL 表示未知',
  ADD COLUMN on_site_assignment_acceptance TINYINT UNSIGNED NULL COMMENT '是否接受驻场，NULL 表示未知',
  ADD COLUMN max_travel_days_per_month TINYINT UNSIGNED NULL COMMENT '每月可接受出差天数上限';
