-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-089 专业服务 技能树 | 2026-11-29 | N10 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK360001~SK390000
-- =============================================================
-- BATCH: 行业 BOSS-089 专业服务 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK360001~SK360007 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 行业根+6个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK360001', '专业服务行业技能域', '[]', 'SKILL', NULL, '["51-F1I044IIP","58-1OVRCJY48G","LI-1JUAMDK9D3"]', 'LLM_GEN', NULL, 1, 2, NULL),
('SK360002', '客户开发与商务拓展域', '[]', 'SKILL', NULL, '["51-F1I044IIP","58-1OVRCJY48G","LI-1JUAMDK9D3"]', 'LLM_GEN', 'SK360001', 2, 2, NULL),
('SK360003', '项目交付与执行域', '[]', 'SKILL', NULL, '["51-F1I044IIP","58-1OVRCJY48G","LI-17T545E381"]', 'LLM_GEN', 'SK360001', 2, 2, NULL),
('SK360004', '专业方法与知识管理域', '[]', 'SKILL', NULL, '["58-1OVRCJY48G","LI-1WD0G08GYH","LI-K9AWBMDKW"]', 'LLM_GEN', 'SK360001', 2, 2, NULL),
('SK360005', '质量与合规风控域', '[]', 'SKILL', NULL, '["51-1MS51QD79N","LI-17T545E381","LI-1WD0G08GYH"]', 'LLM_GEN', 'SK360001', 2, 2, NULL),
('SK360006', '数字工具与数据分析域', '[]', 'SKILL', NULL, '["LI-1T98WZLHLR","LI-K9AWBMDKW","51-2B8L3O6YSO"]', 'LLM_GEN', 'SK360001', 2, 2, NULL),
('SK360007', '服务运营与团队管理域', '[]', 'SKILL', NULL, '["51-F1I044IIP","51-5LEUR8126","LI-1SITE6ZFF0"]', 'LLM_GEN', 'SK360001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK360001 专业服务行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK360002 客户开发与商务拓展域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK360003 项目交付与执行域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK360004 专业方法与知识管理域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK360005 质量与合规风控域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK360006 数字工具与数据分析域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK360007 服务运营与团队管理域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 项目经理/管理（职位码: 51-F1I044IIP）| 2026-11-29 | 编码区间 SK360008~EXP360024 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 25条(新17+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK360008', '专业服务需求诊断', '["需求诊断"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360002', 3, 2, '[996000001,996000002]'),
('SK360009', '建议书撰写', '["方案建议书"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('SK360010', '项目章程与范围界定', '["范围界定"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('SK360011', '交付计划编制', '["交付计划"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360012', '项目风险登记', '["风险登记"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360013', '项目变更管理', '["变更控制"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360014', '交付质量评审', '["质量评审"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('MED360015', '工时与项目核算', '["工时管理"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('SK360016', '跨专业团队协同', '["跨团队协同"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('MED360017', '外部专家网络协调', '["专家网络"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360018', '专业文献检索', '["文献检索"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('MED360019', '问卷设计与统计分析', '["问卷调研"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360020', '会议纪要与行动跟踪', '["会议纪要"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('SK360021', '专业演示汇报', '["演示汇报"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('TOL360022', '商务文档排版', '["文档排版"]', 'TOOL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('SK360023', '保密管理', '["涉密管理"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('EXP360024', '有专业服务项目全周期交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整交付2个以上专业服务项目并通过客户验收"}', '["51-F1I044IIP"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360024 有专业服务项目全周期交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 咨询顾问（职位码: 58-1OVRCJY48G）| 2026-11-29 | 编码区间 MED360025~EXP360039 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新15+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('MED360025', '客户问题澄清', '["问题澄清"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360026', '咨询提案框架构建', '["提案框架"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360027', '标杆对照分析', '["标杆分析"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360028', '财务与经营数据解读', '["经营数据解读"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('SK360029', '改进方案设计', '["改进方案"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360030', '方案效益测算', '["效益测算"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('MED360031', '实施路径规划', '["实施路径"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('SK360032', '高层汇报与答辩', '["高层汇报"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('SK360033', '咨询报告撰写', '["咨询报告"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360034', '商业模式评估', '["商业模式分析"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360035', '培训与方案宣贯', '["方案宣贯"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360036', '增值服务建议', '["增值建议"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('SK360037', '执业操守', '["职业操守"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('TOL360038', '办公软件', '["Office办公"]', 'TOOL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('EXP360039', '有咨询项目现场交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"驻场或远程完成1个以上咨询模块交付"}', '["58-1OVRCJY48G"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360039 有咨询项目现场交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 人力资源顾问（职位码: LI-1JUAMDK9D3）| 2026-11-29 | 编码区间 MED360040~EXP360055 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新16+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('MED360040', '组织架构诊断', '["组织诊断"]', 'METHOD', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360041', '岗位价值评估', '["岗位评估"]', 'METHOD', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360042', '薪酬体系设计', '["薪酬设计"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360043', '绩效方案设计', '["绩效方案"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360044', '任职资格体系构建', '["任职资格"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360045', '人才盘点实施', '["人才盘点"]', 'METHOD', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360046', '员工敬业度调研', '["敬业度调研"]', 'METHOD', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360047', '劳动用工风险提示', '["用工风险"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('SK360048', 'HR制度文本起草', '["制度起草"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360049', '组织变革推进', '["组织变革"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360050', '人才发展方案设计', '["人才发展"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360051', '企业文化建设支持', '["文化建设"]', 'METHOD', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360052', '培训体系设计', '["培训体系"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360053', '人力资源数据分析', '["人力数据分析"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('MED360054', '薪酬外部对标', '["外部对标"]', 'METHOD', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('EXP360055', '有人力资源咨询项目交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立交付1个以上薪酬或组织咨询模块"}', '["LI-1JUAMDK9D3"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360055 有人力资源咨询项目交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 审计顾问（职位码: LI-17T545E381）| 2026-11-29 | 编码区间 MED360056~EXP360064 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('MED360056', '审计范围与重点确定', '["审计范围"]', 'METHOD', NULL, '["LI-17T545E381"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('SK360057', '内控缺陷评估', '["内控评估"]', 'SKILL', NULL, '["LI-17T545E381"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('MED360058', '审计证据收集', '["证据收集"]', 'METHOD', NULL, '["LI-17T545E381"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360059', '审计底稿复核', '["底稿复核"]', 'METHOD', NULL, '["LI-17T545E381"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360060', '内控报告编制', '["内控报告"]', 'SKILL', NULL, '["LI-17T545E381"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360061', '整改建议跟踪', '["整改跟踪"]', 'METHOD', NULL, '["LI-17T545E381"]', 'MINED', 'SK360005', 3, 2, '[996000001]'),
('MED360062', '流程穿行测试', '["穿行测试"]', 'METHOD', NULL, '["LI-17T545E381"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360063', '内部控制评价', '["内控评价"]', 'SKILL', NULL, '["LI-17T545E381"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('EXP360064', '有内控与专项审计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与2个以上内控或专项审计项目"}', '["LI-17T545E381"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360064 有内控与专项审计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 法律顾问（职位码: LI-1WD0G08GYH）| 2026-11-29 | 编码区间 MED360065~EXP360076 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('MED360065', '法律需求分析', '["需求分析"]', 'METHOD', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360066', '法律检索', '["法规检索"]', 'METHOD', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('SK360067', '合同审查意见', '["合同审查"]', 'SKILL', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('SK360068', '诉讼与仲裁方案', '["诉讼仲裁方案"]', 'SKILL', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('MED360069', '证据梳理', '["证据整理"]', 'METHOD', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360070', '纠纷调解与和解', '["纠纷调解"]', 'METHOD', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[996000001]'),
('SK360071', '劳动人事法律支持', '["劳动法律支持"]', 'SKILL', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('SK360072', '知识产权法律支持', '["知产法律支持"]', 'SKILL', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('MED360073', '法律培训宣贯', '["法律培训"]', 'METHOD', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360003', 3, 2, '[996000002]'),
('MED360074', '外部律所协同', '["外部律师协同"]', 'METHOD', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('SK360075', '公文写作', '["公文起草"]', 'SKILL', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('EXP360076', '有常年法律顾问服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续担任1家以上企业常年法律顾问"}', '["LI-1WD0G08GYH"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360076 有常年法律顾问服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 知识产权管理员（职位码: LI-2QK8A66LSR）| 2026-11-29 | 编码区间 SK360077~EXP360086 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK360077', '商标注册与续展', '["商标注册"]', 'SKILL', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('MED360078', '知识产权台账管理', '["知产台账"]', 'METHOD', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('MED360079', '侵权风险筛查', '["侵权筛查"]', 'METHOD', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('MED360080', '专利技术交底沟通', '["交底沟通"]', 'METHOD', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360081', '知识产权费用管理', '["知产年费管理"]', 'METHOD', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('SK360082', '许可与技术合同支持', '["技术合同支持"]', 'SKILL', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('SK360083', '知识产权申请文件撰写', '["申请文件撰写"]', 'SKILL', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('MED360084', '审查意见答复', '["答复审查意见"]', 'METHOD', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('SK360085', '知识产权尽调', '["知产尽调"]', 'SKILL', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('EXP360086', '有知识产权管理体系运行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与企业知识产权贯标或体系运行1年以上"}', '["LI-2QK8A66LSR"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360086 有知识产权管理体系运行经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 翻译经理（职位码: LI-K9AWBMDKW）| 2026-11-29 | 编码区间 SK360087~EXP360098 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK360087', '翻译项目管理', '["翻译项目管控"]', 'SKILL', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360088', '译者资源管理', '["译者管理"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('TOL360089', 'CAT工具应用', '["CAT工具"]', 'TOOL', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('MED360090', '术语库建设', '["术语库"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360091', '翻译记忆库管理', '["记忆库管理"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('SK360092', '机器翻译译后编辑', '["译后编辑"]', 'SKILL', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360093', '翻译报价与排产', '["报价排产"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360094', '客户风格指南应用', '["风格指南"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360095', '多语种项目协调', '["多语种协调"]', 'SKILL', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360096', '交付时效管控', '["时效管控"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360097', '语言质量评估', '["LQA"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('EXP360098', '有翻译团队与多项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"同时管理3个以上语种项目并按期交付"}', '["LI-K9AWBMDKW"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360098 有翻译团队与多项目管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 安全与安保总监（职位码: LI-1SITE6ZFF0）| 2026-11-29 | 编码区间 SK360099~EXP360110 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK360099', '安保体系设计', '["安保体系"]', 'SKILL', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360100', '场所风险评估', '["风险区域评估"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('MED360101', '安保人员排班与调度', '["排班调度"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('TOL360102', '门禁与监控系统管理', '["门禁监控"]', 'TOOL', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('MED360103', '巡查路线设计', '["巡查路线"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360104', '突发事件指挥', '["突发指挥"]', 'SKILL', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360005', 3, 2, '[996000001]'),
('MED360105', '安保外包商管理', '["外包商管理"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('MED360106', '安保培训与演练', '["安保演练"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('SK360107', '重大活动安保方案', '["活动安保"]', 'SKILL', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360108', '安全事故调查', '["事故调查"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360005', 3, 2, '[996000001]'),
('MED360109', '安保报告与台账', '["安保台账"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('EXP360110', '有大型场所安保管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理50人以上安保团队或大型园区安保体系"}', '["LI-1SITE6ZFF0"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360110 有大型场所安保管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 合规（职位码: 51-1MS51QD79N）| 2026-11-29 | 编码区间 SK360111~EXP360120 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK360111', '合规风险评估', '["合规风险"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('SK360112', '合规制度制定', '["制度制定"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('MED360113', '合规培训实施', '["合规培训"]', 'METHOD', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360003', 3, 2, '[996000002]'),
('SK360114', '合规审查与审批', '["合规审查"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('SK360115', '三道防线协同', '["三道防线"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('SK360116', '反腐败与商业行为准则', '["反腐合规"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('SK360117', '贸易合规筛查', '["贸易合规"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('MED360118', '合规举报与调查', '["举报调查"]', 'METHOD', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('SK360119', '监管沟通与问询回复', '["监管沟通"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('EXP360120', '有合规体系建设经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导搭建1套以上企业合规管理体系"}', '["51-1MS51QD79N"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360120 有合规体系建设经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 计量工程师（职位码: 51-2B8L3O6YSO）| 2026-11-29 | 编码区间 SK360121~EXP360132 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK360121', '计量器具检定校准', '["检定校准"]', 'SKILL', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000001,996000002]'),
('MED360122', '校准规程执行', '["校准规程"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('SK360123', '测量不确定度评定', '["不确定度评定"]', 'SKILL', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('MED360124', '计量标准维护', '["计量标准"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('MED360125', '期间核查', '["周期核查"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('MED360126', '计量确认与放行', '["计量确认"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('MED360127', '校准证书解读', '["证书解读"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360128', '测量系统分析', '["MSA"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360129', '计量台账与周期管理', '["周期管理"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('MED360130', '实验室环境监控', '["环境监控"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360131', '量值溯源管理', '["量值溯源"]', 'SKILL', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('EXP360132', '有计量确认与体系运行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成1类以上测量设备的全周期计量管理"}', '["51-2B8L3O6YSO"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360132 有计量确认与体系运行经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 劳务派遣专员（职位码: 51-5LEUR8126）| 2026-11-29 | 编码区间 SK360133~EXP360143 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK360133', '劳务派遣协议管理', '["派遣协议"]', 'SKILL', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('MED360134', '派遣人员招募组织', '["派遣招募"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360135', '用工单位对接', '["派遣对接"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360136', '派遣人员台账与合同管理', '["派遣台账"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('MED360137', '社保公积金代办', '["社保代办"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('MED360138', '派遣人员入离职办理', '["入离职办理"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('MED360139', '劳动纪律与考勤管理', '["考勤管理"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('SK360140', '用工合规检查', '["用工合规"]', 'SKILL', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('MED360141', '派遣争议协调', '["争议协调"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360005', 3, 2, '[996000001]'),
('MED360142', '派遣人员培训组织', '["派遣培训"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('EXP360143', '有劳务派遣全流程操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理100人以上派遣人员的入转调离"}', '["51-5LEUR8126"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360143 有劳务派遣全流程操作经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 合同管理专员（职位码: LI-1OD814M9DU）| 2026-11-29 | 编码区间 SK360144~EXP360155 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK360144', '合同评审', '["合同起草与评审"]', 'SKILL', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('MED360145', '合同模板与条款库建设', '["条款库"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360146', '合同审批流程管理', '["审批流程"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('MED360147', '合同履约跟踪', '["履约跟踪"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360148', '合同变更与补充协议', '["变更协议"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360005', 3, 2, '[996000001]'),
('MED360149', '合同归档与台账', '["合同台账"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('MED360150', '违约与索赔处理', '["索赔处理"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('SK360151', '合同风险条款识别', '["风险条款"]', 'SKILL', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('SK360152', '采购与服务合同管理', '["采购合同"]', 'SKILL', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360153', '保证金与担保条款管理', '["担保条款"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('MED360154', '合同数据统计分析', '["合同统计"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('EXP360155', '有合同全生命周期管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理200份以上在履约合同并零重大违约"}', '["LI-1OD814M9DU"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360155 有合同全生命周期管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 财务分析师（职位码: LI-1T98WZLHLR）| 2026-11-29 | 编码区间 SK360156~EXP360164 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK360156', '预算编制与控制', '["预算管理"]', 'SKILL', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360157', '经营偏差分析', '["偏差分析"]', 'METHOD', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('MED360158', '现金流预测', '["资金预测"]', 'METHOD', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('SK360159', '管理报告编制', '["管理报告"]', 'SKILL', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360160', '关键指标体系设计', '["指标体系"]', 'METHOD', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('SK360161', '财务模型搭建', '["财务建模"]', 'SKILL', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('MED360162', '决策支持测算', '["决策测算"]', 'METHOD', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('SK360163', '税务影响分析', '["税务影响"]', 'SKILL', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('EXP360164', '有经营分析与决策支持经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立输出月度经营分析报告1年以上"}', '["LI-1T98WZLHLR"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360164 有经营分析与决策支持经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 其他咨询顾问（职位码: FJ-288LSTPIT1）| 2026-11-29 | 编码区间 MED360165~EXP360174 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('MED360165', '客户接待与需求初诊', '["需求初诊"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360166', '服务产品介绍', '["服务介绍"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360167', '咨询服务报价', '["服务报价"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360168', '试用与诊断服务执行', '["诊断服务"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360169', '成交与签约跟进', '["签约跟进"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360170', '交付启动协调', '["交付启动"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360171', '续约与转介绍', '["续约转介绍"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360172', '市场活动支持', '["市场活动"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360173', '线上咨询渠道运营', '["渠道运营"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('EXP360174', '有咨询服务成单与续约经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度成单10个以上客户且续约率达标"}', '["FJ-288LSTPIT1"]', 'LLM_GEN', 'SK360002', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP360174 有咨询服务成单与续约经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+专业服务JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-089 专业服务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480001~EXP480008 | 来源清单 [998300001] | 覆盖: 客户开发/项目交付/知识管理/合规风控/数据分析/服务运营 6 域新增 8 条 L2（行业限定，parent=树内职位域节点，L1 经 11 文件关联回挂） | 缺口: 存量 EXP360064/EXP360120/EXP360155/EXP360164 为无行业限定通用词，按规范⑥报告制列入违规清单不改行
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480001', '有专业服务投标提案与竞标经验', '["投标提案经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导或核心参与2个以上专业服务投标并中标1个以上"}', '["58-1OVRCJY48G","FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[998300001]'),
  ('EXP480002', '有专业服务客户续约与账户经营经验', '["专业服务客户经营经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立维护3个以上机构客户且年度续约率达标"}', '["58-1OVRCJY48G","FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[998300001]'),
  ('EXP480003', '有专业服务项目范围与变更管理经验', '["专业服务项目范围管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理1个以上项目的范围基线并完成变更评审闭环"}', '["51-F1I044IIP"]', 'MINED', 'SK360003', 3, 2, '[998300001]'),
  ('EXP480004', '有专业服务项目验收与回款管理经验', '["专业服务回款管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成2个以上项目验收并跟进回款节点按期到账"}', '["51-F1I044IIP"]', 'MINED', 'SK360003', 3, 2, '[998300001]'),
  ('EXP480005', '有专业服务知识库与案例沉淀经验', '["专业服务案例沉淀经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导沉淀10个以上项目案例入库并推行复用"}', '["58-1OVRCJY48G","LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[998300001]'),
  ('EXP480006', '有专业服务合规风险排查与整改经验', '["合规风险排查整改经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成1轮以上合规风险排查并闭环整改项"}', '["51-1MS51QD79N","LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[998300001]'),
  ('EXP480007', '有专业服务数据报告与洞察交付经验', '["专业服务洞察报告经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立交付5份以上经营或行业数据洞察报告获客户采纳"}', '["LI-1T98WZLHLR","58-1OVRCJY48G"]', 'MINED', 'SK360006', 3, 2, '[998300001]'),
  ('EXP480008', '有专业服务团队排班与工时管理经验', '["专业服务工时管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理10人以上项目团队工时与排班满1年"}', '["51-F1I044IIP","51-5LEUR8126"]', 'MINED', 'SK360007', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480001 有专业服务投标提案与竞标经验 待人工复核
-- [REVIEW] EXP480002 有专业服务客户续约与账户经营经验 待人工复核
-- [REVIEW] EXP480003 有专业服务项目范围与变更管理经验 待人工复核
-- [REVIEW] EXP480004 有专业服务项目验收与回款管理经验 待人工复核
-- [REVIEW] EXP480005 有专业服务知识库与案例沉淀经验 待人工复核
-- [REVIEW] EXP480006 有专业服务合规风险排查与整改经验 待人工复核
-- [REVIEW] EXP480007 有专业服务数据报告与洞察交付经验 待人工复核
-- [REVIEW] EXP480008 有专业服务团队排班与工时管理经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-089 专业服务 技能树 | 2026-11-29 | N10 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK360001~SK390000

-- =============================================================

-- BATCH: 行业 BOSS-089 专业服务 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK360001~SK360007 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 行业根+6个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


('SK360002', '客户开发与商务拓展域', '[]', 'SKILL', NULL, '["51-F1I044IIP","58-1OVRCJY48G","LI-1JUAMDK9D3"]', 'LLM_GEN', 'SK360001', 2, 2, NULL),
('SK360003', '项目交付与执行域', '[]', 'SKILL', NULL, '["51-F1I044IIP","58-1OVRCJY48G","LI-17T545E381"]', 'LLM_GEN', 'SK360001', 2, 2, NULL),


('SK360005', '质量与合规风控域', '[]', 'SKILL', NULL, '["51-1MS51QD79N","LI-17T545E381","LI-1WD0G08GYH"]', 'LLM_GEN', 'SK360001', 2, 2, NULL),
('SK360006', '数字工具与数据分析域', '[]', 'SKILL', NULL, '["LI-1T98WZLHLR","LI-K9AWBMDKW","51-2B8L3O6YSO"]', 'LLM_GEN', 'SK360001', 2, 2, NULL),


COMMIT;
-- [REVIEW] SK360001 专业服务行业技能域 | LLM_GEN 待人工补充来源


-- [REVIEW] SK360003 项目交付与执行域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK360004 专业方法与知识管理域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK360005 质量与合规风控域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK360006 数字工具与数据分析域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK360007 服务运营与团队管理域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-089 专业服务 × 职位 项目经理/管理（职位码: 51-F1I044IIP）| 2026-11-29 | 编码区间 SK360008~EXP360024 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 25条(新17+复用8) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

('SK360008', '专业服务需求诊断', '["需求诊断"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360002', 3, 2, '[996000001,996000002]'),

('SK360009', '建议书撰写', '["方案建议书"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),

('SK360010', '项目章程与范围界定', '["范围界定"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),

('SK360011', '交付计划编制', '["交付计划"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360012', '项目风险登记', '["风险登记"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),


('MED360014', '交付质量评审', '["质量评审"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('MED360015', '工时与项目核算', '["工时管理"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),


('MED360017', '外部专家网络协调', '["专家网络"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360018', '专业文献检索', '["文献检索"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),


('MED360020', '会议纪要与行动跟踪', '["会议纪要"]', 'METHOD', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('SK360021', '专业演示汇报', '["演示汇报"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),


('SK360023', '保密管理', '["涉密管理"]', 'SKILL', NULL, '["51-F1I044IIP"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('EXP360024', '有专业服务项目全周期交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整交付2个以上专业服务项目并通过客户验收"}', '["51-F1I044IIP"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);


-- [REVIEW] EXP360024 有专业服务项目全周期交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 咨询顾问（职位码: 58-1OVRCJY48G）| 2026-11-29 | 编码区间 MED360025~EXP360039 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新15+复用7) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


('MED360025', '客户问题澄清', '["问题澄清"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360026', '咨询提案框架构建', '["提案框架"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),


('SK360028', '财务与经营数据解读', '["经营数据解读"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('SK360029', '改进方案设计', '["改进方案"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('MED360030', '方案效益测算', '["效益测算"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),

('MED360031', '实施路径规划', '["实施路径"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),

('SK360032', '高层汇报与答辩', '["高层汇报"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),

('SK360033', '咨询报告撰写', '["咨询报告"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('SK360034', '商业模式评估', '["商业模式分析"]', 'SKILL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('MED360035', '培训与方案宣贯', '["方案宣贯"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),

('MED360036', '增值服务建议', '["增值建议"]', 'METHOD', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),


('TOL360038', '办公软件', '["Office办公"]', 'TOOL', NULL, '["58-1OVRCJY48G"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('EXP360039', '有咨询项目现场交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"驻场或远程完成1个以上咨询模块交付"}', '["58-1OVRCJY48G"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);


-- [REVIEW] EXP360039 有咨询项目现场交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 人力资源顾问（职位码: LI-1JUAMDK9D3）| 2026-11-29 | 编码区间 MED360040~EXP360055 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新16+复用6) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


('MED360040', '组织架构诊断', '["组织诊断"]', 'METHOD', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360041', '岗位价值评估', '["岗位评估"]', 'METHOD', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),


('SK360043', '绩效方案设计', '["绩效方案"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360044', '任职资格体系构建', '["任职资格"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),


('MED360046', '员工敬业度调研', '["敬业度调研"]', 'METHOD', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360047', '劳动用工风险提示', '["用工风险"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),


('SK360049', '组织变革推进', '["组织变革"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360050', '人才发展方案设计', '["人才发展"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),


('SK360052', '培训体系设计', '["培训体系"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('SK360053', '人力资源数据分析', '["人力数据分析"]', 'SKILL', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),

('MED360054', '薪酬外部对标', '["外部对标"]', 'METHOD', NULL, '["LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('EXP360055', '有人力资源咨询项目交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立交付1个以上薪酬或组织咨询模块"}', '["LI-1JUAMDK9D3"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);

COMMIT;

-- [REVIEW] EXP360055 有人力资源咨询项目交付经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-089 专业服务 × 职位 审计顾问（职位码: LI-17T545E381）| 2026-11-29 | 编码区间 MED360056~EXP360064 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注

START TRANSACTION;
INSERT INTO kb_skill


VALUES
('MED360056', '审计范围与重点确定', '["审计范围"]', 'METHOD', NULL, '["LI-17T545E381"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),


('MED360058', '审计证据收集', '["证据收集"]', 'METHOD', NULL, '["LI-17T545E381"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360059', '审计底稿复核', '["底稿复核"]', 'METHOD', NULL, '["LI-17T545E381"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),


('MED360061', '整改建议跟踪', '["整改跟踪"]', 'METHOD', NULL, '["LI-17T545E381"]', 'MINED', 'SK360005', 3, 2, '[996000001]'),
('MED360062', '流程穿行测试', '["穿行测试"]', 'METHOD', NULL, '["LI-17T545E381"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),


COMMIT;
-- [REVIEW] EXP360064 有内控与专项审计经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
('MED360065', '法律需求分析', '["需求分析"]', 'METHOD', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),


('SK360067', '合同审查意见', '["合同审查"]', 'SKILL', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('SK360068', '诉讼与仲裁方案', '["诉讼仲裁方案"]', 'SKILL', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),


('MED360070', '纠纷调解与和解', '["纠纷调解"]', 'METHOD', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[996000001]'),

('SK360071', '劳动人事法律支持', '["劳动法律支持"]', 'SKILL', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),

('SK360072', '知识产权法律支持', '["知产法律支持"]', 'SKILL', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),

('MED360073', '法律培训宣贯', '["法律培训"]', 'METHOD', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360003', 3, 2, '[996000002]'),

('MED360074', '外部律所协同', '["外部律师协同"]', 'METHOD', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),

('SK360075', '公文写作', '["公文起草"]', 'SKILL', NULL, '["LI-1WD0G08GYH"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('EXP360076', '有常年法律顾问服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续担任1家以上企业常年法律顾问"}', '["LI-1WD0G08GYH"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);

COMMIT;
-- [REVIEW] EXP360076 有常年法律顾问服务经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
('SK360077', '商标注册与续展', '["商标注册"]', 'SKILL', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),


('MED360079', '侵权风险筛查', '["侵权筛查"]', 'METHOD', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('MED360080', '专利技术交底沟通', '["交底沟通"]', 'METHOD', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),


('SK360082', '许可与技术合同支持', '["技术合同支持"]', 'SKILL', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),

('SK360083', '知识产权申请文件撰写', '["申请文件撰写"]', 'SKILL', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),

('MED360084', '审查意见答复', '["答复审查意见"]', 'METHOD', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),

('SK360085', '知识产权尽调', '["知产尽调"]', 'SKILL', NULL, '["LI-2QK8A66LSR"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),

('EXP360086', '有知识产权管理体系运行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与企业知识产权贯标或体系运行1年以上"}', '["LI-2QK8A66LSR"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);

COMMIT;

-- [REVIEW] EXP360086 有知识产权管理体系运行经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-089 专业服务 × 职位 翻译经理（职位码: LI-K9AWBMDKW）| 2026-11-29 | 编码区间 SK360087~EXP360098 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


('MED360088', '译者资源管理', '["译者管理"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('TOL360089', 'CAT工具应用', '["CAT工具"]', 'TOOL', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),


('MED360091', '翻译记忆库管理', '["记忆库管理"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('SK360092', '机器翻译译后编辑', '["译后编辑"]', 'SKILL', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),


('MED360094', '客户风格指南应用', '["风格指南"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360095', '多语种项目协调', '["多语种协调"]', 'SKILL', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),


('MED360097', '语言质量评估', '["LQA"]', 'METHOD', NULL, '["LI-K9AWBMDKW"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('EXP360098', '有翻译团队与多项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"同时管理3个以上语种项目并按期交付"}', '["LI-K9AWBMDKW"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);


-- [REVIEW] EXP360098 有翻译团队与多项目管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-089 专业服务 × 职位 安全与安保总监（职位码: LI-1SITE6ZFF0）| 2026-11-29 | 编码区间 SK360099~EXP360110 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

('SK360099', '安保体系设计', '["安保体系"]', 'SKILL', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('MED360100', '场所风险评估', '["风险区域评估"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('MED360101', '安保人员排班与调度', '["排班调度"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),


('MED360103', '巡查路线设计', '["巡查路线"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('SK360104', '突发事件指挥', '["突发指挥"]', 'SKILL', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360005', 3, 2, '[996000001]'),


('MED360106', '安保培训与演练', '["安保演练"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('SK360107', '重大活动安保方案', '["活动安保"]', 'SKILL', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),


('MED360109', '安保报告与台账', '["安保台账"]', 'METHOD', NULL, '["LI-1SITE6ZFF0"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('EXP360110', '有大型场所安保管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理50人以上安保团队或大型园区安保体系"}', '["LI-1SITE6ZFF0"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);


-- [REVIEW] EXP360110 有大型场所安保管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 合规（职位码: 51-1MS51QD79N）| 2026-11-29 | 编码区间 SK360111~EXP360120 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

('SK360111', '合规风险评估', '["合规风险"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),

('SK360112', '合规制度制定', '["制度制定"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),

('MED360113', '合规培训实施', '["合规培训"]', 'METHOD', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360003', 3, 2, '[996000002]'),

('SK360114', '合规审查与审批', '["合规审查"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),

('SK360115', '三道防线协同', '["三道防线"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('SK360116', '反腐败与商业行为准则', '["反腐合规"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),


('MED360118', '合规举报与调查', '["举报调查"]', 'METHOD', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('SK360119', '监管沟通与问询回复', '["监管沟通"]', 'SKILL', NULL, '["51-1MS51QD79N"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),


-- [REVIEW] EXP360120 有合规体系建设经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 计量工程师（职位码: 51-2B8L3O6YSO）| 2026-11-29 | 编码区间 SK360121~EXP360132 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


('SK360121', '计量器具检定校准', '["检定校准"]', 'SKILL', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000001,996000002]'),
('MED360122', '校准规程执行', '["校准规程"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),


('MED360124', '计量标准维护', '["计量标准"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),
('MED360125', '期间核查', '["周期核查"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),


('MED360127', '校准证书解读', '["证书解读"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('MED360128', '测量系统分析', '["MSA"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('MED360129', '计量台账与周期管理', '["周期管理"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),

('MED360130', '实验室环境监控', '["环境监控"]', 'METHOD', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('SK360131', '量值溯源管理', '["量值溯源"]', 'SKILL', NULL, '["51-2B8L3O6YSO"]', 'MINED', 'SK360004', 3, 2, '[996000002]'),

('EXP360132', '有计量确认与体系运行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成1类以上测量设备的全周期计量管理"}', '["51-2B8L3O6YSO"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);

COMMIT;

-- [REVIEW] EXP360132 有计量确认与体系运行经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-089 专业服务 × 职位 劳务派遣专员（职位码: 51-5LEUR8126）| 2026-11-29 | 编码区间 SK360133~EXP360143 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


('SK360133', '劳务派遣协议管理', '["派遣协议"]', 'SKILL', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360005', 3, 2, '[996000002]'),
('MED360134', '派遣人员招募组织', '["派遣招募"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),


('MED360136', '派遣人员台账与合同管理', '["派遣台账"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('MED360137', '社保公积金代办', '["社保代办"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),


('MED360139', '劳动纪律与考勤管理', '["考勤管理"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),
('SK360140', '用工合规检查', '["用工合规"]', 'SKILL', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),


('MED360142', '派遣人员培训组织', '["派遣培训"]', 'METHOD', NULL, '["51-5LEUR8126"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('EXP360143', '有劳务派遣全流程操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理100人以上派遣人员的入转调离"}', '["51-5LEUR8126"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);


-- [REVIEW] EXP360143 有劳务派遣全流程操作经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-089 专业服务 × 职位 合同管理专员（职位码: LI-1OD814M9DU）| 2026-11-29 | 编码区间 SK360144~EXP360155 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

('SK360144', '合同评审', '["合同起草与评审"]', 'SKILL', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),

('MED360145', '合同模板与条款库建设', '["条款库"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),
('MED360146', '合同审批流程管理', '["审批流程"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),


('MED360148', '合同变更与补充协议', '["变更协议"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360005', 3, 2, '[996000001]'),
('MED360149', '合同归档与台账', '["合同台账"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360007', 3, 2, '[996000001]'),


('SK360151', '合同风险条款识别', '["风险条款"]', 'SKILL', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360005', 3, 2, '[996000001,996000002]'),
('SK360152', '采购与服务合同管理', '["采购合同"]', 'SKILL', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),


('MED360154', '合同数据统计分析', '["合同统计"]', 'METHOD', NULL, '["LI-1OD814M9DU"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
COMMIT;


-- BATCH: 行业 BOSS-089 专业服务 × 职位 财务分析师（职位码: LI-1T98WZLHLR）| 2026-11-29 | 编码区间 SK360156~EXP360164 | 来源清单 [996000001] 专业服务行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [996000002] 专业服务项目交付与客户管理公开实务资料 | 综合公开资料 | https://www.zhipin.com/ | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

('SK360156', '预算编制与控制', '["预算管理"]', 'SKILL', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),

('MED360157', '经营偏差分析', '["偏差分析"]', 'METHOD', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),

('MED360158', '现金流预测', '["资金预测"]', 'METHOD', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),

('SK360159', '管理报告编制', '["管理报告"]', 'SKILL', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360004', 3, 2, '[996000001]'),


('SK360161', '财务模型搭建', '["财务建模"]', 'SKILL', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),
('MED360162', '决策支持测算', '["决策测算"]', 'METHOD', NULL, '["LI-1T98WZLHLR"]', 'MINED', 'SK360006', 3, 2, '[996000001]'),


COMMIT;
-- [REVIEW] EXP360164 有经营分析与决策支持经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
('MED360165', '客户接待与需求初诊', '["需求初诊"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),


('MED360167', '咨询服务报价', '["服务报价"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),
('MED360168', '试用与诊断服务执行', '["诊断服务"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),


('MED360170', '交付启动协调', '["交付启动"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360003', 3, 2, '[996000001]'),
('MED360171', '续约与转介绍', '["续约转介绍"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),

('MED360172', '市场活动支持', '["市场活动"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),

('MED360173', '线上咨询渠道运营', '["渠道运营"]', 'METHOD', NULL, '["FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[996000001]'),

('EXP360174', '有咨询服务成单与续约经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度成单10个以上客户且续约率达标"}', '["FJ-288LSTPIT1"]', 'LLM_GEN', 'SK360002', 3, 2, NULL);

COMMIT;

-- [REVIEW] EXP360174 有咨询服务成单与续约经验 | LLM_GEN 待人工补充来源

-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+专业服务JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/

-- BATCH: 行业 BOSS-089 专业服务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480001~EXP480008 | 来源清单 [998300001] | 覆盖: 客户开发/项目交付/知识管理/合规风控/数据分析/服务运营 6 域新增 8 条 L2（行业限定，parent=树内职位域节点，L1 经 11 文件关联回挂） | 缺口: 存量 EXP360064/EXP360120/EXP360155/EXP360164 为无行业限定通用词，按规范⑥报告制列入违规清单不改行


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('EXP480001', '有专业服务投标提案与竞标经验', '["投标提案经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导或核心参与2个以上专业服务投标并中标1个以上"}', '["58-1OVRCJY48G","FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[998300001]'),
  ('EXP480002', '有专业服务客户续约与账户经营经验', '["专业服务客户经营经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立维护3个以上机构客户且年度续约率达标"}', '["58-1OVRCJY48G","FJ-288LSTPIT1"]', 'MINED', 'SK360002', 3, 2, '[998300001]'),


  ('EXP480004', '有专业服务项目验收与回款管理经验', '["专业服务回款管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成2个以上项目验收并跟进回款节点按期到账"}', '["51-F1I044IIP"]', 'MINED', 'SK360003', 3, 2, '[998300001]'),
  ('EXP480005', '有专业服务知识库与案例沉淀经验', '["专业服务案例沉淀经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导沉淀10个以上项目案例入库并推行复用"}', '["58-1OVRCJY48G","LI-1JUAMDK9D3"]', 'MINED', 'SK360004', 3, 2, '[998300001]'),


  ('EXP480007', '有专业服务数据报告与洞察交付经验', '["专业服务洞察报告经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立交付5份以上经营或行业数据洞察报告获客户采纳"}', '["LI-1T98WZLHLR","58-1OVRCJY48G"]', 'MINED', 'SK360006', 3, 2, '[998300001]'),
  ('EXP480008', '有专业服务团队排班与工时管理经验', '["专业服务工时管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理10人以上项目团队工时与排班满1年"}', '["51-F1I044IIP","51-5LEUR8126"]', 'MINED', 'SK360007', 3, 2, '[998300001]');


-- [REVIEW] EXP480001 有专业服务投标提案与竞标经验 待人工复核
-- [REVIEW] EXP480002 有专业服务客户续约与账户经营经验 待人工复核


-- [REVIEW] EXP480004 有专业服务项目验收与回款管理经验 待人工复核

-- [REVIEW] EXP480005 有专业服务知识库与案例沉淀经验 待人工复核

-- [REVIEW] EXP480006 有专业服务合规风险排查与整改经验 待人工复核

-- [REVIEW] EXP480007 有专业服务数据报告与洞察交付经验 待人工复核

-- [REVIEW] EXP480008 有专业服务团队排班与工时管理经验 待人工复核


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
('EXP360064', '有内控与专项审计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与2个以上内控或专项审计项目"}', '["LI-17T545E381"]', 'LLM_GEN', 'SK360003', 3, 2, NULL),
('EXP360120', '有合规体系建设经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导搭建1套以上企业合规管理体系"}', '["51-1MS51QD79N"]', 'LLM_GEN', 'SK360003', 3, 2, NULL),
('EXP360164', '有经营分析与决策支持经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立输出月度经营分析报告1年以上"}', '["LI-1T98WZLHLR"]', 'LLM_GEN', 'SK360003', 3, 2, NULL);
COMMIT;
