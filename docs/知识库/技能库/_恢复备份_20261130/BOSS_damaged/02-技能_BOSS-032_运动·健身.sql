-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-032 运动·健身 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK120700~SK120705 | 来源清单 - | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120700', '运动·健身技能域', '["运动健身技能树"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU","LI-EQJMDZH3C","LI-R0E626GTP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK120701', '健身与私教', '[]', 'SKILL', NULL, '["LI-1Y2AY9MYIU","LI-EQJMDZH3C","LI-R0E626GTP"]', 'LLM_GEN', 'SK120700', 2, 2, NULL),
  ('SK120702', '身心与团课', '[]', 'SKILL', NULL, '["LI-2HEUON5JDJ","LI-HEOI1JS0L","LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120700', 2, 2, NULL),
  ('SK120703', '水上与冰雪', '[]', 'SKILL', NULL, '["LI-1V86KOEDTM","LI-CY70GWZD3","LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120700', 2, 2, NULL),
  ('SK120704', '球类与专项', '[]', 'SKILL', NULL, '["LI-2C37X0LKFQ","LI-U37DNIBXV","LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120700', 2, 2, NULL),
  ('SK120705', '体能与科学训练', '[]', 'SKILL', NULL, '["LI-18WNPUA3VC","LI-5UL566LTJ"]', 'LLM_GEN', 'SK120700', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK120700 运动·健身技能域 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120701 健身与私教 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120702 身心与团课 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120703 水上与冰雪 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120704 球类与专项 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120705 体能与科学训练 | 结构节点 LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 健身教练（职位码: LI-1Y2AY9MYIU）| 2026-11-29 | 编码区间 MED120706~EXP120722 | 来源清单 - | 覆盖: 新建17词复用4词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120706', '抗阻训练动作教学', '["抗阻教学"]', 'METHOD', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120707', '自由重量器械使用指导', '["自由重量指导"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120708', '固定器械调节与使用', '["固定器械使用"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120709', '有氧训练与心率区间', '["有氧训练"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('MED120710', '拉伸与筋膜放松', '["筋膜放松"]', 'METHOD', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120711', '核心与功能训练', '["核心训练"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120712', '减脂增肌方案设计', '["减脂增肌方案"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120713', '课后记录与训练追踪', '["训练追踪"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120714', '会员续课与私教销售', '["续课销售"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120715', '急救与AED使用', '["急救AED"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU","LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120716', '特殊人群训练禁忌', '["特殊人群禁忌"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120717', '营养建议与饮食指导', '["营养建议"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120718', '器械区巡场与动作纠错', '["巡场纠错"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120719', '课程预约与排课管理', '["排课管理"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120720', '体测转化与增项销售', '["体测转化"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120721', '团课代课与小型课程', '["团课代课"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('EXP120722', '有私教经验与持国职或国际认证', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["私教一年以上","持国职或NCCA类认证"]}', '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120706 抗阻训练动作教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120707 自由重量器械使用指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120708 固定器械调节与使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120709 有氧训练与心率区间 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120710 拉伸与筋膜放松 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120711 核心与功能训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120712 减脂增肌方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120713 课后记录与训练追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120714 会员续课与私教销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120715 急救与AED使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120716 特殊人群训练禁忌 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120717 营养建议与饮食指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120718 器械区巡场与动作纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120719 课程预约与排课管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120720 体测转化与增项销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120721 团课代课与小型课程 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120722 有私教经验与持国职或国际认证 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 健身专家（职位码: LI-EQJMDZH3C）| 2026-11-29 | 编码区间 SK120723~EXP120742 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120723', '运动能力综合评估', '["运动能力评估"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120724', '功能动作筛查FMS', '["FMS筛查"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120725', '运动康复基础与疼痛管理', '["康复基础"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120726', '术后渐进训练方案', '["术后训练方案"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120727', '慢病人群运动处方', '["慢病运动处方"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120728', '孕产后恢复训练', '["孕产后训练"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120729', '青少年体态与体适能', '["青少年体适能"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120730', '老年人平衡与防跌训练', '["防跌训练"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120731', '训练负荷与疲劳管理', '["疲劳管理"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120732', '增肌减脂周期化方案', '["周期化方案"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120733', '运动营养与补剂建议', '["运动营养"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120734', '睡眠与恢复管理', '["恢复管理"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120735', '客户健康档案管理', '["健康档案"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120736', '运动风险筛查与医疗转介', '["医疗转介"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120737', '体态矫正训练', '["体态矫正"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120738', '呼吸模式与核心激活', '["呼吸模式"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120739', '可穿戴设备数据解读', '["可穿戴设备解读"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120740', '高端一对一私教服务', '["高端私教服务"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120741', '运动表现与专项体能提升', '["专项体能"]', 'SKILL', NULL, '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('EXP120742', '有康复或体态矫正专长与案例库', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["运动健康顾问两年以上","有矫正案例库"]}', '["LI-EQJMDZH3C"]', 'LLM_GEN', 'SK120701', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120723 运动能力综合评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120724 功能动作筛查FMS | LLM_GEN 待人工补充来源
-- [REVIEW] SK120725 运动康复基础与疼痛管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120726 术后渐进训练方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120727 慢病人群运动处方 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120728 孕产后恢复训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120729 青少年体态与体适能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120730 老年人平衡与防跌训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120731 训练负荷与疲劳管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120732 增肌减脂周期化方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120733 运动营养与补剂建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120734 睡眠与恢复管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120735 客户健康档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120736 运动风险筛查与医疗转介 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120737 体态矫正训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120738 呼吸模式与核心激活 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120739 可穿戴设备数据解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120740 高端一对一私教服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120741 运动表现与专项体能提升 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120742 有康复或体态矫正专长与案例库 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 健身经理（职位码: LI-R0E626GTP）| 2026-11-29 | 编码区间 SK120743~EXP120758 | 来源清单 - | 覆盖: 新建16词复用4词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120743', '门店经营指标管理', '["门店经营指标"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120744', '教练排课与课时管理', '["课时管理"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120745', '会籍顾问团队管理', '["会籍团队管理"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120746', '新店预售与拓客活动', '["新店预售"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120747', '团课排期与教练调配', '["团课排期"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120748', '器械采购与维保计划', '["器械维保"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120749', '场馆安全与应急演练', '["场馆应急演练"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120750', '卫生与水质检查', '["卫生水质检查"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120751', '会员投诉处理', '[]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120752', '教练培训与内训体系', '["教练内训"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120753', '私教定价与促销策略', '["私教促销策略"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120754', '场馆动线与坪效优化', '["场馆坪效"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('TOL120755', '约课小程序与会员系统', '["约课小程序"]', 'TOOL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120756', '财务对账与费用管控', '["费用管控"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('SK120757', '教练课时费与提成方案', '["提成方案"]', 'SKILL', NULL, '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
  ('EXP120758', '有健身房店长经验与续费率达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["健身门店管理两年以上","续费率达标"]}', '["LI-R0E626GTP"]', 'LLM_GEN', 'SK120701', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120743 门店经营指标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120744 教练排课与课时管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120745 会籍顾问团队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120746 新店预售与拓客活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120747 团课排期与教练调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120748 器械采购与维保计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120749 场馆安全与应急演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120750 卫生与水质检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120751 会员投诉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120752 教练培训与内训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120753 私教定价与促销策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120754 场馆动线与坪效优化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120755 约课小程序与会员系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120756 财务对账与费用管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120757 教练课时费与提成方案 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120758 有健身房店长经验与续费率达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 瑜伽教练（职位码: LI-2HEUON5JDJ）| 2026-11-29 | 编码区间 MED120759~EXP120774 | 来源清单 - | 覆盖: 新建16词复用4词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120759', '体式教学与口令引导', '["体式口令"]', 'METHOD', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120760', '哈他瑜伽课程编排', '["哈他编排"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120761', '流瑜伽与串联序列', '["流瑜伽序列"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120762', '阴瑜伽与深度拉伸', '["阴瑜伽"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('MED120763', '辅助与调整手法', '["辅助调整手法"]', 'METHOD', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120764', '课程音乐与氛围营造', '["课程氛围营造"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120765', '瑜伽私教与一对一定制', '["瑜伽私教"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120766', '空中瑜伽与吊床课程', '["空中瑜伽"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120767', '会员反馈与进阶规划', '["进阶规划"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120768', '瑜伽辅具与场馆卫生管理', '["辅具管理"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120769', '瑜伽哲学与文化讲解', '["瑜伽哲学"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120770', '高温瑜伽与安全补水', '["高温瑜伽"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120771', '小班课与会员容量管理', '["小班课管理"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120772', '线上直播瑜伽课', '["线上瑜伽课"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120773', '经络与阿育吠陀基础', '["阿育吠陀基础"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('EXP120774', '有RYT认证与瑜伽馆驻馆教学经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持RYT200以上","驻馆教学一年以上"]}', '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120759 体式教学与口令引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120760 哈他瑜伽课程编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120761 流瑜伽与串联序列 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120762 阴瑜伽与深度拉伸 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120763 辅助与调整手法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120764 课程音乐与氛围营造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120765 瑜伽私教与一对一定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120766 空中瑜伽与吊床课程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120767 会员反馈与进阶规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120768 瑜伽辅具与场馆卫生管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120769 瑜伽哲学与文化讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120770 高温瑜伽与安全补水 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120771 小班课与会员容量管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120772 线上直播瑜伽课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120773 经络与阿育吠陀基础 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120774 有RYT认证与瑜伽馆驻馆教学经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 普拉提教练（职位码: LI-HEOI1JS0L）| 2026-11-29 | 编码区间 SK120775~EXP120794 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120775', '普拉提垫上课程教学', '["垫上课程"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120776', '核心床器械教学', '["核心床教学"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120777', '横向呼吸训练', '["横向呼吸"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120778', '骨盆中立位与脊柱逐节运动', '["脊柱逐节运动"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120779', '康复普拉提与腰背痛改善', '["康复普拉提"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120780', '产后腹直肌与盆底训练', '["产后腹直肌"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('TOL120781', '弹簧阻力与器械调整', '["弹簧阻力设置"]', 'TOOL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120782', '普拉提私教与小组课', '["普拉提私教"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120783', '体态训练处方', '[]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120784', '动作质量评估与进退阶', '["进退阶设计"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120785', '普拉提团课编排', '["普拉提团课"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120786', '客户进度记录', '["进度记录"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120787', '稳踏椅与桶杖课程', '["稳踏椅课程"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120788', '骨盆底肌训练', '[]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120789', '青少年体态普拉提', '["青少年普拉提"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120790', '康复机构转介协作', '["康复转介协作"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120791', '工作室运营配合', '[]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120792', '会员体测与围度跟踪', '["围度跟踪"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120793', '办公人群肩颈课程', '["办公人群课程"]', 'SKILL', NULL, '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('EXP120794', '有国际普拉提认证与器械全课程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持斯多特或巴尔认证","器械课程一年以上"]}', '["LI-HEOI1JS0L"]', 'LLM_GEN', 'SK120702', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120775 普拉提垫上课程教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120776 核心床器械教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120777 横向呼吸训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120778 骨盆中立位与脊柱逐节运动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120779 康复普拉提与腰背痛改善 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120780 产后腹直肌与盆底训练 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120781 弹簧阻力与器械调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120782 普拉提私教与小组课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120783 体态训练处方 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120784 动作质量评估与进退阶 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120785 普拉提团课编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120786 客户进度记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120787 稳踏椅与桶杖课程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120788 骨盆底肌训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120789 青少年体态普拉提 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120790 康复机构转介协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120791 工作室运营配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120792 会员体测与围度跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120793 办公人群肩颈课程 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120794 有国际普拉提认证与器械全课程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 舞蹈教练（职位码: LI-1BA3ROVJYW）| 2026-11-29 | 编码区间 SK120795~EXP120814 | 来源清单 - | 覆盖: 新建20词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120795', '基本功与软开度训练', '["软开度训练"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('MED120796', '成品舞教学与分解', '["成品舞分解"]', 'METHOD', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120797', '舞蹈编排与队形设计', '["舞蹈编排"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120798', '节奏与乐感训练', '["乐感训练"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120799', '爵士街舞韩舞教学', '["爵士街舞教学"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120800', '中国舞身韵教学', '["中国舞身韵"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120801', '少儿舞蹈考级辅导', '["舞蹈考级辅导"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120802', '舞台表演与比赛排练', '["比赛排练"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120803', '舞蹈损伤预防', '[]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('MED120804', '镜面示范与口令教学', '["镜面示范"]', 'METHOD', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120805', '零基础成人班教学', '["零基础成人班"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120806', '演出服装与道具管理', '["演出道具管理"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120807', '舞蹈视频拍摄配合', '["视频拍摄配合"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120808', '舞蹈教室排课与续费', '["舞蹈排课续费"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120809', '考级报名与汇演组织', '["汇演组织"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120810', '男女生差异化教学', '["差异化教学"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120811', '热身与拉伸课程设计', '["热身拉伸设计"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120812', '线上教学与课程录制', '["线上课程录制"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120813', '学员汇演舞台调度', '["舞台调度"]', 'SKILL', NULL, '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('EXP120814', '有舞协教师证或专业院团背景', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["舞蹈教学两年以上","有考级或获奖学员"]}', '["LI-1BA3ROVJYW"]', 'LLM_GEN', 'SK120702', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120795 基本功与软开度训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120796 成品舞教学与分解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120797 舞蹈编排与队形设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120798 节奏与乐感训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120799 爵士街舞韩舞教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120800 中国舞身韵教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120801 少儿舞蹈考级辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120802 舞台表演与比赛排练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120803 舞蹈损伤预防 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120804 镜面示范与口令教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120805 零基础成人班教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120806 演出服装与道具管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120807 舞蹈视频拍摄配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120808 舞蹈教室排课与续费 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120809 考级报名与汇演组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120810 男女生差异化教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120811 热身与拉伸课程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120812 线上教学与课程录制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120813 学员汇演舞台调度 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120814 有舞协教师证或专业院团背景 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 尊巴舞教练（职位码: LI-24J8ZP6NST）| 2026-11-29 | 编码区间 MED120815~EXP120834 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120815', '尊巴基本步法教学', '["尊巴步法"]', 'METHOD', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120816', '梅伦格与桑巴音乐元素', '["梅伦格元素"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120817', '团课氛围带动', '[]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120818', '高强度间歇编排', '["间歇编排"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120819', '初学者降阶动作设计', '["降阶动作设计"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120820', '团课安全与补水提醒', '["补水提醒"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120821', '歌单管理与音乐版权', '["歌单管理"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120822', '有氧消耗与减脂讲解', '["减脂效果讲解"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120823', '亲子与少儿尊巴课程', '["亲子尊巴"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120824', '团课人数与场地安全', '["团课场地安全"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120825', '会员互动与社群维护', '["会员互动维护"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120826', '团课表与健身房协同', '["团课表协同"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120827', '节日主题课与特别活动', '["节日主题课"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120828', '心率监测与强度控制', '["心率强度控制"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120829', '舞台灯光与音响配合', '["舞台灯光音响配合"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120830', '新会员融入与破冰', '["新会员破冰"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120831', '服装道具与演出造型', '["演出造型"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120832', '课程反馈与复购跟进', '["复购跟进"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('SK120833', '拉丁舞基础融入', '["拉丁基础融入"]', 'SKILL', NULL, '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
  ('EXP120834', '有ZIN认证与团课满课率经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持ZIN或同等认证","团课一年以上"]}', '["LI-24J8ZP6NST"]', 'LLM_GEN', 'SK120702', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120815 尊巴基本步法教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120816 梅伦格与桑巴音乐元素 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120817 团课氛围带动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120818 高强度间歇编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120819 初学者降阶动作设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120820 团课安全与补水提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120821 歌单管理与音乐版权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120822 有氧消耗与减脂讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120823 亲子与少儿尊巴课程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120824 团课人数与场地安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120825 会员互动与社群维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120826 团课表与健身房协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120827 节日主题课与特别活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120828 心率监测与强度控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120829 舞台灯光与音响配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120830 新会员融入与破冰 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120831 服装道具与演出造型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120832 课程反馈与复购跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120833 拉丁舞基础融入 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120834 有ZIN认证与团课满课率经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 游泳教练（职位码: LI-1V86KOEDTM）| 2026-11-29 | 编码区间 SK120835~EXP120853 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120835', '熟悉水性教学', '["熟悉水性"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('MED120836', '蛙泳教学分解', '["蛙泳教学"]', 'METHOD', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('MED120837', '自由泳教学分解', '["自由泳教学"]', 'METHOD', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120838', '仰泳蝶泳教学', '[]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120839', '换气与呼吸节奏训练', '["换气训练"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120840', '儿童游泳教学', '[]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120841', '怕水心理疏导', '["怕水疏导"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120842', '出发转身与到边技术', '["出发转身技术"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120843', '陆上模仿与辅助教具', '["陆上模仿"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120844', '课中安全监督与站位', '["课中安全监督"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120845', '游泳考核与等级测试', '["等级测试"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120846', '游泳私教与包课安排', '["游泳私教"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120847', '水温水质与教学环境', '["水温水质"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120848', '溺水应急与拖带技术', '["溺水拖带"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120849', '成人零基础速成班', '["速成班"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120850', '长训班与赛事备赛训练', '["赛事备赛"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120851', '课程顾问配合与转化', '["课程顾问配合"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120852', '池边与出发台安全管控', '["池边安全管控"]', 'SKILL', NULL, '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('EXP120853', '有教练员证救生员证与百名学员经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["双证齐全","百名以上学员教学"]}', '["LI-1V86KOEDTM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120835 熟悉水性教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120836 蛙泳教学分解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120837 自由泳教学分解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120838 仰泳蝶泳教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120839 换气与呼吸节奏训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120840 儿童游泳教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120841 怕水心理疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120842 出发转身与到边技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120843 陆上模仿与辅助教具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120844 课中安全监督与站位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120845 游泳考核与等级测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120846 游泳私教与包课安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120847 水温水质与教学环境 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120848 溺水应急与拖带技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120849 成人零基础速成班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120850 长训班与赛事备赛训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120851 课程顾问配合与转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120852 池边与出发台安全管控 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120853 有教练员证救生员证与百名学员经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 救生员（职位码: LI-CY70GWZD3）| 2026-11-29 | 编码区间 SK120854~EXP120873 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120854', '泳池瞭望与扫视巡场', '["瞭望巡场"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120855', '溺水识别与预判', '["溺水识别"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('MED120856', '入水救援与接近技术', '["入水救援技术"]', 'METHOD', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('MED120857', '拖带与上岸技术', '["拖带上岸"]', 'METHOD', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('MED120858', '心肺复苏与AED', '["心肺复苏"]', 'METHOD', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120859', '急救包使用与创伤处理', '["创伤处理"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120860', '脊柱伤固定与水中固定', '["脊柱伤固定"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120861', '泳池开放与关闭检查', '["泳池开放检查"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120862', '水质检测与加药', '["水质检测加药"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120863', '水下吸污与池底清洁', '["池底清洁"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120864', '溺水事件报告与记录', '["事件报告记录"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120865', '深浅水区与警示标识管理', '["警示标识管理"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120866', '雷雨天气闭池执行', '["雷雨闭池"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120867', '儿童与老人重点关注', '["重点人群关注"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120868', '池边防滑与秩序管理', '["池边防滑秩序"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120869', '加药机房安全与化学品存放', '["加药机房安全"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120870', '与教练课的救援协作', '["救援协作"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120871', '夜间照明与监控巡查', '["夜间监控巡查"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120872', '突发疾病顾客处置流程', '["突发疾病处置"]', 'SKILL', NULL, '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('EXP120873', '有国家救生员资格与高客流值守经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持救生员国职证","年度复训完成"]}', '["LI-CY70GWZD3"]', 'LLM_GEN', 'SK120703', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120854 泳池瞭望与扫视巡场 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120855 溺水识别与预判 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120856 入水救援与接近技术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120857 拖带与上岸技术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120858 心肺复苏与AED | LLM_GEN 待人工补充来源
-- [REVIEW] SK120859 急救包使用与创伤处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120860 脊柱伤固定与水中固定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120861 泳池开放与关闭检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120862 水质检测与加药 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120863 水下吸污与池底清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120864 溺水事件报告与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120865 深浅水区与警示标识管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120866 雷雨天气闭池执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120867 儿童与老人重点关注 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120868 池边防滑与秩序管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120869 加药机房安全与化学品存放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120870 与教练课的救援协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120871 夜间照明与监控巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120872 突发疾病顾客处置流程 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120873 有国家救生员资格与高客流值守经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 滑雪教练（职位码: LI-29UXH8ECPX）| 2026-11-29 | 编码区间 MED120874~EXP120893 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120874', '犁式转弯教学', '["犁式转弯"]', 'METHOD', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120875', '平行式转弯进阶', '["平行式转弯"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('MED120876', '单板推坡与换刃', '["单板换刃"]', 'METHOD', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120877', '摔倒与自我保护教学', '["自我保护教学"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120878', '索道与魔毯使用安全', '["索道使用安全"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120879', '雪具穿戴与头盔固定', '["雪具穿戴"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120880', '雪道等级与速度控制', '["雪道速度控制"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120881', '儿童滑雪教学', '[]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120882', '雪场安全与救援常识', '["雪场救援常识"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120883', '低温防护与冻伤预防', '["冻伤预防"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120884', '卡宾与刻滑进阶', '["刻滑进阶"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120885', '平地练习与基础站姿', '["基础站姿"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120886', '滑雪学校课程流程', '["滑雪学校流程"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120887', '雪具维护与打蜡调板', '["打蜡调板"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120888', '野雪与道外安全边界', '["野雪安全边界"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120889', '雪场天气与雪质判断', '["雪质判断"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120890', '教学摄像与动作回放', '["动作回放"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120891', '客人装备租赁建议', '["装备租赁建议"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120892', '高峰期缆车排队管理', '["缆车排队管理"]', 'SKILL', NULL, '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('EXP120893', '有滑雪教练级位与雪场全职教学经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持教练级位证书","雪季全职教学"]}', '["LI-29UXH8ECPX"]', 'LLM_GEN', 'SK120703', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120874 犁式转弯教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120875 平行式转弯进阶 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120876 单板推坡与换刃 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120877 摔倒与自我保护教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120878 索道与魔毯使用安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120879 雪具穿戴与头盔固定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120880 雪道等级与速度控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120881 儿童滑雪教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120882 雪场安全与救援常识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120883 低温防护与冻伤预防 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120884 卡宾与刻滑进阶 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120885 平地练习与基础站姿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120886 滑雪学校课程流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120887 雪具维护与打蜡调板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120888 野雪与道外安全边界 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120889 雪场天气与雪质判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120890 教学摄像与动作回放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120891 客人装备租赁建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120892 高峰期缆车排队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120893 有滑雪教练级位与雪场全职教学经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 水上运动经理（职位码: LI-2I0LXRFFRM）| 2026-11-29 | 编码区间 SK120894~SK120913 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120894', '水上项目运营计划', '["水上运营计划"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120895', '皮划艇与桨板教学', '["皮划艇桨板教学"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120896', '浮潜与潜水活动组织', '["浮潜潜水组织"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120897', '救生衣与救生设备检查', '["救生衣检查"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120898', '下水前安全讲解', '["安全讲解"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120899', '天气海况判断与停开决策', '["海况判断"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120900', '水上设施巡检与维护', '["水上设施巡检"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120901', '游客实名与保险购买', '["游客保险购买"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('TOL120902', '救援艇与拖曳设备操作', '["救援艇操作"]', 'TOOL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120903', '救生员与教练排班', '["水上排班"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120904', '应急救援演练', '["救援演练"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120905', '游客容量与限流管理', '["水上限流管理"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120906', '住客活动与酒店联动', '["住客活动联动"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120907', '设备租赁与押金流程', '["设备租赁押金"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120908', '海洋垃圾清理与环保活动', '["海洋垃圾清理"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120909', '水上跟拍与摄影服务', '["水上跟拍服务"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120910', '儿童水上项目专属流程', '["儿童水上项目"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120911', '水上项目定价与套餐设计', '["水上套餐设计"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120912', '团客对接与旅行社协作', '["团客对接"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL),
  ('SK120913', '失温晒伤防护处置', '["失温晒伤防护"]', 'SKILL', NULL, '["LI-2I0LXRFFRM"]', 'LLM_GEN', 'SK120703', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120894 水上项目运营计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120895 皮划艇与桨板教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120896 浮潜与潜水活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120897 救生衣与救生设备检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120898 下水前安全讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120899 天气海况判断与停开决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120900 水上设施巡检与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120901 游客实名与保险购买 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120902 救援艇与拖曳设备操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120903 救生员与教练排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120904 应急救援演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120905 游客容量与限流管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120906 住客活动与酒店联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120907 设备租赁与押金流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120908 海洋垃圾清理与环保活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120909 水上跟拍与摄影服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120910 儿童水上项目专属流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120911 水上项目定价与套餐设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120912 团客对接与旅行社协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120913 失温晒伤防护处置 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 篮球教练（职位码: LI-2C37X0LKFQ）| 2026-11-29 | 编码区间 SK120914~EXP120932 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120914', '运球与控球训练', '["运球控球训练"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120915', '投篮动作与命中率纠正', '["投篮纠正"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120916', '传接球与跑位配合', '["传接球配合"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120917', '防守脚步与轮转', '["防守轮转"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120918', '战术板讲解与攻防演练', '["战术板演练"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120919', '体能储备与折返跑训练', '["折返跑训练"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120920', '青少年篮球启蒙', '["篮球启蒙"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120921', '分组对抗与比赛组织', '["比赛组织"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120922', '护具穿戴与热身流程', '["热身流程"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120923', '踝膝损伤预防与贴扎', '["踝膝损伤预防"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120924', '训练周期安排', '[]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120925', '家长沟通与成长反馈', '["家长沟通反馈"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120926', '视频分析复盘', '[]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120927', '篮球私教与专项提升', '["篮球私教"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120928', '赛事报名与临场指挥', '["临场指挥"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120929', '场地与器材管理', '["场地器材管理"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120930', '三人篮球与街球规则', '["三人篮球规则"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120931', '运动表现数据记录', '["运动表现数据"]', 'SKILL', NULL, '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('EXP120932', '有教练员证书与青训带队经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持教练员等级证","有带队成绩"]}', '["LI-2C37X0LKFQ"]', 'LLM_GEN', 'SK120704', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120914 运球与控球训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120915 投篮动作与命中率纠正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120916 传接球与跑位配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120917 防守脚步与轮转 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120918 战术板讲解与攻防演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120919 体能储备与折返跑训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120920 青少年篮球启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120921 分组对抗与比赛组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120922 护具穿戴与热身流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120923 踝膝损伤预防与贴扎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120924 训练周期安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120925 家长沟通与成长反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120926 视频分析复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120927 篮球私教与专项提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120928 赛事报名与临场指挥 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120929 场地与器材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120930 三人篮球与街球规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120931 运动表现数据记录 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120932 有教练员证书与青训带队经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 网球教练（职位码: LI-U37DNIBXV）| 2026-11-29 | 编码区间 MED120933~EXP120951 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120933', '正反手击球教学', '["正反手教学"]', 'METHOD', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120934', '发球与抛球一致性', '["发球教学"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120935', '步法与移动训练', '["网球步法"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120936', '底线与网前技战术', '["网前技战术"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120937', '多球训练组织', '["多球训练"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120938', '儿童短网与软式网球', '["短网教学"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120939', '对拉与回合能力培养', '["回合能力培养"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120940', '单打双打战术', '["单双打战术"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120941', '球场礼仪与捡球规范', '["球场礼仪"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120942', '网球肘预防与护具', '["网球肘预防"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120943', '球拍穿线与握把更换', '["穿线调拍"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120944', '场地器材维护', '[]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120945', '业余赛事计分规则', '["赛事计分规则"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120946', '成人一对一速成', '["成人速成"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120947', '视频动作分析与纠正', '["动作分析纠正"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120948', '灵敏与体能补充训练', '["灵敏补充训练"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120949', '青少年选拔与考级辅导', '["考级辅导"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120950', '室内外场地切换教学', '["场地切换教学"]', 'SKILL', NULL, '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('EXP120951', '有PTR或网协认证与带队获奖经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持PTR或网协认证","有获奖学员"]}', '["LI-U37DNIBXV"]', 'LLM_GEN', 'SK120704', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120933 正反手击球教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120934 发球与抛球一致性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120935 步法与移动训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120936 底线与网前技战术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120937 多球训练组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120938 儿童短网与软式网球 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120939 对拉与回合能力培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120940 单打双打战术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120941 球场礼仪与捡球规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120942 网球肘预防与护具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120943 球拍穿线与握把更换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120944 场地器材维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120945 业余赛事计分规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120946 成人一对一速成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120947 视频动作分析与纠正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120948 灵敏与体能补充训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120949 青少年选拔与考级辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120950 室内外场地切换教学 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120951 有PTR或网协认证与带队获奖经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 足球教练（职位码: LI-1YL1SJCHFP）| 2026-11-29 | 编码区间 SK120952~EXP120971 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120952', '控球与球感训练', '["球感训练"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120953', '传接球技术教学', '["传接球教学"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120954', '射门与终结训练', '["射门终结训练"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120955', '带球过人与变向', '["带球变向"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120956', '头球与争顶教学', '["头球争顶"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120957', '守门员基础训练', '["守门员训练"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120958', '阵型与位置职责讲解', '["阵型位置讲解"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120959', '青少年足球梯队训练', '["足球梯队训练"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120960', '折返与变速训练', '["变速训练"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120961', '临场指挥与换人调整', '["临场指挥换人"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120962', '赛后复盘与视频剪辑', '["赛后复盘"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120963', '草坪场地与球门安全检查', '["场地安全检查"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120964', '运动损伤与康复跑', '["康复跑"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120965', '校园足球进校课程', '["校园足球进校"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120966', '家长会与学员档案', '["学员档案"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120967', '小场赛事组织与规则讲解', '["小场赛事组织"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120968', '天气场地适应性训练', '["适应性训练"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120969', '装备与护腿板检查', '["装备护具检查"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120970', '训练日志与成长测评', '["成长测评"]', 'SKILL', NULL, '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('EXP120971', '有亚足联或足协等级证与梯队经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持亚足联或足协证","青训带教两年以上"]}', '["LI-1YL1SJCHFP"]', 'LLM_GEN', 'SK120704', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120952 控球与球感训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120953 传接球技术教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120954 射门与终结训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120955 带球过人与变向 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120956 头球与争顶教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120957 守门员基础训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120958 阵型与位置职责讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120959 青少年足球梯队训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120960 折返与变速训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120961 临场指挥与换人调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120962 赛后复盘与视频剪辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120963 草坪场地与球门安全检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120964 运动损伤与康复跑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120965 校园足球进校课程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120966 家长会与学员档案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120967 小场赛事组织与规则讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120968 天气场地适应性训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120969 装备与护腿板检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120970 训练日志与成长测评 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120971 有亚足联或足协等级证与梯队经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 体育教练（职位码: LI-2CGCJKQEC6）| 2026-11-29 | 编码区间 SK120972~SK120991 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120972', '体育课教学设计', '["体育课设计"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120973', '队列队形与课堂管理', '["课堂管理"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120974', '田径基础教学', '[]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120975', '体操与技巧保护', '["体操保护"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120976', '体质测试与体测上报', '["体质测试上报"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120977', '运动会组织与赛程编排', '["运动会组织"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120978', '体育游戏化教学', '["游戏化教学"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120979', '伤害事故预防与处置', '["伤害事故预防"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120980', '器材管理与场地安全', '["器材场地安全"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120981', '特殊学生体育关怀', '["特殊学生关怀"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120982', '课后训练队带训', '["训练队带训"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120983', '教案与教学总结', '["教案总结"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120984', '家校沟通与体质反馈', '["家校沟通"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120985', '中考体育项目辅导', '["中考体育辅导"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120986', '大课间与阳光体育组织', '["阳光体育组织"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120987', '运动损伤急救处理', '["急救处理"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120988', '学生体质档案管理', '["体质档案管理"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120989', '校园赛事与班级联赛', '["班级联赛"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120990', '器械搬运与体操垫安全', '["器械搬运安全"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120991', '体教融合与课后服务', '["课后服务"]', 'SKILL', NULL, '["LI-2CGCJKQEC6"]', 'LLM_GEN', 'SK120704', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120972 体育课教学设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120973 队列队形与课堂管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120974 田径基础教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120975 体操与技巧保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120976 体质测试与体测上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120977 运动会组织与赛程编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120978 体育游戏化教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120979 伤害事故预防与处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120980 器材管理与场地安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120981 特殊学生体育关怀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120982 课后训练队带训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120983 教案与教学总结 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120984 家校沟通与体质反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120985 中考体育项目辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120986 大课间与阳光体育组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120987 运动损伤急救处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120988 学生体质档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120989 校园赛事与班级联赛 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120990 器械搬运与体操垫安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120991 体教融合与课后服务 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 高尔夫专业从业者（职位码: LI-1SHU9YEHUA）| 2026-11-29 | 编码区间 MED120992~TOL121011 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120992', '挥杆动作教学', '["挥杆教学"]', 'METHOD', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120993', '推杆与切杆技术', '["推杆切杆"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120994', '木杆与铁杆差异教学', '["木杆铁杆教学"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120995', '球场策略与码数管理', '["球场策略"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120996', '高尔夫规则与礼仪', '["高尔夫礼仪"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120997', '差点与计分系统', '["差点计分"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120998', '模拟器教学与数据分析', '["模拟器教学"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK120999', '果岭判读与推杆线路', '["果岭判读"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121000', '练习场调度与打位管理', '["练习场管理"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121001', '球包车与球童配合', '["球包车管理"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121002', '球具定制与杆身Fitting', '["球具定制"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121003', '青少年高尔夫启蒙', '["青少年高尔夫"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121004', '赛事组织与记分服务', '["赛事记分"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121005', '室内高尔夫门店运营配合', '["室内门店运营"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121006', '夜间灯光球场运营', '["夜间球场运营"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121007', '高尔夫旅游与球场预订', '["高尔夫旅游"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121008', '球场巡场与慢行管理', '["慢行管理"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121009', '会籍与储值卡销售配合', '["会籍销售配合"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('SK121010', '存包与更衣服务', '["存包服务"]', 'SKILL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL),
  ('TOL121011', '挥杆分析仪使用', '["挥杆分析仪"]', 'TOOL', NULL, '["LI-1SHU9YEHUA"]', 'LLM_GEN', 'SK120704', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120992 挥杆动作教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120993 推杆与切杆技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120994 木杆与铁杆差异教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120995 球场策略与码数管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120996 高尔夫规则与礼仪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120997 差点与计分系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120998 模拟器教学与数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120999 果岭判读与推杆线路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121000 练习场调度与打位管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121001 球包车与球童配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121002 球具定制与杆身Fitting | LLM_GEN 待人工补充来源
-- [REVIEW] SK121003 青少年高尔夫启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121004 赛事组织与记分服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121005 室内高尔夫门店运营配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121006 夜间灯光球场运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121007 高尔夫旅游与球场预订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121008 球场巡场与慢行管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121009 会籍与储值卡销售配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121010 存包与更衣服务 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121011 挥杆分析仪使用 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 体能训练教练（职位码: LI-18WNPUA3VC）| 2026-11-29 | 编码区间 SK121012~EXP121031 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121012', '体能测试与基准建立', '["体能测试"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121013', '速度敏捷训练', '[]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121014', '爆发力与快速伸缩复合训练', '["爆发力训练"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121015', '力量训练周期规划', '["力量周期规划"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121016', '心肺耐力训练', '[]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121017', '柔韧性与灵活性训练', '["柔韧性训练"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121018', '恢复再生与泡沫轴运用', '["恢复再生"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121019', '专项体能转化', '[]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121020', '青少年长周期发展', '[]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121021', '伤病重返赛场训练', '["重返赛场训练"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121022', '训练监控与RPE量表', '["训练监控"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121023', '可穿戴设备数据采集', '["数据采集"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121024', '高原高温环境适应训练', '["环境适应训练"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121025', '营养时机与补剂时机', '["营养时机"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121026', '团队体能课组织', '["团队体能课"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121027', '测试报告与可视化输出', '["测试报告输出"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121028', '壶铃与举重技术教学', '["壶铃技术教学"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121029', '伤病史评估与风险规避', '["伤病史评估"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121030', '主教练与家长沟通', '["主教练沟通"]', 'SKILL', NULL, '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('EXP121031', '有CSCS或同等认证与专业队体能经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持CSCS或同等认证","专业队或高校队经验"]}', '["LI-18WNPUA3VC"]', 'LLM_GEN', 'SK120705', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121012 体能测试与基准建立 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121013 速度敏捷训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121014 爆发力与快速伸缩复合训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121015 力量训练周期规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121016 心肺耐力训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121017 柔韧性与灵活性训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121018 恢复再生与泡沫轴运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121019 专项体能转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121020 青少年长周期发展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121021 伤病重返赛场训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121022 训练监控与RPE量表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121023 可穿戴设备数据采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121024 高原高温环境适应训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121025 营养时机与补剂时机 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121026 团队体能课组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121027 测试报告与可视化输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121028 壶铃与举重技术教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121029 伤病史评估与风险规避 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121030 主教练与家长沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121031 有CSCS或同等认证与专业队体能经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 运动生理学家（职位码: LI-5UL566LTJ）| 2026-11-29 | 编码区间 SK121032~EXP121050 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121032', '运动生理机能评估', '["机能评估"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121033', '最大摄氧量测试', '["摄氧量测试"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121034', '乳酸阈与心率阈值测试', '["乳酸阈测试"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121035', '身体成分与代谢率分析', '["代谢率分析"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121036', '慢病人群运动干预', '["慢病运动干预"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121037', '机能筛查与结果解读', '["机能筛查解读"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121038', '训练负荷生理监控', '["生理监控"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121039', '过度训练识别与干预', '["过度训练识别"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121040', '康复期生理指标跟踪', '["康复指标跟踪"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('TOL121041', '测试设备操作', '[]', 'TOOL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121042', '测试报告撰写与解读', '["报告撰写解读"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121043', '科研数据整理与文献跟踪', '["科研数据整理"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121044', '特殊人群体能适应建议', '["特殊体能建议"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121045', '肌电与动作代谢测试', '["肌电代谢测试"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121046', '青少年体质研究项目', '["体质研究项目"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121047', '与医生康复师联合门诊', '["联合门诊"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121048', '运动表现实验室管理', '["实验室管理"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('SK121049', '学术报告与行业白皮书输出', '["学术报告输出"]', 'SKILL', NULL, '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL),
  ('EXP121050', '有运动生理或体质研究从业经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["运动科学背景","高校或专业队科研经历"]}', '["LI-5UL566LTJ"]', 'LLM_GEN', 'SK120705', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121032 运动生理机能评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121033 最大摄氧量测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121034 乳酸阈与心率阈值测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121035 身体成分与代谢率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121036 慢病人群运动干预 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121037 机能筛查与结果解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121038 训练负荷生理监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121039 过度训练识别与干预 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121040 康复期生理指标跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121041 测试设备操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121042 测试报告撰写与解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121043 科研数据整理与文献跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121044 特殊人群体能适应建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121045 肌电与动作代谢测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121046 青少年体质研究项目 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121047 与医生康复师联合门诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121048 运动表现实验室管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121049 学术报告与行业白皮书输出 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121050 有运动生理或体质研究从业经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-032 运动·健身 × 职位 健身教练/瑜伽教练 关联修正批次 | 2026-11-29 | 编码区间 SK121051~SK121055 | 来源清单 - | 覆盖: 跨文件配对去重后补5词使关联达20 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK121051', '会员运动目标沟通与激励', '["目标激励"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK120701', 3, 2, NULL),
('SK121052', '孕产瑜伽呼吸与骨盆底练习', '["孕产呼吸练习"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
('SK121053', '瑜伽休息术与烛光冥想', '["瑜伽休息术"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
('SK121054', '双人瑜伽与辅助互动课', '["双人瑜伽"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL),
('SK121055', '瑜伽课香薰与能量空间布置', '["香薰能量布置"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK120702', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121051 会员运动目标沟通与激励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121052 孕产瑜伽呼吸与骨盆底练习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121053 瑜伽休息术与烛光冥想 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121054 双人瑜伽与辅助互动课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121055 瑜伽课香薰与能量空间布置 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100014] BOSS-032 运动·健身 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-032_运动·健身.sql
-- BATCH: 行业 BOSS-032 运动·健身 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420203~EXP420220 | 来源清单 [998100014] | 覆盖: 18条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽; 高尔夫/体育教练/水上运动经理原缺L2关联已补
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420203', '增肌减脂训练带教经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带教 100 名以上会员完成增肌减脂目标"}', '["LI-1Y2AY9MYIU"]', 'MINED', 'SK120701', 3, 2, '[998100014]'),
  ('EXP420204', '运动康复训练经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 30 例以上运动康复训练并形成案例"}', '["LI-EQJMDZH3C"]', 'MINED', 'SK120701', 3, 2, '[998100014]'),
  ('EXP420205', '健身房会员运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责会员运营 6 个月以上续费率达标"}', '["LI-R0E626GTP"]', 'MINED', 'SK120701', 3, 2, '[998100014]'),
  ('EXP420206', '瑜伽小班教学经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执教 200 节以上瑜伽小班课程"}', '["LI-2HEUON5JDJ"]', 'MINED', 'SK120702', 3, 2, '[998100014]'),
  ('EXP420207', '器械普拉提教学经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执教 200 节以上器械普拉提全课程"}', '["LI-HEOI1JS0L"]', 'MINED', 'SK120702', 3, 2, '[998100014]'),
  ('EXP420208', '少儿舞蹈教学经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执教 1 年以上少儿舞蹈班并完成汇演"}', '["LI-1BA3ROVJYW"]', 'MINED', 'SK120702', 3, 2, '[998100014]'),
  ('EXP420209', '团操课带课经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执教 300 节以上团操课且满课率达标"}', '["LI-24J8ZP6NST"]', 'MINED', 'SK120702', 3, 2, '[998100014]'),
  ('EXP420210', '游泳培训班组织经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"组织 10 期以上游泳培训班并全部结业"}', '["LI-1V86KOEDTM"]', 'MINED', 'SK120703', 3, 2, '[998100014]'),
  ('EXP420211', '泳池安全值守经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 500 小时以上泳池安全值守零事故"}', '["LI-CY70GWZD3"]', 'MINED', 'SK120703', 3, 2, '[998100014]'),
  ('EXP420212', '雪场教学服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在雪场全职教学 2 个雪季以上无责任事故"}', '["LI-29UXH8ECPX"]', 'MINED', 'SK120703', 3, 2, '[998100014]'),
  ('EXP420213', '青少年篮球青训经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带队 2 年以上青少年篮球青训并参加赛事"}', '["LI-2C37X0LKFQ"]', 'MINED', 'SK120704', 3, 2, '[998100014]'),
  ('EXP420214', '网球营地教学经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执教 10 期以上网球营地课程"}', '["LI-U37DNIBXV"]', 'MINED', 'SK120704', 3, 2, '[998100014]'),
  ('EXP420215', '足球梯队训练经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 1 支以上足球梯队周训 2 年以上"}', '["LI-1YL1SJCHFP"]', 'MINED', 'SK120704', 3, 2, '[998100014]'),
  ('EXP420216', '体测评估与处方经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 500 人次以上体测评估并出具运动处方"}', '["LI-18WNPUA3VC"]', 'MINED', 'SK120705', 3, 2, '[998100014]'),
  ('EXP420217', '运动机能测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 100 人次以上运动机能测试与报告解读"}', '["LI-5UL566LTJ"]', 'MINED', 'SK120705', 3, 2, '[998100014]'),
  ('EXP420218', '高尔夫下场陪练经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 200 场以上高尔夫下场陪练教学"}', '["LI-1SHU9YEHUA"]', 'MINED', 'SK120704', 3, 2, '[998100014]'),
  ('EXP420219', '校园体育课教学经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担 2 学期以上校园体育课教学"}', '["LI-2CGCJKQEC6"]', 'MINED', 'SK120704', 3, 2, '[998100014]'),
  ('EXP420220', '水上运动营地运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营水上运动营地 1 个完整旺季以上"}', '["LI-2I0LXRFFRM"]', 'MINED', 'SK120703', 3, 2, '[998100014]');
COMMIT;
-- [REVIEW] EXP420203 增肌减脂训练带教经验 待人工复核
-- [REVIEW] EXP420204 运动康复训练经验 待人工复核
-- [REVIEW] EXP420205 健身房会员运营经验 待人工复核
-- [REVIEW] EXP420206 瑜伽小班教学经验 待人工复核
-- [REVIEW] EXP420207 器械普拉提教学经验 待人工复核
-- [REVIEW] EXP420208 少儿舞蹈教学经验 待人工复核
-- [REVIEW] EXP420209 团操课带课经验 待人工复核
-- [REVIEW] EXP420210 游泳培训班组织经验 待人工复核
-- [REVIEW] EXP420211 泳池安全值守经验 待人工复核
-- [REVIEW] EXP420212 雪场教学服务经验 待人工复核
-- [REVIEW] EXP420213 青少年篮球青训经验 待人工复核
-- [REVIEW] EXP420214 网球营地教学经验 待人工复核
-- [REVIEW] EXP420215 足球梯队训练经验 待人工复核
-- [REVIEW] EXP420216 体测评估与处方经验 待人工复核
-- [REVIEW] EXP420217 运动机能测试经验 待人工复核
-- [REVIEW] EXP420218 高尔夫下场陪练经验 待人工复核
-- [REVIEW] EXP420219 校园体育课教学经验 待人工复核
-- [REVIEW] EXP420220 水上运动营地运营经验 待人工复核
