-- 可重复执行，保留历史决定，自动审核默认关闭。
CREATE TABLE IF NOT EXISTS kb_governance_case (
	id BIGINT NOT NULL COMMENT '主键' AUTO_INCREMENT,
	case_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '问题身份摘要',
	case_type VARCHAR(20) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'MAPPING 出现项或 CANDIDATE 技能候选',
	catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '词库',
	term_key VARCHAR(512) COLLATE utf8mb4_bin NOT NULL COMMENT '规范化检索键',
	qualifiers JSON NOT NULL COMMENT '类型限定',
	context_signature VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '语境摘要',
	input_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证据及候选版本摘要',
	generation BIGINT NOT NULL COMMENT '输入代次' DEFAULT 1,
	policy_version VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '审核策略',
	base_release_version INTEGER UNSIGNED NOT NULL COMMENT '判定时词库版本',
	risk_level INTEGER UNSIGNED NOT NULL COMMENT '自动执行风险等级' DEFAULT 0,
	status VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '任务状态',
	attempts INTEGER UNSIGNED NOT NULL COMMENT '连续失败次数' DEFAULT 0,
	due_at DATETIME(3) NOT NULL COMMENT '可重试时间' DEFAULT CURRENT_TIMESTAMP(3),
	locked_by VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin COMMENT '工作租约持有者',
	lease_expire_at DATETIME(3) COMMENT '租约截止时间',
	current_decision_id BIGINT COMMENT '当前决策',
	candidate_code VARCHAR(64) COLLATE utf8mb4_bin COMMENT '候选技能编码',
	label VARCHAR(192) COLLATE utf8mb4_bin NOT NULL COMMENT '已脱敏原词',
	reason VARCHAR(256) COLLATE utf8mb4_bin COMMENT '状态原因',
	mode VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '执行模式',
	created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
	updated_at DATETIME(3) NOT NULL COMMENT '任务状态更新时间' DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
	PRIMARY KEY (id),
	INDEX idx_kb_governance_case_candidate_code (candidate_code),
	INDEX idx_kb_governance_case_catalog (catalog, term_key, status),
	INDEX idx_kb_governance_case_lease_expire_at (lease_expire_at, status),
	INDEX idx_kb_governance_case_status (status, due_at, risk_level, id),
	UNIQUE INDEX uk_kb_governance_case_case_key (case_key)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='知识问题及可续领任务' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS kb_governance_evidence (
	id BIGINT NOT NULL COMMENT '主键' AUTO_INCREMENT,
	case_id BIGINT NOT NULL COMMENT '所属问题',
	generation BIGINT NOT NULL COMMENT '输入代次',
	occurrence_id BIGINT COMMENT '映射出现项',
	subject_type VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '来源主体',
	subject_id BIGINT NOT NULL COMMENT '主体编号',
	source_resume_id BIGINT COMMENT '来源简历',
	source_record VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '字段定位',
	source_version VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '来源版本',
	source_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '原始证据摘要',
	independence_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '独立来源摘要',
	relation VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '来源关系',
	excerpt VARCHAR(256) COLLATE utf8mb4_bin NOT NULL COMMENT '脱敏引文',
	is_active BOOL NOT NULL COMMENT '当前有效成员' DEFAULT 1,
	created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
	PRIMARY KEY (id),
	INDEX idx_kb_governance_evidence_occurrence_id (occurrence_id, is_active),
	INDEX idx_kb_governance_evidence_subject_type (subject_type, subject_id, is_active),
	UNIQUE INDEX uk_kb_governance_evidence_case_id (case_id, generation, subject_type, subject_id, source_hash, source_record)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='知识问题成员与来源版本' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS audit_kb_governance_decision (
	id BIGINT NOT NULL COMMENT '主键' AUTO_INCREMENT,
	request_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '幂等签名',
	case_id BIGINT NOT NULL COMMENT '审核问题',
	generation BIGINT NOT NULL COMMENT '判定代次',
	decision_source VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'A规则 C模型 D复核 HUMAN人工',
	execution_mode VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '影子或正式',
	action VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '决策动作',
	target_reference VARCHAR(64) COLLATE utf8mb4_bin COMMENT '目标标准引用',
	scope VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '局部限定或全局',
	proposal JSON NOT NULL COMMENT '结构化审核建议',
	validation_result JSON NOT NULL COMMENT '后端校验结论',
	evidence_refs JSON NOT NULL COMMENT '引用证据编号',
	policy_version VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '策略版本',
	input_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '输入摘要',
	impact_summary JSON NOT NULL COMMENT '预计及实际影响',
	release_version INTEGER UNSIGNED COMMENT '已发布版本',
	execution_result JSON COMMENT '应用回执',
	supersedes_id BIGINT COMMENT '被替代决定',
	actor VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '决策主体',
	created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
	PRIMARY KEY (id),
	INDEX idx_audit_kb_governance_decision_action (action, execution_mode),
	INDEX idx_audit_kb_governance_decision_case_id (case_id, generation),
	INDEX idx_audit_kb_governance_decision_release_version (release_version),
	UNIQUE INDEX uk_audit_kb_governance_decision_request_key (request_key)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='规则与模型审核记录' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS audit_kb_model_call (
	id BIGINT NOT NULL COMMENT '主键' AUTO_INCREMENT,
	case_id BIGINT NOT NULL COMMENT '所属问题',
	generation BIGINT NOT NULL COMMENT '代次',
	decision_id BIGINT COMMENT '关联决定',
	stage VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '审核阶段',
	model_name VARCHAR(96) COLLATE utf8mb4_bin NOT NULL COMMENT '模型名称',
	model_version VARCHAR(96) COLLATE utf8mb4_bin COMMENT '提供方版本',
	prompt_version VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '提示词摘要',
	input_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '请求摘要',
	attempt_no INTEGER UNSIGNED NOT NULL COMMENT '调用序号',
	input_tokens INTEGER UNSIGNED COMMENT '输入用量',
	output_tokens INTEGER UNSIGNED COMMENT '输出用量',
	total_tokens INTEGER UNSIGNED COMMENT '总用量',
	reserved_tokens INTEGER UNSIGNED NOT NULL COMMENT '预算预占',
	elapsed_ms INTEGER UNSIGNED COMMENT '实际耗时',
	status VARCHAR(20) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '调用结果',
	error_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin COMMENT '错误类别',
	verdict JSON COMMENT '已校验的结构化建议',
	created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
	PRIMARY KEY (id),
	INDEX idx_audit_kb_model_call_case_id (case_id, generation, stage),
	INDEX idx_audit_kb_model_call_created_at (created_at, status),
	INDEX idx_audit_kb_model_call_input_hash (input_hash, status)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='知识审核模型调用计量' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS kb_term_binding (
	id BIGINT NOT NULL COMMENT '主键' AUTO_INCREMENT,
	catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '所属词库',
	term_key VARCHAR(512) COLLATE utf8mb4_bin NOT NULL COMMENT '规范名',
	term_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '检索键摘要',
	target_reference VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '目标标准引用',
	binding_type VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'NAME标准名 ALIAS别名 SCOPED限定',
	scope_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '限定条件摘要',
	qualifiers JSON NOT NULL COMMENT '适用限定',
	context_rule JSON NOT NULL COMMENT '结构化条件',
	origin VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '规则来源',
	decision_id BIGINT COMMENT '发布决定',
	state INTEGER UNSIGNED NOT NULL COMMENT '1启用2停用3隔离' DEFAULT 1,
	release_version INTEGER UNSIGNED NOT NULL COMMENT '发布版本',
	created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
	PRIMARY KEY (id),
	INDEX idx_kb_term_binding_decision_id (decision_id),
	INDEX idx_kb_term_binding_target_reference (target_reference, catalog),
	UNIQUE INDEX uk_kb_term_binding_catalog (catalog, term_hash, scope_hash, target_reference, binding_type)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='规范名及全局别名投影与限定绑定' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS audit_kb_change (
	id BIGINT NOT NULL COMMENT '主键' AUTO_INCREMENT,
	batch_id VARCHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '变更批次',
	release_version INTEGER UNSIGNED COMMENT '全局发布版本',
	decision_id BIGINT NOT NULL COMMENT '来源决定',
	object_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '变更对象类型',
	object_key VARCHAR(192) COLLATE utf8mb4_bin NOT NULL COMMENT '对象定位',
	operation VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '操作',
	before_value JSON COMMENT '必要前值',
	after_value JSON COMMENT '必要后值',
	before_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '变更前摘要',
	after_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '变更后摘要',
	depends_on JSON NOT NULL COMMENT '依赖变更',
	rollback_of BIGINT COMMENT '被撤销变更',
	created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
	PRIMARY KEY (id),
	INDEX idx_audit_kb_change_batch_id (batch_id),
	INDEX idx_audit_kb_change_decision_id (decision_id),
	INDEX idx_audit_kb_change_object_type (object_type, object_key),
	INDEX idx_audit_kb_change_release_version (release_version),
	UNIQUE INDEX uk_audit_kb_change_rollback_of (rollback_of)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='知识变更补偿台账' COLLATE utf8mb4_0900_ai_ci;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='audit_kb_mapping_occurrence' AND column_name='auto_decision_id'), 'SELECT 1', 'ALTER TABLE audit_kb_mapping_occurrence ADD COLUMN auto_decision_id BIGINT NULL COMMENT ''机器决定编号''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='audit_kb_mapping_occurrence' AND column_name='auto_generation'), 'SELECT 1', 'ALTER TABLE audit_kb_mapping_occurrence ADD COLUMN auto_generation BIGINT NULL COMMENT ''机器决策代次''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='kb_skill_refresh' AND column_name='generation'), 'SELECT 1', 'ALTER TABLE kb_skill_refresh ADD COLUMN generation BIGINT NOT NULL DEFAULT 1 COMMENT ''同版本刷新代次''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='kb_skill_refresh' AND column_name='refresh_scope'), 'SELECT 1', 'ALTER TABLE kb_skill_refresh ADD COLUMN refresh_scope INT UNSIGNED NOT NULL DEFAULT 1 COMMENT ''刷新标志 1技能 2其他映射''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='kb_skill_refresh' AND column_name='locked_by'), 'SELECT 1', 'ALTER TABLE kb_skill_refresh ADD COLUMN locked_by VARCHAR(48) NULL COMMENT ''租约持有者''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='kb_skill_refresh' AND column_name='lease_expire_at'), 'SELECT 1', 'ALTER TABLE kb_skill_refresh ADD COLUMN lease_expire_at DATETIME(3) NULL COMMENT ''租约到期时间''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='kb_concept_edge' AND column_name='decision_id'), 'SELECT 1', 'ALTER TABLE kb_concept_edge ADD COLUMN decision_id BIGINT NULL COMMENT ''来源自动决定''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='kb_concept_edge' AND column_name='allowed_uses'), 'SELECT 1', 'ALTER TABLE kb_concept_edge ADD COLUMN allowed_uses JSON NULL COMMENT ''受控关系用途''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='kb_release' AND column_name='batch_id'), 'SELECT 1', 'ALTER TABLE kb_release ADD COLUMN batch_id VARCHAR(36) NULL COMMENT ''发布批次''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='kb_release' AND column_name='policy_version'), 'SELECT 1', 'ALTER TABLE kb_release ADD COLUMN policy_version VARCHAR(64) NULL COMMENT ''策略版本''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='kb_release' AND column_name='rollback_of'), 'SELECT 1', 'ALTER TABLE kb_release ADD COLUMN rollback_of INT UNSIGNED NULL COMMENT ''补偿的原版本''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='audit_kb_mapping_review' AND column_name='corrects_decision_id'), 'SELECT 1', 'ALTER TABLE audit_kb_mapping_review ADD COLUMN corrects_decision_id BIGINT NULL COMMENT ''纠正的自动决定''');
PREPARE kb_stmt FROM @ddl;
EXECUTE kb_stmt;
DEALLOCATE PREPARE kb_stmt;
