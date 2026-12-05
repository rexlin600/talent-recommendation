-- 继十章节迁移执行。暂停岗位写入及解析、画像、推荐执行器，并先备份数据库。
-- 变更前构造暂存表，校验后一次换表。迁移完成后由部署备份提供回滚。
SET NAMES utf8mb4;
SET time_zone = '+08:00';

DROP PROCEDURE IF EXISTS migrate_job_latest;
DROP PROCEDURE IF EXISTS migrate_job_latest_stage;
DROP PROCEDURE IF EXISTS migrate_job_latest_chapter;

DELIMITER //
CREATE PROCEDURE migrate_job_latest_stage(IN table_name VARCHAR(64))
BEGIN
  SET @latest_sql = CONCAT('DROP TABLE IF EXISTS stage_latest_', table_name);
  PREPARE latest_stmt FROM @latest_sql;
  EXECUTE latest_stmt;
  DEALLOCATE PREPARE latest_stmt;

  SET @latest_sql = CONCAT('CREATE TABLE stage_latest_', table_name, ' LIKE ', table_name);
  PREPARE latest_stmt FROM @latest_sql;
  EXECUTE latest_stmt;
  DEALLOCATE PREPARE latest_stmt;

  SET @latest_sql = CONCAT('INSERT INTO stage_latest_', table_name, ' SELECT * FROM ', table_name);
  PREPARE latest_stmt FROM @latest_sql;
  EXECUTE latest_stmt;
  DEALLOCATE PREPARE latest_stmt;

  SET @latest_sql = CONCAT('ALTER TABLE stage_latest_', table_name, ' AUTO_INCREMENT=',
    (SELECT COALESCE(AUTO_INCREMENT, 1) FROM information_schema.TABLES t
     WHERE t.TABLE_SCHEMA=DATABASE() AND t.TABLE_NAME=table_name));
  PREPARE latest_stmt FROM @latest_sql;
  EXECUTE latest_stmt;
  DEALLOCATE PREPARE latest_stmt;

  SET @latest_renames = CONCAT_WS(', ', @latest_renames, CONCAT(table_name, ' TO retired_latest_', table_name,
    ', stage_latest_', table_name, ' TO ', table_name));
  SET @latest_retired = CONCAT_WS(', ', @latest_retired, CONCAT('retired_latest_', table_name));
END//

