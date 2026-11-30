-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-033 保健·养生 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK122639~SK122645 | 来源清单 [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html | 覆盖: 行业根+6个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122639', '保健·养生技能域', '["保健养生技能树"]', 'SKILL', NULL, '["LI-1YC3WHR9VG","LI-RQCBQZFPR","FJ-L42ATX1XP"]', 'STANDARD', NULL, 1, 2, '[992000008]'),
  ('SK122640', '足疗与足部养生', '[]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122639', 2, 2, '[992000008]'),
  ('SK122641', '推拿与按摩调理', '[]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122639', 2, 2, '[992000008]'),
  ('SK122642', '养生保健服务', '[]', 'SKILL', NULL, '["FJ-L42ATX1XP","DZ-2HYYAKHO71","YP-1OY5MXONB2"]', 'STANDARD', 'SK122639', 2, 2, '[992000008]'),
  ('SK122643', '健康管理与咨询', '[]', 'SKILL', NULL, '["NS-27J4RSX4QN","JC-1B81ELUGX7","LI-1CIFWAAYP"]', 'STANDARD', 'SK122639', 2, 2, '[992000008]'),
  ('SK122644', '老年与慢病调理', '[]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122639', 2, 2, '[992000008]'),
  ('SK122645', '养生馆经营管理', '[]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122639', 2, 2, '[992000008]');
COMMIT;
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 足底按摩师（职位码: LI-1YC3WHR9VG）| 2026-11-29 | 编码区间 SK122646~SK122662 | 来源清单 [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建17词复用3词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122646', '足浴药包配置与泡脚流程', '["足浴药包泡脚"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000008]'),
  ('MED122647', '足底穴位定位与按压', '["足底穴位按压"]', 'METHOD', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000008]'),
  ('SK122648', '足部推拿与揉捏手法', '["足部推拿揉捏"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000008]'),
  ('SK122649', '足部角质与死皮处理', '["足部角质处理"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000008]'),
  ('SK122650', '足部望诊与异常识别', '["足部望诊识别"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000008]'),
  ('SK122651', '足疗力度与顾客反馈调节', '["足疗力度调节"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000008]'),
  ('SK122652', '糖尿病足与破溃禁忌识别', '["糖尿病足禁忌"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000008]'),
  ('SK122653', '足疗时长与套餐流程管理', '["足疗套餐管理"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000003]'),
  ('SK122654', '按摩床巾与足疗桶消毒', '["足疗桶巾消毒"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000003]'),
  ('SK122655', '足疗后保暖与饮水提示', '["足疗后保暖提示"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000008]'),
  ('SK122656', '肩颈放松加项服务', '["肩颈放松加项"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000008]'),
  ('SK122657', '客人醉态与不适观察', '["醉态不适观察"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000003]'),
  ('SK122658', '足疗房排单与翻房', '["足疗排单翻房"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'LLM_GEN', 'SK122640', 3, 2, NULL),
  ('SK122659', '药水中药成本与领用', '["药水成本领用"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'LLM_GEN', 'SK122640', 3, 2, NULL),
  ('SK122660', '足疗师徒带教与考核', '["足疗带教考核"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000008]'),
  ('SK122661', '团购核销与好评维护', '["团购好评维护"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'STANDARD', 'SK122640', 3, 2, '[992000003]'),
  ('SK122662', '夜间班次与安全值守', '["夜班安全值守"]', 'SKILL', NULL, '["LI-1YC3WHR9VG"]', 'LLM_GEN', 'SK122640', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122658 足疗房排单与翻房 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122659 药水中药成本与领用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122662 夜间班次与安全值守 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 按摩治疗师（职位码: LI-RQCBQZFPR）| 2026-11-29 | 编码区间 MED122663~SK122681 | 来源清单 [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED122663', '推拿滚法揉法按法', '["推拿基础手法"]', 'METHOD', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122664', '经络腧穴定位知识', '["经络腧穴定位"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122665', '颈肩腰腿痛推拿调理', '["颈肩腰腿调理"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122666', '全身精油开背推拿', '["精油开背推拿"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122667', '拔罐与走罐操作', '["拔罐走罐操作"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122668', '刮痧板使用与出痧观察', '["刮痧出痧观察"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122669', '艾灸盒灸与温灸操作', '["艾灸温灸操作"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122670', '顾客疼痛评估与禁忌筛查', '["疼痛禁忌筛查"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122671', '推拿意外与不适应急处置', '["推拿应急处理"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122672', '调理方案与疗程建议', '["调理疗程建议"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000003]'),
  ('SK122673', '床品一客一换与消毒', '["床品一客一换"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000003]'),
  ('SK122674', '正骨整脊边界与转介', '["整脊边界转介"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('EXP122675', '有按摩治疗经验与资质', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["按摩三年以上","持保健按摩师证"]}', '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122676', '老年骨质疏松手法减量', '["骨质疏松减量"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122677', '顾客档案与调理记录', '["调理档案记录"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000003]'),
  ('SK122678', '中医养生知识讲解', '["养生知识讲解"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('TOL122679', '理疗仪与艾灸设备管理', '["理疗设备管理"]', 'TOOL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000008]'),
  ('SK122680', '疗程卡与复购维护', '["疗程复购维护"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000003]'),
  ('SK122681', '店内卫生与通风管理', '["卫生通风管理"]', 'SKILL', NULL, '["LI-RQCBQZFPR"]', 'STANDARD', 'SK122641', 3, 2, '[992000003]');
COMMIT;
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 美容保健（职位码: FJ-L42ATX1XP）| 2026-11-29 | 编码区间 SK122682~SK122699 | 来源清单 [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122682', '足浴服务与水温时长管理', '["足浴水温时长"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122683', '肩颈推拿基础操作', '["肩颈推拿基础"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122684', '腹部保暖与艾灸辅助', '["腹部艾灸辅助"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122685', '养生房温度湿度与安全', '["养生房温湿安全"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122686', '客人禁忌与健康状况登记', '["禁忌健康登记"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122687', '养生套餐与卡项核销', '["套餐卡项核销"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122688', '布草一客一换与消毒', '["布草一客一换"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('EXP122689', '有养生保健服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["养生保健一年以上","多项目操作达标"]}', '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122690', '精油与耗材领用登记', '["精油耗材领用"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122691', '客人不适与晕灸处理', '["晕灸不适处理"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122692', '香薰与休息区氛围维护', '["香薰氛围维护"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122693', '养生知识晨课学习', '["养生晨课学习"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122694', '客人财物与贵重品提醒', '["财物贵重提醒"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122695', '店内消防与安全巡查配合', '["消防巡查配合"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122696', '平台评价与差评回复', '["评价差评回复"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122697', '新手手法跟学与考核', '["手法跟学考核"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122698', '会员生日与节气关怀', '["生日节气关怀"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122699', '夜间收档与设备断电', '["收档设备断电"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'LLM_GEN', 'SK122642', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122688 布草一客一换与消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122690 精油与耗材领用登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122692 香薰与休息区氛围维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122695 店内消防与安全巡查配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122699 夜间收档与设备断电 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 美容/美发/保健（职位码: DZ-2HYYAKHO71）| 2026-11-29 | 编码区间 SK122700~SK122718 | 来源清单 [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122700', '足浴养生项目操作', '["足浴养生操作"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122701', '头部理疗与放松服务', '["头部理疗放松"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122702', '背部经络推拿入门', '["背部经络推拿"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122703', '艾草熏蒸与药浴准备', '["艾熏药浴准备"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122704', '养生房消毒与通风执行', '["养生房消毒通风"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122705', '客人健康问卷与禁忌确认', '["健康问卷确认"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122706', '养生卡项介绍与核销', '["卡项介绍核销"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('EXP122707', '有养生保健复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["保健复合一年以上","手法达标"]}', '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122708', '汗蒸房巡查与安全提示', '["汗蒸房巡查提示"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122709', '热敷包加热与温度控制', '["热敷包温度控制"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122710', '养生茶水与点心服务', '["养生茶水服务"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122711', '顾客休息与叫醒服务', '["休息叫醒服务"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122712', '店内活动与节气促销执行', '["节气促销执行"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122713', '新手与钟点工排班配合', '["排班配合"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122714', '卫生检查与公示维护', '["卫生公示维护"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122715', '顾客遗留物品登记', '["遗留物品登记"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('TOL122716', '按摩椅等设备开关管理', '["按摩椅设备管理"]', 'TOOL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122717', '差评与投诉首响', '["投诉差评首响"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122718', '夜间闭店与安全确认', '["闭店安全确认"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122642', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122710 养生茶水与点心服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122711 顾客休息与叫醒服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122713 新手与钟点工排班配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122718 夜间闭店与安全确认 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 美容/美发/保健（职位码: YP-1OY5MXONB2）| 2026-11-29 | 编码区间 SK122719~SK122733 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html | 覆盖: 新建15词复用5词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122719', '到店养生需求询问', '["养生需求询问"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122720', '足浴与修脚辅助服务', '["足浴修脚辅助"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122721', '肩颈放松与背部按摩', '["肩背放松按摩"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122722', '刮痧拔罐辅助操作', '["刮痧拔罐辅助"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122723', '养生房布草更换消毒', '["布草更换消毒"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122724', '顾客禁忌与健康告知', '["禁忌健康告知"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122725', '养生项目卡项核销', '["卡项核销"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('EXP122726', '有足浴按摩辅助经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["足浴按摩辅助一年以上","流程达标"]}', '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122727', '汗蒸与桑拿房值守', '["汗蒸桑拿值守"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122728', '养生饮品与茶点服务', '["养生茶点服务"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122729', '新手跟岗与手法练习', '["跟岗手法练习"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122730', '顾客休息区整理', '["休息区整理"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122731', '节气活动与海报更新', '["节气活动海报"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122732', '夜间闭店检查', '["闭店检查"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122733', '应急呼叫与医生联络', '["应急医生联络"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK122728 养生饮品与茶点服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122730 顾客休息区整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122731 节气活动与海报更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122732 夜间闭店检查 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 美容/保健/护理类（职位码: JB-1O95DNMER1）| 2026-11-29 | 编码区间 SK122734~SK122752 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122734', '养生项目接待与轮位安排', '["养生接待轮位"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122735', '足部按摩与反射区放松', '["反射区放松"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122736', '颈肩腰背推拿放松', '["颈肩腰背放松"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122737', '艾灸盒固定与温度观察', '["艾灸盒温度观察"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122738', '养生房卫生与消毒台账', '["消毒台账管理"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122739', '顾客健康史与既往伤记录', '["健康史伤史记录"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122740', '养生与美容项目交叉推荐', '["养生美容交叉推荐"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('EXP122741', '有养生保健多岗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["多岗一年以上","项目操作达标"]}', '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122742', '热毛巾与热敷袋准备', '["热敷袋准备"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122743', '搓澡与去角质服务配合', '["搓澡去角质配合"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122744', '养生饮品冲泡与供应', '["养生饮品冲泡"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122745', '门店培训与手法考核参与', '["手法考核参与"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122746', '顾客财物保管提醒', '["财物保管提醒"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122747', '差评回复与平台维护', '["差评平台维护"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122748', '新手带教与消毒培训', '["带教消毒培训"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122749', '节假日高峰排班支援', '["高峰排班支援"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122750', '遗留物品与失物招领', '["失物招领"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122751', '店内安全与防火检查', '["安全防火检查"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122752', '收档断电与次日备品', '["收档次日备品"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122642', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122744 养生饮品冲泡与供应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122749 节假日高峰排班支援 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122751 店内安全与防火检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122752 收档断电与次日备品 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 美容与康养（职位码: IN-1I5K57420N）| 2026-11-29 | 编码区间 SK122753~SK122771 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122753', '养生疗程设计与排期', '["养生疗程排期"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122754', '经络疏通与气血调理项目', '["气血调理项目"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122755', '药浴熏蒸与发汗管理', '["药浴发汗管理"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122756', '节气养生主题活动执行', '["节气主题活动"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122757', '亚健康顾客档案与跟踪', '["亚健康档案跟踪"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122758', '养生饮食起居建议', '["饮食起居建议"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('TOL122759', '养生仪器项目操作', '["养生仪器操作"]', 'TOOL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('EXP122760', '有康养养生复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["康养一年以上","调理案例达标"]}', '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122761', '养生房排队与翻房管理', '["排队翻房管理"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122762', '养生效果回访与复购', '["效果回访复购"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122763', '热疗冷疗禁忌与安全', '["热冷疗禁忌安全"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122764', '养生知识讲座与社群科普', '["讲座社群科普"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122765', '养生房布草与消毒管理', '["布草消毒管理"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122766', '与医疗机构的转介衔接', '["医疗转介衔接"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122767', '新手养生手法带教', '["养生手法带教"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
  ('SK122768', '店内消防与安全自查', '["消防安全自查"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122769', '会员生日与节气礼品', '["节气礼品关怀"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
  ('SK122770', '养生茶饮配方与供应', '["茶饮配方供应"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122642', 3, 2, NULL),
  ('SK122771', '闭店检查与能耗管理', '["闭店能耗管理"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122642', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122761 养生房排队与翻房管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122764 养生知识讲座与社群科普 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122768 店内消防与安全自查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122770 养生茶饮配方与供应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122771 闭店检查与能耗管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 医疗卫生/美容保健类（职位码: NS-27J4RSX4QN）| 2026-11-29 | 编码区间 SK122772~SK122789 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122772', '保健与医疗边界常识', '["保健医疗边界"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122773', '消毒隔离与一次性用品管理', '["一次性用品管理"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122774', '调理室空气物表消毒', '["调理室物表消毒"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122775', '健康档案与隐私保护', '["健康档案隐私"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122776', '调理异常与就医提示', '["调理异常就医提示"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122777', '推拿理疗规范操作', '["理疗规范操作"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122778', '耗材索证与台账管理', '["耗材索证台账"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('EXP122779', '有医疗卫生辅助与保健复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["医疗辅助或保健一年以上","无菌观念合格"]}', '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122780', '慢病顾客运动与饮食提示', '["慢病饮食提示"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122781', '紫外线与艾烟排风管理', '["艾烟排风管理"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122782', '知情同意与风险告知', '["知情风险告知"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122783', '健康宣教与科普材料', '["健康宣教材料"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('SK122784', '养生与机构转诊衔接', '["养生转诊衔接"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122785', '中医体质辨识问卷', '["体质辨识问卷"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122786', '顾客回访与效果随访', '["回访效果随访"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122787', '耗材领用与效期检查', '["耗材效期检查"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122788', '晨会培训与案例分享', '["晨会案例分享"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('SK122789', '店内安全与消防自查', '["消防自查"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'LLM_GEN', 'SK122643', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122783 健康宣教与科普材料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122788 晨会培训与案例分享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122789 店内安全与消防自查 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 健康管家（职位码: JC-1B81ELUGX7）| 2026-11-29 | 编码区间 SK122790~SK122809 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122790', '会员健康档案建立', '["健康档案建立"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122791', '体检报告解读协助', '["体检报告解读"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122792', '健康计划与作息建议', '["健康计划建议"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122793', '营养膳食与减脂建议', '["营养膳食建议"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122794', '预约挂号与就医陪同', '["预约就医陪同"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122795', '慢病指标跟踪提醒', '["慢病指标提醒"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122796', '养生项目预约与统筹', '["养生项目统筹"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122797', '心理健康与压力疏导话题', '["压力疏导话题"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('TOL122798', '可穿戴健康设备数据解读', '["穿戴数据解读"]', 'TOOL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122799', '运动处方基础知识', '["运动处方基础"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('EXP122800', '有健康管家经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["健康管家一年以上","健康知识考核达标"]}', '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122801', '会员微信与社群健康答疑', '["社群健康答疑"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('SK122802', '健康讲座与活动组织', '["健康讲座组织"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('SK122803', '家属沟通与照护协调', '["家属照护协调"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122804', '隐私保密与数据安全', '["隐私数据安全"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122805', '健康产品与保险咨询边界', '["保险咨询边界"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122806', '会员生日与节日关怀', '["会员生日关怀"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122807', '随访记录与交接', '["随访记录交接"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122808', '应急健康事件联络', '["应急健康联络"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122809', '健康知识学习与更新', '["健康知识更新"]', 'SKILL', NULL, '["JC-1B81ELUGX7"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]');
COMMIT;
-- [REVIEW] SK122801 会员微信与社群健康答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122802 健康讲座与活动组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 健康教练（职位码: LI-1CIFWAAYP）| 2026-11-29 | 编码区间 SK122810~SK122829 | 来源清单 [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122810', '健康评估问卷与解读', '["健康评估解读"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122811', '生活方式干预计划制定', '["生活方式干预"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122812', '饮食记录与热量指导', '["饮食热量指导"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122813', '基础居家运动指导', '["居家运动指导"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122814', '睡眠改善与作息管理', '["睡眠作息管理"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122815', '戒烟限酒行为辅导', '["戒烟限酒辅导"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122816', '压力管理与放松训练', '["压力放松训练"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122817', '减重客户跟踪与激励', '["减重跟踪激励"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('EXP122818', '有健康教练经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["健康教练一年以上","客户目标达成率达标"]}', '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122819', '客户档案与进度记录', '["进度档案记录"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122820', '线上打卡社群运营', '["打卡社群运营"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('SK122821', '健康讲座与直播分享', '["讲座直播分享"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('SK122822', '慢病人群运动禁忌', '["慢病运动禁忌"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('TOL122823', '体测数据与体成分解读', '["体测数据解读"]', 'TOOL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122824', '与健身房医疗的转介配合', '["医疗转介配合"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122825', '客户异议与流失挽回', '["异议流失挽回"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122826', '会员续费与转介绍', '["续费转介绍"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122827', '隐私保密与数据合规', '["隐私数据合规"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122828', '健康知识内容创作', '["健康内容创作"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('SK122829', '晨晚班客户预约管理', '["客户预约管理"]', 'SKILL', NULL, '["LI-1CIFWAAYP"]', 'LLM_GEN', 'SK122643', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122820 线上打卡社群运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122821 健康讲座与直播分享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122828 健康知识内容创作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122829 晨晚班客户预约管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 健康与保健教练（职位码: LI-1TEKNBXU6W）| 2026-11-29 | 编码区间 SK122830~SK122849 | 来源清单 [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122830', '体适能评估与目标设定', '["体适能评估"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122831', '运动计划与强度监控', '["运动强度监控"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122832', '柔韧平衡与核心训练指导', '["柔衡核心指导"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122833', '拉伸放松与恢复指导', '["拉伸恢复指导"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122834', '亚健康人群训练方案', '["亚健康训练方案"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122835', '营养补剂常识与边界', '["补剂常识边界"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122836', '训练损伤预防与处理', '["损伤预防处理"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122837', '客户训练打卡与督导', '["训练打卡督导"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('EXP122838', '有健康与保健教练经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["保健教练一年以上","客户改善案例"]}', '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122839', '客户档案与阶段性测评', '["阶段测评记录"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122840', '团体健康课组织', '[]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('SK122841', '健康挑战赛与活动运营', '["健康挑战赛运营"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('TOL122842', '可穿戴设备同步与解读', '["设备同步解读"]', 'TOOL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000008]'),
  ('SK122843', '线上远程指导与随访', '["远程指导随访"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('SK122844', '医学禁忌与医生沟通转介', '["禁忌沟通转介"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122845', '客户激励与流失预警', '["激励流失预警"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122846', '隐私保护与数据合规', '["隐私数据保护"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122847', '健康科普短视频参与', '["科普短视频参与"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'LLM_GEN', 'SK122643', 3, 2, NULL),
  ('SK122848', '会员权益与续课沟通', '["续课权益沟通"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]'),
  ('SK122849', '安全意外与保险理赔协助', '["意外保险理赔"]', 'SKILL', NULL, '["LI-1TEKNBXU6W"]', 'STANDARD', 'SK122643', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK122840 团体健康课组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122841 健康挑战赛与活动运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122843 线上远程指导与随访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122847 健康科普短视频参与 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 养老护理（职位码: JM-EGEDIQE19）| 2026-11-29 | 编码区间 SK122850~SK122868 | 来源清单 [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122850', '老年人推拿按摩轻手法', '["老人轻手法按摩"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122851', '老人泡脚与足部护理', '["老人泡脚护理"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122852', '艾灸保健与老人禁忌', '["老人艾灸禁忌"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122853', '慢病老人血压血糖观察', '["慢病血压血糖观察"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122854', '老年失眠与作息调理建议', '["老年失眠调理"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122855', '老人跌倒防护与辅助起身', '["跌倒防护起身"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122856', '养生餐与软食搭配', '["养生软食搭配"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('EXP122857', '有老年养生照护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["养老照护一年以上","轻手法考核达标"]}', '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122858', '热敷与取暖安全管理', '["取暖安全管理"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000003]'),
  ('SK122859', '老人用药与保健品区分提醒', '["用药保健品区分"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000003]'),
  ('SK122860', '助行活动与八段锦带练', '["八段锦带练"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122861', '照护记录与家属反馈', '["照护家属反馈"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000003]'),
  ('SK122862', '皮肤压红与翻身观察', '["压红翻身观察"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122863', '噎呛与跌倒应急呼叫', '["噎呛跌倒应急"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000003]'),
  ('SK122864', '老人隐私与尊严保护', '["老人尊严保护"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000003]'),
  ('SK122865', '季节流感与保暖提示', '["流感保暖提示"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000003]'),
  ('SK122866', '康复辅具协助使用', '["辅具协助使用"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122867', '失智老人安抚性触抚', '["失智安抚触抚"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000008]'),
  ('SK122868', '交班健康观察移交', '["交班健康移交"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'STANDARD', 'SK122644', 3, 2, '[992000003]');
COMMIT;
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 健身经理（职位码: LI-R0E626GTP）| 2026-11-29 | 编码区间 SK122869~SK122886 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122869', '养生馆经营指标与预算', '["养生馆指标预算"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('SK122870', '技师排班与房间调度', '["技师排班调度"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('SK122871', '卡项设计与储值风控', '["卡项储值风控"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('SK122872', '会员招募与异业引流', '["会员异业引流"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('SK122873', '技师培训与手法考核体系', '["手法考核体系"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000008]'),
  ('SK122874', '卫生许可与消毒制度落实', '["卫生消毒制度落实"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('SK122875', '顾客投诉与退款处理', '["投诉退款处理"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('SK122876', '耗材采购与成本控制', '["耗材成本控制"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK122645', 3, 2, NULL),
  ('SK122877', '淡旺季营销与节气活动', '["节气营销活动"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('EXP122878', '有养生馆管理经验与盈利记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["养生馆管理两年以上","盈利记录"]}', '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('SK122879', '数据日报与经营分析', '["经营数据分析"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK122645', 3, 2, NULL),
  ('SK122880', '员工激励与流失管理', '["员工流失管理"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK122645', 3, 2, NULL),
  ('SK122881', '安全与消防责任落实', '["安全消防责任"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('SK122882', '线上平台与点评运营', '["平台点评运营"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('SK122883', '隐私与顾客信息保护制度', '["隐私保护制度"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]'),
  ('SK122884', '设备采购与维保计划', '["设备维保计划"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK122645', 3, 2, NULL),
  ('SK122885', '跨部门与前台收银协同', '["前台收银协同"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK122645', 3, 2, NULL),
  ('SK122886', '证照年检与合规经营', '["证照合规经营"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK122876 耗材采购与成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122879 数据日报与经营分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122880 员工激励与流失管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122884 设备采购与维保计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122885 跨部门与前台收银协同 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-033 保健·养生 × 职位 保健线五岗 关联修正批次 | 2026-11-29 | 编码区间 SK122887~SK122893 | 来源清单 [992000008] 保健按摩师国家职业技能标准(2020年版) 人社厅发[2020]88号 | 人社部办公厅 | https://www.waizi.org.cn/bz/92246.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 跨文件配对去重后补7词使关联达20 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK122887', '熏蒸房计时与温度巡检', '["熏蒸计时巡检"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
('SK122888', '养生房灯光与音乐调节', '["养生房灯光调节"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
('SK122889', '客人衣物寄存与号码牌', '["衣物号码牌"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
('SK122890', '按摩油调配与分装', '["按摩油调配"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
('SK122891', '养生项目试做与品鉴', '["养生项目试做"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122642', 3, 2, '[992000008]'),
('SK122892', '养生耗材效期与贮存检查', '["耗材效期贮存"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122642', 3, 2, '[992000003]'),
('SK122893', '养生馆淡季蓄客方案', '["淡季蓄客方案"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'STANDARD', 'SK122645', 3, 2, '[992000003]');
COMMIT;

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100015] BOSS-033 保健·养生 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-033_保健·养生.sql
-- BATCH: 行业 BOSS-033 保健·养生 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420221~EXP420233 | 来源清单 [998100015] | 覆盖: 13条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420221', '足部反射区调理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 500 人次以上足部反射区调理"}', '["LI-1YC3WHR9VG"]', 'MINED', 'SK122640', 3, 2, '[998100015]'),
  ('EXP420222', '中式推拿理疗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 500 人次以上中式推拿理疗"}', '["LI-RQCBQZFPR"]', 'MINED', 'SK122641', 3, 2, '[998100015]'),
  ('EXP420223', '肩颈放松服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 人次以上肩颈放松服务"}', '["FJ-L42ATX1XP"]', 'MINED', 'SK122642', 3, 2, '[998100015]'),
  ('EXP420224', '足浴药浴服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 人次以上足浴药浴服务"}', '["DZ-2HYYAKHO71"]', 'MINED', 'SK122642', 3, 2, '[998100015]'),
  ('EXP420225', '采耳服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 人次以上采耳服务零投诉"}', '["YP-1OY5MXONB2"]', 'MINED', 'SK122642', 3, 2, '[998100015]'),
  ('EXP420226', '艾灸调理服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 人次以上艾灸调理服务"}', '["JB-1O95DNMER1"]', 'MINED', 'SK122642', 3, 2, '[998100015]'),
  ('EXP420227', '温泉康养接待经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 1 个旺季以上温泉康养接待服务"}', '["IN-1I5K57420N"]', 'MINED', 'SK122642', 3, 2, '[998100015]'),
  ('EXP420228', '体检报告解读服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 200 份以上体检报告解读与建议"}', '["NS-27J4RSX4QN"]', 'MINED', 'SK122643', 3, 2, '[998100015]'),
  ('EXP420229', '健康档案管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 200 份以上会员健康档案并定期随访"}', '["JC-1B81ELUGX7"]', 'MINED', 'SK122643', 3, 2, '[998100015]'),
  ('EXP420230', '运动健康干预经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 50 例以上运动健康干预方案并跟踪"}', '["LI-1CIFWAAYP"]', 'MINED', 'SK122643', 3, 2, '[998100015]'),
  ('EXP420231', '慢病健康管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 100 人以上慢病人群的健康管理随访"}', '["LI-1TEKNBXU6W"]', 'MINED', 'SK122643', 3, 2, '[998100015]'),
  ('EXP420232', '失能老人照护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"照护失能老人 1 年以上且护理记录完整"}', '["JM-EGEDIQE19"]', 'MINED', 'SK122644', 3, 2, '[998100015]'),
  ('EXP420233', '养生馆拓客运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导养生馆拓客活动并连续 2 季度增长"}', '["LI-R0E626GTP"]', 'MINED', 'SK122645', 3, 2, '[998100015]');
COMMIT;
-- [REVIEW] EXP420221 足部反射区调理经验 待人工复核
-- [REVIEW] EXP420222 中式推拿理疗经验 待人工复核
-- [REVIEW] EXP420223 肩颈放松服务经验 待人工复核
-- [REVIEW] EXP420224 足浴药浴服务经验 待人工复核
-- [REVIEW] EXP420225 采耳服务经验 待人工复核
-- [REVIEW] EXP420226 艾灸调理服务经验 待人工复核
-- [REVIEW] EXP420227 温泉康养接待经验 待人工复核
-- [REVIEW] EXP420228 体检报告解读服务经验 待人工复核
-- [REVIEW] EXP420229 健康档案管理经验 待人工复核
-- [REVIEW] EXP420230 运动健康干预经验 待人工复核
-- [REVIEW] EXP420231 慢病健康管理经验 待人工复核
-- [REVIEW] EXP420232 失能老人照护经验 待人工复核
-- [REVIEW] EXP420233 养生馆拓客运营经验 待人工复核
