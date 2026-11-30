-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-11 开采专业及辅助性活动 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-11（国标门类 GB-B）| 继承源: 02-技能_批次B_实体产业.sql/SK203224矿山地质测量+SK203232选厂自动化树、02-技能_行业_BOSS-132/SK210843勘查+SK210867机电
-- 来源:
-- [940000046] GB 16423-2020 金属非金属矿山安全规程 | 应急管理部 国家矿山安全监察局 | https://www.chinamine-safety.gov.cn/zfxxgk/fdzdgknr/zcfg/hybz_01/fmks/202012/P020201223408397922917.pdf
-- [940000049] 地质钻探与岩心钻探规程（DZ/T 0007 等） | 自然资源部 | https://www.mnr.gov.cn
-- [940000050] 矿山救护规程（AQ 1008）与煤矿应急预案编制指南 | 应急管理部 | https://www.mem.gov.cn
-- 覆盖: 新概念共 25 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-11 开采专业及辅助性活动 × 职能 矿山开采设计服务 | 2026-11-29 | 行业码: GB-11（继承自 02-技能_批次B_实体产业.sql/SK203224矿山地质测量+SK203232选厂自动化树、02-技能_行业_BOSS-132/SK210843勘查+SK210867机电）| 编码区间 SK601108-SK601111 | 来源: [940000049] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601108', '矿山开采设计服务', '["采矿设计服务"]', 'SKILL', NULL, '["研发/技术","项目管理"]', 'MINED', NULL, 1, 2, '["940000049"]'),
  ('SK601109', '开采境界优化设计', '["露天境界优化"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601108', 2, 2, '["940000049"]'),
  ('SK601110', '采矿方法选择论证', '["采矿方案论证"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601108', 2, 2, '["940000049"]'),
  ('SK601111', '矿山产能核定咨询', '["生产能力核定"]', 'METHOD', NULL, '["研发/技术","项目管理"]', 'MINED', 'SK601108', 2, 2, '["940000049"]');

COMMIT;

-- BATCH: 行业 GB-11 开采专业及辅助性活动 × 职能 钻探工程服务 | 2026-11-29 | 行业码: GB-11（继承自 02-技能_批次B_实体产业.sql/SK203224矿山地质测量+SK203232选厂自动化树、02-技能_行业_BOSS-132/SK210843勘查+SK210867机电）| 编码区间 SK601112-SK601116 | 来源: [940000049] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601112', '钻探工程服务', '["勘探钻探服务"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', NULL, 1, 2, '["940000049"]'),
  ('SK601113', '岩心钻探施工', '["钻探机台作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601112', 2, 2, '["940000049"]'),
  ('SK601114', '绳索取芯钻进', '["绳索取芯工艺"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601112', 2, 2, '["940000049"]'),
  ('SK601115', '定向钻进服务', '["定向钻孔服务"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK601112', 2, 2, '["940000049"]'),
  ('SK601116', '水文孔施工', '["水文地质孔钻进"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601112', 2, 2, '["940000049"]');

COMMIT;

-- BATCH: 行业 GB-11 开采专业及辅助性活动 × 职能 井巷工程服务 | 2026-11-29 | 行业码: GB-11（继承自 02-技能_批次B_实体产业.sql/SK203224矿山地质测量+SK203232选厂自动化树、02-技能_行业_BOSS-132/SK210843勘查+SK210867机电）| 编码区间 SK601117-SK601121 | 来源: [940000049] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601117', '井巷工程服务', '["矿井建设工程"]', 'SKILL', NULL, '["生产/制造","项目管理"]', 'MINED', NULL, 1, 2, '["940000049"]'),
  ('SK601118', '立井冻结法凿井', '["冻结凿井作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601117', 2, 2, '["940000049"]'),
  ('SK601119', '斜井表土段施工', '["表土段掘砌"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601117', 2, 2, '["940000049"]'),
  ('SK601120', '巷道机械化快掘', '["岩巷快掘作业线"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601117', 2, 2, '["940000049"]'),
  ('SK601121', '天井钻机扩孔', '["天井钻进作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601117', 2, 2, '["940000049"]');

COMMIT;

-- BATCH: 行业 GB-11 开采专业及辅助性活动 × 职能 爆破工程服务 | 2026-11-29 | 行业码: GB-11（继承自 02-技能_批次B_实体产业.sql/SK203224矿山地质测量+SK203232选厂自动化树、02-技能_行业_BOSS-132/SK210843勘查+SK210867机电）| 编码区间 SK601122-SK601126 | 来源: [940000046] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601122', '爆破工程服务', '["矿山爆破服务"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', NULL, 1, 2, '["940000046"]'),
  ('SK601123', '中深孔爆破设计', '["台阶爆破设计"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601122', 2, 2, '["940000046"]'),
  ('SK601124', '数码电子雷管起爆', '["电子雷管网路"]', 'TOOL', NULL, '["生产/制造"]', 'MINED', 'SK601122', 2, 2, '["940000046"]'),
  ('SK601125', '爆破振动监测', '["振速监测"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK601122', 2, 2, '["940000046"]'),
  ('SK601126', '二次破碎作业', '["大块二次破碎"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601122', 2, 2, '["940000046"]');

COMMIT;

-- BATCH: 行业 GB-11 开采专业及辅助性活动 × 职能 矿山设备维保服务 | 2026-11-29 | 行业码: GB-11（继承自 02-技能_批次B_实体产业.sql/SK203224矿山地质测量+SK203232选厂自动化树、02-技能_行业_BOSS-132/SK210843勘查+SK210867机电）| 编码区间 SK601127-SK601129 | 来源: [940000046] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601127', '矿山设备维保服务', '["矿用设备维修服务"]', 'SKILL', NULL, '["客户成功/售后","生产/制造"]', 'MINED', NULL, 1, 2, '["940000046"]'),
  ('SK601128', '矿用卡车大修组织', '["矿卡大修"]', 'METHOD', NULL, '["客户成功/售后"]', 'MINED', 'SK601127', 2, 2, '["940000046"]'),
  ('SK601129', '凿岩台车维修', '["台车故障维修"]', 'SKILL', NULL, '["客户成功/售后","生产/制造"]', 'MINED', 'SK601127', 2, 2, '["940000046"]');

COMMIT;

-- BATCH: 行业 GB-11 开采专业及辅助性活动 × 职能 矿山安全托管服务 | 2026-11-29 | 行业码: GB-11（继承自 02-技能_批次B_实体产业.sql/SK203224矿山地质测量+SK203232选厂自动化树、02-技能_行业_BOSS-132/SK210843勘查+SK210867机电）| 编码区间 SK601130-SK601132 | 来源: [940000050] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601130', '矿山安全托管服务', '["安全技术服务托管"]', 'SKILL', NULL, '["法务/合规","运营"]', 'MINED', NULL, 1, 2, '["940000050"]'),
  ('SK601131', '双重预防机制建设', '["风险分级管控建设"]', 'METHOD', NULL, '["法务/合规"]', 'MINED', 'SK601130', 2, 2, '["940000050"]'),
  ('SK601132', '安全培训考核组织', '["安全培训取证"]', 'METHOD', NULL, '["教育/培训","法务/合规"]', 'MINED', 'SK601130', 2, 2, '["940000050"]');

COMMIT;

