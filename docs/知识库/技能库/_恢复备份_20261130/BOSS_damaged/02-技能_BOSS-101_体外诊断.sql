-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-101 体外诊断 技能树 | 2026-11-29 | N7 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+
-- =============================================================
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK151423~SK151428 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151423', '体外诊断行业技能域', '["体外诊断行业","IVD行业"]', 'SKILL', NULL, '["JC-1DVEZ7TL0M","JC-14GAUHYUKP","JC-156Z2NUY6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK151424', '试剂研发与工艺技能域', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M","JC-14GAUHYUKP","JC-156Z2NUY6"]', 'LLM_GEN', 'SK151423', 2, 2, NULL),
  ('SK151425', 'IVD生产技能域', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I","JC-15Z6YOVVHM","JC-113THAJN97"]', 'LLM_GEN', 'SK151423', 2, 2, NULL),
  ('SK151426', '医学检验应用技能域', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X","JC-1NHK5LV8DP","JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151423', 2, 2, NULL),
  ('SK151427', 'IVD产品与市场技能域', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151423', 2, 2, NULL),
  ('SK151428', '分子诊断与测序技能域', '[]', 'SKILL', NULL, '["JC-17KY37F75M","JC-1DQ1ZZDH3X","JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151423', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK151423 体外诊断行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151424 试剂研发与工艺技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151425 IVD生产技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151426 医学检验应用技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151427 IVD产品与市场技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151428 分子诊断与测序技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 试剂研发工程师（职位码: JC-1DVEZ7TL0M）| 2026-11-29 | 编码区间 SK151429~EXP151448 | 来源清单 [993000018] 体外诊断试剂注册与备案管理办法 | 国家市场监督管理总局令第48号 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151429', '试剂配方开发', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),
  ('SK151430', '体外诊断试剂配方设计', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'MINED', 'SK151429', 4, 2, '[993000018]'),
  ('SK151431', '校准品与质控品开发', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),
  ('SK151432', '血气电解质检测原理应用', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),
  ('SK151433', '离子选择电极技术应用', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),
  ('SK151434', '试剂缓冲体系与稳定剂优化', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),
  ('SK151435', '原料筛选与供应商评估', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),
  ('SK151436', '检测方法学调研', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),
  ('SK151437', '试剂瓶包材适配性研究', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),
  ('SK151438', '试剂性能验证', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),
  ('SK151439', '抗干扰实验设计', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),
  ('SK151440', '精密度与准确度评价', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),
  ('SK151441', '线性范围与参考区间建立', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),
  ('SK151442', '临床比对试验设计', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),
  ('SK151443', '试剂稳定性研究', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),
  ('SK151444', '分析性能规格制定', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'MINED', 'SK151438', 4, 2, '[993000018]'),
  ('SK151445', '竞品试剂测试分析', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),
  ('SK151446', '注册检验样品支持', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),
  ('SK151447', '成本优化与规模化考量', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),
  ('EXP151448', '有试剂研发到上市全流程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整主导过一个体外诊断试剂品种从配方到获批"}', '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151429 试剂配方开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151431 校准品与质控品开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151432 血气电解质检测原理应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151433 离子选择电极技术应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151434 试剂缓冲体系与稳定剂优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151435 原料筛选与供应商评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151436 检测方法学调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151437 试剂瓶包材适配性研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151438 试剂性能验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151439 抗干扰实验设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151440 精密度与准确度评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151441 线性范围与参考区间建立 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151442 临床比对试验设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151443 试剂稳定性研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151445 竞品试剂测试分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151446 注册检验样品支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151447 成本优化与规模化考量 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151448 有试剂研发到上市全流程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 体外生物学研究员（职位码: JC-14GAUHYUKP）| 2026-11-29 | 编码区间 SK151449~EXP151468 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151449', '免疫检测研发', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),
  ('SK151450', '抗原抗体配对筛选', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),
  ('SK151451', '酶联免疫吸附试验开发', '["ELISA开发"]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),
  ('SK151452', '化学发光免疫分析开发', '["CLIA体系"]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),
  ('SK151453', '胶体金与层析平台开发', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),
  ('SK151454', '包被与标记工艺开发', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),
  ('SK151455', '反应体系与温育参数优化', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),
  ('SK151456', '传染病标志物检测开发', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),
  ('SK151457', '肿瘤标志物检测开发', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),
  ('SK151458', '原材料批间差控制', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),
  ('SK151459', '生物学评价与实验', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),
  ('SK151460', '临床敏感性与特异性评估', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),
  ('SK151461', '单克隆抗体制备协作', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),
  ('SK151462', '重组蛋白表达与纯化', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),
  ('SK151463', '细胞株转染与表达验证', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),
  ('SK151464', '中试放大支持', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),
  ('SK151465', '生物安全柜操作与防护', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'MINED', 'SK151459', 4, 2, '[993000009]'),
  ('SK151466', '细胞培养无菌操作', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),
  ('SK151467', '实验仪器校准与维护', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),
  ('EXP151468', '有免疫检测平台开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成一个免疫检测项目从配对到定型"}', '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151449 免疫检测研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151450 抗原抗体配对筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151451 酶联免疫吸附试验开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151452 化学发光免疫分析开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151453 胶体金与层析平台开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151454 包被与标记工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151455 反应体系与温育参数优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151456 传染病标志物检测开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151457 肿瘤标志物检测开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151458 原材料批间差控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151459 生物学评价与实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151460 临床敏感性与特异性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151461 单克隆抗体制备协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151462 重组蛋白表达与纯化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151463 细胞株转染与表达验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151464 中试放大支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151466 细胞培养无菌操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151467 实验仪器校准与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151468 有免疫检测平台开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 体外细胞生物学研究员（职位码: JC-156Z2NUY6）| 2026-11-29 | 编码区间 SK151469~EXP151490 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151469', '细胞模型构建', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),
  ('SK151470', '原代细胞分离与培养', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),
  ('SK151471', '细胞系复苏冻存与培养管理', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),
  ('SK151472', '培养基与血清筛选', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),
  ('SK151473', '细胞转染与稳株构建', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),
  ('SK151474', '细胞库管理与记录', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),
  ('SK151475', '无菌操作与污染防控', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'MINED', 'SK151469', 4, 2, '[993000009]'),
  ('SK151476', '细胞功能实验', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),
  ('SK151477', '细胞增殖与活性检测', '["MTT CCK8检测"]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151478', '细胞凋亡与周期分析', '["流式凋亡分析"]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151479', '细胞迁移与侵袭实验', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151480', '共培养与共定位实验', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151481', '免疫荧光染色', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151482', '流式细胞术操作与设门', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151483', '药物细胞毒性评价', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151484', '细胞模型药效筛选支持', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151485', '显微成像与图像分析', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151486', '实验方案设计与执行', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151487', '数据整理与图表呈现', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('SK151488', '实验耗材与试剂管理', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),
  ('SK151489', '体外生物学文献跟踪', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),
  ('EXP151490', '有独立细胞实验体系经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立建立并维护两种以上细胞实验体系"}', '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151469 细胞模型构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151470 原代细胞分离与培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151471 细胞系复苏冻存与培养管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151472 培养基与血清筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151473 细胞转染与稳株构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151474 细胞库管理与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151476 细胞功能实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151477 细胞增殖与活性检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151478 细胞凋亡与周期分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151479 细胞迁移与侵袭实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151480 共培养与共定位实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151481 免疫荧光染色 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151482 流式细胞术操作与设门 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151483 药物细胞毒性评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151484 细胞模型药效筛选支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151485 显微成像与图像分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151486 实验方案设计与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151487 数据整理与图表呈现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151488 实验耗材与试剂管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151489 体外生物学文献跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151490 有独立细胞实验体系经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 试剂工艺工程师（职位码: JC-19I2ST2F2I）| 2026-11-29 | 编码区间 SK151491~EXP151508 | 来源清单 | 覆盖: 23条(新18+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151491', '试剂工艺开发', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),
  ('SK151492', '试剂生产工艺设计', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151493', '冻干工艺开发', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151494', '液体试剂混配工艺', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151495', '灌装与分装工艺', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151496', '包被工艺参数优化', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151497', '标记物偶联工艺', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151498', '批间一致性控制', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151499', '关键工序控制点设定', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151500', '中间品质量控制标准', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151501', '自动化生产设备选型', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151502', '工艺放大与验证', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),
  ('SK151503', '工艺验证方案执行', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL),
  ('SK151504', '瓶装与包材相容性验证', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL),
  ('SK151505', '试剂储存条件验证', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL),
  ('SK151506', '开封稳定性验证', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL),
  ('SK151507', '环境与清洁规程执行', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL),
  ('EXP151508', '有试剂工艺放大验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过一个试剂品种工艺放大并通过工艺验证"}', '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151491 试剂工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151492 试剂生产工艺设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151493 冻干工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151494 液体试剂混配工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151495 灌装与分装工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151496 包被工艺参数优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151497 标记物偶联工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151498 批间一致性控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151499 关键工序控制点设定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151500 中间品质量控制标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151501 自动化生产设备选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151502 工艺放大与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151503 工艺验证方案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151504 瓶装与包材相容性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151505 试剂储存条件验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151506 开封稳定性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151507 环境与清洁规程执行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151508 有试剂工艺放大验证经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 试剂生产技术员（职位码: JC-15Z6YOVVHM）| 2026-11-29 | 编码区间 SK151509~EXP151522 | 来源清单 | 覆盖: 22条(新14+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151509', '试剂生产操作', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),
  ('SK151510', '试剂称量与配料操作', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151511', '溶液配制与pH调节', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151512', '灌装分装操作', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151513', '贴标喷码与包装操作', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151514', '冻干上料与出料操作', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151515', '批生产记录填写', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151516', '物料领用与核对', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151517', '成品入库与批次管理', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151518', '防静电与防爆操作规范', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151519', '生产现场管理', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),
  ('SK151520', '生产异常应急处理', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151519', 4, 2, NULL),
  ('SK151521', '5S现场管理执行', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151519', 4, 2, NULL),
  ('EXP151522', '有试剂生产多工序轮岗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在试剂车间完成三个以上工序独立顶岗轮训"}', '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151509 试剂生产操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151510 试剂称量与配料操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151511 溶液配制与pH调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151512 灌装分装操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151513 贴标喷码与包装操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151514 冻干上料与出料操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151515 批生产记录填写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151516 物料领用与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151517 成品入库与批次管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151518 防静电与防爆操作规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151519 生产现场管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151520 生产异常应急处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151521 5S现场管理执行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151522 有试剂生产多工序轮岗经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 试剂生产与设备维修工程师（职位码: JC-113THAJN97）| 2026-11-29 | 编码区间 SK151523~EXP151543 | 来源清单 | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151523', '设备维修管理', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),
  ('SK151524', '试剂生产设备维修', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151525', '灌装线故障诊断与维修', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151526', '冻干机维护与保养', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151527', '水系统与压缩机维护', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151528', '电气与PLC故障处理', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151529', '机械传动与密封维修', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151530', '设备预防性维护计划', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151531', '备件管理与台账', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151532', '故障应急预案制定', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151533', '设备巡检制度执行', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151534', '设备改进与验证', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),
  ('SK151535', '设备验证与再验证支持', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
  ('SK151536', '设备改造与效率提升', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
  ('SK151537', '传感器与计量器具校准', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
  ('SK151538', '新设备安装调试', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
  ('SK151539', '洁净设备维护规范', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
  ('SK151540', '设备操作培训', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
  ('SK151541', '能耗与运行成本优化', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
  ('SK151542', '零部件国产化替代', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
  ('EXP151543', '有生产设备维修管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责生产线设备维修管理一年以上"}', '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151523 设备维修管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151524 试剂生产设备维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151525 灌装线故障诊断与维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151526 冻干机维护与保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151527 水系统与压缩机维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151528 电气与PLC故障处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151529 机械传动与密封维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151530 设备预防性维护计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151531 备件管理与台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151532 故障应急预案制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151533 设备巡检制度执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151534 设备改进与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151535 设备验证与再验证支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151536 设备改造与效率提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151537 传感器与计量器具校准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151538 新设备安装调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151539 洁净设备维护规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151540 设备操作培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151541 能耗与运行成本优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151542 零部件国产化替代 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151543 有生产设备维修管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 微生物技术员（职位码: JC-11PKHMFTHL）| 2026-11-29 | 编码区间 SK151544~EXP151565 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151544', '微生物检验', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),
  ('SK151545', '微生物限度检查', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151546', '菌落总数与霉菌酵母计数', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151547', '细菌内毒素检查', '["鲎试验"]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151548', '无菌检查法操作', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151549', '检验方法适用性试验', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151550', '消毒灭菌效果验证', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151551', '水系统微生物监测', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151552', '环境监测采样与培养', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151553', '检验记录与结果判读', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151554', '菌种管理', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),
  ('SK151555', '培养基制备与灵敏度检查', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151556', '阳性对照与菌株传代管理', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151557', '菌种库建立与保藏', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151558', '污染菌分离与纯化', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151559', '染菌调查与溯源', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151560', '微生物鉴定与药敏协作', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151561', '实验室生物安全管理', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'MINED', 'SK151554', 4, 2, '[993000009]'),
  ('SK151562', '生物安全柜操作', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151563', '感染性废弃物高压灭菌处理', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151564', '培养箱与灭菌器维护', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('EXP151565', '有微生物检验与菌种管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担微生物检验与菌种管理一年以上"}', '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151544 微生物检验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151545 微生物限度检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151546 菌落总数与霉菌酵母计数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151547 细菌内毒素检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151548 无菌检查法操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151549 检验方法适用性试验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151550 消毒灭菌效果验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151551 水系统微生物监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151552 环境监测采样与培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151553 检验记录与结果判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151554 菌种管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151555 培养基制备与灵敏度检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151556 阳性对照与菌株传代管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151557 菌种库建立与保藏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151558 污染菌分离与纯化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151559 染菌调查与溯源 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151560 微生物鉴定与药敏协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151562 生物安全柜操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151563 感染性废弃物高压灭菌处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151564 培养箱与灭菌器维护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151565 有微生物检验与菌种管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 临床应用培训专员（职位码: JC-10IJUUPH2X）| 2026-11-29 | 编码区间 SK151566~EXP151588 | 来源清单 [993000019] 医疗机构临床实验室管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151566', '产品应用培训', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151567', 'IVD产品临床应用培训设计', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),
  ('SK151568', '检测原理与临床意义培训', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),
  ('SK151569', '仪器操作培训交付', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),
  ('SK151570', '客户现场装机培训', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),
  ('SK151571', '培训课件与手册开发', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),
  ('SK151572', '培训效果考核体系', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),
  ('SK151573', '线上培训直播执行', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),
  ('SK151574', '区域客户巡访计划', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),
  ('SK151575', '检验质量指导', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151576', '室间质评与室内质控指导', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'MINED', 'SK151575', 4, 2, '[993000019]'),
  ('SK151577', '检测系统性能验证指导', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151575', 4, 2, NULL),
  ('SK151578', '样本采集与运输规范指导', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151575', 4, 2, NULL),
  ('SK151579', '检测结果解读支持', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151575', 4, 2, NULL),
  ('SK151580', '疑难样本复检指导', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151575', 4, 2, NULL),
  ('SK151581', '客户支持', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151582', '临床科室沟通与答疑', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151581', 4, 2, NULL),
  ('SK151583', '新客户开机与验收支持', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151581', 4, 2, NULL),
  ('SK151584', '客户满意度与培训反馈收集', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151581', 4, 2, NULL),
  ('SK151585', '学术会议演讲支持', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151581', 4, 2, NULL),
  ('SK151586', '产品缺陷与改进反馈收集', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151581', 4, 2, NULL),
  ('SK151587', '竞品应用对比知识', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151581', 4, 2, NULL),
  ('EXP151588', '有IVD应用培训或检验科经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"培训交付覆盖医院客户三十家以上"}', '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151566 产品应用培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151567 IVD产品临床应用培训设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151568 检测原理与临床意义培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151569 仪器操作培训交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151570 客户现场装机培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151571 培训课件与手册开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151572 培训效果考核体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151573 线上培训直播执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151574 区域客户巡访计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151575 检验质量指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151577 检测系统性能验证指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151578 样本采集与运输规范指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151579 检测结果解读支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151580 疑难样本复检指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151581 客户支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151582 临床科室沟通与答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151583 新客户开机与验收支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151584 客户满意度与培训反馈收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151585 学术会议演讲支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151586 产品缺陷与改进反馈收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151587 竞品应用对比知识 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151588 有IVD应用培训或检验科经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 实验室检验技师（职位码: JC-1NHK5LV8DP）| 2026-11-29 | 编码区间 SK151589~EXP151609 | 来源清单 [993000019] 医疗机构临床实验室管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000020] CNAS-CL02 医学实验室质量和能力认可准则 | 中国合格评定国家认可委员会 | https://www.cnas.org.cn/ [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 23条(新21+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151589', '临床检验操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151590', '血常规检测操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),
  ('SK151591', '生化检测操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),
  ('SK151592', '免疫检测操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),
  ('SK151593', '尿液与粪便常规检验', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),
  ('SK151594', '凝血检测操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),
  ('SK151595', '血气分析操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),
  ('SK151596', '标本采集接收与前处理', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),
  ('SK151597', '标本拒收标准执行', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),
  ('SK151598', '检验质量管理', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151599', '室内质量控制执行', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'MINED', 'SK151598', 4, 2, '[993000019]'),
  ('SK151600', '室间质评参加与回报', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'MINED', 'SK151598', 4, 2, '[993000020]'),
  ('SK151601', '异常结果复查与危急值报告', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),
  ('SK151602', '检验报告审核与发放', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),
  ('SK151603', '仪器日常保养与校准', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),
  ('SK151604', '检验仪器故障初步处理', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),
  ('SK151605', '试剂与耗材库存管理', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),
  ('SK151606', '新项目开展准备', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),
  ('SK151607', '检验与临床沟通', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),
  ('SK151608', '生物安全与职业暴露防护', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'MINED', 'SK151598', 4, 2, '[993000009]'),
  ('EXP151609', '有多岗位临床检验轮转经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成临检生化免疫三个以上岗位独立顶岗"}', '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151589 临床检验操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151590 血常规检测操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151591 生化检测操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151592 免疫检测操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151593 尿液与粪便常规检验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151594 凝血检测操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151595 血气分析操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151596 标本采集接收与前处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151597 标本拒收标准执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151598 检验质量管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151601 异常结果复查与危急值报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151602 检验报告审核与发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151603 仪器日常保养与校准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151604 检验仪器故障初步处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151605 试剂与耗材库存管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151606 新项目开展准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151607 检验与临床沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151609 有多岗位临床检验轮转经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 检验技师（职位码: JC-1Y6GTFCO68）| 2026-11-29 | 编码区间 SK151610~EXP151632 | 来源清单 [993000019] 医疗机构临床实验室管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151610', '亚专业检验技术', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151611', '血型检测操作', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151612', '交叉配血检验', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151613', '输血前传染病筛查检测', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151614', '微生物培养与鉴定操作', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151615', '药敏试验操作', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151616', '分子检测PCR操作', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151617', '血栓与止血检测', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151618', '细胞形态学镜检', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151619', '寄生虫检验', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151620', '体液细胞计数', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151621', 'POCT即时检测管理', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'MINED', 'SK151610', 4, 2, '[993000019]'),
  ('SK151622', '检验流程与质控', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151623', '检测报告双审核执行', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),
  ('SK151624', '检验前中后质量控制', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),
  ('SK151625', '室内质控图绘制与失控处理', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),
  ('SK151626', '检测仪具校准与性能验证', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),
  ('SK151627', '检验数据录入与LIS维护', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),
  ('SK151628', '急诊标本优先处理', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),
  ('SK151629', '值班与夜班检验', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),
  ('SK151630', '传染病检测生物安全防护', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'MINED', 'SK151622', 4, 2, '[993000009]'),
  ('SK151631', '检验新方法验证参与', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('EXP151632', '有临床检验综合岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担临床检验综合岗位含夜班一年以上"}', '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151610 亚专业检验技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151611 血型检测操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151612 交叉配血检验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151613 输血前传染病筛查检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151614 微生物培养与鉴定操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151615 药敏试验操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151616 分子检测PCR操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151617 血栓与止血检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151618 细胞形态学镜检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151619 寄生虫检验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151620 体液细胞计数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151622 检验流程与质控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151623 检测报告双审核执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151624 检验前中后质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151625 室内质控图绘制与失控处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151626 检测仪具校准与性能验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151627 检验数据录入与LIS维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151628 急诊标本优先处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151629 值班与夜班检验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151631 检验新方法验证参与 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151632 有临床检验综合岗位经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 临床病理技术员（职位码: JC-22MT49C81S）| 2026-11-29 | 编码区间 SK151633~EXP151654 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151633', '病理制片技术', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151634', '病理标本接收与核对', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151635', '组织固定与脱水处理', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151636', '石蜡包埋与切片', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151637', 'HE染色操作', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151638', '特殊染色操作', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151639', '免疫组化染色操作', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151640', '冰冻切片技术', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151641', '细胞学制片', '["液基制片"]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151642', '取材记录与核对', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151643', '染色质量评价与改进', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151644', '分子病理样本前处理', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151645', '病理技术与质控', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151646', '组织处理机与染色机维护', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),
  ('SK151647', '玻片归档与蜡块管理', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),
  ('SK151648', '病理质控与室内质控', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),
  ('SK151649', '病理废液与标本处理', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),
  ('SK151650', '病理技术SOP执行', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),
  ('SK151651', '病理设备日检保养', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),
  ('SK151652', '疑难标本处理协作', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),
  ('SK151653', '病理与诊断医生沟通', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),
  ('EXP151654', '有病理制片与染色技术经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成制片染色全流程并年制片量三千张以上"}', '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151633 病理制片技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151634 病理标本接收与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151635 组织固定与脱水处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151636 石蜡包埋与切片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151637 HE染色操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151638 特殊染色操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151639 免疫组化染色操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151640 冰冻切片技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151641 细胞学制片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151642 取材记录与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151643 染色质量评价与改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151644 分子病理样本前处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151645 病理技术与质控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151646 组织处理机与染色机维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151647 玻片归档与蜡块管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151648 病理质控与室内质控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151649 病理废液与标本处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151650 病理技术SOP执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151651 病理设备日检保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151652 疑难标本处理协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151653 病理与诊断医生沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151654 有病理制片与染色技术经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 IVD产品经理（职位码: JC-1U7BHVL3RR）| 2026-11-29 | 编码区间 SK151655~EXP151674 | 来源清单 [993000018] 体外诊断试剂注册与备案管理办法 | 国家市场监督管理总局令第48号 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151655', 'IVD产品规划', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151427', 3, 2, NULL),
  ('SK151656', 'IVD市场与竞品分析', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),
  ('SK151657', '产品路线图规划', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),
  ('SK151658', '注册策略配合', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'MINED', 'SK151655', 4, 2, '[993000018]'),
  ('SK151659', '仪器试剂联动销售策略', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),
  ('SK151660', '临床需求与科室调研', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),
  ('SK151661', '产品迭代优先级管理', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),
  ('SK151662', '竞品对比测试组织', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),
  ('SK151663', '国际市场准入调研', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),
  ('SK151664', '上市与生命周期', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151427', 3, 2, NULL),
  ('SK151665', '产品命名与说明书审核', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('SK151666', '上市推广材料制作', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('SK151667', '学术推广计划', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('SK151668', 'KOL与专家共识参与', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('SK151669', '带量采购与挂网应对', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('SK151670', '产品培训体系搭建', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('SK151671', '客户反馈闭环管理', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('SK151672', '销售赋能与答疑', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('SK151673', '产品数据看板与复盘', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('EXP151674', '有IVD产品管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理过一个IVD产品线完整年度周期"}', '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151655 IVD产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151656 IVD市场与竞品分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151657 产品路线图规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151659 仪器试剂联动销售策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151660 临床需求与科室调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151661 产品迭代优先级管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151662 竞品对比测试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151663 国际市场准入调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151664 上市与生命周期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151665 产品命名与说明书审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151666 上市推广材料制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151667 学术推广计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151668 KOL与专家共识参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151669 带量采购与挂网应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151670 产品培训体系搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151671 客户反馈闭环管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151672 销售赋能与答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151673 产品数据看板与复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151674 有IVD产品管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 分子诊断产品开发工程师（职位码: JC-17KY37F75M）| 2026-11-29 | 编码区间 SK151675~EXP151696 | 来源清单 [993000018] 体外诊断试剂注册与备案管理办法 | 国家市场监督管理总局令第48号 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151675', '分子检测开发', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151676', '核酸提取方法开发', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151677', '引物探针设计与筛选', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151678', 'qPCR检测体系开发', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151679', '等温扩增技术应用', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151680', '基因Panel设计开发', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151681', '数字PCR技术开发', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151682', '质控品与参考品制备', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151683', '阴阳性质控体系设计', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151684', '核酸污染防控体系', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151685', '分子诊断注册检验配合', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'MINED', 'SK151675', 4, 2, '[993000018]'),
  ('SK151686', '国家参考品溯源', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151687', '性能验证与转移', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151688', '分析敏感性特异性验证', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151687', 4, 2, NULL),
  ('SK151689', '重复性验证', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151687', 4, 2, NULL),
  ('SK151690', '抗干扰与交叉反应验证', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151687', 4, 2, NULL),
  ('SK151691', '临床样本比对评估', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151687', 4, 2, NULL),
  ('SK151692', '技术转移与放大支持', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151687', 4, 2, NULL),
  ('SK151693', '实验室信息系统对接设计', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151687', 4, 2, NULL),
  ('SK151694', '试剂盒冻干与稳定化', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151695', '文献与指南跟踪', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('EXP151696', '有分子诊断试剂开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成一个分子诊断检测项目从开发到性能验证"}', '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151675 分子检测开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151676 核酸提取方法开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151677 引物探针设计与筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151678 qPCR检测体系开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151679 等温扩增技术应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151680 基因Panel设计开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151681 数字PCR技术开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151682 质控品与参考品制备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151683 阴阳性质控体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151684 核酸污染防控体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151686 国家参考品溯源 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151687 性能验证与转移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151688 分析敏感性特异性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151689 重复性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151690 抗干扰与交叉反应验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151691 临床样本比对评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151692 技术转移与放大支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151693 实验室信息系统对接设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151694 试剂盒冻干与稳定化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151695 文献与指南跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151696 有分子诊断试剂开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 测序技术员（职位码: JC-1DQ1ZZDH3X）| 2026-11-29 | 编码区间 SK151697~EXP151718 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151697', '测序实验操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151698', '样本接收与登记', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),
  ('SK151699', '核酸提取操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),
  ('SK151700', '文库构建操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),
  ('SK151701', '上机测序操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),
  ('SK151702', '混样与池化操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),
  ('SK151703', '测序质量控制', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),
  ('SK151704', '数据交付前质检', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),
  ('SK151705', '失败批次分析与重测', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),
  ('SK151706', '新样本类型方法适配', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),
  ('SK151707', '测序实验室管理', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151708', '测序仪日常维护', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),
  ('SK151709', '试剂库存管理', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),
  ('SK151710', '污染防控与清洁操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),
  ('SK151711', '实验记录与样本追踪', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),
  ('SK151712', 'SOP执行与优化', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),
  ('SK151713', '室间质评样本处理', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),
  ('SK151714', '生物安全防护', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'MINED', 'SK151707', 4, 2, '[993000009]'),
  ('SK151715', '高通量排产协作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),
  ('SK151716', '耗材与试剂领用管理', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),
  ('SK151717', '交接班与进度汇报', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),
  ('EXP151718', '有测序实验全流程操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成从提取到上机的全流程操作五百个样本以上"}', '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151697 测序实验操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151698 样本接收与登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151699 核酸提取操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151700 文库构建操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151701 上机测序操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151702 混样与池化操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151703 测序质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151704 数据交付前质检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151705 失败批次分析与重测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151706 新样本类型方法适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151707 测序实验室管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151708 测序仪日常维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151709 试剂库存管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151710 污染防控与清洁操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151711 实验记录与样本追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151712 SOP执行与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151713 室间质评样本处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151715 高通量排产协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151716 耗材与试剂领用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151717 交接班与进度汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151718 有测序实验全流程操作经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 NGS助理研究员（职位码: JC-1SM4HQX8P1）| 2026-11-29 | 编码区间 SK151719~EXP151738 | 来源清单 | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151719', 'NGS方法研究', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151720', 'NGS实验方案设计', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),
  ('SK151721', '靶向捕获方法优化', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),
  ('SK151722', '建库效率与产出优化', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),
  ('SK151723', '测序平台参数评估', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),
  ('SK151724', '变异检出验证实验', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),
  ('SK151725', '阳性与阴性对照设计', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),
  ('SK151726', '新方法学验证', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),
  ('SK151727', '仪器与试剂选型测试', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),
  ('SK151728', '多组学技术学习应用', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),
  ('SK151729', '研究支持与输出', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151730', '生信分析流程协作', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),
  ('SK151731', '实验数据整理与报告', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),
  ('SK151732', '方法学文献调研', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),
  ('SK151733', '室内质控体系参与', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),
  ('SK151734', '样本库与数据管理', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),
  ('SK151735', '学术会议墙报与汇报', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),
  ('SK151736', '团队会议与项目协作', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),
  ('SK151737', '行业技术趋势跟踪', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),
  ('EXP151738', '有NGS方法开发或验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与完成一个NGS检测方法开发或完整的分析性能验证"}', '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151719 NGS方法研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151720 NGS实验方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151721 靶向捕获方法优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151722 建库效率与产出优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151723 测序平台参数评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151724 变异检出验证实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151725 阳性与阴性对照设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151726 新方法学验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151727 仪器与试剂选型测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151728 多组学技术学习应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151729 研究支持与输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151730 生信分析流程协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151731 实验数据整理与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151732 方法学文献调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151733 室内质控体系参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151734 样本库与数据管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151735 学术会议墙报与汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151736 团队会议与项目协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151737 行业技术趋势跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151738 有NGS方法开发或验证经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 测序生产主管（职位码: JC-24ZXIRNW9A）| 2026-11-29 | 编码区间 SK151739~EXP151760 | 来源清单 | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151739', '生产计划管理', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151740', '测序生产排产计划', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),
  ('SK151741', '批次产能与瓶颈管理', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),
  ('SK151742', '生产人员排班与培训', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),
  ('SK151743', '客户订单与样本核对', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),
  ('SK151744', '产能扩充与外包协作', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),
  ('SK151745', '月度生产报告', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),
  ('SK151746', '跨部门交付协调', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),
  ('SK151747', '质量交付', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151748', '生产SOP与岗位认证', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),
  ('SK151749', '批次质量与交付准时率管理', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),
  ('SK151750', '失败批次重测决策', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),
  ('SK151751', '生产异常上报与处置', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),
  ('SK151752', '质量事故复盘改进', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),
  ('SK151753', '精益改进项目推行', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),
  ('SK151754', '成本与安全', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151755', '生产成本与耗材控制', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151754', 4, 2, NULL),
  ('SK151756', '设备产能与维护计划', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151754', 4, 2, NULL),
  ('SK151757', '数据信息安全与权限管理', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151754', 4, 2, NULL),
  ('SK151758', '安全生产与环境管理', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151754', 4, 2, NULL),
  ('SK151759', '客户沟通与交付界面', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),
  ('EXP151760', '有测序实验室生产管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理测序生产团队一年以上并达成交付准时率目标"}', '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151739 生产计划管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151740 测序生产排产计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151741 批次产能与瓶颈管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151742 生产人员排班与培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151743 客户订单与样本核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151744 产能扩充与外包协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151745 月度生产报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151746 跨部门交付协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151747 质量交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151748 生产SOP与岗位认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151749 批次质量与交付准时率管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151750 失败批次重测决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151751 生产异常上报与处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151752 质量事故复盘改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151753 精益改进项目推行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151754 成本与安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151755 生产成本与耗材控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151756 设备产能与维护计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151757 数据信息安全与权限管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151758 安全生产与环境管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151759 客户沟通与交付界面 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151760 有测序实验室生产管理经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+体外诊断JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-101 体外诊断 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480047~EXP480054 | 来源清单 [998300001] | 覆盖: 试剂研发工艺/IVD生产/医学检验应用/IVD产品市场/分子诊断测序 5 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP151543 无行业限定通用词已列违规清单
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480047', '有抗体对筛选与原料制备经验', '["抗体对筛选经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成2对以上抗体对筛选并交付批原料"}', '["JC-14GAUHYUKP","JC-1DVEZ7TL0M"]', 'MINED', 'SK151424', 3, 2, '[998300001]'),
  ('EXP480048', '有试剂冻干或干燥工艺开发经验', '["试剂冻干工艺经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上试剂冻干或干燥工艺开发并放大验证"}', '["JC-19I2ST2F2I"]', 'MINED', 'SK151424', 3, 2, '[998300001]'),
  ('EXP480049', '有IVD批间差控制与放行检验经验', '["批间差控制经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导批次放行检验并控制批间差满足性能指标满1年"}', '["JC-15Z6YOVVHM","JC-24ZXIRNW9A"]', 'MINED', 'SK151425', 3, 2, '[998300001]'),
  ('EXP480050', '有检验科装机培训与售后支持经验', '["检验科装机培训经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成20家以上检验科装机培训与售后支持"}', '["JC-10IJUUPH2X"]', 'MINED', 'SK151426', 3, 2, '[998300001]'),
  ('EXP480051', '有室间质评与性能验证支持经验', '["室间质评支持经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支持客户通过1轮以上室间质评并完成性能验证"}', '["JC-1NHK5LV8DP","JC-10IJUUPH2X"]', 'MINED', 'SK151426', 3, 2, '[998300001]'),
  ('EXP480052', '有IVD注册检验与型式检验跟进经验', '["注册检验跟进经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"跟进2个以上产品注册检验或型式检验并获报告"}', '["JC-1U7BHVL3RR"]', 'MINED', 'SK151427', 3, 2, '[998300001]'),
  ('EXP480053', '有qPCR体系优化与引物探针设计经验', '["qPCR体系优化经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立设计引物探针并完成qPCR体系优化3个以上靶标"}', '["JC-17KY37F75M"]', 'MINED', 'SK151428', 3, 2, '[998300001]'),
  ('EXP480054', '有高通量测序数据质控经验', '["测序数据质控经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行测序数据质控流程满1年且交付合格率达标"}', '["JC-1DQ1ZZDH3X","JC-1SM4HQX8P1"]', 'MINED', 'SK151428', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480047 有抗体对筛选与原料制备经验 待人工复核
-- [REVIEW] EXP480048 有试剂冻干或干燥工艺开发经验 待人工复核
-- [REVIEW] EXP480049 有IVD批间差控制与放行检验经验 待人工复核
-- [REVIEW] EXP480050 有检验科装机培训与售后支持经验 待人工复核
-- [REVIEW] EXP480051 有室间质评与性能验证支持经验 待人工复核
-- [REVIEW] EXP480052 有IVD注册检验与型式检验跟进经验 待人工复核
-- [REVIEW] EXP480053 有qPCR体系优化与引物探针设计经验 待人工复核
-- [REVIEW] EXP480054 有高通量测序数据质控经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-101 体外诊断 技能树 | 2026-11-29 | N7 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+

-- =============================================================

-- BATCH: 行业 BOSS-101 体外诊断 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK151423~SK151428 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK151424', '试剂研发与工艺技能域', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M","JC-14GAUHYUKP","JC-156Z2NUY6"]', 'LLM_GEN', 'SK151423', 2, 2, NULL),
  ('SK151425', 'IVD生产技能域', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I","JC-15Z6YOVVHM","JC-113THAJN97"]', 'LLM_GEN', 'SK151423', 2, 2, NULL),


  ('SK151427', 'IVD产品与市场技能域', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151423', 2, 2, NULL),
  ('SK151428', '分子诊断与测序技能域', '[]', 'SKILL', NULL, '["JC-17KY37F75M","JC-1DQ1ZZDH3X","JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151423', 2, 2, NULL);


-- [REVIEW] SK151423 体外诊断行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151424 试剂研发与工艺技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151425 IVD生产技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151426 医学检验应用技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151427 IVD产品与市场技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151428 分子诊断与测序技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-101 体外诊断 × 职位 试剂研发工程师（职位码: JC-1DVEZ7TL0M）| 2026-11-29 | 编码区间 SK151429~EXP151448 | 来源清单 [993000018] 体外诊断试剂注册与备案管理办法 | 国家市场监督管理总局令第48号 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151429', '试剂配方开发', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),

  ('SK151430', '体外诊断试剂配方设计', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'MINED', 'SK151429', 4, 2, '[993000018]'),

  ('SK151431', '校准品与质控品开发', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),


  ('SK151433', '离子选择电极技术应用', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),
  ('SK151434', '试剂缓冲体系与稳定剂优化', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),


  ('SK151436', '检测方法学调研', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),
  ('SK151437', '试剂瓶包材适配性研究', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL),


  ('SK151439', '抗干扰实验设计', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),
  ('SK151440', '精密度与准确度评价', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),


  ('SK151442', '临床比对试验设计', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),
  ('SK151443', '试剂稳定性研究', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),


  ('SK151445', '竞品试剂测试分析', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),
  ('SK151446', '注册检验样品支持', '[]', 'SKILL', NULL, '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151438', 4, 2, NULL),


  ('EXP151448', '有试剂研发到上市全流程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整主导过一个体外诊断试剂品种从配方到获批"}', '["JC-1DVEZ7TL0M"]', 'LLM_GEN', 'SK151429', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK151431 校准品与质控品开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151432 血气电解质检测原理应用 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151434 试剂缓冲体系与稳定剂优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151435 原料筛选与供应商评估 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151437 试剂瓶包材适配性研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151438 试剂性能验证 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151440 精密度与准确度评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151441 线性范围与参考区间建立 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151442 临床比对试验设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151443 试剂稳定性研究 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151445 竞品试剂测试分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151446 注册检验样品支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151447 成本优化与规模化考量 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151448 有试剂研发到上市全流程经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-101 体外诊断 × 职位 体外生物学研究员（职位码: JC-14GAUHYUKP）| 2026-11-29 | 编码区间 SK151449~EXP151468 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151449', '免疫检测研发', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),

  ('SK151450', '抗原抗体配对筛选', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),

  ('SK151451', '酶联免疫吸附试验开发', '["ELISA开发"]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),

  ('SK151452', '化学发光免疫分析开发', '["CLIA体系"]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),

  ('SK151453', '胶体金与层析平台开发', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),

  ('SK151454', '包被与标记工艺开发', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),

  ('SK151455', '反应体系与温育参数优化', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),

  ('SK151456', '传染病标志物检测开发', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),

  ('SK151457', '肿瘤标志物检测开发', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),

  ('SK151458', '原材料批间差控制', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151449', 4, 2, NULL),

  ('SK151459', '生物学评价与实验', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),

  ('SK151460', '临床敏感性与特异性评估', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),

  ('SK151461', '单克隆抗体制备协作', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),


  ('SK151463', '细胞株转染与表达验证', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),
  ('SK151464', '中试放大支持', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),


  ('SK151466', '细胞培养无菌操作', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),
  ('SK151467', '实验仪器校准与维护', '[]', 'SKILL', NULL, '["JC-14GAUHYUKP"]', 'LLM_GEN', 'SK151459', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK151449 免疫检测研发 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151451 酶联免疫吸附试验开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151452 化学发光免疫分析开发 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151454 包被与标记工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151455 反应体系与温育参数优化 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151457 肿瘤标志物检测开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151458 原材料批间差控制 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151460 临床敏感性与特异性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151461 单克隆抗体制备协作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151463 细胞株转染与表达验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151464 中试放大支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151467 实验仪器校准与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151468 有免疫检测平台开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151469', '细胞模型构建', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),

  ('SK151470', '原代细胞分离与培养', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),

  ('SK151471', '细胞系复苏冻存与培养管理', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),

  ('SK151472', '培养基与血清筛选', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),

  ('SK151473', '细胞转染与稳株构建', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),

  ('SK151474', '细胞库管理与记录', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),

  ('SK151475', '无菌操作与污染防控', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'MINED', 'SK151469', 4, 2, '[993000009]'),

  ('SK151476', '细胞功能实验', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151424', 3, 2, NULL),

  ('SK151477', '细胞增殖与活性检测', '["MTT CCK8检测"]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151478', '细胞凋亡与周期分析', '["流式凋亡分析"]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151479', '细胞迁移与侵袭实验', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151480', '共培养与共定位实验', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151481', '免疫荧光染色', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151482', '流式细胞术操作与设门', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151483', '药物细胞毒性评价', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151484', '细胞模型药效筛选支持', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151485', '显微成像与图像分析', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151486', '实验方案设计与执行', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151487', '数据整理与图表呈现', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('SK151488', '实验耗材与试剂管理', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151469', 4, 2, NULL),

  ('SK151489', '体外生物学文献跟踪', '[]', 'SKILL', NULL, '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL),

  ('EXP151490', '有独立细胞实验体系经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立建立并维护两种以上细胞实验体系"}', '["JC-156Z2NUY6"]', 'LLM_GEN', 'SK151476', 4, 2, NULL);

COMMIT;


-- [REVIEW] SK151470 原代细胞分离与培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151471 细胞系复苏冻存与培养管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151473 细胞转染与稳株构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151474 细胞库管理与记录 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151477 细胞增殖与活性检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151478 细胞凋亡与周期分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151480 共培养与共定位实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151481 免疫荧光染色 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151483 药物细胞毒性评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151484 细胞模型药效筛选支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151486 实验方案设计与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151487 数据整理与图表呈现 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151489 体外生物学文献跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151490 有独立细胞实验体系经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK151491', '试剂工艺开发', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),


  ('SK151493', '冻干工艺开发', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151494', '液体试剂混配工艺', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),


  ('SK151496', '包被工艺参数优化', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),
  ('SK151497', '标记物偶联工艺', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),

  ('SK151498', '批间一致性控制', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),

  ('SK151499', '关键工序控制点设定', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),

  ('SK151500', '中间品质量控制标准', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),

  ('SK151501', '自动化生产设备选型', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151491', 4, 2, NULL),

  ('SK151502', '工艺放大与验证', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),

  ('SK151503', '工艺验证方案执行', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL),

  ('SK151504', '瓶装与包材相容性验证', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL),

  ('SK151505', '试剂储存条件验证', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL),

  ('SK151506', '开封稳定性验证', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL),

  ('SK151507', '环境与清洁规程执行', '[]', 'SKILL', NULL, '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL),

  ('EXP151508', '有试剂工艺放大验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过一个试剂品种工艺放大并通过工艺验证"}', '["JC-19I2ST2F2I"]', 'LLM_GEN', 'SK151502', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK151491 试剂工艺开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151492 试剂生产工艺设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151493 冻干工艺开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151494 液体试剂混配工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151495 灌装与分装工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151496 包被工艺参数优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151497 标记物偶联工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151498 批间一致性控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151499 关键工序控制点设定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151500 中间品质量控制标准 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151501 自动化生产设备选型 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151502 工艺放大与验证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151503 工艺验证方案执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151504 瓶装与包材相容性验证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151505 试剂储存条件验证 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151507 环境与清洁规程执行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151508 有试剂工艺放大验证经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK151509', '试剂生产操作', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),


  ('SK151511', '溶液配制与pH调节', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151512', '灌装分装操作', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),


  ('SK151514', '冻干上料与出料操作', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151515', '批生产记录填写', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),


  ('SK151517', '成品入库与批次管理', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),
  ('SK151518', '防静电与防爆操作规范', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151509', 4, 2, NULL),


  ('SK151520', '生产异常应急处理', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151519', 4, 2, NULL),
  ('SK151521', '5S现场管理执行', '[]', 'SKILL', NULL, '["JC-15Z6YOVVHM"]', 'LLM_GEN', 'SK151519', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK151509 试剂生产操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151511 溶液配制与pH调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151512 灌装分装操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151513 贴标喷码与包装操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151514 冻干上料与出料操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151515 批生产记录填写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151516 物料领用与核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151517 成品入库与批次管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151518 防静电与防爆操作规范 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151519 生产现场管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151520 生产异常应急处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151521 5S现场管理执行 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151522 有试剂生产多工序轮岗经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-101 体外诊断 × 职位 试剂生产与设备维修工程师（职位码: JC-113THAJN97）| 2026-11-29 | 编码区间 SK151523~EXP151543 | 来源清单 | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151523', '设备维修管理', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),

  ('SK151524', '试剂生产设备维修', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),

  ('SK151525', '灌装线故障诊断与维修', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),

  ('SK151526', '冻干机维护与保养', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),

  ('SK151527', '水系统与压缩机维护', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),

  ('SK151528', '电气与PLC故障处理', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),

  ('SK151529', '机械传动与密封维修', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),

  ('SK151530', '设备预防性维护计划', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),

  ('SK151531', '备件管理与台账', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),


  ('SK151533', '设备巡检制度执行', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL),
  ('SK151534', '设备改进与验证', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),


  ('SK151536', '设备改造与效率提升', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
  ('SK151537', '传感器与计量器具校准', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),


  ('SK151539', '洁净设备维护规范', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
  ('SK151540', '设备操作培训', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),


  ('SK151542', '零部件国产化替代', '[]', 'SKILL', NULL, '["JC-113THAJN97"]', 'LLM_GEN', 'SK151534', 4, 2, NULL),
COMMIT;


-- [REVIEW] SK151524 试剂生产设备维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151525 灌装线故障诊断与维修 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151527 水系统与压缩机维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151528 电气与PLC故障处理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151530 设备预防性维护计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151531 备件管理与台账 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151532 故障应急预案制定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151533 设备巡检制度执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151534 设备改进与验证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151535 设备验证与再验证支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151536 设备改造与效率提升 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151537 传感器与计量器具校准 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151538 新设备安装调试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151539 洁净设备维护规范 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151540 设备操作培训 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151541 能耗与运行成本优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151542 零部件国产化替代 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151543 有生产设备维修管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-101 体外诊断 × 职位 微生物技术员（职位码: JC-11PKHMFTHL）| 2026-11-29 | 编码区间 SK151544~EXP151565 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151544', '微生物检验', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),

  ('SK151545', '微生物限度检查', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),

  ('SK151546', '菌落总数与霉菌酵母计数', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),


  ('SK151548', '无菌检查法操作', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151549', '检验方法适用性试验', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),


  ('SK151551', '水系统微生物监测', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),
  ('SK151552', '环境监测采样与培养', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151544', 4, 2, NULL),


  ('SK151554', '菌种管理', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151425', 3, 2, NULL),
  ('SK151555', '培养基制备与灵敏度检查', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),


  ('SK151557', '菌种库建立与保藏', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151558', '污染菌分离与纯化', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),


  ('SK151560', '微生物鉴定与药敏协作', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151561', '实验室生物安全管理', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'MINED', 'SK151554', 4, 2, '[993000009]'),


  ('SK151563', '感染性废弃物高压灭菌处理', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),
  ('SK151564', '培养箱与灭菌器维护', '[]', 'SKILL', NULL, '["JC-11PKHMFTHL"]', 'LLM_GEN', 'SK151554', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK151544 微生物检验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151546 菌落总数与霉菌酵母计数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151547 细菌内毒素检查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151549 检验方法适用性试验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151550 消毒灭菌效果验证 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151552 环境监测采样与培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151553 检验记录与结果判读 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151554 菌种管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151555 培养基制备与灵敏度检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151556 阳性对照与菌株传代管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151557 菌种库建立与保藏 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151558 污染菌分离与纯化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151559 染菌调查与溯源 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151560 微生物鉴定与药敏协作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151562 生物安全柜操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151563 感染性废弃物高压灭菌处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151564 培养箱与灭菌器维护 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151565 有微生物检验与菌种管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-101 体外诊断 × 职位 临床应用培训专员（职位码: JC-10IJUUPH2X）| 2026-11-29 | 编码区间 SK151566~EXP151588 | 来源清单 [993000019] 医疗机构临床实验室管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151566', '产品应用培训', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),

  ('SK151567', 'IVD产品临床应用培训设计', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),

  ('SK151568', '检测原理与临床意义培训', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),

  ('SK151569', '仪器操作培训交付', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),

  ('SK151570', '客户现场装机培训', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),

  ('SK151571', '培训课件与手册开发', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),

  ('SK151572', '培训效果考核体系', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),

  ('SK151573', '线上培训直播执行', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),

  ('SK151574', '区域客户巡访计划', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL),

  ('SK151575', '检验质量指导', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),

  ('SK151576', '室间质评与室内质控指导', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'MINED', 'SK151575', 4, 2, '[993000019]'),


  ('SK151578', '样本采集与运输规范指导', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151575', 4, 2, NULL),
  ('SK151579', '检测结果解读支持', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151575', 4, 2, NULL),


  ('SK151581', '客户支持', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151582', '临床科室沟通与答疑', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151581', 4, 2, NULL),


  ('SK151584', '客户满意度与培训反馈收集', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151581', 4, 2, NULL),
  ('SK151585', '学术会议演讲支持', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151581', 4, 2, NULL),


  ('SK151587', '竞品应用对比知识', '[]', 'SKILL', NULL, '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151581', 4, 2, NULL),
  ('EXP151588', '有IVD应用培训或检验科经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"培训交付覆盖医院客户三十家以上"}', '["JC-10IJUUPH2X"]', 'LLM_GEN', 'SK151566', 4, 2, NULL);


-- [REVIEW] SK151566 产品应用培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151567 IVD产品临床应用培训设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151569 仪器操作培训交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151570 客户现场装机培训 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151572 培训效果考核体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151573 线上培训直播执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151575 检验质量指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151577 检测系统性能验证指导 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151579 检测结果解读支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151580 疑难样本复检指导 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151582 临床科室沟通与答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151583 新客户开机与验收支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151585 学术会议演讲支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151586 产品缺陷与改进反馈收集 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151587 竞品应用对比知识 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151588 有IVD应用培训或检验科经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-101 体外诊断 × 职位 实验室检验技师（职位码: JC-1NHK5LV8DP）| 2026-11-29 | 编码区间 SK151589~EXP151609 | 来源清单 [993000019] 医疗机构临床实验室管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000020] CNAS-CL02 医学实验室质量和能力认可准则 | 中国合格评定国家认可委员会 | https://www.cnas.org.cn/ [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 23条(新21+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151589', '临床检验操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),

  ('SK151590', '血常规检测操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),

  ('SK151591', '生化检测操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),

  ('SK151592', '免疫检测操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),

  ('SK151593', '尿液与粪便常规检验', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),

  ('SK151594', '凝血检测操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),

  ('SK151595', '血气分析操作', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),

  ('SK151596', '标本采集接收与前处理', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),

  ('SK151597', '标本拒收标准执行', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151589', 4, 2, NULL),

  ('SK151598', '检验质量管理', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),

  ('SK151599', '室内质量控制执行', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'MINED', 'SK151598', 4, 2, '[993000019]'),

  ('SK151600', '室间质评参加与回报', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'MINED', 'SK151598', 4, 2, '[993000020]'),

  ('SK151601', '异常结果复查与危急值报告', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),

  ('SK151602', '检验报告审核与发放', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),

  ('SK151603', '仪器日常保养与校准', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),

  ('SK151604', '检验仪器故障初步处理', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),

  ('SK151605', '试剂与耗材库存管理', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),

  ('SK151606', '新项目开展准备', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),

  ('SK151607', '检验与临床沟通', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'LLM_GEN', 'SK151598', 4, 2, NULL),

  ('SK151608', '生物安全与职业暴露防护', '[]', 'SKILL', NULL, '["JC-1NHK5LV8DP"]', 'MINED', 'SK151598', 4, 2, '[993000009]'),


COMMIT;
-- [REVIEW] SK151589 临床检验操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151591 生化检测操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151592 免疫检测操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151594 凝血检测操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151595 血气分析操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151597 标本拒收标准执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151598 检验质量管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151602 检验报告审核与发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151603 仪器日常保养与校准 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151605 试剂与耗材库存管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151606 新项目开展准备 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP151609 有多岗位临床检验轮转经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 检验技师（职位码: JC-1Y6GTFCO68）| 2026-11-29 | 编码区间 SK151610~EXP151632 | 来源清单 [993000019] 医疗机构临床实验室管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK151610', '亚专业检验技术', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),
  ('SK151611', '血型检测操作', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),


  ('SK151613', '输血前传染病筛查检测', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151614', '微生物培养与鉴定操作', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),


  ('SK151616', '分子检测PCR操作', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),
  ('SK151617', '血栓与止血检测', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),


  ('SK151619', '寄生虫检验', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),

  ('SK151620', '体液细胞计数', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),

  ('SK151621', 'POCT即时检测管理', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'MINED', 'SK151610', 4, 2, '[993000019]'),

  ('SK151622', '检验流程与质控', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),

  ('SK151623', '检测报告双审核执行', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),

  ('SK151624', '检验前中后质量控制', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),

  ('SK151625', '室内质控图绘制与失控处理', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),

  ('SK151626', '检测仪具校准与性能验证', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),

  ('SK151627', '检验数据录入与LIS维护', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),

  ('SK151628', '急诊标本优先处理', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),

  ('SK151629', '值班与夜班检验', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151622', 4, 2, NULL),

  ('SK151630', '传染病检测生物安全防护', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'MINED', 'SK151622', 4, 2, '[993000009]'),

  ('SK151631', '检验新方法验证参与', '[]', 'SKILL', NULL, '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL),

  ('EXP151632', '有临床检验综合岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担临床检验综合岗位含夜班一年以上"}', '["JC-1Y6GTFCO68"]', 'LLM_GEN', 'SK151610', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK151610 亚专业检验技术 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151611 血型检测操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151612 交叉配血检验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151613 输血前传染病筛查检测 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151614 微生物培养与鉴定操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151615 药敏试验操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151616 分子检测PCR操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151617 血栓与止血检测 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151618 细胞形态学镜检 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151619 寄生虫检验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151620 体液细胞计数 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151622 检验流程与质控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151623 检测报告双审核执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151624 检验前中后质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151625 室内质控图绘制与失控处理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151627 检验数据录入与LIS维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151628 急诊标本优先处理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151631 检验新方法验证参与 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151632 有临床检验综合岗位经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK151633', '病理制片技术', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),


  ('SK151635', '组织固定与脱水处理', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151636', '石蜡包埋与切片', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),


  ('SK151638', '特殊染色操作', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151639', '免疫组化染色操作', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),


  ('SK151641', '细胞学制片', '["液基制片"]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151642', '取材记录与核对', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),


  ('SK151644', '分子病理样本前处理', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL),
  ('SK151645', '病理技术与质控', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151426', 3, 2, NULL),


  ('SK151647', '玻片归档与蜡块管理', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),
  ('SK151648', '病理质控与室内质控', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),


  ('SK151650', '病理技术SOP执行', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),
  ('SK151651', '病理设备日检保养', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),

  ('SK151652', '疑难标本处理协作', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),

  ('SK151653', '病理与诊断医生沟通', '[]', 'SKILL', NULL, '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151645', 4, 2, NULL),

  ('EXP151654', '有病理制片与染色技术经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成制片染色全流程并年制片量三千张以上"}', '["JC-22MT49C81S"]', 'LLM_GEN', 'SK151633', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK151633 病理制片技术 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151634 病理标本接收与核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151635 组织固定与脱水处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151636 石蜡包埋与切片 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151637 HE染色操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151638 特殊染色操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151639 免疫组化染色操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151640 冰冻切片技术 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151641 细胞学制片 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151642 取材记录与核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151643 染色质量评价与改进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151644 分子病理样本前处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151645 病理技术与质控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151646 组织处理机与染色机维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151647 玻片归档与蜡块管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151648 病理质控与室内质控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151649 病理废液与标本处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151650 病理技术SOP执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151651 病理设备日检保养 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151652 疑难标本处理协作 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP151654 有病理制片与染色技术经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-101 体外诊断 × 职位 IVD产品经理（职位码: JC-1U7BHVL3RR）| 2026-11-29 | 编码区间 SK151655~EXP151674 | 来源清单 [993000018] 体外诊断试剂注册与备案管理办法 | 国家市场监督管理总局令第48号 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK151655', 'IVD产品规划', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151427', 3, 2, NULL),
  ('SK151656', 'IVD市场与竞品分析', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),


  ('SK151658', '注册策略配合', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'MINED', 'SK151655', 4, 2, '[993000018]'),
  ('SK151659', '仪器试剂联动销售策略', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),


  ('SK151661', '产品迭代优先级管理', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),
  ('SK151662', '竞品对比测试组织', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL),


  ('SK151664', '上市与生命周期', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151427', 3, 2, NULL),
  ('SK151665', '产品命名与说明书审核', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),


  ('SK151667', '学术推广计划', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('SK151668', 'KOL与专家共识参与', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),


  ('SK151670', '产品培训体系搭建', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('SK151671', '客户反馈闭环管理', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),


  ('SK151673', '产品数据看板与复盘', '[]', 'SKILL', NULL, '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151664', 4, 2, NULL),
  ('EXP151674', '有IVD产品管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理过一个IVD产品线完整年度周期"}', '["JC-1U7BHVL3RR"]', 'LLM_GEN', 'SK151655', 4, 2, NULL);


-- [REVIEW] SK151655 IVD产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151656 IVD市场与竞品分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151659 仪器试剂联动销售策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151660 临床需求与科室调研 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151662 竞品对比测试组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151663 国际市场准入调研 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151664 上市与生命周期 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151665 产品命名与说明书审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151666 上市推广材料制作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151667 学术推广计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151668 KOL与专家共识参与 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151669 带量采购与挂网应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151670 产品培训体系搭建 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151671 客户反馈闭环管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151672 销售赋能与答疑 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151673 产品数据看板与复盘 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151674 有IVD产品管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-101 体外诊断 × 职位 分子诊断产品开发工程师（职位码: JC-17KY37F75M）| 2026-11-29 | 编码区间 SK151675~EXP151696 | 来源清单 [993000018] 体外诊断试剂注册与备案管理办法 | 国家市场监督管理总局令第48号 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151675', '分子检测开发', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),

  ('SK151676', '核酸提取方法开发', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),

  ('SK151677', '引物探针设计与筛选', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),

  ('SK151678', 'qPCR检测体系开发', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),

  ('SK151679', '等温扩增技术应用', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),

  ('SK151680', '基因Panel设计开发', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),

  ('SK151681', '数字PCR技术开发', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),

  ('SK151682', '质控品与参考品制备', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),

  ('SK151683', '阴阳性质控体系设计', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),

  ('SK151684', '核酸污染防控体系', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),
  ('SK151685', '分子诊断注册检验配合', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'MINED', 'SK151675', 4, 2, '[993000018]'),


  ('SK151687', '性能验证与转移', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151688', '分析敏感性特异性验证', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151687', 4, 2, NULL),


  ('SK151690', '抗干扰与交叉反应验证', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151687', 4, 2, NULL),
  ('SK151691', '临床样本比对评估', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151687', 4, 2, NULL),


  ('SK151693', '实验室信息系统对接设计', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151687', 4, 2, NULL),
  ('SK151694', '试剂盒冻干与稳定化', '[]', 'SKILL', NULL, '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL),


  ('EXP151696', '有分子诊断试剂开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成一个分子诊断检测项目从开发到性能验证"}', '["JC-17KY37F75M"]', 'LLM_GEN', 'SK151675', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK151676 核酸提取方法开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151677 引物探针设计与筛选 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151679 等温扩增技术应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151680 基因Panel设计开发 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151682 质控品与参考品制备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151683 阴阳性质控体系设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151686 国家参考品溯源 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151687 性能验证与转移 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151689 重复性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151690 抗干扰与交叉反应验证 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151692 技术转移与放大支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151693 实验室信息系统对接设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151695 文献与指南跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP151696 有分子诊断试剂开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-101 体外诊断 × 职位 测序技术员（职位码: JC-1DQ1ZZDH3X）| 2026-11-29 | 编码区间 SK151697~EXP151718 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK151697', '测序实验操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),

  ('SK151698', '样本接收与登记', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),

  ('SK151699', '核酸提取操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),

  ('SK151700', '文库构建操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),

  ('SK151701', '上机测序操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),

  ('SK151702', '混样与池化操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),

  ('SK151703', '测序质量控制', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),

  ('SK151704', '数据交付前质检', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),

  ('SK151705', '失败批次分析与重测', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),

  ('SK151706', '新样本类型方法适配', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL),

  ('SK151707', '测序实验室管理', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),

  ('SK151708', '测序仪日常维护', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),

  ('SK151709', '试剂库存管理', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),

  ('SK151710', '污染防控与清洁操作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),

  ('SK151711', '实验记录与样本追踪', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),

  ('SK151712', 'SOP执行与优化', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),

  ('SK151713', '室间质评样本处理', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),

  ('SK151714', '生物安全防护', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'MINED', 'SK151707', 4, 2, '[993000009]'),

  ('SK151715', '高通量排产协作', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),

  ('SK151716', '耗材与试剂领用管理', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),

  ('SK151717', '交接班与进度汇报', '[]', 'SKILL', NULL, '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151707', 4, 2, NULL),

  ('EXP151718', '有测序实验全流程操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成从提取到上机的全流程操作五百个样本以上"}', '["JC-1DQ1ZZDH3X"]', 'LLM_GEN', 'SK151697', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK151698 样本接收与登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151699 核酸提取操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151701 上机测序操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151702 混样与池化操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151704 数据交付前质检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151705 失败批次分析与重测 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151707 测序实验室管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151708 测序仪日常维护 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151710 污染防控与清洁操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151711 实验记录与样本追踪 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151713 室间质评样本处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151715 高通量排产协作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151717 交接班与进度汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151718 有测序实验全流程操作经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK151719', 'NGS方法研究', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),


  ('SK151721', '靶向捕获方法优化', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),

  ('SK151722', '建库效率与产出优化', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),

  ('SK151723', '测序平台参数评估', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),

  ('SK151724', '变异检出验证实验', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),

  ('SK151725', '阳性与阴性对照设计', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),

  ('SK151726', '新方法学验证', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),

  ('SK151727', '仪器与试剂选型测试', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),

  ('SK151728', '多组学技术学习应用', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL),

  ('SK151729', '研究支持与输出', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),

  ('SK151730', '生信分析流程协作', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),

  ('SK151731', '实验数据整理与报告', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),

  ('SK151732', '方法学文献调研', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),

  ('SK151733', '室内质控体系参与', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),

  ('SK151734', '样本库与数据管理', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),

  ('SK151735', '学术会议墙报与汇报', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),

  ('SK151736', '团队会议与项目协作', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),

  ('SK151737', '行业技术趋势跟踪', '[]', 'SKILL', NULL, '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151729', 4, 2, NULL),

  ('EXP151738', '有NGS方法开发或验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与完成一个NGS检测方法开发或完整的分析性能验证"}', '["JC-1SM4HQX8P1"]', 'LLM_GEN', 'SK151719', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK151719 NGS方法研究 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151720 NGS实验方案设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151721 靶向捕获方法优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151722 建库效率与产出优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151723 测序平台参数评估 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151724 变异检出验证实验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151725 阳性与阴性对照设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151726 新方法学验证 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151728 多组学技术学习应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151729 研究支持与输出 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151731 实验数据整理与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151732 方法学文献调研 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151734 样本库与数据管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151735 学术会议墙报与汇报 | LLM_GEN 待人工补充来源


-- [REVIEW] SK151737 行业技术趋势跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151738 有NGS方法开发或验证经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK151739', '生产计划管理', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),


  ('SK151741', '批次产能与瓶颈管理', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),
  ('SK151742', '生产人员排班与培训', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),


  ('SK151744', '产能扩充与外包协作', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),
  ('SK151745', '月度生产报告', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL),


  ('SK151747', '质量交付', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),
  ('SK151748', '生产SOP与岗位认证', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),


  ('SK151750', '失败批次重测决策', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),
  ('SK151751', '生产异常上报与处置', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),


  ('SK151753', '精益改进项目推行', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),

  ('SK151754', '成本与安全', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151428', 3, 2, NULL),

  ('SK151755', '生产成本与耗材控制', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151754', 4, 2, NULL),

  ('SK151756', '设备产能与维护计划', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151754', 4, 2, NULL),

  ('SK151757', '数据信息安全与权限管理', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151754', 4, 2, NULL),

  ('SK151758', '安全生产与环境管理', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151754', 4, 2, NULL),

  ('SK151759', '客户沟通与交付界面', '[]', 'SKILL', NULL, '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151747', 4, 2, NULL),

  ('EXP151760', '有测序实验室生产管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理测序生产团队一年以上并达成交付准时率目标"}', '["JC-24ZXIRNW9A"]', 'LLM_GEN', 'SK151739', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK151739 生产计划管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151740 测序生产排产计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151741 批次产能与瓶颈管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151742 生产人员排班与培训 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151743 客户订单与样本核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151744 产能扩充与外包协作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151745 月度生产报告 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151746 跨部门交付协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151747 质量交付 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151748 生产SOP与岗位认证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151749 批次质量与交付准时率管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151750 失败批次重测决策 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151751 生产异常上报与处置 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151752 质量事故复盘改进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151753 精益改进项目推行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151754 成本与安全 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151755 生产成本与耗材控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151756 设备产能与维护计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK151757 数据信息安全与权限管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151758 安全生产与环境管理 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP151760 有测序实验室生产管理经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+体外诊断JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('EXP480047', '有抗体对筛选与原料制备经验', '["抗体对筛选经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成2对以上抗体对筛选并交付批原料"}', '["JC-14GAUHYUKP","JC-1DVEZ7TL0M"]', 'MINED', 'SK151424', 3, 2, '[998300001]'),


  ('EXP480049', '有IVD批间差控制与放行检验经验', '["批间差控制经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导批次放行检验并控制批间差满足性能指标满1年"}', '["JC-15Z6YOVVHM","JC-24ZXIRNW9A"]', 'MINED', 'SK151425', 3, 2, '[998300001]'),
  ('EXP480050', '有检验科装机培训与售后支持经验', '["检验科装机培训经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成20家以上检验科装机培训与售后支持"}', '["JC-10IJUUPH2X"]', 'MINED', 'SK151426', 3, 2, '[998300001]'),


  ('EXP480052', '有IVD注册检验与型式检验跟进经验', '["注册检验跟进经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"跟进2个以上产品注册检验或型式检验并获报告"}', '["JC-1U7BHVL3RR"]', 'MINED', 'SK151427', 3, 2, '[998300001]'),
  ('EXP480053', '有qPCR体系优化与引物探针设计经验', '["qPCR体系优化经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立设计引物探针并完成qPCR体系优化3个以上靶标"}', '["JC-17KY37F75M"]', 'MINED', 'SK151428', 3, 2, '[998300001]'),


COMMIT;
-- [REVIEW] EXP480047 有抗体对筛选与原料制备经验 待人工复核


-- [REVIEW] EXP480049 有IVD批间差控制与放行检验经验 待人工复核
-- [REVIEW] EXP480050 有检验科装机培训与售后支持经验 待人工复核


-- [REVIEW] EXP480052 有IVD注册检验与型式检验跟进经验 待人工复核
-- [REVIEW] EXP480053 有qPCR体系优化与引物探针设计经验 待人工复核



START TRANSACTION;
INSERT INTO kb_skill
VALUES
  ('EXP151543', '有生产设备维修管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责生产线设备维修管理一年以上"}', '["JC-113THAJN97"]', 'LLM_GEN', 'SK151523', 4, 2, NULL);
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
