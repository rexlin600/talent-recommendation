-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-069 文化艺术·娱乐 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK181509~SK181513 | 来源清单 | 覆盖: 5个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181509', '文化艺术娱乐行业技能域', '[]', 'SKILL', NULL, '["JC-1XGAIT4O8J", "JC-1N66E8OU2U", "JC-1AMYXXQLZ7"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK181510', '美术书法教学技能域', '[]', 'SKILL', NULL, '["JC-1XGAIT4O8J", "JC-2IATMQ8DFB", "JC-2HAXO8XBWG"]', 'LLM_GEN', 'SK181509', 2, 2, NULL),
  ('SK181511', '音乐教学技能域', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U", "JC-23E9D8QB6S", "JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181509', 2, 2, NULL),
  ('SK181512', '语言表演教学技能域', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7", "JC-2M12BEAV5M", "JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181509', 2, 2, NULL),
  ('SK181513', '场馆与演艺服务技能域', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y", "JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181509', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK181509 文化艺术娱乐行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181510 美术书法教学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181511 音乐教学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181512 语言表演教学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181513 场馆与演艺服务技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 少儿美术教师（职位码: JC-1XGAIT4O8J）| 2026-11-29 | 编码区间 SK181514~SK181527 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181514', '儿童画教学', '[]', 'SKILL', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181515', '线描教学', '[]', 'METHOD', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181516', '色彩感知训练', '[]', 'METHOD', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181517', '水粉画教学', '[]', 'METHOD', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181518', '手工与立体造型教学', '[]', 'SKILL', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181519', '主题创作引导', '[]', 'METHOD', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181520', '画材工具管理', '[]', 'SKILL', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181521', '学生作品讲评', '[]', 'METHOD', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181522', '作品展示墙布置', '[]', 'SKILL', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('EXP181523', '有少儿美术教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明少儿美术教学经验"}', '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181524', '创意美术课程设计', '[]', 'SKILL', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181525', '儿童想象力激发', '[]', 'METHOD', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181526', '节日主题画展组织', '[]', 'SKILL', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181527', '课堂安全用剪管理', '[]', 'SKILL', NULL, '["JC-1XGAIT4O8J"]', 'LLM_GEN', 'SK181510', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181514 儿童画教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181515 线描教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181516 色彩感知训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181517 水粉画教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181518 手工与立体造型教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181519 主题创作引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181520 画材工具管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181521 学生作品讲评 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181522 作品展示墙布置 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181523 有少儿美术教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181524 创意美术课程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181525 儿童想象力激发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181526 节日主题画展组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181527 课堂安全用剪管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 创意美术教师（职位码: JC-2IATMQ8DFB）| 2026-11-29 | 编码区间 SK181528~SK181538 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181528', '综合材料绘画教学', '[]', 'SKILL', NULL, '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181529', '拼贴与拓印教学', '[]', 'METHOD', NULL, '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181530', '粘土与雕塑启蒙', '[]', 'METHOD', NULL, '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181531', '绘本美术结合教学', '[]', 'METHOD', NULL, '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181532', '作品集整理指导', '[]', 'SKILL', NULL, '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181533', '课例研发与打样', '[]', 'SKILL', NULL, '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('EXP181534', '有创意美术教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明创意美术或儿童美术经验"}', '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181535', '艺术大师风格课设计', '[]', 'SKILL', NULL, '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181536', '环保材料利用创作', '[]', 'SKILL', NULL, '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181537', '作品展策展协助', '[]', 'SKILL', NULL, '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181538', '跨学科美育融合', '[]', 'SKILL', NULL, '["JC-2IATMQ8DFB"]', 'LLM_GEN', 'SK181510', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181528 综合材料绘画教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181529 拼贴与拓印教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181530 粘土与雕塑启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181531 绘本美术结合教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181532 作品集整理指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181533 课例研发与打样 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181534 有创意美术教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181535 艺术大师风格课设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181536 环保材料利用创作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181537 作品展策展协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181538 跨学科美育融合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 双语美术教师（职位码: JC-2HAXO8XBWG）| 2026-11-29 | 编码区间 SK181539~SK181546 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181539', '美术术语英文表达', '[]', 'SKILL', NULL, '["JC-2HAXO8XBWG"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181540', '双语课堂示范教学', '[]', 'SKILL', NULL, '["JC-2HAXO8XBWG"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('EXP181541', '有双语教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明双语或全英文授课经验"}', '["JC-2HAXO8XBWG"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181542', '艺术英文绘本教学', '[]', 'SKILL', NULL, '["JC-2HAXO8XBWG"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181543', '国际艺术风格导览', '[]', 'SKILL', NULL, '["JC-2HAXO8XBWG"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181544', '英文课堂游戏化设计', '[]', 'METHOD', NULL, '["JC-2HAXO8XBWG"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181545', '英文艺术家故事讲解', '[]', 'SKILL', NULL, '["JC-2HAXO8XBWG"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181546', '作品英文描述训练', '[]', 'SKILL', NULL, '["JC-2HAXO8XBWG"]', 'LLM_GEN', 'SK181510', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181539 美术术语英文表达 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181540 双语课堂示范教学 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181541 有双语教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181542 艺术英文绘本教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181543 国际艺术风格导览 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181544 英文课堂游戏化设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181545 英文艺术家故事讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181546 作品英文描述训练 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 少儿书法教师（职位码: JC-1IVYRSV8N1）| 2026-11-29 | 编码区间 MED181547~SK181561 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED181547', '坐姿握笔纠正', '[]', 'METHOD', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181548', '楷书基础教学', '[]', 'SKILL', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181549', '笔画笔顺教学', '[]', 'METHOD', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181550', '间架结构讲解', '[]', 'METHOD', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181551', '临帖指导', '[]', 'METHOD', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181552', '书法考级辅导', '[]', 'SKILL', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181553', '作品章法布局指导', '[]', 'SKILL', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181554', '文房四宝使用教学', '[]', 'SKILL', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181555', '软笔硬笔教学切换', '[]', 'SKILL', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('EXP181556', '有书法教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明书法教学或专业背景"}', '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181557', '书法比赛组织参与', '[]', 'SKILL', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181558', '春联与主题创作课', '[]', 'SKILL', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181559', '书写作品装裱指导', '[]', 'SKILL', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181560', '学员进步对比档案', '[]', 'SKILL', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181561', '国学文化融入讲解', '[]', 'SKILL', NULL, '["JC-1IVYRSV8N1"]', 'LLM_GEN', 'SK181510', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED181547 坐姿握笔纠正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181548 楷书基础教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181549 笔画笔顺教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181550 间架结构讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181551 临帖指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181552 书法考级辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181553 作品章法布局指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181554 文房四宝使用教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181555 软笔硬笔教学切换 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181556 有书法教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181557 书法比赛组织参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181558 春联与主题创作课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181559 书写作品装裱指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181560 学员进步对比档案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181561 国学文化融入讲解 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 硬笔书法教师（职位码: JC-27S61JFJBL）| 2026-11-29 | 编码区间 SK181562~SK181572 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181562', '硬笔楷书教学', '[]', 'SKILL', NULL, '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181563', '同步生字教学', '[]', 'SKILL', NULL, '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181564', '卷面书写规范训练', '[]', 'SKILL', NULL, '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181565', '田字格与米字格运用', '[]', 'SKILL', NULL, '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181566', '练字帖选用指导', '[]', 'SKILL', NULL, '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181567', '书写速度与工整平衡训练', '[]', 'METHOD', NULL, '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('EXP181568', '有硬笔书法教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明硬笔书法教学经验"}', '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181569', '书写习惯跟踪反馈', '[]', 'SKILL', NULL, '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('MED181570', '每周写字测评组织', '[]', 'METHOD', NULL, '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181571', '幼小衔接写字启蒙', '[]', 'SKILL', NULL, '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL),
  ('SK181572', '作业字迹改善案例沉淀', '[]', 'SKILL', NULL, '["JC-27S61JFJBL"]', 'LLM_GEN', 'SK181510', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181562 硬笔楷书教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181563 同步生字教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181564 卷面书写规范训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181565 田字格与米字格运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181566 练字帖选用指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181567 书写速度与工整平衡训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181568 有硬笔书法教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181569 书写习惯跟踪反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181570 每周写字测评组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181571 幼小衔接写字启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181572 作业字迹改善案例沉淀 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 音乐导师（职位码: JC-1N66E8OU2U）| 2026-11-29 | 编码区间 SK181573~SK181590 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181573', '乐理基础教学', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181574', '视唱练耳训练', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181575', '器乐一对一教学', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181576', '考级曲目教学', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('MED181577', '演奏示范教学', '[]', 'METHOD', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181578', '练琴计划制定', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('MED181579', '音准节奏纠正', '[]', 'METHOD', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181580', '舞台表演指导', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181581', '音乐会组织参与', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181582', '琴房课时管理', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181583', '家长陪练沟通', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181584', '学生成绩追踪', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('EXP181585', '有器乐教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明器乐或声乐教学经验"}', '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181586', '考级报名事务协助', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181587', '比赛选曲与排练', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181588', '音乐启蒙集体课', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181589', '练琴打卡督导', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181590', '演出服装与台风指导', '[]', 'SKILL', NULL, '["JC-1N66E8OU2U"]', 'LLM_GEN', 'SK181511', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181573 乐理基础教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181574 视唱练耳训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181575 器乐一对一教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181576 考级曲目教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181577 演奏示范教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181578 练琴计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181579 音准节奏纠正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181580 舞台表演指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181581 音乐会组织参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181582 琴房课时管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181583 家长陪练沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181584 学生成绩追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181585 有器乐教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181586 考级报名事务协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181587 比赛选曲与排练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181588 音乐启蒙集体课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181589 练琴打卡督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181590 演出服装与台风指导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 双语音乐教师（职位码: JC-23E9D8QB6S）| 2026-11-29 | 编码区间 SK181591~SK181601 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181591', '音乐律动课组织', '[]', 'SKILL', NULL, '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181592', '英文儿歌教学', '[]', 'SKILL', NULL, '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181593', '奥尔夫音乐活动', '[]', 'SKILL', NULL, '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181594', '器乐启蒙教学', '[]', 'SKILL', NULL, '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('EXP181595', '有双语音乐教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明双语或国际音乐课程经验"}', '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181596', '音乐术语英文讲解', '[]', 'SKILL', NULL, '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181597', '小型音乐会编排', '[]', 'SKILL', NULL, '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181598', '多文化音乐赏析课', '[]', 'SKILL', NULL, '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181599', '乐器认知体验课', '[]', 'SKILL', NULL, '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181600', '英文歌词教唱模块', '[]', 'SKILL', NULL, '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181601', '音乐游戏英文口令运用', '[]', 'SKILL', NULL, '["JC-23E9D8QB6S"]', 'LLM_GEN', 'SK181511', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181591 音乐律动课组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181592 英文儿歌教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181593 奥尔夫音乐活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181594 器乐启蒙教学 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181595 有双语音乐教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181596 音乐术语英文讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181597 小型音乐会编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181598 多文化音乐赏析课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181599 乐器认知体验课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181600 英文歌词教唱模块 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181601 音乐游戏英文口令运用 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 音乐作品集导师（职位码: JC-GR0YF0G0X）| 2026-11-29 | 编码区间 SK181602~SK181621 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181602', '作品集规划与选曲', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181603', '演奏录音指导', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('MED181604', '曲目技术难点攻克', '[]', 'METHOD', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181605', '音乐表现力打磨', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181606', '院校申请曲目要求研究', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181607', '乐理与视唱补强', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181608', '模拟面试演奏辅导', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181609', '作品集排版审核', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181610', '录音棚事务协调', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181611', '申请文书音乐陈述指导', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181612', '海外院校曲目库研究', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('EXP181613', '有音乐留学作品集经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明音乐作品集或海外院校经验"}', '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181614', '大师课与观摩组织', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181615', '练习计划与周期管理', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181616', '备选曲目库维护', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('MED181617', '演奏视频自评复盘', '[]', 'METHOD', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181618', '阶段性演奏评估', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181619', '曲目版权与谱本管理', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181620', '乐谱标注与批注整理', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL),
  ('SK181621', '预选校面试时间规划', '[]', 'SKILL', NULL, '["JC-GR0YF0G0X"]', 'LLM_GEN', 'SK181511', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181602 作品集规划与选曲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181603 演奏录音指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181604 曲目技术难点攻克 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181605 音乐表现力打磨 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181606 院校申请曲目要求研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181607 乐理与视唱补强 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181608 模拟面试演奏辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181609 作品集排版审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181610 录音棚事务协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181611 申请文书音乐陈述指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181612 海外院校曲目库研究 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181613 有音乐留学作品集经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181614 大师课与观摩组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181615 练习计划与周期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181616 备选曲目库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181617 演奏视频自评复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181618 阶段性演奏评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181619 曲目版权与谱本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181620 乐谱标注与批注整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181621 预选校面试时间规划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 戏剧表演教师（职位码: JC-1AMYXXQLZ7）| 2026-11-29 | 编码区间 SK181622~SK181634 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181622', '表演基础训练', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181623', '台词与发声训练', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181624', '形体与舞台走位', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181625', '剧本围读组织', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181626', '儿童剧排练组织', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181627', '汇演节目编排', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181628', '道具服装管理', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181629', '剧场彩排执行', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('EXP181630', '有戏剧教育经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明戏剧教育或表演教学经验"}', '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181631', '即兴戏剧游戏带领', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181632', '情绪表达训练', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181633', '舞台化妆基础', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181634', '演出安全与彩排调度', '[]', 'SKILL', NULL, '["JC-1AMYXXQLZ7"]', 'LLM_GEN', 'SK181512', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181622 表演基础训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181623 台词与发声训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181624 形体与舞台走位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181625 剧本围读组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181626 儿童剧排练组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181627 汇演节目编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181628 道具服装管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181629 剧场彩排执行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181630 有戏剧教育经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181631 即兴戏剧游戏带领 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181632 情绪表达训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181633 舞台化妆基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181634 演出安全与彩排调度 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 双语戏剧教师（职位码: JC-2M12BEAV5M）| 2026-11-29 | 编码区间 SK181635~SK181642 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181635', '英文剧本围读组织', '[]', 'SKILL', NULL, '["JC-2M12BEAV5M"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181636', '英文儿童剧排练组织', '[]', 'SKILL', NULL, '["JC-2M12BEAV5M"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181637', '发音语调舞台化训练', '[]', 'SKILL', NULL, '["JC-2M12BEAV5M"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('EXP181638', '有双语戏剧教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明双语戏剧或英文剧经验"}', '["JC-2M12BEAV5M"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181639', '英文音乐剧片段教学', '[]', 'SKILL', NULL, '["JC-2M12BEAV5M"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181640', '跨文化剧目选择', '[]', 'SKILL', NULL, '["JC-2M12BEAV5M"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181641', '英文剧本文本讲解', '[]', 'SKILL', NULL, '["JC-2M12BEAV5M"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181642', '双语剧目海报制作', '[]', 'SKILL', NULL, '["JC-2M12BEAV5M"]', 'LLM_GEN', 'SK181512', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181635 英文剧本围读组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181636 英文儿童剧排练组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181637 发音语调舞台化训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181638 有双语戏剧教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181639 英文音乐剧片段教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181640 跨文化剧目选择 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181641 英文剧本文本讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181642 双语剧目海报制作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 演讲口才教师（职位码: JC-1SJA2BSXKO）| 2026-11-29 | 编码区间 SK181643~MED181658 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181643', '公众表达训练', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181644', '演讲稿撰写指导', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181645', '即兴表达训练', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181646', '台风与肢体语言训练', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181647', '声音气息控制训练', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181648', '逻辑结构化表达训练', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181649', '辩论赛指导', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181650', '主持词撰写指导', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('MED181651', '模拟演讲排练', '[]', 'METHOD', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181652', '演讲比赛组织', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181653', '怯场心理疏导', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('EXP181654', '有口才教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明口才或演讲教学经验"}', '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181655', '朗诵艺术指导', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181656', '镜头前表达训练', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181657', '学员进步视频记录', '[]', 'SKILL', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('MED181658', '比赛稿一对一打磨', '[]', 'METHOD', NULL, '["JC-1SJA2BSXKO"]', 'LLM_GEN', 'SK181512', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181643 公众表达训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181644 演讲稿撰写指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181645 即兴表达训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181646 台风与肢体语言训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181647 声音气息控制训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181648 逻辑结构化表达训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181649 辩论赛指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181650 主持词撰写指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181651 模拟演讲排练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181652 演讲比赛组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181653 怯场心理疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181654 有口才教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181655 朗诵艺术指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181656 镜头前表达训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181657 学员进步视频记录 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181658 比赛稿一对一打磨 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 口才教师（职位码: JC-5MHUF138Z）| 2026-11-29 | 编码区间 SK181659~SK181667 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新9+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181659', '发音吐字正音训练', '[]', 'SKILL', NULL, '["JC-5MHUF138Z"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('MED181660', '看图说话教学', '[]', 'METHOD', NULL, '["JC-5MHUF138Z"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181661', '儿歌朗诵教学', '[]', 'SKILL', NULL, '["JC-5MHUF138Z"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181662', '小主持人课教学', '[]', 'SKILL', NULL, '["JC-5MHUF138Z"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181663', '汇报演出组织', '[]', 'SKILL', NULL, '["JC-5MHUF138Z"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181664', '说话礼仪与倾听训练', '[]', 'SKILL', NULL, '["JC-5MHUF138Z"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181665', '语言游戏设计', '[]', 'SKILL', NULL, '["JC-5MHUF138Z"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('MED181666', '口部操与气息练习', '[]', 'METHOD', NULL, '["JC-5MHUF138Z"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181667', '演出服装化妆协调', '[]', 'SKILL', NULL, '["JC-5MHUF138Z"]', 'LLM_GEN', 'SK181512', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181659 发音吐字正音训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181660 看图说话教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181661 儿歌朗诵教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181662 小主持人课教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181663 汇报演出组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181664 说话礼仪与倾听训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181665 语言游戏设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181666 口部操与气息练习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181667 演出服装化妆协调 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 故事表演教师（职位码: JC-2DTIYRSWWY）| 2026-11-29 | 编码区间 EXP181668~SK181670 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新3+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP181668', '有故事表演教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明故事表演或语言表演经验"}', '["JC-2DTIYRSWWY"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181669', '肢体律动配合教学', '[]', 'SKILL', NULL, '["JC-2DTIYRSWWY"]', 'LLM_GEN', 'SK181512', 3, 2, NULL),
  ('SK181670', '听众反馈引导技巧', '[]', 'SKILL', NULL, '["JC-2DTIYRSWWY"]', 'LLM_GEN', 'SK181512', 3, 2, NULL)
COMMIT;
-- [REVIEW] EXP181668 有故事表演教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181669 肢体律动配合教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181670 听众反馈引导技巧 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 音响调音师（职位码: JC-2IKO1HH42Y）| 2026-11-29 | 编码区间 SK181671~SK181690 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181671', '音响系统搭建调试', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('TOL181672', '调音台操作', '[]', 'TOOL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181673', '麦克风选择与摆位', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181674', '现场返听调试', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181675', '啸叫排查抑制', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181676', '均衡与效果器调节', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181677', '彩排跟场调音', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181678', '演出中实时监听调整', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181679', '设备巡检与线缆管理', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181680', '录音收音备份', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181681', '不同曲风格调音适配', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181682', '剧场与户外扩声差异应对', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('EXP181683', '有演出调音经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明现场演出调音经验"}', '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181684', '电力与接地安全检查', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181685', '设备清单与租赁对接', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181686', '音响故障应急处理', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181687', '多分区音响同步控制', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181688', '装台与拆台执行', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181689', '无线频点规划防串频', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181690', '乐器拾音方案配合', '[]', 'SKILL', NULL, '["JC-2IKO1HH42Y"]', 'LLM_GEN', 'SK181513', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181671 音响系统搭建调试 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181672 调音台操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181673 麦克风选择与摆位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181674 现场返听调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181675 啸叫排查抑制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181676 均衡与效果器调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181677 彩排跟场调音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181678 演出中实时监听调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181679 设备巡检与线缆管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181680 录音收音备份 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181681 不同曲风格调音适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181682 剧场与户外扩声差异应对 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181683 有演出调音经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181684 电力与接地安全检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181685 设备清单与租赁对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181686 音响故障应急处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181687 多分区音响同步控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181688 装台与拆台执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181689 无线频点规划防串频 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181690 乐器拾音方案配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-069 文化艺术·娱乐 × 职位 美术馆研究与导览主管（职位码: JC-1J0X97ICO1）| 2026-11-29 | 编码区间 SK181691~SK181710 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181691', '展览研究与大纲撰写', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181692', '导览词撰写与更新', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181693', '导览讲解培训', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181694', '观众动线设计', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181695', '展品说明牌内容审核', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181696', '公共教育活动策划', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181697', '志愿者管理培训', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181698', '观众调研与反馈分析', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181699', '艺术史专题研究', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181700', '跨界合作展览协调', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181701', '语音导览内容制作', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181702', '无障碍导览服务设计', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('EXP181703', '有美术馆或博物馆经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明美术馆博物馆或策展经验"}', '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181704', '少儿美育导览课程', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181705', '展览媒体开放日执行', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181706', '藏品影像资料管理', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181707', '文创内容策划支持', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181708', '观众投诉与建议处理', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181709', '展览画册文字校对', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL),
  ('SK181710', '馆校合作课程对接', '[]', 'SKILL', NULL, '["JC-1J0X97ICO1"]', 'LLM_GEN', 'SK181513', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181691 展览研究与大纲撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181692 导览词撰写与更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181693 导览讲解培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181694 观众动线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181695 展品说明牌内容审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181696 公共教育活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181697 志愿者管理培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181698 观众调研与反馈分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181699 艺术史专题研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181700 跨界合作展览协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181701 语音导览内容制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181702 无障碍导览服务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181703 有美术馆或博物馆经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181704 少儿美育导览课程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181705 展览媒体开放日执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181706 藏品影像资料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181707 文创内容策划支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181708 观众投诉与建议处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181709 展览画册文字校对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181710 馆校合作课程对接 | LLM_GEN 待人工补充来源
