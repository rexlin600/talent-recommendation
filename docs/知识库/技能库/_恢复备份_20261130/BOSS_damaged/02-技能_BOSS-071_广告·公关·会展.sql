-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-071 广告·公关·会展 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK181990~SK181993 | 来源清单 | 覆盖: 4个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181990', '广告公关会展行业技能域', '[]', 'SKILL', NULL, '["JC-259HEGO6K2", "JC-12VZ27WKZH", "JC-2NUF0VKEPF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK181991', '会展与会务技能域', '[]', 'SKILL', NULL, '["JC-259HEGO6K2", "JC-DJBCQX0AZ", "JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181990', 2, 2, NULL),
  ('SK181992', '公关传播技能域', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH", "JC-1B7293U2W1", "JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181990', 2, 2, NULL),
  ('SK181993', '广告经营与创意技能域', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF", "JC-CU9HNDWL5", "JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181990', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK181990 广告公关会展行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181991 会展与会务技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181992 公关传播技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181993 广告经营与创意技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 展览展示经理（职位码: JC-259HEGO6K2）| 2026-11-29 | 编码区间 SK181994~SK182013 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181994', '展位设计需求统筹', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK181995', '展厅动线规划', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK181996', '搭建供应商招标比价', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK181997', '施工进度与安全监管', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK181998', '展陈内容策划', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK181999', '多媒体展项集成', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182000', '展品运输与保险', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182001', '撤展与资产回收', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182002', '消防报审配合', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182003', '效果图与施工图审核', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182004', '材料环保合规把关', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182005', '展台互动装置选型', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182006', '客户需求解读提案', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182007', '项目成本核算', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('EXP182008', '有展览展示经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明展台展厅设计或搭建管理经验"}', '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182009', '现场搭建验收交接', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182010', '灯光与导视系统统筹', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182011', '展期运维值守安排', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182012', '环保展台 recyclable 方案', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182013', '施工合同与结算管理', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181994 展位设计需求统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181995 展厅动线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181996 搭建供应商招标比价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181997 施工进度与安全监管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181998 展陈内容策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181999 多媒体展项集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182000 展品运输与保险 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182001 撤展与资产回收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182002 消防报审配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182003 效果图与施工图审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182004 材料环保合规把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182005 展台互动装置选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182006 客户需求解读提案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182007 项目成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182008 有展览展示经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182009 现场搭建验收交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182010 灯光与导视系统统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182011 展期运维值守安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182012 环保展台 recyclable 方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182013 施工合同与结算管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 展会活动策划执行（职位码: JC-DJBCQX0AZ）| 2026-11-29 | 编码区间 SK182014~SK182021 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182014', '展会活动方案撰写', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182015', '嘉宾邀约与接待', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182016', '同期论坛组织', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182017', '观众引流活动设计', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182018', '展商活动排期协调', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182019', '媒体开放日组织', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182020', '互动打卡装置运营', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182021', '观众问卷与满意度调研', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182014 展会活动方案撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182015 嘉宾邀约与接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182016 同期论坛组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182017 观众引流活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182018 展商活动排期协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182019 媒体开放日组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182020 互动打卡装置运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182021 观众问卷与满意度调研 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 展会运营专员（职位码: JC-KUR3YU0SD）| 2026-11-29 | 编码区间 SK182022~SK182041 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182022', '展商招展电话邀约', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182023', '展位销售合同跟进', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182024', '展商手册编制', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182025', '参展商服务对接', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182026', '观众预登记运营', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182027', '门票与证件管理', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182028', '展期数据统计', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182029', '展商满意度回访', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182030', '观众短信与邮件触达', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('TOL182031', '展会官网与小程序维护', '[]', 'TOOL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182032', '展会地图与导览更新', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182033', '现场咨询台值守', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182034', '人流监测与疏导', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182035', '投诉受理与跟进', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('EXP182036', '有展会运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明展会招展或现场运营经验"}', '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182037', '合作媒体置换对接', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182038', '展商证审核发放', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182039', '闭展数据报告', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182040', '展会档期规划协助', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182041', '异地巡展支持', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182022 展商招展电话邀约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182023 展位销售合同跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182024 展商手册编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182025 参展商服务对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182026 观众预登记运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182027 门票与证件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182028 展期数据统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182029 展商满意度回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182030 观众短信与邮件触达 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182031 展会官网与小程序维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182032 展会地图与导览更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182033 现场咨询台值守 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182034 人流监测与疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182035 投诉受理与跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182036 有展会运营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182037 合作媒体置换对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182038 展商证审核发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182039 闭展数据报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182040 展会档期规划协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182041 异地巡展支持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 会议服务员（职位码: JC-2NNISC0CQ7）| 2026-11-29 | 编码区间 SK182042~SK182061 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182042', '会场布置与桌型摆台', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182043', '会议物料准备', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182044', '茶歇服务执行', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182045', '签到与引导服务', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182046', '音响话筒调试配合', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182047', '投影与翻页笔检查', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182048', '会议中续水与巡场', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182049', '临时需求响应', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182050', '会场卫生整理', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182051', '会后撤场复原', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182052', '贵宾接待礼仪', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182053', '会议禁令与保密配合', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182054', '常见设备故障上报', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182055', '席位卡与指示牌摆放', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('EXP182056', '有会议服务经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明会议宴会服务经验"}', '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182057', '对讲与领班联动', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182058', '会议用餐安排配合', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182059', '紧急疏散通道熟悉', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182060', '失物登记与归还', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182061', '客户结账单据核对', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182042 会场布置与桌型摆台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182043 会议物料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182044 茶歇服务执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182045 签到与引导服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182046 音响话筒调试配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182047 投影与翻页笔检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182048 会议中续水与巡场 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182049 临时需求响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182050 会场卫生整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182051 会后撤场复原 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182052 贵宾接待礼仪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182053 会议禁令与保密配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182054 常见设备故障上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182055 席位卡与指示牌摆放 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182056 有会议服务经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182057 对讲与领班联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182058 会议用餐安排配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182059 紧急疏散通道熟悉 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182060 失物登记与归还 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182061 客户结账单据核对 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 IP线下活动执行（职位码: JC-1LYQOVCFCA）| 2026-11-29 | 编码区间 SK182062~SK182081 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182062', 'IP活动方案执行细化', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182063', '粉丝活动排队动线设计', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182064', '周边商品售卖管理', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182065', '限定品发放规则执行', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182066', '黄牛与代拍防控', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182067', '现场氛围布置执行', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182068', '玩家社群通知同步', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182069', 'Coser与嘉宾管理', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182070', '合影环节组织', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182071', '安保与人数管控', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182072', '舆情与差评应对', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182073', '活动物资清点回收', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182074', '现场直播与二创授权', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182075', '活动安全告知广播', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('EXP182076', '有IP线下活动经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明IP快闪或游戏线下活动经验"}', '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182077', '未成年观众陪同规则', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182078', '排队中暑等应急处置', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182079', '场地消防合规检查', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182080', '活动照片直播回传', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182081', '复购与下次活动预告', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182062 IP活动方案执行细化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182063 粉丝活动排队动线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182064 周边商品售卖管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182065 限定品发放规则执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182066 黄牛与代拍防控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182067 现场氛围布置执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182068 玩家社群通知同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182069 Coser与嘉宾管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182070 合影环节组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182071 安保与人数管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182072 舆情与差评应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182073 活动物资清点回收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182074 现场直播与二创授权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182075 活动安全告知广播 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182076 有IP线下活动经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182077 未成年观众陪同规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182078 排队中暑等应急处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182079 场地消防合规检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182080 活动照片直播回传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182081 复购与下次活动预告 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 公关策划经理（职位码: JC-12VZ27WKZH）| 2026-11-29 | 编码区间 SK182082~SK182088 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182082', '年度公关规划', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182083', '发布会现场统筹', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182084', '奖项申报管理', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182085', '跨界联名传播评估', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('EXP182086', '有公关策划管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明公关策划或团队管理经验"}', '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182087', 'ESG与社会责任传播', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182088', '乙方供应商管理', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182082 年度公关规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182083 发布会现场统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182084 奖项申报管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182085 跨界联名传播评估 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182086 有公关策划管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182087 ESG与社会责任传播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182088 乙方供应商管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 品牌公关经理（职位码: JC-1B7293U2W1）| 2026-11-29 | 编码区间 SK182089~SK182100 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182089', '发言人培训', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182090', '高管形象与访谈管理', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182091', '品牌联名传播评估', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182092', '公司里程碑传播策划', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182093', '行业白皮书发布组织', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182094', '政府与协会关系协调', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('EXP182095', '有品牌公关经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明品牌公关或公关管理经验"}', '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182096', '企业文化对外输出', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182097', '跨部门信息核实机制', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182098', '境外媒体传播协调', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182099', '品牌声誉基线调研', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182100', '年度传播预算编制', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182089 发言人培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182090 高管形象与访谈管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182091 品牌联名传播评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182092 公司里程碑传播策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182093 行业白皮书发布组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182094 政府与协会关系协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182095 有品牌公关经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182096 企业文化对外输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182097 跨部门信息核实机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182098 境外媒体传播协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182099 品牌声誉基线调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182100 年度传播预算编制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 公关关系专员（职位码: JC-ZHV0XKGPQ）| 2026-11-29 | 编码区间 SK182101~SK182118 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182101', '媒体名单维护更新', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182102', '剪报与舆情日报整理', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182103', '发布会会务支持', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182104', '媒体礼品与资料寄送', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182105', '记者节等关系维护活动', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182106', '传播数据周报', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182107', '新媒体账号辅助运营', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182108', '活动签到与接待执行', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182109', '图片视频素材归档', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182110', '翻译资料校对协助', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('EXP182111', '有公关专员经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明公关专员或媒介执行经验"}', '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182112', '跨部门素材催收', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182113', '专访提纲初拟', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182114', '媒体数据库录入', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182115', '舆情预警上报', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182116', '线下沙龙执行支持', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182117', '媒体见面会执行协助', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182118', '传播素材云盘管理', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182101 媒体名单维护更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182102 剪报与舆情日报整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182103 发布会会务支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182104 媒体礼品与资料寄送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182105 记者节等关系维护活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182106 传播数据周报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182107 新媒体账号辅助运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182108 活动签到与接待执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182109 图片视频素材归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182110 翻译资料校对协助 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182111 有公关专员经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182112 跨部门素材催收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182113 专访提纲初拟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182114 媒体数据库录入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182115 舆情预警上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182116 线下沙龙执行支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182117 媒体见面会执行协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182118 传播素材云盘管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 媒体公关专员（职位码: JC-25EP0Q0BE9）| 2026-11-29 | 编码区间 SK182119~SK182131 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182119', '专访安排与陪同', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182120', '媒体问答口径整理', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182121', '媒体测评送样跟进', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182122', 'KOL合作对接', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182123', '短视频平台公关触达', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182124', '垂类KOL档期库维护', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182125', '测评数据回收整理', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('EXP182126', '有媒体公关经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明媒体关系或公关传播经验"}', '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182127', '财经科技垂类媒体维护', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182128', '发布会媒体席位安排', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182129', '媒体群运营维护', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182130', '专访复盘纪要输出', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182131', '媒体合作置换谈判', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182119 专访安排与陪同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182120 媒体问答口径整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182121 媒体测评送样跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182122 KOL合作对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182123 短视频平台公关触达 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182124 垂类KOL档期库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182125 测评数据回收整理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182126 有媒体公关经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182127 财经科技垂类媒体维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182128 发布会媒体席位安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182129 媒体群运营维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182130 专访复盘纪要输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182131 媒体合作置换谈判 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 公关活动经理（职位码: JC-2EPSVRLJI）| 2026-11-29 | 编码区间 SK182132~SK182138 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182132', '快闪店与路演执行', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182133', '活动传播预热规划', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('EXP182134', '有公关活动经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明公关活动或发布会执行经验"}', '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182135', '活动直播统筹', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182136', '互动装置与签到系统', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182137', '跨城多地同步执行', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182138', '安保与医疗报备', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182132 快闪店与路演执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182133 活动传播预热规划 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182134 有公关活动经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182135 活动直播统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182136 互动装置与签到系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182137 跨城多地同步执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182138 安保与医疗报备 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 公关舆情经理（职位码: JC-2OJIDO3SYD）| 2026-11-29 | 编码区间 SK182139~SK182156 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182139', '舆情预警分级机制', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182140', '负面回应口径制定', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182141', '声明稿撰写发布', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182142', '舆情日报周报', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182143', '溯源与造谣取证', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182144', '平台投诉与删帖申请', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182145', '危机复盘与整改跟踪', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182146', '高管媒体应对培训', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182147', '竞品舆情对标分析', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182148', '搜索坏词优化监测', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('TOL182149', '舆情工具配置', '[]', 'TOOL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182150', '重大节点值守排班', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('EXP182151', '有舆情管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明舆情监测或危机公关经验"}', '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182152', '法务联动处理流程', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182153', '客服话术联动同步', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182154', 'KOL辟谣合作', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182155', '境外舆情监测覆盖', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182156', '危机演习出题与评估', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182139 舆情预警分级机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182140 负面回应口径制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182141 声明稿撰写发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182142 舆情日报周报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182143 溯源与造谣取证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182144 平台投诉与删帖申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182145 危机复盘与整改跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182146 高管媒体应对培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182147 竞品舆情对标分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182148 搜索坏词优化监测 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182149 舆情工具配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182150 重大节点值守排班 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182151 有舆情管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182152 法务联动处理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182153 客服话术联动同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182154 KOL辟谣合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182155 境外舆情监测覆盖 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182156 危机演习出题与评估 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 公关文案内容策划（职位码: JC-UR5V2GFG2）| 2026-11-29 | 编码区间 SK182157~SK182174 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182157', '品牌故事撰写', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182158', '领导致辞与发言稿', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182159', '社媒文案策划', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182160', '活动主题创意命名', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182161', '白皮书与报告撰写', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182162', '海报与H5文案', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182163', '视频脚本撰写', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182164', '专访提纲拟定', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182165', '内容合规与广告法审核', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182166', '多语气风格切换把控', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182167', '案例包装与客户证言', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182168', '节日节气热点日历规划', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('EXP182169', '有公关文案经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明公关文案或品牌内容经验"}', '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182170', '英文新闻稿撰写', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('MED182171', '媒体投放标题A/B测试', '[]', 'METHOD', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182172', '内容中台素材库维护', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182173', '高层金句提炼整理', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182174', '排版视觉与文案协同', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182157 品牌故事撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182158 领导致辞与发言稿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182159 社媒文案策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182160 活动主题创意命名 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182161 白皮书与报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182162 海报与H5文案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182163 视频脚本撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182164 专访提纲拟定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182165 内容合规与广告法审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182166 多语气风格切换把控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182167 案例包装与客户证言 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182168 节日节气热点日历规划 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182169 有公关文案经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182170 英文新闻稿撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED182171 媒体投放标题A/B测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182172 内容中台素材库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182173 高层金句提炼整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182174 排版视觉与文案协同 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 广告销售经理（职位码: JC-2NUF0VKEPF）| 2026-11-29 | 编码区间 SK182175~SK182193 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182175', '广告产品讲解与提案', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182176', '客户开拓与拜访', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182177', '行业客户挖掘', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182178', '刊例报价与折扣申请', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182179', '合同签订与回款跟进', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182180', '投放效果跟进解读', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182181', '续单与增投推进', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182182', '代理商渠道管理', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182183', '比稿与方案竞争', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182184', '客户档期与排期锁定', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182185', '跨部门排期协调', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182186', '客情维护与节日触达', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182187', '销售目标拆解达成', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('EXP182188', '有广告销售经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明广告媒体销售业绩经验"}', '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182189', '行业案例库整理', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182190', '新品上架快速学习', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182191', '回款风险预警上报', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182192', '展会与客户答谢会参与', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182193', '发票与结算单据核对', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182175 广告产品讲解与提案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182176 客户开拓与拜访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182177 行业客户挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182178 刊例报价与折扣申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182179 合同签订与回款跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182180 投放效果跟进解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182181 续单与增投推进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182182 代理商渠道管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182183 比稿与方案竞争 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182184 客户档期与排期锁定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182185 跨部门排期协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182186 客情维护与节日触达 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182187 销售目标拆解达成 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182188 有广告销售经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182189 行业案例库整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182190 新品上架快速学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182191 回款风险预警上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182192 展会与客户答谢会参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182193 发票与结算单据核对 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 视频广告设计师（职位码: JC-CU9HNDWL5）| 2026-11-29 | 编码区间 SK182194~SK182213 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182194', '视频广告创意脚本', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182195', '分镜与故事板绘制', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182196', '三维产品动画制作', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182197', '动效包装设计', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182198', '实拍素材合成', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182199', '多版本时长适配剪辑', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182200', '品牌规范视觉落地', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182201', '投放平台规格适配', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182202', '字幕与音效制作', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182203', '渲染输出与交付', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182204', '客户修改意见消化', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182205', '素材版权合规确认', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('TOL182206', 'AI生成素材辅助', '[]', 'TOOL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182207', '竞品广告风格研究', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('EXP182208', '有视频广告设计经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明视频广告或三维动效经验"}', '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182209', '三维建模贴图灯光', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('TOL182210', '剪辑软件与合成软件运用', '[]', 'TOOL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182211', '渲染农场任务管理', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182212', '模型资产库管理', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182213', '效果数据反馈优化改稿', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182194 视频广告创意脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182195 分镜与故事板绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182196 三维产品动画制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182197 动效包装设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182198 实拍素材合成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182199 多版本时长适配剪辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182200 品牌规范视觉落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182201 投放平台规格适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182202 字幕与音效制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182203 渲染输出与交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182204 客户修改意见消化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182205 素材版权合规确认 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182206 AI生成素材辅助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182207 竞品广告风格研究 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182208 有视频广告设计经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182209 三维建模贴图灯光 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182210 剪辑软件与合成软件运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182211 渲染农场任务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182212 模型资产库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182213 效果数据反馈优化改稿 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 市场专员(渠道+活动执行方向)（职位码: JC-2FCQZ5K02D）| 2026-11-29 | 编码区间 SK182214~SK182224 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182214', '渠道商招募沟通', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182215', '渠道培训与宣导', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182216', '渠道返利政策执行', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182217', '竞品渠道动态监测', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182218', '渠道联合活动策划', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('EXP182219', '有市场渠道活动经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明渠道支持或活动执行经验"}', '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182220', '渠道商大会组织', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182221', '门店物料铺设巡检', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182222', '促销赠品库存管理', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182223', '报销与结算单据整理', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182224', '活动照片与小结输出', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182214 渠道商招募沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182215 渠道培训与宣导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182216 渠道返利政策执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182217 竞品渠道动态监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182218 渠道联合活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182219 有市场渠道活动经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182220 渠道商大会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182221 门店物料铺设巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182222 促销赠品库存管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182223 报销与结算单据整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182224 活动照片与小结输出 | LLM_GEN 待人工补充来源
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-071 广告·公关·会展 技能树 | 2026-11-29 | N8 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK180001~SK210000

