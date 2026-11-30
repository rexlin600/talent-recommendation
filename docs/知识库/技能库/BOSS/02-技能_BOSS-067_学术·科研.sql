-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-067 学术·科研 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK181055~SK181058 | 来源清单 | 覆盖: 4个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181055', '学术科研行业技能域', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK", "JC-2FLL2X9XKM", "JC-1VYAB31BI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK181056', '科研项目管理技能域', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK", "JC-1Q4HL75FHD", "JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181055', 2, 2, NULL),
  ('SK181057', '科研执行技能域', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM", "JC-D8DKOLRWR", "JC-LMU75VCAE"]', 'LLM_GEN', 'SK181055', 2, 2, NULL),
  ('SK181058', '学术支持与合规技能域', '[]', 'SKILL', NULL, '["JC-1VYAB31BI", "JC-2ESPIG7KTI", "JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181055', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK181055 学术科研行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181056 科研项目管理技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181057 科研执行技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181058 学术支持与合规技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研项目管理岗（职位码: JC-1ESPFLSLOK）| 2026-11-29 | 编码区间 SK181059~SK181078 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181059', '课题立项管理', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181060', '基金项目申报组织', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181061', '中期检查组织', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181062', '结题验收组织', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181063', '科研经费预算执行', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181064', '项目档案管理', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181065', '科研统计报表', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181066', '横向课题合同管理', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181067', '成果登记与归档', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181068', '学术会议组织协调', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181069', '专家评审邀请', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181070', '科研绩效核算', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181071', '项目申报书形式审查', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('TOL181072', '科研平台系统操作', '[]', 'TOOL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('EXP181073', '有科研项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研管理或项目管理经验"}', '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181074', '跨部门科研协调', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181075', '项目风险评估与预警', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181076', '科研数据安全审查', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181077', '研究生项目管理协助', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181078', '仪器平台共享调度', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181059 课题立项管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181060 基金项目申报组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181061 中期检查组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181062 结题验收组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181063 科研经费预算执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181064 项目档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181065 科研统计报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181066 横向课题合同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181067 成果登记与归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181068 学术会议组织协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181069 专家评审邀请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181070 科研绩效核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181071 项目申报书形式审查 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181072 科研平台系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181073 有科研项目管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181074 跨部门科研协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181075 项目风险评估与预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181076 科研数据安全审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181077 研究生项目管理协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181078 仪器平台共享调度 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研项目经理（职位码: JC-1Q4HL75FHD）| 2026-11-29 | 编码区间 SK181079~SK181088 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181079', '技术方案统筹', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181080', '项目里程碑评审', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181081', '子任务分解与派工', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181082', '交付物质量把关', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('EXP181083', '有科研项目经理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研项目经理或课题负责人经验"}', '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181084', '科研团队任务协调', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181085', '成果转化对接', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181086', '知识产权布局协助', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181087', '测试验证计划管理', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181088', '项目风险与变更控制', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181079 技术方案统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181080 项目里程碑评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181081 子任务分解与派工 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181082 交付物质量把关 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181083 有科研项目经理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181084 科研团队任务协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181085 成果转化对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181086 知识产权布局协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181087 测试验证计划管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181088 项目风险与变更控制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研管理经理（职位码: JC-1I3QBS9EZC）| 2026-11-29 | 编码区间 SK181089~SK181102 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181089', '科研管理制度建设', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181090', '科研绩效考核设计', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181091', '学术委员会秘书事务', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181092', '学科建设规划协助', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181093', '产学研合作推进', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181094', '科研平台建设', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181095', '科研队伍规划', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181096', '博士后流动站事务', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('EXP181097', '有科研管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明高校或院所科研管理经验"}', '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181098', '科研诚信制度宣贯', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181099', '大型仪器开放共享管理', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181100', '科研信息化建设', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181101', '纵向纵向课题台账', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181102', '对外科技合作洽谈', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181089 科研管理制度建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181090 科研绩效考核设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181091 学术委员会秘书事务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181092 学科建设规划协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181093 产学研合作推进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181094 科研平台建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181095 科研队伍规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181096 博士后流动站事务 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181097 有科研管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181098 科研诚信制度宣贯 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181099 大型仪器开放共享管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181100 科研信息化建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181101 纵向纵向课题台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181102 对外科技合作洽谈 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研管理专员（职位码: JC-1U8BJDT6I9）| 2026-11-29 | 编码区间 SK181103~SK181117 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181103', '项目申报材料收集', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181104', '科研经费报销初审', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181105', '学术活动通知与签到', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181106', '专家评审会务支持', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181107', '论文收录检索证明办理', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181108', '专利年费缴纳跟进', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181109', '研究生学位材料流转', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('EXP181110', '有科研管理助理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研秘书或科研助理经验"}', '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181111', '科研公章用印登记', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181112', '横向合同盖章流转', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181113', '学术讲座组织执行', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181114', '科研项目立项待办提醒', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181115', '校级科研评审材料装订', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181116', '科研设备台账更新', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181117', '月度科研简报编写', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181103 项目申报材料收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181104 科研经费报销初审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181105 学术活动通知与签到 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181106 专家评审会务支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181107 论文收录检索证明办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181108 专利年费缴纳跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181109 研究生学位材料流转 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181110 有科研管理助理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181111 科研公章用印登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181112 横向合同盖章流转 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181113 学术讲座组织执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181114 科研项目立项待办提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181115 校级科研评审材料装订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181116 科研设备台账更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181117 月度科研简报编写 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研经费管理主管（职位码: JC-2NFVWTM1B1）| 2026-11-29 | 编码区间 SK181118~SK181136 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181118', '科研经费预算审核', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181119', '经费开支合规审查', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181120', '间接费用分摊核算', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181121', '设备采购经费管理', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181122', '劳务费与绩效发放审核', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181123', '结题财务审计配合', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181124', '经费调剂审批流转', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181125', '横向经费到账确认', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181126', '科研经费政策解读', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181127', '预算科目设置指导', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181128', '报销单据复核', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('EXP181129', '有科研财务经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研经费或财务审核经验"}', '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('TOL181130', '经费预算软件操作', '[]', 'TOOL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181131', '科研经费决算报表编制', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181132', '专项资金台账管理', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181133', '经费使用进度督导', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181134', '审计问题整改跟踪', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181135', '科研成本测算支持', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181136', '税务与票据合规把关', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181118 科研经费预算审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181119 经费开支合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181120 间接费用分摊核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181121 设备采购经费管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181122 劳务费与绩效发放审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181123 结题财务审计配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181124 经费调剂审批流转 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181125 横向经费到账确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181126 科研经费政策解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181127 预算科目设置指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181128 报销单据复核 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181129 有科研财务经验 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181130 经费预算软件操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181131 科研经费决算报表编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181132 专项资金台账管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181133 经费使用进度督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181134 审计问题整改跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181135 科研成本测算支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181136 税务与票据合规把关 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 博士后科研人员（职位码: JC-2FLL2X9XKM）| 2026-11-29 | 编码区间 SK181137~SK181155 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181137', '实验方案设计', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181138', '实验记录与原始数据管理', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181139', '统计分析建模', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181140', '论文投稿与返修', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181141', '学术会议报告', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181142', '基金申请书撰写参与', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181143', '开题与中期报告', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181144', '合作课题研究', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181145', '研究生联合指导', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181146', '学术前沿跟踪', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181147', '数据可视化呈现', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181148', '同行评议回应', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181149', '实验设备操作', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('EXP181150', '有高水平论文产出要求', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "岗位注明论文产出或成果指标考核"}', '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181151', '学术合作网络拓展', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181152', '专利申请参与', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181153', '组会汇报', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181154', '研究方向规划', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181155', '学术伦理规范遵守', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181137 实验方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181138 实验记录与原始数据管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181139 统计分析建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181140 论文投稿与返修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181141 学术会议报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181142 基金申请书撰写参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181143 开题与中期报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181144 合作课题研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181145 研究生联合指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181146 学术前沿跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181147 数据可视化呈现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181148 同行评议回应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181149 实验设备操作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181150 有高水平论文产出要求 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181151 学术合作网络拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181152 专利申请参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181153 组会汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181154 研究方向规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181155 学术伦理规范遵守 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研员（职位码: JC-D8DKOLRWR）| 2026-11-29 | 编码区间 SK181156~SK181165 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181156', '数据采集与清洗', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181157', '科研数据归档', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181158', '测试与分析委托对接', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('MED181159', '实验异常排查', '[]', 'METHOD', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('EXP181160', '有科研助理或研究经历', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研或研发助理经历"}', '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181161', '实验安全规范执行', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('MED181162', '对照实验设计', '[]', 'METHOD', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181163', '仪器校准与维护', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181164', '科研图像处理分析', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181165', '阶段性研究报告', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181156 数据采集与清洗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181157 科研数据归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181158 测试与分析委托对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181159 实验异常排查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181160 有科研助理或研究经历 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181161 实验安全规范执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181162 对照实验设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181163 仪器校准与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181164 科研图像处理分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181165 阶段性研究报告 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研岗（职位码: JC-LMU75VCAE）| 2026-11-29 | 编码区间 SK181166~SK181171 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 21条(新6+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181166', '课题任务执行', '[]', 'SKILL', NULL, '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181167', '标准方法开发验证', '[]', 'SKILL', NULL, '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('EXP181168', '有科研工作经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研岗位工作经验"}', '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181169', '跨组技术交流', '[]', 'SKILL', NULL, '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181170', '样品台账管理', '[]', 'SKILL', NULL, '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181171', '课题结题材料整理', '[]', 'SKILL', NULL, '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181166 课题任务执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181167 标准方法开发验证 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181168 有科研工作经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181169 跨组技术交流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181170 样品台账管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181171 课题结题材料整理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研技术员（职位码: JC-5VPQITI7C）| 2026-11-29 | 编码区间 SK181172~SK181186 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181172', '设备故障维修跟进', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181173', '样品采集与前处理', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181174', '测试流程标准化', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181175', '检测数据录入', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181176', '大型仪器预约管理', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181177', '实验室耗材盘点', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181178', '实验废液废物处置', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181179', '操作规程修订', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181180', '新技术方法培训协助', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('EXP181181', '有实验室技术员经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明实验室技术员或检测员经验"}', '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181182', '实验环境监控记录', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181183', '标准品与质控品管理', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181184', '设备使用培训开展', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181185', '维修备件台账', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181186', '实验室安全检查配合', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181172 设备故障维修跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181173 样品采集与前处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181174 测试流程标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181175 检测数据录入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181176 大型仪器预约管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181177 实验室耗材盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181178 实验废液废物处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181179 操作规程修订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181180 新技术方法培训协助 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181181 有实验室技术员经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181182 实验环境监控记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181183 标准品与质控品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181184 设备使用培训开展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181185 维修备件台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181186 实验室安全检查配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研实验室助理（职位码: JC-101EIPFMU9）| 2026-11-29 | 编码区间 SK181187~SK181199 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181187', '实验器材清洗灭菌', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181188', '实验记录辅助登记', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181189', '实验室卫生与秩序维护', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181190', '文献资料整理归档', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181191', '实验预约登记协助', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181192', '气体与危化品管理', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181193', '应急喷淋洗眼设备检查', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('EXP181194', '有实验室辅助经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明实验室管理或助理经验"}', '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('MED181195', '试剂配制辅助', '[]', 'METHOD', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('MED181196', '培养基制备', '[]', 'METHOD', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('MED181197', '无菌操作辅助', '[]', 'METHOD', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181198', '外来人员参观接待', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181199', '物资采购申领协助', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181187 实验器材清洗灭菌 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181188 实验记录辅助登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181189 实验室卫生与秩序维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181190 文献资料整理归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181191 实验预约登记协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181192 气体与危化品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181193 应急喷淋洗眼设备检查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181194 有实验室辅助经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181195 试剂配制辅助 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181196 培养基制备 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181197 无菌操作辅助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181198 外来人员参观接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181199 物资采购申领协助 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研专员（职位码: JC-1VYAB31BI）| 2026-11-29 | 编码区间 SK181200~SK181211 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181200', '学术资料翻译', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181201', '学术简报编写', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181202', '科研档案管理', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181203', '调研问卷设计与实施', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181204', '访谈记录整理分析', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181205', '研究报告排版输出', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('EXP181206', '有科研支持经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研支持或研究助理经验"}', '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181207', '政策文件跟踪摘编', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181208', '学术公众号运营', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181209', '专家访谈预约协调', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181210', '数据库账号与权限管理', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181211', '科研秘书事务支持', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181200 学术资料翻译 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181201 学术简报编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181202 科研档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181203 调研问卷设计与实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181204 访谈记录整理分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181205 研究报告排版输出 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181206 有科研支持经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181207 政策文件跟踪摘编 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181208 学术公众号运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181209 专家访谈预约协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181210 数据库账号与权限管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181211 科研秘书事务支持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研学术助理（职位码: JC-2ESPIG7KTI）| 2026-11-29 | 编码区间 SK181212~SK181230 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181212', '学术日程管理', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181213', '差旅与会务安排', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181214', '学术报告幻灯整理', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('TOL181215', '文献管理软件使用', '[]', 'TOOL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181216', '手稿格式与投稿事务', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181217', '学术通信起草', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181218', '科研报销事务办理', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181219', '学术活动纪要整理', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181220', '访客学者接待', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181221', '组会材料准备', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181222', '学术邮件日程提醒', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('EXP181223', '有学术助理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学术助理或秘书经验"}', '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181224', '英文邮件沟通', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181225', '学术海报排版制作', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181226', '基金申报书格式校对', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181227', '学术日程日历维护', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181228', '线上会议组织支持', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181229', '学术档案管理', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181230', '讲座海报设计', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181212 学术日程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181213 差旅与会务安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181214 学术报告幻灯整理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181215 文献管理软件使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181216 手稿格式与投稿事务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181217 学术通信起草 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181218 科研报销事务办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181219 学术活动纪要整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181220 访客学者接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181221 组会材料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181222 学术邮件日程提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181223 有学术助理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181224 英文邮件沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181225 学术海报排版制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181226 基金申报书格式校对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181227 学术日程日历维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181228 线上会议组织支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181229 学术档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181230 讲座海报设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 学术助教（职位码: JC-1ZSOV92QOC）| 2026-11-29 | 编码区间 MED181231~SK181247 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED181231', '习题课组织', '[]', 'METHOD', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('MED181232', '答疑值守', '[]', 'METHOD', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('MED181233', '实验课辅助指导', '[]', 'METHOD', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181234', '考务协助组织', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181235', '成绩登记与统计', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181236', '教学材料准备', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181237', '课堂考勤管理', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181238', '学习困难学生辅导', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('TOL181239', '课程平台维护', '[]', 'TOOL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181240', '线上答疑群管理', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181241', '试卷装订归档', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('EXP181242', '有助教或家教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明助教、家教或辅导经验"}', '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181243', '课件资料更新协助', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181244', '学情反馈整理', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181245', '学生预约答疑管理', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181246', '题库维护协助', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181247', '教学评估材料收集', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED181231 习题课组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181232 答疑值守 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181233 实验课辅助指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181234 考务协助组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181235 成绩登记与统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181236 教学材料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181237 课堂考勤管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181238 学习困难学生辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181239 课程平台维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181240 线上答疑群管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181241 试卷装订归档 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181242 有助教或家教经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181243 课件资料更新协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181244 学情反馈整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181245 学生预约答疑管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181246 题库维护协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181247 教学评估材料收集 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研主管（职位码: JC-2R8FB5ERVZ）| 2026-11-29 | 编码区间 SK181248~SK181263 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181248', '科研团队任务分派', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181249', '课题进度督导', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181250', '实验方案评审把关', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181251', '科研质量管理体系', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181252', '科研写作审校', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181253', '项目申报材料审改', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181254', '科研绩效考核执行', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181255', '设备采购论证', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181256', '对外合作洽谈', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181257', '组会制度运行', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('EXP181258', '有科研团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研团队或实验室管理经验"}', '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181259', '研究生培养管理', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181260', '学术不端预防审查', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181261', '知识产权与保密管理', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181262', '科研预算编制审核', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181263', '青年人员带教培养', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181248 科研团队任务分派 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181249 课题进度督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181250 实验方案评审把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181251 科研质量管理体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181252 科研写作审校 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181253 项目申报材料审改 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181254 科研绩效考核执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181255 设备采购论证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181256 对外合作洽谈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181257 组会制度运行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181258 有科研团队管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181259 研究生培养管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181260 学术不端预防审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181261 知识产权与保密管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181262 科研预算编制审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181263 青年人员带教培养 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研诚信合规管理主管（职位码: JC-18EET3MY42）| 2026-11-29 | 编码区间 SK181264~SK181282 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181264', '学术不端调查配合', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181265', '论文查重审核组织', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181266', '科研诚信案件调查处理规则执行', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181267', '署名与贡献声明审核', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181268', '数据留存与可溯审查', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181269', '利益冲突申报管理', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181270', '伦理审查材料初审', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181271', '科研合同合规审查', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181272', '数据出境与保密审查', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181273', '培训与案例警示教育', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181274', '举报受理与记录', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181275', '整改跟踪闭环', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181276', '诚信档案管理', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('EXP181277', '有科研诚信或合规经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研诚信、伦理或合规管理经验"}', '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181278', '政策法规跟踪解读', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181279', '学术期刊合规咨询', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181280', '转基因与动物伦理专项', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181281', '调查报告撰写', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181282', '跨部门联合审查组织', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181264 学术不端调查配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181265 论文查重审核组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181266 科研诚信案件调查处理规则执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181267 署名与贡献声明审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181268 数据留存与可溯审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181269 利益冲突申报管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181270 伦理审查材料初审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181271 科研合同合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181272 数据出境与保密审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181273 培训与案例警示教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181274 举报受理与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181275 整改跟踪闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181276 诚信档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181277 有科研诚信或合规经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181278 政策法规跟踪解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181279 学术期刊合规咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181280 转基因与动物伦理专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181281 调查报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181282 跨部门联合审查组织 | LLM_GEN 待人工补充来源
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-067 学术·科研 技能树 | 2026-11-29 | N8 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK180001~SK210000

-- =============================================================

-- BATCH: 行业 BOSS-067 学术·科研 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK181055~SK181058 | 来源清单 | 覆盖: 4个(根+域) | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK181056', '科研项目管理技能域', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK", "JC-1Q4HL75FHD", "JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181055', 2, 2, NULL),
  ('SK181057', '科研执行技能域', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM", "JC-D8DKOLRWR", "JC-LMU75VCAE"]', 'LLM_GEN', 'SK181055', 2, 2, NULL),


COMMIT;
-- [REVIEW] SK181055 学术科研行业技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181056 科研项目管理技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181057 科研执行技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181058 学术支持与合规技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研项目管理岗（职位码: JC-1ESPFLSLOK）| 2026-11-29 | 编码区间 SK181059~SK181078 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181059', '课题立项管理', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181060', '基金项目申报组织', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),


  ('SK181062', '结题验收组织', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181063', '科研经费预算执行', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),


  ('SK181065', '科研统计报表', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181066', '横向课题合同管理', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),


  ('SK181068', '学术会议组织协调', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181069', '专家评审邀请', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),


  ('SK181071', '项目申报书形式审查', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('TOL181072', '科研平台系统操作', '[]', 'TOOL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),


  ('SK181074', '跨部门科研协调', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181075', '项目风险评估与预警', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),


  ('SK181077', '研究生项目管理协助', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181078', '仪器平台共享调度', '[]', 'SKILL', NULL, '["JC-1ESPFLSLOK"]', 'LLM_GEN', 'SK181056', 3, 2, NULL)


-- [REVIEW] SK181059 课题立项管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181060 基金项目申报组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181062 结题验收组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181063 科研经费预算执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181065 科研统计报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181066 横向课题合同管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181068 学术会议组织协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181069 专家评审邀请 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181070 科研绩效核算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181071 项目申报书形式审查 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL181072 科研平台系统操作 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181073 有科研项目管理经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181074 跨部门科研协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181075 项目风险评估与预警 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181076 科研数据安全审查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181077 研究生项目管理协助 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181078 仪器平台共享调度 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研项目经理（职位码: JC-1Q4HL75FHD）| 2026-11-29 | 编码区间 SK181079~SK181088 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181079', '技术方案统筹', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181080', '项目里程碑评审', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181081', '子任务分解与派工', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181082', '交付物质量把关', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('EXP181083', '有科研项目经理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研项目经理或课题负责人经验"}', '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181084', '科研团队任务协调', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181085', '成果转化对接', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181086', '知识产权布局协助', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181087', '测试验证计划管理', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181088', '项目风险与变更控制', '[]', 'SKILL', NULL, '["JC-1Q4HL75FHD"]', 'LLM_GEN', 'SK181056', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181079 技术方案统筹 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181081 子任务分解与派工 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181082 交付物质量把关 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181084 科研团队任务协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181085 成果转化对接 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181087 测试验证计划管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181088 项目风险与变更控制 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK181089', '科研管理制度建设', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181090', '科研绩效考核设计', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181091', '学术委员会秘书事务', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181092', '学科建设规划协助', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181093', '产学研合作推进', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181094', '科研平台建设', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181095', '科研队伍规划', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181096', '博士后流动站事务', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('EXP181097', '有科研管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明高校或院所科研管理经验"}', '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181098', '科研诚信制度宣贯', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181099', '大型仪器开放共享管理', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181100', '科研信息化建设', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181101', '纵向纵向课题台账', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181102', '对外科技合作洽谈', '[]', 'SKILL', NULL, '["JC-1I3QBS9EZC"]', 'LLM_GEN', 'SK181056', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181089 科研管理制度建设 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181090 科研绩效考核设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181092 学科建设规划协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181093 产学研合作推进 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181095 科研队伍规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181096 博士后流动站事务 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181098 科研诚信制度宣贯 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181099 大型仪器开放共享管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181101 纵向纵向课题台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181102 对外科技合作洽谈 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK181103', '项目申报材料收集', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),


  ('SK181105', '学术活动通知与签到', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181106', '专家评审会务支持', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181107', '论文收录检索证明办理', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181108', '专利年费缴纳跟进', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181109', '研究生学位材料流转', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('EXP181110', '有科研管理助理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研秘书或科研助理经验"}', '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181111', '科研公章用印登记', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181112', '横向合同盖章流转', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181113', '学术讲座组织执行', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181114', '科研项目立项待办提醒', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181115', '校级科研评审材料装订', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181116', '科研设备台账更新', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181117', '月度科研简报编写', '[]', 'SKILL', NULL, '["JC-1U8BJDT6I9"]', 'LLM_GEN', 'SK181056', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181103 项目申报材料收集 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181104 科研经费报销初审 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181105 学术活动通知与签到 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181106 专家评审会务支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181107 论文收录检索证明办理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181108 专利年费缴纳跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181109 研究生学位材料流转 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181110 有科研管理助理经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181112 横向合同盖章流转 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181113 学术讲座组织执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181115 校级科研评审材料装订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181116 科研设备台账更新 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研经费管理主管（职位码: JC-2NFVWTM1B1）| 2026-11-29 | 编码区间 SK181118~SK181136 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK181119', '经费开支合规审查', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181120', '间接费用分摊核算', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),


  ('SK181122', '劳务费与绩效发放审核', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181123', '结题财务审计配合', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),


  ('SK181125', '横向经费到账确认', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),
  ('SK181126', '科研经费政策解读', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),


  ('SK181128', '报销单据复核', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('EXP181129', '有科研财务经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研经费或财务审核经验"}', '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('TOL181130', '经费预算软件操作', '[]', 'TOOL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181131', '科研经费决算报表编制', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181132', '专项资金台账管理', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181133', '经费使用进度督导', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181134', '审计问题整改跟踪', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181135', '科研成本测算支持', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL),

  ('SK181136', '税务与票据合规把关', '[]', 'SKILL', NULL, '["JC-2NFVWTM1B1"]', 'LLM_GEN', 'SK181056', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181118 科研经费预算审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181119 经费开支合规审查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181120 间接费用分摊核算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181121 设备采购经费管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181122 劳务费与绩效发放审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181123 结题财务审计配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181124 经费调剂审批流转 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181125 横向经费到账确认 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181126 科研经费政策解读 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181127 预算科目设置指导 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181128 报销单据复核 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181129 有科研财务经验 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181130 经费预算软件操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181132 专项资金台账管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181133 经费使用进度督导 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181135 科研成本测算支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181136 税务与票据合规把关 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK181137', '实验方案设计', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('SK181139', '统计分析建模', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181140', '论文投稿与返修', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('SK181142', '基金申请书撰写参与', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181143', '开题与中期报告', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('SK181145', '研究生联合指导', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181146', '学术前沿跟踪', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('SK181148', '同行评议回应', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181149', '实验设备操作', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('SK181151', '学术合作网络拓展', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181152', '专利申请参与', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181153', '组会汇报', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181154', '研究方向规划', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181155', '学术伦理规范遵守', '[]', 'SKILL', NULL, '["JC-2FLL2X9XKM"]', 'LLM_GEN', 'SK181057', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181137 实验方案设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181138 实验记录与原始数据管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181139 统计分析建模 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181140 论文投稿与返修 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181141 学术会议报告 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181142 基金申请书撰写参与 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181143 开题与中期报告 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181144 合作课题研究 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181145 研究生联合指导 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181146 学术前沿跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181147 数据可视化呈现 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181148 同行评议回应 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181149 实验设备操作 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181150 有高水平论文产出要求 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181151 学术合作网络拓展 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181152 专利申请参与 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181153 组会汇报 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181154 研究方向规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181155 学术伦理规范遵守 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研员（职位码: JC-D8DKOLRWR）| 2026-11-29 | 编码区间 SK181156~SK181165 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注

START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK181157', '科研数据归档', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181158', '测试与分析委托对接', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('EXP181160', '有科研助理或研究经历', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研或研发助理经历"}', '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181161', '实验安全规范执行', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('SK181163', '仪器校准与维护', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181164', '科研图像处理分析', '[]', 'SKILL', NULL, '["JC-D8DKOLRWR"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK181156 数据采集与清洗 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181158 测试与分析委托对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181159 实验异常排查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181161 实验安全规范执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181162 对照实验设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181164 科研图像处理分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181165 阶段性研究报告 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('SK181166', '课题任务执行', '[]', 'SKILL', NULL, '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181167', '标准方法开发验证', '[]', 'SKILL', NULL, '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181169', '跨组技术交流', '[]', 'SKILL', NULL, '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181170', '样品台账管理', '[]', 'SKILL', NULL, '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181171', '课题结题材料整理', '[]', 'SKILL', NULL, '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181166 课题任务执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181167 标准方法开发验证 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181168 有科研工作经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181169 跨组技术交流 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181170 样品台账管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181171 课题结题材料整理 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研技术员（职位码: JC-5VPQITI7C）| 2026-11-29 | 编码区间 SK181172~SK181186 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181172', '设备故障维修跟进', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181173', '样品采集与前处理', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181174', '测试流程标准化', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181175', '检测数据录入', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181176', '大型仪器预约管理', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181177', '实验室耗材盘点', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181178', '实验废液废物处置', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181179', '操作规程修订', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181180', '新技术方法培训协助', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('SK181182', '实验环境监控记录', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181183', '标准品与质控品管理', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('SK181185', '维修备件台账', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181186', '实验室安全检查配合', '[]', 'SKILL', NULL, '["JC-5VPQITI7C"]', 'LLM_GEN', 'SK181057', 3, 2, NULL)


-- [REVIEW] SK181172 设备故障维修跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181173 样品采集与前处理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181175 检测数据录入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181176 大型仪器预约管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181178 实验废液废物处置 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181179 操作规程修订 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181180 新技术方法培训协助 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181181 有实验室技术员经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181182 实验环境监控记录 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181183 标准品与质控品管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181184 设备使用培训开展 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181185 维修备件台账 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181186 实验室安全检查配合 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研实验室助理（职位码: JC-101EIPFMU9）| 2026-11-29 | 编码区间 SK181187~SK181199 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181187', '实验器材清洗灭菌', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181188', '实验记录辅助登记', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181189', '实验室卫生与秩序维护', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181190', '文献资料整理归档', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('SK181192', '气体与危化品管理', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('SK181193', '应急喷淋洗眼设备检查', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),


  ('MED181195', '试剂配制辅助', '[]', 'METHOD', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),
  ('MED181196', '培养基制备', '[]', 'METHOD', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('MED181197', '无菌操作辅助', '[]', 'METHOD', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181198', '外来人员参观接待', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL),

  ('SK181199', '物资采购申领协助', '[]', 'SKILL', NULL, '["JC-101EIPFMU9"]', 'LLM_GEN', 'SK181057', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181187 实验器材清洗灭菌 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181188 实验记录辅助登记 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181189 实验室卫生与秩序维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181190 文献资料整理归档 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181191 实验预约登记协助 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181192 气体与危化品管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181193 应急喷淋洗眼设备检查 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181194 有实验室辅助经验 | LLM_GEN 待人工补充来源


-- [REVIEW] MED181196 培养基制备 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181197 无菌操作辅助 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181199 物资采购申领协助 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研专员（职位码: JC-1VYAB31BI）| 2026-11-29 | 编码区间 SK181200~SK181211 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK181200', '学术资料翻译', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181201', '学术简报编写', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181203', '调研问卷设计与实施', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181204', '访谈记录整理分析', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('EXP181206', '有科研支持经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研支持或研究助理经验"}', '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181207', '政策文件跟踪摘编', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181209', '专家访谈预约协调', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181210', '数据库账号与权限管理', '[]', 'SKILL', NULL, '["JC-1VYAB31BI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


COMMIT;

-- [REVIEW] SK181200 学术资料翻译 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181201 学术简报编写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181202 科研档案管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181203 调研问卷设计与实施 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181204 访谈记录整理分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181205 研究报告排版输出 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181206 有科研支持经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181207 政策文件跟踪摘编 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181208 学术公众号运营 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181209 专家访谈预约协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181210 数据库账号与权限管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181211 科研秘书事务支持 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研学术助理（职位码: JC-2ESPIG7KTI）| 2026-11-29 | 编码区间 SK181212~SK181230 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181212', '学术日程管理', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181213', '差旅与会务安排', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181214', '学术报告幻灯整理', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('TOL181215', '文献管理软件使用', '[]', 'TOOL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181216', '手稿格式与投稿事务', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181218', '科研报销事务办理', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181219', '学术活动纪要整理', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181221', '组会材料准备', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181222', '学术邮件日程提醒', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181224', '英文邮件沟通', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181225', '学术海报排版制作', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181227', '学术日程日历维护', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181228', '线上会议组织支持', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181230', '讲座海报设计', '[]', 'SKILL', NULL, '["JC-2ESPIG7KTI"]', 'LLM_GEN', 'SK181058', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK181213 差旅与会务安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181214 学术报告幻灯整理 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL181215 文献管理软件使用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181216 手稿格式与投稿事务 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181217 学术通信起草 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181218 科研报销事务办理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181219 学术活动纪要整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181220 访客学者接待 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181221 组会材料准备 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181222 学术邮件日程提醒 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181223 有学术助理经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181224 英文邮件沟通 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181225 学术海报排版制作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181226 基金申报书格式校对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181227 学术日程日历维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181228 线上会议组织支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181229 学术档案管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181230 讲座海报设计 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-067 学术·科研 × 职位 学术助教（职位码: JC-1ZSOV92QOC）| 2026-11-29 | 编码区间 MED181231~SK181247 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('MED181231', '习题课组织', '[]', 'METHOD', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('MED181233', '实验课辅助指导', '[]', 'METHOD', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181234', '考务协助组织', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181236', '教学材料准备', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181237', '课堂考勤管理', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('TOL181239', '课程平台维护', '[]', 'TOOL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181240', '线上答疑群管理', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('EXP181242', '有助教或家教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明助教、家教或辅导经验"}', '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181243', '课件资料更新协助', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181245', '学生预约答疑管理', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181246', '题库维护协助', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181247', '教学评估材料收集', '[]', 'SKILL', NULL, '["JC-1ZSOV92QOC"]', 'LLM_GEN', 'SK181058', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED181231 习题课组织 | LLM_GEN 待人工补充来源

-- [REVIEW] MED181232 答疑值守 | LLM_GEN 待人工补充来源

-- [REVIEW] MED181233 实验课辅助指导 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181234 考务协助组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181235 成绩登记与统计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181236 教学材料准备 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181237 课堂考勤管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181238 学习困难学生辅导 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL181239 课程平台维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181240 线上答疑群管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181241 试卷装订归档 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181242 有助教或家教经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181243 课件资料更新协助 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181244 学情反馈整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181245 学生预约答疑管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181246 题库维护协助 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研主管（职位码: JC-2R8FB5ERVZ）| 2026-11-29 | 编码区间 SK181248~SK181263 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK181249', '课题进度督导', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181250', '实验方案评审把关', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181252', '科研写作审校', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181253', '项目申报材料审改', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181255', '设备采购论证', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181256', '对外合作洽谈', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('EXP181258', '有科研团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研团队或实验室管理经验"}', '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181259', '研究生培养管理', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181261', '知识产权与保密管理', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181262', '科研预算编制审核', '[]', 'SKILL', NULL, '["JC-2R8FB5ERVZ"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK181248 科研团队任务分派 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181250 实验方案评审把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181251 科研质量管理体系 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181253 项目申报材料审改 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181254 科研绩效考核执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181255 设备采购论证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181256 对外合作洽谈 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181257 组会制度运行 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181258 有科研团队管理经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181259 研究生培养管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181260 学术不端预防审查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181261 知识产权与保密管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181262 科研预算编制审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181263 青年人员带教培养 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-067 学术·科研 × 职位 科研诚信合规管理主管（职位码: JC-18EET3MY42）| 2026-11-29 | 编码区间 SK181264~SK181282 | 来源清单 [994000006] 国家自然科学基金项目指南 | 国家自然科学基金委员会 | https://www.nsfc.gov.cn/ [994000007] 科研诚信案件调查处理规则(试行) | 科技部 | https://www.most.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181264', '学术不端调查配合', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181265', '论文查重审核组织', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181266', '科研诚信案件调查处理规则执行', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181267', '署名与贡献声明审核', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181268', '数据留存与可溯审查', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181269', '利益冲突申报管理', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181270', '伦理审查材料初审', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181271', '科研合同合规审查', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181272', '数据出境与保密审查', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),

  ('SK181273', '培训与案例警示教育', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181274', '举报受理与记录', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181276', '诚信档案管理', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('EXP181277', '有科研诚信或合规经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研诚信、伦理或合规管理经验"}', '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181279', '学术期刊合规咨询', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),
  ('SK181280', '转基因与动物伦理专项', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL),


  ('SK181282', '跨部门联合审查组织', '[]', 'SKILL', NULL, '["JC-18EET3MY42"]', 'LLM_GEN', 'SK181058', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK181265 论文查重审核组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181266 科研诚信案件调查处理规则执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181268 数据留存与可溯审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181269 利益冲突申报管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181271 科研合同合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181272 数据出境与保密审查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181274 举报受理与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181275 整改跟踪闭环 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP181277 有科研诚信或合规经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181278 政策法规跟踪解读 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181279 学术期刊合规咨询 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181280 转基因与动物伦理专项 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181281 调查报告撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181282 跨部门联合审查组织 | LLM_GEN 待人工补充来源


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP181168', '有科研工作经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明科研岗位工作经验"}', '["JC-LMU75VCAE"]', 'LLM_GEN', 'SK181057', 3, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
