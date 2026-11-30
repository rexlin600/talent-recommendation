-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-097 制药·医疗 技能树 | 2026-11-29 | N7 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+
-- =============================================================
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK150001~SK150006 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150001', '制药·医疗行业技能域', '["制药医疗行业","医药行业"]', 'SKILL', NULL, '["JC-15O2QOM8YV","JC-13QVZ0217L","JC-11KIU9IUGL"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK150002', '药物研发技能域', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV","JC-13QVZ0217L","JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150001', 2, 2, NULL),
  ('SK150003', '生产与工艺技能域', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0","JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150001', 2, 2, NULL),
  ('SK150004', '药品质量技能域', '[]', 'SKILL', NULL, '["JC-110O8DF3E8","JC-15ED18B0NN","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150001', 2, 2, NULL),
  ('SK150005', '注册与法规技能域', '[]', 'SKILL', NULL, '["JC-1636JCWHY8","JC-1V0YQC7CPJ","JC-13G346J7PN"]', 'LLM_GEN', 'SK150001', 2, 2, NULL),
  ('SK150006', '商业化技能域', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK150001 制药·医疗行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150002 药物研发技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150003 生产与工艺技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150004 药品质量技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150005 注册与法规技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150006 商业化技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药物研发研究员（职位码: JC-15O2QOM8YV）| 2026-11-29 | 编码区间 SK150007~EXP150026 | 来源清单 [993000003] 药品注册管理办法(国家市场监督管理总局令第27号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150007', '药物发现与立项评估', '["新药立项"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150008', '靶点研究与验证', '["靶点筛选"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150007', 4, 2, NULL),
  ('SK150009', '计算机辅助药物设计', '["CADD"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150007', 4, 2, NULL),
  ('SK150010', '先导化合物优化', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150007', 4, 2, NULL),
  ('SK150011', '构效关系分析', '["SAR分析"]', 'SKILL', NULL, '["JC-15O2QOM8YV","JC-14STQEBTPI"]', 'LLM_GEN', 'SK150007', 4, 2, NULL),
  ('SK150012', '虚拟筛选与分子对接', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150007', 4, 2, NULL),
  ('SK150013', '生物标志物研究', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150007', 4, 2, NULL),
  ('SK150014', '临床前药理与药效评价', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150015', '体外药效筛选', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150014', 4, 2, NULL),
  ('SK150016', '体内药效模型评价', '["动物模型造模"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150014', 4, 2, NULL),
  ('SK150017', '药代动力学研究', '["ADME研究"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150014', 4, 2, NULL),
  ('SK150018', '安全药理与毒理初步评价', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150014', 4, 2, NULL),
  ('SK150019', '细胞与分子生物学实验技术', '["WB流式qPCR"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150014', 4, 2, NULL),
  ('SK150020', '实验记录规范与数据完整性', '["GLP数据记录"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150014', 4, 2, NULL),
  ('SK150021', '研发项目管理与申报支持', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150022', '研发项目计划与进度管理', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150021', 4, 2, NULL),
  ('SK150023', 'IND申报资料撰写支持', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'MINED', 'SK150021', 4, 2, '[993000003]'),
  ('SK150024', 'CRO与供应商协同管理', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150021', 4, 2, NULL),
  ('SK150025', '药物研发文献与数据库应用', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('EXP150026', '有创新药临床前开发全流程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担过至少一个创新药项目从靶点确认到IND申报的完整临床前开发"}', '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150021', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150007 药物发现与立项评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150008 靶点研究与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150009 计算机辅助药物设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150010 先导化合物优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150011 构效关系分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150012 虚拟筛选与分子对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150013 生物标志物研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150014 临床前药理与药效评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150015 体外药效筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150016 体内药效模型评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150017 药代动力学研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150018 安全药理与毒理初步评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150019 细胞与分子生物学实验技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150020 实验记录规范与数据完整性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150021 研发项目管理与申报支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150022 研发项目计划与进度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150024 CRO与供应商协同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150025 药物研发文献与数据库应用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150026 有创新药临床前开发全流程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药物合成研究员（职位码: JC-13QVZ0217L）| 2026-11-29 | 编码区间 SK150027~EXP150048 | 来源清单 | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150027', '有机合成路线设计', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150028', '路线设计与逆合成分析', '["逆合成分析"]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150027', 4, 2, NULL),
  ('SK150029', '关键中间体合成', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150027', 4, 2, NULL),
  ('SK150030', '手性合成与手性拆分', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150027', 4, 2, NULL),
  ('SK150031', '反应机理分析与优化', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150027', 4, 2, NULL),
  ('SK150032', '工艺放大与中试', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150033', '小试工艺开发', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150032', 4, 2, NULL),
  ('SK150034', '中试放大与工艺验证', '["放大工艺"]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150032', 4, 2, NULL),
  ('SK150035', '重结晶与纯化工艺', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150032', 4, 2, NULL),
  ('SK150036', '溶剂回收与三废控制', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150032', 4, 2, NULL),
  ('SK150037', '合成质量与安全', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150038', '基因毒性杂质控制', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150039', '危险化学反应安全评估', '["反应安全风险"]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150040', '无水无氧反应操作', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150041', '氢化与高压反应操作', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150042', '合成工艺规程与SOP编写', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150043', '原料药晶型与粒度控制', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150044', '合成工艺成本优化', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150045', '结构确证技术', '["NMR确证"]', 'SKILL', NULL, '["JC-13QVZ0217L","JC-14STQEBTPI"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150046', '原料药杂质谱分析', '["杂质研究"]', 'SKILL', NULL, '["JC-13QVZ0217L","JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150047', '小试工艺交接', '[]', 'SKILL', NULL, '["JC-13QVZ0217L","JC-14STQEBTPI"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('EXP150048', '有原料药工艺开发到放大经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过至少一条原料药合成路线的小试到中试放大并支撑工艺验证"}', '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150027 有机合成路线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150028 路线设计与逆合成分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150029 关键中间体合成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150030 手性合成与手性拆分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150031 反应机理分析与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150032 工艺放大与中试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150033 小试工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150034 中试放大与工艺验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150035 重结晶与纯化工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150036 溶剂回收与三废控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150037 合成质量与安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150038 基因毒性杂质控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150039 危险化学反应安全评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150040 无水无氧反应操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150041 氢化与高压反应操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150042 合成工艺规程与SOP编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150043 原料药晶型与粒度控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150044 合成工艺成本优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150045 结构确证技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150046 原料药杂质谱分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150047 小试工艺交接 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150048 有原料药工艺开发到放大经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药物分析高级研究员（职位码: JC-11KIU9IUGL）| 2026-11-29 | 编码区间 SK150049~EXP150068 | 来源清单 [993000004] 中华人民共和国药典(2020年版) | 国家药典委员会 | https://www.nmpa.gov.cn/chp/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150049', '分析方法开发与验证', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150050', 'HPLC分析方法开发', '["液相方法开发"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),
  ('SK150051', 'GC与GC-MS分析', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),
  ('SK150052', 'LC-MS结构确证', '["质谱结构确证"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),
  ('SK150053', '分析方法学验证', '["方法验证"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),
  ('SK150054', '溶出度测定与曲线研究', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),
  ('SK150055', '光谱分析技术', '["红外紫外光谱"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),
  ('SK150056', '滴定与理化分析', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),
  ('SK150057', '质量标准研究', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150058', '药典标准应用', '["中国药典标准"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'MINED', 'SK150057', 4, 2, '[993000004]'),
  ('SK150059', '原料药与制剂质量标准制定', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150057', 4, 2, NULL),
  ('SK150060', '标准品与对照品管理', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150057', 4, 2, NULL),
  ('SK150061', 'OOS调查与偏差分析', '["检验偏差调查"]', 'SKILL', NULL, '["JC-11KIU9IUGL","JC-15ED18B0NN"]', 'LLM_GEN', 'SK150057', 4, 2, NULL),
  ('SK150062', '稳定性与数据完整性', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150063', '影响因素与加速试验', '["稳定性试验设计"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150062', 4, 2, NULL),
  ('SK150064', '长期稳定性监测', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150062', 4, 2, NULL),
  ('SK150065', '实验数据完整性管理', '["ALCOA数据原则"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150062', 4, 2, NULL),
  ('SK150066', '分析报告与CTD资料撰写', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150062', 4, 2, NULL),
  ('SK150067', '清洁验证分析方法支持', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL","JC-110O8DF3E8"]', 'LLM_GEN', 'SK150062', 4, 2, NULL),
  ('EXP150068', '有分析方法开发到质量标准建立经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过至少两个品种的分析方法开发与质量标准建立并获受理"}', '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150062', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150049 分析方法开发与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150050 HPLC分析方法开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150051 GC与GC-MS分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150052 LC-MS结构确证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150053 分析方法学验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150054 溶出度测定与曲线研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150055 光谱分析技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150056 滴定与理化分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150057 质量标准研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150059 原料药与制剂质量标准制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150060 标准品与对照品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150061 OOS调查与偏差分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150062 稳定性与数据完整性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150063 影响因素与加速试验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150064 长期稳定性监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150065 实验数据完整性管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150066 分析报告与CTD资料撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150067 清洁验证分析方法支持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150068 有分析方法开发到质量标准建立经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药物化学专员（职位码: JC-14STQEBTPI）| 2026-11-29 | 编码区间 SK150069~EXP150087 | 来源清单 | 覆盖: 23条(新19+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150069', '药物分子设计与合成', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150070', '化合物结构设计', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),
  ('SK150071', '分子砌块采购与管理', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),
  ('SK150072', '常规有机合成操作', '["柱层析纯化"]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),
  ('SK150073', '化合物纯化与结构确证', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),
  ('SK150074', '化合物活性数据跟踪', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),
  ('SK150075', '组合化学合成', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),
  ('SK150076', '高通量合成与纯化', '["平行合成"]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),
  ('SK150077', '化合物库与分析', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150078', '化合物库构建与管理', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),
  ('SK150079', '注册化合物编号与信息管理', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),
  ('SK150080', '专利化合物规避设计', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),
  ('SK150081', '药物化学实验安全操作', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),
  ('SK150082', '化合物理化性质预测', '["logP溶解度预测"]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),
  ('SK150083', '靶点结合机制分析', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),
  ('SK150084', '合成副产物分离与鉴定', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),
  ('SK150085', '合成收率与成本核算', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),
  ('SK150086', '化学试剂与耗材管理', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),
  ('EXP150087', '有快速合成迭代交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度完成不少于50个目标分子的合成交付并支撑活性筛选"}', '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150069 药物分子设计与合成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150070 化合物结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150071 分子砌块采购与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150072 常规有机合成操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150073 化合物纯化与结构确证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150074 化合物活性数据跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150075 组合化学合成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150076 高通量合成与纯化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150077 化合物库与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150078 化合物库构建与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150079 注册化合物编号与信息管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150080 专利化合物规避设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150081 药物化学实验安全操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150082 化合物理化性质预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150083 靶点结合机制分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150084 合成副产物分离与鉴定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150085 合成收率与成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150086 化学试剂与耗材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150087 有快速合成迭代交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 多肽药物工程师（职位码: JC-14JK2NEAKH）| 2026-11-29 | 编码区间 SK150088~EXP150108 | 来源清单 | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150088', '多肽合成与工艺', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150089', '固相多肽合成', '["SPPS"]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),
  ('SK150090', '多肽裂解与侧链脱保护', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),
  ('SK150091', '非天然氨基酸引入', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),
  ('SK150092', '多肽修饰与偶联', '["PEG修饰"]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),
  ('SK150093', '多肽中试放大', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),
  ('SK150094', '多肽合成路线优化', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),
  ('SK150095', '多肽药物开发项目协同', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),
  ('SK150096', '多肽纯化与质控', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150097', '多肽反相制备纯化', '["RP-HPLC制备"]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150098', '多肽纯度与含量分析', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150099', '多肽有关物质研究', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150100', '多肽冻干工艺', '["冻干制剂"]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150101', '离子交换与凝胶纯化', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150102', '多肽结构确证', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150103', '多肽稳定性研究', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150104', '分离纯化设备操作', '["制备液相设备"]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150105', '多肽原料与保护氨基酸管理', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150106', '多肽合成试剂与成本管理', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150107', '多肽药物中试交接与批记录', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('EXP150108', '有多肽合成到冻干完整交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成过至少一个多肽品种从合成纯化到冻干成品的完整交付"}', '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150088 多肽合成与工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150089 固相多肽合成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150090 多肽裂解与侧链脱保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150091 非天然氨基酸引入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150092 多肽修饰与偶联 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150093 多肽中试放大 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150094 多肽合成路线优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150095 多肽药物开发项目协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150096 多肽纯化与质控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150097 多肽反相制备纯化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150098 多肽纯度与含量分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150099 多肽有关物质研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150100 多肽冻干工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150101 离子交换与凝胶纯化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150102 多肽结构确证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150103 多肽稳定性研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150104 分离纯化设备操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150105 多肽原料与保护氨基酸管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150106 多肽合成试剂与成本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150107 多肽药物中试交接与批记录 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150108 有多肽合成到冻干完整交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 制剂技术工程师（职位码: JC-12IK8ANZTF）| 2026-11-29 | 编码区间 SK150109~EXP150130 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150109', '制剂处方与剂型开发', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150110', '口服固体制剂处方开发', '["片剂胶囊处方"]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150109', 4, 2, NULL),
  ('SK150111', '缓控释制剂设计', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150109', 4, 2, NULL),
  ('SK150112', '难溶性药物增溶技术', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150109', 4, 2, NULL),
  ('SK150113', '制剂辅料相容性研究', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150109', 4, 2, NULL),
  ('SK150114', '靶向制剂设计', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150109', 4, 2, NULL),
  ('SK150115', '半固体与液体制剂开发', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150109', 4, 2, NULL),
  ('SK150116', '制剂工艺与放大', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150117', '湿法制粒与压片工艺', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),
  ('SK150118', '包衣工艺开发', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),
  ('SK150119', '制剂中试放大与工艺验证', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),
  ('SK150120', '溶出曲线相似性评价', '["f2相似性评价"]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),
  ('SK150121', '注射剂与冻干工艺开发', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),
  ('SK150122', '无菌制剂灌装工艺', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF","JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),
  ('SK150123', '溶出仪与制剂设备操作', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),
  ('SK150124', '制剂稳定性考察', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150125', '包装材料相容性研究', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150126', '制剂设备选型与URS', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150127', '原辅料供应商评价', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF","JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150128', '制剂专利与规避设计', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150129', '制剂技术交接文件编写', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('EXP150130', '有制剂处方到中试放大经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过至少一个口服固体制剂品种从处方筛选到中试放大"}', '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150109 制剂处方与剂型开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150110 口服固体制剂处方开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150111 缓控释制剂设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150112 难溶性药物增溶技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150113 制剂辅料相容性研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150114 靶向制剂设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150115 半固体与液体制剂开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150116 制剂工艺与放大 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150117 湿法制粒与压片工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150118 包衣工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150119 制剂中试放大与工艺验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150120 溶出曲线相似性评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150121 注射剂与冻干工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150122 无菌制剂灌装工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150123 溶出仪与制剂设备操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150124 制剂稳定性考察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150125 包装材料相容性研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150126 制剂设备选型与URS | LLM_GEN 待人工补充来源
-- [REVIEW] SK150127 原辅料供应商评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150128 制剂专利与规避设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150129 制剂技术交接文件编写 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150130 有制剂处方到中试放大经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 中药研究员（职位码: JC-1RT1LNPL1K）| 2026-11-29 | 编码区间 SK150131~EXP150152 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150131', '中药资源与提取工艺', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150132', '中药材鉴定与基原确认', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),
  ('SK150133', '中药炮制工艺研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),
  ('SK150134', '中药提取与浓缩工艺', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),
  ('SK150135', '中药复方配伍研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),
  ('SK150136', '挥发油与有效成分分离', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),
  ('SK150137', '提取设备与中试放大', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),
  ('SK150138', '中药质量标准研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150139', '中药指纹图谱研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150140', '中药重金属与农残控制', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150141', '中药质量标准制定', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150142', '药食同源产品开发', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150143', '中药稳定性研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150144', '中药配方颗粒研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150145', '中药检验与水分灰分测定', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150146', '中药饮片与提取物标准研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150147', '中药药效学评价', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150148', '中药网络药理学分析', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150149', '中药专利与文献分析', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150150', '中药材追溯与供应商审计', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150151', '中药新药申报资料支持', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('EXP150152', '有中药新药或院内制剂研究经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与过至少一个中药新药或医疗机构制剂的完整研究开发"}', '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150131 中药资源与提取工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150132 中药材鉴定与基原确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150133 中药炮制工艺研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150134 中药提取与浓缩工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150135 中药复方配伍研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150136 挥发油与有效成分分离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150137 提取设备与中试放大 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150138 中药质量标准研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150139 中药指纹图谱研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150140 中药重金属与农残控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150141 中药质量标准制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150142 药食同源产品开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150143 中药稳定性研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150144 中药配方颗粒研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150145 中药检验与水分灰分测定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150146 中药饮片与提取物标准研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150147 中药药效学评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150148 中药网络药理学分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150149 中药专利与文献分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150150 中药材追溯与供应商审计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150151 中药新药申报资料支持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150152 有中药新药或院内制剂研究经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药品生产技术员（职位码: JC-O2YQO0PG0）| 2026-11-29 | 编码区间 SK150153~EXP150172 | 来源清单 [993000002] 药品生产质量管理规范(2010年修订) | 原卫生部令第79号 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150153', '生产前准备与物料管理', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150003', 3, 2, NULL),
  ('SK150154', '生产指令与批记录填写', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150153', 4, 2, NULL),
  ('SK150155', '物料称量与核对', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150153', 4, 2, NULL),
  ('SK150156', '生产前清场与确认', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150153', 4, 2, NULL),
  ('SK150157', '洁净区更衣与行为规范', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'MINED', 'SK150153', 4, 2, '[993000002]'),
  ('SK150158', '固体制剂生产操作', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150003', 3, 2, NULL),
  ('SK150159', '制粒干燥与整粒操作', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL),
  ('SK150160', '压片操作与片重控制', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL),
  ('SK150161', '胶囊填充操作', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL),
  ('SK150162', '包衣操作', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL),
  ('SK150163', '铝塑包装与缩包操作', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL),
  ('SK150164', '生产设备与现场管理', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150003', 3, 2, NULL),
  ('SK150165', '生产设备日常点检与维护', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150164', 4, 2, NULL),
  ('SK150166', '设备清洁与清洁验证执行', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150164', 4, 2, NULL),
  ('SK150167', '生产偏差发现与上报', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0","JC-110O8DF3E8"]', 'LLM_GEN', 'SK150164', 4, 2, NULL),
  ('SK150168', '中间产品取样与检测送检', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150164', 4, 2, NULL),
  ('SK150169', '车间温湿度与压差监控', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'MINED', 'SK150164', 4, 2, '[993000002]'),
  ('SK150170', '生产用水系统监控', '["纯化水监测"]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150164', 4, 2, NULL),
  ('SK150171', '车间安全与职业防护', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150164', 4, 2, NULL),
  ('EXP150172', '有固体制剂多工序轮岗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在固体制剂车间制粒压片包衣包装等至少三个工序独立顶岗"}', '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150153 生产前准备与物料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150154 生产指令与批记录填写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150155 物料称量与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150156 生产前清场与确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150158 固体制剂生产操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150159 制粒干燥与整粒操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150160 压片操作与片重控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150161 胶囊填充操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150162 包衣操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150163 铝塑包装与缩包操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150164 生产设备与现场管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150165 生产设备日常点检与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150166 设备清洁与清洁验证执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150167 生产偏差发现与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150168 中间产品取样与检测送检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150170 生产用水系统监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150171 车间安全与职业防护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150172 有固体制剂多工序轮岗经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 制剂工艺员（职位码: JC-1PLSMI7P46）| 2026-11-29 | 编码区间 SK150173~EXP150194 | 来源清单 [993000002] 药品生产质量管理规范(2010年修订) | 原卫生部令第79号 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150173', '生产工艺技术管理', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150003', 3, 2, NULL),
  ('SK150174', '工艺规程与岗位SOP编写', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),
  ('SK150175', '批生产记录审核', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),
  ('SK150176', '工艺参数监控与调优', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),
  ('SK150177', '试产与技术转移', '["技术转移"]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),
  ('SK150178', '物料平衡与收率管理', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),
  ('SK150179', '工艺纪律检查', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),
  ('SK150180', '车间物料定额管理', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),
  ('SK150181', '工艺验证与持续改进', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150003', 3, 2, NULL),
  ('SK150182', '工艺验证方案与报告', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'MINED', 'SK150181', 4, 2, '[993000002]'),
  ('SK150183', '清洁验证执行', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46","JC-110O8DF3E8"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('SK150184', '变更控制实施', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('SK150185', 'CAPA制定与跟踪', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46","JC-110O8DF3E8","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('SK150186', '稳定性放样与留样管理', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('SK150187', '精益生产与降本改进', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('SK150188', '生产设备URS与确认支持', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('SK150189', '中间控制标准制定', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('SK150190', '车间虫害与卫生管理', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('SK150191', '工艺风险评估工具应用', '["FMEA风险评估"]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('SK150192', '年度产品回顾', '["PQR年度回顾"]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('SK150193', '车间人员培训与考核', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),
  ('EXP150194', '有工艺验证与技术转移经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"牵头完成过至少一项产品工艺验证或跨基地技术转移"}', '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150173 生产工艺技术管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150174 工艺规程与岗位SOP编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150175 批生产记录审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150176 工艺参数监控与调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150177 试产与技术转移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150178 物料平衡与收率管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150179 工艺纪律检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150180 车间物料定额管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150181 工艺验证与持续改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150183 清洁验证执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150184 变更控制实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150185 CAPA制定与跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150186 稳定性放样与留样管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150187 精益生产与降本改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150188 生产设备URS与确认支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150189 中间控制标准制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150190 车间虫害与卫生管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150191 工艺风险评估工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150192 年度产品回顾 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150193 车间人员培训与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150194 有工艺验证与技术转移经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 现场QA工程师（职位码: JC-110O8DF3E8）| 2026-11-29 | 编码区间 SK150195~EXP150214 | 来源清单 [993000002] 药品生产质量管理规范(2010年修订) | 原卫生部令第79号 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 24条(新20+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150195', '生产现场质量监督', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150196', '生产巡检与关键工序监控', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'MINED', 'SK150195', 4, 2, '[993000002]'),
  ('SK150197', '洁净区环境监测监督', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),
  ('SK150198', '现场偏差初步处置', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),
  ('SK150199', '返工与重新加工审核', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),
  ('SK150200', '车间放行前检查', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),
  ('SK150201', '质量文件与记录审核', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150202', '批记录现场审核', '["批审核"]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),
  ('SK150203', 'SOP合规性检查', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),
  ('SK150204', '数据可靠性检查', '["数据完整性核查"]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),
  ('SK150205', '现场CAPA跟踪', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),
  ('SK150206', '自检与内部审计执行', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),
  ('SK150207', '审计接待与陪同检查', '["官方检查陪同"]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),
  ('SK150208', '灭菌工艺监督', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),
  ('SK150209', '人员卫生与行为监督', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),
  ('SK150210', '取样管理', '["QC取样监督"]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),
  ('SK150211', '标签与说明书核对监督', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),
  ('SK150212', '退货与投诉质量调查', '[]', 'SKILL', NULL, '["JC-110O8DF3E8","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),
  ('SK150213', '质量风险管理工具', '[]', 'SKILL', NULL, '["JC-110O8DF3E8","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),
  ('EXP150214', '有GMP检查应对与现场放行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程参与过至少一次药品GMP官方检查并负责现场 QA 环节"}', '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150195 生产现场质量监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150197 洁净区环境监测监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150198 现场偏差初步处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150199 返工与重新加工审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150200 车间放行前检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150201 质量文件与记录审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150202 批记录现场审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150203 SOP合规性检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150204 数据可靠性检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150205 现场CAPA跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150206 自检与内部审计执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150207 审计接待与陪同检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150208 灭菌工艺监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150209 人员卫生与行为监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150210 取样管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150211 标签与说明书核对监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150212 退货与投诉质量调查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150213 质量风险管理工具 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150214 有GMP检查应对与现场放行经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 QC经理（职位码: JC-15ED18B0NN）| 2026-11-29 | 编码区间 SK150215~EXP150236 | 来源清单 | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150215', 'QC实验室管理体系', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150216', 'QC实验室人员与排班管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL),
  ('SK150217', '检验设备与仪器校准管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL),
  ('SK150218', '检验试剂与对照品管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL),
  ('SK150219', 'OOS与OOT调查管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL),
  ('SK150220', 'QC数据可靠性管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL),
  ('SK150221', 'QC趋势分析与年度数据分析', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL),
  ('SK150222', '检验放行与供应商质量', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150223', '原辅料与包材放行检验', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150224', '成品放行审核', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150225', '稳定性试验管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150226', '供应商质量审计', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150227', '检验方法转移与确认', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150228', '方法验证与确认审核', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150229', '微生物限度与内毒素检验', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150230', '水系统与压缩空气监测管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150231', '实验室安全与危化品管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150232', '留样与废弃物管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150233', '检验周期与成本控制', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150234', '药监抽检应对', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150235', 'QC外包与委托检验管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('EXP150236', '有QC团队建设与官方检查应对经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理过十人以上QC团队并完整应对过一次省局以上级别检查"}', '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150215 QC实验室管理体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150216 QC实验室人员与排班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150217 检验设备与仪器校准管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150218 检验试剂与对照品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150219 OOS与OOT调查管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150220 QC数据可靠性管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150221 QC趋势分析与年度数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150222 检验放行与供应商质量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150223 原辅料与包材放行检验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150224 成品放行审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150225 稳定性试验管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150226 供应商质量审计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150227 检验方法转移与确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150228 方法验证与确认审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150229 微生物限度与内毒素检验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150230 水系统与压缩空气监测管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150231 实验室安全与危化品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150232 留样与废弃物管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150233 检验周期与成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150234 药监抽检应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150235 QC外包与委托检验管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150236 有QC团队建设与官方检查应对经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 质量管理岗(QA)（职位码: JC-112SLBKQ2C）| 2026-11-29 | 编码区间 SK150237~EXP150256 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html [993000002] 药品生产质量管理规范(2010年修订) | 原卫生部令第79号 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 26条(新20+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150237', '质量体系文件管理', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150238', '质量手册与体系文件编写', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150237', 4, 2, NULL),
  ('SK150239', '文件与记录控制', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150237', 4, 2, NULL),
  ('SK150240', '变更控制管理', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150237', 4, 2, NULL),
  ('SK150241', 'CAPA体系运行', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150237', 4, 2, NULL),
  ('SK150242', '质量风险评估与管理评审', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150237', 4, 2, NULL),
  ('SK150243', '认证检查与质量运营', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150244', 'GMP认证与官方检查组织', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'MINED', 'SK150243', 4, 2, '[993000001,993000002]'),
  ('SK150245', '客户审计接待', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150246', 'GMP培训计划与实施', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150247', '产品年度质量回顾', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150248', '质量协议与委托生产管理', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150249', '物料与产品放行管理', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150250', '投诉与召回管理', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150251', '质量目标与KPI监控', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150252', '上市后风险管理计划', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150253', '数据完整性体系文件', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150237', 4, 2, NULL),
  ('SK150254', '洁净环境系统确认管理', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150255', '质量成本与不良成本分析', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('EXP150256', '有质量体系搭建或认证通过经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过一次GMP认证或质量体系从零搭建并通过检查"}', '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150237 质量体系文件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150238 质量手册与体系文件编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150239 文件与记录控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150240 变更控制管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150241 CAPA体系运行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150242 质量风险评估与管理评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150243 认证检查与质量运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150245 客户审计接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150246 GMP培训计划与实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150247 产品年度质量回顾 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150248 质量协议与委托生产管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150249 物料与产品放行管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150250 投诉与召回管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150251 质量目标与KPI监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150252 上市后风险管理计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150253 数据完整性体系文件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150254 洁净环境系统确认管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150255 质量成本与不良成本分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150256 有质量体系搭建或认证通过经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 注册经理（职位码: JC-1636JCWHY8）| 2026-11-29 | 编码区间 SK150257~EXP150278 | 来源清单 [993000003] 药品注册管理办法(国家市场监督管理总局令第27号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html [993000005] 药物警戒质量管理规范 | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150257', '药品注册策略管理', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150258', '注册策略与路径制定', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'MINED', 'SK150257', 4, 2, '[993000003]'),
  ('SK150259', '注册项目计划与里程碑管理', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL),
  ('SK150260', 'CDE沟通交流会组织', '["与药审中心沟通"]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL),
  ('SK150261', '补充申请与再注册管理', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL),
  ('SK150262', '临床试验申请支持', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL),
  ('SK150263', '仿制药一致性评价统筹', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL),
  ('SK150264', '注册团队与合规协同', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150265', '注册资料质量审核', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),
  ('SK150266', 'eCTD资料管理', '["eCTD递交"]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),
  ('SK150267', '注册变更影响评估', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),
  ('SK150268', '跨部门注册协调', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),
  ('SK150269', '国内外注册法规对比应用', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),
  ('SK150270', '注册成本与外包管理', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),
  ('SK150271', '注册培训与知识分享机制', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),
  ('SK150272', '上市许可持有人制度应用', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'MINED', 'SK150005', 3, 2, '[993000001]'),
  ('SK150273', '附条件审批与优先审评应用', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150274', '注册分类与申报路径判断', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150275', '专利与数据保护期管理', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150276', '药物警戒与注册协同', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'MINED', 'SK150005', 3, 2, '[993000005]'),
  ('SK150277', '药品注册年度计划与预算', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('EXP150278', '有主导药品获批上市经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"作为注册负责人主导过至少一个药品品种获批上市"}', '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150257 药品注册策略管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150259 注册项目计划与里程碑管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150260 CDE沟通交流会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150261 补充申请与再注册管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150262 临床试验申请支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150263 仿制药一致性评价统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150264 注册团队与合规协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150265 注册资料质量审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150266 eCTD资料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150267 注册变更影响评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150268 跨部门注册协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150269 国内外注册法规对比应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150270 注册成本与外包管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150271 注册培训与知识分享机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150273 附条件审批与优先审评应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150274 注册分类与申报路径判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150275 专利与数据保护期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150277 药品注册年度计划与预算 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150278 有主导药品获批上市经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药品注册专员（职位码: JC-1V0YQC7CPJ）| 2026-11-29 | 编码区间 SK150279~EXP150300 | 来源清单 [993000003] 药品注册管理办法(国家市场监督管理总局令第27号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150279', '注册资料撰写与整理', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150280', 'CTD格式资料撰写', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),
  ('SK150281', '药学研究资料整理', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),
  ('SK150282', '申报资料核对与递交', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),
  ('SK150283', '药监局受理与发补跟进', '["发补资料回复"]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),
  ('SK150284', '注册核查与抽样配合', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),
  ('SK150285', '注册信息与证书管理', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150286', '药品批准文件与证书管理', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),
  ('SK150287', '注册数据库与信息检索', '["药监局数据查询"]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),
  ('SK150288', '说明书与标签备案', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),
  ('SK150289', '注册时限与费用管理', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),
  ('SK150290', '跨部门资料收集协调', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),
  ('SK150291', '仿制药一致性评价资料支持', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),
  ('SK150292', '进口药品注册资料准备', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),
  ('SK150293', '注册样品管理与送检', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),
  ('SK150294', '药物临床试验备案与登记', '["药物试验登记平台"]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),
  ('SK150295', '上市后变更备案执行', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ","JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),
  ('SK150296', '注册沟通会议纪要与跟进', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),
  ('SK150297', '注册电子递交系统操作', '["CDE申请人之窗"]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),
  ('SK150298', '注册法规动态跟踪', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ","JC-11EFD2Y5K6"]', 'MINED', 'SK150285', 4, 2, '[993000003]'),
  ('SK150299', '药品通用名核定申请', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),
  ('EXP150300', '有完整品种申报递交经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成过至少一个品种从资料撰写到受理递交全过程"}', '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150279 注册资料撰写与整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150280 CTD格式资料撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150281 药学研究资料整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150282 申报资料核对与递交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150283 药监局受理与发补跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150284 注册核查与抽样配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150285 注册信息与证书管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150286 药品批准文件与证书管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150287 注册数据库与信息检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150288 说明书与标签备案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150289 注册时限与费用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150290 跨部门资料收集协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150291 仿制药一致性评价资料支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150292 进口药品注册资料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150293 注册样品管理与送检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150294 药物临床试验备案与登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150295 上市后变更备案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150296 注册沟通会议纪要与跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150297 注册电子递交系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150299 药品通用名核定申请 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150300 有完整品种申报递交经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 法规与注册总监/高级总监（职位码: JC-13G346J7PN）| 2026-11-29 | 编码区间 SK150301~EXP150321 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html | 覆盖: 21条(新21+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150301', '研发注册战略规划', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150302', '产品管线注册战略规划', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),
  ('SK150303', '注册法规趋势研判', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),
  ('SK150304', '国际多中心注册策略', '["国际注册策略"]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),
  ('SK150305', '重大审批事项决策', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),
  ('SK150306', '注册团队与预算管理', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),
  ('SK150307', '外部法规顾问与CRO治理', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),
  ('SK150308', '灯塔品种与首仿策略', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),
  ('SK150309', '全球供应链注册布局', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),
  ('SK150310', '合规与监管事务治理', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150311', '药品全生命周期合规体系', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'MINED', 'SK150310', 4, 2, '[993000001]'),
  ('SK150312', '注册风险评估与应对', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),
  ('SK150313', '政府事务与监管沟通', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),
  ('SK150314', '并购与引进项目的注册尽调', '["BD注册尽调"]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),
  ('SK150315', '上市后监管应对决策', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),
  ('SK150316', '数据保护与市场独占策略', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),
  ('SK150317', '知识产权与注册联动策略', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),
  ('SK150318', '集团多基地注册合规统筹', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),
  ('SK150319', '注册申报效率指标管理', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),
  ('SK150320', '行业协会与政策参与', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),
  ('EXP150321', '有多次成功获批与团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带领注册团队五年以上并累计主导三个以上品种获批"}', '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150301 研发注册战略规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150302 产品管线注册战略规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150303 注册法规趋势研判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150304 国际多中心注册策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150305 重大审批事项决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150306 注册团队与预算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150307 外部法规顾问与CRO治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150308 灯塔品种与首仿策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150309 全球供应链注册布局 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150310 合规与监管事务治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150312 注册风险评估与应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150313 政府事务与监管沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150314 并购与引进项目的注册尽调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150315 上市后监管应对决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150316 数据保护与市场独占策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150317 知识产权与注册联动策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150318 集团多基地注册合规统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150319 注册申报效率指标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150320 行业协会与政策参与 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150321 有多次成功获批与团队管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 国内注册专员（职位码: JC-11EFD2Y5K6）| 2026-11-29 | 编码区间 SK150322~EXP150341 | 来源清单 [993000003] 药品注册管理办法(国家市场监督管理总局令第27号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150322', '境内注册申报执行', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150323', '补充申请资料准备', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150322', 4, 2, NULL),
  ('SK150324', '再注册申报执行', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150322', 4, 2, NULL),
  ('SK150325', '省级药监事项办理', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150322', 4, 2, NULL),
  ('SK150326', '药品目录与标准变更申报', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150322', 4, 2, NULL),
  ('SK150327', '申报形式审查与补正', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150322', 4, 2, NULL),
  ('SK150328', '注册事务支持', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150329', '注册档案管理', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150330', '药品说明书变更执行', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150331', '中检院标准复核跟进', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150332', '注册相关检验委托', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150333', '医疗机构制剂申报支持', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150334', '药品年度报告撰写', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150335', '注册电子证照与应用', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150336', '地标升国标跟进', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150337', '上市目录集收录申请', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150338', '委托加工与异地生产注册事项', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150339', '注册答疑与法规咨询响应', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150340', '省级监管平台信息维护', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('EXP150341', '有省内事项与国家局申报并行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"同时管理过省级事项与国家局补充申请并按时限完成"}', '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150322', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150322 境内注册申报执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150323 补充申请资料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150324 再注册申报执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150325 省级药监事项办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150326 药品目录与标准变更申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150327 申报形式审查与补正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150328 注册事务支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150329 注册档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150330 药品说明书变更执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150331 中检院标准复核跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150332 注册相关检验委托 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150333 医疗机构制剂申报支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150334 药品年度报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150335 注册电子证照与应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150336 地标升国标跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150337 上市目录集收录申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150338 委托加工与异地生产注册事项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150339 注册答疑与法规咨询响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150340 省级监管平台信息维护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150341 有省内事项与国家局申报并行经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 医药招商主管（职位码: JC-13C3O4YH1B）| 2026-11-29 | 编码区间 SK150342~EXP150362 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html | 覆盖: 21条(新21+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150342', '药品招商与渠道拓展', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150006', 3, 2, NULL),
  ('SK150343', '代理商开发与筛选', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL),
  ('SK150344', '招商政策与价格体系设计', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL),
  ('SK150345', '区域市场招商规划', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL),
  ('SK150346', '代理协议谈判与签订', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL),
  ('SK150347', '招商会展与投标组织', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL),
  ('SK150348', '电商与新兴渠道招商', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL),
  ('SK150349', '代理管理与商务支持', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150006', 3, 2, NULL),
  ('SK150350', '代理商培训与考核', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150351', '串货与价格管控', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150352', '商业回款与信用管理', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150353', '集采与挂网政策应对', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150354', '品种资料与合规宣传支持', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'MINED', 'SK150349', 4, 2, '[993000001]'),
  ('SK150355', '客户关系维护与客情管理', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150356', '首营企业与品种资料审核', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150357', '学术会议协办支持', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150358', '退货与效期产品处理', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150359', '团队目标分解与激励', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150360', '竞品与渠道情报收集', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150361', '招商数据分析与目标管理', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150006', 3, 2, NULL),
  ('EXP150362', '有区域招商网络搭建经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"从零搭建过覆盖至少五个省区的代理商网络并稳定运营一年以上"}', '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150342 药品招商与渠道拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150343 代理商开发与筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150344 招商政策与价格体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150345 区域市场招商规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150346 代理协议谈判与签订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150347 招商会展与投标组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150348 电商与新兴渠道招商 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150349 代理管理与商务支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150350 代理商培训与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150351 串货与价格管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150352 商业回款与信用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150353 集采与挂网政策应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150355 客户关系维护与客情管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150356 首营企业与品种资料审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150357 学术会议协办支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150358 退货与效期产品处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150359 团队目标分解与激励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150360 竞品与渠道情报收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150361 招商数据分析与目标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150362 有区域招商网络搭建经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+制药医疗JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-097 制药·医疗 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480009~EXP480018 | 来源清单 [998300001] | 覆盖: 药物研发/生产与工艺/药品质量/注册与法规/商业化 5 域新增 10 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP150256/EXP150321/EXP150362 无行业限定通用词已列违规清单；L1 缺药品注册申报上位码（残差报告）
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480009', '有创新药靶点调研与立项评估经验', '["创新药立项评估经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成2个以上靶点调研与立项评估报告并获立项通过"}', '["JC-15O2QOM8YV","JC-14STQEBTPI"]', 'MINED', 'SK150002', 3, 2, '[998300001]'),
  ('EXP480010', '有原料药中试放大与工艺验证经验', '["原料药放大经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上品种从小试到中试放大并完成工艺验证"}', '["JC-13QVZ0217L","JC-12IK8ANZTF"]', 'MINED', 'SK150003', 3, 2, '[998300001]'),
  ('EXP480011', '有制剂稳定性研究与留样管理经验', '["制剂稳定性研究经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成1个以上品种稳定性方案设计与趋势分析"}', '["JC-12IK8ANZTF","JC-110O8DF3E8"]', 'MINED', 'SK150004', 3, 2, '[998300001]'),
  ('EXP480012', '有药品GMP自检与缺陷整改经验', '["GMP自检整改经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"组织1轮以上GMP自检并闭环整改官方检查缺陷项"}', '["JC-112SLBKQ2C","JC-15ED18B0NN"]', 'MINED', 'SK150004', 3, 2, '[998300001]'),
  ('EXP480013', '有CTD资料撰写与eCTD递交经验', '["注册资料撰写递交经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立撰写并递交1套以上CTD注册申报资料"}', '["JC-11EFD2Y5K6","JC-1636JCWHY8"]', 'MINED', 'SK150005', 3, 2, '[998300001]'),
  ('EXP480014', '有药品变更备案与再注册经验', '["药品再注册经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成3个以上品种变更备案或再注册并获批"}', '["JC-1V0YQC7CPJ","JC-13G346J7PN"]', 'MINED', 'SK150005', 3, 2, '[998300001]'),
  ('EXP480015', '有医药代理商网络开发与管理经验', '["代理商网络管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"开发并维护10家以上医药代理商且年度回款达标"}', '["JC-13C3O4YH1B"]', 'MINED', 'SK150006', 3, 2, '[998300001]'),
  ('EXP480016', '有仿制药一致性评价项目经验', '["一致性评价经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与1个以上品种一致性评价并通过BE试验或豁免"}', '["JC-11KIU9IUGL","JC-15O2QOM8YV"]', 'MINED', 'SK150002', 3, 2, '[998300001]'),
  ('EXP480017', '有中药提取与质量控制经验', '["中药提取质控经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责1条以上中药提取产线工艺与质量控制满1年"}', '["JC-1RT1LNPL1K"]', 'MINED', 'SK150003', 3, 2, '[998300001]'),
  ('EXP480018', '有多肽固相合成工艺优化经验', '["多肽合成工艺优化经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成3条以上多肽序列合成工艺优化并放大交付"}', '["JC-14JK2NEAKH"]', 'MINED', 'SK150002', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480009 有创新药靶点调研与立项评估经验 待人工复核
-- [REVIEW] EXP480010 有原料药中试放大与工艺验证经验 待人工复核
-- [REVIEW] EXP480011 有制剂稳定性研究与留样管理经验 待人工复核
-- [REVIEW] EXP480012 有药品GMP自检与缺陷整改经验 待人工复核
-- [REVIEW] EXP480013 有CTD资料撰写与eCTD递交经验 待人工复核
-- [REVIEW] EXP480014 有药品变更备案与再注册经验 待人工复核
-- [REVIEW] EXP480015 有医药代理商网络开发与管理经验 待人工复核
-- [REVIEW] EXP480016 有仿制药一致性评价项目经验 待人工复核
-- [REVIEW] EXP480017 有中药提取与质量控制经验 待人工复核
-- [REVIEW] EXP480018 有多肽固相合成工艺优化经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-097 制药·医疗 技能树 | 2026-11-29 | N7 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+

-- =============================================================

-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK150001~SK150006 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK150002', '药物研发技能域', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV","JC-13QVZ0217L","JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150001', 2, 2, NULL),
  ('SK150003', '生产与工艺技能域', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0","JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150001', 2, 2, NULL),


  ('SK150005', '注册与法规技能域', '[]', 'SKILL', NULL, '["JC-1636JCWHY8","JC-1V0YQC7CPJ","JC-13G346J7PN"]', 'LLM_GEN', 'SK150001', 2, 2, NULL),
  ('SK150006', '商业化技能域', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150001', 2, 2, NULL);


-- [REVIEW] SK150001 制药·医疗行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150002 药物研发技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150003 生产与工艺技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150004 药品质量技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150005 注册与法规技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150006 商业化技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药物研发研究员（职位码: JC-15O2QOM8YV）| 2026-11-29 | 编码区间 SK150007~EXP150026 | 来源清单 [993000003] 药品注册管理办法(国家市场监督管理总局令第27号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK150007', '药物发现与立项评估', '["新药立项"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('SK150008', '靶点研究与验证', '["靶点筛选"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150007', 4, 2, NULL),

  ('SK150009', '计算机辅助药物设计', '["CADD"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150007', 4, 2, NULL),


  ('SK150011', '构效关系分析', '["SAR分析"]', 'SKILL', NULL, '["JC-15O2QOM8YV","JC-14STQEBTPI"]', 'LLM_GEN', 'SK150007', 4, 2, NULL),
  ('SK150012', '虚拟筛选与分子对接', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150007', 4, 2, NULL),


  ('SK150014', '临床前药理与药效评价', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150015', '体外药效筛选', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150014', 4, 2, NULL),


  ('SK150017', '药代动力学研究', '["ADME研究"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150014', 4, 2, NULL),
  ('SK150018', '安全药理与毒理初步评价', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150014', 4, 2, NULL),


  ('SK150020', '实验记录规范与数据完整性', '["GLP数据记录"]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150014', 4, 2, NULL),
  ('SK150021', '研发项目管理与申报支持', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),


  ('SK150023', 'IND申报资料撰写支持', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'MINED', 'SK150021', 4, 2, '[993000003]'),
  ('SK150024', 'CRO与供应商协同管理', '[]', 'SKILL', NULL, '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150021', 4, 2, NULL),


  ('EXP150026', '有创新药临床前开发全流程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担过至少一个创新药项目从靶点确认到IND申报的完整临床前开发"}', '["JC-15O2QOM8YV"]', 'LLM_GEN', 'SK150021', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK150008 靶点研究与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150009 计算机辅助药物设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150011 构效关系分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150012 虚拟筛选与分子对接 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150014 临床前药理与药效评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150015 体外药效筛选 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150017 药代动力学研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150018 安全药理与毒理初步评价 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150019 细胞与分子生物学实验技术 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150020 实验记录规范与数据完整性 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150021 研发项目管理与申报支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150022 研发项目计划与进度管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150024 CRO与供应商协同管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150025 药物研发文献与数据库应用 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP150026 有创新药临床前开发全流程经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药物合成研究员（职位码: JC-13QVZ0217L）| 2026-11-29 | 编码区间 SK150027~EXP150048 | 来源清单 | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK150027', '有机合成路线设计', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('SK150028', '路线设计与逆合成分析', '["逆合成分析"]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150027', 4, 2, NULL),

  ('SK150029', '关键中间体合成', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150027', 4, 2, NULL),

  ('SK150030', '手性合成与手性拆分', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150027', 4, 2, NULL),

  ('SK150031', '反应机理分析与优化', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150027', 4, 2, NULL),

  ('SK150032', '工艺放大与中试', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('SK150033', '小试工艺开发', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150032', 4, 2, NULL),

  ('SK150034', '中试放大与工艺验证', '["放大工艺"]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150032', 4, 2, NULL),

  ('SK150035', '重结晶与纯化工艺', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150032', 4, 2, NULL),

  ('SK150036', '溶剂回收与三废控制', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150032', 4, 2, NULL),

  ('SK150037', '合成质量与安全', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('SK150038', '基因毒性杂质控制', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),

  ('SK150039', '危险化学反应安全评估', '["反应安全风险"]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),


  ('SK150041', '氢化与高压反应操作', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150042', '合成工艺规程与SOP编写', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),


  ('SK150044', '合成工艺成本优化', '[]', 'SKILL', NULL, '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('SK150045', '结构确证技术', '["NMR确证"]', 'SKILL', NULL, '["JC-13QVZ0217L","JC-14STQEBTPI"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),


  ('SK150047', '小试工艺交接', '[]', 'SKILL', NULL, '["JC-13QVZ0217L","JC-14STQEBTPI"]', 'LLM_GEN', 'SK150037', 4, 2, NULL),
  ('EXP150048', '有原料药工艺开发到放大经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过至少一条原料药合成路线的小试到中试放大并支撑工艺验证"}', '["JC-13QVZ0217L"]', 'LLM_GEN', 'SK150037', 4, 2, NULL);


-- [REVIEW] SK150027 有机合成路线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150028 路线设计与逆合成分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150030 手性合成与手性拆分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150031 反应机理分析与优化 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150033 小试工艺开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150034 中试放大与工艺验证 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150036 溶剂回收与三废控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150037 合成质量与安全 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150039 危险化学反应安全评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150040 无水无氧反应操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150042 合成工艺规程与SOP编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150043 原料药晶型与粒度控制 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150045 结构确证技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150046 原料药杂质谱分析 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP150048 有原料药工艺开发到放大经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药物分析高级研究员（职位码: JC-11KIU9IUGL）| 2026-11-29 | 编码区间 SK150049~EXP150068 | 来源清单 [993000004] 中华人民共和国药典(2020年版) | 国家药典委员会 | https://www.nmpa.gov.cn/chp/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK150049', '分析方法开发与验证', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('SK150050', 'HPLC分析方法开发', '["液相方法开发"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),

  ('SK150051', 'GC与GC-MS分析', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),

  ('SK150052', 'LC-MS结构确证', '["质谱结构确证"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),

  ('SK150053', '分析方法学验证', '["方法验证"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),

  ('SK150054', '溶出度测定与曲线研究', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),

  ('SK150055', '光谱分析技术', '["红外紫外光谱"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),

  ('SK150056', '滴定与理化分析', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150049', 4, 2, NULL),

  ('SK150057', '质量标准研究', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('SK150058', '药典标准应用', '["中国药典标准"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'MINED', 'SK150057', 4, 2, '[993000004]'),

  ('SK150059', '原料药与制剂质量标准制定', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150057', 4, 2, NULL),

  ('SK150060', '标准品与对照品管理', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150057', 4, 2, NULL),

  ('SK150061', 'OOS调查与偏差分析', '["检验偏差调查"]', 'SKILL', NULL, '["JC-11KIU9IUGL","JC-15ED18B0NN"]', 'LLM_GEN', 'SK150057', 4, 2, NULL),

  ('SK150062', '稳定性与数据完整性', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('SK150063', '影响因素与加速试验', '["稳定性试验设计"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150062', 4, 2, NULL),

  ('SK150064', '长期稳定性监测', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150062', 4, 2, NULL),

  ('SK150065', '实验数据完整性管理', '["ALCOA数据原则"]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150062', 4, 2, NULL),

  ('SK150066', '分析报告与CTD资料撰写', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150062', 4, 2, NULL),

  ('SK150067', '清洁验证分析方法支持', '[]', 'SKILL', NULL, '["JC-11KIU9IUGL","JC-110O8DF3E8"]', 'LLM_GEN', 'SK150062', 4, 2, NULL),

  ('EXP150068', '有分析方法开发到质量标准建立经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过至少两个品种的分析方法开发与质量标准建立并获受理"}', '["JC-11KIU9IUGL"]', 'LLM_GEN', 'SK150062', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK150049 分析方法开发与验证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150050 HPLC分析方法开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150051 GC与GC-MS分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150053 分析方法学验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150054 溶出度测定与曲线研究 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150056 滴定与理化分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150057 质量标准研究 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150060 标准品与对照品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150061 OOS调查与偏差分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150063 影响因素与加速试验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150064 长期稳定性监测 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150066 分析报告与CTD资料撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150067 清洁验证分析方法支持 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药物化学专员（职位码: JC-14STQEBTPI）| 2026-11-29 | 编码区间 SK150069~EXP150087 | 来源清单 | 覆盖: 23条(新19+复用4) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK150070', '化合物结构设计', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),
  ('SK150071', '分子砌块采购与管理', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),


  ('SK150073', '化合物纯化与结构确证', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),
  ('SK150074', '化合物活性数据跟踪', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),


  ('SK150076', '高通量合成与纯化', '["平行合成"]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150069', 4, 2, NULL),
  ('SK150077', '化合物库与分析', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('SK150078', '化合物库构建与管理', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),

  ('SK150079', '注册化合物编号与信息管理', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),

  ('SK150080', '专利化合物规避设计', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),

  ('SK150081', '药物化学实验安全操作', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),

  ('SK150082', '化合物理化性质预测', '["logP溶解度预测"]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),

  ('SK150083', '靶点结合机制分析', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),

  ('SK150084', '合成副产物分离与鉴定', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),

  ('SK150085', '合成收率与成本核算', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),

  ('SK150086', '化学试剂与耗材管理', '[]', 'SKILL', NULL, '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL),

  ('EXP150087', '有快速合成迭代交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度完成不少于50个目标分子的合成交付并支撑活性筛选"}', '["JC-14STQEBTPI"]', 'LLM_GEN', 'SK150077', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK150069 药物分子设计与合成 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150070 化合物结构设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150071 分子砌块采购与管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150072 常规有机合成操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150073 化合物纯化与结构确证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150074 化合物活性数据跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150075 组合化学合成 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150076 高通量合成与纯化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150077 化合物库与分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150078 化合物库构建与管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150079 注册化合物编号与信息管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150080 专利化合物规避设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150081 药物化学实验安全操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150082 化合物理化性质预测 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150084 合成副产物分离与鉴定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150085 合成收率与成本核算 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP150087 有快速合成迭代交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 多肽药物工程师（职位码: JC-14JK2NEAKH）| 2026-11-29 | 编码区间 SK150088~EXP150108 | 来源清单 | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK150088', '多肽合成与工艺', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150089', '固相多肽合成', '["SPPS"]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),


  ('SK150091', '非天然氨基酸引入', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),
  ('SK150092', '多肽修饰与偶联', '["PEG修饰"]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),


  ('SK150094', '多肽合成路线优化', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),
  ('SK150095', '多肽药物开发项目协同', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150088', 4, 2, NULL),


  ('SK150097', '多肽反相制备纯化', '["RP-HPLC制备"]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150098', '多肽纯度与含量分析', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),


  ('SK150100', '多肽冻干工艺', '["冻干制剂"]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150101', '离子交换与凝胶纯化', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),


  ('SK150103', '多肽稳定性研究', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),
  ('SK150104', '分离纯化设备操作', '["制备液相设备"]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL),


  ('SK150106', '多肽合成试剂与成本管理', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('SK150107', '多肽药物中试交接与批记录', '[]', 'SKILL', NULL, '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('EXP150108', '有多肽合成到冻干完整交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成过至少一个多肽品种从合成纯化到冻干成品的完整交付"}', '["JC-14JK2NEAKH"]', 'LLM_GEN', 'SK150096', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK150088 多肽合成与工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150089 固相多肽合成 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150090 多肽裂解与侧链脱保护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150091 非天然氨基酸引入 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150092 多肽修饰与偶联 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150093 多肽中试放大 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150094 多肽合成路线优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150095 多肽药物开发项目协同 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150096 多肽纯化与质控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150097 多肽反相制备纯化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150098 多肽纯度与含量分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150099 多肽有关物质研究 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150100 多肽冻干工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150101 离子交换与凝胶纯化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150102 多肽结构确证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150103 多肽稳定性研究 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150104 分离纯化设备操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150105 多肽原料与保护氨基酸管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150106 多肽合成试剂与成本管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150107 多肽药物中试交接与批记录 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP150108 有多肽合成到冻干完整交付经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 制剂技术工程师（职位码: JC-12IK8ANZTF）| 2026-11-29 | 编码区间 SK150109~EXP150130 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK150110', '口服固体制剂处方开发', '["片剂胶囊处方"]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150109', 4, 2, NULL),
  ('SK150111', '缓控释制剂设计', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150109', 4, 2, NULL),


  ('SK150113', '制剂辅料相容性研究', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150109', 4, 2, NULL),
  ('SK150114', '靶向制剂设计', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150109', 4, 2, NULL),


  ('SK150116', '制剂工艺与放大', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150117', '湿法制粒与压片工艺', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),


  ('SK150119', '制剂中试放大与工艺验证', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),
  ('SK150120', '溶出曲线相似性评价', '["f2相似性评价"]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),


  ('SK150122', '无菌制剂灌装工艺', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF","JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),
  ('SK150123', '溶出仪与制剂设备操作', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150116', 4, 2, NULL),


  ('SK150125', '包装材料相容性研究', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150126', '制剂设备选型与URS', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),


  ('SK150128', '制剂专利与规避设计', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150129', '制剂技术交接文件编写', '[]', 'SKILL', NULL, '["JC-12IK8ANZTF"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK150109 制剂处方与剂型开发 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150111 缓控释制剂设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150112 难溶性药物增溶技术 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150113 制剂辅料相容性研究 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150114 靶向制剂设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150115 半固体与液体制剂开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150116 制剂工艺与放大 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150117 湿法制粒与压片工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150118 包衣工艺开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150119 制剂中试放大与工艺验证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150120 溶出曲线相似性评价 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150121 注射剂与冻干工艺开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150122 无菌制剂灌装工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150123 溶出仪与制剂设备操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150124 制剂稳定性考察 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150125 包装材料相容性研究 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150126 制剂设备选型与URS | LLM_GEN 待人工补充来源

-- [REVIEW] SK150127 原辅料供应商评价 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150128 制剂专利与规避设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150129 制剂技术交接文件编写 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP150130 有制剂处方到中试放大经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 中药研究员（职位码: JC-1RT1LNPL1K）| 2026-11-29 | 编码区间 SK150131~EXP150152 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK150131', '中药资源与提取工艺', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),

  ('SK150132', '中药材鉴定与基原确认', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),

  ('SK150133', '中药炮制工艺研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),

  ('SK150134', '中药提取与浓缩工艺', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),


  ('SK150136', '挥发油与有效成分分离', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),
  ('SK150137', '提取设备与中试放大', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150131', 4, 2, NULL),


  ('SK150139', '中药指纹图谱研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150140', '中药重金属与农残控制', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),


  ('SK150142', '药食同源产品开发', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150143', '中药稳定性研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),


  ('SK150145', '中药检验与水分灰分测定', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),
  ('SK150146', '中药饮片与提取物标准研究', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL),


  ('SK150148', '中药网络药理学分析', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('SK150149', '中药专利与文献分析', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),


  ('SK150151', '中药新药申报资料支持', '[]', 'SKILL', NULL, '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150002', 3, 2, NULL),
  ('EXP150152', '有中药新药或院内制剂研究经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与过至少一个中药新药或医疗机构制剂的完整研究开发"}', '["JC-1RT1LNPL1K"]', 'LLM_GEN', 'SK150138', 4, 2, NULL);


-- [REVIEW] SK150131 中药资源与提取工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150132 中药材鉴定与基原确认 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150134 中药提取与浓缩工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150135 中药复方配伍研究 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150137 提取设备与中试放大 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150138 中药质量标准研究 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150140 中药重金属与农残控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150141 中药质量标准制定 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150143 中药稳定性研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150144 中药配方颗粒研究 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150145 中药检验与水分灰分测定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150146 中药饮片与提取物标准研究 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150147 中药药效学评价 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150148 中药网络药理学分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150149 中药专利与文献分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150150 中药材追溯与供应商审计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150151 中药新药申报资料支持 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP150152 有中药新药或院内制剂研究经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药品生产技术员（职位码: JC-O2YQO0PG0）| 2026-11-29 | 编码区间 SK150153~EXP150172 | 来源清单 [993000002] 药品生产质量管理规范(2010年修订) | 原卫生部令第79号 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK150153', '生产前准备与物料管理', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150003', 3, 2, NULL),

  ('SK150154', '生产指令与批记录填写', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150153', 4, 2, NULL),

  ('SK150155', '物料称量与核对', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150153', 4, 2, NULL),

  ('SK150156', '生产前清场与确认', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150153', 4, 2, NULL),

  ('SK150157', '洁净区更衣与行为规范', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'MINED', 'SK150153', 4, 2, '[993000002]'),

  ('SK150158', '固体制剂生产操作', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150003', 3, 2, NULL),

  ('SK150159', '制粒干燥与整粒操作', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL),

  ('SK150160', '压片操作与片重控制', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL),

  ('SK150161', '胶囊填充操作', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL),

  ('SK150162', '包衣操作', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL),

  ('SK150163', '铝塑包装与缩包操作', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL),

  ('SK150164', '生产设备与现场管理', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150003', 3, 2, NULL),

  ('SK150165', '生产设备日常点检与维护', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150164', 4, 2, NULL),

  ('SK150166', '设备清洁与清洁验证执行', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150164', 4, 2, NULL),

  ('SK150167', '生产偏差发现与上报', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0","JC-110O8DF3E8"]', 'LLM_GEN', 'SK150164', 4, 2, NULL),


  ('SK150169', '车间温湿度与压差监控', '[]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'MINED', 'SK150164', 4, 2, '[993000002]'),
  ('SK150170', '生产用水系统监控', '["纯化水监测"]', 'SKILL', NULL, '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150164', 4, 2, NULL),


  ('EXP150172', '有固体制剂多工序轮岗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在固体制剂车间制粒压片包衣包装等至少三个工序独立顶岗"}', '["JC-O2YQO0PG0"]', 'LLM_GEN', 'SK150158', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK150154 生产指令与批记录填写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150155 物料称量与核对 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150158 固体制剂生产操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150159 制粒干燥与整粒操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150161 胶囊填充操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150162 包衣操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150164 生产设备与现场管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150165 生产设备日常点检与维护 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150167 生产偏差发现与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150168 中间产品取样与检测送检 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150171 车间安全与职业防护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150172 有固体制剂多工序轮岗经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK150173', '生产工艺技术管理', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150003', 3, 2, NULL),


  ('SK150175', '批生产记录审核', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),
  ('SK150176', '工艺参数监控与调优', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),

  ('SK150177', '试产与技术转移', '["技术转移"]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),

  ('SK150178', '物料平衡与收率管理', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),

  ('SK150179', '工艺纪律检查', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),

  ('SK150180', '车间物料定额管理', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150173', 4, 2, NULL),

  ('SK150181', '工艺验证与持续改进', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150003', 3, 2, NULL),

  ('SK150182', '工艺验证方案与报告', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'MINED', 'SK150181', 4, 2, '[993000002]'),

  ('SK150183', '清洁验证执行', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46","JC-110O8DF3E8"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('SK150184', '变更控制实施', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('SK150185', 'CAPA制定与跟踪', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46","JC-110O8DF3E8","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('SK150186', '稳定性放样与留样管理', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('SK150187', '精益生产与降本改进', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('SK150188', '生产设备URS与确认支持', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('SK150189', '中间控制标准制定', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('SK150190', '车间虫害与卫生管理', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('SK150191', '工艺风险评估工具应用', '["FMEA风险评估"]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('SK150192', '年度产品回顾', '["PQR年度回顾"]', 'SKILL', NULL, '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('SK150193', '车间人员培训与考核', '[]', 'SKILL', NULL, '["JC-1PLSMI7P46","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150181', 4, 2, NULL),

  ('EXP150194', '有工艺验证与技术转移经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"牵头完成过至少一项产品工艺验证或跨基地技术转移"}', '["JC-1PLSMI7P46"]', 'LLM_GEN', 'SK150181', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK150173 生产工艺技术管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150174 工艺规程与岗位SOP编写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150175 批生产记录审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150176 工艺参数监控与调优 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150177 试产与技术转移 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150178 物料平衡与收率管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150179 工艺纪律检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150180 车间物料定额管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150181 工艺验证与持续改进 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150184 变更控制实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150185 CAPA制定与跟踪 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150187 精益生产与降本改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150188 生产设备URS与确认支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150190 车间虫害与卫生管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150191 工艺风险评估工具应用 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150193 车间人员培训与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150194 有工艺验证与技术转移经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK150195', '生产现场质量监督', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),


  ('SK150197', '洁净区环境监测监督', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),
  ('SK150198', '现场偏差初步处置', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),


  ('SK150200', '车间放行前检查', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),
  ('SK150201', '质量文件与记录审核', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),


  ('SK150203', 'SOP合规性检查', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),
  ('SK150204', '数据可靠性检查', '["数据完整性核查"]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),


  ('SK150206', '自检与内部审计执行', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),
  ('SK150207', '审计接待与陪同检查', '["官方检查陪同"]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),

  ('SK150208', '灭菌工艺监督', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),

  ('SK150209', '人员卫生与行为监督', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),

  ('SK150210', '取样管理', '["QC取样监督"]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),

  ('SK150211', '标签与说明书核对监督', '[]', 'SKILL', NULL, '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL),

  ('SK150212', '退货与投诉质量调查', '[]', 'SKILL', NULL, '["JC-110O8DF3E8","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),

  ('SK150213', '质量风险管理工具', '[]', 'SKILL', NULL, '["JC-110O8DF3E8","JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150201', 4, 2, NULL),

  ('EXP150214', '有GMP检查应对与现场放行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程参与过至少一次药品GMP官方检查并负责现场 QA 环节"}', '["JC-110O8DF3E8"]', 'LLM_GEN', 'SK150195', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK150195 生产现场质量监督 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150197 洁净区环境监测监督 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150198 现场偏差初步处置 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150199 返工与重新加工审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150200 车间放行前检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150201 质量文件与记录审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150202 批记录现场审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150203 SOP合规性检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150204 数据可靠性检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150205 现场CAPA跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150206 自检与内部审计执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150207 审计接待与陪同检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150208 灭菌工艺监督 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150209 人员卫生与行为监督 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150210 取样管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150211 标签与说明书核对监督 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150213 质量风险管理工具 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150214 有GMP检查应对与现场放行经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK150215', 'QC实验室管理体系', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),


  ('SK150217', '检验设备与仪器校准管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL),
  ('SK150218', '检验试剂与对照品管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL),


  ('SK150220', 'QC数据可靠性管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL),
  ('SK150221', 'QC趋势分析与年度数据分析', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL),


  ('SK150223', '原辅料与包材放行检验', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150224', '成品放行审核', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),


  ('SK150226', '供应商质量审计', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150227', '检验方法转移与确认', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),


  ('SK150229', '微生物限度与内毒素检验', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),
  ('SK150230', '水系统与压缩空气监测管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150222', 4, 2, NULL),


  ('SK150232', '留样与废弃物管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150233', '检验周期与成本控制', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),


  ('SK150235', 'QC外包与委托检验管理', '[]', 'SKILL', NULL, '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('EXP150236', '有QC团队建设与官方检查应对经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理过十人以上QC团队并完整应对过一次省局以上级别检查"}', '["JC-15ED18B0NN"]', 'LLM_GEN', 'SK150215', 4, 2, NULL);


-- [REVIEW] SK150215 QC实验室管理体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150216 QC实验室人员与排班管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150217 检验设备与仪器校准管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150218 检验试剂与对照品管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150219 OOS与OOT调查管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150220 QC数据可靠性管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150221 QC趋势分析与年度数据分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150222 检验放行与供应商质量 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150223 原辅料与包材放行检验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150224 成品放行审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150225 稳定性试验管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150226 供应商质量审计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150227 检验方法转移与确认 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150228 方法验证与确认审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150229 微生物限度与内毒素检验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150230 水系统与压缩空气监测管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150231 实验室安全与危化品管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150232 留样与废弃物管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150233 检验周期与成本控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150234 药监抽检应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150235 QC外包与委托检验管理 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP150236 有QC团队建设与官方检查应对经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 质量管理岗(QA)（职位码: JC-112SLBKQ2C）| 2026-11-29 | 编码区间 SK150237~EXP150256 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html [993000002] 药品生产质量管理规范(2010年修订) | 原卫生部令第79号 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 26条(新20+复用6) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK150237', '质量体系文件管理', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),

  ('SK150238', '质量手册与体系文件编写', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150237', 4, 2, NULL),


  ('SK150240', '变更控制管理', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150237', 4, 2, NULL),
  ('SK150241', 'CAPA体系运行', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150237', 4, 2, NULL),


  ('SK150243', '认证检查与质量运营', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
  ('SK150244', 'GMP认证与官方检查组织', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'MINED', 'SK150243', 4, 2, '[993000001,993000002]'),


  ('SK150246', 'GMP培训计划与实施', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150247', '产品年度质量回顾', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),


  ('SK150249', '物料与产品放行管理', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150250', '投诉与召回管理', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),


  ('SK150252', '上市后风险管理计划', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150243', 4, 2, NULL),
  ('SK150253', '数据完整性体系文件', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150237', 4, 2, NULL),


  ('SK150255', '质量成本与不良成本分析', '[]', 'SKILL', NULL, '["JC-112SLBKQ2C"]', 'LLM_GEN', 'SK150004', 3, 2, NULL),
COMMIT;


-- [REVIEW] SK150238 质量手册与体系文件编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150239 文件与记录控制 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150241 CAPA体系运行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150242 质量风险评估与管理评审 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150245 客户审计接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150246 GMP培训计划与实施 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150248 质量协议与委托生产管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150249 物料与产品放行管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150250 投诉与召回管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150251 质量目标与KPI监控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150252 上市后风险管理计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150253 数据完整性体系文件 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150254 洁净环境系统确认管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150255 质量成本与不良成本分析 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP150256 有质量体系搭建或认证通过经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 注册经理（职位码: JC-1636JCWHY8）| 2026-11-29 | 编码区间 SK150257~EXP150278 | 来源清单 [993000003] 药品注册管理办法(国家市场监督管理总局令第27号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html [993000005] 药物警戒质量管理规范 | 国家药监局 国家卫生健康委 | https://www.nmpa.gov.cn/xxgk/fgwj/xzhgfxwj/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK150257', '药品注册策略管理', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),

  ('SK150258', '注册策略与路径制定', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'MINED', 'SK150257', 4, 2, '[993000003]'),

  ('SK150259', '注册项目计划与里程碑管理', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL),

  ('SK150260', 'CDE沟通交流会组织', '["与药审中心沟通"]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL),

  ('SK150261', '补充申请与再注册管理', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL),

  ('SK150262', '临床试验申请支持', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL),

  ('SK150263', '仿制药一致性评价统筹', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL),

  ('SK150264', '注册团队与合规协同', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),

  ('SK150265', '注册资料质量审核', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),

  ('SK150266', 'eCTD资料管理', '["eCTD递交"]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),

  ('SK150267', '注册变更影响评估', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),

  ('SK150268', '跨部门注册协调', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),

  ('SK150269', '国内外注册法规对比应用', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),


  ('SK150271', '注册培训与知识分享机制', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150264', 4, 2, NULL),
  ('SK150272', '上市许可持有人制度应用', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'MINED', 'SK150005', 3, 2, '[993000001]'),


  ('SK150274', '注册分类与申报路径判断', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150275', '专利与数据保护期管理', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),


  ('SK150277', '药品注册年度计划与预算', '[]', 'SKILL', NULL, '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('EXP150278', '有主导药品获批上市经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"作为注册负责人主导过至少一个药品品种获批上市"}', '["JC-1636JCWHY8"]', 'LLM_GEN', 'SK150257', 4, 2, NULL);


-- [REVIEW] SK150257 药品注册策略管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150259 注册项目计划与里程碑管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150261 补充申请与再注册管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150262 临床试验申请支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150264 注册团队与合规协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150265 注册资料质量审核 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150267 注册变更影响评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150268 跨部门注册协调 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150270 注册成本与外包管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150271 注册培训与知识分享机制 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150274 注册分类与申报路径判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150275 专利与数据保护期管理 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP150278 有主导药品获批上市经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 药品注册专员（职位码: JC-1V0YQC7CPJ）| 2026-11-29 | 编码区间 SK150279~EXP150300 | 来源清单 [993000003] 药品注册管理办法(国家市场监督管理总局令第27号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK150279', '注册资料撰写与整理', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),

  ('SK150280', 'CTD格式资料撰写', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),

  ('SK150281', '药学研究资料整理', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),

  ('SK150282', '申报资料核对与递交', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),

  ('SK150283', '药监局受理与发补跟进', '["发补资料回复"]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),

  ('SK150284', '注册核查与抽样配合', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),

  ('SK150285', '注册信息与证书管理', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),

  ('SK150286', '药品批准文件与证书管理', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),

  ('SK150287', '注册数据库与信息检索', '["药监局数据查询"]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),

  ('SK150288', '说明书与标签备案', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),

  ('SK150289', '注册时限与费用管理', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),

  ('SK150290', '跨部门资料收集协调', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),

  ('SK150291', '仿制药一致性评价资料支持', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),

  ('SK150292', '进口药品注册资料准备', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),

  ('SK150293', '注册样品管理与送检', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),

  ('SK150294', '药物临床试验备案与登记', '["药物试验登记平台"]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),

  ('SK150295', '上市后变更备案执行', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ","JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),

  ('SK150296', '注册沟通会议纪要与跟进', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),

  ('SK150297', '注册电子递交系统操作', '["CDE申请人之窗"]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL),

  ('SK150298', '注册法规动态跟踪', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ","JC-11EFD2Y5K6"]', 'MINED', 'SK150285', 4, 2, '[993000003]'),

  ('SK150299', '药品通用名核定申请', '[]', 'SKILL', NULL, '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150285', 4, 2, NULL),

  ('EXP150300', '有完整品种申报递交经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成过至少一个品种从资料撰写到受理递交全过程"}', '["JC-1V0YQC7CPJ"]', 'LLM_GEN', 'SK150279', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK150279 注册资料撰写与整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150280 CTD格式资料撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150281 药学研究资料整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150282 申报资料核对与递交 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150284 注册核查与抽样配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150285 注册信息与证书管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150287 注册数据库与信息检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150288 说明书与标签备案 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150290 跨部门资料收集协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150291 仿制药一致性评价资料支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150293 注册样品管理与送检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150294 药物临床试验备案与登记 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150296 注册沟通会议纪要与跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150297 注册电子递交系统操作 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP150300 有完整品种申报递交经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 法规与注册总监/高级总监（职位码: JC-13G346J7PN）| 2026-11-29 | 编码区间 SK150301~EXP150321 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html | 覆盖: 21条(新21+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK150301', '研发注册战略规划', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150302', '产品管线注册战略规划', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),


  ('SK150304', '国际多中心注册策略', '["国际注册策略"]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),
  ('SK150305', '重大审批事项决策', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),


  ('SK150307', '外部法规顾问与CRO治理', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),

  ('SK150308', '灯塔品种与首仿策略', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),

  ('SK150309', '全球供应链注册布局', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),

  ('SK150310', '合规与监管事务治理', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),

  ('SK150311', '药品全生命周期合规体系', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'MINED', 'SK150310', 4, 2, '[993000001]'),

  ('SK150312', '注册风险评估与应对', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),

  ('SK150313', '政府事务与监管沟通', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),

  ('SK150314', '并购与引进项目的注册尽调', '["BD注册尽调"]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),

  ('SK150315', '上市后监管应对决策', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),

  ('SK150316', '数据保护与市场独占策略', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),

  ('SK150317', '知识产权与注册联动策略', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),

  ('SK150318', '集团多基地注册合规统筹', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),

  ('SK150319', '注册申报效率指标管理', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),

  ('SK150320', '行业协会与政策参与', '[]', 'SKILL', NULL, '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150310', 4, 2, NULL),

COMMIT;

-- [REVIEW] SK150301 研发注册战略规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150302 产品管线注册战略规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150303 注册法规趋势研判 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150304 国际多中心注册策略 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150305 重大审批事项决策 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150306 注册团队与预算管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150307 外部法规顾问与CRO治理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150308 灯塔品种与首仿策略 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150309 全球供应链注册布局 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150310 合规与监管事务治理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150312 注册风险评估与应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150313 政府事务与监管沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150315 上市后监管应对决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150316 数据保护与市场独占策略 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150318 集团多基地注册合规统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150319 注册申报效率指标管理 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP150321 有多次成功获批与团队管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 国内注册专员（职位码: JC-11EFD2Y5K6）| 2026-11-29 | 编码区间 SK150322~EXP150341 | 来源清单 [993000003] 药品注册管理办法(国家市场监督管理总局令第27号) | 国家市场监督管理总局 | https://www.nmpa.gov.cn/xxgk/fgwj/bmgz/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK150322', '境内注册申报执行', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150323', '补充申请资料准备', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150322', 4, 2, NULL),


  ('SK150325', '省级药监事项办理', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150322', 4, 2, NULL),
  ('SK150326', '药品目录与标准变更申报', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150322', 4, 2, NULL),


  ('SK150328', '注册事务支持', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150005', 3, 2, NULL),
  ('SK150329', '注册档案管理', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),


  ('SK150331', '中检院标准复核跟进', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150332', '注册相关检验委托', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),


  ('SK150334', '药品年度报告撰写', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150335', '注册电子证照与应用', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),


  ('SK150337', '上市目录集收录申请', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),
  ('SK150338', '委托加工与异地生产注册事项', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),


  ('SK150340', '省级监管平台信息维护', '[]', 'SKILL', NULL, '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150328', 4, 2, NULL),

  ('EXP150341', '有省内事项与国家局申报并行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"同时管理过省级事项与国家局补充申请并按时限完成"}', '["JC-11EFD2Y5K6"]', 'LLM_GEN', 'SK150322', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK150322 境内注册申报执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150323 补充申请资料准备 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150324 再注册申报执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150325 省级药监事项办理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150326 药品目录与标准变更申报 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150327 申报形式审查与补正 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150328 注册事务支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150329 注册档案管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150330 药品说明书变更执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150331 中检院标准复核跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150332 注册相关检验委托 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150333 医疗机构制剂申报支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150334 药品年度报告撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150335 注册电子证照与应用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150336 地标升国标跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150337 上市目录集收录申请 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150338 委托加工与异地生产注册事项 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150339 注册答疑与法规咨询响应 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150340 省级监管平台信息维护 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP150341 有省内事项与国家局申报并行经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-097 制药·医疗 × 职位 医药招商主管（职位码: JC-13C3O4YH1B）| 2026-11-29 | 编码区间 SK150342~EXP150362 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html | 覆盖: 21条(新21+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK150342', '药品招商与渠道拓展', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150006', 3, 2, NULL),
  ('SK150343', '代理商开发与筛选', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL),


  ('SK150345', '区域市场招商规划', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL),
  ('SK150346', '代理协议谈判与签订', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL),


  ('SK150348', '电商与新兴渠道招商', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL),
  ('SK150349', '代理管理与商务支持', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150006', 3, 2, NULL),


  ('SK150351', '串货与价格管控', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150352', '商业回款与信用管理', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),


  ('SK150354', '品种资料与合规宣传支持', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'MINED', 'SK150349', 4, 2, '[993000001]'),
  ('SK150355', '客户关系维护与客情管理', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),


  ('SK150357', '学术会议协办支持', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150358', '退货与效期产品处理', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),


  ('SK150360', '竞品与渠道情报收集', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150349', 4, 2, NULL),
  ('SK150361', '招商数据分析与目标管理', '[]', 'SKILL', NULL, '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150006', 3, 2, NULL),


-- [REVIEW] SK150342 药品招商与渠道拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150343 代理商开发与筛选 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150345 区域市场招商规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150346 代理协议谈判与签订 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150348 电商与新兴渠道招商 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150349 代理管理与商务支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK150351 串货与价格管控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150352 商业回款与信用管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150353 集采与挂网政策应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150355 客户关系维护与客情管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150356 首营企业与品种资料审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150357 学术会议协办支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150358 退货与效期产品处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150359 团队目标分解与激励 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150360 竞品与渠道情报收集 | LLM_GEN 待人工补充来源

-- [REVIEW] SK150361 招商数据分析与目标管理 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP150362 有区域招商网络搭建经验 | LLM_GEN 待人工补充来源

-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+制药医疗JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/

-- BATCH: 行业 BOSS-097 制药·医疗 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480009~EXP480018 | 来源清单 [998300001] | 覆盖: 药物研发/生产与工艺/药品质量/注册与法规/商业化 5 域新增 10 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP150256/EXP150321/EXP150362 无行业限定通用词已列违规清单；L1 缺药品注册申报上位码（残差报告）

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('EXP480009', '有创新药靶点调研与立项评估经验', '["创新药立项评估经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成2个以上靶点调研与立项评估报告并获立项通过"}', '["JC-15O2QOM8YV","JC-14STQEBTPI"]', 'MINED', 'SK150002', 3, 2, '[998300001]'),

  ('EXP480010', '有原料药中试放大与工艺验证经验', '["原料药放大经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上品种从小试到中试放大并完成工艺验证"}', '["JC-13QVZ0217L","JC-12IK8ANZTF"]', 'MINED', 'SK150003', 3, 2, '[998300001]'),

  ('EXP480011', '有制剂稳定性研究与留样管理经验', '["制剂稳定性研究经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成1个以上品种稳定性方案设计与趋势分析"}', '["JC-12IK8ANZTF","JC-110O8DF3E8"]', 'MINED', 'SK150004', 3, 2, '[998300001]'),

  ('EXP480012', '有药品GMP自检与缺陷整改经验', '["GMP自检整改经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"组织1轮以上GMP自检并闭环整改官方检查缺陷项"}', '["JC-112SLBKQ2C","JC-15ED18B0NN"]', 'MINED', 'SK150004', 3, 2, '[998300001]'),

  ('EXP480013', '有CTD资料撰写与eCTD递交经验', '["注册资料撰写递交经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立撰写并递交1套以上CTD注册申报资料"}', '["JC-11EFD2Y5K6","JC-1636JCWHY8"]', 'MINED', 'SK150005', 3, 2, '[998300001]'),

  ('EXP480014', '有药品变更备案与再注册经验', '["药品再注册经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成3个以上品种变更备案或再注册并获批"}', '["JC-1V0YQC7CPJ","JC-13G346J7PN"]', 'MINED', 'SK150005', 3, 2, '[998300001]'),

  ('EXP480015', '有医药代理商网络开发与管理经验', '["代理商网络管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"开发并维护10家以上医药代理商且年度回款达标"}', '["JC-13C3O4YH1B"]', 'MINED', 'SK150006', 3, 2, '[998300001]'),

  ('EXP480016', '有仿制药一致性评价项目经验', '["一致性评价经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与1个以上品种一致性评价并通过BE试验或豁免"}', '["JC-11KIU9IUGL","JC-15O2QOM8YV"]', 'MINED', 'SK150002', 3, 2, '[998300001]'),

  ('EXP480017', '有中药提取与质量控制经验', '["中药提取质控经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责1条以上中药提取产线工艺与质量控制满1年"}', '["JC-1RT1LNPL1K"]', 'MINED', 'SK150003', 3, 2, '[998300001]'),

  ('EXP480018', '有多肽固相合成工艺优化经验', '["多肽合成工艺优化经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成3条以上多肽序列合成工艺优化并放大交付"}', '["JC-14JK2NEAKH"]', 'MINED', 'SK150002', 3, 2, '[998300001]');

COMMIT;
-- [REVIEW] EXP480009 有创新药靶点调研与立项评估经验 待人工复核


-- [REVIEW] EXP480011 有制剂稳定性研究与留样管理经验 待人工复核
-- [REVIEW] EXP480012 有药品GMP自检与缺陷整改经验 待人工复核


-- [REVIEW] EXP480014 有药品变更备案与再注册经验 待人工复核
-- [REVIEW] EXP480015 有医药代理商网络开发与管理经验 待人工复核


-- [REVIEW] EXP480017 有中药提取与质量控制经验 待人工复核
-- [REVIEW] EXP480018 有多肽固相合成工艺优化经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP150321', '有多次成功获批与团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带领注册团队五年以上并累计主导三个以上品种获批"}', '["JC-13G346J7PN"]', 'LLM_GEN', 'SK150301', 4, 2, NULL),
  ('EXP150362', '有区域招商网络搭建经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"从零搭建过覆盖至少五个省区的代理商网络并稳定运营一年以上"}', '["JC-13C3O4YH1B"]', 'LLM_GEN', 'SK150342', 4, 2, NULL);
-- [改名修正] 2026-11-30 修复波：本树 3 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
