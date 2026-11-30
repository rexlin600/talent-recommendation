-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-08 黑色金属矿采选业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-08（国标门类 GB-B）| 继承源: 02-技能_批次B_实体产业.sql/SK203160金属非金属矿采选树、02-技能_行业_BOSS-132/SK210852-877
-- 来源:
-- [940000046] GB 16423-2020 金属非金属矿山安全规程 | 应急管理部 国家矿山安全监察局 | https://www.chinamine-safety.gov.cn/zfxxgk/fdzdgknr/zcfg/hybz_01/fmks/202012/P020201223408397922917.pdf
-- [940000051] 国家职业技能标准查询平台（农林牧渔与矿山工种全文） | 人力资源社会保障部技能人才评价工作网 | https://www.osta.org.cn
-- 覆盖: 新概念共 21 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-08 黑色金属矿采选业 × 职能 铁矿采选 | 2026-11-29 | 行业码: GB-08（继承自 02-技能_批次B_实体产业.sql/SK203160金属非金属矿采选树、02-技能_行业_BOSS-132/SK210852-877）| 编码区间 SK601038-SK601042 | 来源: [940000046] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601038', '铁矿采选', '["铁矿采选工艺"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', NULL, 1, 2, '["940000046"]'),
  ('SK601039', '磁铁矿选别流程', '["弱磁选铁流程"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601038', 2, 2, '["940000046"]'),
  ('SK601040', '赤铁矿联合流程选别', '["赤铁矿弱磁强磁联选"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601038', 2, 2, '["940000046"]'),
  ('SK601041', '褐铁矿焙烧磁选', '["焙烧磁选作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601038', 2, 2, '["940000046"]'),
  ('SK601042', '铁精矿质量管理', '["铁精矿品位控制"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK601038', 2, 2, '["940000046"]');

COMMIT;

-- BATCH: 行业 GB-08 黑色金属矿采选业 × 职能 锰铬矿采选 | 2026-11-29 | 行业码: GB-08（继承自 02-技能_批次B_实体产业.sql/SK203160金属非金属矿采选树、02-技能_行业_BOSS-132/SK210852-877）| 编码区间 SK601043-SK601046 | 来源: [940000046] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601043', '锰铬矿采选', '["锰矿铬矿开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000046"]'),
  ('SK601044', '碳酸锰矿选矿', '["锰矿浮选"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601043', 2, 2, '["940000046"]'),
  ('SK601045', '氧化锰矿选别', '["锰矿重选"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601043', 2, 2, '["940000046"]'),
  ('SK601046', '铬矿选别加工', '["铬铁矿选别"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601043', 2, 2, '["940000046"]');

COMMIT;

-- BATCH: 行业 GB-08 黑色金属矿采选业 × 职能 矿山水文与岩体工程 | 2026-11-29 | 行业码: GB-08（继承自 02-技能_批次B_实体产业.sql/SK203160金属非金属矿采选树、02-技能_行业_BOSS-132/SK210852-877）| 编码区间 SK601047-SK601051 | 来源: [940000046] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601047', '矿山水文与岩体工程', '["矿山水文地质工程"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', NULL, 1, 2, '["940000046"]'),
  ('SK601048', '矿坑涌水量估算', '["涌水量预测"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601047', 2, 2, '["940000046"]'),
  ('SK601049', '疏干排水作业', '["矿床疏干"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601047', 2, 2, '["940000046"]'),
  ('SK601050', '岩体分级与支护设计', '["围岩分级支护"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601047', 2, 2, '["940000046"]'),
  ('SK601051', '巷道收敛变形监测', '["收敛计监测"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601047', 2, 2, '["940000046"]');

COMMIT;

-- BATCH: 行业 GB-08 黑色金属矿采选业 × 职能 地下矿山提升运输 | 2026-11-29 | 行业码: GB-08（继承自 02-技能_批次B_实体产业.sql/SK203160金属非金属矿采选树、02-技能_行业_BOSS-132/SK210852-877）| 编码区间 SK601052-SK601055 | 来源: [940000046] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601052', '地下矿山提升运输', '["矿山提升运输"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000046"]'),
  ('SK601053', '斜井提升作业', '["斜巷绞车提升"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601052', 2, 2, '["940000046"]'),
  ('SK601054', '竖井提升作业', '["罐笼箕斗提升"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601052', 2, 2, '["940000046"]'),
  ('SK601055', '井下破碎转运运维', '["地下破碎站运维"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK601052', 2, 2, '["940000046"]');

COMMIT;

-- BATCH: 行业 GB-08 黑色金属矿采选业 × 职能 露天陡帮开采 | 2026-11-29 | 行业码: GB-08（继承自 02-技能_批次B_实体产业.sql/SK203160金属非金属矿采选树、02-技能_行业_BOSS-132/SK210852-877）| 编码区间 SK601056-SK601058 | 来源: [940000046] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601056', '露天陡帮开采', '["陡帮剥岩作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000046"]'),
  ('SK601057', '陡工作帮剥岩组织', '["组合台阶剥岩"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK601056', 2, 2, '["940000046"]'),
  ('SK601058', '平硐溜井转运管理', '["溜井放矿管理"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK601056', 2, 2, '["940000046"]');

COMMIT;

