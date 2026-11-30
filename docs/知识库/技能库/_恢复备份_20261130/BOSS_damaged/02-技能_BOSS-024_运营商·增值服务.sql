-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-024 运营商·增值服务 技能树 | 2026-11-29 | N5 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+
-- =============================================================
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK091405~SK091409 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091405', '运营商·增值服务行业技能域', '["电信运营行业","通信服务行业"]', 'SKILL', NULL, '["JC-1A3Y0P720W","JC-IFLILBUOL","JC-1L9AESL1Y4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK091406', '网络优化与运维技能域', '[]', 'SKILL', NULL, '["JC-1A3Y0P720W","JC-IFLILBUOL","JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091405', 2, 2, NULL),
  ('SK091407', '电信服务与语音技能域', '[]', 'SKILL', NULL, '["JC-3QRLTEBWO","JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091405', 2, 2, NULL),
  ('SK091408', '增值业务与产品技能域', '[]', 'SKILL', NULL, '["JC-KMV0ZVGUY","JC-506OB9RKB","JC-74V1S89D9"]', 'LLM_GEN', 'SK091405', 2, 2, NULL),
  ('SK091409', '客户与销售技能域', '[]', 'SKILL', NULL, '["JC-1I9FSI80K3","JC-1RYX171NGT","JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091405', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK091405 运营商·增值服务行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091406 网络优化与运维技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091407 电信服务与语音技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091408 增值业务与产品技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091409 客户与销售技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 前台中级网优工程师（职位码: JC-1A3Y0P720W）| 2026-11-29 | 编码区间 SK091410~EXP091424 | 来源清单 | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091410', '网优基础执行', '["网优执行"]', 'SKILL', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091406', 3, 2, NULL),
  ('MED091411', '参数核对与统计', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091412', '路测执行与记录', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091413', '基站状态巡检', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091414', 'KPI 数据统计', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091415', '天馈巡检配合', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091416', '单站验证', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091417', '邻区核查', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091418', 'CQT/DT测试', '["拨测与拉网"]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091419', '拉网测试', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091420', '网优报表制作', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091421', '室分巡检', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091422', '新站入网验证', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('MED091423', '网优规范学习', '[]', 'METHOD', NULL, '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091410', 4, 2, NULL),
  ('EXP091424', '网优执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与网优一线工作 1 年以上"}', '["JC-1A3Y0P720W"]', 'LLM_GEN', 'SK091406', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091410 网优基础执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091411 参数核对与统计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091412 路测执行与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091413 基站状态巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091414 KPI 数据统计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091415 天馈巡检配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091416 单站验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091417 邻区核查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091418 CQT/DT测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091419 拉网测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091420 网优报表制作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091421 室分巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091422 新站入网验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091423 网优规范学习 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091424 网优执行经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 网络优化高级工程师（职位码: JC-IFLILBUOL）| 2026-11-29 | 编码区间 SK091425~EXP091438 | 来源清单 | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091425', '网优专项治理', '["专项网优"]', 'SKILL', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091406', 3, 2, NULL),
  ('MED091426', '专项问题攻关', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091427', '网络结构优化', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091428', '容量与扩容评估', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091429', '参数策略制定', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091430', '新特性验证', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091431', '网优方案输出', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091432', '跨专业协同优化', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091433', '专网优化', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091434', '网优数据分析', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091435', '优化效果评估', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091436', '网优带教', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('MED091437', '多运营商协同', '[]', 'METHOD', NULL, '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091425', 4, 2, NULL),
  ('EXP091438', '高级网优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上网优专项"}', '["JC-IFLILBUOL"]', 'LLM_GEN', 'SK091406', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091425 网优专项治理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091426 专项问题攻关 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091427 网络结构优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091428 容量与扩容评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091429 参数策略制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091430 新特性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091431 网优方案输出 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091432 跨专业协同优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091433 专网优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091434 网优数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091435 优化效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091436 网优带教 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091437 多运营商协同 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091438 高级网优经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 电信工程师（职位码: JC-1L9AESL1Y4）| 2026-11-29 | 编码区间 SK091439~EXP091455 | 来源清单 | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091439', '电信网络工程', '["电信网工程"]', 'SKILL', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091406', 3, 2, NULL),
  ('SK091440', '程控交换基础', '[]', 'SKILL', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('SK091441', '七号信令基础', '["信令协议"]', 'SKILL', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('SK091442', 'IMS 核心网基础', '[]', 'SKILL', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('MED091443', '语音业务开通', '[]', 'METHOD', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('MED091444', '数据业务配置', '[]', 'METHOD', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('SK091445', '接入网工程', '[]', 'SKILL', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('MED091446', '传输接入配合', '[]', 'METHOD', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('MED091447', '计费系统对接', '[]', 'METHOD', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('MED091448', '网元配置管理', '[]', 'METHOD', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('MED091449', '电信故障处理', '[]', 'METHOD', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('MED091450', '电信工程验收', '[]', 'METHOD', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('MED091451', '运行质量分析', '[]', 'METHOD', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('TOL091452', '运营商支撑系统操作', '["BSS/OSS操作"]', 'TOOL', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('MED091453', '割接方案编写', '[]', 'METHOD', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('MED091454', '网络规划配合', '[]', 'METHOD', NULL, '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091439', 4, 2, NULL),
  ('EXP091455', '电信工程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与 3 个以上电信网工程项目"}', '["JC-1L9AESL1Y4"]', 'LLM_GEN', 'SK091406', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091439 电信网络工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091440 程控交换基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091441 七号信令基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091442 IMS 核心网基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091443 语音业务开通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091444 数据业务配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091445 接入网工程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091446 传输接入配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091447 计费系统对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091448 网元配置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091449 电信故障处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091450 电信工程验收 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091451 运行质量分析 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL091452 运营商支撑系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091453 割接方案编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091454 网络规划配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091455 电信工程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 网络运营专员（职位码: JC-9762KS8OM）| 2026-11-29 | 编码区间 SK091456~EXP091472 | 来源清单 | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091456', '网络运营支持', '["网络运营"]', 'SKILL', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091406', 3, 2, NULL),
  ('MED091457', '网络指标监控', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091458', '告警工单流转', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091459', '数据报表制作', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091460', '运营例会支撑', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091461', '用户数据统计', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091462', '网络资源台账', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091463', '割接窗口协调', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091464', '厂商技术对接', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091465', '运营流程优化', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091466', 'KPI 考核支撑', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091467', '客户服务指标跟踪', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091468', '网络知识库维护', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091469', '运营数据可视化', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091456', 4, 2, NULL),
  ('MED091470', '运营制度梳理', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091406', 3, 2, NULL),
  ('MED091471', '值班与交接管理', '[]', 'METHOD', NULL, '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091406', 3, 2, NULL),
  ('EXP091472', '网络运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"从事网络运营支撑 1 年以上"}', '["JC-9762KS8OM"]', 'LLM_GEN', 'SK091406', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091456 网络运营支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091457 网络指标监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091458 告警工单流转 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091459 数据报表制作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091460 运营例会支撑 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091461 用户数据统计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091462 网络资源台账 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091463 割接窗口协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091464 厂商技术对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091465 运营流程优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091466 KPI 考核支撑 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091467 客户服务指标跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091468 网络知识库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091469 运营数据可视化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091470 运营制度梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091471 值班与交接管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091472 网络运营经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 机房工程师（职位码: JC-13QSPVOJQ1）| 2026-11-29 | 编码区间 SK091473~EXP091490 | 来源清单 | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091473', '通信机房维护', '["机房动力维护"]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091406', 3, 2, NULL),
  ('SK091474', '通信电源维护', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091475', '蓄电池维护', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091476', '机房空调维护', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('TOL091477', '动环监控操作', '[]', 'TOOL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091478', '油机发电管理', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091479', '接地与防雷检查', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091480', '消防设施检查', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091481', '机房巡检执行', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091482', '机房走线管理', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091483', '设备上下电操作', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091484', '机房容量评估', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091485', '维保商协调', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091486', '应急供电演练', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091487', '割接操作配合', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091488', '能耗统计与优化', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('MED091489', '工单响应处理', '[]', 'METHOD', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091473', 4, 2, NULL),
  ('EXP091490', '机房管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立值守通信机房 1 年以上"}', '["JC-13QSPVOJQ1"]', 'LLM_GEN', 'SK091406', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091473 通信机房维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091474 通信电源维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091475 蓄电池维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091476 机房空调维护 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL091477 动环监控操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091478 油机发电管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091479 接地与防雷检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091480 消防设施检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091481 机房巡检执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091482 机房走线管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091483 设备上下电操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091484 机房容量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091485 维保商协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091486 应急供电演练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091487 割接操作配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091488 能耗统计与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091489 工单响应处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091490 机房管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 代维-电气技术员（职位码: JC-1W28CK50W6）| 2026-11-29 | 编码区间 SK091491~EXP091509 | 来源清单 | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091491', '代维电力维护', '["基站代维"]', 'SKILL', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091406', 3, 2, NULL),
  ('MED091492', '低压配电操作', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091493', '发电机组操作', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091494', '基站空调维护', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091495', '基站电源巡检', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091496', '蓄电池充放电测试', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091497', '接地电阻测量', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091498', '基站代维巡检', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091499', '故障上报与跟进', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091500', '电工作业安全', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('TOL091501', '电工仪表使用', '[]', 'TOOL', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091502', '油料与备件管理', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091503', '代维记录填写', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091504', '太阳能供电维护', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091505', '移动油机调度', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091506', '天馈配合巡检', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091507', '基站环境整治', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('MED091508', '电力事故应急', '[]', 'METHOD', NULL, '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091491', 4, 2, NULL),
  ('EXP091509', '代维经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"基站代维驻点 1 年以上"}', '["JC-1W28CK50W6"]', 'LLM_GEN', 'SK091406', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091491 代维电力维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091492 低压配电操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091493 发电机组操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091494 基站空调维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091495 基站电源巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091496 蓄电池充放电测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091497 接地电阻测量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091498 基站代维巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091499 故障上报与跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091500 电工作业安全 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL091501 电工仪表使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091502 油料与备件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091503 代维记录填写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091504 太阳能供电维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091505 移动油机调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091506 天馈配合巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091507 基站环境整治 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091508 电力事故应急 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091509 代维经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 机房运维工程师（职位码: JC-2HGT8WRX5S）| 2026-11-29 | 编码区间 SK091510~EXP091527 | 来源清单 | 覆盖: 22条(新18+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091510', 'IDC 机房运维', '["数据中心运维"]', 'SKILL', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091406', 3, 2, NULL),
  ('MED091511', '设备上下架管理', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091512', 'IDC 布线管理', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091513', 'IDC 动环监控', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091514', '精密空调维护', '["制冷与气流组织"]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091515', '机柜容量管理', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091516', 'IDC 变更管理', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091517', 'IDC 值班巡检', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091518', 'IDC 应急预案', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091519', '租户服务响应', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091520', 'IDC 资产管理', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091521', '能耗与 PUE 优化', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091522', '机房安全管理', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091523', '消防与气体灭火检查', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091524', '网络布线规范执行', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091525', '备件与耗材管理', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('MED091526', '机房交付验收', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091510', 4, 2, NULL),
  ('EXP091527', 'IDC 运维经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"数据中心运维 1 年以上"}', '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK091406', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091510 IDC 机房运维 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091511 设备上下架管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091512 IDC 布线管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091513 IDC 动环监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091514 精密空调维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091515 机柜容量管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091516 IDC 变更管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091517 IDC 值班巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091518 IDC 应急预案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091519 租户服务响应 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091520 IDC 资产管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091521 能耗与 PUE 优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091522 机房安全管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091523 消防与气体灭火检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091524 网络布线规范执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091525 备件与耗材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091526 机房交付验收 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091527 IDC 运维经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 国际语音工程师（职位码: JC-3QRLTEBWO）| 2026-11-29 | 编码区间 SK091528~SK091547 | 来源清单 [991000035] ITU-T 建议书 | 国际电信联盟 | https://www.itu.int/rec/T-REC [991000056] GSMA 行业规范 | GSMA | https://www.gsma.com/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091528', '国际语音业务', '["国际语音运营"]', 'SKILL', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091407', 3, 2, NULL),
  ('SK091529', 'VoIP 网络基础', '[]', 'SKILL', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('SK091530', 'SIP 协议应用', '[]', 'SKILL', NULL, '["JC-3QRLTEBWO"]', 'MINED', 'SK091528', 4, 2, '[991000035]'),
  ('MED091531', '语音路由配置', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091532', '拨测管理', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091533', '语音质量分析', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091534', '语音质量问题处理', '["回声抖动处理"]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091535', '话务统计分析', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091536', '国际运营商协调', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'MINED', 'SK091528', 4, 2, '[991000056]'),
  ('MED091537', '语音合规审查', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091538', '话费核对', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091539', '语音平台运维', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091540', '中继网关配置', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091541', '编码与转码管理', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091542', '号码资源管理', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091543', '语音工单闭环', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091544', '应急话务调度', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('MED091545', '语音安全防护', '[]', 'METHOD', NULL, '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091528', 4, 2, NULL),
  ('EXP091546', '国际语音经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营国际语音业务 1 年以上"}', '["JC-3QRLTEBWO"]', 'LLM_GEN', 'SK091407', 3, 2, NULL),
  ('SK091547', '呼叫中心运营', '["客服中心运营"]', 'SKILL', NULL, '["JC-3QRLTEBWO","JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091407', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091528 国际语音业务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091529 VoIP 网络基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091531 语音路由配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091532 拨测管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091533 语音质量分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091534 语音质量问题处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091535 话务统计分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091537 语音合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091538 话费核对 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091539 语音平台运维 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091540 中继网关配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091541 编码与转码管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091542 号码资源管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091543 语音工单闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091544 应急话务调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091545 语音安全防护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091546 国际语音经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091547 呼叫中心运营 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 呼叫中心专员（职位码: JC-2HEOTB8SZ7）| 2026-11-29 | 编码区间 MED091548~EXP091563 | 来源清单 | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED091548', '来电应答规范', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091549', '工单录入与流转', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091550', '业务咨询解答', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091551', '投诉处理安抚', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091552', '回访与满意度调查', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091553', '话术规范执行', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091554', '话务量应对', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091555', '质检合规', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091556', '疑难升级处理', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091557', '知识库使用与反馈', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091558', '在线渠道服务', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091559', '情绪管理与减压', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091560', '营销外呼配合', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091561', '业务培训参与', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('MED091562', '应急话务支援', '[]', 'METHOD', NULL, '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091547', 4, 2, NULL),
  ('EXP091563', '呼叫中心经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"客服一线工作 1 年以上且质检达标"}', '["JC-2HEOTB8SZ7"]', 'LLM_GEN', 'SK091407', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED091548 来电应答规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091549 工单录入与流转 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091550 业务咨询解答 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091551 投诉处理安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091552 回访与满意度调查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091553 话术规范执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091554 话务量应对 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091555 质检合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091556 疑难升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091557 知识库使用与反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091558 在线渠道服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091559 情绪管理与减压 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091560 营销外呼配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091561 业务培训参与 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091562 应急话务支援 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091563 呼叫中心经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 增值服务管理岗（职位码: JC-KMV0ZVGUY）| 2026-11-29 | 编码区间 SK091564~EXP091581 | 来源清单 | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091564', '增值服务管理', '["VAS管理"]', 'SKILL', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091408', 3, 2, NULL),
  ('MED091565', '增值业务策划', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091566', '短信增值业务管理', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091567', '内容业务合作', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091568', '增值计费核对', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091569', '渠道推广管理', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091570', '用户订购管理', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091571', '退订流程管理', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091572', '电信业务合规', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091573', '业务数据分析', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091574', '合作伙伴考核', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091575', '业务上线管理', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091576', '业务结算管理', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091577', '权益与积分体系', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091578', '融合业务管理', '["家宽与融合"]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091579', '政企增值方案', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('MED091580', '版本与灰度发布', '[]', 'METHOD', NULL, '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091564', 4, 2, NULL),
  ('EXP091581', '增值服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理过 2 个以上增值业务线"}', '["JC-KMV0ZVGUY"]', 'LLM_GEN', 'SK091408', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091564 增值服务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091565 增值业务策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091566 短信增值业务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091567 内容业务合作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091568 增值计费核对 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091569 渠道推广管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091570 用户订购管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091571 退订流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091572 电信业务合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091573 业务数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091574 合作伙伴考核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091575 业务上线管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091576 业务结算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091577 权益与积分体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091578 融合业务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091579 政企增值方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091580 版本与灰度发布 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091581 增值服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 AI增值服务产品生态合作助理（职位码: JC-506OB9RKB）| 2026-11-29 | 编码区间 SK091582~EXP091600 | 来源清单 | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091582', '生态合作管理', '["AI生态合作"]', 'SKILL', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091408', 3, 2, NULL),
  ('MED091583', '伙伴引入评估', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091584', '能力开放管理', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091585', 'API 对接管理', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091586', '联合方案设计', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091587', '生态活动组织', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091588', '合作数据分析', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091589', '商务条款协作', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091590', '生态文档维护', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091591', '伙伴赋能培训', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091592', '竞品生态跟踪', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091593', '伙伴需求收集', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091594', '会议与纪要管理', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091595', '开发者社区运营', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091596', '样例与沙箱支持', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091597', '结算与激励跟进', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091598', '品牌与宣传配合', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('MED091599', '保密与协议管理', '[]', 'METHOD', NULL, '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091582', 4, 2, NULL),
  ('EXP091600', '生态合作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"引入并落地 5 家以上合作伙伴"}', '["JC-506OB9RKB"]', 'LLM_GEN', 'SK091408', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091582 生态合作管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091583 伙伴引入评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091584 能力开放管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091585 API 对接管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091586 联合方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091587 生态活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091588 合作数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091589 商务条款协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091590 生态文档维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091591 伙伴赋能培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091592 竞品生态跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091593 伙伴需求收集 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091594 会议与纪要管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091595 开发者社区运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091596 样例与沙箱支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091597 结算与激励跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091598 品牌与宣传配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091599 保密与协议管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091600 生态合作经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 产品经理(运营商)（职位码: JC-74V1S89D9）| 2026-11-29 | 编码区间 SK091601~EXP091617 | 来源清单 | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091601', '运营商产品规划', '["运营商产品"]', 'SKILL', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091408', 3, 2, NULL),
  ('MED091602', '运营商市场研究', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091603', '资费包装设计', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091604', '资费与定价策略', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091605', '渠道策略支持', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091606', '业务支撑需求', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091607', '计费需求设计', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091608', '产品上线与推广', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091609', '省分试点协调', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091610', '用户数据复盘', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091611', '体验优化管理', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091612', '政企产品协同', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091613', '权益内容采购', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091614', '网络能力产品化', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091615', 'KPI 与收入目标', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('MED091616', '服保合规审查', '[]', 'METHOD', NULL, '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091601', 4, 2, NULL),
  ('EXP091617', '运营商产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上在网运营产品"}', '["JC-74V1S89D9"]', 'LLM_GEN', 'SK091408', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091601 运营商产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091602 运营商市场研究 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091603 资费包装设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091604 资费与定价策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091605 渠道策略支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091606 业务支撑需求 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091607 计费需求设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091608 产品上线与推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091609 省分试点协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091610 用户数据复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091611 体验优化管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091612 政企产品协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091613 权益内容采购 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091614 网络能力产品化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091615 KPI 与收入目标 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091616 服保合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091617 运营商产品经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 运营商行业销售（职位码: JC-1I9FSI80K3）| 2026-11-29 | 编码区间 SK091618~EXP091635 | 来源清单 | 覆盖: 23条(新18+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091618', '运营商销售执行', '["运营商一线销售"]', 'SKILL', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091409', 3, 2, NULL),
  ('MED091619', '客户关系建立', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091620', '解决方案讲解', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091621', '报价与商务支持', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091622', '招投标参与', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091623', '技术交流组织', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091624', '送测与演示', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091625', '渠道与伙伴配合', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091626', '回款跟进', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091627', '竞争情报收集', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091628', '客户档案管理', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091629', '集采目录跟进', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091630', '试点局推动', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091631', '服务承诺协调', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091632', '展会与巡展支持', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091633', '客户高层拜访', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('MED091634', '政策与预算跟踪', '[]', 'METHOD', NULL, '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091618', 4, 2, NULL),
  ('EXP091635', '行业销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 3 个以上运营商订单"}', '["JC-1I9FSI80K3"]', 'LLM_GEN', 'SK091409', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091618 运营商销售执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091619 客户关系建立 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091620 解决方案讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091621 报价与商务支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091622 招投标参与 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091623 技术交流组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091624 送测与演示 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091625 渠道与伙伴配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091626 回款跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091627 竞争情报收集 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091628 客户档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091629 集采目录跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091630 试点局推动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091631 服务承诺协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091632 展会与巡展支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091633 客户高层拜访 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091634 政策与预算跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091635 行业销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 运营商销售经理（职位码: JC-1RYX171NGT）| 2026-11-29 | 编码区间 SK091636~MED091648 | 来源清单 | 覆盖: 22条(新13+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091636', '运营商销售管理', '["销售团队管理"]', 'SKILL', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091409', 3, 2, NULL),
  ('MED091637', '重点客户规划', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091638', '回款与应收管理', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091639', '市场份额分析', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091640', '定制需求协同', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091641', '渠道体系管理', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091642', '招投标决策管理', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091643', '项目盈利测算', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091644', '品牌与高层公关', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091645', '销售流程与CRM', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091646', '团队培训培养', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091647', '内部资源协调', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL),
  ('MED091648', '商务争议处理', '[]', 'METHOD', NULL, '["JC-1RYX171NGT"]', 'LLM_GEN', 'SK091636', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK091636 运营商销售管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091637 重点客户规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091638 回款与应收管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091639 市场份额分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091640 定制需求协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091641 渠道体系管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091642 招投标决策管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091643 项目盈利测算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091644 品牌与高层公关 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091645 销售流程与CRM | LLM_GEN 待人工补充来源
-- [REVIEW] MED091646 团队培训培养 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091647 内部资源协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091648 商务争议处理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 职位 行业销售工程师(运营商)（职位码: JC-BWMB9MBQQ）| 2026-11-29 | 编码区间 SK091649~MED091665 | 来源清单 | 覆盖: 24条(新17+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091649', '政企行业销售执行', '["行业销售执行"]', 'SKILL', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091409', 3, 2, NULL),
  ('MED091650', '行业需求调研', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091651', '方案协作设计', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091652', '标书编写与应答', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091653', '标书评审应对', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091654', 'POC 测试组织', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091655', '客户决策链分析', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091656', '成功案例包装', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091657', '售中转售后交接', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091658', '行业活动支持', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091659', '生态伙伴协同销售', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091660', '行业政策解读', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091661', '客户预算分析', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091662', '长期服务协议', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091663', '客户高层汇报', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091664', '内部报价协调', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL),
  ('MED091665', '定制化评估', '[]', 'METHOD', NULL, '["JC-BWMB9MBQQ"]', 'LLM_GEN', 'SK091649', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK091649 政企行业销售执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091650 行业需求调研 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091651 方案协作设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091652 标书编写与应答 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091653 标书评审应对 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091654 POC 测试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091655 客户决策链分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091656 成功案例包装 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091657 售中转售后交接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091658 行业活动支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091659 生态伙伴协同销售 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091660 行业政策解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091661 客户预算分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091662 长期服务协议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091663 客户高层汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091664 内部报价协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091665 定制化评估 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100006] BOSS-024 运营商·增值服务 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-024_运营商·增值服务.sql
-- BATCH: 行业 BOSS-024 运营商·增值服务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420085~EXP420099 | 来源清单 [998100006] | 覆盖: 15条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420085', '路测数据分析经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 20 次以上网络路测与数据分析报告"}', '["JC-1A3Y0P720W"]', 'MINED', 'SK091406', 3, 2, '[998100006]'),
  ('EXP420086', '网优专项闭环经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 10 个以上网络优化专项并闭环达标"}', '["JC-IFLILBUOL"]', 'MINED', 'SK091406', 3, 2, '[998100006]'),
  ('EXP420087', '通信工程割接管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 10 次以上通信割接的组织与实施"}', '["JC-1L9AESL1Y4"]', 'MINED', 'SK091406', 3, 2, '[998100006]'),
  ('EXP420088', '网络质量监控经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 1 年以上网络质量监控与告警处置"}', '["JC-9762KS8OM"]', 'MINED', 'SK091406', 3, 2, '[998100006]'),
  ('EXP420089', '机房动环巡检经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行 100 次以上机房动力环境巡检并闭环隐患"}', '["JC-13QSPVOJQ1"]', 'MINED', 'SK091406', 3, 2, '[998100006]'),
  ('EXP420090', 'IDC 机柜上下电经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 50 机柜以上的上下电与容量规划操作"}', '["JC-2HGT8WRX5S"]', 'MINED', 'SK091406', 3, 2, '[998100006]'),
  ('EXP420091', '基站代维巡检经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 50 个以上基站站点的代维巡检"}', '["JC-1W28CK50W6"]', 'MINED', 'SK091406', 3, 2, '[998100006]'),
  ('EXP420092', '国际语音专线开通经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 10 条以上国际语音专线的开通调测"}', '["JC-3QRLTEBWO"]', 'MINED', 'SK091407', 3, 2, '[998100006]'),
  ('EXP420093', '呼叫中心班表管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 20 人以上呼叫中心班表与话务预测管理"}', '["JC-2HEOTB8SZ7"]', 'MINED', 'SK091407', 3, 2, '[998100006]'),
  ('EXP420094', '增值业务运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上增值业务的策划与运营"}', '["JC-KMV0ZVGUY"]', 'MINED', 'SK091408', 3, 2, '[998100006]'),
  ('EXP420095', '生态伙伴引入经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"引入并落地 5 家以上生态合作伙伴"}', '["JC-506OB9RKB"]', 'MINED', 'SK091408', 3, 2, '[998100006]'),
  ('EXP420096', '运营商资费产品包装经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上运营商资费产品的包装上市"}', '["JC-74V1S89D9"]', 'MINED', 'SK091408', 3, 2, '[998100006]'),
  ('EXP420097', '运营商大客户投标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上运营商大客户投标并中标"}', '["JC-1I9FSI80K3"]', 'MINED', 'SK091409', 3, 2, '[998100006]'),
  ('EXP420098', '运营商销售团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 5 人以上运营商销售团队并连续达成业绩"}', '["JC-1RYX171NGT"]', 'MINED', 'SK091409', 3, 2, '[998100006]'),
  ('EXP420099', '运营商集采投标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与 5 个以上运营商集采投标全流程"}', '["JC-BWMB9MBQQ"]', 'MINED', 'SK091409', 3, 2, '[998100006]');
COMMIT;
-- [REVIEW] EXP420085 路测数据分析经验 待人工复核
-- [REVIEW] EXP420086 网优专项闭环经验 待人工复核
-- [REVIEW] EXP420087 通信工程割接管理经验 待人工复核
-- [REVIEW] EXP420088 网络质量监控经验 待人工复核
-- [REVIEW] EXP420089 机房动环巡检经验 待人工复核
-- [REVIEW] EXP420090 IDC 机柜上下电经验 待人工复核
-- [REVIEW] EXP420091 基站代维巡检经验 待人工复核
-- [REVIEW] EXP420092 国际语音专线开通经验 待人工复核
-- [REVIEW] EXP420093 呼叫中心班表管理经验 待人工复核
-- [REVIEW] EXP420094 增值业务运营经验 待人工复核
-- [REVIEW] EXP420095 生态伙伴引入经验 待人工复核
-- [REVIEW] EXP420096 运营商资费产品包装经验 待人工复核
-- [REVIEW] EXP420097 运营商大客户投标经验 待人工复核
-- [REVIEW] EXP420098 运营商销售团队管理经验 待人工复核
-- [REVIEW] EXP420099 运营商集采投标经验 待人工复核
