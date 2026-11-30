-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-064 职业培训 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-064 职业培训 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK180439~SK180443 | 来源清单 | 覆盖: 5个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180439', '职业培训行业技能域', '[]', 'SKILL', NULL, '["JC-1K69584OIN", "JC-1TTGYI5XMX", "JC-831XI7U5Y"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK180440', '企业内训与培训管理技能域', '[]', 'SKILL', NULL, '["JC-1K69584OIN", "JC-M42E8SM3P", "JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180439', 2, 2, NULL),
  ('SK180441', '培训师与授课技能域', '[]', 'SKILL', NULL, '["JC-1TTGYI5XMX", "JC-1T979K3ZDE", "JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180439', 2, 2, NULL),
  ('SK180442', '专业领域培训技能域', '[]', 'SKILL', NULL, '["JC-831XI7U5Y", "JC-26XLAI2LVG", "JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180439', 2, 2, NULL),
  ('SK180443', '学历提升培训技能域', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180439', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK180439 职业培训行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180440 企业内训与培训管理技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180441 培训师与授课技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180442 专业领域培训技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180443 学历提升培训技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 培训专家（职位码: JC-1K69584OIN）| 2026-11-29 | 编码区间 SK180444~SK180456 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180444', '培训体系搭建', '[]', 'SKILL', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180445', '内训师队伍培养', '[]', 'SKILL', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180446', '岗位技能矩阵梳理', '[]', 'SKILL', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180447', '学习地图绘制', '[]', 'SKILL', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180448', '人才发展项目设计', '[]', 'SKILL', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180449', '领导力发展方案', '[]', 'SKILL', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180450', '行动学习引导', '[]', 'METHOD', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180451', '案例教学法', '[]', 'METHOD', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180452', '企业大学运营', '[]', 'SKILL', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('EXP180453', '有培训体系搭建经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明培训体系或人才发展体系经验"}', '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180454', '关键人才梯队项目', '[]', 'SKILL', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180455', '组织经验萃取', '[]', 'METHOD', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180456', '培训文化宣导', '[]', 'SKILL', NULL, '["JC-1K69584OIN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180444 培训体系搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180445 内训师队伍培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180446 岗位技能矩阵梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180447 学习地图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180448 人才发展项目设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180449 领导力发展方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180450 行动学习引导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180451 案例教学法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180452 企业大学运营 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180453 有培训体系搭建经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180454 关键人才梯队项目 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180455 组织经验萃取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180456 培训文化宣导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 培训与发展经理（职位码: JC-M42E8SM3P）| 2026-11-29 | 编码区间 SK180457~SK180463 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 21条(新7+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180457', '培训供应商比价', '[]', 'SKILL', NULL, '["JC-M42E8SM3P"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180458', '外派培训管理', '[]', 'SKILL', NULL, '["JC-M42E8SM3P"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180459', '继任者计划支持', '[]', 'SKILL', NULL, '["JC-M42E8SM3P"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('EXP180460', '有培训管理全流程经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明培训全流程管理经验"}', '["JC-M42E8SM3P"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180461', '新员工融入项目设计', '[]', 'SKILL', NULL, '["JC-M42E8SM3P"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180462', '管培生培养项目', '[]', 'SKILL', NULL, '["JC-M42E8SM3P"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180463', '培训协议与服务期管理', '[]', 'SKILL', NULL, '["JC-M42E8SM3P"]', 'LLM_GEN', 'SK180440', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180457 培训供应商比价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180458 外派培训管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180459 继任者计划支持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180460 有培训管理全流程经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180461 新员工融入项目设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180462 管培生培养项目 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180463 培训协议与服务期管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 培训管理岗（职位码: JC-1LMKTPS6LN）| 2026-11-29 | 编码区间 MED180464~SK180475 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180464', '培训签到与纪律管理', '[]', 'METHOD', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180465', '培训教室与设备管理', '[]', 'METHOD', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180466', '培训数据统计上报', '[]', 'SKILL', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180467', '认证考试组织', '[]', 'SKILL', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180468', '讲师课酬结算', '[]', 'SKILL', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180469', '培训通知与协调', '[]', 'METHOD', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180470', '学分与积分管理', '[]', 'SKILL', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('EXP180471', '有培训运营支持经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明培训运营或培训支持经验"}', '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180472', '培训纪要与影像记录', '[]', 'METHOD', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180473', '外训名额分配管理', '[]', 'SKILL', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180474', '培训合规审查', '[]', 'SKILL', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180475', '培训意见反馈处理', '[]', 'SKILL', NULL, '["JC-1LMKTPS6LN"]', 'LLM_GEN', 'SK180440', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180464 培训签到与纪律管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180465 培训教室与设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180466 培训数据统计上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180467 认证考试组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180468 讲师课酬结算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180469 培训通知与协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180470 学分与积分管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180471 有培训运营支持经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180472 培训纪要与影像记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180473 外训名额分配管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180474 培训合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180475 培训意见反馈处理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 培训运营（职位码: JC-1K21VWIF2M）| 2026-11-29 | 编码区间 MED180476~MED180485 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180476', '直播培训开场主持', '[]', 'METHOD', NULL, '["JC-1K21VWIF2M"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180477', '培训群运营答疑', '[]', 'SKILL', NULL, '["JC-1K21VWIF2M"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180478', '讲师行程接待安排', '[]', 'METHOD', NULL, '["JC-1K21VWIF2M"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180479', '跨部门培训协调', '[]', 'SKILL', NULL, '["JC-1K21VWIF2M"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('EXP180480', '有培训项目运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明培训项目运营经验"}', '["JC-1K21VWIF2M"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180481', '培训满意度调研', '[]', 'METHOD', NULL, '["JC-1K21VWIF2M"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180482', '课堂突发状况处置', '[]', 'METHOD', NULL, '["JC-1K21VWIF2M"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('TOL180483', '线上直播平台操作', '[]', 'TOOL', NULL, '["JC-1K21VWIF2M"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180484', '培训空间预约管理', '[]', 'SKILL', NULL, '["JC-1K21VWIF2M"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180485', '结业仪式组织', '[]', 'METHOD', NULL, '["JC-1K21VWIF2M"]', 'LLM_GEN', 'SK180440', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180476 直播培训开场主持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180477 培训群运营答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180478 讲师行程接待安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180479 跨部门培训协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180480 有培训项目运营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180481 培训满意度调研 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180482 课堂突发状况处置 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL180483 线上直播平台操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180484 培训空间预约管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180485 结业仪式组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 培训运营专员（职位码: JC-6DV34MEB7）| 2026-11-29 | 编码区间 SK180486~SK180494 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新9+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180486', '课程上线审核', '[]', 'SKILL', NULL, '["JC-6DV34MEB7"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180487', '培训海报文案', '[]', 'SKILL', NULL, '["JC-6DV34MEB7"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('EXP180488', '有培训专员工作经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明培训专员相关经验"}', '["JC-6DV34MEB7"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180489', '课程上架排期管理', '[]', 'SKILL', NULL, '["JC-6DV34MEB7"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180490', '学习任务推送', '[]', 'METHOD', NULL, '["JC-6DV34MEB7"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180491', '学习排行榜运营', '[]', 'SKILL', NULL, '["JC-6DV34MEB7"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180492', '直播间弹幕互动', '[]', 'METHOD', NULL, '["JC-6DV34MEB7"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180493', '学习提醒推送', '[]', 'METHOD', NULL, '["JC-6DV34MEB7"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180494', '外部课程资源引入', '[]', 'SKILL', NULL, '["JC-6DV34MEB7"]', 'LLM_GEN', 'SK180440', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180486 课程上线审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180487 培训海报文案 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180488 有培训专员工作经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180489 课程上架排期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180490 学习任务推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180491 学习排行榜运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180492 直播间弹幕互动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180493 学习提醒推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180494 外部课程资源引入 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 技能培训主管（职位码: JC-1K7X7P6WZM）| 2026-11-29 | 编码区间 MED180495~SK180509 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180495', '实操实训指导', '[]', 'METHOD', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180496', '师徒带教制度', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180497', '技能等级认证管理', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180498', '实训场地与设备管理', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180499', '安全培训组织', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180500', '技能比武竞赛组织', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180501', '外训机构对接', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180502', '特种作业培训合规', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('EXP180503', '有技能培训管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明技能培训或实训管理经验"}', '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180504', '操作规程培训课件', '[]', 'METHOD', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('MED180505', '事故案例警示教育', '[]', 'METHOD', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180506', '培训学时台账管理', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180507', '在岗训练OJT推行', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180508', '技能档案卡管理', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL),
  ('SK180509', '多能工培养计划', '[]', 'SKILL', NULL, '["JC-1K7X7P6WZM"]', 'LLM_GEN', 'SK180440', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180495 实操实训指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180496 师徒带教制度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180497 技能等级认证管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180498 实训场地与设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180499 安全培训组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180500 技能比武竞赛组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180501 外训机构对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180502 特种作业培训合规 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180503 有技能培训管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180504 操作规程培训课件 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180505 事故案例警示教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180506 培训学时台账管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180507 在岗训练OJT推行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180508 技能档案卡管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180509 多能工培养计划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 培训讲师岗（职位码: JC-1TTGYI5XMX）| 2026-11-29 | 编码区间 MED180510~MED180521 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180510', '情景演练组织', '[]', 'METHOD', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180511', '培训游戏化设计', '[]', 'METHOD', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180512', '课程试讲与打磨', '[]', 'METHOD', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180513', '学员练习点评', '[]', 'METHOD', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('EXP180514', '有授课课时要求', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明月均授课课时要求"}', '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180515', '学员分组研讨引导', '[]', 'METHOD', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180516', '课前调研与定制', '[]', 'METHOD', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180517', '课程满意度维护', '[]', 'SKILL', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180518', '沙盘模拟教学', '[]', 'METHOD', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180519', '互动问答设计', '[]', 'METHOD', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180520', '翻转课堂引导', '[]', 'METHOD', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180521', '课后作业跟踪', '[]', 'METHOD', NULL, '["JC-1TTGYI5XMX"]', 'LLM_GEN', 'SK180441', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180510 情景演练组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180511 培训游戏化设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180512 课程试讲与打磨 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180513 学员练习点评 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180514 有授课课时要求 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180515 学员分组研讨引导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180516 课前调研与定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180517 课程满意度维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180518 沙盘模拟教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180519 互动问答设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180520 翻转课堂引导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180521 课后作业跟踪 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 培训师讲师（职位码: JC-1T979K3ZDE）| 2026-11-29 | 编码区间 SK180522~MED180532 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180522', '案例开发教学', '[]', 'SKILL', NULL, '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180523', '内训师授课辅导', '[]', 'METHOD', NULL, '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180524', 'TTT授课技巧', '[]', 'SKILL', NULL, '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180525', '演讲表达训练', '[]', 'METHOD', NULL, '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('EXP180526', '有授课与开发经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明授课与课程开发经验"}', '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180527', 'PPT设计呈现', '[]', 'SKILL', NULL, '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180528', '授课录像复盘改进', '[]', 'METHOD', NULL, '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180529', '混合式学习设计', '[]', 'SKILL', NULL, '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180530', '课程包封装管理', '[]', 'SKILL', NULL, '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180531', '教学活动设计', '[]', 'METHOD', NULL, '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180532', '微课脚本撰写', '[]', 'METHOD', NULL, '["JC-1T979K3ZDE"]', 'LLM_GEN', 'SK180441', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180522 案例开发教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180523 内训师授课辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180524 TTT授课技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180525 演讲表达训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180526 有授课与开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180527 PPT设计呈现 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180528 授课录像复盘改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180529 混合式学习设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180530 课程包封装管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180531 教学活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180532 微课脚本撰写 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 区域培训师（职位码: JC-1GS2DW95JJ）| 2026-11-29 | 编码区间 SK180533~MED180549 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180533', '区域巡回培训', '[]', 'SKILL', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180534', '培训落地质检', '[]', 'SKILL', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180535', '区域师资认证', '[]', 'SKILL', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180536', '门店带教辅导', '[]', 'METHOD', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180537', '巡店辅导', '[]', 'METHOD', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180538', '标准化话术传导', '[]', 'SKILL', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180539', '区域培训排期', '[]', 'SKILL', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180540', '新人融入带训', '[]', 'METHOD', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180541', '案例采集与传播', '[]', 'SKILL', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('EXP180542', '有区域培训经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明区域培训或巡检培训经验"}', '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180543', '区域标杆案例提炼', '[]', 'METHOD', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180544', '远程直播培训', '[]', 'SKILL', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180545', '培训覆盖率统计', '[]', 'SKILL', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180546', '区域培训需求访谈', '[]', 'METHOD', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180547', '带教导师选拔', '[]', 'SKILL', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180548', '培训物料区域调配', '[]', 'SKILL', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180549', '驻店陪练', '[]', 'METHOD', NULL, '["JC-1GS2DW95JJ"]', 'LLM_GEN', 'SK180441', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180533 区域巡回培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180534 培训落地质检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180535 区域师资认证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180536 门店带教辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180537 巡店辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180538 标准化话术传导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180539 区域培训排期 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180540 新人融入带训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180541 案例采集与传播 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180542 有区域培训经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180543 区域标杆案例提炼 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180544 远程直播培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180545 培训覆盖率统计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180546 区域培训需求访谈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180547 带教导师选拔 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180548 培训物料区域调配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180549 驻店陪练 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 战区培训师（职位码: JC-1PIAM4I0NW）| 2026-11-29 | 编码区间 SK180550~MED180567 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180550', '战区业绩培训', '[]', 'SKILL', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180551', '激励宣讲', '[]', 'SKILL', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180552', '旺季冲刺培训', '[]', 'SKILL', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180553', '销售流程演练', '[]', 'METHOD', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180554', '话术通关考核', '[]', 'METHOD', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180555', '战区培训排期', '[]', 'SKILL', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180556', '业绩对标辅导', '[]', 'METHOD', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180557', '大早会宣讲组织', '[]', 'METHOD', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180558', '荣誉激励方案宣导', '[]', 'SKILL', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('EXP180559', '有战区或销售培训经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明战区培训或销售培训经验"}', '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180560', '展业工具培训', '[]', 'SKILL', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180561', '典型成单案例萃取', '[]', 'METHOD', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180562', '增员动员培训', '[]', 'SKILL', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180563', '网点巡回宣讲', '[]', 'METHOD', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180564', '团队士气诊断', '[]', 'SKILL', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180565', '通关演练组织', '[]', 'METHOD', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180566', '绩优经验复制', '[]', 'SKILL', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180567', '早会经营节奏设计', '[]', 'METHOD', NULL, '["JC-1PIAM4I0NW"]', 'LLM_GEN', 'SK180441', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180550 战区业绩培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180551 激励宣讲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180552 旺季冲刺培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180553 销售流程演练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180554 话术通关考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180555 战区培训排期 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180556 业绩对标辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180557 大早会宣讲组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180558 荣誉激励方案宣导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180559 有战区或销售培训经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180560 展业工具培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180561 典型成单案例萃取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180562 增员动员培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180563 网点巡回宣讲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180564 团队士气诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180565 通关演练组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180566 绩优经验复制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180567 早会经营节奏设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 售前培训讲师（职位码: JC-717D9JN4J）| 2026-11-29 | 编码区间 SK180568~SK180584 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180568', '售前方案讲解培训', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180569', '投标演示培训', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180570', '客户演示话术', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180571', '解决方案宣讲', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180572', '产品卖点话术培训', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180573', '异议应对演练', '[]', 'METHOD', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180574', '案例库维护', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180575', '销售团队陪访点评', '[]', 'METHOD', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('EXP180576', '有售前或方案培训经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明售前方案培训经验"}', '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180577', '行业知识科普教学', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180578', '竞品对比讲解', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180579', '成单案例复盘课', '[]', 'METHOD', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180580', '方案书讲解演练', '[]', 'METHOD', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180581', '客户异议库维护', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180582', '行业解决方案学习', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180583', '陪访实战辅导', '[]', 'METHOD', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180584', '销售工具包更新', '[]', 'SKILL', NULL, '["JC-717D9JN4J"]', 'LLM_GEN', 'SK180441', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180568 售前方案讲解培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180569 投标演示培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180570 客户演示话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180571 解决方案宣讲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180572 产品卖点话术培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180573 异议应对演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180574 案例库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180575 销售团队陪访点评 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180576 有售前或方案培训经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180577 行业知识科普教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180578 竞品对比讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180579 成单案例复盘课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180580 方案书讲解演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180581 客户异议库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180582 行业解决方案学习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180583 陪访实战辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180584 销售工具包更新 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 英语教学培训师（职位码: JC-AV6VYQ458）| 2026-11-29 | 编码区间 SK180585~MED180601 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180585', '教师教学法培训', '[]', 'SKILL', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180586', '课堂观察与反馈', '[]', 'SKILL', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180587', '少儿英语教学法培训', '[]', 'SKILL', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180588', '课堂游戏化教学培训', '[]', 'METHOD', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180589', '自然拼读教学法培训', '[]', 'SKILL', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180590', '绘本教学法培训', '[]', 'SKILL', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180591', '公开课打磨指导', '[]', 'METHOD', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180592', '教师语言能力提升', '[]', 'METHOD', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180593', '教学标准化传导', '[]', 'SKILL', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('EXP180594', '有教师培训经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明教师培训或师训经验"}', '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180595', '课堂管理技巧培训', '[]', 'METHOD', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180596', '教具使用培训', '[]', 'METHOD', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180597', '纠音技巧培训', '[]', 'SKILL', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180598', '教师分级标准落地', '[]', 'SKILL', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('SK180599', '语料与教具库建设', '[]', 'SKILL', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180600', '示范课录制点评', '[]', 'METHOD', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL),
  ('MED180601', '课堂活动设计培训', '[]', 'METHOD', NULL, '["JC-AV6VYQ458"]', 'LLM_GEN', 'SK180441', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180585 教师教学法培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180586 课堂观察与反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180587 少儿英语教学法培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180588 课堂游戏化教学培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180589 自然拼读教学法培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180590 绘本教学法培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180591 公开课打磨指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180592 教师语言能力提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180593 教学标准化传导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180594 有教师培训经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180595 课堂管理技巧培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180596 教具使用培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180597 纠音技巧培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180598 教师分级标准落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180599 语料与教具库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180600 示范课录制点评 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180601 课堂活动设计培训 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 销售培训经理（职位码: JC-831XI7U5Y）| 2026-11-29 | 编码区间 SK180602~SK180616 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180602', '销售话术标准化', '[]', 'SKILL', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180603', '大客户销售培训', '[]', 'SKILL', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180604', '销售模拟对练', '[]', 'METHOD', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180605', '新人销售通关培训', '[]', 'SKILL', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180606', '销售工具使用培训', '[]', 'SKILL', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180607', '异议处理演练', '[]', 'METHOD', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180608', '销售案例库建设', '[]', 'SKILL', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('EXP180609', '有销售培训体系经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明销售培训体系或陪访经验"}', '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180610', '渠道商培训组织', '[]', 'SKILL', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180611', '赢单案例复盘萃取', '[]', 'METHOD', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180612', '销售认证考核', '[]', 'SKILL', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180613', 'CRM操作培训', '[]', 'METHOD', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180614', '销售课程体系设计', '[]', 'SKILL', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180615', '陪访点评复盘', '[]', 'METHOD', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180616', '销售激励宣讲', '[]', 'SKILL', NULL, '["JC-831XI7U5Y"]', 'LLM_GEN', 'SK180442', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180602 销售话术标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180603 大客户销售培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180604 销售模拟对练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180605 新人销售通关培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180606 销售工具使用培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180607 异议处理演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180608 销售案例库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180609 有销售培训体系经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180610 渠道商培训组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180611 赢单案例复盘萃取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180612 销售认证考核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180613 CRM操作培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180614 销售课程体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180615 陪访点评复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180616 销售激励宣讲 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 产品培训讲师（职位码: JC-26XLAI2LVG）| 2026-11-29 | 编码区间 MED180617~SK180631 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180617', '产品演示教学', '[]', 'METHOD', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180618', '竞品对比培训', '[]', 'SKILL', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180619', '新品导入培训', '[]', 'SKILL', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180620', '实操演练指导', '[]', 'METHOD', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180621', '产品培训考核', '[]', 'SKILL', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180622', '产品资料本地化改编', '[]', 'SKILL', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('EXP180623', '有产品培训经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明产品培训或宣讲经验"}', '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180624', '客户场景化讲解培训', '[]', 'SKILL', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180625', '产品FAQ手册维护', '[]', 'SKILL', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180626', '渠道产品培训', '[]', 'SKILL', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180627', '产品更新追踪传导', '[]', 'SKILL', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180628', '新品发布会宣讲', '[]', 'METHOD', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180629', '样品演示准备', '[]', 'METHOD', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180630', '渠道商激励培训', '[]', 'SKILL', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180631', '培训考核通过率管理', '[]', 'SKILL', NULL, '["JC-26XLAI2LVG"]', 'LLM_GEN', 'SK180442', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180617 产品演示教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180618 竞品对比培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180619 新品导入培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180620 实操演练指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180621 产品培训考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180622 产品资料本地化改编 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180623 有产品培训经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180624 客户场景化讲解培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180625 产品FAQ手册维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180626 渠道产品培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180627 产品更新追踪传导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180628 新品发布会宣讲 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180629 样品演示准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180630 渠道商激励培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180631 培训考核通过率管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 技术培训讲师（职位码: JC-1WN0ZIP7E8）| 2026-11-29 | 编码区间 SK180632~MED180648 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180632', '技术原理培训课程', '[]', 'SKILL', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180633', '代码实战演练', '[]', 'METHOD', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180634', '实验环境搭建指导', '[]', 'METHOD', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180635', '故障案例教学', '[]', 'METHOD', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180636', '技术文档培训化改编', '[]', 'SKILL', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180637', '学员上机辅导', '[]', 'METHOD', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180638', '结业项目评审', '[]', 'SKILL', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180639', '技术答疑值守', '[]', 'SKILL', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('EXP180640', '有技术培训或开发经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明技术开发或技术培训经验"}', '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180641', '课堂代码走查', '[]', 'METHOD', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180642', '实训项目设计', '[]', 'SKILL', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180643', '学员作品点评', '[]', 'METHOD', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180644', '就业面试技术辅导', '[]', 'SKILL', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180645', '实验室实训安全指导', '[]', 'SKILL', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180646', '版本迭代培训更新', '[]', 'SKILL', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180647', '技术选型原理讲解', '[]', 'SKILL', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180648', '课后作业批改', '[]', 'METHOD', NULL, '["JC-1WN0ZIP7E8"]', 'LLM_GEN', 'SK180442', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180632 技术原理培训课程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180633 代码实战演练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180634 实验环境搭建指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180635 故障案例教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180636 技术文档培训化改编 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180637 学员上机辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180638 结业项目评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180639 技术答疑值守 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180640 有技术培训或开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180641 课堂代码走查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180642 实训项目设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180643 学员作品点评 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180644 就业面试技术辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180645 实验室实训安全指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180646 版本迭代培训更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180647 技术选型原理讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180648 课后作业批改 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 财会讲师（职位码: JC-QAB9R2MX）| 2026-11-29 | 编码区间 SK180649~MED180665 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 22条(新17+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180649', '初级会计考证辅导', '[]', 'SKILL', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180650', '中级会计实务教学', '[]', 'SKILL', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180651', '财经法规教学', '[]', 'SKILL', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180652', '实操账务演练', '[]', 'METHOD', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180653', '会计分录训练', '[]', 'METHOD', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('TOL180654', '财务软件教学', '[]', 'TOOL', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180655', '真题解析课', '[]', 'METHOD', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180656', '模考组织与讲评', '[]', 'METHOD', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('EXP180657', '有财会授课经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明财会考证授课经验"}', '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180658', '税务实务教学', '[]', 'SKILL', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180659', '成本会计教学', '[]', 'SKILL', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180660', '报表编制实训', '[]', 'METHOD', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180661', '考纲变动解读', '[]', 'SKILL', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180662', '继续教育学分辅导', '[]', 'SKILL', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180663', '题库组卷维护', '[]', 'SKILL', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180664', '学员报考指导', '[]', 'SKILL', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180665', '考前串讲', '[]', 'METHOD', NULL, '["JC-QAB9R2MX"]', 'LLM_GEN', 'SK180442', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180649 初级会计考证辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180650 中级会计实务教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180651 财经法规教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180652 实操账务演练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180653 会计分录训练 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL180654 财务软件教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180655 真题解析课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180656 模考组织与讲评 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180657 有财会授课经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180658 税务实务教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180659 成本会计教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180660 报表编制实训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180661 考纲变动解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180662 继续教育学分辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180663 题库组卷维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180664 学员报考指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180665 考前串讲 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 中医培训讲师（职位码: JC-1GPDEV1OFR）| 2026-11-29 | 编码区间 SK180666~SK180682 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180666', '中医基础理论授课', '[]', 'SKILL', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180667', '经络穴位教学', '[]', 'SKILL', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180668', '针灸推拿实操示教', '[]', 'METHOD', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180669', '中医适宜技术培训', '[]', 'SKILL', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180670', '师承带教', '[]', 'METHOD', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180671', '实操考核评分', '[]', 'METHOD', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180672', '案例医案教学', '[]', 'METHOD', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180673', '药材辨识教学', '[]', 'SKILL', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180674', '实操安全规范培训', '[]', 'SKILL', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('EXP180675', '有中医教学带教经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中医教学或师承带教经验"}', '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180676', '推拿手法示范教学', '[]', 'METHOD', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180677', '中医养生讲座', '[]', 'SKILL', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180678', '考核题库维护', '[]', 'SKILL', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180679', '中医体质辨识教学', '[]', 'SKILL', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180680', '经络实操画线考核', '[]', 'METHOD', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180681', '学员实操纠偏', '[]', 'METHOD', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180682', '养生课程体系设计', '[]', 'SKILL', NULL, '["JC-1GPDEV1OFR"]', 'LLM_GEN', 'SK180442', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180666 中医基础理论授课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180667 经络穴位教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180668 针灸推拿实操示教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180669 中医适宜技术培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180670 师承带教 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180671 实操考核评分 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180672 案例医案教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180673 药材辨识教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180674 实操安全规范培训 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180675 有中医教学带教经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180676 推拿手法示范教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180677 中医养生讲座 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180678 考核题库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180679 中医体质辨识教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180680 经络实操画线考核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180681 学员实操纠偏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180682 养生课程体系设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 家庭教育讲师（职位码: JC-NP23PX830）| 2026-11-29 | 编码区间 SK180683~SK180700 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180683', '家庭教育理念宣讲', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180684', '亲子沟通课程讲授', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180685', '家长课堂组织', '[]', 'METHOD', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180686', '案例式家庭教育指导', '[]', 'METHOD', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180687', '讲座互动设计', '[]', 'METHOD', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180688', '家庭教育问题诊断', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180689', '不同年龄段教养策略', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180690', '隔代教养沟通指导', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180691', '家庭教育政策解读', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180692', '家长答疑会组织', '[]', 'METHOD', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('EXP180693', '有家庭教育讲座经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明家庭教育讲座或宣讲经验"}', '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180694', '家庭教育个案跟进', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180695', '社群微课直播', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180696', '家长手册编写', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180697', '亲子活动策划执行', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180698', '家庭教育测评解读', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180699', '讲座招生转化衔接', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180700', '家长成长档案管理', '[]', 'SKILL', NULL, '["JC-NP23PX830"]', 'LLM_GEN', 'SK180442', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180683 家庭教育理念宣讲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180684 亲子沟通课程讲授 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180685 家长课堂组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180686 案例式家庭教育指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180687 讲座互动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180688 家庭教育问题诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180689 不同年龄段教养策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180690 隔代教养沟通指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180691 家庭教育政策解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180692 家长答疑会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180693 有家庭教育讲座经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180694 家庭教育个案跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180695 社群微课直播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180696 家长手册编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180697 亲子活动策划执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180698 家庭教育测评解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180699 讲座招生转化衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180700 家长成长档案管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 考研专业课讲师（职位码: JC-2ILBZ70SSK）| 2026-11-29 | 编码区间 SK180701~MED180716 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180701', '考研专业课大纲解读', '[]', 'SKILL', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180702', '目标院校真题辅导', '[]', 'SKILL', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180703', '专业课资料编写', '[]', 'SKILL', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180704', '一对一专业课答疑', '[]', 'METHOD', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180705', '复试专业课辅导', '[]', 'SKILL', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180706', '专业课框架梳理教学', '[]', 'METHOD', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180707', '论述题答题训练', '[]', 'METHOD', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180708', '名词解释串讲', '[]', 'METHOD', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('EXP180709', '有考研专业课授课经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明考研专业课授课经验"}', '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180710', '参考书目精读课', '[]', 'METHOD', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180711', '热点专题补充讲授', '[]', 'METHOD', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180712', '模拟面试答辩', '[]', 'METHOD', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180713', '专业课模考批改', '[]', 'METHOD', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180714', '复试英语口语辅导', '[]', 'SKILL', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('SK180715', '调剂政策咨询', '[]', 'SKILL', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL),
  ('MED180716', '阶段复习计划审定', '[]', 'METHOD', NULL, '["JC-2ILBZ70SSK"]', 'LLM_GEN', 'SK180442', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180701 考研专业课大纲解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180702 目标院校真题辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180703 专业课资料编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180704 一对一专业课答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180705 复试专业课辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180706 专业课框架梳理教学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180707 论述题答题训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180708 名词解释串讲 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180709 有考研专业课授课经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180710 参考书目精读课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180711 热点专题补充讲授 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180712 模拟面试答辩 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180713 专业课模考批改 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180714 复试英语口语辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180715 调剂政策咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180716 阶段复习计划审定 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-064 职业培训 × 职位 专升本教师（职位码: JC-RIOAMDEZ3）| 2026-11-29 | 编码区间 SK180717~SK180732 | 来源清单 [994000005] 国家职业标准目录 | 人力资源和社会保障部 | http://www.osta.org.cn/ [994000009] 生产经营单位安全培训规定 | 应急管理部 | https://www.mem.gov.cn/ | 覆盖: 22条(新16+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180717', '专升本考纲解读', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('SK180718', '公共课英语教学', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('SK180719', '高等数学专升本教学', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('SK180720', '大学语文教学', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('SK180721', '专业课升本辅导', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('SK180722', '全日制专升本班管理', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('MED180723', '早读晚修督导', '[]', 'METHOD', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('MED180724', '真题演练与讲评', '[]', 'METHOD', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('MED180725', '备考心态疏导', '[]', 'METHOD', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('SK180726', '升本政策解读', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('SK180727', '院校报考指导', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('EXP180728', '有专升本带班经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明专升本或学历提升带班经验"}', '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('MED180729', '考前冲刺串讲', '[]', 'METHOD', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('SK180730', '词汇语法过关计划', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('MED180731', '作文模板训练', '[]', 'METHOD', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL),
  ('SK180732', '模考排名分析', '[]', 'SKILL', NULL, '["JC-RIOAMDEZ3"]', 'LLM_GEN', 'SK180443', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180717 专升本考纲解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180718 公共课英语教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180719 高等数学专升本教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180720 大学语文教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180721 专业课升本辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180722 全日制专升本班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180723 早读晚修督导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180724 真题演练与讲评 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180725 备考心态疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180726 升本政策解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180727 院校报考指导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180728 有专升本带班经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180729 考前冲刺串讲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180730 词汇语法过关计划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180731 作文模板训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180732 模考排名分析 | LLM_GEN 待人工补充来源
