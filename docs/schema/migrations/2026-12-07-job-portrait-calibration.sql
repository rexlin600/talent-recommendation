-- 选择业务库后执行。增量按表提交，重跑时复用已加的列。
SET NAMES utf8mb4;

DROP PROCEDURE IF EXISTS add_job_portrait_calibration;
DELIMITER $$
CREATE PROCEDURE add_job_portrait_calibration()
BEGIN
  DECLARE evidence_check VARCHAR(64);
  DECLARE calibration_columns INT;

  SELECT COUNT(*) INTO calibration_columns FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_portrait_condition'
    AND COLUMN_NAME IN ('priority', 'enabled', 'rule', 'adjustment');

  IF calibration_columns = 0 THEN
    -- 部分旧库由 MySQL 自动命名证据约束。
    SELECT MAX(c.CONSTRAINT_NAME) INTO evidence_check
    FROM information_schema.TABLE_CONSTRAINTS t
    JOIN information_schema.CHECK_CONSTRAINTS c
      ON c.CONSTRAINT_SCHEMA = t.CONSTRAINT_SCHEMA AND c.CONSTRAINT_NAME = t.CONSTRAINT_NAME
    WHERE t.TABLE_SCHEMA = DATABASE() AND t.TABLE_NAME = 'job_portrait_condition'
      AND LOWER(c.CHECK_CLAUSE) LIKE '%json_length%';
    IF evidence_check IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '请核对岗位画像条件的历史证据约束。';
    END IF;

    SET @portrait_calibration_ddl = CONCAT(
      'ALTER TABLE job_portrait_condition DROP CHECK `', evidence_check, '`, ',
      'ADD COLUMN priority TINYINT UNSIGNED NOT NULL DEFAULT 2 COMMENT ''优先级 1 补充、2 常规、3 高'' AFTER evidence, ',
      'ADD COLUMN enabled TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT ''条件启用状态 0 已停用、1 启用'' AFTER priority, ',
      'ADD COLUMN rule JSON NULL COMMENT ''结构化复合条件及经历范围'' AFTER enabled, ',
      'ADD COLUMN adjustment JSON NULL COMMENT ''人工修改、原始条件及审计信息'' AFTER rule, ',
      'ADD CONSTRAINT ck_job_portrait_condition_priority CHECK (priority IN (1, 2, 3)), ',
      'ADD CONSTRAINT ck_job_portrait_calibration_evidence ',
      'CHECK (JSON_TYPE(evidence) = ''ARRAY'' AND (JSON_LENGTH(evidence) > 0 OR adjustment IS NOT NULL))'
    );
    PREPARE portrait_calibration_ddl FROM @portrait_calibration_ddl;
    EXECUTE portrait_calibration_ddl;
    DEALLOCATE PREPARE portrait_calibration_ddl;
  ELSEIF calibration_columns <> 4 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '岗位画像条件的列仅完成部分升级，请核对表结构。';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_portrait_build' AND COLUMN_NAME = 'base_build_id'
  ) THEN
    ALTER TABLE job_portrait_build
      ADD COLUMN base_build_id BIGINT NULL COMMENT '人工生效版本所依据的 AI 构建 ID' AFTER facts_token;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'recommend_window' AND COLUMN_NAME = 'replacement_window_id'
  ) THEN
    ALTER TABLE recommend_window
      ADD COLUMN replacement_window_id BIGINT NULL COMMENT '同一档案按新生效画像重算的推荐窗口 ID' AFTER job_portrait_id;
  END IF;
END$$
DELIMITER ;
CALL add_job_portrait_calibration();
DROP PROCEDURE add_job_portrait_calibration;
