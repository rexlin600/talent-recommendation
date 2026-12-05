-- 前置版本为 2026-12-05-job-facts-portrait-split.sql。
-- 暂停职位写入和解析工作者后执行；迁移结束可重新执行本文件。
-- 当前输入复制到职位主档。各次解析快照保留输入和原件引用，旧来源表只作离线归档。

SET NAMES utf8mb4;
SET time_zone = '+08:00';

DROP PROCEDURE IF EXISTS migrate_job_input_consolidation;
DELIMITER //
CREATE PROCEDURE migrate_job_input_consolidation()
BEGIN
  DECLARE lock_name VARCHAR(64);
  DECLARE snapshot_count BIGINT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    DO RELEASE_LOCK(lock_name);
    RESIGNAL;
  END;

  SET lock_name = CONCAT('job-input-', LEFT(SHA2(DATABASE(), 256), 40));
  IF COALESCE(GET_LOCK(lock_name, 0), 0) <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '另一进程正在迁移职位输入。';
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_source'
  ) THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job' AND COLUMN_NAME = 'current_fact_version'
    ) OR EXISTS (
      SELECT 1 FROM information_schema.TABLES
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'archive_job_source_20261205'
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '请核对职位事实版本及来源表归档状态。';
    END IF;

    -- 已有来源编号保留在低位范围。新编号使用首次快照 ID 加 2^62。
    IF EXISTS (SELECT 1 FROM job_source WHERE id <= 0 OR id >= 4611686018427387904)
      OR EXISTS (SELECT 1 FROM job_parse_snapshot WHERE id <= 0 OR id >= 4611686018427387903)
      OR EXISTS (
        SELECT 1 FROM job_source s LEFT JOIN job j ON j.id = s.job_id WHERE j.id IS NULL
      ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '旧输入编号或职位归属异常，保留来源表供核查。';
    END IF;

    IF EXISTS (
      SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_parse_snapshot' AND COLUMN_NAME = 'job_source_id'
    ) THEN
      IF EXISTS (
        SELECT 1 FROM job_parse_snapshot p LEFT JOIN job_source s ON s.id = p.job_source_id
        WHERE s.id IS NULL
      ) OR EXISTS (
        SELECT 1 FROM job_source s WHERE NOT EXISTS (
          SELECT 1 FROM job_parse_snapshot p WHERE p.job_source_id = s.id
        )
      ) OR EXISTS (
        SELECT 1 FROM job_fact f
        LEFT JOIN job_parse_snapshot p ON p.id = f.parse_snapshot_id
        LEFT JOIN job_source s ON s.id = p.job_source_id AND s.job_id = f.job_id
        WHERE s.id IS NULL
      ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '旧来源、快照和职位事实归属不完整，保留旧表供核查。';
      END IF;
    END IF;

    IF EXISTS (
      SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job' AND COLUMN_NAME = 'latest_source_id'
    ) THEN
      IF EXISTS (
        SELECT 1 FROM job j LEFT JOIN job_source s
          ON s.id = j.latest_source_id AND s.job_id = j.id
        WHERE j.latest_source_id IS NOT NULL AND (s.id IS NULL OR s.is_deleted <> 0)
      ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '职位上的当前来源缺失、已删除或不属于该职位。';
      END IF;
      ALTER TABLE job
        CHANGE COLUMN latest_source_id current_input_id BIGINT NULL COMMENT '当前输入编号，与其历史解析快照归为一组',
        ADD COLUMN source_version VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '当前来源版本' AFTER current_input_id,
        ADD COLUMN source_sequence BIGINT UNSIGNED NULL COMMENT '来源序号' AFTER source_version,
        ADD COLUMN ingest_method TINYINT UNSIGNED NULL COMMENT '接入方式 1 手工录入、2 上传文件、3 按外部 ID 拉取、4 API 推送、5 批量导入' AFTER source_sequence,
        ADD COLUMN source_url VARCHAR(1024) NULL COMMENT '来源链接' AFTER ingest_method,
        ADD COLUMN source_locator JSON NULL COMMENT '来源定位' AFTER source_url,
        ADD COLUMN source_updated_at DATETIME(3) NULL COMMENT '来源更新时间' AFTER source_locator,
        ADD COLUMN received_at DATETIME(3) NULL COMMENT '接收时间' AFTER source_updated_at,
        ADD COLUMN jd_text MEDIUMTEXT NULL COMMENT '当前 JD 原文或完整提取检查点' AFTER received_at,
        ADD COLUMN file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '当前文件 ID' AFTER jd_text,
        ADD COLUMN file_name VARCHAR(256) NULL COMMENT '原始文件名称' AFTER file_id,
        ADD COLUMN mime_type VARCHAR(128) NULL COMMENT '原件 MIME 类型' AFTER file_name,
        ADD COLUMN file_extension VARCHAR(32) NULL COMMENT '文件后缀' AFTER mime_type,
        ADD COLUMN size_bytes BIGINT UNSIGNED NULL COMMENT '原件字节数' AFTER file_extension,
        ADD COLUMN structured_content JSON NULL COMMENT '手工结构化输入或提取检查点元数据' AFTER size_bytes,
        ADD COLUMN sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '当前输入的 SHA-256 摘要' AFTER structured_content,
        ADD COLUMN title VARCHAR(192) NULL COMMENT '当前档案中的职位名称' AFTER current_fact_version,
        ADD COLUMN company_name VARCHAR(192) NULL COMMENT '当前档案中的用人单位' AFTER title,
        ADD COLUMN work_city VARCHAR(128) NULL COMMENT '当前档案中的工作城市' AFTER company_name,
        ADD KEY idx_job_file (file_id),
        COMMENT='岗位主档、当前输入原文与结构化摘要';
    END IF;

    IF EXISTS (
      SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_parse_snapshot' AND COLUMN_NAME = 'job_source_id'
    ) THEN
      ALTER TABLE job_parse_snapshot
        ADD COLUMN job_id BIGINT NULL COMMENT '职位 ID' AFTER parse_task_id,
        CHANGE COLUMN job_source_id input_id BIGINT NOT NULL COMMENT '同一份职位输入的稳定编号' AFTER job_id,
        ADD COLUMN source_version VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '输入版本' AFTER input_id,
        ADD COLUMN source_sequence BIGINT UNSIGNED NULL COMMENT '来源序号' AFTER source_version,
        ADD COLUMN ingest_method TINYINT UNSIGNED NULL COMMENT '接入方式' AFTER source_sequence,
        ADD COLUMN source_url VARCHAR(1024) NULL COMMENT '来源链接' AFTER ingest_method,
        ADD COLUMN source_locator JSON NULL COMMENT '来源定位' AFTER source_url,
        ADD COLUMN source_updated_at DATETIME(3) NULL COMMENT '来源更新时间' AFTER source_locator,
        ADD COLUMN received_at DATETIME(3) NULL COMMENT '原输入接收时间' AFTER source_updated_at,
        ADD COLUMN input_text MEDIUMTEXT NULL COMMENT '历史输入原文或完整提取检查点' AFTER received_at,
        ADD COLUMN file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '该输入的文件 ID' AFTER input_text,
        ADD COLUMN file_name VARCHAR(256) NULL COMMENT '原始文件名称' AFTER file_id,
        ADD COLUMN mime_type VARCHAR(128) NULL COMMENT '原件 MIME 类型' AFTER file_name,
        ADD COLUMN file_extension VARCHAR(32) NULL COMMENT '文件后缀' AFTER mime_type,
        ADD COLUMN size_bytes BIGINT UNSIGNED NULL COMMENT '原件字节数' AFTER file_extension,
        ADD COLUMN structured_content JSON NULL COMMENT '手工结构化输入或提取检查点元数据' AFTER size_bytes,
        ADD COLUMN sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '输入的 SHA-256 摘要' AFTER structured_content,
        MODIFY COLUMN raw_text MEDIUMTEXT NULL COMMENT '本次解析结果留存的正文，保留历史输出原貌',
        DROP KEY uk_job_parse_snapshot_attempt,
        ADD UNIQUE KEY uk_job_parse_snapshot_attempt (job_id, input_id, attempt_no),
        DROP KEY idx_job_parse_snapshot_task,
        ADD KEY idx_job_parse_snapshot_task (parse_task_id, is_deleted, input_id, attempt_no),
        ADD KEY idx_job_parse_snapshot_input_version (job_id, source_version, attempt_no),
        ADD KEY idx_job_parse_snapshot_input (input_id, is_deleted, attempt_no);
    END IF;

    SELECT COUNT(*) INTO snapshot_count FROM job_parse_snapshot;
    START TRANSACTION;
    UPDATE job_parse_snapshot p JOIN job_source s ON s.id = p.input_id
    SET p.job_id = s.job_id,
        p.source_version = s.source_version,
        p.source_sequence = s.source_sequence,
        p.ingest_method = s.ingest_method,
        p.source_url = s.source_url,
        p.source_locator = s.source_locator,
        p.source_updated_at = s.source_updated_at,
        p.received_at = s.received_at,
        p.input_text = COALESCE(
          s.jd_text,
          CASE WHEN s.file_id IS NOT NULL
            AND JSON_TYPE(JSON_EXTRACT(s.structured_content, '$.raw_text')) = 'STRING'
          THEN JSON_UNQUOTE(JSON_EXTRACT(s.structured_content, '$.raw_text')) END,
          p.raw_text
        ),
        p.file_id = s.file_id,
        p.file_name = s.file_name,
        p.mime_type = s.mime_type,
        p.file_extension = s.file_extension,
        p.size_bytes = s.size_bytes,
        p.structured_content = s.structured_content,
        p.sha256 = s.sha256,
        p.is_deleted = GREATEST(p.is_deleted, s.is_deleted),
        p.updated_at = p.updated_at;

    UPDATE job j JOIN job_source s ON s.id = j.current_input_id AND s.job_id = j.id
    SET j.source_version = s.source_version,
        j.source_sequence = s.source_sequence,
        j.ingest_method = s.ingest_method,
        j.source_url = s.source_url,
        j.source_locator = s.source_locator,
        j.source_updated_at = s.source_updated_at,
        j.received_at = s.received_at,
        j.jd_text = COALESCE(
          s.jd_text,
          CASE WHEN s.file_id IS NOT NULL
            AND JSON_TYPE(JSON_EXTRACT(s.structured_content, '$.raw_text')) = 'STRING'
          THEN JSON_UNQUOTE(JSON_EXTRACT(s.structured_content, '$.raw_text')) END,
          (SELECT p.input_text FROM job_parse_snapshot p
           WHERE p.job_id = j.id AND p.input_id = j.current_input_id
             AND p.is_deleted = 0 AND p.input_text IS NOT NULL
           ORDER BY (p.status = 3) DESC, p.attempt_no DESC LIMIT 1)
        ),
        j.file_id = s.file_id,
        j.file_name = s.file_name,
        j.mime_type = s.mime_type,
        j.file_extension = s.file_extension,
        j.size_bytes = s.size_bytes,
        j.structured_content = s.structured_content,
        j.sha256 = s.sha256,
        j.updated_at = j.updated_at;

    UPDATE job j
    LEFT JOIN job_fact current_fact
      ON current_fact.job_id = j.id AND current_fact.fact_version = j.current_fact_version
        AND current_fact.state = 2 AND current_fact.is_deleted = 0
    LEFT JOIN job_fact draft ON draft.id = (
      SELECT f.id FROM job_fact f
      JOIN job_parse_snapshot p ON p.id = f.parse_snapshot_id
      JOIN job_parse_task t ON t.id = p.parse_task_id
      WHERE f.job_id = j.id AND f.state = 1 AND f.is_deleted = 0
        AND f.base_fact_version <=> j.current_fact_version
        AND p.job_id = j.id AND p.input_id = j.current_input_id
        AND p.is_deleted = 0 AND t.is_deleted = 0
      ORDER BY f.fact_version DESC LIMIT 1
    )
    SET j.title = CASE WHEN current_fact.id IS NOT NULL THEN current_fact.title ELSE draft.title END,
        j.company_name = CASE WHEN current_fact.id IS NOT NULL THEN current_fact.company_name ELSE draft.company_name END,
        j.work_city = CASE WHEN current_fact.id IS NOT NULL THEN current_fact.work_city ELSE draft.work_city END,
        j.updated_at = j.updated_at;

    IF snapshot_count <> (SELECT COUNT(*) FROM job_parse_snapshot) OR EXISTS (
      SELECT 1 FROM job_parse_snapshot p LEFT JOIN job_source s ON s.id = p.input_id
      WHERE s.id IS NULL OR NOT (p.job_id <=> s.job_id)
        OR NOT (BINARY p.sha256 <=> BINARY s.sha256)
        OR NOT (BINARY p.file_id <=> BINARY s.file_id)
        OR NOT (BINARY p.source_version <=> BINARY s.source_version)
        OR NOT (p.structured_content <=> s.structured_content)
        OR NOT (BINARY p.input_text <=> BINARY COALESCE(
          s.jd_text,
          CASE WHEN s.file_id IS NOT NULL
            AND JSON_TYPE(JSON_EXTRACT(s.structured_content, '$.raw_text')) = 'STRING'
          THEN JSON_UNQUOTE(JSON_EXTRACT(s.structured_content, '$.raw_text')) END,
          p.raw_text
        ))
    ) OR EXISTS (
      SELECT 1 FROM job j LEFT JOIN job_source s ON s.id = j.current_input_id AND s.job_id = j.id
      WHERE j.current_input_id IS NOT NULL
        AND (s.id IS NULL OR s.is_deleted <> 0
          OR NOT (BINARY j.sha256 <=> BINARY s.sha256)
          OR NOT (BINARY j.file_id <=> BINARY s.file_id)
          OR NOT (BINARY j.source_version <=> BINARY s.source_version)
          OR NOT (j.structured_content <=> s.structured_content)
          OR (s.jd_text IS NOT NULL AND NOT (BINARY j.jd_text <=> BINARY s.jd_text)))
    ) OR EXISTS (
      SELECT 1 FROM job_fact f LEFT JOIN job_parse_snapshot p
        ON p.id = f.parse_snapshot_id AND p.job_id = f.job_id
      WHERE p.id IS NULL
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '职位输入迁移验证失败，来源表保留。';
    END IF;
    COMMIT;

    IF EXISTS (
      SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_parse_snapshot'
        AND COLUMN_NAME = 'job_id' AND IS_NULLABLE = 'YES'
    ) THEN
      ALTER TABLE job_parse_snapshot
        MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '职位 ID',
        MODIFY COLUMN source_version VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '输入版本',
        MODIFY COLUMN ingest_method TINYINT UNSIGNED NOT NULL COMMENT '接入方式',
        MODIFY COLUMN received_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '原输入接收时间',
        MODIFY COLUMN sha256 CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '输入的 SHA-256 摘要';
    END IF;
    RENAME TABLE job_source TO archive_job_source_20261205;
  ELSEIF NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job' AND COLUMN_NAME = 'current_input_id'
  ) OR NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_parse_snapshot' AND COLUMN_NAME = 'input_text'
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '当前库缺少职位旧来源或已合并的输入结构。';
  END IF;

  DO RELEASE_LOCK(lock_name);
END//
DELIMITER ;

CALL migrate_job_input_consolidation();
DROP PROCEDURE migrate_job_input_consolidation;
