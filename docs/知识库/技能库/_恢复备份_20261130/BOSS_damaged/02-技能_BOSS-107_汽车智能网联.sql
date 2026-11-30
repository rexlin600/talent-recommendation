-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-107 汽车智能网联 技能树 | 2026-11-29 | N4 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK060001~SK090000
-- =============================================================
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK060529 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060529', '汽车智能网联行业技能域', '[]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK060530', '智能驾驶域', '[]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'LLM_GEN', 'SK060529', 2, 2, NULL),
  ('SK060531', '智能座舱域', '[]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'LLM_GEN', 'SK060529', 2, 2, NULL),
  ('SK060532', '车联网与信息安全域', '[]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'LLM_GEN', 'SK060529', 2, 2, NULL),
  ('SK060533', '整车电子电气域', '[]', 'SKILL', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'LLM_GEN', 'SK060529', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK060529 汽车智能网联行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060530 智能驾驶域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060531 智能座舱域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060532 车联网与信息安全域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060533 整车电子电气域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能驾驶工程师（职位码: 51-1TM452GV3M）| 2026-11-29 | 编码区间 SK060534~EXP060583 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060534', '驾驶自动化分级认知', '["驾驶自动化分级"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'STANDARD', 'SK060530', 3, 2, '[990000011]'),
  ('SK060535', '多传感器融合感知', '["传感器融合"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060536', '目标检测与跟踪', '["感知算法"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060537', '行为决策与规划', '["决策规划"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060538', '线控底盘信号交互', '["线控底盘"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060539', '驾驶自动化功能设计', '["L2功能设计"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001,990000011]'),
  ('MED060541', '数据闭环工程', '["数据闭环"]', 'METHOD', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060542', '影子模式数据分析', '["影子模式"]', 'METHOD', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060543', '实车场地测试', '["场地测试"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060544', '公开道路测试管理', '["路测管理"]', 'METHOD', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060545', '自动驾驶数据记录合规', '["数据记录合规"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","JC-16PANQLJ5P"]', 'STANDARD', 'SK060530', 3, 2, '[990000014]'),
  ('SK060575', 'ADAS功能开发', '["ADAS"]', 'SKILL', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060576', 'AEB与ACC功能设计', '["自动紧急制动"]', 'SKILL', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060577', '车道保持功能开发', '["LKA开发"]', 'SKILL', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060578', '泊车功能开发', '["APA泊车"]', 'SKILL', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060579', '换道与避障决策', '[]', 'METHOD', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060580', '最小风险策略MRC', '[]', 'METHOD', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060581', '控制平滑性调校', '["接管体验调校"]', 'METHOD', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060582', '智驾功能问题排查', '[]', 'METHOD', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('EXP060583', '智驾功能开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个量产智驾功能交付"}', '["51-1TM452GV3M"]', 'LLM_GEN', 'SK060530', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060583 智驾功能开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能驾驶测试工程师（职位码: 51-1LTW7W2JK2）| 2026-11-29 | 编码区间 MED060540~MED060591 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新10+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060540', '场景库建设与回放', '["场景库"]', 'METHOD', NULL, '["51-1LTW7W2JK2","JC-16PANQLJ5P","JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('EXP060546', '智驾测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个智驾功能的场地与道路全流程测试"}', '["51-1LTW7W2JK2","JC-16PANQLJ5P","JC-1259E4S7PK"]', 'LLM_GEN', 'SK060530', 3, 2, NULL),
  ('SK060584', '智驾场地测试执行', '[]', 'SKILL', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060585', '开放道路测试执行', '["路试执行"]', 'SKILL', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060586', '感知测评指标分析', '[]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060587', '功能测评与评价', '[]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060588', '极限场景测试', '["边缘场景测试"]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060589', '测试数据管理分析', '[]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060590', '智驾测试报告撰写', '[]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060591', '故障复现与定位', '[]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060546 智驾测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 自动驾驶系统工程师（职位码: HB-SMOTQFEED）| 2026-11-29 | 编码区间 MED060592~MED060876 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060592', '传感器配置方案', '["传感器布置"]', 'METHOD', NULL, '["HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060593', '计算平台选型', '["域控制器选型"]', 'METHOD', NULL, '["HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060594', '系统集成与验证', '[]', 'METHOD', NULL, '["HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060595', '冗余系统设计认知', '["冗余设计"]', 'SKILL', NULL, '["HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060596', '跨团队接口协调', '[]', 'METHOD', NULL, '["HB-SMOTQFEED","ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('EXP060597', '自动驾驶系统开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整参与1个自动驾驶系统开发周期"}', '["HB-SMOTQFEED"]', 'LLM_GEN', 'SK060530', 3, 2, NULL),
  ('MED060873', '量产功能交付管理', '[]', 'METHOD', NULL, '["HB-SMOTQFEED","ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060874', '算力与功耗平衡评估', '[]', 'METHOD', NULL, '["HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060875', 'OTA功能集成认知', '["整车OTA集成"]', 'SKILL', NULL, '["HB-SMOTQFEED","ZL-ABSRJVO4Y"]', 'STANDARD', 'SK060530', 3, 2, '[990000013]'),
  ('MED060876', '智驾系统验收发布', '[]', 'METHOD', NULL, '["HB-SMOTQFEED","ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060597 自动驾驶系统开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能驾驶系统工程师（职位码: ZL-ABSRJVO4Y）| 2026-11-29 | 编码区间 MED060598~MED060605 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060598', '功能逻辑设计', '[]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060599', '状态机与仲裁设计', '["仲裁逻辑"]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060600', '信号接口定义', '[]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060601', '诊断与降级策略', '["降级策略"]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060602', '功能需求规格撰写', '[]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060603', '功能验收标准制定', '[]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060604', '智驾系统联调', '[]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060605', '系统问题闭环', '[]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 自动驾驶地图算法工程师（职位码: JC-10H579G9X1）| 2026-11-29 | 编码区间 SK060606~MED060877 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060606', '高精地图数据生产', '["高精地图"]', 'SKILL', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060607', '地图与定位融合算法', '["地图融合定位"]', 'SKILL', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060608', '地图更新与版本管理', '[]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060609', '众包采集数据处理', '[]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060610', '地图要素提取算法', '[]', 'SKILL', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060611', '定位算法开发', '[]', 'SKILL', NULL, '["JC-10H579G9X1","JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060612', '地图合规与安全处理', '["地图合规"]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('EXP060613', '地图算法开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过1套量产地图引擎或更新体系"}', '["JC-10H579G9X1"]', 'LLM_GEN', 'SK060530', 3, 2, NULL),
  ('MED060867', '地图引擎性能优化', '[]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060868', '车道级导航渲染支持', '[]', 'SKILL', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060869', '地图数据质检', '[]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060877', '量产地图更新体系', '[]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060613 地图算法开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 无人驾驶仿真测试工程师（职位码: JC-16PANQLJ5P）| 2026-11-29 | 编码区间 MED060614~EXP060621 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新8+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060614', '仿真平台搭建', '[]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060615', '虚拟场景生成', '["场景生成"]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060616', '传感器仿真建模', '[]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060617', '车辆动力学仿真模型', '[]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060618', '仿真回归测试', '[]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060619', '仿真里程统计评价', '[]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060620', '虚实数据对齐', '["虚实对齐"]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('EXP060621', '仿真测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"搭建或深度使用1套仿真平台完成回归"}', '["JC-16PANQLJ5P"]', 'LLM_GEN', 'SK060530', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060621 仿真测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 预期功能安全测试工程师（职位码: JC-1259E4S7PK）| 2026-11-29 | 编码区间 SK060622~MED060878 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060622', 'SOTIF预期功能安全', '["预期功能安全"]', 'SKILL', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001,990000014]'),
  ('MED060623', '危害识别与场景分析', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060624', '触发条件梳理', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060625', '已知与未知场景分类', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060626', '安全验证与确认', '["V&V确认"]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060627', '残余风险评审', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060628', '预期功能安全标准应用', '["ISO21448应用"]', 'SKILL', NULL, '["JC-1259E4S7PK"]', 'STANDARD', 'SK060530', 3, 2, '[990000014]'),
  ('EXP060629', 'SOTIF测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个功能的SOTIF分析与测试闭环"}', '["JC-1259E4S7PK"]', 'LLM_GEN', 'SK060530', 3, 2, NULL),
  ('MED060852', '预期功能安全场景梳理', '["场景危害梳理"]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060853', '传感器性能局限分析', '["性能局限分析"]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060854', '误触发场景库', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060855', '安全验证报告输出', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060856', '功能安全与SOTIF协同', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060857', '安全确认评审组织', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060858', '现场与仿真确认测试', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060878', 'SOTIF残留场景复核', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060629 SOTIF测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 助理智驾数据闭环开发工程师（职位码: JC-1ODSXC0JTP）| 2026-11-29 | 编码区间 MED060630~EXP060863 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060630', '数据采集与回传', '["数据回传"]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060631', '数据清洗与筛选', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060632', '数据标注管理', '["标注管理"]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060633', '数据集构建', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060634', '模型迭代支持', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('TOL060635', '数据闭环平台工具', '["数据平台工具"]', 'TOOL', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060636', '数据指标监控', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060859', '大规模数据存储管理', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060860', '数据质量评估', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060861', '场景自动挖掘', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060862', '模型评测基准建设', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('EXP060863', '数据闭环经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营过PB级智驾数据闭环流水线"}', '["JC-1ODSXC0JTP"]', 'LLM_GEN', 'SK060530', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060863 数据闭环经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 定位导航算法工程师（职位码: JC-1KS9DD4N7J）| 2026-11-29 | 编码区间 SK060637~EXP060822 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060637', '多源融合定位', '["多源定位"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060638', 'GNSS与RTK定位', '["RTK定位"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060639', 'IMU惯性导航', '["惯导算法"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060640', '车道级定位', '["高精定位"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060641', '定位误差分析', '[]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060642', '隧道与遮挡场景定位', '[]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060643', '定位算法仿真验证', '[]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('EXP060644', '定位算法经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付1套量产定位算法并达标"}', '["JC-1KS9DD4N7J"]', 'LLM_GEN', 'SK060530', 3, 2, NULL),
  ('SK060816', '视觉SLAM基础', '["SLAM算法"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060817', '地图投影与坐标转换', '["坐标系转换"]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060818', '卫星信号质量评估', '[]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060819', '组合导航标定', '[]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060820', '定位功能测试规范', '[]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060821', '导航路径引导算法', '["路径引导"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('EXP060822', '量产交付与跟踪经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支撑过1个量产车型定位功能交付"}', '["JC-1KS9DD4N7J"]', 'LLM_GEN', 'SK060530', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060644 定位算法经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP060822 量产交付与跟踪经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 座舱产品经理（职位码: JC-14G02QY5NO）| 2026-11-29 | 编码区间 SK060547~MED060796 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060547', '座舱域控架构认知', '["座舱架构"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060548', '车载显示与仪表开发', '["仪表显示开发"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060549', 'HUD显示开发', '["HUD开发"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060550', '车载语音交互', '["语音交互"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060551', 'HMI交互设计规范', '["HMI设计"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060553', 'DMS驾驶员监测', '["DMS监测"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060554', '车载音响与声效管理', '["音响系统"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060555', '座舱软件版本管理', '[]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060556', '用户场景与体验设计', '["体验设计"]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-1DZYXBIIG","JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060557', '座舱系统集成验证', '[]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060645', '座舱产品定义', '[]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060646', '座舱功能规划', '[]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060647', '用户体验地图', '["体验地图"]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060648', '竞品座舱分析', '[]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060649', '产品评审与验收', '[]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060650', '上市物料支持', '[]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060651', '跨域功能协同定义', '["跨域协同"]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060793', '座舱市场趋势洞察', '[]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060794', '产品培训与宣讲', '[]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060795', '生态应用接入管理', '["应用生态管理"]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060796', '多语种与海外适配', '["海外座舱适配"]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 座舱域控系统工程师（职位码: JC-1CR0DO3VZ3）| 2026-11-29 | 编码区间 SK060552~MED060659 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060552', '多屏联动与显示管理', '["多屏联动"]', 'SKILL', NULL, '["JC-1CR0DO3VZ3","JC-111TFV1YJ4","JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060558', '车载以太网与通信', '["车载以太网"]', 'SKILL', NULL, '["JC-1CR0DO3VZ3","JC-111TFV1YJ4","JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('EXP060559', '座舱开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与1个量产座舱域控项目全流程"}', '["JC-1CR0DO3VZ3","JC-111TFV1YJ4","JC-1DZYXBIIG"]', 'LLM_GEN', 'SK060531', 3, 2, NULL),
  ('MED060652', '座舱域控硬件选型', '[]', 'METHOD', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060653', 'SoC与算力评估', '["算力评估"]', 'METHOD', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060654', '座舱虚拟化技术', '["虚拟化"]', 'SKILL', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060655', '多操作系统融合', '["多系统融合"]', 'SKILL', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060656', '音视频链路设计', '[]', 'METHOD', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060657', '显示链路设计', '[]', 'METHOD', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060658', '座舱电源与休眠唤醒', '["休眠唤醒"]', 'METHOD', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060659', '座舱域控联调', '[]', 'METHOD', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060559 座舱开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 座舱域控开发主任工程师/专家（职位码: JC-111TFV1YJ4）| 2026-11-29 | 编码区间 SK060660~SK060667 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060660', '座舱中间件开发', '["中间件"]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060661', '车载Android开发', '["Android Automotive"]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060662', 'QNX系统开发', '["QNX内核"]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060663', '显示框架与渲染', '["渲染框架"]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060664', '音频框架与策略', '[]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060665', '系统性能优化', '[]', 'METHOD', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060666', '开机时间优化', '[]', 'METHOD', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060667', '驱动与BSP适配', '["BSP适配"]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能座舱测试工程师（职位码: JC-1GEGW2QC76）| 2026-11-29 | 编码区间 SK060668~MED060789 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060668', '座舱功能测试', '[]', 'SKILL', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060669', '显示与触控测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060670', '语音测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060671', '蓝牙互联测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060672', '倒车影像测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060673', '稳定性压力测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060674', '用户场景测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060675', '座舱问题清单管理', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060785', '座舱召回与安全测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'STANDARD', 'SK060531', 3, 2, '[990000013]'),
  ('MED060786', '摄像头与倒车雷达测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76","JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060789', '问题报告撰写', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76","JC-1CN16D5NXM","JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能座舱软件测试工程师（职位码: JC-1CN16D5NXM）| 2026-11-29 | 编码区间 MED060676~MED060790 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060676', '软件版本测试', '["版本验证"]', 'METHOD', NULL, '["JC-1CN16D5NXM"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060677', '系统级集成测试', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060678', '升级与回滚测试', '["OTA测试"]', 'METHOD', NULL, '["JC-1CN16D5NXM"]', 'STANDARD', 'SK060531', 3, 2, '[990000013]'),
  ('MED060679', '日志分析与抓取', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060680', '缺陷跟踪与管理', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060681', '内存与功耗测试', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060787', '测试环境搭建', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM","JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060788', '测试覆盖率统计', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM","JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060790', '回归测试执行', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM","JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能座舱验证助理工程师（职位码: JC-1B0HZL2G13）| 2026-11-29 | 编码区间 MED060682~MED060792 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新10+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060682', '测试台架操作', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060683', '测试执行与记录', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060684', '设备连接与调试', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060685', '测试数据整理', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060686', '问题初步复现', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060687', '测试样机管理', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060688', '测试规范学习应用', '[]', 'SKILL', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('EXP060689', '助理测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行200条以上测试用例"}', '["JC-1B0HZL2G13"]', 'LLM_GEN', 'SK060531', 3, 2, NULL),
  ('MED060791', '台架样车切换管理', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060792', '测试进度跟踪', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13","JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060689 助理测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 座舱系统集成经理（职位码: JC-1DZYXBIIG）| 2026-11-29 | 编码区间 MED060690~EXP060697 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060690', '集成计划管理', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060691', '供应商交付协调', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060692', '版本发布管理', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060693', '跨模块依赖管理', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060694', '集成问题升级处理', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060695', '量产节点保障', '["SOP保障"]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060696', '验收标准制定', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('EXP060697', '座舱集成管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"统筹过1个座舱平台SOP集成"}', '["JC-1DZYXBIIG"]', 'LLM_GEN', 'SK060531', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060697 座舱集成管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 座舱体验师（职位码: JC-15SXSL4PYI）| 2026-11-29 | 编码区间 MED060698~SK060801 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060698', '体验测评方法', '[]', 'METHOD', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060699', '交互流畅性评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060700', '语音体验评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060701', '显示效果评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060702', '易用性评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060703', '场景体验测试', '[]', 'METHOD', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060704', '体验报告输出', '[]', 'METHOD', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060705', '用户访谈组织', '[]', 'METHOD', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060797', '儿童模式与安全交互', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060798', '评价标准与量表制定', '[]', 'METHOD', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060799', '声效体验评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060800', '导航体验评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060801', '账号与个性化体验', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能交互集成测试工程师（职位码: JC-14CEHXDYW5）| 2026-11-29 | 编码区间 MED060706~MED060827 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060706', '交互链路集成测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060707', '语音全链路测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060708', '多模态交互测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060709', '交互响应时延测试', '["时延测试"]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060710', '触觉反馈测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060711', '手势识别测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060712', '交互一致性检查', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060802', '交互自动化回归执行', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060803', '多音区与声源定位测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060823', '交互缺陷分级管理', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060824', '多模态融合测试策略', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060825', '语音唤醒与降噪测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060826', '车控联动交互测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060827', '跨屏交互流转测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能网联开发员（职位码: JC-1BXMBXU0KJ）| 2026-11-29 | 编码区间 SK060560~MED060806 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060560', 'TSP车联网平台', '["TSP平台"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060561', '车云通信协议对接', '["车云协议"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060562', '远程车控服务', '["远程车控"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060563', 'OTA升级管理', '["OTA流程管理"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'STANDARD', 'SK060532', 3, 2, '[990000013]'),
  ('SK060564', 'V2X车路协同', '["车路协同"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001,990000014]'),
  ('SK060565', '整车信息安全工程', '["车联网信息安全"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'STANDARD', 'SK060532', 3, 2, '[990000012]'),
  ('SK060566', '车联网标准体系应用', '["车联网国标"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'STANDARD', 'SK060532', 3, 2, '[990000014]'),
  ('SK060567', '车联网业务运营', '["车联网运营"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('EXP060568', '车联网开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车联网服务的开发与上线"}', '["JC-1BXMBXU0KJ","51-10OC03J2CJ"]', 'LLM_GEN', 'SK060532', 3, 2, NULL),
  ('SK060713', '车机应用开发', '["车载APP开发"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060714', '蓝牙与WiFi互联', '[]', 'SKILL', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060715', '手机互联协议', '["CarPlay与HiCar"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060716', '网关路由配置', '[]', 'METHOD', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060717', '通信矩阵设计', '["报文设计"]', 'METHOD', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060718', '终端联调', '[]', 'METHOD', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060719', '云端接口联调', '[]', 'METHOD', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060804', '短信与语音外呼服务', '["E_call服务"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060805', '远控指令安全校验', '[]', 'METHOD', NULL, '["JC-1BXMBXU0KJ","JC-2NNKCS35MO"]', 'STANDARD', 'SK060532', 3, 2, '[990000012]'),
  ('MED060806', '车联网资费与卡管理', '["物联网卡管理"]', 'METHOD', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060568 车联网开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 车联网工程师（职位码: 51-10OC03J2CJ）| 2026-11-29 | 编码区间 SK060720~MED060808 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060720', '车队管理平台', '["车队管理"]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060721', '远程诊断服务', '[]', 'METHOD', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060722', '车辆数据采集分析', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060723', '充电地图服务', '["充电服务"]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060724', 'UBI保险数据服务', '["UBI服务"]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060725', '车联网安全防护', '[]', 'METHOD', NULL, '["51-10OC03J2CJ"]', 'STANDARD', 'SK060532', 3, 2, '[990000012]'),
  ('MED060726', '平台运维与监控', '[]', 'METHOD', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060727', '用户运营支持', '[]', 'METHOD', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060807', '车辆轨迹与围栏服务', '["电子围栏"]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060808', '云端数据分析报表', '[]', 'METHOD', NULL, '["51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 汽车云解决方案架构师（职位码: JC-128KWPAIQ6）| 2026-11-29 | 编码区间 MED060728~MED060811 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060728', '云架构设计', '["云原生架构"]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060729', '微服务与容器化', '[]', 'SKILL', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060730', '数据平台架构', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060731', '大规模车队接入设计', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060732', '车云协同方案', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060733', '成本与容量规划', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060734', '云安全架构设计', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060735', '客户方案宣讲', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060809', '容器编排与发布', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060810', '高可用与容灾设计', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060811', '海外云合规部署', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 整车信息安全测试工程师（职位码: JC-2NNKCS35MO）| 2026-11-29 | 编码区间 MED060736~MED060815 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060736', '信息安全风险评估', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'STANDARD', 'SK060532', 3, 2, '[990000012]'),
  ('MED060737', '漏洞扫描与管理', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060738', '通信加密与证书', '["TLS证书体系"]', 'SKILL', NULL, '["JC-2NNKCS35MO"]', 'STANDARD', 'SK060532', 3, 2, '[990000012]'),
  ('SK060739', '入侵检测与防护', '["IDS防护"]', 'SKILL', NULL, '["JC-2NNKCS35MO"]', 'STANDARD', 'SK060532', 3, 2, '[990000012]'),
  ('MED060740', '车载诊断安全测试', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('EXP060741', '信息安全测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型全车信息安全测试"}', '["JC-2NNKCS35MO"]', 'LLM_GEN', 'SK060532', 3, 2, NULL),
  ('MED060812', 'SOAR与安全编排', '["安全编排"]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060813', '固件安全分析', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060814', '红蓝对抗演练', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060815', '供应商安全审核', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060741 信息安全测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 汽车电子工程师（职位码: 51-1R6TCS847V）| 2026-11-29 | 编码区间 SK060569~MED060832 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060569', '汽车电子架构认知', '["EEA架构"]', 'SKILL', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060570', '电气原理图解读', '["电路图识读"]', 'METHOD', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060571', '车载电源与配电', '["电源配电"]', 'SKILL', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060572', 'EMC基础设计', '["EMC设计基础"]', 'SKILL', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060573', '诊断协议与UDS', '["诊断体系"]', 'SKILL', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('EXP060574', '电子电气开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个电子模块从设计到量产"}', '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'LLM_GEN', 'SK060533', 3, 2, NULL),
  ('MED060742', '电子模块设计', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060743', '继电器与保险丝选型', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060744', '线束接口定义', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060745', '车灯与负载控制', '["灯光控制"]', 'SKILL', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060746', '雨刮与门窗控制', '["车身电气控制"]', 'SKILL', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060747', '负载计算与保护', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060748', '静态电流管理', '["整车静态电流"]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060749', '整车电路审查', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060828', '整车电路负载复核', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060829', '整车电气清单管理', '["电气清单"]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060830', '接地点与地线设计', '["搭铁设计"]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060831', '电子件防水防尘要求', '[]', 'METHOD', NULL, '["51-1R6TCS847V","JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060832', '整车电气试验配合', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060574 电子电气开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 域控系统工程师（职位码: JC-1XABJ9S1W4）| 2026-11-29 | 编码区间 SK060750~EXP060837 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060750', '域控制器架构设计', '["域控架构"]', 'SKILL', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060751', '算力与芯片选型', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060752', '板级设计认知', '[]', 'SKILL', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060753', '高速信号完整性', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060754', '电源树设计', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060755', '域控散热设计', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060756', '域间通信设计', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060757', '域控集成测试', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060833', '域控软件开发流程', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060834', '域控启动与看门狗', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060835', '车载存储与分区管理', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060836', '域控故障注入测试', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('EXP060837', '域控量产交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过1款量产域控制器硬件平台"}', '["JC-1XABJ9S1W4"]', 'LLM_GEN', 'SK060533', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060837 域控量产交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 底盘域控软件工程师（职位码: JC-AIQ7EHWFC）| 2026-11-29 | 编码区间 SK060758~EXP060864 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060758', '悬架控制算法', '["悬架控制"]', 'SKILL', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060759', '转向控制接口', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060760', '制动协调接口', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060761', '底盘信号处理', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060762', '底盘功能诊断', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060763', '车辆姿态估算', '[]', 'SKILL', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060764', '实车底盘联调', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060838', '悬架阻尼与高度控制', '["CDC空气悬架"]', 'SKILL', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060839', '制动冗余与安全状态', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060840', '底盘域时间同步', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('TOL060841', '底盘域工具链应用', '["底盘工具链"]', 'TOOL', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('EXP060864', '底盘域控交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过1款量产底盘域控软件"}', '["JC-AIQ7EHWFC"]', 'LLM_GEN', 'SK060533', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060864 底盘域控交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能汽车-C开发工程师（职位码: JC-16C807BMQS）| 2026-11-29 | 编码区间 MED060765~MED060865 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新7+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060765', '指针与内存管理', '[]', 'METHOD', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060766', '驱动程序开发', '[]', 'SKILL', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060767', '代码规范与审查', '[]', 'METHOD', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('TOL060768', '调试工具应用', '["调试器"]', 'TOOL', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060842', '中断与DMA机制', '[]', 'METHOD', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060843', '通信外设开发', '["SPI与I2C开发"]', 'METHOD', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060865', '性能剖析与优化', '[]', 'METHOD', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 传感器硬件工程师（职位码: JC-2R1K88LWPT）| 2026-11-29 | 编码区间 MED060769~MED060871 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060769', '传感方案与选型', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060770', '模拟电路设计', '[]', 'SKILL', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060771', 'ADC与信号调理', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060772', '传感器标定与补偿', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('TOL060773', 'PCB设计', '["PCB布局"]', 'TOOL', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060774', '硬件测试验证', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060775', '元器件选型与BOM', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060776', '可制造性设计DFM', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060844', '传感器抗干扰设计', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060845', '结构封装与热设计', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060846', '硬件成本优化', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060847', '产线测试与工装支持', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060870', '传感器误差建模', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060871', '多板卡联调支持', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 传感器软件工程师（职位码: JC-14SS51WCM9）| 2026-11-29 | 编码区间 SK060777~MED060872 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060777', '传感器驱动开发', '[]', 'SKILL', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060778', '时间同步与戳对齐', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060779', '数据解析与预处理', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060780', '传感器故障检测', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060781', '接口协议实现', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060782', '数据吞吐优化', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('TOL060783', '上位机调试工具', '[]', 'TOOL', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060784', '采样一致性验证', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060848', '驱动接口抽象设计', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060849', '数据丢帧与补偿', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060850', '跨平台移植', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('EXP060851', '传感器软件交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过1类传感器驱动量产版本"}', '["JC-14SS51WCM9"]', 'LLM_GEN', 'SK060533', 3, 2, NULL),
  ('MED060866', '传感器驱动与内核配合', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060872', '驱动与上层接口联调', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060851 传感器软件交付经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车智能网联JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-107 汽车智能网联 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480097~EXP480106 | 来源清单 [998300001] | 覆盖: 智能驾驶/智能座舱/车联网与信息安全/整车电子电气 4 域新增 10 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP060613/EXP060621/EXP060863/EXP060644/EXP060822/EXP060689/EXP060741/EXP060574/EXP060851 共9条无行业限定通用词已列违规清单（本树通用词污染最重）
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480097', '有智驾感知传感器融合标定经验', '["传感器融合标定经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型摄像头雷达融合标定并量产"}', '["51-1TM452GV3M","JC-14SS51WCM9"]', 'MINED', 'SK060530', 3, 2, '[998300001]'),
  ('EXP480098', '有量产智驾功能路测与问题回归经验', '["智驾路测经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成5000公里以上量产智驾功能路测并闭环问题回归"}', '["51-1LTW7W2JK2","ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[998300001]'),
  ('EXP480099', '有自动驾驶数据标注与回灌经验', '["自动驾驶数据回灌经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"建立或执行数据标注与场景回灌流程满1年"}', '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[998300001]'),
  ('EXP480100', '有座舱域控软硬件集成联调经验', '["座舱域控联调经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上座舱域控项目软硬件集成联调并量产"}', '["JC-111TFV1YJ4","JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[998300001]'),
  ('EXP480101', '有座舱人机交互体验测评经验', '["座舱交互测评经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成5款以上座舱人机交互体验测评并输出报告"}', '["JC-15SXSL4PYI","JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[998300001]'),
  ('EXP480102', '有车路协同V2X开发联调经验', '["V2X开发联调经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与1个以上V2X车路协同项目开发与联调"}', '["51-10OC03J2CJ","JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[998300001]'),
  ('EXP480103', '有整车OTA升级与信息安全合规经验', '["整车OTA合规经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导整车OTA流程建设并通过信息安全合规审查"}', '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[998300001]'),
  ('EXP480104', '有域控硬件在环HIL测试经验', '["HIL测试经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"搭建或执行域控HIL测试环境并完成2个以上项目测试"}', '["JC-1XABJ9S1W4","JC-1B0HZL2G13"]', 'MINED', 'SK060533', 3, 2, '[998300001]'),
  ('EXP480105', '有底盘域控功能开发与交付经验', '["底盘域控开发经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上底盘域控功能开发并完成量产交付"}', '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[998300001]'),
  ('EXP480106', '有传感器选型与台架验证经验', '["车用传感器台架验证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成3类以上车用传感器选型与台架验证"}', '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480097 有智驾感知传感器融合标定经验 待人工复核
-- [REVIEW] EXP480098 有量产智驾功能路测与问题回归经验 待人工复核
-- [REVIEW] EXP480099 有自动驾驶数据标注与回灌经验 待人工复核
-- [REVIEW] EXP480100 有座舱域控软硬件集成联调经验 待人工复核
-- [REVIEW] EXP480101 有座舱人机交互体验测评经验 待人工复核
-- [REVIEW] EXP480102 有车路协同V2X开发联调经验 待人工复核
-- [REVIEW] EXP480103 有整车OTA升级与信息安全合规经验 待人工复核
-- [REVIEW] EXP480104 有域控硬件在环HIL测试经验 待人工复核
-- [REVIEW] EXP480105 有底盘域控功能开发与交付经验 待人工复核
-- [REVIEW] EXP480106 有传感器选型与台架验证经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-107 汽车智能网联 技能树 | 2026-11-29 | N4 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK060001~SK090000

-- =============================================================

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK060529 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+4个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK060530', '智能驾驶域', '[]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'LLM_GEN', 'SK060529', 2, 2, NULL),
  ('SK060531', '智能座舱域', '[]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'LLM_GEN', 'SK060529', 2, 2, NULL),


  ('SK060533', '整车电子电气域', '[]', 'SKILL', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'LLM_GEN', 'SK060529', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK060530 智能驾驶域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060531 智能座舱域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060532 车联网与信息安全域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060533 整车电子电气域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能驾驶工程师（职位码: 51-1TM452GV3M）| 2026-11-29 | 编码区间 SK060534~EXP060583 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060534', '驾驶自动化分级认知', '["驾驶自动化分级"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'STANDARD', 'SK060530', 3, 2, '[990000011]'),

  ('SK060535', '多传感器融合感知', '["传感器融合"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('SK060536', '目标检测与跟踪', '["感知算法"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060537', '行为决策与规划', '["决策规划"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('SK060539', '驾驶自动化功能设计', '["L2功能设计"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001,990000011]'),
  ('MED060541', '数据闭环工程', '["数据闭环"]', 'METHOD', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('SK060543', '实车场地测试', '["场地测试"]', 'SKILL', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060544', '公开道路测试管理', '["路测管理"]', 'METHOD', NULL, '["51-1TM452GV3M","51-1LTW7W2JK2","JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('SK060575', 'ADAS功能开发', '["ADAS"]', 'SKILL', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060576', 'AEB与ACC功能设计', '["自动紧急制动"]', 'SKILL', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('SK060578', '泊车功能开发', '["APA泊车"]', 'SKILL', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060579', '换道与避障决策', '[]', 'METHOD', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('MED060581', '控制平滑性调校', '["接管体验调校"]', 'METHOD', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060582', '智驾功能问题排查', '[]', 'METHOD', NULL, '["51-1TM452GV3M"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP060583 智驾功能开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED060540', '场景库建设与回放', '["场景库"]', 'METHOD', NULL, '["51-1LTW7W2JK2","JC-16PANQLJ5P","JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('SK060584', '智驾场地测试执行', '[]', 'SKILL', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060585', '开放道路测试执行', '["路试执行"]', 'SKILL', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('MED060587', '功能测评与评价', '[]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060588', '极限场景测试', '["边缘场景测试"]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060589', '测试数据管理分析', '[]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060590', '智驾测试报告撰写', '[]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060591', '故障复现与定位', '[]', 'METHOD', NULL, '["51-1LTW7W2JK2"]', 'MINED', 'SK060530', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP060546 智驾测试经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 自动驾驶系统工程师（职位码: HB-SMOTQFEED）| 2026-11-29 | 编码区间 MED060592~MED060876 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED060593', '计算平台选型', '["域控制器选型"]', 'METHOD', NULL, '["HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060594', '系统集成与验证', '[]', 'METHOD', NULL, '["HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('MED060596', '跨团队接口协调', '[]', 'METHOD', NULL, '["HB-SMOTQFEED","ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('EXP060597', '自动驾驶系统开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整参与1个自动驾驶系统开发周期"}', '["HB-SMOTQFEED"]', 'LLM_GEN', 'SK060530', 3, 2, NULL),


  ('MED060874', '算力与功耗平衡评估', '[]', 'METHOD', NULL, '["HB-SMOTQFEED"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060875', 'OTA功能集成认知', '["整车OTA集成"]', 'SKILL', NULL, '["HB-SMOTQFEED","ZL-ABSRJVO4Y"]', 'STANDARD', 'SK060530', 3, 2, '[990000013]'),


COMMIT;

-- [REVIEW] EXP060597 自动驾驶系统开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能驾驶系统工程师（职位码: ZL-ABSRJVO4Y）| 2026-11-29 | 编码区间 MED060598~MED060605 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED060598', '功能逻辑设计', '[]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060599', '状态机与仲裁设计', '["仲裁逻辑"]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('MED060601', '诊断与降级策略', '["降级策略"]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060602', '功能需求规格撰写', '[]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('MED060604', '智驾系统联调', '[]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060605', '系统问题闭环', '[]', 'METHOD', NULL, '["ZL-ABSRJVO4Y"]', 'MINED', 'SK060530', 3, 2, '[990000001]');


-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 自动驾驶地图算法工程师（职位码: JC-10H579G9X1）| 2026-11-29 | 编码区间 SK060606~MED060877 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK060607', '地图与定位融合算法', '["地图融合定位"]', 'SKILL', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060608', '地图更新与版本管理', '[]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060609', '众包采集数据处理', '[]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('SK060610', '地图要素提取算法', '[]', 'SKILL', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('SK060611', '定位算法开发', '[]', 'SKILL', NULL, '["JC-10H579G9X1","JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060612', '地图合规与安全处理', '["地图合规"]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060867', '地图引擎性能优化', '[]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('SK060868', '车道级导航渲染支持', '[]', 'SKILL', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060869', '地图数据质检', '[]', 'METHOD', NULL, '["JC-10H579G9X1"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP060613 地图算法开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED060614', '仿真平台搭建', '[]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('MED060616', '传感器仿真建模', '[]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060617', '车辆动力学仿真模型', '[]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060618', '仿真回归测试', '[]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060619', '仿真里程统计评价', '[]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060620', '虚实数据对齐', '["虚实对齐"]', 'METHOD', NULL, '["JC-16PANQLJ5P"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

COMMIT;

-- [REVIEW] EXP060621 仿真测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 预期功能安全测试工程师（职位码: JC-1259E4S7PK）| 2026-11-29 | 编码区间 SK060622~MED060878 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK060622', 'SOTIF预期功能安全', '["预期功能安全"]', 'SKILL', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001,990000014]'),
  ('MED060623', '危害识别与场景分析', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('MED060625', '已知与未知场景分类', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060626', '安全验证与确认', '["V&V确认"]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('SK060628', '预期功能安全标准应用', '["ISO21448应用"]', 'SKILL', NULL, '["JC-1259E4S7PK"]', 'STANDARD', 'SK060530', 3, 2, '[990000014]'),
  ('EXP060629', 'SOTIF测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个功能的SOTIF分析与测试闭环"}', '["JC-1259E4S7PK"]', 'LLM_GEN', 'SK060530', 3, 2, NULL),


  ('MED060853', '传感器性能局限分析', '["性能局限分析"]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060854', '误触发场景库', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060855', '安全验证报告输出', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060856', '功能安全与SOTIF协同', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060857', '安全确认评审组织', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060858', '现场与仿真确认测试', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060878', 'SOTIF残留场景复核', '[]', 'METHOD', NULL, '["JC-1259E4S7PK"]', 'MINED', 'SK060530', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP060629 SOTIF测试经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED060630', '数据采集与回传', '["数据回传"]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('MED060632', '数据标注管理', '["标注管理"]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060633', '数据集构建', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('TOL060635', '数据闭环平台工具', '["数据平台工具"]', 'TOOL', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060636', '数据指标监控', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060859', '大规模数据存储管理', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060860', '数据质量评估', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060861', '场景自动挖掘', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

  ('MED060862', '模型评测基准建设', '[]', 'METHOD', NULL, '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),

COMMIT;

-- [REVIEW] EXP060863 数据闭环经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 定位导航算法工程师（职位码: JC-1KS9DD4N7J）| 2026-11-29 | 编码区间 SK060637~EXP060822 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK060637', '多源融合定位', '["多源定位"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060638', 'GNSS与RTK定位', '["RTK定位"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('SK060640', '车道级定位', '["高精定位"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060641', '定位误差分析', '[]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('MED060643', '定位算法仿真验证', '[]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('SK060816', '视觉SLAM基础', '["SLAM算法"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('MED060818', '卫星信号质量评估', '[]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
  ('MED060819', '组合导航标定', '[]', 'METHOD', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),


  ('SK060821', '导航路径引导算法', '["路径引导"]', 'SKILL', NULL, '["JC-1KS9DD4N7J"]', 'MINED', 'SK060530', 3, 2, '[990000001]'),
COMMIT;


-- [REVIEW] EXP060822 量产交付与跟踪经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 座舱产品经理（职位码: JC-14G02QY5NO）| 2026-11-29 | 编码区间 SK060547~MED060796 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060547', '座舱域控架构认知', '["座舱架构"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060548', '车载显示与仪表开发', '["仪表显示开发"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060549', 'HUD显示开发', '["HUD开发"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060550', '车载语音交互', '["语音交互"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060551', 'HMI交互设计规范', '["HMI设计"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060553', 'DMS驾驶员监测', '["DMS监测"]', 'SKILL', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060555', '座舱软件版本管理', '[]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-1CR0DO3VZ3","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060556', '用户场景与体验设计', '["体验设计"]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-1DZYXBIIG","JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060645', '座舱产品定义', '[]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060646', '座舱功能规划', '[]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060648', '竞品座舱分析', '[]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060649', '产品评审与验收', '[]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060651', '跨域功能协同定义', '["跨域协同"]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060793', '座舱市场趋势洞察', '[]', 'METHOD', NULL, '["JC-14G02QY5NO"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060795', '生态应用接入管理', '["应用生态管理"]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060796', '多语种与海外适配', '["海外座舱适配"]', 'METHOD', NULL, '["JC-14G02QY5NO","JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 座舱域控系统工程师（职位码: JC-1CR0DO3VZ3）| 2026-11-29 | 编码区间 SK060552~MED060659 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060552', '多屏联动与显示管理', '["多屏联动"]', 'SKILL', NULL, '["JC-1CR0DO3VZ3","JC-111TFV1YJ4","JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('EXP060559', '座舱开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与1个量产座舱域控项目全流程"}', '["JC-1CR0DO3VZ3","JC-111TFV1YJ4","JC-1DZYXBIIG"]', 'LLM_GEN', 'SK060531', 3, 2, NULL),
  ('MED060652', '座舱域控硬件选型', '[]', 'METHOD', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('SK060654', '座舱虚拟化技术', '["虚拟化"]', 'SKILL', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060655', '多操作系统融合', '["多系统融合"]', 'SKILL', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060657', '显示链路设计', '[]', 'METHOD', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060658', '座舱电源与休眠唤醒', '["休眠唤醒"]', 'METHOD', NULL, '["JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP060559 座舱开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK060660', '座舱中间件开发', '["中间件"]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('SK060662', 'QNX系统开发', '["QNX内核"]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060663', '显示框架与渲染', '["渲染框架"]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060664', '音频框架与策略', '[]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060665', '系统性能优化', '[]', 'METHOD', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060666', '开机时间优化', '[]', 'METHOD', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060667', '驱动与BSP适配', '["BSP适配"]', 'SKILL', NULL, '["JC-111TFV1YJ4"]', 'MINED', 'SK060531', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能座舱测试工程师（职位码: JC-1GEGW2QC76）| 2026-11-29 | 编码区间 SK060668~MED060789 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK060668', '座舱功能测试', '[]', 'SKILL', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060670', '语音测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060671', '蓝牙互联测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060673', '稳定性压力测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060674', '用户场景测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060785', '座舱召回与安全测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76"]', 'STANDARD', 'SK060531', 3, 2, '[990000013]'),
  ('MED060786', '摄像头与倒车雷达测试', '[]', 'METHOD', NULL, '["JC-1GEGW2QC76","JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能座舱软件测试工程师（职位码: JC-1CN16D5NXM）| 2026-11-29 | 编码区间 MED060676~MED060790 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED060676', '软件版本测试', '["版本验证"]', 'METHOD', NULL, '["JC-1CN16D5NXM"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060677', '系统级集成测试', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060679', '日志分析与抓取', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060680', '缺陷跟踪与管理', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060787', '测试环境搭建', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM","JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060788', '测试覆盖率统计', '[]', 'METHOD', NULL, '["JC-1CN16D5NXM","JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


COMMIT;
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能座舱验证助理工程师（职位码: JC-1B0HZL2G13）| 2026-11-29 | 编码区间 MED060682~MED060792 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新10+复用15) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED060682', '测试台架操作', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060683', '测试执行与记录', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060685', '测试数据整理', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060686', '问题初步复现', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('SK060688', '测试规范学习应用', '[]', 'SKILL', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060791', '台架样车切换管理', '[]', 'METHOD', NULL, '["JC-1B0HZL2G13"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP060689 助理测试经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED060690', '集成计划管理', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060692', '版本发布管理', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060693', '跨模块依赖管理', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060694', '集成问题升级处理', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060695', '量产节点保障', '["SOP保障"]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060696', '验收标准制定', '[]', 'METHOD', NULL, '["JC-1DZYXBIIG"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('EXP060697', '座舱集成管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"统筹过1个座舱平台SOP集成"}', '["JC-1DZYXBIIG"]', 'LLM_GEN', 'SK060531', 3, 2, NULL);

COMMIT;

-- [REVIEW] EXP060697 座舱集成管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 座舱体验师（职位码: JC-15SXSL4PYI）| 2026-11-29 | 编码区间 MED060698~SK060801 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED060698', '体验测评方法', '[]', 'METHOD', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060699', '交互流畅性评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('SK060701', '显示效果评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('SK060702', '易用性评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060704', '体验报告输出', '[]', 'METHOD', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060705', '用户访谈组织', '[]', 'METHOD', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060797', '儿童模式与安全交互', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060798', '评价标准与量表制定', '[]', 'METHOD', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060799', '声效体验评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060800', '导航体验评价', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('SK060801', '账号与个性化体验', '[]', 'SKILL', NULL, '["JC-15SXSL4PYI"]', 'MINED', 'SK060531', 3, 2, '[990000001]');
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED060706', '交互链路集成测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060708', '多模态交互测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060709', '交互响应时延测试', '["时延测试"]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060711', '手势识别测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060712', '交互一致性检查', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),


  ('MED060803', '多音区与声源定位测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),
  ('MED060823', '交互缺陷分级管理', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060824', '多模态融合测试策略', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060825', '语音唤醒与降噪测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060826', '车控联动交互测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]'),

  ('MED060827', '跨屏交互流转测试', '[]', 'METHOD', NULL, '["JC-14CEHXDYW5"]', 'MINED', 'SK060531', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能网联开发员（职位码: JC-1BXMBXU0KJ）| 2026-11-29 | 编码区间 SK060560~MED060806 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK060560', 'TSP车联网平台', '["TSP平台"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060561', '车云通信协议对接', '["车云协议"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),


  ('SK060563', 'OTA升级管理', '["OTA流程管理"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'STANDARD', 'SK060532', 3, 2, '[990000013]'),
  ('SK060564', 'V2X车路协同', '["车路协同"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001,990000014]'),


  ('SK060566', '车联网标准体系应用', '["车联网国标"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'STANDARD', 'SK060532', 3, 2, '[990000014]'),
  ('SK060567', '车联网业务运营', '["车联网运营"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),


  ('SK060713', '车机应用开发', '["车载APP开发"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('SK060714', '蓝牙与WiFi互联', '[]', 'SKILL', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('SK060715', '手机互联协议', '["CarPlay与HiCar"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060716', '网关路由配置', '[]', 'METHOD', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060717', '通信矩阵设计', '["报文设计"]', 'METHOD', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060718', '终端联调', '[]', 'METHOD', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060719', '云端接口联调', '[]', 'METHOD', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060804', '短信与语音外呼服务', '["E_call服务"]', 'SKILL', NULL, '["JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),


  ('MED060806', '车联网资费与卡管理', '["物联网卡管理"]', 'METHOD', NULL, '["JC-1BXMBXU0KJ","51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]');
COMMIT;


-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 车联网工程师（职位码: 51-10OC03J2CJ）| 2026-11-29 | 编码区间 SK060720~MED060808 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED060721', '远程诊断服务', '[]', 'METHOD', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('SK060722', '车辆数据采集分析', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('SK060723', '充电地图服务', '["充电服务"]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('SK060724', 'UBI保险数据服务', '["UBI服务"]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060725', '车联网安全防护', '[]', 'METHOD', NULL, '["51-10OC03J2CJ"]', 'STANDARD', 'SK060532', 3, 2, '[990000012]'),

  ('MED060726', '平台运维与监控', '[]', 'METHOD', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060727', '用户运营支持', '[]', 'METHOD', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('SK060807', '车辆轨迹与围栏服务', '["电子围栏"]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060808', '云端数据分析报表', '[]', 'METHOD', NULL, '["51-10OC03J2CJ","JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]');


-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 汽车云解决方案架构师（职位码: JC-128KWPAIQ6）| 2026-11-29 | 编码区间 MED060728~MED060811 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK060729', '微服务与容器化', '[]', 'SKILL', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060730', '数据平台架构', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),


  ('MED060732', '车云协同方案', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060733', '成本与容量规划', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060734', '云安全架构设计', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060735', '客户方案宣讲', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060809', '容器编排与发布', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060810', '高可用与容灾设计', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),

  ('MED060811', '海外云合规部署', '[]', 'METHOD', NULL, '["JC-128KWPAIQ6"]', 'MINED', 'SK060532', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 整车信息安全测试工程师（职位码: JC-2NNKCS35MO）| 2026-11-29 | 编码区间 MED060736~MED060815 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED060736', '信息安全风险评估', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'STANDARD', 'SK060532', 3, 2, '[990000012]'),
  ('MED060737', '漏洞扫描与管理', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),


  ('SK060739', '入侵检测与防护', '["IDS防护"]', 'SKILL', NULL, '["JC-2NNKCS35MO"]', 'STANDARD', 'SK060532', 3, 2, '[990000012]'),
  ('MED060740', '车载诊断安全测试', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),


  ('MED060813', '固件安全分析', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),
  ('MED060814', '红蓝对抗演练', '[]', 'METHOD', NULL, '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP060741 信息安全测试经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('SK060569', '汽车电子架构认知', '["EEA架构"]', 'SKILL', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060570', '电气原理图解读', '["电路图识读"]', 'METHOD', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('SK060571', '车载电源与配电', '["电源配电"]', 'SKILL', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('SK060572', 'EMC基础设计', '["EMC设计基础"]', 'SKILL', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('SK060573', '诊断协议与UDS', '["诊断体系"]', 'SKILL', NULL, '["51-1R6TCS847V","JC-1XABJ9S1W4","JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060742', '电子模块设计', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060743', '继电器与保险丝选型', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('SK060745', '车灯与负载控制', '["灯光控制"]', 'SKILL', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('SK060746', '雨刮与门窗控制', '["车身电气控制"]', 'SKILL', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060748', '静态电流管理', '["整车静态电流"]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060749', '整车电路审查', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060829', '整车电气清单管理', '["电气清单"]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060830', '接地点与地线设计', '["搭铁设计"]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060832', '整车电气试验配合', '[]', 'METHOD', NULL, '["51-1R6TCS847V"]', 'MINED', 'SK060533', 3, 2, '[990000001]');
COMMIT;


-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 域控系统工程师（职位码: JC-1XABJ9S1W4）| 2026-11-29 | 编码区间 SK060750~EXP060837 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED060751', '算力与芯片选型', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('SK060752', '板级设计认知', '[]', 'SKILL', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060753', '高速信号完整性', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060754', '电源树设计', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060755', '域控散热设计', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060756', '域间通信设计', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060757', '域控集成测试', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060833', '域控软件开发流程', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060835', '车载存储与分区管理', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060836', '域控故障注入测试', '[]', 'METHOD', NULL, '["JC-1XABJ9S1W4"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP060837 域控量产交付经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK060758', '悬架控制算法', '["悬架控制"]', 'SKILL', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060760', '制动协调接口', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060761', '底盘信号处理', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('SK060763', '车辆姿态估算', '[]', 'SKILL', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060764', '实车底盘联调', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060839', '制动冗余与安全状态', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060840', '底盘域时间同步', '[]', 'METHOD', NULL, '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('EXP060864', '底盘域控交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过1款量产底盘域控软件"}', '["JC-AIQ7EHWFC"]', 'LLM_GEN', 'SK060533', 3, 2, NULL);
COMMIT;


-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 智能汽车-C开发工程师（职位码: JC-16C807BMQS）| 2026-11-29 | 编码区间 MED060765~MED060865 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新7+复用14) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED060765', '指针与内存管理', '[]', 'METHOD', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('SK060766', '驱动程序开发', '[]', 'SKILL', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060767', '代码规范与审查', '[]', 'METHOD', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('TOL060768', '调试工具应用', '["调试器"]', 'TOOL', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060843', '通信外设开发', '["SPI与I2C开发"]', 'METHOD', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060865', '性能剖析与优化', '[]', 'METHOD', NULL, '["JC-16C807BMQS"]', 'MINED', 'SK060533', 3, 2, '[990000001]');


-- BATCH: 行业 BOSS-107 汽车智能网联 × 职位 传感器硬件工程师（职位码: JC-2R1K88LWPT）| 2026-11-29 | 编码区间 MED060769~MED060871 | 来源清单 [990000001] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000011] GB/T 40429 汽车驾驶自动化分级 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000012] GB 44495 汽车整车信息安全技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000013] GB 44496 汽车软件升级通用技术要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000014] 智能网联汽车标准体系建设指南 | 工业和信息化部 | https://www.miit.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK060770', '模拟电路设计', '[]', 'SKILL', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060771', 'ADC与信号调理', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('TOL060773', 'PCB设计', '["PCB布局"]', 'TOOL', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060774', '硬件测试验证', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060775', '元器件选型与BOM', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060776', '可制造性设计DFM', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060844', '传感器抗干扰设计', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060845', '结构封装与热设计', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060846', '硬件成本优化', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060847', '产线测试与工装支持', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060871', '多板卡联调支持', '[]', 'METHOD', NULL, '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[990000001]');
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK060777', '传感器驱动开发', '[]', 'SKILL', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060779', '数据解析与预处理', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('MED060780', '传感器故障检测', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060782', '数据吞吐优化', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),
  ('TOL060783', '上位机调试工具', '[]', 'TOOL', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),


  ('MED060848', '驱动接口抽象设计', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060849', '数据丢帧与补偿', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060850', '跨平台移植', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060866', '传感器驱动与内核配合', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]'),

  ('MED060872', '驱动与上层接口联调', '[]', 'METHOD', NULL, '["JC-14SS51WCM9"]', 'MINED', 'SK060533', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP060851 传感器软件交付经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车智能网联JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('EXP480097', '有智驾感知传感器融合标定经验', '["传感器融合标定经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型摄像头雷达融合标定并量产"}', '["51-1TM452GV3M","JC-14SS51WCM9"]', 'MINED', 'SK060530', 3, 2, '[998300001]'),


  ('EXP480099', '有自动驾驶数据标注与回灌经验', '["自动驾驶数据回灌经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"建立或执行数据标注与场景回灌流程满1年"}', '["JC-1ODSXC0JTP"]', 'MINED', 'SK060530', 3, 2, '[998300001]'),
  ('EXP480100', '有座舱域控软硬件集成联调经验', '["座舱域控联调经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上座舱域控项目软硬件集成联调并量产"}', '["JC-111TFV1YJ4","JC-1CR0DO3VZ3"]', 'MINED', 'SK060531', 3, 2, '[998300001]'),


  ('EXP480102', '有车路协同V2X开发联调经验', '["V2X开发联调经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与1个以上V2X车路协同项目开发与联调"}', '["51-10OC03J2CJ","JC-1BXMBXU0KJ"]', 'MINED', 'SK060532', 3, 2, '[998300001]'),
  ('EXP480103', '有整车OTA升级与信息安全合规经验', '["整车OTA合规经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导整车OTA流程建设并通过信息安全合规审查"}', '["JC-2NNKCS35MO"]', 'MINED', 'SK060532', 3, 2, '[998300001]'),

  ('EXP480104', '有域控硬件在环HIL测试经验', '["HIL测试经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"搭建或执行域控HIL测试环境并完成2个以上项目测试"}', '["JC-1XABJ9S1W4","JC-1B0HZL2G13"]', 'MINED', 'SK060533', 3, 2, '[998300001]'),

  ('EXP480105', '有底盘域控功能开发与交付经验', '["底盘域控开发经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上底盘域控功能开发并完成量产交付"}', '["JC-AIQ7EHWFC"]', 'MINED', 'SK060533', 3, 2, '[998300001]'),

  ('EXP480106', '有传感器选型与台架验证经验', '["车用传感器台架验证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成3类以上车用传感器选型与台架验证"}', '["JC-2R1K88LWPT"]', 'MINED', 'SK060533', 3, 2, '[998300001]');

COMMIT;

-- [REVIEW] EXP480097 有智驾感知传感器融合标定经验 待人工复核

-- [REVIEW] EXP480098 有量产智驾功能路测与问题回归经验 待人工复核

-- [REVIEW] EXP480099 有自动驾驶数据标注与回灌经验 待人工复核


-- [REVIEW] EXP480101 有座舱人机交互体验测评经验 待人工复核
-- [REVIEW] EXP480102 有车路协同V2X开发联调经验 待人工复核


-- [REVIEW] EXP480104 有域控硬件在环HIL测试经验 待人工复核
-- [REVIEW] EXP480105 有底盘域控功能开发与交付经验 待人工复核



START TRANSACTION;
INSERT INTO kb_skill
VALUES
  ('EXP060613', '地图算法开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过1套量产地图引擎或更新体系"}', '["JC-10H579G9X1"]', 'LLM_GEN', 'SK060530', 3, 2, NULL),
  ('EXP060863', '数据闭环经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营过PB级智驾数据闭环流水线"}', '["JC-1ODSXC0JTP"]', 'LLM_GEN', 'SK060530', 3, 2, NULL),
  ('EXP060644', '定位算法经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付1套量产定位算法并达标"}', '["JC-1KS9DD4N7J"]', 'LLM_GEN', 'SK060530', 3, 2, NULL),
  ('EXP060689', '助理测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行200条以上测试用例"}', '["JC-1B0HZL2G13"]', 'LLM_GEN', 'SK060531', 3, 2, NULL),
  ('EXP060741', '信息安全测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型全车信息安全测试"}', '["JC-2NNKCS35MO"]', 'LLM_GEN', 'SK060532', 3, 2, NULL),
  ('EXP060851', '传感器软件交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过1类传感器驱动量产版本"}', '["JC-14SS51WCM9"]', 'LLM_GEN', 'SK060533', 3, 2, NULL);
COMMIT;
