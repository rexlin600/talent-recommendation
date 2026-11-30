-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-02 林业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-02（国标门类 GB-A）| 继承源: 02-技能_批次B_实体产业.sql/SK202392林业生产、02-技能_行业_BOSS-145/SK014761林业营造
-- 来源:
-- [940000035] GB/T 15776-2023 造林技术规程 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=64F28C338FCFC82C8784E253203EE659
-- [940000036] GB/T 15781-2015 森林抚育规程 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=978811673A19404575A4F42A16B0DC7B
-- [940000051] 国家职业技能标准查询平台（农林牧渔与矿山工种全文） | 人力资源社会保障部技能人才评价工作网 | https://www.osta.org.cn
-- 覆盖: 新概念共 40 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-02 林业 × 职能 种苗繁育 | 2026-11-29 | 行业码: GB-02（继承自 02-技能_批次B_实体产业.sql/SK202392林业生产、02-技能_行业_BOSS-145/SK014761林业营造）| 编码区间 SK600829-SK600835 | 来源: [940000035] | 覆盖: 7 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600829', '种苗繁育', '["林木种苗"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000035"]'),
  ('SK600830', '林木种子采集处理', '["采种处理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600829', 2, 2, '["940000035"]'),
  ('SK600831', '播种育苗作业', '["大田育苗"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600829', 2, 2, '["940000035"]'),
  ('SK600832', '扦插育苗作业', '["扦插繁殖"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600829', 2, 2, '["940000035"]'),
  ('SK600833', '嫁接育苗作业', '["苗木嫁接"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600829', 2, 2, '["940000035"]'),
  ('SK600834', '容器育苗管理', '["营养袋育苗"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600829', 2, 2, '["940000035"]'),
  ('SK600835', '苗木出圃调运', '["苗木出圃"]', 'METHOD', NULL, '["生产/制造","供应链/采购"]', 'MINED', 'SK600829', 2, 2, '["940000035"]');

COMMIT;

-- BATCH: 行业 GB-02 林业 × 职能 营造林 | 2026-11-29 | 行业码: GB-02（继承自 02-技能_批次B_实体产业.sql/SK202392林业生产、02-技能_行业_BOSS-145/SK014761林业营造）| 编码区间 SK600836-SK600843 | 来源: [940000035],[940000036] | 覆盖: 8 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600836', '营造林', '["造林绿化"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000035"]'),
  ('SK600837', '立地调查与造林设计', '["造林作业设计"]', 'METHOD', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK600836', 2, 2, '["940000035"]'),
  ('SK600838', '植苗造林作业', '["植苗造林"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600836', 2, 2, '["940000035"]'),
  ('SK600839', '直播造林作业', '["直播造林"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600836', 2, 2, '["940000035"]'),
  ('SK600840', '飞播造林组织', '["飞播造林"]', 'METHOD', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK600836', 2, 2, '["940000035"]'),
  ('SK600841', '幼林抚育管护', '["未成林抚育"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600836', 2, 2, '["940000036"]'),
  ('SK600842', '退化林修复作业', '["退化林修复"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600836', 2, 2, '["940000036"]'),
  ('SK600843', '封山育林管护', '["封山育林"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600836', 2, 2, '["940000036"]');

COMMIT;

-- BATCH: 行业 GB-02 林业 × 职能 森林经营 | 2026-11-29 | 行业码: GB-02（继承自 02-技能_批次B_实体产业.sql/SK202392林业生产、02-技能_行业_BOSS-145/SK014761林业营造）| 编码区间 SK600844-SK600848 | 来源: [940000036] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600844', '森林经营', '["森林抚育经营"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000036"]'),
  ('SK600845', '森林资源调查', '["森林调查"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK600844', 2, 2, '["940000036"]'),
  ('SK600846', '伐区调查设计', '["伐区设计"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK600844', 2, 2, '["940000036"]'),
  ('SK600847', '抚育采伐施工', '["间伐施工"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600844', 2, 2, '["940000036"]'),
  ('SK600848', '低产林改造', '["低效林改造"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600844', 2, 2, '["940000036"]');

COMMIT;

-- BATCH: 行业 GB-02 林业 × 职能 森林保护 | 2026-11-29 | 行业码: GB-02（继承自 02-技能_批次B_实体产业.sql/SK202392林业生产、02-技能_行业_BOSS-145/SK014761林业营造）| 编码区间 SK600849-SK600853 | 来源: [940000036],[940000051] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600849', '森林保护', '["森林防护"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', NULL, 1, 2, '["940000036"]'),
  ('SK600850', '林业有害生物监测预报', '["林业有害生物测报"]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'MINED', 'SK600849', 2, 2, '["940000036"]'),
  ('SK600851', '松材线虫病防控', '["松线虫除治"]', 'SKILL', NULL, '["质量/工艺"]', 'MINED', 'SK600849', 2, 2, '["940000036"]'),
  ('SK600852', '森林火灾预防扑救', '["森林防火灭火"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK600849', 2, 2, '["940000036"]'),
  ('SK600853', '山林巡查管护', '["护林巡查"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600849', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-02 林业 × 职能 木材采运 | 2026-11-29 | 行业码: GB-02（继承自 02-技能_批次B_实体产业.sql/SK202392林业生产、02-技能_行业_BOSS-145/SK014761林业营造）| 编码区间 SK600854-SK600857 | 来源: [940000036],[940000051] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600854', '木材采运', '["木材采伐运输"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000051"]'),
  ('SK600855', '油锯采伐作业', '["油锯伐木"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600854', 2, 2, '["940000051"]'),
  ('SK600856', '集材作业', '["原木集材"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600854', 2, 2, '["940000051"]'),
  ('SK600857', '伐区清理更新', '["迹地清理"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600854', 2, 2, '["940000036"]');

COMMIT;

-- BATCH: 行业 GB-02 林业 × 职能 经济林与林下经济 | 2026-11-29 | 行业码: GB-02（继承自 02-技能_批次B_实体产业.sql/SK202392林业生产、02-技能_行业_BOSS-145/SK014761林业营造）| 编码区间 SK600858-SK600862 | 来源: [940000035],[940000036] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600858', '经济林与林下经济', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600859', '油茶丰产栽培', '["油茶种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600858', 2, 2, '["940000035"]'),
  ('SK600860', '核桃栽培管理', '["核桃种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600858', 2, 2, '["940000035"]'),
  ('SK600861', '林下种植经营', '["林下中药材"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600858', 2, 2, '["940000036"]'),
  ('SK600862', '林下养殖经营', '["林下养鸡"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600858', 2, 2, '["940000036"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK600858 经济林与林下经济

-- BATCH: 行业 GB-02 林业 × 职能 竹林经营 | 2026-11-29 | 行业码: GB-02（继承自 02-技能_批次B_实体产业.sql/SK202392林业生产、02-技能_行业_BOSS-145/SK014761林业营造）| 编码区间 SK600863-SK600865 | 来源: [940000036] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600863', '竹林经营', '["竹林培育"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000036"]'),
  ('SK600864', '竹林抚育管理', '["竹园管理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600863', 2, 2, '["940000036"]'),
  ('SK600865', '竹笋采收', '["挖笋作业"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600863', 2, 2, '["940000036"]');

COMMIT;

-- BATCH: 行业 GB-02 林业 × 职能 林特产品采集 | 2026-11-29 | 行业码: GB-02（继承自 02-技能_批次B_实体产业.sql/SK202392林业生产、02-技能_行业_BOSS-145/SK014761林业营造）| 编码区间 SK600866-SK600868 | 来源: [940000051] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600866', '林特产品采集', '["林副产品采集"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000051"]'),
  ('SK600867', '松脂采集', '["采脂作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600866', 2, 2, '["940000051"]'),
  ('SK600868', '野生菌类采集管理', '["野生菌采收"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600866', 2, 2, '["940000051"]');

COMMIT;

