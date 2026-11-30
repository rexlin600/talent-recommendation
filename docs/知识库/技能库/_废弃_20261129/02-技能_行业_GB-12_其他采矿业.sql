-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-12 其他采矿业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-12（国标门类 GB-B）| 继承源: 02-技能_批次B_实体产业.sql/SK203161露天矿山树、02-技能_行业_BOSS-132/SK210852采矿生产
-- 来源:
-- [940000046] GB 16423-2020 金属非金属矿山安全规程 | 应急管理部 国家矿山安全监察局 | https://www.chinamine-safety.gov.cn/zfxxgk/fdzdgknr/zcfg/hybz_01/fmks/202012/P020201223408397922917.pdf
-- [940000052] 砂石行业绿色矿山规范与河道采砂规划编制规程 | 自然资源部 水利部 | https://www.mnr.gov.cn
-- 覆盖: 新概念共 11 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-12 其他采矿业 × 职能 砂石黏土开采 | 2026-11-29 | 行业码: GB-12（继承自 02-技能_批次B_实体产业.sql/SK203161露天矿山树、02-技能_行业_BOSS-132/SK210852采矿生产）| 编码区间 SK601133-SK601139 | 来源: [940000052] | 覆盖: 7 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601133', '砂石黏土开采', '["砂石黏土矿开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000052"]'),
  ('SK601134', '河砂合规开采', '["河道采砂作业"]', 'SKILL', NULL, '["生产/制造","法务/合规"]', 'MINED', 'SK601133', 2, 2, '["940000052"]'),
  ('SK601135', '建筑用砂石料开采', '["砂石料场开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601133', 2, 2, '["940000052"]'),
  ('SK601136', '黏土矿开采', '["砖瓦黏土开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601133', 2, 2, '["940000052"]'),
  ('SK601137', '砖瓦用页岩开采', '["页岩料开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601133', 2, 2, '["940000052"]'),
  ('SK601138', '膨润土开采', '["膨润土矿采掘"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601133', 2, 2, '["940000052"]'),
  ('SK601139', '砂场合规经营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"min_years":2}', '["运营","法务/合规"]', 'MINED', 'SK601133', 2, 2, '["940000052"]');

COMMIT;

-- BATCH: 行业 GB-12 其他采矿业 × 职能 其他未列明采掘 | 2026-11-29 | 行业码: GB-12（继承自 02-技能_批次B_实体产业.sql/SK203161露天矿山树、02-技能_行业_BOSS-132/SK210852采矿生产）| 编码区间 SK601140-SK601143 | 来源: [940000052] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601140', '其他未列明采掘', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK601141', '耐火黏土开采', '["耐火原料矿开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601140', 2, 2, '["940000052"]'),
  ('SK601142', '硅质原料开采', '["石英岩开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601140', 2, 2, '["940000052"]'),
  ('SK601143', '麦饭石等杂矿开采', '["杂类矿产采掘"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601140', 2, 2, '["940000052"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK601140 其他未列明采掘

