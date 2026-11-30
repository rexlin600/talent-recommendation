-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-129 化工 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-129/GB-26 | 职能格: 化工工艺与生产操作、化工过程安全、化工设备维修、化验分析与研发、化工销售与技术服务
-- 来源:
-- [920000282] 化工行业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 45 条新概念 | 缺口: 精细化学品配方细节、聚合工艺模型化留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-129 化工 × 职能 化工工艺与生产操作 | 2026-11-29 | 行业码: BOSS-129/GB-26 | 编码区间 SK210535-SK210546 | 来源: 920000282 | 覆盖: 12 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210535', '化工工艺与生产操作', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210536', '单元操作与工艺', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210535', 2, 2, '["920000282"]'),
  ('SK210537', '精馏塔操作与调优', '["精馏"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210536', 3, 2, '["920000282"]'),
  ('SK210538', '反应釜投料与控温', '["釜式反应"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210536', 3, 2, '["920000282"]'),
  ('SK210539', '结晶与过滤分离', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK210536', 3, 2, NULL),
  ('SK210540', '干燥与造粒操作', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210536', 3, 2, '["920000282"]'),
  ('SK210541', '萃取与吸收操作', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK210536', 3, 2, NULL),
  ('SK210542', '装置操作管理', '[]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210535', 2, 2, '["920000282"]'),
  ('SK210543', '内操DCS监控操作', '[]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210542', 3, 2, '["920000282"]'),
  ('SK210544', '外操巡检与切换', '["现场巡检"]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210542', 3, 2, '["920000282"]'),
  ('SK210545', '开停车组织', '["开车方案"]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210542', 3, 2, '["920000282"]'),
  ('SK210546', '异常工况处置', '["超温超压处置"]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210542', 3, 2, '["920000282"]');

COMMIT;

-- BATCH: 行业 BOSS-129 化工 × 职能 化工过程安全 | 2026-11-29 | 行业码: BOSS-129/GB-26 | 编码区间 SK210547-SK210555 | 来源: 920000282 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210547', '化工过程安全', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210548', '过程安全分析', '[]', 'METHOD', NULL, '["法务/合规"]', 'MINED', 'SK210547', 2, 2, '["920000282"]'),
  ('SK210549', 'HAZOP危险与可操作性分析', '["HAZOP主持"]', 'METHOD', NULL, '["法务/合规"]', 'MINED', 'SK210548', 3, 2, '["920000282"]'),
  ('SK210550', '反应风险评估', '["热失控评估"]', 'METHOD', NULL, '["法务/合规"]', 'MINED', 'SK210548', 3, 2, '["920000282"]'),
  ('SK210551', '工艺安全管理PSM', '["过程安全管理"]', 'METHOD', NULL, '["法务/合规"]', 'MINED', 'SK210548', 3, 2, '["920000282"]'),
  ('SK210552', '变更管理MOC', '[]', 'METHOD', NULL, '["法务/合规"]', 'MINED', 'SK210548', 3, 2, '["920000282"]'),
  ('SK210553', '化工危化品管理', '[]', 'METHOD', NULL, '["法务/合规"]', 'MINED', 'SK210547', 2, 2, '["920000282"]'),
  ('SK210554', '重大危险源管理', '["包保责任制"]', 'METHOD', NULL, '["法务/合规"]', 'MINED', 'SK210553', 3, 2, '["920000282"]'),
  ('SK210555', '氮气置换与吹扫作业', '[]', 'METHOD', NULL, '["法务/合规"]', 'MINED', 'SK210553', 3, 2, '["920000282"]');

COMMIT;

-- BATCH: 行业 BOSS-129 化工 × 职能 化工设备维修 | 2026-11-29 | 行业码: BOSS-129/GB-26 | 编码区间 SK210556-SK210564 | 来源: 920000282 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210556', '化工设备维修', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210557', '动设备维修', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210556', 2, 2, '["920000282"]'),
  ('SK210558', '压缩机组的运行维护', '["往复压缩机"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210557', 3, 2, '["920000282"]'),
  ('SK210559', '搅拌器与减速机维修', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210557', 3, 2, '["920000282"]'),
  ('SK210560', '转动设备振动监测', '["振动值判断"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210557', 3, 2, '["920000282"]'),
  ('SK210561', '静设备与防腐', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210556', 2, 2, '["920000282"]'),
  ('SK210562', '换热器清洗与查漏', '["试压查漏"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210561', 3, 2, '["920000282"]'),
  ('SK210563', '管道与阀门维修', '["带压堵漏"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210561', 3, 2, '["920000282"]'),
  ('SK210564', '防腐衬里与保温维护', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK210561', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-129 化工 × 职能 化验分析与研发 | 2026-11-29 | 行业码: BOSS-129/GB-26 | 编码区间 SK210565-SK210573 | 来源: 920000282 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210565', '化验分析与研发', '[]', 'SKILL', NULL, '["质量/工艺","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210566', '化工分析', '[]', 'SKILL', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210565', 2, 2, '["920000282"]'),
  ('SK210567', '气相色谱GC分析', '["GC操作"]', 'SKILL', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210566', 3, 2, '["920000282"]'),
  ('SK210568', '液相色谱HPLC分析', '["HPLC操作"]', 'SKILL', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210566', 3, 2, '["920000282"]'),
  ('SK210569', '滴定与常规理化分析', '[]', 'SKILL', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210566', 3, 2, '["920000282"]'),
  ('SK210570', '水分与 Karl Fischer 测定', '["卡尔费休"]', 'SKILL', NULL, '["质量/工艺","研发/技术"]', 'LLM_GEN', 'SK210566', 3, 2, NULL),
  ('SK210571', '化工工艺研发', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210565', 2, 2, '["920000282"]'),
  ('SK210572', '配方开发与优化', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'LLM_GEN', 'SK210571', 3, 2, NULL),
  ('SK210573', '合成路线优化', '["收率提升"]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'LLM_GEN', 'SK210571', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-129 化工 × 职能 化工销售与技术服务 | 2026-11-29 | 行业码: BOSS-129/GB-26 | 编码区间 SK210574-SK210579 | 来源: 920000282 | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210574', '化工销售与技术服务', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210575', '化工营销', '[]', 'METHOD', NULL, '["销售"]', 'MINED', 'SK210574', 2, 2, '["920000282"]'),
  ('SK210576', '化工产品销售管理', '["渠道分销"]', 'METHOD', NULL, '["销售"]', 'MINED', 'SK210575', 3, 2, '["920000282"]'),
  ('SK210577', '应用技术服务', '["打样应用"]', 'METHOD', NULL, '["销售"]', 'MINED', 'SK210575', 3, 2, '["920000282"]'),
  ('SK210578', '危化品物流与合规交付', '["危化品运输"]', 'METHOD', NULL, '["销售"]', 'MINED', 'SK210575', 3, 2, '["920000282"]'),
  ('SK210579', '价格与库存管理', '["行情研判"]', 'METHOD', NULL, '["销售"]', 'MINED', 'SK210575', 3, 2, '["920000282"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK210535 化工工艺与生产操作
-- [REVIEW] SK210539 结晶与过滤分离
-- [REVIEW] SK210541 萃取与吸收操作
-- [REVIEW] SK210547 化工过程安全
-- [REVIEW] SK210556 化工设备维修
-- [REVIEW] SK210564 防腐衬里与保温维护
-- [REVIEW] SK210565 化验分析与研发
-- [REVIEW] SK210570 水分与 Karl Fischer 测定
-- [REVIEW] SK210572 配方开发与优化
-- [REVIEW] SK210573 合成路线优化
-- [REVIEW] SK210574 化工销售与技术服务
