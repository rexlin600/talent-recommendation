-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-111 汽车零部件 技能树 | 2026-11-29 | N4 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK060001~SK090000
-- =============================================================
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK061813 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 行业根+2个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061813', '汽车零部件行业技能域', '[]', 'SKILL', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK061814', '零部件研发域', '[]', 'SKILL', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'LLM_GEN', 'SK061813', 2, 2, NULL),
  ('SK061815', '模具与工艺域', '[]', 'SKILL', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'LLM_GEN', 'SK061813', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK061813 汽车零部件行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061814 零部件研发域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061815 模具与工艺域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 汽车零部件设计（职位码: HB-1E1V8SHC01）| 2026-11-29 | 编码区间 MED061816~MED061845 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新19+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061816', 'DVP试验验证计划', '["设计验证计划"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001,990000021]'),
  ('MED061817', '零部件图纸与公差设计', '["图纸公差设计"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061818', '材料选型与替代评估', '["材料选型"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061819', 'BOM与配置管理', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061820', '零部件DV与PV试验', '["DV与PV试验"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001,990000021]'),
  ('MED061821', '台架耐久试验开发', '["台架耐久"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061822', '环境老化与盐雾试验', '["盐雾试验"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'STANDARD', 'SK061814', 3, 2, '[990000006]'),
  ('SK061823', '振动噪声测试分析', '["NVH测试分析"]', 'SKILL', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061824', '三坐标与形位公差检测', '["三坐标检测"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061825', '零部件开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整开发1个零部件并量产"}', '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'LLM_GEN', 'SK061814', 3, 2, NULL),
  ('SK061837', '零部件结构设计', '["结构设计"]', 'SKILL', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061838', '塑料件卡扣结构设计', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061839', '金属冲压件结构设计', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061840', '橡胶减震件设计', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061841', '轴承与衬套选型', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061842', '紧固件与连接设计', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061843', '装配性评审', '["防错装配评审"]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061844', '零部件成本估算', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061845', '系统原理与接口定义', '["接口定义"]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061825 零部件开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 线束设计（职位码: ZL-7JMUVE5NS）| 2026-11-29 | 编码区间 SK061846~EXP061853 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新8+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061846', '低压线束设计', '[]', 'SKILL', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('SK061847', '高压线束设计', '[]', 'SKILL', NULL, '["ZL-7JMUVE5NS"]', 'STANDARD', 'SK061814', 3, 2, '[990000001]'),
  ('MED061848', '线束三维布置', '[]', 'METHOD', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061849', '熔断与继电器匹配', '[]', 'METHOD', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061850', '屏蔽与抗干扰设计', '[]', 'METHOD', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061851', '线径与电压降计算', '[]', 'METHOD', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061852', '线束工艺与分装', '[]', 'METHOD', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061853', '线束设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个整车线束平台设计"}', '["ZL-7JMUVE5NS"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061853 线束设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 汽车空调工程师（职位码: JC-12FE79119P）| 2026-11-29 | 编码区间 SK061854~EXP061862 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061854', '空调系统匹配设计', '["空调匹配"]', 'SKILL', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061855', '制冷回路设计', '[]', 'METHOD', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061856', '暖风与热交换设计', '["暖风设计"]', 'METHOD', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061857', '鼓风与风道设计', '["风道设计"]', 'METHOD', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('SK061858', '热泵空调系统设计', '["热泵系统"]', 'SKILL', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061859', '空调控制策略对接', '[]', 'METHOD', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061860', '空调性能试验', '[]', 'METHOD', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061861', '除霜除雾法规符合', '[]', 'METHOD', NULL, '["JC-12FE79119P"]', 'STANDARD', 'SK061814', 3, 2, '[990000002]'),
  ('EXP061862', '空调开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个平台空调系统开发"}', '["JC-12FE79119P"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061862 空调开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 副车架工程师（职位码: JC-3OPRRYHV8）| 2026-11-29 | 编码区间 SK061863~EXP061870 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061863', '副车架结构设计', '["副车架设计"]', 'SKILL', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061864', '铝合金副车架工艺', '["铝副车架"]', 'METHOD', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061865', '焊接总成设计', '[]', 'METHOD', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061866', '安装点与孔位设计', '[]', 'METHOD', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061867', '强度与刚度校核', '[]', 'METHOD', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061868', '疲劳台架验证', '[]', 'METHOD', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061869', '悬架衬套匹配', '[]', 'METHOD', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061870', '副车架开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1款副车架开发与量产"}', '["JC-3OPRRYHV8"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061870 副车架开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 减震器工程师（职位码: JC-2C06WOF9Y0）| 2026-11-29 | 编码区间 SK061871~EXP061878 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061871', '减震器阀系设计', '["阀系设计"]', 'SKILL', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061872', '阻尼特性调校', '["阻尼调校"]', 'METHOD', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061873', '示功试验分析', '["示功试验"]', 'METHOD', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061874', '减震器耐久试验', '[]', 'METHOD', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061875', '密封与油液系统', '[]', 'METHOD', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('SK061876', 'CDC电控减震器认知', '["电控减震器"]', 'SKILL', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061877', '悬架匹配调校', '[]', 'METHOD', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061878', '减震器开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个平台减震器开发"}', '["JC-2C06WOF9Y0"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061878 减震器开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 制动工程师（职位码: JC-KYSD81HC0）| 2026-11-29 | 编码区间 SK061879~EXP061887 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061879', '制动系统匹配计算', '["制动计算"]', 'SKILL', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001,990000002]'),
  ('SK061880', '盘式制动器设计', '["盘式制动器"]', 'SKILL', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061881', '制动钳与摩擦片匹配', '["摩擦片匹配"]', 'METHOD', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061882', '制动管路与阀件设计', '["管路阀件"]', 'METHOD', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061883', '驻车制动系统设计', '["驻车设计"]', 'METHOD', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061884', '制动性能法规符合', '["制动法规"]', 'METHOD', NULL, '["JC-KYSD81HC0"]', 'STANDARD', 'SK061814', 3, 2, '[990000002]'),
  ('MED061885', '制动噪音与抖动控制', '["制动噪音控制"]', 'METHOD', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('SK061886', 'EPB与线控制动认知', '["电子驻车认知"]', 'SKILL', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061887', '制动开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1套制动系统开发并达标"}', '["JC-KYSD81HC0"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061887 制动开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 主动悬架工程师（职位码: JC-1P7Z0BYSBG）| 2026-11-29 | 编码区间 SK061888~EXP061895 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061888', '电控悬架系统设计', '["电控悬架"]', 'SKILL', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('SK061889', '空气弹簧系统设计', '["空气弹簧"]', 'SKILL', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061890', '阻尼可调减震器设计', '["可调阻尼"]', 'METHOD', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061891', '控制策略对接', '[]', 'METHOD', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('SK061892', '路面识别与预瞄认知', '["路面预瞄"]', 'SKILL', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061893', '系统标定与匹配', '[]', 'METHOD', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061894', '失效安全模式设计', '["失效安全"]', 'METHOD', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061895', '主动悬架开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个电控悬架项目落地"}', '["JC-1P7Z0BYSBG"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061895 主动悬架开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 座椅主任工程师（职位码: JC-1TWKLQTC8K）| 2026-11-29 | 编码区间 SK061896~EXP061904 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061896', '座椅结构设计', '["座椅结构"]', 'SKILL', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('SK061897', '滑轨与调角器设计', '["滑轨调角器"]', 'SKILL', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061898', '座椅强度与安全试验', '["座椅安全试验"]', 'METHOD', NULL, '["JC-1TWKLQTC8K"]', 'STANDARD', 'SK061814', 3, 2, '[990000002,990000006]'),
  ('MED061899', '头枕与碰撞保护', '["头枕保护"]', 'METHOD', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061900', '舒适性与发泡设计', '["发泡设计"]', 'METHOD', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061901', '面套与缝纫工艺', '["面套工艺"]', 'METHOD', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061902', '座椅电气件集成', '[]', 'METHOD', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061903', '座椅降本与轻量化', '[]', 'METHOD', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061904', '座椅开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"以主任工程师角色交付1个座椅平台"}', '["JC-1TWKLQTC8K"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061904 座椅开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 压缩机产品工程师（职位码: JC-286B5N9OLS）| 2026-11-29 | 编码区间 SK061905~EXP061913 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061905', '电动压缩机设计认知', '["电动压缩机"]', 'SKILL', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061906', '涡旋压缩机结构', '["涡旋结构"]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061907', '压缩机性能试验', '[]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061908', '压缩机NVH控制', '[]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061909', '控制器与逆变器集成', '["逆变器集成"]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061910', '可靠性寿命试验', '[]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061911', '压缩机对标分析', '[]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061912', '产品定义与规格', '["产品规格"]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061913', '压缩机开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1款压缩机产品开发"}', '["JC-286B5N9OLS"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061913 压缩机开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 密封条设计和开发工程师（职位码: JC-O2EA1L7O1）| 2026-11-29 | 编码区间 MED061914~EXP061922 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061914', '密封条断面设计', '[]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061915', '密封性能与压缩负荷', '["压缩负荷"]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('SK061916', '胶料配方认知', '["材料配方"]', 'SKILL', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061917', '挤出与成型工艺', '["挤出工艺"]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061918', '静刚度与密封耐久', '["密封耐久"]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061919', '涂层与植绒工艺', '["植绒工艺"]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061920', '风噪与密封配合', '[]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061921', '整车密封评审', '[]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061922', '密封条开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型密封条系统开发"}', '["JC-O2EA1L7O1"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061922 密封条开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 动力换挡变速箱专家（职位码: JC-1JV7E1PYHB）| 2026-11-29 | 编码区间 SK061923~EXP061931 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061923', '换挡变速箱总体设计', '["变速箱设计"]', 'SKILL', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061924', '齿轮与轴系设计', '["齿轮轴系"]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061925', '同步器与换挡机构', '["同步器设计"]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061926', '电控换挡策略', '["换挡策略"]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061927', '变速箱台架试验', '[]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061928', '效率与发热分析', '[]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061929', '变速箱NVH控制', '[]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061930', '润滑与密封系统', '[]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061931', '变速箱开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1款变速箱开发与量产"}', '["JC-1JV7E1PYHB"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061931 变速箱开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 售后质量工程师（职位码: JC-1LF9FZLI1M）| 2026-11-29 | 编码区间 MED061932~EXP061938 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新7+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061932', '市场故障分析与归零', '["故障归零"]', 'METHOD', NULL, '["JC-1LF9FZLI1M"]', 'MINED', 'SK061814', 3, 2, '[990000001,990000016]'),
  ('MED061933', '现场排查与换件指导', '["换件指导"]', 'METHOD', NULL, '["JC-1LF9FZLI1M"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061934', '索赔与三包处理', '[]', 'METHOD', NULL, '["JC-1LF9FZLI1M"]', 'STANDARD', 'SK061814', 3, 2, '[990000016]'),
  ('MED061935', '批次追溯与召回配合', '["召回配合"]', 'METHOD', NULL, '["JC-1LF9FZLI1M"]', 'STANDARD', 'SK061814', 3, 2, '[990000016]'),
  ('MED061936', '改进措施与效果验证', '["改进验证"]', 'METHOD', NULL, '["JC-1LF9FZLI1M"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061937', '服务技术通报', '["技术通报"]', 'METHOD', NULL, '["JC-1LF9FZLI1M"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061938', '售后质量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"闭环处理100起以上市场质量问题"}', '["JC-1LF9FZLI1M"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061938 售后质量经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 模具工程师（职位码: 51-165YSY5D2T）| 2026-11-29 | 编码区间 SK061826~MED061997 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061826', '模具结构认知', '["模具结构"]', 'SKILL', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('SK061827', '模具钢材与热处理认知', '["模具钢材"]', 'SKILL', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('TOL061828', 'CAD与模具软件应用', '["模具CAD"]', 'TOOL', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061829', '模具验收与试模', '["试模验收"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061830', '模具寿命与保养', '[]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('SK061831', '成型工艺基础', '[]', 'SKILL', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('EXP061836', '模具工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1套以上模具全流程交付"}', '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'LLM_GEN', 'SK061815', 3, 2, NULL),
  ('MED061939', '注塑模结构设计', '["注塑模设计"]', 'METHOD', NULL, '["51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061940', '压铸模结构设计', '["压铸模设计"]', 'METHOD', NULL, '["51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061941', '冲压模结构设计', '["冲压模设计"]', 'METHOD', NULL, '["51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061942', '模流分析', '["模流CAE"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061943', '顶出与冷却系统设计', '["顶出冷却"]', 'METHOD', NULL, '["51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061944', '分型面与抽芯设计', '["分型抽芯"]', 'METHOD', NULL, '["51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061945', '模具报价与成本', '[]', 'METHOD', NULL, '["51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('EXP061946', '模具开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责1套以上模具开发交付"}', '["51-165YSY5D2T"]', 'LLM_GEN', 'SK061815', 3, 2, NULL),
  ('MED061993', '模具水路与油路维护', '["水路维护"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('SK061994', '热流道系统认知', '["热流道"]', 'SKILL', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061995', '模具强度与模板计算', '["模板计算"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061996', '试模问题清单管理', '["试模问题清单"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061997', '镀层与表面强化', '["表面强化"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061836 模具工艺经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061946 模具开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 模具设计（职位码: 51-27457AOLLF）| 2026-11-29 | 编码区间 MED061947~EXP061953 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 21条(新7+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061947', '三维模具设计', '[]', 'METHOD', NULL, '["51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061948', '标准模架选型', '["模架选型"]', 'METHOD', NULL, '["51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061949', '浇注系统设计', '["浇注系统"]', 'METHOD', NULL, '["51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061950', '排气与缩水分析', '["缩水分析"]', 'METHOD', NULL, '["51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061951', '加工工艺性评审', '["加工评审"]', 'METHOD', NULL, '["51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061952', '模具修改与设变', '["设变管理"]', 'METHOD', NULL, '["51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('EXP061953', '模具设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成50套以上模具设计"}', '["51-27457AOLLF"]', 'LLM_GEN', 'SK061815', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061953 模具设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 注塑工程师（职位码: 51-1FFVJRWQX3）| 2026-11-29 | 编码区间 MED061954~SK061998 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061954', '注塑工艺调优', '[]', 'METHOD', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061955', '常见缺陷与对策', '["注塑缺陷对策"]', 'METHOD', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061956', '多材料与双色注塑', '["双色注塑"]', 'METHOD', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061957', '嵌件与包胶工艺', '["嵌件包胶"]', 'METHOD', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061958', '注塑机操作与维护', '[]', 'METHOD', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061959', '产能与换模优化', '["SMED换模"]', 'METHOD', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('EXP061960', '注塑工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"调试投产100套以上模具"}', '["51-1FFVJRWQX3"]', 'LLM_GEN', 'SK061815', 3, 2, NULL),
  ('SK061998', '气体辅助注塑认知', '["气辅注塑"]', 'SKILL', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061960 注塑工艺经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 模具维修技师（职位码: JC-1ESGZT69C5）| 2026-11-29 | 编码区间 MED061832~MED062001 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新14+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061832', '图纸识读与作业指导', '["作业指导"]', 'METHOD', NULL, '["JC-1ESGZT69C5","JC-14STQEBTPI","51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('SK061833', '质量意识与不良识别', '["不良识别"]', 'SKILL', NULL, '["JC-1ESGZT69C5","JC-14STQEBTPI","51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061834', '5S与现场整洁', '["现场整洁"]', 'METHOD', NULL, '["JC-1ESGZT69C5","JC-14STQEBTPI","51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061835', '计件与生产统计', '[]', 'METHOD', NULL, '["JC-1ESGZT69C5","JC-14STQEBTPI","51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061961', '模具故障诊断', '["模具诊断"]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061962', '模具修补与焊接', '["模具焊补"]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061963', '抛光与省模作业', '["省模抛光"]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061964', '顶针与滑块维修', '["顶针滑块维修"]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061965', '模具拆装与保养执行', '[]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061966', '备件与易损件管理', '["易损件管理"]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061967', '上机排障支持', '[]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('EXP061968', '模具维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"处理200次以上模具维修任务"}', '["JC-1ESGZT69C5"]', 'LLM_GEN', 'SK061815', 3, 2, NULL),
  ('MED062000', '模具吊装与安全作业', '["模具吊装"]', 'METHOD', NULL, '["JC-1ESGZT69C5","51-1O9RUITSFK"]', 'STANDARD', 'SK061815', 3, 2, '[990000006]'),
  ('MED062001', '下机清模与防锈', '["清模防锈"]', 'METHOD', NULL, '["JC-1ESGZT69C5","51-1O9RUITSFK","51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]');
COMMIT;
-- [REVIEW] EXP061968 模具维修经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 工夹具设计工程师（职位码: JC-14STQEBTPI）| 2026-11-29 | 编码区间 MED061969~MED061999 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 20条(新9+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061969', '工装夹具方案设计', '["夹具方案"]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061970', '定位与夹紧原理应用', '["定位夹紧"]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061971', '气动与液压夹具', '[]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061972', '焊接工装设计', '[]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061973', '检具与测量支架', '["检具设计"]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061974', '夹具精度与公差分配', '[]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061975', '工装验证与改善', '[]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('EXP061976', '工夹具设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付30套以上工装夹具"}', '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK061815', 3, 2, NULL),
  ('MED061999', '嵌件预装与周转', '["嵌件周转"]', 'METHOD', NULL, '["JC-14STQEBTPI","51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]');
COMMIT;
-- [REVIEW] EXP061976 工夹具设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 冲压工（职位码: 51-1O9RUITSFK）| 2026-11-29 | 编码区间 SK061977~EXP061984 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061977', '冲压设备操作', '["冲床操作"]', 'SKILL', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061978', '模具安装与调整', '["模装调整"]', 'METHOD', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061979', '板料上料与送料', '[]', 'METHOD', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061980', '冲压件自检', '[]', 'METHOD', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061981', '异常停机与报告', '["停机报告"]', 'METHOD', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('SK061982', '安全与防护装置使用', '["冲压安全"]', 'SKILL', NULL, '["51-1O9RUITSFK"]', 'STANDARD', 'SK061815', 3, 2, '[990000006]'),
  ('MED061983', '生产记录与交接班', '["交接班记录"]', 'METHOD', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('EXP061984', '冲压操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作冲压设备2年以上"}', '["51-1O9RUITSFK"]', 'LLM_GEN', 'SK061815', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061984 冲压操作经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 注塑工（职位码: 51-1QQGKVPPS3）| 2026-11-29 | 编码区间 MED061985~EXP061992 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061985', '注塑机开机与调机辅助', '["开机调机"]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061986', '取件与去毛边', '[]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061987', '外观检验与包装', '[]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061988', '色母与配料操作', '["配料操作"]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061989', '设备点检与清洁', '[]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061990', '工艺异常上报', '[]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('MED061991', '模具简单清理', '[]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('EXP061992', '注塑操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立值守注塑机2年以上"}', '["51-1QQGKVPPS3"]', 'LLM_GEN', 'SK061815', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061992 注塑操作经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车零部件JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-111 汽车零部件 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480131~EXP480136 | 来源清单 [998300001] | 覆盖: 零部件研发/模具与工艺 2 域新增 6 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP061836/061946/061953/061960/061968/061976/061984/061992 共8条模具注塑冲压类通用词已列违规清单；零部件产品对象词(座椅/减震器/压缩机等)按依赖行业对象判合规
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480131', '有零部件DV/PV验证与PPAP提交经验', '["DV PV验证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上零部件DV/PV验证并按PPAP提交获批准"}', '["HB-1E1V8SHC01","JC-1LF9FZLI1M"]', 'MINED', 'SK061814', 3, 2, '[998300001]'),
  ('EXP480132', '有注塑模流分析与模具试模经验', '["模流分析试模经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成5套以上注塑模流分析并主导试模合格"}', '["51-1FFVJRWQX3","51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[998300001]'),
  ('EXP480133', '有座椅骨架与舒适性标定经验', '["座椅舒适性标定经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上车型座椅骨架开发与舒适性标定"}', '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[998300001]'),
  ('EXP480134', '有制动系统匹配与ABS联调经验', '["制动系统匹配经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型制动系统匹配与ABS联调验证"}', '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[998300001]'),
  ('EXP480135', '有线束图纸与配电器件选型经验', '["线束选型经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型线束图纸设计与配电器件选型"}', '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[998300001]'),
  ('EXP480136', '有模具寿命管理与备模计划经验', '["模具寿命管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理20套以上模具寿命台账与备模计划满1年"}', '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480131 有零部件DV/PV验证与PPAP提交经验 待人工复核
-- [REVIEW] EXP480132 有注塑模流分析与模具试模经验 待人工复核
-- [REVIEW] EXP480133 有座椅骨架与舒适性标定经验 待人工复核
-- [REVIEW] EXP480134 有制动系统匹配与ABS联调经验 待人工复核
-- [REVIEW] EXP480135 有线束图纸与配电器件选型经验 待人工复核
-- [REVIEW] EXP480136 有模具寿命管理与备模计划经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-111 汽车零部件 技能树 | 2026-11-29 | N4 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK060001~SK090000

-- =============================================================

-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK061813 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 行业根+2个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK061814', '零部件研发域', '[]', 'SKILL', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'LLM_GEN', 'SK061813', 2, 2, NULL),
  ('SK061815', '模具与工艺域', '[]', 'SKILL', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'LLM_GEN', 'SK061813', 2, 2, NULL);


-- [REVIEW] SK061813 汽车零部件行业技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061814 零部件研发域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061815 模具与工艺域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 汽车零部件设计（职位码: HB-1E1V8SHC01）| 2026-11-29 | 编码区间 MED061816~MED061845 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新19+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061816', 'DVP试验验证计划', '["设计验证计划"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001,990000021]'),

  ('MED061817', '零部件图纸与公差设计', '["图纸公差设计"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061818', '材料选型与替代评估', '["材料选型"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061820', '零部件DV与PV试验', '["DV与PV试验"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001,990000021]'),
  ('MED061821', '台架耐久试验开发', '["台架耐久"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('SK061823', '振动噪声测试分析', '["NVH测试分析"]', 'SKILL', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061824', '三坐标与形位公差检测', '["三坐标检测"]', 'METHOD', NULL, '["HB-1E1V8SHC01","ZL-7JMUVE5NS","JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('SK061837', '零部件结构设计', '["结构设计"]', 'SKILL', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061838', '塑料件卡扣结构设计', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061840', '橡胶减震件设计', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061841', '轴承与衬套选型', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061843', '装配性评审', '["防错装配评审"]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061844', '零部件成本估算', '[]', 'METHOD', NULL, '["HB-1E1V8SHC01"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP061825 零部件开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK061846', '低压线束设计', '[]', 'SKILL', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061848', '线束三维布置', '[]', 'METHOD', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061849', '熔断与继电器匹配', '[]', 'METHOD', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061850', '屏蔽与抗干扰设计', '[]', 'METHOD', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061851', '线径与电压降计算', '[]', 'METHOD', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061852', '线束工艺与分装', '[]', 'METHOD', NULL, '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('EXP061853', '线束设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个整车线束平台设计"}', '["ZL-7JMUVE5NS"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);

COMMIT;

-- [REVIEW] EXP061853 线束设计经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 汽车空调工程师（职位码: JC-12FE79119P）| 2026-11-29 | 编码区间 SK061854~EXP061862 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK061854', '空调系统匹配设计', '["空调匹配"]', 'SKILL', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061855', '制冷回路设计', '[]', 'METHOD', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061857', '鼓风与风道设计', '["风道设计"]', 'METHOD', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('SK061858', '热泵空调系统设计', '["热泵系统"]', 'SKILL', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061860', '空调性能试验', '[]', 'METHOD', NULL, '["JC-12FE79119P"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061861', '除霜除雾法规符合', '[]', 'METHOD', NULL, '["JC-12FE79119P"]', 'STANDARD', 'SK061814', 3, 2, '[990000002]'),

  ('EXP061862', '空调开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个平台空调系统开发"}', '["JC-12FE79119P"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);

COMMIT;

-- [REVIEW] EXP061862 空调开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 副车架工程师（职位码: JC-3OPRRYHV8）| 2026-11-29 | 编码区间 SK061863~EXP061870 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK061863', '副车架结构设计', '["副车架设计"]', 'SKILL', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061864', '铝合金副车架工艺', '["铝副车架"]', 'METHOD', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061866', '安装点与孔位设计', '[]', 'METHOD', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061867', '强度与刚度校核', '[]', 'METHOD', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061869', '悬架衬套匹配', '[]', 'METHOD', NULL, '["JC-3OPRRYHV8"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('EXP061870', '副车架开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1款副车架开发与量产"}', '["JC-3OPRRYHV8"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);


-- [REVIEW] EXP061870 副车架开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 减震器工程师（职位码: JC-2C06WOF9Y0）| 2026-11-29 | 编码区间 SK061871~EXP061878 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK061871', '减震器阀系设计', '["阀系设计"]', 'SKILL', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061872', '阻尼特性调校', '["阻尼调校"]', 'METHOD', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061873', '示功试验分析', '["示功试验"]', 'METHOD', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061874', '减震器耐久试验', '[]', 'METHOD', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061875', '密封与油液系统', '[]', 'METHOD', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('SK061876', 'CDC电控减震器认知', '["电控减震器"]', 'SKILL', NULL, '["JC-2C06WOF9Y0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('EXP061878', '减震器开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个平台减震器开发"}', '["JC-2C06WOF9Y0"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;


-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 制动工程师（职位码: JC-KYSD81HC0）| 2026-11-29 | 编码区间 SK061879~EXP061887 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK061880', '盘式制动器设计', '["盘式制动器"]', 'SKILL', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061881', '制动钳与摩擦片匹配', '["摩擦片匹配"]', 'METHOD', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061882', '制动管路与阀件设计', '["管路阀件"]', 'METHOD', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061883', '驻车制动系统设计', '["驻车设计"]', 'METHOD', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061884', '制动性能法规符合', '["制动法规"]', 'METHOD', NULL, '["JC-KYSD81HC0"]', 'STANDARD', 'SK061814', 3, 2, '[990000002]'),

  ('MED061885', '制动噪音与抖动控制', '["制动噪音控制"]', 'METHOD', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('SK061886', 'EPB与线控制动认知', '["电子驻车认知"]', 'SKILL', NULL, '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('EXP061887', '制动开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1套制动系统开发并达标"}', '["JC-KYSD81HC0"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;


-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 主动悬架工程师（职位码: JC-1P7Z0BYSBG）| 2026-11-29 | 编码区间 SK061888~EXP061895 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK061889', '空气弹簧系统设计', '["空气弹簧"]', 'SKILL', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061890', '阻尼可调减震器设计', '["可调阻尼"]', 'METHOD', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('SK061892', '路面识别与预瞄认知', '["路面预瞄"]', 'SKILL', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061893', '系统标定与匹配', '[]', 'METHOD', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061894', '失效安全模式设计', '["失效安全"]', 'METHOD', NULL, '["JC-1P7Z0BYSBG"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('EXP061895', '主动悬架开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个电控悬架项目落地"}', '["JC-1P7Z0BYSBG"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);

COMMIT;

-- [REVIEW] EXP061895 主动悬架开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 座椅主任工程师（职位码: JC-1TWKLQTC8K）| 2026-11-29 | 编码区间 SK061896~EXP061904 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK061896', '座椅结构设计', '["座椅结构"]', 'SKILL', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061898', '座椅强度与安全试验', '["座椅安全试验"]', 'METHOD', NULL, '["JC-1TWKLQTC8K"]', 'STANDARD', 'SK061814', 3, 2, '[990000002,990000006]'),
  ('MED061899', '头枕与碰撞保护', '["头枕保护"]', 'METHOD', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061901', '面套与缝纫工艺', '["面套工艺"]', 'METHOD', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061902', '座椅电气件集成', '[]', 'METHOD', NULL, '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('EXP061904', '座椅开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"以主任工程师角色交付1个座椅平台"}', '["JC-1TWKLQTC8K"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;

-- [REVIEW] EXP061904 座椅开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 压缩机产品工程师（职位码: JC-286B5N9OLS）| 2026-11-29 | 编码区间 SK061905~EXP061913 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK061905', '电动压缩机设计认知', '["电动压缩机"]', 'SKILL', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061907', '压缩机性能试验', '[]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061908', '压缩机NVH控制', '[]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061910', '可靠性寿命试验', '[]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061911', '压缩机对标分析', '[]', 'METHOD', NULL, '["JC-286B5N9OLS"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('EXP061913', '压缩机开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1款压缩机产品开发"}', '["JC-286B5N9OLS"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;


-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 密封条设计和开发工程师（职位码: JC-O2EA1L7O1）| 2026-11-29 | 编码区间 MED061914~EXP061922 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061914', '密封条断面设计', '[]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061915', '密封性能与压缩负荷', '["压缩负荷"]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('SK061916', '胶料配方认知', '["材料配方"]', 'SKILL', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061917', '挤出与成型工艺', '["挤出工艺"]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('MED061919', '涂层与植绒工艺', '["植绒工艺"]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061920', '风噪与密封配合', '[]', 'METHOD', NULL, '["JC-O2EA1L7O1"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),


  ('EXP061922', '密封条开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型密封条系统开发"}', '["JC-O2EA1L7O1"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;


-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 动力换挡变速箱专家（职位码: JC-1JV7E1PYHB）| 2026-11-29 | 编码区间 SK061923~EXP061931 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED061924', '齿轮与轴系设计', '["齿轮轴系"]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061925', '同步器与换挡机构', '["同步器设计"]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061926', '电控换挡策略', '["换挡策略"]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061927', '变速箱台架试验', '[]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061928', '效率与发热分析', '[]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061929', '变速箱NVH控制', '[]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('MED061930', '润滑与密封系统', '[]', 'METHOD', NULL, '["JC-1JV7E1PYHB"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('EXP061931', '变速箱开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1款变速箱开发与量产"}', '["JC-1JV7E1PYHB"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);
COMMIT;


-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 售后质量工程师（职位码: JC-1LF9FZLI1M）| 2026-11-29 | 编码区间 MED061932~EXP061938 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新7+复用15) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED061933', '现场排查与换件指导', '["换件指导"]', 'METHOD', NULL, '["JC-1LF9FZLI1M"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061934', '索赔与三包处理', '[]', 'METHOD', NULL, '["JC-1LF9FZLI1M"]', 'STANDARD', 'SK061814', 3, 2, '[990000016]'),


  ('MED061936', '改进措施与效果验证', '["改进验证"]', 'METHOD', NULL, '["JC-1LF9FZLI1M"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),
  ('MED061937', '服务技术通报', '["技术通报"]', 'METHOD', NULL, '["JC-1LF9FZLI1M"]', 'MINED', 'SK061814', 3, 2, '[990000001]'),

  ('EXP061938', '售后质量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"闭环处理100起以上市场质量问题"}', '["JC-1LF9FZLI1M"]', 'LLM_GEN', 'SK061814', 3, 2, NULL);

COMMIT;

-- [REVIEW] EXP061938 售后质量经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 模具工程师（职位码: 51-165YSY5D2T）| 2026-11-29 | 编码区间 SK061826~MED061997 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK061826', '模具结构认知', '["模具结构"]', 'SKILL', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('SK061827', '模具钢材与热处理认知', '["模具钢材"]', 'SKILL', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061829', '模具验收与试模', '["试模验收"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061830', '模具寿命与保养', '[]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061939', '注塑模结构设计', '["注塑模设计"]', 'METHOD', NULL, '["51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061940', '压铸模结构设计', '["压铸模设计"]', 'METHOD', NULL, '["51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061942', '模流分析', '["模流CAE"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061943', '顶出与冷却系统设计', '["顶出冷却"]', 'METHOD', NULL, '["51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061945', '模具报价与成本', '[]', 'METHOD', NULL, '["51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),

  ('MED061993', '模具水路与油路维护', '["水路维护"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),

  ('SK061994', '热流道系统认知', '["热流道"]', 'SKILL', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),

  ('MED061995', '模具强度与模板计算', '["模板计算"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),

  ('MED061996', '试模问题清单管理', '["试模问题清单"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),

  ('MED061997', '镀层与表面强化', '["表面强化"]', 'METHOD', NULL, '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP061836 模具工艺经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061946 模具开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061947', '三维模具设计', '[]', 'METHOD', NULL, '["51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061949', '浇注系统设计', '["浇注系统"]', 'METHOD', NULL, '["51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061950', '排气与缩水分析', '["缩水分析"]', 'METHOD', NULL, '["51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061952', '模具修改与设变', '["设变管理"]', 'METHOD', NULL, '["51-27457AOLLF"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
COMMIT;

-- [REVIEW] EXP061953 模具设计经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 注塑工程师（职位码: 51-1FFVJRWQX3）| 2026-11-29 | 编码区间 MED061954~SK061998 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061954', '注塑工艺调优', '[]', 'METHOD', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061956', '多材料与双色注塑', '["双色注塑"]', 'METHOD', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061957', '嵌件与包胶工艺', '["嵌件包胶"]', 'METHOD', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061959', '产能与换模优化', '["SMED换模"]', 'METHOD', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('SK061998', '气体辅助注塑认知', '["气辅注塑"]', 'SKILL', NULL, '["51-1FFVJRWQX3"]', 'MINED', 'SK061815', 3, 2, '[990000001]');


-- [REVIEW] EXP061960 注塑工艺经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-111 汽车零部件 × 职位 模具维修技师（职位码: JC-1ESGZT69C5）| 2026-11-29 | 编码区间 MED061832~MED062001 | 来源清单 [990000001] 汽车零部件行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新14+复用9) | 缺口: 见树内标注


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061832', '图纸识读与作业指导', '["作业指导"]', 'METHOD', NULL, '["JC-1ESGZT69C5","JC-14STQEBTPI","51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('SK061833', '质量意识与不良识别', '["不良识别"]', 'SKILL', NULL, '["JC-1ESGZT69C5","JC-14STQEBTPI","51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061834', '5S与现场整洁', '["现场整洁"]', 'METHOD', NULL, '["JC-1ESGZT69C5","JC-14STQEBTPI","51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061835', '计件与生产统计', '[]', 'METHOD', NULL, '["JC-1ESGZT69C5","JC-14STQEBTPI","51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),

  ('MED061961', '模具故障诊断', '["模具诊断"]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061962', '模具修补与焊接', '["模具焊补"]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),


  ('MED061964', '顶针与滑块维修', '["顶针滑块维修"]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061965', '模具拆装与保养执行', '[]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061967', '上机排障支持', '[]', 'METHOD', NULL, '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED062000', '模具吊装与安全作业', '["模具吊装"]', 'METHOD', NULL, '["JC-1ESGZT69C5","51-1O9RUITSFK"]', 'STANDARD', 'SK061815', 3, 2, '[990000006]'),


COMMIT;
-- [REVIEW] EXP061968 模具维修经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061969', '工装夹具方案设计', '["夹具方案"]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061971', '气动与液压夹具', '[]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061972', '焊接工装设计', '[]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


  ('MED061974', '夹具精度与公差分配', '[]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),
  ('MED061975', '工装验证与改善', '[]', 'METHOD', NULL, '["JC-14STQEBTPI"]', 'MINED', 'SK061815', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP061976 工夹具设计经验 | LLM_GEN 待人工补充来源


START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK061977', '冲压设备操作', '["冲床操作"]', 'SKILL', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061978', '模具安装与调整', '["模装调整"]', 'METHOD', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061979', '板料上料与送料', '[]', 'METHOD', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061980', '冲压件自检', '[]', 'METHOD', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061981', '异常停机与报告', '["停机报告"]', 'METHOD', NULL, '["51-1O9RUITSFK"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
  ('SK061982', '安全与防护装置使用', '["冲压安全"]', 'SKILL', NULL, '["51-1O9RUITSFK"]', 'STANDARD', 'SK061815', 3, 2, '[990000006]'),


COMMIT;
-- [REVIEW] EXP061984 冲压操作经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('MED061985', '注塑机开机与调机辅助', '["开机调机"]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061986', '取件与去毛边', '[]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061987', '外观检验与包装', '[]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061988', '色母与配料操作', '["配料操作"]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061989', '设备点检与清洁', '[]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061990', '工艺异常上报', '[]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),

  ('MED061991', '模具简单清理', '[]', 'METHOD', NULL, '["51-1QQGKVPPS3"]', 'MINED', 'SK061815', 3, 2, '[990000006]'),
COMMIT;


-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车零部件JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-111 汽车零部件 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480131~EXP480136 | 来源清单 [998300001] | 覆盖: 零部件研发/模具与工艺 2 域新增 6 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP061836/061946/061953/061960/061968/061976/061984/061992 共8条模具注塑冲压类通用词已列违规清单；零部件产品对象词(座椅/减震器/压缩机等)按依赖行业对象判合规


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('EXP480131', '有零部件DV/PV验证与PPAP提交经验', '["DV PV验证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上零部件DV/PV验证并按PPAP提交获批准"}', '["HB-1E1V8SHC01","JC-1LF9FZLI1M"]', 'MINED', 'SK061814', 3, 2, '[998300001]'),
  ('EXP480132', '有注塑模流分析与模具试模经验', '["模流分析试模经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成5套以上注塑模流分析并主导试模合格"}', '["51-1FFVJRWQX3","51-165YSY5D2T"]', 'MINED', 'SK061815', 3, 2, '[998300001]'),

  ('EXP480133', '有座椅骨架与舒适性标定经验', '["座椅舒适性标定经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上车型座椅骨架开发与舒适性标定"}', '["JC-1TWKLQTC8K"]', 'MINED', 'SK061814', 3, 2, '[998300001]'),

  ('EXP480134', '有制动系统匹配与ABS联调经验', '["制动系统匹配经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型制动系统匹配与ABS联调验证"}', '["JC-KYSD81HC0"]', 'MINED', 'SK061814', 3, 2, '[998300001]'),

  ('EXP480135', '有线束图纸与配电器件选型经验', '["线束选型经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型线束图纸设计与配电器件选型"}', '["ZL-7JMUVE5NS"]', 'MINED', 'SK061814', 3, 2, '[998300001]'),

  ('EXP480136', '有模具寿命管理与备模计划经验', '["模具寿命管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理20套以上模具寿命台账与备模计划满1年"}', '["JC-1ESGZT69C5"]', 'MINED', 'SK061815', 3, 2, '[998300001]');

COMMIT;

-- [REVIEW] EXP480131 有零部件DV/PV验证与PPAP提交经验 待人工复核

-- [REVIEW] EXP480132 有注塑模流分析与模具试模经验 待人工复核


-- [REVIEW] EXP480134 有制动系统匹配与ABS联调经验 待人工复核
-- [REVIEW] EXP480135 有线束图纸与配电器件选型经验 待人工复核



START TRANSACTION;
INSERT INTO kb_skill
VALUES
  ('EXP061836', '模具工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1套以上模具全流程交付"}', '["51-165YSY5D2T","51-27457AOLLF","51-1FFVJRWQX3"]', 'LLM_GEN', 'SK061815', 3, 2, NULL),
  ('EXP061953', '模具设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成50套以上模具设计"}', '["51-27457AOLLF"]', 'LLM_GEN', 'SK061815', 3, 2, NULL),
  ('EXP061960', '注塑工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"调试投产100套以上模具"}', '["51-1FFVJRWQX3"]', 'LLM_GEN', 'SK061815', 3, 2, NULL),
  ('EXP061976', '工夹具设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付30套以上工装夹具"}', '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK061815', 3, 2, NULL),
  ('EXP061984', '冲压操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作冲压设备2年以上"}', '["51-1O9RUITSFK"]', 'LLM_GEN', 'SK061815', 3, 2, NULL),
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 8 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
