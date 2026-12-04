-- 共用业务表建表脚本 适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- domain 区分业务域 subject_id 在所属业务域内解释。
-- alembic_version 由 Alembic 维护，记录当前数据库迁移版本。
-- 连接时选择目标业务库。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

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
  talent_id BIGINT NOT NULL,
  generation BIGINT UNSIGNED NOT NULL DEFAULT 1,
  applied_generation BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '词法索引已应用的代次',
  vector_applied_generation BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '向量索引已应用的代次',
  next_check_on DATE,
  retry_at DATETIME(3),
  failures SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  vector_retry_at DATETIME(3),
  vector_failures SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (talent_id),
  KEY idx_sys_talent_search_due (next_check_on),
  KEY idx_sys_talent_search_retry (retry_at, updated_at),
  KEY idx_sys_talent_vector_retry (vector_retry_at, updated_at)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='人才检索索引同步状态，记录待办版本、失败重试和到期复查' COLLATE utf8mb4_0900_ai_ci;
