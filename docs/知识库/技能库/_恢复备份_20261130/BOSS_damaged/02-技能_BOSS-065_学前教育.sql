-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-065 学前教育 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-065 学前教育 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK180733~SK180736 | 来源清单 | 覆盖: 4个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180733', '学前教育行业技能域', '[]', 'SKILL', NULL, '["JC-1SQ2BTVSAR", "JC-1RHVVSVF7F", "JC-1AMAUPNS1D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK180734', '幼儿园保教技能域', '[]', 'SKILL', NULL, '["JC-1SQ2BTVSAR", "JC-GDNRT3I38", "JC-2IW5N8YWSB"]', 'LLM_GEN', 'SK180733', 2, 2, NULL),
  ('SK180735', '双语启蒙教学技能域', '[]', 'SKILL', NULL, '["JC-1RHVVSVF7F", "JC-16VSCVSDQK", "JC-1T9X1R1FGN"]', 'LLM_GEN', 'SK180733', 2, 2, NULL),
  ('SK180736', '素养启蒙课程技能域', '[]', 'SKILL', NULL, '["JC-1AMAUPNS1D", "JC-EM65417B0", "JC-1QC1L2X712"]', 'LLM_GEN', 'SK180733', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK180733 学前教育行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180734 幼儿园保教技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180735 双语启蒙教学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180736 素养启蒙课程技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 学前教师（职位码: JC-1SQ2BTVSAR）| 2026-11-29 | 编码区间 MED180737~MED180757 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 24条(新21+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180737', '五大领域活动设计', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180738', '一日生活流程组织', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180739', '幼儿情绪安抚', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180740', '幼儿常见病观察', '[]', 'SKILL', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180741', '环境创设布置', '[]', 'SKILL', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180742', '幼儿行为观察记录', '[]', 'SKILL', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180743', '家园共育沟通', '[]', 'SKILL', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180744', '亲子活动组织', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180745', '幼儿安全看护', '[]', 'SKILL', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180746', '儿歌律动教学', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180747', '绘本讲读', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180748', '手工制作教学', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180749', '幼儿户外活动组织', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180750', '点名与接送交接', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180751', '幼儿进餐管理', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180752', '午睡看护管理', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180753', '幼小衔接指导', '[]', 'SKILL', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('EXP180754', '有幼儿园带班经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明幼儿园主配班或保教经验"}', '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180755', '幼儿创意美术活动', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180756', '感觉统合游戏组织', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180757', '幼儿自理能力培养', '[]', 'METHOD', NULL, '["JC-1SQ2BTVSAR"]', 'LLM_GEN', 'SK180734', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180737 五大领域活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180738 一日生活流程组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180739 幼儿情绪安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180740 幼儿常见病观察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180741 环境创设布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180742 幼儿行为观察记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180743 家园共育沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180744 亲子活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180745 幼儿安全看护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180746 儿歌律动教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180747 绘本讲读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180748 手工制作教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180749 幼儿户外活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180750 点名与接送交接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180751 幼儿进餐管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180752 午睡看护管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180753 幼小衔接指导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180754 有幼儿园带班经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180755 幼儿创意美术活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180756 感觉统合游戏组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180757 幼儿自理能力培养 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 主班教师（职位码: JC-GDNRT3I38）| 2026-11-29 | 编码区间 SK180758~SK180768 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180758', '班级常规建立', '[]', 'SKILL', NULL, '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180759', '配班教师协调', '[]', 'METHOD', NULL, '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180760', '主题墙环境创设', '[]', 'SKILL', NULL, '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180761', '教学活动展示课', '[]', 'METHOD', NULL, '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180762', '幼儿发展评估', '[]', 'SKILL', NULL, '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180763', '保育员工作协调', '[]', 'METHOD', NULL, '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180764', '班级幼儿档案管理', '[]', 'SKILL', NULL, '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('EXP180765', '有主班带班经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明主班或班主任带班经验"}', '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180766', '节日主题活动策划', '[]', 'SKILL', NULL, '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180767', '幼儿冲突调解', '[]', 'METHOD', NULL, '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180768', '晨检与健康观察', '[]', 'SKILL', NULL, '["JC-GDNRT3I38"]', 'LLM_GEN', 'SK180734', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180758 班级常规建立 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180759 配班教师协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180760 主题墙环境创设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180761 教学活动展示课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180762 幼儿发展评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180763 保育员工作协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180764 班级幼儿档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180765 有主班带班经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180766 节日主题活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180767 幼儿冲突调解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180768 晨检与健康观察 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 配班教师（职位码: JC-2IW5N8YWSB）| 2026-11-29 | 编码区间 MED180769~MED180774 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 21条(新6+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180769', '协助主班带班', '[]', 'METHOD', NULL, '["JC-2IW5N8YWSB"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180770', '户外活动协助组织', '[]', 'METHOD', NULL, '["JC-2IW5N8YWSB"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180771', '教具准备与归位', '[]', 'METHOD', NULL, '["JC-2IW5N8YWSB"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('EXP180772', '有配班协作经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明配班或助教经验"}', '["JC-2IW5N8YWSB"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180773', '班级卫生消毒执行', '[]', 'SKILL', NULL, '["JC-2IW5N8YWSB"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180774', '游戏活动带领', '[]', 'METHOD', NULL, '["JC-2IW5N8YWSB"]', 'LLM_GEN', 'SK180734', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180769 协助主班带班 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180770 户外活动协助组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180771 教具准备与归位 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180772 有配班协作经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180773 班级卫生消毒执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180774 游戏活动带领 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 素质全能主班教师（职位码: JC-J38M6IWXP）| 2026-11-29 | 编码区间 SK180775~MED180784 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180775', '素质课程综合带班', '[]', 'SKILL', NULL, '["JC-J38M6IWXP"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180776', '益智课程教学', '[]', 'METHOD', NULL, '["JC-J38M6IWXP"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180777', '创意美术活动组织', '[]', 'METHOD', NULL, '["JC-J38M6IWXP"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180778', '学员课时管理', '[]', 'SKILL', NULL, '["JC-J38M6IWXP"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('EXP180779', '有素质类主班经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明素质类课程主班经验"}', '["JC-J38M6IWXP"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180780', '多课型切换教学', '[]', 'METHOD', NULL, '["JC-J38M6IWXP"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180781', '课间秩序管理', '[]', 'METHOD', NULL, '["JC-J38M6IWXP"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180782', '成长档案记录', '[]', 'SKILL', NULL, '["JC-J38M6IWXP"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180783', '家园联系册撰写', '[]', 'SKILL', NULL, '["JC-J38M6IWXP"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180784', '幼儿作品展示布置', '[]', 'METHOD', NULL, '["JC-J38M6IWXP"]', 'LLM_GEN', 'SK180734', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180775 素质课程综合带班 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180776 益智课程教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180777 创意美术活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180778 学员课时管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180779 有素质类主班经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180780 多课型切换教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180781 课间秩序管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180782 成长档案记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180783 家园联系册撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180784 幼儿作品展示布置 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 素质全能配班教师（职位码: JC-1TFFR960NS）| 2026-11-29 | 编码区间 MED180785~SK180790 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 20条(新6+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180785', '素质课程辅助教学', '[]', 'METHOD', NULL, '["JC-1TFFR960NS"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180786', '课间饮水如厕看护', '[]', 'METHOD', NULL, '["JC-1TFFR960NS"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180787', '学员物品保管', '[]', 'SKILL', NULL, '["JC-1TFFR960NS"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180788', '课程物料清点', '[]', 'SKILL', NULL, '["JC-1TFFR960NS"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('MED180789', '放学队伍整理护送', '[]', 'METHOD', NULL, '["JC-1TFFR960NS"]', 'LLM_GEN', 'SK180734', 3, 2, NULL),
  ('SK180790', '家长等候区服务', '[]', 'SKILL', NULL, '["JC-1TFFR960NS"]', 'LLM_GEN', 'SK180734', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180785 素质课程辅助教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180786 课间饮水如厕看护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180787 学员物品保管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180788 课程物料清点 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180789 放学队伍整理护送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180790 家长等候区服务 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 主班教师(英语)（职位码: JC-1RHVVSVF7F）| 2026-11-29 | 编码区间 SK180791~SK180802 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180791', '幼儿英语课堂组织', '[]', 'SKILL', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180792', '英文儿歌律动教学', '[]', 'METHOD', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180793', '单词卡片游戏教学', '[]', 'METHOD', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('SK180794', '课堂全英文指令', '[]', 'SKILL', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180795', 'TPR全身反应教学', '[]', 'METHOD', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180796', '学员阶段测评', '[]', 'METHOD', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180797', '公开课展示', '[]', 'METHOD', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('EXP180798', '有幼少英语主班经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明幼儿英语主班经验"}', '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180799', '英语绘本讲读', '[]', 'METHOD', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180800', '自然拼读启蒙', '[]', 'METHOD', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180801', '语音语调示范教学', '[]', 'METHOD', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('SK180802', '节日英语主题活动', '[]', 'SKILL', NULL, '["JC-1RHVVSVF7F"]', 'LLM_GEN', 'SK180735', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180791 幼儿英语课堂组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180792 英文儿歌律动教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180793 单词卡片游戏教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180794 课堂全英文指令 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180795 TPR全身反应教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180796 学员阶段测评 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180797 公开课展示 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180798 有幼少英语主班经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180799 英语绘本讲读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180800 自然拼读启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180801 语音语调示范教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180802 节日英语主题活动 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 配班教师(英语)（职位码: JC-16VSCVSDQK）| 2026-11-29 | 编码区间 MED180803~TOL180810 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180803', '英语游戏协助组织', '[]', 'METHOD', NULL, '["JC-16VSCVSDQK"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180804', '幼儿发音纠正辅导', '[]', 'METHOD', NULL, '["JC-16VSCVSDQK"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180805', '教具卡片准备', '[]', 'METHOD', NULL, '["JC-16VSCVSDQK"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180806', '单词复习带读', '[]', 'METHOD', NULL, '["JC-16VSCVSDQK"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180807', '课后作业打卡跟进', '[]', 'METHOD', NULL, '["JC-16VSCVSDQK"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('SK180808', '环境双语标识布置', '[]', 'SKILL', NULL, '["JC-16VSCVSDQK"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180809', '英语角游戏协助', '[]', 'METHOD', NULL, '["JC-16VSCVSDQK"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('TOL180810', '课堂音频设备操作', '[]', 'TOOL', NULL, '["JC-16VSCVSDQK"]', 'LLM_GEN', 'SK180735', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180803 英语游戏协助组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180804 幼儿发音纠正辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180805 教具卡片准备 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180806 单词复习带读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180807 课后作业打卡跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180808 环境双语标识布置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180809 英语角游戏协助 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL180810 课堂音频设备操作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 幼儿英语教师（职位码: JC-1T9X1R1FGN）| 2026-11-29 | 编码区间 MED180811~MED180818 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180811', '幼儿注意力管理', '[]', 'METHOD', NULL, '["JC-1T9X1R1FGN"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('SK180812', '课堂奖励机制运用', '[]', 'SKILL', NULL, '["JC-1T9X1R1FGN"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180813', '课后打卡任务布置', '[]', 'METHOD', NULL, '["JC-1T9X1R1FGN"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('EXP180814', '有幼儿英语教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明幼儿英语授课经验"}', '["JC-1T9X1R1FGN"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180815', '情景对话表演教学', '[]', 'METHOD', NULL, '["JC-1T9X1R1FGN"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('SK180816', '教具自制能力', '[]', 'SKILL', NULL, '["JC-1T9X1R1FGN"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('TOL180817', '多媒体课件使用', '[]', 'TOOL', NULL, '["JC-1T9X1R1FGN"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180818', '幼儿注意力管理游戏化', '[]', 'METHOD', NULL, '["JC-1T9X1R1FGN"]', 'LLM_GEN', 'SK180735', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180811 幼儿注意力管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180812 课堂奖励机制运用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180813 课后打卡任务布置 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180814 有幼儿英语教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180815 情景对话表演教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180816 教具自制能力 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL180817 多媒体课件使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180818 幼儿注意力管理游戏化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 双语项目低幼教师（职位码: JC-2DJ82CBA9J）| 2026-11-29 | 编码区间 SK180819~SK180822 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 21条(新4+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180819', '中英双语授课', '[]', 'SKILL', NULL, '["JC-2DJ82CBA9J"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('EXP180820', '有低幼双语带班经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明低幼双语带班经验"}', '["JC-2DJ82CBA9J"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180821', '中英文儿歌教学', '[]', 'METHOD', NULL, '["JC-2DJ82CBA9J"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('SK180822', '双语环境创设', '[]', 'SKILL', NULL, '["JC-2DJ82CBA9J"]', 'LLM_GEN', 'SK180735', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180819 中英双语授课 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180820 有低幼双语带班经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180821 中英文儿歌教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180822 双语环境创设 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 双语教师(低幼)（职位码: JC-FFY89C1GL）| 2026-11-29 | 编码区间 EXP180823~EXP180823 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 20条(新1+复用19) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP180823', '有低幼英语教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明低幼段英语教学经验"}', '["JC-FFY89C1GL"]', 'LLM_GEN', 'SK180735', 3, 2, NULL)
COMMIT;
-- [REVIEW] EXP180823 有低幼英语教学经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 儿童双语绘本教师（职位码: JC-29AFBM9ED0）| 2026-11-29 | 编码区间 SK180824~MED180835 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180824', '绘本拓展活动设计', '[]', 'SKILL', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180825', '角色扮演教学', '[]', 'METHOD', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('SK180826', '亲子共读指导', '[]', 'SKILL', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180827', '提问引导技巧', '[]', 'METHOD', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180828', '绘本手工延伸', '[]', 'METHOD', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180829', '朗读流利度训练', '[]', 'METHOD', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('EXP180830', '有绘本教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明绘本教学或阅读课经验"}', '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('SK180831', '分级读物选书能力', '[]', 'SKILL', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180832', '故事复述训练', '[]', 'METHOD', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180833', '阅读兴趣激发', '[]', 'METHOD', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('SK180834', '绘本馆借阅管理', '[]', 'SKILL', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180835', '亲子阅读活动组织', '[]', 'METHOD', NULL, '["JC-29AFBM9ED0"]', 'LLM_GEN', 'SK180735', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180824 绘本拓展活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180825 角色扮演教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180826 亲子共读指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180827 提问引导技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180828 绘本手工延伸 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180829 朗读流利度训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180830 有绘本教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180831 分级读物选书能力 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180832 故事复述训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180833 阅读兴趣激发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180834 绘本馆借阅管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180835 亲子阅读活动组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 英语绘本教师（职位码: JC-2Q81Z091GE）| 2026-11-29 | 编码区间 SK180836~MED180840 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 20条(新5+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180836', '阅读打卡管理', '[]', 'SKILL', NULL, '["JC-2Q81Z091GE"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180837', '绘本剧编排', '[]', 'METHOD', NULL, '["JC-2Q81Z091GE"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180838', '阅读理解提问设计', '[]', 'METHOD', NULL, '["JC-2Q81Z091GE"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180839', '自然拼读绘本结合教学', '[]', 'METHOD', NULL, '["JC-2Q81Z091GE"]', 'LLM_GEN', 'SK180735', 3, 2, NULL),
  ('MED180840', '朗读打卡点评', '[]', 'METHOD', NULL, '["JC-2Q81Z091GE"]', 'LLM_GEN', 'SK180735', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180836 阅读打卡管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180837 绘本剧编排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180838 阅读理解提问设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180839 自然拼读绘本结合教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180840 朗读打卡点评 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 博文教师(低幼)（职位码: JC-1AMAUPNS1D）| 2026-11-29 | 编码区间 SK180841~MED180852 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180841', '大语文启蒙教学', '[]', 'SKILL', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180842', '古诗诵读教学', '[]', 'METHOD', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180843', '识字卡片教学', '[]', 'METHOD', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180844', '看图说话训练', '[]', 'METHOD', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180845', '成语故事讲解', '[]', 'METHOD', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('SK180846', '课堂常规口令运用', '[]', 'SKILL', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('EXP180847', '有低幼语文素养教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明低幼大语文或博文类教学经验"}', '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180848', '书写姿势纠正', '[]', 'METHOD', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180849', '拼音启蒙教学', '[]', 'METHOD', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180850', '表达复述训练', '[]', 'METHOD', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180851', '描红练习批改', '[]', 'METHOD', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180852', '国学启蒙小故事教学', '[]', 'METHOD', NULL, '["JC-1AMAUPNS1D"]', 'LLM_GEN', 'SK180736', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180841 大语文启蒙教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180842 古诗诵读教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180843 识字卡片教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180844 看图说话训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180845 成语故事讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180846 课堂常规口令运用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180847 有低幼语文素养教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180848 书写姿势纠正 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180849 拼音启蒙教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180850 表达复述训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180851 描红练习批改 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180852 国学启蒙小故事教学 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 益智教师(低幼)（职位码: JC-EM65417B0）| 2026-11-29 | 编码区间 MED180853~SK180865 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180853', '思维游戏教学', '[]', 'METHOD', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180854', '积木搭建教学', '[]', 'METHOD', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('SK180855', '数感启蒙教学', '[]', 'SKILL', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180856', '逻辑狗益智训练', '[]', 'METHOD', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180857', '七巧板拼图教学', '[]', 'METHOD', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180858', '记忆游戏组织', '[]', 'METHOD', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('EXP180859', '有低幼益智教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明低幼益智或思维课教学经验"}', '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180860', '感统游戏组织', '[]', 'METHOD', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180861', '动手操作指导', '[]', 'METHOD', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180862', '观察力训练游戏', '[]', 'METHOD', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180863', '迷宫与拼图进阶指导', '[]', 'METHOD', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('SK180864', '课堂小奖品管理', '[]', 'SKILL', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('SK180865', '教具管理维护', '[]', 'SKILL', NULL, '["JC-EM65417B0"]', 'LLM_GEN', 'SK180736', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180853 思维游戏教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180854 积木搭建教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180855 数感启蒙教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180856 逻辑狗益智训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180857 七巧板拼图教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180858 记忆游戏组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180859 有低幼益智教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180860 感统游戏组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180861 动手操作指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180862 观察力训练游戏 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180863 迷宫与拼图进阶指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180864 课堂小奖品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180865 教具管理维护 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 儿童启智素养教师（职位码: JC-1QC1L2X712）| 2026-11-29 | 编码区间 SK180866~MED180874 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 20条(新9+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180866', '启蒙认知教学', '[]', 'SKILL', NULL, '["JC-1QC1L2X712"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('SK180867', '生活常识课程', '[]', 'SKILL', NULL, '["JC-1QC1L2X712"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180868', '礼貌礼仪养成教学', '[]', 'METHOD', NULL, '["JC-1QC1L2X712"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('SK180869', '安全自护教育', '[]', 'SKILL', NULL, '["JC-1QC1L2X712"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180870', '科学小实验演示', '[]', 'METHOD', NULL, '["JC-1QC1L2X712"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180871', '自然观察活动组织', '[]', 'METHOD', NULL, '["JC-1QC1L2X712"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('EXP180872', '有启蒙素养教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明启蒙或素养课程经验"}', '["JC-1QC1L2X712"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180873', '种植角照料活动', '[]', 'METHOD', NULL, '["JC-1QC1L2X712"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180874', '生活场景认知教学', '[]', 'METHOD', NULL, '["JC-1QC1L2X712"]', 'LLM_GEN', 'SK180736', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180866 启蒙认知教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180867 生活常识课程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180868 礼貌礼仪养成教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180869 安全自护教育 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180870 科学小实验演示 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180871 自然观察活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180872 有启蒙素养教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180873 种植角照料活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180874 生活场景认知教学 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 儿童益智思维教师（职位码: JC-16L5V3X7BT）| 2026-11-29 | 编码区间 SK180875~SK180883 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 20条(新9+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180875', '思维导图启蒙教学', '[]', 'SKILL', NULL, '["JC-16L5V3X7BT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180876', '逻辑推理游戏教学', '[]', 'METHOD', NULL, '["JC-16L5V3X7BT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180877', '空间想象训练', '[]', 'METHOD', NULL, '["JC-16L5V3X7BT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180878', '记忆方法启蒙', '[]', 'METHOD', NULL, '["JC-16L5V3X7BT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('EXP180879', '有益智思维教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明思维或益智课程教学经验"}', '["JC-16L5V3X7BT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180880', '学具教具运用', '[]', 'METHOD', NULL, '["JC-16L5V3X7BT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180881', '课堂竞赛机制设计', '[]', 'METHOD', NULL, '["JC-16L5V3X7BT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180882', '思维展示课设计', '[]', 'METHOD', NULL, '["JC-16L5V3X7BT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('SK180883', '家长学习建议反馈', '[]', 'SKILL', NULL, '["JC-16L5V3X7BT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180875 思维导图启蒙教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180876 逻辑推理游戏教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180877 空间想象训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180878 记忆方法启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180879 有益智思维教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180880 学具教具运用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180881 课堂竞赛机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180882 思维展示课设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180883 家长学习建议反馈 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 儿童故事会教师（职位码: JC-3JKYTF9UT）| 2026-11-29 | 编码区间 SK180884~MED180893 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180884', '故事讲演技巧', '[]', 'SKILL', NULL, '["JC-3JKYTF9UT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180885', '手偶剧表演', '[]', 'METHOD', NULL, '["JC-3JKYTF9UT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('SK180886', '舞台表现力训练', '[]', 'SKILL', NULL, '["JC-3JKYTF9UT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180887', '声音表情运用', '[]', 'METHOD', NULL, '["JC-3JKYTF9UT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('SK180888', '故事会活动策划', '[]', 'SKILL', NULL, '["JC-3JKYTF9UT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('EXP180889', '有故事会或表演课经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明故事会或语言表演课经验"}', '["JC-3JKYTF9UT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180890', '道具制作使用', '[]', 'METHOD', NULL, '["JC-3JKYTF9UT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180891', '幼儿上台辅导', '[]', 'METHOD', NULL, '["JC-3JKYTF9UT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180892', '故事续编引导', '[]', 'METHOD', NULL, '["JC-3JKYTF9UT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180893', '汇演节目排练组织', '[]', 'METHOD', NULL, '["JC-3JKYTF9UT"]', 'LLM_GEN', 'SK180736', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180884 故事讲演技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180885 手偶剧表演 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180886 舞台表现力训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180887 声音表情运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180888 故事会活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180889 有故事会或表演课经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180890 道具制作使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180891 幼儿上台辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180892 故事续编引导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180893 汇演节目排练组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-065 学前教育 × 职位 儿童素养脑力与思维教师（职位码: JC-Z3CFRMF6W）| 2026-11-29 | 编码区间 SK180894~MED180898 | 来源清单 [994000004] 3-6岁儿童学习与发展指南 | 教育部 | http://www.moe.gov.cn/srcsite/A06/s3327/201210/t20121009_143254.html [994000008] 托育机构保育指导大纲(试行) | 国家卫生健康委 | http://www.nhc.gov.cn/ | 覆盖: 20条(新5+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180894', '专注力训练课程', '[]', 'SKILL', NULL, '["JC-Z3CFRMF6W"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180895', '速算启蒙教学', '[]', 'METHOD', NULL, '["JC-Z3CFRMF6W"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('EXP180896', '有脑力思维课程经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明脑力或思维类课程经验"}', '["JC-Z3CFRMF6W"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('SK180897', '专注力测评解读', '[]', 'SKILL', NULL, '["JC-Z3CFRMF6W"]', 'LLM_GEN', 'SK180736', 3, 2, NULL),
  ('MED180898', '脑力竞赛活动组织', '[]', 'METHOD', NULL, '["JC-Z3CFRMF6W"]', 'LLM_GEN', 'SK180736', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180894 专注力训练课程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180895 速算启蒙教学 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180896 有脑力思维课程经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180897 专注力测评解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180898 脑力竞赛活动组织 | LLM_GEN 待人工补充来源
