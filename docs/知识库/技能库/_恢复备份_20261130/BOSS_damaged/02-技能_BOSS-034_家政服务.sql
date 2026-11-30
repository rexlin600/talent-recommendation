-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-034 家政服务 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-034 家政服务 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK121056~SK121061 | 来源清单 - | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121056', '家政服务技能域', '["家政服务技能树"]', 'SKILL', NULL, '["51-6PISB2EAE","JM-2MTEBOKD8K","DZ-28GWC3EDSX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK121057', '综合家政服务', '[]', 'SKILL', NULL, '["51-6PISB2EAE","JM-2MTEBOKD8K","LI-NI28RBEKB"]', 'LLM_GEN', 'SK121056', 2, 2, NULL),
  ('SK121058', '保洁与家居维护', '[]', 'SKILL', NULL, '["DZ-28GWC3EDSX","LI-1YTIPL3NAD","LI-D9C61J9E9"]', 'LLM_GEN', 'SK121056', 2, 2, NULL),
  ('SK121059', '母婴与育儿', '[]', 'SKILL', NULL, '["JM-VFJJE4ELY","LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121056', 2, 2, NULL),
  ('SK121060', '养老照护', '[]', 'SKILL', NULL, '["JM-EGEDIQE19","JC-DXRD98YWB"]', 'LLM_GEN', 'SK121056', 2, 2, NULL),
  ('SK121061', '品质生活服务', '[]', 'SKILL', NULL, '["JC-26OFG5JM87","FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121056', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK121056 家政服务技能域 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121057 综合家政服务 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121058 保洁与家居维护 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121059 母婴与育儿 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121060 养老照护 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121061 品质生活服务 | 结构节点 LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 家政服务（职位码: 51-6PISB2EAE）| 2026-11-29 | 编码区间 SK121062~EXP121080 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121062', '日常保洁与房间整理', '["日常保洁"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121063', '衣物洗涤与晾晒收纳', '["衣物洗涤"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121064', '熨烫与叠放整理', '["熨烫叠放"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121065', '三餐制作与家常菜', '["家常菜制作"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121066', '采买记账与清单管理', '["采买记账"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121067', '冰箱食品管理与效期', '["冰箱食品管理"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121068', '家庭收纳与空间规划', '["家庭收纳"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121069', '家电日常清洁', '["家电清洁"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121070', '地板养护与打蜡', '["地板养护"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121071', '玻璃与窗纱清洁', '["玻璃清洁"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121072', '绿植浇水养护', '["绿植浇水"]', 'SKILL', NULL, '["51-6PISB2EAE","LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121073', '雇主家庭规则遵守', '["家庭规则遵守"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121074', '私密信息与财物边界', '["财物边界"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121075', '出入登记与考勤配合', '["考勤配合"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121076', '与雇主的日常沟通', '["雇主沟通"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121077', '布艺沙发与地毯养护', '["布艺养护"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121078', '季节大扫除与除螨', '["除螨大扫除"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121079', '老人儿童同住家庭照看配合', '["老幼同住配合"]', 'SKILL', NULL, '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('EXP121080', '有住家家政经验与雇主续签记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["三年以上家政经验","有雇主续签记录"]}', '["51-6PISB2EAE"]', 'LLM_GEN', 'SK121057', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121062 日常保洁与房间整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121063 衣物洗涤与晾晒收纳 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121064 熨烫与叠放整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121065 三餐制作与家常菜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121066 采买记账与清单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121067 冰箱食品管理与效期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121068 家庭收纳与空间规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121069 家电日常清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121070 地板养护与打蜡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121071 玻璃与窗纱清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121072 绿植浇水养护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121073 雇主家庭规则遵守 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121074 私密信息与财物边界 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121075 出入登记与考勤配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121076 与雇主的日常沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121077 布艺沙发与地毯养护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121078 季节大扫除与除螨 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121079 老人儿童同住家庭照看配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121080 有住家家政经验与雇主续签记录 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 家政（职位码: JM-2MTEBOKD8K）| 2026-11-29 | 编码区间 SK121081~EXP121098 | 来源清单 - | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121081', '钟点保洁作业', '["钟点保洁"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121082', '厨房油污深度处理', '["油污处理"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121083', '卫生间除垢与消毒', '["卫生间除垢"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121084', '餐后收拾与洗碗', '["餐后收拾"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121085', '简餐制作', '[]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121086', '衣物分类与洗衣机使用', '["衣物分类"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121087', '上门准时与服务时长管理', '["准时服务"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121088', '工具自带与耗材使用', '["工具耗材"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121089', '多户连续作业时间管理', '["多户作业"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121090', '平台接单与路线安排', '["平台接单"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121091', '客户物品损坏防范', '["物品损坏防范"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121092', '家居材质识别与对应清洁', '["材质清洁"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121093', '高层住宅安全作业', '["高层作业安全"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121094', '独居老人协助采购', '["协助采购"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121095', '与物业的出入配合', '["物业配合"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121096', '临时加班与加项沟通', '["加项沟通"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121097', '双方沟通与服务确认', '["服务确认"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('EXP121098', '有平台接单家政经验与高好评率', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["平台家政一年以上","好评率95以上"]}', '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121081 钟点保洁作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121082 厨房油污深度处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121083 卫生间除垢与消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121084 餐后收拾与洗碗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121085 简餐制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121086 衣物分类与洗衣机使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121087 上门准时与服务时长管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121088 工具自带与耗材使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121089 多户连续作业时间管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121090 平台接单与路线安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121091 客户物品损坏防范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121092 家居材质识别与对应清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121093 高层住宅安全作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121094 独居老人协助采购 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121095 与物业的出入配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121096 临时加班与加项沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121097 双方沟通与服务确认 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121098 有平台接单家政经验与高好评率 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 家政/保洁（职位码: DZ-28GWC3EDSX）| 2026-11-29 | 编码区间 SK121099~EXP121117 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121099', '楼道电梯保洁', '[]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121100', '大堂与门厅清洁', '["大堂清洁"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121101', '垃圾收集与分类清运', '["垃圾清运"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121102', '消毒液配比与使用', '["消毒液配比"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121103', '清洁工具分区使用', '["工具分区"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121104', '公共区域循环保洁', '["循环保洁"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121105', '雨天入口防滑处理', '["入口防滑"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121106', '电梯轿厢消毒记录', '["轿厢消毒"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121107', '垃圾房管理与异味控制', '["垃圾房管理"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121108', '保洁巡检表填写', '["巡检表填写"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121109', '业主沟通与投诉响应', '["业主沟通"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121110', '石材地面养护配合', '["石材养护"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121111', '地下车库清扫', '["车库清扫"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121112', '开荒保洁作业', '["开荒保洁"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121113', '突发污染应急清理', '["应急清理"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121114', '蚊蝇高发期消杀配合', '["消杀配合"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121115', '外窗清洁的高空配合', '["外窗清洁配合"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121116', '保洁车摆放与通道畅通', '["保洁车管理"]', 'SKILL', NULL, '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('EXP121117', '有住宅小区物业保洁经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["物业保洁一年以上","班组协作顺畅"]}', '["DZ-28GWC3EDSX"]', 'LLM_GEN', 'SK121058', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121099 楼道电梯保洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121100 大堂与门厅清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121101 垃圾收集与分类清运 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121102 消毒液配比与使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121103 清洁工具分区使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121104 公共区域循环保洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121105 雨天入口防滑处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121106 电梯轿厢消毒记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121107 垃圾房管理与异味控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121108 保洁巡检表填写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121109 业主沟通与投诉响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121110 石材地面养护配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121111 地下车库清扫 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121112 开荒保洁作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121113 突发污染应急清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121114 蚊蝇高发期消杀配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121115 外窗清洁的高空配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121116 保洁车摆放与通道畅通 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121117 有住宅小区物业保洁经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 家政专员（职位码: LI-NI28RBEKB）| 2026-11-29 | 编码区间 SK121118~EXP121133 | 来源清单 - | 覆盖: 新建16词复用4词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121118', '客户需求分析与阿姨匹配', '["需求匹配"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121119', '服务员派遣与调度', '["服务员派遣"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121120', '面试组织与简历筛选', '["面试组织"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121121', '服务回访与满意度跟踪', '["服务回访"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121122', '纠纷调解与换人处理', '["纠纷调解"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121123', '服务员培训组织', '["服务员培训"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121124', '证件审核与健康证核验', '["证件审核"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121125', '续约与转介绍经营', '["续约转介绍"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121126', '保险购买与风险告知', '["保险风险告知"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121127', '报价与套餐设计', '["报价套餐"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('TOL121128', '平台录入与信息管理', '["平台信息管理"]', 'TOOL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121129', '投诉工单闭环', '[]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121130', '保洁维修等品类协作', '["品类协作"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121131', '月嫂育儿嫂品类基础知识', '["品类基础知识"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('SK121132', '服务员星级评定', '["星级评定"]', 'SKILL', NULL, '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL),
  ('EXP121133', '有家政门店调度与运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["家政专员一年以上","有续约率成果"]}', '["LI-NI28RBEKB"]', 'LLM_GEN', 'SK121057', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121118 客户需求分析与阿姨匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121119 服务员派遣与调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121120 面试组织与简历筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121121 服务回访与满意度跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121122 纠纷调解与换人处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121123 服务员培训组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121124 证件审核与健康证核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121125 续约与转介绍经营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121126 保险购买与风险告知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121127 报价与套餐设计 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121128 平台录入与信息管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121129 投诉工单闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121130 保洁维修等品类协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121131 月嫂育儿嫂品类基础知识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121132 服务员星级评定 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121133 有家政门店调度与运营经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 保姆陪护（职位码: JM-VFJJE4ELY）| 2026-11-29 | 编码区间 SK121134~EXP121152 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121134', '日常起居照料', '["起居照料"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121135', '一日三餐与病号餐', '["病号餐"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121136', '用药提醒与记录', '["用药提醒"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121137', '陪同就医与取药', '["陪同就医"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121138', '洗澡擦身与翻身', '["洗澡翻身"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121139', '失能老人移位护理', '["移位护理"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121140', '压疮预防与观察', '["压疮预防"]', 'SKILL', NULL, '["JM-VFJJE4ELY","JM-EGEDIQE19"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121141', '走失防范与看护', '["走失防范"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121142', '生命体征日常观察', '["生命体征观察"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121143', '异常情况紧急联系', '["紧急联系"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('TOL121144', '轮椅与助行器使用', '["助行器使用"]', 'TOOL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121145', '老人情绪陪伴', '["情绪陪伴"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121146', '康复锻炼协助', '[]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121147', '鼻饲尿管等管路照护配合', '["管路照护配合"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121148', '痴呆老人行为应对', '["痴呆照护"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121149', '跌倒预防与环境改造建议', '["跌倒预防"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121150', '隔离照护与消毒', '["隔离照护"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121151', '夜间巡房与睡眠照护', '["夜间巡房"]', 'SKILL', NULL, '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('EXP121152', '有医院护工或家庭陪护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["陪护两年以上","失能照护案例"]}', '["JM-VFJJE4ELY"]', 'LLM_GEN', 'SK121059', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121134 日常起居照料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121135 一日三餐与病号餐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121136 用药提醒与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121137 陪同就医与取药 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121138 洗澡擦身与翻身 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121139 失能老人移位护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121140 压疮预防与观察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121141 走失防范与看护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121142 生命体征日常观察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121143 异常情况紧急联系 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121144 轮椅与助行器使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121145 老人情绪陪伴 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121146 康复锻炼协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121147 鼻饲尿管等管路照护配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121148 痴呆老人行为应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121149 跌倒预防与环境改造建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121150 隔离照护与消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121151 夜间巡房与睡眠照护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121152 有医院护工或家庭陪护经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 育儿助理（职位码: LI-1P3EC3XJ61）| 2026-11-29 | 编码区间 SK121153~EXP121169 | 来源清单 - | 覆盖: 新建17词复用3词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121153', '婴儿日常照料', '["婴儿照料"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121154', '冲奶粉与喂奶拍嗝', '["喂奶拍嗝"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('MED121155', '婴儿抚触与被动操', '["婴儿抚触"]', 'METHOD', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121156', '尿布更换与臀部护理', '["臀部护理"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121157', '婴儿睡眠管理', '["睡眠管理"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121158', '婴儿常见不适观察', '["常见不适观察"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121159', '体温测量与记录', '["体温测量"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121160', '户外活动与日光浴', '["户外活动"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121161', '早期启蒙与亲子互动', '["亲子互动"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121162', '儿童安全防护', '[]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121163', '幼儿园接送配合', '["接送配合"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121164', '辅食过敏观察与记录', '["过敏观察"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121165', '儿童衣物与用品采买', '["用品采买"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121166', '视屏产品使用管控', '["视屏管控"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121167', '儿童伤害急救常识', '["儿童伤害急救"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('SK121168', '与家长的育儿理念沟通', '["育儿理念沟通"]', 'SKILL', NULL, '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL),
  ('EXP121169', '有育婴员证书与多胎照护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持育婴员证","有多胎照护经验"]}', '["LI-1P3EC3XJ61"]', 'LLM_GEN', 'SK121059', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121153 婴儿日常照料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121154 冲奶粉与喂奶拍嗝 | LLM_GEN 待人工补充来源
-- [REVIEW] MED121155 婴儿抚触与被动操 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121156 尿布更换与臀部护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121157 婴儿睡眠管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121158 婴儿常见不适观察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121159 体温测量与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121160 户外活动与日光浴 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121161 早期启蒙与亲子互动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121162 儿童安全防护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121163 幼儿园接送配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121164 辅食过敏观察与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121165 儿童衣物与用品采买 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121166 视屏产品使用管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121167 儿童伤害急救常识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121168 与家长的育儿理念沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121169 有育婴员证书与多胎照护经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 养老护理（职位码: JM-EGEDIQE19）| 2026-11-29 | 编码区间 SK121170~EXP121185 | 来源清单 - | 覆盖: 新建16词复用4词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121170', '协助进食与饮水', '["协助进食"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121171', '体位转移与翻身叩背', '["翻身叩背"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121172', '失智照护与沟通技巧', '["失智照护"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121173', '用药管理与药盒分装', '["药盒分装"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121174', '血压血糖测量记录', '["血压血糖测量"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121175', '跌倒风险评估', '[]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121176', '临终关怀基础', '["临终关怀"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121177', '认知训练与怀旧活动', '["认知训练"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121178', '老人营养餐制作', '["营养餐制作"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121179', '安全防护与紧急呼叫', '["紧急呼叫"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121180', '失禁照护与纸尿裤更换', '["失禁照护"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121181', '助浴与洗头服务', '["助浴洗头"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121182', '吞咽障碍进食照护', '["吞咽照护"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121183', '慢病老人日常监测', '["慢病日常监测"]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121184', '文娱活动组织', '[]', 'SKILL', NULL, '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('EXP121185', '有养老护理员证与机构照护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持养老护理员证","机构照护一年以上"]}', '["JM-EGEDIQE19"]', 'LLM_GEN', 'SK121060', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121170 协助进食与饮水 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121171 体位转移与翻身叩背 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121172 失智照护与沟通技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121173 用药管理与药盒分装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121174 血压血糖测量记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121175 跌倒风险评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121176 临终关怀基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121177 认知训练与怀旧活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121178 老人营养餐制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121179 安全防护与紧急呼叫 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121180 失禁照护与纸尿裤更换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121181 助浴与洗头服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121182 吞咽障碍进食照护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121183 慢病老人日常监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121184 文娱活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121185 有养老护理员证与机构照护经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 养老护理师（职位码: JC-DXRD98YWB）| 2026-11-29 | 编码区间 SK121186~EXP121205 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121186', '护理计划制定', '["护理计划"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121187', '护理评估与分级', '["护理评估分级"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121188', '压疮评估与伤口记录', '["压疮评估记录"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121189', '管路护理配合', '[]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121190', '用药三查七对执行', '["三查七对"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121191', '康复训练计划执行', '["康复计划执行"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121192', '护理文书书写', '["护理文书"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121193', '院感防控与手卫生', '["院感防控"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121194', '急救配合与呼救流程', '["急救配合"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121195', '临终关怀与家属陪伴', '["临终关怀陪伴"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121196', '护理带教与督导', '["护理带教"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121197', '营养评估与膳食建议', '["营养评估"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121198', '心理支持技巧', '[]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('TOL121199', '智能监测设备使用', '["监测设备使用"]', 'TOOL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121200', '糖尿病足与皮肤观察', '["糖尿病足观察"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121201', '吞咽功能评估配合', '["吞咽评估配合"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121202', '疼痛评估与报告', '["疼痛评估报告"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121203', '护理质量检查与改进', '["护理质量改进"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('SK121204', '多病共存老人综合照护', '["多病共存照护"]', 'SKILL', NULL, '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL),
  ('EXP121205', '有护理师证书与护理组长经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持护理师证","组长或带教经验"]}', '["JC-DXRD98YWB"]', 'LLM_GEN', 'SK121060', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121186 护理计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121187 护理评估与分级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121188 压疮评估与伤口记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121189 管路护理配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121190 用药三查七对执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121191 康复训练计划执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121192 护理文书书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121193 院感防控与手卫生 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121194 急救配合与呼救流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121195 临终关怀与家属陪伴 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121196 护理带教与督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121197 营养评估与膳食建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121198 心理支持技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121199 智能监测设备使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121200 糖尿病足与皮肤观察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121201 吞咽功能评估配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121202 疼痛评估与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121203 护理质量检查与改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121204 多病共存老人综合照护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121205 有护理师证书与护理组长经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 保洁及家务人员（职位码: LI-1YTIPL3NAD）| 2026-11-29 | 编码区间 SK121206~EXP121224 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121206', '全屋日常保洁', '["全屋保洁"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121207', '厨房清洁去油', '["厨房去油"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121208', '卫浴清洁消毒', '["卫浴消毒"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121209', '家具打蜡保养', '["家具打蜡"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121210', '窗帘床品换洗', '["床品换洗"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121211', '鞋包护理擦拭', '["鞋包护理"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121212', '玩具与儿童用品清洁', '["玩具清洁"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121213', '垃圾分类与处理', '["垃圾分类处理"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121214', '清洁剂安全使用', '["清洁剂安全"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121215', '高处除尘作业', '["高处除尘"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121216', '电器表面清洁', '[]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121217', '家庭衣物管理', '["衣物管理"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121218', '简单缝补与钉扣', '["缝补钉扣"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121219', '冰箱整理与食品效期检查', '["食品效期检查"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121220', '宠物毛发清理', '[]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121221', '搬家前后整理配合', '["搬家整理"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121222', '插花与餐桌布置基础', '["餐桌布置"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121223', '全屋收纳与断舍离协助', '["收纳断舍离"]', 'SKILL', NULL, '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('EXP121224', '有住家保洁与家务复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["住家家务两年以上","多技能复合"]}', '["LI-1YTIPL3NAD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121206 全屋日常保洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121207 厨房清洁去油 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121208 卫浴清洁消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121209 家具打蜡保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121210 窗帘床品换洗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121211 鞋包护理擦拭 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121212 玩具与儿童用品清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121213 垃圾分类与处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121214 清洁剂安全使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121215 高处除尘作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121216 电器表面清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121217 家庭衣物管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121218 简单缝补与钉扣 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121219 冰箱整理与食品效期检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121220 宠物毛发清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121221 搬家前后整理配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121222 插花与餐桌布置基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121223 全屋收纳与断舍离协助 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121224 有住家保洁与家务复合经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 保洁维护员（职位码: LI-D9C61J9E9）| 2026-11-29 | 编码区间 SK121225~SK121244 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121225', '楼宇公共区域保洁', '["楼宇保洁"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121226', '卫生间巡回保洁', '["巡回保洁"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121227', '电梯扶梯清洁', '[]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121228', '会议室与办公室保洁', '["办公室保洁"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121229', '垃圾清运与消杀', '["垃圾清运消杀"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121230', '保洁工具与药剂管理', '["工具药剂管理"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121231', '简单水电小维修', '["水电小维修"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121232', '灯管更换与登高作业', '["灯管更换"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121233', '门锁五金调试', '["门锁调试"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121234', '绿化浇灌与修剪', '["绿化浇灌修剪"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121235', '雪天除雪防滑', '["除雪防滑"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121236', '保洁记录与巡更打卡', '["巡更打卡"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121237', '与物业工程部的协作', '["物业协作"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121238', '大理石与地砖养护', '["大理石养护"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121239', '外墙与公共玻璃清洁', '["公共玻璃清洁"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121240', '库房整理与物资盘点', '["库房盘点"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121241', '应急疏通与简易管道处理', '["应急疏通"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121242', '消防通道巡查配合', '["消防通道巡查"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('TOL121243', '保洁机械操作', '[]', 'TOOL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121244', '保洁外包监督配合', '["外包监督配合"]', 'SKILL', NULL, '["LI-D9C61J9E9"]', 'LLM_GEN', 'SK121058', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121225 楼宇公共区域保洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121226 卫生间巡回保洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121227 电梯扶梯清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121228 会议室与办公室保洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121229 垃圾清运与消杀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121230 保洁工具与药剂管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121231 简单水电小维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121232 灯管更换与登高作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121233 门锁五金调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121234 绿化浇灌与修剪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121235 雪天除雪防滑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121236 保洁记录与巡更打卡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121237 与物业工程部的协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121238 大理石与地砖养护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121239 外墙与公共玻璃清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121240 库房整理与物资盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121241 应急疏通与简易管道处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121242 消防通道巡查配合 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121243 保洁机械操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121244 保洁外包监督配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 家庭保洁师（职位码: JC-4RTQ1P5WU）| 2026-11-29 | 编码区间 SK121245~EXP121263 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121245', '全屋深度保洁方案', '["深度保洁方案"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121246', '开荒保洁施工', '[]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121247', '油烟机拆洗', '[]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121248', '空调滤网清洗', '[]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121249', '冰箱深度清洁除霜', '["冰箱除霜"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121250', '沙发床垫除螨', '["除螨服务"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121251', '地毯清洗养护', '[]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121252', '瓷砖美缝基础处理', '["美缝处理"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121253', '玻璃全方位清洁', '[]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('TOL121254', '高压清洗机使用', '["高压清洗机"]', 'TOOL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121255', '蒸汽消毒作业', '["蒸汽消毒"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121256', '保洁效果验收与客户确认', '["保洁验收"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121257', '服务定价与工时估算', '["工时估算"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121258', '木质家具养护上油', '["木质家具养护"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121259', '全屋除尘与螨虫防控方案', '["螨虫防控方案"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('TOL121260', '擦窗机器人协助作业', '["擦窗机器人"]', 'TOOL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121261', '客户物品保护与遮蔽', '["物品遮蔽保护"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121262', '保洁工具车与耗材配置', '["耗材配置"]', 'SKILL', NULL, '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('EXP121263', '有家电清洗专项与上门平台经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["家电清洗专项一年以上","上门服务经验"]}', '["JC-4RTQ1P5WU"]', 'LLM_GEN', 'SK121058', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121245 全屋深度保洁方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121246 开荒保洁施工 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121247 油烟机拆洗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121248 空调滤网清洗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121249 冰箱深度清洁除霜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121250 沙发床垫除螨 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121251 地毯清洗养护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121252 瓷砖美缝基础处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121253 玻璃全方位清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121254 高压清洗机使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121255 蒸汽消毒作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121256 保洁效果验收与客户确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121257 服务定价与工时估算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121258 木质家具养护上油 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121259 全屋除尘与螨虫防控方案 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121260 擦窗机器人协助作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121261 客户物品保护与遮蔽 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121262 保洁工具车与耗材配置 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121263 有家电清洗专项与上门平台经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 保洁岗（职位码: JC-WUFK44AFD）| 2026-11-29 | 编码区间 SK121264~EXP121283 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121264', '责任区域划分与巡扫', '["责任区域巡扫"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121265', '洗手间耗材补充', '["耗材补充"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121266', '大堂迎宾区保洁', '["迎宾区保洁"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121267', '电梯按键消毒', '["按键消毒"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121268', '垃圾桶清洗更换', '["垃圾桶清洗"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121269', '岗亭与中控区清扫', '["岗亭清扫"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121270', '雨伞架与门垫管理', '["门垫管理"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121271', '异味源排查', '["异味排查"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121272', '节假日高峰保洁', '["高峰保洁"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('TOL121273', '电瓶保洁车充电管理', '["电瓶保洁车管理"]', 'TOOL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121274', '公区消毒台账', '["消毒台账"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121275', '绿地捡拾与烟头清理', '["烟头清理"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121276', '雨水篦子与排水口清理', '["排水口清理"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121277', '顾客问询指引协助', '["问询指引协助"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121278', '警示牌摆放与防滑提示', '["警示牌摆放"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121279', '失物寻回与上交流程', '["失物上交"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121280', '保洁质量标准执行', '["质量标准执行"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('TOL121281', '洗地机使用', '[]', 'TOOL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('SK121282', '防疫消杀作业配合', '["消杀作业配合"]', 'SKILL', NULL, '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL),
  ('EXP121283', '有商场综合体保洁经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["综合体保洁一年以上","高峰保障经验"]}', '["JC-WUFK44AFD"]', 'LLM_GEN', 'SK121058', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121264 责任区域划分与巡扫 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121265 洗手间耗材补充 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121266 大堂迎宾区保洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121267 电梯按键消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121268 垃圾桶清洗更换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121269 岗亭与中控区清扫 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121270 雨伞架与门垫管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121271 异味源排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121272 节假日高峰保洁 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121273 电瓶保洁车充电管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121274 公区消毒台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121275 绿地捡拾与烟头清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121276 雨水篦子与排水口清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121277 顾客问询指引协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121278 警示牌摆放与防滑提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121279 失物寻回与上交流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121280 保洁质量标准执行 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121281 洗地机使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121282 防疫消杀作业配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121283 有商场综合体保洁经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 生活管家（职位码: JC-26OFG5JM87）| 2026-11-29 | 编码区间 SK121284~SK121303 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121284', '家庭日程与行程管理', '["家庭日程管理"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121285', '家政人员统筹与监督', '["家政统筹监督"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121286', '家庭采购与供应商管理', '["家庭供应商管理"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121287', '私宴与聚会筹备', '["私宴筹备"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121288', '衣物养护与衣橱管理', '["衣橱管理"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121289', '高端保洁与品质标准', '["品质标准"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121290', '家庭财务票据整理', '["票据整理"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121291', '车辆保养与年检代办', '["车辆代办"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121292', '宠物照料统筹', '[]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121293', '家庭健康管理档案', '["健康管理档案"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121294', '子女教育事务协助', '["教育事务协助"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121295', '旅行规划与预订', '["旅行规划预订"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121296', '安全保密与隐私守则', '["隐私守则"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121297', '酒席宴请礼仪常识', '["宴请礼仪"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121298', '收藏品与名酒茶叶保管', '["收藏品保管"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('TOL121299', '智能家居设备管理', '["智能家居管理"]', 'TOOL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121300', '多宅管理与异地协调', '["多宅管理"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121301', '应急事件处置与联络', '["应急联络"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121302', '家庭安保与门禁体系配合', '["门禁体系配合"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121303', '红酒雪茄侍奉基础', '["红酒雪茄侍奉"]', 'SKILL', NULL, '["JC-26OFG5JM87"]', 'LLM_GEN', 'SK121061', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121284 家庭日程与行程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121285 家政人员统筹与监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121286 家庭采购与供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121287 私宴与聚会筹备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121288 衣物养护与衣橱管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121289 高端保洁与品质标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121290 家庭财务票据整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121291 车辆保养与年检代办 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121292 宠物照料统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121293 家庭健康管理档案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121294 子女教育事务协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121295 旅行规划与预订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121296 安全保密与隐私守则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121297 酒席宴请礼仪常识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121298 收藏品与名酒茶叶保管 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121299 智能家居设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121300 多宅管理与异地协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121301 应急事件处置与联络 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121302 家庭安保与门禁体系配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121303 红酒雪茄侍奉基础 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 安保/家政/维修（职位码: FJ-ESZ8SRKZH）| 2026-11-29 | 编码区间 SK121304~EXP121323 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121304', '门禁与监控值机', '["门禁监控值机"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121305', '出入登记与访客管理', '["访客管理"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121306', '巡逻打点与异常上报', '["巡逻打点"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121307', '消防设施巡检', '[]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121308', '水电小修与换灯', '["水电小修"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121309', '家具门窗五金维修', '["五金维修"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121310', '管道疏通与漏水应急', '["管道疏通应急"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121311', '家政派工协调', '[]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121312', '维修工单与回访', '["维修工单回访"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121313', '保洁质量抽查', '[]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121314', '应急事件先期处置', '["先期处置"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121315', '业主报修接待', '["报修接待"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121316', '工具与备件管理', '["工具备件管理"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121317', '监控录像调阅与保存', '["录像调阅"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121318', '高空抛物监控巡查', '["高空抛物巡查"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121319', '装修期间的管理配合', '["装修管理配合"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121320', '电动车充电区巡查', '["充电区巡查"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121321', '二次供水水箱巡查配合', '["水箱巡查配合"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('SK121322', '业主关系维护与社区活动', '["业主关系维护"]', 'SKILL', NULL, '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL),
  ('EXP121323', '有物业工程安保复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["工程安保复合两年以上","值班经验"]}', '["FJ-ESZ8SRKZH"]', 'LLM_GEN', 'SK121061', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121304 门禁与监控值机 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121305 出入登记与访客管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121306 巡逻打点与异常上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121307 消防设施巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121308 水电小修与换灯 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121309 家具门窗五金维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121310 管道疏通与漏水应急 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121311 家政派工协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121312 维修工单与回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121313 保洁质量抽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121314 应急事件先期处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121315 业主报修接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121316 工具与备件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121317 监控录像调阅与保存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121318 高空抛物监控巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121319 装修期间的管理配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121320 电动车充电区巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121321 二次供水水箱巡查配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121322 业主关系维护与社区活动 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121323 有物业工程安保复合经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-034 家政服务 × 职位 家政（职位码: JM-2MTEBOKD8K）修正批次 | 2026-11-29 | 编码区间 SK121324~SK121324 | 来源清单 - | 覆盖: 跨文件配对去重后补1词至20关联 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121324', '保洁工具箱与耗材配备标准', '["工具箱配备"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK121057', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121324 保洁工具箱与耗材配备标准 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100016] BOSS-034 家政服务 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-034_家政服务.sql
-- BATCH: 行业 BOSS-034 家政服务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420234~EXP420247 | 来源清单 [998100016] | 覆盖: 14条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽; 生活管家/保洁维护员原缺L2关联已补
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420234', '家庭餐食制作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担 1 户以上家庭三餐制作 6 个月以上"}', '["51-6PISB2EAE"]', 'MINED', 'SK121057', 3, 2, '[998100016]'),
  ('EXP420235', '家政平台接单服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"平台接单 200 单以上且好评率 95% 以上"}', '["JM-2MTEBOKD8K"]', 'MINED', 'SK121057', 3, 2, '[998100016]'),
  ('EXP420236', '家政订单调度排班经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 20 人以上家政阿姨的订单调度排班"}', '["LI-NI28RBEKB"]', 'MINED', 'SK121057', 3, 2, '[998100016]'),
  ('EXP420237', '开荒保洁施工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 50 套以上住宅开荒保洁施工"}', '["DZ-28GWC3EDSX"]', 'MINED', 'SK121058', 3, 2, '[998100016]'),
  ('EXP420238', '卧床老人翻身护理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"照护卧床老人 6 个月以上并规范翻身记录"}', '["JM-VFJJE4ELY"]', 'MINED', 'SK121059', 3, 2, '[998100016]'),
  ('EXP420239', '婴幼儿辅食制作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立制作 6 个月以上婴幼儿辅食并记录过敏源"}', '["LI-1P3EC3XJ61"]', 'MINED', 'SK121059', 3, 2, '[998100016]'),
  ('EXP420240', '老人用药提醒管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 3 位以上老人用药提醒且零差错"}', '["JM-EGEDIQE19"]', 'MINED', 'SK121060', 3, 2, '[998100016]'),
  ('EXP420241', '康复辅助训练陪同经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"陪同完成 50 次以上康复辅助训练"}', '["JC-DXRD98YWB"]', 'MINED', 'SK121060', 3, 2, '[998100016]'),
  ('EXP420242', '衣物熨烫收纳经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 500 件以上衣物熨烫与收纳"}', '["LI-1YTIPL3NAD"]', 'MINED', 'SK121058', 3, 2, '[998100016]'),
  ('EXP420243', '油烟机深度清洗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 100 台以上油烟机深度清洗"}', '["JC-4RTQ1P5WU"]', 'MINED', 'SK121058', 3, 2, '[998100016]'),
  ('EXP420244', '大理石地面养护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 5000 平米以上大理石地面养护施工"}', '["JC-WUFK44AFD"]', 'MINED', 'SK121058', 3, 2, '[998100016]'),
  ('EXP420245', '高空外墙清洗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"持证完成 30 栋以上高空外墙清洗作业"}', '["LI-D9C61J9E9"]', 'MINED', 'SK121058', 3, 2, '[998100016]'),
  ('EXP420246', '水电小修上门服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 200 单以上水电小修上门服务"}', '["FJ-ESZ8SRKZH"]', 'MINED', 'SK121061', 3, 2, '[998100016]'),
  ('EXP420247', '家庭宴会服务筹备经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"筹备执行 20 场以上家庭宴会服务"}', '["JC-26OFG5JM87"]', 'MINED', 'SK121057', 3, 2, '[998100016]');
COMMIT;
-- [REVIEW] EXP420234 家庭餐食制作经验 待人工复核
-- [REVIEW] EXP420235 家政平台接单服务经验 待人工复核
-- [REVIEW] EXP420236 家政订单调度排班经验 待人工复核
-- [REVIEW] EXP420237 开荒保洁施工经验 待人工复核
-- [REVIEW] EXP420238 卧床老人翻身护理经验 待人工复核
-- [REVIEW] EXP420239 婴幼儿辅食制作经验 待人工复核
-- [REVIEW] EXP420240 老人用药提醒管理经验 待人工复核
-- [REVIEW] EXP420241 康复辅助训练陪同经验 待人工复核
-- [REVIEW] EXP420242 衣物熨烫收纳经验 待人工复核
-- [REVIEW] EXP420243 油烟机深度清洗经验 待人工复核
-- [REVIEW] EXP420244 大理石地面养护经验 待人工复核
-- [REVIEW] EXP420245 高空外墙清洗经验 待人工复核
-- [REVIEW] EXP420246 水电小修上门服务经验 待人工复核
-- [REVIEW] EXP420247 家庭宴会服务筹备经验 待人工复核
