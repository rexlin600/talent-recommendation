-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-128 环保 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-128/GB-77 | 职能格: 水处理工艺与运营、大气治理、固废与资源化、环境监测与检测、环评咨询与修复、环保项目商务运营
-- 来源:
-- [920000281] 环保行业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 54 条新概念 | 缺口: 新污染物治理、海洋生态修复细则留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-128 环保 × 职能 水处理工艺与运营 | 2026-11-29 | 行业码: BOSS-128/GB-77 | 编码区间 SK210481-SK210491 | 来源: 920000281 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210481', '水处理工艺与运营', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210482', '污水处理工艺', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210481', 2, 2, '["920000281"]'),
  ('SK210483', '活性污泥法运行调控', '["污泥沉降比"]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210482', 3, 2, '["920000281"]'),
  ('SK210484', 'MBR膜系统运维', '["膜清洗"]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210482', 3, 2, '["920000281"]'),
  ('SK210485', '厌氧处理工艺运行', '["厌氧反应器"]', 'SKILL', NULL, '["运营","研发/技术"]', 'LLM_GEN', 'SK210482', 3, 2, NULL),
  ('SK210486', '深度处理与中水回用', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'LLM_GEN', 'SK210482', 3, 2, NULL),
  ('SK210487', '水站运营管理', '[]', 'METHOD', NULL, '["运营","研发/技术"]', 'MINED', 'SK210481', 2, 2, '["920000281"]'),
  ('SK210488', '药剂投加与成本控制', '["药耗优化"]', 'METHOD', NULL, '["运营","研发/技术"]', 'MINED', 'SK210487', 3, 2, '["920000281"]'),
  ('SK210489', '污泥脱水与处置', '["压滤机"]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210487', 3, 2, '["920000281"]'),
  ('SK210490', '水质化验与台账', '[]', 'METHOD', NULL, '["运营","研发/技术"]', 'MINED', 'SK210487', 3, 2, '["920000281"]'),
  ('SK210491', '水站设备维护检修', '[]', 'METHOD', NULL, '["运营","研发/技术"]', 'MINED', 'SK210487', 3, 2, '["920000281"]');

COMMIT;

