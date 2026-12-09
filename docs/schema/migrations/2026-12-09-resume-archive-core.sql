-- MySQL 8; rehearse on a restored copy first and stop all writers before deploying.
-- A verified backup of the pre-migration schema and data is required for full rollback.
-- Keep the three renamed legacy tables read-only until application and DB verification.
-- Run before the shared parsing migration; both workflow pointers still contain old resume attempt IDs here.
-- MySQL DDL commits independently: do not re-run a partially applied script; restore the verified backup.

CREATE TABLE resume_archive_state (
  resume_id BIGINT NOT NULL COMMENT '简历 ID',
  revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '当前简历档案修订号，用于并发校验',
  confirmed_at DATETIME(3) NULL COMMENT '简历档案最近确认时间，未确认时为空',
  profile_parse_task_id BIGINT NULL COMMENT '当前简历档案采用的解析详情 ID',
  portrait_knowledge_snapshot JSON NULL COMMENT '当前档案的词库依据、确定性引用及可用原文证据',
  manual_profile_protection JSON NULL COMMENT '人工清空字段与删除明细的回补保护',
  backfill_review_task_id BIGINT NULL COMMENT '待复核的回补解析详情',
  identity_match_allowed TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '已获准用于身份比对 0 否、1 是',
  contact_sequence INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '档案内新建联系方式的不可复用序号',
  evaluation_metadata JSON NULL COMMENT '旧版独立自评字段留存，用于历史证据及既有画像展示',
  PRIMARY KEY (resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='简历档案工作流状态，不属于来源文档';

ALTER TABLE resume_basic
  ADD COLUMN work_duration_years DECIMAL(4,1) NULL COMMENT '人工维护的档案工作年限，单位年，保留一位小数',
  ADD COLUMN self_evaluation TEXT NULL COMMENT '自我评价',
  ADD COLUMN contact_entries JSON NULL COMMENT '联系方式记录：类型 1 手机号、2 邮箱、3 微信；只存密文与摘要';

ALTER TABLE resume_award
  ADD COLUMN kind TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '记录类型 1 奖项、2 证书',
  ADD COLUMN perpetual TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '有效期 0 非长期、1 长期',
  ADD COLUMN valid_from DATE NULL COMMENT '有效期起始日期',
  ADD COLUMN certificate_id BIGINT NULL COMMENT '标准证书 ID',
  ADD COLUMN source_certificate_id BIGINT NULL COMMENT '迁入证书的旧来源记录 ID，保留画像证据引用',
  ADD COLUMN credential_scope VARCHAR(128) NULL COMMENT '证照地域或许可范围原文',
  ADD COLUMN validity_note VARCHAR(128) NULL COMMENT '历史证照有效期或状态原文',
  ADD UNIQUE KEY uk_resume_award_source_certificate (source_certificate_id),
  ADD KEY idx_resume_award_certificate (kind, certificate_id, is_deleted, valid_until, resume_id),
  COMMENT='简历奖项与证书';

ALTER TABLE resume_link
  MODIFY url VARCHAR(1024) NULL COMMENT '链接地址',
  ADD COLUMN file_id VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '作品文件 ID',
  ADD COLUMN file_name VARCHAR(256) NULL COMMENT '作品文件名称';

-- Existing award IDs and legacy certificate reference IDs cannot collide with new IDs.
SET @resume_award_auto = 1 + GREATEST(
  COALESCE((SELECT MAX(id) FROM resume_award), 0),
  COALESCE((SELECT MAX(id) FROM resume_certificate), 0)
);
SET @resume_award_command = CONCAT('ALTER TABLE resume_award AUTO_INCREMENT=', @resume_award_auto);
PREPARE resume_award_sequence FROM @resume_award_command;
EXECUTE resume_award_sequence;
DEALLOCATE PREPARE resume_award_sequence;

ALTER TABLE resume_skill
  ADD COLUMN source_proficiency_code TINYINT UNSIGNED NULL COMMENT '来源证据等级：0 未知、1 了解、2 掌握、3 熟练、4 精通、5 专家，NULL 未另存',
  MODIFY proficiency_code TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '档案熟练度 0 未知、1 了解、2 熟悉、3 精通';

START TRANSACTION;

UPDATE resume_skill
SET source_proficiency_code=proficiency_code,
    proficiency_code=CASE WHEN proficiency_code=1 THEN 1
                          WHEN proficiency_code IN (2,3) THEN 2
                          WHEN proficiency_code IN (4,5) THEN 3 ELSE 0 END,
    updated_at=updated_at;


INSERT INTO resume_archive_state (
  resume_id, revision, confirmed_at, profile_parse_task_id,
  portrait_knowledge_snapshot, manual_profile_protection, backfill_review_task_id,
  identity_match_allowed, evaluation_metadata
)
SELECT r.id, r.revision, r.confirmed_at, r.profile_parse_task_id,
       r.portrait_knowledge_snapshot, r.manual_profile_protection, r.backfill_review_task_id,
       r.identity_match_allowed,
       IF(e.id IS NULL, NULL, JSON_OBJECT(
         'source_id', CAST(e.id AS CHAR),
         'strengths', e.strengths,
         'weaknesses', e.weaknesses,
         'specialties', e.specialties,
         'hobbies', e.hobbies
       ))
FROM resume r
LEFT JOIN resume_self_evaluation e ON e.resume_id=r.id AND e.is_deleted=0;

-- Old schemas permitted self-evaluation or contacts before the résumé had a basic record.
INSERT INTO resume_basic (resume_id, created_by, created_at, updated_by, updated_at)
SELECT r.id, r.created_by, r.created_at, r.updated_by, r.updated_at FROM resume r
WHERE NOT EXISTS (SELECT 1 FROM resume_basic b WHERE b.resume_id=r.id AND b.is_deleted=0)
  AND (
    EXISTS (SELECT 1 FROM resume_contact c WHERE c.resume_id=r.id AND c.is_deleted=0)
    OR EXISTS (SELECT 1 FROM resume_self_evaluation e WHERE e.resume_id=r.id AND e.is_deleted=0)
  );

UPDATE resume_basic b
JOIN resume_self_evaluation e ON e.resume_id=b.resume_id AND e.is_deleted=0
SET b.self_evaluation=e.summary, b.updated_at=b.updated_at
WHERE b.is_deleted=0;

UPDATE resume_basic b
JOIN (
  SELECT resume_id, JSON_ARRAYAGG(JSON_OBJECT(
    'id', CAST(id AS CHAR), 'sort_no', sort_no, 'contact_type', contact_type,
    'value_cipher', HEX(value_cipher), 'value_hash', HEX(value_hash), 'key_version', key_version
  )) entries
  FROM resume_contact WHERE is_deleted=0 GROUP BY resume_id
) c ON c.resume_id=b.resume_id
SET b.contact_entries=c.entries, b.updated_at=b.updated_at
WHERE b.is_deleted=0;

INSERT INTO resume_award (
  resume_id, sort_no, award_name, issuer_name, awarded_on, valid_until, valid_from,
  kind, perpetual, certificate_id, source_certificate_id, credential_scope, validity_note,
  created_by, created_at, updated_by, updated_at, is_deleted
)
SELECT resume_id, sort_no, certificate_name, issuer_name, issued_on, valid_until, valid_from,
       2, IF(valid_until IS NULL AND TRIM(validity_note) IN ('长期', '长期有效', '永久有效', '永久', '终身有效', '终身'), 1, 0),
       certificate_id, id, credential_scope, validity_note,
       created_by, created_at, updated_by, updated_at, is_deleted
FROM resume_certificate
ORDER BY id;

COMMIT;

-- Gate destructive DDL on successful copy. Assigning NULL to this required
-- column makes the connection return a hard error on discrepancy.
CREATE TEMPORARY TABLE verify_resume_archive_copy (
  passed TINYINT NOT NULL COMMENT '1 复制通过，不允许缺失或变更'
);
INSERT INTO verify_resume_archive_copy
SELECT IF(
  NOT EXISTS (
    SELECT 1 FROM resume r LEFT JOIN resume_archive_state s ON s.resume_id=r.id
    WHERE s.resume_id IS NULL OR NOT (
      s.revision <=> r.revision AND s.confirmed_at <=> r.confirmed_at
      AND s.profile_parse_task_id <=> r.profile_parse_task_id
      AND s.portrait_knowledge_snapshot <=> r.portrait_knowledge_snapshot
      AND s.manual_profile_protection <=> r.manual_profile_protection
      AND s.backfill_review_task_id <=> r.backfill_review_task_id
      AND s.identity_match_allowed <=> r.identity_match_allowed
    )
  ) AND (
    SELECT COUNT(*) FROM resume_award WHERE kind=2
  ) = (SELECT COUNT(*) FROM resume_certificate) AND (
    SELECT SUM(COALESCE(JSON_LENGTH(contact_entries),0)) FROM resume_basic WHERE is_deleted=0
  ) <=> (
    SELECT IF(EXISTS(SELECT 1 FROM resume_basic WHERE is_deleted=0), COUNT(*), NULL)
    FROM resume_contact WHERE is_deleted=0
  ) AND NOT EXISTS (
    SELECT 1 FROM resume_contact c LEFT JOIN resume_basic b
      ON b.resume_id=c.resume_id AND b.is_deleted=0
    WHERE c.is_deleted=0 AND COALESCE(JSON_CONTAINS(b.contact_entries, JSON_OBJECT(
      'id', CAST(c.id AS CHAR), 'contact_type', c.contact_type,
      'value_cipher', HEX(c.value_cipher), 'value_hash', HEX(c.value_hash), 'key_version', c.key_version
    )), 0) <> 1
  ), 1, NULL
);
DROP TEMPORARY TABLE verify_resume_archive_copy;

RENAME TABLE
  resume_contact TO archive_20261209_resume_contact,
  resume_certificate TO archive_20261209_resume_certificate,
  resume_self_evaluation TO archive_20261209_resume_self_evaluation;

ALTER TABLE resume
  DROP COLUMN revision,
  DROP COLUMN confirmed_at,
  DROP COLUMN profile_parse_task_id,
  DROP COLUMN portrait_knowledge_snapshot,
  DROP COLUMN manual_profile_protection,
  DROP COLUMN backfill_review_task_id,
  DROP COLUMN identity_match_allowed;

ALTER TABLE resume_basic DROP COLUMN reported_age;
