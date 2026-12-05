-- Apply after the independent job portrait schema. Existing records retain portrait ID 0.
SET NAMES utf8mb4;

DROP PROCEDURE IF EXISTS migrate_recommend_job_portrait;
DELIMITER $$
CREATE PROCEDURE migrate_recommend_job_portrait()
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'recommend_window' AND COLUMN_NAME = 'job_portrait_id'
  ) THEN
    ALTER TABLE recommend_window
      ADD COLUMN job_portrait_id BIGINT NOT NULL DEFAULT 0
        COMMENT '固定的岗位画像 ID，0 表示历史窗口' AFTER job_version;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'talent_job_match' AND COLUMN_NAME = 'job_portrait_id'
  ) THEN
    ALTER TABLE talent_job_match
      ADD COLUMN job_portrait_id BIGINT NOT NULL DEFAULT 0
        COMMENT '生成时固定的岗位画像 ID，0 表示历史记录' AFTER job_version;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'talent_job_match' AND INDEX_NAME = 'uk_talent_job_match'
      AND COLUMN_NAME = 'job_portrait_id'
  ) THEN
    ALTER TABLE talent_job_match DROP INDEX uk_talent_job_match,
      ADD UNIQUE KEY uk_talent_job_match (
        job_id, talent_id, job_version, job_portrait_id, profile_version, model_version, is_deleted
      );
  END IF;
END$$
DELIMITER ;
CALL migrate_recommend_job_portrait();
DROP PROCEDURE migrate_recommend_job_portrait;
