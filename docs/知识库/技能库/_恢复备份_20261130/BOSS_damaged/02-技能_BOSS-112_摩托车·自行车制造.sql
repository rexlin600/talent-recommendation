-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-112 摩托车·自行车制造 技能树 | 2026-11-29 | N4 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK060001~SK090000
-- =============================================================
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK062002 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK062002', '摩托车·自行车制造行业技能域', '[]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK062003', '两轮车研发域', '[]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'LLM_GEN', 'SK062002', 2, 2, NULL),
  ('SK062004', '整车装调域', '[]', 'SKILL', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'LLM_GEN', 'SK062002', 2, 2, NULL),
  ('SK062005', '自行车装配域', '[]', 'SKILL', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'LLM_GEN', 'SK062002', 2, 2, NULL),
  ('SK062006', '质量与检验域', '[]', 'SKILL', NULL, '["LI-2I5L47ICZ"]', 'LLM_GEN', 'SK062002', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK062002 摩托车·自行车制造行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK062003 两轮车研发域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK062004 整车装调域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK062005 自行车装配域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK062006 质量与检验域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车工程师（职位码: HB-14Y4EJZ41H）| 2026-11-29 | 编码区间 SK062007~MED062150 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK062007', '两轮车总体设计', '["两轮车整车设计"]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('SK062008', '两轮车法规与认证认知', '["两轮车认证"]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('SK062009', '车架与悬挂设计', '["车架设计"]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('SK062010', '两轮车动力匹配', '["动力匹配"]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('SK062011', '电动两轮车系统设计', '["电两轮设计"]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062012', '零部件选型与试制', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('EXP062013', '两轮车开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整开发1个两轮车平台并量产"}', '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),
  ('MED062035', '摩托车总体布置', '["总体布置"]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062036', '车架强度与振动分析', '["车架强度"]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062037', '悬挂系统调校', '["悬挂调校"]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062038', '制动与轮胎匹配', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062039', '法规测试项目规划', '["法规测试规划"]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('MED062040', '样车试制与评审', '["样车评审"]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062041', '配置与成本管理', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062042', '两轮车对标分析', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('EXP062043', '摩托车开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1款摩托车整车开发"}', '["HB-14Y4EJZ41H"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),
  ('MED062147', '骑行三角与坐姿设计', '["坐姿设计"]', 'METHOD', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062148', '风阻与防护布置', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062149', '仪表与电控功能定义', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062150', '振动与舒适性评价', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP062013 两轮车开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP062043 摩托车开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车/电动自行车工程师（职位码: ZL-21S5UIUJXI）| 2026-11-29 | 编码区间 MED062044~MED062153 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新11+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED062044', '摩电平台化设计', '["平台化设计"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062045', '车架焊接工艺对接', '["焊接对接"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062046', '表面处理与涂装要求', '[]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062047', '成车装配性分析', '[]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062048', '通用件与模块管理', '["模块管理"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062049', '供应商零件认可', '["零件认可"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062050', '试制问题跟踪', '[]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('EXP062051', '平台开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个摩电共用平台开发"}', '["ZL-21S5UIUJXI"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),
  ('MED062151', '电机电控选型', '[]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062152', '电池pack匹配设计', '["电池匹配设计"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062153', '充电系统与线束要求', '["充电线束要求"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP062051 平台开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 动力研究院-摩托车发动机研发岗（职位码: JC-2JUIAUFM52）| 2026-11-29 | 编码区间 MED062052~MED062182 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED062052', '发动机总体方案', '["发动机方案"]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062053', '缸头与配气设计', '["缸头凸轮设计"]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062054', '润滑与冷却设计', '[]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062055', '电喷系统标定', '["电喷标定"]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062056', '发动机耐久试验', '[]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062057', '排放与噪声达标', '[]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('MED062058', '动力性能开发', '["动力性能"]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062154', '燃烧与热负荷分析', '[]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062155', '变速机构与传动比', '["传动比设计"]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062156', '材料与热处理选型', '[]', 'METHOD', NULL, '["JC-2JUIAUFM52","NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('SK062181', '缸体与曲轴工艺认知', '["曲轴工艺"]', 'SKILL', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062182', '发动机测试台架管理', '["台架管理"]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 汽车/摩托车-机构/设计工程师（职位码: NF-2479267PTC）| 2026-11-29 | 编码区间 MED062059~MED062199 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED062059', '机构与运动学设计', '["机构设计"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062060', '结构强度计算', '[]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062061', '冲压与焊接件设计', '["冲焊件设计"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062062', '塑料覆盖件设计', '["覆盖件设计"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062063', '公差与配合选用', '[]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062064', '疲劳与耐久评估', '["疲劳评估"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062065', '样件验证跟踪', '[]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('EXP062066', '机构设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1套以上整车机构设计交付"}', '["NF-2479267PTC"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),
  ('MED062157', '装配与维修性评审', '["维修性评审"]', 'METHOD', NULL, '["NF-2479267PTC","51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062191', '整车结构方案设计', '["结构方案"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062192', '覆盖件分块与分缝', '["分块分缝"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062193', '样件试制跟踪', '["样件跟踪"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062199', '整车机构布置校核', '["布置校核"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP062066 机构设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 汽车/摩托车工程师（职位码: 51-1NNKK019BY）| 2026-11-29 | 编码区间 MED062067~MED062200 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED062067', '整车方案编制', '["方案编制"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062068', '悬挂匹配分析', '["悬挂匹配"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062069', '道路试验评价', '["道路评价"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062070', '问题清单与整改', '["整改清单"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062071', '技术文件与BOM', '["技术文件"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('EXP062072', '综合开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与2个以上车型全流程开发"}', '["51-1NNKK019BY"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),
  ('MED062158', '平台与竞品数据库', '["竞品数据库"]', 'METHOD', NULL, '["51-1NNKK019BY","CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062194', '整车性能计算', '["性能计算"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062195', '试验问题闭环', '["试验闭环"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062196', '车型配置定义', '["配置定义"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062200', '试验计划与资源协调', '[]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP062072 综合开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 汽车/摩托车工程师（职位码: CZ-47F1X60N5）| 2026-11-29 | 编码区间 MED062073~MED062207 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED062073', '国内法规与公告支持', '["公告支持"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('MED062074', '国内市场问题处理', '["市场问题处理"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062075', '生产一致性支持', '["一致性支持"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('MED062076', '降本与国产化推进', '["国产化推进"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062077', '车型改款管理', '["改款管理"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062078', '与制造基地协同', '["基地协同"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('EXP062079', '国内支持经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"驻厂支持量产车型2款以上"}', '["CZ-47F1X60N5"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),
  ('MED062159', '一致性试验组织', '["一致性试验"]', 'METHOD', NULL, '["CZ-47F1X60N5","JB-2IX9BNM6XO"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('MED062201', '国产化零件替代验证', '["替代验证"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062204', '竞品车型拆解研究', '["拆解研究"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062207', '产销衔接与排产建议', '["排产建议"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP062079 国内支持经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 汽车/摩托车工程师（职位码: JB-2IX9BNM6XO）| 2026-11-29 | 编码区间 MED062080~MED062208 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED062080', '出口车型技术支持', '["出口技术支持"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062081', '海外法规差异分析', '["法规差异"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062082', '整车认证支持', '["认证支持"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('MED062083', '协同开发管理', '[]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('EXP062084', '出口项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个出口车型认证与交付"}', '["JB-2IX9BNM6XO"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),
  ('MED062160', '海外服务与技术资料', '["海外技术资料"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062197', '出口车型改型管理', '["改型管理"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062202', '海外展会与技术交流', '["海外交流"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062203', '认证样车与测试管理', '["认证样车管理"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('MED062205', '多语言技术资料管理', '["多语言资料"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062206', '海外售后反馈处理', '["海外反馈"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062208', '海外竞品与技术情报', '["海外情报"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP062084 出口项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车路试员（职位码: HB-B1UIH5AG4）| 2026-11-29 | 编码区间 SK062014~MED062183 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK062014', '成车装配规范', '["装配规范"]', 'SKILL', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'STANDARD', 'SK062004', 3, 2, '[990000006]'),
  ('TOL062015', '装调工具与设备使用', '["装调设备"]', 'TOOL', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062016', '部件装配与紧固', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062017', '电气与灯光装调', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062018', '整车检测与调试', '["整车调试"]', 'METHOD', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006,990000023]'),
  ('MED062019', '装调质量自检', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062020', '故障判断与排除', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062021', '生产节拍与看板', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('SK062022', '安全操作与防护', '["安全防护"]', 'SKILL', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'STANDARD', 'SK062004', 3, 2, '[990000006]'),
  ('MED062085', '骑行评价与记录', '["骑行评价"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),
  ('MED062086', '路试故障反馈', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),
  ('MED062087', '极限工况骑行测试', '["极限骑行"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),
  ('MED062088', '制动与操稳测试', '["两轮操稳测试"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),
  ('MED062089', '灯光与仪表确认', '["灯光仪表确认"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),
  ('MED062090', '里程与油耗统计', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),
  ('EXP062091', '路试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成累计5万公里以上路试"}', '["HB-B1UIH5AG4"]', 'LLM_GEN', 'SK062004', 3, 2, NULL),
  ('MED062161', '路试工况与路线规划', '["路试路线"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),
  ('MED062162', '仪表数据记录分析', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),
  ('MED062183', '冬季与高温路试', '["季节路试"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP062091 路试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车装调工（职位码: JO-1JL3DDXNQ4）| 2026-11-29 | 编码区间 EXP062023~MED062166 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新13+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP062023', '装调岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成整车装调1000台以上"}', '["JO-1JL3DDXNQ4","WK-77066P81E","WK-1FJYGWCFL7"]', 'LLM_GEN', 'SK062004', 3, 2, NULL),
  ('SK062092', '整车部件装配', '["两轮整车装配"]', 'SKILL', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062093', '车架与悬挂装配', '["悬挂装配"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062094', '车轮与制动装配', '[]', 'METHOD', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062095', '链条与传动装配', '["链条装配"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062096', '电缆与仪表装调', '[]', 'METHOD', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062097', '整车下线检查', '["下线检查"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),
  ('MED062098', '骑行测试与交检', '["骑行交检"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),
  ('EXP062099', '装调工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成整车装调并一次交检合格"}', '["JO-1JL3DDXNQ4"]', 'LLM_GEN', 'SK062004', 3, 2, NULL),
  ('MED062163', '装配线平衡配合', '["线平衡配合"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4","WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('TOL062164', '气动与电动工具使用', '["气动工具"]', 'TOOL', NULL, '["JO-1JL3DDXNQ4","WK-77066P81E","WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062165', '扭矩扳手校准使用', '["扭矩扳手"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4","WK-77066P81E","WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062166', '磨合与限速设定', '["限速设定"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4","WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000023]');
COMMIT;
-- [REVIEW] EXP062023 装调岗位经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP062099 装调工经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车发动机装调工（职位码: WK-77066P81E）| 2026-11-29 | 编码区间 SK062100~MED062168 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新10+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK062100', '发动机部件装配', '["发动机装配"]', 'SKILL', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062101', '缸头与配气装调', '["配气装调"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062102', '变速与离合装调', '["离合装调"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062103', '化油器与电喷装调', '["电喷装调"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062104', '发动机磨合试验', '["磨合试验"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),
  ('MED062105', '密封与渗漏检查', '["渗漏检查"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062106', '异响与振动判断', '["异响判断"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('EXP062107', '发动机装调经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立装调发动机2000台以上"}', '["WK-77066P81E"]', 'LLM_GEN', 'SK062004', 3, 2, NULL),
  ('MED062167', '化油器清洗与调整', '["化油器清洗"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062168', '点火正时检查', '["点火正时"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]');
COMMIT;
-- [REVIEW] EXP062107 发动机装调经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车成车装调工（职位码: WK-1FJYGWCFL7）| 2026-11-29 | 编码区间 MED062108~EXP062114 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新7+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED062108', '成车流水装配', '["流水装配"]', 'METHOD', NULL, '["WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062109', '全车线路布置', '["全车线路"]', 'METHOD', NULL, '["WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062110', '燃油与进气装调', '["油路装调"]', 'METHOD', NULL, '["WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062111', '紧固扭矩与抽检', '["扭矩抽检"]', 'METHOD', NULL, '["WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),
  ('MED062112', '整车性能抽测', '["性能抽测"]', 'METHOD', NULL, '["WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),
  ('MED062113', '成车入库检查', '["入库检查"]', 'METHOD', NULL, '["WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),
  ('EXP062114', '成车装调经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"成车装调返修率持续低于目标"}', '["WK-1FJYGWCFL7"]', 'LLM_GEN', 'SK062004', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP062114 成车装调经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 自行车装配工（职位码: WK-LYD02EGFU）| 2026-11-29 | 编码区间 SK062024~MED062198 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK062024', '两轮车装配工艺认知', '["装配工艺"]', 'SKILL', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000001,990000006]'),
  ('TOL062025', '手工装配与紧固工具', '["装配工具"]', 'TOOL', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062026', '零部件核对与配料', '["核对配料"]', 'METHOD', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062027', '装配质量自检', '[]', 'METHOD', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062028', '车间安全与工位整洁', '["工位整洁"]', 'METHOD', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'STANDARD', 'SK062005', 3, 2, '[990000006]'),
  ('EXP062029', '装配岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"日均完成20台以上整车装配"}', '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'LLM_GEN', 'SK062005', 3, 2, NULL),
  ('MED062115', '车架与前叉装配', '["前叉装配"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062116', '传动系统安装', '["传动安装"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062117', '刹车系统安装', '[]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062118', '车轮与编圈', '["辐条编圈"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062119', '把手与座垫安装', '[]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062120', '紧固复检与调试', '["紧固复检"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062121', '装箱与包装', '["装箱包装"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('EXP062122', '自行车装配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成整车装配与包装全流程"}', '["WK-LYD02EGFU"]', 'LLM_GEN', 'SK062005', 3, 2, NULL),
  ('MED062169', '装配工位物料定置', '["物料定置"]', 'METHOD', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062170', '气嘴与脚踏安装', '["气嘴脚踏"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062171', '车筐与货架安装', '[]', 'METHOD', NULL, '["WK-LYD02EGFU","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062176', '标识与铭牌张贴', '["铭牌张贴"]', 'METHOD', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'STANDARD', 'SK062005', 3, 2, '[990000023]'),
  ('MED062187', '成品库抽检配合', '["库检配合"]', 'METHOD', NULL, '["WK-LYD02EGFU","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062198', '装配工装与托盘使用', '["工装托盘"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]');
COMMIT;
-- [REVIEW] EXP062029 装配岗位经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP062122 自行车装配经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 电动自行车装配工（职位码: WK-2A8XA2OYAK）| 2026-11-29 | 编码区间 MED062123~MED062186 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED062123', '电池包安装与固定', '["电池安装"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062124', '电机与控制器安装', '["控制器安装"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062125', '线束与接插件连接', '["线束连接"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062126', '仪表与灯光安装', '[]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062127', '上电与功能自检', '["上电自检"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062128', '充电与续航测试配合', '["续航配合测试"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062129', '绝缘与防爆检查', '["绝缘检查"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'STANDARD', 'SK062005', 3, 2, '[990000006]'),
  ('EXP062130', '电动车装配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成电动自行车装配3000台以上"}', '["WK-2A8XA2OYAK"]', 'LLM_GEN', 'SK062005', 3, 2, NULL),
  ('MED062172', '控制器接线与防水', '["接线防水"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062173', '喇叭与防盗器安装', '["防盗器安装"]', 'METHOD', NULL, '["WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062174', '电池锁止与钥匙检查', '["电池锁止"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062175', '整车称重与限重要求', '["限重检查"]', 'METHOD', NULL, '["WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'STANDARD', 'SK062005', 3, 2, '[990000023]'),
  ('MED062186', '整车称重记录', '[]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]');
COMMIT;
-- [REVIEW] EXP062130 电动车装配经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 自行车与电动自行车装配工（职位码: JO-232XO6JWKY）| 2026-11-29 | 编码区间 MED062131~MED062185 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED062131', '通用装配流程执行', '["通用装配"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062132', '车型切换装配', '["车型切换"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062133', '助力系统安装', '["助力安装"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062134', '刹车与变速调校配合', '["调校配合"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062135', '整车包装与出厂检查', '["出厂检查"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062136', '物料消耗与补料', '["物料补料"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062137', '多能工轮岗操作', '["多能操作"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('EXP062138', '综合装配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"胜任3个以上工位装配操作"}', '["JO-232XO6JWKY"]', 'LLM_GEN', 'SK062005', 3, 2, NULL),
  ('MED062184', '装配节拍实测', '["节拍实测"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062185', '包装防护与出口装箱', '["出口装箱"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]');
COMMIT;
-- [REVIEW] EXP062138 综合装配经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 质检员（职位码: LI-2I5L47ICZ）| 2026-11-29 | 编码区间 SK062030~MED062190 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK062030', '两轮车检验规范认知', '["检验规范"]', 'SKILL', NULL, '["LI-2I5L47ICZ"]', 'STANDARD', 'SK062006', 3, 2, '[990000023]'),
  ('TOL062031', '检测工具与量具使用', '["量具使用"]', 'TOOL', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062032', '不合格品处理流程', '[]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062033', '质量记录与追溯', '[]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('EXP062034', '质检岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行成车检验1个年度"}', '["LI-2I5L47ICZ"]', 'LLM_GEN', 'SK062006', 3, 2, NULL),
  ('MED062139', '来料检验与抽检', '["来料检验"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062140', '过程巡检', '[]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062141', '成品出货检验', '["出货检验"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000023]'),
  ('MED062142', '外观与功能检验', '["外观功能检验"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062143', '尺寸测量与记录', '["尺寸测量"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062144', '检验报告填写', '["检验报告"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062145', '纠正措施跟进', '["纠正措施"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('EXP062146', '质检经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行来料与成品检验1年以上"}', '["LI-2I5L47ICZ"]', 'LLM_GEN', 'SK062006', 3, 2, NULL),
  ('MED062177', '骑行测试抽检', '["骑行抽检"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000023]'),
  ('MED062178', '制动距离抽测', '["制动抽测"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'STANDARD', 'SK062006', 3, 2, '[990000023]'),
  ('MED062179', '灯光与鸣号检查', '["灯光鸣号检查"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'STANDARD', 'SK062006', 3, 2, '[990000023]'),
  ('MED062180', '质量数据统计分析', '["质量数据统计"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062188', '计量器具点检', '["器具点检"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062189', '客诉样品分析', '["客诉分析"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062190', '供应商来料索赔配合', '["索赔配合"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]');
COMMIT;
-- [REVIEW] EXP062034 质检岗位经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP062146 质检经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+摩托车自行车制造JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480137~EXP480142 | 来源清单 [998300001] | 覆盖: 两轮车研发/整车装调/自行车装配 3 域新增 6 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP062051/062066/062072/062079/062084/062023/062099/062029/062138/062034/062146 共11条无行业限定通用词已列违规清单
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480137', '有两轮车平台架构与通用化开发经验', '["两轮车平台开发经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上两轮车平台架构定义并衍生2款以上车型"}', '["HB-14Y4EJZ41H","ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[998300001]'),
  ('EXP480138', '有摩托车电喷系统匹配经验', '["电喷系统匹配经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上摩托车电喷系统匹配并通过排放法规"}', '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[998300001]'),
  ('EXP480139', '有两轮车路试与可靠性考核经验', '["两轮车路试经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成5000公里以上两轮车路试与可靠性考核"}', '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[998300001]'),
  ('EXP480140', '有成车下线检测与调试交验经验', '["成车下线检测经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行成车下线检测与调试交验满1年且一次交验合格率达标"}', '["WK-1FJYGWCFL7","JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[998300001]'),
  ('EXP480141', '有自行车整车装配工艺与工装使用经验', '["自行车装配工艺经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"掌握自行车整车装配工艺并熟练使用产线工装满1年"}', '["WK-LYD02EGFU","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[998300001]'),
  ('EXP480142', '有两轮车出口认证与海外合规经验', '["两轮车出口认证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上市场两轮车出口认证并满足海外合规要求"}', '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480137 有两轮车平台架构与通用化开发经验 待人工复核
-- [REVIEW] EXP480138 有摩托车电喷系统匹配经验 待人工复核
-- [REVIEW] EXP480139 有两轮车路试与可靠性考核经验 待人工复核
-- [REVIEW] EXP480140 有成车下线检测与调试交验经验 待人工复核
-- [REVIEW] EXP480141 有自行车整车装配工艺与工装使用经验 待人工复核
-- [REVIEW] EXP480142 有两轮车出口认证与海外合规经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-112 摩托车·自行车制造 技能树 | 2026-11-29 | N4 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK060001~SK090000

-- =============================================================

-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK062002 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+4个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK062003', '两轮车研发域', '[]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'LLM_GEN', 'SK062002', 2, 2, NULL),
  ('SK062004', '整车装调域', '[]', 'SKILL', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'LLM_GEN', 'SK062002', 2, 2, NULL),


  ('SK062006', '质量与检验域', '[]', 'SKILL', NULL, '["LI-2I5L47ICZ"]', 'LLM_GEN', 'SK062002', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK062003 两轮车研发域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK062004 整车装调域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK062005 自行车装配域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK062006 质量与检验域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车工程师（职位码: HB-14Y4EJZ41H）| 2026-11-29 | 编码区间 SK062007~MED062150 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK062007', '两轮车总体设计', '["两轮车整车设计"]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('SK062008', '两轮车法规与认证认知', '["两轮车认证"]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),

  ('SK062009', '车架与悬挂设计', '["车架设计"]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('SK062010', '两轮车动力匹配', '["动力匹配"]', 'SKILL', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062012', '零部件选型与试制', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('EXP062013', '两轮车开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整开发1个两轮车平台并量产"}', '["HB-14Y4EJZ41H","ZL-21S5UIUJXI","JC-2JUIAUFM52"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),


  ('MED062036', '车架强度与振动分析', '["车架强度"]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062037', '悬挂系统调校', '["悬挂调校"]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062039', '法规测试项目规划', '["法规测试规划"]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('MED062040', '样车试制与评审', '["样车评审"]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062042', '两轮车对标分析', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('EXP062043', '摩托车开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1款摩托车整车开发"}', '["HB-14Y4EJZ41H"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),


  ('MED062148', '风阻与防护布置', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062149', '仪表与电控功能定义', '[]', 'METHOD', NULL, '["HB-14Y4EJZ41H","ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP062013 两轮车开发经验 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车/电动自行车工程师（职位码: ZL-21S5UIUJXI）| 2026-11-29 | 编码区间 MED062044~MED062153 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新11+复用10) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED062045', '车架焊接工艺对接', '["焊接对接"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062046', '表面处理与涂装要求', '[]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062048', '通用件与模块管理', '["模块管理"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062049', '供应商零件认可', '["零件认可"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062050', '试制问题跟踪', '[]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062151', '电机电控选型', '[]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062152', '电池pack匹配设计', '["电池匹配设计"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062153', '充电系统与线束要求', '["充电线束要求"]', 'METHOD', NULL, '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP062051 平台开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 动力研究院-摩托车发动机研发岗（职位码: JC-2JUIAUFM52）| 2026-11-29 | 编码区间 MED062052~MED062182 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED062053', '缸头与配气设计', '["缸头凸轮设计"]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062054', '润滑与冷却设计', '[]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062056', '发动机耐久试验', '[]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062057', '排放与噪声达标', '[]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),


  ('MED062154', '燃烧与热负荷分析', '[]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062155', '变速机构与传动比', '["传动比设计"]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('SK062181', '缸体与曲轴工艺认知', '["曲轴工艺"]', 'SKILL', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062182', '发动机测试台架管理', '["台架管理"]', 'METHOD', NULL, '["JC-2JUIAUFM52"]', 'MINED', 'SK062003', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 汽车/摩托车-机构/设计工程师（职位码: NF-2479267PTC）| 2026-11-29 | 编码区间 MED062059~MED062199 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES
  ('MED062059', '机构与运动学设计', '["机构设计"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062061', '冲压与焊接件设计', '["冲焊件设计"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062062', '塑料覆盖件设计', '["覆盖件设计"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062064', '疲劳与耐久评估', '["疲劳评估"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062065', '样件验证跟踪', '[]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062191', '整车结构方案设计', '["结构方案"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062192', '覆盖件分块与分缝', '["分块分缝"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062199', '整车机构布置校核', '["布置校核"]', 'METHOD', NULL, '["NF-2479267PTC"]', 'MINED', 'SK062003', 3, 2, '[990000001]');
COMMIT;


-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 汽车/摩托车工程师（职位码: 51-1NNKK019BY）| 2026-11-29 | 编码区间 MED062067~MED062200 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED062067', '整车方案编制', '["方案编制"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062068', '悬挂匹配分析', '["悬挂匹配"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062069', '道路试验评价', '["道路评价"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062070', '问题清单与整改', '["整改清单"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062071', '技术文件与BOM', '["技术文件"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062158', '平台与竞品数据库', '["竞品数据库"]', 'METHOD', NULL, '["51-1NNKK019BY","CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062195', '试验问题闭环', '["试验闭环"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062196', '车型配置定义', '["配置定义"]', 'METHOD', NULL, '["51-1NNKK019BY"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP062072 综合开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED062073', '国内法规与公告支持', '["公告支持"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),


  ('MED062075', '生产一致性支持', '["一致性支持"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('MED062076', '降本与国产化推进', '["国产化推进"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062078', '与制造基地协同', '["基地协同"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062159', '一致性试验组织', '["一致性试验"]', 'METHOD', NULL, '["CZ-47F1X60N5","JB-2IX9BNM6XO"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),

  ('MED062201', '国产化零件替代验证', '["替代验证"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062204', '竞品车型拆解研究', '["拆解研究"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),

  ('MED062207', '产销衔接与排产建议', '["排产建议"]', 'METHOD', NULL, '["CZ-47F1X60N5"]', 'MINED', 'SK062003', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP062079 国内支持经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 汽车/摩托车工程师（职位码: JB-2IX9BNM6XO）| 2026-11-29 | 编码区间 MED062080~MED062208 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED062081', '海外法规差异分析', '["法规差异"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062082', '整车认证支持', '["认证支持"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),


  ('MED062160', '海外服务与技术资料', '["海外技术资料"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),
  ('MED062197', '出口车型改型管理', '["改型管理"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062203', '认证样车与测试管理', '["认证样车管理"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'STANDARD', 'SK062003', 3, 2, '[990000023]'),
  ('MED062205', '多语言技术资料管理', '["多语言资料"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]'),


  ('MED062208', '海外竞品与技术情报', '["海外情报"]', 'METHOD', NULL, '["JB-2IX9BNM6XO"]', 'MINED', 'SK062003', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP062084 出口项目经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车路试员（职位码: HB-B1UIH5AG4）| 2026-11-29 | 编码区间 SK062014~MED062183 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES
  ('SK062014', '成车装配规范', '["装配规范"]', 'SKILL', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'STANDARD', 'SK062004', 3, 2, '[990000006]'),


  ('MED062016', '部件装配与紧固', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062017', '电气与灯光装调', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),


  ('MED062019', '装调质量自检', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062020', '故障判断与排除', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),


  ('SK062022', '安全操作与防护', '["安全防护"]', 'SKILL', NULL, '["HB-B1UIH5AG4","JO-1JL3DDXNQ4","WK-77066P81E"]', 'STANDARD', 'SK062004', 3, 2, '[990000006]'),
  ('MED062085', '骑行评价与记录', '["骑行评价"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),


  ('MED062087', '极限工况骑行测试', '["极限骑行"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),
  ('MED062088', '制动与操稳测试', '["两轮操稳测试"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),


  ('MED062090', '里程与油耗统计', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),

  ('EXP062091', '路试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成累计5万公里以上路试"}', '["HB-B1UIH5AG4"]', 'LLM_GEN', 'SK062004', 3, 2, NULL),

  ('MED062161', '路试工况与路线规划', '["路试路线"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),

  ('MED062162', '仪表数据记录分析', '[]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]'),

  ('MED062183', '冬季与高温路试', '["季节路试"]', 'METHOD', NULL, '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP062091 路试经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车装调工（职位码: JO-1JL3DDXNQ4）| 2026-11-29 | 编码区间 EXP062023~MED062166 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新13+复用9) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED062093', '车架与悬挂装配', '["悬挂装配"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062094', '车轮与制动装配', '[]', 'METHOD', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),


  ('MED062096', '电缆与仪表装调', '[]', 'METHOD', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062097', '整车下线检查', '["下线检查"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),


  ('MED062163', '装配线平衡配合', '["线平衡配合"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4","WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('TOL062164', '气动与电动工具使用', '["气动工具"]', 'TOOL', NULL, '["JO-1JL3DDXNQ4","WK-77066P81E","WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),


  ('MED062166', '磨合与限速设定', '["限速设定"]', 'METHOD', NULL, '["JO-1JL3DDXNQ4","WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000023]');
COMMIT;

-- [REVIEW] EXP062023 装调岗位经验 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP062099 装调工经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 摩托车发动机装调工（职位码: WK-77066P81E）| 2026-11-29 | 编码区间 SK062100~MED062168 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新10+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('MED062101', '缸头与配气装调', '["配气装调"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062102', '变速与离合装调', '["离合装调"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),


  ('MED062104', '发动机磨合试验', '["磨合试验"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),
  ('MED062105', '密封与渗漏检查', '["渗漏检查"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),


  ('EXP062107', '发动机装调经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立装调发动机2000台以上"}', '["WK-77066P81E"]', 'LLM_GEN', 'SK062004', 3, 2, NULL),
  ('MED062167', '化油器清洗与调整', '["化油器清洗"]', 'METHOD', NULL, '["WK-77066P81E"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),


COMMIT;
-- [REVIEW] EXP062107 发动机装调经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED062108', '成车流水装配', '["流水装配"]', 'METHOD', NULL, '["WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),


  ('MED062110', '燃油与进气装调', '["油路装调"]', 'METHOD', NULL, '["WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000006]'),
  ('MED062111', '紧固扭矩与抽检', '["扭矩抽检"]', 'METHOD', NULL, '["WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),


  ('MED062113', '成车入库检查', '["入库检查"]', 'METHOD', NULL, '["WK-1FJYGWCFL7"]', 'MINED', 'SK062004', 3, 2, '[990000023]'),
  ('EXP062114', '成车装调经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"成车装调返修率持续低于目标"}', '["WK-1FJYGWCFL7"]', 'LLM_GEN', 'SK062004', 3, 2, NULL);


-- [REVIEW] EXP062114 成车装调经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 自行车装配工（职位码: WK-LYD02EGFU）| 2026-11-29 | 编码区间 SK062024~MED062198 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK062024', '两轮车装配工艺认知', '["装配工艺"]', 'SKILL', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000001,990000006]'),

  ('TOL062025', '手工装配与紧固工具', '["装配工具"]', 'TOOL', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),

  ('MED062026', '零部件核对与配料', '["核对配料"]', 'METHOD', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),

  ('MED062027', '装配质量自检', '[]', 'METHOD', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),

  ('MED062028', '车间安全与工位整洁', '["工位整洁"]', 'METHOD', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'STANDARD', 'SK062005', 3, 2, '[990000006]'),
  ('MED062115', '车架与前叉装配', '["前叉装配"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),


  ('MED062117', '刹车系统安装', '[]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062118', '车轮与编圈', '["辐条编圈"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),


  ('MED062120', '紧固复检与调试', '["紧固复检"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062121', '装箱与包装', '["装箱包装"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),


  ('MED062169', '装配工位物料定置', '["物料定置"]', 'METHOD', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062170', '气嘴与脚踏安装', '["气嘴脚踏"]', 'METHOD', NULL, '["WK-LYD02EGFU"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),


  ('MED062176', '标识与铭牌张贴', '["铭牌张贴"]', 'METHOD', NULL, '["WK-LYD02EGFU","WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'STANDARD', 'SK062005', 3, 2, '[990000023]'),
  ('MED062187', '成品库抽检配合', '["库检配合"]', 'METHOD', NULL, '["WK-LYD02EGFU","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),


COMMIT;
-- [REVIEW] EXP062029 装配岗位经验 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP062122 自行车装配经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 电动自行车装配工（职位码: WK-2A8XA2OYAK）| 2026-11-29 | 编码区间 MED062123~MED062186 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED062123', '电池包安装与固定', '["电池安装"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),

  ('MED062124', '电机与控制器安装', '["控制器安装"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),


  ('MED062126', '仪表与灯光安装', '[]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062127', '上电与功能自检', '["上电自检"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),


  ('MED062129', '绝缘与防爆检查', '["绝缘检查"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'STANDARD', 'SK062005', 3, 2, '[990000006]'),
  ('EXP062130', '电动车装配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成电动自行车装配3000台以上"}', '["WK-2A8XA2OYAK"]', 'LLM_GEN', 'SK062005', 3, 2, NULL),


  ('MED062173', '喇叭与防盗器安装', '["防盗器安装"]', 'METHOD', NULL, '["WK-2A8XA2OYAK","JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062174', '电池锁止与钥匙检查', '["电池锁止"]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),


  ('MED062186', '整车称重记录', '[]', 'METHOD', NULL, '["WK-2A8XA2OYAK"]', 'MINED', 'SK062005', 3, 2, '[990000006]');
COMMIT;


-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 自行车与电动自行车装配工（职位码: JO-232XO6JWKY）| 2026-11-29 | 编码区间 MED062131~MED062185 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED062131', '通用装配流程执行', '["通用装配"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),

  ('MED062132', '车型切换装配', '["车型切换"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),

  ('MED062133', '助力系统安装', '["助力安装"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),

  ('MED062134', '刹车与变速调校配合', '["调校配合"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),


  ('MED062136', '物料消耗与补料', '["物料补料"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),
  ('MED062137', '多能工轮岗操作', '["多能操作"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]'),


  ('MED062185', '包装防护与出口装箱', '["出口装箱"]', 'METHOD', NULL, '["JO-232XO6JWKY"]', 'MINED', 'SK062005', 3, 2, '[990000006]');
COMMIT;


-- BATCH: 行业 BOSS-112 摩托车·自行车制造 × 职位 质检员（职位码: LI-2I5L47ICZ）| 2026-11-29 | 编码区间 SK062030~MED062190 | 来源清单 [990000001] 摩托车与两轮车行业岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000023] 摩托车与自行车国家标准体系 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK062030', '两轮车检验规范认知', '["检验规范"]', 'SKILL', NULL, '["LI-2I5L47ICZ"]', 'STANDARD', 'SK062006', 3, 2, '[990000023]'),

  ('TOL062031', '检测工具与量具使用', '["量具使用"]', 'TOOL', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),

  ('MED062032', '不合格品处理流程', '[]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),

  ('MED062033', '质量记录与追溯', '[]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),

  ('MED062139', '来料检验与抽检', '["来料检验"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),

  ('MED062140', '过程巡检', '[]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062141', '成品出货检验', '["出货检验"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000023]'),


  ('MED062143', '尺寸测量与记录', '["尺寸测量"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062144', '检验报告填写', '["检验报告"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),


  ('MED062177', '骑行测试抽检', '["骑行抽检"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000023]'),
  ('MED062178', '制动距离抽测', '["制动抽测"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'STANDARD', 'SK062006', 3, 2, '[990000023]'),


  ('MED062180', '质量数据统计分析', '["质量数据统计"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),
  ('MED062188', '计量器具点检', '["器具点检"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]'),


  ('MED062190', '供应商来料索赔配合', '["索赔配合"]', 'METHOD', NULL, '["LI-2I5L47ICZ"]', 'MINED', 'SK062006', 3, 2, '[990000006]');
COMMIT;


-- [REVIEW] EXP062146 质检经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+摩托车自行车制造JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('EXP480137', '有两轮车平台架构与通用化开发经验', '["两轮车平台开发经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上两轮车平台架构定义并衍生2款以上车型"}', '["HB-14Y4EJZ41H","ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[998300001]'),


  ('EXP480139', '有两轮车路试与可靠性考核经验', '["两轮车路试经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成5000公里以上两轮车路试与可靠性考核"}', '["HB-B1UIH5AG4"]', 'MINED', 'SK062004', 3, 2, '[998300001]'),
  ('EXP480140', '有成车下线检测与调试交验经验', '["成车下线检测经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行成车下线检测与调试交验满1年且一次交验合格率达标"}', '["WK-1FJYGWCFL7","JO-1JL3DDXNQ4"]', 'MINED', 'SK062004', 3, 2, '[998300001]'),


  ('EXP480142', '有两轮车出口认证与海外合规经验', '["两轮车出口认证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上市场两轮车出口认证并满足海外合规要求"}', '["ZL-21S5UIUJXI"]', 'MINED', 'SK062003', 3, 2, '[998300001]');
COMMIT;

-- [REVIEW] EXP480137 有两轮车平台架构与通用化开发经验 待人工复核

-- [REVIEW] EXP480138 有摩托车电喷系统匹配经验 待人工复核

-- [REVIEW] EXP480139 有两轮车路试与可靠性考核经验 待人工复核

-- [REVIEW] EXP480140 有成车下线检测与调试交验经验 待人工复核

-- [REVIEW] EXP480141 有自行车整车装配工艺与工装使用经验 待人工复核

-- [REVIEW] EXP480142 有两轮车出口认证与海外合规经验 待人工复核


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
VALUES
  ('EXP062051', '平台开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个摩电共用平台开发"}', '["ZL-21S5UIUJXI"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),
  ('EXP062072', '综合开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与2个以上车型全流程开发"}', '["51-1NNKK019BY"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),
  ('EXP062079', '国内支持经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"驻厂支持量产车型2款以上"}', '["CZ-47F1X60N5"]', 'LLM_GEN', 'SK062003', 3, 2, NULL),
  ('EXP062023', '装调岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成整车装调1000台以上"}', '["JO-1JL3DDXNQ4","WK-77066P81E","WK-1FJYGWCFL7"]', 'LLM_GEN', 'SK062004', 3, 2, NULL),
  ('EXP062099', '装调工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成整车装调并一次交检合格"}', '["JO-1JL3DDXNQ4"]', 'LLM_GEN', 'SK062004', 3, 2, NULL),
  ('EXP062138', '综合装配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"胜任3个以上工位装配操作"}', '["JO-232XO6JWKY"]', 'LLM_GEN', 'SK062005', 3, 2, NULL),
  ('EXP062034', '质检岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行成车检验1个年度"}', '["LI-2I5L47ICZ"]', 'LLM_GEN', 'SK062006', 3, 2, NULL),
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 11 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
