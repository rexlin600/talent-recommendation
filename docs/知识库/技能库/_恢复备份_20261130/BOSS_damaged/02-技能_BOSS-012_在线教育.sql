-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-012 在线教育 技能树 | 2026-11-29 | N3 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK045001~SK060000 
-- =============================================================
-- BATCH: 行业 BOSS-012 在线教育 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK046424 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046424', '在线教育行业技能域', '[]', 'SKILL', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK046425', '学科教学技能域', '[]', 'SKILL', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046424', 2, 2, NULL),
  ('SK046426', '教研与课程研发技能域', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046424', 2, 2, NULL),
  ('SK046427', '辅导与服务技能域', '[]', 'SKILL', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046424', 2, 2, NULL),
  ('SK046428', '招生与运营技能域', '[]', 'SKILL', NULL, '["JC-11Q69GXKXQ","JC-141RQKY0E5","JC-18N69C28C"]', 'LLM_GEN', 'SK046424', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK046424 在线教育行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046425 学科教学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046426 教研与课程研发技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046427 辅导与服务技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046428 招生与运营技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 小学数学教师（职位码: JC-12BVCAYYAN）| 2026-11-29 | 编码区间 SK046429~MED046557 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046429', '学科知识体系', '[]', 'SKILL', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046430', '备课与教案设计', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046431', '课堂教学法', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('SK046432', '在线授课', '[]', 'SKILL', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046433', '学情诊断', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046434', '作业批改与讲评', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046435', '考试命题', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046436', '班级课堂管理', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('SK046437', '家长沟通', '[]', 'SKILL', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046438', '提优补差', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046439', '错题管理', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('TOL046441', '教学平台使用', '[]', 'TOOL', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV","JC-111NCP7DBE"]', 'MINED', 'SK046425', 3, 2, '[980000022]'),
  ('MED046442', '小学数学教学法', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046443', '数学思维启蒙', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046444', '口算与速算训练', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046445', '几何直观教学', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046446', '应用题突破', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN","JC-10S96OWAUV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046447', '小升初衔接', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046557', '计算能力培养', '[]', 'METHOD', NULL, '["JC-12BVCAYYAN"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046429 学科知识体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046430 备课与教案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046431 课堂教学法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046432 在线授课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046433 学情诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046434 作业批改与讲评 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046435 考试命题 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046436 班级课堂管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046437 家长沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046438 提优补差 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046439 错题管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046442 小学数学教学法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046443 数学思维启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046444 口算与速算训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046445 几何直观教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046446 应用题突破 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046447 小升初衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046557 计算能力培养 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 高中数学教师（职位码: JC-10S96OWAUV）| 2026-11-29 | 编码区间 SK046440~MED046452 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新6+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046440', '直播间授课技巧', '[]', 'SKILL', NULL, '["JC-10S96OWAUV","JC-111NCP7DBE","JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046448', '高考考纲研究', '[]', 'METHOD', NULL, '["JC-10S96OWAUV","JC-111NCP7DBE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046449', '高中数学专题突破', '[]', 'METHOD', NULL, '["JC-10S96OWAUV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046450', '函数与导数教学', '[]', 'METHOD', NULL, '["JC-10S96OWAUV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046451', '解析几何教学', '[]', 'METHOD', NULL, '["JC-10S96OWAUV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046452', '高考真题研究', '[]', 'METHOD', NULL, '["JC-10S96OWAUV","JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046440 直播间授课技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046448 高考考纲研究 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046449 高中数学专题突破 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046450 函数与导数教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046451 解析几何教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046452 高考真题研究 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 高中英语教师（职位码: JC-111NCP7DBE）| 2026-11-29 | 编码区间 MED046453~MED046457 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新5+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046453', '英语语法教学', '[]', 'METHOD', NULL, '["JC-111NCP7DBE","JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046454', '词汇记忆方法', '[]', 'METHOD', NULL, '["JC-111NCP7DBE","JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046455', '听说读写训练', '[]', 'METHOD', NULL, '["JC-111NCP7DBE","JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046456', '英语分级阅读', '[]', 'METHOD', NULL, '["JC-111NCP7DBE","JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046457', '应试写作指导', '[]', 'METHOD', NULL, '["JC-111NCP7DBE","JC-ONCGT5Q3A","JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046453 英语语法教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046454 词汇记忆方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046455 听说读写训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046456 英语分级阅读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046457 应试写作指导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 初中理科教师（职位码: JC-116CXUBCNE）| 2026-11-29 | 编码区间 MED046458~MED046560 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046458', '物理实验教学', '[]', 'METHOD', NULL, '["JC-116CXUBCNE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046459', '化学方程式教学', '[]', 'METHOD', NULL, '["JC-116CXUBCNE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046460', '生物概念教学', '[]', 'METHOD', NULL, '["JC-116CXUBCNE","JC-12B4XJ98WI"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046461', '理科实验设计', '[]', 'METHOD', NULL, '["JC-116CXUBCNE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046558', '物理竞赛辅导', '[]', 'METHOD', NULL, '["JC-116CXUBCNE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046559', '化学实验安全', '[]', 'METHOD', NULL, '["JC-116CXUBCNE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046560', '生物实验操作', '[]', 'METHOD', NULL, '["JC-116CXUBCNE"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046458 物理实验教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046459 化学方程式教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046460 生物概念教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046461 理科实验设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046558 物理竞赛辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046559 化学实验安全 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046560 生物实验操作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 一对一教师（职位码: JC-11BPKBU49Z）| 2026-11-29 | 编码区间 MED046462~MED046695 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046462', '一对一教学方案', '[]', 'METHOD', NULL, '["JC-11BPKBU49Z"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046463', '个性化学习计划', '[]', 'METHOD', NULL, '["JC-11BPKBU49Z","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046464', '即时反馈教学', '[]', 'METHOD', NULL, '["JC-11BPKBU49Z"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046561', '一对一课堂节奏', '[]', 'METHOD', NULL, '["JC-11BPKBU49Z"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046562', '家校沟通记录', '[]', 'METHOD', NULL, '["JC-11BPKBU49Z","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046563', '一对一教案定制', '[]', 'METHOD', NULL, '["JC-11BPKBU49Z"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046564', '阶段测试分析', '[]', 'METHOD', NULL, '["JC-11BPKBU49Z","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046565', '学习动机激发', '[]', 'METHOD', NULL, '["JC-11BPKBU49Z","JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046694', '一对一错题精讲', '[]', 'METHOD', NULL, '["JC-11BPKBU49Z"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046695', '考前冲刺辅导', '[]', 'METHOD', NULL, '["JC-11BPKBU49Z"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046462 一对一教学方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046463 个性化学习计划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046464 即时反馈教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046561 一对一课堂节奏 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046562 家校沟通记录 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046563 一对一教案定制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046564 阶段测试分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046565 学习动机激发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046694 一对一错题精讲 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046695 考前冲刺辅导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 托管教师（职位码: JC-125K6BQ8IV）| 2026-11-29 | 编码区间 MED046465~MED046573 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046465', '托管看护规范', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046466', '作业辅导流程', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046467', '习惯养成引导', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('SK046468', '安全看护', '[]', 'SKILL', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046566', '托管纪律管理', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046567', '作业检查清单', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046568', '接送安全管理', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046569', '餐点管理', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046570', '家长通知', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV","JC-NS3LJWA6C","JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046571', '作业订正跟踪', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046572', '托管环境布置', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046573', '应急联系机制', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046465 托管看护规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046466 作业辅导流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046467 习惯养成引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046468 安全看护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046566 托管纪律管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046567 作业检查清单 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046568 接送安全管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046569 餐点管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046570 家长通知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046571 作业订正跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046572 托管环境布置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046573 应急联系机制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 全科教师（职位码: JC-12B4XJ98WI）| 2026-11-29 | 编码区间 MED046469~MED046581 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046469', '多学科调度辅导', '[]', 'METHOD', NULL, '["JC-12B4XJ98WI"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046470', '全科知识整合', '[]', 'METHOD', NULL, '["JC-12B4XJ98WI"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046574', '跨学科备课', '[]', 'METHOD', NULL, '["JC-12B4XJ98WI"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046575', '单元测验组织', '[]', 'METHOD', NULL, '["JC-12B4XJ98WI","JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046576', '知识点串联', '[]', 'METHOD', NULL, '["JC-12B4XJ98WI"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046577', '早读晚辅管理', '[]', 'METHOD', NULL, '["JC-12B4XJ98WI"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046578', '学生评语撰写', '[]', 'METHOD', NULL, '["JC-12B4XJ98WI"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046579', '家校联系册', '[]', 'METHOD', NULL, '["JC-12B4XJ98WI"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046580', '教学进度管理', '[]', 'METHOD', NULL, '["JC-12B4XJ98WI","JC-143BKL3X9J"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046581', '学习习惯督导', '[]', 'METHOD', NULL, '["JC-12B4XJ98WI"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046469 多学科调度辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046470 全科知识整合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046574 跨学科备课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046575 单元测验组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046576 知识点串联 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046577 早读晚辅管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046578 学生评语撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046579 家校联系册 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046580 教学进度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046581 学习习惯督导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 国际学科教师（职位码: JC-10U5TJL0BJ）| 2026-11-29 | 编码区间 MED046471~MED046655 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046471', 'A-Level 课程教学', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('SK046472', 'IB/AP 课程认知', '[]', 'SKILL', NULL, '["JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046473', '国际考试报名流程', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ","JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('SK046474', '全英文授课', '[]', 'SKILL', NULL, '["JC-10U5TJL0BJ","JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046582', '国际课程备课', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046583', 'A-Level 多科目教学', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046584', '国际考试评分标准', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ","JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046585', 'IGCSE 教学', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046586', '英文教案撰写', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046587', '外教协作', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046588', '留学申请支持', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ","JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046589', '国际学校活动', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046590', '学术诚信教育', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046591', '标化考试规划', '[]', 'METHOD', NULL, '["JC-10U5TJL0BJ","JC-ONCGT5Q3A","JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046655', '国际课程规划', '[]', 'METHOD', NULL, '["JC-141RQKY0E5","JC-10U5TJL0BJ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046471 A-Level 课程教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046472 IB/AP 课程认知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046473 国际考试报名流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046474 全英文授课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046582 国际课程备课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046583 A-Level 多科目教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046584 国际考试评分标准 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046585 IGCSE 教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046586 英文教案撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046587 外教协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046588 留学申请支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046589 国际学校活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046590 学术诚信教育 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046591 标化考试规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046655 国际课程规划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 雅思托福教师（职位码: JC-ONCGT5Q3A）| 2026-11-29 | 编码区间 MED046475~MED046596 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046475', '雅思题型教学', '[]', 'METHOD', NULL, '["JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046476', '托福题型教学', '[]', 'METHOD', NULL, '["JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046477', '口语陪练', '[]', 'METHOD', NULL, '["JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046478', '雅思写作批改', '[]', 'METHOD', NULL, '["JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046592', '雅思口语题库', '[]', 'METHOD', NULL, '["JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046593', '托福听力训练', '[]', 'METHOD', NULL, '["JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046594', '写作模板教学', '[]', 'METHOD', NULL, '["JC-ONCGT5Q3A"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046595', '词汇书研发', '[]', 'METHOD', NULL, '["JC-ONCGT5Q3A","JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046596', '模考组织', '[]', 'METHOD', NULL, '["JC-ONCGT5Q3A","JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046475 雅思题型教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046476 托福题型教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046477 口语陪练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046478 雅思写作批改 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046592 雅思口语题库 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046593 托福听力训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046594 写作模板教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046595 词汇书研发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046596 模考组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 考研教师（职位码: JC-2D6JQ4DXDM）| 2026-11-29 | 编码区间 MED046479~MED046656 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046479', '考研公共课教学', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046480', '考研择校指导', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046481', '复试辅导', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046597', '考研政治教学', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046598', '考研英语教学', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046599', '考研数学教学', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046600', '管综教学', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046601', '考研大纲解析', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046602', '押题与预测', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046603', '长线备考规划', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046604', '调剂指导', '[]', 'METHOD', NULL, '["JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046656', '考研规划', '[]', 'METHOD', NULL, '["JC-141RQKY0E5","JC-2D6JQ4DXDM"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046479 考研公共课教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046480 考研择校指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046481 复试辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046597 考研政治教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046598 考研英语教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046599 考研数学教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046600 管综教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046601 考研大纲解析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046602 押题与预测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046603 长线备考规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046604 调剂指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046656 考研规划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 少儿编程教师（职位码: JC-1LEQPB1S8D）| 2026-11-29 | 编码区间 MED046482~MED046707 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046482', '少儿编程教学法', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D","JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('TOL046483', 'Scratch 教学', '[]', 'TOOL', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('TOL046484', 'Python 少儿教学', '[]', 'TOOL', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046485', '机器人课程教学', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046486', '信奥赛辅导', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046605', 'C++ 信奥教学', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046606', '编程作品评审', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046607', '少儿课堂游戏化', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046608', '家长成果展示', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046609', '编程考级辅导', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046610', '线上编程课授课', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046611', '器材管理', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046696', '少儿编程课纲设计', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D","JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('TOL046697', '图形化编程工具', '[]', 'TOOL', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046698', '少儿编程招生试听', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046699', '信奥真题训练', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046704', '编程教师培训', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046705', '少儿编程赛事组织', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046706', '编程课后服务', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046707', '编程等级测试', '[]', 'METHOD', NULL, '["JC-1LEQPB1S8D"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046482 少儿编程教学法 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046483 Scratch 教学 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046484 Python 少儿教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046485 机器人课程教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046486 信奥赛辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046605 C++ 信奥教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046606 编程作品评审 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046607 少儿课堂游戏化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046608 家长成果展示 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046609 编程考级辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046610 线上编程课授课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046611 器材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046696 少儿编程课纲设计 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046697 图形化编程工具 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046698 少儿编程招生试听 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046699 信奥真题训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046704 编程教师培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046705 少儿编程赛事组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046706 编程课后服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046707 编程等级测试 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 学习机教师（职位码: JC-120DEPRVHA）| 2026-11-29 | 编码区间 MED046487~MED046708 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046487', '学习机内容讲解', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046488', 'AI 互动课陪练', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046489', '学习机功能培训', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046612', '学习机答疑', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046613', '内嵌课程录制', '[]', 'METHOD', NULL, '["JC-120DEPRVHA","JC-143BKL3X9J"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046614', '学习数据解读', '[]', 'METHOD', NULL, '["JC-120DEPRVHA","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046615', '课程更新建议', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046616', '学习机演示', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046617', '家长使用指导', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046700', '学习机课程适配', '[]', 'METHOD', NULL, '["JC-120DEPRVHA","JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046701', 'AI 陪练话术设计', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046702', '学习机体验课', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046703', '设备故障初步排查', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046708', '学习机内容审核', '[]', 'METHOD', NULL, '["JC-120DEPRVHA"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046487 学习机内容讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046488 AI 互动课陪练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046489 学习机功能培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046612 学习机答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046613 内嵌课程录制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046614 学习数据解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046615 课程更新建议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046616 学习机演示 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046617 家长使用指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046700 学习机课程适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046701 AI 陪练话术设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046702 学习机体验课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046703 设备故障初步排查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046708 学习机内容审核 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 主讲教师（职位码: JC-143BKL3X9J）| 2026-11-29 | 编码区间 SK046490~MED046675 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046490', '大班课授课', '[]', 'SKILL', NULL, '["JC-143BKL3X9J"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046491', '公开课转化', '[]', 'METHOD', NULL, '["JC-143BKL3X9J","JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('SK046492', '课堂气氛调动', '[]', 'SKILL', NULL, '["JC-143BKL3X9J"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046493', '多班滚动授课', '[]', 'METHOD', NULL, '["JC-143BKL3X9J"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046618', '大班课互动设计', '[]', 'METHOD', NULL, '["JC-143BKL3X9J"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046619', '辅讲配合', '[]', 'METHOD', NULL, '["JC-143BKL3X9J","JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046620', '巡课质检', '[]', 'METHOD', NULL, '["JC-143BKL3X9J","JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046621', '多平台直播授课', '[]', 'METHOD', NULL, '["JC-143BKL3X9J"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046675', '公开课策划', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ","JC-143BKL3X9J"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046490 大班课授课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046491 公开课转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046492 课堂气氛调动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046493 多班滚动授课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046618 大班课互动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046619 辅讲配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046620 巡课质检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046621 多平台直播授课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046675 公开课策划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 教研组长（职位码: JC-13ZQ9K735I）| 2026-11-29 | 编码区间 MED046494~MED046627 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新20+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046494', '课程大纲设计', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046495', '教学目标制定', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046496', '题库建设', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046497', '讲义编写', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046498', '课程体系规划', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046499', '教研活动组织', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046500', '听评课制度', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046501', '教师培训带教', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046502', '教学效果评估', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046503', '新课研发', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046504', '教研组管理', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046505', '考情分析', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046506', '分层教学设计', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046507', '课件标准化', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046426', 3, 2, NULL),
  ('MED046622', '教研成果沉淀', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046623', '集体备课组织', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046624', '教研资料库', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046625', '跨校区教研', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046626', '新课试讲评审', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046627', '教师考核', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046494 课程大纲设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046495 教学目标制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046496 题库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046497 讲义编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046498 课程体系规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046499 教研活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046500 听评课制度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046501 教师培训带教 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046502 教学效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046503 新课研发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046504 教研组管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046505 考情分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046506 分层教学设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046507 课件标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046622 教研成果沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046623 集体备课组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046624 教研资料库 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046625 跨校区教研 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046626 新课试讲评审 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046627 教师考核 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 辅导老师（职位码: JC-2L5VSSNX1V）| 2026-11-29 | 编码区间 MED046508~MED046671 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046508', '续费续班辅导', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046509', '课后答疑', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046510', '学习进度跟踪', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046511', '家长会组织', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046512', '学情反馈报告', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046513', '作业督促', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046514', '补课安排', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046515', '群内服务运营', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046516', '退费挽单', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C","JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046517', '学习习惯指导', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046521', '满意度维护', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046628', '群发提醒', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046629', '电话回访', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046630', '学习报告生成', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046631', '请假处理', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046632', '课堂表现反馈', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046633', '二次转化', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046634', '续班话术', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046635', '家校群维护', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046636', '试学体验跟进', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V","JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046671', '续费活动策划', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ","JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046508 续费续班辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046509 课后答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046510 学习进度跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046511 家长会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046512 学情反馈报告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046513 作业督促 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046514 补课安排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046515 群内服务运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046516 退费挽单 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046517 学习习惯指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046521 满意度维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046628 群发提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046629 电话回访 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046630 学习报告生成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046631 请假处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046632 课堂表现反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046633 二次转化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046634 续班话术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046635 家校群维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046636 试学体验跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046671 续费活动策划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 学管师（职位码: JC-NS3LJWA6C）| 2026-11-29 | 编码区间 MED046518~MED046640 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 26条(新9+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046518', '学籍与档案管理', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C","JC-18N69C28C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046519', '课时消耗管理', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046520', '续费目标管理', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046522', '学员投诉处理', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C","JC-18N69C28C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046523', '教师协调排课', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C","JC-18N69C28C"]', 'LLM_GEN', 'SK046427', 3, 2, NULL),
  ('MED046637', '学员档案建立', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046638', '阶段规划调整', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046639', '学费催缴', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046640', '转介绍跟进', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C","JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046518 学籍与档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046519 课时消耗管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046520 续费目标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046522 学员投诉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046523 教师协调排课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046637 学员档案建立 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046638 阶段规划调整 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046639 学费催缴 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046640 转介绍跟进 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 课程顾问（职位码: JC-11Q69GXKXQ）| 2026-11-29 | 编码区间 SK046524~MED046649 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新17+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046524', '课程咨询销售', '[]', 'SKILL', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046525', '电话邀约', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046526', '到访接待', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046527', '试听课安排', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ","JC-18N69C28C"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046528', '逼单成交', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046529', '缴费流程办理', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ","JC-18N69C28C"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046530', '转介绍激励', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ","JC-141RQKY0E5"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046531', '客户回访', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046641', '朋友圈营销', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046642', '电话销售技巧', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046643', '客户异议处理', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046644', '面销话术', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046645', '电销话术', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046646', '销售数据分析', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ","JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046647', '签单流程', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ","JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046648', '客户分级管理', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046649', '合规销售', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046524 课程咨询销售 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046525 电话邀约 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046526 到访接待 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046527 试听课安排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046528 逼单成交 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046529 缴费流程办理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046530 转介绍激励 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046531 客户回访 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046641 朋友圈营销 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046642 电话销售技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046643 客户异议处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046644 面销话术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046645 电销话术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046646 销售数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046647 签单流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046648 客户分级管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046649 合规销售 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 学业规划师（职位码: JC-141RQKY0E5）| 2026-11-29 | 编码区间 MED046532~MED046660 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新15+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046532', '学业路径规划', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046533', '升学政策解读', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046534', '留学规划建议', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046535', '择校建议', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046536', '规划方案书', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046537', '生涯规划咨询', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046650', '考试日历管理', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046651', '志愿填报指导', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046652', '分数线分析', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046653', '专业选择建议', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046654', '转学规划', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046657', '留学文书支持', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046658', '家长教育讲座', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046659', '规划案例库', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046660', '竞品机构调研', '[]', 'METHOD', NULL, '["JC-141RQKY0E5"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046532 学业路径规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046533 升学政策解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046534 留学规划建议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046535 择校建议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046536 规划方案书 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046537 生涯规划咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046650 考试日历管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046651 志愿填报指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046652 分数线分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046653 专业选择建议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046654 转学规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046657 留学文书支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046658 家长教育讲座 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046659 规划案例库 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046660 竞品机构调研 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 教务专员（职位码: JC-18N69C28C）| 2026-11-29 | 编码区间 TOL046538~MED046669 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新14+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL046538', '排课系统操作', '[]', 'TOOL', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046539', '教室资源调度', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046540', '教材物资管理', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046541', '学籍注册', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046542', '考试组织', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046661', '学期课表编排', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046662', '代课调度', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046663', '教室卫生检查', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046664', '物料采购', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046665', '学员证办理', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046666', '考场布置', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046667', '家长群发通知', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046668', '教务统计报表', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046669', '安全演练', '[]', 'METHOD', NULL, '["JC-18N69C28C"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL046538 排课系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046539 教室资源调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046540 教材物资管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046541 学籍注册 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046542 考试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046661 学期课表编排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046662 代课调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046663 教室卫生检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046664 物料采购 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046665 学员证办理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046666 考场布置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046667 家长群发通知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046668 教务统计报表 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046669 安全演练 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 课程运营（职位码: JC-26F49Z5AEQ）| 2026-11-29 | 编码区间 MED046543~MED046681 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046543', '课程上架管理', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046544', '课程定价运营', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046545', '开班计划', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046546', '满班率提升', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046547', '直播课运营', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046548', '录播课运营', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046549', '社群招生活动', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046550', '老带新运营', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046670', '课程包设计', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046672', '促销活动设计', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046673', '招生季运营', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046674', '异业合作', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046676', '学习打卡活动', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046677', '结课仪式运营', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046678', '课程满意度调研', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046679', '竞品课程调研', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046680', '渠道地推', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046681', '校区运营支持', '[]', 'METHOD', NULL, '["JC-26F49Z5AEQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046543 课程上架管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046544 课程定价运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046545 开班计划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046546 满班率提升 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046547 直播课运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046548 录播课运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046549 社群招生活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046550 老带新运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046670 课程包设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046672 促销活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046673 招生季运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046674 异业合作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046676 学习打卡活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046677 结课仪式运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046678 课程满意度调研 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046679 竞品课程调研 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046680 渠道地推 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046681 校区运营支持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-012 在线教育 × 职位 教育内容策划（职位码: JC-2GEGFFXESQ）| 2026-11-29 | 编码区间 MED046551~MED046693 | 来源清单 [980000022] Moodle 官方文档 | Moodle | https://docs.moodle.org/ [980000023] 职业技能等级评价规范 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046551', '教育内容选题', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046552', '学科干货内容', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046553', '家长焦虑内容', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046554', '短视频获客脚本', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046555', '教育合规审查', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046556', '社群裂变活动', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046428', 3, 2, NULL),
  ('MED046682', '知识付费内容', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046683', '家长课堂内容', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046684', '讲师包装', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046685', '短视频拍摄剪辑', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046686', '直播课内容策划', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046687', '资料包引流', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046688', '行业报告营销', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046689', '名师访谈内容', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046690', '招生页文案', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046691', '社群内容日历', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046692', '教育热点解读', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL),
  ('MED046693', '转化链路优化', '[]', 'METHOD', NULL, '["JC-2GEGFFXESQ"]', 'LLM_GEN', 'SK046425', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046551 教育内容选题 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046552 学科干货内容 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046553 家长焦虑内容 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046554 短视频获客脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046555 教育合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046556 社群裂变活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046682 知识付费内容 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046683 家长课堂内容 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046684 讲师包装 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046685 短视频拍摄剪辑 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046686 直播课内容策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046687 资料包引流 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046688 行业报告营销 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046689 名师访谈内容 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046690 招生页文案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046691 社群内容日历 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046692 教育热点解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046693 转化链路优化 | LLM_GEN 待人工补充来源

-- 来源登记: [998000012] BOSS直聘在线教育行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-012 在线教育 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210140~EXP210160 | 新增 21 条 | 来源清单 [998000012] | 覆盖: 21 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210140', '高中数学学科教学与提分经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖高中数学学科教学与提分核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-10S96OWAUV"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210141', '国际课程AL数学双语教学经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖国际课程AL数学双语教学核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-10U5TJL0BJ"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210142', '高中英语大班课主讲经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖高中英语大班课主讲核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-111NCP7DBE"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210143', '初中物理课堂教学经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖初中物理课堂教学核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-116CXUBCNE"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210144', '高中语文一对一教学经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖高中语文一对一教学核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-11BPKBU49Z"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210145', '课程咨询与电销面销转化经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖课程咨询与电销面销转化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-11Q69GXKXQ"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210146', '学习机课程内容研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖学习机课程内容研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-120DEPRVHA"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210147', '初中数学托管班教学管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖初中数学托管班教学管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-125K6BQ8IV"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210148', '高中全科教学与班务管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖高中全科教学与班务管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12B4XJ98WI"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210149', '小学数学课堂教学经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖小学数学课堂教学核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12BVCAYYAN"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210150', '考研数学教研与讲义研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖考研数学教研与讲义研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-13ZQ9K735I"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210151', '考研学业规划与择校指导经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖考研学业规划与择校指导核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-141RQKY0E5"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210152', '在线课程主讲与直播教学经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖在线课程主讲与直播教学核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-143BKL3X9J"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210153', '教务排课与学籍管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖教务排课与学籍管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-18N69C28C"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210154', '少儿编程素质教育教学经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖少儿编程素质教育教学核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1LEQPB1S8D"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210155', '课程运营与续班转化经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖课程运营与续班转化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-26F49Z5AEQ"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210156', '考研课程教学与答疑经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖考研课程教学与答疑核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2D6JQ4DXDM"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210157', '教育内容策划与选题经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖教育内容策划与选题核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2GEGFFXESQ"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210158', '在线辅导与学情跟踪经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖在线辅导与学情跟踪核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2L5VSSNX1V"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210159', '学员管理与家长沟通经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖学员管理与家长沟通核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-NS3LJWA6C"]', 'MINED', NULL, 1, 2, '[998000012]'),
  ('EXP210160', '雅思托福教学与提分经验', '[]', 'EXPERIENCE', '{"scope":"任职于在线教育行业相关职位","evidence_criteria":["简历任职记录覆盖雅思托福教学与提分核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-ONCGT5Q3A"]', 'MINED', NULL, 1, 2, '[998000012]');
COMMIT;
-- [REVIEW] EXP210140 高中数学学科教学与提分经验 待人工复核
-- [REVIEW] EXP210141 国际课程AL数学双语教学经验 待人工复核
-- [REVIEW] EXP210142 高中英语大班课主讲经验 待人工复核
-- [REVIEW] EXP210143 初中物理课堂教学经验 待人工复核
-- [REVIEW] EXP210144 高中语文一对一教学经验 待人工复核
-- [REVIEW] EXP210145 课程咨询与电销面销转化经验 待人工复核
-- [REVIEW] EXP210146 学习机课程内容研发经验 待人工复核
-- [REVIEW] EXP210147 初中数学托管班教学管理经验 待人工复核
-- [REVIEW] EXP210148 高中全科教学与班务管理经验 待人工复核
-- [REVIEW] EXP210149 小学数学课堂教学经验 待人工复核
-- [REVIEW] EXP210150 考研数学教研与讲义研发经验 待人工复核
-- [REVIEW] EXP210151 考研学业规划与择校指导经验 待人工复核
-- [REVIEW] EXP210152 在线课程主讲与直播教学经验 待人工复核
-- [REVIEW] EXP210153 教务排课与学籍管理经验 待人工复核
-- [REVIEW] EXP210154 少儿编程素质教育教学经验 待人工复核
-- [REVIEW] EXP210155 课程运营与续班转化经验 待人工复核
-- [REVIEW] EXP210156 考研课程教学与答疑经验 待人工复核
-- [REVIEW] EXP210157 教育内容策划与选题经验 待人工复核
-- [REVIEW] EXP210158 在线辅导与学情跟踪经验 待人工复核
-- [REVIEW] EXP210159 学员管理与家长沟通经验 待人工复核
-- [REVIEW] EXP210160 雅思托福教学与提分经验 待人工复核
