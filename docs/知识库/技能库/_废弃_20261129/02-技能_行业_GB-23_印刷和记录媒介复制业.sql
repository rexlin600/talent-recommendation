-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================
-- 行业 GB-23 印刷和记录媒介复制业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G11
-- 行业码: GB-23（国标门类映射）| 继承源: 02-技能_批次B_实体产业.sql/SK203878-203895印刷制版树、02-技能_行业_BOSS-074_制造业.sql/SK207448-207457印刷与纸包装树、SK207557-207562烟包防伪印刷（Agent G9）
-- 来源:
-- [920000382] GB/T 9851.1-2008 印刷技术术语 第1部分 基础术语 | 国家质检总局 国家标准化管理委员会 | https://openstd.samr.gov.cn
-- [920000383] 平版印刷员国家职业技能标准 | 人力资源社会保障部 | https://www.osta.org.cn
-- 覆盖: 新概念共 23 条（EXPERIENCE 3 条）| 缺口: 软包装凹印与工业喷绘细分留待后续批次
-- ============================================
-- BATCH: 行业 GB-23 印刷和记录媒介复制业 × 职能 印前与色彩管理 | 2026-11-29 | 行业码: GB-23（继承自 02-技能_批次B_实体产业.sql/SK203878-203895印刷制版树、02-技能_行业_BOSS-074_制造业.sql/SK207448-207457印刷与纸包装树、SK207557-207562烟包防伪印刷（Agent G9））| 编码区间 SK211908-SK211912 | 来源: [920000382],[920000383] | 覆盖: 5 条 | 缺口: 跨媒体色彩复制细分后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211908', '印前与色彩管理', '["印前处理"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211909', '印前色彩管理与ICC建档', '["ICC色彩管理"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK211908', 2, 2, '[920000382,920000383]'),
  ('SK211910', '屏幕软打样与数码打样作业', '["数码打样"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211909', 3, 2, '[920000382,920000383]'),
  ('SK211911', '拼大版与出血位管理', '["拼大版"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211909', 3, 2, '[920000382,920000383]'),
  ('SK211912', '激光照排与CTP制版经验', '["CTP制版经验"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211908', 2, 2, '[920000382,920000383]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211908 印前与色彩管理
-- BATCH: 行业 GB-23 印刷和记录媒介复制业 × 职能 印刷方式深化 | 2026-11-29 | 行业码: GB-23（继承自 02-技能_批次B_实体产业.sql/SK203878-203895印刷制版树、02-技能_行业_BOSS-074_制造业.sql/SK207448-207457印刷与纸包装树、SK207557-207562烟包防伪印刷（Agent G9））| 编码区间 SK211913-SK211918 | 来源: [920000382],[920000383] | 覆盖: 6 条 | 缺口: 凹印柔印高速联线后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211913', '印刷方式深化', '["印刷生产"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211914', '数字印刷与可变数据印刷', '["可变数据印刷"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK211913', 2, 2, '[920000382,920000383]'),
  ('SK211915', '生产型数码机色彩校准作业', '["数码机校准"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211914', 3, 2, '[920000382,920000383]'),
  ('SK211916', '丝网印刷与特种印刷', '["丝网印刷"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211913', 2, 2, '[920000382,920000383]'),
  ('SK211917', '网版制作与感光晒版作业', '["晒版作业"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211916', 3, 2, '[920000382,920000383]'),
  ('SK211918', '标签模切与排废作业', '["标签模切排废"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK211913', 2, 2, '[920000382,920000383]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211913 印刷方式深化
-- BATCH: 行业 GB-23 印刷和记录媒介复制业 × 职能 印后加工 | 2026-11-29 | 行业码: GB-23（继承自 02-技能_批次B_实体产业.sql/SK203878-203895印刷制版树、02-技能_行业_BOSS-074_制造业.sql/SK207448-207457印刷与纸包装树、SK207557-207562烟包防伪印刷（Agent G9））| 编码区间 SK211919-SK211923 | 来源: [920000382],[920000383] | 覆盖: 5 条 | 缺口: 局部UV与浮雕击凸后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211919', '印后加工工艺', '["装订覆膜管理"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211920', '覆膜上光与烫金模切', '["烫金模切"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211919', 2, 2, '[920000382,920000383]'),
  ('SK211921', '烫金温度压力与定位控制经验', '["烫金定位经验"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造"]', 'MINED', 'SK211920', 3, 2, '[920000382,920000383]'),
  ('SK211922', '骑马钉胶装与精装联线', '["书刊装订"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211919', 2, 2, '[920000382,920000383]'),
  ('SK211923', '折页配帖与锁线胶订作业', '["折页配帖"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211922', 3, 2, '[920000382,920000383]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211919 印后加工工艺
-- BATCH: 行业 GB-23 印刷和记录媒介复制业 × 职能 记录媒介复制 | 2026-11-29 | 行业码: GB-23（继承自 02-技能_批次B_实体产业.sql/SK203878-203895印刷制版树、02-技能_行业_BOSS-074_制造业.sql/SK207448-207457印刷与纸包装树、SK207557-207562烟包防伪印刷（Agent G9））| 编码区间 SK211924-SK211926 | 来源: [920000382],[920000383] | 覆盖: 3 条 | 缺口: 数据母版与加密复制后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211924', '记录媒介复制', '["媒介复制"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211925', '光盘复制与母盘制作', '["光盘复制"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK211924', 2, 2, '[920000382,920000383]'),
  ('SK211926', '音像制品母版质检', '["音像母版质检"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211924', 2, 2, '[920000382,920000383]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211924 记录媒介复制
-- BATCH: 行业 GB-23 印刷和记录媒介复制业 × 职能 印刷质量与环保 | 2026-11-29 | 行业码: GB-23（继承自 02-技能_批次B_实体产业.sql/SK203878-203895印刷制版树、02-技能_行业_BOSS-074_制造业.sql/SK207448-207457印刷与纸包装树、SK207557-207562烟包防伪印刷（Agent G9））| 编码区间 SK211927-SK211930 | 来源: [920000382],[920000383] | 覆盖: 4 条 | 缺口: VOCs在线监测细则后续补充
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK211927', '印刷质量与环保', '["印刷质检环保"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK211928', '印刷品色差与套准检验', '["印刷品色差检验"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211927', 2, 2, '[920000382,920000383]'),
  ('SK211929', '油墨VOC与环保认证', '["油墨VOC管控"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK211927', 2, 2, '[920000382,920000383]'),
  ('SK211930', '绿色印刷认证配合经验', '["绿色印刷认证"]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["生产/制造","质量/工艺"]', 'MINED', 'SK211927', 2, 2, '[920000382,920000383]');
COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK211927 印刷质量与环保
