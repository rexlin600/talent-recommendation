-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-039 其他生活服务 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK123454~SK123459 | 来源清单 [992000015] 殡葬管理条例(2025年修订) 国务院令第824号 | 国务院 | https://xzfg.moj.gov.cn/front/law/detail?LawID=1788 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123454', '其他生活服务技能域', '["其他生活服务技能树"]', 'SKILL', NULL, '["LI-13489AJ6ES","LI-1E70R5OPSO","LI-AX4JGHCBJ"]', 'STANDARD', NULL, 1, 2, '[992000015]'),
  ('SK123455', '管道安装与维修', '[]', 'SKILL', NULL, '["LI-13489AJ6ES","LI-1E70R5OPSO"]', 'STANDARD', 'SK123454', 2, 2, '[992000015]'),
  ('SK123456', '园林绿化养护', '[]', 'SKILL', NULL, '["LI-AX4JGHCBJ","JB-15UNJIJKP5","YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123454', 2, 2, '[992000015]'),
  ('SK123457', '殡葬服务', '[]', 'SKILL', NULL, '["LI-7PAJLZ8YD","LI-T78KIJQXK"]', 'STANDARD', 'SK123454', 2, 2, '[992000015]'),
  ('SK123458', '搬迁与装卸搬运', '[]', 'SKILL', NULL, '["LI-18HBQTNLLM","LI-99B5YCHVR","LI-859TKG4A2"]', 'STANDARD', 'SK123454', 2, 2, '[992000015]'),
  ('SK123459', '快递分拣', '[]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123454', 2, 2, '[992000015]');
