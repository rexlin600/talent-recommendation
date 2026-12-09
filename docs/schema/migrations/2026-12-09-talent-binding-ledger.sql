-- MySQL 8.0. One-time cutover from legacy candidate status 1/2/3/4.
-- Stop application writers and take a restorable backup first. DDL auto-commits.
-- Existing talent_resume rows are authoritative. No keys or references in that table change.
-- Run AFTER 2026-12-09-resume-archive-core.sql so resume_archive_state is available.

CREATE TABLE talent_contact_preference (
  talent_id BIGINT NOT NULL COMMENT '人才 ID',
  consent_status TINYINT UNSIGNED NOT NULL COMMENT '联系授权状态 0 未知、1 已同意、2 已撤回',
  consent_at DATETIME(3) COMMENT '联系授权或撤回时间',
  PRIMARY KEY (talent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='人才联系授权与撤回记录';

ALTER TABLE talent_match_candidate
  ADD COLUMN bind_type TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '绑定类型 0 手动绑定、1 自动绑定' AFTER status,
  MODIFY COLUMN talent_id BIGINT NULL COMMENT '人才 ID，NULL 表示尚未选定人才',
  ADD COLUMN target_slot BIGINT GENERATED ALWAYS AS (COALESCE(talent_id, 0)) STORED
    COMMENT '唯一性索引内部键，未选定人才时为 0' AFTER talent_id,
  DROP INDEX uk_talent_match_pair,
  ADD UNIQUE KEY uk_talent_match_pair (resume_id, target_slot, is_deleted),
  ADD CONSTRAINT ck_talent_match_unassigned CHECK (talent_id IS NOT NULL OR (status = 0 AND bind_type = 0));

START TRANSACTION;

INSERT INTO talent_contact_preference (talent_id, consent_status, consent_at)
SELECT id, contact_consent_status, contact_consent_at
FROM talent
WHERE contact_consent_status <> 0 OR contact_consent_at IS NOT NULL;

-- Match an old approval to the currently effective association when present;
-- otherwise retain its nearest historical association by recorded bind time.
CREATE TEMPORARY TABLE talent_ledger_legacy_approvals (
  candidate_id BIGINT NOT NULL PRIMARY KEY,
  binding_id BIGINT NOT NULL UNIQUE
);
INSERT INTO talent_ledger_legacy_approvals (candidate_id, binding_id)
SELECT candidate_id, binding_id
FROM (
  SELECT c.id AS candidate_id, b.id AS binding_id,
         ROW_NUMBER() OVER (
           PARTITION BY c.id ORDER BY (b.is_deleted = 0) DESC,
             ABS(TIMESTAMPDIFF(MICROSECOND, COALESCE(c.reviewed_at, c.updated_at), b.created_at)), b.id DESC
         ) AS sequence_no
  FROM talent_match_candidate AS c
  JOIN talent_resume AS b ON b.resume_id = c.resume_id AND b.talent_id = c.talent_id
  -- Only current legacy approvals can claim an association; any older
  -- archived decisions are retained verbatim without claiming ownership.
  WHERE c.status = 2 AND c.is_deleted = 0
) AS ranked
WHERE sequence_no = 1;

-- Tombstone expired proposals and approvals with no current association.
UPDATE talent_match_candidate AS c
LEFT JOIN talent_ledger_legacy_approvals AS mapped ON mapped.candidate_id = c.id
LEFT JOIN talent_resume AS b ON b.id = mapped.binding_id
SET c.bind_type = IF(b.bind_method = 2, 1, 0),
    c.is_deleted = CASE
      WHEN c.is_deleted <> 0 THEN c.is_deleted
      WHEN c.status = 4 OR (c.status = 2 AND (b.id IS NULL OR b.is_deleted <> 0)) THEN c.id
      ELSE 0
    END,
    c.matched_evidence = CASE WHEN b.id IS NULL THEN c.matched_evidence ELSE
      JSON_SET(
        IF(JSON_TYPE(c.matched_evidence) = 'OBJECT', c.matched_evidence, JSON_OBJECT('legacyEvidence', c.matched_evidence)),
        '$.bindingId', b.id, '$.binding', b.bind_reason
      )
    END,
    c.updated_at = c.updated_at;

UPDATE talent_match_candidate
SET status = CASE status WHEN 1 THEN 0 WHEN 2 THEN 1 WHEN 4 THEN 0 ELSE status END,
    updated_at = updated_at;

-- Preserve a prior review (including rejection) instead of replacing it when
-- an explicitly chosen manual assignment already exists for that same pair.
UPDATE talent_match_candidate AS c
JOIN talent_resume AS b
  ON b.resume_id = c.resume_id AND b.talent_id = c.talent_id AND b.is_deleted = 0
LEFT JOIN talent_ledger_legacy_approvals AS mapped ON mapped.binding_id = b.id
SET c.is_deleted = c.id, c.updated_at = c.updated_at
WHERE c.is_deleted = 0 AND mapped.binding_id IS NULL;

-- Writers are stopped. Assign new ledger IDs deterministically so historical
-- rows can use their own IDs as tombstones without transient key collisions.
SET @talent_ledger_start_id = (SELECT COALESCE(MAX(id), 0) FROM talent_match_candidate);
INSERT INTO talent_match_candidate
  (id, resume_id, talent_id, score, matched_evidence, rule_version, status, bind_type,
   reviewed_by, reviewed_at, created_by, created_at, updated_by, updated_at, is_deleted)
SELECT b.ledger_id, b.resume_id, b.talent_id, 0,
       JSON_OBJECT('bindingId', b.id, 'binding', b.bind_reason),
       COALESCE(NULLIF(JSON_UNQUOTE(JSON_EXTRACT(b.bind_reason, '$.ruleVersion')), 'null'),
                IF(b.bind_method = 2, 'legacy-auto', 'manual')),
       1, IF(b.bind_method = 2, 1, 0),
       IF(b.bind_method = 1, b.created_by, NULL),
       IF(b.bind_method = 1, b.created_at, NULL),
       b.created_by, b.created_at, b.updated_by, b.updated_at,
       IF(b.is_deleted = 0, 0, b.ledger_id)
FROM (
  SELECT binding.*, @talent_ledger_start_id + ROW_NUMBER() OVER (ORDER BY binding.id) AS ledger_id
  FROM talent_resume AS binding
  LEFT JOIN talent_ledger_legacy_approvals AS mapped ON mapped.binding_id = binding.id
  WHERE mapped.binding_id IS NULL
) AS b;

DROP TEMPORARY TABLE talent_ledger_legacy_approvals;

-- A valid but unresolved draft has a pending record even when no real
-- talent was proposed. Existing candidate rows or a link take precedence.
INSERT INTO talent_match_candidate
  (resume_id, talent_id, score, matched_evidence, rule_version, status, bind_type,
   created_by, created_at, updated_by, updated_at)
SELECT r.id, NULL, 0, JSON_OBJECT('outcome', 'unassigned'), 'review', 0, 0,
       r.updated_by, r.updated_at, r.updated_by, r.updated_at
FROM resume AS r
LEFT JOIN resume_archive_state AS s ON s.resume_id = r.id
WHERE r.status = 5 AND r.is_deleted = 0
  AND s.confirmed_at IS NULL
  AND NOT EXISTS (
    SELECT 1 FROM talent_resume AS b WHERE b.resume_id = r.id AND b.is_deleted = 0
  )
  AND NOT EXISTS (
    SELECT 1 FROM talent_match_candidate AS c
    WHERE c.resume_id = r.id AND c.is_deleted = 0 AND c.status IN (0,1)
  );

COMMIT;

ALTER TABLE talent_match_candidate
  MODIFY COLUMN status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '绑定状态 0 待审核、1 已绑定、3 已拒绝',
  MODIFY COLUMN is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0
    COMMENT '记录范围 0 当前、正整数 历史记录（过期、解除绑定或已被替代）',
  ADD CONSTRAINT ck_talent_match_codes CHECK (status IN (0, 1, 3) AND bind_type IN (0, 1)),
  COMMENT='简历与人才绑定审核及自动、手动绑定记录';

ALTER TABLE talent
  MODIFY COLUMN job_search_status_source TINYINT UNSIGNED NULL
    COMMENT '求职状态来源 1 候选人表达、2 人工确认、3 系统推断、NULL 未记录或不能确认',
  DROP COLUMN contact_consent_status,
  DROP COLUMN contact_consent_at;
