-- 发布版本由两个存储分别确认，表内不存正文和向量。
CREATE TABLE IF NOT EXISTS sys_search_publication (
  domain VARCHAR(16) NOT NULL,
  tenant_id BIGINT UNSIGNED NOT NULL,
  entity_id BIGINT NOT NULL,
  source_key CHAR(64) NOT NULL COMMENT '当前已发布文档的来源摘要',
  observed_key CHAR(64) NULL COMMENT '最近一次已核对的来源摘要',
  material_hash CHAR(64) NULL COMMENT '排除发布标记后的有效内容摘要',
  source_generation BIGINT UNSIGNED NOT NULL,
  generation BIGINT NOT NULL,
  withdrawn BOOL NOT NULL,
  es_generation BIGINT NOT NULL DEFAULT 0,
  es_status VARCHAR(16) NOT NULL,
  vector_generation BIGINT NOT NULL DEFAULT 0,
  vector_status VARCHAR(16) NOT NULL,
  vector_count INTEGER UNSIGNED NOT NULL,
  failures SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  retry_at DATETIME(3),
  last_error VARCHAR(96),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (domain, tenant_id, entity_id),
  KEY idx_search_pending (vector_status, retry_at, updated_at)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='各域检索发布进度和可重试的向量交付记录' COLLATE utf8mb4_0900_ai_ci;
