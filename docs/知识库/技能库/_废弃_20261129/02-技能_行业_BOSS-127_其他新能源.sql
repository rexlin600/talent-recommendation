-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-127 其他新能源 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-127（无国标等价码） | 职能格: 氢能制备与储运、燃料电池、生物质与垃圾能源化、地热与光热、氢能项目管理与商务
-- 来源:
-- [920000286] 其他新能源行业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 42 条新概念 | 缺口: 核聚变与地热发电细节留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-127 其他新能源 × 职能 氢能制备与储运 | 2026-11-29 | 行业码: BOSS-127（无国标等价码） | 编码区间 SK210730-SK210740 | 来源: 920000286 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210730', '氢能制备与储运', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210731', '制氢与电解', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210730', 2, 2, '["920000286"]'),
  ('SK210732', '碱性电解槽运行', '["ALK电解"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210731', 3, 2, '["920000286"]'),
  ('SK210733', 'PEM电解水制氢', '["PEM电解"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', 'SK210731', 3, 2, NULL),
  ('SK210734', '电解槽装配与调试', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210731', 3, 2, '["920000286"]'),
  ('SK210735', '工业副产氢提纯', '["PSA提纯"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', 'SK210731', 3, 2, NULL),
  ('SK210736', '储运与加注', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210730', 2, 2, '["920000286"]'),
  ('SK210737', '高压储氢瓶组管理', '["氢气储存"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210736', 3, 2, '["920000286"]'),
  ('SK210738', '氢气长管拖车运输', '["管束车"]', 'METHOD', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210736', 3, 2, '["920000286"]'),
  ('SK210739', '加氢站运行作业', '["加氢枪操作"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210736', 3, 2, '["920000286"]'),
  ('SK210740', '氢气泄漏检测与应急', '["氢报警"]', 'METHOD', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210736', 3, 2, '["920000286"]');

COMMIT;

-- BATCH: 行业 BOSS-127 其他新能源 × 职能 燃料电池 | 2026-11-29 | 行业码: BOSS-127（无国标等价码） | 编码区间 SK210741-SK210750 | 来源: 920000286 | 覆盖: 10 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210741', '燃料电池', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210742', '电堆与部件', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210741', 2, 2, '["920000286"]'),
  ('SK210743', '膜电极制备工艺', '["CCM涂布"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210742', 3, 2, '["920000286"]'),
  ('SK210744', '双极板成型与镀层', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210742', 3, 2, NULL),
  ('SK210745', '电堆装配与活化', '["活化测试"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210742', 3, 2, '["920000286"]'),
  ('SK210746', '电堆气密与水管理', '["阴阳极湿度"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210742', 3, 2, NULL),
  ('SK210747', '燃料电池系统集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210741', 2, 2, '["920000286"]'),
  ('SK210748', '燃料电池系统集成测试', '["发动机集成"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210747', 3, 2, '["920000286"]'),
  ('SK210749', '空压机与氢循环部件', '["引射器"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210747', 3, 2, NULL),
  ('SK210750', '电堆耐久与衰减分析', '["衰减率"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210747', 3, 2, '["920000286"]');

COMMIT;

-- BATCH: 行业 BOSS-127 其他新能源 × 职能 生物质与垃圾能源化 | 2026-11-29 | 行业码: BOSS-127（无国标等价码） | 编码区间 SK210751-SK210756 | 来源: 920000286 | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210751', '生物质与垃圾能源化', '[]', 'SKILL', NULL, '["生产/制造","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210752', '生物质利用', '[]', 'METHOD', NULL, '["生产/制造","运营"]', 'MINED', 'SK210751', 2, 2, '["920000286"]'),
  ('SK210753', '生物质锅炉燃烧调整', '["秸秆直燃"]', 'METHOD', NULL, '["生产/制造","运营"]', 'MINED', 'SK210752', 3, 2, '["920000286"]'),
  ('SK210754', '生物质燃料收储运', '["燃料收储"]', 'METHOD', NULL, '["生产/制造","运营"]', 'MINED', 'SK210752', 3, 2, '["920000286"]'),
  ('SK210755', '沼气工程运行', '["厌氧发酵"]', 'METHOD', NULL, '["生产/制造","运营"]', 'MINED', 'SK210752', 3, 2, '["920000286"]'),
  ('SK210756', '垃圾发电锅炉运行', '["中温中压"]', 'METHOD', NULL, '["生产/制造","运营"]', 'LLM_GEN', 'SK210752', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-127 其他新能源 × 职能 地热与光热 | 2026-11-29 | 行业码: BOSS-127（无国标等价码） | 编码区间 SK210757-SK210765 | 来源: 920000286 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210757', '地热与光热', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210758', '地热与热泵', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'MINED', 'SK210757', 2, 2, '["920000286"]'),
  ('SK210759', '地热井与换热系统', '["中深层地热"]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK210758', 3, 2, NULL),
  ('SK210760', '地源热泵工程', '["打井布管"]', 'SKILL', NULL, '["研发/技术","运营"]', 'MINED', 'SK210758', 3, 2, '["920000286"]'),
  ('SK210761', '地热供暖运营', '["梯级利用"]', 'METHOD', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK210758', 3, 2, NULL),
  ('SK210762', '光热发电', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK210757', 2, 2, NULL),
  ('SK210763', '塔式镜场控制', '["定日镜"]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK210762', 3, 2, NULL),
  ('SK210764', '熔盐储热系统', '["熔盐泵"]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK210762', 3, 2, NULL),
  ('SK210765', '槽式导热油系统', '["传热工质"]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK210762', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-127 其他新能源 × 职能 氢能项目管理与商务 | 2026-11-29 | 行业码: BOSS-127（无国标等价码） | 编码区间 SK210766-SK210771 | 来源: 920000286 | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210766', '氢能项目管理与商务', '[]', 'SKILL', NULL, '["项目管理","销售"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210767', '项目与安全', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210766', 2, 2, '["920000286"]'),
  ('SK210768', '氢能项目报批与建设', '["加氢站备案"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210767', 3, 2, '["920000286"]'),
  ('SK210769', '氢安全管理体系', '["氢作业票"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210767', 3, 2, '["920000286"]'),
  ('SK210770', '氢能示范应用推广', '["示范城市"]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK210767', 3, 2, NULL),
  ('SK210771', '氢能站运营管理经验', '[]', 'EXPERIENCE', '{"scope": "氢能项目管理与商务相关岗位", "evidence_criteria": ["管理过加氢站或制氢站运行并达标"], "auto_apply": false, "exclusions": ["仅参与巡检"]}', '["项目管理","销售"]', 'MINED', 'SK210767', 3, 2, '["920000286"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK210730 氢能制备与储运
-- [REVIEW] SK210733 PEM电解水制氢
-- [REVIEW] SK210735 工业副产氢提纯
-- [REVIEW] SK210741 燃料电池
-- [REVIEW] SK210744 双极板成型与镀层
-- [REVIEW] SK210746 电堆气密与水管理
-- [REVIEW] SK210749 空压机与氢循环部件
-- [REVIEW] SK210751 生物质与垃圾能源化
-- [REVIEW] SK210756 垃圾发电锅炉运行
-- [REVIEW] SK210757 地热与光热
-- [REVIEW] SK210759 地热井与换热系统
-- [REVIEW] SK210761 地热供暖运营
-- [REVIEW] SK210762 光热发电
-- [REVIEW] SK210763 塔式镜场控制
-- [REVIEW] SK210764 熔盐储热系统
-- [REVIEW] SK210765 槽式导热油系统
-- [REVIEW] SK210766 氢能项目管理与商务
-- [REVIEW] SK210770 氢能示范应用推广
