-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-122 能源·化工·环保 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-122/GB-26/GB-44/GB-77 | 职能格: 电气与自控工程、安全环保与职业健康、项目工程建设、商务与招投标、设备管理与检维修、化验计量与质量、智慧能源与双碳
-- 来源:
-- [920000279] 能源化工环保行业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 52 条新概念 | 缺口: 核电与氢能基础设施细则留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-122 能源·化工·环保 × 职能 电气与自控工程 | 2026-11-29 | 行业码: BOSS-122/GB-26/GB-44/GB-77 | 编码区间 SK210373-SK210384 | 来源: 920000279 | 覆盖: 12 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210373', '电气与自控工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210374', '供配电系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210373', 2, 2, '["920000279"]'),
  ('SK210375', '工厂供配电设计', '["变配电系统"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210374', 3, 2, '["920000279"]'),
  ('SK210376', '电动机控制与保护', '["电机回路"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210374', 3, 2, '["920000279"]'),
  ('SK210377', '防爆电气选型', '["防爆等级"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210374', 3, 2, '["920000279"]'),
  ('SK210378', 'UPS与应急电源管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210374', 3, 2, '["920000279"]'),
  ('SK210379', '自动化控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210373', 2, 2, '["920000279"]'),
  ('SK210380', 'DCS组态与调试', '["集散控制"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210379', 3, 2, '["920000279"]'),
  ('SK210381', 'PLC程序开发维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210379', 3, 2, '["920000279"]'),
  ('SK210382', '联锁与SIS安全仪表', '["安全联锁"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210379', 3, 2, NULL),
  ('SK210383', '仪表回路校验', '["回路测试"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210379', 3, 2, '["920000279"]'),
  ('SK210384', 'SCADA组态监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210379', 3, 2, '["920000279"]');

COMMIT;

