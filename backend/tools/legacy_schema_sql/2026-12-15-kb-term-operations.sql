-- 加法迁移：完成后运行 app.services.knowledge.ops_occurrence 的 backfill，旧数据不删除。
CREATE TABLE IF NOT EXISTS ops_kb_term_occurrence (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',

  -- 来源
  source_type VARCHAR(24) NOT NULL COMMENT '来源类型：resume 简历、job 岗位、talent 人才等',
  source_id BIGINT UNSIGNED NOT NULL COMMENT '来源对象 ID',
  source_path VARCHAR(192) NOT NULL COMMENT '字段或出现位置',
  source_text TEXT NOT NULL COMMENT '原文片段，不存整份文档；仅授权可见',

  -- 词条
  term_text VARCHAR(192) NOT NULL COMMENT '提取的词条原文，仅授权可见',
  term_text_masked VARCHAR(192) NOT NULL COMMENT '脱敏词条，用于运营列表及模型输入',
  catalog VARCHAR(32) NULL COMMENT '待审核词库；未知时可为空，同名词不跨库合并',

  -- 流转
  status VARCHAR(24) NOT NULL DEFAULT 'pending_auto'
    COMMENT 'pending_auto 待自动处理、pending_manual 待人工决策、resolved 已归一、ignored 已忽略',
  status_reason VARCHAR(512) NULL COMMENT '脱敏的流转原因或结论',

  -- 决策与目标
  decision_action VARCHAR(16) NULL COMMENT 'create 新增并绑定、bind 绑定现有、ignore 忽略',
  decision_source VARCHAR(16) NULL COMMENT 'direct 直接命中、judge 模型、manual 人工',
  target_table VARCHAR(64) NULL COMMENT '目标知识库物理表名，仅从服务端注册表取值',
  target_ref VARCHAR(64) COLLATE utf8mb4_bin NULL
    COMMENT '目标词条稳定引用：各库标准编码或主键 ID（字符串）',
  target_name VARCHAR(192) NULL COMMENT '决策时的标准词条名称快照',
  publish_alias TINYINT UNSIGNED NOT NULL DEFAULT 0
    COMMENT '0 未发布；1 人工绑定现有词时，同时确认本词为该目标的正式别名',
  decided_at DATETIME(3) NULL COMMENT '最终决策生效时间',

  -- 审计
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统身份，由应用写入',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL COMMENT '最后更新人或系统身份，由应用写入',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最后更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '逻辑删除：0 未删除，删除时写入本行 ID',

  PRIMARY KEY (id),
  KEY ix_ops_kb_status (is_deleted,status,catalog,id),
  KEY ix_ops_kb_source (source_type,source_id,is_deleted,id),
  KEY ix_ops_kb_target (target_table,target_ref,is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci
  COMMENT='知识库运营词条：来源、流转、决定及归一目标';
