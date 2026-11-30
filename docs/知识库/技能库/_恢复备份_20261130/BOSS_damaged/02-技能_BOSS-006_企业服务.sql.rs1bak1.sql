-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-006 企业服务 技能树 | 2026-11-29 | 新架构 Agent N2 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- =============================================================
-- BATCH: 行业 BOSS-006 企业服务 × 职位 税务专员/助理（职位码: 51-2OTW4PDMV2）| 2026-11-29 | 编码区间 SK034001~SK034022 | 来源清单 - | 覆盖: 新建22词复用2词，税务申报与发票管理 | 缺口: 税务筹划深案留经理批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034001', '财税与会计服务', '[]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034002', '纳税申报与税款缴纳', '["纳税申报"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034003', '增值税与所得税申报', '["增值税申报"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034004', '发票开具与认证管理', '["发票管理"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034005', '税务台账与档案管理', '["税务台账"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034006', '税收优惠政策申请', '["优惠政策申请"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034007', '税务异常与更正申报', '["更正申报"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034008', '个税代扣代缴核算', '["个税核算"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('TOL034009', '税务系统操作', '["电子税务局"]', 'TOOL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034010', '税负分析与预警', '["税负分析"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034011', '税务资料报送与年检', '["资料报送"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034012', '店铺运营与活动推广', '[]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034013', '合规与发票税务协同', '["税务协同","合规管理"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034012', 2, 2, NULL),
  ('SK034014', '数据分析与生意诊断', '[]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL034015', 'Excel数据透视分析', '["透视表","Excel"]', 'TOOL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034014', 2, 2, NULL),
  ('SK034016', '客户服务与售后', '[]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034017', '客诉升级处理', '["客诉升级","疑难客诉"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034016', 2, 2, NULL),
  ('EXP034018', '有纳税申报全流程实操经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立完成月度与年度申报","无逾期记录"]}', '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034019', '税收缴款书与完税证明管理', '["完税证明"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034020', '印花税与附加税申报', '["印花税申报"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034021', '税务自查与补税处理', '["税务自查"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034022', '税收协定与跨境扣缴基础', '["跨境扣缴"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034001 财税与会计服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034002 纳税申报与税款缴纳 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034003 增值税与所得税申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034004 发票开具与认证管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034005 税务台账与档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034006 税收优惠政策申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034007 税务异常与更正申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034008 个税代扣代缴核算 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL034009 税务系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034010 税负分析与预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034011 税务资料报送与年检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034012 店铺运营与活动推广 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034013 合规与发票税务协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034014 数据分析与生意诊断 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] TOL034015 Excel数据透视分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034016 客户服务与售后 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034017 客诉升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034018 有纳税申报全流程实操经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034019 税收缴款书与完税证明管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034020 印花税与附加税申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034021 税务自查与补税处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034022 税收协定与跨境扣缴基础 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 税务外勤会计（职位码: FJ-HB4XON69D）| 2026-11-29 | 编码区间 SK034023~SK034037 | 来源清单 - | 覆盖: 新建15词复用5词，外勤财税办理与工商事务 | 缺口: 复杂税务事项留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034023', '工商注册与变更办理', '["工商变更"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034024', '税务报到与银行开户协同', '["税务报到"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034025', '凭证整理与装订归档', '["凭证归档"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034026', '发票申领与验旧', '["发票申领"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034027', '社保公积金开户办理', '["社保开户"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034028', '国地税报到与三方协议', '["三方协议"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034029', '工商年报与公示', '["工商年报"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034030', '外勤路线与政务大厅办理', '["政务办理"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034031', '资料收集与客户对接', '["资料收集"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('EXP034032', '有代理记账外勤全流程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["熟悉代办流程","多家户办理经验"]}', '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034033', '刻章与银行预约开户', '["刻章开户"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034034', '残保金与工会经费申报', '["残保金申报"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034035', '执照年报与地址异常处理', '["地址异常处理"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034036', '进销项发票勾选认证', '["发票勾选认证"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034037', '客户票据交接清单', '["票据交接"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034023 工商注册与变更办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034024 税务报到与银行开户协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034025 凭证整理与装订归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034026 发票申领与验旧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034027 社保公积金开户办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034028 国地税报到与三方协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034029 工商年报与公示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034030 外勤路线与政务大厅办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034031 资料收集与客户对接 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034032 有代理记账外勤全流程经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034033 刻章与银行预约开户 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034034 残保金与工会经费申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034035 执照年报与地址异常处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034036 进销项发票勾选认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034037 客户票据交接清单 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 审计（职位码: FJ-2H5Z46TT3B）| 2026-11-29 | 编码区间 SK034038~SK034053 | 来源清单 - | 覆盖: 新建16词复用4词，审计执行与底稿编制 | 缺口: IPO审计留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034038', '审计计划与程序执行', '["审计程序"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034039', '审计底稿编制', '["底稿编制"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034040', '凭证抽查与函证', '["凭证抽查","函证"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034041', '货币资金与往来科目审计', '["科目审计"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034042', '存货与固定资产盘点', '["资产盘点"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034043', '内部控制测试', '["内控测试"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034044', '审计调整与沟通', '["审计调整"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034045', '审计报告初稿撰写', '["报告初稿"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034046', '风险识别与重要性水平', '["风险识别"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034047', '抽样方法应用', '["审计抽样"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('EXP034048', '有年报审计现场执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过年报审计外勤","底稿经复核通过"]}', '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034049', '收入与成本截止性测试', '["截止性测试"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034050', '关联方与关联交易核查', '["关联交易核查"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034051', '或有事项与期后事项检查', '["期后事项"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034052', '审计证据评价与汇总', '["证据评价"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034053', '税务数据核对', '[]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034038 审计计划与程序执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034039 审计底稿编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034040 凭证抽查与函证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034041 货币资金与往来科目审计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034042 存货与固定资产盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034043 内部控制测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034044 审计调整与沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034045 审计报告初稿撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034046 风险识别与重要性水平 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034047 抽样方法应用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034048 有年报审计现场执行经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034049 收入与成本截止性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034050 关联方与关联交易核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034051 或有事项与期后事项检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034052 审计证据评价与汇总 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034053 税务数据核对 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 审计经理/主管（职位码: 51-872I24V4F）| 2026-11-29 | 编码区间 SK034054~SK034072 | 来源清单 - | 覆盖: 新建19词复用1词，审计项目统筹与质量控制 | 缺口: 集团内审体系留总监批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034054', '审计项目计划与分工', '["项目计划"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034055', '审计方案与风险评估', '["审计方案"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034056', '底稿复核与质量把关', '["底稿复核"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034057', '审计报告审定与沟通', '["报告审定"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034058', '整改跟踪与内控建议', '["整改跟踪"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034059', '舞弊风险识别', '["舞弊识别"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034060', '团队带教与考核', '["团队管理","下属带教"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034012', 2, 2, NULL),
  ('SK034061', '客户关系与收费管理', '["客户关系"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034062', '准则更新与培训宣贯', '["准则宣贯"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034063', '项目进度与成本控制', '["项目成本控制"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034064', '经营分析与预算编制', '["经营分析","预算编制"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034014', 2, 2, NULL),
  ('EXP034065', '有审计项目带队与签发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["带队完成多项目","报告获合伙人签发"]}', '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034066', '审计资质与独立性管理', '["独立性管理"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034067', '行业风险研究与案例库', '["行业风险研究"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034068', '与治理层沟通报告', '["治理层沟通"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034069', '项目复核排期与人力平衡', '["复核排期"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034070', '新准则差异评估', '["新准则评估"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('TOL034071', '审计软件与底稿平台管理', '["底稿平台管理"]', 'TOOL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034072', '质量控制复核制度执行', '["质控制度执行"]', 'SKILL', NULL, '["51-872I24V4F"]', 'LLM_GEN', 'SK034001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034054 审计项目计划与分工 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034055 审计方案与风险评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034056 底稿复核与质量把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034057 审计报告审定与沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034058 整改跟踪与内控建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034059 舞弊风险识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034060 团队带教与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034061 客户关系与收费管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034062 准则更新与培训宣贯 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034063 项目进度与成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034064 经营分析与预算编制 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034065 有审计项目带队与签发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034066 审计资质与独立性管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034067 行业风险研究与案例库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034068 与治理层沟通报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034069 项目复核排期与人力平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034070 新准则差异评估 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL034071 审计软件与底稿平台管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034072 质量控制复核制度执行 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 财务咨询顾问（职位码: FJ-CD3BKRPJC）| 2026-11-29 | 编码区间 SK034073~EXP034087 | 来源清单 - | 覆盖: 新建15词复用5词，财务体系咨询与方案落地 | 缺口: 投融资财务顾问留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034073', '财务诊断与问题清单', '["财务诊断"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034074', '财务制度与流程设计', '["制度流程设计"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034075', '预算体系搭建', '["预算体系"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034076', '成本核算方案设计', '["成本核算方案"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034077', '资金管理方案', '[]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034078', '财务报表分析报告', '["报表分析"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034079', '财务信息化选型建议', '["信息化选型"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034080', '方案宣讲与汇报', '["方案汇报"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034081', '项目交付与验收', '["交付验收"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('EXP034082', '有财务咨询项目交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主导过财务咨询项目","有客户验收记录"]}', '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034083', '股权与分红机制建议', '["分红机制建议"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034084', '内控与授权审批设计', '["授权审批设计"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034085', '财务团队组织建议', '["财务组织建议"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034086', '业财一体化方案', '["业财一体化"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('EXP034087', '有管理报表体系交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["交付过管理报表体系","客户续约或转介绍"]}', '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034073 财务诊断与问题清单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034074 财务制度与流程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034075 预算体系搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034076 成本核算方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034077 资金管理方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034078 财务报表分析报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034079 财务信息化选型建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034080 方案宣讲与汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034081 项目交付与验收 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034082 有财务咨询项目交付经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034083 股权与分红机制建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034084 内控与授权审批设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034085 财务团队组织建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034086 业财一体化方案 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034087 有管理报表体系交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 法务（职位码: 51-1SWGSPQL56）| 2026-11-29 | 编码区间 SK034088~SK034105 | 来源清单 - | 覆盖: 新建18词复用4词，合同审查与基础法律事务 | 缺口: 诉讼深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034088', '法律与合规服务', '[]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034089', '合同起草与审查', '["合同审查"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034090', '合同用印与归档管理', '["合同归档"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034091', '法律咨询与意见书', '["法律意见"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034092', '劳动用工合规审查', '["用工合规"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034093', '纠纷函件与催告', '["催告函"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034094', '诉讼与仲裁协助', '["诉讼协助"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034095', '公司章程与决议文件', '["章程决议"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034096', '资质证照合规检查', '["证照合规"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034097', '知识产权基础保护', '["知产保护"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034098', '法律法规更新跟踪', '["法规跟踪"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034099', '合规培训宣导', '["合规培训"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('EXP034100', '有合同审查量与零重大纠纷记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["年度审查合同数百份","无重大法律风险事件"]}', '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034101', '数据合规与个人信息保护', '["数据合规"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034102', '经销商与渠道协议审查', '["渠道协议审查"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034103', '印章证照管理制度', '["印章证照制度"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034104', '对外声明与律师函', '["律师函"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034105', '法律纠纷台账与复盘', '["纠纷台账"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034088', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034088 法律与合规服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034089 合同起草与审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034090 合同用印与归档管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034091 法律咨询与意见书 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034092 劳动用工合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034093 纠纷函件与催告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034094 诉讼与仲裁协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034095 公司章程与决议文件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034096 资质证照合规检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034097 知识产权基础保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034098 法律法规更新跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034099 合规培训宣导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034100 有合同审查量与零重大纠纷记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034101 数据合规与个人信息保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034102 经销商与渠道协议审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034103 印章证照管理制度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034104 对外声明与律师函 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034105 法律纠纷台账与复盘 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 法务经理（职位码: 51-1T0Z02JJDQ）| 2026-11-29 | 编码区间 SK034106~SK034122 | 来源清单 - | 覆盖: 新建17词复用3词，法务体系管理与风险统筹 | 缺口: 上市合规留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034106', '法务体系与流程建设', '["法务体系"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034107', '重大合同谈判支持', '["合同谈判支持"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034108', '诉讼仲裁统筹', '["诉讼统筹"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034109', '合规体系与制度建设', '["合规体系"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034110', '对外部律师的管理', '["外聘律师管理"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034111', '法律风险预警机制', '["风险预警"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034112', '知识产权布局管理', '["知产布局"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034113', '投资并购法律支持', '["并购法务支持"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034114', '法务团队管理', '["团队管理"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034115', '高管法律咨询支持', '["高管咨询支持"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('EXP034116', '有法务团队管理与重大案件经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["管理过法务团队","有重大案件处置经历"]}', '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034117', '法务预算与费用控制', '["法务预算"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034118', '合规培训体系', '[]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034119', '重大决策法律论证', '["法律论证"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034120', '出海合规与涉外合同', '["涉外合规"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034121', '监管问询与整改应对', '["监管应对"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034122', '法务KPI与案件台账', '["案件台账"]', 'SKILL', NULL, '["51-1T0Z02JJDQ"]', 'LLM_GEN', 'SK034088', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034106 法务体系与流程建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034107 重大合同谈判支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034108 诉讼仲裁统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034109 合规体系与制度建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034110 对外部律师的管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034111 法律风险预警机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034112 知识产权布局管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034113 投资并购法律支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034114 法务团队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034115 高管法律咨询支持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034116 有法务团队管理与重大案件经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034117 法务预算与费用控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034118 合规培训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034119 重大决策法律论证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034120 出海合规与涉外合同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034121 监管问询与整改应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034122 法务KPI与案件台账 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 知识产权律师（职位码: 51-WBY76JXU0）| 2026-11-29 | 编码区间 SK034123~SK034139 | 来源清单 - | 覆盖: 新建17词复用3词，知产诉讼与非诉法律服务 | 缺口: 海外知产留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034123', '商标侵权分析与维权', '["商标维权"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034124', '专利侵权分析与诉讼', '["专利诉讼"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034125', '著作权纠纷处理', '["著作权纠纷"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034126', '知产合同起草审查', '["知产合同"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034127', '知产布局与申请建议', '["知产布局"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034128', '无效宣告与答辩', '["无效宣告"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034129', '证据保全与公证', '["证据保全"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034130', '知识产权海关备案', '["海关备案"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034131', '侵权索赔与和解谈判', '["和解谈判"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034132', '客户法律意见出具', '["法律意见"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('TOL034133', '知产检索与分析工具', '["知产检索工具"]', 'TOOL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('EXP034134', '有知产诉讼代理与胜诉案例', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["代理过知产诉讼","有胜诉或和解案例"]}', '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034135', '商业秘密保护方案', '["商业秘密保护"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034136', '域名与不正当竞争纠纷', '["不正当竞争纠纷"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034137', '知识产权尽职调查', '["知产尽调"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034138', '许可与转让谈判支持', '["许可转让谈判"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL),
  ('SK034139', '知识产权贯标辅导', '["知产贯标"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034088', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034123 商标侵权分析与维权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034124 专利侵权分析与诉讼 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034125 著作权纠纷处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034126 知产合同起草审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034127 知产布局与申请建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034128 无效宣告与答辩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034129 证据保全与公证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034130 知识产权海关备案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034131 侵权索赔与和解谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034132 客户法律意见出具 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL034133 知产检索与分析工具 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034134 有知产诉讼代理与胜诉案例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034135 商业秘密保护方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034136 域名与不正当竞争纠纷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034137 知识产权尽职调查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034138 许可与转让谈判支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034139 知识产权贯标辅导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 猎头顾问（职位码: FJ-24GV3IW2UU）| 2026-11-29 | 编码区间 SK034140~SK034157 | 来源清单 [970000008] 企业人力资源管理师国家职业技能标准（2019年修订） | 人力资源社会保障部 | http://jshrss.jiangsu.gov.cn/art/2022/5/19/art_85534_10454317.html | 覆盖: 新建18词复用3词，中高端人才寻访与交付 | 缺口: 高管寻访深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034140', '人力资源服务', '[]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034141', '职位需求分析与画像', '["职位画像"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034142', '寻访渠道与mapping', '["人才地图"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034143', '候选人搜寻与cold call', '["候选人搜寻"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'STANDARD', 'SK034140', 2, 2, '[970000008]'),
  ('SK034144', '简历筛选与推荐报告', '["推荐报告"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034145', '面试安排与辅导', '["面试辅导"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034146', 'offer谈判与薪酬建议', '["offer谈判"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034147', '背景调查与保用期跟进', '["背景调查"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034148', '客户开发与职位获取', '["客户开发"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034149', '候选人数据库维护', '["人才库维护"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034150', '行业动态与薪酬调研', '["薪酬调研"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('EXP034151', '有猎头成单与保用期通过经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有成单案例","保用期内通过率达标"]}', '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034152', '行业人才趋势报告', '["人才趋势报告"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034153', '多轮面试协调与反馈', '["面试协调"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034154', '离职辅导与到岗跟进', '["到岗跟进"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034155', '客户拜访与职位签约', '["职位签约"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034156', '团队业绩与回款跟进', '["业绩回款"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034157', '招聘面试与用人评估', '["用人评估","面试"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034012', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034140 人力资源服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034141 职位需求分析与画像 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034142 寻访渠道与mapping | LLM_GEN 待人工补充来源
-- [REVIEW] SK034144 简历筛选与推荐报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034145 面试安排与辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034146 offer谈判与薪酬建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034147 背景调查与保用期跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034148 客户开发与职位获取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034149 候选人数据库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034150 行业动态与薪酬调研 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034151 有猎头成单与保用期通过经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034152 行业人才趋势报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034153 多轮面试协调与反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034154 离职辅导与到岗跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034155 客户拜访与职位签约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034156 团队业绩与回款跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034157 招聘面试与用人评估 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 招聘专员/助理（职位码: 51-1SYKCZGL15）| 2026-11-29 | 编码区间 SK034158~SK034173 | 来源清单 [970000008] 企业人力资源管理师国家职业技能标准（2019年修订） | 人力资源社会保障部 | http://jshrss.jiangsu.gov.cn/art/2022/5/19/art_85534_10454317.html | 覆盖: 新建16词复用4词，招聘执行与渠道运营 | 缺口: 校招项目留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034158', '招聘需求收集与JD撰写', '["JD撰写"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'STANDARD', 'SK034140', 2, 2, '[970000008]'),
  ('SK034159', '简历筛选与邀约', '["简历筛选"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'STANDARD', 'SK034140', 2, 2, '[970000008]'),
  ('SK034160', '面试安排与接待', '["面试安排"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'STANDARD', 'SK034140', 2, 2, '[970000008]'),
  ('SK034161', '招聘渠道运营与刷新', '["渠道运营"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034162', '候选人库与人才池维护', '["人才池维护"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034163', 'offer发放与入职跟进', '["入职跟进"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'STANDARD', 'SK034140', 2, 2, '[970000008]'),
  ('SK034164', '招聘数据统计与转化分析', '["招聘数据分析"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034165', '校园与社会招聘执行', '["社招执行"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034166', '内推活动运营', '["内推运营"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034167', '面试题库与评估表维护', '["题库维护"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('EXP034168', '有到面率与到岗率达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["到面与到岗指标稳定达标"]}', '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034169', '招聘会与双选会执行', '["招聘会执行"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034170', 'Offer审批与薪酬核实', '["Offer审批"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034171', '试用期跟进与转正协同', '["试用期跟进"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034172', '雇主品牌内容运营', '["雇主品牌运营"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034173', '背景调查发起与核实', '["背景调查发起"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034140', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034161 招聘渠道运营与刷新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034162 候选人库与人才池维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034164 招聘数据统计与转化分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034165 校园与社会招聘执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034166 内推活动运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034167 面试题库与评估表维护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034168 有到面率与到岗率达标经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034169 招聘会与双选会执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034170 Offer审批与薪酬核实 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034171 试用期跟进与转正协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034172 雇主品牌内容运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034173 背景调查发起与核实 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 人事专员（职位码: 51-28GSXDCPYR）| 2026-11-29 | 编码区间 SK034174~SK034189 | 来源清单 [970000008] 企业人力资源管理师国家职业技能标准（2019年修订） | 人力资源社会保障部 | http://jshrss.jiangsu.gov.cn/art/2022/5/19/art_85534_10454317.html | 覆盖: 新建16词复用4词，入转调离与人事手续办理 | 缺口: 组织发展深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034174', '入职办理与合同签订', '["入职办理"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'STANDARD', 'SK034140', 2, 2, '[970000008]'),
  ('SK034175', '转正与异动手续', '["转正异动"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034176', '离职面谈与手续', '["离职面谈"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'STANDARD', 'SK034140', 2, 2, '[970000008]'),
  ('SK034177', '社保公积金增减员', '["社保增减员"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034178', '人事档案与台账管理', '["人事台账"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034179', '考勤统计与假期管理', '["考勤管理"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034180', '员工证明与背调配合', '["员工证明"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034181', '劳动合同续签管理', '["续签管理"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034182', '员工关系与矛盾调解', '["员工关系"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034183', '人事制度宣贯', '["制度宣贯"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('EXP034184', '有人事全模块操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立完成入转调离全流程","无手续差错"]}', '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034185', '员工入职培训组织', '["入职培训组织"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034186', '人事报表与花名册', '["花名册管理"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034187', '员工体检与福利办理', '["福利办理"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034188', '试用期评估跟进', '["试用期评估"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034189', '劳动纪律与奖惩执行', '["奖惩执行"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034140', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034175 转正与异动手续 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034177 社保公积金增减员 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034178 人事档案与台账管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034179 考勤统计与假期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034180 员工证明与背调配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034181 劳动合同续签管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034182 员工关系与矛盾调解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034183 人事制度宣贯 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034184 有人事全模块操作经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034185 员工入职培训组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034186 人事报表与花名册 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034187 员工体检与福利办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034188 试用期评估跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034189 劳动纪律与奖惩执行 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 人事主管（职位码: 51-20LPVU8XS5）| 2026-11-29 | 编码区间 SK034190~SK034206 | 来源清单 [970000008] 企业人力资源管理师国家职业技能标准（2019年修订） | 人力资源社会保障部 | http://jshrss.jiangsu.gov.cn/art/2022/5/19/art_85534_10454317.html | 覆盖: 新建17词复用3词，人事体系运行与团队管理 | 缺口: HRBP深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034190', '招聘计划与编制管控', '["编制管控"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034191', '薪酬核算与个税协同', '["薪酬核算"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034192', '绩效方案执行与跟进', '["绩效执行"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034193', '培训计划组织', '["培训组织"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034194', '员工关系与劳动风险', '["劳动风险"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034195', '人事流程优化', '["流程优化"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034196', '企业文化活动组织', '["文化活动"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034197', '人力成本分析', '[]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034198', '组织架构调整支持', '["架构调整支持"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('EXP034199', '有人事主管岗位与体系运行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主管级任职经历","有流程改善成果"]}', '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034200', '招聘渠道评估与切换', '["渠道评估"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034201', '人才盘点与继任计划', '["人才盘点"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034202', '员工满意度调研', '["满意度调研"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('TOL034203', '人力资源信息系统使用', '["HR系统使用"]', 'TOOL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034204', '企业人力资源规划支持', '["人力规划支持"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'STANDARD', 'SK034140', 2, 2, '[970000008]'),
  ('SK034205', '离职率与流失分析', '["流失分析"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL),
  ('SK034206', '劳务与外包用工管理', '["外包用工管理"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034140', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034190 招聘计划与编制管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034191 薪酬核算与个税协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034192 绩效方案执行与跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034193 培训计划组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034194 员工关系与劳动风险 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034195 人事流程优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034196 企业文化活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034197 人力成本分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034198 组织架构调整支持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034199 有人事主管岗位与体系运行经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034200 招聘渠道评估与切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034201 人才盘点与继任计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034202 员工满意度调研 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL034203 人力资源信息系统使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034205 离职率与流失分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034206 劳务与外包用工管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 专业培训师（职位码: 51-2K0XSYHA0H）| 2026-11-29 | 编码区间 SK034207~SK034223 | 来源清单 - | 覆盖: 新建17词复用4词，课程开发与授课交付 | 缺口: TTT认证深修留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034207', '企业培训服务', '[]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034208', '培训需求调研与分析', '["需求调研"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034209', '课程开发与教案编写', '["课程开发"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034210', '课件与讲义制作', '["课件制作"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034211', '现场授课与控场', '["授课控场"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034212', '案例与情景演练设计', '["情景演练"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034213', '培训效果评估与复盘', '["效果评估"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034214', '在线直播授课', '["直播授课"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034215', '学员辅导与答疑', '["学员辅导"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034216', '训后跟踪与转化', '["训后转化"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('TOL034217', '培训工具与平台使用', '["培训平台"]', 'TOOL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('EXP034218', '有授课时长与满意度达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["年均授课达标","满意度评分稳定"]}', '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034219', '教学设计与知识点拆解', '["教学设计"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034220', '培训现场设备与物料准备', '["培训物料准备"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034221', '微课与短视频课程制作', '["微课制作"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034222', '考试与题库组织', '["题库组织"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034223', '培训档案与证书管理', '["证书管理"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034207', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034207 企业培训服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034208 培训需求调研与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034209 课程开发与教案编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034210 课件与讲义制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034211 现场授课与控场 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034212 案例与情景演练设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034213 培训效果评估与复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034214 在线直播授课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034215 学员辅导与答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034216 训后跟踪与转化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL034217 培训工具与平台使用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034218 有授课时长与满意度达标经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034219 教学设计与知识点拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034220 培训现场设备与物料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034221 微课与短视频课程制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034222 考试与题库组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034223 培训档案与证书管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 培训经理/主管（职位码: 51-2OCE73CV6S）| 2026-11-29 | 编码区间 SK034224~SK034237 | 来源清单 - | 覆盖: 新建14词复用6词，培训体系与年度计划管理 | 缺口: 领导力项目留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034224', '年度培训计划制定', '["年度培训计划"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034225', '培训预算与费用管理', '["培训预算"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034226', '内训师选拔与培养', '["内训师培养"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034227', '课程体系与地图设计', '["课程体系"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034228', '供应商与讲师管理', '["讲师管理"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034229', '培训组织实施与排期', '["培训排期"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034230', '培训效果四级评估', '["四级评估"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034231', '学习平台运营', '[]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034232', '培训档案与学分管理', '["学分管理"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('EXP034233', '有培训体系搭建与人均课时提升经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["搭建过培训体系","有人均课时或覆盖率提升"]}', '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034234', '新人训与带教机制', '["新人训机制"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034235', '管理梯队项目组织', '["梯队项目组织"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034236', '培训数据分析报告', '["培训数据分析"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL),
  ('SK034237', '外部机构比选与签约', '["机构比选"]', 'SKILL', NULL, '["51-2OCE73CV6S"]', 'LLM_GEN', 'SK034207', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034224 年度培训计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034225 培训预算与费用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034226 内训师选拔与培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034227 课程体系与地图设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034228 供应商与讲师管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034229 培训组织实施与排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034230 培训效果四级评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034231 学习平台运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034232 培训档案与学分管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034233 有培训体系搭建与人均课时提升经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034234 新人训与带教机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034235 管理梯队项目组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034236 培训数据分析报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034237 外部机构比选与签约 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 行政前台（职位码: 51-BRPUD7GE9）| 2026-11-29 | 编码区间 SK034238~SK034256 | 来源清单 - | 覆盖: 新建19词复用3词，前台接待与行政事务支持 | 缺口: _multi-site前台留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034238', '行政与后勤支持', '[]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034239', '来访接待与登记', '["来访接待"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034240', '电话转接与留言', '["电话转接"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034241', '会议室管理与预订', '["会议室管理"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034242', '快递收发与登记', '["快递收发"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034243', '办公用品领用与库存', '["用品领用"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034244', '办公环境与绿植维护', '["环境维护"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034245', '考勤协助与门禁管理', '["门禁管理"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034246', '信函与文件收发', '["文件收发"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034247', '访客证与安全规范', '["访客安全"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034248', '客户咨询转接', '["咨询转接"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034016', 2, 2, NULL),
  ('SK034249', '快捷回复配置', '["快捷短语配置"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034016', 2, 2, NULL),
  ('EXP034250', '有前台接待与事务支持经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["一年以上前台岗位","形象与礼仪达标"]}', '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034251', '访客茶水与会议服务', '["会议服务"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034252', '机票酒店预订协助', '["机酒预订"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034253', '供应链与履约', '[]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034254', '快递对账', '["快递费用对账"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034253', 2, 2, NULL),
  ('SK034255', '办公室钥匙与工牌管理', '["工牌管理"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034256', '来电登记与转接台账', '["转接台账"]', 'SKILL', NULL, '["51-BRPUD7GE9"]', 'LLM_GEN', 'SK034238', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034238 行政与后勤支持 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034239 来访接待与登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034240 电话转接与留言 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034241 会议室管理与预订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034242 快递收发与登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034243 办公用品领用与库存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034244 办公环境与绿植维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034245 考勤协助与门禁管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034246 信函与文件收发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034247 访客证与安全规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034248 客户咨询转接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034249 快捷回复配置 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034250 有前台接待与事务支持经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034251 访客茶水与会议服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034252 机票酒店预订协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034253 供应链与履约 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034254 快递对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034255 办公室钥匙与工牌管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034256 来电登记与转接台账 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 行政经理（职位码: FJ-2ILXZ24VFX）| 2026-11-29 | 编码区间 SK034257~SK034274 | 来源清单 - | 覆盖: 新建18词复用2词，行政体系与后勤保障管理 | 缺口: 多园区管理留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034257', '行政制度与流程建设', '["行政制度"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034258', '办公用品与固定资产管理', '["固资管理"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034259', '租赁与物业对接', '["物业对接"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034260', '车辆与司机调度', '["车辆调度"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034261', '会议与年会活动组织', '["年会组织"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034262', '食堂与宿舍管理', '["食堂宿舍管理"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034263', '安保与消防管理', '["安保消防"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034264', '签证与差旅支持', '["差旅支持"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034265', '行政费用预算控制', '["行政费用控制"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034266', '供应商比价与合同管理', '["供应商比价"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034267', '合同与采购订单管理', '["采购合同","订单管理"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034253', 2, 2, NULL),
  ('EXP034268', '有行政体系管理与降本经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["管理过行政团队","有费用下降成果"]}', '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034269', '办公空间规划与工位管理', '["空间规划"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034270', '行政采购执行', '["行政采购"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034271', '突发事件与应急演练', '["应急演练"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034272', '企业微信与通知运营', '["通知运营"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034273', '固定资产盘点组织', '["固资盘点"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034274', '库销比与现金周转管理', '["库销比管理","现金周转"]', 'SKILL', NULL, '["FJ-2ILXZ24VFX"]', 'LLM_GEN', 'SK034253', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034257 行政制度与流程建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034258 办公用品与固定资产管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034259 租赁与物业对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034260 车辆与司机调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034261 会议与年会活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034262 食堂与宿舍管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034263 安保与消防管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034264 签证与差旅支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034265 行政费用预算控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034266 供应商比价与合同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034267 合同与采购订单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034268 有行政体系管理与降本经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034269 办公空间规划与工位管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034270 行政采购执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034271 突发事件与应急演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034272 企业微信与通知运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034273 固定资产盘点组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034274 库销比与现金周转管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 文员（职位码: 51-IY9GEQVOI）| 2026-11-29 | 编码区间 SK034275~EXP034286 | 来源清单 - | 覆盖: 新建12词复用8词，文档处理与事务协助 | 缺口: 档案数字化深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034275', '文档排版与打印复印', '["文档排版"]', 'SKILL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034276', '数据录入与核对', '["数据录入"]', 'SKILL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034277', '文件收发与归档', '["文件归档"]', 'SKILL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034278', '会议记录与纪要整理', '["会议纪要"]', 'SKILL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034279', '表格制作与统计', '["表格统计"]', 'SKILL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('TOL034280', '办公设备基本操作', '["打印复印设备"]', 'TOOL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034281', '通知起草与下发', '["通知起草"]', 'SKILL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034282', '印章使用登记', '["用印登记"]', 'SKILL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('EXP034283', '有文档与数据录入准确率经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["录入准确率高","有归档规范执行记录"]}', '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034284', '档案分类与借阅登记', '["档案借阅"]', 'SKILL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034285', '扫描与电子化存档', '["电子化存档"]', 'SKILL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('EXP034286', '有跨部门文件流转零延误经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["文件流转及时准确","有台账记录"]}', '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034238', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034275 文档排版与打印复印 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034276 数据录入与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034277 文件收发与归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034278 会议记录与纪要整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034279 表格制作与统计 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL034280 办公设备基本操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034281 通知起草与下发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034282 印章使用登记 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034283 有文档与数据录入准确率经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034284 档案分类与借阅登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034285 扫描与电子化存档 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034286 有跨部门文件流转零延误经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 销售行政专员（职位码: 51-2FDP3J263C）| 2026-11-29 | 编码区间 SK034287~SK034303 | 来源清单 - | 覆盖: 新建17词复用4词，销售支持与订单后台 | 缺口: 渠道运营深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034287', '订单录入与开票跟进', '["订单开票"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034288', '销售数据统计与报表', '["销售报表"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034289', '合同盖章与归档', '["合同归档"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034290', '回款核销与对账', '["回款核销"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034291', '销售物料与样品管理', '["物料样品管理"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034292', '渠道返利核算', '["返利核算"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('TOL034293', 'CRM系统维护', '["CRM维护"]', 'TOOL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034294', '会议与培训后勤支持', '["培训后勤"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034295', '客户资料与授信档案', '["授信档案"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034296', '渠道回款与对账', '["渠道回款","对账"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034014', 2, 2, NULL),
  ('EXP034297', '有订单准确率与开票及时率经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["订单与开票差错率低","有及时率达标记录"]}', '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034298', '销售目标与达成看板', '["达成看板"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034299', '销售例会组织与纪要', '["例会纪要"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034300', '经销商档案与授权管理', '["授权管理"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034301', '礼品与赠品发放登记', '["赠品发放"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034302', '发票申请与税务协同', '["开票协同"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL),
  ('SK034303', '佣金提成核算协助', '["提成核算"]', 'SKILL', NULL, '["51-2FDP3J263C"]', 'LLM_GEN', 'SK034238', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034287 订单录入与开票跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034288 销售数据统计与报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034289 合同盖章与归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034290 回款核销与对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034291 销售物料与样品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034292 渠道返利核算 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL034293 CRM系统维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034294 会议与培训后勤支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034295 客户资料与授信档案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034296 渠道回款与对账 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034297 有订单准确率与开票及时率经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034298 销售目标与达成看板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034299 销售例会组织与纪要 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034300 经销商档案与授权管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034301 礼品与赠品发放登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034302 发票申请与税务协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034303 佣金提成核算协助 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 采购专员（职位码: FJ-29PDL75QPR）| 2026-11-29 | 编码区间 SK034304~SK034319 | 来源清单 - | 覆盖: 新建16词复用5词，采购执行与供应商协同 | 缺口: 战略采购深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034304', '采购与供应链服务', '[]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034305', '采购询价与比价', '["询价比价"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034306', '采购订单下达与跟进', '["订单跟进"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034307', '交期跟踪与催货', '["交期催货"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034308', '来料异常与退换处理', '["来料异常"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034309', '对账与请款', '["对账请款"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034310', '供应商资料与准入', '["供应商准入"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034311', '供应商寻源与比价', '["寻源比价"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034253', 2, 2, NULL),
  ('SK034312', '采购成本记录与分析', '["成本分析"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034313', '商品质检与抽检安排', '["质检抽检安排"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034253', 2, 2, NULL),
  ('EXP034314', '有采购降本与准时交货达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有降本或交期改善成果"]}', '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034315', '价格库与历史成交记录', '["价格库维护"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034316', '样品确认与签样管理', '["签样管理"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034317', '包装与辅料采购', '["辅料采购"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034318', '零星采购与紧急采购', '["紧急采购"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034319', '供应商接待与考察安排', '["考察安排"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034304', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034304 采购与供应链服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034305 采购询价与比价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034306 采购订单下达与跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034307 交期跟踪与催货 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034308 来料异常与退换处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034309 对账与请款 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034310 供应商资料与准入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034311 供应商寻源与比价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034312 采购成本记录与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034313 商品质检与抽检安排 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034314 有采购降本与准时交货达标经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034315 价格库与历史成交记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034316 样品确认与签样管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034317 包装与辅料采购 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034318 零星采购与紧急采购 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034319 供应商接待与考察安排 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 采购经理（职位码: 51-38NHBCKWJ）| 2026-11-29 | 编码区间 SK034320~EXP034339 | 来源清单 - | 覆盖: 新建20词复用2词，采购体系与供应商管理 | 缺口: 品类战略深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034320', '采购策略与品类规划', '["品类规划"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034321', '供应商开发与审核', '["供应商开发"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034322', '供应商考核与汰换', '["供应商考核"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034323', '价格谈判与年度协议', '["年度协议谈判"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034324', '采购预算与成本目标', '["采购预算"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034325', '招标组织与评标', '["招标评标"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034326', '风险与合规管理', '["采购合规"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034327', '库存与安全库存策略', '["安全库存策略"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034328', '跨部门需求协同', '["需求协同"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034329', '渠道分销与B端销售', '[]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034330', '招商与供应商谈判', '["供应商谈判","招商谈判"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034329', 2, 2, NULL),
  ('SK034331', '库存周转管理', '["库存周转"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034253', 2, 2, NULL),
  ('EXP034332', '有采购团队管理与降本目标达成经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["带过采购团队","年度降本达标"]}', '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034333', '集采与框架协议管理', '["框架协议"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034334', '采购风控与廉洁管理', '["采购廉洁"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034335', '新品引入与试产协同', '["试产协同"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('SK034336', '供应链协同备货', '["备货计划","供销协同"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034253', 2, 2, NULL),
  ('SK034337', '商品成本与报价核算', '["报价核算"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034014', 2, 2, NULL),
  ('SK034338', '采购数字化转型评估', '["采购数字化"]', 'SKILL', NULL, '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL),
  ('EXP034339', '有品类降本与保供双达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["年度降本与保供目标同时达成"]}', '["51-38NHBCKWJ"]', 'LLM_GEN', 'SK034304', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034320 采购策略与品类规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034321 供应商开发与审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034322 供应商考核与汰换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034323 价格谈判与年度协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034324 采购预算与成本目标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034325 招标组织与评标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034326 风险与合规管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034327 库存与安全库存策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034328 跨部门需求协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034329 渠道分销与B端销售 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034330 招商与供应商谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034331 库存周转管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034332 有采购团队管理与降本目标达成经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034333 集采与框架协议管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034334 采购风控与廉洁管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034335 新品引入与试产协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034336 供应链协同备货 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034337 商品成本与报价核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034338 采购数字化转型评估 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034339 有品类降本与保供双达标经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 招投标管理（职位码: 51-E72HVIX6Z）| 2026-11-29 | 编码区间 SK034340~SK034356 | 来源清单 - | 覆盖: 新建17词复用5词，投标全流程与标书管理 | 缺口: 大型央国企标深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034340', '招投标与资质认证', '[]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034341', '招标信息搜集与筛选', '["招标信息搜集"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034342', '投标报名与保证金办理', '["投标报名"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034343', '标书编制与目录结构', '["标书编制"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034344', '技术标与商务标撰写', '["技术标商务标"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034345', '资质文件与业绩材料准备', '["资质材料"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034346', '投标报价测算配合', '["报价测算"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034347', '开标与答疑澄清', '["开标澄清"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034348', '中标公示与合同签订跟进', '["中标跟进"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034349', '标书模板与案例库维护', '["标书模板库"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034350', '废标原因复盘', '["废标复盘"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('EXP034351', '有投标中标率提升经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有中标项目","中标率或金额提升"]}', '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('TOL034352', '电子招投标平台操作', '["电子招投标平台"]', 'TOOL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034353', '联合体与分包协议管理', '["联合体协议"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034354', '履约保证金与保函管理', '["保函管理"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034355', '评分办法研究与应对', '["评分办法研究"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034356', '资质升级与人员证书管理', '["资质升级"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034340', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034340 招投标与资质认证 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034341 招标信息搜集与筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034342 投标报名与保证金办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034343 标书编制与目录结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034344 技术标与商务标撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034345 资质文件与业绩材料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034346 投标报价测算配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034347 开标与答疑澄清 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034348 中标公示与合同签订跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034349 标书模板与案例库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034350 废标原因复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034351 有投标中标率提升经验 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL034352 电子招投标平台操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034353 联合体与分包协议管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034354 履约保证金与保函管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034355 评分办法研究与应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034356 资质升级与人员证书管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 体系认证审核员（职位码: 51-28DBLD1RYL）| 2026-11-29 | 编码区间 SK034357~SK034373 | 来源清单 - | 覆盖: 新建17词复用4词，体系审核与认证推进 | 缺口: 多体系整合深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034357', '体系文件编制与修订', '["体系文件"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034358', '内审计划与检查表', '["内审计划"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034359', '现场审核与不符合项', '["现场审核"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034360', '管理评审组织', '["管理评审"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034361', '认证机构对接与年审', '["认证年审"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034362', '质量手册与程序文件', '["质量手册"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034363', '纠正预防措施跟踪', '["纠正预防"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034364', '培训与体系宣贯', '["体系宣贯"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034365', '过程绩效与数据分析', '["过程绩效"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034366', '记录控制与档案管理', '["记录控制"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('EXP034367', '有内审员资格与年审通过经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持内审员资格","年审无严重不符合"]}', '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034368', '多体系整合审核', '["多体系审核"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034369', '供应商第二方审核', '["第二方审核"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034370', '风险与机遇识别', '["风险机遇识别"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034371', '目标指标与管理方案', '["管理方案"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034372', '法律法规识别与合规评价', '["合规评价"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL),
  ('SK034373', '顾客满意度分析与改进', '["满意度分析"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034340', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034357 体系文件编制与修订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034358 内审计划与检查表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034359 现场审核与不符合项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034360 管理评审组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034361 认证机构对接与年审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034362 质量手册与程序文件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034363 纠正预防措施跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034364 培训与体系宣贯 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034365 过程绩效与数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034366 记录控制与档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034367 有内审员资格与年审通过经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034368 多体系整合审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034369 供应商第二方审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034370 风险与机遇识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034371 目标指标与管理方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034372 法律法规识别与合规评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034373 顾客满意度分析与改进 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 实施顾问（职位码: FJ-1AVW6RGT2Z）| 2026-11-29 | 编码区间 SK034374~SK034393 | 来源清单 - | 覆盖: 新建20词复用3词，软件项目实施与客户交付 | 缺口: 行业方案深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034374', '管理咨询与交付', '[]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034375', '实施计划与里程碑制定', '["实施计划"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034376', '需求调研与蓝图设计', '["蓝图设计"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034377', '系统配置与参数设置', '["系统配置"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034378', '数据迁移与初始化', '["数据迁移"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034379', '用户培训与操作手册', '["用户培训"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034380', 'UAT测试组织', '["UAT组织"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034381', '上线切换与保障', '["上线切换"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034382', '验收文档与签字', '["验收文档"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034383', '客户关键用户辅导', '["关键用户辅导"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034384', '问题清单与升级处理', '["问题升级"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034385', '进度汇报与例会', '["进度例会"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034386', '软件开发工程', '[]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL034387', 'SQL编写与优化', '["SQL开发"]', 'TOOL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034386', 2, 2, NULL),
  ('EXP034388', '有多个项目实施交付与验收经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立交付过多个项目","有验收签字记录"]}', '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034389', '行业最佳实践导入', '["最佳实践导入"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034390', '接口与集成联调', '["集成联调"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034391', '权限与审批流配置', '["审批流配置"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034392', '报表与看板配置', '["报表看板配置"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL),
  ('SK034393', '运维交接与知识转移', '["知识转移"]', 'SKILL', NULL, '["FJ-1AVW6RGT2Z"]', 'LLM_GEN', 'SK034374', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034374 管理咨询与交付 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034375 实施计划与里程碑制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034376 需求调研与蓝图设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034377 系统配置与参数设置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034378 数据迁移与初始化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034379 用户培训与操作手册 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034380 UAT测试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034381 上线切换与保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034382 验收文档与签字 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034383 客户关键用户辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034384 问题清单与升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034385 进度汇报与例会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034386 软件开发工程 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] TOL034387 SQL编写与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034388 有多个项目实施交付与验收经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034389 行业最佳实践导入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034390 接口与集成联调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034391 权限与审批流配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034392 报表与看板配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034393 运维交接与知识转移 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-006 企业服务 × 职位 客户成功（职位码: FJ-21BQ3AN779）| 2026-11-29 | 编码区间 SK034394~SK034409 | 来源清单 - | 覆盖: 新建16词复用6词，客户续费与健康度运营 | 缺口: 大客户成功深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034394', '客户成功与服务运营', '[]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK034395', '客户健康度评估', '["健康度评估"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034396', '续费与增购推进', '["续费增购"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034397', '客户使用率提升方案', '["使用率提升"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034398', '季度业务回顾组织', '["季度回顾"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034399', '客户培训与最佳实践', '["最佳实践培训"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034400', '流失预警与挽回', '["流失预警"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034401', '客户声音收集与产品反哺', '["客户之声"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034402', '工单与SLA跟进', '["工单跟进"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034403', '知识库与最佳案例沉淀', '["案例沉淀"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('EXP034404', '有续费率与NPS提升经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["负责客户续费率达标","有NPS改善记录"]}', '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034405', '实施交接与启动会', '["启动会"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034406', '客户成功计划制定', '["成功计划"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034407', '多产品交叉销售协同', '["交叉销售协同"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034408', '客户投诉根因分析', '["投诉根因分析"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL),
  ('SK034409', '续约合同与商务协同', '["续约协同"]', 'SKILL', NULL, '["FJ-21BQ3AN779"]', 'LLM_GEN', 'SK034394', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034394 客户成功与服务运营 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK034395 客户健康度评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034396 续费与增购推进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034397 客户使用率提升方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034398 季度业务回顾组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034399 客户培训与最佳实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034400 流失预警与挽回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034401 客户声音收集与产品反哺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034402 工单与SLA跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034403 知识库与最佳案例沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP034404 有续费率与NPS提升经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034405 实施交接与启动会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034406 客户成功计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034407 多产品交叉销售协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034408 客户投诉根因分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034409 续约合同与商务协同 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-006 企业服务 × 修正批次（补足 法务/体系认证审核员/文员 关联至20行）| 2026-11-29 | 编码区间 SK034401~SK034403 | 来源清单 - | 覆盖: 追加修正3词，补齐三职位每职位20行 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034401', '法律纠纷台账与复盘', '["纠纷台账"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034402', '顾客满意度分析与改进', '["满意度分析"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034403', '快递费用对账明细', '["对账明细"]', 'SKILL', NULL, '["51-IY9GEQVOI"]', 'LLM_GEN', 'SK034001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034401 法律纠纷台账与复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034402 顾客满意度分析与改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034403 快递费用对账明细 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-006 企业服务 × 修正批次2（补足14职位关联至20行）| 2026-11-29 | 编码区间 SK034404~SK034421 | 来源清单 - | 覆盖: 追加修正18词 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034404', '法律风险简报与周报', '["风险简报"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034405', '规章制度合法性审查', '["制度审查"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034406', '面试通知与日程协调', '["面试协调"]', 'SKILL', NULL, '["51-1SYKCZGL15"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034407', '人力编制预算协同', '["编制预算"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034408', '员工关怀活动组织', '["员工关怀"]', 'SKILL', NULL, '["51-20LPVU8XS5"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034409', '认证标志使用管理', '["标志使用管理"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034410', '监督审核跟踪', '["监督审核"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034411', '员工生日与节日关怀', '["节日关怀"]', 'SKILL', NULL, '["51-28GSXDCPYR"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034412', '培训现场答疑与辅导', '["现场答疑"]', 'SKILL', NULL, '["51-2K0XSYHA0H"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034413', '税务档案电子化归档', '["税务档案归档"]', 'SKILL', NULL, '["51-2OTW4PDMV2"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034414', '投标文件密封与递交', '["投标递交"]', 'SKILL', NULL, '["51-E72HVIX6Z"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034415', '知产维权打假协调', '["维权打假"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034416', '商标续展与监控', '["商标续展"]', 'SKILL', NULL, '["51-WBY76JXU0"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034417', '候选人离职面谈辅导', '["离职辅导"]', 'SKILL', NULL, '["FJ-24GV3IW2UU"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034418', '采购发票与收货核对', '["收货核对"]', 'SKILL', NULL, '["FJ-29PDL75QPR"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034419', '审计资料清单收集', '["资料清单"]', 'SKILL', NULL, '["FJ-2H5Z46TT3B"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034420', '财务共享中心规划建议', '["共享中心规划"]', 'SKILL', NULL, '["FJ-CD3BKRPJC"]', 'LLM_GEN', 'SK034001', 2, 2, NULL),
  ('SK034421', '财务资料交接与签收', '["资料交接"]', 'SKILL', NULL, '["FJ-HB4XON69D"]', 'LLM_GEN', 'SK034001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK034404 法律风险简报与周报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034405 规章制度合法性审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034406 面试通知与日程协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034407 人力编制预算协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034408 员工关怀活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034409 认证标志使用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034410 监督审核跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034411 员工生日与节日关怀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034412 培训现场答疑与辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034413 税务档案电子化归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034414 投标文件密封与递交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034415 知产维权打假协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034416 商标续展与监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034417 候选人离职面谈辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034418 采购发票与收货核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034419 审计资料清单收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034420 财务共享中心规划建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK034421 财务资料交接与签收 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-006 企业服务 × 修正批次3（补足 法务/体系认证审核员 至20行）| 2026-11-29 | 编码区间 SK034422~SK034423 | 来源清单 - | 覆盖: 追加修正2词 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034422', '法务文件模板库维护', '["模板库维护"]', 'SKILL', NULL, '["51-1SWGSPQL56"]', 'LLM_GEN', 'SK034001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK034422 法务文件模板库维护 | LLM_GEN 待人工补充来源
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK034423', '审核日程与分组安排', '["审核日程"]', 'SKILL', NULL, '["51-28DBLD1RYL"]', 'LLM_GEN', 'SK034001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK034423 审核日程与分组安排 | LLM_GEN 待人工补充来源