-- BATCH: 行业 BOSS-128 环保 × 职能 大气治理 | 2026-11-29 | 行业码: BOSS-128/GB-77 | 编码区间 SK210492-SK210500 | 来源: 920000281 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210492', '环保大气治理', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210493', '烟气治理设施运行', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210492', 2, 2, '["920000281"]'),
  ('SK210494', '脱硫系统运行', '["湿法脱硫"]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210493', 3, 2, '["920000281"]'),
  ('SK210495', '脱硝与SCR催化剂管理', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210493', 3, 2, '["920000281"]'),
  ('SK210496', 'VOCs与有机废气', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210492', 2, 2, '["920000281"]'),
  ('SK210497', 'RTO蓄热焚烧运行', '["蓄热燃烧"]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210496', 3, 2, '["920000281"]'),
  ('SK210498', '活性炭吸附与脱附', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'LLM_GEN', 'SK210496', 3, 2, NULL),
  ('SK210499', '冷凝回收工艺', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'LLM_GEN', 'SK210496', 3, 2, NULL),
  ('SK210500', 'VOCs无组织管控', '["泄漏检测LDAR"]', 'METHOD', NULL, '["运营","研发/技术"]', 'MINED', 'SK210496', 3, 2, '["920000281"]');

COMMIT;

-- BATCH: 行业 BOSS-128 环保 × 职能 固废与资源化 | 2026-11-29 | 行业码: BOSS-128/GB-77 | 编码区间 SK210501-SK210511 | 来源: 920000281 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210501', '固废与资源化', '[]', 'SKILL', NULL, '["运营","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210502', '垃圾焚烧发电', '[]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK210501', 2, 2, '["920000281"]'),
  ('SK210503', '垃圾焚烧炉运行调整', '["炉排炉"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK210502', 3, 2, '["920000281"]'),
  ('SK210504', '飞灰与炉渣处置', '[]', 'METHOD', NULL, '["运营","生产/制造"]', 'MINED', 'SK210502', 3, 2, '["920000281"]'),
  ('SK210505', '垃圾吊运与发酵管理', '["垃圾池管理"]', 'METHOD', NULL, '["运营","生产/制造"]', 'MINED', 'SK210502', 3, 2, '["920000281"]'),
  ('SK210506', '危废与资源化', '[]', 'METHOD', NULL, '["运营","生产/制造"]', 'MINED', 'SK210501', 2, 2, '["920000281"]'),
  ('SK210507', '危废鉴别与分类贮存', '[]', 'METHOD', NULL, '["运营","生产/制造"]', 'MINED', 'SK210506', 3, 2, '["920000281"]'),
  ('SK210508', '危废处置工艺运行', '["焚烧处置"]', 'METHOD', NULL, '["运营","生产/制造"]', 'MINED', 'SK210506', 3, 2, '["920000281"]'),
  ('SK210509', '填埋场运营管理', '["渗滤液"]', 'METHOD', NULL, '["运营","生产/制造"]', 'MINED', 'SK210506', 3, 2, '["920000281"]'),
  ('SK210510', '餐厨垃圾处理', '["预处理除杂"]', 'METHOD', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK210506', 3, 2, NULL),
  ('SK210511', '再生资源分拣加工', '[]', 'METHOD', NULL, '["运营","生产/制造"]', 'LLM_GEN', 'SK210506', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-128 环保 × 职能 环境监测与检测 | 2026-11-29 | 行业码: BOSS-128/GB-77 | 编码区间 SK210512-SK210518 | 来源: 920000281 | 覆盖: 7 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210512', '环境监测与检测', '[]', 'SKILL', NULL, '["质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210513', '监测检测业务', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210512', 2, 2, '["920000281"]'),
  ('SK210514', '水质采样与实验室分析', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210513', 3, 2, '["920000281"]'),
  ('SK210515', 'CEMS在线监测运维', '["烟气温湿压"]', 'SKILL', NULL, '["质量/工艺"]', 'MINED', 'SK210513', 3, 2, '["920000281"]'),
  ('SK210516', '水质在线监测设备运维', '[]', 'SKILL', NULL, '["质量/工艺"]', 'MINED', 'SK210513', 3, 2, '["920000281"]'),
  ('SK210517', 'CMA检测报告管理', '["资质认定"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210513', 3, 2, '["920000281"]'),
  ('SK210518', '噪声与扬尘监测', '[]', 'METHOD', NULL, '["质量/工艺"]', 'LLM_GEN', 'SK210513', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-128 环保 × 职能 环评咨询与修复 | 2026-11-29 | 行业码: BOSS-128/GB-77 | 编码区间 SK210519-SK210528 | 来源: 920000281 | 覆盖: 10 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210519', '环评咨询与修复', '[]', 'SKILL', NULL, '["法务/合规","设计"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210520', '环评与许可咨询', '[]', 'METHOD', NULL, '["法务/合规","设计"]', 'MINED', 'SK210519', 2, 2, '["920000281"]'),
  ('SK210521', '环评报告编制', '["环境影响评价"]', 'METHOD', NULL, '["法务/合规","设计"]', 'MINED', 'SK210520', 3, 2, '["920000281"]'),
  ('SK210522', '排污许可证申报执行', '["执行报告"]', 'METHOD', NULL, '["法务/合规","设计"]', 'MINED', 'SK210520', 3, 2, '["920000281"]'),
  ('SK210523', '竣工环保验收组织', '["三同时验收"]', 'METHOD', NULL, '["法务/合规","设计"]', 'MINED', 'SK210520', 3, 2, '["920000281"]'),
  ('SK210524', '场地调查与风险评估', '["土壤污染调查"]', 'METHOD', NULL, '["法务/合规","设计"]', 'MINED', 'SK210520', 3, 2, '["920000281"]'),
  ('SK210525', '修复工程', '[]', 'METHOD', NULL, '["法务/合规","设计"]', 'LLM_GEN', 'SK210519', 2, 2, NULL),
  ('SK210526', '土壤修复施工管理', '["原位修复"]', 'METHOD', NULL, '["法务/合规","设计"]', 'LLM_GEN', 'SK210525', 3, 2, NULL),
  ('SK210527', '地下水修复技术', '["抽出处理"]', 'METHOD', NULL, '["法务/合规","设计"]', 'LLM_GEN', 'SK210525', 3, 2, NULL),
  ('SK210528', '矿山生态修复', '["复绿"]', 'METHOD', NULL, '["法务/合规","设计"]', 'LLM_GEN', 'SK210525', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-128 环保 × 职能 环保项目商务运营 | 2026-11-29 | 行业码: BOSS-128/GB-77 | 编码区间 SK210529-SK210534 | 来源: 920000281 | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210529', '环保项目商务运营', '[]', 'SKILL', NULL, '["运营","项目管理"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210530', '项目运营商务', '[]', 'METHOD', NULL, '["运营","项目管理"]', 'MINED', 'SK210529', 2, 2, '["920000281"]'),
  ('SK210531', '环保厂站运营指标管理', '["吨水电耗"]', 'METHOD', NULL, '["运营","项目管理"]', 'MINED', 'SK210530', 3, 2, '["920000281"]'),
  ('SK210532', '处理费与补贴结算', '["国补申报"]', 'METHOD', NULL, '["运营","项目管理"]', 'MINED', 'SK210530', 3, 2, '["920000281"]'),
  ('SK210533', '环保项目投标管理', '[]', 'METHOD', NULL, '["运营","项目管理"]', 'MINED', 'SK210530', 3, 2, '["920000281"]'),
  ('SK210534', '政府监管对接', '["环保检查应对"]', 'METHOD', NULL, '["运营","项目管理"]', 'MINED', 'SK210530', 3, 2, '["920000281"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK210481 水处理工艺与运营
-- [REVIEW] SK210485 厌氧处理工艺运行
-- [REVIEW] SK210486 深度处理与中水回用
-- [REVIEW] SK210492 环保大气治理
-- [REVIEW] SK210498 活性炭吸附与脱附
-- [REVIEW] SK210499 冷凝回收工艺
-- [REVIEW] SK210501 固废与资源化
-- [REVIEW] SK210510 餐厨垃圾处理
-- [REVIEW] SK210511 再生资源分拣加工
-- [REVIEW] SK210512 环境监测与检测
-- [REVIEW] SK210518 噪声与扬尘监测
-- [REVIEW] SK210519 环评咨询与修复
-- [REVIEW] SK210525 修复工程
-- [REVIEW] SK210526 土壤修复施工管理
-- [REVIEW] SK210527 地下水修复技术
-- [REVIEW] SK210528 矿山生态修复
-- [REVIEW] SK210529 环保项目商务运营
