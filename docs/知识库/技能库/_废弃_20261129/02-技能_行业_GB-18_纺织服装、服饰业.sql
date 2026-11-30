-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================
-- 行业 GB-18 纺织服装、服饰业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G11
-- 行业码: GB-18（国标门类映射）| 继承源: 02-技能_批次B_实体产业.sql/SK203695-203745服装设计与工艺树（制版裁剪缝制整烫全链）
-- 来源:
-- [920000352] GB/T 2664-2017 男西服大衣 | 国家质检总局 国家标准化管理委员会 | https://openstd.samr.gov.cn
-- [920000353] FZ/T 81007 单、夹服装 | 工业和信息化部 | https://hbba.sacinfo.org.cn
-- 覆盖: 新概念共 28 条（EXPERIENCE 2 条）| 缺口: 婚纱礼服与演出服细分留待后续批次
-- ============================================
-- BATCH: 行业 GB-18 纺织服装、服饰业 × 职能 服装工艺深化 | 2026-11-29 | 行业码: GB-18（继承自 02-技能_批次B_实体产业.sql/SK203695-203745服装设计与工艺树（制版裁剪缝制整烫全链））| 编码区间 SK211607-SK211612 | 来源: [920000352],[920000353] | 覆盖: 6 条 | 缺口: 旗袍汉服与传统服饰后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211607', '服装工艺深化', '["服装工艺管理"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211608', '高定与西装工艺', '["高级定制"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211607', 2, 2, '[920000352,920000353]'),
  ('SK211609', '西装推归拔与纳驳头作业', '["推归拔工艺"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211608', 3, 2, '[920000352,920000353]'),
  ('SK211610', '高定量体与版型私档经验', '["高定量体经验"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211608', 3, 2, '[920000352,920000353]'),
  ('SK211611', '衬衫与裤装精工', '["衬衫生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211607', 2, 2, '[920000352,920000353]'),
  ('SK211612', '领袖上领与开袋精工作业', '["上领开袋精工"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211611', 3, 2, '[920000352,920000353]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211607 服装工艺深化
-- BATCH: 行业 GB-18 纺织服装、服饰业 × 职能 功能与职业服装制造 | 2026-11-29 | 行业码: GB-18（继承自 02-技能_批次B_实体产业.sql/SK203695-203745服装设计与工艺树（制版裁剪缝制整烫全链））| 编码区间 SK211613-SK211618 | 来源: [920000352],[920000353] | 覆盖: 6 条 | 缺口: 军用被装与制服细分后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211613', '功能与职业服装制造', '["职业服生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211614', '职业装与校服生产', '["校服生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211613', 2, 2, '[920000352,920000353]'),
  ('SK211615', '团体量体与号型归档管理', '["团体量体归档"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211614', 3, 2, '[920000352,920000353]'),
  ('SK211616', '防护与功能服装生产', '["防护服生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211613', 2, 2, '[920000352,920000353]'),
  ('SK211617', '阻燃抗静电面料应用作业', '["阻燃抗静电应用"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211616', 3, 2, '[920000352,920000353]'),
  ('SK211618', '医用防护服缝制与压胶作业', '["压胶密封"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211616', 3, 2, '[920000352,920000353]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211613 功能与职业服装制造
-- BATCH: 行业 GB-18 纺织服装、服饰业 × 职能 羽绒皮革服饰制造 | 2026-11-29 | 行业码: GB-18（继承自 02-技能_批次B_实体产业.sql/SK203695-203745服装设计与工艺树（制版裁剪缝制整烫全链））| 编码区间 SK211619-SK211624 | 来源: [920000352],[920000353] | 覆盖: 6 条 | 缺口: 皮草鞣制染整后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211619', '羽绒皮革服饰制造', '["羽绒皮衣生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211620', '羽绒服生产', '["羽绒服装生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211619', 2, 2, '[920000352,920000353]'),
  ('SK211621', '充绒配比与防钻绒工艺', '["充绒防钻绒"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211620', 3, 2, '[920000352,920000353]'),
  ('SK211622', '高蓬松度羽绒验收检测', '["蓬松度检测"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211620', 3, 2, '[920000352,920000353]'),
  ('SK211623', '皮革服装生产', '["皮衣生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211619', 2, 2, '[920000352,920000353]'),
  ('SK211624', '皮革缝制与拼皮配色作业', '["拼皮配色"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211623', 3, 2, '[920000352,920000353]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211619 羽绒皮革服饰制造
-- BATCH: 行业 GB-18 纺织服装、服饰业 × 职能 服饰配件制造 | 2026-11-29 | 行业码: GB-18（继承自 02-技能_批次B_实体产业.sql/SK203695-203745服装设计与工艺树（制版裁剪缝制整烫全链））| 编码区间 SK211625-SK211629 | 来源: [920000352],[920000353] | 覆盖: 5 条 | 缺口: 首饰配饰与箱包带扣后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211625', '服饰配件制造', '["服饰配件生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211626', '领带丝巾与帽类生产', '["领带生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211625', 2, 2, '[920000352,920000353]'),
  ('SK211627', '领带定型与手工缲边作业', '["领带定型"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211626', 3, 2, '[920000352,920000353]'),
  ('SK211628', '袜类与手套生产', '["袜类生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211625', 2, 2, '[920000352,920000353]'),
  ('SK211629', '袜机选针提花与缝头作业', '["袜机提花"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211628', 3, 2, '[920000352,920000353]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211625 服饰配件制造
-- BATCH: 行业 GB-18 纺织服装、服饰业 × 职能 服装数字化与快反 | 2026-11-29 | 行业码: GB-18（继承自 02-技能_批次B_实体产业.sql/SK203695-203745服装设计与工艺树（制版裁剪缝制整烫全链））| 编码区间 SK211630-SK211634 | 来源: [920000352],[920000353] | 覆盖: 5 条 | 缺口: 跨境电商柔性供应链后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211630', '服装数字化与快反', '["服装快反"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211631', '服装定制数字化与三维试衣', '["三维试衣"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK211630', 2, 2, '[920000352,920000353]'),
  ('SK211632', '小单快反柔性排产经验', '["小单快反"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211630', 2, 2, '[920000352,920000353]'),
  ('SK211633', '服装RFID与吊牌追溯', '["吊牌追溯"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211630', 2, 2, '[920000352,920000353]'),
  ('SK211634', '成衣检验与AQL判定', '["成衣AQL检验"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211630', 2, 2, '[920000352,920000353]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211630 服装数字化与快反
