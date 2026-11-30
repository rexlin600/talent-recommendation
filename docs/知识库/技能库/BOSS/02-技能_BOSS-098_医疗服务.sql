-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-098 医疗服务 技能树 | 2026-11-29 | N7 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+
-- =============================================================
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK150363~SK150369 | 来源清单 | 覆盖: 行业根+6个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150363', '医疗服务行业技能域', '["医疗服务行业","医疗行业"]', 'SKILL', NULL, '["JC-14Q7U1XBAM","JC-11Y1F052UO","JC-16AHVCIIYH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK150364', '临床诊疗技能域', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM","JC-11Y1F052UO","JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150363', 2, 2, NULL),
  ('SK150365', '医技与检查技能域', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL","JC-1LGYZX0ZW1","JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150363', 2, 2, NULL),
  ('SK150366', '外科与围手术期技能域', '[]', 'SKILL', NULL, '["JC-10ESEQN0B8","JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150363', 2, 2, NULL),
  ('SK150367', '急危重症技能域', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150363', 2, 2, NULL),
  ('SK150368', '药事与药学技能域', '[]', 'SKILL', NULL, '["JC-14NGC05NYU","JC-15E3THYN9W"]', 'LLM_GEN', 'SK150363', 2, 2, NULL),
  ('SK150369', '康复与护理技能域', '[]', 'SKILL', NULL, '["JC-185MB91DZ4","JC-2PX1QHAVJD","JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150363', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK150363 医疗服务行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150364 临床诊疗技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150365 医技与检查技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150366 外科与围手术期技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150367 急危重症技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150368 药事与药学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150369 康复与护理技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 住院医师（职位码: JC-14Q7U1XBAM）| 2026-11-29 | 编码区间 SK150370~EXP150387 | 来源清单 [993000008] 病历书写基本规范 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000010] 医疗机构管理条例 | 国务院 | https://flk.npc.gov.cn/ [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ [993000006] 医疗质量安全核心制度要点 | 国家卫生健康委 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 23条(新18+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150370', '临床诊断与处置基础', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150371', '辅助检查判读', '["化验影像解读"]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150370', 4, 2, NULL),
  ('SK150372', '临床诊疗路径执行', '["临床路径"]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150370', 4, 2, NULL),
  ('SK150373', '医嘱开具与调整', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150370', 4, 2, NULL),
  ('SK150374', '基本操作技能', '["穿刺换药拆线"]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150370', 4, 2, NULL),
  ('SK150375', '住院流程与文书管理', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150376', '病历书写', '["病历文书"]', 'SKILL', NULL, '["JC-14Q7U1XBAM","JC-13HRQ3EUE4","JC-2PX1QHAVJD"]', 'MINED', 'SK150375', 4, 2, '[993000008]'),
  ('SK150377', '值班与交接班管理', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150375', 4, 2, NULL),
  ('SK150378', '三级查房执行', '["查房记录"]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150375', 4, 2, NULL),
  ('SK150379', '会诊与转诊流程', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'MINED', 'SK150375', 4, 2, '[993000010]'),
  ('SK150380', '出院小结与随访安排', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150375', 4, 2, NULL),
  ('SK150381', '疑难病例讨论参与', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150375', 4, 2, NULL),
  ('SK150382', '循证医学证据应用', '["指南解读"]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150370', 4, 2, NULL),
  ('SK150383', '临床带教与实习生指导', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150384', '抗菌药物分级使用', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'MINED', 'SK150370', 4, 2, '[993000007]'),
  ('SK150385', '医疗不良事件报告', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'MINED', 'SK150375', 4, 2, '[993000006]'),
  ('SK150386', '营养支持与肠内肠外营养', '[]', 'SKILL', NULL, '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150370', 4, 2, NULL),
  ('EXP150387', '有独立值班与急会诊经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成至少一年病房一线值班并常规参与急会诊"}', '["JC-14Q7U1XBAM"]', 'LLM_GEN', 'SK150375', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150370 临床诊断与处置基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150371 辅助检查判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150372 临床诊疗路径执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150373 医嘱开具与调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150374 基本操作技能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150375 住院流程与文书管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150377 值班与交接班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150378 三级查房执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150380 出院小结与随访安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150381 疑难病例讨论参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150382 循证医学证据应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150383 临床带教与实习生指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150386 营养支持与肠内肠外营养 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150387 有独立值班与急会诊经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 心血管内科医生（职位码: JC-11Y1F052UO）| 2026-11-29 | 编码区间 SK150388~EXP150408 | 来源清单 | 覆盖: 23条(新21+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150388', '心血管疾病诊疗', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150389', '冠心病诊断与治疗', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150388', 4, 2, NULL),
  ('SK150390', '高血压诊疗与分级管理', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150388', 4, 2, NULL),
  ('SK150391', '心力衰竭规范化治疗', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150388', 4, 2, NULL),
  ('SK150392', '心脏瓣膜病与心肌病诊治', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150388', 4, 2, NULL),
  ('SK150393', '血脂异常与心血管风险管控', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150388', 4, 2, NULL),
  ('SK150394', '房颤卒中风险评估', '["房颤抗凝评分"]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150388', 4, 2, NULL),
  ('SK150395', '心脏急症处理', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150396', '急性胸痛鉴别与处置', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150395', 4, 2, NULL),
  ('SK150397', '心脏骤停与心肺复苏', '[]', 'SKILL', NULL, '["JC-11Y1F052UO","JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150395', 4, 2, NULL),
  ('SK150398', '心血管危重症监护', '[]', 'SKILL', NULL, '["JC-11Y1F052UO","JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150395', 4, 2, NULL),
  ('SK150399', '抗凝抗板方案制定', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150395', 4, 2, NULL),
  ('SK150400', '介入与器械随访', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150401', '心脏介入术前评估', '["介入围术评估"]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150400', 4, 2, NULL),
  ('SK150402', '起搏器随访与管理', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150400', 4, 2, NULL),
  ('SK150403', '超声心动图判读', '["心脏彩超"]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150400', 4, 2, NULL),
  ('SK150404', '心电图动态监测判读', '["Holter判读"]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150388', 4, 2, NULL),
  ('SK150405', '心脏康复指导', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150406', '心血管慢病随访与患者教育', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150407', '心血管内科查房与病例讨论', '[]', 'SKILL', NULL, '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('EXP150408', '有独立处理心血管急症经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成急性心梗或恶性心律失常等急症救治十例以上"}', '["JC-11Y1F052UO"]', 'LLM_GEN', 'SK150395', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150388 心血管疾病诊疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150389 冠心病诊断与治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150390 高血压诊疗与分级管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150391 心力衰竭规范化治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150392 心脏瓣膜病与心肌病诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150393 血脂异常与心血管风险管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150394 房颤卒中风险评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150395 心脏急症处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150396 急性胸痛鉴别与处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150397 心脏骤停与心肺复苏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150398 心血管危重症监护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150399 抗凝抗板方案制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150400 介入与器械随访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150401 心脏介入术前评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150402 起搏器随访与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150403 超声心动图判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150404 心电图动态监测判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150405 心脏康复指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150406 心血管慢病随访与患者教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150407 心血管内科查房与病例讨论 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150408 有独立处理心血管急症经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 神经内科医师岗（职位码: JC-16AHVCIIYH）| 2026-11-29 | 编码区间 SK150409~EXP150429 | 来源清单 | 覆盖: 21条(新21+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150409', '脑血管病诊疗', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150410', '卒中超早期识别与溶栓评估', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150409', 4, 2, NULL),
  ('SK150411', '卒中二级预防方案', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150409', 4, 2, NULL),
  ('SK150412', '脑卒中绿色通道管理', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150409', 4, 2, NULL),
  ('SK150413', '头痛头晕鉴别诊断', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150409', 4, 2, NULL),
  ('SK150414', '神经变性病与癫痫诊治', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150415', '癫痫诊断与发作管理', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150414', 4, 2, NULL),
  ('SK150416', '帕金森与痴呆诊治', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150414', 4, 2, NULL),
  ('SK150417', '周围神经病与肌病诊治', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150414', 4, 2, NULL),
  ('SK150418', '神经免疫疾病诊治', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150414', 4, 2, NULL),
  ('SK150419', '神经专科检查', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150420', '神经系统体格检查', '["神经查体"]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150419', 4, 2, NULL),
  ('SK150421', '腰椎穿刺操作', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150419', 4, 2, NULL),
  ('SK150422', '脑电图与肌电图判读', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150419', 4, 2, NULL),
  ('SK150423', '头颅影像判读', '["CT与MRI判读"]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150419', 4, 2, NULL),
  ('SK150424', '神经心理评估', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150419', 4, 2, NULL),
  ('SK150425', '神经重症管理', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150426', '颅内压增高处置', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150425', 4, 2, NULL),
  ('SK150427', '抗栓药物神经科应用', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150425', 4, 2, NULL),
  ('SK150428', '神经康复早期介入', '[]', 'SKILL', NULL, '["JC-16AHVCIIYH","JC-185MB91DZ4"]', 'LLM_GEN', 'SK150425', 4, 2, NULL),
  ('EXP150429', '有卒中中心工作或溶栓经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与静脉溶栓救治五例以上或常驻卒中中心工作半年以上"}', '["JC-16AHVCIIYH"]', 'LLM_GEN', 'SK150409', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150409 脑血管病诊疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150410 卒中超早期识别与溶栓评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150411 卒中二级预防方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150412 脑卒中绿色通道管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150413 头痛头晕鉴别诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150414 神经变性病与癫痫诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150415 癫痫诊断与发作管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150416 帕金森与痴呆诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150417 周围神经病与肌病诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150418 神经免疫疾病诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150419 神经专科检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150420 神经系统体格检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150421 腰椎穿刺操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150422 脑电图与肌电图判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150423 头颅影像判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150424 神经心理评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150425 神经重症管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150426 颅内压增高处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150427 抗栓药物神经科应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150428 神经康复早期介入 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150429 有卒中中心工作或溶栓经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 呼吸内科医师岗（职位码: JC-1489BGXDCX）| 2026-11-29 | 编码区间 SK150430~EXP150449 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150430', '呼吸系统疾病诊疗', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150431', '慢阻肺规范化诊疗', '["COPD管理"]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150430', 4, 2, NULL),
  ('SK150432', '支气管哮喘诊治', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150430', 4, 2, NULL),
  ('SK150433', '肺炎诊治与病原学思维', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150430', 4, 2, NULL),
  ('SK150434', '肺癌诊断与随访', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150430', 4, 2, NULL),
  ('SK150435', '肺结核识别与转诊', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150430', 4, 2, NULL),
  ('SK150436', '间质性肺病诊治', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150430', 4, 2, NULL),
  ('SK150437', '胸腔积液诊治与胸腔穿刺', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150430', 4, 2, NULL),
  ('SK150438', '咯血与气道异物紧急处置', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150430', 4, 2, NULL),
  ('SK150439', '呼吸支持技术', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150440', '呼吸衰竭诊治', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150439', 4, 2, NULL),
  ('SK150441', '机械通气参数调整', '["呼吸机应用"]', 'SKILL', NULL, '["JC-1489BGXDCX","JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150439', 4, 2, NULL),
  ('SK150442', '血气分析判读', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150439', 4, 2, NULL),
  ('SK150443', '肺功能检查判读', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150439', 4, 2, NULL),
  ('SK150444', '雾化与吸入装置指导', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150439', 4, 2, NULL),
  ('SK150445', '抗感染方案制定', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150439', 4, 2, NULL),
  ('SK150446', '睡眠呼吸暂停筛查', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150439', 4, 2, NULL),
  ('SK150447', '呼吸道传染病防控', '[]', 'SKILL', NULL, '["JC-1489BGXDCX","JC-13HRQ3EUE4","JC-2PX1QHAVJD"]', 'MINED', 'SK150439', 4, 2, '[993000009]'),
  ('SK150448', '戒烟干预与患者教育', '[]', 'SKILL', NULL, '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('EXP150449', '有呼吸重症与机械通气管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理有创机械通气患者累计超过一个月"}', '["JC-1489BGXDCX"]', 'LLM_GEN', 'SK150439', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150430 呼吸系统疾病诊疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150431 慢阻肺规范化诊疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150432 支气管哮喘诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150433 肺炎诊治与病原学思维 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150434 肺癌诊断与随访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150435 肺结核识别与转诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150436 间质性肺病诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150437 胸腔积液诊治与胸腔穿刺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150438 咯血与气道异物紧急处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150439 呼吸支持技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150440 呼吸衰竭诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150441 机械通气参数调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150442 血气分析判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150443 肺功能检查判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150444 雾化与吸入装置指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150445 抗感染方案制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150446 睡眠呼吸暂停筛查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150448 戒烟干预与患者教育 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150449 有呼吸重症与机械通气管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 儿科住院医师（职位码: JC-1D5LHTFHW）| 2026-11-29 | 编码区间 SK150450~EXP150469 | 来源清单 [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150450', '儿科常见病诊疗', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150451', '儿科常见病诊断治疗', '["小儿呼吸道消化道疾病"]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150450', 4, 2, NULL),
  ('SK150452', '新生儿黄疸与感染管理', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150450', 4, 2, NULL),
  ('SK150453', '儿童热性惊厥处置', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150450', 4, 2, NULL),
  ('SK150454', '川崎病与出疹性疾病识别', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150450', 4, 2, NULL),
  ('SK150455', '儿童哮喘管理', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150450', 4, 2, NULL),
  ('SK150456', '儿童体格检查技巧', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150450', 4, 2, NULL),
  ('SK150457', '儿童保健与用药', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150458', '儿童用药剂量计算', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'MINED', 'SK150457', 4, 2, '[993000007]'),
  ('SK150459', '疫苗接种计划与咨询', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150457', 4, 2, NULL),
  ('SK150460', '儿童生长发育评估', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150457', 4, 2, NULL),
  ('SK150461', '儿童营养指导', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150457', 4, 2, NULL),
  ('SK150462', '儿童液体疗法', '["补液方案"]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150457', 4, 2, NULL),
  ('SK150463', '儿童雾化治疗操作', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150457', 4, 2, NULL),
  ('SK150464', '儿童血常规与CRP判读', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150457', 4, 2, NULL),
  ('SK150465', '儿科急诊识别', '["小儿急症"]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150450', 4, 2, NULL),
  ('SK150466', '危重新生儿转运', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150450', 4, 2, NULL),
  ('SK150467', '家长沟通与宣教', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150468', '儿童保健门诊随访', '[]', 'SKILL', NULL, '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150457', 4, 2, NULL),
  ('EXP150469', '有儿科病房独立值班经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成儿科病房一线值班一个轮转周期以上"}', '["JC-1D5LHTFHW"]', 'LLM_GEN', 'SK150450', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150450 儿科常见病诊疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150451 儿科常见病诊断治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150452 新生儿黄疸与感染管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150453 儿童热性惊厥处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150454 川崎病与出疹性疾病识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150455 儿童哮喘管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150456 儿童体格检查技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150457 儿童保健与用药 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150459 疫苗接种计划与咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150460 儿童生长发育评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150461 儿童营养指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150462 儿童液体疗法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150463 儿童雾化治疗操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150464 儿童血常规与CRP判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150465 儿科急诊识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150466 危重新生儿转运 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150467 家长沟通与宣教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150468 儿童保健门诊随访 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150469 有儿科病房独立值班经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 肿瘤科医师（职位码: JC-1ACB2Q45YN）| 2026-11-29 | 编码区间 SK150470~EXP150491 | 来源清单 [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 24条(新22+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150470', '肿瘤诊断与分期', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150471', '肿瘤分期与疗效评价', '["RECIST评价"]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150470', 4, 2, NULL),
  ('SK150472', '恶性肿瘤筛查与早诊', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150470', 4, 2, NULL),
  ('SK150473', '肿瘤标志物与影像随访判读', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150470', 4, 2, NULL),
  ('SK150474', '抗肿瘤治疗管理', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150475', '化疗方案制定与执行', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150474', 4, 2, NULL),
  ('SK150476', '靶向治疗应用与管理', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150474', 4, 2, NULL),
  ('SK150477', '免疫治疗不良反应管理', '["irAE管理"]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150474', 4, 2, NULL),
  ('SK150478', '化疗毒副作用防治', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150474', 4, 2, NULL),
  ('SK150479', '骨髓抑制与感染风险处理', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150474', 4, 2, NULL),
  ('SK150480', '抗肿瘤药物处方审核', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'MINED', 'SK150474', 4, 2, '[993000007]'),
  ('SK150481', '癌痛规范化治疗', '["三阶梯止痛"]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150474', 4, 2, NULL),
  ('SK150482', '肿瘤营养支持', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150474', 4, 2, NULL),
  ('SK150483', '放疗配合与评估', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150474', 4, 2, NULL),
  ('SK150484', '肿瘤支持与沟通', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150485', '安宁疗护与症状控制', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150484', 4, 2, NULL),
  ('SK150486', '肿瘤心理支持沟通', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150484', 4, 2, NULL),
  ('SK150487', '肿瘤病情告知策略', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150484', 4, 2, NULL),
  ('SK150488', '肿瘤多学科会诊组织', '["MDT"]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150484', 4, 2, NULL),
  ('SK150489', '中心静脉置管管理', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN","JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150474', 4, 2, NULL),
  ('SK150490', '临床试验患者入组协调', '[]', 'SKILL', NULL, '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150484', 4, 2, NULL),
  ('EXP150491', '有肿瘤内科病房管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理肿瘤化疗患者累计五十人次以上"}', '["JC-1ACB2Q45YN"]', 'LLM_GEN', 'SK150474', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150470 肿瘤诊断与分期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150471 肿瘤分期与疗效评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150472 恶性肿瘤筛查与早诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150473 肿瘤标志物与影像随访判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150474 抗肿瘤治疗管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150475 化疗方案制定与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150476 靶向治疗应用与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150477 免疫治疗不良反应管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150478 化疗毒副作用防治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150479 骨髓抑制与感染风险处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150481 癌痛规范化治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150482 肿瘤营养支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150483 放疗配合与评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150484 肿瘤支持与沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150485 安宁疗护与症状控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150486 肿瘤心理支持沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150487 肿瘤病情告知策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150488 肿瘤多学科会诊组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150489 中心静脉置管管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150490 临床试验患者入组协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150491 有肿瘤内科病房管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 医学影像科医师（职位码: JC-10EO8NZSDL）| 2026-11-29 | 编码区间 SK150492~EXP150513 | 来源清单 [993000006] 医疗质量安全核心制度要点 | 国家卫生健康委 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150492', '影像诊断', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150365', 3, 2, NULL),
  ('SK150493', 'X线平片诊断', '["DR判读"]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL),
  ('SK150494', 'CT诊断', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL),
  ('SK150495', 'MRI诊断', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL),
  ('SK150496', '造影检查与报告', '["增强检查"]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL),
  ('SK150497', '胸部影像诊断', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL),
  ('SK150498', '腹部影像诊断', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL),
  ('SK150499', '神经影像诊断', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL),
  ('SK150500', '骨肌系统影像诊断', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL),
  ('SK150501', '急诊影像判读', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL),
  ('SK150502', '影像随访对比分析', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL),
  ('SK150503', '影像技术与安全', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150365', 3, 2, NULL),
  ('SK150504', '影像报告规范化书写', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150503', 4, 2, NULL),
  ('SK150505', '影像危急值识别与报告', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'MINED', 'SK150503', 4, 2, '[993000006]'),
  ('SK150506', '造影剂不良反应处置', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150503', 4, 2, NULL),
  ('SK150507', '介入放射基础操作', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150503', 4, 2, NULL),
  ('SK150508', '辐射防护与剂量管理', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150503', 4, 2, NULL),
  ('SK150509', '儿科影像检查优化', '["儿童低剂量扫描"]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150503', 4, 2, NULL),
  ('SK150510', '影像设备操作与质量控制', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150503', 4, 2, NULL),
  ('SK150511', 'PACS系统应用', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150503', 4, 2, NULL),
  ('SK150512', '影像临床沟通与申请审核', '[]', 'SKILL', NULL, '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150503', 4, 2, NULL),
  ('EXP150513', '有独立出具影像诊断报告经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"累计独立签发各系统影像诊断报告五百份以上"}', '["JC-10EO8NZSDL"]', 'LLM_GEN', 'SK150492', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150492 影像诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150493 X线平片诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150494 CT诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150495 MRI诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150496 造影检查与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150497 胸部影像诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150498 腹部影像诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150499 神经影像诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150500 骨肌系统影像诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150501 急诊影像判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150502 影像随访对比分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150503 影像技术与安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150504 影像报告规范化书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150506 造影剂不良反应处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150507 介入放射基础操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150508 辐射防护与剂量管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150509 儿科影像检查优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150510 影像设备操作与质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150511 PACS系统应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150512 影像临床沟通与申请审核 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150513 有独立出具影像诊断报告经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 超声医师（职位码: JC-1LGYZX0ZW1）| 2026-11-29 | 编码区间 SK150514~EXP150535 | 来源清单 [993000006] 医疗质量安全核心制度要点 | 国家卫生健康委 | https://www.nhc.gov.cn/wjw/c100221/ [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150514', '超声检查操作', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150365', 3, 2, NULL),
  ('SK150515', '腹部超声检查', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150514', 4, 2, NULL),
  ('SK150516', '心脏超声检查', '["超声心动操作"]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150514', 4, 2, NULL),
  ('SK150517', '浅表器官超声', '["甲状腺乳腺超声"]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150514', 4, 2, NULL),
  ('SK150518', '血管超声检查', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150514', 4, 2, NULL),
  ('SK150519', '妇产超声检查', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150514', 4, 2, NULL),
  ('SK150520', '胎儿超声筛查规范', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150514', 4, 2, NULL),
  ('SK150521', '急诊床旁超声', '["eFAST"]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150514', 4, 2, NULL),
  ('SK150522', '胃肠超声检查', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150514', 4, 2, NULL),
  ('SK150523', '超声诊断与介入', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150365', 3, 2, NULL),
  ('SK150524', '超声引导穿刺活检', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150523', 4, 2, NULL),
  ('SK150525', '介入性超声治疗', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150523', 4, 2, NULL),
  ('SK150526', '造影超声应用', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150523', 4, 2, NULL),
  ('SK150527', '超声报告书写', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150523', 4, 2, NULL),
  ('SK150528', '超声危急值管理', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'MINED', 'SK150523', 4, 2, '[993000006]'),
  ('SK150529', '报告审核与疑难病例讨论', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150523', 4, 2, NULL),
  ('SK150530', '超声设备与质控', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150365', 3, 2, NULL),
  ('SK150531', '超声仪器调节与图像优化', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150530', 4, 2, NULL),
  ('SK150532', '超声质控与阳性率管理', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150530', 4, 2, NULL),
  ('SK150533', '感染防控与探头消毒', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'MINED', 'SK150530', 4, 2, '[993000009]'),
  ('SK150534', '患者检查告知与体位配合指导', '[]', 'SKILL', NULL, '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150514', 4, 2, NULL),
  ('EXP150535', '有独立胜任多部位超声诊断经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成腹部心脏浅表血管三个以上部位超声检查与报告"}', '["JC-1LGYZX0ZW1"]', 'LLM_GEN', 'SK150523', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150514 超声检查操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150515 腹部超声检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150516 心脏超声检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150517 浅表器官超声 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150518 血管超声检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150519 妇产超声检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150520 胎儿超声筛查规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150521 急诊床旁超声 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150522 胃肠超声检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150523 超声诊断与介入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150524 超声引导穿刺活检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150525 介入性超声治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150526 造影超声应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150527 超声报告书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150529 报告审核与疑难病例讨论 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150530 超声设备与质控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150531 超声仪器调节与图像优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150532 超声质控与阳性率管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150534 患者检查告知与体位配合指导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150535 有独立胜任多部位超声诊断经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 病理科医师（职位码: JC-2FHURZFEPU）| 2026-11-29 | 编码区间 SK150536~EXP150557 | 来源清单 [993000006] 医疗质量安全核心制度要点 | 国家卫生健康委 | https://www.nhc.gov.cn/wjw/c100221/ [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150536', '病理诊断', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150365', 3, 2, NULL),
  ('SK150537', '常规组织病理诊断', '["HE判片"]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150538', '细胞病理学诊断', '["脱落细胞TCT"]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150539', '免疫组化判读', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150540', '分子病理检测解读', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150541', '冰冻切片诊断', '["术中冰冻"]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150542', '细针穿刺病理诊断', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150543', '胃镜活检病理诊断', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150544', '淋巴瘤病理诊断', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150545', '肿瘤病理分期与规范报告', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150546', '病理技术与协作', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150365', 3, 2, NULL),
  ('SK150547', '病理取材与固定规范', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150546', 4, 2, NULL),
  ('SK150548', '特殊染色技术应用', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150546', 4, 2, NULL),
  ('SK150549', '病理标本管理', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150546', 4, 2, NULL),
  ('SK150550', '病理档案与蜡块管理', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150546', 4, 2, NULL),
  ('SK150551', '数字病理与远程会诊', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150546', 4, 2, NULL),
  ('SK150552', '病理危急值与质控', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'MINED', 'SK150546', 4, 2, '[993000006]'),
  ('SK150553', '疑难病例病理会诊', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150554', '病理与临床沟通', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150546', 4, 2, NULL),
  ('SK150555', '病理报告审核签发', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL),
  ('SK150556', '病理实验室生物安全', '[]', 'SKILL', NULL, '["JC-2FHURZFEPU"]', 'MINED', 'SK150546', 4, 2, '[993000009]'),
  ('EXP150557', '有独立签发病理诊断报告经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"以主诊医师身份签发常规病理诊断报告一年以上"}', '["JC-2FHURZFEPU"]', 'LLM_GEN', 'SK150536', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150536 病理诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150537 常规组织病理诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150538 细胞病理学诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150539 免疫组化判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150540 分子病理检测解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150541 冰冻切片诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150542 细针穿刺病理诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150543 胃镜活检病理诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150544 淋巴瘤病理诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150545 肿瘤病理分期与规范报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150546 病理技术与协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150547 病理取材与固定规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150548 特殊染色技术应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150549 病理标本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150550 病理档案与蜡块管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150551 数字病理与远程会诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150553 疑难病例病理会诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150554 病理与临床沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150555 病理报告审核签发 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150557 有独立签发病理诊断报告经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 普通外科医师岗（职位码: JC-10ESEQN0B8）| 2026-11-29 | 编码区间 SK150558~EXP150570 | 来源清单 [993000006] 医疗质量安全核心制度要点 | 国家卫生健康委 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 24条(新13+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150558', '普外科核心诊疗技术', '[]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150366', 3, 2, NULL),
  ('SK150559', '普外科常见术式', '[]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150366', 3, 2, NULL),
  ('SK150560', '阑尾切除手术', '["阑尾切除术"]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150559', 4, 2, NULL),
  ('SK150561', '腹股沟疝修补术', '[]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150559', 4, 2, NULL),
  ('SK150562', '胆囊切除手术', '["LC胆囊切除"]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150559', 4, 2, NULL),
  ('SK150563', '甲状腺乳腺手术操作', '[]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150559', 4, 2, NULL),
  ('SK150564', '胃肠肿瘤根治术配合', '[]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150559', 4, 2, NULL),
  ('SK150565', '腹腔镜微创手术技术', '[]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150559', 4, 2, NULL),
  ('SK150566', '外科感染防治', '[]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150558', 4, 2, NULL),
  ('SK150567', '肠内肠外营养支持', '[]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150558', 4, 2, NULL),
  ('SK150568', '快速康复外科理念应用', '["ERAS"]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150558', 4, 2, NULL),
  ('SK150569', '日间手术管理', '[]', 'SKILL', NULL, '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150558', 4, 2, NULL),
  ('EXP150570', '有独立主刀阑尾疝等一二级手术经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主刀完成阑尾切除或疝修补等一二级手术三十例以上"}', '["JC-10ESEQN0B8"]', 'LLM_GEN', 'SK150559', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150558 普外科核心诊疗技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150559 普外科常见术式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150560 阑尾切除手术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150561 腹股沟疝修补术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150562 胆囊切除手术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150563 甲状腺乳腺手术操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150564 胃肠肿瘤根治术配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150565 腹腔镜微创手术技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150566 外科感染防治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150567 肠内肠外营养支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150568 快速康复外科理念应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150569 日间手术管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150570 有独立主刀阑尾疝等一二级手术经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 急诊科正式医师（职位码: JC-13HRQ3EUE4）| 2026-11-29 | 编码区间 SK150571~EXP150591 | 来源清单 [993000008] 病历书写基本规范 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 29条(新21+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150571', '急诊评估与复苏', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150367', 3, 2, NULL),
  ('SK150572', '心肺复苏与高级生命支持', '["CPR电除颤"]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150571', 4, 2, NULL),
  ('SK150573', '休克识别与液体复苏', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150571', 4, 2, NULL),
  ('SK150574', '急诊气道管理', '["气管插管"]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150571', 4, 2, NULL),
  ('SK150575', '环甲膜穿刺与紧急气道', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150571', 4, 2, NULL),
  ('SK150576', '创伤初评与生命支持', '["创伤ABC"]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150571', 4, 2, NULL),
  ('SK150577', '急症专项处置', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150367', 3, 2, NULL),
  ('SK150578', '急性胸痛甄别', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150577', 4, 2, NULL),
  ('SK150579', '急性卒中救治衔接', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150577', 4, 2, NULL),
  ('SK150580', '急性中毒救治', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150577', 4, 2, NULL),
  ('SK150581', '五官科急症处置', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150577', 4, 2, NULL),
  ('SK150582', '犬伤与破伤风预防处置', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150577', 4, 2, NULL),
  ('SK150583', '急诊流程与管理', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150367', 3, 2, NULL),
  ('SK150584', '三无病人与绿色通道管理', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150583', 4, 2, NULL),
  ('SK150585', '急诊病历书写', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'MINED', 'SK150583', 4, 2, '[993000008]'),
  ('SK150586', '急救车与设备管理', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150583', 4, 2, NULL),
  ('SK150587', '危重患者转运', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4","JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150583', 4, 2, NULL),
  ('SK150588', '抢救配合技术', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4","JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150583', 4, 2, NULL),
  ('SK150589', '急诊与ICU交接', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150583', 4, 2, NULL),
  ('SK150590', '群体伤事件应急响应', '[]', 'SKILL', NULL, '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150583', 4, 2, NULL),
  ('EXP150591', '有急诊独立值班与抢救经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"急诊独立值班一年以上并主导抢救三十次以上"}', '["JC-13HRQ3EUE4"]', 'LLM_GEN', 'SK150571', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150571 急诊评估与复苏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150572 心肺复苏与高级生命支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150573 休克识别与液体复苏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150574 急诊气道管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150575 环甲膜穿刺与紧急气道 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150576 创伤初评与生命支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150577 急症专项处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150578 急性胸痛甄别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150579 急性卒中救治衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150580 急性中毒救治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150581 五官科急症处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150582 犬伤与破伤风预防处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150583 急诊流程与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150584 三无病人与绿色通道管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150586 急救车与设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150587 危重患者转运 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150588 抢救配合技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150589 急诊与ICU交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150590 群体伤事件应急响应 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150591 有急诊独立值班与抢救经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 中医科住院医师（职位码: JC-14RJI9YR85）| 2026-11-29 | 编码区间 SK150592~EXP150610 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150592', '中医辨证论治', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150593', '中药方剂加减应用', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150592', 4, 2, NULL),
  ('SK150594', '中医内科杂病诊治', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150592', 4, 2, NULL),
  ('SK150595', '中医妇科与儿科调理', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150592', 4, 2, NULL),
  ('SK150596', '中西医结合诊疗方案', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150592', 4, 2, NULL),
  ('SK150597', '中医体质辨识与调养', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150592', 4, 2, NULL),
  ('SK150598', '中医治未病与健康管理', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150592', 4, 2, NULL),
  ('SK150599', '中医经典理论学习应用', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150592', 4, 2, NULL),
  ('SK150600', '针灸推拿与外治', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150364', 3, 2, NULL),
  ('SK150601', '针刺疗法操作', '["针灸"]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150600', 4, 2, NULL),
  ('SK150602', '推拿按摩手法', '[]', 'SKILL', NULL, '["JC-14RJI9YR85","JC-185MB91DZ4"]', 'LLM_GEN', 'SK150600', 4, 2, NULL),
  ('SK150603', '穴位选取与配伍', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150600', 4, 2, NULL),
  ('SK150604', '针刺意外防范处置', '["晕针处理"]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150600', 4, 2, NULL),
  ('SK150605', '中药外治与贴敷疗法', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150600', 4, 2, NULL),
  ('SK150606', '拔罐刮痧消毒规范', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'MINED', 'SK150600', 4, 2, '[993000009]'),
  ('SK150607', '中医康复评定与治疗', '[]', 'SKILL', NULL, '["JC-14RJI9YR85","JC-185MB91DZ4"]', 'LLM_GEN', 'SK150600', 4, 2, NULL),
  ('SK150608', '中药煎服方法指导', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150592', 4, 2, NULL),
  ('SK150609', '中医病历书写', '[]', 'SKILL', NULL, '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150592', 4, 2, NULL),
  ('EXP150610', '有独立中医门诊或病房经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担中医门诊或中医病房诊疗半年以上"}', '["JC-14RJI9YR85"]', 'LLM_GEN', 'SK150592', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150592 中医辨证论治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150593 中药方剂加减应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150594 中医内科杂病诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150595 中医妇科与儿科调理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150596 中西医结合诊疗方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150597 中医体质辨识与调养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150598 中医治未病与健康管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150599 中医经典理论学习应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150600 针灸推拿与外治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150601 针刺疗法操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150602 推拿按摩手法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150603 穴位选取与配伍 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150604 针刺意外防范处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150605 中药外治与贴敷疗法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150607 中医康复评定与治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150608 中药煎服方法指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150609 中医病历书写 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150610 有独立中医门诊或病房经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 药剂科药师（职位码: JC-14NGC05NYU）| 2026-11-29 | 编码区间 SK150611~EXP150632 | 来源清单 [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ [993000006] 医疗质量安全核心制度要点 | 国家卫生健康委 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150611', '调剂与发药', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150368', 3, 2, NULL),
  ('SK150612', '调剂发药与用药交代', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150611', 4, 2, NULL),
  ('SK150613', '住院医嘱审核', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150611', 4, 2, NULL),
  ('SK150614', '药品拆零与分装规范', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150611', 4, 2, NULL),
  ('SK150615', '中药饮片调剂与复核', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150611', 4, 2, NULL),
  ('SK150616', '静脉用药集中调配', '["静配中心"]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150611', 4, 2, NULL),
  ('SK150617', '药品储存与管理', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150368', 3, 2, NULL),
  ('SK150618', '高警示药品管理', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150617', 4, 2, NULL),
  ('SK150619', '麻醉药品与精神药品管理', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'MINED', 'SK150617', 4, 2, '[993000007]'),
  ('SK150620', '药品储存与效期管理', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150617', 4, 2, NULL),
  ('SK150621', '药品请领与库存盘点', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150617', 4, 2, NULL),
  ('SK150622', '药品冷链管理', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150617', 4, 2, NULL),
  ('SK150623', '库房温湿度与养护记录', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150617', 4, 2, NULL),
  ('SK150624', '病区备用药品检查', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150617', 4, 2, NULL),
  ('SK150625', '药学服务与安全', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150368', 3, 2, NULL),
  ('SK150626', '用药错误与药物不良事件上报', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'MINED', 'SK150625', 4, 2, '[993000006]'),
  ('SK150627', '抗菌药物分级管理执行', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'MINED', 'SK150625', 4, 2, '[993000007]'),
  ('SK150628', '药学信息咨询', '["用药咨询窗口"]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150625', 4, 2, NULL),
  ('SK150629', '药品不良反应收集上报', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150625', 4, 2, NULL),
  ('SK150630', '药学门诊与慢病用药管理', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150625', 4, 2, NULL),
  ('SK150631', '医保用药目录与计价核对', '[]', 'SKILL', NULL, '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150625', 4, 2, NULL),
  ('EXP150632', '有医院药房全流程调剂经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成门诊住院静配三个环节调剂岗位轮转且各满半年"}', '["JC-14NGC05NYU"]', 'LLM_GEN', 'SK150611', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150611 调剂与发药 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150612 调剂发药与用药交代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150613 住院医嘱审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150614 药品拆零与分装规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150615 中药饮片调剂与复核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150616 静脉用药集中调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150617 药品储存与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150618 高警示药品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150620 药品储存与效期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150621 药品请领与库存盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150622 药品冷链管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150623 库房温湿度与养护记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150624 病区备用药品检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150625 药学服务与安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150628 药学信息咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150629 药品不良反应收集上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150630 药学门诊与慢病用药管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150631 医保用药目录与计价核对 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150632 有医院药房全流程调剂经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 药学部临床药师（职位码: JC-15E3THYN9W）| 2026-11-29 | 编码区间 SK150633~EXP150653 | 来源清单 [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 21条(新21+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150633', '临床药学服务', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150368', 3, 2, NULL),
  ('SK150634', '临床查房与用药会诊', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150633', 4, 2, NULL),
  ('SK150635', '个体化给药方案设计', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150633', 4, 2, NULL),
  ('SK150636', '治疗药物监测解读', '["TDM"]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150633', 4, 2, NULL),
  ('SK150637', '抗感染专业会诊', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150633', 4, 2, NULL),
  ('SK150638', '药物重整', '["入出院药物核对"]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150633', 4, 2, NULL),
  ('SK150639', '用药教育与出院指导', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150633', 4, 2, NULL),
  ('SK150640', '老年与肝肾功能患者剂量调整', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150633', 4, 2, NULL),
  ('SK150641', '妊娠哺乳期用药咨询', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150633', 4, 2, NULL),
  ('SK150642', '药物评价与管理', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150368', 3, 2, NULL),
  ('SK150643', '药物不良反应判断与上报', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150642', 4, 2, NULL),
  ('SK150644', '处方点评与专项点评', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'MINED', 'SK150642', 4, 2, '[993000007]'),
  ('SK150645', '药物经济学评价', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150642', 4, 2, NULL),
  ('SK150646', '循证药学与指南评价', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150642', 4, 2, NULL),
  ('SK150647', '新药引进评估', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150642', 4, 2, NULL),
  ('SK150648', '医院药事管理委员会事务', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150642', 4, 2, NULL),
  ('SK150649', '临床药历书写', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150633', 4, 2, NULL),
  ('SK150650', '临床试验用药品管理', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150642', 4, 2, NULL),
  ('SK150651', '药学科研与论文写作', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150642', 4, 2, NULL),
  ('SK150652', '药学带教与进修培训', '[]', 'SKILL', NULL, '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150642', 4, 2, NULL),
  ('EXP150653', '有临床药师专科会诊经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成专科药物会诊五十例以上并有会诊记录"}', '["JC-15E3THYN9W"]', 'LLM_GEN', 'SK150633', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150633 临床药学服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150634 临床查房与用药会诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150635 个体化给药方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150636 治疗药物监测解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150637 抗感染专业会诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150638 药物重整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150639 用药教育与出院指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150640 老年与肝肾功能患者剂量调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150641 妊娠哺乳期用药咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150642 药物评价与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150643 药物不良反应判断与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150645 药物经济学评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150646 循证药学与指南评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150647 新药引进评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150648 医院药事管理委员会事务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150649 临床药历书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150650 临床试验用药品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150651 药学科研与论文写作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150652 药学带教与进修培训 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150653 有临床药师专科会诊经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 康复治疗师（职位码: JC-185MB91DZ4）| 2026-11-29 | 编码区间 SK150654~EXP150673 | 来源清单 | 覆盖: 24条(新20+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150654', '康复评定与记录', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150369', 3, 2, NULL),
  ('SK150655', '康复功能评定', '["ADL评定"]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150654', 4, 2, NULL),
  ('SK150656', '康复治疗记录与目标管理', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150654', 4, 2, NULL),
  ('SK150657', '康复风险评估与安全防护', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150654', 4, 2, NULL),
  ('SK150658', '康复疗效评估与出院指导', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150654', 4, 2, NULL),
  ('SK150659', '康复治疗技术', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150369', 3, 2, NULL),
  ('SK150660', '运动疗法实施', '["PT训练"]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150659', 4, 2, NULL),
  ('SK150661', '作业治疗实施', '["OT训练"]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150659', 4, 2, NULL),
  ('SK150662', '言语吞咽治疗', '["ST训练"]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150659', 4, 2, NULL),
  ('SK150663', '疼痛康复技术', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150659', 4, 2, NULL),
  ('SK150664', '康复器械使用与维护', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150659', 4, 2, NULL),
  ('SK150665', '专科康复方案执行', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150369', 3, 2, NULL),
  ('SK150666', '神经康复方案执行', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150665', 4, 2, NULL),
  ('SK150667', '骨科康复方案执行', '["术后康复训练"]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150665', 4, 2, NULL),
  ('SK150668', '心肺康复训练', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150665', 4, 2, NULL),
  ('SK150669', '儿童康复训练', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150665', 4, 2, NULL),
  ('SK150670', '假肢矫形器适配指导', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150665', 4, 2, NULL),
  ('SK150671', '患者与家属康复宣教', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150659', 4, 2, NULL),
  ('SK150672', '康复团队沟通与转介', '[]', 'SKILL', NULL, '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150654', 4, 2, NULL),
  ('EXP150673', '有神经或骨科康复独立治疗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责神经或骨科康复患者床日治疗累计三个月以上"}', '["JC-185MB91DZ4"]', 'LLM_GEN', 'SK150665', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150654 康复评定与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150655 康复功能评定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150656 康复治疗记录与目标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150657 康复风险评估与安全防护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150658 康复疗效评估与出院指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150659 康复治疗技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150660 运动疗法实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150661 作业治疗实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150662 言语吞咽治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150663 疼痛康复技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150664 康复器械使用与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150665 专科康复方案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150666 神经康复方案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150667 骨科康复方案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150668 心肺康复训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150669 儿童康复训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150670 假肢矫形器适配指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150671 患者与家属康复宣教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150672 康复团队沟通与转介 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150673 有神经或骨科康复独立治疗经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 临床护士（职位码: JC-2PX1QHAVJD）| 2026-11-29 | 编码区间 SK150674~EXP150689 | 来源清单 [993000008] 病历书写基本规范 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000006] 医疗质量安全核心制度要点 | 国家卫生健康委 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 26条(新16+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150674', '基础护理操作', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150369', 3, 2, NULL),
  ('SK150675', '入院评估与护理分级', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150674', 4, 2, NULL),
  ('SK150676', '压疮预防与皮肤护理', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150674', 4, 2, NULL),
  ('SK150677', '跌倒坠床风险评估', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150674', 4, 2, NULL),
  ('SK150678', '鼻饲与胃肠减压护理', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150674', 4, 2, NULL),
  ('SK150679', '导尿护理操作', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150674', 4, 2, NULL),
  ('SK150680', '健康教育与出院指导', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150674', 4, 2, NULL),
  ('SK150681', '专科护理操作', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150369', 3, 2, NULL),
  ('SK150682', '静脉输液与采血技术', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150681', 4, 2, NULL),
  ('SK150683', '皮下肌肉注射技术', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150681', 4, 2, NULL),
  ('SK150684', '静脉治疗并发症处理', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150681', 4, 2, NULL),
  ('SK150685', '输血护理与核对', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD","JC-1T35LALR56"]', 'LLM_GEN', 'SK150681', 4, 2, NULL),
  ('SK150686', '护理安全与文书', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150369', 3, 2, NULL),
  ('SK150687', '患者身份识别与查对制度', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'MINED', 'SK150686', 4, 2, '[993000006]'),
  ('SK150688', '交接班与巡视制度执行', '[]', 'SKILL', NULL, '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150686', 4, 2, NULL),
  ('EXP150689', '有轮转多科室护理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成两个以上科室轮转护理并独立顶岗"}', '["JC-2PX1QHAVJD"]', 'LLM_GEN', 'SK150674', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150674 基础护理操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150675 入院评估与护理分级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150676 压疮预防与皮肤护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150677 跌倒坠床风险评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150678 鼻饲与胃肠减压护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150679 导尿护理操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150680 健康教育与出院指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150681 专科护理操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150682 静脉输液与采血技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150683 皮下肌肉注射技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150684 静脉治疗并发症处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150685 输血护理与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150686 护理安全与文书 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150688 交接班与巡视制度执行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150689 有轮转多科室护理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 手术室护士（职位码: JC-2KHTYMXJU8）| 2026-11-29 | 编码区间 SK150690~EXP150709 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000006] 医疗质量安全核心制度要点 | 国家卫生健康委 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150690', '术中配合', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150366', 3, 2, NULL),
  ('SK150691', '手术物品清点与核对', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'MINED', 'SK150690', 4, 2, '[993000006]'),
  ('SK150692', '器械台整理与无菌技术', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150690', 4, 2, NULL),
  ('SK150693', '手术中器械传递配合', '["器械护士配合"]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150690', 4, 2, NULL),
  ('SK150694', '巡回护士职责执行', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150690', 4, 2, NULL),
  ('SK150695', '手术体位安置', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150690', 4, 2, NULL),
  ('SK150696', '手术标本管理', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150690', 4, 2, NULL),
  ('SK150697', '电外科设备操作', '["电刀使用"]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150690', 4, 2, NULL),
  ('SK150698', '腔镜器械组装与维护', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150690', 4, 2, NULL),
  ('SK150699', '麻醉配合与药品核对', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150690', 4, 2, NULL),
  ('SK150700', '术中出血与输血配合', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150690', 4, 2, NULL),
  ('SK150701', '手术室管理', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150366', 3, 2, NULL),
  ('SK150702', '手术室感染控制', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'MINED', 'SK150701', 4, 2, '[993000009]'),
  ('SK150703', '手术衣物敷料灭菌管理', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150701', 4, 2, NULL),
  ('SK150704', '特殊感染手术处置', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150701', 4, 2, NULL),
  ('SK150705', '手术患者转运交接', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150701', 4, 2, NULL),
  ('SK150706', '精密仪器与耗材管理', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150701', 4, 2, NULL),
  ('SK150707', '手术室应急演练', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150701', 4, 2, NULL),
  ('SK150708', '术前访视与心理安抚', '[]', 'SKILL', NULL, '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150701', 4, 2, NULL),
  ('EXP150709', '有外科多术种洗手护士经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"担任洗手护士配合三个以上术种且各完成二十台以上"}', '["JC-2KHTYMXJU8"]', 'LLM_GEN', 'SK150690', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150690 术中配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150692 器械台整理与无菌技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150693 手术中器械传递配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150694 巡回护士职责执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150695 手术体位安置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150696 手术标本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150697 电外科设备操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150698 腔镜器械组装与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150699 麻醉配合与药品核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150700 术中出血与输血配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150701 手术室管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150703 手术衣物敷料灭菌管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150704 特殊感染手术处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150705 手术患者转运交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150706 精密仪器与耗材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150707 手术室应急演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150708 术前访视与心理安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150709 有外科多术种洗手护士经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 门诊护士长（职位码: JC-1JCUU53J3K）| 2026-11-29 | 编码区间 SK150710~EXP150730 | 来源清单 [993000006] 医疗质量安全核心制度要点 | 国家卫生健康委 | https://www.nhc.gov.cn/wjw/c100221/ [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000010] 医疗机构管理条例 | 国务院 | https://flk.npc.gov.cn/ | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150710', '门诊护理管理', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150369', 3, 2, NULL),
  ('SK150711', '门诊排班与人力调配', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL),
  ('SK150712', '门诊预检分诊管理', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL),
  ('SK150713', '预约与叫号系统管理', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL),
  ('SK150714', '门诊急救物资管理', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL),
  ('SK150715', '门诊耗材与药品管理', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL),
  ('SK150716', '传染病预检与上报管理', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL),
  ('SK150717', '诊室环境与标识管理', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL),
  ('SK150718', '门诊应急事件处置', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL),
  ('SK150719', '候诊患者病情观察', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL),
  ('SK150720', '护理质控与服务', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150369', 3, 2, NULL),
  ('SK150721', '护理质量检查与持续改进', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'MINED', 'SK150720', 4, 2, '[993000006]'),
  ('SK150722', '门诊投诉处理与服务改进', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150720', 4, 2, NULL),
  ('SK150723', '护士培训与绩效考核', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150720', 4, 2, NULL),
  ('SK150724', '护理不良事件管理', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150720', 4, 2, NULL),
  ('SK150725', '优质护理服务推行', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150720', 4, 2, NULL),
  ('SK150726', '门诊院感管理', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'MINED', 'SK150720', 4, 2, '[993000009]'),
  ('SK150727', '护理科研项目与品管圈', '["QCC品管圈"]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150720', 4, 2, NULL),
  ('SK150728', '双向转诊对接', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'MINED', 'SK150710', 4, 2, '[993000010]'),
  ('SK150729', '就诊流程优化与秩序管理', '[]', 'SKILL', NULL, '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL),
  ('EXP150730', '有门诊护理管理或护士长经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"担任护理组长或护士长管理岗位两年以上"}', '["JC-1JCUU53J3K"]', 'LLM_GEN', 'SK150710', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150710 门诊护理管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150711 门诊排班与人力调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150712 门诊预检分诊管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150713 预约与叫号系统管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150714 门诊急救物资管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150715 门诊耗材与药品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150716 传染病预检与上报管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150717 诊室环境与标识管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150718 门诊应急事件处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150719 候诊患者病情观察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150720 护理质控与服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150722 门诊投诉处理与服务改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150723 护士培训与绩效考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150724 护理不良事件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150725 优质护理服务推行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150727 护理科研项目与品管圈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150729 就诊流程优化与秩序管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150730 有门诊护理管理或护士长经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-098 医疗服务 × 职位 输血科技师（职位码: JC-1T35LALR56）| 2026-11-29 | 编码区间 SK150731~EXP150752 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150731', '输血检验技术', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150365', 3, 2, NULL),
  ('SK150732', '血型鉴定与交叉配血', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150731', 4, 2, NULL),
  ('SK150733', '抗筛与不规则抗体检查', '["抗体筛查"]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150731', 4, 2, NULL),
  ('SK150734', '输血前检测与复核', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150731', 4, 2, NULL),
  ('SK150735', '疑难配血处理', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150731', 4, 2, NULL),
  ('SK150736', '新生儿溶血病检测', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150731', 4, 2, NULL),
  ('SK150737', '输血相容性检测质控', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150731', 4, 2, NULL),
  ('SK150738', '临床用血管理', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150365', 3, 2, NULL),
  ('SK150739', '临床用血审批与审核', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150740', '血液成分预订与库存管理', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150741', '血液冷链与储存监控', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150742', '大量用血方案执行', '["大量输血"]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150743', '新鲜冰冻血浆与血小板管理', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150744', '自体输血配合', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150745', '输血不良反应调查', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150746', '输血记录与追溯', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150747', '临床用血评价与通报', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150748', '血站联络与血浆调剂', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150749', '输血信息系统操作', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('SK150750', '输血实验室生物安全', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'MINED', 'SK150731', 4, 2, '[993000009]'),
  ('SK150751', '临床科室用血指导', '[]', 'SKILL', NULL, '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150738', 4, 2, NULL),
  ('EXP150752', '有独立配血与值班经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担输血科夜班配血累计三个月以上"}', '["JC-1T35LALR56"]', 'LLM_GEN', 'SK150731', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150731 输血检验技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150732 血型鉴定与交叉配血 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150733 抗筛与不规则抗体检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150734 输血前检测与复核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150735 疑难配血处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150736 新生儿溶血病检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150737 输血相容性检测质控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150738 临床用血管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150739 临床用血审批与审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150740 血液成分预订与库存管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150741 血液冷链与储存监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150742 大量用血方案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150743 新鲜冰冻血浆与血小板管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150744 自体输血配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150745 输血不良反应调查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150746 输血记录与追溯 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150747 临床用血评价与通报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150748 血站联络与血浆调剂 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150749 输血信息系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150751 临床科室用血指导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150752 有独立配血与值班经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+医疗服务JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-098 医疗服务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480019~EXP480028 | 来源清单 [998300001] | 覆盖: 临床诊疗/医技与检查/外科围手术期/急危重症/药事药学/康复护理 6 域新增 10 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量词条全部带临床场景限定词，无违规通用词
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480019', '有多学科联合诊疗MDT参与经验', '["MDT诊疗经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"常规参与肿瘤或疑难病例MDT讨论满1年并输出诊疗意见"}', '["JC-1ACB2Q45YN","JC-16AHVCIIYH"]', 'MINED', 'SK150364', 3, 2, '[998300001]'),
  ('EXP480020', '有三级查房与病例讨论主持经验', '["三级查房经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立主持三级查房与病例讨论满1年"}', '["JC-14Q7U1XBAM","JC-11Y1F052UO"]', 'MINED', 'SK150364', 3, 2, '[998300001]'),
  ('EXP480021', '有影像设备操作与质控经验', '["影像设备质控经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作1类以上影像设备并参与图像质控满1年"}', '["JC-10EO8NZSDL","JC-1LGYZX0ZW1"]', 'MINED', 'SK150365', 3, 2, '[998300001]'),
  ('EXP480022', '有临床用血评估与输血质控经验', '["输血质控经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成配血发血与临床用血评估满1年"}', '["JC-1T35LALR56"]', 'MINED', 'SK150365', 3, 2, '[998300001]'),
  ('EXP480023', '有术前访视与手术物品清点经验', '["手术室护理配合经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成200台以上手术的术前访视与器械敷料清点零差错"}', '["JC-2KHTYMXJU8"]', 'MINED', 'SK150366', 3, 2, '[998300001]'),
  ('EXP480024', '有急危重症抢救流程执行经验', '["急危重症抢救经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与30例以上急危重症抢救并熟练执行抢救流程"}', '["JC-13HRQ3EUE4","JC-14Q7U1XBAM"]', 'MINED', 'SK150367', 3, 2, '[998300001]'),
  ('EXP480025', '有抗菌药物处方审核与干预经验', '["抗菌药物处方审核经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立审核处方并完成抗菌药物干预记录满1年"}', '["JC-15E3THYN9W","JC-14NGC05NYU"]', 'MINED', 'SK150368', 3, 2, '[998300001]'),
  ('EXP480026', '有静脉用药集中调配管理经验', '["静配中心管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责静脉用药集中调配批次管理满1年且无配制差错"}', '["JC-14NGC05NYU"]', 'MINED', 'SK150368', 3, 2, '[998300001]'),
  ('EXP480027', '有康复评定与治疗方案制定经验', '["康复评定经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成康复评定并制定个体化治疗方案50例以上"}', '["JC-185MB91DZ4"]', 'MINED', 'SK150369', 3, 2, '[998300001]'),
  ('EXP480028', '有护理不良事件上报与改进经验', '["护理不良事件管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导护理不良事件分析改进闭环2轮以上"}', '["JC-2PX1QHAVJD","JC-1JCUU53J3K"]', 'MINED', 'SK150369', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480019 有多学科联合诊疗MDT参与经验 待人工复核
-- [REVIEW] EXP480020 有三级查房与病例讨论主持经验 待人工复核
-- [REVIEW] EXP480021 有影像设备操作与质控经验 待人工复核
-- [REVIEW] EXP480022 有临床用血评估与输血质控经验 待人工复核
-- [REVIEW] EXP480023 有术前访视与手术物品清点经验 待人工复核
-- [REVIEW] EXP480024 有急危重症抢救流程执行经验 待人工复核
-- [REVIEW] EXP480025 有抗菌药物处方审核与干预经验 待人工复核
-- [REVIEW] EXP480026 有静脉用药集中调配管理经验 待人工复核
-- [REVIEW] EXP480027 有康复评定与治疗方案制定经验 待人工复核
-- [REVIEW] EXP480028 有护理不良事件上报与改进经验 待人工复核
