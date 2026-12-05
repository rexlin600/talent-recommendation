-- 已有简历库升级。旧记录的招生方式默认为未知，保留原档案信息。
SET NAMES utf8mb4;

DROP PROCEDURE IF EXISTS migrate_resume_education_admission;
DELIMITER //
CREATE PROCEDURE migrate_resume_education_admission()
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='resume_education'
      AND COLUMN_NAME='is_unified_admission'
  ) THEN
    ALTER TABLE resume_education
      ADD COLUMN is_unified_admission TINYINT UNSIGNED NOT NULL DEFAULT 2
        COMMENT '招生方式 0 非统招、1 统招、2 未知' AFTER is_full_time,
      ADD CONSTRAINT ck_resume_education_is_unified_admission
        CHECK (is_unified_admission IN (0, 1, 2));
  ELSEIF NOT EXISTS (
    SELECT 1 FROM information_schema.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='resume_education'
      AND CONSTRAINT_NAME='ck_resume_education_is_unified_admission'
  ) THEN
    ALTER TABLE resume_education
      ADD CONSTRAINT ck_resume_education_is_unified_admission
        CHECK (is_unified_admission IN (0, 1, 2));
  END IF;
END//
DELIMITER ;

CALL migrate_resume_education_admission();
DROP PROCEDURE migrate_resume_education_admission;
