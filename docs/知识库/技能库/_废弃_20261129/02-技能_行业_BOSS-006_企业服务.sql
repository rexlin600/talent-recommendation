-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-006 企业服务 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 31506 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-006 | 国标等价: GB-65
-- =============================================================
-- BATCH: 行业 BOSS-006 企业服务 × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-006、GB-65 | 编码区间 SK010317~SK010317 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010317', '企业服务行业技能域', '["ToB服务技能"]', 'SKILL', NULL, '["研发/技术","销售","财务/审计"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK010317 企业服务行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职能 CRM 与销售管理产品 | 2026-11-29 | 行业码: BOSS-006、GB-65 | 编码区间 SK010318~SK010386 | 来源清单
-- [910000107] 电子商务师国家职业技能标准（2020年版） | 人力资源社会保障部 | https://www.cjpt.org.cn/html/download/254.html | 覆盖: 线索商机/客户运营/销售自动化约80词 | 缺口: 电话外呼硬件细节留 F 板块，本批聚焦 SaaS 产品能力
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010318', 'CRM 与销售管理产品', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010317', 2, 2, NULL),
  ('SK010319', '线索与商机管理', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010318', 3, 2, NULL),
  ('SK010320', '线索池管理', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010321', '线索分配规则', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010322', '线索清洗去重', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010323', '线索评分模型', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010324', '线索来源追踪', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010325', '渠道码生成', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010326', '商机阶段推进', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010327', '赢率评估', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010328', '商机金额预估', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010329', '赢单归因分析', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010330', '输单原因归类', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010331', '公海池规则', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010332', '撞单识别提醒', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010333', '客户查重合并', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010334', '客户360视图', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010335', '联系人关系图', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010336', '决策链标注', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010337', '竞品参与记录', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010338', '跟进记录规范', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010339', '拜访签到打卡', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010340', '外勤轨迹上报', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010341', '日报周报模板', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010342', '销售漏斗报表', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010343', '目标达成看板', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010319', 4, 2, NULL),
  ('SK010344', '销售自动化与协同', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010318', 3, 2, NULL),
  ('SK010345', '销售流程配置', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010346', '审批流搭建', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010347', '报价单生成', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010348', '折扣审批链', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010349', '合同模板管理', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010350', '电子签集成', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010351', '订单回款联动', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010352', '开票申请流程', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010353', '回款计划提醒', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010354', '逾期催收跟进', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010355', '续约提醒规则', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010356', '客户移交流程', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010357', '销售行为管理', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010358', '话术库沉淀', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010359', '邮件模板管理', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010360', '短信触达模板', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010361', '微信侧边栏', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010362', '名片扫描录入', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010363', 'AI 销售助手', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010364', '智能跟进建议', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010365', '相似客户推荐', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010366', '成交概率预测', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010367', '销售预测模型', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010368', '业绩红黑榜', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010344', 4, 2, NULL),
  ('SK010369', '客户成功运营模块', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010318', 3, 2, NULL),
  ('SK010370', '客户分层模型', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010371', '健康分规则', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010372', '活跃度追踪', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010373', '工单关联客户', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010374', 'NPS 调研集成', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010375', '续费预警看板', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010376', '客户旅程配置', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010377', '触达计划编排', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010378', '生命周期自动化', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010379', '流失挽回流', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010380', '客户画像标签', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010381', 'SCRM 集成', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010382', '企微侧边栏应用', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010383', '社群客户运营', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010384', '客户数据平台对接', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010385', 'CDP 标签同步', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL),
  ('SK010386', '开放字段映射', '[]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', 'SK010369', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK010318 CRM 与销售管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010319 线索与商机管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010320 线索池管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010321 线索分配规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010322 线索清洗去重 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010323 线索评分模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010324 线索来源追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010325 渠道码生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010326 商机阶段推进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010327 赢率评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010328 商机金额预估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010329 赢单归因分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010330 输单原因归类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010331 公海池规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010332 撞单识别提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010333 客户查重合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010334 客户360视图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010335 联系人关系图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010336 决策链标注 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010337 竞品参与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010338 跟进记录规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010339 拜访签到打卡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010340 外勤轨迹上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010341 日报周报模板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010342 销售漏斗报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010343 目标达成看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010344 销售自动化与协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010345 销售流程配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010346 审批流搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010347 报价单生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010348 折扣审批链 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010349 合同模板管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010350 电子签集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010351 订单回款联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010352 开票申请流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010353 回款计划提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010354 逾期催收跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010355 续约提醒规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010356 客户移交流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010357 销售行为管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010358 话术库沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010359 邮件模板管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010360 短信触达模板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010361 微信侧边栏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010362 名片扫描录入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010363 AI 销售助手 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010364 智能跟进建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010365 相似客户推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010366 成交概率预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010367 销售预测模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010368 业绩红黑榜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010369 客户成功运营模块 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010370 客户分层模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010371 健康分规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010372 活跃度追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010373 工单关联客户 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010374 NPS 调研集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010375 续费预警看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010376 客户旅程配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010377 触达计划编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010378 生命周期自动化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010379 流失挽回流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010380 客户画像标签 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010381 SCRM 集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010382 企微侧边栏应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010383 社群客户运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010384 客户数据平台对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010385 CDP 标签同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010386 开放字段映射 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职能 ERP 与进销存产品 | 2026-11-29 | 行业码: BOSS-006、GB-65 | 编码区间 SK010387~SK010461 | 来源清单
-- [910000107] 电子商务师国家职业技能标准（2020年版） | 人力资源社会保障部 | https://www.cjpt.org.cn/html/download/254.html | 覆盖: 财务模块/供应链模块/生产模块/报表约80词 | 缺口: 工厂生产执行细节归 B 板块实体产业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010387', 'ERP 与进销存产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010317', 2, 2, NULL),
  ('SK010388', '财务模块能力', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010387', 3, 2, NULL),
  ('SK010389', '总账凭证管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010390', '科目体系配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010391', '凭证模板设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010392', '自动凭证生成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010393', '期末结账流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010394', '损益结转处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010395', '应收应付管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010396', '往来对账单核销', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010397', '账龄分析报表', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010398', '坏账计提处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010399', '固定资产台账', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010400', '折旧自动计提', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010401', '资产变动单据', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010402', '资产盘点管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010403', '费用报销流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010404', '差旅费控标准', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010405', '发票登记查验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010406', '税金计提申报', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010407', '多币种核算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010408', '汇率期间管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010409', '合并报表抵消', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010410', '辅助核算维度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010411', '项目利润核算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010412', '部门费用分摊', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010388', 4, 2, NULL),
  ('SK010413', '供应链与库存模块', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010387', 3, 2, NULL),
  ('SK010414', '采购申请流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010415', '询比价管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010416', '采购订单跟踪', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010417', '到货质检登记', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010418', '采购入库单', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010419', '退货供应商处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010420', '销售出库流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010421', '发货单管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010422', '库存调拨单', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010423', '库存盘点作业', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010424', '安全库存预警', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010425', '批次管理规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010426', '效期预警设置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010427', '序列号跟踪', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010428', '条码打印集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010429', '扫码收发货', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010430', '库位管理策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010431', '成本计价方法', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010432', '移动加权核算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010433', '先进先出核算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010434', '毛利即时核算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010435', 'BOM 清单管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL),
  ('SK010436', '组装拆卸单', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010413', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010437', '报表与平台配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010387', 3, 2, NULL),
  ('SK010438', '自定义报表设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010439', '报表公式配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010440', '钻取联查设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010441', '数据大屏配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010442', '驾驶舱指标', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010443', '导出权限控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010444', '组织架构配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010445', '多公司架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010446', '数据权限隔离', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010447', '审批流配置器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010448', '表单自定义', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010449', '字段扩展配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010450', '打印模板设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010451', '套打格式适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010452', '单据编号规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010453', '红冲作废规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010454', '操作日志审计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010455', '数据变更留痕', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010456', '系统参数配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010457', '期间管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010458', '开账初始化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010459', '年结流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010460', '跨年查询', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL),
  ('SK010461', '行业解决方案包', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010437', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK010387 ERP 与进销存产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010388 财务模块能力 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010389 总账凭证管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010390 科目体系配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010391 凭证模板设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010392 自动凭证生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010393 期末结账流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010394 损益结转处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010395 应收应付管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010396 往来对账单核销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010397 账龄分析报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010398 坏账计提处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010399 固定资产台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010400 折旧自动计提 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010401 资产变动单据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010402 资产盘点管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010403 费用报销流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010404 差旅费控标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010405 发票登记查验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010406 税金计提申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010407 多币种核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010408 汇率期间管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010409 合并报表抵消 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010410 辅助核算维度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010411 项目利润核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010412 部门费用分摊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010413 供应链与库存模块 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010414 采购申请流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010415 询比价管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010416 采购订单跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010417 到货质检登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010418 采购入库单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010419 退货供应商处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010420 销售出库流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010421 发货单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010422 库存调拨单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010423 库存盘点作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010424 安全库存预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010425 批次管理规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010426 效期预警设置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010427 序列号跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010428 条码打印集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010429 扫码收发货 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010430 库位管理策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010431 成本计价方法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010432 移动加权核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010433 先进先出核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010434 毛利即时核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010435 BOM 清单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010436 组装拆卸单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010437 报表与平台配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010438 自定义报表设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010439 报表公式配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010440 钻取联查设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010441 数据大屏配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010442 驾驶舱指标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010443 导出权限控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010444 组织架构配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010445 多公司架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010446 数据权限隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010447 审批流配置器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010448 表单自定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010449 字段扩展配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010450 打印模板设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010451 套打格式适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010452 单据编号规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010453 红冲作废规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010454 操作日志审计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010455 数据变更留痕 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010456 系统参数配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010457 期间管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010458 开账初始化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010459 年结流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010460 跨年查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010461 行业解决方案包 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职能 HR SaaS 与协同办公 | 2026-11-29 | 行业码: BOSS-006、GB-65 | 编码区间 SK010462~SK010541 | 来源清单
-- [910000107] 电子商务师国家职业技能标准（2020年版） | 人力资源社会保障部 | https://www.cjpt.org.cn/html/download/254.html | 覆盖: 人事核心/考勤薪酬/招聘绩效/协同办公约80词 | 缺口: 线下人事实操归职能板块，本批聚焦 SaaS 产品能力
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010462', 'HR SaaS 与协同办公', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010317', 2, 2, NULL),
  ('SK010463', '人事核心云', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010462', 3, 2, NULL),
  ('SK010464', '员工花名册管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010465', '入转调离流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010466', '电子合同签署', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010467', '试用期管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010468', '转正评估流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010469', '岗位体系维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010470', '编制管理看板', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010471', '汇报线维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010472', '员工自助服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010473', '证明开具流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010474', '离职交接单', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010475', '人才档案管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010476', '证件到期提醒', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010477', '合同续签提醒', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010478', '员工异动审批', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010479', 'HR 流程编排', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010480', '数据导入校验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010463', 4, 2, NULL),
  ('SK010481', '考勤薪酬云', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010462', 3, 2, NULL),
  ('SK010482', '班次排班配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010483', '弹性打卡规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010484', '外勤打卡定位', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010485', '补卡申请流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010486', '加班审批流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010487', '调休额度管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010488', '请假类型配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010489', '年假额度计算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010490', '考勤月结计算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010491', '异常考勤处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010492', '薪酬核算引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010493', '社保公积金配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010494', '个税专项附加', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010495', '薪资条发放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010496', '薪酬保密设置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010497', '算薪失败排查', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010498', '发放银行对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010499', '人工成本分摊', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010481', 4, 2, NULL),
  ('SK010500', '招聘与绩效云', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010462', 3, 2, NULL),
  ('SK010501', '职位发布管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010502', '简历解析入库', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010503', '人才库盘点', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010504', '面试官协作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010505', '面试评价表', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010506', 'Offer 审批流', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010507', '背景调查对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010508', '入职待办清单', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010509', '绩效方案配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010510', 'KPI 指标库', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010511', '360 评估流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010512', 'OKR 对齐看板', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010513', '绩效校准会议', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010514', '强制分布配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010515', '绩效申诉流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010516', '结果应用联动', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010517', '调薪矩阵配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010518', '人才盘点九宫格', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010500', 4, 2, NULL),
  ('SK010519', '协同办公平台', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010462', 3, 2, NULL),
  ('SK010520', '企业通讯录同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010521', '组织二维码', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010522', '即时通讯企业版', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010523', '群机器人开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010524', '消息卡片应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010525', '在线文档协作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010526', '多人实时编辑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010527', '文档权限管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010528', '知识库搭建', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010529', '审批中心配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010530', '表单流程搭建', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010531', '会议预约系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010532', '会议室管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010533', '视频会议集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010534', '直播培训工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010535', '公告发布管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010536', '企业文化社区', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010537', '待办中心聚合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010538', '日历共享', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010539', '差旅申请集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010540', '费用报销集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL),
  ('SK010541', '资产领用流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010519', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK010462 HR SaaS 与协同办公 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010463 人事核心云 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010464 员工花名册管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010465 入转调离流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010466 电子合同签署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010467 试用期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010468 转正评估流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010469 岗位体系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010470 编制管理看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010471 汇报线维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010472 员工自助服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010473 证明开具流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010474 离职交接单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010475 人才档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010476 证件到期提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010477 合同续签提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010478 员工异动审批 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010479 HR 流程编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010480 数据导入校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010481 考勤薪酬云 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010482 班次排班配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010483 弹性打卡规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010484 外勤打卡定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010485 补卡申请流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010486 加班审批流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010487 调休额度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010488 请假类型配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010489 年假额度计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010490 考勤月结计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010491 异常考勤处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010492 薪酬核算引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010493 社保公积金配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010494 个税专项附加 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010495 薪资条发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010496 薪酬保密设置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010497 算薪失败排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010498 发放银行对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010499 人工成本分摊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010500 招聘与绩效云 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010501 职位发布管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010502 简历解析入库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010503 人才库盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010504 面试官协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010505 面试评价表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010506 Offer 审批流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010507 背景调查对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010508 入职待办清单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010509 绩效方案配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010510 KPI 指标库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010511 360 评估流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010512 OKR 对齐看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010513 绩效校准会议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010514 强制分布配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010515 绩效申诉流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010516 结果应用联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010517 调薪矩阵配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010518 人才盘点九宫格 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010519 协同办公平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010520 企业通讯录同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010521 组织二维码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010522 即时通讯企业版 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010523 群机器人开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010524 消息卡片应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010525 在线文档协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010526 多人实时编辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010527 文档权限管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010528 知识库搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010529 审批中心配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010530 表单流程搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010531 会议预约系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010532 会议室管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010533 视频会议集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010534 直播培训工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010535 公告发布管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010536 企业文化社区 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010537 待办中心聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010538 日历共享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010539 差旅申请集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010540 费用报销集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010541 资产领用流程 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职能 财税与企业服务外包 | 2026-11-29 | 行业码: BOSS-006、GB-65 | 编码区间 SK010542~SK010607 | 来源清单
-- [910000107] 电子商务师国家职业技能标准（2020年版） | 人力资源社会保障部 | https://www.cjpt.org.cn/html/download/254.html | 覆盖: 代理记账/税务申报/工商注册约80词 | 缺口: 大型审计执业细节归财务板块，本批聚焦企业外包服务
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010542', '财税与企业服务外包', '[]', 'SKILL', NULL, '["财务/审计"]', 'LLM_GEN', 'SK010317', 2, 2, NULL),
  ('SK010543', '代理记账服务业务域', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010542', 3, 2, '[910000107]'),
  ('SK010544', '建账初始设置', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010545', '票据收集规范', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010546', '原始凭证审核', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010547', '记账凭证编制', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010548', '银行流水核对', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010549', '往来账清理', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010550', '月末计提结转', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010551', '成本费用归集', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010552', '存货核算处理', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010553', '工资账务处理', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010554', '社保账务处理', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010555', '印花税计提', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010556', '附加税申报', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010557', '增值税申报', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010558', '企业所得税预缴', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010559', '个税代扣申报', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010560', '财务报表编制', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010561', '年度汇算清缴', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010562', '工商年报申报', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010563', '账套交接规范', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010564', '资料归档管理', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010565', '客户咨询解答', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010566', '税负预警提示', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010543', 4, 2, '[910000107]'),
  ('SK010567', '工商与资质代办', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010542', 3, 2, '[910000107]'),
  ('SK010568', '公司核名服务', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010569', '经营范围规范', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010570', '注册资本设定', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010571', '章程起草辅导', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010572', '股东协议审核', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010573', '设立登记办理', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010574', '银行开户预约', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010575', '税务登记报到', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010576', '社保开户办理', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010577', '公积金开户', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010578', '许可证代办', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010579', '食品经营许可代办', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010580', '进出口权办理', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010581', '一般纳税人登记', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010582', '公司变更办理', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010583', '股权转让变更', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010584', '地址变更迁移', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010585', '注册资本变更', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010586', '公司注销清算', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010587', '简易注销流程', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010588', '吊销转注销', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010589', '异常名录移除', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010590', '地址异常解除', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010567', 4, 2, '[910000107]'),
  ('SK010591', '税务筹划与咨询', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010542', 3, 2, '[910000107]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010592', '税收优惠政策解读', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010593', '小微企业优惠适用', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010594', '高新企业认定辅导', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010595', '软件企业退税', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010596', '增值税留抵退税', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010597', '纳税评估应对', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010598', '税务风险自查', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010599', '稽查应对协助', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010600', '跨区域涉税事项', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010601', '关联交易申报', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010602', '个体户核定征收', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010603', '灵活用工合规', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010604', '劳务发票合规', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010605', '私车公用规范', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010606', '股东借款清理', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]'),
  ('SK010607', '两套账合并整改', '[]', 'SKILL', NULL, '["财务/审计"]', 'MINED', 'SK010591', 4, 2, '[910000107]');
COMMIT;
-- [REVIEW] SK010542 财税与企业服务外包 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职能 法务与知识产权服务 | 2026-11-29 | 行业码: BOSS-006、GB-65 | 编码区间 SK010608~SK010662 | 来源清单
-- [910000107] 电子商务师国家职业技能标准（2020年版） | 人力资源社会保障部 | https://www.cjpt.org.cn/html/download/254.html | 覆盖: 合同服务/商标专利/法律顾问约70词 | 缺口: 诉讼执业细节归法务板块，本批聚焦企业服务型法务
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010608', '法务与知识产权服务', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010317', 2, 2, NULL),
  ('SK010609', '合同与法律文书', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010608', 3, 2, NULL),
  ('SK010610', '合同模板库维护', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010611', '条款风险提示', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010612', '履约节点跟踪', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010613', '电子签章服务', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010614', '用章登记管理', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010615', '授权委托书', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010616', '律师函发送', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010617', '催款函模板', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010618', '和解协议起草', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010619', '竞业限制协议', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010620', '劳务协议审查', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010621', '采购合同评审', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010622', '代理协议审核', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010623', '加盟合同审核', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010609', 4, 2, NULL),
  ('SK010624', '知识产权服务', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010608', 3, 2, NULL),
  ('SK010625', '商标查询检索', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010626', '商标注册申请', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010627', '商标驳回复审', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010628', '商标许可备案', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010629', '专利申请撰写', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010630', '实用新型申报', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010631', '外观设计申报', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010632', '发明专利答审', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010633', 'PCT 国际申请', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010634', '软件著作权登记', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010635', '作品著作权登记', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010636', '知识产权贯标', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010637', '侵权监测取证', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010638', '侵权警告函', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010639', '无效宣告应对', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010640', '知识产权海关备案', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010641', '年费监控缴纳', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010642', '权利变更登记', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010643', '许可谈判支持', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010644', '知识产权质押', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010645', '品牌维权打假', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010624', 4, 2, NULL),
  ('SK010646', '常年法律顾问', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010608', 3, 2, NULL),
  ('SK010647', '法律咨询响应', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010648', '口头咨询记录', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010649', '书面法律意见', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010650', '规章制度合规审查', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010651', '员工手册审查', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010652', '劳动仲裁应对', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010653', '工伤处理指导', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010654', '债权债务梳理', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010655', '应收账款催收', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010656', '证据清单整理', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010657', '律师函起草', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010658', '立案材料准备', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010659', '调解方案设计', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010660', '执行跟进', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010661', '合规培训授课', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL),
  ('SK010662', '普法讲座组织', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK010646', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK010608 法务与知识产权服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010609 合同与法律文书 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010610 合同模板库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010611 条款风险提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010612 履约节点跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010613 电子签章服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010614 用章登记管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010615 授权委托书 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010616 律师函发送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010617 催款函模板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010618 和解协议起草 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010619 竞业限制协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010620 劳务协议审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010621 采购合同评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010622 代理协议审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010623 加盟合同审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010624 知识产权服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010625 商标查询检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010626 商标注册申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010627 商标驳回复审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010628 商标许可备案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010629 专利申请撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010630 实用新型申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010631 外观设计申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010632 发明专利答审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010633 PCT 国际申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010634 软件著作权登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010635 作品著作权登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010636 知识产权贯标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010637 侵权监测取证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010638 侵权警告函 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010639 无效宣告应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010640 知识产权海关备案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010641 年费监控缴纳 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010642 权利变更登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010643 许可谈判支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010644 知识产权质押 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010645 品牌维权打假 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010646 常年法律顾问 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010647 法律咨询响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010648 口头咨询记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010649 书面法律意见 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010650 规章制度合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010651 员工手册审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010652 劳动仲裁应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010653 工伤处理指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010654 债权债务梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010655 应收账款催收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010656 证据清单整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010657 律师函起草 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010658 立案材料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010659 调解方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010660 执行跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010661 合规培训授课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010662 普法讲座组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职能 低代码与系统集成 | 2026-11-29 | 行业码: BOSS-006、GB-65 | 编码区间 SK010663~SK010709 | 来源清单
-- [910000107] 电子商务师国家职业技能标准（2020年版） | 人力资源社会保障部 | https://www.cjpt.org.cn/html/download/254.html | 覆盖: 低代码搭建/集成平台/数据打通约70词 | 缺口: 通用 API 网关技术归 BOSS-001 后端格
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010663', '低代码与系统集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010317', 2, 2, NULL),
  ('SK010664', '低代码平台能力', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010663', 3, 2, NULL),
  ('SK010665', '表单引擎配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010666', '流程引擎编排', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010667', '审批节点设置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010668', '条件分支配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010669', '会签或签规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010670', '超时催办机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010671', '数据模型设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010672', '关联查询配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010673', '视图过滤规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010674', '权限字段控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010675', '页面布局配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010676', '组件属性绑定', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010677', '公式函数使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010678', '脚本扩展开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010679', '连接器配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010680', '第三方 API 对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010681', 'Webhook 触发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010682', '定时任务编排', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010683', '应用模板市场', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010684', '模板二次开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010685', '沙箱环境测试', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010686', '租户应用隔离', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010664', 4, 2, NULL),
  ('SK010687', '集成与主数据', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010663', 3, 2, NULL),
  ('SK010688', '集成平台对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010689', 'ESB 总线配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010690', '消息中间件桥接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010691', '接口映射配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010692', '字段转换规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010693', '重试补偿机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010694', '编码规范统一', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010695', '客户主数据', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010696', '物料主数据', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010697', '供应商主数据', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010698', '组织主数据同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010699', '单点登录打通', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010700', '组织同步接口', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010701', '待办消息集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010702', '移动端适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010703', '钉钉集成开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010704', '企微集成开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010705', '飞书集成开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010706', '异构系统网关', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010707', '数据字典对照', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010708', '接口监控告警', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL),
  ('SK010709', '集成回归测试', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010687', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK010663 低代码与系统集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010664 低代码平台能力 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010665 表单引擎配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010666 流程引擎编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010667 审批节点设置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010668 条件分支配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010669 会签或签规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010670 超时催办机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010671 数据模型设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010672 关联查询配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010673 视图过滤规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010674 权限字段控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010675 页面布局配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010676 组件属性绑定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010677 公式函数使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010678 脚本扩展开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010679 连接器配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010680 第三方 API 对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010681 Webhook 触发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010682 定时任务编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010683 应用模板市场 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010684 模板二次开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010685 沙箱环境测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010686 租户应用隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010687 集成与主数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010688 集成平台对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010689 ESB 总线配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010690 消息中间件桥接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010691 接口映射配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010692 字段转换规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010693 重试补偿机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010694 编码规范统一 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010695 客户主数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010696 物料主数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010697 供应商主数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010698 组织主数据同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010699 单点登录打通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010700 组织同步接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010701 待办消息集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010702 移动端适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010703 钉钉集成开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010704 企微集成开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010705 飞书集成开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010706 异构系统网关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010707 数据字典对照 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010708 接口监控告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010709 集成回归测试 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职能 RPA 与自动化服务 | 2026-11-29 | 行业码: BOSS-006、GB-65 | 编码区间 SK010710~SK010741 | 来源清单
-- [910000107] 电子商务师国家职业技能标准（2020年版） | 人力资源社会保障部 | https://www.cjpt.org.cn/html/download/254.html | 覆盖: 流程挖掘/机器人开发/运维调度约60词 | 缺口: AI 模型能力归 BOSS-010，本批聚焦 RPA 工程
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010710', 'RPA 与自动化服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010317', 2, 2, NULL),
  ('SK010711', 'RPA 开发实施', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010710', 3, 2, NULL),
  ('SK010712', '流程梳理评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010713', '可行性筛选矩阵', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010714', 'ROI 测算评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010715', '流程设计文档', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010716', '元素定位技术', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010717', '选择器调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010718', '图像识别定位', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010719', 'OCR 组件集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010720', '验证码处理方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010721', 'Excel 自动化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010722', '数据表操作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010723', '邮件自动收发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010724', '浏览器自动化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010725', '网页抓取配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010726', '桌面应用操作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010727', '系统登录托管', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010728', '异常重试机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010729', '断点续跑机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010730', '机器人编排调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010731', '并发队列管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010732', '凭据安全托管', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010733', '日志审计追踪', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010734', '机器人监控看板', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010735', '异常告警通知', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010736', '人机协同设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010737', '审核打断机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010738', '回归测试脚本', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010739', '版本发布管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010740', '知识转移培训', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL),
  ('SK010741', '运维交接文档', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK010711', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK010710 RPA 与自动化服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010711 RPA 开发实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010712 流程梳理评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010713 可行性筛选矩阵 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010714 ROI 测算评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010715 流程设计文档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010716 元素定位技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010717 选择器调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010718 图像识别定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010719 OCR 组件集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010720 验证码处理方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010721 Excel 自动化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010722 数据表操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010723 邮件自动收发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010724 浏览器自动化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010725 网页抓取配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010726 桌面应用操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010727 系统登录托管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010728 异常重试机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010729 断点续跑机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010730 机器人编排调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010731 并发队列管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010732 凭据安全托管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010733 日志审计追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010734 机器人监控看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010735 异常告警通知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010736 人机协同设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010737 审核打断机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010738 回归测试脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010739 版本发布管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010740 知识转移培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010741 运维交接文档 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职能 B2B 获客与销售运营 | 2026-11-29 | 行业码: BOSS-006、GB-65 | 编码区间 SK010742~SK010776 | 来源清单
-- [910000107] 电子商务师国家职业技能标准（2020年版） | 人力资源社会保障部 | https://www.cjpt.org.cn/html/download/254.html | 覆盖: 线索获取/电销体系/展会商务约70词 | 缺口: 渠道分销细节归对应行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK010742', 'B2B 获客与销售运营', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010317', 2, 2, NULL),
  ('SK010743', '线索获取运营', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010742', 3, 2, NULL),
  ('SK010744', '官网表单优化', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010745', 'SEM 线索获取', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010746', '内容获客运营', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010747', '白皮书下载获客', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010748', '直播获客活动', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010749', '行业社群运营', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010750', '老客转介绍', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010751', '异业合作互推', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010752', '名单数据采购', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010753', '线索外呼邀约', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010754', '拜访预约确认', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010755', '展会获客组织', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010756', '展位接待话术', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010757', '会后跟进节奏', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010758', '行业峰会赞助', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010759', '客户案例征集', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010743', 4, 2, NULL),
  ('SK010760', '电销与客户管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010742', 3, 2, NULL),
  ('SK010761', '外呼话术设计', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010762', '开场白 A/B 测试', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010763', '意向分级标记', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010764', '跟进节奏管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010765', 'CRM 及时报入', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010766', '电话质检抽样', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010767', '话术合规审查', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010768', '禁呼时段遵守', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010769', '客户投诉处理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010770', '退订名单管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010771', '成单归因复盘', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010772', '周目标拆解', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010773', '月度业绩复盘', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010774', '赢单案例萃取', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010775', '丢单原因分析', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL),
  ('SK010776', '激励方案设计', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK010760', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK010742 B2B 获客与销售运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010743 线索获取运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010744 官网表单优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010745 SEM 线索获取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010746 内容获客运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010747 白皮书下载获客 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010748 直播获客活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010749 行业社群运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010750 老客转介绍 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010751 异业合作互推 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010752 名单数据采购 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010753 线索外呼邀约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010754 拜访预约确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010755 展会获客组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010756 展位接待话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010757 会后跟进节奏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010758 行业峰会赞助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010759 客户案例征集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010760 电销与客户管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010761 外呼话术设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010762 开场白 A/B 测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010763 意向分级标记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010764 跟进节奏管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010765 CRM 及时报入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010766 电话质检抽样 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010767 话术合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010768 禁呼时段遵守 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010769 客户投诉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010770 退订名单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010771 成单归因复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010772 周目标拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010773 月度业绩复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010774 赢单案例萃取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010775 丢单原因分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK010776 激励方案设计 | LLM_GEN 待人工补充来源
