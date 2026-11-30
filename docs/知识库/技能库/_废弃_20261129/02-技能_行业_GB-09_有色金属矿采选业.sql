-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-09 有色金属矿采选业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-09（国标门类 GB-B）| 继承源: 02-技能_批次B_实体产业.sql/SK203177地下矿+SK203204分选+SK203216尾矿树、02-技能_行业_BOSS-132/SK210852-866
-- 来源:
-- [940000046] GB 16423-2020 金属非金属矿山安全规程 | 应急管理部 国家矿山安全监察局 | https://www.chinamine-safety.gov.cn/zfxxgk/fdzdgknr/zcfg/hybz_01/fmks/202012/P020201223408397922917.pdf
-- [940000047] 有色金属行业矿山采选规范条件 | 工业和信息化部 | https://www.miit.gov.cn
-- 覆盖: 新概念共 26 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-09 有色金属矿采选业 × 职能 铜矿采选 | 2026-11-29 | 行业码: GB-09（继承自 02-技能_批次B_实体产业.sql/SK203177地下矿+SK203204分选+SK203216尾矿树、02-技能_行业_BOSS-132/SK210852-866）| 编码区间 SK601059-SK601063 | 来源: [940000047] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601059', '铜矿采选', '["铜矿选矿"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', NULL, 1, 2, '["940000047"]'),
  ('SK601060', '斑岩铜矿浮选', '["斑岩铜矿选别"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601059', 2, 2, '["940000047"]'),
  ('SK601061', '硫化铜矿混合浮选', '["铜硫分离浮选"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601059', 2, 2, '["940000047"]'),
  ('SK601062', '氧化铜矿浮选处理', '["氧化矿硫化浮选"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601059', 2, 2, '["940000047"]'),
  ('SK601063', '铜精矿质量管理', '["铜精矿品位水分控制"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK601059', 2, 2, '["940000047"]');

COMMIT;

-- BATCH: 行业 GB-09 有色金属矿采选业 × 职能 铅锌矿选别 | 2026-11-29 | 行业码: GB-09（继承自 02-技能_批次B_实体产业.sql/SK203177地下矿+SK203204分选+SK203216尾矿树、02-技能_行业_BOSS-132/SK210852-866）| 编码区间 SK601064-SK601067 | 来源: [940000047] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601064', '铅锌矿选别', '["铅锌分选"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000047"]'),
  ('SK601065', '铅锌分离浮选', '["铅锌抑升分离"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601064', 2, 2, '["940000047"]'),
  ('SK601066', '抑锌浮铅作业', '["优先浮选作业"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK601064', 2, 2, '["940000047"]'),
  ('SK601067', '锌精矿浓密过滤', '["锌精矿脱水"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK601064', 2, 2, '["940000047"]');

COMMIT;

-- BATCH: 行业 GB-09 有色金属矿采选业 × 职能 铝土矿采选 | 2026-11-29 | 行业码: GB-09（继承自 02-技能_批次B_实体产业.sql/SK203177地下矿+SK203204分选+SK203216尾矿树、02-技能_行业_BOSS-132/SK210852-866）| 编码区间 SK601068-SK601070 | 来源: [940000046],[940000047] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601068', '铝土矿采选', '["铝土矿开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000046"]'),
  ('SK601069', '铝土矿露天开采', '["铝土矿采剥"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601068', 2, 2, '["940000046"]'),
  ('SK601070', '铝土矿洗矿脱泥', '["洗矿脱泥作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601068', 2, 2, '["940000047"]');

COMMIT;

-- BATCH: 行业 GB-09 有色金属矿采选业 × 职能 镍钴矿采选 | 2026-11-29 | 行业码: GB-09（继承自 02-技能_批次B_实体产业.sql/SK203177地下矿+SK203204分选+SK203216尾矿树、02-技能_行业_BOSS-132/SK210852-866）| 编码区间 SK601071-SK601073 | 来源: [940000047] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601071', '镍钴矿采选', '["镍矿钴矿开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000047"]'),
  ('SK601072', '红土镍矿堆浸', '["镍矿湿法堆浸"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601071', 2, 2, '["940000047"]'),
  ('SK601073', '硫化镍矿浮选', '["镍精矿浮选"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601071', 2, 2, '["940000047"]');

COMMIT;

-- BATCH: 行业 GB-09 有色金属矿采选业 × 职能 锡钨矿采选 | 2026-11-29 | 行业码: GB-09（继承自 02-技能_批次B_实体产业.sql/SK203177地下矿+SK203204分选+SK203216尾矿树、02-技能_行业_BOSS-132/SK210852-866）| 编码区间 SK601074-SK601077 | 来源: [940000047] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601074', '锡钨矿采选', '["锡矿钨矿开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000047"]'),
  ('SK601075', '砂锡矿重选', '["砂锡重选作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601074', 2, 2, '["940000047"]'),
  ('SK601076', '钨矿重浮联合选别', '["钨细泥浮选"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601074', 2, 2, '["940000047"]'),
  ('SK601077', '黑钨细泥回收', '["细泥回收工艺"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601074', 2, 2, '["940000047"]');

COMMIT;

-- BATCH: 行业 GB-09 有色金属矿采选业 × 职能 金银矿选冶 | 2026-11-29 | 行业码: GB-09（继承自 02-技能_批次B_实体产业.sql/SK203177地下矿+SK203204分选+SK203216尾矿树、02-技能_行业_BOSS-132/SK210852-866）| 编码区间 SK601078-SK601081 | 来源: [940000047] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601078', '金银矿选冶', '["金银矿提金工艺"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', NULL, 1, 2, '["940000047"]'),
  ('SK601079', '全泥氰化提金', '["氰化浸出作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601078', 2, 2, '["940000047"]'),
  ('SK601080', '炭浆法提金作业', '["CIP CIL作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601078', 2, 2, '["940000047"]'),
  ('SK601081', '堆浸提金管理', '["金矿堆浸"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK601078', 2, 2, '["940000047"]');

COMMIT;

-- BATCH: 行业 GB-09 有色金属矿采选业 × 职能 稀有金属矿采选 | 2026-11-29 | 行业码: GB-09（继承自 02-技能_批次B_实体产业.sql/SK203177地下矿+SK203204分选+SK203216尾矿树、02-技能_行业_BOSS-132/SK210852-866）| 编码区间 SK601082-SK601084 | 来源: [940000047] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601082', '稀有金属矿采选', '["锂矿稀土矿采选"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000047"]'),
  ('SK601083', '锂辉石浮选', '["锂矿浮选"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601082', 2, 2, '["940000047"]'),
  ('SK601084', '稀土矿选别加工', '["稀土选矿"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601082', 2, 2, '["940000047"]');

COMMIT;

