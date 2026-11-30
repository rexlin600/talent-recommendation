-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-06 煤炭开采和洗选业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-06（国标门类 GB-B）| 继承源: 02-技能_批次B_实体产业.sql/SK203042煤矿开采树、02-技能_行业_BOSS-132/SK210852采矿生产+SK210867+SK210871
-- 来源:
-- [940000041] 煤矿安全规程（2022年修正） | 应急管理部 | https://www.mem.gov.cn/gk/zfxxgkpt/fdzdgknr/202201/t20220114_406725.shtml
-- [940000042] 煤矿智能化建设指南（2021年） | 国家能源局 | https://www.nea.gov.cn
-- [940000043] 煤质化验系列国家标准（GB/T 212 工业分析等） | 国家标准全文公开系统 | https://openstd.samr.gov.cn
-- [940000050] 矿山救护规程（AQ 1008）与煤矿应急预案编制指南 | 应急管理部 | https://www.mem.gov.cn
-- 覆盖: 新概念共 33 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-06 煤炭开采和洗选业 × 职能 露天煤矿开采 | 2026-11-29 | 行业码: GB-06（继承自 02-技能_批次B_实体产业.sql/SK203042煤矿开采树、02-技能_行业_BOSS-132/SK210852采矿生产+SK210867+SK210871）| 编码区间 SK600972-SK600977 | 来源: [940000041] | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600972', '露天煤矿开采', '["露天煤矿采剥"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000041"]'),
  ('SK600973', '单斗卡车采剥工艺', '["单斗挖掘机采装"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600972', 2, 2, '["940000041"]'),
  ('SK600974', '轮斗连续开采工艺', '["连续采剥工艺"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600972', 2, 2, '["940000041"]'),
  ('SK600975', '露天煤矿边坡雷达监测', '["边坡雷达"]', 'TOOL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600972', 2, 2, '["940000041"]'),
  ('SK600976', '内排土场管理', '["排土场复垦排弃"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600972', 2, 2, '["940000041"]'),
  ('SK600977', '端帮压帮作业', '["端帮采煤作业"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600972', 2, 2, '["940000041"]');

COMMIT;

-- BATCH: 行业 GB-06 煤炭开采和洗选业 × 职能 煤质检测 | 2026-11-29 | 行业码: GB-06（继承自 02-技能_批次B_实体产业.sql/SK203042煤矿开采树、02-技能_行业_BOSS-132/SK210852采矿生产+SK210867+SK210871）| 编码区间 SK600978-SK600982 | 来源: [940000043] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600978', '煤质检测', '["煤质化验"]', 'SKILL', NULL, '["质量/工艺","研发/技术"]', 'MINED', NULL, 1, 2, '["940000043"]'),
  ('SK600979', '煤的工业分析', '["水分灰分挥发分测定"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK600978', 2, 2, '["940000043"]'),
  ('SK600980', '发热量测定', '["量热仪测定"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK600978', 2, 2, '["940000043"]'),
  ('SK600981', '煤岩组分分析', '["镜质组分析"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK600978', 2, 2, '["940000043"]'),
  ('SK600982', '煤灰熔融性测定', '["灰熔点测定"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK600978', 2, 2, '["940000043"]');

COMMIT;

-- BATCH: 行业 GB-06 煤炭开采和洗选业 × 职能 瓦斯抽采利用 | 2026-11-29 | 行业码: GB-06（继承自 02-技能_批次B_实体产业.sql/SK203042煤矿开采树、02-技能_行业_BOSS-132/SK210852采矿生产+SK210867+SK210871）| 编码区间 SK600983-SK600986 | 来源: [940000041] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600983', '瓦斯抽采利用', '["煤层气抽采利用"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', NULL, 1, 2, '["940000041"]'),
  ('SK600984', '井下定向钻进施工', '["定向钻孔施工"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600983', 2, 2, '["940000041"]'),
  ('SK600985', '瓦斯发电利用', '["低浓瓦斯发电"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600983', 2, 2, '["940000041"]'),
  ('SK600986', '瓦斯利用安全管控', '["瓦斯输送安全"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK600983', 2, 2, '["940000041"]');

COMMIT;

-- BATCH: 行业 GB-06 煤炭开采和洗选业 × 职能 矿山救护应急 | 2026-11-29 | 行业码: GB-06（继承自 02-技能_批次B_实体产业.sql/SK203042煤矿开采树、02-技能_行业_BOSS-132/SK210852采矿生产+SK210867+SK210871）| 编码区间 SK600987-SK600991 | 来源: [940000050] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600987', '矿山救护应急', '["煤矿应急救援"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', NULL, 1, 2, '["940000050"]'),
  ('SK600988', '自救器佩戴使用', '["隔绝式自救器"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600987', 2, 2, '["940000050"]'),
  ('SK600989', '避难硐室运维', '["紧急避险设施维护"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600987', 2, 2, '["940000050"]'),
  ('SK600990', '矿山救护装备操作', '["呼吸器操作"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600987', 2, 2, '["940000050"]'),
  ('SK600991', '透水火灾避险演练', '["避灾演练"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK600987', 2, 2, '["940000050"]');

COMMIT;

-- BATCH: 行业 GB-06 煤炭开采和洗选业 × 职能 绿色矿山建设 | 2026-11-29 | 行业码: GB-06（继承自 02-技能_批次B_实体产业.sql/SK203042煤矿开采树、02-技能_行业_BOSS-132/SK210852采矿生产+SK210867+SK210871）| 编码区间 SK600992-SK600996 | 来源: [940000041] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600992', '绿色矿山建设', '["煤矿生态治理"]', 'SKILL', NULL, '["质量/工艺","运营"]', 'MINED', NULL, 1, 2, '["940000041"]'),
  ('SK600993', '矸石充填开采', '["充填置换开采"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600992', 2, 2, '["940000041"]'),
  ('SK600994', '煤矸石山治理', '["矸石山灭火复绿"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600992', 2, 2, '["940000041"]'),
  ('SK600995', '矿井水处理回用', '["矿井水净化"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK600992', 2, 2, '["940000041"]'),
  ('SK600996', '采煤沉陷区治理', '["沉陷区复垦"]', 'METHOD', NULL, '["生产/制造","运营"]', 'MINED', 'SK600992', 2, 2, '["940000041"]');

COMMIT;

-- BATCH: 行业 GB-06 煤炭开采和洗选业 × 职能 智能矿山运维 | 2026-11-29 | 行业码: GB-06（继承自 02-技能_批次B_实体产业.sql/SK203042煤矿开采树、02-技能_行业_BOSS-132/SK210852采矿生产+SK210867+SK210871）| 编码区间 SK600997-SK601001 | 来源: [940000042] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600997', '智能矿山运维', '["煤矿智能化运维"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', NULL, 1, 2, '["940000042"]'),
  ('SK600998', '智能通风系统运维', '["通风集控系统"]', 'TOOL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK600997', 2, 2, '["940000042"]'),
  ('SK600999', '智能排水集控', '["泵房无人值守"]', 'TOOL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK600997', 2, 2, '["940000042"]'),
  ('SK601000', 'AI视频违章识别', '["视频智能分析"]', 'TOOL', NULL, '["研发/技术"]', 'MINED', 'SK600997', 2, 2, '["940000042"]'),
  ('SK601001', '井下通信系统运维', '["井下无线通信维护"]', 'TOOL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK600997', 2, 2, '["940000042"]');

COMMIT;

-- BATCH: 行业 GB-06 煤炭开采和洗选业 × 职能 采掘接续管理 | 2026-11-29 | 行业码: GB-06（继承自 02-技能_批次B_实体产业.sql/SK203042煤矿开采树、02-技能_行业_BOSS-132/SK210852采矿生产+SK210867+SK210871）| 编码区间 SK601002-SK601004 | 来源: [940000041] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601002', '采掘接续管理', '["采掘衔接计划"]', 'SKILL', NULL, '["研发/技术","运营"]', 'MINED', NULL, 1, 2, '["940000041"]'),
  ('SK601003', '采区设计优化', '["采区参数设计"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601002', 2, 2, '["940000041"]'),
  ('SK601004', '储量动态管理', '["煤矿储量核实"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601002', 2, 2, '["940000041"]');

COMMIT;

