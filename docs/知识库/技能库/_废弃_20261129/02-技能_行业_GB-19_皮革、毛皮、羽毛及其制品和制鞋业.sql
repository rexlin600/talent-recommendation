-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================
-- 行业 GB-19 皮革、毛皮、羽毛及其制品和制鞋业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G11
-- 行业码: GB-19（国标门类映射）| 继承源: 02-技能_批次B_实体产业.sql/SK203918-203931皮革与制鞋树、SK804355-804356羽绒羽毛加工（批次F长尾）
-- 来源:
-- [920000356] GB 20400-2006 皮革和毛皮 有害物质限量 | 国家质检总局 | https://openstd.samr.gov.cn
-- [920000357] QB/T 1002-2015 皮鞋 | 中国轻工业联合会 | https://hbba.sacinfo.org.cn
-- 覆盖: 新概念共 21 条（EXPERIENCE 3 条）| 缺口: 皮具箱包与马具细分留待后续批次
-- ============================================
-- BATCH: 行业 GB-19 皮革、毛皮、羽毛及其制品和制鞋业 × 职能 制革与毛皮加工 | 2026-11-29 | 行业码: GB-19（继承自 02-技能_批次B_实体产业.sql/SK203918-203931皮革与制鞋树、SK804355-804356羽绒羽毛加工（批次F长尾））| 编码区间 SK211656-SK211662 | 来源: [920000356],[920000357] | 覆盖: 7 条 | 缺口: 鱼皮革与特种鞣制后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211656', '制革与毛皮加工', '["制革生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211657', '浸水浸灰与脱毛膨胀作业', '["浸灰脱毛"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211656', 2, 2, '[920000356,920000357]'),
  ('SK211658', '铬鞣与无铬鞣工艺', '["无铬鞣工艺"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK211656', 2, 2, '[920000356,920000357]'),
  ('SK211659', '染色加脂与涂饰系列作业', '["染色加脂涂饰"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211656', 2, 2, '[920000356,920000357]'),
  ('SK211660', '毛皮鞣制与染整', '["毛皮鞣制"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211656', 2, 2, '[920000356,920000357]'),
  ('SK211661', '毛皮剪绒与染色褪色作业', '["毛皮剪绒染色"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211660', 3, 2, '[920000356,920000357]'),
  ('SK211662', '二层革与再生革利用', '["二层革利用"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211656', 2, 2, '[920000356,920000357]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211656 制革与毛皮加工
-- BATCH: 行业 GB-19 皮革、毛皮、羽毛及其制品和制鞋业 × 职能 制鞋工艺深化 | 2026-11-29 | 行业码: GB-19（继承自 02-技能_批次B_实体产业.sql/SK203918-203931皮革与制鞋树、SK804355-804356羽绒羽毛加工（批次F长尾））| 编码区间 SK211663-SK211669 | 来源: [920000356],[920000357] | 覆盖: 7 条 | 缺口: 劳保鞋与矫形鞋细分后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211663', '制鞋工艺深化', '["制鞋生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211664', '鞋楦与样品开发', '["鞋楦开发"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK211663', 2, 2, '[920000356,920000357]'),
  ('SK211665', '鞋楦修整与试制成型经验', '["鞋楦试制经验"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211664', 3, 2, '[920000356,920000357]'),
  ('SK211666', '运动鞋工艺', '["运动鞋生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211663', 2, 2, '[920000356,920000357]'),
  ('SK211667', '网布热压与EVA发泡成型作业', '["EVA发泡成型"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211666', 3, 2, '[920000356,920000357]'),
  ('SK211668', '车缝与针车工艺管理', '["针车工艺"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211663', 2, 2, '[920000356,920000357]'),
  ('SK211669', '鞋材裁断与套裁利用率经验', '["套裁利用率"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211663', 2, 2, '[920000356,920000357]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211663 制鞋工艺深化
-- BATCH: 行业 GB-19 皮革、毛皮、羽毛及其制品和制鞋业 × 职能 羽毛羽绒制品加工 | 2026-11-29 | 行业码: GB-19（继承自 02-技能_批次B_实体产业.sql/SK203918-203931皮革与制鞋树、SK804355-804356羽绒羽毛加工（批次F长尾））| 编码区间 SK211670-SK211672 | 来源: [920000356],[920000357] | 覆盖: 3 条 | 缺口: 羽毛工艺品与床垫填充后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211670', '羽毛羽绒制品加工', '["羽绒制品加工"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211671', '羽毛水洗消毒与分级', '["羽毛水洗分级"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211670', 2, 2, '[920000356,920000357]'),
  ('SK211672', '充绒房洁净度与静电控制', '["充绒房静电控制"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211670', 2, 2, '[920000356,920000357]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211670 羽毛羽绒制品加工
-- BATCH: 行业 GB-19 皮革、毛皮、羽毛及其制品和制鞋业 × 职能 皮革环保与检测 | 2026-11-29 | 行业码: GB-19（继承自 02-技能_批次B_实体产业.sql/SK203918-203931皮革与制鞋树、SK804355-804356羽绒羽毛加工（批次F长尾））| 编码区间 SK211673-SK211676 | 来源: [920000356],[920000357] | 覆盖: 4 条 | 缺口: 皮革固废资源化后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211673', '皮革环保与检测', '["皮革环保"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211674', '制革废水与污泥处理', '["制革废水处理"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211673', 2, 2, '[920000356,920000357]'),
  ('SK211675', '皮革六价铬与甲醛检测', '["六价铬检测"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211673', 2, 2, '[920000356,920000357]'),
  ('SK211676', '生态皮革认证配合经验', '["生态皮革认证"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造","质量/工艺"]', 'MINED', 'SK211673', 2, 2, '[920000356,920000357]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211673 皮革环保与检测
