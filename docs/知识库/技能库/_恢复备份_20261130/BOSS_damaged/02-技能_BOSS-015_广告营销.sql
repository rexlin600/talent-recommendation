-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-015 广告营销 技能树 | 2026-11-29 | N3 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK045001~SK060000 
-- =============================================================
-- BATCH: 行业 BOSS-015 广告营销 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK046968 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046968', '广告营销行业技能域', '[]', 'SKILL', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK046969', '效果广告投放域', '[]', 'SKILL', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046968', 2, 2, NULL),
  ('SK046970', '广告产品与技术域', '[]', 'SKILL', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA","JC-SV92SKXVD"]', 'LLM_GEN', 'SK046968', 2, 2, NULL),
  ('SK046971', '品牌与营销策划域', '[]', 'SKILL', NULL, '["JC-17ORW908SU","JC-16CJU9B7DB","JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046968', 2, 2, NULL),
  ('SK046972', '媒介与商务域', '[]', 'SKILL', NULL, '["JC-18FP635KDI","JC-184W42BQ32","JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046968', 2, 2, NULL),
  ('SK046973', '增长与推广域', '[]', 'SKILL', NULL, '["JC-13LHU9CWMF","JC-125KF625GX","JC-17TL1EI16U"]', 'LLM_GEN', 'SK046968', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK046968 广告营销行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046969 效果广告投放域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046970 广告产品与技术域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046971 品牌与营销策划域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046972 媒介与商务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046973 增长与推广域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 广告优化师（职位码: JC-1P1YGMP50）| 2026-11-29 | 编码区间 MED046974~MED046995 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 24条(新22+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046974', '投放计划制定', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046975', '出价策略', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046976', '素材测试', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'MINED', 'SK046969', 3, 2, '[980000027]'),
  ('MED046977', '账户搭建', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'MINED', 'SK046969', 3, 2, '[980000026]'),
  ('MED046978', '预算控制', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046979', '投放指标监控', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046980', '转化追踪', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('SK046981', '竞价机制认知', '[]', 'SKILL', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('TOL046982', '媒体平台操作', '[]', 'TOOL', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('SK046983', '投放文案', '[]', 'SKILL', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046984', '投放日报', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046985', '账户诊断', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-ZBLWY91BF","JC-193LBZ73KK"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046986', '成本控制', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-193LBZ73KK"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046987', '量级提升', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-193LBZ73KK"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046988', '素材迭代', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-193LBZ73KK"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046989', '定向包管理', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046990', '消耗分析', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046991', '爆量素材拆解', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046992', '转化成本优化', '["CPA优化"]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-193LBZ73KK"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046993', '智能出价应用', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046994', '多账户管理', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-1D66CTTDKA","JC-193LBZ73KK"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046995', '促销投放', '[]', 'METHOD', NULL, '["JC-1P1YGMP50","JC-193LBZ73KK","JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046974 投放计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046975 出价策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046978 预算控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046979 投放指标监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046980 转化追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046981 竞价机制认知 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046982 媒体平台操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046983 投放文案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046984 投放日报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046985 账户诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046986 成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046987 量级提升 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046988 素材迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046989 定向包管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046990 消耗分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046991 爆量素材拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046992 转化成本优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046993 智能出价应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046994 多账户管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046995 促销投放 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 海外广告优化师（职位码: JC-1D66CTTDKA）| 2026-11-29 | 编码区间 TOL046996~MED047002 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 28条(新7+复用21) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL046996', '海外媒体投放', '[]', 'TOOL', NULL, '["JC-1D66CTTDKA"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046997', '时区预算管理', '[]', 'METHOD', NULL, '["JC-1D66CTTDKA"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046998', '素材本地化', '[]', 'METHOD', NULL, '["JC-1D66CTTDKA"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED046999', '海外转化归因', '[]', 'METHOD', NULL, '["JC-1D66CTTDKA"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047000', '平台政策合规', '[]', 'METHOD', NULL, '["JC-1D66CTTDKA","JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047001', '多语言定向', '[]', 'METHOD', NULL, '["JC-1D66CTTDKA"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047002', '海外竞品投放分析', '[]', 'METHOD', NULL, '["JC-1D66CTTDKA"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL046996 海外媒体投放 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046997 时区预算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046998 素材本地化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046999 海外转化归因 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047000 平台政策合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047001 多语言定向 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047002 海外竞品投放分析 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 SEM优化师（职位码: JC-ZBLWY91BF）| 2026-11-29 | 编码区间 MED047003~MED047011 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 26条(新9+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047003', '搜索词报告', '[]', 'METHOD', NULL, '["JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047004', '否词管理', '[]', 'METHOD', NULL, '["JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047005', '匹配方式策略', '[]', 'METHOD', NULL, '["JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047006', '质量度优化', '[]', 'METHOD', NULL, '["JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047007', '搜索创意撰写', '[]', 'METHOD', NULL, '["JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047008', '品牌词保护', '[]', 'METHOD', NULL, '["JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047009', '竞价对手分析', '[]', 'METHOD', NULL, '["JC-ZBLWY91BF","JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047010', 'SEM 预算分配', '[]', 'METHOD', NULL, '["JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047011', '长尾词策略', '[]', 'METHOD', NULL, '["JC-ZBLWY91BF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047003 搜索词报告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047004 否词管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047005 匹配方式策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047006 质量度优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047007 搜索创意撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047008 品牌词保护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047009 竞价对手分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047010 SEM 预算分配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047011 长尾词策略 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 广告投放运营（职位码: JC-193LBZ73KK）| 2026-11-29 | 编码区间 TOL047012~MED047025 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 29条(新8+复用21) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL047012', '账户批量操作', '[]', 'TOOL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047013', '投放排期管理', '[]', 'METHOD', NULL, '["JC-193LBZ73KK","JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047014', '数据核对', '[]', 'METHOD', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047015', '投放复盘报告', '[]', 'METHOD', NULL, '["JC-193LBZ73KK","JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047016', '渠道组合投放', '[]', 'METHOD', NULL, '["JC-193LBZ73KK","JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047017', '效果预估', '[]', 'METHOD', NULL, '["JC-193LBZ73KK","JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047018', '消耗预警', '[]', 'METHOD', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047025', '投放SOP', '[]', 'METHOD', NULL, '["JC-193LBZ73KK","JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL047012 账户批量操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047013 投放排期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047014 数据核对 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047015 投放复盘报告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047016 渠道组合投放 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047017 效果预估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047018 消耗预警 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047025 投放SOP | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 投放策略运营（职位码: JC-168TBIVEG8）| 2026-11-29 | 编码区间 MED047019~MED047024 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 27条(新6+复用21) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047019', '投放策略制定', '[]', 'METHOD', NULL, '["JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047020', '预算分配模型', '[]', 'METHOD', NULL, '["JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047021', '人群策略', '[]', 'METHOD', NULL, '["JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047022', '素材策略库', '[]', 'METHOD', NULL, '["JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047023', '全渠道统筹', '[]', 'METHOD', NULL, '["JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047024', '大盘流量分析', '[]', 'METHOD', NULL, '["JC-168TBIVEG8"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047019 投放策略制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047020 预算分配模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047021 人群策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047022 素材策略库 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047023 全渠道统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047024 大盘流量分析 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 广告产品经理（职位码: JC-CXCAR5QQO）| 2026-11-29 | 编码区间 SK047026~MED047220 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK047026', '广告系统架构', '[]', 'SKILL', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA","JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047027', '计费模式设计', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA","JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('SK047028', '竞价广告机制', '[]', 'SKILL', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA","JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('SK047029', '广告主需求理解', '[]', 'SKILL', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA","JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047030', '广告指标体系', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA","JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047031', '频次控制', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA","JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047032', '反作弊基础', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA","JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047033', '广告合规认知', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA","JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047034', '广告PRD', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047035', '竞品产品分析', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047036', '商业化指标定义', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047037', '原型设计', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047038', '版本规划', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047039', 'API 产品设计', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO","JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047215', '程序化广告产品', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047216', '投放后验证工具', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047217', '报表工具规划', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047218', '客户需求访谈', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047219', '数据隔离方案', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047220', '素材管理平台', '[]', 'METHOD', NULL, '["JC-CXCAR5QQO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK047026 广告系统架构 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047027 计费模式设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK047028 竞价广告机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK047029 广告主需求理解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047030 广告指标体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047031 频次控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047032 反作弊基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047033 广告合规认知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047034 广告PRD | LLM_GEN 待人工补充来源
-- [REVIEW] MED047035 竞品产品分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047036 商业化指标定义 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047037 原型设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047038 版本规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047039 API 产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047215 程序化广告产品 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047216 投放后验证工具 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047217 报表工具规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047218 客户需求访谈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047219 数据隔离方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047220 素材管理平台 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 电商广告策略产品经理（职位码: JC-1E6H4IEBLA）| 2026-11-29 | 编码区间 SK047040~MED047048 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK047040', '电商广告链路', '[]', 'SKILL', NULL, '["JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047041', '商品广告排序', '[]', 'METHOD', NULL, '["JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047042', '人群标签体系', '[]', 'METHOD', NULL, '["JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047043', 'ROI 出价产品', '[]', 'METHOD', NULL, '["JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047044', '全站推广产品', '[]', 'METHOD', NULL, '["JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047045', '直播带货广告', '[]', 'METHOD', NULL, '["JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047046', '大促投放产品', '[]', 'METHOD', NULL, '["JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047047', '转化归因产品', '[]', 'METHOD', NULL, '["JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047048', '商家侧工具', '[]', 'METHOD', NULL, '["JC-1E6H4IEBLA"]', 'LLM_GEN', 'SK046970', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK047040 电商广告链路 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047041 商品广告排序 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047042 人群标签体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047043 ROI 出价产品 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047044 全站推广产品 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047045 直播带货广告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047046 大促投放产品 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047047 转化归因产品 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047048 商家侧工具 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 广告算法工程师（职位码: JC-SV92SKXVD）| 2026-11-29 | 编码区间 MED047049~MED047224 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047049', 'CTR 预估模型', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047050', 'CVR 预估', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047051', '出价算法', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047052', '广告召回策略', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('SK047053', 'ECPM 机制', '[]', 'SKILL', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047054', '校准与保量', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047055', '冷启动广告', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047056', '频控算法', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047057', '反作弊算法', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047058', '归因建模', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047059', '素材理解算法', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047221', '精排模型广告', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047222', '出价约束求解', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047223', '流量预估', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047224', '预算平滑', '[]', 'METHOD', NULL, '["JC-SV92SKXVD"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047049 CTR 预估模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047050 CVR 预估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047051 出价算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047052 广告召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK047053 ECPM 机制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047054 校准与保量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047055 冷启动广告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047056 频控算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047057 反作弊算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047058 归因建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047059 素材理解算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047221 精排模型广告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047222 出价约束求解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047223 流量预估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047224 预算平滑 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 商业化广告工程师（职位码: JC-1BEOKDDTV2）| 2026-11-29 | 编码区间 TOL047060~MED047070 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL047060', '广告服务开发', '[]', 'TOOL', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047061', '实时竞价服务', '[]', 'METHOD', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047062', '数据上报链路', '[]', 'METHOD', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047063', '高并发广告服务', '[]', 'METHOD', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047064', '缓存与索引', '[]', 'METHOD', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047065', '实验分层框架', '[]', 'METHOD', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047066', '计费准确性保障', '[]', 'METHOD', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047067', '反作弊工程', '[]', 'METHOD', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047068', '检索引擎优化', '[]', 'METHOD', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047069', '服务稳定性保障', '[]', 'METHOD', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL),
  ('MED047070', '配置平台开发', '[]', 'METHOD', NULL, '["JC-1BEOKDDTV2"]', 'LLM_GEN', 'SK046970', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL047060 广告服务开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047061 实时竞价服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047062 数据上报链路 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047063 高并发广告服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047064 缓存与索引 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047065 实验分层框架 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047066 计费准确性保障 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047067 反作弊工程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047068 检索引擎优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047069 服务稳定性保障 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047070 配置平台开发 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 全球广告创意策划（职位码: JC-17ORW908SU）| 2026-11-29 | 编码区间 MED047071~MED047226 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047071', '营销策略制定', '[]', 'METHOD', NULL, '["JC-17ORW908SU","JC-16CJU9B7DB","JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047072', '目标人群分析', '[]', 'METHOD', NULL, '["JC-17ORW908SU","JC-16CJU9B7DB","JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047073', '传播主题策划', '[]', 'METHOD', NULL, '["JC-17ORW908SU","JC-16CJU9B7DB","JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047074', '效果复盘', '[]', 'METHOD', NULL, '["JC-17ORW908SU","JC-16CJU9B7DB","JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047075', '竞品营销分析', '[]', 'METHOD', NULL, '["JC-17ORW908SU","JC-16CJU9B7DB","JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('SK047076', '品牌资产理解', '[]', 'SKILL', NULL, '["JC-17ORW908SU","JC-16CJU9B7DB","JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047077', '内容创意审核', '[]', 'METHOD', NULL, '["JC-17ORW908SU","JC-16CJU9B7DB","JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047078', '营销日历', '[]', 'METHOD', NULL, '["JC-17ORW908SU","JC-16CJU9B7DB","JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047079', '全球创意策略', '[]', 'METHOD', NULL, '["JC-17ORW908SU"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047080', '多市场创意适配', '[]', 'METHOD', NULL, '["JC-17ORW908SU"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047081', '创意简报', '[]', 'METHOD', NULL, '["JC-17ORW908SU"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047082', '视觉方向把控', '[]', 'METHOD', NULL, '["JC-17ORW908SU"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047083', '文案调性把控', '[]', 'METHOD', NULL, '["JC-17ORW908SU"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047084', '创意测试方法', '[]', 'METHOD', NULL, '["JC-17ORW908SU"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047085', '本土洞察', '[]', 'METHOD', NULL, '["JC-17ORW908SU"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047086', '创意资产库', '[]', 'METHOD', NULL, '["JC-17ORW908SU"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047087', '制作公司管理', '[]', 'METHOD', NULL, '["JC-17ORW908SU","JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047225', '创意本地合规', '[]', 'METHOD', NULL, '["JC-17ORW908SU"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047226', '素材审核流程', '[]', 'METHOD', NULL, '["JC-17ORW908SU","JC-1BLK9842P9"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047071 营销策略制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047072 目标人群分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047073 传播主题策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047074 效果复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047075 竞品营销分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK047076 品牌资产理解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047077 内容创意审核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047078 营销日历 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047079 全球创意策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047080 多市场创意适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047081 创意简报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047082 视觉方向把控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047083 文案调性把控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047084 创意测试方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047085 本土洞察 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047086 创意资产库 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047087 制作公司管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047225 创意本地合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047226 素材审核流程 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 品牌营销经理（职位码: JC-16CJU9B7DB）| 2026-11-29 | 编码区间 MED047088~MED047228 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047088', '品牌定位', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047089', '品牌活动策划', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047090', '发布会统筹', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB","JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047091', '品牌联名', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047092', '危机公关', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047093', '品牌监测', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047094', 'IP 营销', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047095', '代言人合作', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047096', '品牌预算管理', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047097', '市场调研', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB","JC-1CRBTSMTK1","JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047227', '品牌代言人评估', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047228', '媒介组合优化', '[]', 'METHOD', NULL, '["JC-16CJU9B7DB","JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047088 品牌定位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047089 品牌活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047090 发布会统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047091 品牌联名 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047092 危机公关 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047093 品牌监测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047094 IP 营销 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047095 代言人合作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047096 品牌预算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047097 市场调研 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047227 品牌代言人评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047228 媒介组合优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 市场推广经理（职位码: JC-1CRBTSMTK1）| 2026-11-29 | 编码区间 MED047098~MED047230 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 21条(新11+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047098', '推广计划制定', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047099', '渠道推广', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047100', '线下活动执行', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047101', '异业联合推广', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047102', '推广物料管理', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1","JC-17TL1EI16U"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047103', '区域推广策略', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047104', '预算执行跟踪', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1","JC-1DRG8MMOTM"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047105', '推广效果评估', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1","JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047106', '渠道激励', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047229', '区域市场推广', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047230', '促销活动推广', '[]', 'METHOD', NULL, '["JC-1CRBTSMTK1","JC-1BLK9842P9"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047098 推广计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047099 渠道推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047100 线下活动执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047101 异业联合推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047102 推广物料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047103 区域推广策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047104 预算执行跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047105 推广效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047106 渠道激励 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047229 区域市场推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047230 促销活动推广 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 营销策划专员（职位码: JC-1DRG8MMOTM）| 2026-11-29 | 编码区间 MED047107~MED047232 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047107', '策划案撰写', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047108', '活动创意', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM","JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047109', '传播节奏规划', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047110', 'KOL 投放策划', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047111', '社交传播策划', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047112', '跨界合作策划', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047113', '话题营销', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047114', '内容营销策划', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047115', '结案报告', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM","JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047231', '客户案例策划', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047232', '行业白皮书策划', '[]', 'METHOD', NULL, '["JC-1DRG8MMOTM"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047107 策划案撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047108 活动创意 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047109 传播节奏规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047110 KOL 投放策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047111 社交传播策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047112 跨界合作策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047113 话题营销 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047114 内容营销策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047115 结案报告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047231 客户案例策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047232 行业白皮书策划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 营销顾问（职位码: JC-11PQ9GS6IO）| 2026-11-29 | 编码区间 MED047116~MED047254 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047116', '营销诊断', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047117', '增长建议输出', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047118', '客户经营分析', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047119', '行业解决方案', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047120', '竞对打法分析', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047121', '营销指标诊断', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047122', '渠道组合建议', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047123', '预算效率建议', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047124', '定制化服务方案', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047233', '顾问式销售', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047234', '行业报告解读', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047252', '营销代运营诊断', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047253', '行业活动推荐', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047254', '代运营模式设计', '[]', 'METHOD', NULL, '["JC-11PQ9GS6IO"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047116 营销诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047117 增长建议输出 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047118 客户经营分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047119 行业解决方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047120 竞对打法分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047121 营销指标诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047122 渠道组合建议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047123 预算效率建议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047124 定制化服务方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047233 顾问式销售 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047234 行业报告解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047252 营销代运营诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047253 行业活动推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047254 代运营模式设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 活动策划（职位码: JC-1BLK9842P9）| 2026-11-29 | 编码区间 MED047125~MED047236 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 23条(新12+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047125', '线下活动策划', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047126', '活动方案撰写', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047127', '活动供应商管理', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047128', '物料设计对接', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047129', '现场执行统筹', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047130', '活动预算控制', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047131', '嘉宾邀请', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047132', '活动传播规划', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047133', '效果转化追踪', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047134', '活动应急预案', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046971', 3, 2, NULL),
  ('MED047235', '舞美执行', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047236', '活动安全预案', '[]', 'METHOD', NULL, '["JC-1BLK9842P9"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047125 线下活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047126 活动方案撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047127 活动供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047128 物料设计对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047129 现场执行统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047130 活动预算控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047131 嘉宾邀请 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047132 活动传播规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047133 效果转化追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047134 活动应急预案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047235 舞美执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047236 活动安全预案 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 媒介运营专员（职位码: JC-18FP635KDI）| 2026-11-29 | 编码区间 MED047135~MED047240 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047135', '媒体资源盘点', '[]', 'METHOD', NULL, '["JC-18FP635KDI","JC-184W42BQ32","JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047136', '刊例与价格', '[]', 'METHOD', NULL, '["JC-18FP635KDI","JC-184W42BQ32","JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047137', '媒介方案制定', '[]', 'METHOD', NULL, '["JC-18FP635KDI","JC-184W42BQ32","JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047138', '排期管理', '[]', 'METHOD', NULL, '["JC-18FP635KDI","JC-184W42BQ32","JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047139', '媒介效果评估', '[]', 'METHOD', NULL, '["JC-18FP635KDI","JC-184W42BQ32","JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047141', '媒介执行', '[]', 'METHOD', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047142', '素材送审', '[]', 'METHOD', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047143', '数据回收', '[]', 'METHOD', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047144', '发布监测', '[]', 'METHOD', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047145', '补量协调', '[]', 'METHOD', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047146', '样刊收集', '[]', 'METHOD', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047147', '临时加刊', '[]', 'METHOD', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('TOL047237', '媒介排期工具', '[]', 'TOOL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047238', '送审规范', '[]', 'METHOD', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047239', '数据回收模板', '[]', 'METHOD', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047240', '补刊协议', '[]', 'METHOD', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047135 媒体资源盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047136 刊例与价格 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047137 媒介方案制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047138 排期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047139 媒介效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047141 媒介执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047142 素材送审 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047143 数据回收 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047144 发布监测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047145 补量协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047146 样刊收集 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047147 临时加刊 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL047237 媒介排期工具 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047238 送审规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047239 数据回收模板 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047240 补刊协议 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 品牌媒介经理（职位码: JC-184W42BQ32）| 2026-11-29 | 编码区间 MED047148~MED047257 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047148', '媒介策略', '[]', 'METHOD', NULL, '["JC-184W42BQ32","JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047149', '年度框架谈判', '[]', 'METHOD', NULL, '["JC-184W42BQ32","JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047150', '大事件媒介投放', '[]', 'METHOD', NULL, '["JC-184W42BQ32","JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047151', 'KOL 媒介采买', '[]', 'METHOD', NULL, '["JC-184W42BQ32"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047152', '代理公司管理', '[]', 'METHOD', NULL, '["JC-184W42BQ32","JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047153', '传统媒介投放', '[]', 'METHOD', NULL, '["JC-184W42BQ32"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047241', '媒介预算管理', '[]', 'METHOD', NULL, '["JC-184W42BQ32"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047242', '品牌安全', '[]', 'METHOD', NULL, '["JC-184W42BQ32"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047243', '高管媒介汇报', '[]', 'METHOD', NULL, '["JC-184W42BQ32"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047255', '媒体采购比价', '[]', 'METHOD', NULL, '["JC-184W42BQ32"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047256', '年度媒介协议', '[]', 'METHOD', NULL, '["JC-184W42BQ32"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047257', '媒介危机处理', '[]', 'METHOD', NULL, '["JC-184W42BQ32"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047148 媒介策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047149 年度框架谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047150 大事件媒介投放 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047151 KOL 媒介采买 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047152 代理公司管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047153 传统媒介投放 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047241 媒介预算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047242 品牌安全 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047243 高管媒介汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047255 媒体采购比价 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047256 年度媒介协议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047257 媒介危机处理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 广告商务经理（职位码: JC-12Y6IPMEOQ）| 2026-11-29 | 编码区间 MED047154~MED047260 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047154', '提案支持', '[]', 'METHOD', NULL, '["JC-12Y6IPMEOQ","JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047155', '返点政策管理', '[]', 'METHOD', NULL, '["JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047156', '账期管理', '[]', 'METHOD', NULL, '["JC-12Y6IPMEOQ","JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047157', '客户维护', '[]', 'METHOD', NULL, '["JC-12Y6IPMEOQ","JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047158', '业绩指标管理', '[]', 'METHOD', NULL, '["JC-12Y6IPMEOQ","JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047159', '行业客户拓展', '[]', 'METHOD', NULL, '["JC-12Y6IPMEOQ","JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047258', '行业客户档案', '[]', 'METHOD', NULL, '["JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047259', '商务合同评审', '[]', 'METHOD', NULL, '["JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047260', '客户续约管理', '[]', 'METHOD', NULL, '["JC-12Y6IPMEOQ"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047154 提案支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047155 返点政策管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047156 账期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047157 客户维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047158 业绩指标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047159 行业客户拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047258 行业客户档案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047259 商务合同评审 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047260 客户续约管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 媒介营销经理（职位码: JC-1ESDEORN4H）| 2026-11-29 | 编码区间 MED047140~MED047166 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 28条(新8+复用20) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047140', '合同执行', '[]', 'METHOD', NULL, '["JC-1ESDEORN4H","JC-2MXRDZG2P6","JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047160', '整合媒介规划', '[]', 'METHOD', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047161', '跨屏投放', '[]', 'METHOD', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047162', '媒介归因', '[]', 'METHOD', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047163', '预算统筹', '[]', 'METHOD', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047164', '高层提案', '[]', 'METHOD', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047165', '行业峰会合作', '[]', 'METHOD', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047166', '供应商比稿', '[]', 'METHOD', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK046972', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047140 合同执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047160 整合媒介规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047161 跨屏投放 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047162 媒介归因 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047163 预算统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047164 高层提案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047165 行业峰会合作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047166 供应商比稿 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 广告行业销售经理（职位码: JC-2MXRDZG2P6）| 2026-11-29 | 编码区间 MED047167~MED047174 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 26条(新8+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047167', '行业解决方案销售', '[]', 'METHOD', NULL, '["JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047168', '团队业绩管理', '[]', 'METHOD', NULL, '["JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047169', '大客户销售', '[]', 'METHOD', NULL, '["JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047170', '销售线索管理', '[]', 'METHOD', NULL, '["JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047171', '销售预测', '[]', 'METHOD', NULL, '["JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047172', '渠道合作销售', '[]', 'METHOD', NULL, '["JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047173', '回款管理', '[]', 'METHOD', NULL, '["JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL),
  ('MED047174', '团队激励机制', '[]', 'METHOD', NULL, '["JC-2MXRDZG2P6"]', 'LLM_GEN', 'SK046972', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047167 行业解决方案销售 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047168 团队业绩管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047169 大客户销售 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047170 销售线索管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047171 销售预测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047172 渠道合作销售 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047173 回款管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047174 团队激励机制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 产品增长运营（职位码: JC-13LHU9CWMF）| 2026-11-29 | 编码区间 MED047175~MED047245 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047175', '增长渠道运营', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF","JC-125KF625GX","JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047176', '用户拉新执行', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF","JC-125KF625GX","JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047177', '活动运营执行', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF","JC-125KF625GX","JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047178', '数据监控日报', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF","JC-125KF625GX","JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047179', '渠道成本核算', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF","JC-125KF625GX","JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047180', '跨渠道联动', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF","JC-125KF625GX","JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047181', '产品埋点分析', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047182', '留存策略', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047183', '召回触达', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047184', '邀请裂变', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047185', '付费增长', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047186', '用户激励设计', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047187', '功能采用率提升', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047244', '增长渠道测试', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047245', '渠道效果对比', '[]', 'METHOD', NULL, '["JC-13LHU9CWMF"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047175 增长渠道运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047176 用户拉新执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047177 活动运营执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047178 数据监控日报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047179 渠道成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047180 跨渠道联动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047181 产品埋点分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047182 留存策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047183 召回触达 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047184 邀请裂变 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047185 付费增长 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047186 用户激励设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047187 功能采用率提升 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047244 增长渠道测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047245 渠道效果对比 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 电商推广经理（职位码: JC-125KF625GX）| 2026-11-29 | 编码区间 MED047188~MED047247 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047188', '电商大促推广', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047189', '平台活动报名', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047190', '直播带货推广', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047191', '达人分销', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047192', '站内外联动', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047193', '促销机制设计', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047194', '店铺自播推广', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047195', '类目推广策略', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047196', '会员复购推广', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047197', '品效协同', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047246', '大促复盘', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047247', '直播流量投放', '[]', 'METHOD', NULL, '["JC-125KF625GX"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047188 电商大促推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047189 平台活动报名 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047190 直播带货推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047191 达人分销 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047192 站内外联动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047193 促销机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047194 店铺自播推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047195 类目推广策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047196 会员复购推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047197 品效协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047246 大促复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047247 直播流量投放 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 产品推广专员（职位码: JC-17TL1EI16U）| 2026-11-29 | 编码区间 MED047198~MED047249 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047198', '产品卖点提炼', '[]', 'METHOD', NULL, '["JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047199', '上线传播执行', '[]', 'METHOD', NULL, '["JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047200', '用户社群推广', '[]', 'METHOD', NULL, '["JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047201', 'KOC 投放', '[]', 'METHOD', NULL, '["JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047202', '问答平台推广', '[]', 'METHOD', NULL, '["JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047203', '论坛社区推广', '[]', 'METHOD', NULL, '["JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047204', '效果数据整理', '[]', 'METHOD', NULL, '["JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047205', '反馈收集', '[]', 'METHOD', NULL, '["JC-17TL1EI16U"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047248', '内容日历执行', '[]', 'METHOD', NULL, '["JC-17TL1EI16U"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047249', '推广KPI跟踪', '[]', 'METHOD', NULL, '["JC-17TL1EI16U"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047198 产品卖点提炼 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047199 上线传播执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047200 用户社群推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047201 KOC 投放 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047202 问答平台推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047203 论坛社区推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047204 效果数据整理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047205 反馈收集 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047248 内容日历执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047249 推广KPI跟踪 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-015 广告营销 × 职位 市场推广专员（职位码: JC-12WOM5ULOC）| 2026-11-29 | 编码区间 MED047206~MED047251 | 来源清单 [980000026] Google Ads 帮助 | Google | https://support.google.com/google-ads [980000027] Meta Business 帮助中心 | Meta | https://www.facebook.com/business/help | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047206', '物料投放执行', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047207', '地推执行', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047208', '校园推广', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047209', '社区推广', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047210', '活动拍照记录', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047211', '推广数据汇总', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047212', '商户合作洽谈', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047213', '促销现场支持', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047214', '线上线下联动', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046973', 3, 2, NULL),
  ('MED047250', '地推物料', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046969', 3, 2, NULL),
  ('MED047251', '商户反馈收集', '[]', 'METHOD', NULL, '["JC-12WOM5ULOC"]', 'LLM_GEN', 'SK046969', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047206 物料投放执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047207 地推执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047208 校园推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047209 社区推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047210 活动拍照记录 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047211 推广数据汇总 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047212 商户合作洽谈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047213 促销现场支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047214 线上线下联动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047250 地推物料 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047251 商户反馈收集 | LLM_GEN 待人工补充来源

-- 来源登记: [998000015] BOSS直聘广告营销行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-015 广告营销 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210202~EXP210225 | 新增 24 条 | 来源清单 [998000015] | 覆盖: 24 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210202', '营销咨询与方案售卖经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖营销咨询与方案售卖核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-11PQ9GS6IO"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210203', '电商推广与ROI优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖电商推广与ROI优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-125KF625GX"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210204', '教育市场推广与地推转化经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖教育市场推广与地推转化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12WOM5ULOC"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210205', '广告商务与代理渠道拓展经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖广告商务与代理渠道拓展核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12Y6IPMEOQ"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210206', '产品增长运营与AB实验经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖产品增长运营与AB实验核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-13LHU9CWMF"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210207', '信息流投放策略优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖信息流投放策略优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-168TBIVEG8"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210208', '品牌整合营销传播经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖品牌整合营销传播核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-16CJU9B7DB"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210209', '海外广告创意策划经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖海外广告创意策划核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-17ORW908SU"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210210', '产品推广与市场教育经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖产品推广与市场教育核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-17TL1EI16U"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210211', '品牌媒介采买与投放管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖品牌媒介采买与投放管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-184W42BQ32"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210212', '媒介运营与资源置换经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖媒介运营与资源置换核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-18FP635KDI"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210213', '广告投放与账户优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖广告投放与账户优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-193LBZ73KK"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210214', '广告系统后端开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖广告系统后端开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1BEOKDDTV2"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210215', '终端活动策划与执行经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖终端活动策划与执行核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1BLK9842P9"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210216', '市场推广与渠道开拓经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖市场推广与渠道开拓核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1CRBTSMTK1"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210217', '海外广告投放优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖海外广告投放优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1D66CTTDKA"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210218', '营销策划与Campaign执行经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖营销策划与Campaign执行核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1DRG8MMOTM"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210219', '电商广告策略产品经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖电商广告策略产品核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1E6H4IEBLA"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210220', '媒介营销与KOL合作经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖媒介营销与KOL合作核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1ESDEORN4H"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210221', '广告投放数据分析经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖广告投放数据分析核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1P1YGMP50"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210222', '游戏行业广告销售经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖游戏行业广告销售核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2MXRDZG2P6"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210223', '广告产品需求与迭代经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖广告产品需求与迭代核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-CXCAR5QQO"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210224', '广告算法优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖广告算法优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-SV92SKXVD"]', 'MINED', NULL, 1, 2, '[998000015]'),
  ('EXP210225', 'SEM搜索投放优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于广告营销行业相关职位","evidence_criteria":["简历任职记录覆盖SEM搜索投放优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-ZBLWY91BF"]', 'MINED', NULL, 1, 2, '[998000015]');
COMMIT;
-- [REVIEW] EXP210202 营销咨询与方案售卖经验 待人工复核
-- [REVIEW] EXP210203 电商推广与ROI优化经验 待人工复核
-- [REVIEW] EXP210204 教育市场推广与地推转化经验 待人工复核
-- [REVIEW] EXP210205 广告商务与代理渠道拓展经验 待人工复核
-- [REVIEW] EXP210206 产品增长运营与AB实验经验 待人工复核
-- [REVIEW] EXP210207 信息流投放策略优化经验 待人工复核
-- [REVIEW] EXP210208 品牌整合营销传播经验 待人工复核
-- [REVIEW] EXP210209 海外广告创意策划经验 待人工复核
-- [REVIEW] EXP210210 产品推广与市场教育经验 待人工复核
-- [REVIEW] EXP210211 品牌媒介采买与投放管理经验 待人工复核
-- [REVIEW] EXP210212 媒介运营与资源置换经验 待人工复核
-- [REVIEW] EXP210213 广告投放与账户优化经验 待人工复核
-- [REVIEW] EXP210214 广告系统后端开发经验 待人工复核
-- [REVIEW] EXP210215 终端活动策划与执行经验 待人工复核
-- [REVIEW] EXP210216 市场推广与渠道开拓经验 待人工复核
-- [REVIEW] EXP210217 海外广告投放优化经验 待人工复核
-- [REVIEW] EXP210218 营销策划与Campaign执行经验 待人工复核
-- [REVIEW] EXP210219 电商广告策略产品经验 待人工复核
-- [REVIEW] EXP210220 媒介营销与KOL合作经验 待人工复核
-- [REVIEW] EXP210221 广告投放数据分析经验 待人工复核
-- [REVIEW] EXP210222 游戏行业广告销售经验 待人工复核
-- [REVIEW] EXP210223 广告产品需求与迭代经验 待人工复核
-- [REVIEW] EXP210224 广告算法优化经验 待人工复核
-- [REVIEW] EXP210225 SEM搜索投放优化经验 待人工复核