COMMIT;
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 管道安装工（职位码: LI-13489AJ6ES）| 2026-11-29 | 编码区间 SK123460~TOL123479 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123460', '给排水管材识别与切割', '["管材识别切割"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('MED123461', 'PPR与钢管热熔焊接', '["热熔焊接"]', 'METHOD', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123462', '管道走向弹线与开槽', '["弹线开槽"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123463', '水压试验与打压验收', '["水压试验验收"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123464', '洁具安装与角阀软管连接', '["洁具角阀安装"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123465', '地漏与存水弯安装', '["地漏存水弯安装"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123466', '燃气管道改造配合与报批', '["燃气改造报批"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123467', '管卡固定与坡度控制', '["管卡坡度控制"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123468', '管道保温与防结露处理', '["管道保温处理"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123469', '漏水检测与暗管查漏', '["漏水暗管查漏"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123470', '管道疏通与清淤', '["管道疏通清淤"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123471', '施工安全与动火防护', '["施工动火防护"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123472', '工程量测算与材料单', '["工程量材料单"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('EXP123473', '有管道安装经验与有效证件', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["管道安装两年以上","证件有效"]}', '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123474', '成品保护与打胶收口', '["成品保护收口"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123475', '与瓦工电工的工序配合', '["工序交叉配合"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123476', '旧管拆除与废料清运', '["旧管拆除清运"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123477', '客户交底与点位确认', '["交底点位确认"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123478', '夜间抢修与临时供水', '["夜间抢修供水"]', 'SKILL', NULL, '["LI-13489AJ6ES"]', 'LLM_GEN', 'SK123455', 3, 2, NULL),
  ('TOL123479', '工具保养与试压泵维护', '["试压泵维护"]', 'TOOL', NULL, '["LI-13489AJ6ES"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123478 夜间抢修与临时供水 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 管道主管（职位码: LI-1E70R5OPSO）| 2026-11-29 | 编码区间 SK123480~SK123499 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123480', '管道施工组织与进度', '["施工组织进度"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123481', '图纸会审与管路排布', '["图纸会审排布"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123482', '班组分工与质量安全交底', '["班组交底"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123483', '材料计划与进场验收', '["材料进场验收"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123484', '隐蔽工程验收与影像留存', '["隐蔽验收影像"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123485', '打压记录与竣工资料', '["打压竣工资料"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123486', '管道故障应急抢修调度', '["应急抢修调度"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123487', '外包队伍考核与结算', '["外包考核结算"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('EXP123488', '有管道管理经验与证书', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["管道主管三年以上","持施工员或管道工证"]}', '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123489', '水管爆裂应急处置', '["爆裂应急处置"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123490', '安全文明施工与扬尘控制', '["文明扬尘控制"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123491', '成本测算与报价审核', '["成本报价审核"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123492', '维保售后与回访安排', '["维保回访安排"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123493', '与物业装修管理的对接', '["物业装修对接"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123494', '质量回访与渗漏复检', '["渗漏复检"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123495', '施工日志与例会汇报', '["施工日志例会"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'LLM_GEN', 'SK123455', 3, 2, NULL),
  ('SK123496', '新工艺与管材选型', '["管材选型工艺"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'LLM_GEN', 'SK123455', 3, 2, NULL),
  ('SK123497', '特种设备与压力管道常识', '["压力管道常识"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123498', '冬期施工与防冻措施', '["冬期防冻措施"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]'),
  ('SK123499', '班组安全教育与晨检', '["班组安全晨检"]', 'SKILL', NULL, '["LI-1E70R5OPSO"]', 'STANDARD', 'SK123455', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123495 施工日志与例会汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123496 新工艺与管材选型 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 园林绿化工（职位码: LI-AX4JGHCBJ）| 2026-11-29 | 编码区间 SK123500~SK123519 | 来源清单 [992000016] 城市绿化条例(2026年修订) | 国务院 | https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=105020 | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123500', '乔木灌木修剪整形', '["乔灌修剪整形"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123501', '草坪修剪与切边', '["草坪修剪切边"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123502', '浇水灌溉与抗旱保苗', '["浇水抗旱保苗"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123503', '施肥与土壤改良', '["施肥土壤改良"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123504', '病虫害识别与药剂喷洒', '["病虫药剂喷洒"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123505', '杂草清除与松土培土', '["除草松土培土"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123506', '苗木栽植与支撑固定', '["苗木栽植支撑"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123507', '绿篱色块造型修剪', '["绿篱造型修剪"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123508', '绿化带保洁与杂物清理', '["绿化带保洁"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123509', '防寒防冻与裹干涂白', '["防寒裹干涂白"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123510', '台风前支撑加固与排险', '["台风加固排险"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('EXP123511', '有园林绿化养护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["绿化养护一年以上","修剪考核达标"]}', '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123512', '农药配比与安全喷洒', '["农药安全喷洒"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('TOL123513', '绿化机械使用保养', '["绿化机械保养"]', 'TOOL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123514', '古树名木巡查记录', '["古树名木巡查"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123515', '花坛花境时令更换', '["花坛时令更换"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123516', '绿地踩踏与不文明劝导', '["踩踏劝导"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123517', '绿化垃圾清运与分类', '["绿化垃圾清运"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123518', '巡查台账与养护记录', '["养护巡查台账"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123519', '补植补种与成活率管理', '["补植成活管理"]', 'SKILL', NULL, '["LI-AX4JGHCBJ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]');
COMMIT;
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 园艺/园林类（职位码: JB-15UNJIJKP5）| 2026-11-29 | 编码区间 SK123520~SK123539 | 来源清单 [992000016] 城市绿化条例(2026年修订) | 国务院 | https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=105020 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123520', '家庭园艺设计与养护', '["家庭园艺养护"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123521', '盆栽换盆与根系修剪', '["盆栽换盆修剪"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123522', '水培植物养护', '[]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123523', '月季果蔬等专项栽培', '["专项栽培管理"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123524', '温室大棚环境调控', '["温室环境调控"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('TOL123525', '园艺工具与剪具保养', '["剪具保养"]', 'TOOL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123526', '园艺病虫害防治', '["园艺病虫防治"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123527', '有机堆肥与基质配制', '["堆肥基质配制"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123528', '花卉市场行情与采购', '["花卉行情采购"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'LLM_GEN', 'SK123456', 3, 2, NULL),
  ('EXP123529', '有园艺生产或服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["园艺一年以上","栽培成活率达标"]}', '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123530', '庭院景观小品制作', '["庭院景观小品"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123531', '屋顶与阳台绿化施工', '["屋顶阳台绿化"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123532', '园艺展览与花展布置', '["花展布置"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123533', '播种育苗与扦插繁殖', '["播种扦插繁殖"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123534', '客户养护指导与售后答疑', '["养护售后答疑"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000003]'),
  ('SK123535', '节庆花卉布置与租摆', '["节庆租摆"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('TOL123536', '灌溉滴灌系统安装维护', '["滴灌安装维护"]', 'TOOL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123537', '记录台账与苗情观察', '["苗情观察台账"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123538', '安全隐患与农药存放管理', '["农药存放管理"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123539', '销售开单与发货协调', '["销售发货协调"]', 'SKILL', NULL, '["JB-15UNJIJKP5"]', 'STANDARD', 'SK123456', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123528 花卉市场行情与采购 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 市政/园林/绿化（职位码: YP-1U3LAEN3AZ）| 2026-11-29 | 编码区间 SK123540~SK123559 | 来源清单 [992000016] 城市绿化条例(2026年修订) | 国务院 | https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=105020 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123540', '市政道路绿化带养护', '["道路绿化养护"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123541', '行道树修剪与高压作业安全', '["行道树修剪安全"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123542', '市政管网井盖巡查上报', '["井盖巡查上报"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123543', '占道作业围挡与警示', '["占道围挡警示"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123544', '绿化补植与黄土裸露治理', '["补植裸土治理"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123545', '汛期排水与行道树排险', '["汛期排水排险"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123546', '市政设施小修补与油漆', '["市政设施小修"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('EXP123547', '有市政园林综合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["市政园林一年以上","夜间作业经验"]}', '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123548', '绿化喷灌与市政水源接入', '["喷灌水源接入"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123549', '垃圾分类与市政保洁配合', '["市政保洁配合"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123550', '安全警示服与反锥布置', '["警示服反锥布置"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123551', '夜间作业与交通疏导', '["夜间交通疏导"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123552', '台账养护与考核迎检', '["养护考核迎检"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123553', '市政巡查上报与工单闭环', '["巡查工单闭环"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123554', '高楼与立交绿化挂篮作业', '["挂篮作业"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123555', '绿化废弃物集中清运', '["废弃物清运"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123556', '冬季除雪与防滑布防', '["冬季除雪防滑"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123557', '路灯与市政照明小修', '["路灯照明小修"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]'),
  ('SK123558', '市民投诉与12345工单配合', '["12345工单配合"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000003]'),
  ('SK123559', '班组早会与任务分派', '["早会任务分派"]', 'SKILL', NULL, '["YP-1U3LAEN3AZ"]', 'STANDARD', 'SK123456', 3, 2, '[992000016]');
COMMIT;
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 殡葬服务主管（职位码: LI-7PAJLZ8YD）| 2026-11-29 | 编码区间 SK123560~SK123579 | 来源清单 [992000015] 殡葬管理条例(2025年修订) 国务院令第824号 | 国务院 | https://xzfg.moj.gov.cn/front/law/detail?LawID=1788 | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123560', '殡仪服务流程与规范落实', '["殡仪流程规范"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123561', '治丧洽谈与套餐介绍', '["治丧洽谈套餐"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123562', '服务合同与收费公示管理', '["合同收费公示"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123563', '遗体接运调度与规范', '["遗体接运调度"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123564', '告别厅布置与仪式主持安排', '["告别厅仪式安排"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123565', '火化排程与馆内协调', '["火化排程协调"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123566', '骨灰寄存与安葬手续', '["骨灰寄存安葬"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123567', '丧属情绪安抚与投诉处理', '["丧属安抚投诉"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123568', '员工排班与班组管理', '["排班班组管理"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123569', '安全卫生与防疫管理', '["安全卫生防疫"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('EXP123570', '有殡葬服务管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["殡葬服务三年以上","管理岗一年以上"]}', '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123571', '公益性与经营性服务区分', '["公益经营区分"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123572', '价格报备与不乱收费落实', '["价格报备落实"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123573', '应急处置与突发死亡高峰', '["突发高峰应急"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123574', '档案管理与逝者信息保密', '["档案信息保密"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123575', '用品销售与合规经营', '["用品合规经营"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123576', '绿化祭扫与文明治丧引导', '["文明治丧引导"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('TOL123577', '设备维护与火化炉保养配合', '["火化炉保养配合"]', 'TOOL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123578', '员工心理疏导与轮休', '["心理疏导轮休"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123579', '节假日祭扫高峰组织', '["祭扫高峰组织"]', 'SKILL', NULL, '["LI-7PAJLZ8YD"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]');
COMMIT;
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 殡仪馆助理（职位码: LI-T78KIJQXK）| 2026-11-29 | 编码区间 SK123580~SK123599 | 来源清单 [992000015] 殡葬管理条例(2025年修订) 国务院令第824号 | 国务院 | https://xzfg.moj.gov.cn/front/law/detail?LawID=1788 | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123580', '接听咨询与业务登记', '["咨询业务登记"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123581', '遗体接送随车与交接', '["遗体接送交接"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123582', '遗体冷藏编号与核对', '["冷藏编号核对"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123583', '告别厅座椅布置与卫生', '["告别厅布置卫生"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123584', '仪式引导与家属搀扶服务', '["仪式引导搀扶"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123585', '骨灰交接与寄存手续协助', '["骨灰交接协助"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123586', '丧属用品介绍与代购', '["用品介绍代购"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123587', '卫生消毒与个人防护', '["卫生消毒防护"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('EXP123588', '有殡仪服务助理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["殡仪助理一年以上","服务零差错"]}', '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123589', '登记信息核对与录入', '["登记核对录入"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123590', '挽联花圈摆放与布置', '["挽联花圈布置"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('TOL123591', '音响与哀乐播放配合', '["音响哀乐配合"]', 'TOOL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123592', '火化证与证明文件协助', '["火化证明协助"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123593', '情绪礼仪与敬语规范', '["情绪礼仪敬语"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123594', '夜班值守与接运待命', '["夜班接运待命"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123595', '馆区引导与停车指引', '["馆区停车指引"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123596', '贵重物品与遗物保管移交', '["遗物保管移交"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123597', '公共区域保洁与消杀', '["公共保洁消杀"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123598', '祭祀用品台账与盘点', '["祭祀用品盘点"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]'),
  ('SK123599', '文明祭扫与防火提示', '["祭扫防火提示"]', 'SKILL', NULL, '["LI-T78KIJQXK"]', 'STANDARD', 'SK123457', 3, 2, '[992000015]');
COMMIT;
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 搬迁顾问（职位码: LI-18HBQTNLLM）| 2026-11-29 | 编码区间 SK123600~SK123619 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123600', '搬迁需求评估与方案报价', '["搬迁评估报价"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123601', '物品清单与打包方案', '["物品清单打包"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123602', '搬家车辆与人力配置建议', '["车辆人力配置"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123603', '贵重物品与易碎品搬运建议', '["贵重易碎建议"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123604', '搬迁保险与赔付条款说明', '["保险赔付说明"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123605', '跨城搬迁与物流衔接', '["跨城物流衔接"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123606', '旧居新居动线与电梯报备', '["动线电梯报备"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123607', '方案跟进与现场协调', '["方案现场协调"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('EXP123608', '有搬迁顾问经验与成单记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["搬迁顾问一年以上","成单转化达标"]}', '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123609', '争议先期调解与客服转介', '["争议调解转介"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123610', '拆装家具与空调拆装建议', '["家具空调拆装建议"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123611', '办公搬迁与工位规划建议', '["办公搬迁规划"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123612', '临时仓储与小件寄存方案', '["临时仓储方案"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123613', '客户回访与好评引导', '["回访好评引导"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123614', '搬前断电断水检查清单', '["断水断电清单"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123615', '宠物植物搬迁注意事项', '["宠物植物搬迁"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123616', '旺季档期与价格透明解释', '["档期价格透明"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123617', '微信建群与进度同步', '["微信进度同步"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123618', '搬迁后复位与归位检查', '["复位归位检查"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123619', '老客转介绍与续约仓储', '["转介绍续约"]', 'SKILL', NULL, '["LI-18HBQTNLLM"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]');
COMMIT;
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 搬迁事务经理（职位码: LI-99B5YCHVR）| 2026-11-29 | 编码区间 SK123620~SK123639 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123620', '搬迁项目团队与调度', '["项目团队调度"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123621', '订单派车与路线优化', '["派车路线优化"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123622', '搬运工人培训与规范', '["工人培训规范"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123623', '搬运安全与工伤防范', '["搬运安全防范"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123624', '车辆维保与油耗管理', '["车辆维保油耗"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'LLM_GEN', 'SK123458', 3, 2, NULL),
  ('SK123625', '客户投诉与赔付处理', '["投诉赔付处理"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123626', '成本毛利与报价体系', '["成本报价体系"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123627', '旺季运力与外协调配', '["旺季外协调配"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('EXP123628', '有搬迁团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["搬迁管理两年以上","团队十人以上"]}', '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123629', '企业搬迁投标与方案', '["企业搬迁投标"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123630', '贵重运输与保险对接', '["贵重保险对接"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('TOL123631', '订单系统与司机App管理', '["订单司机App管理"]', 'TOOL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123632', '回单与货款结算管理', '["回单结算管理"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123633', '市内通行与货车限行应对', '["货车限行应对"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123634', '雨天防护与货物苫盖', '["雨天苫盖防护"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123635', '仓储库房与中转管理', '["库房中转管理"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123636', '月度经营复盘与目标', '["月度经营复盘"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'LLM_GEN', 'SK123458', 3, 2, NULL),
  ('SK123637', '异业合作与物业渠道', '["异业物业渠道"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123638', '破损率与丢失率控制', '["破损丢失控制"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123639', '司机安全例会教育', '["司机安全例会"]', 'SKILL', NULL, '["LI-99B5YCHVR"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123624 车辆维保与油耗管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123636 月度经营复盘与目标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 包裹分拣搬运员（职位码: LI-859TKG4A2）| 2026-11-29 | 编码区间 TOL123640~SK123659 | 来源清单 [992000017] 快递暂行条例 | 国务院 | https://flk.npc.gov.cn | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL123640', '包裹扫码与分拣线操作', '["扫码分拣操作"]', 'TOOL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123641', '按区段与路向分拣', '["区段路向分拣"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123642', '大件重货搬运姿势与技巧', '["重货搬运技巧"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123643', '易碎与贵重件专区处理', '["易碎贵重专区"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123644', '错分件拦截与更正', '["错分拦截更正"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123645', '破损件登记与上报', '["破损登记上报"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123646', '月台装车与码放规范', '["月台装车码放"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('TOL123647', '液压车与手推车使用', '["液压手推车使用"]', 'TOOL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('EXP123648', '有分拣搬运经验与效率达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["分拣搬运半年以上","效率准确率达标"]}', '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123649', '夜班排班与工间休整', '["夜班排班休整"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123650', '劳保手套与护腰使用', '["劳保护腰使用"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123651', '场地安全与通道畅通', '["场地通道安全"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123652', '旺季高峰支援与加班', '["高峰支援加班"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('TOL123653', '扫描枪与巴枪充电管理', '["巴枪充电管理"]', 'TOOL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123654', '违禁品初筛与上报', '["违禁品初筛"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123655', '交接班数量与异常移交', '["交接数量移交"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123656', '散落件与无主件处理', '["无主件处理"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123657', '消防与充电区安全', '["消防充电安全"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123658', '冷暖季节防护与补水', '["季节防护补水"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123659', '文明装卸与轻拿轻放', '["文明轻拿轻放"]', 'SKILL', NULL, '["LI-859TKG4A2"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]');
COMMIT;
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 装卸搬运（职位码: 51-17QARNS84H）| 2026-11-29 | 编码区间 SK123660~SK123679 | 来源清单 [992000017] 快递暂行条例 | 国务院 | https://flk.npc.gov.cn | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123660', '货物装卸与堆码规范', '["装卸堆码规范"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123661', '叉车配合与人机安全距离', '["叉车人机安全"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123662', '托盘与缠绕膜打包', '["托盘缠膜打包"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123663', '装卸清单核对与签认', '["装卸清单签认"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123664', '重物双人搬运与协作', '["双人搬运协作"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123665', '库房搬运与定位摆放', '["库房定位摆放"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123666', '装卸区域车辆引导', '["装卸车辆引导"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('EXP123667', '有装卸搬运经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["装卸一年以上","安全零事故"]}', '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123668', '劳保穿戴与防砸防滑', '["劳保防砸防滑"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123669', '雨季防潮与苫盖', '["雨季防潮苫盖"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123670', '贵重与危险品装卸禁忌', '["危险品装卸禁忌"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123671', '装卸损耗与破损登记', '["损耗破损登记"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123672', '装卸计件与效率统计', '["计件效率统计"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123673', '作业前热身与防扭伤', '["热身防扭伤"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123674', '消防通道与禁烟管理', '["消防禁烟管理"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123675', '夜班照明与安全巡查', '["夜班照明巡查"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('TOL123676', '装卸工具检查与报修', '["工具检查报修"]', 'TOOL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123677', '交接班在途与在场货物移交', '["在途货物移交"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123678', '高温防暑与轮换作业', '["高温轮换作业"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123679', '装卸现场秩序与司机沟通', '["现场司机沟通"]', 'SKILL', NULL, '["51-17QARNS84H"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]');
COMMIT;
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 装卸搬运（职位码: JM-1FY8J91KKN）| 2026-11-29 | 编码区间 SK123680~SK123699 | 来源清单 [992000017] 快递暂行条例 | 国务院 | https://flk.npc.gov.cn [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123680', '散货与整托盘装卸', '["散货整托装卸"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123681', '车厢码放与重心平衡', '["车厢重心码放"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123682', '上下货交接清点', '["上下货清点"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123683', '搬运路线与电梯协调', '["搬运电梯协调"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123684', '搬运成品保护与包材使用', '["成品保护包材"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123685', '作业异常与货物破损上报', '["破损异常上报"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('EXP123686', '有装卸作业经验与体力达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["装卸半年以上","体检合格"]}', '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123687', '登高车与货梯安全乘用', '["货梯安全乘用"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123688', '货物标签朝向与倒置标志', '["标签倒置标志"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123689', '劳保鞋与手套规范穿戴', '["劳保鞋手套穿戴"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123690', '装卸班前会与任务分工', '["班前任务分工"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123691', '装车拍照与留证', '["装车拍照留证"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123692', '散落物清理与场地复原', '["场地清理复原"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123693', '恶劣天气作业暂停标准', '["恶劣天气暂停"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123694', '与小叉车推车的配合', '["叉车推车配合"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123695', '加班与计件工资核对', '["计件工资核对"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000003]'),
  ('SK123696', '仓库月度盘点协助', '["月度盘点协助"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123697', '防火防盗与库门管理', '["防火防盗库门"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123698', '货物淋湿与受潮处理', '["淋湿受潮处理"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]'),
  ('SK123699', '装卸纪律与禁跑禁跳', '["装卸纪律禁跑"]', 'SKILL', NULL, '["JM-1FY8J91KKN"]', 'STANDARD', 'SK123458', 3, 2, '[992000017]');
COMMIT;
-- BATCH: 行业 BOSS-039 其他生活服务 × 职位 快递分拣（职位码: JM-1DL82KFNIH）| 2026-11-29 | 编码区间 TOL123700~SK123719 | 来源清单 [992000017] 快递暂行条例 | 国务院 | https://flk.npc.gov.cn | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL123700', '分拣机操作与参数设置', '["分拣机操作"]', 'TOOL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123701', '三段码与路向识别', '["三段码识别"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123702', '错分漏分自查与纠偏', '["错漏分纠偏"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123703', '异形件与大件人工分拣', '["异形大件分拣"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123704', '分拣效率与班次指标', '["分拣效率指标"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123705', '破损开箱与内件核对', '["破损内件核对"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123706', '问题件滞留与退回处理', '["问题件退回"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('TOL123707', '巴枪扫描与数据上传', '["巴枪数据上传"]', 'TOOL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('EXP123708', '有快递分拣经验与准确率', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["分拣一年以上","错分率达标"]}', '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123709', '高峰大促运力增援', '["大促运力增援"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123710', '场地线路与格口维护', '["格口线路维护"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123711', '禁寄物品识别与上报', '["禁寄物品上报"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123712', '夜班安全与疲劳管理', '["夜班疲劳管理"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123713', '皮带机急停与安全操作', '["皮带机急停操作"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123714', '交接班邮件量与遗留移交', '["交接遗留移交"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123715', '贵重与生鲜件专项处理', '["贵重生鲜专项"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123716', '分拣场照明与地面积水处理', '["分拣场积水处理"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123717', '面单信息模糊件处理', '["面单模糊处理"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123718', '防火消防与充电桩安全', '["充电桩消防安全"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]'),
  ('SK123719', '文明作业与轻抛重抛分离', '["轻抛重抛分离"]', 'SKILL', NULL, '["JM-1DL82KFNIH"]', 'STANDARD', 'SK123459', 3, 2, '[992000017]');
COMMIT;

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100021] BOSS-039 其他生活服务 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-039_其他生活服务.sql
-- BATCH: 行业 BOSS-039 其他生活服务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420304~EXP420316 | 来源清单 [998100021] | 覆盖: 13条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420304', '给排水管道安装经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 50 户以上给排水管道安装"}', '["LI-13489AJ6ES"]', 'MINED', 'SK123455', 3, 2, '[998100021]'),
  ('EXP420305', '管网漏损排查经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 10 个以上片区管网漏损排查专项"}', '["LI-1E70R5OPSO"]', 'MINED', 'SK123455', 3, 2, '[998100021]'),
  ('EXP420306', '草坪修剪养护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"养护 5 万平米以上草坪并保持达标"}', '["LI-AX4JGHCBJ"]', 'MINED', 'SK123456', 3, 2, '[998100021]'),
  ('EXP420307', '花卉温室栽培经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 1000 盆以上温室花卉栽培周期"}', '["JB-15UNJIJKP5"]', 'MINED', 'SK123456', 3, 2, '[998100021]'),
  ('EXP420308', '市政绿化带养护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 10 公里以上市政绿化带养护"}', '["YP-1U3LAEN3AZ"]', 'MINED', 'SK123456', 3, 2, '[998100021]'),
  ('EXP420309', '殡仪告别仪式主持经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主持 100 场以上告别仪式且零投诉"}', '["LI-7PAJLZ8YD"]', 'MINED', 'SK123457', 3, 2, '[998100021]'),
  ('EXP420310', '骨灰寄存管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 2000 位以上骨灰寄存档案"}', '["LI-T78KIJQXK"]', 'MINED', 'SK123457', 3, 2, '[998100021]'),
  ('EXP420311', '搬家方案报价经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 单以上搬家方案与报价成单"}', '["LI-18HBQTNLLM"]', 'MINED', 'SK123458', 3, 2, '[998100021]'),
  ('EXP420312', '搬迁车辆调度经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"调度 10 台以上搬迁车辆并准时率达标"}', '["LI-99B5YCHVR"]', 'MINED', 'SK123458', 3, 2, '[998100021]'),
  ('EXP420313', '快件分拣线操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"操作分拣线 6 个月以上准确率达标"}', '["LI-859TKG4A2"]', 'MINED', 'SK123459', 3, 2, '[998100021]'),
  ('EXP420314', '大件家具搬运固定经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 500 件以上大件家具搬运与固定"}', '["51-17QARNS84H"]', 'MINED', 'SK123458', 3, 2, '[998100021]'),
  ('EXP420315', '家电拆装搬运经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 300 台以上家电拆装搬运零损坏"}', '["JM-1FY8J91KKN"]', 'MINED', 'SK123458', 3, 2, '[998100021]'),
  ('EXP420316', '快递网点卸货分拣经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"承担网点卸货分拣 6 个月以上无差错"}', '["JM-1DL82KFNIH"]', 'MINED', 'SK123459', 3, 2, '[998100021]');
COMMIT;
-- [REVIEW] EXP420304 给排水管道安装经验 待人工复核
-- [REVIEW] EXP420305 管网漏损排查经验 待人工复核
-- [REVIEW] EXP420306 草坪修剪养护经验 待人工复核
-- [REVIEW] EXP420307 花卉温室栽培经验 待人工复核
-- [REVIEW] EXP420308 市政绿化带养护经验 待人工复核
-- [REVIEW] EXP420309 殡仪告别仪式主持经验 待人工复核
-- [REVIEW] EXP420310 骨灰寄存管理经验 待人工复核
-- [REVIEW] EXP420311 搬家方案报价经验 待人工复核
-- [REVIEW] EXP420312 搬迁车辆调度经验 待人工复核
-- [REVIEW] EXP420313 快件分拣线操作经验 待人工复核
-- [REVIEW] EXP420314 大件家具搬运固定经验 待人工复核
-- [REVIEW] EXP420315 家电拆装搬运经验 待人工复核
-- [REVIEW] EXP420316 快递网点卸货分拣经验 待人工复核