-- 只为存在较新草稿的岗位重建章节，其余岗位的物理行及主键保持原样。
-- 一对一章节字段来自 profile 对象、details 中的单项，或两者的组合。
CREATE PROCEDURE migrate_job_latest_chapter(
  IN table_name VARCHAR(64), IN profile_fields TEXT, IN child_table VARCHAR(64), IN detail_rows BOOLEAN
)
BEGIN
  DECLARE target_columns TEXT;
  DECLARE source_columns TEXT;
  DECLARE join_details TEXT;
  DECLARE has_content TEXT;

  CALL migrate_job_latest_stage(table_name);
  SET @latest_sql = CONCAT('DELETE c FROM stage_latest_', table_name,
    ' c JOIN latest_job_draft d ON d.job_id=c.job_id');
  PREPARE latest_stmt FROM @latest_sql;
  EXECUTE latest_stmt;
  DEALLOCATE PREPARE latest_stmt;

  SELECT GROUP_CONCAT(CONCAT('`', col.COLUMN_NAME, '`') ORDER BY col.ORDINAL_POSITION),
         GROUP_CONCAT(
           CASE col.DATA_TYPE
             WHEN 'json' THEN CONCAT('NULLIF(', col.extract_value, ', CAST(''null'' AS JSON))')
             WHEN 'tinyint' THEN CONCAT(
               'CASE JSON_UNQUOTE(', col.extract_value, ') WHEN ''true'' THEN ''1'' WHEN ''false'' THEN ''0'' ',
               'ELSE JSON_UNQUOTE(NULLIF(', col.extract_value, ', CAST(''null'' AS JSON))) END')
             ELSE CONCAT('JSON_UNQUOTE(NULLIF(', col.extract_value, ', CAST(''null'' AS JSON)))')
           END
           ORDER BY col.ORDINAL_POSITION)
    INTO target_columns, source_columns
  FROM (
    SELECT c.COLUMN_NAME, c.ORDINAL_POSITION, c.DATA_TYPE,
           CONCAT('JSON_EXTRACT(',
             CASE
               WHEN FIND_IN_SET(c.COLUMN_NAME, profile_fields) > 0 THEN 'd.profile, ''$.'
               WHEN detail_rows THEN 'entries.detail, ''$.'
               ELSE CONCAT('d.details, ''$.', table_name, '[0].')
             END, c.COLUMN_NAME, ''')') AS extract_value
    FROM information_schema.COLUMNS c
    WHERE c.TABLE_SCHEMA=DATABASE() AND c.TABLE_NAME=table_name
      AND c.COLUMN_NAME NOT IN ('id','job_id','created_by','created_at','updated_by','updated_at','is_deleted')
  ) col;

  SET join_details = IF(detail_rows,
    CONCAT(' JOIN JSON_TABLE(d.details, ''$.', table_name,
      '[*]'' COLUMNS(position FOR ORDINALITY, detail JSON PATH ''$'')) entries ON TRUE'),
    '');
  SET has_content = IF(detail_rows, 'TRUE', CONCAT(
    'COALESCE(JSON_LENGTH(d.details, ''$.', table_name, '''), 0) > 0',
    IF(child_table IS NULL, '', CONCAT(' OR COALESCE(JSON_LENGTH(d.details, ''$.', child_table, '''), 0) > 0')),
    IF(profile_fields='', '', CONCAT(' OR COALESCE(', source_columns, ', NULL) IS NOT NULL'))));
  SET @latest_sql = CONCAT('INSERT INTO stage_latest_', table_name,
    ' (job_id,created_by,updated_by,', target_columns, ') SELECT d.job_id,d.actor,d.actor,',
    source_columns, ' FROM latest_job_draft d', join_details, ' WHERE ', has_content,
    ' ORDER BY d.job_id', IF(detail_rows, ', entries.position', ''));
  PREPARE latest_stmt FROM @latest_sql;
  EXECUTE latest_stmt;
  DEALLOCATE PREPARE latest_stmt;
END//

CREATE PROCEDURE migrate_job_latest()
migration: BEGIN
  DECLARE lock_name VARCHAR(64);
  DECLARE snapshot_check VARCHAR(64);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    DO RELEASE_LOCK(lock_name);
    RESIGNAL;
  END;

  SET lock_name = CONCAT('job-latest-', LEFT(SHA2(DATABASE(), 256), 40));
  IF COALESCE(GET_LOCK(lock_name, 0), 0) <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='同一岗位库正在迁移。';
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='job' AND COLUMN_NAME='change_token')
    AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='job' AND COLUMN_NAME='data_version') THEN
    IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND LEFT(TABLE_NAME,15)='retired_latest_') THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='岗位表已切换，请先核对上次切换后尚待清理的旧表。';
    END IF;
    DO RELEASE_LOCK(lock_name);
    LEAVE migration;
  END IF;

  IF (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND
    ((TABLE_NAME='job' AND COLUMN_NAME IN ('data_version','current_fact_version','draft_fact_version','fact_revision','version'))
      OR (TABLE_NAME='job_parse_snapshot' AND COLUMN_NAME='fact_revisions')
      OR (TABLE_NAME='job_portrait_build' AND COLUMN_NAME IN ('fact_version','portrait_version'))
      OR (TABLE_NAME IN ('recommend_window','talent_job_match') AND COLUMN_NAME='job_version'))) <> 10
    OR NOT EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='job_work_address')
    OR EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND LEFT(TABLE_NAME,15)='retired_latest_') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='请核对十章节迁移和旧表状态。';
  END IF;
  IF EXISTS (SELECT 1 FROM job_parse_snapshot WHERE status=2 AND is_deleted=0)
    OR EXISTS (SELECT 1 FROM job_portrait_build WHERE state=2 AND is_deleted=0) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='请等待岗位解析和画像执行结束，并暂时停止写入。';
  END IF;

  SET SESSION information_schema_stats_expiry=0;
  SET SESSION group_concat_max_len=65536;
  SET @latest_renames = NULL, @latest_retired = NULL;

  DROP TEMPORARY TABLE IF EXISTS latest_job_draft;
  CREATE TEMPORARY TABLE latest_job_draft (
    job_id BIGINT PRIMARY KEY,
    snapshot_id BIGINT NOT NULL,
    profile JSON NOT NULL,
    details JSON NOT NULL,
    actor VARCHAR(64) NOT NULL
  );
  INSERT INTO latest_job_draft
  SELECT j.id, s.id,
         JSON_EXTRACT(s.fact_revisions, CONCAT('$."', j.draft_fact_version, '".profile')),
         JSON_EXTRACT(s.fact_revisions, CONCAT('$."', j.draft_fact_version, '".details')),
         j.updated_by
  FROM job j
  JOIN job_parse_snapshot s ON s.job_id=j.id AND s.input_id=j.current_input_id
    AND s.is_deleted=0 AND s.status=3 AND s.quality_status IN (1,2)
    AND JSON_CONTAINS_PATH(s.fact_revisions, 'all', CONCAT('$."', j.draft_fact_version, '".profile'), CONCAT('$."', j.draft_fact_version, '".details'))
  WHERE j.is_deleted=0 AND j.draft_fact_version IS NOT NULL AND NOT (j.draft_fact_version <=> j.data_version);

  IF (SELECT COUNT(*) FROM latest_job_draft) <>
     (SELECT COUNT(*) FROM job WHERE is_deleted=0 AND draft_fact_version IS NOT NULL AND NOT (draft_fact_version <=> data_version)) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='部分较新草稿缺少解析依据，请先修复旧数据。';
  END IF;

  CALL migrate_job_latest_stage('job');
  UPDATE stage_latest_job j LEFT JOIN latest_job_draft d ON d.job_id=j.id
    SET j.fact_revision=COALESCE(IF(d.job_id IS NULL, j.data_version, j.draft_fact_version), 0),
        j.parse_snapshot_id=COALESCE(d.snapshot_id, j.parse_snapshot_id),
        j.confirmed_by=IF(d.job_id IS NULL, j.confirmed_by, NULL),
        j.confirmed_at=IF(d.job_id IS NULL, j.confirmed_at, NULL),
        j.review_note=IF(d.job_id IS NULL, j.review_note, NULL),
        j.valid_until=IF(d.job_id IS NULL, j.valid_until, JSON_UNQUOTE(NULLIF(JSON_EXTRACT(d.profile, '$.valid_until'), CAST('null' AS JSON)))),
        j.updated_at=j.updated_at;
  ALTER TABLE stage_latest_job
    DROP COLUMN current_fact_version, DROP COLUMN data_version, DROP COLUMN draft_fact_version,
    CHANGE COLUMN fact_revision facts_token INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '结构化事实变更令牌',
    CHANGE COLUMN version change_token INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '岗位更新并发令牌',
    COMMENT='岗位当前档案、来源和原文';

  CALL migrate_job_latest_stage('job_parse_snapshot');
  SELECT tc.CONSTRAINT_NAME INTO snapshot_check
    FROM information_schema.TABLE_CONSTRAINTS tc
    JOIN information_schema.CHECK_CONSTRAINTS cc ON cc.CONSTRAINT_SCHEMA=tc.CONSTRAINT_SCHEMA
      AND cc.CONSTRAINT_NAME=tc.CONSTRAINT_NAME
    WHERE tc.TABLE_SCHEMA=DATABASE() AND tc.TABLE_NAME='stage_latest_job_parse_snapshot'
      AND cc.CHECK_CLAUSE LIKE '%fact_revisions%';
  IF snapshot_check IS NOT NULL THEN
    SET @latest_sql=CONCAT('ALTER TABLE stage_latest_job_parse_snapshot DROP CHECK `', snapshot_check, '`');
    PREPARE latest_stmt FROM @latest_sql;
    EXECUTE latest_stmt;
    DEALLOCATE PREPARE latest_stmt;
  END IF;
  ALTER TABLE stage_latest_job_parse_snapshot DROP COLUMN fact_revisions, COMMENT='单份岗位的解析快照和执行详情';

  CALL migrate_job_latest_stage('job_profile');
  UPDATE stage_latest_job_profile p JOIN latest_job_draft d ON d.job_id=p.job_id SET p.current_build_id=NULL;

  CALL migrate_job_latest_stage('job_portrait_build');
  ALTER TABLE stage_latest_job_portrait_build
    DROP INDEX uk_job_portrait_build_version, DROP INDEX idx_job_portrait_build_current,
    DROP COLUMN portrait_version,
    CHANGE COLUMN fact_version facts_token INT UNSIGNED NOT NULL COMMENT '构建开始时的岗位事实变更令牌',
    ADD KEY idx_job_portrait_build_current (job_profile_id, facts_token, state, is_deleted, id),
    COMMENT='独立岗位画像推理执行记录';
  UPDATE stage_latest_job_portrait_build b
    JOIN stage_latest_job_profile p ON p.id=b.job_profile_id
    JOIN stage_latest_job j ON j.id=p.job_id
    SET b.state=5, b.locked_by=NULL, b.lease_expire_at=NULL,
        b.finished_at=COALESCE(b.finished_at,CURRENT_TIMESTAMP(3))
    WHERE b.state=1 AND b.is_deleted=0 AND (j.confirmed_at IS NULL OR j.facts_token<>b.facts_token);

  CALL migrate_job_latest_stage('job_portrait_condition');
  UPDATE stage_latest_job_portrait_condition SET label='高中及以上', updated_at=updated_at
    WHERE tier='hard' AND kind='education' AND unit='degree' AND min_value=1 AND label<>'高中及以上';

  CALL migrate_job_latest_stage('recommend_window');
  ALTER TABLE stage_latest_recommend_window
    CHANGE COLUMN job_version job_facts_token INT UNSIGNED NOT NULL,
    COMMENT='绑定岗位当前事实和画像构建的推荐窗口、资格扫描游标';
  CALL migrate_job_latest_stage('talent_job_match');
  ALTER TABLE stage_latest_talent_job_match
    CHANGE COLUMN job_version job_facts_token INT UNSIGNED NOT NULL COMMENT '岗位事实变更令牌';

  IF EXISTS (SELECT 1 FROM latest_job_draft) THEN
    CALL migrate_job_latest_chapter('job_basic',
      'title,title_concept_code,source_job_no,job_category_path,company_id,company_name,industry_concept_code,employment_type,work_mode,position_coefficient,performance_coefficient,planned_headcount,urgency,recruitment_purpose,expected_start_date,job_notes,keywords', NULL, FALSE);
    CALL migrate_job_latest_chapter('job_duty', 'summary_text,responsibilities,work_context', NULL, FALSE);
    CALL migrate_job_latest_chapter('job_compensation', 'salary_min,salary_max,salary_currency,salary_period,salary_notes,benefit_notes', 'job_compensation_item', FALSE);
    CALL migrate_job_latest_chapter('job_work_address', 'work_city,work_city_code', 'job_work_location', FALSE);
    CALL migrate_job_latest_chapter('job_qualification', 'education_level_min,work_years_min,work_years_max', 'job_requirement', FALSE);
    CALL migrate_job_latest_chapter('job_interview', '', 'job_interview_round', FALSE);
    CALL migrate_job_latest_chapter('job_employment_plan', '', 'job_employment_stage', FALSE);
    CALL migrate_job_latest_chapter('job_onboarding', '', NULL, FALSE);
    CALL migrate_job_latest_chapter('job_client', '', NULL, FALSE);
    CALL migrate_job_latest_chapter('job_work_schedule', '', NULL, FALSE);
    CALL migrate_job_latest_chapter('job_compensation_item', '', NULL, TRUE);
    CALL migrate_job_latest_chapter('job_work_location', '', NULL, TRUE);
    CALL migrate_job_latest_chapter('job_requirement', '', NULL, TRUE);
    CALL migrate_job_latest_chapter('job_interview_round', '', NULL, TRUE);
    CALL migrate_job_latest_chapter('job_employment_stage', '', NULL, TRUE);
    CALL migrate_job_latest_chapter('job_recruiting_contact', '', NULL, TRUE);
  ELSEIF EXISTS (SELECT 1 FROM job_requirement
    WHERE JSON_CONTAINS_PATH(evidence_locator, 'one', '$.retainedFrom.factVersion')) THEN
    CALL migrate_job_latest_stage('job_requirement');
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE()
    AND TABLE_NAME='stage_latest_job_requirement') THEN
    UPDATE stage_latest_job_requirement
      SET evidence_locator=JSON_REMOVE(evidence_locator, '$.retainedFrom.factVersion'), updated_at=updated_at
      WHERE JSON_CONTAINS_PATH(evidence_locator, 'one', '$.retainedFrom.factVersion');
  END IF;

  IF (SELECT COUNT(*) FROM stage_latest_job) <> (SELECT COUNT(*) FROM job)
    OR (SELECT COUNT(*) FROM stage_latest_job_parse_snapshot) <> (SELECT COUNT(*) FROM job_parse_snapshot)
    OR EXISTS (
      SELECT 1 FROM stage_latest_job j JOIN job o USING (id)
      WHERE NOT (BINARY j.jd_text <=> BINARY o.jd_text AND j.file_id <=> o.file_id AND j.sha256 <=> o.sha256)
    )
    OR EXISTS (
      SELECT 1 FROM stage_latest_job_parse_snapshot s JOIN job_parse_snapshot o USING (id)
      WHERE NOT (BINARY s.input_text <=> BINARY o.input_text AND BINARY s.raw_text <=> BINARY o.raw_text
        AND s.file_id <=> o.file_id AND s.sha256 <=> o.sha256 AND s.parsed_json <=> o.parsed_json
        AND s.field_confidence <=> o.field_confidence AND s.quality_findings <=> o.quality_findings)
    ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='岗位行数或解析原文校验失败。';
  END IF;

  SET @latest_sql=CONCAT('RENAME TABLE ', @latest_renames);
  PREPARE latest_stmt FROM @latest_sql;
  EXECUTE latest_stmt;
  DEALLOCATE PREPARE latest_stmt;

  SET @latest_sql=CONCAT('DROP TABLE ', @latest_retired);
  PREPARE latest_stmt FROM @latest_sql;
  EXECUTE latest_stmt;
  DEALLOCATE PREPARE latest_stmt;

  DROP TEMPORARY TABLE latest_job_draft;
  DO RELEASE_LOCK(lock_name);
END//
DELIMITER ;

CALL migrate_job_latest();
DROP PROCEDURE migrate_job_latest;
DROP PROCEDURE migrate_job_latest_stage;
DROP PROCEDURE migrate_job_latest_chapter;
