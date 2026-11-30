-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-05 农、林、牧、渔专业及辅助性活动 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-05（国标门类 GB-A）| 继承源: 02-技能_批次B_实体产业.sql/SK202272农机作业+SK202278初加工+SK202283流通树、02-技能_行业_BOSS-145/SK014758
-- 来源:
-- [940000039] 农业机械安全监督管理条例 | 国务院 | https://www.gov.cn/zhengce/content/2010-09/11/content_5471.htm
-- [940000040] 农业生产托管服务指引与农业社会化服务规范 | 农业农村部 | https://www.moa.gov.cn
-- [940000051] 国家职业技能标准查询平台（农林牧渔与矿山工种全文） | 人力资源社会保障部技能人才评价工作网 | https://www.osta.org.cn
-- 覆盖: 新概念共 30 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-05 农、林、牧、渔专业及辅助性活动 × 职能 农业社会化服务 | 2026-11-29 | 行业码: GB-05（继承自 02-技能_批次B_实体产业.sql/SK202272农机作业+SK202278初加工+SK202283流通树、02-技能_行业_BOSS-145/SK014758）| 编码区间 SK600942-SK600946 | 来源: [940000040] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600942', '农业社会化服务', '["农业专业服务"]', 'SKILL', NULL, '["生产/制造","运营"]', 'MINED', NULL, 1, 2, '["940000040"]'),
  ('SK600943', '生产托管服务组织', '["农业生产托管"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600942', 2, 2, '["940000040"]'),
  ('SK600944', '统防统治服务', '["植保统防统治"]', 'SKILL', NULL, '["生产/制造","运营"]', 'MINED', 'SK600942', 2, 2, '["940000040"]'),
  ('SK600945', '代耕代种服务', '["代耕代种"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600942', 2, 2, '["940000040"]'),
  ('SK600946', '产供销一体化服务', '["一体化经营服务"]', 'METHOD', NULL, '["销售","供应链/采购"]', 'MINED', 'SK600942', 2, 2, '["940000040"]');

COMMIT;

-- BATCH: 行业 GB-05 农、林、牧、渔专业及辅助性活动 × 职能 农机维修与服务 | 2026-11-29 | 行业码: GB-05（继承自 02-技能_批次B_实体产业.sql/SK202272农机作业+SK202278初加工+SK202283流通树、02-技能_行业_BOSS-145/SK014758）| 编码区间 SK600947-SK600951 | 来源: [940000039] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600947', '农机维修与服务', '["农机社会化服务"]', 'SKILL', NULL, '["生产/制造","客户成功/售后"]', 'MINED', NULL, 1, 2, '["940000039"]'),
  ('SK600948', '农机故障诊断维修', '["农机修理"]', 'SKILL', NULL, '["生产/制造","客户成功/售后"]', 'MINED', 'SK600947', 2, 2, '["940000039"]'),
  ('SK600949', '农机具保养入库', '["机具入库保养"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600947', 2, 2, '["940000039"]'),
  ('SK600950', '农机作业质量验收', '["作业质量检查"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK600947', 2, 2, '["940000039"]'),
  ('SK600951', '农机安全检验协助', '["农机年检协助"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK600947', 2, 2, '["940000039"]');

COMMIT;

