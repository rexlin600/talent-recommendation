-- 在目标业务库执行。升级期间停止旧版职位 API 和解析工作节点。
-- 已使用 2026-12-04 职位结构的旧库可执行本迁移。中断后可在同一库重跑。
-- 原批次表与全部尝试的原批次 ID 保留为归档表。新版代码仅从职位来源读取导入分组。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

DROP PROCEDURE IF EXISTS migrate_job_import_ledger;
DELIMITER //
CREATE PROCEDURE migrate_job_import_ledger()
migration: BEGIN
  DECLARE old_header BOOLEAN DEFAULT FALSE;
  DECLARE old_link BOOLEAN DEFAULT FALSE;
  DECLARE archived_header BOOLEAN DEFAULT FALSE;
  DECLARE archived_links BOOLEAN DEFAULT FALSE;
  DECLARE source_metadata INT DEFAULT 0;

  SELECT EXISTS (
    SELECT 1 FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_parse_batch'
  ) INTO old_header;
  SELECT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_parse_task'
        AND COLUMN_NAME = 'batch_id'
  ) INTO old_link;
  SELECT EXISTS (
    SELECT 1 FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'archive_job_parse_batch_20261205'
  ) INTO archived_header;
  SELECT EXISTS (
    SELECT 1 FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'archive_job_attempt_batch_20261205'
  ) INTO archived_links;
  SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_source'
      AND COLUMN_NAME IN ('import_batch_id', 'import_batch_key', 'import_batch_label', 'import_submitted_at')
    INTO source_metadata;

  IF NOT old_header AND NOT old_link AND source_metadata = 4 THEN
    LEAVE migration;
  END IF;
  IF NOT old_header OR archived_header OR source_metadata NOT IN (0, 4) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '无法识别职位导入批次的旧结构，未执行迁移。';
  END IF;
  IF NOT old_link THEN
    IF source_metadata <> 4 OR NOT archived_links THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '找不到旧批次关联归档，未继续迁移。';
    END IF;
    RENAME TABLE job_parse_batch TO archive_job_parse_batch_20261205;
    LEAVE migration;
  END IF;

  -- 一条来源只能有一个导入组。预检不兼容旧记录并保留原表供核对。
  IF EXISTS (
    SELECT 1 FROM job_parse_batch
      WHERE id <= 0 OR id >= 4611686018427387904
  ) OR EXISTS (
    SELECT 1 FROM job_parse_task t
      LEFT JOIN job_parse_batch b ON b.id = t.batch_id
      LEFT JOIN job_source s ON s.id = t.job_source_id
      LEFT JOIN job j ON j.id = s.job_id
      WHERE t.batch_id IS NOT NULL
        AND (b.id IS NULL OR j.id IS NULL OR b.tenant_id <> j.tenant_id)
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '旧批次存在越界 ID、缺失来源或跨租户关联。';
  END IF;

  IF EXISTS (
    SELECT 1 FROM job_parse_batch b
      WHERE b.is_deleted = 0
        AND NOT EXISTS (SELECT 1 FROM job_parse_task t WHERE t.batch_id = b.id)
  ) OR EXISTS (
    SELECT 1 FROM job_parse_task t
      LEFT JOIN job_parse_batch b ON b.id = t.batch_id
      GROUP BY t.job_source_id
      HAVING COUNT(DISTINCT CASE WHEN b.is_deleted = 0 THEN b.id END) > 1
        OR (
          COUNT(CASE WHEN b.is_deleted = 0 THEN 1 END) > 0
          AND COUNT(CASE WHEN t.is_deleted = 0 AND (b.id IS NULL OR b.is_deleted <> 0) THEN 1 END) > 0
        )
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '旧批次存在空批次或不能归入单一分组的来源。';
  END IF;

  IF source_metadata = 0 THEN
    ALTER TABLE job_source
      ADD COLUMN import_batch_id BIGINT NULL COMMENT '导入历史分组 ID' AFTER source_locator,
      ADD COLUMN import_batch_key VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '租户内导入幂等键' AFTER import_batch_id,
      ADD COLUMN import_batch_label VARCHAR(192) NULL COMMENT '导入分组名称' AFTER import_batch_key,
      ADD COLUMN import_submitted_at DATETIME(3) NULL COMMENT '导入批次提交时间' AFTER import_batch_label,
      ADD KEY idx_job_source_import_batch (import_batch_id, is_deleted, id),
      ADD KEY idx_job_source_import_key (import_batch_key, import_batch_id),
      ADD CONSTRAINT ck_job_source_import_metadata CHECK (
        (import_batch_id IS NULL AND import_batch_key IS NULL
          AND import_batch_label IS NULL AND import_submitted_at IS NULL)
        OR (import_batch_id IS NOT NULL AND import_batch_id > 0
          AND import_batch_key IS NOT NULL AND import_submitted_at IS NOT NULL)
      );
  END IF;

  IF EXISTS (
    SELECT 1 FROM job_source s
      JOIN job_parse_task t ON t.job_source_id = s.id
      JOIN job_parse_batch b ON b.id = t.batch_id AND b.is_deleted = 0
      WHERE s.import_batch_id IS NOT NULL
        AND (s.import_batch_id <> b.id
          OR NOT (BINARY s.import_batch_key <=> BINARY b.batch_key)
          OR NOT (s.import_batch_label <=> b.label)
          OR s.import_submitted_at <> b.created_at)
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '现有来源分组与旧批次冲突，未覆盖来源数据。';
  END IF;

  CREATE TABLE IF NOT EXISTS archive_job_attempt_batch_20261205 (
    parse_task_id BIGINT NOT NULL COMMENT '原解析任务 ID',
    job_source_id BIGINT NOT NULL COMMENT '原职位来源 ID',
    batch_id BIGINT NULL COMMENT '原解析批次 ID',
    PRIMARY KEY (parse_task_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci
    COMMENT='2026-12-05 职位尝试批次关系归档';

  INSERT INTO archive_job_attempt_batch_20261205 (parse_task_id, job_source_id, batch_id)
    SELECT t.id, t.job_source_id, t.batch_id
      FROM job_parse_task t
      LEFT JOIN archive_job_attempt_batch_20261205 a ON a.parse_task_id = t.id
      WHERE a.parse_task_id IS NULL;

  IF EXISTS (
    SELECT 1 FROM job_parse_task t
      LEFT JOIN archive_job_attempt_batch_20261205 a ON a.parse_task_id = t.id
      WHERE a.parse_task_id IS NULL OR a.job_source_id <> t.job_source_id
        OR NOT (a.batch_id <=> t.batch_id)
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '旧解析尝试关联尚未完整归档，保留原列。';
  END IF;

  UPDATE job_source s
    JOIN (
      SELECT t.job_source_id, MIN(b.id) AS batch_id
        FROM job_parse_task t
        JOIN job_parse_batch b ON b.id = t.batch_id AND b.is_deleted = 0
        GROUP BY t.job_source_id
    ) owner ON owner.job_source_id = s.id
    JOIN job_parse_batch b ON b.id = owner.batch_id
    SET s.import_batch_id = b.id,
        s.import_batch_key = b.batch_key,
        s.import_batch_label = b.label,
        s.import_submitted_at = b.created_at,
        s.updated_at = s.updated_at
    WHERE s.import_batch_id IS NULL;

  IF EXISTS (
    SELECT 1 FROM job_parse_task t
      JOIN job_parse_batch b ON b.id = t.batch_id AND b.is_deleted = 0
      JOIN job_source s ON s.id = t.job_source_id
      WHERE NOT (s.import_batch_id <=> b.id)
        OR NOT (BINARY s.import_batch_key <=> BINARY b.batch_key)
        OR NOT (s.import_batch_label <=> b.label)
        OR NOT (s.import_submitted_at <=> b.created_at)
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '旧批次尚未完整回填到职位来源，保留原列。';
  END IF;

  ALTER TABLE job_parse_task
    DROP INDEX idx_job_parse_task_batch,
    DROP COLUMN batch_id;
  RENAME TABLE job_parse_batch TO archive_job_parse_batch_20261205;
END//
DELIMITER ;
CALL migrate_job_import_ledger();
DROP PROCEDURE migrate_job_import_ledger;
