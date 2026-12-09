-- 共用业务表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- domain 区分业务域 subject_id 在所属业务域内解释。
-- 连接时选择目标业务库。

-- 导出任务记录状态、重试来源、领取租约与产物。
CREATE TABLE sys_export (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  domain VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '业务域 resume 简历，预留 job 职位、talent 人才',
  kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '导出格式 xlsx Excel 表格、zip 原件压缩包',
  status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '任务状态 pending 待执行、running 执行中、ready 已生成、failed 失败',
  retry_of BIGINT NULL COMMENT '原导出任务 ID',
  item_count SMALLINT UNSIGNED NOT NULL COMMENT '导出条目数',
  locked_by CHAR(32) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '领取任务的租约令牌',
  lease_expire_at DATETIME(3) NULL COMMENT '租约到期时间',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '导出产物的对象存储键',
  size_bytes BIGINT UNSIGNED NULL COMMENT '导出产物字节数',
  finished_at DATETIME(3) NULL COMMENT '任务结束时间',
  error_message VARCHAR(1000) NULL COMMENT '失败说明',
  created_by VARCHAR(64) NOT NULL COMMENT '申请人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '申请时间',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最近更新时间',
  PRIMARY KEY (id),
  KEY idx_sys_export_domain (domain, id),
  KEY idx_sys_export_pick (domain, status, lease_expire_at, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='跨业务域异步导出任务';

-- 受理时固定导出顺序和输入。结构化导出使用密文 原件导出使用文件引用。
CREATE TABLE sys_export_item (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  export_id BIGINT NOT NULL COMMENT '导出任务 ID',
  ordinal SMALLINT UNSIGNED NOT NULL COMMENT '导出顺序 从 1 开始',
  subject_id BIGINT NOT NULL COMMENT '所属业务域内的对象 ID',
  payload_cipher MEDIUMBLOB NULL COMMENT '受理时固定的结构化资料密文',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '原件文件 ID',
  file_name VARCHAR(256) NULL COMMENT '原件名称',
  PRIMARY KEY (id),
  UNIQUE KEY uk_sys_export_item_ordinal (export_id, ordinal)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='导出任务的有序输入清单';

-- 按业务域和对象记录操作动作、原因、人员与时间。
CREATE TABLE sys_operation_log (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  domain VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '业务域 resume 简历，预留 job 职位、talent 人才',
  subject_id BIGINT NOT NULL COMMENT '所属业务域内的对象 ID',
  action VARCHAR(64) NOT NULL COMMENT '操作动作名称，如修改简历资料、确认档案并归属人才',
  reason VARCHAR(1000) NULL COMMENT '操作原因',
  created_by VARCHAR(64) NOT NULL COMMENT '操作人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '操作时间',
  PRIMARY KEY (id),
  KEY idx_sys_operation_subject (domain, subject_id, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='跨业务域操作日志';

CREATE TABLE sys_talent_search_refresh (
  talent_id BIGINT NOT NULL COMMENT '所属人才档案 ID',
  generation BIGINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '需同步到检索索引的目标代次',
  applied_generation BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '词法索引已应用的代次',
  vector_applied_generation BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '向量索引已应用的代次',
  next_check_on DATE COMMENT '人才检索索引下次需要按日期重查的时间',
  retry_at DATETIME(3) COMMENT '词法索引失败后最早可重试时间',
  failures SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '词法索引连续同步失败次数',
  vector_retry_at DATETIME(3) COMMENT '向量索引失败后最早可重试时间',
  vector_failures SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '向量索引连续同步失败次数',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最后更新时间',
  PRIMARY KEY (talent_id),
  KEY idx_sys_talent_search_due (next_check_on),
  KEY idx_sys_talent_search_retry (retry_at, updated_at),
  KEY idx_sys_talent_vector_retry (vector_retry_at, updated_at)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='人才检索索引同步状态，记录待办版本、失败重试和到期复查' COLLATE utf8mb4_0900_ai_ci;

-- 一次上传、粘贴或人工接入形成一个解析批次。进度按每份输入的最新尝试汇总。
CREATE TABLE parse_task (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '解析批次主键',
  batch_type TINYINT UNSIGNED NOT NULL COMMENT '批次类型 1 简历、2 岗位',
  tenant_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '租户 ID',
  batch_key VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '上传幂等键，单份录入可为空',
  batch_status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '批次状态 1 已提交、2 处理中、3 全部成功、4 全部失败、5 部分成功或有取消、6 全部取消',
  total_count INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '计入批次的输入数',
  succeeded_count INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '最近尝试成功数',
  failed_count INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '最近尝试失败数，不含取消',
  running_count INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '用于计算批次进度的执行中数量',
  cancelled_count INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '用于区分失败和取消的执行已取消数量',
  batch_label VARCHAR(192) NULL COMMENT '批次展示名称',
  submitted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '批次提交时间',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_parse_task_type_id (batch_type, id),
  CONSTRAINT ck_parse_task_type CHECK (batch_type IN (1, 2)),
  UNIQUE KEY uk_parse_task_key (batch_type, tenant_id, batch_key),
  KEY idx_parse_task_submitted (batch_type, tenant_id, is_deleted, submitted_at, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历与岗位的解析批次任务';

-- 每份输入的一次解析对应一条快照。重试沿用输入编号，历史输入及原件引用按次留存。
CREATE TABLE parse_snapshot (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '单份文档解析快照主键',
  batch_type TINYINT UNSIGNED NOT NULL COMMENT '批次类型 1 简历、2 岗位，与所属批次一致',
  parse_task_id BIGINT NOT NULL COMMENT '解析批次 ID',
  instance_id BIGINT NOT NULL COMMENT '实例 ID：简历或岗位 ID，由批次类型区分',
  input_id BIGINT NOT NULL COMMENT '同一份输入的稳定编号',
  source_version VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '岗位输入版本；简历可为空',
  source_sequence BIGINT UNSIGNED NULL COMMENT '来源序号',
  ingest_method TINYINT UNSIGNED NOT NULL COMMENT '接入方式：简历 1 手动上传、2 平台下载、3 自动化抓取、4 新媒体线索、5 其他；岗位 1 手工录入、2 上传文件、3 外部拉取、4 API 推送、5 批量导入',
  source_url VARCHAR(1024) NULL COMMENT '来源链接',
  source_locator JSON NULL COMMENT '来源定位',
  source_updated_at DATETIME(3) NULL COMMENT '来源更新时间',
  received_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '原输入接收时间',
  input_text MEDIUMTEXT NULL COMMENT '历史输入原文或完整提取检查点',
  file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '该输入的文件 ID',
  file_name VARCHAR(256) NULL COMMENT '原始文件名称',
  mime_type VARCHAR(128) NULL COMMENT '原件 MIME 类型',
  file_extension VARCHAR(32) NULL COMMENT '文件后缀',
  size_bytes BIGINT UNSIGNED NULL COMMENT '原件字节数',
  structured_content JSON NULL COMMENT '手工结构化输入或提取检查点元数据',
  sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '输入的 SHA-256 摘要',
  attempt_no INT UNSIGNED NOT NULL DEFAULT 1 COMMENT '来源内尝试序号',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '执行状态 1 待执行、2 执行中、3 成功、4 失败、5 已取消',
  parser_version VARCHAR(64) NULL COMMENT '原文抽取或映射规则版本，未选定可为空',
  model_version VARCHAR(64) NULL COMMENT '映射模型版本',
  locked_by VARCHAR(64) NULL COMMENT '租约持有者',
  lease_expire_at DATETIME(3) NULL COMMENT '租约到期时间',
  retry_at DATETIME(3) NULL COMMENT '最早重试时间',
  target_revision INT UNSIGNED NULL COMMENT '重试目标简历档案修订号',
  started_at DATETIME(3) NULL COMMENT '开始时间',
  finished_at DATETIME(3) NULL COMMENT '结束时间',
  failure_code VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '失败原因编码',
  failure_reason VARCHAR(1000) NULL COMMENT '失败说明',
  raw_text MEDIUMTEXT NULL COMMENT '本次解析结果留存的正文，保留历史输出原貌',
  parsed_json JSON NULL COMMENT '该次解析结果，未完成时可为空',
  field_confidence JSON NULL COMMENT '字段置信度',
  quality_status TINYINT UNSIGNED NULL COMMENT '质量状态 1 通过、2 待复核、3 阻断、NULL 未记录或不能确认',
  quality_findings JSON NULL COMMENT '质量问题',
  evidence_context_id BIGINT NULL COMMENT '旧简历证据的加密上下文编号；新记录为空并使用当前快照主键',
  has_result TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '简历检查点或结果已保存 0 否、1 是；岗位结果由执行状态决定',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  CONSTRAINT fk_parse_snapshot_batch FOREIGN KEY (batch_type,parse_task_id) REFERENCES parse_task(batch_type,id),
  UNIQUE KEY uk_parse_snapshot_attempt (batch_type, instance_id, input_id, attempt_no),
  KEY idx_parse_snapshot_task (batch_type, parse_task_id, is_deleted, input_id, attempt_no),
  KEY idx_parse_snapshot_pick (batch_type, status, is_deleted, lease_expire_at, id),
  KEY idx_parse_snapshot_input_version (batch_type, instance_id, source_version, attempt_no),
  KEY idx_parse_snapshot_input (batch_type, input_id, is_deleted, attempt_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历与岗位共用的解析快照、结果和执行详情';
