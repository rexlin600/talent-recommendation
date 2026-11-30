-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-133 采掘·冶炼 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-133/GB-31/GB-32/GB-B/GB-747 | 职能格: 焦化与烧结球团、高炉炼铁、炼钢与连铸、轧钢与钢材精整、有色冶炼
-- 来源:
-- [920000290] 采掘冶炼行业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 40 条新概念 | 缺口: 电渣重熔与特冶细节留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-133 采掘·冶炼 × 职能 焦化与烧结球团 | 2026-11-29 | 行业码: BOSS-133/GB-31/GB-32/GB-B/GB-747 | 编码区间 SK210878-SK210886 | 来源: 920000290 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210878', '焦化与烧结球团', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210879', '冶金焦化生产', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210878', 2, 2, '["920000290"]'),
  ('SK210880', '配煤与结焦控制', '["配煤比"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210879', 3, 2, '["920000290"]'),
  ('SK210881', '焦炉加热调节', '["立火道温度"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210879', 3, 2, '["920000290"]'),
  ('SK210882', '熄焦与筛焦作业', '["干熄焦"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210879', 3, 2, '["920000290"]'),
  ('SK210883', '焦炉煤气净化回收', '["脱硫脱氰"]', 'METHOD', NULL, '["生产/制造"]', 'LLM_GEN', 'SK210879', 3, 2, NULL),
  ('SK210884', '烧结球团', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210878', 2, 2, '["920000290"]'),
  ('SK210885', '烧结配料与台车控制', '["垂直烧结速度"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210884', 3, 2, '["920000290"]'),
  ('SK210886', '球团造球与焙烧', '["生球强度"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210884', 3, 2, '["920000290"]');

COMMIT;

-- BATCH: 行业 BOSS-133 采掘·冶炼 × 职能 高炉炼铁 | 2026-11-29 | 行业码: BOSS-133/GB-31/GB-32/GB-B/GB-747 | 编码区间 SK210887-SK210891 | 来源: 920000290 | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210887', '冶金高炉炼铁', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210888', '高炉操作', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210887', 2, 2, '["920000290"]'),
  ('SK210889', '高炉炉况判断与调剂', '["送风制度"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210888', 3, 2, '["920000290"]'),
  ('SK210890', '煤粉喷吹操作', '["富氧喷吹"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210888', 3, 2, '["920000290"]'),
  ('SK210891', '热风炉换炉操作', '["风温控制"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210888', 3, 2, '["920000290"]');

COMMIT;

-- BATCH: 行业 BOSS-133 采掘·冶炼 × 职能 炼钢与连铸 | 2026-11-29 | 行业码: BOSS-133/GB-31/GB-32/GB-B/GB-747 | 编码区间 SK210892-SK210899 | 来源: 920000290 | 覆盖: 8 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210892', '炼钢与连铸', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210893', '炼钢操作', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210892', 2, 2, '["920000290"]'),
  ('SK210894', '转炉冶炼操作', '["终点碳控制"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210893', 3, 2, '["920000290"]'),
  ('SK210895', '炉外精炼操作', '["LF精炼"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210893', 3, 2, '["920000290"]'),
  ('SK210896', '冶金连铸操作', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210892', 2, 2, '["920000290"]'),
  ('SK210897', '连铸拉矫与液面控制', '["结晶器液面"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210896', 3, 2, '["920000290"]'),
  ('SK210898', '中包与水口管理', '["中包浇注"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210896', 3, 2, '["920000290"]'),
  ('SK210899', '铸坯质量判定', '["铸坯缺陷"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210896', 3, 2, '["920000290"]');

COMMIT;

-- BATCH: 行业 BOSS-133 采掘·冶炼 × 职能 轧钢与钢材精整 | 2026-11-29 | 行业码: BOSS-133/GB-31/GB-32/GB-B/GB-747 | 编码区间 SK210900-SK210908 | 来源: 920000290 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210900', '轧钢与钢材精整', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210901', '轧制操作', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210900', 2, 2, '["920000290"]'),
  ('SK210902', '热轧板带轧制', '["轧制规程"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210901', 3, 2, '["920000290"]'),
  ('SK210903', '冷轧轧制与板形控制', '["板形仪"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210901', 3, 2, '["920000290"]'),
  ('SK210904', '型钢与棒线材轧制', '["孔型调整"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210901', 3, 2, '["920000290"]'),
  ('SK210905', '精整与退火', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210900', 2, 2, '["920000290"]'),
  ('SK210906', '酸洗与镀层线操作', '["镀锌线"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210905', 3, 2, '["920000290"]'),
  ('SK210907', '退火与矫直作业', '["罩式退火"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210905', 3, 2, '["920000290"]'),
  ('SK210908', '钢材质量检验分级', '["表面质量判定"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210905', 3, 2, '["920000290"]');

COMMIT;

-- BATCH: 行业 BOSS-133 采掘·冶炼 × 职能 有色冶炼 | 2026-11-29 | 行业码: BOSS-133/GB-31/GB-32/GB-B/GB-747 | 编码区间 SK210909-SK210917 | 来源: 920000290 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210909', '有色冶炼', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210910', '冶金铝冶炼', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210909', 2, 2, '["920000290"]'),
  ('SK210911', '氧化铝溶出与分解', '["拜耳法"]', 'METHOD', NULL, '["生产/制造"]', 'LLM_GEN', 'SK210910', 3, 2, NULL),
  ('SK210912', '铝电解槽操作', '["槽电压控制"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210910', 3, 2, '["920000290"]'),
  ('SK210913', '铝铸造与熔铸', '["铸造母线"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210910', 3, 2, '["920000290"]'),
  ('SK210914', '铜锌冶炼', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210909', 2, 2, '["920000290"]'),
  ('SK210915', '铜熔炼与吹炼', '["冰铜"]', 'METHOD', NULL, '["生产/制造"]', 'LLM_GEN', 'SK210914', 3, 2, NULL),
  ('SK210916', '锌湿法冶炼', '["浸出净化"]', 'METHOD', NULL, '["生产/制造"]', 'LLM_GEN', 'SK210914', 3, 2, NULL),
  ('SK210917', '冶炼烟气制酸', '["制酸系统"]', 'METHOD', NULL, '["生产/制造"]', 'LLM_GEN', 'SK210914', 3, 2, NULL);

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK210878 焦化与烧结球团
-- [REVIEW] SK210883 焦炉煤气净化回收
-- [REVIEW] SK210887 冶金高炉炼铁
-- [REVIEW] SK210892 炼钢与连铸
-- [REVIEW] SK210900 轧钢与钢材精整
-- [REVIEW] SK210909 有色冶炼
-- [REVIEW] SK210911 氧化铝溶出与分解
-- [REVIEW] SK210915 铜熔炼与吹炼
-- [REVIEW] SK210916 锌湿法冶炼
-- [REVIEW] SK210917 冶炼烟气制酸