-- BATCH: 行业 GB-05 农、林、牧、渔专业及辅助性活动 × 职能 农产品初加工服务 | 2026-11-29 | 行业码: GB-05（继承自 02-技能_批次B_实体产业.sql/SK202272农机作业+SK202278初加工+SK202283流通树、02-技能_行业_BOSS-145/SK014758）| 编码区间 SK600952-SK600957 | 来源: [940000051] | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600952', '农产品初加工服务', '["产地初加工"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000051"]'),
  ('SK600953', '稻谷清理砻碾', '["稻谷加工"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600952', 2, 2, '["940000051"]'),
  ('SK600954', '小麦制粉作业', '["面粉加工"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600952', 2, 2, '["940000051"]'),
  ('SK600955', '油料压榨预处理', '["榨油预处理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600952', 2, 2, '["940000051"]'),
  ('SK600956', '籽棉轧花加工', '["轧花作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600952', 2, 2, '["940000051"]'),
  ('SK600957', '果蔬干制加工', '["果蔬烘干"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600952', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-05 农、林、牧、渔专业及辅助性活动 × 职能 动植物疫病防控服务 | 2026-11-29 | 行业码: GB-05（继承自 02-技能_批次B_实体产业.sql/SK202272农机作业+SK202278初加工+SK202283流通树、02-技能_行业_BOSS-145/SK014758）| 编码区间 SK600958-SK600960 | 来源: [940000051] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600958', '动植物疫病防控服务', '["疫病防治服务"]', 'SKILL', NULL, '["质量/工艺","医疗/护理"]', 'MINED', NULL, 1, 2, '["940000051"]'),
  ('SK600959', '疫情采样送检', '["病料采样送检"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK600958', 2, 2, '["940000051"]'),
  ('SK600960', '疫情监测报告', '["疫病报告"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK600958', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-05 农、林、牧、渔专业及辅助性活动 × 职能 农村能源服务 | 2026-11-29 | 行业码: GB-05（继承自 02-技能_批次B_实体产业.sql/SK202272农机作业+SK202278初加工+SK202283流通树、02-技能_行业_BOSS-145/SK014758）| 编码区间 SK600961-SK600964 | 来源: [940000051] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600961', '农村能源服务', '["农村能源利用"]', 'SKILL', NULL, '["生产/制造","运营"]', 'MINED', NULL, 1, 2, '["940000051"]'),
  ('SK600962', '沼气工程运维', '["户用沼气维护"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600961', 2, 2, '["940000051"]'),
  ('SK600963', '秸秆收储运组织', '["秸秆收储运"]', 'METHOD', NULL, '["供应链/采购","运营"]', 'MINED', 'SK600961', 2, 2, '["940000051"]'),
  ('SK600964', '节能炉灶改造推广', '["省柴节煤炉灶"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK600961', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-05 农、林、牧、渔专业及辅助性活动 × 职能 农田水利服务 | 2026-11-29 | 行业码: GB-05（继承自 02-技能_批次B_实体产业.sql/SK202272农机作业+SK202278初加工+SK202283流通树、02-技能_行业_BOSS-145/SK014758）| 编码区间 SK600965-SK600967 | 来源: [940000051] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600965', '农田水利服务', '["灌排服务"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000051"]'),
  ('SK600966', '灌排渠系维护', '["渠道清淤维护"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600965', 2, 2, '["940000051"]'),
  ('SK600967', '泵站运行维护', '["灌溉泵站运维"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600965', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-05 农、林、牧、渔专业及辅助性活动 × 职能 林渔辅助服务 | 2026-11-29 | 行业码: GB-05（继承自 02-技能_批次B_实体产业.sql/SK202272农机作业+SK202278初加工+SK202283流通树、02-技能_行业_BOSS-145/SK014758）| 编码区间 SK600968-SK600971 | 来源: [940000051] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600968', '林渔辅助服务', '[]', 'SKILL', NULL, '["生产/制造","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600969', '林业调查规划设计', '["林业调查设计"]', 'SKILL', NULL, '["研发/技术","项目管理"]', 'MINED', 'SK600968', 2, 2, '["940000051"]'),
  ('SK600970', '渔需物资供应服务', '["渔资供应"]', 'SKILL', NULL, '["供应链/采购","销售"]', 'MINED', 'SK600968', 2, 2, '["940000051"]'),
  ('SK600971', '水产品代销服务', '["水产品购销"]', 'SKILL', NULL, '["销售","供应链/采购"]', 'MINED', 'SK600968', 2, 2, '["940000051"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK600968 林渔辅助服务

