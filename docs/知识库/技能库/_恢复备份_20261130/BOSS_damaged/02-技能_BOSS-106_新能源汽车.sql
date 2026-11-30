-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-106 新能源汽车 技能树 | 2026-11-29 | N4 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK060001~SK090000
-- =============================================================
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK060209 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060209', '新能源汽车行业技能域', '[]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK060210', '动力电池域', '[]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'LLM_GEN', 'SK060209', 2, 2, NULL),
  ('SK060211', '电驱电控域', '[]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'LLM_GEN', 'SK060209', 2, 2, NULL),
  ('SK060212', '整车集成与测评域', '[]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'LLM_GEN', 'SK060209', 2, 2, NULL),
  ('SK060213', '充电与能源服务域', '[]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'LLM_GEN', 'SK060209', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK060209 新能源汽车行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060210 动力电池域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060211 电驱电控域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060212 整车集成与测评域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060213 充电与能源服务域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 新能源电池工程师（职位码: 51-PFD924TVC）| 2026-11-29 | 编码区间 SK060214~SK060269 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新21+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060214', '电化学基础', '["电化学原理"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001,990000006]'),
  ('SK060215', '动力电池系统设计', '["电池系统设计"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060216', '电芯选型与成组设计', '["成组设计"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060217', 'CTP成组技术', '["无模组技术"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001,990000008]'),
  ('SK060218', '电池热管理设计', '["电池热管理"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060219', '电池热失控防护', '["热失控防护"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'STANDARD', 'SK060210', 3, 2, '[990000008]'),
  ('SK060220', 'BMS电池管理系统', '["BMS"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060221', 'SOC与SOH估算算法', '["SOC估算","SOH估算"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060222', '电池安全测试', '["电池安全试验"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'STANDARD', 'SK060210', 3, 2, '[990000008]'),
  ('SK060223', '动力电池国家标准应用', '["电池国标应用"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'STANDARD', 'SK060210', 3, 2, '[990000008,990000007]'),
  ('SK060225', '电池包结构强度设计', '["电池包强度"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('EXP060226', '电池Pack开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整负责过1个电池包平台的开发或集成"}', '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'LLM_GEN', 'SK060210', 3, 2, NULL),
  ('MED060261', '电芯特性测试', '["电芯测试"]', 'METHOD', NULL, '["51-PFD924TVC"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060262', '电池一致性评价', '[]', 'METHOD', NULL, '["51-PFD924TVC"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060263', '充放电曲线分析', '["充放电测试"]', 'METHOD', NULL, '["51-PFD924TVC"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060264', '电池失效分析', '["电芯失效分析"]', 'METHOD', NULL, '["51-PFD924TVC","JC-197GM677G7"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060265', '电池性能验证', '[]', 'METHOD', NULL, '["51-PFD924TVC"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060266', '电池成本分析', '[]', 'METHOD', NULL, '["51-PFD924TVC","JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060267', '电芯供应商管理', '[]', 'METHOD', NULL, '["51-PFD924TVC","JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060268', '电芯制造工艺认知', '["卷绕与叠片工艺"]', 'SKILL', NULL, '["51-PFD924TVC"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060269', '电池回收利用认知', '["电池回收"]', 'SKILL', NULL, '["51-PFD924TVC","HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060226 电池Pack开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 动力电池系统工程师（职位码: JC-11OUEV063X）| 2026-11-29 | 编码区间 MED060224~MED060277 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060224', '电池系统需求分解', '[]', 'METHOD', NULL, '["JC-11OUEV063X","JC-10HVMJPY5U","JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060270', '电池系统方案设计', '[]', 'SKILL', NULL, '["JC-11OUEV063X"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060271', '高压系统安全设计', '["高压安全设计"]', 'SKILL', NULL, '["JC-11OUEV063X","JC-116XM08I5F"]', 'STANDARD', 'SK060210', 3, 2, '[990000007]'),
  ('SK060272', '电池包密封防护设计', '["IP防护设计"]', 'SKILL', NULL, '["JC-11OUEV063X","JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060273', '电池系统DVP计划', '["试验验证计划"]', 'METHOD', NULL, '["JC-11OUEV063X","JC-197GM677G7"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060274', 'BMS策略开发', '["电池管理策略"]', 'SKILL', NULL, '["JC-11OUEV063X"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060275', '绝缘配合设计', '["电气间隙设计"]', 'METHOD', NULL, '["JC-11OUEV063X","JC-116XM08I5F"]', 'STANDARD', 'SK060210', 3, 2, '[990000007]'),
  ('SK060276', '电池包碰撞安全设计', '["底部球击防护"]', 'SKILL', NULL, '["JC-11OUEV063X","JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060277', '电池系统对标分析', '[]', 'METHOD', NULL, '["JC-11OUEV063X"]', 'MINED', 'SK060210', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池Pack系统集成经理（职位码: JC-10HVMJPY5U）| 2026-11-29 | 编码区间 MED060278~SK060284 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060278', 'Pack集成方案管理', '["Pack集成"]', 'METHOD', NULL, '["JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060279', '电池包接口管理', '["尺寸接口管理"]', 'METHOD', NULL, '["JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060280', 'Pack项目管理', '[]', 'METHOD', NULL, '["JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060281', '电池包轻量化设计', '[]', 'METHOD', NULL, '["JC-10HVMJPY5U","JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060282', '模组与Pack工艺接口', '["模组工艺"]', 'METHOD', NULL, '["JC-10HVMJPY5U","JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060283', '电池包试制验证管理', '[]', 'METHOD', NULL, '["JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060284', 'CTC底盘一体化技术', '["电池底盘一体化"]', 'SKILL', NULL, '["JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池测试高级工程师（职位码: JC-197GM677G7）| 2026-11-29 | 编码区间 SK060285~EXP060292 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060285', '电池测试标准解读', '["电池国标测试"]', 'SKILL', NULL, '["JC-197GM677G7"]', 'STANDARD', 'SK060210', 3, 2, '[990000008]'),
  ('SK060286', '滥用测试执行', '["针刺挤压测试"]', 'SKILL', NULL, '["JC-197GM677G7"]', 'STANDARD', 'SK060210', 3, 2, '[990000008]'),
  ('SK060287', '热扩散测试', '["热扩散试验"]', 'SKILL', NULL, '["JC-197GM677G7"]', 'STANDARD', 'SK060210', 3, 2, '[990000008]'),
  ('SK060288', '循环寿命测试', '["老化寿命测试"]', 'SKILL', NULL, '["JC-197GM677G7","JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('TOL060289', '充放电测试柜应用', '["充放电机"]', 'TOOL', NULL, '["JC-197GM677G7","JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060290', '测试实验室管理', '[]', 'METHOD', NULL, '["JC-197GM677G7"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060291', '测试数据分析建模', '[]', 'METHOD', NULL, '["JC-197GM677G7"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('EXP060292', '电性能测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过电池国标全项测试或等效认证测试"}', '["JC-197GM677G7"]', 'LLM_GEN', 'SK060210', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060292 电性能测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池系统测试工程师（职位码: JC-1G3NQL8NAW）| 2026-11-29 | 编码区间 SK060293~EXP060299 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060293', 'BMS功能测试', '["BMS测试"]', 'SKILL', NULL, '["JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060294', 'CAN通信测试', '["通信协议测试"]', 'SKILL', NULL, '["JC-1G3NQL8NAW","JC-15KKCR1DEV"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060295', 'HIL硬件在环测试', '["HIL测试"]', 'SKILL', NULL, '["JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060296', 'UDS诊断测试', '["诊断测试"]', 'METHOD', NULL, '["JC-1G3NQL8NAW","JC-15KKCR1DEV"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060297', '功能安全测试基础', '["ASIL测试"]', 'SKILL', NULL, '["JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060298', '上车验证测试', '["整车上车测试"]', 'METHOD', NULL, '["JC-1G3NQL8NAW","JC-1EZSLP6G2X"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('EXP060299', '电池系统测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成1个电池系统的DV测试并发布报告"}', '["JC-1G3NQL8NAW"]', 'LLM_GEN', 'SK060210', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060299 电池系统测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池结构专业设计师（职位码: JC-13HPVKQQEA）| 2026-11-29 | 编码区间 SK060300~MED060307 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新8+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060300', '电池包结构设计', '["Pack结构设计"]', 'SKILL', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060301', '模组结构设计', '[]', 'SKILL', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060302', '结构强度校核', '["结构校核"]', 'METHOD', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060303', '底部防护结构设计', '["防撞梁设计"]', 'SKILL', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060304', '密封防水结构设计', '["防水结构"]', 'SKILL', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060305', '安装点与固定设计', '["安装点设计"]', 'METHOD', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060306', '振动疲劳结构优化', '[]', 'METHOD', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060307', '电池结构仿真验证', '["结构CAE"]', 'METHOD', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池热管理主管工程师（职位码: JC-10LA91E8HA）| 2026-11-29 | 编码区间 SK060308~SK060524 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060308', '热管理方案设计', '["热设计方案"]', 'SKILL', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060309', '液冷回路设计', '["液冷板设计"]', 'SKILL', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060310', '热仿真分析', '["热CAE"]', 'METHOD', NULL, '["JC-10LA91E8HA","JC-MZEEUEN1S"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060311', '低温加热策略', '["电池加热策略"]', 'METHOD', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060312', '热泵系统集成认知', '["热泵空调"]', 'SKILL', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060313', '热管理台架试验', '[]', 'METHOD', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060314', '高温充电保护策略', '[]', 'METHOD', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('EXP060315', '电池热管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过1个平台电池热管理方案落地"}', '["JC-10LA91E8HA"]', 'LLM_GEN', 'SK060210', 3, 2, NULL),
  ('MED060523', '电池热管理对标分析', '[]', 'METHOD', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060524', '直冷直热技术认知', '["直冷技术"]', 'SKILL', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060315 电池热管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池电气工程师（职位码: JC-116XM08I5F）| 2026-11-29 | 编码区间 MED060316~MED060323 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060316', '高低压电气原理设计', '["电气原理设计"]', 'METHOD', NULL, '["JC-116XM08I5F"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060317', '线束与连接器选型', '["连接器选型"]', 'METHOD', NULL, '["JC-116XM08I5F"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060318', '高压继电器与熔断器选型', '["继电器选型"]', 'METHOD', NULL, '["JC-116XM08I5F"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060319', '绝缘电阻检测', '["绝缘测试"]', 'METHOD', NULL, '["JC-116XM08I5F","JC-1EZSLP6G2X"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060320', '电池包EMC设计', '["电池EMC"]', 'METHOD', NULL, '["JC-116XM08I5F"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060321', '采样电路认知', '["BMS硬件电路"]', 'SKILL', NULL, '["JC-116XM08I5F"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060322', '高压互锁设计', '["HVIL设计"]', 'SKILL', NULL, '["JC-116XM08I5F"]', 'STANDARD', 'SK060210', 3, 2, '[990000007]'),
  ('MED060323', '电气安规测试', '["安规试验"]', 'METHOD', NULL, '["JC-116XM08I5F"]', 'STANDARD', 'SK060210', 3, 2, '[990000007]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池工程师（职位码: HB-1PKN3WN7MH）| 2026-11-29 | 编码区间 SK060324~MED060526 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060324', '电芯材料体系认知', '["三元与铁锂体系"]', 'SKILL', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060325', '电池健康状态诊断', '["SOH诊断"]', 'METHOD', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060326', '电池梯次利用', '["梯次利用"]', 'SKILL', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060327', '电池储运安全规范', '["电池运输规范"]', 'SKILL', NULL, '["HB-1PKN3WN7MH"]', 'STANDARD', 'SK060210', 3, 2, '[990000006]'),
  ('MED060328', '电池选型与供应商评估', '[]', 'METHOD', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060329', '电芯规格书解读', '[]', 'METHOD', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060330', '电池制造工艺认知', '["电池产线工艺"]', 'SKILL', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060331', '电池技术趋势跟踪', '["固态电池趋势"]', 'METHOD', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060525', '电池产线质量认知', '["产线质量"]', 'SKILL', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060526', '电芯安全存放管理', '["电芯存放规范"]', 'METHOD', NULL, '["HB-1PKN3WN7MH"]', 'STANDARD', 'SK060210', 3, 2, '[990000006]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池产品工程师（职位码: JC-11PMJWBF41）| 2026-11-29 | 编码区间 MED060332~MED060338 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060332', '电池产品需求定义', '["产品需求定义"]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060333', '电池规格书编制', '[]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060334', '产品测试验证跟踪', '[]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060335', '产品问题闭环管理', '[]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060336', '电池产品成本测算', '["每瓦时成本测算"]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060337', '竞品电池分析', '[]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060338', '客户需求对接', '[]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 新能源电机工程师（职位码: 51-2OIU34592V）| 2026-11-29 | 编码区间 SK060227~SK060528 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新21+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060227', '电机原理与结构', '["电机结构"]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001,990000006]'),
  ('SK060228', '电机电磁设计', '["电磁设计"]', 'SKILL', NULL, '["51-2OIU34592V","JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060229', '电力电子基础', '["功率电子基础"]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060230', '电机控制器设计', '["电机控制器"]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060232', '三电系统集成', '["三电集成"]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060233', 'IGBT与SiC器件应用', '["SiC功率器件"]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060236', '电机台架测试', '["电机测试"]', 'SKILL', NULL, '["51-2OIU34592V","JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060237', '三电系统国家标准应用', '["三电国标"]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'STANDARD', 'SK060211', 3, 2, '[990000007,990000008]'),
  ('SK060339', '定子与绕组设计', '["绕组设计"]', 'SKILL', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060340', '转子设计', '[]', 'SKILL', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060341', '电机冷却设计', '["油冷电机设计"]', 'SKILL', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060342', '电机效率MAP分析', '["效率MAP"]', 'METHOD', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060343', '电磁仿真分析', '["Maxwell仿真"]', 'METHOD', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060344', '电机NVH控制', '["电机噪声控制"]', 'METHOD', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060345', '减速器与传动设计', '["减速器设计"]', 'SKILL', NULL, '["51-2OIU34592V","JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060346', '电机温升测试', '["温升试验"]', 'METHOD', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060477', '电机定转子冲片工艺', '["冲片工艺"]', 'SKILL', NULL, '["51-2OIU34592V","JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060478', '永磁材料应用认知', '["永磁材料"]', 'SKILL', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060492', '电驱减速器异响排查', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG","51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060527', '电机轴承电蚀防护', '["轴电流防护"]', 'METHOD', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060528', '扁线电机工艺认知', '["扁线定子"]', 'SKILL', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 新能源电控工程师（职位码: 51-ROOQC0LR3）| 2026-11-29 | 编码区间 SK060231~SK060491 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060231', 'VCU整车控制器策略', '["VCU策略"]', 'SKILL', NULL, '["51-ROOQC0LR3","JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060234', '扭矩分配与驱动策略', '["扭矩策略"]', 'SKILL', NULL, '["51-ROOQC0LR3","JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060235', '再生制动协调控制', '["能量回收控制"]', 'SKILL', NULL, '["51-ROOQC0LR3","JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060347', '控制策略开发', '[]', 'METHOD', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('TOL060348', 'Simulink建模', '["MATLAB建模"]', 'TOOL', NULL, '["51-ROOQC0LR3","JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060349', '功率模块驱动设计', '["驱动电路设计"]', 'SKILL', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060350', '电流环调试', '["速度环调试"]', 'METHOD', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060351', 'FOC矢量控制', '["矢量控制"]', 'SKILL', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060352', '旋变位置传感调试', '["旋变调试"]', 'METHOD', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060353', '故障保护策略', '[]', 'METHOD', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060354', '功能安全开发', '["ISO26262开发"]', 'METHOD', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060479', '电控硬件在环验证', '[]', 'METHOD', NULL, '["51-ROOQC0LR3","JC-1D288OR7GR","JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060480', '主动短路安全策略', '[]', 'METHOD', NULL, '["51-ROOQC0LR3","JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060491', '双电机四驱控制认知', '["四驱扭矩控制"]', 'SKILL', NULL, '["51-ROOQC0LR3","JC-1C9H56LSSM","JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电驱工程师（职位码: JC-1CK2IEA3RG）| 2026-11-29 | 编码区间 EXP060238~MED060489 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 26条(新13+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP060238', '三电集成开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过1个电驱或电控平台的系统集成"}', '["JC-1CK2IEA3RG","JC-1C9H56LSSM","JC-13LXJCSLZM"]', 'LLM_GEN', 'SK060211', 3, 2, NULL),
  ('SK060355', '电驱总成集成设计', '["三合一电驱"]', 'SKILL', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060356', '电驱轴系设计', '["轴承选型"]', 'METHOD', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060357', '齿轮匹配计算', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060358', '电驱NVH优化', '["电驱噪声优化"]', 'METHOD', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060359', '电驱效率优化', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060360', '电驱总成测试', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060361', '电驱试制装配', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('EXP060362', '电驱开发项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整负责1个电驱总成从设计到量产"}', '["JC-1CK2IEA3RG"]', 'LLM_GEN', 'SK060211', 3, 2, NULL),
  ('MED060483', '齿轮宏观参数设计', '["齿轮参数设计"]', 'METHOD', NULL, '["JC-1CK2IEA3RG","JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060484', '花键与轴承校核', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG","JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060485', '驻车与差锁功能设计', '[]', 'SKILL', NULL, '["JC-1CK2IEA3RG","JC-1C9H56LSSM","JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060489', '电机控制器老化测试', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060238 三电集成开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP060362 电驱开发项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电驱动系统工程师（职位码: JC-1C9H56LSSM）| 2026-11-29 | 编码区间 SK060363~MED060490 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新9+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060363', '电驱动系统方案设计', '["电驱方案"]', 'SKILL', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060364', '系统需求分解', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060365', '整车匹配集成', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060366', '高压电气集成设计', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060367', '电驱热设计', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060368', '电驱EMC设计', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060369', '电驱耐久验证', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060370', '供应商技术协同', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM","JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060490', '爬电与电气间隙校核', '["电气间隙校核"]', 'METHOD', NULL, '["JC-1C9H56LSSM","GP-1D4794GCOT"]', 'STANDARD', 'SK060211', 3, 2, '[990000007]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电控软件工程师（职位码: JC-1D288OR7GR）| 2026-11-29 | 编码区间 SK060371~TOL060494 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新10+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060371', 'AUTOSAR架构应用', '["AUTOSAR"]', 'SKILL', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060372', 'UDS诊断协议实现', '["UDS诊断"]', 'SKILL', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060373', 'CAN与CANFD通信', '["CANFD"]', 'SKILL', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060374', '软件集成与版本管理', '[]', 'METHOD', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060375', 'HIL测试联调', '[]', 'METHOD', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060376', '代码评审与静态分析', '[]', 'METHOD', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060481', '软件需求与架构设计', '["软件架构设计"]', 'METHOD', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060482', '总线负载与报文设计', '["CAN报文设计"]', 'METHOD', NULL, '["JC-1D288OR7GR","JC-15KKCR1DEV"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060493', '软件开发流程管理', '["ASPICE流程"]', 'METHOD', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('TOL060494', '软件闪刷与标定工具', '["标定工具"]', 'TOOL', NULL, '["JC-1D288OR7GR","JC-1EZSLP6G2X","JC-15KKCR1DEV"]', 'MINED', 'SK060211', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电驱动设计师（职位码: JC-180HV7RJLJ）| 2026-11-29 | 编码区间 SK060377~MED060383 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新7+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060377', '电驱三维结构设计', '["电驱结构设计"]', 'SKILL', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060378', '箱体结构设计', '["电驱箱体"]', 'METHOD', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060379', '防护等级设计', '["IP等级设计"]', 'METHOD', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060380', '轴齿零件设计', '[]', 'METHOD', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060381', '公差与配合设计', '[]', 'METHOD', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060382', '压铸箱体工艺性', '[]', 'METHOD', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060383', '图纸与BOM输出', '[]', 'METHOD', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电控多合一系统集成专家（职位码: JC-13LXJCSLZM）| 2026-11-29 | 编码区间 SK060384~MED060488 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新11+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060384', '多合一集成架构设计', '["X合一集成"]', 'SKILL', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060385', '集成化热管理设计', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060386', '高压部件协同控制', '[]', 'SKILL', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060387', '集成控制器开发', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060388', '系统效率优化', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060389', '体积与重量优化', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060390', '集成系统验证', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060391', '集成失效模式分析', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060486', '客户样件试制计划', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM","JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060487', '产品变更管理', '["工程变更执行"]', 'METHOD', NULL, '["JC-13LXJCSLZM","JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060488', '竞品电驱拆解分析', '["拆解分析"]', 'METHOD', NULL, '["JC-13LXJCSLZM","JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电驱产品经理（职位码: JC-1IYFAEWJHR）| 2026-11-29 | 编码区间 MED060392~MED060398 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060392', '产品规划与定义', '[]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060393', '客户技术对接', '[]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060394', '产品报价与成本测算', '[]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060395', '技术协议评审', '[]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060396', '行业趋势分析', '["行业研究"]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060397', '样件交付跟踪', '[]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060398', '投标技术支持', '[]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 三电试验工程师（职位码: JC-1EZSLP6G2X）| 2026-11-29 | 编码区间 SK060239~MED060496 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060239', '三电系统匹配标定', '["三电标定"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060240', '整车能量管理', '["能量流管理"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060241', '续航与电耗目标管理', '["电耗目标"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060242', '整车EMC性能验证', '["EMC验证"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000007]'),
  ('SK060243', '高压安全操作规范', '["高压作业安全"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000006,990000007]'),
  ('SK060244', '充放电测试评价', '["充放电评价"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000008,990000009]'),
  ('SK060245', '整车OBD诊断策略', '["OBD诊断"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060247', '三电系统架构认知', '["三电架构"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060248', '高压线束与连接认知', '["高压线束"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060249', '试验数据管理', '["试验数据记录"]', 'METHOD', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('EXP060250', '三电试验经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成2轮以上三电台架或实车联合调试"}', '["JC-1EZSLP6G2X"]', 'LLM_GEN', 'SK060212', 3, 2, NULL),
  ('MED060399', '三电台架联调', '["台架联调"]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060400', '高低压电气检查', '["高压检查"]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060401', '动力性经济性测试', '["电耗测试"]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060402', '充电兼容性测试', '["充电测试"]', 'SKILL', NULL, '["JC-1EZSLP6G2X"]', 'STANDARD', 'SK060212', 3, 2, '[990000009,990000010]'),
  ('MED060403', '热平衡试验', '[]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060404', '故障注入测试', '[]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060405', '试验车布线改装', '["测试布线"]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060495', '三电高压互锁测试', '[]', 'METHOD', NULL, '["JC-1EZSLP6G2X","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060496', '预充与下电时序测试', '["预充时序测试"]', 'METHOD', NULL, '["JC-1EZSLP6G2X","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060250 三电试验经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 新能源汽车测评工程师（职位码: JC-130D632VV9）| 2026-11-29 | 编码区间 SK060246~SK060500 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新14+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060246', '新能源汽车测评规程', '["测评规程"]', 'SKILL', NULL, '["JC-130D632VV9","JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000007]'),
  ('SK060406', '续航测评执行', '["续航测试"]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060407', '电耗测评', '[]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060408', '充电速度测评', '["快充测评"]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060409', '动力与操控测评', '[]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060410', '智能化测评认知', '["智能驾驶测评"]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060411', '主观舒适测评', '[]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060412', '测评报告与评分', '[]', 'METHOD', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060413', '竞品测评对比', '[]', 'METHOD', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('EXP060414', '整车测评经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成10款以上新能源整车测评并输出报告"}', '["JC-130D632VV9"]', 'LLM_GEN', 'SK060212', 3, 2, NULL),
  ('MED060497', '整车防水涉水评价', '["涉水评价"]', 'METHOD', NULL, '["JC-130D632VV9"]', 'STANDARD', 'SK060212', 3, 2, '[990000007]'),
  ('SK060498', '低温续航与充电评价', '["冬季续航评价"]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060499', '续驶里程标注合规', '["里程标注合规"]', 'SKILL', NULL, '["JC-130D632VV9","JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000007]'),
  ('SK060500', '热管理评测', '["热管理测评"]', 'SKILL', NULL, '["JC-130D632VV9","JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060414 整车测评经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电控系统测评工程师（职位码: JC-15KKCR1DEV）| 2026-11-29 | 编码区间 MED060415~MED060421 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 26条(新7+复用19) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060415', '电控功能测评', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060416', '诊断功能测评', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060417', '通信一致性测试', '["一致性测试"]', 'SKILL', NULL, '["JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000010]'),
  ('MED060418', '电压电流精度测试', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060419', '极限工况测试', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060420', '数据记录与回放', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060421', '测评问题复测', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 整车三维热管理仿真工程师（职位码: JC-MZEEUEN1S）| 2026-11-29 | 编码区间 MED060422~MED060504 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060422', '整车热管理仿真', '["热管理CFD"]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060423', '一维热仿真建模', '["KULI建模"]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060424', '三维CFD热仿真', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060425', '热负荷分析', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060426', '热管理策略仿真', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060427', '仿真结果对标', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('TOL060428', '热仿真软件应用', '["STAR-CCM"]', 'TOOL', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060429', '热仿真报告输出', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060501', '仿真网格策略选择', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060502', '冷却回路一维匹配', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060503', '鼓风机与压缩机匹配', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060504', '乘员舱热舒适性仿真', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 充电桩（职位码: GP-1D10YS3M95）| 2026-11-29 | 编码区间 SK060251~MED060508 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060251', '充电系统标准认知', '["充电标准"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]'),
  ('SK060252', '充电桩结构与原理', '["充电桩原理"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060253', '充电安全防护', '["充电安全"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]'),
  ('SK060254', '充电通信协议', '["充电协议"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","ZL-1QF2NC9V1Q"]', 'STANDARD', 'SK060213', 3, 2, '[990000010]'),
  ('SK060255', '充电设施运维规范', '["运维规范"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'STANDARD', 'SK060213', 3, 2, '[990000009,990000006]'),
  ('SK060256', '客户服务规范', '["服务规范"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A","GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060257', '电力基础知识', '["电工基础"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('TOL060258', '运营平台使用', '["充电运营平台"]', 'TOOL', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A","GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060259', '充电场站构成认知', '["场站构成"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060260', '充电体验管理', '["用户体验管理"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A","GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060430', '充电操作指引', '["客户充电指引"]', 'METHOD', NULL, '["GP-1D10YS3M95"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060431', '充电支付处理', '["扫码支付处理"]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060432', '充电异常处理', '["充电故障处理"]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060433', '桩端日常巡检', '["日常巡检"]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060434', '场站环境管理', '[]', 'METHOD', NULL, '["GP-1D10YS3M95"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060435', '应急处置与消防', '["消防应急"]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A"]', 'STANDARD', 'SK060213', 3, 2, '[990000006,990000009]'),
  ('EXP060436', '充电服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立值守场站3个月以上并处理常见故障"}', '["GP-1D10YS3M95"]', 'LLM_GEN', 'SK060213', 3, 2, NULL),
  ('MED060505', '充电桩调试与验收', '["场站验收"]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060506', '电价与分时策略认知', '["分时电价"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060507', '充电排队与引导', '[]', 'METHOD', NULL, '["GP-1D10YS3M95"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060508', '场站安全巡查记录', '[]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]');
COMMIT;
-- [REVIEW] EXP060436 充电服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 充电桩_电气工程师（职位码: GP-1D4794GCOT）| 2026-11-29 | 编码区间 SK060437~MED060520 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新13+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060437', '充电功率模块设计', '["功率模块"]', 'SKILL', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060438', '桩体电气原理设计', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060439', '配电与保护设计', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060440', '计量与计费电路', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060441', '桩体安规设计', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]'),
  ('MED060442', '电气图纸与BOM输出', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060443', '样机调试测试', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060444', '充电桩认证认知', '["CQC认证"]', 'SKILL', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060509', '功率模块并联调均流', '["均流调试"]', 'METHOD', NULL, '["GP-1D4794GCOT","ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060510', '输入整流与PFC设计', '["PFC电路设计"]', 'SKILL', NULL, '["GP-1D4794GCOT","ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060511', '辅源与监控电路设计', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060512', '绝缘监测模块设计', '["绝缘监测"]', 'METHOD', NULL, '["GP-1D4794GCOT","ZL-1QF2NC9V1Q"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]'),
  ('MED060520', '桩体防雷与接地设计', '["防雷接地"]', 'METHOD', NULL, '["GP-1D4794GCOT","ZL-1QF2NC9V1Q"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 充电桩_售后（职位码: GP-UOQTWT61A）| 2026-11-29 | 编码区间 MED060445~MED060515 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新11+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060445', '故障报修受理', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060446', '远程诊断与重启', '["远程运维"]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060447', '现场维修与换件', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060448', '备件与模块更换', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060449', '工单与SLA管理', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060450', '客户投诉处理', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060451', '巡检保养计划', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('EXP060452', '充电桩售后经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"处理过100单以上充电桩维修工单"}', '["GP-UOQTWT61A"]', 'LLM_GEN', 'SK060213', 3, 2, NULL),
  ('MED060513', '售后备件库存管理', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060514', '维修工时与费用结算', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060515', '售后回访与满意度', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060452 充电桩售后经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 充电桩_销售（职位码: GP-1IPGRRQZBU）| 2026-11-29 | 编码区间 MED060453~MED060518 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060453', '场站选址评估', '["选址评估"]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060454', '客户开发与拜访', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060455', '充电解决方案讲解', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060456', '商务谈判与投标', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060457', '合作分成模式设计', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060458', '合同与回款管理', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060459', '运营数据支持', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('EXP060460', '充电销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成3个以上场站销售签约"}', '["GP-1IPGRRQZBU"]', 'LLM_GEN', 'SK060213', 3, 2, NULL),
  ('MED060516', '政府与园区客户拓展', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060517', '融资与商业模式设计', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060518', '场站收益测算', '["投资回报测算"]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP060460 充电销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 充电桩设计（职位码: ZL-1QF2NC9V1Q）| 2026-11-29 | 编码区间 SK060461~SK060522 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新11+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060461', '大功率充电技术', '["大功率超充"]', 'SKILL', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001,990000009]'),
  ('SK060462', '液冷超充系统设计', '["液冷超充"]', 'SKILL', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060463', '桩体结构设计', '[]', 'METHOD', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060464', '散热与热设计', '[]', 'METHOD', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060465', '防护与外观设计', '[]', 'METHOD', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060466', 'V2G双向充电认知', '["V2G技术"]', 'SKILL', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060467', '桩网协同认知', '["车网互动"]', 'SKILL', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060468', '设计验证与认证测试', '[]', 'METHOD', NULL, '["ZL-1QF2NC9V1Q"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]'),
  ('MED060519', '超充电缆液冷管理', '["液冷线缆"]', 'METHOD', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060521', '有序充电调度认知', '["有序充电"]', 'SKILL', NULL, '["ZL-1QF2NC9V1Q","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060522', '光储充一体化认知', '["光储充一体"]', 'SKILL', NULL, '["ZL-1QF2NC9V1Q","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 重卡充电桩行业总监（职位码: JC-12ZAFGCHCN）| 2026-11-29 | 编码区间 MED060469~EXP060476 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新8+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060469', '重卡充换电市场分析', '[]', 'METHOD', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060470', '重卡大功率充电方案', '["重卡超充方案"]', 'SKILL', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060471', '换电模式认知', '["重卡换电"]', 'SKILL', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060472', '场站布局规划', '[]', 'METHOD', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060473', '政策与补贴研究', '[]', 'METHOD', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060474', '生态合作与投资', '[]', 'METHOD', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060475', '业务经营管理', '[]', 'METHOD', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('EXP060476', '行业总监管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带领10人以上团队完成年度经营目标"}', '["JC-12ZAFGCHCN"]', 'LLM_GEN', 'SK060213', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060476 行业总监管理经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+新能源汽车JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-106 新能源汽车 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480087~EXP480096 | 来源清单 [998300001] | 覆盖: 动力电池/电驱电控/整车集成测评/充电与能源服务 4 域新增 10 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP060292/EXP060476 无行业限定通用词已列违规清单
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480087', '有电芯选型与电池包BMS标定协同经验', '["电芯选型经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上电池包项目电芯选型并协同BMS标定"}', '["51-PFD924TVC","JC-11OUEV063X"]', 'MINED', 'SK060210', 3, 2, '[998300001]'),
  ('EXP480088', '有电池包结构强度与振动验证经验', '["电池包结构验证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上电池包结构强度与振动验证并输出报告"}', '["JC-13HPVKQQEA","JC-197GM677G7"]', 'MINED', 'SK060210', 3, 2, '[998300001]'),
  ('EXP480089', '有电池热失控防护与安全测试经验', '["热失控防护经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导热失控防护设计或安全测试并通过法规要求"}', '["JC-10LA91E8HA","JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[998300001]'),
  ('EXP480090', '有电机电控标定与效率优化经验', '["电机电控标定经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上项目电机电控标定并实现效率指标优化"}', '["51-2OIU34592V","51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[998300001]'),
  ('EXP480091', '有多合一电驱总成集成开发经验', '["多合一电驱集成经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上多合一电驱总成集成开发并量产"}', '["JC-13LXJCSLZM","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[998300001]'),
  ('EXP480092', '有整车三电匹配与能量管理策略经验', '["三电匹配经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型三电匹配与能量管理策略标定"}', '["JC-1EZSLP6G2X","JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[998300001]'),
  ('EXP480093', '有新能源整车测评体系与场景评价经验', '["新能源整车测评经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与新能源整车测评体系建设并完成5款以上车型评价"}', '["JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[998300001]'),
  ('EXP480094', '有充电场站选址与建设运营经验', '["充电场站运营经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导3座以上充电场站选址建设并投入运营"}', '["GP-1D10YS3M95","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[998300001]'),
  ('EXP480095', '有充电桩运维与故障处置经验', '["充电桩运维经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理50台以上充电桩运维并实现故障处置及时率达标"}', '["GP-UOQTWT61A","GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[998300001]'),
  ('EXP480096', '有充电产品销售与场站客户经营经验', '["充电产品销售经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成充电产品销售目标并经营10个以上场站客户"}', '["GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480087 有电芯选型与电池包BMS标定协同经验 待人工复核
-- [REVIEW] EXP480088 有电池包结构强度与振动验证经验 待人工复核
-- [REVIEW] EXP480089 有电池热失控防护与安全测试经验 待人工复核
-- [REVIEW] EXP480090 有电机电控标定与效率优化经验 待人工复核
-- [REVIEW] EXP480091 有多合一电驱总成集成开发经验 待人工复核
-- [REVIEW] EXP480092 有整车三电匹配与能量管理策略经验 待人工复核
-- [REVIEW] EXP480093 有新能源整车测评体系与场景评价经验 待人工复核
-- [REVIEW] EXP480094 有充电场站选址与建设运营经验 待人工复核
-- [REVIEW] EXP480095 有充电桩运维与故障处置经验 待人工复核
-- [REVIEW] EXP480096 有充电产品销售与场站客户经营经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-106 新能源汽车 技能树 | 2026-11-29 | N4 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK060001~SK090000

-- =============================================================

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK060209 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+4个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK060210', '动力电池域', '[]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'LLM_GEN', 'SK060209', 2, 2, NULL),
  ('SK060211', '电驱电控域', '[]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'LLM_GEN', 'SK060209', 2, 2, NULL),


  ('SK060213', '充电与能源服务域', '[]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'LLM_GEN', 'SK060209', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK060210 动力电池域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060211 电驱电控域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060212 整车集成与测评域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060213 充电与能源服务域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 新能源电池工程师（职位码: 51-PFD924TVC）| 2026-11-29 | 编码区间 SK060214~SK060269 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新21+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060214', '电化学基础', '["电化学原理"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001,990000006]'),

  ('SK060215', '动力电池系统设计', '["电池系统设计"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('SK060216', '电芯选型与成组设计', '["成组设计"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060217', 'CTP成组技术', '["无模组技术"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001,990000008]'),


  ('SK060219', '电池热失控防护', '["热失控防护"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'STANDARD', 'SK060210', 3, 2, '[990000008]'),
  ('SK060220', 'BMS电池管理系统', '["BMS"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('SK060222', '电池安全测试', '["电池安全试验"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'STANDARD', 'SK060210', 3, 2, '[990000008]'),
  ('SK060223', '动力电池国家标准应用', '["电池国标应用"]', 'SKILL', NULL, '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'STANDARD', 'SK060210', 3, 2, '[990000008,990000007]'),


  ('EXP060226', '电池Pack开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整负责过1个电池包平台的开发或集成"}', '["51-PFD924TVC","JC-11OUEV063X","JC-10HVMJPY5U"]', 'LLM_GEN', 'SK060210', 3, 2, NULL),
  ('MED060261', '电芯特性测试', '["电芯测试"]', 'METHOD', NULL, '["51-PFD924TVC"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('MED060263', '充放电曲线分析', '["充放电测试"]', 'METHOD', NULL, '["51-PFD924TVC"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060264', '电池失效分析', '["电芯失效分析"]', 'METHOD', NULL, '["51-PFD924TVC","JC-197GM677G7"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('MED060266', '电池成本分析', '[]', 'METHOD', NULL, '["51-PFD924TVC","JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060267', '电芯供应商管理', '[]', 'METHOD', NULL, '["51-PFD924TVC","JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('SK060269', '电池回收利用认知', '["电池回收"]', 'SKILL', NULL, '["51-PFD924TVC","HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]');
COMMIT;


-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 动力电池系统工程师（职位码: JC-11OUEV063X）| 2026-11-29 | 编码区间 MED060224~MED060277 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK060270', '电池系统方案设计', '[]', 'SKILL', NULL, '["JC-11OUEV063X"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060271', '高压系统安全设计', '["高压安全设计"]', 'SKILL', NULL, '["JC-11OUEV063X","JC-116XM08I5F"]', 'STANDARD', 'SK060210', 3, 2, '[990000007]'),


  ('MED060273', '电池系统DVP计划', '["试验验证计划"]', 'METHOD', NULL, '["JC-11OUEV063X","JC-197GM677G7"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060274', 'BMS策略开发', '["电池管理策略"]', 'SKILL', NULL, '["JC-11OUEV063X"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060275', '绝缘配合设计', '["电气间隙设计"]', 'METHOD', NULL, '["JC-11OUEV063X","JC-116XM08I5F"]', 'STANDARD', 'SK060210', 3, 2, '[990000007]'),

  ('SK060276', '电池包碰撞安全设计', '["底部球击防护"]', 'SKILL', NULL, '["JC-11OUEV063X","JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060277', '电池系统对标分析', '[]', 'METHOD', NULL, '["JC-11OUEV063X"]', 'MINED', 'SK060210', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池Pack系统集成经理（职位码: JC-10HVMJPY5U）| 2026-11-29 | 编码区间 MED060278~SK060284 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('MED060278', 'Pack集成方案管理', '["Pack集成"]', 'METHOD', NULL, '["JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('MED060280', 'Pack项目管理', '[]', 'METHOD', NULL, '["JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060281', '电池包轻量化设计', '[]', 'METHOD', NULL, '["JC-10HVMJPY5U","JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('MED060283', '电池包试制验证管理', '[]', 'METHOD', NULL, '["JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060284', 'CTC底盘一体化技术', '["电池底盘一体化"]', 'SKILL', NULL, '["JC-10HVMJPY5U"]', 'MINED', 'SK060210', 3, 2, '[990000001]');


-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池测试高级工程师（职位码: JC-197GM677G7）| 2026-11-29 | 编码区间 SK060285~EXP060292 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060285', '电池测试标准解读', '["电池国标测试"]', 'SKILL', NULL, '["JC-197GM677G7"]', 'STANDARD', 'SK060210', 3, 2, '[990000008]'),

  ('SK060286', '滥用测试执行', '["针刺挤压测试"]', 'SKILL', NULL, '["JC-197GM677G7"]', 'STANDARD', 'SK060210', 3, 2, '[990000008]'),

  ('SK060287', '热扩散测试', '["热扩散试验"]', 'SKILL', NULL, '["JC-197GM677G7"]', 'STANDARD', 'SK060210', 3, 2, '[990000008]'),

  ('SK060288', '循环寿命测试', '["老化寿命测试"]', 'SKILL', NULL, '["JC-197GM677G7","JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('TOL060289', '充放电测试柜应用', '["充放电机"]', 'TOOL', NULL, '["JC-197GM677G7","JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060290', '测试实验室管理', '[]', 'METHOD', NULL, '["JC-197GM677G7"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP060292 电性能测试经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK060293', 'BMS功能测试', '["BMS测试"]', 'SKILL', NULL, '["JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('SK060294', 'CAN通信测试', '["通信协议测试"]', 'SKILL', NULL, '["JC-1G3NQL8NAW","JC-15KKCR1DEV"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('SK060295', 'HIL硬件在环测试', '["HIL测试"]', 'SKILL', NULL, '["JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060296', 'UDS诊断测试', '["诊断测试"]', 'METHOD', NULL, '["JC-1G3NQL8NAW","JC-15KKCR1DEV"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('SK060297', '功能安全测试基础', '["ASIL测试"]', 'SKILL', NULL, '["JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060298', '上车验证测试', '["整车上车测试"]', 'METHOD', NULL, '["JC-1G3NQL8NAW","JC-1EZSLP6G2X"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('EXP060299', '电池系统测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成1个电池系统的DV测试并发布报告"}', '["JC-1G3NQL8NAW"]', 'LLM_GEN', 'SK060210', 3, 2, NULL);


-- [REVIEW] EXP060299 电池系统测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池结构专业设计师（职位码: JC-13HPVKQQEA）| 2026-11-29 | 编码区间 SK060300~MED060307 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新8+复用16) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK060300', '电池包结构设计', '["Pack结构设计"]', 'SKILL', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060301', '模组结构设计', '[]', 'SKILL', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('SK060303', '底部防护结构设计', '["防撞梁设计"]', 'SKILL', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('SK060304', '密封防水结构设计', '["防水结构"]', 'SKILL', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060305', '安装点与固定设计', '["安装点设计"]', 'METHOD', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060306', '振动疲劳结构优化', '[]', 'METHOD', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060307', '电池结构仿真验证', '["结构CAE"]', 'METHOD', NULL, '["JC-13HPVKQQEA"]', 'MINED', 'SK060210', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池热管理主管工程师（职位码: JC-10LA91E8HA）| 2026-11-29 | 编码区间 SK060308~SK060524 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK060308', '热管理方案设计', '["热设计方案"]', 'SKILL', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('MED060310', '热仿真分析', '["热CAE"]', 'METHOD', NULL, '["JC-10LA91E8HA","JC-MZEEUEN1S"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060311', '低温加热策略', '["电池加热策略"]', 'METHOD', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('MED060313', '热管理台架试验', '[]', 'METHOD', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060314', '高温充电保护策略', '[]', 'METHOD', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('EXP060315', '电池热管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过1个平台电池热管理方案落地"}', '["JC-10LA91E8HA"]', 'LLM_GEN', 'SK060210', 3, 2, NULL),

  ('MED060523', '电池热管理对标分析', '[]', 'METHOD', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('SK060524', '直冷直热技术认知', '["直冷技术"]', 'SKILL', NULL, '["JC-10LA91E8HA"]', 'MINED', 'SK060210', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP060315 电池热管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池电气工程师（职位码: JC-116XM08I5F）| 2026-11-29 | 编码区间 MED060316~MED060323 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注

START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED060317', '线束与连接器选型', '["连接器选型"]', 'METHOD', NULL, '["JC-116XM08I5F"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060318', '高压继电器与熔断器选型', '["继电器选型"]', 'METHOD', NULL, '["JC-116XM08I5F"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('MED060320', '电池包EMC设计', '["电池EMC"]', 'METHOD', NULL, '["JC-116XM08I5F"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060321', '采样电路认知', '["BMS硬件电路"]', 'SKILL', NULL, '["JC-116XM08I5F"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('MED060323', '电气安规测试', '["安规试验"]', 'METHOD', NULL, '["JC-116XM08I5F"]', 'STANDARD', 'SK060210', 3, 2, '[990000007]');
COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池工程师（职位码: HB-1PKN3WN7MH）| 2026-11-29 | 编码区间 SK060324~MED060526 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060324', '电芯材料体系认知', '["三元与铁锂体系"]', 'SKILL', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('SK060326', '电池梯次利用', '["梯次利用"]', 'SKILL', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060327', '电池储运安全规范', '["电池运输规范"]', 'SKILL', NULL, '["HB-1PKN3WN7MH"]', 'STANDARD', 'SK060210', 3, 2, '[990000006]'),


  ('MED060329', '电芯规格书解读', '[]', 'METHOD', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('SK060330', '电池制造工艺认知', '["电池产线工艺"]', 'SKILL', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),


  ('SK060525', '电池产线质量认知', '["产线质量"]', 'SKILL', NULL, '["HB-1PKN3WN7MH"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),
  ('MED060526', '电芯安全存放管理', '["电芯存放规范"]', 'METHOD', NULL, '["HB-1PKN3WN7MH"]', 'STANDARD', 'SK060210', 3, 2, '[990000006]');


-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电池产品工程师（职位码: JC-11PMJWBF41）| 2026-11-29 | 编码区间 MED060332~MED060338 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES

  ('MED060332', '电池产品需求定义', '["产品需求定义"]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060333', '电池规格书编制', '[]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060334', '产品测试验证跟踪', '[]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060335', '产品问题闭环管理', '[]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060336', '电池产品成本测算', '["每瓦时成本测算"]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060337', '竞品电池分析', '[]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]'),

  ('MED060338', '客户需求对接', '[]', 'METHOD', NULL, '["JC-11PMJWBF41"]', 'MINED', 'SK060210', 3, 2, '[990000001]');


-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 新能源电机工程师（职位码: 51-2OIU34592V）| 2026-11-29 | 编码区间 SK060227~SK060528 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新21+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK060228', '电机电磁设计', '["电磁设计"]', 'SKILL', NULL, '["51-2OIU34592V","JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060229', '电力电子基础', '["功率电子基础"]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('SK060232', '三电系统集成', '["三电集成"]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060233', 'IGBT与SiC器件应用', '["SiC功率器件"]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('SK060236', '电机台架测试', '["电机测试"]', 'SKILL', NULL, '["51-2OIU34592V","JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('SK060237', '三电系统国家标准应用', '["三电国标"]', 'SKILL', NULL, '["51-2OIU34592V","51-ROOQC0LR3","JC-1CK2IEA3RG"]', 'STANDARD', 'SK060211', 3, 2, '[990000007,990000008]'),

  ('SK060339', '定子与绕组设计', '["绕组设计"]', 'SKILL', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('SK060340', '转子设计', '[]', 'SKILL', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('SK060341', '电机冷却设计', '["油冷电机设计"]', 'SKILL', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('MED060342', '电机效率MAP分析', '["效率MAP"]', 'METHOD', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060344', '电机NVH控制', '["电机噪声控制"]', 'METHOD', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060345', '减速器与传动设计', '["减速器设计"]', 'SKILL', NULL, '["51-2OIU34592V","JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('SK060477', '电机定转子冲片工艺', '["冲片工艺"]', 'SKILL', NULL, '["51-2OIU34592V","JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060478', '永磁材料应用认知', '["永磁材料"]', 'SKILL', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060527', '电机轴承电蚀防护', '["轴电流防护"]', 'METHOD', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('SK060528', '扁线电机工艺认知', '["扁线定子"]', 'SKILL', NULL, '["51-2OIU34592V"]', 'MINED', 'SK060211', 3, 2, '[990000001]');


-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 新能源电控工程师（职位码: 51-ROOQC0LR3）| 2026-11-29 | 编码区间 SK060231~SK060491 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES

  ('SK060231', 'VCU整车控制器策略', '["VCU策略"]', 'SKILL', NULL, '["51-ROOQC0LR3","JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('SK060234', '扭矩分配与驱动策略', '["扭矩策略"]', 'SKILL', NULL, '["51-ROOQC0LR3","JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('SK060235', '再生制动协调控制', '["能量回收控制"]', 'SKILL', NULL, '["51-ROOQC0LR3","JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('MED060347', '控制策略开发', '[]', 'METHOD', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('TOL060348', 'Simulink建模', '["MATLAB建模"]', 'TOOL', NULL, '["51-ROOQC0LR3","JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('SK060349', '功率模块驱动设计', '["驱动电路设计"]', 'SKILL', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('SK060351', 'FOC矢量控制', '["矢量控制"]', 'SKILL', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060352', '旋变位置传感调试', '["旋变调试"]', 'METHOD', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060354', '功能安全开发', '["ISO26262开发"]', 'METHOD', NULL, '["51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060479', '电控硬件在环验证', '[]', 'METHOD', NULL, '["51-ROOQC0LR3","JC-1D288OR7GR","JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('SK060491', '双电机四驱控制认知', '["四驱扭矩控制"]', 'SKILL', NULL, '["51-ROOQC0LR3","JC-1C9H56LSSM","JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]');
COMMIT;


START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('EXP060238', '三电集成开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过1个电驱或电控平台的系统集成"}', '["JC-1CK2IEA3RG","JC-1C9H56LSSM","JC-13LXJCSLZM"]', 'LLM_GEN', 'SK060211', 3, 2, NULL),

  ('SK060355', '电驱总成集成设计', '["三合一电驱"]', 'SKILL', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('MED060356', '电驱轴系设计', '["轴承选型"]', 'METHOD', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060357', '齿轮匹配计算', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060359', '电驱效率优化', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060360', '电驱总成测试', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('EXP060362', '电驱开发项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整负责1个电驱总成从设计到量产"}', '["JC-1CK2IEA3RG"]', 'LLM_GEN', 'SK060211', 3, 2, NULL),
  ('MED060483', '齿轮宏观参数设计', '["齿轮参数设计"]', 'METHOD', NULL, '["JC-1CK2IEA3RG","JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('SK060485', '驻车与差锁功能设计', '[]', 'SKILL', NULL, '["JC-1CK2IEA3RG","JC-1C9H56LSSM","JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060489', '电机控制器老化测试', '[]', 'METHOD', NULL, '["JC-1CK2IEA3RG","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]');


-- [REVIEW] EXP060238 三电集成开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP060362 电驱开发项目经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK060363', '电驱动系统方案设计', '["电驱方案"]', 'SKILL', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060365', '整车匹配集成', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060366', '高压电气集成设计', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060368', '电驱EMC设计', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060369', '电驱耐久验证', '[]', 'METHOD', NULL, '["JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060490', '爬电与电气间隙校核', '["电气间隙校核"]', 'METHOD', NULL, '["JC-1C9H56LSSM","GP-1D4794GCOT"]', 'STANDARD', 'SK060211', 3, 2, '[990000007]');
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060371', 'AUTOSAR架构应用', '["AUTOSAR"]', 'SKILL', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('SK060372', 'UDS诊断协议实现', '["UDS诊断"]', 'SKILL', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('SK060373', 'CAN与CANFD通信', '["CANFD"]', 'SKILL', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('MED060374', '软件集成与版本管理', '[]', 'METHOD', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060376', '代码评审与静态分析', '[]', 'METHOD', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060481', '软件需求与架构设计', '["软件架构设计"]', 'METHOD', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060493', '软件开发流程管理', '["ASPICE流程"]', 'METHOD', NULL, '["JC-1D288OR7GR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('TOL060494', '软件闪刷与标定工具', '["标定工具"]', 'TOOL', NULL, '["JC-1D288OR7GR","JC-1EZSLP6G2X","JC-15KKCR1DEV"]', 'MINED', 'SK060211', 3, 2, '[990000001]');


-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电驱动设计师（职位码: JC-180HV7RJLJ）| 2026-11-29 | 编码区间 SK060377~MED060383 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新7+复用15) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED060378', '箱体结构设计', '["电驱箱体"]', 'METHOD', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060379', '防护等级设计', '["IP等级设计"]', 'METHOD', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060381', '公差与配合设计', '[]', 'METHOD', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060382', '压铸箱体工艺性', '[]', 'METHOD', NULL, '["JC-180HV7RJLJ"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


COMMIT;
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电控多合一系统集成专家（职位码: JC-13LXJCSLZM）| 2026-11-29 | 编码区间 SK060384~MED060488 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新11+复用14) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060384', '多合一集成架构设计', '["X合一集成"]', 'SKILL', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('MED060385', '集成化热管理设计', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060387', '集成控制器开发', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060388', '系统效率优化', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060390', '集成系统验证', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060391', '集成失效模式分析', '[]', 'METHOD', NULL, '["JC-13LXJCSLZM"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060487', '产品变更管理', '["工程变更执行"]', 'METHOD', NULL, '["JC-13LXJCSLZM","JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060488', '竞品电驱拆解分析', '["拆解分析"]', 'METHOD', NULL, '["JC-13LXJCSLZM","JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]');


-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 电驱产品经理（职位码: JC-1IYFAEWJHR）| 2026-11-29 | 编码区间 MED060392~MED060398 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED060393', '客户技术对接', '[]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),
  ('MED060394', '产品报价与成本测算', '[]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),


  ('MED060396', '行业趋势分析', '["行业研究"]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('MED060397', '样件交付跟踪', '[]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]'),

  ('MED060398', '投标技术支持', '[]', 'METHOD', NULL, '["JC-1IYFAEWJHR"]', 'MINED', 'SK060211', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 三电试验工程师（职位码: JC-1EZSLP6G2X）| 2026-11-29 | 编码区间 SK060239~MED060496 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES
  ('SK060239', '三电系统匹配标定', '["三电标定"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),


  ('SK060241', '续航与电耗目标管理', '["电耗目标"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060242', '整车EMC性能验证', '["EMC验证"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000007]'),


  ('SK060244', '充放电测试评价', '["充放电评价"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000008,990000009]'),
  ('SK060245', '整车OBD诊断策略', '["OBD诊断"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),


  ('SK060248', '高压线束与连接认知', '["高压线束"]', 'SKILL', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060249', '试验数据管理', '["试验数据记录"]', 'METHOD', NULL, '["JC-1EZSLP6G2X","JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),


  ('MED060399', '三电台架联调', '["台架联调"]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060400', '高低压电气检查', '["高压检查"]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('MED060401', '动力性经济性测试', '["电耗测试"]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('SK060402', '充电兼容性测试', '["充电测试"]', 'SKILL', NULL, '["JC-1EZSLP6G2X"]', 'STANDARD', 'SK060212', 3, 2, '[990000009,990000010]'),

  ('MED060403', '热平衡试验', '[]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('MED060404', '故障注入测试', '[]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('MED060405', '试验车布线改装', '["测试布线"]', 'METHOD', NULL, '["JC-1EZSLP6G2X"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('MED060495', '三电高压互锁测试', '[]', 'METHOD', NULL, '["JC-1EZSLP6G2X","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP060250 三电试验经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK060246', '新能源汽车测评规程', '["测评规程"]', 'SKILL', NULL, '["JC-130D632VV9","JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000007]'),


  ('SK060407', '电耗测评', '[]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060408', '充电速度测评', '["快充测评"]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),


  ('SK060410', '智能化测评认知', '["智能驾驶测评"]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('SK060411', '主观舒适测评', '[]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('MED060412', '测评报告与评分', '[]', 'METHOD', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('MED060413', '竞品测评对比', '[]', 'METHOD', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('EXP060414', '整车测评经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成10款以上新能源整车测评并输出报告"}', '["JC-130D632VV9"]', 'LLM_GEN', 'SK060212', 3, 2, NULL),

  ('MED060497', '整车防水涉水评价', '["涉水评价"]', 'METHOD', NULL, '["JC-130D632VV9"]', 'STANDARD', 'SK060212', 3, 2, '[990000007]'),

  ('SK060498', '低温续航与充电评价', '["冬季续航评价"]', 'SKILL', NULL, '["JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('SK060499', '续驶里程标注合规', '["里程标注合规"]', 'SKILL', NULL, '["JC-130D632VV9","JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000007]'),


COMMIT;
-- [REVIEW] EXP060414 整车测评经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED060415', '电控功能测评', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),


  ('SK060417', '通信一致性测试', '["一致性测试"]', 'SKILL', NULL, '["JC-15KKCR1DEV"]', 'STANDARD', 'SK060212', 3, 2, '[990000010]'),

  ('MED060418', '电压电流精度测试', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('MED060419', '极限工况测试', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('MED060420', '数据记录与回放', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),

  ('MED060421', '测评问题复测', '[]', 'METHOD', NULL, '["JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 整车三维热管理仿真工程师（职位码: JC-MZEEUEN1S）| 2026-11-29 | 编码区间 MED060422~MED060504 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED060423', '一维热仿真建模', '["KULI建模"]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060424', '三维CFD热仿真', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),


  ('MED060426', '热管理策略仿真', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060427', '仿真结果对标', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),


  ('MED060429', '热仿真报告输出', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060501', '仿真网格策略选择', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),


  ('MED060503', '鼓风机与压缩机匹配', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]'),
  ('MED060504', '乘员舱热舒适性仿真', '[]', 'METHOD', NULL, '["JC-MZEEUEN1S"]', 'MINED', 'SK060212', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 充电桩（职位码: GP-1D10YS3M95）| 2026-11-29 | 编码区间 SK060251~MED060508 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK060252', '充电桩结构与原理', '["充电桩原理"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060253', '充电安全防护', '["充电安全"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]'),


  ('SK060255', '充电设施运维规范', '["运维规范"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'STANDARD', 'SK060213', 3, 2, '[990000009,990000006]'),
  ('SK060256', '客户服务规范', '["服务规范"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A","GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('TOL060258', '运营平台使用', '["充电运营平台"]', 'TOOL', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A","GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060259', '充电场站构成认知', '["场站构成"]', 'SKILL', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('MED060430', '充电操作指引', '["客户充电指引"]', 'METHOD', NULL, '["GP-1D10YS3M95"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060431', '充电支付处理', '["扫码支付处理"]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060432', '充电异常处理', '["充电故障处理"]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060433', '桩端日常巡检', '["日常巡检"]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060434', '场站环境管理', '[]', 'METHOD', NULL, '["GP-1D10YS3M95"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060435', '应急处置与消防', '["消防应急"]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A"]', 'STANDARD', 'SK060213', 3, 2, '[990000006,990000009]'),

  ('EXP060436', '充电服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立值守场站3个月以上并处理常见故障"}', '["GP-1D10YS3M95"]', 'LLM_GEN', 'SK060213', 3, 2, NULL),
  ('MED060505', '充电桩调试与验收', '["场站验收"]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-1D4794GCOT","ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('MED060507', '充电排队与引导', '[]', 'METHOD', NULL, '["GP-1D10YS3M95"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060508', '场站安全巡查记录', '[]', 'METHOD', NULL, '["GP-1D10YS3M95","GP-UOQTWT61A"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]');


-- [REVIEW] EXP060436 充电服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 充电桩_电气工程师（职位码: GP-1D4794GCOT）| 2026-11-29 | 编码区间 SK060437~MED060520 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新13+复用10) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK060437', '充电功率模块设计', '["功率模块"]', 'SKILL', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060438', '桩体电气原理设计', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('MED060440', '计量与计费电路', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060441', '桩体安规设计', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]'),


  ('MED060443', '样机调试测试', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060444', '充电桩认证认知', '["CQC认证"]', 'SKILL', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('SK060510', '输入整流与PFC设计', '["PFC电路设计"]', 'SKILL', NULL, '["GP-1D4794GCOT","ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060511', '辅源与监控电路设计', '[]', 'METHOD', NULL, '["GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('MED060520', '桩体防雷与接地设计', '["防雷接地"]', 'METHOD', NULL, '["GP-1D4794GCOT","ZL-1QF2NC9V1Q"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]');
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('MED060445', '故障报修受理', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060446', '远程诊断与重启', '["远程运维"]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060447', '现场维修与换件', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060448', '备件与模块更换', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060449', '工单与SLA管理', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060450', '客户投诉处理', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060451', '巡检保养计划', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('EXP060452', '充电桩售后经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"处理过100单以上充电桩维修工单"}', '["GP-UOQTWT61A"]', 'LLM_GEN', 'SK060213', 3, 2, NULL),


  ('MED060514', '维修工时与费用结算', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060515', '售后回访与满意度', '[]', 'METHOD', NULL, '["GP-UOQTWT61A"]', 'MINED', 'SK060213', 3, 2, '[990000001]');


-- [REVIEW] EXP060452 充电桩售后经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 充电桩_销售（职位码: GP-1IPGRRQZBU）| 2026-11-29 | 编码区间 MED060453~MED060518 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED060453', '场站选址评估', '["选址评估"]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060454', '客户开发与拜访', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('MED060456', '商务谈判与投标', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060457', '合作分成模式设计', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('MED060459', '运营数据支持', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('EXP060460', '充电销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成3个以上场站销售签约"}', '["GP-1IPGRRQZBU"]', 'LLM_GEN', 'SK060213', 3, 2, NULL),


  ('MED060517', '融资与商业模式设计', '[]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('MED060518', '场站收益测算', '["投资回报测算"]', 'METHOD', NULL, '["GP-1IPGRRQZBU","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP060460 充电销售经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 充电桩设计（职位码: ZL-1QF2NC9V1Q）| 2026-11-29 | 编码区间 SK060461~SK060522 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新11+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK060462', '液冷超充系统设计', '["液冷超充"]', 'SKILL', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060463', '桩体结构设计', '[]', 'METHOD', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('MED060465', '防护与外观设计', '[]', 'METHOD', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('SK060466', 'V2G双向充电认知', '["V2G技术"]', 'SKILL', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('MED060468', '设计验证与认证测试', '[]', 'METHOD', NULL, '["ZL-1QF2NC9V1Q"]', 'STANDARD', 'SK060213', 3, 2, '[990000009]'),
  ('MED060519', '超充电缆液冷管理', '["液冷线缆"]', 'METHOD', NULL, '["ZL-1QF2NC9V1Q"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('SK060521', '有序充电调度认知', '["有序充电"]', 'SKILL', NULL, '["ZL-1QF2NC9V1Q","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),

  ('SK060522', '光储充一体化认知', '["光储充一体"]', 'SKILL', NULL, '["ZL-1QF2NC9V1Q","JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职位 重卡充电桩行业总监（职位码: JC-12ZAFGCHCN）| 2026-11-29 | 编码区间 MED060469~EXP060476 | 来源清单 [990000001] 新能源汽车三电与充电岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000008] GB 38031 动力蓄电池安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000009] GB/T 18487.1 电动汽车传导充电系统 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000010] GB/T 27930 充电机与BMS通信协议 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新8+复用17) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('MED060469', '重卡充换电市场分析', '[]', 'METHOD', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('SK060471', '换电模式认知', '["重卡换电"]', 'SKILL', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060472', '场站布局规划', '[]', 'METHOD', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


  ('MED060474', '生态合作与投资', '[]', 'METHOD', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),
  ('MED060475', '业务经营管理', '[]', 'METHOD', NULL, '["JC-12ZAFGCHCN"]', 'MINED', 'SK060213', 3, 2, '[990000001]'),


-- [REVIEW] EXP060476 行业总监管理经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+新能源汽车JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('EXP480087', '有电芯选型与电池包BMS标定协同经验', '["电芯选型经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上电池包项目电芯选型并协同BMS标定"}', '["51-PFD924TVC","JC-11OUEV063X"]', 'MINED', 'SK060210', 3, 2, '[998300001]'),

  ('EXP480088', '有电池包结构强度与振动验证经验', '["电池包结构验证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上电池包结构强度与振动验证并输出报告"}', '["JC-13HPVKQQEA","JC-197GM677G7"]', 'MINED', 'SK060210', 3, 2, '[998300001]'),

  ('EXP480089', '有电池热失控防护与安全测试经验', '["热失控防护经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导热失控防护设计或安全测试并通过法规要求"}', '["JC-10LA91E8HA","JC-1G3NQL8NAW"]', 'MINED', 'SK060210', 3, 2, '[998300001]'),

  ('EXP480090', '有电机电控标定与效率优化经验', '["电机电控标定经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上项目电机电控标定并实现效率指标优化"}', '["51-2OIU34592V","51-ROOQC0LR3"]', 'MINED', 'SK060211', 3, 2, '[998300001]'),

  ('EXP480091', '有多合一电驱总成集成开发经验', '["多合一电驱集成经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上多合一电驱总成集成开发并量产"}', '["JC-13LXJCSLZM","JC-1C9H56LSSM"]', 'MINED', 'SK060211', 3, 2, '[998300001]'),

  ('EXP480092', '有整车三电匹配与能量管理策略经验', '["三电匹配经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型三电匹配与能量管理策略标定"}', '["JC-1EZSLP6G2X","JC-130D632VV9"]', 'MINED', 'SK060212', 3, 2, '[998300001]'),

  ('EXP480093', '有新能源整车测评体系与场景评价经验', '["新能源整车测评经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与新能源整车测评体系建设并完成5款以上车型评价"}', '["JC-130D632VV9","JC-15KKCR1DEV"]', 'MINED', 'SK060212', 3, 2, '[998300001]'),


  ('EXP480095', '有充电桩运维与故障处置经验', '["充电桩运维经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理50台以上充电桩运维并实现故障处置及时率达标"}', '["GP-UOQTWT61A","GP-1D4794GCOT"]', 'MINED', 'SK060213', 3, 2, '[998300001]'),
  ('EXP480096', '有充电产品销售与场站客户经营经验', '["充电产品销售经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成充电产品销售目标并经营10个以上场站客户"}', '["GP-1IPGRRQZBU"]', 'MINED', 'SK060213', 3, 2, '[998300001]');


-- [REVIEW] EXP480087 有电芯选型与电池包BMS标定协同经验 待人工复核
-- [REVIEW] EXP480088 有电池包结构强度与振动验证经验 待人工复核


-- [REVIEW] EXP480090 有电机电控标定与效率优化经验 待人工复核
-- [REVIEW] EXP480091 有多合一电驱总成集成开发经验 待人工复核


-- [REVIEW] EXP480093 有新能源整车测评体系与场景评价经验 待人工复核
-- [REVIEW] EXP480094 有充电场站选址与建设运营经验 待人工复核


-- [REVIEW] EXP480096 有充电产品销售与场站客户经营经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
  ('EXP060292', '电性能测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过电池国标全项测试或等效认证测试"}', '["JC-197GM677G7"]', 'LLM_GEN', 'SK060210', 3, 2, NULL),
  ('EXP060476', '行业总监管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带领10人以上团队完成年度经营目标"}', '["JC-12ZAFGCHCN"]', 'LLM_GEN', 'SK060213', 3, 2, NULL);
-- [改名修正] 2026-11-30 修复波：本树 2 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
