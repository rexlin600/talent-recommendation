-- 仅适用于已完成词条审核迁移、仍有旧榜单和词库发布表的 MySQL 8 库。
-- 暂停写入和调度，备份后在选定的业务库执行一次。DDL 会隐式提交，不使用 --force。
-- 升级后只保留每个实体的当前有效结果。发布摘要、外部链接及往届记录不再保留。
SET NAMES utf8mb4;
SET @last_version = COALESCE((SELECT MAX(version) FROM kb_release), 1);
SET @last_graph = (SELECT MAX(lexicon_version) FROM kb_concept_expansion);
SET @active_graph = COALESCE((
    SELECT CAST(change_summary->>'$.relation_version' AS UNSIGNED)
    FROM kb_release ORDER BY version DESC LIMIT 1
), @last_version);

DELIMITER //
DROP PROCEDURE IF EXISTS check_kb_results//
CREATE PROCEDURE check_kb_results()
BEGIN
  IF @last_graph IS NOT NULL AND (@active_graph <> @last_graph OR @last_graph > @last_version) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Check active concept expansion before upgrading';
  END IF;
  IF EXISTS (
    SELECT 1 FROM kb_entity_listing l WHERE state = 1 AND is_deleted = 0 AND (
      (catalog, listing_key) NOT IN (('school','QS_WUR'),('company','FORTUNE_CN_500'),('company','FORTUNE_GLOBAL_500'))
      OR edition_year NOT BETWEEN 1900 AND 2099 OR rank_no = 0
      OR (catalog = 'company' AND rank_no > 500)
      OR (catalog = 'company' AND NOT EXISTS (SELECT 1 FROM kb_company c WHERE c.id = l.entity_id))
      OR (catalog = 'school' AND NOT EXISTS (SELECT 1 FROM kb_school s WHERE s.id = l.entity_id))
    )
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Check unsupported rankings before upgrading';
  END IF;
END//
DELIMITER ;
CALL check_kb_results();
DROP PROCEDURE check_kb_results;

ALTER TABLE kb_skill
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_skill_revision (catalog_revision);
ALTER TABLE kb_language
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_language_revision (catalog_revision);
ALTER TABLE kb_position
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_position_revision (catalog_revision);
ALTER TABLE kb_industry
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_industry_revision (catalog_revision);
ALTER TABLE kb_function
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_function_revision (catalog_revision);
ALTER TABLE kb_company
  ADD COLUMN fortune_cn_year SMALLINT UNSIGNED NULL COMMENT '财富中国500强年度' AFTER main_business,
  ADD COLUMN fortune_cn_rank SMALLINT UNSIGNED NULL COMMENT '财富中国500强名次' AFTER fortune_cn_year,
  ADD COLUMN fortune_global_year SMALLINT UNSIGNED NULL COMMENT '财富世界500强年度' AFTER fortune_cn_rank,
  ADD COLUMN fortune_global_rank SMALLINT UNSIGNED NULL COMMENT '财富世界500强名次' AFTER fortune_global_year,
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_company_revision (catalog_revision);
ALTER TABLE kb_school
  MODIFY COLUMN qs_rank VARCHAR(16) NULL COMMENT 'QS 世界大学排名，等号前缀表示并列',
  ADD COLUMN qs_year SMALLINT UNSIGNED NULL COMMENT 'QS 世界大学排名年度' AFTER qs_rank,
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_school_revision (catalog_revision);
ALTER TABLE kb_major
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_major_revision (catalog_revision);
ALTER TABLE kb_certificate
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_certificate_revision (catalog_revision);
ALTER TABLE kb_region
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_region_revision (catalog_revision);
ALTER TABLE kb_ethnicity
  ADD COLUMN catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  ADD KEY idx_kb_ethnicity_revision (catalog_revision);

START TRANSACTION;
-- 各目录以切换时的版本作为既有词条的修订起点。合成版本越过旧的画像和索引版本。
-- 只改修订号时保留原更新时间。待审候选不计入已生效词条。
UPDATE kb_skill SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;
UPDATE kb_language SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;
UPDATE kb_position SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;
UPDATE kb_industry SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;
UPDATE kb_function SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;
UPDATE kb_company SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;
UPDATE kb_school SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;
UPDATE kb_major SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;
UPDATE kb_certificate SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;
UPDATE kb_region SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;
UPDATE kb_ethnicity SET catalog_revision = @last_version, updated_at = updated_at WHERE state = 1 AND is_deleted = 0;

-- 每个榜单只取最新的有效届次。中国和世界排名可来自不同年度。
CREATE TEMPORARY TABLE current_kb_rank AS
SELECT catalog, entity_id, listing_key, edition_year, rank_no, is_tied
FROM (
  SELECT l.*, ROW_NUMBER() OVER (
    PARTITION BY catalog, entity_id, listing_key ORDER BY edition_year DESC
  ) AS rn
  FROM kb_entity_listing l WHERE state = 1 AND is_deleted = 0
) ranked WHERE rn = 1;

UPDATE kb_company c JOIN current_kb_rank r ON r.entity_id = c.id
SET c.fortune_cn_year = r.edition_year, c.fortune_cn_rank = r.rank_no
WHERE r.catalog = 'company' AND r.listing_key = 'FORTUNE_CN_500';

UPDATE kb_company c JOIN current_kb_rank r ON r.entity_id = c.id
SET c.fortune_global_year = r.edition_year, c.fortune_global_rank = r.rank_no
WHERE r.catalog = 'company' AND r.listing_key = 'FORTUNE_GLOBAL_500';

UPDATE kb_school s JOIN current_kb_rank r ON r.entity_id = s.id
SET s.qs_year = r.edition_year, s.qs_rank = CONCAT(IF(r.is_tied, '=', ''), r.rank_no)
WHERE r.catalog = 'school' AND r.listing_key = 'QS_WUR';
DROP TEMPORARY TABLE current_kb_rank;

-- 旧院校种子还含没有独立榜单记录的 2027 QS 名次。仅补齐编码和名次均与该版种子一致的院校。
UPDATE kb_school s SET s.qs_year = 2027
WHERE s.qs_year IS NULL AND NOT EXISTS (
  SELECT 1 FROM kb_entity_listing l WHERE l.catalog = 'school' AND l.entity_id = s.id AND l.listing_key = 'QS_WUR'
) AND (s.school_code, s.qs_rank) IN (
  ('4111010002', '521'), ('4111010006', '349'), ('4111010007', '243'), ('4111010008', '443'),
  ('4111010010', '649'), ('4111010019', '477'), ('4111010027', '237'), ('4111011414', '600'),
  ('4111014430', '360'), ('4112010055', '329'), ('4112010056', '235'), ('4121010141', '463'),
  ('4122010183', '488'), ('4123010213', '190'), ('4131010247', '146'), ('4131010251', '670'),
  ('4131010269', '394'), ('4131010280', '443'), ('4132010285', '711-720'), ('4132010286', '335'),
  ('4132010287', '721-730'), ('4132010288', '675'), ('4132010290', '659'), ('4132010299', '701-710'),
  ('4133010337', '560'), ('4134010358', '134'), ('4135010384', '303'), ('4137010422', '309'),
  ('4141010459', '581'), ('4142010486', '165'), ('4142010487', '307'), ('4142010491', '677'),
  ('4143010532', '477'), ('4143010533', '452'), ('4144010558', '258'), ('4144010559', '483'),
  ('4144010561', '342'), ('4144010590', '416'), ('4144014325', '317'), ('4150010611', '465'),
  ('4151010610', '300'), ('4151010614', '488'), ('4161010698', '296'), ('4161010699', '425'),
  ('4162010730', '721-730')
);
COMMIT;

DROP TABLE kb_entity_listing, kb_release;
