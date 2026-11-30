-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-01 农业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-01（国标门类 GB-A）| 继承源: 02-技能_批次B_实体产业.sql/SK202231农林牧渔生产树、02-技能_行业_BOSS-145/SK014754农技推广
-- 来源:
-- [940000033] 家畜繁殖员等8个国家职业技能标准（人社厅发〔2020〕21号） | 人力资源社会保障部办公厅 农业农村部办公厅 | https://www.chinaabr.org.cn/zhiye/42.html
-- [940000034] 全国农业行业职业技能大赛竞赛工种与操作规范汇编 | 农业农村部 | https://zzys.moa.gov.cn
-- [940000051] 国家职业技能标准查询平台（农林牧渔与矿山工种全文） | 人力资源社会保障部技能人才评价工作网 | https://www.osta.org.cn
-- 覆盖: 新概念共 51 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-01 农业 × 职能 粮油作物种植 | 2026-11-29 | 行业码: GB-01（继承自 02-技能_批次B_实体产业.sql/SK202231农林牧渔生产树、02-技能_行业_BOSS-145/SK014754农技推广）| 编码区间 SK600778-SK600793 | 来源: [940000033],[940000034] | 覆盖: 16 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600778', '粮油作物种植', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600779', '水稻栽培管理', '["水稻种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600778', 2, 2, '["940000033"]'),
  ('SK600780', '水稻育秧插秧', '["机插秧育秧"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600779', 3, 2, '["940000033"]'),
  ('SK600781', '水稻大田水浆管理', '["晒田控苗"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600779', 3, 2, '["940000033"]'),
  ('SK600782', '水稻机收减损', '["收获减损"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK600779', 3, 2, '["940000034"]'),
  ('SK600783', '小麦高产栽培', '["小麦种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600778', 2, 2, '["940000033"]'),
  ('SK600784', '播期播量调控', '["适期播种"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600783', 3, 2, '["940000033"]'),
  ('SK600785', '小麦一喷三防', '["一喷三防"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK600783', 3, 2, '["940000034"]'),
  ('SK600786', '玉米栽培管理', '["玉米种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600778', 2, 2, '["940000033"]'),
  ('SK600787', '玉米密植精准调控', '["密植调控"]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600786', 3, 2, '["940000034"]'),
  ('SK600788', '玉米适期晚收', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600786', 3, 2, '["940000034"]'),
  ('SK600789', '大豆玉米带状复合种植', '["带状复合种植"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600778', 2, 2, '["940000033"]'),
  ('SK600790', '油料作物种植', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600778', 2, 2, '["940000033"]'),
  ('SK600791', '油菜栽培管理', '["油菜种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600790', 3, 2, '["940000033"]'),
  ('SK600792', '花生栽培管理', '["花生种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600790', 3, 2, '["940000033"]'),
  ('SK600793', '作物单产提升经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"min_years":2}', '["生产/制造","研发/技术"]', 'MINED', 'SK600778', 2, 2, '["940000034"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK600778 粮油作物种植

-- BATCH: 行业 GB-01 农业 × 职能 棉麻糖作物种植 | 2026-11-29 | 行业码: GB-01（继承自 02-技能_批次B_实体产业.sql/SK202231农林牧渔生产树、02-技能_行业_BOSS-145/SK014754农技推广）| 编码区间 SK600794-SK600800 | 来源: [940000033],[940000034] | 覆盖: 7 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600794', '棉麻糖作物种植', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600795', '棉花栽培管理', '["棉花种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600794', 2, 2, '["940000033"]'),
  ('SK600796', '棉花打顶化控', '["化控整枝"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600795', 3, 2, '["940000033"]'),
  ('SK600797', '机采棉采收管理', '["机采棉作业"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600795', 3, 2, '["940000034"]'),
  ('SK600798', '甘蔗种植管理', '["甘蔗种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600794', 2, 2, '["940000033"]'),
  ('SK600799', '甘蔗宿根管理', '["宿根蔗管理"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600798', 3, 2, '["940000033"]'),
  ('SK600800', '麻类作物种植', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600794', 2, 2, '["940000033"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK600794 棉麻糖作物种植

-- BATCH: 行业 GB-01 农业 × 职能 蔬菜种植 | 2026-11-29 | 行业码: GB-01（继承自 02-技能_批次B_实体产业.sql/SK202231农林牧渔生产树、02-技能_行业_BOSS-145/SK014754农技推广）| 编码区间 SK600801-SK600806 | 来源: [940000033] | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600801', '蔬菜种植', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000033"]'),
  ('SK600802', '露地蔬菜栽培', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600801', 2, 2, '["940000033"]'),
  ('SK600803', '茄果类蔬菜栽培', '["茄果类种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600801', 2, 2, '["940000033"]'),
  ('SK600804', '瓜类蔬菜栽培', '["瓜类种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600801', 2, 2, '["940000033"]'),
  ('SK600805', '叶菜类蔬菜栽培', '["叶菜种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600801', 2, 2, '["940000033"]'),
  ('SK600806', '蔬菜嫁接育苗', '["嫁接苗培育"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600801', 2, 2, '["940000033"]');

COMMIT;

-- BATCH: 行业 GB-01 农业 × 职能 果树种植 | 2026-11-29 | 行业码: GB-01（继承自 02-技能_批次B_实体产业.sql/SK202231农林牧渔生产树、02-技能_行业_BOSS-145/SK014754农技推广）| 编码区间 SK600807-SK600813 | 来源: [940000033],[940000034] | 覆盖: 7 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600807', '果树种植', '["果树栽培"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000033"]'),
  ('SK600808', '苹果栽培管理', '["苹果种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600807', 2, 2, '["940000033"]'),
  ('SK600809', '柑橘栽培管理', '["柑橘种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600807', 2, 2, '["940000033"]'),
  ('SK600810', '葡萄栽培管理', '["葡萄种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600807', 2, 2, '["940000033"]'),
  ('SK600811', '梨树栽培管理', '["梨树种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600807', 2, 2, '["940000033"]'),
  ('SK600812', '桃树栽培管理', '["桃树种植"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600807', 2, 2, '["940000033"]'),
  ('SK600813', '果树整形修剪', '["果树修剪"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600807', 2, 2, '["940000034"]');

COMMIT;

-- BATCH: 行业 GB-01 农业 × 职能 茶叶生产 | 2026-11-29 | 行业码: GB-01（继承自 02-技能_批次B_实体产业.sql/SK202231农林牧渔生产树、02-技能_行业_BOSS-145/SK014754农技推广）| 编码区间 SK600814-SK600818 | 来源: [940000033],[940000034] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600814', '茶叶生产', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600815', '茶园栽培管理', '["茶园管理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600814', 2, 2, '["940000033"]'),
  ('SK600816', '幼龄茶园培育', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600815', 3, 2, '["940000033"]'),
  ('SK600817', '茶叶采摘管理', '["采茶作业"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600814', 2, 2, '["940000034"]'),
  ('SK600818', '茶叶初制加工', '["制茶作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600814', 2, 2, '["940000034"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK600814 茶叶生产

-- BATCH: 行业 GB-01 农业 × 职能 花卉苗木生产 | 2026-11-29 | 行业码: GB-01（继承自 02-技能_批次B_实体产业.sql/SK202231农林牧渔生产树、02-技能_行业_BOSS-145/SK014754农技推广）| 编码区间 SK600819-SK600821 | 来源: [940000033] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600819', '花卉苗木生产', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000033"]'),
  ('SK600820', '花卉设施栽培', '["花卉栽培"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600819', 2, 2, '["940000033"]'),
  ('SK600821', '观赏苗木培育', '["绿化苗木培育"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600819', 2, 2, '["940000033"]');

COMMIT;

-- BATCH: 行业 GB-01 农业 × 职能 旱作节水农业 | 2026-11-29 | 行业码: GB-01（继承自 02-技能_批次B_实体产业.sql/SK202231农林牧渔生产树、02-技能_行业_BOSS-145/SK014754农技推广）| 编码区间 SK600822-SK600824 | 来源: [940000033] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600822', '旱作节水农业', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600823', '地膜覆盖栽培', '["覆膜栽培"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600822', 2, 2, '["940000033"]'),
  ('SK600824', '节水灌溉管理', '["高效节水灌溉"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600822', 2, 2, '["940000033"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK600822 旱作节水农业

-- BATCH: 行业 GB-01 农业 × 职能 种子生产与检验 | 2026-11-29 | 行业码: GB-01（继承自 02-技能_批次B_实体产业.sql/SK202231农林牧渔生产树、02-技能_行业_BOSS-145/SK014754农技推广）| 编码区间 SK600825-SK600828 | 来源: [940000033],[940000034] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600825', '种子生产与检验', '[]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600826', '杂交制种技术', '["杂交制种"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600825', 2, 2, '["940000033"]'),
  ('SK600827', '种子精选加工', '["种子加工"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK600825', 2, 2, '["940000033"]'),
  ('SK600828', '品种比较试验', '["品种试验"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK600825', 2, 2, '["940000034"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK600825 种子生产与检验