-- =============================================================

-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK181990~SK181993 | 来源清单 | 覆盖: 4个(根+域) | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK181991', '会展与会务技能域', '[]', 'SKILL', NULL, '["JC-259HEGO6K2", "JC-DJBCQX0AZ", "JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181990', 2, 2, NULL),
  ('SK181992', '公关传播技能域', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH", "JC-1B7293U2W1", "JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181990', 2, 2, NULL),


COMMIT;
-- [REVIEW] SK181990 广告公关会展行业技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181991 会展与会务技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181992 公关传播技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181993 广告经营与创意技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 展览展示经理（职位码: JC-259HEGO6K2）| 2026-11-29 | 编码区间 SK181994~SK182013 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181994', '展位设计需求统筹', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK181995', '展厅动线规划', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


  ('SK181997', '施工进度与安全监管', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK181998', '展陈内容策划', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


  ('SK182000', '展品运输与保险', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182001', '撤展与资产回收', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


  ('SK182003', '效果图与施工图审核', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182004', '材料环保合规把关', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


  ('SK182006', '客户需求解读提案', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182007', '项目成本核算', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


  ('SK182009', '现场搭建验收交接', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182010', '灯光与导视系统统筹', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


  ('SK182012', '环保展台 recyclable 方案', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182013', '施工合同与结算管理', '[]', 'SKILL', NULL, '["JC-259HEGO6K2"]', 'LLM_GEN', 'SK181991', 3, 2, NULL)


-- [REVIEW] SK181994 展位设计需求统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181995 展厅动线规划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181997 施工进度与安全监管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181998 展陈内容策划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182000 展品运输与保险 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182001 撤展与资产回收 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182003 效果图与施工图审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182004 材料环保合规把关 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182005 展台互动装置选型 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182006 客户需求解读提案 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182007 项目成本核算 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182008 有展览展示经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182009 现场搭建验收交接 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182010 灯光与导视系统统筹 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182011 展期运维值守安排 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182012 环保展台 recyclable 方案 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182013 施工合同与结算管理 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 展会活动策划执行（职位码: JC-DJBCQX0AZ）| 2026-11-29 | 编码区间 SK182014~SK182021 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182014', '展会活动方案撰写', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182015', '嘉宾邀约与接待', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182016', '同期论坛组织', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182017', '观众引流活动设计', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182018', '展商活动排期协调', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182019', '媒体开放日组织', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182020', '互动打卡装置运营', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182021', '观众问卷与满意度调研', '[]', 'SKILL', NULL, '["JC-DJBCQX0AZ"]', 'LLM_GEN', 'SK181991', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182014 展会活动方案撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182015 嘉宾邀约与接待 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182016 同期论坛组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182018 展商活动排期协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182019 媒体开放日组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182021 观众问卷与满意度调研 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 展会运营专员（职位码: JC-KUR3YU0SD）| 2026-11-29 | 编码区间 SK182022~SK182041 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK182022', '展商招展电话邀约', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182023', '展位销售合同跟进', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182024', '展商手册编制', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182025', '参展商服务对接', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182026', '观众预登记运营', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182027', '门票与证件管理', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182028', '展期数据统计', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182029', '展商满意度回访', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182030', '观众短信与邮件触达', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('TOL182031', '展会官网与小程序维护', '[]', 'TOOL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182032', '展会地图与导览更新', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182033', '现场咨询台值守', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182034', '人流监测与疏导', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182035', '投诉受理与跟进', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('EXP182036', '有展会运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明展会招展或现场运营经验"}', '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182037', '合作媒体置换对接', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


  ('SK182039', '闭展数据报告', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182040', '展会档期规划协助', '[]', 'SKILL', NULL, '["JC-KUR3YU0SD"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK182022 展商招展电话邀约 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182024 展商手册编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182025 参展商服务对接 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182027 门票与证件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182028 展期数据统计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182030 观众短信与邮件触达 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182031 展会官网与小程序维护 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182033 现场咨询台值守 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182034 人流监测与疏导 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182036 有展会运营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182037 合作媒体置换对接 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182039 闭展数据报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182040 展会档期规划协助 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 会议服务员（职位码: JC-2NNISC0CQ7）| 2026-11-29 | 编码区间 SK182042~SK182061 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES

  ('SK182042', '会场布置与桌型摆台', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182043', '会议物料准备', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182044', '茶歇服务执行', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182045', '签到与引导服务', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182046', '音响话筒调试配合', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182047', '投影与翻页笔检查', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182048', '会议中续水与巡场', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182049', '临时需求响应', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182050', '会场卫生整理', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182051', '会后撤场复原', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182052', '贵宾接待礼仪', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182053', '会议禁令与保密配合', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182054', '常见设备故障上报', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182055', '席位卡与指示牌摆放', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('EXP182056', '有会议服务经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明会议宴会服务经验"}', '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182057', '对讲与领班联动', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182058', '会议用餐安排配合', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182059', '紧急疏散通道熟悉', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182060', '失物登记与归还', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182061', '客户结账单据核对', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK181991', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182042 会场布置与桌型摆台 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182043 会议物料准备 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182044 茶歇服务执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182045 签到与引导服务 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182046 音响话筒调试配合 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182048 会议中续水与巡场 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182049 临时需求响应 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182051 会后撤场复原 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182052 贵宾接待礼仪 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182054 常见设备故障上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182055 席位卡与指示牌摆放 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182057 对讲与领班联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182058 会议用餐安排配合 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182060 失物登记与归还 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182061 客户结账单据核对 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK182062', 'IP活动方案执行细化', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


  ('SK182064', '周边商品售卖管理', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182065', '限定品发放规则执行', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


  ('SK182067', '现场氛围布置执行', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182068', '玩家社群通知同步', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),


  ('SK182070', '合影环节组织', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),
  ('SK182071', '安保与人数管控', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182072', '舆情与差评应对', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182073', '活动物资清点回收', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182074', '现场直播与二创授权', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182075', '活动安全告知广播', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('EXP182076', '有IP线下活动经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明IP快闪或游戏线下活动经验"}', '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182077', '未成年观众陪同规则', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182078', '排队中暑等应急处置', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182079', '场地消防合规检查', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182080', '活动照片直播回传', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL),

  ('SK182081', '复购与下次活动预告', '[]', 'SKILL', NULL, '["JC-1LYQOVCFCA"]', 'LLM_GEN', 'SK181991', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182062 IP活动方案执行细化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182063 粉丝活动排队动线设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182064 周边商品售卖管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182065 限定品发放规则执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182066 黄牛与代拍防控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182067 现场氛围布置执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182068 玩家社群通知同步 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182069 Coser与嘉宾管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182070 合影环节组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182071 安保与人数管控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182072 舆情与差评应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182073 活动物资清点回收 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182074 现场直播与二创授权 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182075 活动安全告知广播 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182076 有IP线下活动经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182078 排队中暑等应急处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182079 场地消防合规检查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182081 复购与下次活动预告 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 公关策划经理（职位码: JC-12VZ27WKZH）| 2026-11-29 | 编码区间 SK182082~SK182088 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK182082', '年度公关规划', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182083', '发布会现场统筹', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('SK182085', '跨界联名传播评估', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('EXP182086', '有公关策划管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明公关策划或团队管理经验"}', '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('SK182088', '乙方供应商管理', '[]', 'SKILL', NULL, '["JC-12VZ27WKZH"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK182083 发布会现场统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182084 奖项申报管理 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182086 有公关策划管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182087 ESG与社会责任传播 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 品牌公关经理（职位码: JC-1B7293U2W1）| 2026-11-29 | 编码区间 SK182089~SK182100 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES

  ('SK182089', '发言人培训', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182090', '高管形象与访谈管理', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182091', '品牌联名传播评估', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182092', '公司里程碑传播策划', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182093', '行业白皮书发布组织', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182094', '政府与协会关系协调', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182096', '企业文化对外输出', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182097', '跨部门信息核实机制', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182098', '境外媒体传播协调', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182099', '品牌声誉基线调研', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182100', '年度传播预算编制', '[]', 'SKILL', NULL, '["JC-1B7293U2W1"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182089 发言人培训 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182090 高管形象与访谈管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182091 品牌联名传播评估 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182092 公司里程碑传播策划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182093 行业白皮书发布组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182094 政府与协会关系协调 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182095 有品牌公关经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182096 企业文化对外输出 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182097 跨部门信息核实机制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182098 境外媒体传播协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182099 品牌声誉基线调研 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182100 年度传播预算编制 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 公关关系专员（职位码: JC-ZHV0XKGPQ）| 2026-11-29 | 编码区间 SK182101~SK182118 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注

START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK182102', '剪报与舆情日报整理', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182103', '发布会会务支持', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('SK182105', '记者节等关系维护活动', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182106', '传播数据周报', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('SK182108', '活动签到与接待执行', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182109', '图片视频素材归档', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182110', '翻译资料校对协助', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('EXP182111', '有公关专员经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明公关专员或媒介执行经验"}', '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182112', '跨部门素材催收', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182113', '专访提纲初拟', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182114', '媒体数据库录入', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182115', '舆情预警上报', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182116', '线下沙龙执行支持', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182117', '媒体见面会执行协助', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182118', '传播素材云盘管理', '[]', 'SKILL', NULL, '["JC-ZHV0XKGPQ"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182101 媒体名单维护更新 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182102 剪报与舆情日报整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182103 发布会会务支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182105 记者节等关系维护活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182106 传播数据周报 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182108 活动签到与接待执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182109 图片视频素材归档 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182111 有公关专员经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182112 跨部门素材催收 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182114 媒体数据库录入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182115 舆情预警上报 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182117 媒体见面会执行协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182118 传播素材云盘管理 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 媒体公关专员（职位码: JC-25EP0Q0BE9）| 2026-11-29 | 编码区间 SK182119~SK182131 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182119', '专访安排与陪同', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182120', '媒体问答口径整理', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182121', '媒体测评送样跟进', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182122', 'KOL合作对接', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182123', '短视频平台公关触达', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182124', '垂类KOL档期库维护', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182125', '测评数据回收整理', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('EXP182126', '有媒体公关经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明媒体关系或公关传播经验"}', '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182127', '财经科技垂类媒体维护', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182128', '发布会媒体席位安排', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182129', '媒体群运营维护', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182130', '专访复盘纪要输出', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182131', '媒体合作置换谈判', '[]', 'SKILL', NULL, '["JC-25EP0Q0BE9"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)


-- [REVIEW] SK182119 专访安排与陪同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182120 媒体问答口径整理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182122 KOL合作对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182123 短视频平台公关触达 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182125 测评数据回收整理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182126 有媒体公关经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182128 发布会媒体席位安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182129 媒体群运营维护 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182131 媒体合作置换谈判 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 公关活动经理（职位码: JC-2EPSVRLJI）| 2026-11-29 | 编码区间 SK182132~SK182138 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK182132', '快闪店与路演执行', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182133', '活动传播预热规划', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('SK182135', '活动直播统筹', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182136', '互动装置与签到系统', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('SK182138', '安保与医疗报备', '[]', 'SKILL', NULL, '["JC-2EPSVRLJI"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)
COMMIT;

-- [REVIEW] SK182132 快闪店与路演执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182133 活动传播预热规划 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182134 有公关活动经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182135 活动直播统筹 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182136 互动装置与签到系统 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182137 跨城多地同步执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182138 安保与医疗报备 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 公关舆情经理（职位码: JC-2OJIDO3SYD）| 2026-11-29 | 编码区间 SK182139~SK182156 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182139', '舆情预警分级机制', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182140', '负面回应口径制定', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182141', '声明稿撰写发布', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182142', '舆情日报周报', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182143', '溯源与造谣取证', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182144', '平台投诉与删帖申请', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182145', '危机复盘与整改跟踪', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182146', '高管媒体应对培训', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182147', '竞品舆情对标分析', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182148', '搜索坏词优化监测', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('TOL182149', '舆情工具配置', '[]', 'TOOL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182150', '重大节点值守排班', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('SK182152', '法务联动处理流程', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182153', '客服话术联动同步', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('SK182155', '境外舆情监测覆盖', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182156', '危机演习出题与评估', '[]', 'SKILL', NULL, '["JC-2OJIDO3SYD"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)


-- [REVIEW] SK182139 舆情预警分级机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182140 负面回应口径制定 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182142 舆情日报周报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182143 溯源与造谣取证 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182145 危机复盘与整改跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182146 高管媒体应对培训 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182148 搜索坏词优化监测 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182149 舆情工具配置 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182151 有舆情管理经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182152 法务联动处理流程 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182153 客服话术联动同步 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182154 KOL辟谣合作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182155 境外舆情监测覆盖 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182156 危机演习出题与评估 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 公关文案内容策划（职位码: JC-UR5V2GFG2）| 2026-11-29 | 编码区间 SK182157~SK182174 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182157', '品牌故事撰写', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182158', '领导致辞与发言稿', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182159', '社媒文案策划', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182160', '活动主题创意命名', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182161', '白皮书与报告撰写', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182162', '海报与H5文案', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182163', '视频脚本撰写', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182164', '专访提纲拟定', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),

  ('SK182165', '内容合规与广告法审核', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182166', '多语气风格切换把控', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('SK182168', '节日节气热点日历规划', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('EXP182169', '有公关文案经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明公关文案或品牌内容经验"}', '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('MED182171', '媒体投放标题A/B测试', '[]', 'METHOD', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),
  ('SK182172', '内容中台素材库维护', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL),


  ('SK182174', '排版视觉与文案协同', '[]', 'SKILL', NULL, '["JC-UR5V2GFG2"]', 'LLM_GEN', 'SK181992', 3, 2, NULL)
COMMIT;

-- [REVIEW] SK182157 品牌故事撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182158 领导致辞与发言稿 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182159 社媒文案策划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182160 活动主题创意命名 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182161 白皮书与报告撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182162 海报与H5文案 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182163 视频脚本撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182164 专访提纲拟定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182165 内容合规与广告法审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182166 多语气风格切换把控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182167 案例包装与客户证言 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182168 节日节气热点日历规划 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182169 有公关文案经验 | LLM_GEN 待人工补充来源


-- [REVIEW] MED182171 媒体投放标题A/B测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182172 内容中台素材库维护 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182174 排版视觉与文案协同 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 广告销售经理（职位码: JC-2NUF0VKEPF）| 2026-11-29 | 编码区间 SK182175~SK182193 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK182175', '广告产品讲解与提案', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182176', '客户开拓与拜访', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182178', '刊例报价与折扣申请', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182179', '合同签订与回款跟进', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182181', '续单与增投推进', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182182', '代理商渠道管理', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182184', '客户档期与排期锁定', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182185', '跨部门排期协调', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182187', '销售目标拆解达成', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('EXP182188', '有广告销售经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明广告媒体销售业绩经验"}', '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182190', '新品上架快速学习', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182191', '回款风险预警上报', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),

  ('SK182192', '展会与客户答谢会参与', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),

  ('SK182193', '发票与结算单据核对', '[]', 'SKILL', NULL, '["JC-2NUF0VKEPF"]', 'LLM_GEN', 'SK181993', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182175 广告产品讲解与提案 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182176 客户开拓与拜访 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182177 行业客户挖掘 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182178 刊例报价与折扣申请 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182179 合同签订与回款跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182180 投放效果跟进解读 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182181 续单与增投推进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182182 代理商渠道管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182183 比稿与方案竞争 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182184 客户档期与排期锁定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182185 跨部门排期协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182186 客情维护与节日触达 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182187 销售目标拆解达成 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182188 有广告销售经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182189 行业案例库整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182190 新品上架快速学习 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182191 回款风险预警上报 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182192 展会与客户答谢会参与 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182193 发票与结算单据核对 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 视频广告设计师（职位码: JC-CU9HNDWL5）| 2026-11-29 | 编码区间 SK182194~SK182213 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK182195', '分镜与故事板绘制', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182196', '三维产品动画制作', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182198', '实拍素材合成', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182199', '多版本时长适配剪辑', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182201', '投放平台规格适配', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182202', '字幕与音效制作', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182204', '客户修改意见消化', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182205', '素材版权合规确认', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182207', '竞品广告风格研究', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('EXP182208', '有视频广告设计经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明视频广告或三维动效经验"}', '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('TOL182210', '剪辑软件与合成软件运用', '[]', 'TOOL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182211', '渲染农场任务管理', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182213', '效果数据反馈优化改稿', '[]', 'SKILL', NULL, '["JC-CU9HNDWL5"]', 'LLM_GEN', 'SK181993', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK182195 分镜与故事板绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182196 三维产品动画制作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182197 动效包装设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182198 实拍素材合成 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182199 多版本时长适配剪辑 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182200 品牌规范视觉落地 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182201 投放平台规格适配 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182202 字幕与音效制作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182203 渲染输出与交付 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182204 客户修改意见消化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182205 素材版权合规确认 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL182206 AI生成素材辅助 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182207 竞品广告风格研究 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182208 有视频广告设计经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182209 三维建模贴图灯光 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL182210 剪辑软件与合成软件运用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182211 渲染农场任务管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182212 模型资产库管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182213 效果数据反馈优化改稿 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-071 广告·公关·会展 × 职位 市场专员(渠道+活动执行方向)（职位码: JC-2FCQZ5K02D）| 2026-11-29 | 编码区间 SK182214~SK182224 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000014] 展会知识产权保护办法 | 商务部等 | http://www.mofcom.gov.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182214', '渠道商招募沟通', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),

  ('SK182215', '渠道培训与宣导', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182217', '竞品渠道动态监测', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182218', '渠道联合活动策划', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182220', '渠道商大会组织', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182221', '门店物料铺设巡检', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),


  ('SK182223', '报销与结算单据整理', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL),
  ('SK182224', '活动照片与小结输出', '[]', 'SKILL', NULL, '["JC-2FCQZ5K02D"]', 'LLM_GEN', 'SK181993', 3, 2, NULL)


-- [REVIEW] SK182214 渠道商招募沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182215 渠道培训与宣导 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182217 竞品渠道动态监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182218 渠道联合活动策划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182220 渠道商大会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182221 门店物料铺设巡检 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182223 报销与结算单据整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182224 活动照片与小结输出 | LLM_GEN 待人工补充来源

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
