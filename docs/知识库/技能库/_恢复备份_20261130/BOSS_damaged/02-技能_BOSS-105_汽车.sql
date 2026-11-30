-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-105 汽车 技能树 | 2026-11-29 | N4 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK060001~SK090000
-- =============================================================
-- BATCH: 行业 BOSS-105 汽车 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK060001 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+3个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060001', '汽车行业技能域', '[]', 'SKILL', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK060002', '整车产品与项目域', '[]', 'SKILL', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'LLM_GEN', 'SK060001', 2, 2, NULL),
  ('SK060003', '整车性能与试验域', '[]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'LLM_GEN', 'SK060001', 2, 2, NULL),
  ('SK060004', '安全认证与试制域', '[]', 'SKILL', NULL, '["51-1YT54JP16E","BS-28OK47N9M9","ZL-1ZJPUJOSCH"]', 'LLM_GEN', 'SK060001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK060001 汽车行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060002 整车产品与项目域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060003 整车性能与试验域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060004 安全认证与试制域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车工程师（职位码: LI-177XQFN3M）| 2026-11-29 | 编码区间 SK060005~MED060154 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060005', '汽车总体构造认知', '["整车构造基础"]', 'SKILL', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001,990000006]'),
  ('SK060006', '车辆动力学基础', '["汽车理论"]', 'SKILL', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('SK060007', '整车开发流程管理', '["汽车开发流程","整车V模型开发"]', 'SKILL', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060009', 'APQP产品质量先期策划', '["APQP策划"]', 'METHOD', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'STANDARD', 'SK060002', 3, 2, '[990000006]'),
  ('MED060010', '整车技术规格书编制', '["技术方案书"]', 'METHOD', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060011', '车型配置与BOM管理', '["配置管理"]', 'METHOD', NULL, '["LI-177XQFN3M","JC-22Z6HGQF91","51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('SK060012', '汽车法规体系应用', '["汽车法规解读"]', 'SKILL', NULL, '["LI-177XQFN3M","51-2I2WO6ON44","51-1YT54JP16E"]', 'STANDARD', 'SK060002', 3, 2, '[990000002,990000005]'),
  ('MED060013', 'DFMEA设计失效分析', '["设计FMEA"]', 'METHOD', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","51-2I2WO6ON44"]', 'STANDARD', 'SK060002', 3, 2, '[990000006]'),
  ('TOL060014', 'CATIA三维建模', '["CATIA"]', 'TOOL', NULL, '["LI-177XQFN3M","HB-3FZ8TRLBF","ZL-1ZJPUJOSCH"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060016', '工程变更管理', '["ECN变更管理"]', 'METHOD', NULL, '["LI-177XQFN3M","51-2I2WO6ON44","HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060017', '技术问题分析与解决', '["8D问题解决"]', 'METHOD', NULL, '["LI-177XQFN3M","51-2I2WO6ON44","HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('SK060038', '汽车金属材料应用', '["车用金属材料"]', 'SKILL', NULL, '["LI-177XQFN3M"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('SK060039', '车用非金属材料应用', '["橡塑件选型"]', 'SKILL', NULL, '["LI-177XQFN3M"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060040', '汽车零部件选型', '["零部件选型"]', 'METHOD', NULL, '["LI-177XQFN3M"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('SK060041', '四大工艺认知', '["冲焊涂总工艺"]', 'SKILL', NULL, '["LI-177XQFN3M"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('SK060042', '汽车电气系统基础', '["整车电气基础"]', 'SKILL', NULL, '["LI-177XQFN3M"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060043', '制造可行性评审', '["DFM评审"]', 'METHOD', NULL, '["LI-177XQFN3M","51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('EXP060044', '整车开发项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程参与1个以上车型开发项目"}', '["LI-177XQFN3M"]', 'LLM_GEN', 'SK060002', 3, 2, NULL),
  ('MED060153', '汽车技术文档编制', '["技术文件编写"]', 'METHOD', NULL, '["LI-177XQFN3M"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060154', '样件验收与测试', '["样件认可"]', 'METHOD', NULL, '["LI-177XQFN3M","ZL-1ZJPUJOSCH"]', 'MINED', 'SK060002', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060044 整车开发项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车产品开发（职位码: HB-2H2QU5BY54）| 2026-11-29 | 编码区间 SK060008~MED060156 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060008', '汽车项目管理方法', '[]', 'SKILL', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91","51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060015', '整车成本分析与目标成本', '["目标成本管理"]', 'METHOD', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91","51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060045', '用户需求调研转化', '["需求分析转化"]', 'METHOD', NULL, '["HB-2H2QU5BY54"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('SK060046', '车型定义与卖点提炼', '["车型定义"]', 'SKILL', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060047', '产品定位分析', '[]', 'METHOD', NULL, '["HB-2H2QU5BY54"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060048', '配置清单管理', '["配置表管理"]', 'METHOD', NULL, '["HB-2H2QU5BY54"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060049', '产品竞争力评估', '[]', 'METHOD', NULL, '["HB-2H2QU5BY54"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060050', '用户场景分析', '[]', 'METHOD', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060051', '产品上市支持', '["SOP上市支持"]', 'METHOD', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('EXP060052', '完整车型开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"从概念到SOP完整跟完1个车型"}', '["HB-2H2QU5BY54"]', 'LLM_GEN', 'SK060002', 3, 2, NULL),
  ('MED060155', '产品需求优先级排序', '[]', 'METHOD', NULL, '["HB-2H2QU5BY54"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060156', '改款与年度款车型规划', '["年款规划"]', 'METHOD', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060052 完整车型开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 整车产品经理（职位码: JC-22Z6HGQF91）| 2026-11-29 | 编码区间 SK060053~EXP060058 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新6+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060053', '车型配置定价策略', '["配置定价"]', 'SKILL', NULL, '["JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('TOL060054', 'PLM系统应用', '["产品生命周期管理系统"]', 'TOOL', NULL, '["JC-22Z6HGQF91","51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060055', '市场销量数据分析', '["销量分析"]', 'METHOD', NULL, '["JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060056', '竞品价格监测', '["价格监测"]', 'METHOD', NULL, '["JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060057', '产品培训材料编制', '["产品培训资料"]', 'METHOD', NULL, '["JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('EXP060058', '产品管理实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责过1个车型或大改款的产品管理"}', '["JC-22Z6HGQF91"]', 'LLM_GEN', 'SK060002', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060058 产品管理实战经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车项目管理（职位码: 51-2I2WO6ON44）| 2026-11-29 | 编码区间 SK060059~EXP060063 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新5+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060059', '项目资源协调', '[]', 'SKILL', NULL, '["51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060060', '项目节点评审组织', '["质量门评审"]', 'METHOD', NULL, '["51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('SK060061', '项目干系人管理', '[]', 'SKILL', NULL, '["51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060062', '项目周报与仪表盘', '["项目状态报告"]', 'METHOD', NULL, '["51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('EXP060063', '整车项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"担任过整车或系统级项目经理并完成交付"}', '["51-2I2WO6ON44"]', 'LLM_GEN', 'SK060002', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060063 整车项目管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 总布置工程师（职位码: HB-3FZ8TRLBF）| 2026-11-29 | 编码区间 SK060064~MED060159 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060064', '整车总布置设计', '["总布置"]', 'SKILL', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060065', '人机工程布置校核', '["人机校核"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060066', '质量与轴荷分配设计', '["轴荷分配"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060067', '整车尺寸链设计', '["尺寸链计算"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060068', '部件布置空间校核', '["空间校核"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060069', '运动件间隙校核', '["运动校核"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060070', '法规视野校核', '["视野校核"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'STANDARD', 'SK060002', 3, 2, '[990000002]'),
  ('MED060071', '总布置图绘制', '["布置图绘制"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('EXP060072', '总布置设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成过1个车型的总布置方案"}', '["HB-3FZ8TRLBF"]', 'LLM_GEN', 'SK060002', 3, 2, NULL),
  ('MED060157', '整车通过性设计', '["最小离地间隙设计"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060158', '布置件干涉检查', '["干涉检查"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060159', '整车质心计算', '["质心计算"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060072 总布置设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 车辆试验/测试（职位码: HB-1LMYO5GK77）| 2026-11-29 | 编码区间 MED060018~MED060161 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060018', '试验大纲编制', '["试验方案设计"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001,990000003]'),
  ('MED060019', '试验数据采集分析', '["试验数据分析"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060020', '整车试验规范解读', '["试验标准解读"]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1JPW0L7ZJB"]', 'STANDARD', 'SK060003', 3, 2, '[990000003,990000002]'),
  ('MED060021', '测试设备标定管理', '["设备标定"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060022', '试验故障记录与报告', '["试验报告撰写"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060023', '传感器安装与调试', '["测试布点"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060024', '试验安全规程', '["试验安全管理"]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1KJ344SVLR"]', 'STANDARD', 'SK060003', 3, 2, '[990000006,990000002]'),
  ('TOL060025', '数据采集设备应用', '["数采设备"]', 'TOOL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060026', '性能指标评价体系', '["性能指标体系"]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060027', '整车问题清单管理', '["问题清单闭环"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060028', '试验车队管理', '["试验车辆调度"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('EXP060029', '整车试验经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整参与2轮以上整车道路或台架试验全过程"}', '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1JPW0L7ZJB"]', 'LLM_GEN', 'SK060003', 3, 2, NULL),
  ('SK060073', '整车道路试验执行', '["整车路试"]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001,990000003]'),
  ('SK060074', '强化路面耐久试验', '["耐久路试"]', 'SKILL', NULL, '["HB-1LMYO5GK77"]', 'MINED', 'SK060003', 3, 2, '[990000001,990000003]'),
  ('SK060075', '三高试验组织', '["高温高寒高原试验"]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060076', '试验车辆整备管理', '["试验车管理"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060077', '试验路谱采集', '["路谱采集"]', 'METHOD', NULL, '["HB-1LMYO5GK77","JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060078', '试验异常处理', '["试验故障处置"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060160', '试验进度与场地协调', '["试验场协调"]', 'METHOD', NULL, '["HB-1LMYO5GK77"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060161', '试验车辆交接检查', '["交车检查"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060029 整车试验经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车试验工程师（职位码: 51-FIA0CTNCK）| 2026-11-29 | 编码区间 SK060079~TOL060083 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新5+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060079', '制动性能试验', '["制动测试"]', 'SKILL', NULL, '["51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060080', '操稳试验执行', '["操纵稳定性试验"]', 'SKILL', NULL, '["51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060081', '平顺性试验', '["平顺性测试"]', 'SKILL', NULL, '["51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060082', '滑行与阻力测试', '["滑行试验"]', 'SKILL', NULL, '["51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('TOL060083', '操稳测试设备应用', '["陀螺仪测试设备"]', 'TOOL', NULL, '["51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-105 汽车 × 职位 整车动力性经济性工程师（职位码: JC-1RSU3GY3PS）| 2026-11-29 | 编码区间 SK060084~MED060167 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060084', '动力性计算与评价', '["动力性计算"]', 'SKILL', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060085', '燃油经济性测试', '["油耗测试"]', 'SKILL', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060086', 'WLTC与CLTC工况解读', '["汽车工况标准"]', 'SKILL', NULL, '["JC-1RSU3GY3PS"]', 'STANDARD', 'SK060003', 3, 2, '[990000002]'),
  ('MED060087', '滑行法阻力系数测算', '["道路阻力测算"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060088', '变速器速比匹配计算', '["速比匹配"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060089', '动力经济性目标分解', '["性能目标分解"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060090', '转毂试验评价', '["转毂测试"]', 'SKILL', NULL, '["JC-1RSU3GY3PS","JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('EXP060091', '动力经济性开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过至少1个车型的动力性经济性目标达成"}', '["JC-1RSU3GY3PS"]', 'LLM_GEN', 'SK060003', 3, 2, NULL),
  ('MED060162', '动力性仿真建模', '["整车性能仿真"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060163', '传动比优化建议', '["传动比优化"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060164', '轮胎与风阻阻力评价', '["行驶阻力评价"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060165', '加速性能试验', '["加速测试"]', 'SKILL', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060166', '爬坡与最高车速试验', '["最高车速测试"]', 'SKILL', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060167', '动力性目标达成报告', '["性能达成报告"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060091 动力经济性开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 整车可靠性工程师（职位码: JC-1JPW0L7ZJB）| 2026-11-29 | 编码区间 MED060092~SK060203 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060092', '可靠性试验设计', '["可靠性测试方案"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001,990000003]'),
  ('MED060093', 'FMEA与FTA分析', '["FTA故障树分析"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'STANDARD', 'SK060003', 3, 2, '[990000006]'),
  ('MED060094', '故障统计分析', '["MTBF分析"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060095', '环境可靠性试验', '["高低温环境试验"]', 'SKILL', NULL, '["JC-1JPW0L7ZJB","JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060096', '三包与质保数据分析', '["质保数据分析"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060097', '售后故障反馈闭环', '["市场故障闭环"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060098', '可靠性目标设定', '["可靠性指标设定"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060168', '可靠性增长试验', '["可靠性增长"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060169', '加速寿命试验', '["ALT试验"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060170', '故障根因分析', '["根因分析"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060171', '市场可靠性跟踪', '["市场质量问题跟踪"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060172', '环境应力筛选', '[]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060202', '售后质量索赔分析', '["索赔数据分析"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060203', '整车锈蚀与老化评价', '["防腐老化评价"]', 'SKILL', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-105 汽车 × 职位 整车台架试验工程师（职位码: JC-1KJ344SVLR）| 2026-11-29 | 编码区间 SK060099~TOL060105 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060099', '台架试验设计与执行', '["台架测试"]', 'SKILL', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060100', '四立柱道路模拟试验', '["道路模拟试验"]', 'SKILL', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060101', '环境舱试验', '["环境模拟试验"]', 'SKILL', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060102', '试验载荷谱编制', '["载荷谱采集"]', 'METHOD', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060103', '台架夹具设计', '["台架工装设计"]', 'METHOD', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060104', '台架数据后处理', '["试验后处理"]', 'METHOD', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('TOL060105', '试验数据分析软件', '["耐久分析软件"]', 'TOOL', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-105 汽车 × 职位 整车动态主观评价工程师（职位码: JC-1JU4DBXBXT）| 2026-11-29 | 编码区间 SK060106~MED060176 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060106', '主观评价体系与评分', '["主观评价方法"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060107', '操控性主观评价', '["操控评价"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060108', '转向手感评价', '["转向感评价"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060109', 'NVH主观评价', '["NVH听音评价"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060110', '制动感评价', '["踏板感评价"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060111', '舒适性评价', '["乘坐舒适性评测"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060112', '评价报告撰写', '["主观评价报告"]', 'METHOD', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060113', '主观问题工程转化', '["评价问题闭环"]', 'METHOD', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060173', '动力性主观评价', '["动力感评价"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060174', '空调舒适性评价', '["空调体验评价"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060175', '评价基准车管理', '["基准车管理"]', 'METHOD', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060176', '评价场地与条件控制', '["评价条件控制"]', 'METHOD', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车安全性能工程师（职位码: 51-1YT54JP16E）| 2026-11-29 | 编码区间 SK060030~SK060204 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060030', '汽车安全法规体系', '["汽车安全标准"]', 'SKILL', NULL, '["51-1YT54JP16E","BS-28OK47N9M9"]', 'STANDARD', 'SK060004', 3, 2, '[990000002,990000004]'),
  ('SK060031', 'C-NCAP评价规程', '["C-NCAP规程"]', 'SKILL', NULL, '["51-1YT54JP16E","BS-28OK47N9M9","HB-207QY7S14G"]', 'STANDARD', 'SK060004', 3, 2, '[990000004]'),
  ('SK060032', '碰撞安全基础', '["被动安全基础"]', 'SKILL', NULL, '["51-1YT54JP16E","ZL-1ZJPUJOSCH","HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),
  ('SK060033', '强制性标准检验认知', '["强检项目认知"]', 'SKILL', NULL, '["51-1YT54JP16E","BS-28OK47N9M9"]', 'STANDARD', 'SK060004', 3, 2, '[990000002,990000005]'),
  ('MED060036', '整车碰撞试验组织', '["碰撞试验执行"]', 'METHOD', NULL, '["51-1YT54JP16E","ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),
  ('EXP060037', '安全与认证领域经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过1个车型平台的认证准入或碰撞安全开发"}', '["51-1YT54JP16E","BS-28OK47N9M9"]', 'LLM_GEN', 'SK060004', 3, 2, NULL),
  ('SK060114', '碰撞安全性能开发', '["被动安全开发"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),
  ('SK060115', '乘员约束系统匹配', '["约束系统匹配"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),
  ('SK060116', '行人保护性能开发', '["行人保护"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),
  ('SK060117', '车身结构耐撞性设计', '["耐撞性设计"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060118', '低速碰撞与维修经济性', '["低速碰撞"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060119', '碰撞仿真分析', '["碰撞CAE"]', 'METHOD', NULL, '["51-1YT54JP16E","HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060120', '台车滑车试验', '["台车试验"]', 'METHOD', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),
  ('MED060121', '法规认证试验执行', '["认证试验"]', 'METHOD', NULL, '["51-1YT54JP16E","BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000005]'),
  ('SK060177', '碰撞结构传力路径设计', '["传力路径设计"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060178', '碰撞假人标定与使用', '["假人标定"]', 'METHOD', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),
  ('MED060179', '碰撞数据后处理', '["碰撞数据分析"]', 'METHOD', NULL, '["51-1YT54JP16E","HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060180', '侧面碰撞性能开发', '["侧面碰撞"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),
  ('SK060204', '主动安全配置评价', '["主动安全性能"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]');
COMMIT;
-- [REVIEW] EXP060037 安全与认证领域经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 产品认证工程师（职位码: BS-28OK47N9M9）| 2026-11-29 | 编码区间 SK060122~MED060205 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060122', '强制性产品认证管理', '["CCC认证管理"]', 'SKILL', NULL, '["BS-28OK47N9M9"]', 'STANDARD', 'SK060004', 3, 2, '[990000005]'),
  ('MED060123', '认证试验计划编排', '["认证计划"]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000005]'),
  ('SK060124', '公告与环保信息公开', '["车辆公告管理"]', 'SKILL', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060125', '海外认证体系认知', '["ECE认证体系"]', 'SKILL', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060126', '一致性控制与COP', '["生产一致性控制"]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'STANDARD', 'SK060004', 3, 2, '[990000005]'),
  ('MED060127', '认证文件合规审核', '["合规文件审核"]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060181', '认证样车与样件管理', '[]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060182', '试验机构协调', '["检测机构对接"]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060183', '认证费用与周期管理', '[]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060184', '出口认证项目支持', '["出口认证"]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060185', '车辆识别代号与铭牌合规', '["VIN合规"]', 'SKILL', NULL, '["BS-28OK47N9M9"]', 'STANDARD', 'SK060004', 3, 2, '[990000002,990000005]'),
  ('MED060186', '认证技术文件编制', '[]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060205', '认证沟通与接待审核', '["认证审核接待"]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车试制工程师（职位码: ZL-1ZJPUJOSCH）| 2026-11-29 | 编码区间 TOL060034~MED060206 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL060034', 'HyperMesh前后处理', '["HyperMesh"]', 'TOOL', NULL, '["ZL-1ZJPUJOSCH","HB-207QY7S14G","ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060035', '三维测量与逆向', '["逆向建模"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH","HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060128', '样车试制管理', '["试制项目管理"]', 'SKILL', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060129', '试制工艺方案编制', '["试制工艺"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060130', '软模件与工装样件管理', '["工装样件管理"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060131', '白车身试制', '["车身试制"]', 'SKILL', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060132', '试制件装配调试', '["样件装配"]', 'SKILL', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('TOL060133', '手板件与3D打印应用', '["3D打印手板"]', 'TOOL', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060134', '试制成本与进度控制', '[]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('EXP060135', '试制现场经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"驻场完成1轮以上样车试制并交付试验"}', '["ZL-1ZJPUJOSCH"]', 'LLM_GEN', 'SK060004', 3, 2, NULL),
  ('MED060187', '试制供应商协调', '["样件供应商管理"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060188', '试制物料拉动', '["试制物料管理"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060189', '试制品质门检查', '["试制质量门"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060190', '试制变更执行', '["试制ECN执行"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060191', '试制安全与环境管理', '["试制现场安全"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060206', '试制样车保管与流转', '["样车流转"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060135 试制现场经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 CAE工程师（职位码: HB-207QY7S14G）| 2026-11-29 | 编码区间 MED060136~MED060194 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060136', '有限元建模', '["网格划分"]', 'METHOD', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060137', '车身刚强度仿真', '["刚强度分析"]', 'SKILL', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060138', '模态与动刚度分析', '["模态分析"]', 'SKILL', NULL, '["HB-207QY7S14G","ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060139', '疲劳寿命仿真', '["疲劳分析"]', 'SKILL', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060140', 'NVH仿真分析', '["声振仿真"]', 'SKILL', NULL, '["HB-207QY7S14G","ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060141', '仿真与试验对标', '["CAE对标"]', 'METHOD', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060142', '优化设计DOE', '["DOE优化"]', 'METHOD', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('TOL060143', 'ABAQUS与LS-DYNA应用', '["有限元求解器"]', 'TOOL', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('EXP060144', 'CAE分析经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成1个系统级以上的CAE分析报告并支撑决策"}', '["HB-207QY7S14G"]', 'LLM_GEN', 'SK060004', 3, 2, NULL),
  ('MED060192', '接头与焊点强度分析', '["焊点强度分析"]', 'METHOD', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060193', '白车身弯扭刚度分析', '["弯扭刚度分析"]', 'SKILL', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060194', '内外饰件仿真', '["内外饰CAE"]', 'METHOD', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060144 CAE分析经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车NVH工程师（职位码: ZL-9216W2X4R）| 2026-11-29 | 编码区间 MED060145~SK060208 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060145', 'NVH目标设定与分解', '["NVH目标管理"]', 'METHOD', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060146', '车内噪声测试', '["噪声测试"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060147', '传递路径分析', '["TPA分析"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060148', '声品质评价', '["声品质调试"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060149', '隔音降噪方案设计', '["降噪设计"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060150', 'NVH问题排查', '["NVH异响排查"]', 'METHOD', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('TOL060151', 'NVH测试设备应用', '["声学测试前端"]', 'TOOL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('EXP060152', 'NVH开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过1个车型的NVH目标达成或问题整改"}', '["ZL-9216W2X4R"]', 'LLM_GEN', 'SK060004', 3, 2, NULL),
  ('SK060195', '进排气噪声控制', '["进气噪声控制"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060196', '动力总成NVH集成', '["动力NVH"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060197', '路噪与胎噪控制', '["路噪控制"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060198', '风噪控制', '["风噪优化"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060199', '变速器异响分析', '["异响分析"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060200', '声学包装方案', '["声学包设计"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060201', '模态避频设计', '["避频设计"]', 'METHOD', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060207', '怠速与怠速熄火噪声治理', '["怠速噪声治理"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060208', '传动系统啸叫治理', '["啸叫治理"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060152 NVH开发经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车行业JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-105 汽车 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480079~EXP480086 | 来源清单 [998300001] | 覆盖: 整车产品与项目/整车性能与试验/安全认证与试制 3 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP060058/EXP060037/EXP060135/EXP060144 无行业限定通用词已列违规清单
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480079', '有整车开发里程碑与门禁管理经验', '["整车开发门禁经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上整车项目里程碑评审与门禁放行"}', '["51-2I2WO6ON44","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[998300001]'),
  ('EXP480080', '有整车道路耐久试验规划经验', '["整车道路耐久经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"规划并执行1轮以上整车道路耐久试验"}', '["51-FIA0CTNCK","HB-1LMYO5GK77"]', 'MINED', 'SK060003', 3, 2, '[998300001]'),
  ('EXP480081', '有整车排放法规测试应对经验', '["排放法规测试经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型排放法规测试并与法规机构对接"}', '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[998300001]'),
  ('EXP480082', '有整车碰撞安全与法规认证经验', '["碰撞安全认证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与1个以上车型碰撞安全设计与法规认证通过"}', '["51-1YT54JP16E","BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[998300001]'),
  ('EXP480083', '有样车试制问题闭环与交付经验', '["样车试制交付经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1轮以上样车试制问题清单闭环并按期交付"}', '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[998300001]'),
  ('EXP480084', '有CAE多学科仿真协同优化经验', '["CAE仿真协同经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型CAE多学科仿真优化并支持设计决策"}', '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[998300001]'),
  ('EXP480085', '有整车主观评价体系与评审经验', '["整车主观评价经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"建立或执行整车主观评价体系并完成3轮以上评审"}', '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[998300001]'),
  ('EXP480086', '有台架耐久与零部件可靠性验证经验', '["台架耐久验证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成10个以上台架耐久或零部件可靠性验证项目"}', '["JC-1KJ344SVLR","JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480079 有整车开发里程碑与门禁管理经验 待人工复核
-- [REVIEW] EXP480080 有整车道路耐久试验规划经验 待人工复核
-- [REVIEW] EXP480081 有整车排放法规测试应对经验 待人工复核
-- [REVIEW] EXP480082 有整车碰撞安全与法规认证经验 待人工复核
-- [REVIEW] EXP480083 有样车试制问题闭环与交付经验 待人工复核
-- [REVIEW] EXP480084 有CAE多学科仿真协同优化经验 待人工复核
-- [REVIEW] EXP480085 有整车主观评价体系与评审经验 待人工复核
-- [REVIEW] EXP480086 有台架耐久与零部件可靠性验证经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-105 汽车 技能树 | 2026-11-29 | N4 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK060001~SK090000

-- =============================================================

-- BATCH: 行业 BOSS-105 汽车 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK060001 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+3个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK060002', '整车产品与项目域', '[]', 'SKILL', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'LLM_GEN', 'SK060001', 2, 2, NULL),
  ('SK060003', '整车性能与试验域', '[]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'LLM_GEN', 'SK060001', 2, 2, NULL),


COMMIT;
-- [REVIEW] SK060001 汽车行业技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060002 整车产品与项目域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060003 整车性能与试验域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060004 安全认证与试制域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车工程师（职位码: LI-177XQFN3M）| 2026-11-29 | 编码区间 SK060005~MED060154 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060005', '汽车总体构造认知', '["整车构造基础"]', 'SKILL', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001,990000006]'),

  ('SK060006', '车辆动力学基础', '["汽车理论"]', 'SKILL', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),


  ('MED060009', 'APQP产品质量先期策划', '["APQP策划"]', 'METHOD', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'STANDARD', 'SK060002', 3, 2, '[990000006]'),
  ('MED060010', '整车技术规格书编制', '["技术方案书"]', 'METHOD', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),


  ('SK060012', '汽车法规体系应用', '["汽车法规解读"]', 'SKILL', NULL, '["LI-177XQFN3M","51-2I2WO6ON44","51-1YT54JP16E"]', 'STANDARD', 'SK060002', 3, 2, '[990000002,990000005]'),
  ('MED060013', 'DFMEA设计失效分析', '["设计FMEA"]', 'METHOD', NULL, '["LI-177XQFN3M","HB-2H2QU5BY54","51-2I2WO6ON44"]', 'STANDARD', 'SK060002', 3, 2, '[990000006]'),


  ('MED060016', '工程变更管理', '["ECN变更管理"]', 'METHOD', NULL, '["LI-177XQFN3M","51-2I2WO6ON44","HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060017', '技术问题分析与解决', '["8D问题解决"]', 'METHOD', NULL, '["LI-177XQFN3M","51-2I2WO6ON44","HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),


  ('SK060039', '车用非金属材料应用', '["橡塑件选型"]', 'SKILL', NULL, '["LI-177XQFN3M"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060040', '汽车零部件选型', '["零部件选型"]', 'METHOD', NULL, '["LI-177XQFN3M"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),


  ('SK060042', '汽车电气系统基础', '["整车电气基础"]', 'SKILL', NULL, '["LI-177XQFN3M"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060043', '制造可行性评审', '["DFM评审"]', 'METHOD', NULL, '["LI-177XQFN3M","51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),


  ('MED060153', '汽车技术文档编制', '["技术文件编写"]', 'METHOD', NULL, '["LI-177XQFN3M"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060154', '样件验收与测试', '["样件认可"]', 'METHOD', NULL, '["LI-177XQFN3M","ZL-1ZJPUJOSCH"]', 'MINED', 'SK060002', 3, 2, '[990000001]');


-- [REVIEW] EXP060044 整车开发项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车产品开发（职位码: HB-2H2QU5BY54）| 2026-11-29 | 编码区间 SK060008~MED060156 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK060008', '汽车项目管理方法', '[]', 'SKILL', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91","51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060015', '整车成本分析与目标成本', '["目标成本管理"]', 'METHOD', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91","51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),


  ('SK060046', '车型定义与卖点提炼', '["车型定义"]', 'SKILL', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060047', '产品定位分析', '[]', 'METHOD', NULL, '["HB-2H2QU5BY54"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060048', '配置清单管理', '["配置表管理"]', 'METHOD', NULL, '["HB-2H2QU5BY54"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060049', '产品竞争力评估', '[]', 'METHOD', NULL, '["HB-2H2QU5BY54"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060050', '用户场景分析', '[]', 'METHOD', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060051', '产品上市支持', '["SOP上市支持"]', 'METHOD', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('EXP060052', '完整车型开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"从概念到SOP完整跟完1个车型"}', '["HB-2H2QU5BY54"]', 'LLM_GEN', 'SK060002', 3, 2, NULL),

  ('MED060155', '产品需求优先级排序', '[]', 'METHOD', NULL, '["HB-2H2QU5BY54"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060156', '改款与年度款车型规划', '["年款规划"]', 'METHOD', NULL, '["HB-2H2QU5BY54","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]');


-- [REVIEW] EXP060052 完整车型开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 整车产品经理（职位码: JC-22Z6HGQF91）| 2026-11-29 | 编码区间 SK060053~EXP060058 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新6+复用15) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK060053', '车型配置定价策略', '["配置定价"]', 'SKILL', NULL, '["JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('TOL060054', 'PLM系统应用', '["产品生命周期管理系统"]', 'TOOL', NULL, '["JC-22Z6HGQF91","51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),


  ('MED060056', '竞品价格监测', '["价格监测"]', 'METHOD', NULL, '["JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),
  ('MED060057', '产品培训材料编制', '["产品培训资料"]', 'METHOD', NULL, '["JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),


-- [REVIEW] EXP060058 产品管理实战经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车项目管理（职位码: 51-2I2WO6ON44）| 2026-11-29 | 编码区间 SK060059~EXP060063 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新5+复用17) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060059', '项目资源协调', '[]', 'SKILL', NULL, '["51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060060', '项目节点评审组织', '["质量门评审"]', 'METHOD', NULL, '["51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('SK060061', '项目干系人管理', '[]', 'SKILL', NULL, '["51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060062', '项目周报与仪表盘', '["项目状态报告"]', 'METHOD', NULL, '["51-2I2WO6ON44"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('EXP060063', '整车项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"担任过整车或系统级项目经理并完成交付"}', '["51-2I2WO6ON44"]', 'LLM_GEN', 'SK060002', 3, 2, NULL);

COMMIT;


-- BATCH: 行业 BOSS-105 汽车 × 职位 总布置工程师（职位码: HB-3FZ8TRLBF）| 2026-11-29 | 编码区间 SK060064~MED060159 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED060065', '人机工程布置校核', '["人机校核"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060066', '质量与轴荷分配设计', '["轴荷分配"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060067', '整车尺寸链设计', '["尺寸链计算"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060068', '部件布置空间校核', '["空间校核"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060069', '运动件间隙校核', '["运动校核"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('MED060070', '法规视野校核', '["视野校核"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'STANDARD', 'SK060002', 3, 2, '[990000002]'),

  ('MED060071', '总布置图绘制', '["布置图绘制"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),

  ('EXP060072', '总布置设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成过1个车型的总布置方案"}', '["HB-3FZ8TRLBF"]', 'LLM_GEN', 'SK060002', 3, 2, NULL),
  ('MED060157', '整车通过性设计', '["最小离地间隙设计"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]'),


  ('MED060159', '整车质心计算', '["质心计算"]', 'METHOD', NULL, '["HB-3FZ8TRLBF"]', 'MINED', 'SK060002', 3, 2, '[990000001]');
COMMIT;


-- BATCH: 行业 BOSS-105 汽车 × 职位 车辆试验/测试（职位码: HB-1LMYO5GK77）| 2026-11-29 | 编码区间 MED060018~MED060161 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED060018', '试验大纲编制', '["试验方案设计"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001,990000003]'),

  ('MED060019', '试验数据采集分析', '["试验数据分析"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),

  ('SK060020', '整车试验规范解读', '["试验标准解读"]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1JPW0L7ZJB"]', 'STANDARD', 'SK060003', 3, 2, '[990000003,990000002]'),

  ('MED060021', '测试设备标定管理', '["设备标定"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('MED060023', '传感器安装与调试', '["测试布点"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060024', '试验安全规程', '["试验安全管理"]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1KJ344SVLR"]', 'STANDARD', 'SK060003', 3, 2, '[990000006,990000002]'),


  ('SK060026', '性能指标评价体系', '["性能指标体系"]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060027', '整车问题清单管理', '["问题清单闭环"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('EXP060029', '整车试验经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整参与2轮以上整车道路或台架试验全过程"}', '["HB-1LMYO5GK77","51-FIA0CTNCK","JC-1JPW0L7ZJB"]', 'LLM_GEN', 'SK060003', 3, 2, NULL),
  ('SK060073', '整车道路试验执行', '["整车路试"]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001,990000003]'),


  ('SK060075', '三高试验组织', '["高温高寒高原试验"]', 'SKILL', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060076', '试验车辆整备管理', '["试验车管理"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('MED060078', '试验异常处理', '["试验故障处置"]', 'METHOD', NULL, '["HB-1LMYO5GK77","51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060160', '试验进度与场地协调', '["试验场协调"]', 'METHOD', NULL, '["HB-1LMYO5GK77"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP060029 整车试验经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车试验工程师（职位码: 51-FIA0CTNCK）| 2026-11-29 | 编码区间 SK060079~TOL060083 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新5+复用18) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060079', '制动性能试验', '["制动测试"]', 'SKILL', NULL, '["51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),

  ('SK060080', '操稳试验执行', '["操纵稳定性试验"]', 'SKILL', NULL, '["51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('SK060082', '滑行与阻力测试', '["滑行试验"]', 'SKILL', NULL, '["51-FIA0CTNCK","JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('TOL060083', '操稳测试设备应用', '["陀螺仪测试设备"]', 'TOOL', NULL, '["51-FIA0CTNCK"]', 'MINED', 'SK060003', 3, 2, '[990000001]');


-- BATCH: 行业 BOSS-105 汽车 × 职位 整车动力性经济性工程师（职位码: JC-1RSU3GY3PS）| 2026-11-29 | 编码区间 SK060084~MED060167 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK060085', '燃油经济性测试', '["油耗测试"]', 'SKILL', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060086', 'WLTC与CLTC工况解读', '["汽车工况标准"]', 'SKILL', NULL, '["JC-1RSU3GY3PS"]', 'STANDARD', 'SK060003', 3, 2, '[990000002]'),


  ('MED060088', '变速器速比匹配计算', '["速比匹配"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060089', '动力经济性目标分解', '["性能目标分解"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('EXP060091', '动力经济性开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过至少1个车型的动力性经济性目标达成"}', '["JC-1RSU3GY3PS"]', 'LLM_GEN', 'SK060003', 3, 2, NULL),
  ('MED060162', '动力性仿真建模', '["整车性能仿真"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('MED060164', '轮胎与风阻阻力评价', '["行驶阻力评价"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060165', '加速性能试验', '["加速测试"]', 'SKILL', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('MED060167', '动力性目标达成报告', '["性能达成报告"]', 'METHOD', NULL, '["JC-1RSU3GY3PS"]', 'MINED', 'SK060003', 3, 2, '[990000001]');
COMMIT;


-- BATCH: 行业 BOSS-105 汽车 × 职位 整车可靠性工程师（职位码: JC-1JPW0L7ZJB）| 2026-11-29 | 编码区间 MED060092~SK060203 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES

  ('MED060092', '可靠性试验设计', '["可靠性测试方案"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001,990000003]'),

  ('MED060093', 'FMEA与FTA分析', '["FTA故障树分析"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'STANDARD', 'SK060003', 3, 2, '[990000006]'),

  ('MED060094', '故障统计分析', '["MTBF分析"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),

  ('SK060095', '环境可靠性试验', '["高低温环境试验"]', 'SKILL', NULL, '["JC-1JPW0L7ZJB","JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),

  ('MED060096', '三包与质保数据分析', '["质保数据分析"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),

  ('MED060097', '售后故障反馈闭环', '["市场故障闭环"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),

  ('MED060098', '可靠性目标设定', '["可靠性指标设定"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('MED060169', '加速寿命试验', '["ALT试验"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060170', '故障根因分析', '["根因分析"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('MED060172', '环境应力筛选', '[]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060202', '售后质量索赔分析', '["索赔数据分析"]', 'METHOD', NULL, '["JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


COMMIT;

-- BATCH: 行业 BOSS-105 汽车 × 职位 整车台架试验工程师（职位码: JC-1KJ344SVLR）| 2026-11-29 | 编码区间 SK060099~TOL060105 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060099', '台架试验设计与执行', '["台架测试"]', 'SKILL', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060100', '四立柱道路模拟试验', '["道路模拟试验"]', 'SKILL', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('MED060102', '试验载荷谱编制', '["载荷谱采集"]', 'METHOD', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060103', '台架夹具设计', '["台架工装设计"]', 'METHOD', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('TOL060105', '试验数据分析软件', '["耐久分析软件"]', 'TOOL', NULL, '["JC-1KJ344SVLR"]', 'MINED', 'SK060003', 3, 2, '[990000001]');
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK060106', '主观评价体系与评分', '["主观评价方法"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('SK060108', '转向手感评价', '["转向感评价"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('SK060109', 'NVH主观评价', '["NVH听音评价"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('SK060111', '舒适性评价', '["乘坐舒适性评测"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),
  ('MED060112', '评价报告撰写', '["主观评价报告"]', 'METHOD', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),


  ('SK060173', '动力性主观评价', '["动力感评价"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),

  ('SK060174', '空调舒适性评价', '["空调体验评价"]', 'SKILL', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),

  ('MED060175', '评价基准车管理', '["基准车管理"]', 'METHOD', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]'),

  ('MED060176', '评价场地与条件控制', '["评价条件控制"]', 'METHOD', NULL, '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车安全性能工程师（职位码: 51-1YT54JP16E）| 2026-11-29 | 编码区间 SK060030~SK060204 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK060030', '汽车安全法规体系', '["汽车安全标准"]', 'SKILL', NULL, '["51-1YT54JP16E","BS-28OK47N9M9"]', 'STANDARD', 'SK060004', 3, 2, '[990000002,990000004]'),
  ('SK060031', 'C-NCAP评价规程', '["C-NCAP规程"]', 'SKILL', NULL, '["51-1YT54JP16E","BS-28OK47N9M9","HB-207QY7S14G"]', 'STANDARD', 'SK060004', 3, 2, '[990000004]'),


  ('SK060033', '强制性标准检验认知', '["强检项目认知"]', 'SKILL', NULL, '["51-1YT54JP16E","BS-28OK47N9M9"]', 'STANDARD', 'SK060004', 3, 2, '[990000002,990000005]'),
  ('MED060036', '整车碰撞试验组织', '["碰撞试验执行"]', 'METHOD', NULL, '["51-1YT54JP16E","ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),


  ('SK060115', '乘员约束系统匹配', '["约束系统匹配"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),
  ('SK060116', '行人保护性能开发', '["行人保护"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),


  ('SK060118', '低速碰撞与维修经济性', '["低速碰撞"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060119', '碰撞仿真分析', '["碰撞CAE"]', 'METHOD', NULL, '["51-1YT54JP16E","HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('MED060121', '法规认证试验执行', '["认证试验"]', 'METHOD', NULL, '["51-1YT54JP16E","BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000005]'),
  ('SK060177', '碰撞结构传力路径设计', '["传力路径设计"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('MED060179', '碰撞数据后处理', '["碰撞数据分析"]', 'METHOD', NULL, '["51-1YT54JP16E","HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060180', '侧面碰撞性能开发', '["侧面碰撞"]', 'SKILL', NULL, '["51-1YT54JP16E"]', 'MINED', 'SK060004', 3, 2, '[990000001,990000004]'),


COMMIT;

-- [REVIEW] EXP060037 安全与认证领域经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-105 汽车 × 职位 产品认证工程师（职位码: BS-28OK47N9M9）| 2026-11-29 | 编码区间 SK060122~MED060205 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES
  ('SK060122', '强制性产品认证管理', '["CCC认证管理"]', 'SKILL', NULL, '["BS-28OK47N9M9"]', 'STANDARD', 'SK060004', 3, 2, '[990000005]'),


  ('SK060124', '公告与环保信息公开', '["车辆公告管理"]', 'SKILL', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060125', '海外认证体系认知', '["ECE认证体系"]', 'SKILL', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('MED060127', '认证文件合规审核', '["合规文件审核"]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060181', '认证样车与样件管理', '[]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('MED060183', '认证费用与周期管理', '[]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060184', '出口认证项目支持', '["出口认证"]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),

  ('SK060185', '车辆识别代号与铭牌合规', '["VIN合规"]', 'SKILL', NULL, '["BS-28OK47N9M9"]', 'STANDARD', 'SK060004', 3, 2, '[990000002,990000005]'),

  ('MED060186', '认证技术文件编制', '[]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),

  ('MED060205', '认证沟通与接待审核', '["认证审核接待"]', 'METHOD', NULL, '["BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车试制工程师（职位码: ZL-1ZJPUJOSCH）| 2026-11-29 | 编码区间 TOL060034~MED060206 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注

START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED060035', '三维测量与逆向', '["逆向建模"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH","HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060128', '样车试制管理', '["试制项目管理"]', 'SKILL', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('MED060130', '软模件与工装样件管理', '["工装样件管理"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060131', '白车身试制', '["车身试制"]', 'SKILL', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('TOL060133', '手板件与3D打印应用', '["3D打印手板"]', 'TOOL', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060134', '试制成本与进度控制', '[]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('MED060188', '试制物料拉动', '["试制物料管理"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060189', '试制品质门检查', '["试制质量门"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('MED060191', '试制安全与环境管理', '["试制现场安全"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060206', '试制样车保管与流转', '["样车流转"]', 'METHOD', NULL, '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP060135 试制现场经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-105 汽车 × 职位 CAE工程师（职位码: HB-207QY7S14G）| 2026-11-29 | 编码区间 MED060136~MED060194 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED060136', '有限元建模', '["网格划分"]', 'METHOD', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060137', '车身刚强度仿真', '["刚强度分析"]', 'SKILL', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('SK060139', '疲劳寿命仿真', '["疲劳分析"]', 'SKILL', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060140', 'NVH仿真分析', '["声振仿真"]', 'SKILL', NULL, '["HB-207QY7S14G","ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('MED060142', '优化设计DOE', '["DOE优化"]', 'METHOD', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('TOL060143', 'ABAQUS与LS-DYNA应用', '["有限元求解器"]', 'TOOL', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('SK060193', '白车身弯扭刚度分析', '["弯扭刚度分析"]', 'SKILL', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('MED060194', '内外饰件仿真', '["内外饰CAE"]', 'METHOD', NULL, '["HB-207QY7S14G"]', 'MINED', 'SK060004', 3, 2, '[990000001]');


-- [REVIEW] EXP060144 CAE分析经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-105 汽车 × 职位 汽车NVH工程师（职位码: ZL-9216W2X4R）| 2026-11-29 | 编码区间 MED060145~SK060208 | 来源清单 [990000001] 汽车整车研发/试验/认证岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000003] GB/T 12678 汽车可靠性行驶试验方法 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000004] C-NCAP 管理规则 | 中汽研汽车检验中心 | https://www.c-ncap.org/ [990000005] 强制性产品认证实施规则（机动车辆产品） | 国家认证认可监督管理委员会 | https://www.cnca.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED060145', 'NVH目标设定与分解', '["NVH目标管理"]', 'METHOD', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060146', '车内噪声测试', '["噪声测试"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('SK060148', '声品质评价', '["声品质调试"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('SK060149', '隔音降噪方案设计', '["降噪设计"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('TOL060151', 'NVH测试设备应用', '["声学测试前端"]', 'TOOL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),
  ('EXP060152', 'NVH开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过1个车型的NVH目标达成或问题整改"}', '["ZL-9216W2X4R"]', 'LLM_GEN', 'SK060004', 3, 2, NULL),

  ('SK060195', '进排气噪声控制', '["进气噪声控制"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),

  ('SK060196', '动力总成NVH集成', '["动力NVH"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),

  ('SK060197', '路噪与胎噪控制', '["路噪控制"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),

  ('SK060198', '风噪控制', '["风噪优化"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),

  ('SK060199', '变速器异响分析', '["异响分析"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),

  ('SK060200', '声学包装方案', '["声学包设计"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),

  ('MED060201', '模态避频设计', '["避频设计"]', 'METHOD', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]'),


  ('SK060208', '传动系统啸叫治理', '["啸叫治理"]', 'SKILL', NULL, '["ZL-9216W2X4R"]', 'MINED', 'SK060004', 3, 2, '[990000001]');
COMMIT;


-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车行业JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-105 汽车 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480079~EXP480086 | 来源清单 [998300001] | 覆盖: 整车产品与项目/整车性能与试验/安全认证与试制 3 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP060058/EXP060037/EXP060135/EXP060144 无行业限定通用词已列违规清单


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('EXP480079', '有整车开发里程碑与门禁管理经验', '["整车开发门禁经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上整车项目里程碑评审与门禁放行"}', '["51-2I2WO6ON44","JC-22Z6HGQF91"]', 'MINED', 'SK060002', 3, 2, '[998300001]'),
  ('EXP480080', '有整车道路耐久试验规划经验', '["整车道路耐久经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"规划并执行1轮以上整车道路耐久试验"}', '["51-FIA0CTNCK","HB-1LMYO5GK77"]', 'MINED', 'SK060003', 3, 2, '[998300001]'),


  ('EXP480082', '有整车碰撞安全与法规认证经验', '["碰撞安全认证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与1个以上车型碰撞安全设计与法规认证通过"}', '["51-1YT54JP16E","BS-28OK47N9M9"]', 'MINED', 'SK060004', 3, 2, '[998300001]'),
  ('EXP480083', '有样车试制问题闭环与交付经验', '["样车试制交付经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1轮以上样车试制问题清单闭环并按期交付"}', '["ZL-1ZJPUJOSCH"]', 'MINED', 'SK060004', 3, 2, '[998300001]'),


  ('EXP480085', '有整车主观评价体系与评审经验', '["整车主观评价经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"建立或执行整车主观评价体系并完成3轮以上评审"}', '["JC-1JU4DBXBXT"]', 'MINED', 'SK060003', 3, 2, '[998300001]'),
  ('EXP480086', '有台架耐久与零部件可靠性验证经验', '["台架耐久验证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成10个以上台架耐久或零部件可靠性验证项目"}', '["JC-1KJ344SVLR","JC-1JPW0L7ZJB"]', 'MINED', 'SK060003', 3, 2, '[998300001]');


-- [REVIEW] EXP480079 有整车开发里程碑与门禁管理经验 待人工复核

-- [REVIEW] EXP480080 有整车道路耐久试验规划经验 待人工复核

-- [REVIEW] EXP480081 有整车排放法规测试应对经验 待人工复核

-- [REVIEW] EXP480082 有整车碰撞安全与法规认证经验 待人工复核

-- [REVIEW] EXP480083 有样车试制问题闭环与交付经验 待人工复核

-- [REVIEW] EXP480084 有CAE多学科仿真协同优化经验 待人工复核

-- [REVIEW] EXP480085 有整车主观评价体系与评审经验 待人工复核
-- [REVIEW] EXP480086 有台架耐久与零部件可靠性验证经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP060037', '安全与认证领域经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过1个车型平台的认证准入或碰撞安全开发"}', '["51-1YT54JP16E","BS-28OK47N9M9"]', 'LLM_GEN', 'SK060004', 3, 2, NULL),
  ('EXP060135', '试制现场经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"驻场完成1轮以上样车试制并交付试验"}', '["ZL-1ZJPUJOSCH"]', 'LLM_GEN', 'SK060004', 3, 2, NULL),
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 4 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
