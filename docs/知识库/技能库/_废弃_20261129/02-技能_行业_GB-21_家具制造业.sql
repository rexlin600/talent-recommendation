-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================
-- 行业 GB-21 家具制造业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G11
-- 行业码: GB-21（国标门类映射）| 继承源: 02-技能_批次B_实体产业.sql/SK203906-203917家具制造树、SK203942-203947金属塑料家具、SK209254木材干燥选料
-- 来源:
-- [920000366] GB/T 3324-2017 木家具通用技术条件 | 国家质检总局 国家标准化管理委员会 | https://openstd.samr.gov.cn
-- [920000367] GB/T 3325-2017 金属家具通用技术条件 | 国家质检总局 国家标准化管理委员会 | https://openstd.samr.gov.cn
-- 覆盖: 新概念共 24 条（EXPERIENCE 3 条）| 缺口: 办公家具工程与智能家具细分留待后续批次
-- ============================================
-- BATCH: 行业 GB-21 家具制造业 × 职能 实木家具制造 | 2026-11-29 | 行业码: GB-21（继承自 02-技能_批次B_实体产业.sql/SK203906-203917家具制造树、SK203942-203947金属塑料家具、SK209254木材干燥选料）| 编码区间 SK211747-SK211753 | 来源: [920000366],[920000367] | 覆盖: 7 条 | 缺口: 红木国标树种鉴别细分后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211747', '实木家具制造', '["实木家具生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211748', '实木选料与配料', '["实木配料"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211747', 2, 2, '[920000366,920000367]'),
  ('SK211749', '拼板指接与色差控制作业', '["拼板指接"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211748', 3, 2, '[920000366,920000367]'),
  ('SK211750', '实木含水率与开裂控制经验', '["开裂控制经验"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211748', 3, 2, '[920000366,920000367]'),
  ('SK211751', '榫卯与雕刻工艺', '["榫卯工艺"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211747', 2, 2, '[920000366,920000367]'),
  ('SK211752', '榫头卯眼机加工与手工修整作业', '["榫卯机加工"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211751', 3, 2, '[920000366,920000367]'),
  ('SK211753', '红木雕刻与花板制作作业', '["红木雕刻"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211751', 3, 2, '[920000366,920000367]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211747 实木家具制造
-- BATCH: 行业 GB-21 家具制造业 × 职能 板式家具制造 | 2026-11-29 | 行业码: GB-21（继承自 02-技能_批次B_实体产业.sql/SK203906-203917家具制造树、SK203942-203947金属塑料家具、SK209254木材干燥选料）| 编码区间 SK211754-SK211758 | 来源: [920000366],[920000367] | 覆盖: 5 条 | 缺口: 全屋定制与拆单软件后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211754', '板式家具生产工艺', '["板式生产管理"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211755', '板式拆单与开料优化', '["板式拆单"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211754', 2, 2, '[920000366,920000367]'),
  ('SK211756', '开料优化与出材率经验', '["开料出材率"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211755', 3, 2, '[920000366,920000367]'),
  ('SK211757', '打磨涂装与水性漆作业', '["水性漆涂装"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211754', 2, 2, '[920000366,920000367]'),
  ('SK211758', 'UV辊涂与固化线操作', '["UV辊涂固化"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211757', 3, 2, '[920000366,920000367]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211754 板式家具生产工艺
-- BATCH: 行业 GB-21 家具制造业 × 职能 软体家具制造 | 2026-11-29 | 行业码: GB-21（继承自 02-技能_批次B_实体产业.sql/SK203906-203917家具制造树、SK203942-203947金属塑料家具、SK209254木材干燥选料）| 编码区间 SK211759-SK211763 | 来源: [920000366],[920000367] | 覆盖: 5 条 | 缺口: 功能床与智能床垫后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211759', '软体家具制造', '["软体家具生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211760', '沙发内架与绷面工艺', '["沙发绷面"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211759', 2, 2, '[920000366,920000367]'),
  ('SK211761', '弹簧蛇形与网布绷装作业', '["蛇形弹簧绷装"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211760', 3, 2, '[920000366,920000367]'),
  ('SK211762', '床垫制造', '["床垫生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211759', 2, 2, '[920000366,920000367]'),
  ('SK211763', '独立袋装弹簧与围边作业', '["袋装弹簧围边"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211762', 3, 2, '[920000366,920000367]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211759 软体家具制造
-- BATCH: 行业 GB-21 家具制造业 × 职能 金属塑料家具制造 | 2026-11-29 | 行业码: GB-21（继承自 02-技能_批次B_实体产业.sql/SK203906-203917家具制造树、SK203942-203947金属塑料家具、SK209254木材干燥选料）| 编码区间 SK211764-SK211766 | 来源: [920000366],[920000367] | 覆盖: 3 条 | 缺口: 户外家具与藤铁艺后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211764', '金属塑料家具制造', '["金属家具生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211765', '弯管焊接与粉末喷涂作业', '["弯管焊接喷涂"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211764', 2, 2, '[920000366,920000367]'),
  ('SK211766', '塑料椅注塑与气压杆装配经验', '["注塑椅装配经验"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211764', 2, 2, '[920000366,920000367]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211764 金属塑料家具制造
-- BATCH: 行业 GB-21 家具制造业 × 职能 家具质量与检测 | 2026-11-29 | 行业码: GB-21（继承自 02-技能_批次B_实体产业.sql/SK203906-203917家具制造树、SK203942-203947金属塑料家具、SK209254木材干燥选料）| 编码区间 SK211767-SK211770 | 来源: [920000366],[920000367] | 覆盖: 4 条 | 缺口: 儿童家具强制标准细则后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211767', '家具质量与检测', '["家具质检"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211768', '家具结构强度与耐久性检测', '["家具强度检测"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211767', 2, 2, '[920000366,920000367]'),
  ('SK211769', '家具有害物质与VOC检测', '["家具VOC检测"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211767', 2, 2, '[920000366,920000367]'),
  ('SK211770', '家具五金与铰链寿命试验', '["铰链寿命试验"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211767', 2, 2, '[920000366,920000367]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211767 家具质量与检测
