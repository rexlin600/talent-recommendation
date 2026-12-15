-- 先完成 kb-results，在暂停写入并备份后使用 tools.migrate_knowledge_management 执行。
-- 仅增加现有主表及审计表的字段和索引。旧关系验证通过后才能退役旧表。
ALTER TABLE kb_skill
  ADD standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  ADD relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖';

ALTER TABLE kb_language
  ADD standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  ADD related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  ADD relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖';

ALTER TABLE kb_position
  ADD related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  ADD function_json JSON NULL COMMENT '岗位适用职能编码',
  ADD relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖';

ALTER TABLE kb_industry
  ADD standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  ADD related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  ADD relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖';

ALTER TABLE kb_function
  ADD related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  ADD relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖';

ALTER TABLE kb_company
  ADD standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  ADD related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  ADD relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖';

ALTER TABLE kb_school
  ADD standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  ADD related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  ADD relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖';

ALTER TABLE kb_major
  ADD standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  ADD related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  ADD relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖';

ALTER TABLE kb_certificate
  ADD standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  ADD related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  ADD relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖';

ALTER TABLE kb_region
  ADD standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  ADD related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  ADD relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖';

ALTER TABLE audit_kb_mapping_occurrence
  ADD mapping_method VARCHAR(24) NULL COMMENT '归一方式 name alias rule judge manual 或历史未知',
  ADD issue_type VARCHAR(32) NULL COMMENT '待决策原因分类',
  ADD sense_key CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '适用范围与词义摘要',
  ADD suggestion_json JSON NULL COMMENT '待核实的同库目标与动作，不是生效映射',
  ADD updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最近更新',
  ADD KEY idx_mapping_reference (catalog,reference,is_active,subject_type,subject_id),
  ADD KEY idx_mapping_issue (is_active,status,issue_type,catalog,sense_key);

ALTER TABLE audit_kb_mapping_review
  ADD decision_source VARCHAR(16) NOT NULL DEFAULT 'manual' COMMENT '决策来源 rule judge manual',
  ADD target_reference VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '生效目标',
  ADD decision_scope VARCHAR(16) NOT NULL DEFAULT 'local' COMMENT 'local 局部 catalog 全局',
  ADD KEY idx_review_target (catalog,target_reference,id);
