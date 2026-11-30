-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-100 医疗器械 技能树 | 2026-11-29 | N7 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+
-- =============================================================
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK151090~SK151095 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151090', '医疗器械行业技能域', '["医疗器械行业","医疗设备行业"]', 'SKILL', NULL, '["JC-1DPLKOATXK","JC-1AKDDLWJW6","JC-10TYJIQN98"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK151091', '器械研发与注册技能域', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK","JC-1AKDDLWJW6","JC-10TYJIQN98"]', 'LLM_GEN', 'SK151090', 2, 2, NULL),
  ('SK151092', '器械质量与生产技能域', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151090', 2, 2, NULL),
  ('SK151093', '器械供应链技能域', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0","JC-25QL9UJJ0L","JC-KAEKL6WK"]', 'LLM_GEN', 'SK151090', 2, 2, NULL),
  ('SK151094', '器械市场与销售技能域', '[]', 'SKILL', NULL, '["JC-1621NN1V3R","JC-19YKPWBZF9","JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151090', 2, 2, NULL),
  ('SK151095', '临床应用与售后技能域', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151090', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK151090 医疗器械行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151091 器械研发与注册技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151092 器械质量与生产技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151093 器械供应链技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151094 器械市场与销售技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151095 临床应用与售后技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 医疗器械研发工程师（职位码: JC-1DPLKOATXK）| 2026-11-29 | 编码区间 SK151096~EXP151115 | 来源清单 [993000016] 医疗器械注册与备案管理办法(总局令第47号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ [993000017] 医用电气设备安全通用要求(GB9706.1) | 国家标准化管理委员会 | https://openstd.samr.gov.cn/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151096', '器械设计开发', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),
  ('SK151097', '医疗器械设计开发策划', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'MINED', 'SK151096', 4, 2, '[993000016]'),
  ('SK151098', '用户需求与产品规格定义', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),
  ('SK151099', '机械结构设计', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),
  ('SK151100', '电子硬件设计', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),
  ('SK151101', '原型机制作与迭代', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),
  ('SK151102', 'BOM与物料选型', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),
  ('SK151103', '临床需求调研', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),
  ('SK151104', '专利检索与规避设计', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),
  ('SK151105', '医疗器械风险管理', '["ISO14971风险管理"]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'MINED', 'SK151096', 4, 2, '[993000016]'),
  ('SK151106', '器械验证与确认', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),
  ('SK151107', '设计验证测试', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),
  ('SK151108', '生物相容性评价', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),
  ('SK151109', '电气安全设计GB9706', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'MINED', 'SK151106', 4, 2, '[993000017]'),
  ('SK151110', 'EMC电磁兼容设计', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),
  ('SK151111', '灭菌确认与包装验证', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),
  ('SK151112', '器械稳定性与货架寿命研究', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),
  ('SK151113', '设计变更控制', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),
  ('SK151114', '医疗器械包装与标签设计', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),
  ('EXP151115', '有从立项到注册检验全流程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整主导过一个二类或三类器械从立项到注册检验"}', '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151096 器械设计开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151098 用户需求与产品规格定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151099 机械结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151100 电子硬件设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151101 原型机制作与迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151102 BOM与物料选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151103 临床需求调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151104 专利检索与规避设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151106 器械验证与确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151107 设计验证测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151108 生物相容性评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151110 EMC电磁兼容设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151111 灭菌确认与包装验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151112 器械稳定性与货架寿命研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151113 设计变更控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151114 医疗器械包装与标签设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151115 有从立项到注册检验全流程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 系统工程师(医疗器械)（职位码: JC-1AKDDLWJW6）| 2026-11-29 | 编码区间 SK151116~EXP151137 | 来源清单 [993000016] 医疗器械注册与备案管理办法(总局令第47号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151116', '系统架构与集成', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),
  ('SK151117', '医疗器械系统架构设计', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),
  ('SK151118', '系统需求分析与管理', '["需求追溯"]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),
  ('SK151119', '接口协议设计与集成', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),
  ('SK151120', 'HL7与DICOM接口', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),
  ('SK151121', '云平台与远程运维设计', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),
  ('SK151122', '系统联调与集成测试', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),
  ('SK151123', '软件质量与合规', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),
  ('SK151124', '医疗软件生命周期管理', '["IEC62304"]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151125', '医疗器械软件风险管理', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151126', '软件验证与确认测试', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151127', '算法验证与临床评估', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151128', '数据安全与隐私保护设计', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151129', '网络安全设计', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151130', '版本控制与配置管理', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151131', '软件更新与补丁管理', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151132', '故障模式与可靠性分析', '["FTA与FMEA"]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151133', '设计文档与可追溯性管理', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151134', '用户手册与技术文档编写', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151135', '系统工程跨团队协作', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),
  ('SK151136', '医疗器械软件注册审查指导原则应用', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'MINED', 'SK151123', 4, 2, '[993000016]'),
  ('EXP151137', '有医疗器械软件或系统交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过一个进入注册流程的医疗器械软件或系统"}', '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151116 系统架构与集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151117 医疗器械系统架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151118 系统需求分析与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151119 接口协议设计与集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151120 HL7与DICOM接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151121 云平台与远程运维设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151122 系统联调与集成测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151123 软件质量与合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151124 医疗软件生命周期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151125 医疗器械软件风险管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151126 软件验证与确认测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151127 算法验证与临床评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151128 数据安全与隐私保护设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151129 网络安全设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151130 版本控制与配置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151131 软件更新与补丁管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151132 故障模式与可靠性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151133 设计文档与可追溯性管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151134 用户手册与技术文档编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151135 系统工程跨团队协作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151137 有医疗器械软件或系统交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 产品注册专员（职位码: JC-10TYJIQN98）| 2026-11-29 | 编码区间 SK151138~EXP151157 | 来源清单 [993000016] 医疗器械注册与备案管理办法(总局令第47号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ [993000014] 医疗器械监督管理条例(国务院令第739号) | 国务院 | https://www.nmpa.gov.cn/xxgk/fgwj/flxzhfg/20250416172904188.html | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151138', '器械注册申报', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),
  ('SK151139', '医疗器械分类界定', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'MINED', 'SK151138', 4, 2, '[993000016]'),
  ('SK151140', '注册检验与型式试验跟进', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),
  ('SK151141', '注册临床评价', '["同品种比对"]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),
  ('SK151142', '免临床评价路径论证', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),
  ('SK151143', '注册变更与延续管理', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),
  ('SK151144', '体系核查配合', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),
  ('SK151145', '出口认证协调', '["CE FDA认证协调"]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),
  ('SK151146', 'UDI唯一标识实施', '["唯一器械标识"]', 'SKILL', NULL, '["JC-10TYJIQN98","JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),
  ('SK151147', '医疗器械唯一标识数据库填报', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),
  ('SK151148', '器械合规运营', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),
  ('SK151149', '说明书与标签合规审查', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'MINED', 'SK151148', 4, 2, '[993000016]'),
  ('SK151150', '生产许可证申请支持', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151148', 4, 2, NULL),
  ('SK151151', '医疗器械广告合规审查', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151148', 4, 2, NULL),
  ('SK151152', '不良事件监测与上报', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'MINED', 'SK151148', 4, 2, '[993000014]'),
  ('SK151153', '召回实施与报告', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151148', 4, 2, NULL),
  ('SK151154', '医疗器械法规跟踪', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'MINED', 'SK151148', 4, 2, '[993000014]'),
  ('SK151155', '跨部门注册资料协调', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),
  ('SK151156', '自查与整改报告', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151148', 4, 2, NULL),
  ('EXP151157', '有医疗器械首次注册获批经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整负责过一个二类或三类器械首次注册并获证"}', '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151138 器械注册申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151140 注册检验与型式试验跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151141 注册临床评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151142 免临床评价路径论证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151143 注册变更与延续管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151144 体系核查配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151145 出口认证协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151146 UDI唯一标识实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151147 医疗器械唯一标识数据库填报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151148 器械合规运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151150 生产许可证申请支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151151 医疗器械广告合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151153 召回实施与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151155 跨部门注册资料协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151156 自查与整改报告 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151157 有医疗器械首次注册获批经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 质量管理专员(器械)（职位码: JC-1E4FL12LX3）| 2026-11-29 | 编码区间 SK151158~EXP151179 | 来源清单 [993000014] 医疗器械监督管理条例(国务院令第739号) | 国务院 | https://www.nmpa.gov.cn/xxgk/fgwj/flxzhfg/20250416172904188.html [993000015] 医疗器械生产质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 24条(新22+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151158', 'QMS体系运行', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151092', 3, 2, NULL),
  ('SK151159', 'ISO13485体系维护', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL),
  ('SK151160', '医疗器械生产许可与备案管理', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'MINED', 'SK151158', 4, 2, '[993000014]'),
  ('SK151161', '内审与管理评审', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL),
  ('SK151162', '纠正预防措施管理', '["CAPA"]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL),
  ('SK151163', '体系文件培训与执行监督', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL),
  ('SK151164', '质量目标与KPI跟踪', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL),
  ('SK151165', '模拟召回演练', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL),
  ('SK151166', '生产质量监督', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151092', 3, 2, NULL),
  ('SK151167', '供应商质量管理', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151168', '来料检验管理', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151169', '过程检验与成品检验', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151170', '不合格品控制', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151171', '设计转换与量产导入', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151172', '生产过程确认', '["IQ OQ PQ"]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'MINED', 'SK151166', 4, 2, '[993000015]'),
  ('SK151173', '洁净车间环境监控', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151174', '灭菌过程控制', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151175', '批记录审核与放行', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151176', '产品技术要求编制', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151177', '留样与稳定性管理', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151178', '客户投诉质量处理', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('EXP151179', '有13485体系或注册核查经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程参与过一次体系核查或主导一次13485内审"}', '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151158 QMS体系运行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151159 ISO13485体系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151161 内审与管理评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151162 纠正预防措施管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151163 体系文件培训与执行监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151164 质量目标与KPI跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151165 模拟召回演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151166 生产质量监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151167 供应商质量管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151168 来料检验管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151169 过程检验与成品检验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151170 不合格品控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151171 设计转换与量产导入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151173 洁净车间环境监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151174 灭菌过程控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151175 批记录审核与放行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151176 产品技术要求编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151177 留样与稳定性管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151178 客户投诉质量处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151179 有13485体系或注册核查经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 供应链总监(医疗器械)（职位码: JC-2MSOI0BSE0）| 2026-11-29 | 编码区间 SK151180~EXP151202 | 来源清单 [993000014] 医疗器械监督管理条例(国务院令第739号) | 国务院 | https://www.nmpa.gov.cn/xxgk/fgwj/flxzhfg/20250416172904188.html | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151180', '供应链战略', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),
  ('SK151181', '供应链战略规划', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151182', '年度采购与预算计划', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151183', '供应商开发与评估体系', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151184', '关键物料国产替代计划', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151185', '供应商风险与双源策略', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151186', '关税与贸易合规管理', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151187', '供应链数字化系统选型', '["ERP SRM"]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151188', '团队建设与绩效管理', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151189', '库存与计划', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),
  ('SK151190', 'S&OP产销协同', '["产销平衡"]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151189', 4, 2, NULL),
  ('SK151191', '安全库存与周转优化', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151189', 4, 2, NULL),
  ('SK151192', '库龄与效期管理', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151189', 4, 2, NULL),
  ('SK151193', '断料风险预警', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151189', 4, 2, NULL),
  ('SK151194', '急单与插单调度', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151189', 4, 2, NULL),
  ('SK151195', '采购与物流执行', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),
  ('SK151196', '采购价格与成本管控', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151195', 4, 2, NULL),
  ('SK151197', '合同与框架协议管理', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151195', 4, 2, NULL),
  ('SK151198', '物流网络规划', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151195', 4, 2, NULL),
  ('SK151199', '温控运输管理', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151195', 4, 2, NULL),
  ('SK151200', '医疗器械储运合规', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'MINED', 'SK151195', 4, 2, '[993000014]'),
  ('SK151201', '绿色与合规采购', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151195', 4, 2, NULL),
  ('EXP151202', '有医疗器械供应链管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理过医疗器械企业端到端供应链三年以上"}', '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151180 供应链战略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151181 供应链战略规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151182 年度采购与预算计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151183 供应商开发与评估体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151184 关键物料国产替代计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151185 供应商风险与双源策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151186 关税与贸易合规管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151187 供应链数字化系统选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151188 团队建设与绩效管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151189 库存与计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151190 S&OP产销协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151191 安全库存与周转优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151192 库龄与效期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151193 断料风险预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151194 急单与插单调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151195 采购与物流执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151196 采购价格与成本管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151197 合同与框架协议管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151198 物流网络规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151199 温控运输管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151201 绿色与合规采购 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151202 有医疗器械供应链管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 医疗器械进出口专员（职位码: JC-25QL9UJJ0L）| 2026-11-29 | 编码区间 SK151203~EXP151224 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151203', '进出口业务操作', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),
  ('SK151204', '进出口订单处理', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151205', '报关报检操作', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151206', 'HS编码归类', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151207', '信用证与TT结算操作', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151208', '出口退税办理', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151209', '保税与加工贸易手册', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151210', '进出口数据统计申报', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151211', '售后退运与维修进出处理', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151212', '代理进口与转口操作', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151213', '外贸合规与单证', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),
  ('SK151214', '自由贸易协定关税利用', '["原产地证"]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),
  ('SK151215', '医疗器械出口资质文件准备', '["自由销售证书"]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),
  ('SK151216', '进口注册证与报关衔接', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),
  ('SK151217', '商务单证审核', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),
  ('SK151218', '熏蒸与木箱包装要求', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),
  ('SK151219', '外汇风险与汇率管理', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),
  ('SK151220', '海关AEO认证维护', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),
  ('SK151221', '危险品与冷链货代协调', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151222', '国际物流跟踪与异常处理', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151223', '出口目的国法规咨询', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),
  ('EXP151224', '有医疗器械进出口全流程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作医疗器械进出口全流程两年以上"}', '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151203 进出口业务操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151204 进出口订单处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151205 报关报检操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151206 HS编码归类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151207 信用证与TT结算操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151208 出口退税办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151209 保税与加工贸易手册 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151210 进出口数据统计申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151211 售后退运与维修进出处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151212 代理进口与转口操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151213 外贸合规与单证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151214 自由贸易协定关税利用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151215 医疗器械出口资质文件准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151216 进口注册证与报关衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151217 商务单证审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151218 熏蒸与木箱包装要求 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151219 外汇风险与汇率管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151220 海关AEO认证维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151221 危险品与冷链货代协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151222 国际物流跟踪与异常处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151223 出口目的国法规咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151224 有医疗器械进出口全流程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 进出口货代专员(医疗器械)（职位码: JC-KAEKL6WK）| 2026-11-29 | 编码区间 SK151225~EXP151246 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151225', '运输订舱操作', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),
  ('SK151226', '海运整柜拼箱订舱', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151227', '空运舱位与特种箱安排', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151228', '拖车与报关行调度', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151229', '舱单与提单制作', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151230', '冷链集装箱监控', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151231', '危险品运输文件', '["MSDS申报"]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151232', '船期延误应急改配', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151233', '免堆免箱申请', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151234', '转口与中转安排', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151235', '货代商务与客服', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),
  ('SK151236', '运价询价与比价', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151237', '客户询价报价响应', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151238', '物流成本核算', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151239', '货损货差理赔处理', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151240', '保价与保险办理', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151241', '目的港清关协调', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151242', '到门配送协调', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151243', '货代系统操作', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151244', '出口包装加固方案', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151245', '集装箱租赁与用箱管理', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('EXP151246', '有货代操作与单证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作海运空运订舱与单证一年以上"}', '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151225 运输订舱操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151226 海运整柜拼箱订舱 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151227 空运舱位与特种箱安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151228 拖车与报关行调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151229 舱单与提单制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151230 冷链集装箱监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151231 危险品运输文件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151232 船期延误应急改配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151233 免堆免箱申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151234 转口与中转安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151235 货代商务与客服 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151236 运价询价与比价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151237 客户询价报价响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151238 物流成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151239 货损货差理赔处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151240 保价与保险办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151241 目的港清关协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151242 到门配送协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151243 货代系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151244 出口包装加固方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151245 集装箱租赁与用箱管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151246 有货代操作与单证经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 器械商务发展经理（职位码: JC-1621NN1V3R）| 2026-11-29 | 编码区间 SK151247~EXP151269 | 来源清单 [993000014] 医疗器械监督管理条例(国务院令第739号) | 国务院 | https://www.nmpa.gov.cn/xxgk/fgwj/flxzhfg/20250416172904188.html | 覆盖: 24条(新23+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151247', 'BD合作拓展', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151248', '医疗器械渠道招商', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),
  ('SK151249', '经销商筛选与谈判', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),
  ('SK151250', '代理协议设计与签订', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),
  ('SK151251', '学术合作项目推进', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),
  ('SK151252', '医院客户关系开发', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),
  ('SK151253', 'KOL专家合作管理', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),
  ('SK151254', '商务数据分析与复盘', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),
  ('SK151255', '市场准入与策略', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151256', '招投标政策与市场准入研究', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),
  ('SK151257', '市场准入目录申报跟进', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),
  ('SK151258', '竞品与替代方案分析', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),
  ('SK151259', '区域市场规划与份额目标', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),
  ('SK151260', '配套耗材与设备捆绑方案', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),
  ('SK151261', '设备投放与合作分成模式设计', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),
  ('SK151262', '商务与合规', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151263', '商务政策与返利设计', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151262', 4, 2, NULL),
  ('SK151264', '经销商培训与赋能', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151262', 4, 2, NULL),
  ('SK151265', '展会与学术会议策划', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151262', 4, 2, NULL),
  ('SK151266', '合规商务费用管理', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'MINED', 'SK151262', 4, 2, '[993000014]'),
  ('SK151267', '客户资信与授信管理', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151262', 4, 2, NULL),
  ('SK151268', '跨区域协同与窜货管理', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151262', 4, 2, NULL),
  ('EXP151269', '有器械渠道BD或招商经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"开发并稳定运营十个以上渠道合作伙伴"}', '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151247 BD合作拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151248 医疗器械渠道招商 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151249 经销商筛选与谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151250 代理协议设计与签订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151251 学术合作项目推进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151252 医院客户关系开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151253 KOL专家合作管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151254 商务数据分析与复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151255 市场准入与策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151256 招投标政策与市场准入研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151257 市场准入目录申报跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151258 竞品与替代方案分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151259 区域市场规划与份额目标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151260 配套耗材与设备捆绑方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151261 设备投放与合作分成模式设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151262 商务与合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151263 商务政策与返利设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151264 经销商培训与赋能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151265 展会与学术会议策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151267 客户资信与授信管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151268 跨区域协同与窜货管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151269 有器械渠道BD或招商经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 医疗器械大区销售经理（职位码: JC-19YKPWBZF9）| 2026-11-29 | 编码区间 SK151270~EXP151291 | 来源清单 [993000014] 医疗器械监督管理条例(国务院令第739号) | 国务院 | https://www.nmpa.gov.cn/xxgk/fgwj/flxzhfg/20250416172904188.html | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151270', '区域销售管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151271', '大区销售目标制定与分解', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),
  ('SK151272', '重点医院客户管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),
  ('SK151273', '区域经销商管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),
  ('SK151274', '回款与应收账款管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),
  ('SK151275', '区域市场信息收集', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),
  ('SK151276', '销售漏斗与CRM管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),
  ('SK151277', '大项目运作与决策链分析', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),
  ('SK151278', '集采投标应对策略', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),
  ('SK151279', '区域学术推广会组织', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),
  ('SK151280', '团队与增长', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151281', '团队招聘与带教', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),
  ('SK151282', '佣金与考核政策执行', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),
  ('SK151283', '新产品上市推广', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),
  ('SK151284', '设备与耗材组合销售', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),
  ('SK151285', '临床科室拜访与需求收集', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),
  ('SK151286', '试用期医院试用机管理', '["装机试用管理"]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),
  ('SK151287', '竞情反馈与价格管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),
  ('SK151288', '客诉协调与技术支持调度', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),
  ('SK151289', '展会与区域品牌活动', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),
  ('SK151290', '合规销售行为管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'MINED', 'SK151270', 4, 2, '[993000014]'),
  ('EXP151291', '有区域销售目标达成经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续两个年度达成大区销售目标"}', '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151270 区域销售管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151271 大区销售目标制定与分解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151272 重点医院客户管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151273 区域经销商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151274 回款与应收账款管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151275 区域市场信息收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151276 销售漏斗与CRM管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151277 大项目运作与决策链分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151278 集采投标应对策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151279 区域学术推广会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151280 团队与增长 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151281 团队招聘与带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151282 佣金与考核政策执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151283 新产品上市推广 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151284 设备与耗材组合销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151285 临床科室拜访与需求收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151286 试用期医院试用机管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151287 竞情反馈与价格管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151288 客诉协调与技术支持调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151289 展会与区域品牌活动 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151291 有区域销售目标达成经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 医疗器械医药销售经理(全国)（职位码: JC-2D5MGDB63S）| 2026-11-29 | 编码区间 SK151292~EXP151313 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151292', '全国销售体系', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151293', '全国销售网络规划', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151294', '直销与分销模式设计', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151295', '总代理与省代政策制定', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151296', '销售政策与价格体系设计', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151297', '年度销售预算与预测', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151298', '跨大区协同与资源分配', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151299', '销售队伍梯队建设', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151300', '业绩考核与激励设计', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151301', '经营分析与经营例会', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151302', '库存与渠道压货平衡', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151303', '战略客户与准入', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151304', '全国重点客户战略客户管理', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),
  ('SK151305', '大型医院集团合作谈判', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),
  ('SK151306', '政府采购与军队采购跟进', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),
  ('SK151307', '市场准入与收费编码协调', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),
  ('SK151308', '进口与国产产品组合策略', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),
  ('SK151309', '全国学术营销计划', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151310', '合规风险与反商业贿赂管理', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151311', '客户分级与覆盖计划', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),
  ('SK151312', '品牌与市场定位协同', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('EXP151313', '有全国销售管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"统筹全国或大区销售体系五年以上"}', '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151292 全国销售体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151293 全国销售网络规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151294 直销与分销模式设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151295 总代理与省代政策制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151296 销售政策与价格体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151297 年度销售预算与预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151298 跨大区协同与资源分配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151299 销售队伍梯队建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151300 业绩考核与激励设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151301 经营分析与经营例会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151302 库存与渠道压货平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151303 战略客户与准入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151304 全国重点客户战略客户管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151305 大型医院集团合作谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151306 政府采购与军队采购跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151307 市场准入与收费编码协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151308 进口与国产产品组合策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151309 全国学术营销计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151310 合规风险与反商业贿赂管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151311 客户分级与覆盖计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151312 品牌与市场定位协同 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151313 有全国销售管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 维保销售经理(医疗器械)（职位码: JC-Q8FOKMNE7）| 2026-11-29 | 编码区间 SK151314~EXP151336 | 来源清单 | 覆盖: 24条(新23+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151314', '维保业务销售', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151315', '设备维保合同销售', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151316', '保修续约谈判', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151317', '设备体检与保养套餐设计', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151318', '备件销售管理', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151319', '以旧换新方案设计', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151320', '预防性维护计划推销', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151321', '培训服务销售', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151322', '保修条款与免责界定', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151323', '服务产品化', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151324', '维保服务成本测算', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151323', 4, 2, NULL),
  ('SK151325', '服务分级与SLA设计', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151323', 4, 2, NULL),
  ('SK151326', '客户设备全生命周期价值分析', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151323', 4, 2, NULL),
  ('SK151327', '客户设备台账管理', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151323', 4, 2, NULL),
  ('SK151328', '数据驱动的续约预测', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151323', 4, 2, NULL),
  ('SK151329', '服务交付协同', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151330', '工程师资源调度', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151329', 4, 2, NULL),
  ('SK151331', '客户应急维修响应', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151329', 4, 2, NULL),
  ('SK151332', '医院设备科关系维护', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151329', 4, 2, NULL),
  ('SK151333', '第三方维修竞争应对', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151329', 4, 2, NULL),
  ('SK151334', '服务满意度管理', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151329', 4, 2, NULL),
  ('SK151335', '维保应收与回款', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151329', 4, 2, NULL),
  ('EXP151336', '有设备维保或服务销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成维保续约率与服务收入双增长一个年度以上"}', '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151314 维保业务销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151315 设备维保合同销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151316 保修续约谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151317 设备体检与保养套餐设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151318 备件销售管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151319 以旧换新方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151320 预防性维护计划推销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151321 培训服务销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151322 保修条款与免责界定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151323 服务产品化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151324 维保服务成本测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151325 服务分级与SLA设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151326 客户设备全生命周期价值分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151327 客户设备台账管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151328 数据驱动的续约预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151329 服务交付协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151330 工程师资源调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151331 客户应急维修响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151332 医院设备科关系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151333 第三方维修竞争应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151334 服务满意度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151335 维保应收与回款 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151336 有设备维保或服务销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 医疗健康大客户销售经理（职位码: JC-1690K6C6PP）| 2026-11-29 | 编码区间 SK151337~EXP151359 | 来源清单 | 覆盖: 24条(新23+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151337', '大客户开拓管理', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151338', '医疗集团客户开发', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),
  ('SK151339', '客户高层关系建立', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),
  ('SK151340', '解决方案式销售设计', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),
  ('SK151341', '院内多部门决策链管理', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),
  ('SK151342', '客户预算周期管理', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),
  ('SK151343', '行业协会与学术圈层经营', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),
  ('SK151344', '试用装机与转销售转化', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),
  ('SK151345', '样机演示与临床体验组织', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),
  ('SK151346', '招投标与合同', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151347', '集团集中采购应对', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151346', 4, 2, NULL),
  ('SK151348', '招标文件解读与应标策略', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151346', 4, 2, NULL),
  ('SK151349', '商务谈判与合同签署', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151346', 4, 2, NULL),
  ('SK151350', '客户资信与授信申请', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151346', 4, 2, NULL),
  ('SK151351', '项目回款计划管理', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151346', 4, 2, NULL),
  ('SK151352', '客户经营', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151353', '跨产品线协同销售', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151352', 4, 2, NULL),
  ('SK151354', '客户满意度与复购管理', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151352', 4, 2, NULL),
  ('SK151355', '竞争对手大单复盘', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151352', 4, 2, NULL),
  ('SK151356', '合规礼品与费用管理', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151352', 4, 2, NULL),
  ('SK151357', 'CRM与大项目立项管理', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151352', 4, 2, NULL),
  ('SK151358', '客户年会与答谢活动', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151352', 4, 2, NULL),
  ('EXP151359', '有医疗行业大客户销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度大客户签约额占个人业绩六成以上"}', '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151337 大客户开拓管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151338 医疗集团客户开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151339 客户高层关系建立 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151340 解决方案式销售设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151341 院内多部门决策链管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151342 客户预算周期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151343 行业协会与学术圈层经营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151344 试用装机与转销售转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151345 样机演示与临床体验组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151346 招投标与合同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151347 集团集中采购应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151348 招标文件解读与应标策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151349 商务谈判与合同签署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151350 客户资信与授信申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151351 项目回款计划管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151352 客户经营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151353 跨产品线协同销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151354 客户满意度与复购管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151355 竞争对手大单复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151356 合规礼品与费用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151357 CRM与大项目立项管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151358 客户年会与答谢活动 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151359 有医疗行业大客户销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 销售工程师(超声影像产品)（职位码: JC-2EAPQ6RS71）| 2026-11-29 | 编码区间 SK151360~EXP151378 | 来源清单 | 覆盖: 23条(新19+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151360', '产品销售与演示', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151361', '超声产品线知识掌握', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151362', '临床科室需求诊断', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151363', '产品演示与对比测试组织', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151364', '竞品参数与话术应对', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151365', '投标技术参数响应', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151366', '换机升级方案设计', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151367', '探头与配件销售', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151368', '保修合同推荐', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151369', '报价与折扣申请', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151370', '医院采购流程跟进', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151371', '技术支持与培训', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151372', '装机调试与验收配合', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151371', 4, 2, NULL),
  ('SK151373', '基础故障排查', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151371', 4, 2, NULL),
  ('SK151374', '临床操作培训交付', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151371', 4, 2, NULL),
  ('SK151375', '与原厂技术团队协作', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151371', 4, 2, NULL),
  ('SK151376', '区域医院覆盖计划', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151377', '展会演示执行', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('EXP151378', '有医疗设备销售或应用培训经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度完成设备销售装机五台以上或培训医院二十家"}', '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151360 产品销售与演示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151361 超声产品线知识掌握 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151362 临床科室需求诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151363 产品演示与对比测试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151364 竞品参数与话术应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151365 投标技术参数响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151366 换机升级方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151367 探头与配件销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151368 保修合同推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151369 报价与折扣申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151370 医院采购流程跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151371 技术支持与培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151372 装机调试与验收配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151373 基础故障排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151374 临床操作培训交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151375 与原厂技术团队协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151376 区域医院覆盖计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151377 展会演示执行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151378 有医疗设备销售或应用培训经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 国内市场专员(超声影像产品)（职位码: JC-11FYOIC0VQ）| 2026-11-29 | 编码区间 SK151379~EXP151400 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151379', '市场推广与学术活动', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151380', '产品上市推广计划执行', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151381', '学术会议策划与执行', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151382', '临床专家KOL管理', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151383', '网络学术直播运营', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151384', '展会策划与执行', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151385', '培训课程组织', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151386', '销售工具与话术制作', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151387', '品牌物料与合规审核', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151388', '市场费用管理与核销', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151389', '市场分析与洞察', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151390', '学术文献与证据整理', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),
  ('SK151391', '竞品市场情报分析', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),
  ('SK151392', '产品定位与卖点提炼', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),
  ('SK151393', '客户满意度调研', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),
  ('SK151394', '数据分析与市场报告', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),
  ('SK151395', '新技术临床应用案例收集', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),
  ('SK151396', '渠道市场支持', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151397', '内训与产品认证考核', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),
  ('SK151398', '预算与ROI评估', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),
  ('SK151399', '跨部门产品反馈闭环', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),
  ('EXP151400', '有医疗器械市场推广经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操盘一个产品线年度市场推广计划"}', '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151379 市场推广与学术活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151380 产品上市推广计划执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151381 学术会议策划与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151382 临床专家KOL管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151383 网络学术直播运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151384 展会策划与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151385 培训课程组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151386 销售工具与话术制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151387 品牌物料与合规审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151388 市场费用管理与核销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151389 市场分析与洞察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151390 学术文献与证据整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151391 竞品市场情报分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151392 产品定位与卖点提炼 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151393 客户满意度调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151394 数据分析与市场报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151395 新技术临床应用案例收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151396 渠道市场支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151397 内训与产品认证考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151398 预算与ROI评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151399 跨部门产品反馈闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151400 有医疗器械市场推广经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 器械SPD管理员（职位码: JC-KR8947K2B）| 2026-11-29 | 编码区间 SK151401~EXP151422 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151401', 'SPD运营', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151095', 3, 2, NULL),
  ('SK151402', 'SPD耗材目录管理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151403', '定数化管理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151404', '扫码计费与一物一码核对', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151405', '术中耗材跟台供应', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151406', '高值耗材效期与批次管理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151407', '二级库补货与安全库存', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151408', 'SPD信息系统操作', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151409', '制度流程与培训执行', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151410', '库存与结算', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151095', 3, 2, NULL),
  ('SK151411', '库存盘点与差异处理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),
  ('SK151412', '供应商对账与结算', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),
  ('SK151413', '耗材费别与收费对照维护', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),
  ('SK151414', '数据报表与消耗分析', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),
  ('SK151415', '账实相符核查', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),
  ('SK151416', '退换货与效期预警处理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),
  ('SK151417', '应急耗材调配', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151418', '冷链耗材存储管理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151419', '手术室与科室沟通协调', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151420', '新品入院资料协调', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),
  ('SK151421', '质量问题耗材召回配合', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),
  ('EXP151422', '有医院SPD或耗材管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立运营医院耗材SPD二级库半年以上"}', '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151401 SPD运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151402 SPD耗材目录管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151403 定数化管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151404 扫码计费与一物一码核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151405 术中耗材跟台供应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151406 高值耗材效期与批次管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151407 二级库补货与安全库存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151408 SPD信息系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151409 制度流程与培训执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151410 库存与结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151411 库存盘点与差异处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151412 供应商对账与结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151413 耗材费别与收费对照维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151414 数据报表与消耗分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151415 账实相符核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151416 退换货与效期预警处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151417 应急耗材调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151418 冷链耗材存储管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151419 手术室与科室沟通协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151420 新品入院资料协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151421 质量问题耗材召回配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151422 有医院SPD或耗材管理经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+医疗器械JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-100 医疗器械 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480039~EXP480046 | 来源清单 [998300001] | 覆盖: 器械研发注册/质量生产/供应链/市场销售/临床应用售后 5 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP151246/EXP151291/EXP151313 无行业限定通用词已列违规清单
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480039', '有医疗器械临床试验或临床评价经验', '["器械临床评价经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导或核心参与1个以上器械临床试验或临床评价项目"}', '["JC-1DPLKOATXK","JC-10TYJIQN98"]', 'MINED', 'SK151091', 3, 2, '[998300001]'),
  ('EXP480040', '有器械设计变更与文档管控经验', '["器械设计变更管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理设计变更流程与DMR文档体系满1年"}', '["JC-1DPLKOATXK"]', 'MINED', 'SK151091', 3, 2, '[998300001]'),
  ('EXP480041', '有洁净车间与环境监测管理经验', '["洁净车间环境监测经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责洁净车间环境监测体系运行满1年且监测合格率达标"}', '["JC-1E4FL12LX3"]', 'MINED', 'SK151092', 3, 2, '[998300001]'),
  ('EXP480042', '有器械飞行检查与召回处置经验', '["器械飞检召回经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与1次以上飞行检查应对或主导1次以上产品召回处置"}', '["JC-1E4FL12LX3","JC-2MSOI0BSE0"]', 'MINED', 'SK151092', 3, 2, '[998300001]'),
  ('EXP480043', '有医疗器械冷链运输管理经验', '["器械冷链运输经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理医疗器械冷链运输链路满1年且温控达标率100%"}', '["JC-25QL9UJJ0L","JC-KAEKL6WK"]', 'MINED', 'SK151093', 3, 2, '[998300001]'),
  ('EXP480044', '有医院科室装机与验收交付经验', '["器械装机验收经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成10台以上设备装机调试与医院验收交付"}', '["JC-2EAPQ6RS71","JC-Q8FOKMNE7"]', 'MINED', 'SK151095', 3, 2, '[998300001]'),
  ('EXP480045', '有医疗器械学术会议推广经验', '["器械学术推广经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"策划或执行10场以上医疗器械学术推广会议"}', '["JC-11FYOIC0VQ","JC-19YKPWBZF9"]', 'MINED', 'SK151094', 3, 2, '[998300001]'),
  ('EXP480046', '有设备保养计划与备件管理经验', '["设备保养备件管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"制定并执行设备保养计划满1年且备件库存周转达标"}', '["JC-Q8FOKMNE7"]', 'MINED', 'SK151095', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480039 有医疗器械临床试验或临床评价经验 待人工复核
-- [REVIEW] EXP480040 有器械设计变更与文档管控经验 待人工复核
-- [REVIEW] EXP480041 有洁净车间与环境监测管理经验 待人工复核
-- [REVIEW] EXP480042 有器械飞行检查与召回处置经验 待人工复核
-- [REVIEW] EXP480043 有医疗器械冷链运输管理经验 待人工复核
-- [REVIEW] EXP480044 有医院科室装机与验收交付经验 待人工复核
-- [REVIEW] EXP480045 有医疗器械学术会议推广经验 待人工复核
-- [REVIEW] EXP480046 有设备保养计划与备件管理经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-100 医疗器械 技能树 | 2026-11-29 | N7 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+

-- =============================================================

-- BATCH: 行业 BOSS-100 医疗器械 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK151090~SK151095 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK151091', '器械研发与注册技能域', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK","JC-1AKDDLWJW6","JC-10TYJIQN98"]', 'LLM_GEN', 'SK151090', 2, 2, NULL),
  ('SK151092', '器械质量与生产技能域', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151090', 2, 2, NULL),


  ('SK151094', '器械市场与销售技能域', '[]', 'SKILL', NULL, '["JC-1621NN1V3R","JC-19YKPWBZF9","JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151090', 2, 2, NULL),
  ('SK151095', '临床应用与售后技能域', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151090', 2, 2, NULL);


-- [REVIEW] SK151090 医疗器械行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151091 器械研发与注册技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151092 器械质量与生产技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151093 器械供应链技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151094 器械市场与销售技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151095 临床应用与售后技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-100 医疗器械 × 职位 医疗器械研发工程师（职位码: JC-1DPLKOATXK）| 2026-11-29 | 编码区间 SK151096~EXP151115 | 来源清单 [993000016] 医疗器械注册与备案管理办法(总局令第47号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ [993000017] 医用电气设备安全通用要求(GB9706.1) | 国家标准化管理委员会 | https://openstd.samr.gov.cn/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151096', '器械设计开发', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),

  ('SK151097', '医疗器械设计开发策划', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'MINED', 'SK151096', 4, 2, '[993000016]'),

  ('SK151098', '用户需求与产品规格定义', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),


  ('SK151100', '电子硬件设计', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),
  ('SK151101', '原型机制作与迭代', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),


  ('SK151103', '临床需求调研', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),
  ('SK151104', '专利检索与规避设计', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151096', 4, 2, NULL),


  ('SK151106', '器械验证与确认', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),
  ('SK151107', '设计验证测试', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),


  ('SK151109', '电气安全设计GB9706', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'MINED', 'SK151106', 4, 2, '[993000017]'),
  ('SK151110', 'EMC电磁兼容设计', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),


  ('SK151112', '器械稳定性与货架寿命研究', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),
  ('SK151113', '设计变更控制', '[]', 'SKILL', NULL, '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL),


  ('EXP151115', '有从立项到注册检验全流程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整主导过一个二类或三类器械从立项到注册检验"}', '["JC-1DPLKOATXK"]', 'LLM_GEN', 'SK151106', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK151098 用户需求与产品规格定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151099 机械结构设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151101 原型机制作与迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151102 BOM与物料选型 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151104 专利检索与规避设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151106 器械验证与确认 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151108 生物相容性评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151110 EMC电磁兼容设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151111 灭菌确认与包装验证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151112 器械稳定性与货架寿命研究 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151113 设计变更控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151114 医疗器械包装与标签设计 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151115 有从立项到注册检验全流程经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-100 医疗器械 × 职位 系统工程师(医疗器械)（职位码: JC-1AKDDLWJW6）| 2026-11-29 | 编码区间 SK151116~EXP151137 | 来源清单 [993000016] 医疗器械注册与备案管理办法(总局令第47号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151116', '系统架构与集成', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),

  ('SK151117', '医疗器械系统架构设计', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),

  ('SK151118', '系统需求分析与管理', '["需求追溯"]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),

  ('SK151119', '接口协议设计与集成', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),

  ('SK151120', 'HL7与DICOM接口', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),

  ('SK151121', '云平台与远程运维设计', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),

  ('SK151122', '系统联调与集成测试', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL),

  ('SK151123', '软件质量与合规', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),

  ('SK151124', '医疗软件生命周期管理', '["IEC62304"]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),

  ('SK151125', '医疗器械软件风险管理', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),

  ('SK151126', '软件验证与确认测试', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),

  ('SK151127', '算法验证与临床评估', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),

  ('SK151128', '数据安全与隐私保护设计', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),


  ('SK151130', '版本控制与配置管理', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151131', '软件更新与补丁管理', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),


  ('SK151133', '设计文档与可追溯性管理', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),
  ('SK151134', '用户手册与技术文档编写', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151123', 4, 2, NULL),


  ('SK151136', '医疗器械软件注册审查指导原则应用', '[]', 'SKILL', NULL, '["JC-1AKDDLWJW6"]', 'MINED', 'SK151123', 4, 2, '[993000016]'),
  ('EXP151137', '有医疗器械软件或系统交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过一个进入注册流程的医疗器械软件或系统"}', '["JC-1AKDDLWJW6"]', 'LLM_GEN', 'SK151116', 4, 2, NULL);


-- [REVIEW] SK151116 系统架构与集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151117 医疗器械系统架构设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151119 接口协议设计与集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151120 HL7与DICOM接口 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151122 系统联调与集成测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151123 软件质量与合规 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151125 医疗器械软件风险管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151126 软件验证与确认测试 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151128 数据安全与隐私保护设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151129 网络安全设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151131 软件更新与补丁管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151132 故障模式与可靠性分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151134 用户手册与技术文档编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151135 系统工程跨团队协作 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-100 医疗器械 × 职位 产品注册专员（职位码: JC-10TYJIQN98）| 2026-11-29 | 编码区间 SK151138~EXP151157 | 来源清单 [993000016] 医疗器械注册与备案管理办法(总局令第47号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ [993000014] 医疗器械监督管理条例(国务院令第739号) | 国务院 | https://www.nmpa.gov.cn/xxgk/fgwj/flxzhfg/20250416172904188.html | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151138', '器械注册申报', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),

  ('SK151139', '医疗器械分类界定', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'MINED', 'SK151138', 4, 2, '[993000016]'),

  ('SK151140', '注册检验与型式试验跟进', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),

  ('SK151141', '注册临床评价', '["同品种比对"]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),

  ('SK151142', '免临床评价路径论证', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),

  ('SK151143', '注册变更与延续管理', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),

  ('SK151144', '体系核查配合', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),

  ('SK151145', '出口认证协调', '["CE FDA认证协调"]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),

  ('SK151146', 'UDI唯一标识实施', '["唯一器械标识"]', 'SKILL', NULL, '["JC-10TYJIQN98","JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),

  ('SK151147', '医疗器械唯一标识数据库填报', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),

  ('SK151148', '器械合规运营', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151091', 3, 2, NULL),

  ('SK151149', '说明书与标签合规审查', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'MINED', 'SK151148', 4, 2, '[993000016]'),

  ('SK151150', '生产许可证申请支持', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151148', 4, 2, NULL),

  ('SK151151', '医疗器械广告合规审查', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151148', 4, 2, NULL),

  ('SK151152', '不良事件监测与上报', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'MINED', 'SK151148', 4, 2, '[993000014]'),

  ('SK151153', '召回实施与报告', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151148', 4, 2, NULL),

  ('SK151154', '医疗器械法规跟踪', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'MINED', 'SK151148', 4, 2, '[993000014]'),

  ('SK151155', '跨部门注册资料协调', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL),

  ('SK151156', '自查与整改报告', '[]', 'SKILL', NULL, '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151148', 4, 2, NULL),

  ('EXP151157', '有医疗器械首次注册获批经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整负责过一个二类或三类器械首次注册并获证"}', '["JC-10TYJIQN98"]', 'LLM_GEN', 'SK151138', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK151138 器械注册申报 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151140 注册检验与型式试验跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151141 注册临床评价 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151143 注册变更与延续管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151144 体系核查配合 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151146 UDI唯一标识实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151147 医疗器械唯一标识数据库填报 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151150 生产许可证申请支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151151 医疗器械广告合规审查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151155 跨部门注册资料协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151156 自查与整改报告 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-100 医疗器械 × 职位 质量管理专员(器械)（职位码: JC-1E4FL12LX3）| 2026-11-29 | 编码区间 SK151158~EXP151179 | 来源清单 [993000014] 医疗器械监督管理条例(国务院令第739号) | 国务院 | https://www.nmpa.gov.cn/xxgk/fgwj/flxzhfg/20250416172904188.html [993000015] 医疗器械生产质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 24条(新22+复用2) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK151159', 'ISO13485体系维护', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL),
  ('SK151160', '医疗器械生产许可与备案管理', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'MINED', 'SK151158', 4, 2, '[993000014]'),


  ('SK151162', '纠正预防措施管理', '["CAPA"]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL),
  ('SK151163', '体系文件培训与执行监督', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL),


  ('SK151165', '模拟召回演练', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL),
  ('SK151166', '生产质量监督', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151092', 3, 2, NULL),


  ('SK151168', '来料检验管理', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),
  ('SK151169', '过程检验与成品检验', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),

  ('SK151170', '不合格品控制', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),

  ('SK151171', '设计转换与量产导入', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),

  ('SK151172', '生产过程确认', '["IQ OQ PQ"]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'MINED', 'SK151166', 4, 2, '[993000015]'),

  ('SK151173', '洁净车间环境监控', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),

  ('SK151174', '灭菌过程控制', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),

  ('SK151175', '批记录审核与放行', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),

  ('SK151176', '产品技术要求编制', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),

  ('SK151177', '留样与稳定性管理', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),

  ('SK151178', '客户投诉质量处理', '[]', 'SKILL', NULL, '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151166', 4, 2, NULL),

  ('EXP151179', '有13485体系或注册核查经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程参与过一次体系核查或主导一次13485内审"}', '["JC-1E4FL12LX3"]', 'LLM_GEN', 'SK151158', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK151158 QMS体系运行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151159 ISO13485体系维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151161 内审与管理评审 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151162 纠正预防措施管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151163 体系文件培训与执行监督 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151164 质量目标与KPI跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151165 模拟召回演练 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151166 生产质量监督 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151167 供应商质量管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151168 来料检验管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151169 过程检验与成品检验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151171 设计转换与量产导入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151173 洁净车间环境监控 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151175 批记录审核与放行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151176 产品技术要求编制 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151178 客户投诉质量处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151179 有13485体系或注册核查经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK151180', '供应链战略', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),


  ('SK151182', '年度采购与预算计划', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151183', '供应商开发与评估体系', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),


  ('SK151185', '供应商风险与双源策略', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151186', '关税与贸易合规管理', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),


  ('SK151188', '团队建设与绩效管理', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL),
  ('SK151189', '库存与计划', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),


  ('SK151191', '安全库存与周转优化', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151189', 4, 2, NULL),
  ('SK151192', '库龄与效期管理', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151189', 4, 2, NULL),


  ('SK151194', '急单与插单调度', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151189', 4, 2, NULL),
  ('SK151195', '采购与物流执行', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),


  ('SK151197', '合同与框架协议管理', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151195', 4, 2, NULL),
  ('SK151198', '物流网络规划', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151195', 4, 2, NULL),

  ('SK151199', '温控运输管理', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151195', 4, 2, NULL),

  ('SK151200', '医疗器械储运合规', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'MINED', 'SK151195', 4, 2, '[993000014]'),

  ('SK151201', '绿色与合规采购', '[]', 'SKILL', NULL, '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151195', 4, 2, NULL),

  ('EXP151202', '有医疗器械供应链管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理过医疗器械企业端到端供应链三年以上"}', '["JC-2MSOI0BSE0"]', 'LLM_GEN', 'SK151180', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK151180 供应链战略 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151181 供应链战略规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151182 年度采购与预算计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151183 供应商开发与评估体系 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151184 关键物料国产替代计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151185 供应商风险与双源策略 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151186 关税与贸易合规管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151187 供应链数字化系统选型 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151188 团队建设与绩效管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151189 库存与计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151190 S&OP产销协同 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151191 安全库存与周转优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151192 库龄与效期管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151193 断料风险预警 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151194 急单与插单调度 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151195 采购与物流执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151196 采购价格与成本管控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151197 合同与框架协议管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151198 物流网络规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151199 温控运输管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151201 绿色与合规采购 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-100 医疗器械 × 职位 医疗器械进出口专员（职位码: JC-25QL9UJJ0L）| 2026-11-29 | 编码区间 SK151203~EXP151224 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK151204', '进出口订单处理', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151205', '报关报检操作', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),


  ('SK151207', '信用证与TT结算操作', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151208', '出口退税办理', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),


  ('SK151210', '进出口数据统计申报', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151211', '售后退运与维修进出处理', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),


  ('SK151213', '外贸合规与单证', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),
  ('SK151214', '自由贸易协定关税利用', '["原产地证"]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),


  ('SK151216', '进口注册证与报关衔接', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),
  ('SK151217', '商务单证审核', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),


  ('SK151219', '外汇风险与汇率管理', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),
  ('SK151220', '海关AEO认证维护', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),


  ('SK151222', '国际物流跟踪与异常处理', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151203', 4, 2, NULL),
  ('SK151223', '出口目的国法规咨询', '[]', 'SKILL', NULL, '["JC-25QL9UJJ0L"]', 'LLM_GEN', 'SK151213', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK151203 进出口业务操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151205 报关报检操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151206 HS编码归类 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151208 出口退税办理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151209 保税与加工贸易手册 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151210 进出口数据统计申报 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151211 售后退运与维修进出处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151212 代理进口与转口操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151213 外贸合规与单证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151214 自由贸易协定关税利用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151215 医疗器械出口资质文件准备 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151216 进口注册证与报关衔接 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151217 商务单证审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151218 熏蒸与木箱包装要求 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151219 外汇风险与汇率管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151220 海关AEO认证维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151221 危险品与冷链货代协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151222 国际物流跟踪与异常处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151223 出口目的国法规咨询 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151224 有医疗器械进出口全流程经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-100 医疗器械 × 职位 进出口货代专员(医疗器械)（职位码: JC-KAEKL6WK）| 2026-11-29 | 编码区间 SK151225~EXP151246 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151225', '运输订舱操作', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),

  ('SK151226', '海运整柜拼箱订舱', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),

  ('SK151227', '空运舱位与特种箱安排', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),

  ('SK151228', '拖车与报关行调度', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),

  ('SK151229', '舱单与提单制作', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),

  ('SK151230', '冷链集装箱监控', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),

  ('SK151231', '危险品运输文件', '["MSDS申报"]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151232', '船期延误应急改配', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),


  ('SK151234', '转口与中转安排', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('SK151235', '货代商务与客服', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151093', 3, 2, NULL),


  ('SK151237', '客户询价报价响应', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151238', '物流成本核算', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),


  ('SK151240', '保价与保险办理', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151241', '目的港清关协调', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),


  ('SK151243', '货代系统操作', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),
  ('SK151244', '出口包装加固方案', '[]', 'SKILL', NULL, '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151235', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK151225 运输订舱操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151227 空运舱位与特种箱安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151228 拖车与报关行调度 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151230 冷链集装箱监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151231 危险品运输文件 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151233 免堆免箱申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151234 转口与中转安排 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151236 运价询价与比价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151237 客户询价报价响应 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151239 货损货差理赔处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151240 保价与保险办理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151242 到门配送协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151243 货代系统操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151244 出口包装加固方案 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151245 集装箱租赁与用箱管理 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151246 有货代操作与单证经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-100 医疗器械 × 职位 器械商务发展经理（职位码: JC-1621NN1V3R）| 2026-11-29 | 编码区间 SK151247~EXP151269 | 来源清单 [993000014] 医疗器械监督管理条例(国务院令第739号) | 国务院 | https://www.nmpa.gov.cn/xxgk/fgwj/flxzhfg/20250416172904188.html | 覆盖: 24条(新23+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151247', 'BD合作拓展', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),

  ('SK151248', '医疗器械渠道招商', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),

  ('SK151249', '经销商筛选与谈判', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),

  ('SK151250', '代理协议设计与签订', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),

  ('SK151251', '学术合作项目推进', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),

  ('SK151252', '医院客户关系开发', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),

  ('SK151253', 'KOL专家合作管理', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),

  ('SK151254', '商务数据分析与复盘', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL),

  ('SK151255', '市场准入与策略', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),

  ('SK151256', '招投标政策与市场准入研究', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),

  ('SK151257', '市场准入目录申报跟进', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),

  ('SK151258', '竞品与替代方案分析', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),

  ('SK151259', '区域市场规划与份额目标', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),

  ('SK151260', '配套耗材与设备捆绑方案', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),

  ('SK151261', '设备投放与合作分成模式设计', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151255', 4, 2, NULL),

  ('SK151262', '商务与合规', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),

  ('SK151263', '商务政策与返利设计', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151262', 4, 2, NULL),

  ('SK151264', '经销商培训与赋能', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151262', 4, 2, NULL),

  ('SK151265', '展会与学术会议策划', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151262', 4, 2, NULL),
  ('SK151266', '合规商务费用管理', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'MINED', 'SK151262', 4, 2, '[993000014]'),


  ('SK151268', '跨区域协同与窜货管理', '[]', 'SKILL', NULL, '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151262', 4, 2, NULL),
  ('EXP151269', '有器械渠道BD或招商经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"开发并稳定运营十个以上渠道合作伙伴"}', '["JC-1621NN1V3R"]', 'LLM_GEN', 'SK151247', 4, 2, NULL);


-- [REVIEW] SK151247 BD合作拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151248 医疗器械渠道招商 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151250 代理协议设计与签订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151251 学术合作项目推进 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151253 KOL专家合作管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151254 商务数据分析与复盘 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151256 招投标政策与市场准入研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151257 市场准入目录申报跟进 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151259 区域市场规划与份额目标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151260 配套耗材与设备捆绑方案 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151262 商务与合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151263 商务政策与返利设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151265 展会与学术会议策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151267 客户资信与授信管理 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP151269 有器械渠道BD或招商经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-100 医疗器械 × 职位 医疗器械大区销售经理（职位码: JC-19YKPWBZF9）| 2026-11-29 | 编码区间 SK151270~EXP151291 | 来源清单 [993000014] 医疗器械监督管理条例(国务院令第739号) | 国务院 | https://www.nmpa.gov.cn/xxgk/fgwj/flxzhfg/20250416172904188.html | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151270', '区域销售管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),

  ('SK151271', '大区销售目标制定与分解', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),

  ('SK151272', '重点医院客户管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),

  ('SK151273', '区域经销商管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),

  ('SK151274', '回款与应收账款管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),

  ('SK151275', '区域市场信息收集', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),

  ('SK151276', '销售漏斗与CRM管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),

  ('SK151277', '大项目运作与决策链分析', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),

  ('SK151278', '集采投标应对策略', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),

  ('SK151279', '区域学术推广会组织', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),

  ('SK151280', '团队与增长', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),

  ('SK151281', '团队招聘与带教', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),

  ('SK151282', '佣金与考核政策执行', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),

  ('SK151283', '新产品上市推广', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),

  ('SK151284', '设备与耗材组合销售', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),

  ('SK151285', '临床科室拜访与需求收集', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),

  ('SK151286', '试用期医院试用机管理', '["装机试用管理"]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),

  ('SK151287', '竞情反馈与价格管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),

  ('SK151288', '客诉协调与技术支持调度', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),

  ('SK151289', '展会与区域品牌活动', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151280', 4, 2, NULL),

  ('SK151290', '合规销售行为管理', '[]', 'SKILL', NULL, '["JC-19YKPWBZF9"]', 'MINED', 'SK151270', 4, 2, '[993000014]'),

COMMIT;

-- [REVIEW] SK151270 区域销售管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151271 大区销售目标制定与分解 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151272 重点医院客户管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151273 区域经销商管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151274 回款与应收账款管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151276 销售漏斗与CRM管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151277 大项目运作与决策链分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151279 区域学术推广会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151280 团队与增长 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151282 佣金与考核政策执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151283 新产品上市推广 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151285 临床科室拜访与需求收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151286 试用期医院试用机管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151288 客诉协调与技术支持调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151289 展会与区域品牌活动 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-100 医疗器械 × 职位 医疗器械医药销售经理(全国)（职位码: JC-2D5MGDB63S）| 2026-11-29 | 编码区间 SK151292~EXP151313 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK151293', '全国销售网络规划', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151294', '直销与分销模式设计', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),


  ('SK151296', '销售政策与价格体系设计', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151297', '年度销售预算与预测', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),


  ('SK151299', '销售队伍梯队建设', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151300', '业绩考核与激励设计', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),


  ('SK151302', '库存与渠道压货平衡', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),
  ('SK151303', '战略客户与准入', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),


  ('SK151305', '大型医院集团合作谈判', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),

  ('SK151306', '政府采购与军队采购跟进', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),

  ('SK151307', '市场准入与收费编码协调', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),

  ('SK151308', '进口与国产产品组合策略', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),

  ('SK151309', '全国学术营销计划', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),

  ('SK151310', '合规风险与反商业贿赂管理', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),

  ('SK151311', '客户分级与覆盖计划', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151303', 4, 2, NULL),

  ('SK151312', '品牌与市场定位协同', '[]', 'SKILL', NULL, '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL),

COMMIT;

-- [REVIEW] SK151292 全国销售体系 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151293 全国销售网络规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151294 直销与分销模式设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151295 总代理与省代政策制定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151296 销售政策与价格体系设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151297 年度销售预算与预测 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151298 跨大区协同与资源分配 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151299 销售队伍梯队建设 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151300 业绩考核与激励设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151301 经营分析与经营例会 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151302 库存与渠道压货平衡 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151303 战略客户与准入 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151304 全国重点客户战略客户管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151305 大型医院集团合作谈判 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151306 政府采购与军队采购跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151307 市场准入与收费编码协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151308 进口与国产产品组合策略 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151309 全国学术营销计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151310 合规风险与反商业贿赂管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151311 客户分级与覆盖计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151312 品牌与市场定位协同 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-100 医疗器械 × 职位 维保销售经理(医疗器械)（职位码: JC-Q8FOKMNE7）| 2026-11-29 | 编码区间 SK151314~EXP151336 | 来源清单 | 覆盖: 24条(新23+复用1) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK151315', '设备维保合同销售', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151316', '保修续约谈判', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),


  ('SK151318', '备件销售管理', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151319', '以旧换新方案设计', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),


  ('SK151321', '培训服务销售', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),
  ('SK151322', '保修条款与免责界定', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL),


  ('SK151324', '维保服务成本测算', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151323', 4, 2, NULL),
  ('SK151325', '服务分级与SLA设计', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151323', 4, 2, NULL),


  ('SK151327', '客户设备台账管理', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151323', 4, 2, NULL),
  ('SK151328', '数据驱动的续约预测', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151323', 4, 2, NULL),


  ('SK151330', '工程师资源调度', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151329', 4, 2, NULL),
  ('SK151331', '客户应急维修响应', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151329', 4, 2, NULL),


  ('SK151333', '第三方维修竞争应对', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151329', 4, 2, NULL),
  ('SK151334', '服务满意度管理', '[]', 'SKILL', NULL, '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151329', 4, 2, NULL),


  ('EXP151336', '有设备维保或服务销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成维保续约率与服务收入双增长一个年度以上"}', '["JC-Q8FOKMNE7"]', 'LLM_GEN', 'SK151314', 4, 2, NULL);
COMMIT;

-- [REVIEW] SK151314 维保业务销售 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151315 设备维保合同销售 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151316 保修续约谈判 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151317 设备体检与保养套餐设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151318 备件销售管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151319 以旧换新方案设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151320 预防性维护计划推销 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151321 培训服务销售 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151322 保修条款与免责界定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151323 服务产品化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151324 维保服务成本测算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151325 服务分级与SLA设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151326 客户设备全生命周期价值分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151327 客户设备台账管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151328 数据驱动的续约预测 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151329 服务交付协同 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151330 工程师资源调度 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151331 客户应急维修响应 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151332 医院设备科关系维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151333 第三方维修竞争应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151334 服务满意度管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151335 维保应收与回款 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151336 有设备维保或服务销售经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-100 医疗器械 × 职位 医疗健康大客户销售经理（职位码: JC-1690K6C6PP）| 2026-11-29 | 编码区间 SK151337~EXP151359 | 来源清单 | 覆盖: 24条(新23+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK151337', '大客户开拓管理', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151338', '医疗集团客户开发', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),


  ('SK151340', '解决方案式销售设计', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),
  ('SK151341', '院内多部门决策链管理', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),


  ('SK151343', '行业协会与学术圈层经营', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),
  ('SK151344', '试用装机与转销售转化', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL),


  ('SK151346', '招投标与合同', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151347', '集团集中采购应对', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151346', 4, 2, NULL),


  ('SK151349', '商务谈判与合同签署', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151346', 4, 2, NULL),
  ('SK151350', '客户资信与授信申请', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151346', 4, 2, NULL),


  ('SK151352', '客户经营', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),
  ('SK151353', '跨产品线协同销售', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151352', 4, 2, NULL),


  ('SK151355', '竞争对手大单复盘', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151352', 4, 2, NULL),
  ('SK151356', '合规礼品与费用管理', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151352', 4, 2, NULL),


  ('SK151358', '客户年会与答谢活动', '[]', 'SKILL', NULL, '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151352', 4, 2, NULL),
  ('EXP151359', '有医疗行业大客户销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度大客户签约额占个人业绩六成以上"}', '["JC-1690K6C6PP"]', 'LLM_GEN', 'SK151337', 4, 2, NULL);


-- [REVIEW] SK151337 大客户开拓管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151338 医疗集团客户开发 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151340 解决方案式销售设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151341 院内多部门决策链管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151343 行业协会与学术圈层经营 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151344 试用装机与转销售转化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151345 样机演示与临床体验组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151346 招投标与合同 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151347 集团集中采购应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151348 招标文件解读与应标策略 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151349 商务谈判与合同签署 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151350 客户资信与授信申请 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151351 项目回款计划管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151352 客户经营 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151353 跨产品线协同销售 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151354 客户满意度与复购管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151355 竞争对手大单复盘 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151356 合规礼品与费用管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151357 CRM与大项目立项管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151358 客户年会与答谢活动 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151359 有医疗行业大客户销售经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-100 医疗器械 × 职位 销售工程师(超声影像产品)（职位码: JC-2EAPQ6RS71）| 2026-11-29 | 编码区间 SK151360~EXP151378 | 来源清单 | 覆盖: 23条(新19+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151360', '产品销售与演示', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),

  ('SK151361', '超声产品线知识掌握', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),

  ('SK151362', '临床科室需求诊断', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),

  ('SK151363', '产品演示与对比测试组织', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),

  ('SK151364', '竞品参数与话术应对', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),

  ('SK151365', '投标技术参数响应', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),

  ('SK151366', '换机升级方案设计', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151367', '探头与配件销售', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),


  ('SK151369', '报价与折扣申请', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),
  ('SK151370', '医院采购流程跟进', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),


  ('SK151372', '装机调试与验收配合', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151371', 4, 2, NULL),
  ('SK151373', '基础故障排查', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151371', 4, 2, NULL),


  ('SK151375', '与原厂技术团队协作', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151371', 4, 2, NULL),
  ('SK151376', '区域医院覆盖计划', '[]', 'SKILL', NULL, '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL),


  ('EXP151378', '有医疗设备销售或应用培训经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度完成设备销售装机五台以上或培训医院二十家"}', '["JC-2EAPQ6RS71"]', 'LLM_GEN', 'SK151360', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK151361 超声产品线知识掌握 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151362 临床科室需求诊断 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151364 竞品参数与话术应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151365 投标技术参数响应 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151367 探头与配件销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151368 保修合同推荐 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151370 医院采购流程跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151371 技术支持与培训 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151373 基础故障排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151374 临床操作培训交付 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151376 区域医院覆盖计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151377 展会演示执行 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-100 医疗器械 × 职位 国内市场专员(超声影像产品)（职位码: JC-11FYOIC0VQ）| 2026-11-29 | 编码区间 SK151379~EXP151400 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151379', '市场推广与学术活动', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),

  ('SK151380', '产品上市推广计划执行', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151381', '学术会议策划与执行', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151382', '临床专家KOL管理', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151383', '网络学术直播运营', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151384', '展会策划与执行', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151385', '培训课程组织', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151386', '销售工具与话术制作', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151387', '品牌物料与合规审核', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151388', '市场费用管理与核销', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151389', '市场分析与洞察', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151094', 3, 2, NULL),

  ('SK151390', '学术文献与证据整理', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),

  ('SK151391', '竞品市场情报分析', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),

  ('SK151392', '产品定位与卖点提炼', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),

  ('SK151393', '客户满意度调研', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),

  ('SK151394', '数据分析与市场报告', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),

  ('SK151395', '新技术临床应用案例收集', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),

  ('SK151396', '渠道市场支持', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151397', '内训与产品认证考核', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL),

  ('SK151398', '预算与ROI评估', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),

  ('SK151399', '跨部门产品反馈闭环', '[]', 'SKILL', NULL, '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151389', 4, 2, NULL),

  ('EXP151400', '有医疗器械市场推广经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操盘一个产品线年度市场推广计划"}', '["JC-11FYOIC0VQ"]', 'LLM_GEN', 'SK151379', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK151379 市场推广与学术活动 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151380 产品上市推广计划执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151381 学术会议策划与执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151383 网络学术直播运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151384 展会策划与执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151386 销售工具与话术制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151387 品牌物料与合规审核 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151389 市场分析与洞察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151390 学术文献与证据整理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151392 产品定位与卖点提炼 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151393 客户满意度调研 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151395 新技术临床应用案例收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151396 渠道市场支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151398 预算与ROI评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151399 跨部门产品反馈闭环 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-100 医疗器械 × 职位 器械SPD管理员（职位码: JC-KR8947K2B）| 2026-11-29 | 编码区间 SK151401~EXP151422 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK151402', 'SPD耗材目录管理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151403', '定数化管理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),


  ('SK151405', '术中耗材跟台供应', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151406', '高值耗材效期与批次管理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),


  ('SK151408', 'SPD信息系统操作', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),
  ('SK151409', '制度流程与培训执行', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),


  ('SK151411', '库存盘点与差异处理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),

  ('SK151412', '供应商对账与结算', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),

  ('SK151413', '耗材费别与收费对照维护', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),

  ('SK151414', '数据报表与消耗分析', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),

  ('SK151415', '账实相符核查', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),

  ('SK151416', '退换货与效期预警处理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),

  ('SK151417', '应急耗材调配', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),

  ('SK151418', '冷链耗材存储管理', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),

  ('SK151419', '手术室与科室沟通协调', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL),

  ('SK151420', '新品入院资料协调', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),

  ('SK151421', '质量问题耗材召回配合', '[]', 'SKILL', NULL, '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151410', 4, 2, NULL),

  ('EXP151422', '有医院SPD或耗材管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立运营医院耗材SPD二级库半年以上"}', '["JC-KR8947K2B"]', 'LLM_GEN', 'SK151401', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK151401 SPD运营 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151402 SPD耗材目录管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151403 定数化管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151404 扫码计费与一物一码核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151405 术中耗材跟台供应 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151406 高值耗材效期与批次管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151407 二级库补货与安全库存 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151408 SPD信息系统操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151409 制度流程与培训执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151410 库存与结算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151411 库存盘点与差异处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151412 供应商对账与结算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151413 耗材费别与收费对照维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151414 数据报表与消耗分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151415 账实相符核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151416 退换货与效期预警处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151417 应急耗材调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151418 冷链耗材存储管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151420 新品入院资料协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151421 质量问题耗材召回配合 | LLM_GEN 待人工补充来源


-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+医疗器械JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-100 医疗器械 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480039~EXP480046 | 来源清单 [998300001] | 覆盖: 器械研发注册/质量生产/供应链/市场销售/临床应用售后 5 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP151246/EXP151291/EXP151313 无行业限定通用词已列违规清单


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('EXP480039', '有医疗器械临床试验或临床评价经验', '["器械临床评价经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导或核心参与1个以上器械临床试验或临床评价项目"}', '["JC-1DPLKOATXK","JC-10TYJIQN98"]', 'MINED', 'SK151091', 3, 2, '[998300001]'),
  ('EXP480040', '有器械设计变更与文档管控经验', '["器械设计变更管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理设计变更流程与DMR文档体系满1年"}', '["JC-1DPLKOATXK"]', 'MINED', 'SK151091', 3, 2, '[998300001]'),


  ('EXP480042', '有器械飞行检查与召回处置经验', '["器械飞检召回经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与1次以上飞行检查应对或主导1次以上产品召回处置"}', '["JC-1E4FL12LX3","JC-2MSOI0BSE0"]', 'MINED', 'SK151092', 3, 2, '[998300001]'),
  ('EXP480043', '有医疗器械冷链运输管理经验', '["器械冷链运输经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理医疗器械冷链运输链路满1年且温控达标率100%"}', '["JC-25QL9UJJ0L","JC-KAEKL6WK"]', 'MINED', 'SK151093', 3, 2, '[998300001]'),


  ('EXP480045', '有医疗器械学术会议推广经验', '["器械学术推广经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"策划或执行10场以上医疗器械学术推广会议"}', '["JC-11FYOIC0VQ","JC-19YKPWBZF9"]', 'MINED', 'SK151094', 3, 2, '[998300001]'),
  ('EXP480046', '有设备保养计划与备件管理经验', '["设备保养备件管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"制定并执行设备保养计划满1年且备件库存周转达标"}', '["JC-Q8FOKMNE7"]', 'MINED', 'SK151095', 3, 2, '[998300001]');


-- [REVIEW] EXP480039 有医疗器械临床试验或临床评价经验 待人工复核
-- [REVIEW] EXP480040 有器械设计变更与文档管控经验 待人工复核


-- [REVIEW] EXP480042 有器械飞行检查与召回处置经验 待人工复核
-- [REVIEW] EXP480043 有医疗器械冷链运输管理经验 待人工复核


-- [REVIEW] EXP480045 有医疗器械学术会议推广经验 待人工复核
-- [REVIEW] EXP480046 有设备保养计划与备件管理经验 待人工复核


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP151246', '有货代操作与单证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作海运空运订舱与单证一年以上"}', '["JC-KAEKL6WK"]', 'LLM_GEN', 'SK151225', 4, 2, NULL),
  ('EXP151291', '有区域销售目标达成经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续两个年度达成大区销售目标"}', '["JC-19YKPWBZF9"]', 'LLM_GEN', 'SK151270', 4, 2, NULL),
  ('EXP151313', '有全国销售管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"统筹全国或大区销售体系五年以上"}', '["JC-2D5MGDB63S"]', 'LLM_GEN', 'SK151292', 4, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 3 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
