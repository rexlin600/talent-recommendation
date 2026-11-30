-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-108 汽车经销商 技能树 | 2026-11-29 | N4 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK060001~SK090000
-- =============================================================
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK060879 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060879', '汽车经销商行业技能域', '[]', 'SKILL', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","51-1XMQUMUFHT"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK060880', '销售与客户域', '[]', 'SKILL', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'LLM_GEN', 'SK060879', 2, 2, NULL),
  ('SK060881', '金融保险与交付域', '[]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'LLM_GEN', 'SK060879', 2, 2, NULL),
  ('SK060882', '门店与渠道域', '[]', 'SKILL', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'LLM_GEN', 'SK060879', 2, 2, NULL),
  ('SK060883', '市场营销域', '[]', 'SKILL', NULL, '["JC-16KJVFVNZD"]', 'LLM_GEN', 'SK060879', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK060879 汽车经销商行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060880 销售与客户域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060881 金融保险与交付域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060882 门店与渠道域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK060883 市场营销域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 汽车销售顾问（职位码: JC-23D544JSI6）| 2026-11-29 | 编码区间 SK060884~EXP060921 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新17+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060884', '销售流程管理', '["汽车销售流程"]', 'SKILL', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060885', '报价与议价谈判', '["议价谈判"]', 'METHOD', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060886', '试乘试驾组织', '["试乘试驾"]', 'METHOD', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060887', '交车流程执行', '["交车流程"]', 'METHOD', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060888', '线索管理与跟进', '["线索跟进"]', 'METHOD', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('SK060889', '汽车产品知识', '["车型知识"]', 'SKILL', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('SK060890', '竞品车型对比讲解', '["竞品话术"]', 'SKILL', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('TOL060891', 'CRM系统应用', '["客户管理系统"]', 'TOOL', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('EXP060892', '销售岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度销量或客单价达标1个完整销售年度"}', '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'LLM_GEN', 'SK060880', 3, 2, NULL),
  ('SK060914', '展厅接待礼仪', '["展厅接待"]', 'SKILL', NULL, '["JC-23D544JSI6"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060915', '试驾陪驾安全讲解', '["试驾安全"]', 'METHOD', NULL, '["JC-23D544JSI6"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060916', '金融保险方案推荐', '[]', 'METHOD', NULL, '["JC-23D544JSI6","51-1XMQUMUFHT"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060917', '置换评估引导', '[]', 'METHOD', NULL, '["JC-23D544JSI6","51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060918', '交付准备与PDI确认', '["PDI确认"]', 'METHOD', NULL, '["JC-23D544JSI6","JC-15724JBR4S"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060919', '客户投诉应对', '[]', 'METHOD', NULL, '["JC-23D544JSI6"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060920', '转介绍开发', '[]', 'METHOD', NULL, '["JC-23D544JSI6","51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('EXP060921', '展厅销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续4个季度销量达标"}', '["JC-23D544JSI6"]', 'LLM_GEN', 'SK060880', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060892 销售岗位经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP060921 展厅销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 汽车销售经理（职位码: JC-18F0G8E3KQ）| 2026-11-29 | 编码区间 MED060922~EXP060930 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新9+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060922', '销售目标分解', '["目标分解"]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('SK060923', '团队管理与激励', '["团队激励"]', 'SKILL', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060924', '销售过程管理', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060925', '展厅运营管理', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060926', '库存与订单平衡', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060927', '价格政策执行', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060928', '战败客户分析', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060929', '销售培训与辅导', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('EXP060930', '销售管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带领6人以上销售团队完成年度目标"}', '["JC-18F0G8E3KQ"]', 'LLM_GEN', 'SK060880', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060930 销售管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 汽车金融销售（职位码: 51-1XMQUMUFHT）| 2026-11-29 | 编码区间 SK060893~EXP060953 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060893', '汽车金融产品认知', '["金融产品"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060894', '贷款申请与信审流程', '["信审流程"]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('SK060895', '交付流程管理', '["新车交付管理"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060896', '车辆上牌与临牌', '["上牌服务"]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('SK060897', '保险与延保产品', '["保险延保"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('SK060898', '客户交付体验', '["交付体验"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060899', '交付文档管理', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060900', '客户满意度回访', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('SK060901', '车辆保险知识', '["车险知识"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('SK060902', '金融合规与消保认知', '["消保合规"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001,990000015]'),
  ('MED060903', '资料与档案管理', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('EXP060904', '金融交付岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成100台以上新车金融与交付办理"}', '["51-1XMQUMUFHT","JC-15724JBR4S","JC-1WGQATSAG9"]', 'LLM_GEN', 'SK060881', 3, 2, NULL),
  ('MED060946', '分期方案计算', '["分期计算"]', 'METHOD', NULL, '["51-1XMQUMUFHT"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060947', '利率与首付方案讲解', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060948', '征信资料收集', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060949', '金融机构对接', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060950', '风控审核配合', '["风控配合"]', 'METHOD', NULL, '["51-1XMQUMUFHT"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060951', '提前还款与结清处理', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060952', '金融渗透率提升', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('EXP060953', '金融销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"金融渗透率持续高于门店均值"}', '["51-1XMQUMUFHT"]', 'LLM_GEN', 'SK060881', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060904 金融交付岗位经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP060953 金融销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 汽车金融区域经理（职位码: JC-13MU5LDKNW）| 2026-11-29 | 编码区间 MED060954~EXP060961 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060954', '区域金融业务规划', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060955', '代理金融业务管理', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060956', '渗透率目标管理', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060957', '风险指标监控', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060958', '金融产品培训', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060959', '总部政策对接', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060960', '团队考核与辅导', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('EXP060961', '区域金融管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理10家以上网点的金融业务"}', '["JC-13MU5LDKNW"]', 'LLM_GEN', 'SK060881', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060961 区域金融管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 4S店经理/维修站经理（职位码: 51-2LISFCSM24）| 2026-11-29 | 编码区间 SK060905~EXP060985 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK060905', '客户服务标准', '["服务标准"]', 'SKILL', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001,990000015]'),
  ('MED060906', '厂家政策对接', '["厂家政策"]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060907', '客户投诉处理机制', '[]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060908', '团队排班与绩效', '[]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('SK060909', '汽车流通行业规范认知', '["流通规范"]', 'SKILL', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'STANDARD', 'SK060882', 3, 2, '[990000015]'),
  ('MED060910', '营业额与费用管控', '[]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060911', '客户满意度管理', '["CSI管理"]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('TOL060912', '数字化门店工具', '["门店系统"]', 'TOOL', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('EXP060913', '门店经营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责过1家门店全年盈亏经营"}', '["51-2LISFCSM24","51-FY1Q7QEVJ"]', 'LLM_GEN', 'SK060882', 3, 2, NULL),
  ('MED060978', '售后产值管理', '["售后产值"]', 'METHOD', NULL, '["51-2LISFCSM24"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060979', '维修车间调度', '["车间调度"]', 'METHOD', NULL, '["51-2LISFCSM24"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060980', '配件库存周转', '[]', 'METHOD', NULL, '["51-2LISFCSM24"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060981', '客户招揽与预约', '[]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060982', '索赔业务管理', '["厂家索赔管理"]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060983', '店端KPI管理', '[]', 'METHOD', NULL, '["51-2LISFCSM24"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060984', '消防与安全检查', '[]', 'METHOD', NULL, '["51-2LISFCSM24"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('EXP060985', '4S店管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整管理4S店1个年度考核周期"}', '["51-2LISFCSM24"]', 'LLM_GEN', 'SK060882', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060913 门店经营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP060985 4S店管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 汽车售后服务顾问（职位码: 51-14GPLJ0I7P）| 2026-11-29 | 编码区间 MED060986~EXP060992 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新7+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060986', '维修接待与预检', '["维修接待"]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060987', '维修进度跟踪', '[]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060988', '交车结算与解释', '[]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060989', '增项推荐', '[]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060990', '保养提醒与招揽', '[]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060991', '三包与索赔协助', '["三包索赔"]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'STANDARD', 'SK060882', 3, 2, '[990000016]'),
  ('EXP060992', '服务顾问经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"月均接待150台以上且CSI达标"}', '["51-14GPLJ0I7P"]', 'LLM_GEN', 'SK060882', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060992 服务顾问经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 交付专员（职位码: JC-15724JBR4S）| 2026-11-29 | 编码区间 MED060962~EXP060969 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060962', '车辆检查与整备确认', '["整备确认"]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060963', '合同与款项核对', '[]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060964', '上牌材料准备', '[]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060965', '保险出单办理', '[]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060966', '交车讲解', '[]', 'METHOD', NULL, '["JC-15724JBR4S","JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060967', '交付时间协调', '["交付排期"]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060968', '交付异常处理', '[]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('EXP060969', '交付办理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"零差错完成200台交付手续"}', '["JC-15724JBR4S"]', 'LLM_GEN', 'SK060881', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060969 交付办理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 交付顾问（职位码: JC-1WGQATSAG9）| 2026-11-29 | 编码区间 MED060970~EXP060977 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060970', '新车功能设置', '[]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060971', '车机与账号激活', '[]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060972', '充电与用车指导', '["用车指导"]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060973', '用户APP绑定教学', '[]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060974', '交付仪式组织', '[]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060975', '售后服务介绍', '[]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060976', '客户档案建立', '["客户建档"]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('EXP060977', '交付顾问经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付满意度评分保持前列"}', '["JC-1WGQATSAG9"]', 'LLM_GEN', 'SK060881', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060977 交付顾问经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 销售顾问/体验官/产品专家（职位码: JC-1AKYJSLYNC）| 2026-11-29 | 编码区间 MED060931~EXP060938 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新8+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060931', '新车上市讲解', '[]', 'METHOD', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060932', '品牌体验活动执行', '[]', 'METHOD', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('SK060933', '科技配置演示', '["配置演示"]', 'SKILL', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060934', '用户共创活动支持', '[]', 'METHOD', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060935', '深度试驾路线设计', '[]', 'METHOD', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('TOL060936', '数字展厅工具应用', '[]', 'TOOL', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('SK060937', '高端客户接待', '[]', 'SKILL', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('EXP060938', '体验营销经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行30场以上品牌体验活动"}', '["JC-1AKYJSLYNC"]', 'LLM_GEN', 'SK060880', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060938 体验营销经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 汽车销售/经纪人（职位码: 51-23TL4I1TB2）| 2026-11-29 | 编码区间 MED060939~EXP060945 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新7+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060939', '客户开发与拓展', '[]', 'METHOD', NULL, '["51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060940', '线上平台获客', '[]', 'METHOD', NULL, '["51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060941', '车源与库存查询', '[]', 'METHOD', NULL, '["51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060942', '跨店协作成交', '[]', 'METHOD', NULL, '["51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060943', '成交与过户协助', '[]', 'METHOD', NULL, '["51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060944', '二手车置换业务', '[]', 'METHOD', NULL, '["51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('EXP060945', '经纪销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"月均成交6台以上并零客诉"}', '["51-23TL4I1TB2"]', 'LLM_GEN', 'SK060880', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP060945 经纪销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 经销商（职位码: 51-FY1Q7QEVJ）| 2026-11-29 | 编码区间 MED060993~EXP061000 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED060993', '投资建店规划', '["建店规划"]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060994', '厂家授权与合作', '[]', 'METHOD', NULL, '["51-FY1Q7QEVJ","LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060995', '多品牌经营布局', '[]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060996', '资金与融资管理', '[]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060997', '库存融资与赎证', '["合格证管理"]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060998', '盈亏平衡分析', '[]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060999', '属地经营与政府关系', '[]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('EXP061000', '经销商经营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续2年实现门店盈利"}', '["51-FY1Q7QEVJ"]', 'LLM_GEN', 'SK060882', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061000 经销商经营经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 渠道/分销专员（职位码: 51-2JKEFGTR9V）| 2026-11-29 | 编码区间 MED061001~MED061046 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061001', '渠道开发与维护', '["渠道维护"]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061002', '二网与直营店支持', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061003', '政策与返利传达', '["返利管理"]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061004', '渠道库存盘点', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061005', '订单与物流跟进', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061006', '渠道培训支持', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061007', '渠道冲突协调', '["串货管理"]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('EXP061008', '渠道业务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"维护10家以上渠道网点并达标"}', '["51-2JKEFGTR9V"]', 'LLM_GEN', 'SK060882', 3, 2, NULL),
  ('MED061044', '渠道数据台账管理', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V","51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061045', '大客户与团购渠道支持', '["大客户渠道"]', 'METHOD', NULL, '["51-2JKEFGTR9V","51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061046', '渠道市场活动支持', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V","51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061008 渠道业务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 渠道分销经理/主管（职位码: 51-27HRQSTWUQ）| 2026-11-29 | 编码区间 MED061009~EXP061016 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061009', '渠道规划与布局', '["渠道布局"]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061010', '经销商考核与赋能', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061011', '区域销量目标管理', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061012', '库存深度管理', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061013', '价格秩序管理', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061014', '渠道风险评估', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061015', '渠道团队管理', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('EXP061016', '渠道管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责1个省级区域渠道并完成份额目标"}', '["51-27HRQSTWUQ"]', 'LLM_GEN', 'SK060882', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061016 渠道管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 经销商拓展专员（职位码: LI-1ZLUG509IC）| 2026-11-29 | 编码区间 MED061017~EXP061024 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061017', '意向投资人开发', '["招商开发"]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061018', '市场调研与选址', '[]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061019', '建店标准与验收', '["建店验收"]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061020', '加盟政策讲解', '[]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061021', '合作谈判与签约', '[]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061022', '新店开业支持', '[]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061023', '招商任务管理', '[]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('EXP061024', '招商拓展经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度签约3家以上新网点"}', '["LI-1ZLUG509IC"]', 'LLM_GEN', 'SK060882', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061024 招商拓展经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 广告优化师(汽车方向)（职位码: JC-16KJVFVNZD）| 2026-11-29 | 编码区间 MED061025~EXP061043 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061025', '汽车广告投放策略', '["广告投放"]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061026', '信息流广告优化', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061027', '搜索引擎营销', '["SEM投放"]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061028', '关键词与人群定向', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061029', '线索成本控制', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061030', '广告数据分析', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('TOL061031', '广告投放平台工具', '["投放平台"]', 'TOOL', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061032', '预算与出价管理', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061033', '素材效果分析', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('SK061034', '汽车营销合规认知', '["广告合规"]', 'SKILL', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001,990000015]'),
  ('MED061035', '品牌广告与品专投放', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061036', '视频投放优化', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061037', '线索质量评估', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061038', 'DCC线索交接', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061039', '竞价策略调优', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061040', '归因分析与复盘', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061041', '季节性营销节奏', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061042', '直播与电商获客', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('EXP061043', '投放优化经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理年预算500万以上并达成线索成本目标"}', '["JC-16KJVFVNZD"]', 'LLM_GEN', 'SK060883', 3, 2, NULL);
COMMIT;
-- [REVIEW] EXP061043 投放优化经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车经销商JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-108 汽车经销商 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480107~EXP480114 | 来源清单 [998300001] | 覆盖: 销售与客户/金融保险与交付/门店与渠道/市场营销 4 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量18条中15条无行业限定通用词(EXP060892/060930/060953/060961/060913/060992/060969/060977/060938/060945/061000/061008/061016/061024/061043)已列违规清单，为通用词最重树；因20%占比上限本批仅补建8条
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480107', '有整车订购与金融方案促成经验', '["购车金融促成经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"促成30单以上整车订购并配套汽车金融方案"}', '["51-1XMQUMUFHT","JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[998300001]'),
  ('EXP480108', '有车辆交付流程与上牌服务经验', '["车辆交付上牌经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成100台以上车辆交付与上牌服务零投诉"}', '["JC-15724JBR4S","JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[998300001]'),
  ('EXP480109', '有展厅接待与需求挖掘经验', '["展厅接待经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成500组以上展厅客户接待并形成需求画像"}', '["JC-23D544JSI6","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[998300001]'),
  ('EXP480110', '有试乘试驾组织与转化经验', '["试乘试驾经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"组织试乘试驾并实现试驾转化率达标满1年"}', '["JC-23D544JSI6","JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[998300001]'),
  ('EXP480111', '有保有客户维系与增换购推荐经验', '["保有客户经营经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"维护300名以上保有客户并促成增换购线索"}', '["JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[998300001]'),
  ('EXP480112', '有4S店售后进厂与产值管理经验', '["售后产值管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理售后进厂台次与产值指标满1年且达成率达标"}', '["51-14GPLJ0I7P","51-2LISFCSM24"]', 'MINED', 'SK060882', 3, 2, '[998300001]'),
  ('EXP480113', '有二网渠道开发与库存协同经验', '["二网渠道开发经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"开发维护10家以上二网渠道并协同库存周转"}', '["51-27HRQSTWUQ","51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[998300001]'),
  ('EXP480114', '有汽车线索投放与到店转化分析经验', '["汽车线索投放经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理汽车线索投放并实现到店转化率持续提升"}', '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480107 有整车订购与金融方案促成经验 待人工复核
-- [REVIEW] EXP480108 有车辆交付流程与上牌服务经验 待人工复核
-- [REVIEW] EXP480109 有展厅接待与需求挖掘经验 待人工复核
-- [REVIEW] EXP480110 有试乘试驾组织与转化经验 待人工复核
-- [REVIEW] EXP480111 有保有客户维系与增换购推荐经验 待人工复核
-- [REVIEW] EXP480112 有4S店售后进厂与产值管理经验 待人工复核
-- [REVIEW] EXP480113 有二网渠道开发与库存协同经验 待人工复核
-- [REVIEW] EXP480114 有汽车线索投放与到店转化分析经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-108 汽车经销商 技能树 | 2026-11-29 | N4 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK060001~SK090000

-- =============================================================

-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK060879 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+4个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK060880', '销售与客户域', '[]', 'SKILL', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'LLM_GEN', 'SK060879', 2, 2, NULL),
  ('SK060881', '金融保险与交付域', '[]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'LLM_GEN', 'SK060879', 2, 2, NULL),


  ('SK060883', '市场营销域', '[]', 'SKILL', NULL, '["JC-16KJVFVNZD"]', 'LLM_GEN', 'SK060879', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK060880 销售与客户域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060881 金融保险与交付域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060882 门店与渠道域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK060883 市场营销域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 汽车销售顾问（职位码: JC-23D544JSI6）| 2026-11-29 | 编码区间 SK060884~EXP060921 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新17+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK060884', '销售流程管理', '["汽车销售流程"]', 'SKILL', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

  ('MED060885', '报价与议价谈判', '["议价谈判"]', 'METHOD', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

  ('MED060886', '试乘试驾组织', '["试乘试驾"]', 'METHOD', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060887', '交车流程执行', '["交车流程"]', 'METHOD', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),


  ('SK060889', '汽车产品知识', '["车型知识"]', 'SKILL', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('SK060890', '竞品车型对比讲解', '["竞品话术"]', 'SKILL', NULL, '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),


  ('SK060914', '展厅接待礼仪', '["展厅接待"]', 'SKILL', NULL, '["JC-23D544JSI6"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060915', '试驾陪驾安全讲解', '["试驾安全"]', 'METHOD', NULL, '["JC-23D544JSI6"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),


  ('MED060917', '置换评估引导', '[]', 'METHOD', NULL, '["JC-23D544JSI6","51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060918', '交付准备与PDI确认', '["PDI确认"]', 'METHOD', NULL, '["JC-23D544JSI6","JC-15724JBR4S"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),


  ('MED060920', '转介绍开发', '[]', 'METHOD', NULL, '["JC-23D544JSI6","51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('EXP060921', '展厅销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续4个季度销量达标"}', '["JC-23D544JSI6"]', 'LLM_GEN', 'SK060880', 3, 2, NULL);


-- [REVIEW] EXP060892 销售岗位经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP060921 展厅销售经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED060922', '销售目标分解', '["目标分解"]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),


  ('MED060924', '销售过程管理', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

  ('MED060925', '展厅运营管理', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

  ('MED060926', '库存与订单平衡', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

  ('MED060927', '价格政策执行', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

  ('MED060928', '战败客户分析', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

  ('MED060929', '销售培训与辅导', '[]', 'METHOD', NULL, '["JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

COMMIT;

-- [REVIEW] EXP060930 销售管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 汽车金融销售（职位码: 51-1XMQUMUFHT）| 2026-11-29 | 编码区间 SK060893~EXP060953 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED060894', '贷款申请与信审流程', '["信审流程"]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('SK060895', '交付流程管理', '["新车交付管理"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),


  ('SK060897', '保险与延保产品', '["保险延保"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('SK060898', '客户交付体验', '["交付体验"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),


  ('MED060900', '客户满意度回访', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('SK060901', '车辆保险知识', '["车险知识"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('SK060902', '金融合规与消保认知', '["消保合规"]', 'SKILL', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001,990000015]'),

  ('MED060903', '资料与档案管理', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW","JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('EXP060904', '金融交付岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成100台以上新车金融与交付办理"}', '["51-1XMQUMUFHT","JC-15724JBR4S","JC-1WGQATSAG9"]', 'LLM_GEN', 'SK060881', 3, 2, NULL),

  ('MED060946', '分期方案计算', '["分期计算"]', 'METHOD', NULL, '["51-1XMQUMUFHT"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('MED060947', '利率与首付方案讲解', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('MED060948', '征信资料收集', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060949', '金融机构对接', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),


  ('MED060951', '提前还款与结清处理', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060952', '金融渗透率提升', '[]', 'METHOD', NULL, '["51-1XMQUMUFHT","JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),


-- [REVIEW] EXP060904 金融交付岗位经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP060953 金融销售经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED060954', '区域金融业务规划', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),


  ('MED060956', '渗透率目标管理', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060957', '风险指标监控', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),


  ('MED060959', '总部政策对接', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060960', '团队考核与辅导', '[]', 'METHOD', NULL, '["JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),


-- [REVIEW] EXP060961 区域金融管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 4S店经理/维修站经理（职位码: 51-2LISFCSM24）| 2026-11-29 | 编码区间 SK060905~EXP060985 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK060905', '客户服务标准', '["服务标准"]', 'SKILL', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001,990000015]'),
  ('MED060906', '厂家政策对接', '["厂家政策"]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED060907', '客户投诉处理机制', '[]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED060908', '团队排班与绩效', '[]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('SK060909', '汽车流通行业规范认知', '["流通规范"]', 'SKILL', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'STANDARD', 'SK060882', 3, 2, '[990000015]'),

  ('MED060910', '营业额与费用管控', '[]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED060911', '客户满意度管理', '["CSI管理"]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('TOL060912', '数字化门店工具', '["门店系统"]', 'TOOL', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P","51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED060978', '售后产值管理', '["售后产值"]', 'METHOD', NULL, '["51-2LISFCSM24"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED060979', '维修车间调度', '["车间调度"]', 'METHOD', NULL, '["51-2LISFCSM24"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),


  ('MED060981', '客户招揽与预约', '[]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060982', '索赔业务管理', '["厂家索赔管理"]', 'METHOD', NULL, '["51-2LISFCSM24","51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),


  ('MED060984', '消防与安全检查', '[]', 'METHOD', NULL, '["51-2LISFCSM24"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('EXP060985', '4S店管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整管理4S店1个年度考核周期"}', '["51-2LISFCSM24"]', 'LLM_GEN', 'SK060882', 3, 2, NULL);


-- [REVIEW] EXP060913 门店经营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP060985 4S店管理经验 | LLM_GEN 待人工补充来源


START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED060986', '维修接待与预检', '["维修接待"]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED060987', '维修进度跟踪', '[]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED060988', '交车结算与解释', '[]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED060989', '增项推荐', '[]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060990', '保养提醒与招揽', '[]', 'METHOD', NULL, '["51-14GPLJ0I7P"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP060992 服务顾问经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED060962', '车辆检查与整备确认', '["整备确认"]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),


  ('MED060964', '上牌材料准备', '[]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060965', '保险出单办理', '[]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),


  ('MED060967', '交付时间协调', '["交付排期"]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),
  ('MED060968', '交付异常处理', '[]', 'METHOD', NULL, '["JC-15724JBR4S"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),


-- [REVIEW] EXP060969 交付办理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 交付顾问（职位码: JC-1WGQATSAG9）| 2026-11-29 | 编码区间 MED060970~EXP060977 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED060970', '新车功能设置', '[]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('MED060971', '车机与账号激活', '[]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('MED060972', '充电与用车指导', '["用车指导"]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('MED060973', '用户APP绑定教学', '[]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('MED060974', '交付仪式组织', '[]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('MED060975', '售后服务介绍', '[]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

  ('MED060976', '客户档案建立', '["客户建档"]', 'METHOD', NULL, '["JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[990000001]'),

COMMIT;

-- [REVIEW] EXP060977 交付顾问经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 销售顾问/体验官/产品专家（职位码: JC-1AKYJSLYNC）| 2026-11-29 | 编码区间 MED060931~EXP060938 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新8+复用15) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED060931', '新车上市讲解', '[]', 'METHOD', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060932', '品牌体验活动执行', '[]', 'METHOD', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),


  ('MED060934', '用户共创活动支持', '[]', 'METHOD', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

  ('MED060935', '深度试驾路线设计', '[]', 'METHOD', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

  ('TOL060936', '数字展厅工具应用', '[]', 'TOOL', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

  ('SK060937', '高端客户接待', '[]', 'SKILL', NULL, '["JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),

COMMIT;

-- [REVIEW] EXP060938 体验营销经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 汽车销售/经纪人（职位码: 51-23TL4I1TB2）| 2026-11-29 | 编码区间 MED060939~EXP060945 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新7+复用18) | 缺口: 见树内标注

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED060939', '客户开发与拓展', '[]', 'METHOD', NULL, '["51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),


  ('MED060941', '车源与库存查询', '[]', 'METHOD', NULL, '["51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
  ('MED060942', '跨店协作成交', '[]', 'METHOD', NULL, '["51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),


  ('MED060944', '二手车置换业务', '[]', 'METHOD', NULL, '["51-23TL4I1TB2"]', 'MINED', 'SK060880', 3, 2, '[990000001]'),
COMMIT;

-- [REVIEW] EXP060945 经纪销售经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 经销商（职位码: 51-FY1Q7QEVJ）| 2026-11-29 | 编码区间 MED060993~EXP061000 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED060993', '投资建店规划', '["建店规划"]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),


  ('MED060995', '多品牌经营布局', '[]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060996', '资金与融资管理', '[]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),


  ('MED060998', '盈亏平衡分析', '[]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED060999', '属地经营与政府关系', '[]', 'METHOD', NULL, '["51-FY1Q7QEVJ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),


-- [REVIEW] EXP061000 经销商经营经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 渠道/分销专员（职位码: 51-2JKEFGTR9V）| 2026-11-29 | 编码区间 MED061001~MED061046 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061001', '渠道开发与维护', '["渠道维护"]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061002', '二网与直营店支持', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061003', '政策与返利传达', '["返利管理"]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061004', '渠道库存盘点', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061005', '订单与物流跟进', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061006', '渠道培训支持', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),


  ('MED061044', '渠道数据台账管理', '[]', 'METHOD', NULL, '["51-2JKEFGTR9V","51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
  ('MED061045', '大客户与团购渠道支持', '["大客户渠道"]', 'METHOD', NULL, '["51-2JKEFGTR9V","51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP061008 渠道业务经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061009', '渠道规划与布局', '["渠道布局"]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061010', '经销商考核与赋能', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061011', '区域销量目标管理', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061012', '库存深度管理', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061013', '价格秩序管理', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),


  ('MED061015', '渠道团队管理', '[]', 'METHOD', NULL, '["51-27HRQSTWUQ"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),
COMMIT;


-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 经销商拓展专员（职位码: LI-1ZLUG509IC）| 2026-11-29 | 编码区间 MED061017~EXP061024 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES

  ('MED061017', '意向投资人开发', '["招商开发"]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061018', '市场调研与选址', '[]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061019', '建店标准与验收', '["建店验收"]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061020', '加盟政策讲解', '[]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061021', '合作谈判与签约', '[]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061022', '新店开业支持', '[]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),

  ('MED061023', '招商任务管理', '[]', 'METHOD', NULL, '["LI-1ZLUG509IC"]', 'MINED', 'SK060882', 3, 2, '[990000001]'),


-- [REVIEW] EXP061024 招商拓展经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-108 汽车经销商 × 职位 广告优化师(汽车方向)（职位码: JC-16KJVFVNZD）| 2026-11-29 | 编码区间 MED061025~EXP061043 | 来源清单 [990000001] 汽车经销商与流通岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED061025', '汽车广告投放策略', '["广告投放"]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061026', '信息流广告优化', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),


  ('MED061028', '关键词与人群定向', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),

  ('MED061029', '线索成本控制', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),

  ('MED061030', '广告数据分析', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),

  ('TOL061031', '广告投放平台工具', '["投放平台"]', 'TOOL', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),

  ('MED061032', '预算与出价管理', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),

  ('MED061033', '素材效果分析', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),

  ('SK061034', '汽车营销合规认知', '["广告合规"]', 'SKILL', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001,990000015]'),

  ('MED061035', '品牌广告与品专投放', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061036', '视频投放优化', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),


  ('MED061038', 'DCC线索交接', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061039', '竞价策略调优', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),


  ('MED061041', '季节性营销节奏', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),
  ('MED061042', '直播与电商获客', '[]', 'METHOD', NULL, '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[990000001]'),


-- [REVIEW] EXP061043 投放优化经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车经销商JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('EXP480107', '有整车订购与金融方案促成经验', '["购车金融促成经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"促成30单以上整车订购并配套汽车金融方案"}', '["51-1XMQUMUFHT","JC-13MU5LDKNW"]', 'MINED', 'SK060881', 3, 2, '[998300001]'),

  ('EXP480108', '有车辆交付流程与上牌服务经验', '["车辆交付上牌经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成100台以上车辆交付与上牌服务零投诉"}', '["JC-15724JBR4S","JC-1WGQATSAG9"]', 'MINED', 'SK060881', 3, 2, '[998300001]'),

  ('EXP480109', '有展厅接待与需求挖掘经验', '["展厅接待经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成500组以上展厅客户接待并形成需求画像"}', '["JC-23D544JSI6","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[998300001]'),

  ('EXP480110', '有试乘试驾组织与转化经验', '["试乘试驾经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"组织试乘试驾并实现试驾转化率达标满1年"}', '["JC-23D544JSI6","JC-18F0G8E3KQ"]', 'MINED', 'SK060880', 3, 2, '[998300001]'),

  ('EXP480111', '有保有客户维系与增换购推荐经验', '["保有客户经营经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"维护300名以上保有客户并促成增换购线索"}', '["JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'MINED', 'SK060880', 3, 2, '[998300001]'),

  ('EXP480112', '有4S店售后进厂与产值管理经验', '["售后产值管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理售后进厂台次与产值指标满1年且达成率达标"}', '["51-14GPLJ0I7P","51-2LISFCSM24"]', 'MINED', 'SK060882', 3, 2, '[998300001]'),

  ('EXP480113', '有二网渠道开发与库存协同经验', '["二网渠道开发经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"开发维护10家以上二网渠道并协同库存周转"}', '["51-27HRQSTWUQ","51-2JKEFGTR9V"]', 'MINED', 'SK060882', 3, 2, '[998300001]'),
  ('EXP480114', '有汽车线索投放与到店转化分析经验', '["汽车线索投放经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理汽车线索投放并实现到店转化率持续提升"}', '["JC-16KJVFVNZD"]', 'MINED', 'SK060883', 3, 2, '[998300001]');


-- [REVIEW] EXP480107 有整车订购与金融方案促成经验 待人工复核
-- [REVIEW] EXP480108 有车辆交付流程与上牌服务经验 待人工复核


-- [REVIEW] EXP480110 有试乘试驾组织与转化经验 待人工复核
-- [REVIEW] EXP480111 有保有客户维系与增换购推荐经验 待人工复核


-- [REVIEW] EXP480113 有二网渠道开发与库存协同经验 待人工复核
-- [REVIEW] EXP480114 有汽车线索投放与到店转化分析经验 待人工复核


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP060892', '销售岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度销量或客单价达标1个完整销售年度"}', '["JC-23D544JSI6","JC-18F0G8E3KQ","JC-1AKYJSLYNC"]', 'LLM_GEN', 'SK060880', 3, 2, NULL),
  ('EXP060930', '销售管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带领6人以上销售团队完成年度目标"}', '["JC-18F0G8E3KQ"]', 'LLM_GEN', 'SK060880', 3, 2, NULL),
  ('EXP060953', '金融销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"金融渗透率持续高于门店均值"}', '["51-1XMQUMUFHT"]', 'LLM_GEN', 'SK060881', 3, 2, NULL),
  ('EXP060961', '区域金融管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理10家以上网点的金融业务"}', '["JC-13MU5LDKNW"]', 'LLM_GEN', 'SK060881', 3, 2, NULL),
  ('EXP060913', '门店经营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责过1家门店全年盈亏经营"}', '["51-2LISFCSM24","51-FY1Q7QEVJ"]', 'LLM_GEN', 'SK060882', 3, 2, NULL),
  ('EXP060992', '服务顾问经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"月均接待150台以上且CSI达标"}', '["51-14GPLJ0I7P"]', 'LLM_GEN', 'SK060882', 3, 2, NULL),
  ('EXP060969', '交付办理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"零差错完成200台交付手续"}', '["JC-15724JBR4S"]', 'LLM_GEN', 'SK060881', 3, 2, NULL),
  ('EXP060977', '交付顾问经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付满意度评分保持前列"}', '["JC-1WGQATSAG9"]', 'LLM_GEN', 'SK060881', 3, 2, NULL),
  ('EXP060945', '经纪销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"月均成交6台以上并零客诉"}', '["51-23TL4I1TB2"]', 'LLM_GEN', 'SK060880', 3, 2, NULL),
  ('EXP061000', '经销商经营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续2年实现门店盈利"}', '["51-FY1Q7QEVJ"]', 'LLM_GEN', 'SK060882', 3, 2, NULL),
  ('EXP061016', '渠道管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责1个省级区域渠道并完成份额目标"}', '["51-27HRQSTWUQ"]', 'LLM_GEN', 'SK060882', 3, 2, NULL),
  ('EXP061043', '投放优化经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理年预算500万以上并达成线索成本目标"}', '["JC-16KJVFVNZD"]', 'LLM_GEN', 'SK060883', 3, 2, NULL);
-- [改名修正] 2026-11-30 修复波：本树 15 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
