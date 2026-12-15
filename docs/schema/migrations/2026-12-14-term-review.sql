-- 从已应用 2026-12-14-kb-governance.sql 的版本升级。先暂停旧版写入和调度。
-- 使用 mysql 客户端执行，不使用 --force。发现无法迁移的独立绑定、孤立来源或非空刷新队列时中止。
DELIMITER //
DROP PROCEDURE IF EXISTS verify_kb_cutover//
CREATE PROCEDURE verify_kb_cutover()
BEGIN
 IF EXISTS(SELECT 1 FROM kb_term_binding WHERE binding_type NOT IN ('NAME','ALIAS') AND state=1)
    OR EXISTS(SELECT 1 FROM kb_skill_refresh)
    OR EXISTS(SELECT 1 FROM kb_skill_source s LEFT JOIN kb_skill k ON k.concept_code=s.concept_code WHERE k.id IS NULL OR s.source_field REGEXP '[^ -~]' OR s.concept_code REGEXP '[^ -~]')
    OR EXISTS(SELECT 1 FROM audit_kb_mapping_occurrence WHERE path LIKE 'mention.%' AND is_active=1)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Resolve scoped mappings, unfinished refresh or invalid sources first'; END IF;
END//
DELIMITER ;
CALL verify_kb_cutover();
DROP PROCEDURE verify_kb_cutover;

ALTER TABLE kb_skill ADD COLUMN review_note VARCHAR(256) NULL COMMENT '审核结论或待人工原因' AFTER description;
ALTER TABLE audit_kb_mapping_occurrence
  CHANGE auto_decision_id auto_revision BIGINT NULL COMMENT '自动处理版本，人工处理后清空',
  DROP COLUMN auto_generation,
  ADD COLUMN review_note VARCHAR(256) NULL COMMENT '处理结论或待人工原因' AFTER created_at,
  ADD INDEX idx_mapping_terms(is_active,status,catalog,term_key(128)),
  MODIFY status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '处理状态，pending 待自动处理、manual 待人工、deferred 暂缓、ignored 忽略、mapped 已映射',
  MODIFY path VARCHAR(128) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '字段路径，semantic. 语义片段，mention. 画像技能原词';
UPDATE audit_kb_mapping_occurrence SET auto_revision=id,
  review_note=IF(status='ignored','已自动忽略','已自动归一') WHERE auto_revision IS NOT NULL;
ALTER TABLE audit_kb_mapping_review DROP COLUMN corrects_decision_id;
ALTER TABLE kb_concept_edge DROP COLUMN decision_id;
ALTER TABLE kb_release DROP COLUMN batch_id,DROP COLUMN rollback_of,DROP COLUMN policy_version;

-- 画像中原先只在技能来源表出现的原词也要参与统一词条审核，保留原字段定位，不推断个人能力。
DELIMITER //
CREATE PROCEDURE import_skill_mentions()
BEGIN
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 INSERT INTO audit_kb_mapping_occurrence
 (subject_type,subject_id,path,source_field,catalog,original,term_key,qualifiers,context,status,reference,source_hash,is_active)
 SELECT s.subject_type,s.subject_id,CONCAT('mention.',s.concept_code),s.source_field,'skill',
 k.concept_name,LOWER(TRIM(REGEXP_REPLACE(k.concept_name,'[[:space:]]+',' '))),JSON_ARRAY(k.skill_kind),
 s.excerpt,CASE WHEN k.is_deleted<>0 OR k.state=2 THEN 'ignored' WHEN k.state=1 THEN 'mapped' ELSE 'pending' END,
 IF(k.state=1 AND k.is_deleted=0,k.concept_code,NULL),SHA2(CONCAT_WS(CHAR(10),s.concept_code,s.source_field,s.excerpt),256),1
 FROM kb_skill_source s JOIN kb_skill k ON k.concept_code=s.concept_code;
 IF ROW_COUNT()<>(SELECT COUNT(*) FROM kb_skill_source)
    OR EXISTS(SELECT 1 FROM kb_skill_source s LEFT JOIN audit_kb_mapping_occurrence o
    ON o.subject_type=s.subject_type AND o.subject_id=s.subject_id AND o.path=CONCAT('mention.',CONVERT(s.concept_code USING ascii)) AND o.is_active=1
    WHERE o.id IS NULL OR BINARY o.context<>BINARY s.excerpt OR BINARY o.source_field<>BINARY s.source_field)
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Skill occurrence migration mismatch'; END IF;
 COMMIT;
END//
DELIMITER ;
CALL import_skill_mentions();
DROP PROCEDURE import_skill_mentions;
-- 删除写入依赖，再撤销队列。上线后必须完整对账 ES 与数据库，包括 ES 独有 ID。
DROP TRIGGER IF EXISTS rec_job_i;
DROP TRIGGER IF EXISTS rec_job_u;
DROP TRIGGER IF EXISTS rec_job_d;
DROP TRIGGER IF EXISTS rec_job_basic_i;
DROP TRIGGER IF EXISTS rec_job_basic_u;
DROP TRIGGER IF EXISTS rec_job_basic_d;
DROP TRIGGER IF EXISTS rec_job_portrait_i;
DROP TRIGGER IF EXISTS rec_job_portrait_u;
DROP TRIGGER IF EXISTS rec_job_portrait_d;
DROP TRIGGER IF EXISTS rec_talent_i;
DROP TRIGGER IF EXISTS rec_talent_u;
DROP TRIGGER IF EXISTS rec_talent_d;
DROP TRIGGER IF EXISTS rec_talent_resume_i;
DROP TRIGGER IF EXISTS rec_talent_resume_u;
DROP TRIGGER IF EXISTS rec_talent_resume_d;
DROP TRIGGER IF EXISTS rec_talent_contact_preference_i;
DROP TRIGGER IF EXISTS rec_talent_contact_preference_u;
DROP TRIGGER IF EXISTS rec_talent_contact_preference_d;
DROP TRIGGER IF EXISTS rec_talent_portrait_i;
DROP TRIGGER IF EXISTS rec_talent_portrait_u;
DROP TRIGGER IF EXISTS rec_talent_portrait_d;
DROP TRIGGER IF EXISTS rec_talent_portrait_supplement_i;
DROP TRIGGER IF EXISTS rec_talent_portrait_supplement_u;
DROP TRIGGER IF EXISTS rec_talent_portrait_supplement_d;
DROP TRIGGER IF EXISTS rec_sys_talent_search_refresh_i;
DROP TRIGGER IF EXISTS rec_sys_talent_search_refresh_u;
DROP TRIGGER IF EXISTS rec_sys_talent_search_refresh_d;
DROP TRIGGER IF EXISTS rec_kb_skill_source_i;
DROP TRIGGER IF EXISTS rec_kb_skill_source_u;
DROP TRIGGER IF EXISTS rec_kb_skill_source_d;
DROP TRIGGER IF EXISTS rec_resume_u;
DROP TRIGGER IF EXISTS rec_resume_d;
DROP TRIGGER IF EXISTS rec_resume_archive_state_u;
DROP TRIGGER IF EXISTS rec_resume_archive_state_d;
DROP TRIGGER IF EXISTS rec_kb_skill_u;
DROP TRIGGER IF EXISTS rec_kb_skill_d;
DROP TABLE IF EXISTS sys_recommendation_change,sys_recommendation_cursor,
 recommend_candidate_posting,recommend_candidate_index,
 audit_kb_model_call,audit_kb_change,audit_kb_governance_decision,
 kb_governance_evidence,kb_governance_case,kb_term_binding,kb_skill_refresh,kb_skill_source;
