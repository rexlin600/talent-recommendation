-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-063 培训·辅导机构 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK180263~SK180267 | 来源清单 | 覆盖: 5个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180263', '培训辅导机构行业技能域', '[]', 'SKILL', NULL, '["JC-2MFJBO9KQH", "JC-FU9K323RR", "JC-2RHQ5V6R8S"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK180264', '一对一教学技能域', '[]', 'SKILL', NULL, '["JC-2MFJBO9KQH", "JC-1RZJBWQUC7", "JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180263', 2, 2, NULL),
  ('SK180265', '全日制与托管教学技能域', '[]', 'SKILL', NULL, '["JC-FU9K323RR", "JC-BF54J302V", "JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180263', 2, 2, NULL),
  ('SK180266', '学习机与个性化主讲技能域', '[]', 'SKILL', NULL, '["JC-2RHQ5V6R8S", "JC-13EF3WQRZ7", "JC-FV125L02A"]', 'LLM_GEN', 'SK180263', 2, 2, NULL),
  ('SK180267', '学科教研技能域', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180263', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK180263 培训辅导机构行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180264 一对一教学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180265 全日制与托管教学技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180266 学习机与个性化主讲技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180267 学科教研技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中数学教师（职位码: JC-2MFJBO9KQH）| 2026-11-29 | 编码区间 MED180268~MED180274 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新7+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180268', '数列专题教学', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180269', '立体几何专题教学', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180270', '概率统计专题教学', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180271', '数学解题步骤规范化', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('EXP180272', '有一对一数学教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一数学授课经验"}', '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180273', '数学思想方法渗透', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180274', '选填空限时训练', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180268 数列专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180269 立体几何专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180270 概率统计专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180271 数学解题步骤规范化 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180272 有一对一数学教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180273 数学思想方法渗透 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180274 选填空限时训练 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中语文教师（职位码: JC-1RZJBWQUC7）| 2026-11-29 | 编码区间 MED180275~MED180285 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新11+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180275', '文言文教学', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180276', '古诗词鉴赏教学', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180277', '现代文阅读解题教学', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180278', '作文批改升格指导', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180279', '议论文写作训练', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180280', '记叙文写作训练', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180281', '名句默写强化', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180282', '语文基础字词积累', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('EXP180283', '有一对一语文教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一语文授课经验"}', '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('SK180284', '作文素材库建设', '[]', 'SKILL', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180285', '整本书阅读指导', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180275 文言文教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180276 古诗词鉴赏教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180277 现代文阅读解题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180278 作文批改升格指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180279 议论文写作训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180280 记叙文写作训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180281 名句默写强化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180282 语文基础字词积累 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180283 有一对一语文教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180284 作文素材库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180285 整本书阅读指导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中英语教师（职位码: JC-1EHGU5CYL6）| 2026-11-29 | 编码区间 MED180286~MED180295 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新10+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180286', '词汇速记教学', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180287', '完形填空解题教学', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180288', '阅读理解定位技巧', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180289', '英语写作模板训练', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180290', '听力精听训练', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180291', '七选五解题教学', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180292', '语法填空专项教学', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('EXP180293', '有一对一英语教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一英语授课经验"}', '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180294', '英语口语陪练', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180295', '高频词块积累法', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180286 词汇速记教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180287 完形填空解题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180288 阅读理解定位技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180289 英语写作模板训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180290 听力精听训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180291 七选五解题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180292 语法填空专项教学 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180293 有一对一英语教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180294 英语口语陪练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180295 高频词块积累法 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中物理教师（职位码: JC-1ROP0OWD1T）| 2026-11-29 | 编码区间 MED180296~MED180305 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新10+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180296', '受力分析教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180297', '电磁学专题教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180298', '物理模型建构教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180299', '运动学图像教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180300', '能量守恒专题教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180301', '动量动量矩专题教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180302', '物理过程分析训练', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('EXP180303', '有一对一物理教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一物理授课经验"}', '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180304', '物理常数与单位规范', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180305', '理想化模型类比教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180296 受力分析教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180297 电磁学专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180298 物理模型建构教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180299 运动学图像教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180300 能量守恒专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180301 动量动量矩专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180302 物理过程分析训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180303 有一对一物理教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180304 物理常数与单位规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180305 理想化模型类比教学 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中化学教师（职位码: JC-2CUGP63FFN）| 2026-11-29 | 编码区间 MED180306~MED180314 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新9+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180306', '有机化学专题教学', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180307', '化学计算解题教学', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180308', '元素周期律教学', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180309', '电化学专题教学', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180310', '化学平衡专题教学', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180311', '实验装置图分析教学', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('EXP180312', '有一对一化学教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一化学授课经验"}', '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180313', '工业流程题突破', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180314', '化学用语规范训练', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180306 有机化学专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180307 化学计算解题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180308 元素周期律教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180309 电化学专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180310 化学平衡专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180311 实验装置图分析教学 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180312 有一对一化学教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180313 工业流程题突破 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180314 化学用语规范训练 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中生物教师（职位码: JC-1Y4W8IUTLS）| 2026-11-29 | 编码区间 MED180315~SK180323 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新9+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180315', '遗传专题教学', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180316', '细胞代谢专题教学', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180317', '稳态与调节专题教学', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180318', '生态专题教学', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180319', '生物图表信息转化训练', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180320', '实验设计题训练', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('EXP180321', '有一对一生物教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一生物授课经验"}', '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180322', '生物术语规范表达训练', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('SK180323', '必修选修教材衔接', '[]', 'SKILL', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180315 遗传专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180316 细胞代谢专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180317 稳态与调节专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180318 生态专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180319 生物图表信息转化训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180320 实验设计题训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180321 有一对一生物教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180322 生物术语规范表达训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180323 必修选修教材衔接 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中历史教师（职位码: JC-2PVO65XNRY）| 2026-11-29 | 编码区间 MED180324~MED180334 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新11+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180324', '史料分析教学', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180325', '历史时间轴梳理法', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180326', '材料题答题训练', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180327', '历史概念辨析教学', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180328', '中外历史对比教学', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180329', '历史地图判读教学', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180330', '史学观点题训练', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('SK180331', '通史与专题史整合', '[]', 'SKILL', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('EXP180332', '有一对一历史教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一历史授课经验"}', '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180333', '历史小论文写作指导', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180334', '时政与历史联系讲解', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180324 史料分析教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180325 历史时间轴梳理法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180326 材料题答题训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180327 历史概念辨析教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180328 中外历史对比教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180329 历史地图判读教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180330 史学观点题训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180331 通史与专题史整合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180332 有一对一历史教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180333 历史小论文写作指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180334 时政与历史联系讲解 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中政治教师（职位码: JC-2ITT2VGCS4）| 2026-11-29 | 编码区间 MED180335~MED180345 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新11+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180335', '时政热点结合教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180336', '主观题答题模板训练', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180337', '政治概念辨析教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180338', '哲学原理案例化教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180339', '经济生活计算题教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180340', '法律专题教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180341', '逻辑与思维专题教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('SK180342', '时政素材积累方法', '[]', 'SKILL', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('EXP180343', '有一对一政治教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一政治授课经验"}', '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180344', '大题分点规范训练', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180345', '政策文件解读教学法', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180335 时政热点结合教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180336 主观题答题模板训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180337 政治概念辨析教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180338 哲学原理案例化教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180339 经济生活计算题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180340 法律专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180341 逻辑与思维专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180342 时政素材积累方法 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180343 有一对一政治教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180344 大题分点规范训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180345 政策文件解读教学法 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中地理·教师（职位码: JC-27K1V3MI23）| 2026-11-29 | 编码区间 MED180346~MED180356 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新11+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180346', '地图判读教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180347', '等值线专题教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('SK180348', '区域地理分析方法', '[]', 'SKILL', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180349', '大气环流专题教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180350', '水文与地貌专题教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180351', '人文地理区位分析教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180352', '地理综合题答题训练', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180353', '地理图表填绘训练', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('EXP180354', '有一对一地理教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一地理授课经验"}', '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180355', '地球运动计算专题', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180356', '区域可持续发展案例教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180346 地图判读教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180347 等值线专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180348 区域地理分析方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180349 大气环流专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180350 水文与地貌专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180351 人文地理区位分析教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180352 地理综合题答题训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180353 地理图表填绘训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180354 有一对一地理教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180355 地球运动计算专题 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180356 区域可持续发展案例教学 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中考全日制数学教师（职位码: JC-FU9K323RR）| 2026-11-29 | 编码区间 SK180357~MED180368 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新12+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180357', '中考考纲研究', '[]', 'SKILL', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180358', '中考真题讲解', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('SK180359', '全日制课程规划', '[]', 'SKILL', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180360', '基础题全员过关训练', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180361', '中档题专题突破', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180362', '压轴题分层教学', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180363', '周测月考组织', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180364', '试卷讲评课', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('SK180365', '班级学风建设', '[]', 'SKILL', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('EXP180366', '有全日制带班经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明全日制班带班经验"}', '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180367', '答题卡规范填涂指导', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180368', '中考压轴题模型归纳', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180357 中考考纲研究 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180358 中考真题讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180359 全日制课程规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180360 基础题全员过关训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180361 中档题专题突破 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180362 压轴题分层教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180363 周测月考组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180364 试卷讲评课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180365 班级学风建设 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180366 有全日制带班经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180367 答题卡规范填涂指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180368 中考压轴题模型归纳 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中考全日制语文教师（职位码: JC-BF54J302V）| 2026-11-29 | 编码区间 MED180369~MED180374 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新6+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180369', '文言文对比阅读教学', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180370', '记叙文议论文应试写作', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180371', '名著导读串讲', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180372', '默写过关检测', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180373', '阅读题踩点作答训练', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180374', '作文升格面批', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180369 文言文对比阅读教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180370 记叙文议论文应试写作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180371 名著导读串讲 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180372 默写过关检测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180373 阅读题踩点作答训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180374 作文升格面批 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中考全日制英语教师（职位码: JC-29Q5PTFDHV）| 2026-11-29 | 编码区间 MED180375~MED180380 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新6+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180375', '中考词汇过关训练', '[]', 'METHOD', NULL, '["JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180376', '完形阅读限时训练', '[]', 'METHOD', NULL, '["JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180377', '书面表达批改升格', '[]', 'METHOD', NULL, '["JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180378', '听力每日训练组织', '[]', 'METHOD', NULL, '["JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180379', '情景交际题型归纳', '[]', 'METHOD', NULL, '["JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180380', '语法填空强化', '[]', 'METHOD', NULL, '["JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180375 中考词汇过关训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180376 完形阅读限时训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180377 书面表达批改升格 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180378 听力每日训练组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180379 情景交际题型归纳 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180380 语法填空强化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 初中数学托管教师（职位码: JC-125K6BQ8IV）| 2026-11-29 | 编码区间 MED180381~SK180389 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180381', '数学基础巩固教学', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180382', '几何证明题训练', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180383', '托管班纪律管理', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('SK180384', '学员考勤跟进', '[]', 'SKILL', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180385', '阶段测试组织', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('EXP180386', '有初中托管辅导经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明托管或课后辅导经验"}', '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('SK180387', '作业完成质量追踪', '[]', 'SKILL', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180388', '预习任务布置', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('SK180389', '考点清单梳理', '[]', 'SKILL', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180381 数学基础巩固教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180382 几何证明题训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180383 托管班纪律管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180384 学员考勤跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180385 阶段测试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180386 有初中托管辅导经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180387 作业完成质量追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180388 预习任务布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180389 考点清单梳理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 初中英语托管教师（职位码: JC-1DEA35E97B）| 2026-11-29 | 编码区间 MED180390~MED180392 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新3+复用19) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180390', '课文背诵检查', '[]', 'METHOD', NULL, '["JC-1DEA35E97B"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180391', '音标正音训练', '[]', 'METHOD', NULL, '["JC-1DEA35E97B"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180392', '话题作文背诵指导', '[]', 'METHOD', NULL, '["JC-1DEA35E97B"]', 'LLM_GEN', 'SK180265', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180390 课文背诵检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180391 音标正音训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180392 话题作文背诵指导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一托管英语教师（职位码: JC-1XJF2LMZWF）| 2026-11-29 | 编码区间 EXP180393~SK180395 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新3+复用19) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP180393', '有一对一托管经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一托管或助教经验"}', '["JC-1XJF2LMZWF"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180394', '英语绘本辅助教学', '[]', 'METHOD', NULL, '["JC-1XJF2LMZWF"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('SK180395', '听说读写均衡规划', '[]', 'SKILL', NULL, '["JC-1XJF2LMZWF"]', 'LLM_GEN', 'SK180265', 3, 2, NULL)
COMMIT;
-- [REVIEW] EXP180393 有一对一托管经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180394 英语绘本辅助教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180395 听说读写均衡规划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中学学习机教师（职位码: JC-2RHQ5V6R8S）| 2026-11-29 | 编码区间 SK180396~SK180407 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180396', '学习机课程内容匹配', '[]', 'SKILL', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180397', '录播课程答疑', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('SK180398', '学习机数据诊断', '[]', 'SKILL', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180399', '薄弱点精准补教', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180400', '练习题推送规划', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('SK180401', '学习报告解读', '[]', 'SKILL', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180402', '在线答疑值守', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180403', '督学打卡管理', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('EXP180404', '有学习机辅导经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学习机或平板教学经验"}', '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180405', '硬件功能教学演示', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('SK180406', '护眼用眼时长管理', '[]', 'SKILL', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('SK180407', '多终端学习衔接', '[]', 'SKILL', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180396 学习机课程内容匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180397 录播课程答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180398 学习机数据诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180399 薄弱点精准补教 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180400 练习题推送规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180401 学习报告解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180402 在线答疑值守 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180403 督学打卡管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180404 有学习机辅导经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180405 硬件功能教学演示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180406 护眼用眼时长管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180407 多终端学习衔接 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中学数学学习机线下主讲教师（职位码: JC-13EF3WQRZ7）| 2026-11-29 | 编码区间 SK180408~MED180416 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180408', '线下主讲课堂组织', '[]', 'SKILL', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180409', '课堂互动提问设计', '[]', 'METHOD', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('SK180410', '辅导老师协同带班', '[]', 'SKILL', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180411', '课后答疑安排', '[]', 'METHOD', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180412', '家长公开课展示', '[]', 'METHOD', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('EXP180413', '有大班主讲经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明大班主讲或线下授课经验"}', '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180414', '课堂演示与板书设计', '[]', 'METHOD', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('SK180415', '续班公开课转化', '[]', 'SKILL', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180416', '随堂测与反馈闭环', '[]', 'METHOD', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180408 线下主讲课堂组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180409 课堂互动提问设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180410 辅导老师协同带班 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180411 课后答疑安排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180412 家长公开课展示 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180413 有大班主讲经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180414 课堂演示与板书设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180415 续班公开课转化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180416 随堂测与反馈闭环 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中学英语个性化教师（职位码: JC-FV125L02A）| 2026-11-29 | 编码区间 MED180417~MED180422 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新6+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180417', '书面表达批改', '[]', 'METHOD', NULL, '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180418', '小班课组织', '[]', 'METHOD', NULL, '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('EXP180419', '有个性化教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明个性化或小组课教学经验"}', '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180420', '英语错题归类讲评', '[]', 'METHOD', NULL, '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('SK180421', '中考高考考点对比', '[]', 'SKILL', NULL, '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180422', '口语面谈式检测', '[]', 'METHOD', NULL, '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180417 书面表达批改 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180418 小班课组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180419 有个性化教学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180420 英语错题归类讲评 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180421 中考高考考点对比 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180422 口语面谈式检测 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中学语文个性化教师（职位码: JC-12JKRBPXLH）| 2026-11-29 | 编码区间 SK180423~MED180426 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新4+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180423', '阅读书目规划', '[]', 'SKILL', NULL, '["JC-12JKRBPXLH"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180424', '作文素材活用训练', '[]', 'METHOD', NULL, '["JC-12JKRBPXLH"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180425', '答题规范卷面指导', '[]', 'METHOD', NULL, '["JC-12JKRBPXLH"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180426', '非连续性文本教学', '[]', 'METHOD', NULL, '["JC-12JKRBPXLH"]', 'LLM_GEN', 'SK180266', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180423 阅读书目规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180424 作文素材活用训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180425 答题规范卷面指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180426 非连续性文本教学 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中学物理个性化教师（职位码: JC-18D1BTHBFU）| 2026-11-29 | 编码区间 MED180427~MED180430 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新4+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180427', '实验器材演示准备', '[]', 'METHOD', NULL, '["JC-18D1BTHBFU"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180428', '物理易混概念对比', '[]', 'METHOD', NULL, '["JC-18D1BTHBFU"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('SK180429', '中考高考实验题归纳', '[]', 'SKILL', NULL, '["JC-18D1BTHBFU"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180430', '图像法解题教学', '[]', 'METHOD', NULL, '["JC-18D1BTHBFU"]', 'LLM_GEN', 'SK180266', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180427 实验器材演示准备 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180428 物理易混概念对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180429 中考高考实验题归纳 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180430 图像法解题教学 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 高中教研教师（职位码: JC-2O077HUFU9）| 2026-11-29 | 编码区间 SK180431~SK180438 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180431', '命题双向细目表', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),
  ('SK180432', '校本课程开发', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),
  ('SK180433', '新高考选科走班研究', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),
  ('SK180434', '等级赋分规则研究', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),
  ('EXP180435', '有高中教研经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明高中教研或命题经验"}', '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),
  ('MED180436', '公开示范课讲授', '[]', 'METHOD', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),
  ('MED180437', '青年教师指导', '[]', 'METHOD', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),
  ('SK180438', '教研数据分析', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180431 命题双向细目表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180432 校本课程开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180433 新高考选科走班研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180434 等级赋分规则研究 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180435 有高中教研经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180436 公开示范课讲授 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180437 青年教师指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180438 教研数据分析 | LLM_GEN 待人工补充来源
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-063 培训·辅导机构 技能树 | 2026-11-29 | N8 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK180001~SK210000

-- =============================================================

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK180263~SK180267 | 来源清单 | 覆盖: 5个(根+域) | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK180264', '一对一教学技能域', '[]', 'SKILL', NULL, '["JC-2MFJBO9KQH", "JC-1RZJBWQUC7", "JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180263', 2, 2, NULL),
  ('SK180265', '全日制与托管教学技能域', '[]', 'SKILL', NULL, '["JC-FU9K323RR", "JC-BF54J302V", "JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180263', 2, 2, NULL),


  ('SK180267', '学科教研技能域', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180263', 2, 2, NULL)
COMMIT;


-- [REVIEW] SK180264 一对一教学技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180265 全日制与托管教学技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180266 学习机与个性化主讲技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180267 学科教研技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中数学教师（职位码: JC-2MFJBO9KQH）| 2026-11-29 | 编码区间 MED180268~MED180274 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新7+复用17) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED180268', '数列专题教学', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180269', '立体几何专题教学', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180270', '概率统计专题教学', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180271', '数学解题步骤规范化', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180273', '数学思想方法渗透', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180274', '选填空限时训练', '[]', 'METHOD', NULL, '["JC-2MFJBO9KQH"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)


-- [REVIEW] MED180268 数列专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180269 立体几何专题教学 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180271 数学解题步骤规范化 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180272 有一对一数学教学经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180273 数学思想方法渗透 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180274 选填空限时训练 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中语文教师（职位码: JC-1RZJBWQUC7）| 2026-11-29 | 编码区间 MED180275~MED180285 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新11+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED180275', '文言文教学', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180276', '古诗词鉴赏教学', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180277', '现代文阅读解题教学', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180278', '作文批改升格指导', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180279', '议论文写作训练', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180280', '记叙文写作训练', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180282', '语文基础字词积累', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('EXP180283', '有一对一语文教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一语文授课经验"}', '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180285', '整本书阅读指导', '[]', 'METHOD', NULL, '["JC-1RZJBWQUC7"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)
COMMIT;


-- [REVIEW] MED180276 古诗词鉴赏教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180277 现代文阅读解题教学 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180279 议论文写作训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180280 记叙文写作训练 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180282 语文基础字词积累 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180283 有一对一语文教学经验 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180285 整本书阅读指导 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中英语教师（职位码: JC-1EHGU5CYL6）| 2026-11-29 | 编码区间 MED180286~MED180295 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新10+复用14) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED180286', '词汇速记教学', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180287', '完形填空解题教学', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180288', '阅读理解定位技巧', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180289', '英语写作模板训练', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180290', '听力精听训练', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180291', '七选五解题教学', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180292', '语法填空专项教学', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('EXP180293', '有一对一英语教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一英语授课经验"}', '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180294', '英语口语陪练', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180295', '高频词块积累法', '[]', 'METHOD', NULL, '["JC-1EHGU5CYL6"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180286 词汇速记教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180287 完形填空解题教学 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180289 英语写作模板训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180290 听力精听训练 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180292 语法填空专项教学 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180293 有一对一英语教学经验 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180295 高频词块积累法 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中物理教师（职位码: JC-1ROP0OWD1T）| 2026-11-29 | 编码区间 MED180296~MED180305 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新10+复用14) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED180296', '受力分析教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180297', '电磁学专题教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180298', '物理模型建构教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180299', '运动学图像教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180300', '能量守恒专题教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180301', '动量动量矩专题教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180302', '物理过程分析训练', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('EXP180303', '有一对一物理教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一物理授课经验"}', '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180304', '物理常数与单位规范', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180305', '理想化模型类比教学', '[]', 'METHOD', NULL, '["JC-1ROP0OWD1T"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180296 受力分析教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180297 电磁学专题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180298 物理模型建构教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180299 运动学图像教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180300 能量守恒专题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180301 动量动量矩专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180302 物理过程分析训练 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180304 物理常数与单位规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180305 理想化模型类比教学 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED180306', '有机化学专题教学', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180308', '元素周期律教学', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180309', '电化学专题教学', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180311', '实验装置图分析教学', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('EXP180312', '有一对一化学教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一化学授课经验"}', '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180313', '工业流程题突破', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180314', '化学用语规范训练', '[]', 'METHOD', NULL, '["JC-2CUGP63FFN"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180306 有机化学专题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180307 化学计算解题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180308 元素周期律教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180309 电化学专题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180310 化学平衡专题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180311 实验装置图分析教学 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180312 有一对一化学教学经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180313 工业流程题突破 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180314 化学用语规范训练 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中生物教师（职位码: JC-1Y4W8IUTLS）| 2026-11-29 | 编码区间 MED180315~SK180323 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新9+复用15) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED180315', '遗传专题教学', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180316', '细胞代谢专题教学', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180318', '生态专题教学', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180319', '生物图表信息转化训练', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('EXP180321', '有一对一生物教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一生物授课经验"}', '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180322', '生物术语规范表达训练', '[]', 'METHOD', NULL, '["JC-1Y4W8IUTLS"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


COMMIT;
-- [REVIEW] MED180315 遗传专题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180316 细胞代谢专题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180317 稳态与调节专题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180318 生态专题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180319 生物图表信息转化训练 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180320 实验设计题训练 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180321 有一对一生物教学经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180322 生物术语规范表达训练 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180323 必修选修教材衔接 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中历史教师（职位码: JC-2PVO65XNRY）| 2026-11-29 | 编码区间 MED180324~MED180334 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新11+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED180324', '史料分析教学', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180325', '历史时间轴梳理法', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180327', '历史概念辨析教学', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180328', '中外历史对比教学', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180330', '史学观点题训练', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('SK180331', '通史与专题史整合', '[]', 'SKILL', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180333', '历史小论文写作指导', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180334', '时政与历史联系讲解', '[]', 'METHOD', NULL, '["JC-2PVO65XNRY"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)


-- [REVIEW] MED180324 史料分析教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180325 历史时间轴梳理法 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180327 历史概念辨析教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180328 中外历史对比教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180329 历史地图判读教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180330 史学观点题训练 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180331 通史与专题史整合 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180332 有一对一历史教学经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180333 历史小论文写作指导 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180334 时政与历史联系讲解 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中政治教师（职位码: JC-2ITT2VGCS4）| 2026-11-29 | 编码区间 MED180335~MED180345 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新11+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED180335', '时政热点结合教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180336', '主观题答题模板训练', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180337', '政治概念辨析教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180338', '哲学原理案例化教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180340', '法律专题教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180341', '逻辑与思维专题教学', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('EXP180343', '有一对一政治教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一政治授课经验"}', '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180344', '大题分点规范训练', '[]', 'METHOD', NULL, '["JC-2ITT2VGCS4"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


COMMIT;
-- [REVIEW] MED180335 时政热点结合教学 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180337 政治概念辨析教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180338 哲学原理案例化教学 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180340 法律专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180341 逻辑与思维专题教学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180342 时政素材积累方法 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180343 有一对一政治教学经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180344 大题分点规范训练 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180345 政策文件解读教学法 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一高中地理·教师（职位码: JC-27K1V3MI23）| 2026-11-29 | 编码区间 MED180346~MED180356 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新11+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED180346', '地图判读教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180347', '等值线专题教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('SK180348', '区域地理分析方法', '[]', 'SKILL', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180349', '大气环流专题教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180350', '水文与地貌专题教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180351', '人文地理区位分析教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180352', '地理综合题答题训练', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),

  ('MED180353', '地理图表填绘训练', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),


  ('MED180355', '地球运动计算专题', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL),
  ('MED180356', '区域可持续发展案例教学', '[]', 'METHOD', NULL, '["JC-27K1V3MI23"]', 'LLM_GEN', 'SK180264', 3, 2, NULL)


-- [REVIEW] MED180346 地图判读教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180347 等值线专题教学 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180349 大气环流专题教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180350 水文与地貌专题教学 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180352 地理综合题答题训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180353 地理图表填绘训练 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180355 地球运动计算专题 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180356 区域可持续发展案例教学 | LLM_GEN 待人工补充来源


START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK180357', '中考考纲研究', '[]', 'SKILL', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180358', '中考真题讲解', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('SK180359', '全日制课程规划', '[]', 'SKILL', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180360', '基础题全员过关训练', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180361', '中档题专题突破', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180362', '压轴题分层教学', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180363', '周测月考组织', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180364', '试卷讲评课', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('SK180365', '班级学风建设', '[]', 'SKILL', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('EXP180366', '有全日制带班经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明全日制班带班经验"}', '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180367', '答题卡规范填涂指导', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180368', '中考压轴题模型归纳', '[]', 'METHOD', NULL, '["JC-FU9K323RR"]', 'LLM_GEN', 'SK180265', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK180357 中考考纲研究 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180358 中考真题讲解 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180360 基础题全员过关训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180361 中档题专题突破 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180363 周测月考组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180364 试卷讲评课 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP180366 有全日制带班经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180367 答题卡规范填涂指导 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中考全日制语文教师（职位码: JC-BF54J302V）| 2026-11-29 | 编码区间 MED180369~MED180374 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新6+复用18) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES

  ('MED180369', '文言文对比阅读教学', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180370', '记叙文议论文应试写作', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180371', '名著导读串讲', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180372', '默写过关检测', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180373', '阅读题踩点作答训练', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180374', '作文升格面批', '[]', 'METHOD', NULL, '["JC-BF54J302V"]', 'LLM_GEN', 'SK180265', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180369 文言文对比阅读教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180370 记叙文议论文应试写作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180371 名著导读串讲 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180372 默写过关检测 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180373 阅读题踩点作答训练 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180374 作文升格面批 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中考全日制英语教师（职位码: JC-29Q5PTFDHV）| 2026-11-29 | 编码区间 MED180375~MED180380 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 24条(新6+复用18) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED180375', '中考词汇过关训练', '[]', 'METHOD', NULL, '["JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180376', '完形阅读限时训练', '[]', 'METHOD', NULL, '["JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),


  ('MED180378', '听力每日训练组织', '[]', 'METHOD', NULL, '["JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180379', '情景交际题型归纳', '[]', 'METHOD', NULL, '["JC-29Q5PTFDHV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),


COMMIT;
-- [REVIEW] MED180375 中考词汇过关训练 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180377 书面表达批改升格 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180378 听力每日训练组织 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180380 语法填空强化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 初中数学托管教师（职位码: JC-125K6BQ8IV）| 2026-11-29 | 编码区间 MED180381~SK180389 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED180381', '数学基础巩固教学', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180382', '几何证明题训练', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180383', '托管班纪律管理', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('SK180384', '学员考勤跟进', '[]', 'SKILL', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180385', '阶段测试组织', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('EXP180386', '有初中托管辅导经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明托管或课后辅导经验"}', '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('SK180387', '作业完成质量追踪', '[]', 'SKILL', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180388', '预习任务布置', '[]', 'METHOD', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('SK180389', '考点清单梳理', '[]', 'SKILL', NULL, '["JC-125K6BQ8IV"]', 'LLM_GEN', 'SK180265', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180381 数学基础巩固教学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180382 几何证明题训练 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180383 托管班纪律管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180384 学员考勤跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180385 阶段测试组织 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180386 有初中托管辅导经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180387 作业完成质量追踪 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180389 考点清单梳理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 初中英语托管教师（职位码: JC-1DEA35E97B）| 2026-11-29 | 编码区间 MED180390~MED180392 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新3+复用19) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED180390', '课文背诵检查', '[]', 'METHOD', NULL, '["JC-1DEA35E97B"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),
  ('MED180391', '音标正音训练', '[]', 'METHOD', NULL, '["JC-1DEA35E97B"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180392', '话题作文背诵指导', '[]', 'METHOD', NULL, '["JC-1DEA35E97B"]', 'LLM_GEN', 'SK180265', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180390 课文背诵检查 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180391 音标正音训练 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180392 话题作文背诵指导 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 一对一托管英语教师（职位码: JC-1XJF2LMZWF）| 2026-11-29 | 编码区间 EXP180393~SK180395 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新3+复用19) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('EXP180393', '有一对一托管经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明一对一托管或助教经验"}', '["JC-1XJF2LMZWF"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),

  ('MED180394', '英语绘本辅助教学', '[]', 'METHOD', NULL, '["JC-1XJF2LMZWF"]', 'LLM_GEN', 'SK180265', 3, 2, NULL),


COMMIT;
-- [REVIEW] EXP180393 有一对一托管经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180395 听说读写均衡规划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中学学习机教师（职位码: JC-2RHQ5V6R8S）| 2026-11-29 | 编码区间 SK180396~SK180407 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK180396', '学习机课程内容匹配', '[]', 'SKILL', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180397', '录播课程答疑', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('SK180398', '学习机数据诊断', '[]', 'SKILL', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180399', '薄弱点精准补教', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180400', '练习题推送规划', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('SK180401', '学习报告解读', '[]', 'SKILL', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180402', '在线答疑值守', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180403', '督学打卡管理', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('EXP180404', '有学习机辅导经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学习机或平板教学经验"}', '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180405', '硬件功能教学演示', '[]', 'METHOD', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('SK180406', '护眼用眼时长管理', '[]', 'SKILL', NULL, '["JC-2RHQ5V6R8S"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK180396 学习机课程内容匹配 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180398 学习机数据诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180399 薄弱点精准补教 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180401 学习报告解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180402 在线答疑值守 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP180404 有学习机辅导经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180405 硬件功能教学演示 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180407 多终端学习衔接 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中学数学学习机线下主讲教师（职位码: JC-13EF3WQRZ7）| 2026-11-29 | 编码区间 SK180408~MED180416 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK180408', '线下主讲课堂组织', '[]', 'SKILL', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180409', '课堂互动提问设计', '[]', 'METHOD', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('SK180410', '辅导老师协同带班', '[]', 'SKILL', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180411', '课后答疑安排', '[]', 'METHOD', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180412', '家长公开课展示', '[]', 'METHOD', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('EXP180413', '有大班主讲经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明大班主讲或线下授课经验"}', '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180414', '课堂演示与板书设计', '[]', 'METHOD', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('SK180415', '续班公开课转化', '[]', 'SKILL', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180416', '随堂测与反馈闭环', '[]', 'METHOD', NULL, '["JC-13EF3WQRZ7"]', 'LLM_GEN', 'SK180266', 3, 2, NULL)

COMMIT;
-- [REVIEW] SK180408 线下主讲课堂组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180410 辅导老师协同带班 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180411 课后答疑安排 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180412 家长公开课展示 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180413 有大班主讲经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180414 课堂演示与板书设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180415 续班公开课转化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180416 随堂测与反馈闭环 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中学英语个性化教师（职位码: JC-FV125L02A）| 2026-11-29 | 编码区间 MED180417~MED180422 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新6+复用16) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED180417', '书面表达批改', '[]', 'METHOD', NULL, '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180418', '小班课组织', '[]', 'METHOD', NULL, '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),


  ('SK180421', '中考高考考点对比', '[]', 'SKILL', NULL, '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180422', '口语面谈式检测', '[]', 'METHOD', NULL, '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180417 书面表达批改 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180418 小班课组织 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP180419 有个性化教学经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180420 英语错题归类讲评 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180421 中考高考考点对比 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180422 口语面谈式检测 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 中学语文个性化教师（职位码: JC-12JKRBPXLH）| 2026-11-29 | 编码区间 SK180423~MED180426 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新4+复用18) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED180424', '作文素材活用训练', '[]', 'METHOD', NULL, '["JC-12JKRBPXLH"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),
  ('MED180425', '答题规范卷面指导', '[]', 'METHOD', NULL, '["JC-12JKRBPXLH"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK180423 阅读书目规划 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180425 答题规范卷面指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180426 非连续性文本教学 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('MED180427', '实验器材演示准备', '[]', 'METHOD', NULL, '["JC-18D1BTHBFU"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180428', '物理易混概念对比', '[]', 'METHOD', NULL, '["JC-18D1BTHBFU"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('SK180429', '中考高考实验题归纳', '[]', 'SKILL', NULL, '["JC-18D1BTHBFU"]', 'LLM_GEN', 'SK180266', 3, 2, NULL),

  ('MED180430', '图像法解题教学', '[]', 'METHOD', NULL, '["JC-18D1BTHBFU"]', 'LLM_GEN', 'SK180266', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED180427 实验器材演示准备 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180428 物理易混概念对比 | LLM_GEN 待人工补充来源

-- [REVIEW] SK180429 中考高考实验题归纳 | LLM_GEN 待人工补充来源

-- [REVIEW] MED180430 图像法解题教学 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-063 培训·辅导机构 × 职位 高中教研教师（职位码: JC-2O077HUFU9）| 2026-11-29 | 编码区间 SK180431~SK180438 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000010] 关于进一步减轻义务教育阶段学生作业负担和校外培训负担的意见 | 中办国办 | https://www.gov.cn/zhengce/2021-07/24/content_5627132.htm | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK180431', '命题双向细目表', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),

  ('SK180432', '校本课程开发', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),

  ('SK180433', '新高考选科走班研究', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),

  ('SK180434', '等级赋分规则研究', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),
  ('EXP180435', '有高中教研经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明高中教研或命题经验"}', '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),


  ('MED180437', '青年教师指导', '[]', 'METHOD', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL),
  ('SK180438', '教研数据分析', '[]', 'SKILL', NULL, '["JC-2O077HUFU9"]', 'LLM_GEN', 'SK180267', 3, 2, NULL)


-- [REVIEW] SK180431 命题双向细目表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180432 校本课程开发 | LLM_GEN 待人工补充来源


-- [REVIEW] SK180434 等级赋分规则研究 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180435 有高中教研经验 | LLM_GEN 待人工补充来源


-- [REVIEW] MED180437 青年教师指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180438 教研数据分析 | LLM_GEN 待人工补充来源


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP180419', '有个性化教学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明个性化或小组课教学经验"}', '["JC-FV125L02A"]', 'LLM_GEN', 'SK180266', 3, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
