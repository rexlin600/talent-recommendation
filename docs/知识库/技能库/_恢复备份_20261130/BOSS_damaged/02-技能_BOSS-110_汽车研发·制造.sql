-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-110 汽车研发·制造 技能树 | 2026-11-29 | N4 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK060001~SK090000
-- =============================================================
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK061385 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 行业根+7个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061385', '汽车研发·制造行业技能域', '[]', 'SKILL', NULL, '["51-1XUWNJH4G","51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK061386', '造型车身内外饰域', '[]', 'SKILL', NULL, '["51-1XUWNJH4G","51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'LLM_GEN', 'SK061385', 2, 2, NULL),
  ('SK061387', '底盘动力域', '[]', 'SKILL', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'LLM_GEN', 'SK061385', 2, 2, NULL),
  ('SK061388', '电子电气标定域', '[]', 'SKILL', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'LLM_GEN', 'SK061385', 2, 2, NULL),
  ('SK061389', '仿真与CAE域', '[]', 'SKILL', NULL, '["51-79PISNOEW"]', 'LLM_GEN', 'SK061385', 2, 2, NULL),
  ('SK061390', '制造工艺域', '[]', 'SKILL', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-14GE3JYPX9"]', 'LLM_GEN', 'SK061385', 2, 2, NULL),
  ('SK061391', '质量工程域', '[]', 'SKILL', NULL, '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'LLM_GEN', 'SK061385', 2, 2, NULL),
  ('SK061392', '研发制造管理域', '[]', 'SKILL', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'LLM_GEN', 'SK061385', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK061385 汽车研发·制造行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061386 造型车身内外饰域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061387 底盘动力域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061388 电子电气标定域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061389 仿真与CAE域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061390 制造工艺域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061391 质量工程域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061392 研发制造管理域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车设计工程师（职位码: 51-1XUWNJH4G）| 2026-11-29 | 编码区间 SK061393~MED061682 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061393', '车身结构设计', '["白车身设计"]', 'SKILL', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061394', '内外饰结构设计', '["内外饰设计"]', 'SKILL', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061395', 'CAS面与A面构建', '["A级曲面构建"]', 'SKILL', NULL, '["51-1XUWNJH4G","51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061399', '人机工程与布置校核', '["人机布置校核"]', 'METHOD', NULL, '["51-1XUWNJH4G","ZL-T74LWAN2W","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061400', '零件结构与卡扣设计', '["卡扣设计"]', 'METHOD', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061401', '工程图纸与公差标注', '["公差标注"]', 'METHOD', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061402', '手板与快速验证', '["手板验证"]', 'METHOD', NULL, '["51-1XUWNJH4G","51-N520RRFIJ","FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('EXP061403', '车身开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整跟随1个白车身平台开发"}', '["51-1XUWNJH4G","51-1SC8G0JBO4","51-1TLNA9QCCU"]', 'LLM_GEN', 'SK061386', 3, 2, NULL),
  ('MED061457', '整车方案设计', '[]', 'METHOD', NULL, '["51-1XUWNJH4G"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061458', '零部件选型与匹配', '[]', 'METHOD', NULL, '["51-1XUWNJH4G"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061459', '设计目标书编制', '[]', 'METHOD', NULL, '["51-1XUWNJH4G"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061460', '设计评审组织', '[]', 'METHOD', NULL, '["51-1XUWNJH4G"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061461', '问题分析与整改', '["整改闭环"]', 'METHOD', NULL, '["51-1XUWNJH4G"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061462', '设计验证跟踪', '[]', 'METHOD', NULL, '["51-1XUWNJH4G"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('EXP061463', '整车设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担1个系统的整车设计任务"}', '["51-1XUWNJH4G"]', 'LLM_GEN', 'SK061386', 3, 2, NULL),
  ('MED061679', '断面与截面设计', '["断面设计"]', 'METHOD', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061680', '设计标准与规范应用', '["设计规范"]', 'SKILL', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061681', '供应商图纸会签', '[]', 'METHOD', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061682', '总成件强度计算', '[]', 'METHOD', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061403 车身开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061463 整车设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 车身/造型设计（职位码: 51-1SC8G0JBO4）| 2026-11-29 | 编码区间 SK061396~MED061795 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061396', '造型效果图绘制', '["效果图绘制"]', 'SKILL', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W","FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061397', '油泥模型制作', '["油泥模型"]', 'SKILL', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061398', 'CMF色彩材质设计', '["色彩材质"]', 'SKILL', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061464', '外造型设计', '["外造型"]', 'SKILL', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061465', '内造型设计', '["内造型"]', 'SKILL', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061466', '造型主题与草图', '["造型草图"]', 'SKILL', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061467', '风阻优化造型', '["低风阻造型"]', 'METHOD', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061468', '造型可行性分析', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061469', '竞品造型分析', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('TOL061470', '虚拟评审与渲染', '["渲染评审"]', 'TOOL', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061471', '造型发布管理', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('EXP061472', '造型设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主创完成1个量产车造型"}', '["51-1SC8G0JBO4"]', 'LLM_GEN', 'SK061386', 3, 2, NULL),
  ('MED061683', '造型与工程平衡', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061686', '车窗与玻璃造型配合', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061791', '概念草图与渲染表现', '["草图渲染"]', 'METHOD', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061792', '展车与发布会造型支持', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061794', '内外饰造型协同', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061795', '模型阶段工程输入', '["模型工程输入"]', 'METHOD', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061472 造型设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车造型设计（职位码: ZL-T74LWAN2W）| 2026-11-29 | 编码区间 MED061473~MED061793 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061473', '造型趋势研究', '["趋势研究"]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061474', '品牌设计语言延续', '["设计语言"]', 'SKILL', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061475', '色彩与贴膜方案', '["贴膜方案"]', 'SKILL', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061476', '车轮与细节造型', '["细节造型"]', 'SKILL', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061477', '1:1模型评审', '["模型评审"]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061478', '用户审美调研', '[]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061479', '造型成本意识评估', '[]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061480', '跨部门造型协同', '[]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('EXP061481', '主造型师经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1款车型的外或内造型主检"}', '["ZL-T74LWAN2W"]', 'LLM_GEN', 'SK061386', 3, 2, NULL),
  ('MED061684', '色彩流行趋势研究', '[]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061685', '栅格与灯组造型', '[]', 'SKILL', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061793', '色彩工艺可行性', '[]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061481 主造型师经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车结构工程师（职位码: 51-1TLNA9QCCU）| 2026-11-29 | 编码区间 SK061482~EXP061489 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061482', '白车身刚强度设计', '["车身刚度设计"]', 'SKILL', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061483', '开闭件设计', '["车门设计"]', 'SKILL', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061484', '车身焊接结构设计', '["焊接结构"]', 'METHOD', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061485', '车身防腐结构设计', '["防腐结构"]', 'METHOD', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061486', '密封与防水结构', '["密封结构"]', 'METHOD', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061487', '碰撞传力结构设计', '[]', 'METHOD', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061488', '结构试验验证跟踪', '[]', 'METHOD', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('EXP061489', '车身结构经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个白车身结构设计并量产"}', '["51-1TLNA9QCCU"]', 'LLM_GEN', 'SK061386', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061489 车身结构经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 内外饰工程师（职位码: 51-N520RRFIJ）| 2026-11-29 | 编码区间 SK061490~MED061689 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 23条(新12+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061490', '仪表板设计', '["仪表板"]', 'SKILL', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061491', '门内饰板设计', '["门板设计"]', 'SKILL', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061492', '座椅结构对接', '["座椅配合"]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061493', '外饰件设计', '["前后保险杠设计"]', 'SKILL', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061494', '软装与包覆工艺', '["包覆工艺"]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061495', '气味与VOC控制', '["VOC控制"]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061496', '头部空间校核', '[]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061497', '内外饰装车验证', '[]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('EXP061498', '内外饰开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责1个内饰或外饰系统开发到量产"}', '["51-N520RRFIJ"]', 'LLM_GEN', 'SK061386', 3, 2, NULL),
  ('MED061687', '座椅舒适性配合设计', '[]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061688', '立柱护板与顶棚设计', '[]', 'SKILL', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061689', '外饰感官质量评审', '["感官质量评审"]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061498 内外饰开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 底盘工程师（职位码: 51-1TRQAETRGI）| 2026-11-29 | 编码区间 SK061404~MED061778 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061404', '底盘系统设计', '["底盘设计"]', 'SKILL', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061406', '发动机结构认知', '["发动机构造"]', 'SKILL', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019,990000006]'),
  ('SK061407', '传动系统匹配', '["传动匹配"]', 'SKILL', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061408', '性能目标与验证', '[]', 'METHOD', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061410', '图纸与BOM管理', '[]', 'METHOD', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061411', '供应商技术交流', '[]', 'METHOD', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('EXP061412', '底盘动力开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个底盘或动力总成平台开发"}', '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'LLM_GEN', 'SK061387', 3, 2, NULL),
  ('SK061507', '悬架系统设计', '["悬架设计"]', 'SKILL', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061508', '转向系统设计', '["转向设计"]', 'SKILL', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061509', '制动系统设计', '["制动设计"]', 'SKILL', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061510', '车轮与轮胎匹配', '[]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061511', '底盘K&C调校', '["K&C调校"]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061512', '底盘强度与耐久计算', '[]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061513', '运动件包络校核', '[]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('EXP061514', '底盘调校经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型底盘调校并达标"}', '["51-1TRQAETRGI"]', 'LLM_GEN', 'SK061387', 3, 2, NULL),
  ('MED061691', '悬架硬点设计', '["硬点设计"]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061692', '转向传动几何设计', '["转向几何"]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061693', '电子驻车与线控制动认知', '["线控制动认知"]', 'SKILL', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061694', '摩擦材料与制动匹配', '[]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061778', '悬置硬点与衬套匹配', '["衬套匹配"]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061412 底盘动力开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061514 底盘调校经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 发动机工程师（职位码: 51-PHMRFWMOG）| 2026-11-29 | 编码区间 SK061405~SK061780 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061405', '动力总成集成', '["动力总成"]', 'SKILL', NULL, '["51-PHMRFWMOG","51-2G2GD10MQE","51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061409', '台架试验开发', '[]', 'METHOD', NULL, '["51-PHMRFWMOG","51-2G2GD10MQE","51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061515', '燃烧与热力循环分析', '["燃烧分析"]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061516', '缸体缸盖设计', '["缸体设计"]', 'SKILL', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061517', '进排气系统设计', '["进排气设计"]', 'SKILL', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061518', '冷却与润滑系统设计', '["冷却润滑设计"]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061519', '正时与配气机构设计', '["配气设计"]', 'SKILL', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061520', '发动机NVH控制', '[]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061521', '排放达标设计', '["排放设计"]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'STANDARD', 'SK061387', 3, 2, '[990000002]'),
  ('EXP061522', '发动机开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1款发动机从设计到量产"}', '["51-PHMRFWMOG"]', 'LLM_GEN', 'SK061387', 3, 2, NULL),
  ('MED061695', '增压与进气匹配计算', '["增压匹配"]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061696', '曲柄连杆与平衡设计', '[]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061779', 'EGR与颗粒捕集认知', '["EGR与GPF认知"]', 'SKILL', NULL, '["51-PHMRFWMOG"]', 'STANDARD', 'SK061387', 3, 2, '[990000002]'),
  ('SK061780', '可变气门与增压控制', '["VVT与增压控制"]', 'SKILL', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061522 发动机开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 动力总成工程师（职位码: 51-2G2GD10MQE）| 2026-11-29 | 编码区间 SK061523~SK061783 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061523', '混动系统架构认知', '["混动架构"]', 'SKILL', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061524', '变速器设计认知', '["变速器"]', 'SKILL', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061525', '动力总成悬置设计', '["悬置设计"]', 'METHOD', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061526', '动力总成热管理', '[]', 'METHOD', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061527', '标定需求定义', '[]', 'METHOD', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061528', '动力性经济性开发', '[]', 'METHOD', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061529', '动力总成耐久验证', '[]', 'METHOD', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('EXP061530', '动力总成开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个动力总成项目交付"}', '["51-2G2GD10MQE"]', 'LLM_GEN', 'SK061387', 3, 2, NULL),
  ('SK061697', '混合动力策略认知', '["混动策略"]', 'SKILL', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061698', '动力经济性对标', '[]', 'METHOD', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061782', '混动专用发动机认知', '["混动发动机"]', 'SKILL', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061783', '三电协同控制认知', '[]', 'SKILL', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061530 动力总成开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 发动机匹配工程师（职位码: 51-1W5UBX7TOI）| 2026-11-29 | 编码区间 MED061531~MED061781 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061531', '整车匹配计算', '["匹配计算"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061532', '速比与主减速比匹配', '[]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061533', '进气与排气匹配', '[]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061534', '冷却系统匹配', '[]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061535', '排放与OBD匹配', '["OBD匹配"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'STANDARD', 'SK061387', 3, 2, '[990000002]'),
  ('MED061536', '动力匹配试验', '[]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061537', '标定支持与验证', '[]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('EXP061538', '匹配开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型动力匹配全流程"}', '["51-1W5UBX7TOI"]', 'LLM_GEN', 'SK061387', 3, 2, NULL),
  ('MED061753', '进气歧管与节气门匹配', '["歧管匹配"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061754', '排气背压与消声器匹配', '["背压匹配"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061755', '中冷与散热器匹配', '["中冷匹配"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061781', '摩擦片与热衰退匹配', '["热衰退匹配"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061538 匹配开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 附件系统工程师（职位码: 51-1A7DM9U9P7）| 2026-11-29 | 编码区间 MED061539~MED061800 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061539', '空调系统设计', '["空调设计"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061540', '前端模块设计', '[]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061541', '附件驱动系统设计', '["附件驱动"]', 'SKILL', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061542', '燃油与蒸发系统设计', '["蒸发系统"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061543', '涉水与进气防护', '["涉水防护"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061544', '附件NVH与布置', '["附件布置"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061545', '附件耐久验证', '[]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061546', '热负荷与散热计算', '[]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061699', '鼓包与前围匹配', '["前围匹配"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061700', '进气格栅与开口面积', '[]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061756', '风扇与护风圈匹配', '["风扇匹配"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061757', '发电机与空调功率平衡', '["功率平衡"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061758', '膨胀阀与暖风匹配', '["暖风匹配"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061800', '附件模块平台化', '[]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]');
COMMIT;
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 电气/电器工程师（职位码: 51-GOY59N63E）| 2026-11-29 | 编码区间 SK061413~MED061704 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061413', '线束布置设计', '["线束布置"]', 'SKILL', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061414', '电气负载与保护计算', '[]', 'METHOD', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('SK061415', '电控系统开发', '["电控开发"]', 'SKILL', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('SK061416', '整车标定管理', '["标定管理"]', 'SKILL', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061417', '电气试验验证', '[]', 'METHOD', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061418', '电子件选型与认证认知', '[]', 'METHOD', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('EXP061419', '电气开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个整车电气系统的开发与量产"}', '["51-GOY59N63E","51-21KKUTF63Q"]', 'LLM_GEN', 'SK061388', 3, 2, NULL),
  ('MED061547', '整车配电设计', '["配电设计"]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061548', '接插件与端子选型', '[]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('SK061549', '中央电气盒设计', '["保险丝盒设计"]', 'SKILL', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061550', '电池与发电机匹配', '["电源匹配"]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061551', '线束二维图绘制', '["线束图纸"]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061552', '电磁兼容布置', '["EMC布置"]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061553', '整车电路审核', '[]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('EXP061554', '整车电气经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型全车电气原理与线束开发"}', '["51-GOY59N63E"]', 'LLM_GEN', 'SK061388', 3, 2, NULL),
  ('MED061701', '保险丝与继电器容量核算', '[]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061702', '线束固定与卡槽布置', '[]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061703', '整车用电器清单管理', '["用电器清单"]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061704', '冷启动与低温电气试验', '[]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061419 电气开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061554 整车电气经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车标定工程师（职位码: 51-21KKUTF63Q）| 2026-11-29 | 编码区间 MED061555~MED061708 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061555', '发动机标定', '["标定执行"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061556', '变速器标定', '["TCU标定"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061557', '整车道路标定', '["道路标定"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061558', '三高标定试验', '["三高标定"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061559', '排放与OBD标定', '["排放标定"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'STANDARD', 'SK061388', 3, 2, '[990000002]'),
  ('MED061560', '驾驶性标定评价', '["驾驶性评价"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061561', '标定数据管理', '[]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('TOL061562', '标定上位机工具', '["INCA标定工具"]', 'TOOL', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('EXP061563', '标定开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型动力总成标定并量产"}', '["51-21KKUTF63Q"]', 'LLM_GEN', 'SK061388', 3, 2, NULL),
  ('MED061705', '换挡与踏板标定', '["换挡标定"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061706', '起动与怠速标定', '["怠速标定"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061707', '催化器与氧传感器标定', '[]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061708', '标定版本与发布管理', '[]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061563 标定开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 仿真应用工程师（职位码: 51-79PISNOEW）| 2026-11-29 | 编码区间 MED061420~MED061762 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061420', 'CAE仿真流程管理', '["仿真流程"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061421', '网格划分策略', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061422', '整车多体动力学仿真', '["多体仿真"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061423', '结构静强度分析', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061424', '刚度与模态分析', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061425', '疲劳耐久仿真', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061426', '流场与热仿真', '["流热仿真"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061427', '仿真精度对标', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061428', 'DOE优化分析', '["DOE分析"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061429', '仿真报告与评审', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061430', '多学科优化认知', '["MDO优化"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061431', '材料卡片与参数', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('TOL061432', 'HyperWorks前后处理', '["前后处理软件"]', 'TOOL', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('TOL061433', '仿真集群与HPC', '["HPC计算"]', 'TOOL', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061434', '仿真标准与模板建设', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('EXP061435', 'CAE项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支撑3个以上整车项目的CAE分析"}', '["51-79PISNOEW"]', 'LLM_GEN', 'SK061389', 3, 2, NULL),
  ('MED061759', '碰撞仿真委托与评审', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061760', '外流场与风阻仿真', '["风阻仿真"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061761', '疲劳载荷谱处理', '["载荷谱处理"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061762', '模具成型仿真支持', '["成型仿真"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061435 CAE项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 冲压工艺工程师（职位码: 51-1AW9B7J7MH）| 2026-11-29 | 编码区间 SK061436~MED061742 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061436', '四大工艺规划', '["工艺规划"]', 'SKILL', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061437', '工位节拍与线平衡', '["线平衡"]', 'METHOD', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061438', '工装夹具设计', '[]', 'METHOD', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061439', '工艺验证与试生产', '["试生产"]', 'METHOD', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('SK061440', '车间安全与环境', '["车间安全"]', 'SKILL', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-14GE3JYPX9"]', 'STANDARD', 'SK061390', 3, 2, '[990000006]'),
  ('MED061441', '质量追溯与防错', '["防错追溯"]', 'METHOD', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('EXP061442', '制造工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个车型四大工艺中某工艺的全流程导入"}', '["51-1AW9B7J7MH","51-T37JJI69Z","51-Y1JGQJ6QB"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('MED061564', '冲压工艺方案设计', '["冲压方案"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061565', '拉延与成形分析', '["成形CAE"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061566', '模具结构与维护', '["模具维护"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061567', '材料利用率优化', '[]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061568', '冲压件质量分析', '[]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061569', '试模与调试', '["试模调试"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061570', '冲压设备管理', '[]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('EXP061571', '冲压工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型冲压件全工艺导入"}', '["51-1AW9B7J7MH"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('MED061709', '冲压自动化与搬运', '["冲压自动化"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061710', '模具寿命与修模管理', '["模具寿命管理"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061711', '板料与来料质量', '["板料质量"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('SK061712', '铝板冲压工艺认知', '["铝板冲压"]', 'SKILL', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('SK061741', '开卷与剪切线认知', '["开卷剪切"]', 'SKILL', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061742', '模具研配与合模', '["研配合模"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061442 制造工艺经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061571 冲压工艺经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 焊接工艺工程师（职位码: 51-T37JJI69Z）| 2026-11-29 | 编码区间 MED061572~SK061744 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061572', '焊装工艺方案', '["焊装方案"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061573', '焊接参数与规范', '[]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061574', '焊点强度与检验', '["焊点检验"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('TOL061575', '机器人焊接程序', '["焊接机器人"]', 'TOOL', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061576', '焊装夹具管理', '[]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061577', '焊接变形与精度控制', '["变形控制"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061578', '新材料焊接工艺', '["热成型钢焊接"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('EXP061579', '焊装工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1条焊装线的工艺导入"}', '["51-T37JJI69Z"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('MED061713', '螺柱焊与电阻焊扩展', '["螺柱焊"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061714', '焊装质量抽检', '[]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061743', '点焊工艺参数优化', '["点焊参数优化"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('SK061744', '弧焊与激光焊认知', '["激光焊接"]', 'SKILL', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061579 焊装工艺经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 涂装工艺工程师（职位码: 51-14GE3JYPX9）| 2026-11-29 | 编码区间 MED061580~MED061768 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061580', '涂装工艺流程设计', '["涂装流程"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061581', '前处理与电泳', '["电泳工艺"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('TOL061582', '喷涂机器人程序', '["喷涂机器人"]', 'TOOL', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061583', '涂料与材料管理', '[]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061584', '膜厚与外观质量', '["膜厚控制"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061585', '涂装环保与VOC治理', '["VOC治理"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061586', '涂装缺陷分析与解决', '["涂装缺陷"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('EXP061587', '涂装工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理涂装车间1个年度并稳定达标"}', '["51-14GE3JYPX9"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('MED061715', '涂装送风与温湿度控制', '["温湿度控制"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061716', 'PVC与底涂防护', '["PVC底涂"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061745', '中涂与色漆工艺', '["中涂色漆"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061746', '清漆与罩光工艺', '["清漆罩光"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061766', '阳极电泳与UF液管理', '["UF液管理"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061767', '打磨与点修补', '["点修补"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061768', '涂装能耗与天然气管理', '["涂装能耗"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061587 涂装工艺经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 总装工程师（职位码: 51-Y1JGQJ6QB）| 2026-11-29 | 编码区间 MED061588~MED061748 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061588', '总装工艺设计', '["总装工艺"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061589', '装配顺序与工位设计', '["工位设计"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061590', '拧紧与扭矩管理', '["扭矩管理"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061591', '液体加注工艺', '["液体加注"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061592', '下线检测与淋雨试验', '["下线检测"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061593', '内饰装配流程', '[]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061594', '底盘合装工艺', '["底盘合装"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('EXP061595', '总装工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型总装工艺导入并爬坡"}', '["51-Y1JGQJ6QB"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('MED061717', '总装线速与爬坡管理', '["线速管理"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061718', '选装件与配置装配', '["选装件装配"]', 'METHOD', NULL, '["51-Y1JGQJ6QB","51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061747', '注液与油品管理', '["油品管理"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061748', '车轮与轮胎装配', '["车轮装配"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061595 总装工艺经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车装配工艺工程师（职位码: 51-10NME54TL8）| 2026-11-29 | 编码区间 MED061596~MED061750 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061596', '装配BOM与配置', '["装配BOM"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061597', '工时定额与标准', '["工时定额"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061598', '装配防错设计', '[]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061599', '上线与下线管理', '[]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061600', '工艺文件编制', '[]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061601', '现场工艺问题处理', '["现场问题"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061602', '新车型导入支持', '["新车型导入"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('EXP061603', '装配工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支持3个以上车型在产线顺利导入"}', '["51-10NME54TL8"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('MED061719', '工位器具与物流配送', '["工位器具"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061720', 'SPS与成套供货', '["成套供货"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061749', '内饰线与合装线衔接', '["线体衔接"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061750', '爬坡产能提升计划', '["产能爬坡"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061603 装配工艺经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 商用车装调工（职位码: WK-UK6FNL4JZ）| 2026-11-29 | 编码区间 SK061604~MED061806 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061604', '整车装配作业', '["整车装配"]', 'SKILL', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006,990000019]'),
  ('MED061605', '气路与气制动装调', '["气路装调"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061606', '电气装调与检查', '["电气装调"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061607', '故障排查与调试', '[]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061608', '润滑与油液加注', '["油液加注"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('TOL061609', '装调工具使用', '[]', 'TOOL', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061610', '整车调试与路试', '["调试路试"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('EXP061611', '装调作业经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成整车装调500台以上"}', '["WK-UK6FNL4JZ"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('MED061721', '货箱与上装装配', '["上装装配"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061751', '整车下线评审', '["下线评审"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061752', '整车气密与淋雨复检', '["气密淋雨"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061804', '气制动管路密封检测', '["气路密封检测"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061805', '商用车桥与悬架装调', '["车桥装调"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061806', '驾驶室翻转与锁止机构', '["驾驶室装调"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]');
COMMIT;
-- [REVIEW] EXP061611 装调作业经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车质量工程师（职位码: 51-WD9L2CEDT）| 2026-11-29 | 编码区间 SK061443~MED061724 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061443', 'IATF16949体系应用', '["16949体系"]', 'SKILL', NULL, '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000020]'),
  ('MED061444', 'PPAP提交与批准', '["PPAP"]', 'METHOD', NULL, '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000021]'),
  ('MED061445', 'MSA测量系统分析', '["MSA分析"]', 'METHOD', NULL, '["51-WD9L2CEDT","51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000006,990000020]'),
  ('MED061446', '8D问题解决方法', '["8D报告"]', 'METHOD', NULL, '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000020]'),
  ('MED061447', '控制计划编制', '[]', 'METHOD', NULL, '["51-WD9L2CEDT","51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000021]'),
  ('MED061448', '质量成本分析', '[]', 'METHOD', NULL, '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('EXP061449', '质量体系经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"通过1次完整的16949认证或复审"}', '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'LLM_GEN', 'SK061391', 3, 2, NULL),
  ('MED061612', '整车质量目标管理', '["质量目标"]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061613', '市场质量问题分析', '["市场质量"]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061614', '可靠性与耐久评价', '[]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061615', '审核与体系检查', '["内审外审"]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'STANDARD', 'SK061391', 3, 2, '[990000020]'),
  ('MED061616', '缺陷分级与标准', '["缺陷分级"]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061617', '质量报告与例会', '[]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061618', '整车质量攻关', '[]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('EXP061619', '整车质量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支撑1个车型通过量产质量门"}', '["51-WD9L2CEDT"]', 'LLM_GEN', 'SK061391', 3, 2, NULL),
  ('MED061722', '市场故障与三包判定', '["三包判定"]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'STANDARD', 'SK061391', 3, 2, '[990000006,990000002]'),
  ('MED061723', '可靠性试验联动质量', '[]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061724', '质量指标看板', '[]', 'METHOD', NULL, '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061449 质量体系经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061619 整车质量经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 前期质量工程师（职位码: 51-MQU7TDZ45）| 2026-11-29 | 编码区间 MED061620~MED061785 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061620', '设计质量评审参与', '[]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061621', '供应商前期质量管理', '["供应商先期质量"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'STANDARD', 'SK061391', 3, 2, '[990000021,990000020]'),
  ('MED061622', '特殊特性管理', '["特殊特性"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'STANDARD', 'SK061391', 3, 2, '[990000020]'),
  ('MED061623', 'DFMEA与PFMEA衔接', '["FMEA衔接"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'STANDARD', 'SK061391', 3, 2, '[990000020]'),
  ('MED061624', '尺寸链与公差分配', '["公差分配"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061625', '试制质量问题跟踪', '[]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061626', '质量门推进', '[]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('EXP061627', '前期质量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程参与1个车型前期质量策划"}', '["51-MQU7TDZ45"]', 'LLM_GEN', 'SK061391', 3, 2, NULL),
  ('MED061725', '量产爬坡质量保障', '["爬坡质量"]', 'METHOD', NULL, '["51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061763', '设计验证计划DVP协同', '["DVP协同"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061764', '量产件与样件一致性', '["样件一致性"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061784', '前期质量门评审组织', '[]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061785', '定点评审与质量协议', '["定点评审"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000021]');
COMMIT;
-- [REVIEW] EXP061627 前期质量经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 过程质量工程师（职位码: 51-2DIH8ZGXV0）| 2026-11-29 | 编码区间 MED061628~MED061727 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061628', '过程审核VDA6.3', '["VDA6.3审核"]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000022]'),
  ('MED061629', '工序能力研究', '["工序能力"]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000006]'),
  ('MED061630', '防错与追溯执行', '[]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061631', '现场质量问题处理', '["现场质量"]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061632', '返工与让步放行管理', '["让步放行"]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061633', '工艺变更质量确认', '[]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061634', '产线质量例会', '[]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('EXP061635', '过程质量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责1条产线过程质量1年以上"}', '["51-2DIH8ZGXV0"]', 'LLM_GEN', 'SK061391', 3, 2, NULL),
  ('MED061726', '客户端口沟通与会议', '["客户会议"]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061727', '端到端质量追溯演练', '[]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061635 过程质量经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 客户质量工程师（职位码: 51-2Q5VEIUV3G）| 2026-11-29 | 编码区间 MED061455~MED061812 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061455', '生产KPI管理', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G","51-1OK633HQKN","58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('EXP061456', '制造管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理1个车间或制造领域2年以上"}', '["51-2Q5VEIUV3G","58-CKEZGW5QB","58-Y5EHME5LF"]', 'LLM_GEN', 'SK061392', 3, 2, NULL),
  ('MED061636', '客户投诉响应', '["客诉响应"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061637', '现场支持与整改', '["客户现场支持"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061638', '顾客特殊要求CQI', '["CQI审核"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'STANDARD', 'SK061391', 3, 2, '[990000021]'),
  ('MED061639', '交付质量跟踪', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061640', '客户满意度与评分', '["顾客评分"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061641', '8D对外提交', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'STANDARD', 'SK061391', 3, 2, '[990000020]'),
  ('MED061642', '质量协议与赔偿', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('EXP061643', '客户质量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"对接过2家以上主机厂客户质量"}', '["51-2Q5VEIUV3G"]', 'LLM_GEN', 'SK061391', 3, 2, NULL),
  ('MED061728', '研发项目组合管理', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061729', '技术评审委员会组织', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061730', '竞品拆解与技术分析', '["竞品拆解"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061731', '制造技术与工艺决策', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061808', '客户质量KPI与报告', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061809', '客户审核与拜访计划', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061810', '问题预防与经验库', '["质量经验库"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061812', '客户端质量门对接', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061456 制造管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061643 客户质量经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 研发总监/部长/专家（职位码: 51-1OK633HQKN）| 2026-11-29 | 编码区间 MED061450~MED061799 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061450', '生产计划与排产', '["排产管理"]', 'METHOD', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('SK061451', '精益生产管理', '["精益生产"]', 'SKILL', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('SK061452', '安全生产管理', '["安全生产"]', 'SKILL', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'STANDARD', 'SK061392', 3, 2, '[990000006]'),
  ('MED061453', '设备管理TPM', '["TPM管理"]', 'METHOD', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061454', '人员管理与培训', '["人员培训"]', 'METHOD', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061644', '研发战略与规划', '["研发规划"]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061645', '技术路线决策', '["技术决策"]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061646', '研发预算与资源', '[]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('SK061647', '平台化与模块化战略', '["平台化战略"]', 'SKILL', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061648', '技术合作与产学研', '["产学研合作"]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061649', '研发流程与门径管理', '["门径管理"]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('EXP061650', '研发管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带领50人以上研发团队并交付整车或平台"}', '["51-1OK633HQKN"]', 'LLM_GEN', 'SK061392', 3, 2, NULL),
  ('MED061796', '研发人才梯队建设', '[]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061797', '研发质量文化建设', '[]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061798', '跨基地研发协同', '[]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061799', '研发降本与VA VE', '["VA与VE降本"]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061650 研发管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 生产管理（职位码: 58-CKEZGW5QB）| 2026-11-29 | 编码区间 MED061651~MED061765 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061651', '生产计划执行跟踪', '["计划跟踪"]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061652', '产能与瓶颈管理', '["瓶颈管理"]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061653', '物料齐套与拉动', '["物料拉动"]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061654', '生产异常处理', '[]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061655', '产销协同', '[]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061656', '质量与交付平衡', '[]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061657', '班组管理与考核', '[]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('EXP061658', '生产管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"统筹1个工厂或车间的生产运营"}', '["58-CKEZGW5QB"]', 'LLM_GEN', 'SK061392', 3, 2, NULL),
  ('MED061732', '月度产销平衡会', '["产销平衡会"]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061733', '工装与产能投资评估', '[]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061734', '多车间协同调度', '[]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061765', '月末盘点与在制品管理', '["在制品管理"]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061658 生产管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 车间主任（职位码: 58-Y5EHME5LF）| 2026-11-29 | 编码区间 MED061659~MED061787 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061659', '车间日常运营', '[]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061660', '车间质量推进', '[]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061661', '安全与消防演练', '["消防演练"]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061662', '多能工培养', '[]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061663', '物料与线边管理', '["线边管理"]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('EXP061664', '车间管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理车间2年以上并稳定交付"}', '["58-Y5EHME5LF"]', 'LLM_GEN', 'SK061392', 3, 2, NULL),
  ('MED061735', '停线与复工管理', '["停线管理"]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061736', '车间成本与能耗管理', '["能耗管理"]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061786', '交车区与看板管理', '["交车看板"]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061787', '车间技能矩阵管理', '["技能矩阵"]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]');
COMMIT;
-- [REVIEW] EXP061664 车间管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 机修（职位码: GG-JJUXYI3I5）| 2026-11-29 | 编码区间 SK061665~MED061803 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061665', '机械设备维修', '["机修作业"]', 'SKILL', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061666', '液压与气动维修', '["液压气动维修"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061667', '电气故障检修', '["电气检修"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061668', '预防性维护执行', '["预防维护"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('SK061669', '焊接与钳工作业', '["钳工作业"]', 'SKILL', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('EXP061670', '机修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立处理产线设备故障300次以上"}', '["GG-JJUXYI3I5"]', 'LLM_GEN', 'SK061392', 3, 2, NULL),
  ('MED061737', '液压站与润滑系统维护', '[]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061738', '起重与搬运设备维护', '[]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061774', '设备润滑与油品更换', '["设备润滑"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061775', '轴承与传动件更换', '["传动件更换"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061776', '泵与风机维修', '["泵阀维修"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061777', '设备档案与维修记录', '["设备档案"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061801', '空压机与储气筒维保', '["气源设备维保"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061802', '行车与天车维护', '["天车维护"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061803', '焊机与涂装线设备维护', '[]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]');
COMMIT;
-- [REVIEW] EXP061670 机修经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 电工（职位码: 51-151NUHZBLH）| 2026-11-29 | 编码区间 MED061671~MED061811 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061671', '供配电系统维护', '["供配电维护"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061672', '电机与变频器维修', '["变频器维修"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061673', 'PLC程序基础', '["PLC编程"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('SK061674', '电气安全作业', '["电工安全"]', 'SKILL', NULL, '["51-151NUHZBLH"]', 'STANDARD', 'SK061392', 3, 2, '[990000006]'),
  ('MED061675', '照明与插座回路', '[]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061676', '自动化设备电气维护', '["自动化维护"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061677', '电气图纸与布线', '["电气布线"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('EXP061678', '电工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"持证上岗且独立值守2年以上"}', '["51-151NUHZBLH"]', 'LLM_GEN', 'SK061392', 3, 2, NULL),
  ('MED061739', '高压与变压器巡检', '["高压巡检"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061740', '无功补偿与功率因数', '["功率因数管理"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061769', '动力配电柜维护', '["配电柜维护"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061770', '接地与防雷检测', '["防雷检测"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061771', '电气预防性试验配合', '["预防性试验"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'STANDARD', 'SK061392', 3, 2, '[990000006]'),
  ('MED061772', '临时用电与动火配合', '[]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061773', '能源计量与节能建议', '["节能建议"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061807', '计量器具检定管理', '["计量检定"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061811', '防火防爆与危化品管理', '["危化品管理"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'STANDARD', 'SK061392', 3, 2, '[990000006]');
COMMIT;
-- [REVIEW] EXP061678 电工经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车设计（职位码: FJ-1AQ2CV8YJG）| 2026-11-29 | 编码区间 MED061499~MED061790 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061499', '车辆总成图绘制', '["总成图绘制"]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061500', '机械传动原理应用', '["传动原理"]', 'SKILL', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061501', '三维装配干涉检查', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061502', '工程制图规范', '["制图标准"]', 'SKILL', NULL, '["FJ-1AQ2CV8YJG"]', 'STANDARD', 'SK061386', 3, 2, '[990000006]'),
  ('MED061503', '设计计算书编制', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061504', '标准件选型', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061505', '图纸版本管理', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061506', '样件试制配合', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061690', '机械制图与标注检查', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061788', '底盘部件装配训练', '["底盘部件认知"]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061789', '总成装配顺序规划', '["装配顺序规划"]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061790', '试制件装调配合', '["试制装调"]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061390', 3, 2, '[990000019]');
COMMIT;
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车研发制造JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480123~EXP480130 | 来源清单 [998300001] | 覆盖: 造型车身内外饰/底盘动力/电子电气标定/仿真CAE/制造工艺/质量工程/研发制造管理 7 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量33条中22条无行业限定通用词(EXP061472/061481/061419/061563/061435/061442/061571/061579/061587/061595/061603/061611/061449/061627/061635/061643/061456/061650/061658/061664/061670/061678)已列违规清单
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480123', '有整车造型主题与CAS面评审经验', '["整车造型评审经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导2轮以上整车造型主题与CAS面评审"}', '["ZL-T74LWAN2W","FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[998300001]'),
  ('EXP480124', '有车身焊装夹具与尺寸链管理经验', '["焊装夹具尺寸链经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上车型焊装夹具方案与尺寸链管理"}', '["51-T37JJI69Z","51-1TLNA9QCCU"]', 'MINED', 'SK061390', 3, 2, '[998300001]'),
  ('EXP480125', '有动力总成标定与排放耐久验证经验', '["动力总成标定经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上机型标定与排放耐久验证并达标"}', '["51-1W5UBX7TOI","51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[998300001]'),
  ('EXP480126', '有整车V字开发流程与门禁交付经验', '["V字开发流程经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"按V字流程管理1个以上整车开发项目并通过各门禁"}', '["51-1OK633HQKN","51-2G2GD10MQE"]', 'MINED', 'SK061392', 3, 2, '[998300001]'),
  ('EXP480127', '有整车IPT与EOL下线检测经验', '["整车下线检测经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行整车IPT或EOL下线检测流程满1年且漏检率达标"}', '["51-WD9L2CEDT","51-Y1JGQJ6QB"]', 'MINED', 'SK061391', 3, 2, '[998300001]'),
  ('EXP480128', '有冲压模具调试与产线爬坡经验', '["冲压模具调试经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导3套以上冲压模具调试并支持产线爬坡量产"}', '["51-1AW9B7J7MH","51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[998300001]'),
  ('EXP480129', '有整车CAE与试验对标闭环经验', '["CAE试验对标经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型CAE与实车试验对标并闭环模型"}', '["51-79PISNOEW","51-1TLNA9QCCU"]', 'MINED', 'SK061389', 3, 2, '[998300001]'),
  ('EXP480130', '有整车电器架构与线束设计经验', '["整车线束设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上车型电器架构定义与线束设计"}', '["51-GOY59N63E","51-1A7DM9U9P7"]', 'MINED', 'SK061388', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480123 有整车造型主题与CAS面评审经验 待人工复核
-- [REVIEW] EXP480124 有车身焊装夹具与尺寸链管理经验 待人工复核
-- [REVIEW] EXP480125 有动力总成标定与排放耐久验证经验 待人工复核
-- [REVIEW] EXP480126 有整车V字开发流程与门禁交付经验 待人工复核
-- [REVIEW] EXP480127 有整车IPT与EOL下线检测经验 待人工复核
-- [REVIEW] EXP480128 有冲压模具调试与产线爬坡经验 待人工复核
-- [REVIEW] EXP480129 有整车CAE与试验对标闭环经验 待人工复核
-- [REVIEW] EXP480130 有整车电器架构与线束设计经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-110 汽车研发·制造 技能树 | 2026-11-29 | N4 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK060001~SK090000

-- =============================================================

-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK061385 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 行业根+7个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK061386', '造型车身内外饰域', '[]', 'SKILL', NULL, '["51-1XUWNJH4G","51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'LLM_GEN', 'SK061385', 2, 2, NULL),
  ('SK061387', '底盘动力域', '[]', 'SKILL', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'LLM_GEN', 'SK061385', 2, 2, NULL),


  ('SK061389', '仿真与CAE域', '[]', 'SKILL', NULL, '["51-79PISNOEW"]', 'LLM_GEN', 'SK061385', 2, 2, NULL),
  ('SK061390', '制造工艺域', '[]', 'SKILL', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-14GE3JYPX9"]', 'LLM_GEN', 'SK061385', 2, 2, NULL),


  ('SK061392', '研发制造管理域', '[]', 'SKILL', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'LLM_GEN', 'SK061385', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK061386 造型车身内外饰域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061387 底盘动力域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061388 电子电气标定域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061389 仿真与CAE域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061390 制造工艺域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061391 质量工程域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061392 研发制造管理域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车设计工程师（职位码: 51-1XUWNJH4G）| 2026-11-29 | 编码区间 SK061393~MED061682 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK061393', '车身结构设计', '["白车身设计"]', 'SKILL', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('SK061394', '内外饰结构设计', '["内外饰设计"]', 'SKILL', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('SK061395', 'CAS面与A面构建', '["A级曲面构建"]', 'SKILL', NULL, '["51-1XUWNJH4G","51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061399', '人机工程与布置校核', '["人机布置校核"]', 'METHOD', NULL, '["51-1XUWNJH4G","ZL-T74LWAN2W","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061401', '工程图纸与公差标注', '["公差标注"]', 'METHOD', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061402', '手板与快速验证', '["手板验证"]', 'METHOD', NULL, '["51-1XUWNJH4G","51-N520RRFIJ","FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061457', '整车方案设计', '[]', 'METHOD', NULL, '["51-1XUWNJH4G"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061458', '零部件选型与匹配', '[]', 'METHOD', NULL, '["51-1XUWNJH4G"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061460', '设计评审组织', '[]', 'METHOD', NULL, '["51-1XUWNJH4G"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061461', '问题分析与整改', '["整改闭环"]', 'METHOD', NULL, '["51-1XUWNJH4G"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('EXP061463', '整车设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担1个系统的整车设计任务"}', '["51-1XUWNJH4G"]', 'LLM_GEN', 'SK061386', 3, 2, NULL),
  ('MED061679', '断面与截面设计', '["断面设计"]', 'METHOD', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061681', '供应商图纸会签', '[]', 'METHOD', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061682', '总成件强度计算', '[]', 'METHOD', NULL, '["51-1XUWNJH4G","51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]');


-- [REVIEW] EXP061403 车身开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061463 整车设计经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK061396', '造型效果图绘制', '["效果图绘制"]', 'SKILL', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W","FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('SK061398', 'CMF色彩材质设计', '["色彩材质"]', 'SKILL', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W","51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061464', '外造型设计', '["外造型"]', 'SKILL', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('SK061466', '造型主题与草图', '["造型草图"]', 'SKILL', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061467', '风阻优化造型', '["低风阻造型"]', 'METHOD', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061468', '造型可行性分析', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061469', '竞品造型分析', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('TOL061470', '虚拟评审与渲染', '["渲染评审"]', 'TOOL', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061471', '造型发布管理', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061683', '造型与工程平衡', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061686', '车窗与玻璃造型配合', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061791', '概念草图与渲染表现', '["草图渲染"]', 'METHOD', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061792', '展车与发布会造型支持', '[]', 'METHOD', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061795', '模型阶段工程输入', '["模型工程输入"]', 'METHOD', NULL, '["51-1SC8G0JBO4","ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]');
COMMIT;


-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车造型设计（职位码: ZL-T74LWAN2W）| 2026-11-29 | 编码区间 MED061473~MED061793 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK061474', '品牌设计语言延续', '["设计语言"]', 'SKILL', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061475', '色彩与贴膜方案', '["贴膜方案"]', 'SKILL', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061477', '1:1模型评审', '["模型评审"]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061478', '用户审美调研', '[]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061480', '跨部门造型协同', '[]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061684', '色彩流行趋势研究', '[]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061793', '色彩工艺可行性', '[]', 'METHOD', NULL, '["ZL-T74LWAN2W"]', 'MINED', 'SK061386', 3, 2, '[990000019]');
COMMIT;


-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车结构工程师（职位码: 51-1TLNA9QCCU）| 2026-11-29 | 编码区间 SK061482~EXP061489 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK061482', '白车身刚强度设计', '["车身刚度设计"]', 'SKILL', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('SK061483', '开闭件设计', '["车门设计"]', 'SKILL', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061484', '车身焊接结构设计', '["焊接结构"]', 'METHOD', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061485', '车身防腐结构设计', '["防腐结构"]', 'METHOD', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061487', '碰撞传力结构设计', '[]', 'METHOD', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('MED061488', '结构试验验证跟踪', '[]', 'METHOD', NULL, '["51-1TLNA9QCCU"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


COMMIT;
-- [REVIEW] EXP061489 车身结构经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK061490', '仪表板设计', '["仪表板"]', 'SKILL', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061492', '座椅结构对接', '["座椅配合"]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061493', '外饰件设计', '["前后保险杠设计"]', 'SKILL', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('MED061495', '气味与VOC控制', '["VOC控制"]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061496', '头部空间校核', '[]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061497', '内外饰装车验证', '[]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('EXP061498', '内外饰开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责1个内饰或外饰系统开发到量产"}', '["51-N520RRFIJ"]', 'LLM_GEN', 'SK061386', 3, 2, NULL),

  ('MED061687', '座椅舒适性配合设计', '[]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('SK061688', '立柱护板与顶棚设计', '[]', 'SKILL', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061689', '外饰感官质量评审', '["感官质量评审"]', 'METHOD', NULL, '["51-N520RRFIJ"]', 'MINED', 'SK061386', 3, 2, '[990000019]');

COMMIT;
-- [REVIEW] EXP061498 内外饰开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK061404', '底盘系统设计', '["底盘设计"]', 'SKILL', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('SK061407', '传动系统匹配', '["传动匹配"]', 'SKILL', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061408', '性能目标与验证', '[]', 'METHOD', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('MED061411', '供应商技术交流', '[]', 'METHOD', NULL, '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('EXP061412', '底盘动力开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个底盘或动力总成平台开发"}', '["51-1TRQAETRGI","51-PHMRFWMOG","51-2G2GD10MQE"]', 'LLM_GEN', 'SK061387', 3, 2, NULL),

  ('SK061507', '悬架系统设计', '["悬架设计"]', 'SKILL', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('SK061508', '转向系统设计', '["转向设计"]', 'SKILL', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('SK061509', '制动系统设计', '["制动设计"]', 'SKILL', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061510', '车轮与轮胎匹配', '[]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061511', '底盘K&C调校', '["K&C调校"]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061512', '底盘强度与耐久计算', '[]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061513', '运动件包络校核', '[]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('MED061691', '悬架硬点设计', '["硬点设计"]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061692', '转向传动几何设计', '["转向几何"]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('MED061694', '摩擦材料与制动匹配', '[]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061778', '悬置硬点与衬套匹配', '["衬套匹配"]', 'METHOD', NULL, '["51-1TRQAETRGI"]', 'MINED', 'SK061387', 3, 2, '[990000019]');


-- [REVIEW] EXP061412 底盘动力开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061514 底盘调校经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK061405', '动力总成集成', '["动力总成"]', 'SKILL', NULL, '["51-PHMRFWMOG","51-2G2GD10MQE","51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('MED061515', '燃烧与热力循环分析', '["燃烧分析"]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('SK061516', '缸体缸盖设计', '["缸体设计"]', 'SKILL', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('SK061517', '进排气系统设计', '["进排气设计"]', 'SKILL', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061518', '冷却与润滑系统设计', '["冷却润滑设计"]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('SK061519', '正时与配气机构设计', '["配气设计"]', 'SKILL', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061520', '发动机NVH控制', '[]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061521', '排放达标设计', '["排放设计"]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'STANDARD', 'SK061387', 3, 2, '[990000002]'),

  ('EXP061522', '发动机开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1款发动机从设计到量产"}', '["51-PHMRFWMOG"]', 'LLM_GEN', 'SK061387', 3, 2, NULL),
  ('MED061695', '增压与进气匹配计算', '["增压匹配"]', 'METHOD', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('SK061779', 'EGR与颗粒捕集认知', '["EGR与GPF认知"]', 'SKILL', NULL, '["51-PHMRFWMOG"]', 'STANDARD', 'SK061387', 3, 2, '[990000002]'),
  ('SK061780', '可变气门与增压控制', '["VVT与增压控制"]', 'SKILL', NULL, '["51-PHMRFWMOG"]', 'MINED', 'SK061387', 3, 2, '[990000019]');


-- [REVIEW] EXP061522 发动机开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 动力总成工程师（职位码: 51-2G2GD10MQE）| 2026-11-29 | 编码区间 SK061523~SK061783 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK061523', '混动系统架构认知', '["混动架构"]', 'SKILL', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061524', '变速器设计认知', '["变速器"]', 'SKILL', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('MED061526', '动力总成热管理', '[]', 'METHOD', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061527', '标定需求定义', '[]', 'METHOD', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('MED061529', '动力总成耐久验证', '[]', 'METHOD', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('EXP061530', '动力总成开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个动力总成项目交付"}', '["51-2G2GD10MQE"]', 'LLM_GEN', 'SK061387', 3, 2, NULL),


  ('MED061698', '动力经济性对标', '[]', 'METHOD', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('SK061782', '混动专用发动机认知', '["混动发动机"]', 'SKILL', NULL, '["51-2G2GD10MQE"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


COMMIT;
-- [REVIEW] EXP061530 动力总成开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('MED061531', '整车匹配计算', '["匹配计算"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061532', '速比与主减速比匹配', '[]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061533', '进气与排气匹配', '[]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061534', '冷却系统匹配', '[]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061535', '排放与OBD匹配', '["OBD匹配"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'STANDARD', 'SK061387', 3, 2, '[990000002]'),

  ('MED061536', '动力匹配试验', '[]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061537', '标定支持与验证', '[]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('EXP061538', '匹配开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型动力匹配全流程"}', '["51-1W5UBX7TOI"]', 'LLM_GEN', 'SK061387', 3, 2, NULL),
  ('MED061753', '进气歧管与节气门匹配', '["歧管匹配"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('MED061755', '中冷与散热器匹配', '["中冷匹配"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061781', '摩擦片与热衰退匹配', '["热衰退匹配"]', 'METHOD', NULL, '["51-1W5UBX7TOI"]', 'MINED', 'SK061387', 3, 2, '[990000019]');


-- [REVIEW] EXP061538 匹配开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 附件系统工程师（职位码: 51-1A7DM9U9P7）| 2026-11-29 | 编码区间 MED061539~MED061800 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED061539', '空调系统设计', '["空调设计"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061540', '前端模块设计', '[]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('MED061542', '燃油与蒸发系统设计', '["蒸发系统"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061543', '涉水与进气防护', '["涉水防护"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('MED061545', '附件耐久验证', '[]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),
  ('MED061546', '热负荷与散热计算', '[]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),


  ('MED061700', '进气格栅与开口面积', '[]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061756', '风扇与护风圈匹配', '["风扇匹配"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061757', '发电机与空调功率平衡', '["功率平衡"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061758', '膨胀阀与暖风匹配', '["暖风匹配"]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]'),

  ('MED061800', '附件模块平台化', '[]', 'METHOD', NULL, '["51-1A7DM9U9P7"]', 'MINED', 'SK061387', 3, 2, '[990000019]');

COMMIT;

-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 电气/电器工程师（职位码: 51-GOY59N63E）| 2026-11-29 | 编码区间 SK061413~MED061704 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK061413', '线束布置设计', '["线束布置"]', 'SKILL', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),


  ('SK061415', '电控系统开发', '["电控开发"]', 'SKILL', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('SK061416', '整车标定管理', '["标定管理"]', 'SKILL', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),


  ('MED061418', '电子件选型与认证认知', '[]', 'METHOD', NULL, '["51-GOY59N63E","51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061547', '整车配电设计', '["配电设计"]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),


  ('SK061549', '中央电气盒设计', '["保险丝盒设计"]', 'SKILL', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061550', '电池与发电机匹配', '["电源匹配"]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),


  ('MED061552', '电磁兼容布置', '["EMC布置"]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061553', '整车电路审核', '[]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),


  ('MED061701', '保险丝与继电器容量核算', '[]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),

  ('MED061702', '线束固定与卡槽布置', '[]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),

  ('MED061703', '整车用电器清单管理', '["用电器清单"]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),

  ('MED061704', '冷启动与低温电气试验', '[]', 'METHOD', NULL, '["51-GOY59N63E"]', 'MINED', 'SK061388', 3, 2, '[990000019]');

COMMIT;

-- [REVIEW] EXP061419 电气开发经验 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP061554 整车电气经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车标定工程师（职位码: 51-21KKUTF63Q）| 2026-11-29 | 编码区间 MED061555~MED061708 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED061556', '变速器标定', '["TCU标定"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061557', '整车道路标定', '["道路标定"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),


  ('MED061559', '排放与OBD标定', '["排放标定"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'STANDARD', 'SK061388', 3, 2, '[990000002]'),
  ('MED061560', '驾驶性标定评价', '["驾驶性评价"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),


  ('TOL061562', '标定上位机工具', '["INCA标定工具"]', 'TOOL', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061705', '换挡与踏板标定', '["换挡标定"]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),


  ('MED061707', '催化器与氧传感器标定', '[]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]'),
  ('MED061708', '标定版本与发布管理', '[]', 'METHOD', NULL, '["51-21KKUTF63Q"]', 'MINED', 'SK061388', 3, 2, '[990000019]');


-- [REVIEW] EXP061563 标定开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 仿真应用工程师（职位码: 51-79PISNOEW）| 2026-11-29 | 编码区间 MED061420~MED061762 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061420', 'CAE仿真流程管理', '["仿真流程"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),

  ('MED061421', '网格划分策略', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061422', '整车多体动力学仿真', '["多体仿真"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),


  ('MED061424', '刚度与模态分析', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061425', '疲劳耐久仿真', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),


  ('MED061427', '仿真精度对标', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061428', 'DOE优化分析', '["DOE分析"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),


  ('MED061430', '多学科优化认知', '["MDO优化"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061431', '材料卡片与参数', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),


  ('TOL061433', '仿真集群与HPC', '["HPC计算"]', 'TOOL', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061434', '仿真标准与模板建设', '[]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),


  ('MED061760', '外流场与风阻仿真', '["风阻仿真"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),
  ('MED061761', '疲劳载荷谱处理', '["载荷谱处理"]', 'METHOD', NULL, '["51-79PISNOEW"]', 'MINED', 'SK061389', 3, 2, '[990000019]'),


COMMIT;
-- [REVIEW] EXP061435 CAE项目经验 | LLM_GEN 待人工补充来源


START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK061436', '四大工艺规划', '["工艺规划"]', 'SKILL', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061437', '工位节拍与线平衡', '["线平衡"]', 'METHOD', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061438', '工装夹具设计', '[]', 'METHOD', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061439', '工艺验证与试生产', '["试生产"]', 'METHOD', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061441', '质量追溯与防错', '["防错追溯"]', 'METHOD', NULL, '["51-1AW9B7J7MH","51-T37JJI69Z","51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061564', '冲压工艺方案设计', '["冲压方案"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061566', '模具结构与维护', '["模具维护"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061567', '材料利用率优化', '[]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061569', '试模与调试', '["试模调试"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061570', '冲压设备管理', '[]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061710', '模具寿命与修模管理', '["模具寿命管理"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061711', '板料与来料质量', '["板料质量"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('SK061741', '开卷与剪切线认知', '["开卷剪切"]', 'SKILL', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061742', '模具研配与合模', '["研配合模"]', 'METHOD', NULL, '["51-1AW9B7J7MH"]', 'MINED', 'SK061390', 3, 2, '[990000019]');


-- [REVIEW] EXP061442 制造工艺经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061571 冲压工艺经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061572', '焊装工艺方案', '["焊装方案"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061574', '焊点强度与检验', '["焊点检验"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('TOL061575', '机器人焊接程序', '["焊接机器人"]', 'TOOL', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061576', '焊装夹具管理', '[]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061577', '焊接变形与精度控制', '["变形控制"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061578', '新材料焊接工艺', '["热成型钢焊接"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061713', '螺柱焊与电阻焊扩展', '["螺柱焊"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061714', '焊装质量抽检', '[]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061743', '点焊工艺参数优化', '["点焊参数优化"]', 'METHOD', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('SK061744', '弧焊与激光焊认知', '["激光焊接"]', 'SKILL', NULL, '["51-T37JJI69Z"]', 'MINED', 'SK061390', 3, 2, '[990000019]');
COMMIT;


-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 涂装工艺工程师（职位码: 51-14GE3JYPX9）| 2026-11-29 | 编码区间 MED061580~MED061768 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED061581', '前处理与电泳', '["电泳工艺"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('TOL061582', '喷涂机器人程序', '["喷涂机器人"]', 'TOOL', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061584', '膜厚与外观质量', '["膜厚控制"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061585', '涂装环保与VOC治理', '["VOC治理"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061715', '涂装送风与温湿度控制', '["温湿度控制"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061716', 'PVC与底涂防护', '["PVC底涂"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061746', '清漆与罩光工艺', '["清漆罩光"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061766', '阳极电泳与UF液管理', '["UF液管理"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061767', '打磨与点修补', '["点修补"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061768', '涂装能耗与天然气管理', '["涂装能耗"]', 'METHOD', NULL, '["51-14GE3JYPX9"]', 'MINED', 'SK061390', 3, 2, '[990000019]');

COMMIT;

-- [REVIEW] EXP061587 涂装工艺经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 总装工程师（职位码: 51-Y1JGQJ6QB）| 2026-11-29 | 编码区间 MED061588~MED061748 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061588', '总装工艺设计', '["总装工艺"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061590', '拧紧与扭矩管理', '["扭矩管理"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061591', '液体加注工艺', '["液体加注"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061593', '内饰装配流程', '[]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061594', '底盘合装工艺', '["底盘合装"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061718', '选装件与配置装配', '["选装件装配"]', 'METHOD', NULL, '["51-Y1JGQJ6QB","51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061747', '注液与油品管理', '["油品管理"]', 'METHOD', NULL, '["51-Y1JGQJ6QB"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


COMMIT;
-- [REVIEW] EXP061595 总装工艺经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061596', '装配BOM与配置', '["装配BOM"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061598', '装配防错设计', '[]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061599', '上线与下线管理', '[]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),


  ('MED061601', '现场工艺问题处理', '["现场问题"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),
  ('MED061602', '新车型导入支持', '["新车型导入"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061719', '工位器具与物流配送', '["工位器具"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061720', 'SPS与成套供货', '["成套供货"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061749', '内饰线与合装线衔接', '["线体衔接"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061750', '爬坡产能提升计划', '["产能爬坡"]', 'METHOD', NULL, '["51-10NME54TL8"]', 'MINED', 'SK061390', 3, 2, '[990000019]');

COMMIT;

-- [REVIEW] EXP061603 装配工艺经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 商用车装调工（职位码: WK-UK6FNL4JZ）| 2026-11-29 | 编码区间 SK061604~MED061806 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK061604', '整车装配作业', '["整车装配"]', 'SKILL', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006,990000019]'),
  ('MED061605', '气路与气制动装调', '["气路装调"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),


  ('MED061607', '故障排查与调试', '[]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061608', '润滑与油液加注', '["油液加注"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),


  ('MED061610', '整车调试与路试', '["调试路试"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061721', '货箱与上装装配', '["上装装配"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),


  ('MED061752', '整车气密与淋雨复检', '["气密淋雨"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),
  ('MED061804', '气制动管路密封检测', '["气路密封检测"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]'),


  ('MED061806', '驾驶室翻转与锁止机构', '["驾驶室装调"]', 'METHOD', NULL, '["WK-UK6FNL4JZ"]', 'MINED', 'SK061390', 3, 2, '[990000006]');
COMMIT;


-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车质量工程师（职位码: 51-WD9L2CEDT）| 2026-11-29 | 编码区间 SK061443~MED061724 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED061444', 'PPAP提交与批准', '["PPAP"]', 'METHOD', NULL, '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000021]'),
  ('MED061445', 'MSA测量系统分析', '["MSA分析"]', 'METHOD', NULL, '["51-WD9L2CEDT","51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000006,990000020]'),


  ('MED061447', '控制计划编制', '[]', 'METHOD', NULL, '["51-WD9L2CEDT","51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000021]'),

  ('MED061448', '质量成本分析', '[]', 'METHOD', NULL, '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061612', '整车质量目标管理', '["质量目标"]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061613', '市场质量问题分析', '["市场质量"]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061614', '可靠性与耐久评价', '[]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061615', '审核与体系检查', '["内审外审"]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'STANDARD', 'SK061391', 3, 2, '[990000020]'),

  ('MED061616', '缺陷分级与标准', '["缺陷分级"]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061617', '质量报告与例会', '[]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061618', '整车质量攻关', '[]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('EXP061619', '整车质量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支撑1个车型通过量产质量门"}', '["51-WD9L2CEDT"]', 'LLM_GEN', 'SK061391', 3, 2, NULL),


  ('MED061723', '可靠性试验联动质量', '[]', 'METHOD', NULL, '["51-WD9L2CEDT"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061724', '质量指标看板', '[]', 'METHOD', NULL, '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]');


-- [REVIEW] EXP061449 质量体系经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061619 整车质量经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061620', '设计质量评审参与', '[]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),


  ('MED061622', '特殊特性管理', '["特殊特性"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'STANDARD', 'SK061391', 3, 2, '[990000020]'),
  ('MED061623', 'DFMEA与PFMEA衔接', '["FMEA衔接"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'STANDARD', 'SK061391', 3, 2, '[990000020]'),

  ('MED061624', '尺寸链与公差分配', '["公差分配"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061625', '试制质量问题跟踪', '[]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061626', '质量门推进', '[]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061725', '量产爬坡质量保障', '["爬坡质量"]', 'METHOD', NULL, '["51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061763', '设计验证计划DVP协同', '["DVP协同"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061764', '量产件与样件一致性', '["样件一致性"]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061784', '前期质量门评审组织', '[]', 'METHOD', NULL, '["51-MQU7TDZ45"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),


COMMIT;
-- [REVIEW] EXP061627 前期质量经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061628', '过程审核VDA6.3', '["VDA6.3审核"]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'STANDARD', 'SK061391', 3, 2, '[990000022]'),


  ('MED061630', '防错与追溯执行', '[]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061631', '现场质量问题处理', '["现场质量"]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),


  ('MED061633', '工艺变更质量确认', '[]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061634', '产线质量例会', '[]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),


  ('MED061727', '端到端质量追溯演练', '[]', 'METHOD', NULL, '["51-2DIH8ZGXV0"]', 'MINED', 'SK061391', 3, 2, '[990000019]');
COMMIT;


-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 客户质量工程师（职位码: 51-2Q5VEIUV3G）| 2026-11-29 | 编码区间 MED061455~MED061812 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061455', '生产KPI管理', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G","51-1OK633HQKN","58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),

  ('MED061636', '客户投诉响应', '["客诉响应"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061637', '现场支持与整改', '["客户现场支持"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),

  ('MED061638', '顾客特殊要求CQI', '["CQI审核"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'STANDARD', 'SK061391', 3, 2, '[990000021]'),


  ('MED061640', '客户满意度与评分', '["顾客评分"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061641', '8D对外提交', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'STANDARD', 'SK061391', 3, 2, '[990000020]'),


  ('MED061728', '研发项目组合管理', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061729', '技术评审委员会组织', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),


  ('MED061731', '制造技术与工艺决策', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061808', '客户质量KPI与报告', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),


  ('MED061810', '问题预防与经验库', '["质量经验库"]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]'),
  ('MED061812', '客户端质量门对接', '[]', 'METHOD', NULL, '["51-2Q5VEIUV3G"]', 'MINED', 'SK061391', 3, 2, '[990000019]');


-- [REVIEW] EXP061456 制造管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061643 客户质量经验 | LLM_GEN 待人工补充来源


START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061450', '生产计划与排产', '["排产管理"]', 'METHOD', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),

  ('SK061451', '精益生产管理', '["精益生产"]', 'SKILL', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),

  ('SK061452', '安全生产管理', '["安全生产"]', 'SKILL', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'STANDARD', 'SK061392', 3, 2, '[990000006]'),

  ('MED061453', '设备管理TPM', '["TPM管理"]', 'METHOD', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061454', '人员管理与培训', '["人员培训"]', 'METHOD', NULL, '["51-1OK633HQKN","58-CKEZGW5QB","58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),


  ('MED061645', '技术路线决策', '["技术决策"]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061646', '研发预算与资源', '[]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),


  ('MED061648', '技术合作与产学研', '["产学研合作"]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061649', '研发流程与门径管理', '["门径管理"]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),


  ('MED061797', '研发质量文化建设', '[]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061798', '跨基地研发协同', '[]', 'METHOD', NULL, '["51-1OK633HQKN"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),


COMMIT;
-- [REVIEW] EXP061650 研发管理经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061651', '生产计划执行跟踪', '["计划跟踪"]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),

  ('MED061652', '产能与瓶颈管理', '["瓶颈管理"]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),

  ('MED061653', '物料齐套与拉动', '["物料拉动"]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),

  ('MED061654', '生产异常处理', '[]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),

  ('MED061655', '产销协同', '[]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),


  ('MED061657', '班组管理与考核', '[]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061732', '月度产销平衡会', '["产销平衡会"]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),


  ('MED061734', '多车间协同调度', '[]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061765', '月末盘点与在制品管理', '["在制品管理"]', 'METHOD', NULL, '["58-CKEZGW5QB"]', 'MINED', 'SK061392', 3, 2, '[990000019]');


-- [REVIEW] EXP061658 生产管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 车间主任（职位码: 58-Y5EHME5LF）| 2026-11-29 | 编码区间 MED061659~MED061787 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED061659', '车间日常运营', '[]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061660', '车间质量推进', '[]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),


  ('MED061662', '多能工培养', '[]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('MED061663', '物料与线边管理', '["线边管理"]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),


  ('MED061736', '车间成本与能耗管理', '["能耗管理"]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),

  ('MED061786', '交车区与看板管理', '["交车看板"]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),

  ('MED061787', '车间技能矩阵管理', '["技能矩阵"]', 'METHOD', NULL, '["58-Y5EHME5LF"]', 'MINED', 'SK061392', 3, 2, '[990000019]');

COMMIT;

-- [REVIEW] EXP061664 车间管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 机修（职位码: GG-JJUXYI3I5）| 2026-11-29 | 编码区间 SK061665~MED061803 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK061665', '机械设备维修', '["机修作业"]', 'SKILL', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061666', '液压与气动维修', '["液压气动维修"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),


  ('MED061668', '预防性维护执行', '["预防维护"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000019]'),
  ('SK061669', '焊接与钳工作业', '["钳工作业"]', 'SKILL', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),


  ('MED061738', '起重与搬运设备维护', '[]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061774', '设备润滑与油品更换', '["设备润滑"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),


  ('MED061776', '泵与风机维修', '["泵阀维修"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061777', '设备档案与维修记录', '["设备档案"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),


  ('MED061802', '行车与天车维护', '["天车维护"]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061803', '焊机与涂装线设备维护', '[]', 'METHOD', NULL, '["GG-JJUXYI3I5"]', 'MINED', 'SK061392', 3, 2, '[990000006]');


-- [REVIEW] EXP061670 机修经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 电工（职位码: 51-151NUHZBLH）| 2026-11-29 | 编码区间 MED061671~MED061811 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED061671', '供配电系统维护', '["供配电维护"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061672', '电机与变频器维修', '["变频器维修"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),

  ('MED061673', 'PLC程序基础', '["PLC编程"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),

  ('SK061674', '电气安全作业', '["电工安全"]', 'SKILL', NULL, '["51-151NUHZBLH"]', 'STANDARD', 'SK061392', 3, 2, '[990000006]'),

  ('MED061675', '照明与插座回路', '[]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),

  ('MED061676', '自动化设备电气维护', '["自动化维护"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),

  ('MED061677', '电气图纸与布线', '["电气布线"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),

  ('MED061739', '高压与变压器巡检', '["高压巡检"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),

  ('MED061740', '无功补偿与功率因数', '["功率因数管理"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),

  ('MED061769', '动力配电柜维护', '["配电柜维护"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),


  ('MED061771', '电气预防性试验配合', '["预防性试验"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'STANDARD', 'SK061392', 3, 2, '[990000006]'),
  ('MED061772', '临时用电与动火配合', '[]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),


  ('MED061807', '计量器具检定管理', '["计量检定"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'MINED', 'SK061392', 3, 2, '[990000006]'),
  ('MED061811', '防火防爆与危化品管理', '["危化品管理"]', 'METHOD', NULL, '["51-151NUHZBLH"]', 'STANDARD', 'SK061392', 3, 2, '[990000006]');


-- [REVIEW] EXP061678 电工经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 职位 汽车设计（职位码: FJ-1AQ2CV8YJG）| 2026-11-29 | 编码区间 MED061499~MED061790 | 来源清单 [990000019] 汽车研发与制造岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000020] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组IATF | https://www.iatfglobaloversight.org/ [990000021] APQP与PPAP参考手册 | AIAG | https://www.aiag.org/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ [990000022] VDA6.3 过程审核参考 | 德国汽车工业协会VDA | https://www.vda.de/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED061499', '车辆总成图绘制', '["总成图绘制"]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),
  ('SK061500', '机械传动原理应用', '["传动原理"]', 'SKILL', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),


  ('SK061502', '工程制图规范', '["制图标准"]', 'SKILL', NULL, '["FJ-1AQ2CV8YJG"]', 'STANDARD', 'SK061386', 3, 2, '[990000006]'),
  ('MED061503', '设计计算书编制', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061504', '标准件选型', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061505', '图纸版本管理', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061506', '样件试制配合', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061690', '机械制图与标注检查', '[]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[990000019]'),

  ('MED061788', '底盘部件装配训练', '["底盘部件认知"]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061789', '总成装配顺序规划', '["装配顺序规划"]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061390', 3, 2, '[990000019]'),

  ('MED061790', '试制件装调配合', '["试制装调"]', 'METHOD', NULL, '["FJ-1AQ2CV8YJG"]', 'MINED', 'SK061390', 3, 2, '[990000019]');


-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车研发制造JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-110 汽车研发·制造 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480123~EXP480130 | 来源清单 [998300001] | 覆盖: 造型车身内外饰/底盘动力/电子电气标定/仿真CAE/制造工艺/质量工程/研发制造管理 7 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量33条中22条无行业限定通用词(EXP061472/061481/061419/061563/061435/061442/061571/061579/061587/061595/061603/061611/061449/061627/061635/061643/061456/061650/061658/061664/061670/061678)已列违规清单


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('EXP480123', '有整车造型主题与CAS面评审经验', '["整车造型评审经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导2轮以上整车造型主题与CAS面评审"}', '["ZL-T74LWAN2W","FJ-1AQ2CV8YJG"]', 'MINED', 'SK061386', 3, 2, '[998300001]'),
  ('EXP480124', '有车身焊装夹具与尺寸链管理经验', '["焊装夹具尺寸链经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上车型焊装夹具方案与尺寸链管理"}', '["51-T37JJI69Z","51-1TLNA9QCCU"]', 'MINED', 'SK061390', 3, 2, '[998300001]'),


  ('EXP480126', '有整车V字开发流程与门禁交付经验', '["V字开发流程经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"按V字流程管理1个以上整车开发项目并通过各门禁"}', '["51-1OK633HQKN","51-2G2GD10MQE"]', 'MINED', 'SK061392', 3, 2, '[998300001]'),
  ('EXP480127', '有整车IPT与EOL下线检测经验', '["整车下线检测经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行整车IPT或EOL下线检测流程满1年且漏检率达标"}', '["51-WD9L2CEDT","51-Y1JGQJ6QB"]', 'MINED', 'SK061391', 3, 2, '[998300001]'),


  ('EXP480129', '有整车CAE与试验对标闭环经验', '["CAE试验对标经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个以上车型CAE与实车试验对标并闭环模型"}', '["51-79PISNOEW","51-1TLNA9QCCU"]', 'MINED', 'SK061389', 3, 2, '[998300001]'),

  ('EXP480130', '有整车电器架构与线束设计经验', '["整车线束设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个以上车型电器架构定义与线束设计"}', '["51-GOY59N63E","51-1A7DM9U9P7"]', 'MINED', 'SK061388', 3, 2, '[998300001]');

COMMIT;

-- [REVIEW] EXP480123 有整车造型主题与CAS面评审经验 待人工复核

-- [REVIEW] EXP480124 有车身焊装夹具与尺寸链管理经验 待人工复核

-- [REVIEW] EXP480125 有动力总成标定与排放耐久验证经验 待人工复核

-- [REVIEW] EXP480126 有整车V字开发流程与门禁交付经验 待人工复核

-- [REVIEW] EXP480127 有整车IPT与EOL下线检测经验 待人工复核
-- [REVIEW] EXP480128 有冲压模具调试与产线爬坡经验 待人工复核


-- [REVIEW] EXP480130 有整车电器架构与线束设计经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
  ('EXP061472', '造型设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主创完成1个量产车造型"}', '["51-1SC8G0JBO4"]', 'LLM_GEN', 'SK061386', 3, 2, NULL),
  ('EXP061481', '主造型师经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1款车型的外或内造型主检"}', '["ZL-T74LWAN2W"]', 'LLM_GEN', 'SK061386', 3, 2, NULL),
  ('EXP061563', '标定开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型动力总成标定并量产"}', '["51-21KKUTF63Q"]', 'LLM_GEN', 'SK061388', 3, 2, NULL),
  ('EXP061435', 'CAE项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支撑3个以上整车项目的CAE分析"}', '["51-79PISNOEW"]', 'LLM_GEN', 'SK061389', 3, 2, NULL),
  ('EXP061571', '冲压工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型冲压件全工艺导入"}', '["51-1AW9B7J7MH"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('EXP061579', '焊装工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1条焊装线的工艺导入"}', '["51-T37JJI69Z"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('EXP061595', '总装工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成1个车型总装工艺导入并爬坡"}', '["51-Y1JGQJ6QB"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('EXP061603', '装配工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支持3个以上车型在产线顺利导入"}', '["51-10NME54TL8"]', 'LLM_GEN', 'SK061390', 3, 2, NULL),
  ('EXP061449', '质量体系经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"通过1次完整的16949认证或复审"}', '["51-WD9L2CEDT","51-MQU7TDZ45","51-2DIH8ZGXV0"]', 'LLM_GEN', 'SK061391', 3, 2, NULL),
  ('EXP061627', '前期质量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程参与1个车型前期质量策划"}', '["51-MQU7TDZ45"]', 'LLM_GEN', 'SK061391', 3, 2, NULL),
  ('EXP061456', '制造管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理1个车间或制造领域2年以上"}', '["51-2Q5VEIUV3G","58-CKEZGW5QB","58-Y5EHME5LF"]', 'LLM_GEN', 'SK061392', 3, 2, NULL),
  ('EXP061643', '客户质量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"对接过2家以上主机厂客户质量"}', '["51-2Q5VEIUV3G"]', 'LLM_GEN', 'SK061391', 3, 2, NULL),
  ('EXP061658', '生产管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"统筹1个工厂或车间的生产运营"}', '["58-CKEZGW5QB"]', 'LLM_GEN', 'SK061392', 3, 2, NULL),
  ('EXP061664', '车间管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理车间2年以上并稳定交付"}', '["58-Y5EHME5LF"]', 'LLM_GEN', 'SK061392', 3, 2, NULL),
  ('EXP061678', '电工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"持证上岗且独立值守2年以上"}', '["51-151NUHZBLH"]', 'LLM_GEN', 'SK061392', 3, 2, NULL);
COMMIT;
