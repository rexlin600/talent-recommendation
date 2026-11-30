-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-066 学校·学历教育 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK180899~SK181054 | 来源清单 | 覆盖: 4个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180899', '学校学历教育行业技能域', '[]', 'SKILL', NULL, '["JC-UH0M232Q3", "JC-14YJSSDRJS", "JC-9KKWZYXYN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK181054', '学校学科教学技能域', '[]', 'SKILL', NULL, '["JC-UH0M232Q3", "JC-28SQNIEJAF", "JC-NGEV74HEF"]', 'LLM_GEN', 'SK180899', 2, 2, NULL),
  ('SK180900', '智慧课堂教学技能域', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS", "JC-1T707A0CBU", "JC-14GUE2PTDG"]', 'LLM_GEN', 'SK180899', 2, 2, NULL),
  ('SK180901', '学校教师综合技能域', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN", "JC-6FUH54BYL", "JC-29MB656C1C"]', 'LLM_GEN', 'SK180899', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK180899 学校学历教育行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181054 学校学科教学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180900 智慧课堂教学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180901 学校教师综合技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学历史教师（职位码: JC-UH0M232Q3）| 2026-11-29 | 编码区间 SK180902~MED180910 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180902', '课程标准解读', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180903', '期中期末考试组织', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180904', '班级课堂管理常规', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180905', '学业水平考试辅导', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180906', '分层作业设计', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('EXP180907', '有中学历史任教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中学历史学科任教经验"}', '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180908', '历史教研组活动参与', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180909', '乡土历史资源教学', '[]', 'METHOD', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180910', '跨学科主题教学', '[]', 'METHOD', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180902 课程标准解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180903 期中期末考试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180904 班级课堂管理常规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180905 学业水平考试辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180906 分层作业设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180907 有中学历史任教经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180908 历史教研组活动参与 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180909 乡土历史资源教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180910 跨学科主题教学 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学生物教师（职位码: JC-28SQNIEJAF）| 2026-11-29 | 编码区间 MED180911~SK180917 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 23条(新7+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180911', '实验教学准备', '[]', 'METHOD', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180912', '显微镜操作教学', '[]', 'METHOD', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180913', '生物图表教学', '[]', 'METHOD', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('EXP180914', '有中学生物任教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中学生物学科任教经验"}', '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180915', '实验探究题训练', '[]', 'METHOD', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180916', '校园生物实践活动', '[]', 'SKILL', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180917', '生物竞赛辅导', '[]', 'SKILL', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180911 实验教学准备 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180912 显微镜操作教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180913 生物图表教学 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180914 有中学生物任教经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180915 实验探究题训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180916 校园生物实践活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180917 生物竞赛辅导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学素养语文教师（职位码: JC-NGEV74HEF）| 2026-11-29 | 编码区间 MED180918~MED180923 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新6+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180918', '口语交际教学', '[]', 'METHOD', NULL, '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180919', '综合性学习组织', '[]', 'SKILL', NULL, '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('EXP180920', '有中学语文任教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中学语文学科任教经验"}', '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180921', '语文社团活动指导', '[]', 'SKILL', NULL, '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180922', '经典诵读活动组织', '[]', 'METHOD', NULL, '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180923', '书写规范指导', '[]', 'METHOD', NULL, '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180918 口语交际教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180919 综合性学习组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180920 有中学语文任教经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180921 语文社团活动指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180922 经典诵读活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180923 书写规范指导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学素养数学教师（职位码: JC-10U4A31DJO）| 2026-11-29 | 编码区间 SK180924~SK180929 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新6+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180924', '数学思维训练教学', '[]', 'SKILL', NULL, '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180925', '解题步骤规范化教学', '[]', 'SKILL', NULL, '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180926', '数学建模启蒙', '[]', 'METHOD', NULL, '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('EXP180927', '有中学数学任教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中学数学学科任教经验"}', '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180928', '数学文化活动组织', '[]', 'SKILL', NULL, '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180929', '单元整体教学设计', '[]', 'SKILL', NULL, '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180924 数学思维训练教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180925 解题步骤规范化教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180926 数学建模启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180927 有中学数学任教经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180928 数学文化活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180929 单元整体教学设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学素养英语教师（职位码: JC-147430YZ1A）| 2026-11-29 | 编码区间 SK180930~SK180936 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新7+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180930', '口语情景教学', '[]', 'SKILL', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180931', '英语写作教学', '[]', 'SKILL', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180932', '英语戏剧表演活动', '[]', 'SKILL', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180933', '英语角组织', '[]', 'SKILL', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('EXP180934', '有中学英语任教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中学英语学科任教经验"}', '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180935', '英文书写规范训练', '[]', 'METHOD', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180936', '阅读素养课程实施', '[]', 'SKILL', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180930 口语情景教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180931 英语写作教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180932 英语戏剧表演活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180933 英语角组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180934 有中学英语任教经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180935 英文书写规范训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180936 阅读素养课程实施 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 俄语教师（职位码: JC-1HMANZICN5）| 2026-11-29 | 编码区间 SK180937~SK180949 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180937', '俄语语音教学', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180938', '俄语语法教学', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180939', '俄语词汇教学', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180940', '俄语口语会话教学', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180941', '俄语听力训练', '[]', 'METHOD', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180942', '俄语写作教学', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180943', '俄语文化背景教学', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180944', '小语种高考备考辅导', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180945', '俄语情景对话训练', '[]', 'METHOD', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('EXP180946', '有俄语教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明俄语教学或留学背景"}', '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180947', '俄语歌曲影视辅助教学', '[]', 'METHOD', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180948', '中俄交流活动组织', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180949', '俄语等级考试辅导', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180937 俄语语音教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180938 俄语语法教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180939 俄语词汇教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180940 俄语口语会话教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180941 俄语听力训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180942 俄语写作教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180943 俄语文化背景教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180944 小语种高考备考辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180945 俄语情景对话训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180946 有俄语教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180947 俄语歌曲影视辅助教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180948 中俄交流活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180949 俄语等级考试辅导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学智慧学习数学教师（职位码: JC-14YJSSDRJS）| 2026-11-29 | 编码区间 TOL180950~SK180959 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL180950', '智慧课堂设备使用', '[]', 'TOOL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180951', '学情大数据分析', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180952', '平板教学互动设计', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('MED180953', '微课录制与使用', '[]', 'METHOD', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180954', '自适应练习推送', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180955', '课堂即时测评反馈', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('EXP180956', '有智慧课堂教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明智慧课堂或平板教学经验"}', '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('MED180957', '录播课回放点评', '[]', 'METHOD', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180958', '数字资源库建设', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180959', '家校数据沟通', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL)
COMMIT;
-- [REVIEW] TOL180950 智慧课堂设备使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180951 学情大数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180952 平板教学互动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180953 微课录制与使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180954 自适应练习推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180955 课堂即时测评反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180956 有智慧课堂教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180957 录播课回放点评 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180958 数字资源库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180959 家校数据沟通 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学智慧学习物理教师（职位码: JC-1T707A0CBU）| 2026-11-29 | 编码区间 SK180960~SK180962 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新3+复用19) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180960', '虚拟实验演示教学', '[]', 'SKILL', NULL, '["JC-1T707A0CBU"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180961', '物理建模教学', '[]', 'SKILL', NULL, '["JC-1T707A0CBU"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180962', '传感器实验整合教学', '[]', 'SKILL', NULL, '["JC-1T707A0CBU"]', 'LLM_GEN', 'SK180900', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180960 虚拟实验演示教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180961 物理建模教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180962 传感器实验整合教学 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学智慧学习化学教师（职位码: JC-14GUE2PTDG）| 2026-11-29 | 编码区间 MED180963~SK180964 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新2+复用20) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180963', '微观机理动画教学', '[]', 'METHOD', NULL, '["JC-14GUE2PTDG"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180964', '实验视频资源建设', '[]', 'SKILL', NULL, '["JC-14GUE2PTDG"]', 'LLM_GEN', 'SK180900', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180963 微观机理动画教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180964 实验视频资源建设 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学智慧学习语文教师（职位码: JC-2K4KJ23G3）| 2026-11-29 | 编码区间 SK180965~SK180967 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新3+复用19) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180965', '平板阅读教学组织', '[]', 'SKILL', NULL, '["JC-2K4KJ23G3"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180966', '数字化阅读指导', '[]', 'SKILL', NULL, '["JC-2K4KJ23G3"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180967', '作文智能批改复核', '[]', 'SKILL', NULL, '["JC-2K4KJ23G3"]', 'LLM_GEN', 'SK180900', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180965 平板阅读教学组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180966 数字化阅读指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180967 作文智能批改复核 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学智慧学习英语教师（职位码: JC-1QNW42XBUJ）| 2026-11-29 | 编码区间 TOL180968~SK180970 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新3+复用19) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL180968', '口语测评系统应用', '[]', 'TOOL', NULL, '["JC-1QNW42XBUJ"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180969', '配音跟读活动组织', '[]', 'SKILL', NULL, '["JC-1QNW42XBUJ"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180970', '听说训练数据跟踪', '[]', 'SKILL', NULL, '["JC-1QNW42XBUJ"]', 'LLM_GEN', 'SK180900', 3, 2, NULL)
COMMIT;
-- [REVIEW] TOL180968 口语测评系统应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180969 配音跟读活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180970 听说训练数据跟踪 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 专任教师（职位码: JC-9KKWZYXYN）| 2026-11-29 | 编码区间 SK180971~SK180980 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180971', '家访沟通', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180972', '班主任工作协助', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180973', '课后服务组织', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180974', '教学反思撰写', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('MED180975', '公开课准备', '[]', 'METHOD', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180976', '师徒结对学习', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('EXP180977', '有学科教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学科教学或教学工作经历"}', '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180978', '教学常规材料整理', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180979', '学业质量分析', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180980', '继续教育学时完成', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180971 家访沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180972 班主任工作协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180973 课后服务组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180974 教学反思撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180975 公开课准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180976 师徒结对学习 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180977 有学科教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180978 教学常规材料整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180979 学业质量分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180980 继续教育学时完成 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 专任教师岗（职位码: JC-6FUH54BYL）| 2026-11-29 | 编码区间 MED180981~SK180991 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新11+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180981', '实训指导', '[]', 'METHOD', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180982', '顶岗实习指导', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180983', '技能竞赛训练指导', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180984', '课程思政融入教学', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180985', '教学资料归档', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('EXP180986', '有专任教师经历', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明专任教师或讲师经历"}', '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180987', '试卷库建设', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180988', '教学能力比赛参与', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180989', '校企合作课程参与', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180990', '学业考核组织', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180991', '教学诊改材料撰写', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180981 实训指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180982 顶岗实习指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180983 技能竞赛训练指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180984 课程思政融入教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180985 教学资料归档 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180986 有专任教师经历 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180987 试卷库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180988 教学能力比赛参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180989 校企合作课程参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180990 学业考核组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180991 教学诊改材料撰写 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 专职教师（职位码: JC-29MB656C1C）| 2026-11-29 | 编码区间 MED180992~SK180998 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新7+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180992', '一对一答疑辅导', '[]', 'METHOD', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180993', '教学计划执行', '[]', 'SKILL', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('EXP180994', '有专职教师经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明专职教师授课经历"}', '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180995', '教学质量目标达成', '[]', 'SKILL', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180996', '标准化教案执行', '[]', 'SKILL', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('MED180997', '课堂呈现训练', '[]', 'METHOD', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK180998', '学员满意度维护', '[]', 'SKILL', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180992 一对一答疑辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180993 教学计划执行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180994 有专职教师经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180995 教学质量目标达成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180996 标准化教案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180997 课堂呈现训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180998 学员满意度维护 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 专业课教师（职位码: JC-2G4XCN0LG7）| 2026-11-29 | 编码区间 SK180999~SK181008 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180999', '理实一体化教学', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181000', '实训课程组织', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181001', '实训设备管理', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181002', '职业技能等级辅导', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181003', '行业新技术引入教学', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('EXP181004', '有专业课教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明职业院校专业课教学经验"}', '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181005', '实训安全规程教育', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181006', '校企合作项目教学', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181007', '1X证书考核辅导', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181008', '教学资源包制作', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180999 理实一体化教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181000 实训课程组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181001 实训设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181002 职业技能等级辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181003 行业新技术引入教学 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181004 有专业课教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181005 实训安全规程教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181006 校企合作项目教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181007 1X证书考核辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181008 教学资源包制作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 人文素养教师（职位码: JC-KV6I5DC3N）| 2026-11-29 | 编码区间 SK181009~SK181023 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181009', '人文素养课程设计', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181010', '经典诵读教学', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181011', '礼仪修养教学', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181012', '美育活动组织', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181013', '读书会组织', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181014', '演讲与口才训练', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181015', '校园文化活动执行', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181016', '学生社团指导', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181017', '研学活动带队', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('EXP181018', '有人文素养课程经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明人文素养或美育课程经验"}', '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181019', '德育主题活动组织', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181020', '传统文化节日课程', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181021', '学生作品策展', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181022', '生涯启蒙教育', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181023', '心理健康协同关注', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181009 人文素养课程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181010 经典诵读教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181011 礼仪修养教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181012 美育活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181013 读书会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181014 演讲与口才训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181015 校园文化活动执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181016 学生社团指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181017 研学活动带队 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181018 有人文素养课程经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181019 德育主题活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181020 传统文化节日课程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181021 学生作品策展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181022 生涯启蒙教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181023 心理健康协同关注 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 储备教师（职位码: JC-1HN9MNAGPO）| 2026-11-29 | 编码区间 SK181024~SK181038 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181024', '教育教学理论培训', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181025', '听课记录学习', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('MED181026', '试讲考核', '[]', 'METHOD', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181027', '班级课堂管理见习', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('MED181028', '作业批改见习', '[]', 'METHOD', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181029', '课程标准学习', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181030', '教师资格要求达标', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181031', '普通话水平达标', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181032', '三笔字训练', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('EXP181033', '有带薪培训期安排', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "岗位注明储备期培训与考核转正机制"}', '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181034', '课件制作基础', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181035', '班主任见习', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181036', '教学技能比武参与', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181037', '教育学心理学基础', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181038', '课堂纪律管理见习', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181024 教育教学理论培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181025 听课记录学习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181026 试讲考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181027 班级课堂管理见习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181028 作业批改见习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181029 课程标准学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181030 教师资格要求达标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181031 普通话水平达标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181032 三笔字训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181033 有带薪培训期安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181034 课件制作基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181035 班主任见习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181036 教学技能比武参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181037 教育学心理学基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181038 课堂纪律管理见习 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 学术教师（职位码: JC-23MNO28BBA）| 2026-11-29 | 编码区间 SK181039~SK181053 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181039', '学术课程授课', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181040', '批判性思维教学', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181041', '学术写作指导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('MED181042', '研讨课组织', '[]', 'METHOD', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181043', '文献阅读指导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181044', '课题研究指导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181045', '竞赛辅导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181046', '升学指导配合', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181047', '英语学术阅读训练', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('EXP181048', '有学术课程教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学术型课程或国际课程教学经验"}', '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181049', '学术规范与诚信教育', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181050', '研究性学习项目指导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181051', '学术海报与展示辅导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('MED181052', '跨学科探究教学', '[]', 'METHOD', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181053', '学术讲座组织', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181039 学术课程授课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181040 批判性思维教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181041 学术写作指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181042 研讨课组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181043 文献阅读指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181044 课题研究指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181045 竞赛辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181046 升学指导配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181047 英语学术阅读训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181048 有学术课程教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181049 学术规范与诚信教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181050 研究性学习项目指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181051 学术海报与展示辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181052 跨学科探究教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181053 学术讲座组织 | LLM_GEN 待人工补充来源
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-066 学校·学历教育 技能树 | 2026-11-29 | N8 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK180001~SK210000

-- =============================================================

-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK180899~SK181054 | 来源清单 | 覆盖: 4个(根+域) | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK181054', '学校学科教学技能域', '[]', 'SKILL', NULL, '["JC-UH0M232Q3", "JC-28SQNIEJAF", "JC-NGEV74HEF"]', 'LLM_GEN', 'SK180899', 2, 2, NULL),
  ('SK180900', '智慧课堂教学技能域', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS", "JC-1T707A0CBU", "JC-14GUE2PTDG"]', 'LLM_GEN', 'SK180899', 2, 2, NULL),


COMMIT;
-- [REVIEW] SK180899 学校学历教育行业技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181054 学校学科教学技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180900 智慧课堂教学技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180901 学校教师综合技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学历史教师（职位码: JC-UH0M232Q3）| 2026-11-29 | 编码区间 SK180902~MED180910 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK180902', '课程标准解读', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180903', '期中期末考试组织', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),


  ('SK180905', '学业水平考试辅导', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180906', '分层作业设计', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),


  ('SK180908', '历史教研组活动参与', '[]', 'SKILL', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180909', '乡土历史资源教学', '[]', 'METHOD', NULL, '["JC-UH0M232Q3"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK180902 课程标准解读 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180904 班级课堂管理常规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180905 学业水平考试辅导 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP180907 有中学历史任教经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180908 历史教研组活动参与 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180909 乡土历史资源教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180910 跨学科主题教学 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学生物教师（职位码: JC-28SQNIEJAF）| 2026-11-29 | 编码区间 MED180911~SK180917 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 23条(新7+复用16) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED180911', '实验教学准备', '[]', 'METHOD', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('MED180912', '显微镜操作教学', '[]', 'METHOD', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('MED180913', '生物图表教学', '[]', 'METHOD', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('EXP180914', '有中学生物任教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中学生物学科任教经验"}', '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('MED180915', '实验探究题训练', '[]', 'METHOD', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180916', '校园生物实践活动', '[]', 'SKILL', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180917', '生物竞赛辅导', '[]', 'SKILL', NULL, '["JC-28SQNIEJAF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)
COMMIT;


-- [REVIEW] MED180912 显微镜操作教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180913 生物图表教学 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180915 实验探究题训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180916 校园生物实践活动 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学素养语文教师（职位码: JC-NGEV74HEF）| 2026-11-29 | 编码区间 MED180918~MED180923 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新6+复用16) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED180918', '口语交际教学', '[]', 'METHOD', NULL, '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180919', '综合性学习组织', '[]', 'SKILL', NULL, '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('EXP180920', '有中学语文任教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中学语文学科任教经验"}', '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180921', '语文社团活动指导', '[]', 'SKILL', NULL, '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('MED180922', '经典诵读活动组织', '[]', 'METHOD', NULL, '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('MED180923', '书写规范指导', '[]', 'METHOD', NULL, '["JC-NGEV74HEF"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180918 口语交际教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180919 综合性学习组织 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180920 有中学语文任教经验 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180922 经典诵读活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180923 书写规范指导 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK180924', '数学思维训练教学', '[]', 'SKILL', NULL, '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180925', '解题步骤规范化教学', '[]', 'SKILL', NULL, '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('MED180926', '数学建模启蒙', '[]', 'METHOD', NULL, '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('EXP180927', '有中学数学任教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中学数学学科任教经验"}', '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180928', '数学文化活动组织', '[]', 'SKILL', NULL, '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180929', '单元整体教学设计', '[]', 'SKILL', NULL, '["JC-10U4A31DJO"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK180924 数学思维训练教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180925 解题步骤规范化教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180926 数学建模启蒙 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180927 有中学数学任教经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180928 数学文化活动组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180929 单元整体教学设计 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK180930', '口语情景教学', '[]', 'SKILL', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),


  ('SK180932', '英语戏剧表演活动', '[]', 'SKILL', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180933', '英语角组织', '[]', 'SKILL', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('EXP180934', '有中学英语任教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中学英语学科任教经验"}', '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('MED180935', '英文书写规范训练', '[]', 'METHOD', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180936', '阅读素养课程实施', '[]', 'SKILL', NULL, '["JC-147430YZ1A"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK180930 口语情景教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180931 英语写作教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180932 英语戏剧表演活动 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180933 英语角组织 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180934 有中学英语任教经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180935 英文书写规范训练 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180936 阅读素养课程实施 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 俄语教师（职位码: JC-1HMANZICN5）| 2026-11-29 | 编码区间 SK180937~SK180949 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK180937', '俄语语音教学', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('SK180938', '俄语语法教学', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),


  ('SK180940', '俄语口语会话教学', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),
  ('MED180941', '俄语听力训练', '[]', 'METHOD', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),


  ('SK180943', '俄语文化背景教学', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180944', '小语种高考备考辅导', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('MED180945', '俄语情景对话训练', '[]', 'METHOD', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('EXP180946', '有俄语教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明俄语教学或留学背景"}', '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('MED180947', '俄语歌曲影视辅助教学', '[]', 'METHOD', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180948', '中俄交流活动组织', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL),

  ('SK180949', '俄语等级考试辅导', '[]', 'SKILL', NULL, '["JC-1HMANZICN5"]', 'LLM_GEN', 'SK181054', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK180937 俄语语音教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180938 俄语语法教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180939 俄语词汇教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180940 俄语口语会话教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180941 俄语听力训练 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180942 俄语写作教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180943 俄语文化背景教学 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180945 俄语情景对话训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180946 有俄语教学经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180948 中俄交流活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180949 俄语等级考试辅导 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('TOL180950', '智慧课堂设备使用', '[]', 'TOOL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),


  ('SK180952', '平板教学互动设计', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('MED180953', '微课录制与使用', '[]', 'METHOD', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),


  ('SK180955', '课堂即时测评反馈', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('EXP180956', '有智慧课堂教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明智慧课堂或平板教学经验"}', '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),

  ('MED180957', '录播课回放点评', '[]', 'METHOD', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),

  ('SK180958', '数字资源库建设', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),

  ('SK180959', '家校数据沟通', '[]', 'SKILL', NULL, '["JC-14YJSSDRJS"]', 'LLM_GEN', 'SK180900', 3, 2, NULL)

COMMIT;

-- [REVIEW] TOL180950 智慧课堂设备使用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180951 学情大数据分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180952 平板教学互动设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180953 微课录制与使用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180954 自适应练习推送 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180955 课堂即时测评反馈 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180956 有智慧课堂教学经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180957 录播课回放点评 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180958 数字资源库建设 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180959 家校数据沟通 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学智慧学习物理教师（职位码: JC-1T707A0CBU）| 2026-11-29 | 编码区间 SK180960~SK180962 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新3+复用19) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK180961', '物理建模教学', '[]', 'SKILL', NULL, '["JC-1T707A0CBU"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),
  ('SK180962', '传感器实验整合教学', '[]', 'SKILL', NULL, '["JC-1T707A0CBU"]', 'LLM_GEN', 'SK180900', 3, 2, NULL)


-- [REVIEW] SK180960 虚拟实验演示教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180961 物理建模教学 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学智慧学习化学教师（职位码: JC-14GUE2PTDG）| 2026-11-29 | 编码区间 MED180963~SK180964 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新2+复用20) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK180964', '实验视频资源建设', '[]', 'SKILL', NULL, '["JC-14GUE2PTDG"]', 'LLM_GEN', 'SK180900', 3, 2, NULL)
COMMIT;

-- [REVIEW] MED180963 微观机理动画教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180964 实验视频资源建设 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学智慧学习语文教师（职位码: JC-2K4KJ23G3）| 2026-11-29 | 编码区间 SK180965~SK180967 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新3+复用19) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK180965', '平板阅读教学组织', '[]', 'SKILL', NULL, '["JC-2K4KJ23G3"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),

  ('SK180966', '数字化阅读指导', '[]', 'SKILL', NULL, '["JC-2K4KJ23G3"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),

  ('SK180967', '作文智能批改复核', '[]', 'SKILL', NULL, '["JC-2K4KJ23G3"]', 'LLM_GEN', 'SK180900', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK180965 平板阅读教学组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180966 数字化阅读指导 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180967 作文智能批改复核 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 中学智慧学习英语教师（职位码: JC-1QNW42XBUJ）| 2026-11-29 | 编码区间 TOL180968~SK180970 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新3+复用19) | 缺口: 见树内标注

START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK180969', '配音跟读活动组织', '[]', 'SKILL', NULL, '["JC-1QNW42XBUJ"]', 'LLM_GEN', 'SK180900', 3, 2, NULL),

  ('SK180970', '听说训练数据跟踪', '[]', 'SKILL', NULL, '["JC-1QNW42XBUJ"]', 'LLM_GEN', 'SK180900', 3, 2, NULL)

COMMIT;

-- [REVIEW] TOL180968 口语测评系统应用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180969 配音跟读活动组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180970 听说训练数据跟踪 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 专任教师（职位码: JC-9KKWZYXYN）| 2026-11-29 | 编码区间 SK180971~SK180980 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK180972', '班主任工作协助', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180973', '课后服务组织', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180974', '教学反思撰写', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('MED180975', '公开课准备', '[]', 'METHOD', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180976', '师徒结对学习', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180978', '教学常规材料整理', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180979', '学业质量分析', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180980', '继续教育学时完成', '[]', 'SKILL', NULL, '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)

COMMIT;
-- [REVIEW] SK180971 家访沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180973 课后服务组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180974 教学反思撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180975 公开课准备 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180976 师徒结对学习 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180977 有学科教学经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180978 教学常规材料整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180979 学业质量分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180980 继续教育学时完成 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 专任教师岗（职位码: JC-6FUH54BYL）| 2026-11-29 | 编码区间 MED180981~SK180991 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新11+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('MED180981', '实训指导', '[]', 'METHOD', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),


  ('SK180983', '技能竞赛训练指导', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180984', '课程思政融入教学', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180985', '教学资料归档', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180987', '试卷库建设', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180988', '教学能力比赛参与', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180989', '校企合作课程参与', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180990', '学业考核组织', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180991', '教学诊改材料撰写', '[]', 'SKILL', NULL, '["JC-6FUH54BYL"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180981 实训指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180982 顶岗实习指导 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180984 课程思政融入教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180985 教学资料归档 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180987 试卷库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180988 教学能力比赛参与 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180990 学业考核组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180991 教学诊改材料撰写 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED180992', '一对一答疑辅导', '[]', 'METHOD', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180993', '教学计划执行', '[]', 'SKILL', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180995', '教学质量目标达成', '[]', 'SKILL', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180996', '标准化教案执行', '[]', 'SKILL', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('MED180997', '课堂呈现训练', '[]', 'METHOD', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK180998', '学员满意度维护', '[]', 'SKILL', NULL, '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180992 一对一答疑辅导 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180993 教学计划执行 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180994 有专职教师经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180995 教学质量目标达成 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180996 标准化教案执行 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180997 课堂呈现训练 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180998 学员满意度维护 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK180999', '理实一体化教学', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),


  ('SK181001', '实训设备管理', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181002', '职业技能等级辅导', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),


  ('EXP181004', '有专业课教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明职业院校专业课教学经验"}', '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181005', '实训安全规程教育', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),


  ('SK181007', '1X证书考核辅导', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181008', '教学资源包制作', '[]', 'SKILL', NULL, '["JC-2G4XCN0LG7"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK180999 理实一体化教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181000 实训课程组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181001 实训设备管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181002 职业技能等级辅导 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181003 行业新技术引入教学 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181004 有专业课教学经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181005 实训安全规程教育 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181006 校企合作项目教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181007 1X证书考核辅导 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181008 教学资源包制作 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 人文素养教师（职位码: JC-KV6I5DC3N）| 2026-11-29 | 编码区间 SK181009~SK181023 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181009', '人文素养课程设计', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),


  ('SK181011', '礼仪修养教学', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181012', '美育活动组织', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),


  ('SK181014', '演讲与口才训练', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181015', '校园文化活动执行', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),


  ('SK181017', '研学活动带队', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('EXP181018', '有人文素养课程经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明人文素养或美育课程经验"}', '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181019', '德育主题活动组织', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181020', '传统文化节日课程', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181021', '学生作品策展', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181022', '生涯启蒙教育', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181023', '心理健康协同关注', '[]', 'SKILL', NULL, '["JC-KV6I5DC3N"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181009 人文素养课程设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181010 经典诵读教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181011 礼仪修养教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181012 美育活动组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181013 读书会组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181014 演讲与口才训练 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181015 校园文化活动执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181017 研学活动带队 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181018 有人文素养课程经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181020 传统文化节日课程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181021 学生作品策展 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181023 心理健康协同关注 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 储备教师（职位码: JC-1HN9MNAGPO）| 2026-11-29 | 编码区间 SK181024~SK181038 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK181024', '教育教学理论培训', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181025', '听课记录学习', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('MED181026', '试讲考核', '[]', 'METHOD', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181027', '班级课堂管理见习', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('MED181028', '作业批改见习', '[]', 'METHOD', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181029', '课程标准学习', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181030', '教师资格要求达标', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181031', '普通话水平达标', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181032', '三笔字训练', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('EXP181033', '有带薪培训期安排', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "岗位注明储备期培训与考核转正机制"}', '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181034', '课件制作基础', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181035', '班主任见习', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181036', '教学技能比武参与', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181037', '教育学心理学基础', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181038', '课堂纪律管理见习', '[]', 'SKILL', NULL, '["JC-1HN9MNAGPO"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181024 教育教学理论培训 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181025 听课记录学习 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181027 班级课堂管理见习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181028 作业批改见习 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181030 教师资格要求达标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181031 普通话水平达标 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP181033 有带薪培训期安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181034 课件制作基础 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181036 教学技能比武参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181037 教育学心理学基础 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-066 学校·学历教育 × 职位 学术教师（职位码: JC-23MNO28BBA）| 2026-11-29 | 编码区间 SK181039~SK181053 | 来源清单 [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK181040', '批判性思维教学', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('SK181041', '学术写作指导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),


  ('SK181043', '文献阅读指导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181044', '课题研究指导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181045', '竞赛辅导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181046', '升学指导配合', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181047', '英语学术阅读训练', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('EXP181048', '有学术课程教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学术型课程或国际课程教学经验"}', '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181049', '学术规范与诚信教育', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181050', '研究性学习项目指导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181051', '学术海报与展示辅导', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('MED181052', '跨学科探究教学', '[]', 'METHOD', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),

  ('SK181053', '学术讲座组织', '[]', 'SKILL', NULL, '["JC-23MNO28BBA"]', 'LLM_GEN', 'SK180901', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181039 学术课程授课 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181040 批判性思维教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181041 学术写作指导 | LLM_GEN 待人工补充来源

-- [REVIEW] MED181042 研讨课组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181043 文献阅读指导 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181044 课题研究指导 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181045 竞赛辅导 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181046 升学指导配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181047 英语学术阅读训练 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181048 有学术课程教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181049 学术规范与诚信教育 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181051 学术海报与展示辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181052 跨学科探究教学 | LLM_GEN 待人工补充来源



START TRANSACTION;
INSERT INTO kb_skill
VALUES
  ('EXP180977', '有学科教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学科教学或教学工作经历"}', '["JC-9KKWZYXYN"]', 'LLM_GEN', 'SK180901', 3, 2, NULL),
  ('EXP180994', '有专职教师经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明专职教师授课经历"}', '["JC-29MB656C1C"]', 'LLM_GEN', 'SK180901', 3, 2, NULL);
COMMIT;
