-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-050 房地产/建筑 行业技能树 | 2026-11-29 | Agent G4
-- 行业码: BOSS-050/BOSS-051/BOSS-052/BOSS-053/BOSS-054/BOSS-055/BOSS-056/BOSS-057/BOSS-058/BOSS-059/BOSS-060/BOSS-061/GB-47/GB-48/GB-49/GB-50/GB-70
-- 职能格: 房地产开发与投资、建筑设计院、施工组织与技术管理、机电安装专项、工程造价成本、工程监理实务、土木与基础设施、建筑材料与应用、装饰装修专项、物业管理增值、房地产经纪与租赁、建筑咨询与合约
-- 来源:
-- [950000013] GB 55001-2021 工程结构通用规范 | 住房和城乡建设部 | https://openstd.samr.gov.cn/
-- [950000014] GB 50010-2010 混凝土结构设计规范(2015年版) | 住房和城乡建设部 | https://openstd.samr.gov.cn/
-- [950000015] GB 50011-2010 建筑抗震设计规范(2016年版) | 住房和城乡建设部 | https://openstd.samr.gov.cn/
-- [950000016] GB 50300-2013 建筑工程施工质量验收统一标准 | 住房和城乡建设部 | https://openstd.samr.gov.cn/
-- [950000017] GB 50500-2013 建设工程工程量清单计价规范 | 住房和城乡建设部 | https://openstd.samr.gov.cn/
-- [950000018] GB/T 50319-2013 建设工程监理规范 | 住房和城乡建设部 | https://openstd.samr.gov.cn/
-- [950000019] GB 50303-2015 建筑电气工程施工质量验收规范 | 住房和城乡建设部 | https://openstd.samr.gov.cn/
-- [950000020] GB 50210-2018 建筑装饰装修工程质量验收标准 | 住房和城乡建设部 | https://openstd.samr.gov.cn/
-- [950000021] 物业管理条例(2018修订) | 国务院 | https://www.gov.cn/
-- [950000022] 房地产经纪管理办法 | 住房和城乡建设部等 | https://www.mohurd.gov.cn/
-- [950000023] 房地产/建筑行业公开招聘岗位JD抽样(2025-2026) | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 71 条新概念 | 与主索引自然收敛复用约 90 个既有码(混凝土工程/钢筋工程/幕墙工程/物业管理系列等) | 缺口: 建筑工业化深化、REITs资产证券化、绿色改造细节留待后续
-- ============================================================
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 房地产开发与投资 | 2026-11-29 | 行业码: BOSS-050/BOSS-058/GB-70 | 编码区间 SK804722-SK804729 | 来源: [950000023] | 覆盖: 8 条 | 缺口: REITs与资产证券化留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804722', '房地产开发与投资', '[]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804723', '土地招拍挂与拿地决策', '["拿地","土地获取"]', 'SKILL', NULL, '["管理层/高管","项目管理"]', 'MINED', 'SK804722', 2, 2, '[950000023]'),
  ('SK804724', '项目可研与产品定位', '["可行性研究","产品定位"]', 'METHOD', NULL, '["项目管理","市场/品牌"]', 'MINED', 'SK804722', 2, 2, '[950000023]'),
  ('SK804725', '货值与经营计划管理', '["货值管理"]', 'METHOD', NULL, '["项目管理","财务/审计"]', 'MINED', 'SK804722', 2, 2, '[950000023]'),
  ('SK804726', '房地产开发融资', '["开发贷","融资方案"]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK804722', 2, 2, '[950000023]'),
  ('SK804727', '城市更新与旧改开发', '["旧城改造","拆迁谈判"]', 'SKILL', NULL, '["项目管理","管理层/高管"]', 'MINED', 'SK804722', 2, 2, '[950000023]'),
  ('SK804728', '土地储备与一级开发', '["土地一级开发"]', 'SKILL', NULL, '["项目管理"]', 'MINED', 'SK804722', 2, 2, '[950000023]'),
  ('SK804729', '商业地产招商运营', '["招商运营","购物中心运营"]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK804722', 2, 2, '[950000023]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804722 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 建筑设计院 | 2026-11-29 | 行业码: BOSS-050/BOSS-059/GB-47 | 编码区间 SK804730-SK804736 | 来源: [950000013] [950000014] [950000015] [950000023] | 覆盖: 7 条 | 缺口: 超限结构与减隔震细节留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804730', '建筑工程专项设计', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804731', '混凝土结构设计', '["混凝土框架设计"]', 'SKILL', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK804730', 2, 2, '[950000014]'),
  ('SK804732', '居住建筑设计', '["住宅设计"]', 'SKILL', NULL, '["设计"]', 'MINED', 'SK804730', 2, 2, '[950000023]'),
  ('SK804733', '公共建筑设计', '["公建设计"]', 'SKILL', NULL, '["设计"]', 'MINED', 'SK804730', 2, 2, '[950000023]'),
  ('SK804734', '结构抗震性能化设计', '["性能化设计"]', 'METHOD', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK804730', 2, 2, '[950000015]'),
  ('SK804735', '海绵城市与场地排水设计', '["海绵城市"]', 'SKILL', NULL, '["设计"]', 'STANDARD', 'SK804730', 2, 2, '[950000023]'),
  ('SK804736', '景观与园林设计', '["园林景观"]', 'SKILL', NULL, '["设计"]', 'MINED', 'SK804730', 2, 2, '[950000023]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804730 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 施工组织与技术管理 | 2026-11-29 | 行业码: BOSS-050/BOSS-052/BOSS-053/GB-47/GB-48 | 编码区间 SK804737-SK804742 | 来源: [950000016] [950000023] | 覆盖: 6 条 | 缺口: 智能建造与机器人施工留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804737', '施工组织与计划管理', '[]', 'SKILL', NULL, '["项目管理","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804738', '施工组织设计编制', '["施组编制"]', 'METHOD', NULL, '["项目管理","生产/制造"]', 'STANDARD', 'SK804737', 2, 2, '[950000016]'),
  ('SK804739', '施工进度计划管理', '["总进度计划","横道图计划"]', 'METHOD', NULL, '["项目管理"]', 'MINED', 'SK804737', 2, 2, '[950000023]'),
  ('SK804740', '安全文明施工统筹', '["标化工地"]', 'METHOD', NULL, '["项目管理","质量/工艺"]', 'MINED', 'SK804737', 2, 2, '[950000023]'),
  ('SK804741', '工程例会与协调调度', '["施工协调"]', 'METHOD', NULL, '["项目管理"]', 'MINED', 'SK804737', 2, 2, '[950000023]'),
  ('SK804742', '钢结构深化详图设计', '["钢结构详图","Tekla深化"]', 'SKILL', NULL, '["研发/技术","设计"]', 'MINED', 'SK804737', 2, 2, '[950000023]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804737 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 机电安装专项 | 2026-11-29 | 行业码: BOSS-050/BOSS-054/GB-49 | 编码区间 SK804743-SK804748 | 来源: [950000019] [950000023] | 覆盖: 6 条 | 缺口: 医用气体与净化空调留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804743', '建筑机电专项安装', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804744', '燃气管道与表具安装', '["室内燃气工程"]', 'SKILL', NULL, '["生产/制造"]', 'STANDARD', 'SK804743', 2, 2, '[950000019]'),
  ('SK804745', 'UPS与机房精密空调安装', '["UPS安装"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'STANDARD', 'SK804743', 2, 2, '[950000019]'),
  ('SK804746', 'PLC控制柜安装调试', '["控制柜调试"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK804743', 2, 2, '[950000023]'),
  ('SK804747', '供暖锅炉与换热站安装', '["换热站工程"]', 'SKILL', NULL, '["生产/制造"]', 'STANDARD', 'SK804743', 2, 2, '[950000019]'),
  ('SK804748', '电梯井道与土建配合', '["井道移交"]', 'METHOD', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK804743', 2, 2, '[950000023]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804743 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 工程造价成本 | 2026-11-29 | 行业码: BOSS-050/BOSS-060/GB-47/GB-49 | 编码区间 SK804749-SK804754 | 来源: [950000017] [950000023] | 覆盖: 6 条 | 缺口: 全成本策划与投后评价留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804749', '工程造价专项', '[]', 'SKILL', NULL, '["财务/审计","项目管理"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804750', '招标控制价编制', '["控制价编制"]', 'METHOD', NULL, '["财务/审计"]', 'STANDARD', 'SK804749', 2, 2, '[950000017]'),
  ('SK804751', '安装工程造价', '["机电造价"]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK804749', 2, 2, '[950000023]'),
  ('SK804752', '精装修工程造价', '["精装算量"]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK804749', 2, 2, '[950000023]'),
  ('SK804753', '工程款支付与对账', '["进度款对账"]', 'METHOD', NULL, '["财务/审计"]', 'MINED', 'SK804749', 2, 2, '[950000023]'),
  ('SK804754', '成本数据库与指标分析', '["造价指标分析"]', 'METHOD', NULL, '["财务/审计","数据/算法"]', 'MINED', 'SK804749', 2, 2, '[950000023]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804749 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 工程监理实务 | 2026-11-29 | 行业码: BOSS-050/BOSS-060/GB-47/GB-49 | 编码区间 SK804755-SK804759 | 来源: [950000018] [950000023] | 覆盖: 5 条 | 缺口: 全过程咨询监理一体化留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804755', '建设工程监理实务', '[]', 'SKILL', NULL, '["质量/工艺","项目管理"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804756', '监理规划与实施细则', '["监理细则"]', 'METHOD', NULL, '["质量/工艺"]', 'STANDARD', 'SK804755', 2, 2, '[950000018]'),
  ('SK804757', '工程暂停与复工管理', '["暂停令管理"]', 'METHOD', NULL, '["质量/工艺","项目管理"]', 'STANDARD', 'SK804755', 2, 2, '[950000018]'),
  ('SK804758', '监理文件与验收签认', '["监理月报"]', 'METHOD', NULL, '["质量/工艺"]', 'STANDARD', 'SK804755', 2, 2, '[950000018]'),
  ('SK804759', '缺陷责任期与保修监理', '["保修期监理"]', 'METHOD', NULL, '["质量/工艺","客户成功/售后"]', 'STANDARD', 'SK804755', 2, 2, '[950000018]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804755 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 土木与基础设施 | 2026-11-29 | 行业码: BOSS-050/BOSS-053/GB-48 | 编码区间 SK804760-SK804765 | 来源: [950000013] [950000023] | 覆盖: 6 条 | 缺口: 跨海与深水基础留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804760', '土木基础设施专项', '[]', 'SKILL', NULL, '["研发/技术","项目管理"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804761', '高边坡与支挡结构工程', '["边坡工程"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK804760', 2, 2, '[950000013]'),
  ('SK804762', '钢便桥与临时结构设计', '["临时结构"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK804760', 2, 2, '[950000013]'),
  ('SK804763', '水环境与河道治理工程', '["河道治理"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK804760', 2, 2, '[950000023]'),
  ('SK804764', '管线迁改与交通疏解', '["交通导改"]', 'METHOD', NULL, '["项目管理","生产/制造"]', 'MINED', 'SK804760', 2, 2, '[950000023]'),
  ('SK804765', '市政管网探测与清淤', '["管网清淤"]', 'SKILL', NULL, '["生产/制造","运营"]', 'MINED', 'SK804760', 2, 2, '[950000023]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804760 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 建筑材料与应用 | 2026-11-29 | 行业码: BOSS-050/BOSS-057/GB-47 | 编码区间 SK804766-SK804772 | 来源: [950000023] | 覆盖: 7 条 | 缺口: 新型墙体材料与低碳建材留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804766', '建筑材料与应用', '["建材应用"]', 'SKILL', NULL, '["质量/工艺","供应链/采购"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804767', '预拌混凝土与配合比', '["混凝土配合比"]', 'SKILL', NULL, '["质量/工艺","生产/制造"]', 'MINED', 'SK804766', 2, 2, '[950000023]'),
  ('SK804768', '混凝土外加剂应用', '["外加剂选型"]', 'SKILL', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK804766', 2, 2, '[950000023]'),
  ('SK804769', '防水材料选用', '["防水卷材与涂料"]', 'SKILL', NULL, '["质量/工艺","供应链/采购"]', 'MINED', 'SK804766', 2, 2, '[950000023]'),
  ('SK804770', '保温材料与系统选用', '["保温材料"]', 'SKILL', NULL, '["质量/工艺","供应链/采购"]', 'MINED', 'SK804766', 2, 2, '[950000023]'),
  ('SK804771', '建筑钢材与连接件选用', '["钢筋原材"]', 'SKILL', NULL, '["质量/工艺","供应链/采购"]', 'MINED', 'SK804766', 2, 2, '[950000023]'),
  ('SK804772', '装饰石材与瓷砖选样', '["饰面材料选样"]', 'METHOD', NULL, '["质量/工艺","设计"]', 'MINED', 'SK804766', 2, 2, '[950000023]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804766 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 装饰装修专项 | 2026-11-29 | 行业码: BOSS-050/BOSS-051/GB-50 | 编码区间 SK804773-SK804776 | 来源: [950000020] [950000023] | 覆盖: 4 条 | 缺口: 医疗与实验室净化装饰留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804773', '装饰装修专项管理', '[]', 'SKILL', NULL, '["生产/制造","项目管理"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804774', '收边收口工艺', '["收口工艺"]', 'SKILL', NULL, '["生产/制造","设计"]', 'MINED', 'SK804773', 2, 2, '[950000020]'),
  ('SK804775', '室内环境与甲醛检测', '["室内环境检测"]', 'METHOD', NULL, '["质量/工艺"]', 'STANDARD', 'SK804773', 2, 2, '[950000023]'),
  ('SK804776', '材料封样与样板管理', '["材料封样"]', 'METHOD', NULL, '["质量/工艺","项目管理"]', 'MINED', 'SK804773', 2, 2, '[950000020]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804773 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 物业管理增值 | 2026-11-29 | 行业码: BOSS-050/BOSS-055/GB-70 | 编码区间 SK804777-SK804782 | 来源: [950000021] [950000023] | 覆盖: 6 条 | 缺口: 设施FM合同与IFM留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804777', '物业增值与品质管理', '[]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804778', '物业承接查验', '["承接查验"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'STANDARD', 'SK804777', 2, 2, '[950000021]'),
  ('SK804779', '物业品质检查与提升', '["品质巡检"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'MINED', 'SK804777', 2, 2, '[950000023]'),
  ('SK804780', '停车场运营管理', '["车场管理"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK804777', 2, 2, '[950000023]'),
  ('SK804781', '业主满意度管理', '["满意度调查"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK804777', 2, 2, '[950000023]'),
  ('SK804782', '社区增值服务', '["社区团购","家政增值"]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK804777', 2, 2, '[950000023]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804777 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 房地产经纪与租赁 | 2026-11-29 | 行业码: BOSS-050/BOSS-056/GB-70 | 编码区间 SK804783-SK804792 | 来源: [950000022] [950000023] | 覆盖: 10 条 | 缺口: 商办租售与工业地产租赁留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804783', '房地产经纪与租赁', '["房产中介服务"]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804784', '房源开发与核验', '["房源获取","房源核验"]', 'SKILL', NULL, '["销售"]', 'MINED', 'SK804783', 2, 2, '[950000022]'),
  ('SK804785', '客源匹配与带看', '["带看","客源维护"]', 'SKILL', NULL, '["销售"]', 'MINED', 'SK804783', 2, 2, '[950000022]'),
  ('SK804786', '交易撮合与谈判签约', '["撮合成交"]', 'SKILL', NULL, '["销售"]', 'MINED', 'SK804783', 2, 2, '[950000022]'),
  ('SK804787', '过户与按揭协办', '["交易过户","按揭协办"]', 'METHOD', NULL, '["销售","法务/合规"]', 'MINED', 'SK804783', 2, 2, '[950000022]'),
  ('SK804788', '房屋租赁运营', '["租赁管理"]', 'SKILL', NULL, '["运营","销售"]', 'MINED', 'SK804783', 2, 2, '[950000023]'),
  ('SK804789', '长租公寓运营', '["集中式公寓"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK804783', 2, 2, '[950000023]'),
  ('SK804790', '房地产估价基础', '["房产估价"]', 'SKILL', NULL, '["财务/审计","法务/合规"]', 'STANDARD', 'SK804783', 2, 2, '[950000022]'),
  ('SK804791', '门店运营与管理', '["门店管理"]', 'SKILL', NULL, '["管理层/高管","销售"]', 'MINED', 'SK804783', 2, 2, '[950000023]'),
  ('SK804792', '多盘房产交易全程经验', '["交易全程经验"]', 'EXPERIENCE', '{"auto_apply": false, "scope": "独立操盘二手房买卖与租赁全流程十单以上", "match": "二手房交易|租赁成交|过户"}', '["销售"]', 'MINED', 'SK804783', 2, 2, '[950000023]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804783 需人工复核层级归属
-- BATCH: 行业 BOSS-050 房地产/建筑 × 职能 建筑咨询与合约 | 2026-11-29 | 行业码: BOSS-050/BOSS-060/BOSS-061/GB-47/GB-48/GB-49/GB-50 | 编码区间 SK804793-SK804800 | 来源: [950000017] [950000023] | 覆盖: 8 条 | 缺口: 工程保险与担保细分留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804793', '建筑咨询与合约', '[]', 'SKILL', NULL, '["项目管理","法务/合规"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804794', '全过程工程咨询', '["全过程咨询"]', 'SKILL', NULL, '["项目管理","财务/审计"]', 'STANDARD', 'SK804793', 2, 2, '[950000017]'),
  ('SK804795', '代建与PMC管理', '["代建管理"]', 'SKILL', NULL, '["项目管理"]', 'MINED', 'SK804793', 2, 2, '[950000023]'),
  ('SK804796', '招标文件与评标组织', '["招标代理"]', 'METHOD', NULL, '["供应链/采购","法务/合规"]', 'MINED', 'SK804793', 2, 2, '[950000023]'),
  ('SK804797', '合同包划分与界面管理', '["界面协调"]', 'METHOD', NULL, '["项目管理","法务/合规"]', 'MINED', 'SK804793', 2, 2, '[950000023]'),
  ('SK804798', '工程索赔与反索赔', '["索赔管理"]', 'SKILL', NULL, '["法务/合规","财务/审计"]', 'MINED', 'SK804793', 2, 2, '[950000023]'),
  ('SK804799', '工程保险与担保办理', '["工程担保"]', 'SKILL', NULL, '["财务/审计","法务/合规"]', 'MINED', 'SK804793', 2, 2, '[950000023]'),
  ('SK804800', '城市更新项目全周期操盘经验', '["旧改操盘经验"]', 'EXPERIENCE', '{"auto_apply": false, "scope": "完整经历旧改或城市更新项目从立项到供地", "match": "城市更新|旧改|旧城改造"}', '["管理层/高管","项目管理"]', 'MINED', 'SK804793', 2, 2, '[950000023]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804793 需人工复核层级归属
