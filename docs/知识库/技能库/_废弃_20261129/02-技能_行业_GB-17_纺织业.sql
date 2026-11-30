-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================
-- 行业 GB-17 纺织业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G11
-- 行业码: GB-17（国标门类映射）| 继承源: 02-技能_批次B_实体产业.sql/SK203543-203694纺纱织造印染树、SK203990-204015产业用纺织品与非织造树
-- 来源:
-- [920000350] GB/T 3920-2008 纺织品 色牢度试验 耐摩擦色牢度 | 国家质检总局 国家标准化管理委员会 | https://openstd.samr.gov.cn
-- [920000351] 纺织行业国家职业技能标准（纺纱工、织造工、印染工等） | 人力资源社会保障部 | https://www.osta.org.cn
-- 覆盖: 新概念共 22 条（EXPERIENCE 2 条）| 缺口: 毛麻丝绢与家纺花型设计细分留待后续批次
-- ============================================
-- BATCH: 行业 GB-17 纺织业 × 职能 纤维与纱线深化 | 2026-11-29 | 行业码: GB-17（继承自 02-技能_批次B_实体产业.sql/SK203543-203694纺纱织造印染树、SK203990-204015产业用纺织品与非织造树）| 编码区间 SK211585-SK211589 | 来源: [920000350],[920000351] | 覆盖: 5 条 | 缺口: 毛纺麻纺半精纺后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211585', '纤维与纱线深化', '["纱线生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211586', '色纺纱与彩色纤维混合', '["色纺纱"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211585', 2, 2, '[920000350,920000351]'),
  ('SK211587', '色纺配色与混色均匀控制', '["混色均匀控制"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211586', 3, 2, '[920000350,920000351]'),
  ('SK211588', '纱线捻度与毛羽控制经验', '["毛羽控制"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211585', 2, 2, '[920000350,920000351]'),
  ('SK211589', '包芯纱与弹力纱生产', '["包芯纱"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211585', 2, 2, '[920000350,920000351]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211585 纤维与纱线深化
-- BATCH: 行业 GB-17 纺织业 × 职能 功能性面料开发 | 2026-11-29 | 行业码: GB-17（继承自 02-技能_批次B_实体产业.sql/SK203543-203694纺纱织造印染树、SK203990-204015产业用纺织品与非织造树）| 编码区间 SK211590-SK211593 | 来源: [920000350],[920000351] | 覆盖: 4 条 | 缺口: 智能纺织与可穿戴细分后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211590', '功能性面料开发', '["功能性纺织品"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211591', '吸湿速干与凉感整理作业', '["吸湿速干整理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211590', 2, 2, '[920000350,920000351]'),
  ('SK211592', '抗菌防霉与消臭整理作业', '["抗菌消臭整理"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211590', 2, 2, '[920000350,920000351]'),
  ('SK211593', '三防整理与耐静水压检测', '["三防整理"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211590', 2, 2, '[920000350,920000351]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211590 功能性面料开发
-- BATCH: 行业 GB-17 纺织业 × 职能 色织与家纺深化 | 2026-11-29 | 行业码: GB-17（继承自 02-技能_批次B_实体产业.sql/SK203543-203694纺纱织造印染树、SK203990-204015产业用纺织品与非织造树）| 编码区间 SK211594-SK211598 | 来源: [920000350],[920000351] | 覆盖: 5 条 | 缺口: 缎档提花与毯类后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211594', '色织与家纺深化', '["色织家纺生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211595', '色织布与格子布生产', '["色织布生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211594', 2, 2, '[920000350,920000351]'),
  ('SK211596', '经纱染色与浆染联合作业', '["浆染联合"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211595', 3, 2, '[920000350,920000351]'),
  ('SK211597', '毛巾与家纺成品制造', '["毛巾制造"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211594', 2, 2, '[920000350,920000351]'),
  ('SK211598', '割绒印花与缝制成套作业', '["割绒印花"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211597', 3, 2, '[920000350,920000351]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211594 色织与家纺深化
-- BATCH: 行业 GB-17 纺织业 × 职能 印染绿色化 | 2026-11-29 | 行业码: GB-17（继承自 02-技能_批次B_实体产业.sql/SK203543-203694纺纱织造印染树、SK203990-204015产业用纺织品与非织造树）| 编码区间 SK211599-SK211602 | 来源: [920000350],[920000351] | 覆盖: 4 条 | 缺口: 超临界CO2染色后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211599', '印染绿色化', '["绿色染整"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211600', '生物酶精练与低温漂白作业', '["生物酶精练"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211599', 2, 2, '[920000350,920000351]'),
  ('SK211601', '泡沫染色与少水无水工艺', '["泡沫染色"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK211599', 2, 2, '[920000350,920000351]'),
  ('SK211602', '印染废水回用与盐回收经验', '["盐回收利用"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造","质量/工艺"]', 'MINED', 'SK211599', 2, 2, '[920000350,920000351]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211599 印染绿色化
-- BATCH: 行业 GB-17 纺织业 × 职能 纺织检测与数字化 | 2026-11-29 | 行业码: GB-17（继承自 02-技能_批次B_实体产业.sql/SK203543-203694纺纱织造印染树、SK203990-204015产业用纺织品与非织造树）| 编码区间 SK211603-SK211606 | 来源: [920000350],[920000351] | 覆盖: 4 条 | 缺口: 纺织品溯源标签后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211603', '纺织检测与数字化', '["纺织质量检测"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211604', '纺织品色牢度与强力检测', '["色牢度检测"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211603', 2, 2, '[920000350,920000351]'),
  ('SK211605', '生态纺织品认证配合', '["生态纺织认证"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211603', 2, 2, '[920000350,920000351]'),
  ('SK211606', '纺织CAD与工艺数字化', '["纺织CAD"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK211603', 2, 2, '[920000350,920000351]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211603 纺织检测与数字化