-- BATCH: 行业 BOSS-122 能源·化工·环保 × 职能 安全环保与职业健康 | 2026-11-29 | 行业码: BOSS-122/GB-26/GB-44/GB-77 | 编码区间 SK210385-SK210393 | 来源: 920000279 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210385', '安全环保与职业健康', '[]', 'SKILL', NULL, '["法务/合规","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210386', '安全管理体系', '[]', 'METHOD', NULL, '["法务/合规","运营"]', 'MINED', 'SK210385', 2, 2, '["920000279"]'),
  ('SK210387', '特殊作业许可管理', '["动火作业票"]', 'METHOD', NULL, '["法务/合规","运营"]', 'MINED', 'SK210386', 3, 2, '["920000279"]'),
  ('SK210388', '应急预案与演练', '["应急演练"]', 'METHOD', NULL, '["法务/合规","运营"]', 'MINED', 'SK210386', 3, 2, '["920000279"]'),
  ('SK210389', '事故调查与分析', '["事故原因分析"]', 'METHOD', NULL, '["法务/合规","运营"]', 'MINED', 'SK210386', 3, 2, '["920000279"]'),
  ('SK210390', '环保与职业健康', '[]', 'METHOD', NULL, '["法务/合规","运营"]', 'MINED', 'SK210385', 2, 2, '["920000279"]'),
  ('SK210391', '危废合规管理', '["危废台账"]', 'METHOD', NULL, '["法务/合规","运营"]', 'MINED', 'SK210390', 3, 2, '["920000279"]'),
  ('SK210392', '职业病危害防护', '["职业健康监护"]', 'METHOD', NULL, '["法务/合规","运营"]', 'MINED', 'SK210390', 3, 2, '["920000279"]'),
  ('SK210393', '清洁生产审核参与', '[]', 'METHOD', NULL, '["法务/合规","运营"]', 'LLM_GEN', 'SK210390', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-122 能源·化工·环保 × 职能 项目工程建设 | 2026-11-29 | 行业码: BOSS-122/GB-26/GB-44/GB-77 | 编码区间 SK210394-SK210399 | 来源: 920000279 | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210394', '项目工程建设', '[]', 'SKILL', NULL, '["项目管理"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210395', '能源化工工程项目管理', '[]', 'METHOD', NULL, '["项目管理"]', 'MINED', 'SK210394', 2, 2, '["920000279"]'),
  ('SK210396', '能源项目报批报建', '["立项备案"]', 'METHOD', NULL, '["项目管理"]', 'MINED', 'SK210395', 3, 2, '["920000279"]'),
  ('SK210397', '工程进度与费用控制', '["进度款审核"]', 'METHOD', NULL, '["项目管理"]', 'MINED', 'SK210395', 3, 2, '["920000279"]'),
  ('SK210398', '竣工验收与移交', '["竣工验收"]', 'METHOD', NULL, '["项目管理"]', 'MINED', 'SK210395', 3, 2, '["920000279"]'),
  ('SK210399', '施工分包与安全管理', '[]', 'METHOD', NULL, '["项目管理"]', 'MINED', 'SK210395', 3, 2, '["920000279"]');

COMMIT;

-- BATCH: 行业 BOSS-122 能源·化工·环保 × 职能 商务与招投标 | 2026-11-29 | 行业码: BOSS-122/GB-26/GB-44/GB-77 | 编码区间 SK210400-SK210405 | 来源: 920000279 | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210400', '商务与招投标', '[]', 'SKILL', NULL, '["销售","财务/审计"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210401', '投标与合同', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210400', 2, 2, '["920000279"]'),
  ('SK210402', '投标文件编制', '["标书编制"]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210401', 3, 2, '["920000279"]'),
  ('SK210403', '投标报价测算', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210401', 3, 2, '["920000279"]'),
  ('SK210404', '合同谈判与履约管理', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210401', 3, 2, '["920000279"]'),
  ('SK210405', 'PPP与特许经营模式', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'LLM_GEN', 'SK210401', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-122 能源·化工·环保 × 职能 设备管理与检维修 | 2026-11-29 | 行业码: BOSS-122/GB-26/GB-44/GB-77 | 编码区间 SK210406-SK210411 | 来源: 920000279 | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210406', '设备管理与检维修', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210407', '能源化工设备完整性管理', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210406', 2, 2, '["920000279"]'),
  ('SK210408', '设备点检定修制', '["点检定修"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210407', 3, 2, '["920000279"]'),
  ('SK210409', '特种设备管理', '["压力容器管理"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210407', 3, 2, '["920000279"]'),
  ('SK210410', '润滑与腐蚀防护', '["设备防腐"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210407', 3, 2, '["920000279"]'),
  ('SK210411', '大修组织管理', '["装置大修"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210407', 3, 2, '["920000279"]');

COMMIT;

-- BATCH: 行业 BOSS-122 能源·化工·环保 × 职能 化验计量与质量 | 2026-11-29 | 行业码: BOSS-122/GB-26/GB-44/GB-77 | 编码区间 SK210412-SK210415 | 来源: 920000279 | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210412', '化验计量与质量', '[]', 'SKILL', NULL, '["质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210413', '化验与计量', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210412', 2, 2, '["920000279"]'),
  ('SK210414', '采样与制样规范', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210413', 3, 2, '["920000279"]'),
  ('SK210415', '能源计量与统计', '["计量器具"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210413', 3, 2, '["920000279"]');

COMMIT;

-- BATCH: 行业 BOSS-122 能源·化工·环保 × 职能 智慧能源与双碳 | 2026-11-29 | 行业码: BOSS-122/GB-26/GB-44/GB-77 | 编码区间 SK210416-SK210424 | 来源: 920000279 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210416', '智慧能源与双碳', '[]', 'SKILL', NULL, '["运营","数据/算法"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210417', '综合能源与节能', '[]', 'METHOD', NULL, '["运营","数据/算法"]', 'MINED', 'SK210416', 2, 2, '["920000279"]'),
  ('SK210418', '综合能源服务方案', '["多能互补"]', 'METHOD', NULL, '["运营","数据/算法"]', 'MINED', 'SK210417', 3, 2, '["920000279"]'),
  ('SK210419', '能源管理体系建设', '["ISO50001"]', 'METHOD', NULL, '["运营","数据/算法"]', 'MINED', 'SK210417', 3, 2, '["920000279"]'),
  ('SK210420', '节能诊断与改造', '["节能评估"]', 'METHOD', NULL, '["运营","数据/算法"]', 'MINED', 'SK210417', 3, 2, '["920000279"]'),
  ('SK210421', '碳管理', '[]', 'METHOD', NULL, '["运营","数据/算法"]', 'LLM_GEN', 'SK210416', 2, 2, NULL),
  ('SK210422', '碳盘查与碳核算', '["温室气体核算"]', 'METHOD', NULL, '["运营","数据/算法"]', 'LLM_GEN', 'SK210421', 3, 2, NULL),
  ('SK210423', '碳资产管理与交易', '["碳排放权"]', 'METHOD', NULL, '["运营","数据/算法"]', 'LLM_GEN', 'SK210421', 3, 2, NULL),
  ('SK210424', '绿电绿证交易', '[]', 'METHOD', NULL, '["运营","数据/算法"]', 'LLM_GEN', 'SK210421', 3, 2, NULL);

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK210373 电气与自控工程
-- [REVIEW] SK210382 联锁与SIS安全仪表
-- [REVIEW] SK210385 安全环保与职业健康
-- [REVIEW] SK210393 清洁生产审核参与
-- [REVIEW] SK210394 项目工程建设
-- [REVIEW] SK210400 商务与招投标
-- [REVIEW] SK210405 PPP与特许经营模式
-- [REVIEW] SK210406 设备管理与检维修
-- [REVIEW] SK210412 化验计量与质量
-- [REVIEW] SK210416 智慧能源与双碳
-- [REVIEW] SK210421 碳管理
-- [REVIEW] SK210422 碳盘查与碳核算
-- [REVIEW] SK210423 碳资产管理与交易
-- [REVIEW] SK210424 绿电绿证交易
