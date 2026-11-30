-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-102 生物·制药 技能树 | 2026-11-29 | N7 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+
-- =============================================================
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK151761~SK151766 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151761', '生物·制药行业技能域', '["生物医药行业","生物制药行业"]', 'SKILL', NULL, '["JC-10ITQ5UXN8","JC-1PS1QR075H","JC-188MZC1UEZ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK151762', '抗体与细胞株技能域', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8","JC-1PS1QR075H","JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151761', 2, 2, NULL),
  ('SK151763', '细胞培养与发酵技能域', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE","JC-105A0L4JS8"]', 'LLM_GEN', 'SK151761', 2, 2, NULL),
  ('SK151764', '纯化与制剂技能域', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z","JC-18CIUGFH3A","JC-15XNSMCATU"]', 'LLM_GEN', 'SK151761', 2, 2, NULL),
  ('SK151765', '细胞治疗技能域', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY","JC-1ZWMU16FEC","JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK151761', 2, 2, NULL),
  ('SK151766', '生物分析与药理技能域', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF","JC-15ZTZTGOVQ","JC-11RVLS0FTT"]', 'LLM_GEN', 'SK151761', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK151761 生物·制药行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151762 抗体与细胞株技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151763 细胞培养与发酵技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151764 纯化与制剂技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151765 细胞治疗技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151766 生物分析与药理技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 抗体发现助理研究员（职位码: JC-10ITQ5UXN8）| 2026-11-29 | 编码区间 SK151767~EXP151786 | 来源清单 | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151767', '抗体发现实验', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151762', 3, 2, NULL),
  ('SK151768', '抗原制备与免疫原设计', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151767', 4, 2, NULL),
  ('SK151769', '动物免疫与血清效价评估', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151767', 4, 2, NULL),
  ('SK151770', '杂交瘤细胞融合与筛选', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151767', 4, 2, NULL),
  ('SK151771', '单B细胞克隆与筛选', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151767', 4, 2, NULL),
  ('SK151772', 'ELISA筛选与表征', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151767', 4, 2, NULL),
  ('SK151773', '流式细胞术抗体筛选', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151767', 4, 2, NULL),
  ('SK151774', '重组抗原表达协作', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151767', 4, 2, NULL),
  ('SK151775', '抗体功能活性评价', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151767', 4, 2, NULL),
  ('SK151776', '交叉反应与特异性评估', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151767', 4, 2, NULL),
  ('SK151777', '文库筛选', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151762', 3, 2, NULL),
  ('SK151778', '噬菌体展示文库构建', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151777', 4, 2, NULL),
  ('SK151779', '噬菌体展示筛选', '["淘选"]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151777', 4, 2, NULL),
  ('SK151780', '抗体测序与序列分析', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151777', 4, 2, NULL),
  ('SK151781', '抗体亲和力成熟', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151777', 4, 2, NULL),
  ('SK151782', '表位定位实验', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151777', 4, 2, NULL),
  ('SK151783', '抗体表达上清与纯化小量制备', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151777', 4, 2, NULL),
  ('SK151784', '抗体人源化评估', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151777', 4, 2, NULL),
  ('SK151785', '筛选数据管理与候选排序', '[]', 'SKILL', NULL, '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151777', 4, 2, NULL),
  ('EXP151786', '有抗体发现全流程项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与过一个抗体项目从抗原到候选分子确认的全流程"}', '["JC-10ITQ5UXN8"]', 'LLM_GEN', 'SK151767', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151767 抗体发现实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151768 抗原制备与免疫原设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151769 动物免疫与血清效价评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151770 杂交瘤细胞融合与筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151771 单B细胞克隆与筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151772 ELISA筛选与表征 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151773 流式细胞术抗体筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151774 重组抗原表达协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151775 抗体功能活性评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151776 交叉反应与特异性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151777 文库筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151778 噬菌体展示文库构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151779 噬菌体展示筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151780 抗体测序与序列分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151781 抗体亲和力成熟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151782 表位定位实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151783 抗体表达上清与纯化小量制备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151784 抗体人源化评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151785 筛选数据管理与候选排序 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151786 有抗体发现全流程项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 抗体工程研究员（职位码: JC-1PS1QR075H）| 2026-11-29 | 编码区间 SK151787~EXP151806 | 来源清单 | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151787', '抗体改造', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151762', 3, 2, NULL),
  ('SK151788', '抗体人源化改造设计', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151787', 4, 2, NULL),
  ('SK151789', '抗体亲和力成熟改造', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151787', 4, 2, NULL),
  ('SK151790', '抗体Fc工程化改造', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151787', 4, 2, NULL),
  ('SK151791', '双特异性与多特异性抗体设计', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151787', 4, 2, NULL),
  ('SK151792', '骆驼科纳米抗体开发', '["VHH纳米抗体"]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151787', 4, 2, NULL),
  ('SK151793', '抗体偶联药物连接子设计协作', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151787', 4, 2, NULL),
  ('SK151794', '抗体表达载体构建', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151787', 4, 2, NULL),
  ('SK151795', '序列信息管理系统使用', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151787', 4, 2, NULL),
  ('SK151796', '抗体成药性评价', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151762', 3, 2, NULL),
  ('SK151797', '瞬转与稳转表达评估', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151796', 4, 2, NULL),
  ('SK151798', '表达量与纯度小试评估', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151796', 4, 2, NULL),
  ('SK151799', '热稳定性与聚集体分析', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151796', 4, 2, NULL),
  ('SK151800', '生物物理表征', '["DSC DSF SEC分析"]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151796', 4, 2, NULL),
  ('SK151801', '抗体折叠与糖基化分析', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151796', 4, 2, NULL),
  ('SK151802', '功能学验证实验', '["体外活性验证"]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151796', 4, 2, NULL),
  ('SK151803', '可开发性评估', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151796', 4, 2, NULL),
  ('SK151804', '分子建模与结构预测应用', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151796', 4, 2, NULL),
  ('SK151805', '竞争与表位分析', '[]', 'SKILL', NULL, '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151796', 4, 2, NULL),
  ('EXP151806', '有抗体工程改造项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导完成至少一个抗体分子的工程改造与成药性评估"}', '["JC-1PS1QR075H"]', 'LLM_GEN', 'SK151787', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151787 抗体改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151788 抗体人源化改造设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151789 抗体亲和力成熟改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151790 抗体Fc工程化改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151791 双特异性与多特异性抗体设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151792 骆驼科纳米抗体开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151793 抗体偶联药物连接子设计协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151794 抗体表达载体构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151795 序列信息管理系统使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151796 抗体成药性评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151797 瞬转与稳转表达评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151798 表达量与纯度小试评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151799 热稳定性与聚集体分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151800 生物物理表征 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151801 抗体折叠与糖基化分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151802 功能学验证实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151803 可开发性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151804 分子建模与结构预测应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151805 竞争与表位分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151806 有抗体工程改造项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 细胞株构建研究员（职位码: JC-188MZC1UEZ）| 2026-11-29 | 编码区间 SK151807~EXP151825 | 来源清单 | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151807', '稳定细胞株构建', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151762', 3, 2, NULL),
  ('SK151808', '表达载体设计与构建', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151807', 4, 2, NULL),
  ('SK151809', '基因转染方法优化', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151807', 4, 2, NULL),
  ('SK151810', '加压筛选与克隆挑选', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151807', 4, 2, NULL),
  ('SK151811', '单克隆化与亚克隆', '["有限稀释单克隆"]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151807', 4, 2, NULL),
  ('SK151812', '细胞克隆表达量评估', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151807', 4, 2, NULL),
  ('SK151813', '细胞株稳定性传代研究', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151807', 4, 2, NULL),
  ('SK151814', '基因编辑技术应用', '["CRISPR敲除"]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151807', 4, 2, NULL),
  ('SK151815', '表达载体整合位点分析', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151807', 4, 2, NULL),
  ('SK151816', '表达系统比较选型', '["CHO HEK293选型"]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151807', 4, 2, NULL),
  ('SK151817', '细胞株评价与建库', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151762', 3, 2, NULL),
  ('SK151818', '生产细胞库建库', '["MCB WCB建库"]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151817', 4, 2, NULL),
  ('SK151819', '冻存与复苏工艺', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151817', 4, 2, NULL),
  ('SK151820', '细胞株检定协作', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151817', 4, 2, NULL),
  ('SK151821', '支原体与外源因子检测协作', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151817', 4, 2, NULL),
  ('SK151822', '细胞株表达产物质量初评', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151817', 4, 2, NULL),
  ('SK151823', '细胞培养工艺衔接', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151817', 4, 2, NULL),
  ('SK151824', '细胞株开发项目管理', '[]', 'SKILL', NULL, '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151817', 4, 2, NULL),
  ('EXP151825', '有GMP级细胞株交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过一个可用于GMP生产的稳定细胞株"}', '["JC-188MZC1UEZ"]', 'LLM_GEN', 'SK151817', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151807 稳定细胞株构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151808 表达载体设计与构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151809 基因转染方法优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151810 加压筛选与克隆挑选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151811 单克隆化与亚克隆 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151812 细胞克隆表达量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151813 细胞株稳定性传代研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151814 基因编辑技术应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151815 表达载体整合位点分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151816 表达系统比较选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151817 细胞株评价与建库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151818 生产细胞库建库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151819 冻存与复苏工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151820 细胞株检定协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151821 支原体与外源因子检测协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151822 细胞株表达产物质量初评 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151823 细胞培养工艺衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151824 细胞株开发项目管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151825 有GMP级细胞株交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 细胞培养工艺开发高级研究员（职位码: JC-1I4BHU9XNE）| 2026-11-29 | 编码区间 SK151826~EXP151843 | 来源清单 | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151826', '培养基与工艺优化', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151763', 3, 2, NULL),
  ('SK151827', '培养基开发与优化', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151828', '补料策略设计', '["fed-batch策略"]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151829', '摇瓶与微型生物反应器筛选', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151830', '一次性反应器工艺开发', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151831', '灌流培养工艺开发', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151832', '悬浮培养驯化', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151833', '细胞培养参数优化', '["温度pH与溶氧策略"]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151834', '细胞生长与表达动力学分析', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151835', '培养过程代谢物分析', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151836', '培养基原料管理', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151837', '数字化培养过程监控', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151826', 4, 2, NULL),
  ('SK151838', '放大与工艺确认', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151763', 3, 2, NULL),
  ('SK151839', '反应器规模放大研究', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151838', 4, 2, NULL),
  ('SK151840', '工艺表征与关键工艺参数', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151838', 4, 2, NULL),
  ('SK151841', '污染与染菌调查处理', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151838', 4, 2, NULL),
  ('SK151842', '批培养记录与数据分析', '[]', 'SKILL', NULL, '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151838', 4, 2, NULL),
  ('EXP151843', '有细胞培养工艺放大经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过一次细胞培养工艺从实验室到中试反应器的放大"}', '["JC-1I4BHU9XNE"]', 'LLM_GEN', 'SK151838', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151826 培养基与工艺优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151827 培养基开发与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151828 补料策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151829 摇瓶与微型生物反应器筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151830 一次性反应器工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151831 灌流培养工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151832 悬浮培养驯化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151833 细胞培养参数优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151834 细胞生长与表达动力学分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151835 培养过程代谢物分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151836 培养基原料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151837 数字化培养过程监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151838 放大与工艺确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151839 反应器规模放大研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151840 工艺表征与关键工艺参数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151841 污染与染菌调查处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151842 批培养记录与数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151843 有细胞培养工艺放大经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 发酵技术员（职位码: JC-105A0L4JS8）| 2026-11-29 | 编码区间 SK151844~EXP151862 | 来源清单 | 覆盖: 23条(新19+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151844', '发酵操作', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151763', 3, 2, NULL),
  ('SK151845', '摇瓶培养操作', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL),
  ('SK151846', '发酵罐操作与参数控制', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL),
  ('SK151847', '灭菌与接种操作', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL),
  ('SK151848', '种子培养与扩培', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL),
  ('SK151849', '补料与取样检测', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL),
  ('SK151850', '菌体收获与放罐操作', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL),
  ('SK151851', '培养基配制与灭菌', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL),
  ('SK151852', '消泡剂与补料液准备', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL),
  ('SK151853', '发酵过程记录', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL),
  ('SK151854', '发酵现场支持', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151763', 3, 2, NULL),
  ('SK151855', '发酵罐清洗与灭菌验证执行', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151854', 4, 2, NULL),
  ('SK151856', '溶氧与pH电极校准维护', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151854', 4, 2, NULL),
  ('SK151857', '发酵异常发现与上报', '["染菌识别"]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151854', 4, 2, NULL),
  ('SK151858', '发酵车间设备点检', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151854', 4, 2, NULL),
  ('SK151859', '废液与菌体灭活处理', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151854', 4, 2, NULL),
  ('SK151860', '微生物限度与染菌检测送检', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151854', 4, 2, NULL),
  ('SK151861', '发酵批记录填写与审核配合', '[]', 'SKILL', NULL, '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL),
  ('EXP151862', '有发酵多罐型操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作两种以上罐型发酵且累计三十批次"}', '["JC-105A0L4JS8"]', 'LLM_GEN', 'SK151844', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151844 发酵操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151845 摇瓶培养操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151846 发酵罐操作与参数控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151847 灭菌与接种操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151848 种子培养与扩培 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151849 补料与取样检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151850 菌体收获与放罐操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151851 培养基配制与灭菌 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151852 消泡剂与补料液准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151853 发酵过程记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151854 发酵现场支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151855 发酵罐清洗与灭菌验证执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151856 溶氧与pH电极校准维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151857 发酵异常发现与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151858 发酵车间设备点检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151859 废液与菌体灭活处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151860 微生物限度与染菌检测送检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151861 发酵批记录填写与审核配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151862 有发酵多罐型操作经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 纯化技术员（职位码: JC-12XP33EY6Z）| 2026-11-29 | 编码区间 SK151863~EXP151880 | 来源清单 | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151863', '纯化操作', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151764', 3, 2, NULL),
  ('SK151864', '层析柱装柱与平衡', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151865', '亲和层析操作', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151866', '离子交换层析操作', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151867', '疏水层析操作', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151868', '超滤浓缩与换液操作', '["TFF操作"]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151869', '病毒灭活操作', '["低pH灭活"]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151870', '病毒过滤操作', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151871', '层析系统操作', '["AKTA操作"]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151872', '柱清洗与CIP操作', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151873', '缓冲液配制', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151874', '层析填料保存与再生', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL),
  ('SK151875', '纯化现场管理', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151764', 3, 2, NULL),
  ('SK151876', '中间体取样与检测送检', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151875', 4, 2, NULL),
  ('SK151877', '蛋白浓度与纯度快检', '["UV和SDS-PAGE快检"]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151875', 4, 2, NULL),
  ('SK151878', '纯化批记录填写', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151875', 4, 2, NULL),
  ('SK151879', '冷库与低温环境操作', '[]', 'SKILL', NULL, '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151875', 4, 2, NULL),
  ('EXP151880', '有下游纯化多工序操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成层析超滤灭活过滤三道以上工序操作"}', '["JC-12XP33EY6Z"]', 'LLM_GEN', 'SK151863', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151863 纯化操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151864 层析柱装柱与平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151865 亲和层析操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151866 离子交换层析操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151867 疏水层析操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151868 超滤浓缩与换液操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151869 病毒灭活操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151870 病毒过滤操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151871 层析系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151872 柱清洗与CIP操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151873 缓冲液配制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151874 层析填料保存与再生 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151875 纯化现场管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151876 中间体取样与检测送检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151877 蛋白浓度与纯度快检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151878 纯化批记录填写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151879 冷库与低温环境操作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151880 有下游纯化多工序操作经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 蛋白纯化工程师（职位码: JC-18CIUGFH3A）| 2026-11-29 | 编码区间 SK151881~EXP151899 | 来源清单 | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151881', '纯化工艺', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151764', 3, 2, NULL),
  ('SK151882', '纯化工艺设计与优化', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151883', '层析介质选择与评估', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151884', '蛋白复性与重折叠', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151885', '包涵体处理与纯化', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151886', '收率与纯度平衡优化', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151887', '聚集体与片段控制', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151888', '宿主蛋白与DNA残留控制', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151889', '蛋白酶解与稳定性控制', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151890', '内毒素去除与检测', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151891', '新蛋白项目可行性评估', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151892', '纯化质量衔接', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151764', 3, 2, NULL),
  ('SK151893', 'SDS-PAGE与Western Blot', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151892', 4, 2, NULL),
  ('SK151894', 'SEC-HPLC纯度分析', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151892', 4, 2, NULL),
  ('SK151895', '分析方法衔接协作', '["与QC协作"]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151892', 4, 2, NULL),
  ('SK151896', '批间一致性评估', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151892', 4, 2, NULL),
  ('SK151897', '纯化设备选型与URS', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL),
  ('SK151898', '纯化成本与介质寿命管理', '[]', 'SKILL', NULL, '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151892', 4, 2, NULL),
  ('EXP151899', '有蛋白纯化工艺交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成一种目标蛋白纯化工艺开发并交付放大"}', '["JC-18CIUGFH3A"]', 'LLM_GEN', 'SK151881', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151881 纯化工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151882 纯化工艺设计与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151883 层析介质选择与评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151884 蛋白复性与重折叠 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151885 包涵体处理与纯化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151886 收率与纯度平衡优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151887 聚集体与片段控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151888 宿主蛋白与DNA残留控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151889 蛋白酶解与稳定性控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151890 内毒素去除与检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151891 新蛋白项目可行性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151892 纯化质量衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151893 SDS-PAGE与Western Blot | LLM_GEN 待人工补充来源
-- [REVIEW] SK151894 SEC-HPLC纯度分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151895 分析方法衔接协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151896 批间一致性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151897 纯化设备选型与URS | LLM_GEN 待人工补充来源
-- [REVIEW] SK151898 纯化成本与介质寿命管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151899 有蛋白纯化工艺交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 单抗纯化工程师（职位码: JC-15XNSMCATU）| 2026-11-29 | 编码区间 SK151900~EXP151921 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151900', '单抗下游工艺', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151764', 3, 2, NULL),
  ('SK151901', 'Protein A亲和捕获工艺', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('SK151902', '双极性层析精纯工艺', '["阴阳离子交换精纯"]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('SK151903', 'HIC疏水精纯工艺', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('SK151904', '病毒安全工艺执行', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('SK151905', '除菌过滤工艺', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('SK151906', '聚集体去除策略', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('SK151907', '层析填料寿命研究', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('SK151908', '缓冲液策略与在线稀释设计', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('SK151909', '连续流下游工艺学习应用', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('SK151910', '层析系统预定义SOP执行', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('SK151911', '工艺确认与转移', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151764', 3, 2, NULL),
  ('SK151912', '单抗纯化工艺转移', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151911', 4, 2, NULL),
  ('SK151913', '工艺验证执行与报告', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151911', 4, 2, NULL),
  ('SK151914', '小试到中试放大支持', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151911', 4, 2, NULL),
  ('SK151915', '批次数据趋势分析', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151911', 4, 2, NULL),
  ('SK151916', 'CQA与CPP关联分析', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151911', 4, 2, NULL),
  ('SK151917', '下游偏差调查参与', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151911', 4, 2, NULL),
  ('SK151918', '残留Protein A检测协作', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151911', 4, 2, NULL),
  ('SK151919', '单抗纯化批记录审核', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151911', 4, 2, NULL),
  ('SK151920', '新单抗项目下游可制造性评估', '[]', 'SKILL', NULL, '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151900', 4, 2, NULL),
  ('EXP151921', '有单抗下游工艺验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与完成一个单抗品种下游工艺验证"}', '["JC-15XNSMCATU"]', 'LLM_GEN', 'SK151911', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151900 单抗下游工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151901 Protein A亲和捕获工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151902 双极性层析精纯工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151903 HIC疏水精纯工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151904 病毒安全工艺执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151905 除菌过滤工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151906 聚集体去除策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151907 层析填料寿命研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151908 缓冲液策略与在线稀释设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151909 连续流下游工艺学习应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151910 层析系统预定义SOP执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151911 工艺确认与转移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151912 单抗纯化工艺转移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151913 工艺验证执行与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151914 小试到中试放大支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151915 批次数据趋势分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151916 CQA与CPP关联分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151917 下游偏差调查参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151918 残留Protein A检测协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151919 单抗纯化批记录审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151920 新单抗项目下游可制造性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151921 有单抗下游工艺验证经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 纯化工艺开发研究员（职位码: JC-1H04CLEPU6）| 2026-11-29 | 编码区间 SK151922~EXP151941 | 来源清单 | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151922', '下游工艺开发', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151764', 3, 2, NULL),
  ('SK151923', '平台化纯化策略设计', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151922', 4, 2, NULL),
  ('SK151924', '高通量层析筛选', '["DoE层析优化"]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151922', 4, 2, NULL),
  ('SK151925', '捕获与精纯步骤开发', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151922', 4, 2, NULL),
  ('SK151926', '除病毒工艺开发', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151922', 4, 2, NULL),
  ('SK151927', 'HCP与残留DNA去除策略', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151922', 4, 2, NULL),
  ('SK151928', '新型层析技术评估', '["膜吸附连续层析"]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151922', 4, 2, NULL),
  ('SK151929', '填料与耗材评估选型', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151922', 4, 2, NULL),
  ('SK151930', '上下游衔接优化', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151922', 4, 2, NULL),
  ('SK151931', '工艺表征与申报', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151764', 3, 2, NULL),
  ('SK151932', '下游工艺表征研究', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151931', 4, 2, NULL),
  ('SK151933', '关键质量属性风险评估', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151931', 4, 2, NULL),
  ('SK151934', '工艺验证方案设计', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151931', 4, 2, NULL),
  ('SK151935', '技术转移包编写', '["工艺转移文件"]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151931', 4, 2, NULL),
  ('SK151936', '工艺建模与小模型预测', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151931', 4, 2, NULL),
  ('SK151937', '工艺经济性评估', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151931', 4, 2, NULL),
  ('SK151938', '制剂前中间体控制策略', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151931', 4, 2, NULL),
  ('SK151939', '与分析部门方法确认协作', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151931', 4, 2, NULL),
  ('SK151940', '工艺研发项目管理', '[]', 'SKILL', NULL, '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151931', 4, 2, NULL),
  ('EXP151941', '有下游工艺开发到BLA支持经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"下游工艺开发成果支撑过一个品种的上市申报"}', '["JC-1H04CLEPU6"]', 'LLM_GEN', 'SK151931', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151922 下游工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151923 平台化纯化策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151924 高通量层析筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151925 捕获与精纯步骤开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151926 除病毒工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151927 HCP与残留DNA去除策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151928 新型层析技术评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151929 填料与耗材评估选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151930 上下游衔接优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151931 工艺表征与申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151932 下游工艺表征研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151933 关键质量属性风险评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151934 工艺验证方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151935 技术转移包编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151936 工艺建模与小模型预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151937 工艺经济性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151938 制剂前中间体控制策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151939 与分析部门方法确认协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151940 工艺研发项目管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151941 有下游工艺开发到BLA支持经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 蛋白制剂总监（职位码: JC-152212YRS4）| 2026-11-29 | 编码区间 SK151942~EXP151964 | 来源清单 | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151942', '大分子制剂开发', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151764', 3, 2, NULL),
  ('SK151943', '大分子制剂处方开发', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151944', '黏度与高浓度制剂技术', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151945', '冻干制剂工艺开发', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151946', '注射用制剂稳定性研究', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151947', '蛋白聚集与颗粒控制', '["亚可见颗粒分析"]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151948', '抑菌剂与缓冲体系筛选', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151949', '预充式注射器适配', '["PFS相容性"]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151950', '西林瓶与胶塞相容性研究', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151951', '光照与振荡应力研究', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151952', '自身免疫与免疫原性风险评估', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151953', '制剂分析方法开发协作', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151954', '制剂工艺放大与验证', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL),
  ('SK151955', '团队与平台管理', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151764', 3, 2, NULL),
  ('SK151956', 'CMC资料撰写审核', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151955', 4, 2, NULL),
  ('SK151957', '制剂专利布局', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151955', 4, 2, NULL),
  ('SK151958', '制剂团队与预算管理', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151955', 4, 2, NULL),
  ('SK151959', '制剂平台技术路线规划', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151955', 4, 2, NULL),
  ('SK151960', '外部制剂CRO管理', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151955', 4, 2, NULL),
  ('SK151961', '跨部门CMC协调', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151955', 4, 2, NULL),
  ('SK151962', '制剂风险评估与控制策略', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151955', 4, 2, NULL),
  ('SK151963', '行业制剂新技术跟踪', '[]', 'SKILL', NULL, '["JC-152212YRS4"]', 'LLM_GEN', 'SK151955', 4, 2, NULL),
  ('EXP151964', '有大分子制剂从开发到获批经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带领团队完成一个大分子制剂从开发到获批上市"}', '["JC-152212YRS4"]', 'LLM_GEN', 'SK151942', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151942 大分子制剂开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151943 大分子制剂处方开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151944 黏度与高浓度制剂技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151945 冻干制剂工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151946 注射用制剂稳定性研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151947 蛋白聚集与颗粒控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151948 抑菌剂与缓冲体系筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151949 预充式注射器适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151950 西林瓶与胶塞相容性研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151951 光照与振荡应力研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151952 自身免疫与免疫原性风险评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151953 制剂分析方法开发协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151954 制剂工艺放大与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151955 团队与平台管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151956 CMC资料撰写审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151957 制剂专利布局 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151958 制剂团队与预算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151959 制剂平台技术路线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151960 外部制剂CRO管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151961 跨部门CMC协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151962 制剂风险评估与控制策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151963 行业制剂新技术跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151964 有大分子制剂从开发到获批经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 免疫细胞工艺研究员（职位码: JC-14I59ZIDAY）| 2026-11-29 | 编码区间 SK151965~EXP151984 | 来源清单 | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151965', '免疫细胞制备工艺', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151765', 3, 2, NULL),
  ('SK151966', 'PBMC分离与纯化', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL),
  ('SK151967', 'T细胞激活与扩增工艺', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL),
  ('SK151968', 'CAR-T细胞转导工艺', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL),
  ('SK151969', '病毒载体转染协作', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL),
  ('SK151970', '免疫细胞洗涤与浓缩', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL),
  ('SK151971', '细胞冻存与复苏工艺', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL),
  ('SK151972', '封闭式自动化工艺开发', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL),
  ('SK151973', '培养基与细胞因子优化', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL),
  ('SK151974', '单采血与患者物料衔接', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL),
  ('SK151975', '质粒与病毒批次衔接管理', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL),
  ('SK151976', '工艺开发与评价', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151765', 3, 2, NULL),
  ('SK151977', '工艺参数优化', '["激活扩增参数"]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151976', 4, 2, NULL),
  ('SK151978', '工艺稳定性与批间一致', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151976', 4, 2, NULL),
  ('SK151979', '细胞收获与放行检测协作', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151976', 4, 2, NULL),
  ('SK151980', '表型与效检测定协作', '["流式表型分析"]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151976', 4, 2, NULL),
  ('SK151981', '无菌工艺与洁净操作', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151976', 4, 2, NULL),
  ('SK151982', '工艺风险评估', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151976', 4, 2, NULL),
  ('SK151983', '从实验室到GMP放大支持', '[]', 'SKILL', NULL, '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151976', 4, 2, NULL),
  ('EXP151984', '有免疫细胞工艺开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成一个免疫细胞产品工艺开发并支持GMP生产"}', '["JC-14I59ZIDAY"]', 'LLM_GEN', 'SK151965', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151965 免疫细胞制备工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151966 PBMC分离与纯化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151967 T细胞激活与扩增工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151968 CAR-T细胞转导工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151969 病毒载体转染协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151970 免疫细胞洗涤与浓缩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151971 细胞冻存与复苏工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151972 封闭式自动化工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151973 培养基与细胞因子优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151974 单采血与患者物料衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151975 质粒与病毒批次衔接管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151976 工艺开发与评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151977 工艺参数优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151978 工艺稳定性与批间一致 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151979 细胞收获与放行检测协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151980 表型与效检测定协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151981 无菌工艺与洁净操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151982 工艺风险评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151983 从实验室到GMP放大支持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151984 有免疫细胞工艺开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 免疫细胞治疗研究员（职位码: JC-1ZWMU16FEC）| 2026-11-29 | 编码区间 SK151985~EXP152003 | 来源清单 [993000022] 细胞治疗产品研究与评价技术指导原则 | 国家药监局药审中心 | https://www.cde.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151985', '作用机制研究', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151765', 3, 2, NULL),
  ('SK151986', 'CAR分子设计与验证', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151985', 4, 2, NULL),
  ('SK151987', '靶点选择与验证', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151985', 4, 2, NULL),
  ('SK151988', '肿瘤微环境互作研究', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151985', 4, 2, NULL),
  ('SK151989', '免疫检查点抵抗机制研究', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151985', 4, 2, NULL),
  ('SK151990', '通用型细胞治疗技术研究', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151985', 4, 2, NULL),
  ('SK151991', '作用机制文献跟踪', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151985', 4, 2, NULL),
  ('SK151992', '药效与安全评价', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151765', 3, 2, NULL),
  ('SK151993', '体外杀伤实验评价', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151992', 4, 2, NULL),
  ('SK151994', '细胞因子释放评价', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151992', 4, 2, NULL),
  ('SK151995', '细胞治疗安全性与脱靶评估', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'MINED', 'SK151992', 4, 2, '[993000022]'),
  ('SK151996', '高内涵成像分析应用', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151992', 4, 2, NULL),
  ('SK151997', '单细胞测序数据应用', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151992', 4, 2, NULL),
  ('SK151998', '临床方案与研究者沟通协作', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151992', 4, 2, NULL),
  ('SK151999', '动物实验伦理与合规执行', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC","JC-19PWTZP10Y"]', 'LLM_GEN', 'SK151992', 4, 2, NULL),
  ('SK152000', '与工艺团队可制造性沟通', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151985', 4, 2, NULL),
  ('SK152001', '研究项目管理与汇报', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151985', 4, 2, NULL),
  ('SK152002', '临床样品检测方法协作', '[]', 'SKILL', NULL, '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151992', 4, 2, NULL),
  ('EXP152003', '有细胞治疗药理研究经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成一个细胞治疗项目的体外体内药效与安全评价"}', '["JC-1ZWMU16FEC"]', 'LLM_GEN', 'SK151992', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151985 作用机制研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151986 CAR分子设计与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151987 靶点选择与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151988 肿瘤微环境互作研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151989 免疫检查点抵抗机制研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151990 通用型细胞治疗技术研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151991 作用机制文献跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151992 药效与安全评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151993 体外杀伤实验评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151994 细胞因子释放评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151996 高内涵成像分析应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151997 单细胞测序数据应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151998 临床方案与研究者沟通协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151999 动物实验伦理与合规执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152000 与工艺团队可制造性沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152001 研究项目管理与汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152002 临床样品检测方法协作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152003 有细胞治疗药理研究经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 干细胞平台开发研究员（职位码: JC-1PUJDPVPGR）| 2026-11-29 | 编码区间 SK152004~EXP152023 | 来源清单 [993000022] 细胞治疗产品研究与评价技术指导原则 | 国家药监局药审中心 | https://www.cde.org.cn/ [993000023] 中华人民共和国生物安全法 | 全国人大常委会 | https://flk.npc.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152004', '干细胞培养分化', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK151765', 3, 2, NULL),
  ('SK152005', '干细胞分离与原代培养', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152004', 4, 2, NULL),
  ('SK152006', '干细胞扩增工艺开发', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152004', 4, 2, NULL),
  ('SK152007', '定向分化方案开发', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152004', 4, 2, NULL),
  ('SK152008', '无饲层培养体系开发', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152004', 4, 2, NULL),
  ('SK152009', '类器官培养技术应用', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152004', 4, 2, NULL),
  ('SK152010', '干细胞冻存与复苏工艺', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152004', 4, 2, NULL),
  ('SK152011', '分化效率与功能评价', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152004', 4, 2, NULL),
  ('SK152012', '质量与检定', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK151765', 3, 2, NULL),
  ('SK152013', '多能性标志物检测', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152012', 4, 2, NULL),
  ('SK152014', '三系分化能力评估', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152012', 4, 2, NULL),
  ('SK152015', '干细胞库管理', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152012', 4, 2, NULL),
  ('SK152016', '支原体与无菌检测协作', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152012', 4, 2, NULL),
  ('SK152017', '核型与遗传稳定性检测协作', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152012', 4, 2, NULL),
  ('SK152018', '干细胞质量标准建立', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'MINED', 'SK152012', 4, 2, '[993000022]'),
  ('SK152019', '细胞治疗申报资料支持', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'MINED', 'SK152012', 4, 2, '[993000022]'),
  ('SK152020', '生物安全合规管理', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'MINED', 'SK152012', 4, 2, '[993000023]'),
  ('SK152021', '平台标准化流程建设', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152012', 4, 2, NULL),
  ('SK152022', '外部学术合作管理', '[]', 'SKILL', NULL, '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152004', 4, 2, NULL),
  ('EXP152023', '有干细胞培养或分化经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成一种干细胞的培养扩增或定向分化体系"}', '["JC-1PUJDPVPGR"]', 'LLM_GEN', 'SK152004', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152004 干细胞培养分化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152005 干细胞分离与原代培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152006 干细胞扩增工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152007 定向分化方案开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152008 无饲层培养体系开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152009 类器官培养技术应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152010 干细胞冻存与复苏工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152011 分化效率与功能评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152012 质量与检定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152013 多能性标志物检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152014 三系分化能力评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152015 干细胞库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152016 支原体与无菌检测协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152017 核型与遗传稳定性检测协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152021 平台标准化流程建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152022 外部学术合作管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152023 有干细胞培养或分化经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 大分子生物分析研究员（职位码: JC-1RD99NG7FF）| 2026-11-29 | 编码区间 SK152024~EXP152044 | 来源清单 | 覆盖: 23条(新21+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152024', '生物分析方法', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK151766', 3, 2, NULL),
  ('SK152025', '配体结合分析法开发', '["LBA方法开发"]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152026', 'ELISA定量方法开发', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152027', 'MSD电化学发光检测开发', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152028', '生物样品前处理方法', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152029', '方法学验证执行', '["精密度准确度回收率验证"]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152030', '选择性与稀释线性验证', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152031', '稳定性与基质效应评估', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152032', '桥接实验设计', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152033', '大分子LC-MS方法协作', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152034', '免疫原性与样品分析', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK151766', 3, 2, NULL),
  ('SK152035', '抗药抗体检测开发', '["ADA检测"]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152034', 4, 2, NULL),
  ('SK152036', '中和抗体检测开发', '["NAb检测"]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152034', 4, 2, NULL),
  ('SK152037', '样品分析与数据管理', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152034', 4, 2, NULL),
  ('SK152038', '药代动力学样本分析支持', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152034', 4, 2, NULL),
  ('SK152039', '参考品与质控品管理', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152034', 4, 2, NULL),
  ('SK152040', 'GLP合规数据记录', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152034', 4, 2, NULL),
  ('SK152041', '试剂与耗材管理', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152042', '实验室仪器校准与维护', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL),
  ('SK152043', '跨部门样品流转协调', '[]', 'SKILL', NULL, '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152034', 4, 2, NULL),
  ('EXP152044', '有生物分析GLP项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整参与过一个GLP生物分析方法开发与样品分析项目"}', '["JC-1RD99NG7FF"]', 'LLM_GEN', 'SK152024', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152024 生物分析方法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152025 配体结合分析法开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152026 ELISA定量方法开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152027 MSD电化学发光检测开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152028 生物样品前处理方法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152029 方法学验证执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152030 选择性与稀释线性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152031 稳定性与基质效应评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152032 桥接实验设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152033 大分子LC-MS方法协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152034 免疫原性与样品分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152035 抗药抗体检测开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152036 中和抗体检测开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152037 样品分析与数据管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152038 药代动力学样本分析支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152039 参考品与质控品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152040 GLP合规数据记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152041 试剂与耗材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152042 实验室仪器校准与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152043 跨部门样品流转协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152044 有生物分析GLP项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 生物分析经理（职位码: JC-15ZTZTGOVQ）| 2026-11-29 | 编码区间 SK152045~EXP152066 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152045', '生物分析管理', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK151766', 3, 2, NULL),
  ('SK152046', '生物分析实验室管理', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL),
  ('SK152047', '方法开发优先级管理', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL),
  ('SK152048', '项目进度与交付管理', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL),
  ('SK152049', '分析团队建设与考核', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL),
  ('SK152050', '报告审核与签发管理', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL),
  ('SK152051', '数据完整性与审计追踪管理', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL),
  ('SK152052', '仪器资产与预算管理', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL),
  ('SK152053', '分析偏离与调查管理', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL),
  ('SK152054', '生物样本库管理', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL),
  ('SK152055', '人员培训与资格认证体系', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL),
  ('SK152056', '合规与外部协同', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK151766', 3, 2, NULL),
  ('SK152057', 'GLP与GCLP体系维护', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152056', 4, 2, NULL),
  ('SK152058', '审计与检查应对', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152056', 4, 2, NULL),
  ('SK152059', '客户委托项目管理', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152056', 4, 2, NULL),
  ('SK152060', '外包与供应商质量评估', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152056', 4, 2, NULL),
  ('SK152061', '方法转移与验证策略', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152056', 4, 2, NULL),
  ('SK152062', '跨部门申报资料支持', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152056', 4, 2, NULL),
  ('SK152063', '检测平台技术路线决策', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152056', 4, 2, NULL),
  ('SK152064', '统计分析与报告标准应用', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152056', 4, 2, NULL),
  ('SK152065', '行业指导原则跟踪', '[]', 'SKILL', NULL, '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152056', 4, 2, NULL),
  ('EXP152066', '有生物分析团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理生物分析团队两年以上并按期交付多个委托项目"}', '["JC-15ZTZTGOVQ"]', 'LLM_GEN', 'SK152045', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152045 生物分析管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152046 生物分析实验室管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152047 方法开发优先级管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152048 项目进度与交付管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152049 分析团队建设与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152050 报告审核与签发管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152051 数据完整性与审计追踪管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152052 仪器资产与预算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152053 分析偏离与调查管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152054 生物样本库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152055 人员培训与资格认证体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152056 合规与外部协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152057 GLP与GCLP体系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152058 审计与检查应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152059 客户委托项目管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152060 外包与供应商质量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152061 方法转移与验证策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152062 跨部门申报资料支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152063 检测平台技术路线决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152064 统计分析与报告标准应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152065 行业指导原则跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152066 有生物分析团队管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 药理药效研究岗（职位码: JC-11RVLS0FTT）| 2026-11-29 | 编码区间 SK152067~EXP152085 | 来源清单 | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152067', '体内药效研究', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK151766', 3, 2, NULL),
  ('SK152068', '药效模型选择与建立', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL),
  ('SK152069', '给药方案设计与执行', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL),
  ('SK152070', '药效指标测定与数据分析', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL),
  ('SK152071', 'PK PD关联分析', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL),
  ('SK152072', '剂量探索与量效关系', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL),
  ('SK152073', '表型与症状评分体系', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL),
  ('SK152074', '安全药理初步评价', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL),
  ('SK152075', '生物标志物检测分析', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL),
  ('SK152076', '竞品药效数据调研', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL),
  ('SK152077', '动物实验管理', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK151766', 3, 2, NULL),
  ('SK152078', '动物实验操作', '["小鼠给药采血"]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152077', 4, 2, NULL),
  ('SK152079', '动物模型伦理合规', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152077', 4, 2, NULL),
  ('SK152080', '实验动物采购与检疫管理', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152077', 4, 2, NULL),
  ('SK152081', '动物房环境与设施管理', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152077', 4, 2, NULL),
  ('SK152082', '病理取材与组织处理协作', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152077', 4, 2, NULL),
  ('SK152083', 'CRO药效外包管理', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152077', 4, 2, NULL),
  ('SK152084', '与化学与工艺团队协作', '[]', 'SKILL', NULL, '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL),
  ('EXP152085', '有药效学研究项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成至少一个品种的药效学研究并形成报告"}', '["JC-11RVLS0FTT"]', 'LLM_GEN', 'SK152067', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152067 体内药效研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152068 药效模型选择与建立 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152069 给药方案设计与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152070 药效指标测定与数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152071 PK PD关联分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152072 剂量探索与量效关系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152073 表型与症状评分体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152074 安全药理初步评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152075 生物标志物检测分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152076 竞品药效数据调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152077 动物实验管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152078 动物实验操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152079 动物模型伦理合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152080 实验动物采购与检疫管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152081 动物房环境与设施管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152082 病理取材与组织处理协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152083 CRO药效外包管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152084 与化学与工艺团队协作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152085 有药效学研究项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 体外药效筛选研究岗（职位码: JC-14V59KOE0U）| 2026-11-29 | 编码区间 SK152086~EXP152105 | 来源清单 | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152086', '体外筛选', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK151766', 3, 2, NULL),
  ('SK152087', '化合物体外活性筛选', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152086', 4, 2, NULL),
  ('SK152088', '细胞增殖抑制检测', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152086', 4, 2, NULL),
  ('SK152089', 'IC50与量效曲线分析', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152086', 4, 2, NULL),
  ('SK152090', '高内涵筛选应用', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152086', 4, 2, NULL),
  ('SK152091', '耐药细胞株筛选', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152086', 4, 2, NULL),
  ('SK152092', '联合用药协同评价', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152086', 4, 2, NULL),
  ('SK152093', '筛选方法开发与优化', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152086', 4, 2, NULL),
  ('SK152094', '筛选批量操作与排产', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152086', 4, 2, NULL),
  ('SK152095', '阳性对照药物管理', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152086', 4, 2, NULL),
  ('SK152096', '筛选体系维护', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK151766', 3, 2, NULL),
  ('SK152097', '靶点下游通路验证', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152096', 4, 2, NULL),
  ('SK152098', 'Western Blot蛋白检测', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152096', 4, 2, NULL),
  ('SK152099', 'qPCR基因表达检测', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152096', 4, 2, NULL),
  ('SK152100', '流式细胞术筛选应用', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152096', 4, 2, NULL),
  ('SK152101', '细胞模型库维护', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152096', 4, 2, NULL),
  ('SK152102', '筛选数据管理系统使用', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152096', 4, 2, NULL),
  ('SK152103', '候选化合物优先级排序', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152096', 4, 2, NULL),
  ('SK152104', '与合成团队迭代协作', '[]', 'SKILL', NULL, '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152096', 4, 2, NULL),
  ('EXP152105', '有体外药效筛选项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过千级化合物批量筛选并输出排序报告"}', '["JC-14V59KOE0U"]', 'LLM_GEN', 'SK152086', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152086 体外筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152087 化合物体外活性筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152088 细胞增殖抑制检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152089 IC50与量效曲线分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152090 高内涵筛选应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152091 耐药细胞株筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152092 联合用药协同评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152093 筛选方法开发与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152094 筛选批量操作与排产 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152095 阳性对照药物管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152096 筛选体系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152097 靶点下游通路验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152098 Western Blot蛋白检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152099 qPCR基因表达检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152100 流式细胞术筛选应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152101 细胞模型库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152102 筛选数据管理系统使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152103 候选化合物优先级排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152104 与合成团队迭代协作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152105 有体外药效筛选项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-102 生物·制药 × 职位 肿瘤生物学研究员（职位码: JC-19PWTZP10Y）| 2026-11-29 | 编码区间 SK152106~SK152116 | 来源清单 | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152106', '肿瘤模型研究', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK151766', 3, 2, NULL),
  ('SK152107', '肿瘤细胞系培养与建模', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152106', 4, 2, NULL),
  ('SK152108', '肿瘤异种移植模型建立', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152106', 4, 2, NULL),
  ('SK152109', '类器官肿瘤模型应用', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152106', 4, 2, NULL),
  ('SK152110', '体外肿瘤转化平台实验', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152106', 4, 2, NULL),
  ('SK152111', '小鼠肿瘤给药与测量', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152106', 4, 2, NULL),
  ('SK152112', '肿瘤影像与体积分析', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152106', 4, 2, NULL),
  ('SK152113', '组织病理取材协作', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152106', 4, 2, NULL),
  ('SK152114', '基因编辑肿瘤模型协作', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152106', 4, 2, NULL),
  ('SK152115', '人源化小鼠模型应用', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152106', 4, 2, NULL),
  ('SK152117', '机制研究', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK151766', 3, 2, NULL),
  ('SK152118', '肿瘤免疫微环境研究', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152117', 4, 2, NULL),
  ('SK152119', '耐药机制研究', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152117', 4, 2, NULL),
  ('SK152120', '肿瘤标志物验证', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152117', 4, 2, NULL),
  ('SK152121', '流式与免疫组化分析', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152117', 4, 2, NULL),
  ('SK152122', '数据统计与图表制作', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152117', 4, 2, NULL),
  ('SK152123', '肿瘤靶点文献跟踪', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152117', 4, 2, NULL),
  ('EXP152124', '有肿瘤生物学研究经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责一个肿瘤体内体外研究课题并结题"}', '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152106', 4, 2, NULL),
  ('SK152116', '肿瘤干细胞亚群研究', '[]', 'SKILL', NULL, '["JC-19PWTZP10Y"]', 'LLM_GEN', 'SK152117', 4, 2, NULL); -- N7原位修正: 父码由NULL改为SK152117

COMMIT;
-- [REVIEW] SK152106 肿瘤模型研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152107 肿瘤细胞系培养与建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152108 肿瘤异种移植模型建立 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152109 类器官肿瘤模型应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152110 体外肿瘤转化平台实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152111 小鼠肿瘤给药与测量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152112 肿瘤影像与体积分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152113 组织病理取材协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152114 基因编辑肿瘤模型协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152115 人源化小鼠模型应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152117 机制研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152118 肿瘤免疫微环境研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152119 耐药机制研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152120 肿瘤标志物验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152121 流式与免疫组化分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152122 数据统计与图表制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152123 肿瘤靶点文献跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152124 有肿瘤生物学研究经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152116 肿瘤干细胞亚群研究 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+生物制药JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-102 生物·制药 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480055~EXP480062 | 来源清单 [998300001] | 覆盖: 抗体细胞株/细胞培养发酵/纯化制剂/细胞治疗/生物分析药理 5 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量词条全部带行业限定词，无违规通用词
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480055', '有杂交瘤或单B细胞抗体筛选经验', '["单B细胞抗体筛选经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成2轮以上杂交瘤或单B细胞抗体筛选并获先导分子"}', '["JC-10ITQ5UXN8","JC-1PS1QR075H"]', 'MINED', 'SK151762', 3, 2, '[998300001]'),
  ('EXP480056', '有细胞株稳定性与生产力评估经验', '["细胞株稳定性评估经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成3株以上细胞株传代稳定性与产量评估并交付报告"}', '["JC-188MZC1UEZ"]', 'MINED', 'SK151762', 3, 2, '[998300001]'),
  ('EXP480057', '有生物反应器参数控制与放大经验', '["生物反应器放大经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作生物反应器完成1次以上规模放大且批产物合格"}', '["JC-105A0L4JS8","JC-1I4BHU9XNE"]', 'MINED', 'SK151763', 3, 2, '[998300001]'),
  ('EXP480058', '有层析柱效评估与填料复用管理经验', '["层析填料管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理层析柱效评估与填料寿命研究满1年"}', '["JC-12XP33EY6Z","JC-18CIUGFH3A"]', 'MINED', 'SK151764', 3, 2, '[998300001]'),
  ('EXP480059', '有蛋白制剂处方筛选与稳定性研究经验', '["蛋白制剂处方筛选经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上蛋白制剂处方筛选并完成稳定性研究"}', '["JC-152212YRS4"]', 'MINED', 'SK151764', 3, 2, '[998300001]'),
  ('EXP480060', '有CAR-T细胞制备质控经验', '["CAR-T制备质控经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与10批次以上CAR-T细胞制备并执行放行质控"}', '["JC-1ZWMU16FEC","JC-14I59ZIDAY"]', 'MINED', 'SK151765', 3, 2, '[998300001]'),
  ('EXP480061', '有生物药ICH稳定性与放行标准制定经验', '["生物药放行标准经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"按ICH主导制定1个以上生物药稳定性方案与放行标准"}', '["JC-15ZTZTGOVQ"]', 'MINED', 'SK151766', 3, 2, '[998300001]'),
  ('EXP480062', '有动物药效模型建立与评价经验', '["动物药效模型经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立建立2种以上动物药效模型并完成药效评价"}', '["JC-11RVLS0FTT","JC-19PWTZP10Y"]', 'MINED', 'SK151766', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480055 有杂交瘤或单B细胞抗体筛选经验 待人工复核
-- [REVIEW] EXP480056 有细胞株稳定性与生产力评估经验 待人工复核
-- [REVIEW] EXP480057 有生物反应器参数控制与放大经验 待人工复核
-- [REVIEW] EXP480058 有层析柱效评估与填料复用管理经验 待人工复核
-- [REVIEW] EXP480059 有蛋白制剂处方筛选与稳定性研究经验 待人工复核
-- [REVIEW] EXP480060 有CAR-T细胞制备质控经验 待人工复核
-- [REVIEW] EXP480061 有生物药ICH稳定性与放行标准制定经验 待人工复核
-- [REVIEW] EXP480062 有动物药效模型建立与评价经验 待人工复核
