-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-062 教育培训 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-062 教育培训 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK180001~SK180002~SK180003~SK180004~SK180005 | 来源清单 | 覆盖: 5个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180001', '教育培训行业技能域', '[]', 'SKILL', NULL, '["JC-8SD5RXRYI", "JC-1F6WHRN1AL", "JC-NS3LJWA6C"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK180002', '教务与校区运营技能域', '[]', 'SKILL', NULL, '["JC-8SD5RXRYI", "JC-FCQU09D6Y", "JC-1NDR93C322"]', 'LLM_GEN', 'SK180001', 2, 2, NULL),
  ('SK180003', '教研与教学管理技能域', '[]', 'SKILL', NULL, '["JC-1F6WHRN1AL", "JC-13ZQ9K735I", "JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180001', 2, 2, NULL),
  ('SK180004', '学员服务与学管技能域', '[]', 'SKILL', NULL, '["JC-NS3LJWA6C", "JC-11JPNY7PXQ", "JC-19YENRO14H"]', 'LLM_GEN', 'SK180001', 2, 2, NULL),
  ('SK180005', '招生咨询与升学规划技能域', '[]', 'SKILL', NULL, '["JC-11Q69GXKXQ", "JC-151QAVH6LU", "JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180001', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK180001 教育培训行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180002 教务与校区运营技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180003 教研与教学管理技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180004 学员服务与学管技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180005 招生咨询与升学规划技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 教务老师（职位码: JC-8SD5RXRYI）| 2026-11-29 | 编码区间 MED180006~SK180022 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 22条(新17+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180006', '课表编排与调课', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180007', '教室与场地调度', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180008', '学员签到与考勤管理', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180009', '缺课补课安排', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180010', '教材讲义发放管理', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180011', '学员请假与休学处理', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180012', '考试考务组织', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180013', '学费收缴与开票', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180014', '退费流程办理', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180015', '校区物资管理', '[]', 'SKILL', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180016', '教学服务回访', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180017', '学员档案管理', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180018', '家校联系群维护', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180019', '多校区数据汇总', '[]', 'SKILL', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180020', '教室安全巡查', '[]', 'METHOD', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('EXP180021', '有教务系统使用经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求明确要求教务系统或排课系统使用经验"}', '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180022', '教务台账与周报', '[]', 'SKILL', NULL, '["JC-8SD5RXRYI"]', 'LLM_GEN', 'SK180002', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180006 课表编排与调课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180007 教室与场地调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180008 学员签到与考勤管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180009 缺课补课安排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180010 教材讲义发放管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180011 学员请假与休学处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180012 考试考务组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180013 学费收缴与开票 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180014 退费流程办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180015 校区物资管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180016 教学服务回访 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180017 学员档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180018 家校联系群维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180019 多校区数据汇总 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180020 教室安全巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180021 有教务系统使用经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180022 教务台账与周报 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 教务（职位码: JC-FCQU09D6Y）| 2026-11-29 | 编码区间 MED180023~EXP180032 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180023', '教材讲义征订', '[]', 'METHOD', NULL, '["JC-FCQU09D6Y"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180024', '学籍信息维护', '[]', 'METHOD', NULL, '["JC-FCQU09D6Y"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180025', '毕业结业手续办理', '[]', 'METHOD', NULL, '["JC-FCQU09D6Y"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180026', '证书发放管理', '[]', 'METHOD', NULL, '["JC-FCQU09D6Y"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180027', '费用结算对账', '[]', 'SKILL', NULL, '["JC-FCQU09D6Y"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180028', '物资采购申领', '[]', 'METHOD', NULL, '["JC-FCQU09D6Y"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180029', '校历与教学计划维护', '[]', 'SKILL', NULL, '["JC-FCQU09D6Y"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180030', '值班与突发事件响应', '[]', 'METHOD', NULL, '["JC-FCQU09D6Y"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180031', '学籍异动审批跟进', '[]', 'METHOD', NULL, '["JC-FCQU09D6Y"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('EXP180032', '有多校区教务支持经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明多校区教务或总部教务经验"}', '["JC-FCQU09D6Y"]', 'LLM_GEN', 'SK180002', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180023 教材讲义征订 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180024 学籍信息维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180025 毕业结业手续办理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180026 证书发放管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180027 费用结算对账 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180028 物资采购申领 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180029 校历与教学计划维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180030 值班与突发事件响应 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180031 学籍异动审批跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180032 有多校区教务支持经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 教研专员（职位码: JC-1F6WHRN1AL）| 2026-11-29 | 编码区间 MED180033~SK180047 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 22条(新15+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180033', '说课与磨课', '[]', 'METHOD', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180034', '听课评课', '[]', 'METHOD', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180035', '试卷审核校对', '[]', 'METHOD', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180036', '题库建设与维护', '[]', 'SKILL', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180037', '讲义编写与修订', '[]', 'METHOD', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180038', '课程大纲修订', '[]', 'SKILL', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180039', '教研数据指标跟踪', '[]', 'SKILL', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180040', '教师集体备课组织', '[]', 'METHOD', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180041', '教学资源版权合规', '[]', 'SKILL', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180042', '新教师培训带教', '[]', 'METHOD', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('EXP180043', '有教研成果产出经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明教研成果或课程产出数量要求"}', '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180044', '教学观摩与记录分析', '[]', 'METHOD', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180045', '校本讲义体系梳理', '[]', 'SKILL', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180046', '教研例会纪要与跟进', '[]', 'SKILL', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180047', '学科素养研究', '[]', 'SKILL', NULL, '["JC-1F6WHRN1AL"]', 'LLM_GEN', 'SK180003', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180033 说课与磨课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180034 听课评课 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180035 试卷审核校对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180036 题库建设与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180037 讲义编写与修订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180038 课程大纲修订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180039 教研数据指标跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180040 教师集体备课组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180041 教学资源版权合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180042 新教师培训带教 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180043 有教研成果产出经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180044 教学观摩与记录分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180045 校本讲义体系梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180046 教研例会纪要与跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180047 学科素养研究 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 考研数学教研组长（职位码: JC-13ZQ9K735I）| 2026-11-29 | 编码区间 SK180048~SK180067 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180048', '考研数学大纲解读', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180049', '考研真题库建设', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180050', '高等数学专题课程设计', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180051', '线性代数概率课程设计', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180052', '考研命题趋势分析', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180053', '模拟卷与押题卷研发', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180054', '考研全程规划课程', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180055', '组内教师督导', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180056', '教研进度排期', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180057', '学员疑难答疑', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180058', '考研分数线研究', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180059', '择校择专业数据分析', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180060', '冲刺串讲课程设计', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180061', '考研资料版权管理', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180062', '直播大班课主讲', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('EXP180063', '有考研教学带组经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明考研数学教研或带组经验"}', '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180064', '考研数学题型拆解', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180065', '三轮复习课程体系设计', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180066', '组内新教师培养', '[]', 'METHOD', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180067', '学术前沿与教材更新跟踪', '[]', 'SKILL', NULL, '["JC-13ZQ9K735I"]', 'LLM_GEN', 'SK180003', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180048 考研数学大纲解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180049 考研真题库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180050 高等数学专题课程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180051 线性代数概率课程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180052 考研命题趋势分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180053 模拟卷与押题卷研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180054 考研全程规划课程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180055 组内教师督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180056 教研进度排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180057 学员疑难答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180058 考研分数线研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180059 择校择专业数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180060 冲刺串讲课程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180061 考研资料版权管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180062 直播大班课主讲 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180063 有考研教学带组经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180064 考研数学题型拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180065 三轮复习课程体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180066 组内新教师培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180067 学术前沿与教材更新跟踪 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 教学培训主管（职位码: JC-77OJ3FDNP）| 2026-11-29 | 编码区间 MED180068~SK180086 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180068', '新教师入职培训', '[]', 'METHOD', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180069', '教师认证与考核', '[]', 'SKILL', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180070', '师资培训课程设计', '[]', 'SKILL', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180071', '教学质量督导', '[]', 'SKILL', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180072', '教学事故处理', '[]', 'METHOD', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180073', '教学标准化手册', '[]', 'SKILL', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180074', '师资梯队建设', '[]', 'SKILL', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180075', '教师排课负荷管理', '[]', 'SKILL', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180076', '教学竞赛组织', '[]', 'METHOD', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180077', '教学投诉处理', '[]', 'METHOD', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180078', '教师普通话与表达训练', '[]', 'METHOD', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180079', '板书与教态规范训练', '[]', 'METHOD', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('EXP180080', '有教师培训体系搭建经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明教师培训体系或师训经验"}', '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180081', '师训课件开发', '[]', 'METHOD', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180082', '教师等级评定体系', '[]', 'SKILL', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180083', '教师排班表审核', '[]', 'SKILL', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('MED180084', '公开课组织与评估', '[]', 'METHOD', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180085', '师训档案管理', '[]', 'SKILL', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL),
  ('SK180086', '教学案例库建设', '[]', 'SKILL', NULL, '["JC-77OJ3FDNP"]', 'LLM_GEN', 'SK180003', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180068 新教师入职培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180069 教师认证与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180070 师资培训课程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180071 教学质量督导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180072 教学事故处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180073 教学标准化手册 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180074 师资梯队建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180075 教师排课负荷管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180076 教学竞赛组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180077 教学投诉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180078 教师普通话与表达训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180079 板书与教态规范训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180080 有教师培训体系搭建经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180081 师训课件开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180082 教师等级评定体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180083 教师排班表审核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180084 公开课组织与评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180085 师训档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180086 教学案例库建设 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 分校区校长（职位码: JC-1NDR93C322）| 2026-11-29 | 编码区间 SK180087~SK180105 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180087', '校区经营目标管理', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180088', '招生业绩管理', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180089', '校区成本控制', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180090', '师资招聘与配置', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180091', '家长满意度管理', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180092', '续费率与转介绍管理', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180093', '校区安全与消防管理', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180094', '危机事件处置', '[]', 'METHOD', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180095', '团队绩效考核', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180096', '校区例会与文化建设', '[]', 'METHOD', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180097', '市场动态跟踪', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180098', '证照年审与合规', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180099', '跨校区协同', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180100', '招生渠道拓展', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('EXP180101', '有校区经营达标经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明校区业绩或营收达标经验"}', '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180102', '校区盈亏测算', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180103', '员工激励与谈心', '[]', 'METHOD', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180104', '招生淡旺季策略', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180105', '兼职教师管理', '[]', 'SKILL', NULL, '["JC-1NDR93C322"]', 'LLM_GEN', 'SK180002', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180087 校区经营目标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180088 招生业绩管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180089 校区成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180090 师资招聘与配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180091 家长满意度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180092 续费率与转介绍管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180093 校区安全与消防管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180094 危机事件处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180095 团队绩效考核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180096 校区例会与文化建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180097 市场动态跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180098 证照年审与合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180099 跨校区协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180100 招生渠道拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180101 有校区经营达标经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180102 校区盈亏测算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180103 员工激励与谈心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180104 招生淡旺季策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180105 兼职教师管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 店长/校长（职位码: JC-3XW0X1MW1）| 2026-11-29 | 编码区间 SK180106~SK180124 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180106', '业绩目标拆解', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180107', '招生活动策划执行', '[]', 'METHOD', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180108', '员工排班管理', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180109', '客诉处理与安抚', '[]', 'METHOD', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180110', '会员续费管理', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180111', '校区环境卫生管理', '[]', 'METHOD', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180112', '异议与退费谈判', '[]', 'METHOD', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180113', '市场地推组织', '[]', 'METHOD', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180114', '社群运营维护', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180115', '财务对账与现金流', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180116', '证照合规管理', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180117', '团队激励与培训', '[]', 'METHOD', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180118', '开业筹备与选址评估', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180119', '异业合作资源拓展', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('EXP180120', '有单店盈利经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明单店盈利或业绩达标经验"}', '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180121', '教具与库存盘点', '[]', 'METHOD', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180122', '门店服务标准落地', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180123', '门店品牌形象维护', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180124', '周边社区关系维护', '[]', 'SKILL', NULL, '["JC-3XW0X1MW1"]', 'LLM_GEN', 'SK180002', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180106 业绩目标拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180107 招生活动策划执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180108 员工排班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180109 客诉处理与安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180110 会员续费管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180111 校区环境卫生管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180112 异议与退费谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180113 市场地推组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180114 社群运营维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180115 财务对账与现金流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180116 证照合规管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180117 团队激励与培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180118 开业筹备与选址评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180119 异业合作资源拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180120 有单店盈利经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180121 教具与库存盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180122 门店服务标准落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180123 门店品牌形象维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180124 周边社区关系维护 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 校区主管（职位码: JC-18V3O7JYV）| 2026-11-29 | 编码区间 SK180125~SK180139 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180125', '校区日常运营管理', '[]', 'SKILL', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180126', '教师排课协调', '[]', 'METHOD', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180127', '学员出勤跟踪', '[]', 'SKILL', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180128', '招生转化跟进', '[]', 'SKILL', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180129', '校区活动执行', '[]', 'METHOD', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180130', '教学用品采购', '[]', 'METHOD', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180131', '学员信息安全保护', '[]', 'SKILL', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180132', '突发事件上报处置', '[]', 'METHOD', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180133', '数据日报与周报', '[]', 'SKILL', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('EXP180134', '有校区管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明校区或门店管理经验"}', '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180135', '助理团队带教', '[]', 'METHOD', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180136', '校区例会组织', '[]', 'METHOD', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180137', '学员接送秩序管理', '[]', 'METHOD', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('MED180138', '校区宣传物料布置', '[]', 'METHOD', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL),
  ('SK180139', '外部检查迎检准备', '[]', 'SKILL', NULL, '["JC-18V3O7JYV"]', 'LLM_GEN', 'SK180002', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180125 校区日常运营管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180126 教师排课协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180127 学员出勤跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180128 招生转化跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180129 校区活动执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180130 教学用品采购 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180131 学员信息安全保护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180132 突发事件上报处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180133 数据日报与周报 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180134 有校区管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180135 助理团队带教 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180136 校区例会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180137 学员接送秩序管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180138 校区宣传物料布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180139 外部检查迎检准备 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 学管师（职位码: JC-NS3LJWA6C）| 2026-11-29 | 编码区间 MED180140~MED180152 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180140', '学习计划制定', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180141', '作业督促与检查', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180142', '出勤与课时提醒', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180143', '家长定期反馈', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180144', '学生心理疏导激励', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180145', '考试节点提醒服务', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180146', '投诉安抚与处理', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180147', '阶段性学情报告', '[]', 'SKILL', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180148', '课时消耗跟踪', '[]', 'SKILL', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('EXP180149', '有学管续班率经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明续班率或满班率指标经验"}', '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180150', '学管服务流程标准化', '[]', 'SKILL', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180151', '学员结课归档', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180152', '晚自习陪读管理', '[]', 'METHOD', NULL, '["JC-NS3LJWA6C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180140 学习计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180141 作业督促与检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180142 出勤与课时提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180143 家长定期反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180144 学生心理疏导激励 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180145 考试节点提醒服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180146 投诉安抚与处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180147 阶段性学情报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180148 课时消耗跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180149 有学管续班率经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180150 学管服务流程标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180151 学员结课归档 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180152 晚自习陪读管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 英语学习学管师（职位码: JC-11JPNY7PXQ）| 2026-11-29 | 编码区间 MED180153~SK180168 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180153', '英语词汇打卡督导', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180154', '口语跟读练习督促', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180155', '单词记忆方法指导', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180156', '听力磨耳朵任务布置', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180157', '阶段测评组织', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180158', '家长学习反馈', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180159', '英语学习习惯养成', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180160', '错词本管理与复盘', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('EXP180161', '有英语学管经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明英语学管或英语督学经验"}', '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180162', '英语分级阅读指导', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180163', '口语发音纠音建议', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180164', '学习数据看板解读', '[]', 'SKILL', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180165', '测评报告解读', '[]', 'SKILL', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180166', '自然拼读巩固指导', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180167', '英语角活动组织', '[]', 'METHOD', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180168', '原版听力资源推荐', '[]', 'SKILL', NULL, '["JC-11JPNY7PXQ"]', 'LLM_GEN', 'SK180004', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180153 英语词汇打卡督导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180154 口语跟读练习督促 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180155 单词记忆方法指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180156 听力磨耳朵任务布置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180157 阶段测评组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180158 家长学习反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180159 英语学习习惯养成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180160 错词本管理与复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180161 有英语学管经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180162 英语分级阅读指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180163 口语发音纠音建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180164 学习数据看板解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180165 测评报告解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180166 自然拼读巩固指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180167 英语角活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180168 原版听力资源推荐 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 四六级学管师（职位码: JC-19YENRO14H）| 2026-11-29 | 编码区间 SK180169~SK180186 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180169', '四六级报考指导', '[]', 'SKILL', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180170', '备考计划制定', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180171', '真题练习督学', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180172', '词汇听力打卡管理', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180173', '写作批改反馈', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180174', '考前心理疏导', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180175', '准考证与考务提醒', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180176', '成绩查询服务', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180177', '续报考研课程引导', '[]', 'SKILL', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180178', '刷题进度跟踪', '[]', 'SKILL', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('EXP180179', '有四六级督学经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明四六级或考研督学经验"}', '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180180', '四级听力技巧辅导', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180181', '六级阅读提速辅导', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180182', '翻译题评分标准讲解', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180183', '考试报名信息核对', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180184', '六级词汇串讲督导', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180185', '四级写作模板训练', '[]', 'METHOD', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180186', '成绩单补办指引', '[]', 'SKILL', NULL, '["JC-19YENRO14H"]', 'LLM_GEN', 'SK180004', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180169 四六级报考指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180170 备考计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180171 真题练习督学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180172 词汇听力打卡管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180173 写作批改反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180174 考前心理疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180175 准考证与考务提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180176 成绩查询服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180177 续报考研课程引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180178 刷题进度跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180179 有四六级督学经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180180 四级听力技巧辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180181 六级阅读提速辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180182 翻译题评分标准讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180183 考试报名信息核对 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180184 六级词汇串讲督导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180185 四级写作模板训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180186 成绩单补办指引 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 中学学习管理师（职位码: JC-15GHLXWL9C）| 2026-11-29 | 编码区间 MED180187~MED180200 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180187', '作业批改跟进', '[]', 'METHOD', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180188', '错题归档管理', '[]', 'METHOD', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180189', '考试成绩追踪分析', '[]', 'SKILL', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180190', '课时排期协调', '[]', 'SKILL', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180191', '中高考节点管理', '[]', 'SKILL', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180192', '个性化提分方案', '[]', 'SKILL', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180193', '考试焦虑疏导', '[]', 'METHOD', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('EXP180194', '有中学学管经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明中学学管或个性化教育经验"}', '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180195', '偏科矫正方案', '[]', 'SKILL', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180196', '志愿填报基础咨询', '[]', 'SKILL', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180197', '学习机使用督导', '[]', 'METHOD', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180198', '教材版本适配跟进', '[]', 'SKILL', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180199', '晚自习答疑值守', '[]', 'METHOD', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180200', '月考复盘会议组织', '[]', 'METHOD', NULL, '["JC-15GHLXWL9C"]', 'LLM_GEN', 'SK180004', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180187 作业批改跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180188 错题归档管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180189 考试成绩追踪分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180190 课时排期协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180191 中高考节点管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180192 个性化提分方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180193 考试焦虑疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180194 有中学学管经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180195 偏科矫正方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180196 志愿填报基础咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180197 学习机使用督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180198 教材版本适配跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180199 晚自习答疑值守 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180200 月考复盘会议组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 辅导老师（职位码: JC-2L5VSSNX1V）| 2026-11-29 | 编码区间 MED180201~MED180210 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED180201', '课堂纪律管理', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180202', '课后巩固练习布置', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180203', '阶段测试讲解', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180204', '学习习惯培养', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('EXP180205', '有班课辅导经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明班课或在线辅导经验"}', '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180206', '双师课堂辅助带班', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('SK180207', '答疑群运营', '[]', 'SKILL', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180208', '课堂拍照反馈', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180209', '晚自习值班辅导', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK180004', 3, 2, NULL),
  ('MED180210', '家长开放日协助', '[]', 'METHOD', NULL, '["JC-2L5VSSNX1V"]', 'LLM_GEN', 'SK180004', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED180201 课堂纪律管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180202 课后巩固练习布置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180203 阶段测试讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180204 学习习惯培养 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180205 有班课辅导经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180206 双师课堂辅助带班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180207 答疑群运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180208 课堂拍照反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180209 晚自习值班辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180210 家长开放日协助 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 课程顾问[电销+面销]（职位码: JC-11Q69GXKXQ）| 2026-11-29 | 编码区间 SK180211~SK180226 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 22条(新16+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180211', '电销名单管理', '[]', 'SKILL', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180212', '电话邀约话术', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180213', '到访接待流程', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180214', '需求诊断与挖掘', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180215', '课程方案讲解', '[]', 'SKILL', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180216', '学费报价与优惠申请', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180217', '异议处理与促单', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180218', '签单与合同签订', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('TOL180219', '客户信息录入CRM', '[]', 'TOOL', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180220', '招生业绩复盘', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('EXP180221', '有电销面销成单经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明电销或面销成单业绩"}', '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180222', '竞对课程对比话术', '[]', 'SKILL', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180223', '退费挽单沟通', '[]', 'METHOD', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180224', '招生渠道维护', '[]', 'SKILL', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180225', '意向分级管理', '[]', 'SKILL', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180226', '成交数据日报', '[]', 'SKILL', NULL, '["JC-11Q69GXKXQ"]', 'LLM_GEN', 'SK180005', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180211 电销名单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180212 电话邀约话术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180213 到访接待流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180214 需求诊断与挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180215 课程方案讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180216 学费报价与优惠申请 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180217 异议处理与促单 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180218 签单与合同签订 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL180219 客户信息录入CRM | LLM_GEN 待人工补充来源
-- [REVIEW] MED180220 招生业绩复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180221 有电销面销成单经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180222 竞对课程对比话术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180223 退费挽单沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180224 招生渠道维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180225 意向分级管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180226 成交数据日报 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 学业规划师(招生顾问)（职位码: JC-151QAVH6LU）| 2026-11-29 | 编码区间 SK180227~MED180244 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180227', '学情测评解读', '[]', 'SKILL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180228', '升学路径规划', '[]', 'SKILL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180229', '择校策略分析', '[]', 'SKILL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180230', '学业目标设定', '[]', 'METHOD', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180231', '课程组合方案设计', '[]', 'SKILL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180232', '中考政策解读', '[]', 'SKILL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180233', '家庭教育沟通指导', '[]', 'METHOD', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180234', '规划方案宣讲', '[]', 'SKILL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180235', '家长群讲座主讲', '[]', 'METHOD', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180236', '定期规划复盘调整', '[]', 'METHOD', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180237', '升学数据研究', '[]', 'SKILL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('EXP180238', '有升学规划案例经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明学业规划或升学规划案例"}', '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180239', '多元升学路径讲解', '[]', 'SKILL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180240', '家庭教育指导方案', '[]', 'SKILL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('TOL180241', '测评量表使用', '[]', 'TOOL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('TOL180242', '生涯测评工具应用', '[]', 'TOOL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180243', '升学时间轴管理', '[]', 'SKILL', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180244', '家长决策会议组织', '[]', 'METHOD', NULL, '["JC-151QAVH6LU"]', 'LLM_GEN', 'SK180005', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180227 学情测评解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180228 升学路径规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180229 择校策略分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180230 学业目标设定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180231 课程组合方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180232 中考政策解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180233 家庭教育沟通指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180234 规划方案宣讲 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180235 家长群讲座主讲 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180236 定期规划复盘调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180237 升学数据研究 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180238 有升学规划案例经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180239 多元升学路径讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180240 家庭教育指导方案 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL180241 测评量表使用 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL180242 生涯测评工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180243 升学时间轴管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180244 家长决策会议组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-062 教育培训 × 职位 升学指导老师（职位码: JC-1D7AKTLMNV）| 2026-11-29 | 编码区间 SK180245~MED180262 | 来源清单 [994000001] 校外培训行政处罚暂行办法 | 司法部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202401/t20240109_493135.html [994000002] 关于规范校外培训机构发展的意见(国办发2018-80号) | 国务院办公厅 | http://www.moe.gov.cn/jyb_xxgk/moe_1777/moe_1778/201808/t20180822_345833.html [994000003] 中华人民共和国教师法 | 全国人大常委会 | http://www.moe.gov.cn/jyb_sjzl/sjzl_zcfg/zcfg_jyfl/tnull_1314.html | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK180245', '升学政策研究', '[]', 'SKILL', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180246', '综合素质评价指导', '[]', 'SKILL', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180247', '强基计划与综评申报', '[]', 'SKILL', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180248', '简历与文书指导', '[]', 'METHOD', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180249', '招生简章解读', '[]', 'SKILL', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180250', '分数线与位次分析', '[]', 'SKILL', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180251', '一对一升学咨询', '[]', 'METHOD', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180252', '家长决策沟通', '[]', 'METHOD', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180253', '升学数据档案管理', '[]', 'SKILL', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180254', '生涯规划启蒙', '[]', 'SKILL', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180255', '专业选择分析', '[]', 'SKILL', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('EXP180256', '有升学指导成功案例经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明升学指导成功案例"}', '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180257', '升学讲座课件制作', '[]', 'METHOD', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180258', '志愿表单审核', '[]', 'METHOD', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180259', '录取结果跟踪', '[]', 'METHOD', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('SK180260', '综评档案整理指导', '[]', 'SKILL', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180261', '复试模拟面试官', '[]', 'METHOD', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL),
  ('MED180262', '录取通知书核对发放', '[]', 'METHOD', NULL, '["JC-1D7AKTLMNV"]', 'LLM_GEN', 'SK180005', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK180245 升学政策研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180246 综合素质评价指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180247 强基计划与综评申报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180248 简历与文书指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180249 招生简章解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180250 分数线与位次分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180251 一对一升学咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180252 家长决策沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180253 升学数据档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180254 生涯规划启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180255 专业选择分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP180256 有升学指导成功案例经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180257 升学讲座课件制作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180258 志愿表单审核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180259 录取结果跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK180260 综评档案整理指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180261 复试模拟面试官 | LLM_GEN 待人工补充来源
-- [REVIEW] MED180262 录取通知书核对发放 | LLM_GEN 待人工补充来源
