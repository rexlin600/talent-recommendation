-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-105 汽车 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-105/GB-36/GB-526/GB-8111 | 职能格: 车辆工程基础、汽车供应链与物流、汽车营销与品牌、渠道管理与经销商赋能、汽车金融与保险、商用车与专用车、出海与国际化
-- 来源:
-- [920000263] GB 7258-2017 机动车运行安全技术条件 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=06A0C376A0CA7B14E93106194C99730F
-- [920000264] 汽车行业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 68 条新概念 | 缺口: 商用车细分场景、赛车运动、车辆改装细则留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-105 汽车 × 职能 车辆工程基础 | 2026-11-29 | 行业码: BOSS-105/GB-36/GB-526/GB-8111 | 编码区间 SK210305-SK210315 | 来源: 920000264 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210305', '车辆工程基础', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210306', '汽车理论与动力学', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210305', 2, 2, NULL),
  ('SK210307', '车辆动力学建模', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210306', 3, 2, NULL),
  ('SK210308', '汽车动力性与经济性计算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210306', 3, 2, NULL),
  ('SK210309', '制动与稳定性理论', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210306', 3, 2, NULL),
  ('SK210310', '汽车总体构造认知', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210306', 3, 2, NULL),
  ('SK210311', '汽车材料与车规基础', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210305', 2, 2, '["920000264"]'),
  ('SK210312', '汽车金属材料应用', '["车用钢材"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210311', 3, 2, '["920000264"]'),
  ('SK210313', '车用非金属材料', '["内饰材料"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210311', 3, 2, '["920000264"]'),
  ('SK210314', '车规元器件与选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210311', 3, 2, NULL),
  ('SK210315', '防腐与老化防护要求', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210311', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-105 汽车 × 职能 汽车供应链与物流 | 2026-11-29 | 行业码: BOSS-105/GB-36/GB-526/GB-8111 | 编码区间 SK210316-SK210326 | 来源: 920000264 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210316', '汽车供应链与物流', '[]', 'SKILL', NULL, '["供应链/采购"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210317', '计划与库存', '[]', 'METHOD', NULL, '["供应链/采购"]', 'MINED', 'SK210316', 2, 2, '["920000264"]'),
  ('SK210318', '产销协同计划', '["S&OP"]', 'METHOD', NULL, '["供应链/采购"]', 'MINED', 'SK210317', 3, 2, '["920000264"]'),
  ('SK210319', '库存与呆滞料治理', '[]', 'METHOD', NULL, '["供应链/采购"]', 'MINED', 'SK210317', 3, 2, '["920000264"]'),
  ('SK210320', '入厂物流与包装', '[]', 'METHOD', NULL, '["供应链/采购"]', 'MINED', 'SK210316', 2, 2, '["920000264"]'),
  ('SK210321', 'KD件包装与出口发运', '[]', 'METHOD', NULL, '["供应链/采购"]', 'MINED', 'SK210320', 3, 2, '["920000264"]'),
  ('SK210322', '线边配送规划执行', '[]', 'METHOD', NULL, '["供应链/采购"]', 'MINED', 'SK210320', 3, 2, '["920000264"]'),
  ('SK210323', '汽车包装方案设计', '[]', 'METHOD', NULL, '["供应链/采购"]', 'MINED', 'SK210320', 3, 2, '["920000264"]'),
  ('SK210324', '整车物流', '[]', 'METHOD', NULL, '["供应链/采购"]', 'LLM_GEN', 'SK210316', 2, 2, NULL),
  ('SK210325', '整车发运与在途管理', '["商品车物流"]', 'METHOD', NULL, '["供应链/采购"]', 'LLM_GEN', 'SK210324', 3, 2, NULL),
  ('SK210326', 'PDI交车检查组织', '[]', 'METHOD', NULL, '["供应链/采购"]', 'MINED', 'SK210324', 3, 2, '["920000264"]');

COMMIT;

-- BATCH: 行业 BOSS-105 汽车 × 职能 汽车营销与品牌 | 2026-11-29 | 行业码: BOSS-105/GB-36/GB-526/GB-8111 | 编码区间 SK210327-SK210338 | 来源: 920000264 | 覆盖: 12 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210327', '汽车营销与品牌', '[]', 'SKILL', NULL, '["市场/品牌"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210328', '品牌与传播', '[]', 'METHOD', NULL, '["市场/品牌"]', 'MINED', 'SK210327', 2, 2, '["920000264"]'),
  ('SK210329', '汽车品牌定位管理', '[]', 'METHOD', NULL, '["市场/品牌"]', 'LLM_GEN', 'SK210328', 3, 2, NULL),
  ('SK210330', '新车上市传播策划', '["上市发布会"]', 'METHOD', NULL, '["市场/品牌"]', 'MINED', 'SK210328', 3, 2, '["920000264"]'),
  ('SK210331', '数字媒介投放', '["信息流投放"]', 'METHOD', NULL, '["市场/品牌"]', 'MINED', 'SK210328', 3, 2, '["920000264"]'),
  ('SK210332', '公关与舆情应对', '[]', 'METHOD', NULL, '["市场/品牌"]', 'MINED', 'SK210328', 3, 2, '["920000264"]'),
  ('SK210333', '竞品分析与洞察', '[]', 'METHOD', NULL, '["市场/品牌"]', 'MINED', 'SK210328', 3, 2, '["920000264"]'),
  ('SK210334', '区域营销与活动', '[]', 'METHOD', NULL, '["市场/品牌"]', 'MINED', 'SK210327', 2, 2, '["920000264"]'),
  ('SK210335', '车展与巡展执行', '[]', 'METHOD', NULL, '["市场/品牌"]', 'MINED', 'SK210334', 3, 2, '["920000264"]'),
  ('SK210336', '试乘试驾活动组织', '[]', 'METHOD', NULL, '["市场/品牌"]', 'MINED', 'SK210334', 3, 2, '["920000264"]'),
  ('SK210337', '区域营销费用管理', '[]', 'METHOD', NULL, '["市场/品牌"]', 'MINED', 'SK210334', 3, 2, '["920000264"]'),
  ('SK210338', '线索培育与转化分析', '[]', 'METHOD', NULL, '["市场/品牌"]', 'MINED', 'SK210334', 3, 2, '["920000264"]');

COMMIT;

-- BATCH: 行业 BOSS-105 汽车 × 职能 渠道管理与经销商赋能 | 2026-11-29 | 行业码: BOSS-105/GB-36/GB-526/GB-8111 | 编码区间 SK210339-SK210348 | 来源: 920000264 | 覆盖: 10 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210339', '渠道管理与经销商赋能', '[]', 'SKILL', NULL, '["销售","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210340', '渠道规划与政策', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK210339', 2, 2, '["920000264"]'),
  ('SK210341', '经销商网络规划', '["网点规划"]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK210340', 3, 2, '["920000264"]'),
  ('SK210342', '渠道政策与返利管理', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK210340', 3, 2, '["920000264"]'),
  ('SK210343', '经销商考核与赋能', '["经销商培训"]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK210340', 3, 2, '["920000264"]'),
  ('SK210344', '库存深度与价格秩序管理', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK210340', 3, 2, '["920000264"]'),
  ('SK210345', '大区销售管理', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK210339', 2, 2, '["920000264"]'),
  ('SK210346', '区域销量目标管理', '["批售管理"]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK210345', 3, 2, '["920000264"]'),
  ('SK210347', '大区团队管理经验', '[]', 'EXPERIENCE', '{"scope": "渠道管理与经销商赋能相关岗位", "evidence_criteria": ["带领区域团队完成销量与市占目标"], "auto_apply": false, "exclusions": ["仅个人销售"]}', '["销售","运营"]', 'MINED', 'SK210345', 3, 2, '["920000264"]'),
  ('SK210348', '重点客户与集团客户开发', '["大客户开发"]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK210345', 3, 2, '["920000264"]');

COMMIT;

-- BATCH: 行业 BOSS-105 汽车 × 职能 汽车金融与保险 | 2026-11-29 | 行业码: BOSS-105/GB-36/GB-526/GB-8111 | 编码区间 SK210349-SK210358 | 来源: 920000264 | 覆盖: 10 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210349', '汽车金融与保险', '[]', 'SKILL', NULL, '["销售","财务/审计"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210350', '汽车信贷与租赁', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210349', 2, 2, '["920000264"]'),
  ('SK210351', '汽车信贷方案设计', '["按揭方案"]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210350', 3, 2, '["920000264"]'),
  ('SK210352', '信审与风险控制', '["风控审核"]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210350', 3, 2, '["920000264"]'),
  ('SK210353', '融资租赁方案管理', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'LLM_GEN', 'SK210350', 3, 2, NULL),
  ('SK210354', '贷后管理与逾期催收', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210350', 3, 2, '["920000264"]'),
  ('SK210355', '车险与残值', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210349', 2, 2, '["920000264"]'),
  ('SK210356', '车险投保与理赔协助', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210355', 3, 2, '["920000264"]'),
  ('SK210357', '延保与增值产品销售', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'MINED', 'SK210355', 3, 2, '["920000264"]'),
  ('SK210358', '残值与保值回购管理', '[]', 'METHOD', NULL, '["销售","财务/审计"]', 'LLM_GEN', 'SK210355', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-105 汽车 × 职能 商用车与专用车 | 2026-11-29 | 行业码: BOSS-105/GB-36/GB-526/GB-8111 | 编码区间 SK210359-SK210366 | 来源: 920000264 | 覆盖: 8 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210359', '商用车与专用车', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210360', '商用车工程', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK210359', 2, 2, NULL),
  ('SK210361', '商用车底盘与承载设计', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK210360', 3, 2, NULL),
  ('SK210362', '货车车厢与上装匹配', '["专用车上装"]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK210360', 3, 2, NULL),
  ('SK210363', '客车车身与内饰布置', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK210360', 3, 2, NULL),
  ('SK210364', '商用车市场与运营', '[]', 'METHOD', NULL, '["研发/技术","销售"]', 'MINED', 'SK210359', 2, 2, '["920000264"]'),
  ('SK210365', '大客户车队销售', '["车队客户"]', 'METHOD', NULL, '["研发/技术","销售"]', 'MINED', 'SK210364', 3, 2, '["920000264"]'),
  ('SK210366', '商用车TCO运营分析', '["全生命周期成本"]', 'METHOD', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK210364', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-105 汽车 × 职能 出海与国际化 | 2026-11-29 | 行业码: BOSS-105/GB-36/GB-526/GB-8111 | 编码区间 SK210367-SK210372 | 来源: 920000264 | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210367', '出海与国际化', '[]', 'SKILL', NULL, '["项目管理","销售"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210368', '海外市场开拓', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210367', 2, 2, '["920000264"]'),
  ('SK210369', '整车出口合规管理', '["出口资质"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210368', 3, 2, '["920000264"]'),
  ('SK210370', '海外渠道开发与授权', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210368', 3, 2, '["920000264"]'),
  ('SK210371', '海外KD工厂建设', '["KD组装"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210368', 3, 2, '["920000264"]'),
  ('SK210372', '海外售后配件体系', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK210368', 3, 2, NULL);

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK210305 车辆工程基础
-- [REVIEW] SK210306 汽车理论与动力学
-- [REVIEW] SK210307 车辆动力学建模
-- [REVIEW] SK210308 汽车动力性与经济性计算
-- [REVIEW] SK210309 制动与稳定性理论
-- [REVIEW] SK210310 汽车总体构造认知
-- [REVIEW] SK210314 车规元器件与选型
-- [REVIEW] SK210315 防腐与老化防护要求
-- [REVIEW] SK210316 汽车供应链与物流
-- [REVIEW] SK210324 整车物流
-- [REVIEW] SK210325 整车发运与在途管理
-- [REVIEW] SK210327 汽车营销与品牌
-- [REVIEW] SK210329 汽车品牌定位管理
-- [REVIEW] SK210339 渠道管理与经销商赋能
-- [REVIEW] SK210349 汽车金融与保险
-- [REVIEW] SK210353 融资租赁方案管理
-- [REVIEW] SK210358 残值与保值回购管理
-- [REVIEW] SK210359 商用车与专用车
-- [REVIEW] SK210360 商用车工程
-- [REVIEW] SK210361 商用车底盘与承载设计
-- [REVIEW] SK210362 货车车厢与上装匹配
-- [REVIEW] SK210363 客车车身与内饰布置
-- [REVIEW] SK210366 商用车TCO运营分析
-- [REVIEW] SK210367 出海与国际化
-- [REVIEW] SK210372 海外售后配件体系
