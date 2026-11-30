-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-113 交通运输/物流 行业树技能（含全部二级子行业） | 2026-11-29 | Agent G6
-- 行业码: BOSS-113(GB-G 交通运输、仓储和邮政业) + BOSS-114 即时配送/BOSS-115 快递/BOSS-116 公路物流/BOSS-117 同城货运/BOSS-118 跨境物流/BOSS-119 装卸搬运和仓储业/BOSS-120 客运服务/BOSS-121 港口·铁路·公路·机场
-- 国标等价: GB-53 铁路/GB-54 道路/GB-55 水运/GB-56 航空/GB-58 多式联运/GB-59 仓储/GB-60 邮政 及三四级码
-- 来源:
-- [940000005] JT/T 617.1-2018 危险货物道路运输规则 第1部分 通则 | 交通运输部 | https://xxgk.mot.gov.cn/jigou/ysfws/202006/t20200623_3315880.html
-- [940000006] 道路危险货物运输管理规定 | 交通运输部 | https://faolex.fao.org/docs/pdf/chn245098.pdf
-- [940000007] GB 31605-2020 食品安全国家标准 食品冷链物流卫生规范 | 国家卫健委/市场监管总局 | https://i7.antpedia.com/standard/files/pdfs_ora/GB2020/GB%2031605-2020.pdf
-- [940000008] 网络平台道路货物运输经营服务指南 | 交通运输部 | https://www.shanghaiinvest.com/cn/viewfile.php?id=14180
-- [940000009] 网络货运承运平台经营管理办法(运单轨迹资金四流合一) | 交通运输部/国家税务总局 | https://xxgk.mot.gov.cn/xzgfxwj/202601/t20260126_4199002.html
-- [940000010] GB/T 27917-2023 快递服务 第1-3部分(组织要求/服务环节) | 国家市场监管总局 | https://www.cnis.ac.cn/ynbm/fwbzhyjs/kydt/202404/t20240415_57961.html
-- [940000011] GB/T 42500-2023 即时配送服务规范 | 国家市场监管总局 | https://www.edatacompliance.com/Regulations/Detail/2268
-- [940000012] 跨境电商出口监管模式与通关流程(9610/9710/9810/1210) | 海关总署 | http://www.customs.gov.cn/customs/2021-06/30/article_2025121220574619165.html
-- [940000013] 集装箱码头堆场作业与船舶配载要点 | 行业公开资料 | https://baike.baidu.com/item/%E9%9B%86%E8%A3%85%E7%AE%B1%E7%A0%81%E5%A4%B4%E5%A0%86%E5%A0%B4%E4%BD%9C%E4%B8%9A/12753167
-- [940000014] 铁路技术管理规程(列车运行图与编组计划) | 国家铁路局 | https://www.nra.gov.cn/xxgk/gkml/ztjg/gfzd/bmgz/202206/t20220624_327439.shtml
-- [940000015] 仓储管理方法与库存控制(5S/ABC分类/FIFO/盘点) | 行业公开资料 | https://www.ittx.com.cn/article/warehouse-management-methods-overview.html
-- [940000016] 供应链物流解决方案与运力采购岗位JD抽样(2025-2026) | 招聘平台公开信息 | https://www.zhaopin.com/jobdetail/CC147254590J40808910106.htm
-- [940000017] 仓储物流/仓库主管岗位JD抽样 | 招聘平台公开信息 | https://zhuanlan.zhihu.com/p/716091383
-- [940000018] 码头理货/船舶策划/轨道交通服务岗位JD抽样 | 国聘等平台公开信息 | https://www.iguopin.com/job/detail?id=63369175074078811
-- 覆盖: 共 179 条新概念(职能格 27 个) | 缺口: 航空货运细节/多式联运运价/物流碳足迹因子留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 干线运输组织与调度 | 2026-11-29 | 行业码: BOSS-116 公路物流 | GB-54 道路运输业/GB-543 道路货物运输 | 编码区间 SK600420-SK600428 | 来源: [940000008],[940000016],[940000015] | 覆盖: 9 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600420 干线运输组织与调度、SK600427 挂车甩挂运输组织
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600420', '干线运输组织与调度', '[]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600421', '运力计划与线路规划', '["车辆数测算","线路配载"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600420', 2, 2, '["940000008","940000016","940000015"]'),
  ('SK600422', '车辆调度与排班', '["排班调度","运力调度"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600420', 2, 2, '["940000008","940000016","940000015"]'),
  ('SK600423', '在途跟踪与异常处置', '["在途监控","运输异常"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600420', 2, 2, '["940000008","940000016","940000015"]'),
  ('SK600424', '整车与零担配载优化', '["配载优化","拼载"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600420', 2, 2, '["940000008","940000016","940000015"]'),
  ('SK600425', '运输时效管理', '["时效KPI管理"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600420', 2, 2, '["940000008","940000016","940000015"]'),
  ('SK600426', '油耗与路桥成本管控', '["油耗管理","路桥费"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600420', 2, 2, '["940000008","940000016","940000015"]'),
  ('SK600427', '挂车甩挂运输组织', '["甩挂运输"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600420', 2, 2, NULL),
  ('SK600428', '长途干线驾驶经验', '["干线驾驶经历"]', 'EXPERIENCE', '{"scope":"干线运输组织与调度相关岗位","evidence_criteria":["有长途干线驾驶经验对应的实际工作经历且能举例说明"],"exclusions":["仅培训或观摩"],"auto_apply":false}', '["运营","供应链/采购"]', 'MINED', 'SK600420', 2, 2, '["940000008","940000016","940000015"]');

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 车队与车辆技术管理 | 2026-11-29 | 行业码: BOSS-116 公路物流 | GB-54 道路运输业 | 编码区间 SK600429-SK600437 | 来源: [940000015],[940000016] | 覆盖: 9 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600429 车队与车辆技术管理、SK600436 ADAS与驾驶行为分析
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600429', '车队与车辆技术管理', '[]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600430', '车辆选型与更新评估', '["车辆选型","车辆更新"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600429', 2, 2, '["940000015","940000016"]'),
  ('SK600431', '车辆维护保养管理', '["维保计划","车辆保养"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600429', 2, 2, '["940000015","940000016"]'),
  ('SK600432', '轮胎与燃润成本控制', '["轮胎管理"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600429', 2, 2, '["940000015","940000016"]'),
  ('SK600433', '车辆审验与证照管理', '["车辆年审","证照管理"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600429', 2, 2, '["940000015","940000016"]'),
  ('SK600434', '驾驶员管理与考核', '["司机管理","驾驶员考核"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600429', 2, 2, '["940000015","940000016"]'),
  ('SK600435', '车联网监控平台应用', '[]', 'TOOL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600429', 2, 2, '["940000015","940000016"]'),
  ('SK600436', 'ADAS与驾驶行为分析', '["主动安全设备"]', 'TOOL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600429', 2, 2, NULL),
  ('SK600437', '车队管理经验', '["车队运营经历"]', 'EXPERIENCE', '{"scope":"车队与车辆技术管理相关岗位","evidence_criteria":["有车队管理经验对应的实际工作经历且能举例说明"],"exclusions":["仅培训或观摩"],"auto_apply":false}', '["运营","供应链/采购"]', 'MINED', 'SK600429', 2, 2, '["940000015","940000016"]');

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 危险货物运输安全 | 2026-11-29 | 行业码: BOSS-116 公路物流 | GB-5435 危险货物道路运输 | JT/T 617 | 编码区间 SK600438-SK600446 | 来源: [940000005],[940000006] | 覆盖: 9 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600438 危险货物运输安全、SK600445 高风险运输路线规划
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600438', '危险货物运输安全', '[]', 'SKILL', NULL, '["运营","法务/合规"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600439', '危货车辆与罐体检查', '["罐车检查","出车例检"]', 'METHOD', NULL, '["运营","法务/合规"]', 'MINED', 'SK600438', 2, 2, '["940000005","940000006"]'),
  ('SK600440', '危货装卸作业监督', '["危货装卸监督"]', 'METHOD', NULL, '["运营","法务/合规"]', 'MINED', 'SK600438', 2, 2, '["940000005","940000006"]'),
  ('SK600441', '押运与应急器材配置', '["押运管理"]', 'SKILL', NULL, '["运营","法务/合规"]', 'MINED', 'SK600438', 2, 2, '["940000005","940000006"]'),
  ('SK600442', '危货运输单证与安全卡', '["安全卡","危货单证"]', 'METHOD', NULL, '["运营","法务/合规"]', 'MINED', 'SK600438', 2, 2, '["940000005","940000006"]'),
  ('SK600443', '危货泄漏应急处置', '["危货泄漏","堵漏处置"]', 'METHOD', NULL, '["运营","法务/合规"]', 'MINED', 'SK600438', 2, 2, '["940000005","940000006"]'),
  ('SK600444', '危货运输资质合规管理', '["危货资质合规"]', 'SKILL', NULL, '["运营","法务/合规"]', 'MINED', 'SK600438', 2, 2, '["940000005","940000006"]'),
  ('SK600445', '高风险运输路线规划', '["路线风险评估"]', 'METHOD', NULL, '["运营","法务/合规"]', 'LLM_GEN', 'SK600438', 2, 2, NULL),
  ('SK600446', '危险货物运输经验', '["危货运输经历"]', 'EXPERIENCE', '{"scope":"危险货物运输安全相关岗位","evidence_criteria":["有危险货物运输经验对应的实际工作经历且能举例说明"],"exclusions":["仅培训或观摩"],"auto_apply":false}', '["运营","法务/合规"]', 'MINED', 'SK600438', 2, 2, '["940000005","940000006"]');

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 冷链运输与温控管理 | 2026-11-29 | 行业码: BOSS-116/119 冷链 | GB 31605-2020 食品冷链物流卫生规范 | 编码区间 SK600447-SK600454 | 来源: [940000007],[940000015] | 覆盖: 8 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600447 冷链运输与温控管理、SK600452 生鲜多温层配载、SK600453 冷链能耗管理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600447', '冷链运输与温控管理', '[]', 'SKILL', NULL, '["运营","质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600448', '冷藏车温控设置与监控', '["温控设置","冷机操作"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'MINED', 'SK600447', 2, 2, '["940000007","940000015"]'),
  ('SK600449', '预冷与装载温度交接', '["装载温度交接"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'MINED', 'SK600447', 2, 2, '["940000007","940000015"]'),
  ('SK600450', '全程温度记录与追溯', '["全程温控记录"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'MINED', 'SK600447', 2, 2, '["940000007","940000015"]'),
  ('SK600451', '断链应急处置', '["冷链断链应急"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'MINED', 'SK600447', 2, 2, '["940000007","940000015"]'),
  ('SK600452', '生鲜多温层配载', '["多温区配载"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'LLM_GEN', 'SK600447', 2, 2, NULL),
  ('SK600453', '冷链能耗管理', '["冷机能耗"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'LLM_GEN', 'SK600447', 2, 2, NULL),
  ('SK600454', '冷链运输经验', '["冷链运输经历"]', 'EXPERIENCE', '{"scope":"冷链运输与温控管理相关岗位","evidence_criteria":["有冷链运输经验对应的实际工作经历且能举例说明"],"exclusions":["仅培训或观摩"],"auto_apply":false}', '["运营","质量/工艺"]', 'MINED', 'SK600447', 2, 2, '["940000007","940000015"]');

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 网络货运平台运营 | 2026-11-29 | 行业码: BOSS-116 公路物流 | 网络货运承运平台经营管理办法 | 四流合一 | 编码区间 SK600455-SK600461 | 来源: [940000009],[940000008] | 覆盖: 7 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600455 网络货运平台运营、SK600461 平台异常与投诉处理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600455', '网络货运平台运营', '[]', 'SKILL', NULL, '["运营","数据/算法"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600456', '运力池建设与外协运力管理', '["运力池","外协运力"]', 'SKILL', NULL, '["运营","数据/算法"]', 'MINED', 'SK600455', 2, 2, '["940000009","940000008"]'),
  ('SK600457', '电子运单与轨迹核验', '["电子运单","轨迹校验"]', 'METHOD', NULL, '["运营","数据/算法"]', 'MINED', 'SK600455', 2, 2, '["940000009","940000008"]'),
  ('SK600458', '四流合一合规管理', '["运单资金轨迹发票一致"]', 'SKILL', NULL, '["运营","数据/算法"]', 'MINED', 'SK600455', 2, 2, '["940000009","940000008"]'),
  ('SK600459', '运费结算与对账', '["运费对账"]', 'SKILL', NULL, '["运营","数据/算法"]', 'MINED', 'SK600455', 2, 2, '["940000009","940000008"]'),
  ('SK600460', '货源组织与报价', '["货源组织","线路报价"]', 'SKILL', NULL, '["运营","数据/算法"]', 'MINED', 'SK600455', 2, 2, '["940000009","940000008"]'),
  ('SK600461', '平台异常与投诉处理', '["平台客诉"]', 'SKILL', NULL, '["运营","数据/算法"]', 'LLM_GEN', 'SK600455', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 同城货运与城配运营 | 2026-11-29 | 行业码: BOSS-117 同城货运 | GB-5437 城市配送 | 编码区间 SK600462-SK600468 | 来源: [940000016],[940000015] | 覆盖: 7 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600462 同城货运与城配运营、SK600465 装卸等待管理、SK600467 城配时效承诺管理、SK600468 新能源货车与路权管理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600462', '同城货运与城配运营', '[]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600463', '同城整车与拼车调度', '["同城调度"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600462', 2, 2, '["940000016","940000015"]'),
  ('SK600464', '城市配送路径优化', '["城配路径优化"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600462', 2, 2, '["940000016","940000015"]'),
  ('SK600465', '装卸等待管理', '["等待时长管理"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600462', 2, 2, NULL),
  ('SK600466', '客户收货交接服务', '["收货交接"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600462', 2, 2, '["940000016","940000015"]'),
  ('SK600467', '城配时效承诺管理', '["时效承诺"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600462', 2, 2, NULL),
  ('SK600468', '新能源货车与路权管理', '["电货车路权"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600462', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 仓储运营与现场管理 | 2026-11-29 | 行业码: BOSS-119 装卸搬运和仓储业 | GB-59 | 仓储SOP与5S | 编码区间 SK600469-SK600475 | 来源: [940000015],[940000017] | 覆盖: 7 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600469 仓储运营与现场管理、SK600474 仓储人效管理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600469', '仓储运营与现场管理', '[]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600470', '收发货与月台调度', '["收货发货","月台调度"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600469', 2, 2, '["940000015","940000017"]'),
  ('SK600471', '储位规划与上架策略', '["储位规划","上架策略"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600469', 2, 2, '["940000015","940000017"]'),
  ('SK600472', '5S与库区安全管理', '["5S现场","库区安全"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600469', 2, 2, '["940000015","940000017"]'),
  ('SK600473', '循环盘点与差异处理', '["循环盘点","盘差异"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600469', 2, 2, '["940000015","940000017"]'),
  ('SK600474', '仓储人效管理', '["人效提升","作业效率"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600469', 2, 2, NULL),
  ('SK600475', '出入库单证管理', '["出入库单据"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600469', 2, 2, '["940000015","940000017"]');

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 库存计划与产销协同 | 2026-11-29 | 行业码: BOSS-119 装卸搬运和仓储业 | 库存控制方法 | 编码区间 SK600476-SK600481 | 来源: [940000015],[940000016] | 覆盖: 6 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600476 库存计划与产销协同、SK600481 销售与运营协同计划
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600476', '库存计划与产销协同', '[]', 'SKILL', NULL, '["供应链/采购","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600477', 'ABC分类与周转分析', '["ABC分类","周转分析"]', 'METHOD', NULL, '["供应链/采购","运营"]', 'MINED', 'SK600476', 2, 2, '["940000015","940000016"]'),
  ('SK600478', '安全库存与补货计划', '["安全库存核定"]', 'METHOD', NULL, '["供应链/采购","运营"]', 'MINED', 'SK600476', 2, 2, '["940000015","940000016"]'),
  ('SK600479', '呆滞库存处理', '["呆滞料清理"]', 'METHOD', NULL, '["供应链/采购","运营"]', 'MINED', 'SK600476', 2, 2, '["940000015","940000016"]'),
  ('SK600480', '库存账实一致管理', '["账实相符"]', 'SKILL', NULL, '["供应链/采购","运营"]', 'MINED', 'SK600476', 2, 2, '["940000015","940000016"]'),
  ('SK600481', '销售与运营协同计划', '["产销存协同","SOP运作"]', 'METHOD', NULL, '["供应链/采购","运营"]', 'LLM_GEN', 'SK600476', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 WMS与仓储数字化 | 2026-11-29 | 行业码: BOSS-119 装卸搬运和仓储业 | 仓储信息化 | 编码区间 SK600482-SK600487 | 来源: [940000015],[940000017] | 覆盖: 6 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600482 WMS与仓储数字化、SK600485 自动化立库与AGV调度、SK600487 仓储作业SLA管理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600482', 'WMS与仓储数字化', '[]', 'SKILL', NULL, '["数据/算法","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600483', 'WMS策略配置与管理', '["WMS配置"]', 'SKILL', NULL, '["数据/算法","运营"]', 'MINED', 'SK600482', 2, 2, '["940000015","940000017"]'),
  ('SK600484', 'PDA与条码作业管理', '["PDA作业","条码作业"]', 'METHOD', NULL, '["数据/算法","运营"]', 'MINED', 'SK600482', 2, 2, '["940000015","940000017"]'),
  ('SK600485', '自动化立库与AGV调度', '["立库调度","AGV调度"]', 'SKILL', NULL, '["数据/算法","运营"]', 'LLM_GEN', 'SK600482', 2, 2, NULL),
  ('SK600486', '仓储数据看板与KPI', '["仓储看板"]', 'METHOD', NULL, '["数据/算法","运营"]', 'MINED', 'SK600482', 2, 2, '["940000015","940000017"]'),
  ('SK600487', '仓储作业SLA管理', '["SLA考核"]', 'METHOD', NULL, '["数据/算法","运营"]', 'LLM_GEN', 'SK600482', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 装卸搬运设备作业 | 2026-11-29 | 行业码: BOSS-119 装卸搬运和仓储业 | GB-59 | 编码区间 SK600488-SK600493 | 来源: [940000015],[940000018] | 覆盖: 6 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600488 装卸搬运设备作业、SK600492 高位货架作业安全、SK600493 吊装作业协同
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600488', '装卸搬运设备作业', '[]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600489', '叉车安全作业管理', '["叉车安全"]', 'METHOD', NULL, '["运营","生产/制造"]', 'MINED', 'SK600488', 2, 2, '["940000015","940000018"]'),
  ('SK600490', '装卸作业编排', '["装车组织"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600488', 2, 2, '["940000015","940000018"]'),
  ('SK600491', '托盘与周转容器管理', '["托盘管理","周转容器"]', 'METHOD', NULL, '["运营","生产/制造"]', 'MINED', 'SK600488', 2, 2, '["940000015","940000018"]'),
  ('SK600492', '高位货架作业安全', '["高位作业安全"]', 'METHOD', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK600488', 2, 2, NULL),
  ('SK600493', '吊装作业协同', '["起重配合"]', 'METHOD', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK600488', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 冷库运行与温控管理 | 2026-11-29 | 行业码: BOSS-119 装卸搬运和仓储业 | GB 31605 冷链储存要求 | 编码区间 SK600494-SK600498 | 来源: [940000007],[940000017] | 覆盖: 5 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600494 冷库运行与温控管理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600494', '冷库运行与温控管理', '[]', 'SKILL', NULL, '["运营","质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600495', '冷库温区管理', '["温区划分"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'MINED', 'SK600494', 2, 2, '["940000007","940000017"]'),
  ('SK600496', '冷库能耗与除霜管理', '["除霜管理","冷库能耗"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'MINED', 'SK600494', 2, 2, '["940000007","940000017"]'),
  ('SK600497', '冷库收发货温度查验', '["温度查验"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'MINED', 'SK600494', 2, 2, '["940000007","940000017"]'),
  ('SK600498', '冷库食品安全合规', '["食品安全合规"]', 'SKILL', NULL, '["运营","质量/工艺"]', 'MINED', 'SK600494', 2, 2, '["940000007","940000017"]');

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 快递网络运营与分拣 | 2026-11-29 | 行业码: BOSS-115 快递 | GB/T 27917.3-2023 快递服务 服务环节 | 编码区间 SK600499-SK600506 | 来源: [940000010],[940000018] | 覆盖: 8 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600499 快递网络运营与分拣、SK600502 自动分拣设备运营、SK600506 面单与条码管理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600499', '快递网络运营与分拣', '[]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600500', '快递时效网络规划', '["时效网络","路由规划"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600499', 2, 2, '["940000010","940000018"]'),
  ('SK600501', '转运中心分拣管理', '["转运中心管理"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600499', 2, 2, '["940000010","940000018"]'),
  ('SK600502', '自动分拣设备运营', '["分拣机运营","交叉带"]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK600499', 2, 2, NULL),
  ('SK600503', '路由与班车规划', '["班车线路规划"]', 'METHOD', NULL, '["运营","生产/制造"]', 'MINED', 'SK600499', 2, 2, '["940000010","940000018"]'),
  ('SK600504', '旺季产能保障', '["旺季保障"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600499', 2, 2, '["940000010","940000018"]'),
  ('SK600505', '包裹安全查验', '["过机安检","开箱验视"]', 'METHOD', NULL, '["运营","生产/制造"]', 'MINED', 'SK600499', 2, 2, '["940000010","940000018"]'),
  ('SK600506', '面单与条码管理', '["电子面单"]', 'METHOD', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK600499', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 快递末端与网点经营 | 2026-11-29 | 行业码: BOSS-115 快递 | GB/T 27917.2-2023 组织要求 末端网点 | 编码区间 SK600507-SK600513 | 来源: [940000010],[940000017] | 覆盖: 7 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600507 快递末端与网点经营、SK600513 网点人员排班与绩效
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600507', '快递末端与网点经营', '[]', 'SKILL', NULL, '["运营","销售"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600508', '网点片区开发与客户维护', '["片区开发"]', 'SKILL', NULL, '["运营","销售"]', 'MINED', 'SK600507', 2, 2, '["940000010","940000017"]'),
  ('SK600509', '快件收派管理', '["收派件管理"]', 'SKILL', NULL, '["运营","销售"]', 'MINED', 'SK600507', 2, 2, '["940000010","940000017"]'),
  ('SK600510', '智能柜与驿站运营', '["快递柜运营","驿站运营"]', 'SKILL', NULL, '["运营","销售"]', 'MINED', 'SK600507', 2, 2, '["940000010","940000017"]'),
  ('SK600511', '末端异常件与投诉处理', '["异常件处理","末端投诉"]', 'SKILL', NULL, '["运营","销售"]', 'MINED', 'SK600507', 2, 2, '["940000010","940000017"]'),
  ('SK600512', '派件时效与签收管理', '["签收率管理"]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK600507', 2, 2, '["940000010","940000017"]'),
  ('SK600513', '网点人员排班与绩效', '["网点排班"]', 'SKILL', NULL, '["运营","销售"]', 'LLM_GEN', 'SK600507', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 即时配送运力与调度 | 2026-11-29 | 行业码: BOSS-114 即时配送 | GB/T 42500-2023 即时配送服务规范 | 编码区间 SK600514-SK600520 | 来源: [940000011],[940000018] | 覆盖: 7 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600514 即时配送运力与调度、SK600517 峰值运力预案、SK600519 即配服务质量管理、SK600520 骑手安全与合规教育
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600514', '即时配送运力与调度', '[]', 'SKILL', NULL, '["运营","数据/算法"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600515', '骑手运力调配', '["运力调配","骑手排班"]', 'SKILL', NULL, '["运营","数据/算法"]', 'MINED', 'SK600514', 2, 2, '["940000011","940000018"]'),
  ('SK600516', '智能派单与路径规划', '["派单调度","接单调度"]', 'METHOD', NULL, '["运营","数据/算法"]', 'MINED', 'SK600514', 2, 2, '["940000011","940000018"]'),
  ('SK600517', '峰值运力预案', '["高峰运力预案"]', 'SKILL', NULL, '["运营","数据/算法"]', 'LLM_GEN', 'SK600514', 2, 2, NULL),
  ('SK600518', '配送时效与超时管理', '["超时率管理"]', 'SKILL', NULL, '["运营","数据/算法"]', 'MINED', 'SK600514', 2, 2, '["940000011","940000018"]'),
  ('SK600519', '即配服务质量管理', '["即配服务体验"]', 'SKILL', NULL, '["运营","数据/算法"]', 'LLM_GEN', 'SK600514', 2, 2, NULL),
  ('SK600520', '骑手安全与合规教育', '["骑手安全教育"]', 'SKILL', NULL, '["运营","数据/算法"]', 'LLM_GEN', 'SK600514', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 国际货代与订舱操作 | 2026-11-29 | 行业码: BOSS-118 跨境物流 | GB-58 多式联运和运输代理业 | 编码区间 SK600521-SK600527 | 来源: [940000012],[940000016] | 覆盖: 7 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600521 国际货代与订舱操作、SK600526 舱位采购与庄家合作、SK600527 多式联运方案组织
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600521', '国际货代与订舱操作', '[]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600522', '订舱与截单时间管理', '["截关截单"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600521', 2, 2, '["940000012","940000016"]'),
  ('SK600523', '集装箱用箱与提箱管理', '["用箱管理","提箱"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600521', 2, 2, '["940000012","940000016"]'),
  ('SK600524', '提单签发与电放操作', '["海运提单","电放放货"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600521', 2, 2, '["940000012","940000016"]'),
  ('SK600525', '运价与附加费核算', '["附加费核算","运价核算"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600521', 2, 2, '["940000012","940000016"]'),
  ('SK600526', '舱位采购与庄家合作', '["舱位采购"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600521', 2, 2, NULL),
  ('SK600527', '多式联运方案组织', '["联运方案设计","中欧班列组织"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600521', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 关务与报关合规 | 2026-11-29 | 行业码: BOSS-118 跨境物流 | 海关监管 通关流程与HS归类 | 编码区间 SK600528-SK600534 | 来源: [940000012] | 覆盖: 7 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600528 关务与报关合规、SK600532 出口退税单证管理、SK600534 海关信用与稽查应对
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600528', '关务与报关合规', '[]', 'SKILL', NULL, '["法务/合规","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600529', 'HS归类与申报要素', '["税则归类"]', 'SKILL', NULL, '["法务/合规","运营"]', 'MINED', 'SK600528', 2, 2, '["940000012"]'),
  ('SK600530', '报关单证与申报流程', '["报关流程","申报单证"]', 'SKILL', NULL, '["法务/合规","运营"]', 'MINED', 'SK600528', 2, 2, '["940000012"]'),
  ('SK600531', '海关查验配合与后续管理', '["查验配合"]', 'METHOD', NULL, '["法务/合规","运营"]', 'MINED', 'SK600528', 2, 2, '["940000012"]'),
  ('SK600532', '出口退税单证管理', '["退税单证"]', 'SKILL', NULL, '["法务/合规","运营"]', 'LLM_GEN', 'SK600528', 2, 2, NULL),
  ('SK600533', '保税与特殊监管区域通关', '["保税区通关"]', 'SKILL', NULL, '["法务/合规","运营"]', 'MINED', 'SK600528', 2, 2, '["940000012"]'),
  ('SK600534', '海关信用与稽查应对', '["海关稽查应对"]', 'SKILL', NULL, '["法务/合规","运营"]', 'LLM_GEN', 'SK600528', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 跨境电商物流与海外仓 | 2026-11-29 | 行业码: BOSS-118 跨境物流 | 跨境电商出口监管 9610/9710/9810 | 编码区间 SK600535-SK600541 | 来源: [940000012],[940000016] | 覆盖: 7 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600535 跨境电商物流与海外仓、SK600537 电商平台仓头程运输、SK600539 跨境尾程派送管理、SK600540 跨境退货与翻新处理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600535', '跨境电商物流与海外仓', '[]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600536', '跨境电商物流监管模式', '["9610","9710","9810"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600535', 2, 2, '["940000012","940000016"]'),
  ('SK600537', '电商平台仓头程运输', '["头程运输","平台仓入仓"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600535', 2, 2, NULL),
  ('SK600538', '海外仓库存与履约管理', '["海外仓履约"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600535', 2, 2, '["940000012","940000016"]'),
  ('SK600539', '跨境尾程派送管理', '["尾程派送"]', 'SKILL', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600535', 2, 2, NULL),
  ('SK600540', '跨境退货与翻新处理', '["跨境退货处理"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'LLM_GEN', 'SK600535', 2, 2, NULL),
  ('SK600541', '跨境物流成本测算', '["头程尾程成本"]', 'METHOD', NULL, '["运营","供应链/采购"]', 'MINED', 'SK600535', 2, 2, '["940000012","940000016"]');

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 港口与码头作业 | 2026-11-29 | 行业码: BOSS-121 港口 | GB-5532 货运港口 | 码头作业与配载 | 编码区间 SK600542-SK600548 | 来源: [940000013],[940000018] | 覆盖: 7 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600542 港口与码头作业、SK600548 港口收费与计费管理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600542', '港口与码头作业', '[]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600543', '船舶靠泊与作业计划', '["靠泊计划"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600542', 2, 2, '["940000013","940000018"]'),
  ('SK600544', '船舶配载与稳性核算', '["配载图","稳性核算"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600542', 2, 2, '["940000013","940000018"]'),
  ('SK600545', '堆场策划与箱区管理', '["堆场策划"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600542', 2, 2, '["940000013","940000018"]'),
  ('SK600546', '岸桥场桥作业调度', '["桥吊调度"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600542', 2, 2, '["940000013","940000018"]'),
  ('SK600547', '理货与残损鉴定', '["残损鉴定"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600542', 2, 2, '["940000013","940000018"]'),
  ('SK600548', '港口收费与计费管理', '["港口计费"]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK600542', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 船舶运营与海事管理 | 2026-11-29 | 行业码: BOSS-121 港口/航运 | GB-552 水上货物运输 | 编码区间 SK600549-SK600554 | 来源: [940000013] | 覆盖: 6 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600549 船舶运营与海事管理、SK600552 船员与机务管理、SK600554 燃油管理与加装策略
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600549', '船舶运营与海事管理', '[]', 'SKILL', NULL, '["运营","法务/合规"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600550', '船舶调度与航次管理', '["航次管理"]', 'SKILL', NULL, '["运营","法务/合规"]', 'MINED', 'SK600549', 2, 2, '["940000013"]'),
  ('SK600551', '租船与航次估算', '["租船测算"]', 'SKILL', NULL, '["运营","法务/合规"]', 'MINED', 'SK600549', 2, 2, '["940000013"]'),
  ('SK600552', '船员与机务管理', '["船员管理"]', 'SKILL', NULL, '["运营","法务/合规"]', 'LLM_GEN', 'SK600549', 2, 2, NULL),
  ('SK600553', '海事安全与防污染管理', '["防污染管理","海事安全"]', 'SKILL', NULL, '["运营","法务/合规"]', 'MINED', 'SK600549', 2, 2, '["940000013"]'),
  ('SK600554', '燃油管理与加装策略', '["燃油加装"]', 'METHOD', NULL, '["运营","法务/合规"]', 'LLM_GEN', 'SK600549', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 铁路运输组织 | 2026-11-29 | 行业码: BOSS-121 铁路 | GB-53 铁路运输业 | 铁路技术管理规程 | 编码区间 SK600555-SK600560 | 来源: [940000014],[940000018] | 覆盖: 6 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600555 铁路运输组织、SK600560 铁路货运事故处理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600555', '铁路运输组织', '[]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600556', '列车运行图编制与调整', '["运行图编制"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600555', 2, 2, '["940000014","940000018"]'),
  ('SK600557', '车流组织与编组计划', '["编组计划"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600555', 2, 2, '["940000014","940000018"]'),
  ('SK600558', '货运受理与装卸组织', '["铁路货运受理"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600555', 2, 2, '["940000014","940000018"]'),
  ('SK600559', '铁路调车作业管理', '["调车作业"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600555', 2, 2, '["940000014","940000018"]'),
  ('SK600560', '铁路货运事故处理', '["货运事故处理"]', 'METHOD', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK600555', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 机场与航空货站运营 | 2026-11-29 | 行业码: BOSS-121 机场 | GB-56 航空运输业 | 航空货站 | 编码区间 SK600561-SK600565 | 来源: [940000018],[940000013] | 覆盖: 5 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600561 机场与航空货站运营、SK600562 航空货站收运与安检配合、SK600564 特殊货物航空运输、SK600565 航班保障与机坪协调
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600561', '机场与航空货站运营', '[]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600562', '航空货站收运与安检配合', '["货站收运"]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK600561', 2, 2, NULL),
  ('SK600563', '舱单与装载平衡', '["配载平衡","舱单制作"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK600561', 2, 2, '["940000018","940000013"]'),
  ('SK600564', '特殊货物航空运输', '["活体动物运输","贵重物品运输"]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK600561', 2, 2, NULL),
  ('SK600565', '航班保障与机坪协调', '["机坪保障"]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK600561', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 客运组织与服务管理 | 2026-11-29 | 行业码: BOSS-120 客运服务 | GB-542 公路旅客运输 | 编码区间 SK600566-SK600571 | 来源: [940000014],[940000018] | 覆盖: 6 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600566 客运组织与服务管理、SK600570 行包寄存与托运管理、SK600571 重点旅客服务
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600566', '客运组织与服务管理', '[]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600567', '客运班线与时刻管理', '["班线管理","时刻表"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK600566', 2, 2, '["940000014","940000018"]'),
  ('SK600568', '客票销售与检票服务', '["售票检票"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK600566', 2, 2, '["940000014","940000018"]'),
  ('SK600569', '车站客运服务规范', '["车站服务规范"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK600566', 2, 2, '["940000014","940000018"]'),
  ('SK600570', '行包寄存与托运管理', '["行包托运"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'LLM_GEN', 'SK600566', 2, 2, NULL),
  ('SK600571', '重点旅客服务', '["爱心服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'LLM_GEN', 'SK600566', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 公交与轨道运营 | 2026-11-29 | 行业码: BOSS-120 客运服务 | GB-541 城市公共交通运输 | 编码区间 SK600572-SK600577 | 来源: [940000018],[940000017] | 覆盖: 6 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600572 公交与轨道运营、SK600577 票务清分与对账
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600572', '公交与轨道运营', '[]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600573', '公交线网与班次排布', '["线网优化"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK600572', 2, 2, '["940000018","940000017"]'),
  ('SK600574', '轨道交通行车组织', '["行车组织"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK600572', 2, 2, '["940000018","940000017"]'),
  ('SK600575', '客运服务礼仪与投诉处理', '["服务礼仪"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK600572', 2, 2, '["940000018","940000017"]'),
  ('SK600576', '应急疏散与安全演练', '["应急疏散组织"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK600572', 2, 2, '["940000018","940000017"]'),
  ('SK600577', '票务清分与对账', '["清分对账"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'LLM_GEN', 'SK600572', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 道路运输安全管理 | 2026-11-29 | 行业码: BOSS-120/116 客运与货运安全 | 道路运输安全管理 | 编码区间 SK600578-SK600582 | 来源: [940000006],[940000015] | 覆盖: 5 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600578 道路运输安全管理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600578', '道路运输安全管理', '[]', 'SKILL', NULL, '["运营","法务/合规"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600579', '驾驶员安全教育与监控', '["驾驶员安全培训"]', 'SKILL', NULL, '["运营","法务/合规"]', 'MINED', 'SK600578', 2, 2, '["940000006","940000015"]'),
  ('SK600580', '车辆动态监控', '["GPS监控","主动安全防控"]', 'SKILL', NULL, '["运营","法务/合规"]', 'MINED', 'SK600578', 2, 2, '["940000006","940000015"]'),
  ('SK600581', '事故处理与保险理赔配合', '["事故应急处置流程"]', 'METHOD', NULL, '["运营","法务/合规"]', 'MINED', 'SK600578', 2, 2, '["940000006","940000015"]'),
  ('SK600582', '应急预案与演练管理', '["应急预案"]', 'SKILL', NULL, '["运营","法务/合规"]', 'MINED', 'SK600578', 2, 2, '["940000006","940000015"]');

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 供应链解决方案设计 | 2026-11-29 | 行业码: BOSS-113 综合 | 供应链解决方案与物流网络规划 | 编码区间 SK600583-SK600588 | 来源: [940000016],[940000015] | 覆盖: 6 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600583 供应链解决方案设计、SK600587 仓配一体方案设计、SK600588 供应链指标体系设计
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600583', '供应链解决方案设计', '[]', 'SKILL', NULL, '["供应链/采购","项目管理"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600584', '物流仓网布局规划', '["仓网规划","物流网络布局"]', 'SKILL', NULL, '["供应链/采购","项目管理"]', 'MINED', 'SK600583', 2, 2, '["940000016","940000015"]'),
  ('SK600585', '供应链方案设计与报价', '["解决方案报价","物流方案设计"]', 'SKILL', NULL, '["供应链/采购","项目管理"]', 'MINED', 'SK600583', 2, 2, '["940000016","940000015"]'),
  ('SK600586', '合同物流项目管理', '["合同物流项目"]', 'SKILL', NULL, '["供应链/采购","项目管理"]', 'MINED', 'SK600583', 2, 2, '["940000016","940000015"]'),
  ('SK600587', '仓配一体方案设计', '["仓配一体"]', 'METHOD', NULL, '["供应链/采购","项目管理"]', 'LLM_GEN', 'SK600583', 2, 2, NULL),
  ('SK600588', '供应链指标体系设计', '["KPI体系"]', 'METHOD', NULL, '["供应链/采购","项目管理"]', 'LLM_GEN', 'SK600583', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 物流商务与客户管理 | 2026-11-29 | 行业码: BOSS-113 综合 | 物流市场与商务 | 编码区间 SK600589-SK600593 | 来源: [940000016],[940000015] | 覆盖: 5 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600589 物流商务与客户管理、SK600592 物流客户满意度管理、SK600593 应收与运费对账管理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600589', '物流商务与客户管理', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600590', '物流大客户开发', '["大客户开拓"]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'MINED', 'SK600589', 2, 2, '["940000016","940000015"]'),
  ('SK600591', '物流招投标与合同谈判', '["招投标","合同议价"]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'MINED', 'SK600589', 2, 2, '["940000016","940000015"]'),
  ('SK600592', '物流客户满意度管理', '["满意度管理","NPS"]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK600589', 2, 2, NULL),
  ('SK600593', '应收与运费对账管理', '["运费应收对账"]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK600589', 2, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-113 交通运输·物流 × 职能 物流技术与数字化 | 2026-11-29 | 行业码: BOSS-113 综合 | 物流信息化与新技术 | 编码区间 SK600594-SK600598 | 来源: [940000016],[940000015] | 覆盖: 5 条 | 缺口: 品牌级平台细则后续补充
-- [REVIEW] LLM_GEN 词条(source_ids=NULL 待人工复核): SK600594 物流技术与数字化、SK600597 运输碳排放核算、SK600598 无人化设备应用管理
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600594', '物流技术与数字化', '[]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600595', 'TMS实施与应用管理', '["TMS上线"]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'MINED', 'SK600594', 2, 2, '["940000016","940000015"]'),
  ('SK600596', '物流数据分析与优化', '["物流数据分析"]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'MINED', 'SK600594', 2, 2, '["940000016","940000015"]'),
  ('SK600597', '运输碳排放核算', '["碳核算"]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK600594', 2, 2, NULL),
  ('SK600598', '无人化设备应用管理', '["无人车配送","无人机配送"]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK600594', 2, 2, NULL);

COMMIT;

