-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-104 医疗研发外包 技能树 | 2026-11-29 | N7 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+
-- =============================================================
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK152467~SK152472 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152467', '医疗研发外包行业技能域', '["CRO行业","医药外包行业"]', 'SKILL', NULL, '["JC-11POE3YM3Q","JC-14LFQ33SMO","JC-16DCMEXB6O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK152468', '临床运营技能域', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q","JC-14LFQ33SMO","JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152467', 2, 2, NULL),
  ('SK152469', '临床监查与质量技能域', '[]', 'SKILL', NULL, '["JC-257QIWNVS4","JC-281RK5XQRA","JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152467', 2, 2, NULL),
  ('SK152470', '数据统计与药理技能域', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE","JC-1FYOZ9EM2B","JC-130OSAIHMW"]', 'LLM_GEN', 'SK152467', 2, 2, NULL),
  ('SK152471', '临床支持与培训技能域', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2","JC-2N170RPOYG","JC-33UKPCKX6"]', 'LLM_GEN', 'SK152467', 2, 2, NULL),
  ('SK152472', 'DMPK与药效毒理技能域', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB","JC-1JIVMS7VPW","JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152467', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK152467 医疗研发外包行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152468 临床运营技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152469 临床监查与质量技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152470 数据统计与药理技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152471 临床支持与培训技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152472 DMPK与药效毒理技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床项目经理（职位码: JC-11POE3YM3Q）| 2026-11-29 | 编码区间 SK152473~EXP152495 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152473', '项目启动管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),
  ('SK152474', '临床试验方案研读与启动准备', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'MINED', 'SK152473', 4, 2, '[993000027]'),
  ('SK152475', '中心筛选与立项管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152473', 4, 2, NULL),
  ('SK152476', '伦理递交与沟通协调', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152473', 4, 2, NULL),
  ('SK152477', '合同与预算谈判管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152473', 4, 2, NULL),
  ('SK152478', '项目启动会组织', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152473', 4, 2, NULL),
  ('SK152479', '执行与交付管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),
  ('SK152480', '入组进度管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152481', '监查计划审核', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'MINED', 'SK152479', 4, 2, '[993000027]'),
  ('SK152482', '项目里程碑与预算跟踪', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152483', '申办方沟通与报告', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152484', '团队任务分配与考核', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152485', '质量事件与CAPA管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152486', '项目文件管理', '["TMF管理"]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152487', '药品与物资管理协调', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152488', '数据库锁定协调', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152489', '统计分析与报告交付协调', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152490', '多中心项目协同管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152491', '结题与关闭中心管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152492', '风险与问题升级处理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152493', '项目亏损与工时管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152494', '客户满意度与续约支持', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('EXP152495', '有全程主导临床试验项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程主导过一个II期或III期临床试验项目交付"}', '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152473', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152473 项目启动管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152475 中心筛选与立项管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152476 伦理递交与沟通协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152477 合同与预算谈判管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152478 项目启动会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152479 执行与交付管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152480 入组进度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152482 项目里程碑与预算跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152483 申办方沟通与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152484 团队任务分配与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152485 质量事件与CAPA管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152486 项目文件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152487 药品与物资管理协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152488 数据库锁定协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152489 统计分析与报告交付协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152490 多中心项目协同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152491 结题与关闭中心管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152492 风险与问题升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152493 项目亏损与工时管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152494 客户满意度与续约支持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152495 有全程主导临床试验项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床项目管理经理（职位码: JC-14LFQ33SMO）| 2026-11-29 | 编码区间 SK152496~EXP152517 | 来源清单 | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152496', '项目组合管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),
  ('SK152497', '多项目组合优先级管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152498', '项目资源调配与冲突处理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152499', '风险登记与缓解计划', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152500', '变更与范围管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152501', '干系人沟通计划', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152502', '关键路径分析', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152503', '项目复盘与经验库建设', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152504', '多项目资源平衡模型', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152505', '计划与成本控制', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),
  ('SK152506', '项目计划与甘特管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),
  ('SK152507', '项目周报与月报体系', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),
  ('SK152508', '成本核算与利润管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),
  ('SK152509', '中心启动周期优化', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),
  ('SK152510', '项目管理工具应用', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),
  ('SK152511', '质量与进度平衡决策', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152512', '供应商与中心管理协同', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152513', '交接与人员更替管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152514', '培训矩阵与人员资质管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),
  ('SK152515', '申办方例会主持', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),
  ('SK152516', '项目文档模板与标准化', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),
  ('EXP152517', '有多项目并行管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"同时管理三个以上临床试验项目并按期交付"}', '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152496 项目组合管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152497 多项目组合优先级管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152498 项目资源调配与冲突处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152499 风险登记与缓解计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152500 变更与范围管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152501 干系人沟通计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152502 关键路径分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152503 项目复盘与经验库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152504 多项目资源平衡模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152505 计划与成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152506 项目计划与甘特管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152507 项目周报与月报体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152508 成本核算与利润管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152509 中心启动周期优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152510 项目管理工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152511 质量与进度平衡决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152512 供应商与中心管理协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152513 交接与人员更替管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152514 培训矩阵与人员资质管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152515 申办方例会主持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152516 项目文档模板与标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152517 有多项目并行管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床运营高级经理（职位码: JC-16DCMEXB6O）| 2026-11-29 | 编码区间 SK152518~EXP152539 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152518', '运营体系建设', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),
  ('SK152519', '临床运营体系建设', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),
  ('SK152520', 'SOP体系与流程优化', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'MINED', 'SK152518', 4, 2, '[993000027]'),
  ('SK152521', '运营KPI体系设计', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),
  ('SK152522', '风险预警机制建设', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),
  ('SK152523', '数字化临床运营工具', '["CTMS系统应用"]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),
  ('SK152524', '项目问题治理委员会机制', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),
  ('SK152525', '中心网络与区域资源建设', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),
  ('SK152526', '部门管理', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),
  ('SK152527', '部门年度计划与预算', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152526', 4, 2, NULL),
  ('SK152528', '团队架构与人员发展', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152526', 4, 2, NULL),
  ('SK152529', '团队培训与继任者计划', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152526', 4, 2, NULL),
  ('SK152530', '项目组合健康度管理', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152526', 4, 2, NULL),
  ('SK152531', '业务与客户', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),
  ('SK152532', '客户开发与方案沟通', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152531', 4, 2, NULL),
  ('SK152533', '竞标与报价管理', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152531', 4, 2, NULL),
  ('SK152534', '客户审计与商务接待', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152531', 4, 2, NULL),
  ('SK152535', '供应商治理与委外管理', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152531', 4, 2, NULL),
  ('SK152536', '行业会议与雇主品牌', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152531', 4, 2, NULL),
  ('SK152537', '质量体系与运营协同', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),
  ('SK152538', '跨部门资源整合', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152526', 4, 2, NULL),
  ('EXP152539', '有临床运营体系管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理临床运营部门两年以上并建立完整SOP体系"}', '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152518 运营体系建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152519 临床运营体系建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152521 运营KPI体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152522 风险预警机制建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152523 数字化临床运营工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152524 项目问题治理委员会机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152525 中心网络与区域资源建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152526 部门管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152527 部门年度计划与预算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152528 团队架构与人员发展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152529 团队培训与继任者计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152530 项目组合健康度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152531 业务与客户 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152532 客户开发与方案沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152533 竞标与报价管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152534 客户审计与商务接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152535 供应商治理与委外管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152536 行业会议与雇主品牌 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152537 质量体系与运营协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152538 跨部门资源整合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152539 有临床运营体系管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床监查员（职位码: JC-257QIWNVS4）| 2026-11-29 | 编码区间 SK152540~EXP152560 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 23条(新21+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152540', '监查访视执行', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152541', '机构与伦理沟通', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152542', '知情同意书版本管理', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152543', '研究者资质与授权核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152544', '中心关闭访视', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152545', '与研究者及CRC沟通', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152546', '源数据核查', '["SDV"]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152547', '方案依从性核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152548', '药物管理核查', '["IP管理核查"]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152549', '不良事件与SAE核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152550', '实验室样本核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152551', '设备与校准核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152552', '首要记录核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152553', '监查报告与跟进', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152554', '监查报告撰写', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152553', 4, 2, NULL),
  ('SK152555', '数据澄清与疑问管理', '["数据Query处理"]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152553', 4, 2, NULL),
  ('SK152556', '监查发现分级与跟进', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152553', 4, 2, NULL),
  ('SK152557', '远程与中心化监查配合', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152553', 4, 2, NULL),
  ('SK152558', '中心档案与TMF更新', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152553', 4, 2, NULL),
  ('SK152559', '方案与GCP培训保持', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('EXP152560', '有独立监查中心经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立监查十个以上中心且报告一次通过"}', '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152540 监查访视执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152541 机构与伦理沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152542 知情同意书版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152543 研究者资质与授权核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152544 中心关闭访视 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152545 与研究者及CRC沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152546 源数据核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152547 方案依从性核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152548 药物管理核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152549 不良事件与SAE核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152550 实验室样本核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152551 设备与校准核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152552 首要记录核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152553 监查报告与跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152554 监查报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152555 数据澄清与疑问管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152556 监查发现分级与跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152557 远程与中心化监查配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152558 中心档案与TMF更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152559 方案与GCP培训保持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152560 有独立监查中心经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 高级临床监查员（职位码: JC-281RK5XQRA）| 2026-11-29 | 编码区间 SK152561~EXP152582 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152561', '高阶监查', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152562', '基于风险的监查执行', '["RBM"]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152563', '疑难中心管理与整改', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152564', '质量趋势分析与预警', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152565', '欺诈与造假识别', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152566', '多中心一致性核查', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152567', '药物计数与依从性深度核查', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152568', '疑难SAE处理支持', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152569', '数据质量的中心化管理', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152570', '高风险治疗领域监查经验', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152571', '监查计划制定', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152572', '带教与升级支持', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152573', 'CRA新人带教与协访', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),
  ('SK152574', '复杂方案培训与解读', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),
  ('SK152575', '申办方质量沟通', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),
  ('SK152576', '中心稽查应对支持', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),
  ('SK152577', '稽查发现整改跟踪', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),
  ('SK152578', '中心启动包审核', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),
  ('SK152579', '中心绩效与入组支持', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),
  ('SK152580', '监查工具与模板优化', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),
  ('SK152581', '特殊安全性事件调查配合', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('EXP152582', '有带队或带教监查经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带教两名以上CRA独立上岗且项目质量合格"}', '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152561 高阶监查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152562 基于风险的监查执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152563 疑难中心管理与整改 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152564 质量趋势分析与预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152565 欺诈与造假识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152566 多中心一致性核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152567 药物计数与依从性深度核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152568 疑难SAE处理支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152569 数据质量的中心化管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152570 高风险治疗领域监查经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152571 监查计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152572 带教与升级支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152573 CRA新人带教与协访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152574 复杂方案培训与解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152575 申办方质量沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152576 中心稽查应对支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152577 稽查发现整改跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152578 中心启动包审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152579 中心绩效与入组支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152580 监查工具与模板优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152581 特殊安全性事件调查配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152582 有带队或带教监查经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床QA经理（职位码: JC-16IHW21RLQ）| 2026-11-29 | 编码区间 SK152583~EXP152605 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152583', '临床质量体系管理', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152584', '临床质量体系建设', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'MINED', 'SK152583', 4, 2, '[993000027]'),
  ('SK152585', '质量管理计划编制', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152583', 4, 2, NULL),
  ('SK152586', 'SOP与模板维护', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152583', 4, 2, NULL),
  ('SK152587', '质量指标与趋势报告', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152583', 4, 2, NULL),
  ('SK152588', '培训与质量文化推行', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152583', 4, 2, NULL),
  ('SK152589', 'GCP指导原则更新跟踪', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'MINED', 'SK152583', 4, 2, '[993000027]'),
  ('SK152590', '质量协议管理', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152583', 4, 2, NULL),
  ('SK152591', '稽查管理', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152592', '稽查计划与执行', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),
  ('SK152593', '中心稽查', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),
  ('SK152594', '供应商稽查', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),
  ('SK152595', '系统稽查', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),
  ('SK152596', '数据完整性稽查', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),
  ('SK152597', 'CAPA跟踪与关闭', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),
  ('SK152598', '偏差与质量事件调查', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),
  ('SK152599', '质量风险评级', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),
  ('SK152600', '检查与审计应对', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152601', '申办方与监管检查应对', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152600', 4, 2, NULL),
  ('SK152602', '客户质量审计接待', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152600', 4, 2, NULL),
  ('SK152603', '文件与记录合规审核', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152600', 4, 2, NULL),
  ('SK152604', '供应商资质与审计管理', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152600', 4, 2, NULL),
  ('EXP152605', '有临床质量体系与稽查经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过监管检查或客户稽查并顺利通过"}', '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152583', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152583 临床质量体系管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152585 质量管理计划编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152586 SOP与模板维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152587 质量指标与趋势报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152588 培训与质量文化推行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152590 质量协议管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152591 稽查管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152592 稽查计划与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152593 中心稽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152594 供应商稽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152595 系统稽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152596 数据完整性稽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152597 CAPA跟踪与关闭 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152598 偏差与质量事件调查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152599 质量风险评级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152600 检查与审计应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152601 申办方与监管检查应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152602 客户质量审计接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152603 文件与记录合规审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152604 供应商资质与审计管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152605 有临床质量体系与稽查经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床稽查员（职位码: JC-13IL0HF68V）| 2026-11-29 | 编码区间 SK152606~EXP152627 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152606', '稽查执行', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152607', '稽查方案制定', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152608', '现场稽查执行', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152609', '关键数据稽查抽样', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152610', '知情同意稽查', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152611', '药物管理稽查', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152612', '实验室与设备稽查', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152613', '远程稽查执行', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152614', '访谈技巧与沟通', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152615', '稽查证据收集规范', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152616', '高风险领域专项稽查', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152617', '系统与数据库稽查参与', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152618', '报告与整改', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152619', '稽查发现分级', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),
  ('SK152620', '稽查报告撰写', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),
  ('SK152621', '整改计划评审', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),
  ('SK152622', '整改验证与关闭', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),
  ('SK152623', '法规与指南对照分析', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'MINED', 'SK152618', 4, 2, '[993000027]'),
  ('SK152624', '稽查知识库维护', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),
  ('SK152625', '稽查跨部门协调', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),
  ('SK152626', '稽查与QA流程衔接', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),
  ('EXP152627', '有独立稽查项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成五个以上稽查项目并交付报告"}', '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152606 稽查执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152607 稽查方案制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152608 现场稽查执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152609 关键数据稽查抽样 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152610 知情同意稽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152611 药物管理稽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152612 实验室与设备稽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152613 远程稽查执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152614 访谈技巧与沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152615 稽查证据收集规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152616 高风险领域专项稽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152617 系统与数据库稽查参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152618 报告与整改 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152619 稽查发现分级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152620 稽查报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152621 整改计划评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152622 整改验证与关闭 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152624 稽查知识库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152625 稽查跨部门协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152626 稽查与QA流程衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152627 有独立稽查项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 现场QA助理工程师（职位码: JC-14NC5UKJKL）| 2026-11-29 | 编码区间 SK152628~EXP152649 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152628', '现场质量核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152629', '中心现场质量核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),
  ('SK152630', '受试者文件完整性核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),
  ('SK152631', '知情同意签署核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),
  ('SK152632', '药物储存现场核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),
  ('SK152633', '温度记录核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),
  ('SK152634', '实验室样本流程核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),
  ('SK152635', '数据录入现场核对', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),
  ('SK152636', '仪器与校准标签核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),
  ('SK152637', '访视时间线核对', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),
  ('SK152638', '方案版本核对', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),
  ('SK152639', '现场核查支持', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152640', '质量问题现场沟通', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),
  ('SK152641', '现场核查报告编写', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),
  ('SK152642', '现场培训支持', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),
  ('SK152643', '现场CAPA协助跟进', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),
  ('SK152644', '安全性事件文件核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),
  ('SK152645', '物资与文件清单核对', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),
  ('SK152646', 'TMF文件归档协助', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),
  ('SK152647', '与中心人员沟通协调', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),
  ('SK152648', '检查与稽查陪同', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),
  ('EXP152649', '有现场质量核查经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成十个以上中心现场质量核查并输出报告"}', '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152628 现场质量核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152629 中心现场质量核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152630 受试者文件完整性核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152631 知情同意签署核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152632 药物储存现场核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152633 温度记录核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152634 实验室样本流程核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152635 数据录入现场核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152636 仪器与校准标签核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152637 访视时间线核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152638 方案版本核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152639 现场核查支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152640 质量问题现场沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152641 现场核查报告编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152642 现场培训支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152643 现场CAPA协助跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152644 安全性事件文件核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152645 物资与文件清单核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152646 TMF文件归档协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152647 与中心人员沟通协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152648 检查与稽查陪同 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152649 有现场质量核查经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 生物统计师（职位码: JC-2LUHGVS3PE）| 2026-11-29 | 编码区间 SK152650~EXP152671 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152650', '试验设计统计', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),
  ('SK152651', '临床试验统计设计', '["样本量计算"]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),
  ('SK152652', '随机化方案设计', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),
  ('SK152653', '期中分析与DSMB支持', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),
  ('SK152654', '样本量再估算', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),
  ('SK152655', '建模与模拟应用', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),
  ('SK152656', '亚组与敏感性分析', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),
  ('SK152657', '统计分析', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),
  ('SK152658', '统计分析计划编制', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152659', '分析数据集定义', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152660', '假设检验与置信区间应用', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152661', 'TLF表格输出', '["表格图与listing输出"]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152662', 'SAS编程', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152663', 'R语言统计分析', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152664', 'SDTM数据集结构应用', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152665', '摘要与临床报告统计章节', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152666', '统计审评答复支持', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152667', '数据核查与医学编码协作', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152668', '与数据管理和医学沟通', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152669', '统计质量与可重复性核查', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),
  ('SK152670', '方法学文献跟踪', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),
  ('EXP152671', '有临床试验统计分析经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成一个项目的统计分析并交付临床报告统计部分"}', '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152650 试验设计统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152651 临床试验统计设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152652 随机化方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152653 期中分析与DSMB支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152654 样本量再估算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152655 建模与模拟应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152656 亚组与敏感性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152657 统计分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152658 统计分析计划编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152659 分析数据集定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152660 假设检验与置信区间应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152661 TLF表格输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152662 SAS编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152663 R语言统计分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152664 SDTM数据集结构应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152665 摘要与临床报告统计章节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152666 统计审评答复支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152667 数据核查与医学编码协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152668 与数据管理和医学沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152669 统计质量与可重复性核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152670 方法学文献跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152671 有临床试验统计分析经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 药物警戒专员（职位码: JC-1FYOZ9EM2B）| 2026-11-29 | 编码区间 SK152672~EXP152694 | 来源清单 [993000005] 药物警戒质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152672', '安全性数据处理', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),
  ('SK152673', '不良事件收集与随访', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'MINED', 'SK152672', 4, 2, '[993000005]'),
  ('SK152674', '个例报告处理', '["ICSR处理"]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152672', 4, 2, NULL),
  ('SK152675', '严重不良事件快速报告', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'MINED', 'SK152672', 4, 2, '[993000005]'),
  ('SK152676', 'MedDRA编码', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152672', 4, 2, NULL),
  ('SK152677', '安全性数据库操作', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152672', 4, 2, NULL),
  ('SK152678', '死亡与特殊事件个案讨论', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152672', 4, 2, NULL),
  ('SK152679', '阈值与汇总表管理', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152672', 4, 2, NULL),
  ('SK152680', '报告与信号', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),
  ('SK152681', '定期安全性报告撰写', '["PSUR PBRER撰写"]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),
  ('SK152682', '发展安全性更新报告支持', '["DSUR支持"]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),
  ('SK152683', '信号检测与管理', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),
  ('SK152684', '风险管理计划编制', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),
  ('SK152685', '文献安全性监测', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),
  ('SK152686', '上市后安全性研究支持', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),
  ('SK152687', '体系与合规', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),
  ('SK152688', '药物警戒体系文件维护', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'MINED', 'SK152687', 4, 2, '[993000005]'),
  ('SK152689', '法规时限跟踪管理', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152687', 4, 2, NULL),
  ('SK152690', '安全性数据交换与稽查配合', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152687', 4, 2, NULL),
  ('SK152691', '培训与安全性问答支持', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152687', 4, 2, NULL),
  ('SK152692', '质量标准与SLA执行', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152687', 4, 2, NULL),
  ('SK152693', '多方沟通与翻译协调', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152687', 4, 2, NULL),
  ('EXP152694', '有药物警戒操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"处理个例报告一百例以上且报告时限零超期"}', '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152672', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152672 安全性数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152674 个例报告处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152676 MedDRA编码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152677 安全性数据库操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152678 死亡与特殊事件个案讨论 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152679 阈值与汇总表管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152680 报告与信号 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152681 定期安全性报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152682 发展安全性更新报告支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152683 信号检测与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152684 风险管理计划编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152685 文献安全性监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152686 上市后安全性研究支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152687 体系与合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152689 法规时限跟踪管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152690 安全性数据交换与稽查配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152691 培训与安全性问答支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152692 质量标准与SLA执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152693 多方沟通与翻译协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152694 有药物警戒操作经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床药理经理（职位码: JC-130OSAIHMW）| 2026-11-29 | 编码区间 SK152695~EXP152717 | 来源清单 | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152695', '临床药理策略', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),
  ('SK152696', '临床药理研究策略制定', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('SK152697', 'PK研究方案设计', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('SK152698', '首次人体试验设计支持', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('SK152699', '食物影响与药物相互作用研究设计', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('SK152700', '特殊人群药代研究设计', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('SK152701', '剂量选择与暴露关系分析', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('SK152702', '临床药理指导原则跟踪', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('SK152703', 'PK分析与申报', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),
  ('SK152704', '群体药代分析管理', '["PopPK分析"]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152705', 'PK样本采集计划', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152706', '生物样品分析报告审核', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152707', '药代参数解读与报告', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152708', '建模仿真支持给药方案', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152709', '申报资料药理章节撰写', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152710', '与CDE药理审评沟通支持', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152711', '研究者手册药理章节支持', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152712', '与DMPK实验室协作', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152713', '生物分析供应商管理', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152714', '跨部门方案评审参与', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('SK152715', '统计与建模团队协作', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152716', '新药临床药理文献评估', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('EXP152717', '有临床药理研究经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过一个新药临床药理研究包的制定与交付"}', '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152695 临床药理策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152696 临床药理研究策略制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152697 PK研究方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152698 首次人体试验设计支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152699 食物影响与药物相互作用研究设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152700 特殊人群药代研究设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152701 剂量选择与暴露关系分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152702 临床药理指导原则跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152703 PK分析与申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152704 群体药代分析管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152705 PK样本采集计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152706 生物样品分析报告审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152707 药代参数解读与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152708 建模仿真支持给药方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152709 申报资料药理章节撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152710 与CDE药理审评沟通支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152711 研究者手册药理章节支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152712 与DMPK实验室协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152713 生物分析供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152714 跨部门方案评审参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152715 统计与建模团队协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152716 新药临床药理文献评估 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152717 有临床药理研究经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床试验CTA主管（职位码: JC-16F4ELLTX2）| 2026-11-29 | 编码区间 SK152718~EXP152739 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152718', '项目支持管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),
  ('SK152719', 'CTA工作分配与监督', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152720', '多项目优先级处理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152721', '团队培训与交接管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152722', '项目报表汇总', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152723', '会议组织与纪要', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152724', '项目系统录入与维护', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152725', '知识库与模板维护', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152726', '客户文件要求响应', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152727', '电子系统与工具应用', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152728', '文件与物资', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),
  ('SK152729', '立项文件收集与递交支持', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152730', '伦理递交文件管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152731', '合同与盖章流程跟踪', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152732', '试验物资与药品收发管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152733', '中心费用支付流程管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152734', '文件归档与TMF管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152735', '物资盘点与台账', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152736', '供应商文件收集', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152737', '报销与费用审核', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152738', '与机构伦理沟通协助', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('EXP152739', '有CTA团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理CTA小组半年以上且支持项目按期启动"}', '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152718 项目支持管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152719 CTA工作分配与监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152720 多项目优先级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152721 团队培训与交接管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152722 项目报表汇总 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152723 会议组织与纪要 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152724 项目系统录入与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152725 知识库与模板维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152726 客户文件要求响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152727 电子系统与工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152728 文件与物资 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152729 立项文件收集与递交支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152730 伦理递交文件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152731 合同与盖章流程跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152732 试验物资与药品收发管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152733 中心费用支付流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152734 文件归档与TMF管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152735 物资盘点与台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152736 供应商文件收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152737 报销与费用审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152738 与机构伦理沟通协助 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152739 有CTA团队管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床试验助理（职位码: JC-2N170RPOYG）| 2026-11-29 | 编码区间 SK152740~EXP152761 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152740', '行政与文件支持', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),
  ('SK152741', '研究文件收集与整理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('SK152742', '文件打印与版本控制', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('SK152743', '会议纪要与文件归档', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('SK152744', '培训记录整理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('SK152745', '电子邮箱与共享盘管理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('SK152746', '中心日常行政支持', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('SK152747', '与CRA到访接待配合', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('SK152748', '现场指引与访客管理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('SK152749', '仪器使用预约登记', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('SK152750', '受试者与物资支持', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),
  ('SK152751', '受试者预约与访视安排', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152752', '受试者报销与补偿处理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152753', '受试者补贴核算', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152754', '样本处理与运输单据准备', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152755', '试验物资领用登记', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152756', '试验药品清点协助', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152757', '数据录入协助', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152758', '沟通记录与电话跟进', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152759', '与研究者办公室沟通', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152760', '多项目任务优先级管理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('EXP152761', '有临床试验助理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"从事临床试验助理岗位满一年且无文件缺失事故"}', '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152740 行政与文件支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152741 研究文件收集与整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152742 文件打印与版本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152743 会议纪要与文件归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152744 培训记录整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152745 电子邮箱与共享盘管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152746 中心日常行政支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152747 与CRA到访接待配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152748 现场指引与访客管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152749 仪器使用预约登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152750 受试者与物资支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152751 受试者预约与访视安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152752 受试者报销与补偿处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152753 受试者补贴核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152754 样本处理与运输单据准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152755 试验物资领用登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152756 试验药品清点协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152757 数据录入协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152758 沟通记录与电话跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152759 与研究者办公室沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152760 多项目任务优先级管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152761 有临床试验助理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床协调员CRC（职位码: JC-33UKPCKX6）| 2026-11-29 | 编码区间 SK152762~EXP152781 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152762', '受试者管理', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),
  ('SK152763', '受试者招募与筛选', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152762', 4, 2, NULL),
  ('SK152764', '知情同意协助', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'MINED', 'SK152762', 4, 2, '[993000027]'),
  ('SK152765', '受试者依从性教育', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152762', 4, 2, NULL),
  ('SK152766', '受试者日志与卡片管理', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152762', 4, 2, NULL),
  ('SK152767', '竞争试验与受试者分流管理', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152762', 4, 2, NULL),
  ('SK152768', '中心执行', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),
  ('SK152769', '病历与源文件记录协助', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152770', '样本采集与处理执行', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152771', 'EDC数据录入', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152772', '药品接收储存与计数', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152773', '仪器设备管理与校准协助', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152774', '中心SOP与授权执行', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152775', '中心启动文件准备', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152776', '生物样本存储登记', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152777', '试验物资与耗材管理', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152778', '与研究者日常协作', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152779', '稽查与检查现场配合', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('SK152780', '多方案并行协调', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),
  ('EXP152781', '有CRC中心执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与两个以上项目的中心执行并受试者随访零超窗重大事故"}', '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152762 受试者管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152763 受试者招募与筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152765 受试者依从性教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152766 受试者日志与卡片管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152767 竞争试验与受试者分流管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152768 中心执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152769 病历与源文件记录协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152770 样本采集与处理执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152771 EDC数据录入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152772 药品接收储存与计数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152773 仪器设备管理与校准协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152774 中心SOP与授权执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152775 中心启动文件准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152776 生物样本存储登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152777 试验物资与耗材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152778 与研究者日常协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152779 稽查与检查现场配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152780 多方案并行协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152781 有CRC中心执行经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 体内药物分析助理研究员（职位码: JC-14PLLKMFXB）| 2026-11-29 | 编码区间 SK152782~EXP152802 | 来源清单 | 覆盖: 23条(新21+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152782', 'LC-MS方法开发', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152783', 'LC-MS/MS生物样品分析方法开发', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL),
  ('SK152784', '样品前处理方法优化', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL),
  ('SK152785', '内标与标准曲线制备', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL),
  ('SK152786', '基质效应与回收率评估', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL),
  ('SK152787', '残留与交叉污染控制', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL),
  ('SK152788', '样品分析', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152789', '分析批运行与数据处理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),
  ('SK152790', '复测与异常数据处理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),
  ('SK152791', '稳定性试验样品管理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),
  ('SK152792', '样品采集与运输管理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),
  ('SK152793', '样品库与留样管理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),
  ('SK152794', '质控样品平行制备', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),
  ('SK152795', '与药代团队协作', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),
  ('SK152796', '实验室支持', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152797', '色谱柱与仪器维护', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152796', 4, 2, NULL),
  ('SK152798', '仪器校准与性能检查', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152796', 4, 2, NULL),
  ('SK152799', 'GLP记录与文件管理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152796', 4, 2, NULL),
  ('SK152800', '试剂耗材领用管理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152796', 4, 2, NULL),
  ('SK152801', '文献方法调研', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL),
  ('EXP152802', '有生物样品分析方法经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过两个以上生物样品LC-MS方法开发与验证"}', '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152782 LC-MS方法开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152783 LC-MS/MS生物样品分析方法开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152784 样品前处理方法优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152785 内标与标准曲线制备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152786 基质效应与回收率评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152787 残留与交叉污染控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152788 样品分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152789 分析批运行与数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152790 复测与异常数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152791 稳定性试验样品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152792 样品采集与运输管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152793 样品库与留样管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152794 质控样品平行制备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152795 与药代团队协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152796 实验室支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152797 色谱柱与仪器维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152798 仪器校准与性能检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152799 GLP记录与文件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152800 试剂耗材领用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152801 文献方法调研 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152802 有生物样品分析方法经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 体外药代动力学研究员（职位码: JC-1JIVMS7VPW）| 2026-11-29 | 编码区间 SK152803~EXP152821 | 来源清单 | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152803', '体外ADME实验', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152804', '肝微粒体稳定性实验', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152805', '肝细胞稳定性实验', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152806', 'CYP酶表型鉴定实验', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152807', '时间依赖性抑制评估', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152808', '血浆蛋白结合实验', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152809', '透膜与转运体实验', '["Caco-2实验"]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152810', '代谢物鉴定协作', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152811', '温孵实验操作', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152812', '溶解度与脂溶性测定', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152813', '体外筛选支持', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152814', '化合物性质预测工具应用', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152813', 4, 2, NULL),
  ('SK152815', '体外数据处理与报告', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152813', 4, 2, NULL),
  ('SK152816', '化合物梯次筛选支持', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152813', 4, 2, NULL),
  ('SK152817', '酶抑制剂与诱导剂管理', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152813', 4, 2, NULL),
  ('SK152818', '批量化合物排产', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152813', 4, 2, NULL),
  ('SK152819', '生物分析实验室支持', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152820', '仪器日常维护与校准', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152819', 4, 2, NULL),
  ('EXP152821', '有体外药代实验经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成百个以上化合物体外ADME筛选"}', '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152803 体外ADME实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152804 肝微粒体稳定性实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152805 肝细胞稳定性实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152806 CYP酶表型鉴定实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152807 时间依赖性抑制评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152808 血浆蛋白结合实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152809 透膜与转运体实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152810 代谢物鉴定协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152811 温孵实验操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152812 溶解度与脂溶性测定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152813 体外筛选支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152814 化合物性质预测工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152815 体外数据处理与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152816 化合物梯次筛选支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152817 酶抑制剂与诱导剂管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152818 批量化合物排产 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152819 生物分析实验室支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152820 仪器日常维护与校准 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152821 有体外药代实验经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 体外药效研究员（职位码: JC-1FC0PLEHZY）| 2026-11-29 | 编码区间 SK152822~EXP152839 | 来源清单 | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152822', '药效筛选服务', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152823', '客户委托药效方案设计', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('SK152824', '细胞药效模型建立', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('SK152825', '细胞水平药效检测', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('SK152826', '耐药与联合用药评价', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('SK152827', '免疫药效评价实验', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('SK152828', '体外肿瘤模型平台使用', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('SK152829', '项目排期与多任务管理', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('SK152830', '报告与沟通', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152831', '药效数据统计处理', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152830', 4, 2, NULL),
  ('SK152832', '实验报告撰写', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152830', 4, 2, NULL),
  ('SK152833', '客户沟通与方案讨论', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152830', 4, 2, NULL),
  ('SK152834', '交付文件与客户模板适配', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152830', 4, 2, NULL),
  ('SK152835', '竞争服务机构方案对比', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152830', 4, 2, NULL),
  ('SK152836', '流式与蛋白印迹检测', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('SK152837', '细胞培养与模型维护', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('SK152838', '阳性药与对照品管理', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('EXP152839', '有体外药效服务项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付五十个以上委托药效项目并获客户认可"}', '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152822 药效筛选服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152823 客户委托药效方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152824 细胞药效模型建立 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152825 细胞水平药效检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152826 耐药与联合用药评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152827 免疫药效评价实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152828 体外肿瘤模型平台使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152829 项目排期与多任务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152830 报告与沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152831 药效数据统计处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152832 实验报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152833 客户沟通与方案讨论 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152834 交付文件与客户模板适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152835 竞争服务机构方案对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152836 流式与蛋白印迹检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152837 细胞培养与模型维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152838 阳性药与对照品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152839 有体外药效服务项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 毒性病理诊断研究员（职位码: JC-1HLU2YQ717）| 2026-11-29 | 编码区间 SK152840~EXP152861 | 来源清单 [993000028] 药物非临床研究质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152840', '毒理病理诊断', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152841', '试验动物解剖与取材', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('SK152842', 'HE病理判读', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('SK152843', '毒性病变诊断与分级', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('SK152844', '给药相关病变判读', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('SK152845', '肿瘤病变与诱发判定', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('SK152846', '免疫组化辅助诊断', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('SK152847', '特殊染色辅助诊断', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('SK152848', '电子显微镜病理应用', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('SK152849', '玻片复阅与同行评议', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('SK152850', '数字病理扫描应用', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('SK152851', '毒理试验支持', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152852', '非临床病理报告撰写', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152851', 4, 2, NULL),
  ('SK152853', '脏器系数与数据分析', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152851', 4, 2, NULL),
  ('SK152854', '与毒理团队沟通', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152851', 4, 2, NULL),
  ('SK152855', 'GLP病理档案管理', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'MINED', 'SK152851', 4, 2, '[993000028]'),
  ('SK152856', '安全性药理试验病理支持', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152851', 4, 2, NULL),
  ('SK152857', '毒理试验方案病理设计参与', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'MINED', 'SK152851', 4, 2, '[993000028]'),
  ('SK152858', '非临床研究指导原则跟踪', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'MINED', 'SK152851', 4, 2, '[993000028]'),
  ('SK152859', '病理技术员带教协作', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152851', 4, 2, NULL),
  ('SK152860', '石蜡切片与染色判读', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),
  ('EXP152861', '有毒性病理诊断经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成非临床研究病理诊断报告十份以上"}', '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152840 毒理病理诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152841 试验动物解剖与取材 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152842 HE病理判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152843 毒性病变诊断与分级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152844 给药相关病变判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152845 肿瘤病变与诱发判定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152846 免疫组化辅助诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152847 特殊染色辅助诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152848 电子显微镜病理应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152849 玻片复阅与同行评议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152850 数字病理扫描应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152851 毒理试验支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152852 非临床病理报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152853 脏器系数与数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152854 与毒理团队沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152856 安全性药理试验病理支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152859 病理技术员带教协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152860 石蜡切片与染色判读 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152861 有毒性病理诊断经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+医疗研发外包JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-104 医疗研发外包 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480071~EXP480078 | 来源清单 [998300001] | 覆盖: 临床运营/监查质量/数据统计药理/临床支持培训/DMPK药效毒理 5 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP152517 无行业限定通用词已列违规清单
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480071', '有研究中心启动到关闭全周期管理经验', '["研究中心全周期管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理3家以上研究中心从启动到关闭全流程"}', '["JC-11POE3YM3Q","JC-16DCMEXB6O"]', 'MINED', 'SK152468', 3, 2, '[998300001]'),
  ('EXP480072', '有EDC数据库建立与数据清理经验', '["EDC数据管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成1个以上项目EDC建库与数据清理锁库"}', '["JC-2LUHGVS3PE","JC-2N170RPOYG"]', 'MINED', 'SK152470', 3, 2, '[998300001]'),
  ('EXP480073', '有SAE上报与安全性报告撰写经验', '["SAE上报经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成10例以上SAE上报与安全性报告撰写"}', '["JC-1FYOZ9EM2B"]', 'MINED', 'SK152471', 3, 2, '[998300001]'),
  ('EXP480074', '有GCP稽查发现问题整改跟踪经验', '["GCP稽查整改经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导稽查问题清单整改跟踪闭环2个项目以上"}', '["JC-13IL0HF68V","JC-16IHW21RLQ"]', 'MINED', 'SK152469', 3, 2, '[998300001]'),
  ('EXP480075', '有伦理递交与机构立项跟进经验', '["伦理立项经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成5家以上机构伦理递交与立项跟进并获批"}', '["JC-2N170RPOYG","JC-33UKPCKX6"]', 'MINED', 'SK152471', 3, 2, '[998300001]'),
  ('EXP480076', '有受试者招募与保留策略执行经验', '["受试者招募经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行受试者招募计划并实现入组与保留率达标"}', '["JC-33UKPCKX6","JC-257QIWNVS4"]', 'MINED', 'SK152468', 3, 2, '[998300001]'),
  ('EXP480077', '有毒理学实验方案设计与GLP执行经验', '["毒理实验GLP经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与2项以上GLP毒理试验方案设计与执行"}', '["JC-1HLU2YQ717"]', 'MINED', 'SK152472', 3, 2, '[998300001]'),
  ('EXP480078', '有生物样品采集运输与冷链管理经验', '["生物样品冷链经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理生物样品采集与冷链运输流程满1年且样品合格率达标"}', '["JC-14PLLKMFXB","JC-1JIVMS7VPW"]', 'MINED', 'SK152472', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480071 有研究中心启动到关闭全周期管理经验 待人工复核
-- [REVIEW] EXP480072 有EDC数据库建立与数据清理经验 待人工复核
-- [REVIEW] EXP480073 有SAE上报与安全性报告撰写经验 待人工复核
-- [REVIEW] EXP480074 有GCP稽查发现问题整改跟踪经验 待人工复核
-- [REVIEW] EXP480075 有伦理递交与机构立项跟进经验 待人工复核
-- [REVIEW] EXP480076 有受试者招募与保留策略执行经验 待人工复核
-- [REVIEW] EXP480077 有毒理学实验方案设计与GLP执行经验 待人工复核
-- [REVIEW] EXP480078 有生物样品采集运输与冷链管理经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-104 医疗研发外包 技能树 | 2026-11-29 | N7 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+

-- =============================================================

-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK152467~SK152472 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK152468', '临床运营技能域', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q","JC-14LFQ33SMO","JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152467', 2, 2, NULL),
  ('SK152469', '临床监查与质量技能域', '[]', 'SKILL', NULL, '["JC-257QIWNVS4","JC-281RK5XQRA","JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152467', 2, 2, NULL),


  ('SK152471', '临床支持与培训技能域', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2","JC-2N170RPOYG","JC-33UKPCKX6"]', 'LLM_GEN', 'SK152467', 2, 2, NULL),
  ('SK152472', 'DMPK与药效毒理技能域', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB","JC-1JIVMS7VPW","JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152467', 2, 2, NULL);


-- [REVIEW] SK152467 医疗研发外包行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152468 临床运营技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152469 临床监查与质量技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152470 数据统计与药理技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152471 临床支持与培训技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152472 DMPK与药效毒理技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床项目经理（职位码: JC-11POE3YM3Q）| 2026-11-29 | 编码区间 SK152473~EXP152495 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152473', '项目启动管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),

  ('SK152474', '临床试验方案研读与启动准备', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'MINED', 'SK152473', 4, 2, '[993000027]'),

  ('SK152475', '中心筛选与立项管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152473', 4, 2, NULL),


  ('SK152477', '合同与预算谈判管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152473', 4, 2, NULL),
  ('SK152478', '项目启动会组织', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152473', 4, 2, NULL),


  ('SK152480', '入组进度管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152481', '监查计划审核', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'MINED', 'SK152479', 4, 2, '[993000027]'),


  ('SK152483', '申办方沟通与报告', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152484', '团队任务分配与考核', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),


  ('SK152486', '项目文件管理', '["TMF管理"]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152487', '药品与物资管理协调', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),


  ('SK152489', '统计分析与报告交付协调', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152490', '多中心项目协同管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),


  ('SK152492', '风险与问题升级处理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),
  ('SK152493', '项目亏损与工时管理', '[]', 'SKILL', NULL, '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152479', 4, 2, NULL),


  ('EXP152495', '有全程主导临床试验项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程主导过一个II期或III期临床试验项目交付"}', '["JC-11POE3YM3Q"]', 'LLM_GEN', 'SK152473', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK152475 中心筛选与立项管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152476 伦理递交与沟通协调 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152478 项目启动会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152479 执行与交付管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152482 项目里程碑与预算跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152483 申办方沟通与报告 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152485 质量事件与CAPA管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152486 项目文件管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152488 数据库锁定协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152489 统计分析与报告交付协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152490 多中心项目协同管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152491 结题与关闭中心管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152492 风险与问题升级处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152493 项目亏损与工时管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152494 客户满意度与续约支持 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152495 有全程主导临床试验项目经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床项目管理经理（职位码: JC-14LFQ33SMO）| 2026-11-29 | 编码区间 SK152496~EXP152517 | 来源清单 | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152496', '项目组合管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),

  ('SK152497', '多项目组合优先级管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),

  ('SK152498', '项目资源调配与冲突处理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),

  ('SK152499', '风险登记与缓解计划', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),

  ('SK152500', '变更与范围管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),

  ('SK152501', '干系人沟通计划', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),

  ('SK152502', '关键路径分析', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),

  ('SK152503', '项目复盘与经验库建设', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),

  ('SK152504', '多项目资源平衡模型', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),

  ('SK152505', '计划与成本控制', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),

  ('SK152506', '项目计划与甘特管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),

  ('SK152507', '项目周报与月报体系', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),

  ('SK152508', '成本核算与利润管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),

  ('SK152509', '中心启动周期优化', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),

  ('SK152510', '项目管理工具应用', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),
  ('SK152511', '质量与进度平衡决策', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),


  ('SK152513', '交接与人员更替管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL),
  ('SK152514', '培训矩阵与人员资质管理', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),


  ('SK152516', '项目文档模板与标准化', '[]', 'SKILL', NULL, '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152505', 4, 2, NULL),
COMMIT;


-- [REVIEW] SK152497 多项目组合优先级管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152498 项目资源调配与冲突处理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152500 变更与范围管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152501 干系人沟通计划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152503 项目复盘与经验库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152504 多项目资源平衡模型 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152506 项目计划与甘特管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152507 项目周报与月报体系 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152509 中心启动周期优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152510 项目管理工具应用 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152512 供应商与中心管理协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152513 交接与人员更替管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152515 申办方例会主持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152516 项目文档模板与标准化 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床运营高级经理（职位码: JC-16DCMEXB6O）| 2026-11-29 | 编码区间 SK152518~EXP152539 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152518', '运营体系建设', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),

  ('SK152519', '临床运营体系建设', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),

  ('SK152520', 'SOP体系与流程优化', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'MINED', 'SK152518', 4, 2, '[993000027]'),

  ('SK152521', '运营KPI体系设计', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),

  ('SK152522', '风险预警机制建设', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),

  ('SK152523', '数字化临床运营工具', '["CTMS系统应用"]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),

  ('SK152524', '项目问题治理委员会机制', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),

  ('SK152525', '中心网络与区域资源建设', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),

  ('SK152526', '部门管理', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),

  ('SK152527', '部门年度计划与预算', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152526', 4, 2, NULL),

  ('SK152528', '团队架构与人员发展', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152526', 4, 2, NULL),

  ('SK152529', '团队培训与继任者计划', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152526', 4, 2, NULL),

  ('SK152530', '项目组合健康度管理', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152526', 4, 2, NULL),

  ('SK152531', '业务与客户', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152468', 3, 2, NULL),

  ('SK152532', '客户开发与方案沟通', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152531', 4, 2, NULL),

  ('SK152533', '竞标与报价管理', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152531', 4, 2, NULL),

  ('SK152534', '客户审计与商务接待', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152531', 4, 2, NULL),

  ('SK152535', '供应商治理与委外管理', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152531', 4, 2, NULL),

  ('SK152536', '行业会议与雇主品牌', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152531', 4, 2, NULL),

  ('SK152537', '质量体系与运营协同', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL),

  ('SK152538', '跨部门资源整合', '[]', 'SKILL', NULL, '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152526', 4, 2, NULL),

  ('EXP152539', '有临床运营体系管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理临床运营部门两年以上并建立完整SOP体系"}', '["JC-16DCMEXB6O"]', 'LLM_GEN', 'SK152518', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152518 运营体系建设 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152519 临床运营体系建设 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152522 风险预警机制建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152523 数字化临床运营工具 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152525 中心网络与区域资源建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152526 部门管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152528 团队架构与人员发展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152529 团队培训与继任者计划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152531 业务与客户 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152532 客户开发与方案沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152534 客户审计与商务接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152535 供应商治理与委外管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152537 质量体系与运营协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152538 跨部门资源整合 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床监查员（职位码: JC-257QIWNVS4）| 2026-11-29 | 编码区间 SK152540~EXP152560 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 23条(新21+复用2) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK152541', '机构与伦理沟通', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152542', '知情同意书版本管理', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),


  ('SK152544', '中心关闭访视', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152545', '与研究者及CRC沟通', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),


  ('SK152547', '方案依从性核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),
  ('SK152548', '药物管理核查', '["IP管理核查"]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),

  ('SK152549', '不良事件与SAE核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),

  ('SK152550', '实验室样本核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),

  ('SK152551', '设备与校准核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),

  ('SK152552', '首要记录核查', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),

  ('SK152553', '监查报告与跟进', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),

  ('SK152554', '监查报告撰写', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152553', 4, 2, NULL),

  ('SK152555', '数据澄清与疑问管理', '["数据Query处理"]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152553', 4, 2, NULL),

  ('SK152556', '监查发现分级与跟进', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152553', 4, 2, NULL),

  ('SK152557', '远程与中心化监查配合', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152553', 4, 2, NULL),

  ('SK152558', '中心档案与TMF更新', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152553', 4, 2, NULL),

  ('SK152559', '方案与GCP培训保持', '[]', 'SKILL', NULL, '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL),

  ('EXP152560', '有独立监查中心经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立监查十个以上中心且报告一次通过"}', '["JC-257QIWNVS4"]', 'LLM_GEN', 'SK152540', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152540 监查访视执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152541 机构与伦理沟通 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152542 知情同意书版本管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152543 研究者资质与授权核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152544 中心关闭访视 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152545 与研究者及CRC沟通 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152546 源数据核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152547 方案依从性核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152548 药物管理核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152549 不良事件与SAE核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152550 实验室样本核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152551 设备与校准核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152552 首要记录核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152553 监查报告与跟进 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152555 数据澄清与疑问管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152556 监查发现分级与跟进 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152558 中心档案与TMF更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152559 方案与GCP培训保持 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 高级临床监查员（职位码: JC-281RK5XQRA）| 2026-11-29 | 编码区间 SK152561~EXP152582 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK152562', '基于风险的监查执行', '["RBM"]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152563', '疑难中心管理与整改', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),


  ('SK152565', '欺诈与造假识别', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152566', '多中心一致性核查', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),


  ('SK152568', '疑难SAE处理支持', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152569', '数据质量的中心化管理', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),


  ('SK152571', '监查计划制定', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),
  ('SK152572', '带教与升级支持', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),


  ('SK152574', '复杂方案培训与解读', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),
  ('SK152575', '申办方质量沟通', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),


  ('SK152577', '稽查发现整改跟踪', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),
  ('SK152578', '中心启动包审核', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),


  ('SK152580', '监查工具与模板优化', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL),

  ('SK152581', '特殊安全性事件调查配合', '[]', 'SKILL', NULL, '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152561', 4, 2, NULL),

  ('EXP152582', '有带队或带教监查经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带教两名以上CRA独立上岗且项目质量合格"}', '["JC-281RK5XQRA"]', 'LLM_GEN', 'SK152572', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152561 高阶监查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152562 基于风险的监查执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152563 疑难中心管理与整改 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152564 质量趋势分析与预警 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152565 欺诈与造假识别 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152566 多中心一致性核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152567 药物计数与依从性深度核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152568 疑难SAE处理支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152569 数据质量的中心化管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152570 高风险治疗领域监查经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152571 监查计划制定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152572 带教与升级支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152573 CRA新人带教与协访 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152574 复杂方案培训与解读 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152575 申办方质量沟通 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152576 中心稽查应对支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152577 稽查发现整改跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152578 中心启动包审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152579 中心绩效与入组支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152580 监查工具与模板优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152581 特殊安全性事件调查配合 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152582 有带队或带教监查经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床QA经理（职位码: JC-16IHW21RLQ）| 2026-11-29 | 编码区间 SK152583~EXP152605 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK152583', '临床质量体系管理', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),


  ('SK152585', '质量管理计划编制', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152583', 4, 2, NULL),
  ('SK152586', 'SOP与模板维护', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152583', 4, 2, NULL),


  ('SK152588', '培训与质量文化推行', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152583', 4, 2, NULL),
  ('SK152589', 'GCP指导原则更新跟踪', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'MINED', 'SK152583', 4, 2, '[993000027]'),


  ('SK152591', '稽查管理', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152592', '稽查计划与执行', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),


  ('SK152594', '供应商稽查', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),
  ('SK152595', '系统稽查', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),


  ('SK152597', 'CAPA跟踪与关闭', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),
  ('SK152598', '偏差与质量事件调查', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152591', 4, 2, NULL),


  ('SK152600', '检查与审计应对', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),
  ('SK152601', '申办方与监管检查应对', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152600', 4, 2, NULL),


  ('SK152603', '文件与记录合规审核', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152600', 4, 2, NULL),
  ('SK152604', '供应商资质与审计管理', '[]', 'SKILL', NULL, '["JC-16IHW21RLQ"]', 'LLM_GEN', 'SK152600', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK152583 临床质量体系管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152586 SOP与模板维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152587 质量指标与趋势报告 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152590 质量协议管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152591 稽查管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152592 稽查计划与执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152593 中心稽查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152594 供应商稽查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152595 系统稽查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152596 数据完整性稽查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152597 CAPA跟踪与关闭 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152598 偏差与质量事件调查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152599 质量风险评级 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152600 检查与审计应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152601 申办方与监管检查应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152602 客户质量审计接待 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152603 文件与记录合规审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152604 供应商资质与审计管理 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152605 有临床质量体系与稽查经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床稽查员（职位码: JC-13IL0HF68V）| 2026-11-29 | 编码区间 SK152606~EXP152627 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152606', '稽查执行', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),

  ('SK152607', '稽查方案制定', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),

  ('SK152608', '现场稽查执行', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),

  ('SK152609', '关键数据稽查抽样', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),

  ('SK152610', '知情同意稽查', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),

  ('SK152611', '药物管理稽查', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),

  ('SK152612', '实验室与设备稽查', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),

  ('SK152613', '远程稽查执行', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152614', '访谈技巧与沟通', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),


  ('SK152616', '高风险领域专项稽查', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),
  ('SK152617', '系统与数据库稽查参与', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152606', 4, 2, NULL),


  ('SK152619', '稽查发现分级', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),
  ('SK152620', '稽查报告撰写', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),


  ('SK152622', '整改验证与关闭', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),
  ('SK152623', '法规与指南对照分析', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'MINED', 'SK152618', 4, 2, '[993000027]'),


  ('SK152625', '稽查跨部门协调', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),
  ('SK152626', '稽查与QA流程衔接', '[]', 'SKILL', NULL, '["JC-13IL0HF68V"]', 'LLM_GEN', 'SK152618', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK152606 稽查执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152608 现场稽查执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152609 关键数据稽查抽样 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152611 药物管理稽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152612 实验室与设备稽查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152614 访谈技巧与沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152615 稽查证据收集规范 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152617 系统与数据库稽查参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152618 报告与整改 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152620 稽查报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152621 整改计划评审 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152624 稽查知识库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152625 稽查跨部门协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152626 稽查与QA流程衔接 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152627 有独立稽查项目经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 现场QA助理工程师（职位码: JC-14NC5UKJKL）| 2026-11-29 | 编码区间 SK152628~EXP152649 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152628', '现场质量核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),

  ('SK152629', '中心现场质量核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),

  ('SK152630', '受试者文件完整性核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),

  ('SK152631', '知情同意签署核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),

  ('SK152632', '药物储存现场核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),

  ('SK152633', '温度记录核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),

  ('SK152634', '实验室样本流程核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),

  ('SK152635', '数据录入现场核对', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),

  ('SK152636', '仪器与校准标签核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),

  ('SK152637', '访视时间线核对', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),

  ('SK152638', '方案版本核对', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL),

  ('SK152639', '现场核查支持', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152469', 3, 2, NULL),

  ('SK152640', '质量问题现场沟通', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),

  ('SK152641', '现场核查报告编写', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),

  ('SK152642', '现场培训支持', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),

  ('SK152643', '现场CAPA协助跟进', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),

  ('SK152644', '安全性事件文件核查', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),

  ('SK152645', '物资与文件清单核对', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),

  ('SK152646', 'TMF文件归档协助', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),

  ('SK152647', '与中心人员沟通协调', '[]', 'SKILL', NULL, '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152639', 4, 2, NULL),


  ('EXP152649', '有现场质量核查经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成十个以上中心现场质量核查并输出报告"}', '["JC-14NC5UKJKL"]', 'LLM_GEN', 'SK152628', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK152629 中心现场质量核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152630 受试者文件完整性核查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152632 药物储存现场核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152633 温度记录核查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152635 数据录入现场核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152636 仪器与校准标签核查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152638 方案版本核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152639 现场核查支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152641 现场核查报告编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152642 现场培训支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152644 安全性事件文件核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152645 物资与文件清单核对 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152647 与中心人员沟通协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152648 检查与稽查陪同 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 生物统计师（职位码: JC-2LUHGVS3PE）| 2026-11-29 | 编码区间 SK152650~EXP152671 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK152651', '临床试验统计设计', '["样本量计算"]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),
  ('SK152652', '随机化方案设计', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),

  ('SK152653', '期中分析与DSMB支持', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),

  ('SK152654', '样本量再估算', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),

  ('SK152655', '建模与模拟应用', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),

  ('SK152656', '亚组与敏感性分析', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),

  ('SK152657', '统计分析', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),

  ('SK152658', '统计分析计划编制', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152659', '分析数据集定义', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152660', '假设检验与置信区间应用', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152661', 'TLF表格输出', '["表格图与listing输出"]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152662', 'SAS编程', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152663', 'R语言统计分析', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152664', 'SDTM数据集结构应用', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152665', '摘要与临床报告统计章节', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152666', '统计审评答复支持', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152667', '数据核查与医学编码协作', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152668', '与数据管理和医学沟通', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152669', '统计质量与可重复性核查', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL),

  ('SK152670', '方法学文献跟踪', '[]', 'SKILL', NULL, '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152650', 4, 2, NULL),

  ('EXP152671', '有临床试验统计分析经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成一个项目的统计分析并交付临床报告统计部分"}', '["JC-2LUHGVS3PE"]', 'LLM_GEN', 'SK152657', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152650 试验设计统计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152651 临床试验统计设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152652 随机化方案设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152653 期中分析与DSMB支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152654 样本量再估算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152655 建模与模拟应用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152656 亚组与敏感性分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152658 统计分析计划编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152659 分析数据集定义 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152661 TLF表格输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152662 SAS编程 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152664 SDTM数据集结构应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152665 摘要与临床报告统计章节 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152667 数据核查与医学编码协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152668 与数据管理和医学沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152670 方法学文献跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152671 有临床试验统计分析经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK152672', '安全性数据处理', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),


  ('SK152674', '个例报告处理', '["ICSR处理"]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152672', 4, 2, NULL),
  ('SK152675', '严重不良事件快速报告', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'MINED', 'SK152672', 4, 2, '[993000005]'),


  ('SK152677', '安全性数据库操作', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152672', 4, 2, NULL),
  ('SK152678', '死亡与特殊事件个案讨论', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152672', 4, 2, NULL),


  ('SK152680', '报告与信号', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),
  ('SK152681', '定期安全性报告撰写', '["PSUR PBRER撰写"]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),


  ('SK152683', '信号检测与管理', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),
  ('SK152684', '风险管理计划编制', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),

  ('SK152685', '文献安全性监测', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),

  ('SK152686', '上市后安全性研究支持', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152680', 4, 2, NULL),

  ('SK152687', '体系与合规', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),

  ('SK152688', '药物警戒体系文件维护', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'MINED', 'SK152687', 4, 2, '[993000005]'),

  ('SK152689', '法规时限跟踪管理', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152687', 4, 2, NULL),

  ('SK152690', '安全性数据交换与稽查配合', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152687', 4, 2, NULL),

  ('SK152691', '培训与安全性问答支持', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152687', 4, 2, NULL),

  ('SK152692', '质量标准与SLA执行', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152687', 4, 2, NULL),

  ('SK152693', '多方沟通与翻译协调', '[]', 'SKILL', NULL, '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152687', 4, 2, NULL),

  ('EXP152694', '有药物警戒操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"处理个例报告一百例以上且报告时限零超期"}', '["JC-1FYOZ9EM2B"]', 'LLM_GEN', 'SK152672', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152672 安全性数据处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152674 个例报告处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152676 MedDRA编码 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152677 安全性数据库操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152678 死亡与特殊事件个案讨论 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152679 阈值与汇总表管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152680 报告与信号 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152681 定期安全性报告撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152682 发展安全性更新报告支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152683 信号检测与管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152684 风险管理计划编制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152685 文献安全性监测 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152686 上市后安全性研究支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152687 体系与合规 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152689 法规时限跟踪管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152690 安全性数据交换与稽查配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152691 培训与安全性问答支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152693 多方沟通与翻译协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152694 有药物警戒操作经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK152695', '临床药理策略', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),


  ('SK152697', 'PK研究方案设计', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('SK152698', '首次人体试验设计支持', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),


  ('SK152700', '特殊人群药代研究设计', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),
  ('SK152701', '剂量选择与暴露关系分析', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),


  ('SK152703', 'PK分析与申报', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152470', 3, 2, NULL),
  ('SK152704', '群体药代分析管理', '["PopPK分析"]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),


  ('SK152706', '生物样品分析报告审核', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152707', '药代参数解读与报告', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),


  ('SK152709', '申报资料药理章节撰写', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152710', '与CDE药理审评沟通支持', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),


  ('SK152712', '与DMPK实验室协作', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152713', '生物分析供应商管理', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),


  ('SK152715', '统计与建模团队协作', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152703', 4, 2, NULL),
  ('SK152716', '新药临床药理文献评估', '[]', 'SKILL', NULL, '["JC-130OSAIHMW"]', 'LLM_GEN', 'SK152695', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK152695 临床药理策略 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152696 临床药理研究策略制定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152697 PK研究方案设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152698 首次人体试验设计支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152699 食物影响与药物相互作用研究设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152700 特殊人群药代研究设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152701 剂量选择与暴露关系分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152702 临床药理指导原则跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152703 PK分析与申报 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152704 群体药代分析管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152705 PK样本采集计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152706 生物样品分析报告审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152707 药代参数解读与报告 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152708 建模仿真支持给药方案 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152709 申报资料药理章节撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152710 与CDE药理审评沟通支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152711 研究者手册药理章节支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152712 与DMPK实验室协作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152713 生物分析供应商管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152714 跨部门方案评审参与 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152715 统计与建模团队协作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152716 新药临床药理文献评估 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152717 有临床药理研究经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床试验CTA主管（职位码: JC-16F4ELLTX2）| 2026-11-29 | 编码区间 SK152718~EXP152739 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152718', '项目支持管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),


  ('SK152720', '多项目优先级处理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152721', '团队培训与交接管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),


  ('SK152723', '会议组织与纪要', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152724', '项目系统录入与维护', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),


  ('SK152726', '客户文件要求响应', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),
  ('SK152727', '电子系统与工具应用', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL),


  ('SK152729', '立项文件收集与递交支持', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152730', '伦理递交文件管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),


  ('SK152732', '试验物资与药品收发管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152733', '中心费用支付流程管理', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),


  ('SK152735', '物资盘点与台账', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('SK152736', '供应商文件收集', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),


  ('SK152738', '与机构伦理沟通协助', '[]', 'SKILL', NULL, '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152728', 4, 2, NULL),
  ('EXP152739', '有CTA团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理CTA小组半年以上且支持项目按期启动"}', '["JC-16F4ELLTX2"]', 'LLM_GEN', 'SK152718', 4, 2, NULL);


-- [REVIEW] SK152718 项目支持管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152719 CTA工作分配与监督 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152721 团队培训与交接管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152722 项目报表汇总 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152724 项目系统录入与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152725 知识库与模板维护 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152727 电子系统与工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152728 文件与物资 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152730 伦理递交文件管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152731 合同与盖章流程跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152732 试验物资与药品收发管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152733 中心费用支付流程管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152734 文件归档与TMF管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152735 物资盘点与台账 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152736 供应商文件收集 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152737 报销与费用审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152738 与机构伦理沟通协助 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152739 有CTA团队管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床试验助理（职位码: JC-2N170RPOYG）| 2026-11-29 | 编码区间 SK152740~EXP152761 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152740', '行政与文件支持', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),

  ('SK152741', '研究文件收集与整理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),

  ('SK152742', '文件打印与版本控制', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),

  ('SK152743', '会议纪要与文件归档', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),

  ('SK152744', '培训记录整理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),

  ('SK152745', '电子邮箱与共享盘管理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),

  ('SK152746', '中心日常行政支持', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),

  ('SK152747', '与CRA到访接待配合', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),

  ('SK152748', '现场指引与访客管理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),

  ('SK152749', '仪器使用预约登记', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),

  ('SK152750', '受试者与物资支持', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),

  ('SK152751', '受试者预约与访视安排', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152752', '受试者报销与补偿处理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),


  ('SK152754', '样本处理与运输单据准备', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152755', '试验物资领用登记', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),


  ('SK152757', '数据录入协助', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),
  ('SK152758', '沟通记录与电话跟进', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152750', 4, 2, NULL),


  ('SK152760', '多项目任务优先级管理', '[]', 'SKILL', NULL, '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL),
  ('EXP152761', '有临床试验助理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"从事临床试验助理岗位满一年且无文件缺失事故"}', '["JC-2N170RPOYG"]', 'LLM_GEN', 'SK152740', 4, 2, NULL);


-- [REVIEW] SK152740 行政与文件支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152741 研究文件收集与整理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152743 会议纪要与文件归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152744 培训记录整理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152746 中心日常行政支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152747 与CRA到访接待配合 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152749 仪器使用预约登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152750 受试者与物资支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152752 受试者报销与补偿处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152753 受试者补贴核算 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152755 试验物资领用登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152756 试验药品清点协助 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152758 沟通记录与电话跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152759 与研究者办公室沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP152761 有临床试验助理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 临床协调员CRC（职位码: JC-33UKPCKX6）| 2026-11-29 | 编码区间 SK152762~EXP152781 | 来源清单 [993000027] 药物临床试验质量管理规范(2020年第57号公告) | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152762', '受试者管理', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),

  ('SK152763', '受试者招募与筛选', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152762', 4, 2, NULL),

  ('SK152764', '知情同意协助', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'MINED', 'SK152762', 4, 2, '[993000027]'),

  ('SK152765', '受试者依从性教育', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152762', 4, 2, NULL),

  ('SK152766', '受试者日志与卡片管理', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152762', 4, 2, NULL),

  ('SK152767', '竞争试验与受试者分流管理', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152762', 4, 2, NULL),

  ('SK152768', '中心执行', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152471', 3, 2, NULL),

  ('SK152769', '病历与源文件记录协助', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152770', '样本采集与处理执行', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152771', 'EDC数据录入', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152772', '药品接收储存与计数', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152773', '仪器设备管理与校准协助', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152774', '中心SOP与授权执行', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152775', '中心启动文件准备', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152776', '生物样本存储登记', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152777', '试验物资与耗材管理', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152778', '与研究者日常协作', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152779', '稽查与检查现场配合', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('SK152780', '多方案并行协调', '[]', 'SKILL', NULL, '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL),

  ('EXP152781', '有CRC中心执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与两个以上项目的中心执行并受试者随访零超窗重大事故"}', '["JC-33UKPCKX6"]', 'LLM_GEN', 'SK152768', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152762 受试者管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152763 受试者招募与筛选 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152765 受试者依从性教育 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152766 受试者日志与卡片管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152768 中心执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152769 病历与源文件记录协助 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152771 EDC数据录入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152772 药品接收储存与计数 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152774 中心SOP与授权执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152775 中心启动文件准备 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152777 试验物资与耗材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152778 与研究者日常协作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152780 多方案并行协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152781 有CRC中心执行经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK152782', 'LC-MS方法开发', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),


  ('SK152784', '样品前处理方法优化', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL),
  ('SK152785', '内标与标准曲线制备', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL),


  ('SK152787', '残留与交叉污染控制', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL),
  ('SK152788', '样品分析', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),


  ('SK152790', '复测与异常数据处理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),
  ('SK152791', '稳定性试验样品管理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),


  ('SK152793', '样品库与留样管理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),
  ('SK152794', '质控样品平行制备', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),

  ('SK152795', '与药代团队协作', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152788', 4, 2, NULL),

  ('SK152796', '实验室支持', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),

  ('SK152797', '色谱柱与仪器维护', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152796', 4, 2, NULL),

  ('SK152798', '仪器校准与性能检查', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152796', 4, 2, NULL),

  ('SK152799', 'GLP记录与文件管理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152796', 4, 2, NULL),

  ('SK152800', '试剂耗材领用管理', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152796', 4, 2, NULL),

  ('SK152801', '文献方法调研', '[]', 'SKILL', NULL, '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL),

  ('EXP152802', '有生物样品分析方法经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过两个以上生物样品LC-MS方法开发与验证"}', '["JC-14PLLKMFXB"]', 'LLM_GEN', 'SK152782', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152782 LC-MS方法开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152783 LC-MS/MS生物样品分析方法开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152784 样品前处理方法优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152785 内标与标准曲线制备 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152786 基质效应与回收率评估 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152787 残留与交叉污染控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152788 样品分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152789 分析批运行与数据处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152790 复测与异常数据处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152791 稳定性试验样品管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152792 样品采集与运输管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152793 样品库与留样管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152794 质控样品平行制备 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152795 与药代团队协作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152796 实验室支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152797 色谱柱与仪器维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152798 仪器校准与性能检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152799 GLP记录与文件管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152800 试剂耗材领用管理 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP152802 有生物样品分析方法经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 体外药代动力学研究员（职位码: JC-1JIVMS7VPW）| 2026-11-29 | 编码区间 SK152803~EXP152821 | 来源清单 | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK152803', '体外ADME实验', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),
  ('SK152804', '肝微粒体稳定性实验', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),


  ('SK152806', 'CYP酶表型鉴定实验', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152807', '时间依赖性抑制评估', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),


  ('SK152809', '透膜与转运体实验', '["Caco-2实验"]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152810', '代谢物鉴定协作', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),


  ('SK152812', '溶解度与脂溶性测定', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL),
  ('SK152813', '体外筛选支持', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),


  ('SK152815', '体外数据处理与报告', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152813', 4, 2, NULL),
  ('SK152816', '化合物梯次筛选支持', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152813', 4, 2, NULL),


  ('SK152818', '批量化合物排产', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152813', 4, 2, NULL),
  ('SK152819', '生物分析实验室支持', '[]', 'SKILL', NULL, '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),


  ('EXP152821', '有体外药代实验经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成百个以上化合物体外ADME筛选"}', '["JC-1JIVMS7VPW"]', 'LLM_GEN', 'SK152803', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK152804 肝微粒体稳定性实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152805 肝细胞稳定性实验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152807 时间依赖性抑制评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152808 血浆蛋白结合实验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152809 透膜与转运体实验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152810 代谢物鉴定协作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152811 温孵实验操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152812 溶解度与脂溶性测定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152813 体外筛选支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152814 化合物性质预测工具应用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152815 体外数据处理与报告 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152816 化合物梯次筛选支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152817 酶抑制剂与诱导剂管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152818 批量化合物排产 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152819 生物分析实验室支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152820 仪器日常维护与校准 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152821 有体外药代实验经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-104 医疗研发外包 × 职位 体外药效研究员（职位码: JC-1FC0PLEHZY）| 2026-11-29 | 编码区间 SK152822~EXP152839 | 来源清单 | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152822', '药效筛选服务', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),

  ('SK152823', '客户委托药效方案设计', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),

  ('SK152824', '细胞药效模型建立', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),

  ('SK152825', '细胞水平药效检测', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),

  ('SK152826', '耐药与联合用药评价', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),

  ('SK152827', '免疫药效评价实验', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),

  ('SK152828', '体外肿瘤模型平台使用', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),

  ('SK152829', '项目排期与多任务管理', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),

  ('SK152830', '报告与沟通', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),

  ('SK152831', '药效数据统计处理', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152830', 4, 2, NULL),


  ('SK152833', '客户沟通与方案讨论', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152830', 4, 2, NULL),
  ('SK152834', '交付文件与客户模板适配', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152830', 4, 2, NULL),


  ('SK152836', '流式与蛋白印迹检测', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),
  ('SK152837', '细胞培养与模型维护', '[]', 'SKILL', NULL, '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL),


  ('EXP152839', '有体外药效服务项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付五十个以上委托药效项目并获客户认可"}', '["JC-1FC0PLEHZY"]', 'LLM_GEN', 'SK152822', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK152823 客户委托药效方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152824 细胞药效模型建立 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152826 耐药与联合用药评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152827 免疫药效评价实验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152829 项目排期与多任务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152830 报告与沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152832 实验报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152833 客户沟通与方案讨论 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152835 竞争服务机构方案对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152836 流式与蛋白印迹检测 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152838 阳性药与对照品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152839 有体外药效服务项目经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152840', '毒理病理诊断', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),

  ('SK152841', '试验动物解剖与取材', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('SK152842', 'HE病理判读', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('SK152843', '毒性病变诊断与分级', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('SK152844', '给药相关病变判读', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('SK152845', '肿瘤病变与诱发判定', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('SK152846', '免疫组化辅助诊断', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('SK152847', '特殊染色辅助诊断', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('SK152848', '电子显微镜病理应用', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('SK152849', '玻片复阅与同行评议', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('SK152850', '数字病理扫描应用', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('SK152851', '毒理试验支持', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152472', 3, 2, NULL),

  ('SK152852', '非临床病理报告撰写', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152851', 4, 2, NULL),

  ('SK152853', '脏器系数与数据分析', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152851', 4, 2, NULL),

  ('SK152854', '与毒理团队沟通', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152851', 4, 2, NULL),

  ('SK152855', 'GLP病理档案管理', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'MINED', 'SK152851', 4, 2, '[993000028]'),

  ('SK152856', '安全性药理试验病理支持', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152851', 4, 2, NULL),

  ('SK152857', '毒理试验方案病理设计参与', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'MINED', 'SK152851', 4, 2, '[993000028]'),

  ('SK152858', '非临床研究指导原则跟踪', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'MINED', 'SK152851', 4, 2, '[993000028]'),

  ('SK152859', '病理技术员带教协作', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152851', 4, 2, NULL),

  ('SK152860', '石蜡切片与染色判读', '[]', 'SKILL', NULL, '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL),

  ('EXP152861', '有毒性病理诊断经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成非临床研究病理诊断报告十份以上"}', '["JC-1HLU2YQ717"]', 'LLM_GEN', 'SK152840', 4, 2, NULL);

COMMIT;


-- [REVIEW] SK152841 试验动物解剖与取材 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152842 HE病理判读 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152844 给药相关病变判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152845 肿瘤病变与诱发判定 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152847 特殊染色辅助诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152848 电子显微镜病理应用 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152850 数字病理扫描应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152851 毒理试验支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152853 脏器系数与数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152854 与毒理团队沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152859 病理技术员带教协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152860 石蜡切片与染色判读 | LLM_GEN 待人工补充来源


-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+医疗研发外包JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-104 医疗研发外包 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480071~EXP480078 | 来源清单 [998300001] | 覆盖: 临床运营/监查质量/数据统计药理/临床支持培训/DMPK药效毒理 5 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP152517 无行业限定通用词已列违规清单


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('EXP480071', '有研究中心启动到关闭全周期管理经验', '["研究中心全周期管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理3家以上研究中心从启动到关闭全流程"}', '["JC-11POE3YM3Q","JC-16DCMEXB6O"]', 'MINED', 'SK152468', 3, 2, '[998300001]'),
  ('EXP480072', '有EDC数据库建立与数据清理经验', '["EDC数据管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成1个以上项目EDC建库与数据清理锁库"}', '["JC-2LUHGVS3PE","JC-2N170RPOYG"]', 'MINED', 'SK152470', 3, 2, '[998300001]'),


  ('EXP480074', '有GCP稽查发现问题整改跟踪经验', '["GCP稽查整改经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导稽查问题清单整改跟踪闭环2个项目以上"}', '["JC-13IL0HF68V","JC-16IHW21RLQ"]', 'MINED', 'SK152469', 3, 2, '[998300001]'),
  ('EXP480075', '有伦理递交与机构立项跟进经验', '["伦理立项经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成5家以上机构伦理递交与立项跟进并获批"}', '["JC-2N170RPOYG","JC-33UKPCKX6"]', 'MINED', 'SK152471', 3, 2, '[998300001]'),


  ('EXP480077', '有毒理学实验方案设计与GLP执行经验', '["毒理实验GLP经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与2项以上GLP毒理试验方案设计与执行"}', '["JC-1HLU2YQ717"]', 'MINED', 'SK152472', 3, 2, '[998300001]'),

  ('EXP480078', '有生物样品采集运输与冷链管理经验', '["生物样品冷链经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理生物样品采集与冷链运输流程满1年且样品合格率达标"}', '["JC-14PLLKMFXB","JC-1JIVMS7VPW"]', 'MINED', 'SK152472', 3, 2, '[998300001]');

COMMIT;

-- [REVIEW] EXP480071 有研究中心启动到关闭全周期管理经验 待人工复核

-- [REVIEW] EXP480072 有EDC数据库建立与数据清理经验 待人工复核

-- [REVIEW] EXP480073 有SAE上报与安全性报告撰写经验 待人工复核

-- [REVIEW] EXP480074 有GCP稽查发现问题整改跟踪经验 待人工复核

-- [REVIEW] EXP480075 有伦理递交与机构立项跟进经验 待人工复核

-- [REVIEW] EXP480076 有受试者招募与保留策略执行经验 待人工复核

-- [REVIEW] EXP480077 有毒理学实验方案设计与GLP执行经验 待人工复核

-- [REVIEW] EXP480078 有生物样品采集运输与冷链管理经验 待人工复核


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP152517', '有多项目并行管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"同时管理三个以上临床试验项目并按期交付"}', '["JC-14LFQ33SMO"]', 'LLM_GEN', 'SK152496', 4, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
