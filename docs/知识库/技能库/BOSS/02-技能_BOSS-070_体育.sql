-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-070 体育 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-070 体育 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK181711~SK181715 | 来源清单 | 覆盖: 5个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181711', '体育行业技能域', '[]', 'SKILL', NULL, '["JC-U051J95WE", "JC-1T0440FPYA", "JC-22R8OUZK2G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK181712', '学校体育教学技能域', '[]', 'SKILL', NULL, '["JC-U051J95WE", "JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181711', 2, 2, NULL),
  ('SK181713', '运动指导与健身技能域', '[]', 'SKILL', NULL, '["JC-1T0440FPYA", "JC-WGBMQIOMQ", "JC-2OUS998LXX"]', 'LLM_GEN', 'SK181711', 2, 2, NULL),
  ('SK181714', '营地与户外教育技能域', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G", "JC-28OA7587A2", "JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181711', 2, 2, NULL),
  ('SK181715', '赛事运营技能域', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6", "JC-1JO4CLXJZ9", "JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181711', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK181711 体育行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181712 学校体育教学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181713 运动指导与健身技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181714 营地与户外教育技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181715 赛事运营技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 公共体育教师（职位码: JC-U051J95WE）| 2026-11-29 | 编码区间 SK181716~SK181726 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 24条(新11+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181716', '运动损伤预防处理', '[]', 'SKILL', NULL, '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181717', '器材场地安全检查', '[]', 'SKILL', NULL, '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181718', '体质测试组织', '[]', 'SKILL', NULL, '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181719', '校运动会组织', '[]', 'SKILL', NULL, '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181720', '课外训练队带队', '[]', 'SKILL', NULL, '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181721', '球类基础教学', '[]', 'SKILL', NULL, '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181722', '广播体操教学', '[]', 'SKILL', NULL, '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181723', '家校沟通反馈', '[]', 'SKILL', NULL, '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('EXP181724', '有体育教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学校体育教学经验"}', '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181725', '体育器材保管台账', '[]', 'SKILL', NULL, '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181726', '雨天室内体育课替代方案', '[]', 'SKILL', NULL, '["JC-U051J95WE"]', 'LLM_GEN', 'SK181712', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181716 运动损伤预防处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181717 器材场地安全检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181718 体质测试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181719 校运动会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181720 课外训练队带队 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181721 球类基础教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181722 广播体操教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181723 家校沟通反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181724 有体育教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181725 体育器材保管台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181726 雨天室内体育课替代方案 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 双语体育教师（职位码: JC-WWMIE9IKC）| 2026-11-29 | 编码区间 SK181727~SK181736 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181727', '运动项目英文术语教学', '[]', 'SKILL', NULL, '["JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181728', '国际学校体育课程认知', '[]', 'SKILL', NULL, '["JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181729', '体能训练基础指导', '[]', 'SKILL', NULL, '["JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181730', '团队运动战术讲解', '[]', 'SKILL', NULL, '["JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181731', '体育规则英文讲解', '[]', 'SKILL', NULL, '["JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181732', '课堂安全管理', '[]', 'SKILL', NULL, '["JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('EXP181733', '有双语体育教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明双语或国际学校体育教学经验"}', '["JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181734', '运动损伤英文急救用语', '[]', 'SKILL', NULL, '["JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181735', '跨文化体育游戏引入', '[]', 'SKILL', NULL, '["JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181712', 3, 2, NULL),
  ('SK181736', '成长记录册撰写', '[]', 'SKILL', NULL, '["JC-WWMIE9IKC"]', 'LLM_GEN', 'SK181712', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181727 运动项目英文术语教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181728 国际学校体育课程认知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181729 体能训练基础指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181730 团队运动战术讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181731 体育规则英文讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181732 课堂安全管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181733 有双语体育教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181734 运动损伤英文急救用语 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181735 跨文化体育游戏引入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181736 成长记录册撰写 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 运动指导师（职位码: JC-1T0440FPYA）| 2026-11-29 | 编码区间 SK181737~SK181753 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新17+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181737', '体测评估与解读', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181738', '个性化运动方案设计', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181739', '动作模式评估纠正', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181740', '训练计划周期安排', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181741', '拉伸放松指导', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181742', '有氧与心肺训练指导', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181743', '运动营养基础建议', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181744', '训练进度跟踪记录', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181745', '小组课组织', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181746', '运动手环数据分析', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181747', '特殊人群运动禁忌把握', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181748', '客户激励与坚持管理', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181749', '复训与续课引导', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181750', '家长或客户沟通', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('EXP181751', '有运动指导经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明运动指导或私教经验"}', '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181752', '热身流程标准化带练', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181753', '训练笔记与影像记录', '[]', 'SKILL', NULL, '["JC-1T0440FPYA"]', 'LLM_GEN', 'SK181713', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181737 体测评估与解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181738 个性化运动方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181739 动作模式评估纠正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181740 训练计划周期安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181741 拉伸放松指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181742 有氧与心肺训练指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181743 运动营养基础建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181744 训练进度跟踪记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181745 小组课组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181746 运动手环数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181747 特殊人群运动禁忌把握 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181748 客户激励与坚持管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181749 复训与续课引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181750 家长或客户沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181751 有运动指导经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181752 热身流程标准化带练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181753 训练笔记与影像记录 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 健身中心经理（职位码: JC-WGBMQIOMQ）| 2026-11-29 | 编码区间 SK181754~SK181768 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新15+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181754', '门店业绩目标管理', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181755', '教练团队排班管理', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181756', '团课排课与满班率', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181757', '器械维护与采购', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181758', '场馆卫生与安全检查', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181759', '会员活动策划执行', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181760', '异业合作渠道拓展', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181761', '新会员入会流程管理', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181762', '会员数据看板管理', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181763', '高峰期人流管控', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181764', '客户回访与召回', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('EXP181765', '有健身房店长经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明健身房店长或经理经验且续费率达标"}', '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181766', '会籍顾问话术培训', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181767', '体测设备管理', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181768', '水质与机房巡检', '[]', 'SKILL', NULL, '["JC-WGBMQIOMQ"]', 'LLM_GEN', 'SK181713', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181754 门店业绩目标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181755 教练团队排班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181756 团课排课与满班率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181757 器械维护与采购 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181758 场馆卫生与安全检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181759 会员活动策划执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181760 异业合作渠道拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181761 新会员入会流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181762 会员数据看板管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181763 高峰期人流管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181764 客户回访与召回 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181765 有健身房店长经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181766 会籍顾问话术培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181767 体测设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181768 水质与机房巡检 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 健身中心主管（职位码: JC-2OUS998LXX）| 2026-11-29 | 编码区间 SK181769~SK181786 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新18+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181769', '日常运营管理', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181770', '教练排班与出勤', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181771', '团课执行与替补安排', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181772', '器械区安全巡查', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181773', '会员接待与导览', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181774', '体验课安排与转化', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181775', '卫生消毒执行标准', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181776', '会员投诉受理上报', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181777', '会员续费提醒执行', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181778', '小型会员活动组织', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181779', '器械报修跟进', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181780', '物料与水吧管理', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181781', '高峰期秩序疏导', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181782', '会员档案管理', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181783', '会员信息安全保护', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('EXP181784', '有健身场馆管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明健身场馆或会所管理经验"}', '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181785', '开业与晨会流程主持', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL),
  ('SK181786', '器械使用巡场指导', '[]', 'SKILL', NULL, '["JC-2OUS998LXX"]', 'LLM_GEN', 'SK181713', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181769 日常运营管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181770 教练排班与出勤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181771 团课执行与替补安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181772 器械区安全巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181773 会员接待与导览 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181774 体验课安排与转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181775 卫生消毒执行标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181776 会员投诉受理上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181777 会员续费提醒执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181778 小型会员活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181779 器械报修跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181780 物料与水吧管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181781 高峰期秩序疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181782 会员档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181783 会员信息安全保护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181784 有健身场馆管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181785 开业与晨会流程主持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181786 器械使用巡场指导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 研学营地总控/营长（职位码: JC-22R8OUZK2G）| 2026-11-29 | 编码区间 SK181787~SK181808 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181787', '营地课程体系设计', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181788', '营期计划与招生组织', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181789', '营员分组与导师配置', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181790', '营地安全预案制定', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181791', '应急演练组织', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181792', '营地餐宿协调管理', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181793', '营员健康晨午检', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181794', '家长通报与日报机制', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181795', '营地导师培训带教', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181796', '活动执行排期', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181797', '物资装备清单管理', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181798', '营地结营仪式组织', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181799', '营员行为规范管理', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181800', '保险与协议签署核对', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181801', '营地供应商评估', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181802', '突发伤害事件处置流程', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181803', '营地选址与场地评估', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181804', '营员接送交接管理', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181805', '营期复盘报告', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('EXP181806', '有营地管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明营地管理或营长经验"}', '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181807', '营期口碑与转介绍运营', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181808', '恶劣天气课程调整', '[]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK181714', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181787 营地课程体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181788 营期计划与招生组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181789 营员分组与导师配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181790 营地安全预案制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181791 应急演练组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181792 营地餐宿协调管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181793 营员健康晨午检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181794 家长通报与日报机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181795 营地导师培训带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181796 活动执行排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181797 物资装备清单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181798 营地结营仪式组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181799 营员行为规范管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181800 保险与协议签署核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181801 营地供应商评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181802 突发伤害事件处置流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181803 营地选址与场地评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181804 营员接送交接管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181805 营期复盘报告 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181806 有营地管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181807 营期口碑与转介绍运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181808 恶劣天气课程调整 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 文旅研学营地生活导师（职位码: JC-28OA7587A2）| 2026-11-29 | 编码区间 SK181809~SK181828 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181809', '营员生活照料管理', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181810', '宿舍内务与查房', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181811', '营员情绪安抚', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181812', '集体活动带队', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181813', '用餐与作息管理', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181814', '营员冲突调解', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181815', '安全看护与点名', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181816', '行程讲解引导', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181817', '研学任务卡辅导', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181818', '营员健康观察上报', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181819', '摄影记录与分享', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181820', '结营展示辅导', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181821', '内务整理教学', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181822', '夜间值班巡逻', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181823', '应急联络执行', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181824', '营员物品管理', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181825', '小队积分激励管理', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('EXP181826', '有营地或带班经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明营地导师或带班经验"}', '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181827', '乘车安全与秩序管理', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181828', '防走失点名机制执行', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181809 营员生活照料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181810 宿舍内务与查房 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181811 营员情绪安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181812 集体活动带队 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181813 用餐与作息管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181814 营员冲突调解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181815 安全看护与点名 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181816 行程讲解引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181817 研学任务卡辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181818 营员健康观察上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181819 摄影记录与分享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181820 结营展示辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181821 内务整理教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181822 夜间值班巡逻 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181823 应急联络执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181824 营员物品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181825 小队积分激励管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181826 有营地或带班经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181827 乘车安全与秩序管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181828 防走失点名机制执行 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 综合素质营地生活导师（职位码: JC-C9HI7HJ7Y）| 2026-11-29 | 编码区间 SK181829~SK181839 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181829', '素质拓展游戏带领', '[]', 'SKILL', NULL, '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181830', '生活自理能力培养', '[]', 'SKILL', NULL, '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181831', '团队协作任务设计', '[]', 'SKILL', NULL, '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181832', '感恩教育主题活动', '[]', 'SKILL', NULL, '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181833', '营员行为观察记录', '[]', 'SKILL', NULL, '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181834', '小队文化建设', '[]', 'SKILL', NULL, '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181835', '学习习惯引导', '[]', 'SKILL', NULL, '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181836', '成长手册记录', '[]', 'SKILL', NULL, '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('EXP181837', '有素质营地经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明素质教育营地或夏令营经验"}', '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181838', '收获分享会主持', '[]', 'SKILL', NULL, '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181839', '营地广播站活动组织', '[]', 'SKILL', NULL, '["JC-C9HI7HJ7Y"]', 'LLM_GEN', 'SK181714', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181829 素质拓展游戏带领 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181830 生活自理能力培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181831 团队协作任务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181832 感恩教育主题活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181833 营员行为观察记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181834 小队文化建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181835 学习习惯引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181836 成长手册记录 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181837 有素质营地经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181838 收获分享会主持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181839 营地广播站活动组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 研学营地护士（职位码: JC-1TRDUM8W4P）| 2026-11-29 | 编码区间 SK181840~SK181859 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181840', '营员健康档案建立', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181841', '晨午检与体温监测', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181842', '常见外伤消毒包扎', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181843', '中暑与失温应急处置', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181844', '用药管理与记录', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181845', '过敏与特殊体质筛查', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181846', '就医陪同与转诊', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181847', '急救箱药品管理', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181848', '传染病防控措施', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181849', '心理安抚与陪伴', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181850', '家长病情通报', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181851', '餐饮卫生监督', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181852', '驻地环境卫生检查', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181853', '保险理赔材料协助', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181854', '心肺复苏与AED使用', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181855', '蚊虫叮咬处理', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181856', '睡前健康巡查', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('EXP181857', '有医护资质与急救证', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "岗位要求护士执业资格或急救证书"}', '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181858', '骨折扭伤固定制动', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181859', '药品出入库台账', '[]', 'SKILL', NULL, '["JC-1TRDUM8W4P"]', 'LLM_GEN', 'SK181714', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181840 营员健康档案建立 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181841 晨午检与体温监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181842 常见外伤消毒包扎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181843 中暑与失温应急处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181844 用药管理与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181845 过敏与特殊体质筛查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181846 就医陪同与转诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181847 急救箱药品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181848 传染病防控措施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181849 心理安抚与陪伴 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181850 家长病情通报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181851 餐饮卫生监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181852 驻地环境卫生检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181853 保险理赔材料协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181854 心肺复苏与AED使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181855 蚊虫叮咬处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181856 睡前健康巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181857 有医护资质与急救证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181858 骨折扭伤固定制动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181859 药品出入库台账 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 研学营地摄影师（职位码: JC-QVC70O3N2）| 2026-11-29 | 编码区间 SK181860~SK181876 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新17+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181860', '营期影像记录', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181861', '精彩瞬间抓拍', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181862', '家长群每日照片分发', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181863', '营员肖像授权管理', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181864', '结营纪念视频剪辑', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181865', '活动跟拍计划', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181866', '素材整理归档', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181867', '恶劣天气拍摄应对', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181868', '夜间活动拍摄', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181869', '营员表情特写捕捉', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181870', '分组活动多线跟拍', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181871', '影像隐私安全审查', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181872', '营期回顾推文配图', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181873', '器材充电与存储管理', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('EXP181874', '有营地摄影经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明营地或活动摄影经验"}', '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181875', '儿童摄影引导技巧', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL),
  ('SK181876', '雨具与防护装备准备', '[]', 'SKILL', NULL, '["JC-QVC70O3N2"]', 'LLM_GEN', 'SK181714', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181860 营期影像记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181861 精彩瞬间抓拍 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181862 家长群每日照片分发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181863 营员肖像授权管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181864 结营纪念视频剪辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181865 活动跟拍计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181866 素材整理归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181867 恶劣天气拍摄应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181868 夜间活动拍摄 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181869 营员表情特写捕捉 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181870 分组活动多线跟拍 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181871 影像隐私安全审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181872 营期回顾推文配图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181873 器材充电与存储管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181874 有营地摄影经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181875 儿童摄影引导技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181876 雨具与防护装备准备 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 赛事运营总监（职位码: JC-HNAKVLQA6）| 2026-11-29 | 编码区间 SK181877~SK181896 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181877', '赛事整体方案统筹', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181878', '赛事立项与预算管理', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181879', '政府报批与安保对接', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181880', '赞助商招商管理', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181881', '赛事场馆协调', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181882', '竞赛规程制定', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181883', '裁判与志愿者体系', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181884', '赛事转播与媒体合作', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181885', '票务策略管理', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181886', '赛事风险与应急预案', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181887', '品牌传播统筹', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181888', '赛后复盘与结项', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181889', '赛事安全医疗保障', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181890', '报名系统与数据管理', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181891', '开闭幕式策划', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181892', '赛事物料审定', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('EXP181893', '有大型赛事经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明大型体育赛事统筹经验"}', '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181894', '赛事商务开发谈判', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181895', '赛事知识产权保护', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181896', '组委会例会机制', '[]', 'SKILL', NULL, '["JC-HNAKVLQA6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181877 赛事整体方案统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181878 赛事立项与预算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181879 政府报批与安保对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181880 赞助商招商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181881 赛事场馆协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181882 竞赛规程制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181883 裁判与志愿者体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181884 赛事转播与媒体合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181885 票务策略管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181886 赛事风险与应急预案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181887 品牌传播统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181888 赛后复盘与结项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181889 赛事安全医疗保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181890 报名系统与数据管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181891 开闭幕式策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181892 赛事物料审定 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181893 有大型赛事经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181894 赛事商务开发谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181895 赛事知识产权保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181896 组委会例会机制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 赛事运营经理(文旅公司)（职位码: JC-1JO4CLXJZ9）| 2026-11-29 | 编码区间 SK181897~SK181915 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181897', '赛事执行排期', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181898', '场地布置验收', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181899', '选手报名与资格审核', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181900', '现场秩序与分流引导', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181901', '志愿者招募培训', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181902', '赛事物资筹备', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181903', '赛事安全保障执行', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181904', '医疗点与救援配置', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181905', '起终点动线设计', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181906', '成绩公布与颁奖组织', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181907', '复盘报告输出', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181908', '赞助展位管理', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181909', '观众服务与咨询', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181910', '保险购买与核对', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181911', '途中补给站设置', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181912', '赛事直播配合', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('EXP181913', '有赛事执行经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明路跑或赛事执行经验"}', '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181914', '赛事路线踏勘', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181915', '封路与交通协调对接', '[]', 'SKILL', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK181715', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181897 赛事执行排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181898 场地布置验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181899 选手报名与资格审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181900 现场秩序与分流引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181901 志愿者招募培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181902 赛事物资筹备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181903 赛事安全保障执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181904 医疗点与救援配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181905 起终点动线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181906 成绩公布与颁奖组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181907 复盘报告输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181908 赞助展位管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181909 观众服务与咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181910 保险购买与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181911 途中补给站设置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181912 赛事直播配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181913 有赛事执行经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181914 赛事路线踏勘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181915 封路与交通协调对接 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 赛事技术经理（职位码: JC-237N9SZR2Q）| 2026-11-29 | 编码区间 SK181916~SK181937 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181916', '竞赛器材检录管理', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181917', '计时系统部署', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181918', '成绩数据处理与发布', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181919', '赛场网络与电力保障', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181920', '直播技术对接', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181921', '电子设备应急预案', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181922', '赛道测量与标记', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181923', '技术会议组织', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181924', '器材检测与认证', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181925', '成绩数据接口传输', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181926', '音响与屏幕联调', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181927', '技术文档与操作手册', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181928', '备用系统切换演练', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181929', '技术志愿者培训', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181930', '现场故障抢修', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181931', '视频回放与仲裁支持', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181932', '网络安全检查', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181933', '赛前联调测试', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181934', '设备运输仓储管理', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('EXP181935', '有赛事技术经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明赛事计时或技术保障经验"}', '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181936', '芯片计时复核流程', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181937', '对讲通讯系统管理', '[]', 'SKILL', NULL, '["JC-237N9SZR2Q"]', 'LLM_GEN', 'SK181715', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181916 竞赛器材检录管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181917 计时系统部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181918 成绩数据处理与发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181919 赛场网络与电力保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181920 直播技术对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181921 电子设备应急预案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181922 赛道测量与标记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181923 技术会议组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181924 器材检测与认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181925 成绩数据接口传输 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181926 音响与屏幕联调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181927 技术文档与操作手册 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181928 备用系统切换演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181929 技术志愿者培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181930 现场故障抢修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181931 视频回放与仲裁支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181932 网络安全检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181933 赛前联调测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181934 设备运输仓储管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181935 有赛事技术经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181936 芯片计时复核流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181937 对讲通讯系统管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 赛事内容编导（职位码: JC-2PRKCGYIP6）| 2026-11-29 | 编码区间 SK181938~SK181955 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新18+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181938', '赛事内容策划', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181939', '赛程亮点包装', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181940', '选手故事挖掘采访', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181941', '现场主持串词撰写', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181942', '赛事集锦制作', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181943', '解说词准备', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181944', '赛后新闻稿输出', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181945', '采访嘉宾协调', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181946', '转播画面沟通', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181947', '赛事物料文案', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181948', '选手发布会组织', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181949', '赛事直播导播配合', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181950', '品牌露出时长把控', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181951', '观赛互动环节设计', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181952', '赛事纪录片素材管理', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('EXP181953', '有赛事内容经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明体育赛事内容或转播经验"}', '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181954', '赛程日历内容排期', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181955', '错峰发布策略', '[]', 'SKILL', NULL, '["JC-2PRKCGYIP6"]', 'LLM_GEN', 'SK181715', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181938 赛事内容策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181939 赛程亮点包装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181940 选手故事挖掘采访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181941 现场主持串词撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181942 赛事集锦制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181943 解说词准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181944 赛后新闻稿输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181945 采访嘉宾协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181946 转播画面沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181947 赛事物料文案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181948 选手发布会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181949 赛事直播导播配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181950 品牌露出时长把控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181951 观赛互动环节设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181952 赛事纪录片素材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181953 有赛事内容经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181954 赛程日历内容排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181955 错峰发布策略 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 球场总经理(文旅公司)（职位码: JC-Y0SBJBEY）| 2026-11-29 | 编码区间 SK181956~SK181977 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181956', '球场经营目标管理', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181957', '场地预订系统管理', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181958', '会员与散客定价策略', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181959', '球场养护计划监督', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181960', '赛事活动引入承办', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181961', '会籍销售与管理', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181962', '练习场与门店运营', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181963', '餐饮配套经营协调', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181964', '设备球车管理', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181965', '安保与应急指挥', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181966', '高净值客户关系维护', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181967', '政府与协会关系维护', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181968', '财务预算与成本控制', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181969', '团队组织与考核', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181970', '安全巡场制度', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181971', '市场推广策划', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181972', '节假日高峰调度', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181973', '场地服务SOP标准化', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181974', '增值项目开发', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('EXP181975', '有球场场馆经营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明球场或体育场馆经营经验"}', '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181976', '草坪养护知识基础', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181977', '球童与出场调度管理', '[]', 'SKILL', NULL, '["JC-Y0SBJBEY"]', 'LLM_GEN', 'SK181715', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181956 球场经营目标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181957 场地预订系统管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181958 会员与散客定价策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181959 球场养护计划监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181960 赛事活动引入承办 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181961 会籍销售与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181962 练习场与门店运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181963 餐饮配套经营协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181964 设备球车管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181965 安保与应急指挥 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181966 高净值客户关系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181967 政府与协会关系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181968 财务预算与成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181969 团队组织与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181970 安全巡场制度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181971 市场推广策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181972 节假日高峰调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181973 场地服务SOP标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181974 增值项目开发 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181975 有球场场馆经营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181976 草坪养护知识基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181977 球童与出场调度管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-070 体育 × 职位 体育内容运营（职位码: JC-1SE3E7SM4W）| 2026-11-29 | 编码区间 SK181978~SK181989 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000013] 国家学生体质健康标准 | 教育部 | http://www.moe.gov.cn/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181978', '赛事集锦二次创作', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181979', '运动员IP内容运营', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181980', '社区讨论氛围管理', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181981', '球迷互动活动策划', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181982', '体育知识科普专栏', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181983', '弹幕与评论管理', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181984', '运动装备测评内容', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181985', '平台流量活动参与', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181986', '比赛日值班发稿', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('EXP181987', '有体育媒体经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明体育媒体或内容运营经验"}', '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181988', '赛程日历维护', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL),
  ('SK181989', '深度稿选题策划', '[]', 'SKILL', NULL, '["JC-1SE3E7SM4W"]', 'LLM_GEN', 'SK181715', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181978 赛事集锦二次创作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181979 运动员IP内容运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181980 社区讨论氛围管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181981 球迷互动活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181982 体育知识科普专栏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181983 弹幕与评论管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181984 运动装备测评内容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181985 平台流量活动参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181986 比赛日值班发稿 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181987 有体育媒体经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181988 赛程日历维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181989 深度稿选题策划 | LLM_GEN 待人工补充来源
