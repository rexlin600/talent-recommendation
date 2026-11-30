-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================
-- 行业 GB-16 烟草制品业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G11
-- 行业码: GB-16（国标门类映射）| 继承源: 02-技能_行业_BOSS-074_制造业.sql/SK207089-207204烟叶复烤与制丝卷包树、SK207469-207491烟草安全环保、SK207557-207567卷烟包装防伪（Agent G9）
-- 来源:
-- [920000344] 卷烟工艺规范 | 国家烟草专卖局 | https://www.tobacco.gov.cn
-- [920000345] 烟草行业国家职业技能标准（烟叶复烤、制丝、卷制等工种） | 人力资源社会保障部 国家烟草专卖局 | https://www.osta.org.cn
-- 覆盖: 新概念共 15 条（EXPERIENCE 2 条）| 缺口: 雪茄手工卷制与加热烟草制品细分留待后续批次
-- ============================================
-- BATCH: 行业 GB-16 烟草制品业 × 职能 烟叶原料与配方管理 | 2026-11-29 | 行业码: GB-16（继承自 02-技能_行业_BOSS-074_制造业.sql/SK207089-207204烟叶复烤与制丝卷包树、SK207469-207491烟草安全环保、SK207557-207567卷烟包装防伪（Agent G9））| 编码区间 SK211548-SK211551 | 来源: [920000344],[920000345] | 覆盖: 4 条 | 缺口: 进口烟叶与替代种植后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211548', '烟叶原料与配方管理', '["烟叶原料管理"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211549', '打叶复烤工艺优化经验', '["复烤出片率提升"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211548', 2, 2, '[920000344,920000345]'),
  ('SK211550', '烟叶配方模块设计', '["配方模块设计"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK211548', 2, 2, '[920000344,920000345]'),
  ('SK211551', '模块配比与替代模块管理', '["替代模块管理"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211550', 3, 2, '[920000344,920000345]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211548 烟叶原料与配方管理
-- BATCH: 行业 GB-16 烟草制品业 × 职能 制丝工艺深化 | 2026-11-29 | 行业码: GB-16（继承自 02-技能_行业_BOSS-074_制造业.sql/SK207089-207204烟叶复烤与制丝卷包树、SK207469-207491烟草安全环保、SK207557-207567卷烟包装防伪（Agent G9））| 编码区间 SK211552-SK211554 | 来源: [920000344],[920000345] | 覆盖: 3 条 | 缺口: 气流烘丝与膨胀线细分后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211552', '制丝工艺深化', '["制丝工艺管理"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211553', '二氧化碳膨胀烟丝作业', '["CO2膨胀烟丝"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211552', 2, 2, '[920000344,920000345]'),
  ('SK211554', '香精香料感官品评与批次一致性', '["香精批次品评"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211552', 2, 2, '[920000344,920000345]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211552 制丝工艺深化
-- BATCH: 行业 GB-16 烟草制品业 × 职能 卷包与辅材管理 | 2026-11-29 | 行业码: GB-16（继承自 02-技能_行业_BOSS-074_制造业.sql/SK207089-207204烟叶复烤与制丝卷包树、SK207469-207491烟草安全环保、SK207557-207567卷烟包装防伪（Agent G9））| 编码区间 SK211555-SK211558 | 来源: [920000344],[920000345] | 覆盖: 4 条 | 缺口: 异形包装与高速机细分后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211555', '卷包与辅材管理', '["卷包辅材"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211556', '卷包高速机组效率管理经验', '["机组OEE提升"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211555', 2, 2, '[920000344,920000345]'),
  ('SK211557', '滤棒与辅料质量前控', '["辅料前控"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211555', 2, 2, '[920000344,920000345]'),
  ('SK211558', '细支中支规格切换管理', '["规格切换管理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211555', 2, 2, '[920000344,920000345]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211555 卷包与辅材管理
-- BATCH: 行业 GB-16 烟草制品业 × 职能 烟草质量检测与合规 | 2026-11-29 | 行业码: GB-16（继承自 02-技能_行业_BOSS-074_制造业.sql/SK207089-207204烟叶复烤与制丝卷包树、SK207469-207491烟草安全环保、SK207557-207567卷烟包装防伪（Agent G9））| 编码区间 SK211559-SK211562 | 来源: [920000344],[920000345] | 覆盖: 4 条 | 缺口: 电子烟国标检测后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211559', '烟草质量检测与合规', '["烟草质检合规"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211560', '烟气分析常规七项检测', '["烟气七项检测"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211559', 2, 2, '[920000344,920000345]'),
  ('SK211561', '降焦减害工艺配合', '["降焦减害"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK211559', 2, 2, '[920000344,920000345]'),
  ('SK211562', '生产计划与专卖计划衔接', '["专卖生产衔接"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211559', 2, 2, '[920000344,920000345]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211559 烟草质量检测与合规
