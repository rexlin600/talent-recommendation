-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-109 汽车后市场 技能树 | 2026-11-29 | N4 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK060001~SK090000
-- =============================================================
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK061047 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+7个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061047', '汽车后市场行业技能域', '[]', 'SKILL', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK061048', '维修钣喷域', '[]', 'SKILL', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'LLM_GEN', 'SK061047', 2, 2, NULL),
  ('SK061049', '二手车业务域', '[]', 'SKILL', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'LLM_GEN', 'SK061047', 2, 2, NULL),
  ('SK061050', '保险救援域', '[]', 'SKILL', NULL, '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'LLM_GEN', 'SK061047', 2, 2, NULL),
  ('SK061051', '美容改装域', '[]', 'SKILL', NULL, '["51-2RRRUN4OS4","51-M3MVMX6SY"]', 'LLM_GEN', 'SK061047', 2, 2, NULL),
  ('SK061052', '检验检测域', '[]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'LLM_GEN', 'SK061047', 2, 2, NULL),
  ('SK061053', '售后运营域', '[]', 'SKILL', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'LLM_GEN', 'SK061047', 2, 2, NULL),
  ('SK061054', '两轮车维修域', '[]', 'SKILL', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'LLM_GEN', 'SK061047', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK061047 汽车后市场行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061048 维修钣喷域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061049 二手车业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061050 保险救援域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061051 美容改装域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061052 检验检测域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061053 售后运营域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061054 两轮车维修域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 汽车维修（职位码: 51-1HQH8YJ286）| 2026-11-29 | 编码区间 SK061055~MED061342 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新24+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061055', '整车结构认知', '["汽车构造基础"]', 'SKILL', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000006]'),
  ('SK061056', '维修安全操作规范', '["安全操作"]', 'SKILL', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'STANDARD', 'SK061048', 3, 2, '[990000018]'),
  ('MED061057', '举升与起重作业', '[]', 'METHOD', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061058', '维修工单执行', '[]', 'METHOD', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('TOL061059', '维修工具与设备使用', '["常用工具"]', 'TOOL', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061060', '配件更换与安装', '[]', 'METHOD', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061061', '维修质量自检', '[]', 'METHOD', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000018]'),
  ('MED061062', '客户沟通与交车说明', '["交车说明"]', 'METHOD', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('EXP061063', '钣喷维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立上岗维修作业1年以上"}', '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'LLM_GEN', 'SK061048', 3, 2, NULL),
  ('SK061087', '发动机检修', '["发动机维修"]', 'SKILL', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000006]'),
  ('SK061088', '变速箱维修', '["变速器维修"]', 'SKILL', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061089', '底盘异响诊断', '[]', 'METHOD', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('SK061090', '汽车电路检修', '["汽车电工"]', 'SKILL', NULL, '["51-1HQH8YJ286","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('SK061091', '空调系统维修', '["汽车空调维修"]', 'SKILL', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061092', '保养机油机滤作业', '["保养作业"]', 'METHOD', NULL, '["51-1HQH8YJ286","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('SK061093', '制动系统维修', '["刹车维修"]', 'SKILL', NULL, '["51-1HQH8YJ286","JO-RZ7GV5AIQ","YL-1V8MN766E9"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061094', '四轮定位作业', '[]', 'METHOD', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061095', '电瓶与充电系统检修', '["电瓶检修"]', 'METHOD', NULL, '["51-1HQH8YJ286","YL-26AR2PKHIJ"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('TOL061096', '诊断仪应用', '["OBD诊断仪"]', 'TOOL', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('EXP061097', '机电维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成大中小修各10台以上"}', '["51-1HQH8YJ286"]', 'LLM_GEN', 'SK061048', 3, 2, NULL),
  ('MED061339', '发动机大修作业', '[]', 'METHOD', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061340', '正时与皮带更换', '[]', 'METHOD', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061341', '变速箱油与滤芯更换', '[]', 'METHOD', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061342', '轮胎更换与动平衡', '["动平衡作业"]', 'METHOD', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061063 钣喷维修经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061097 机电维修经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 汽车喷漆（职位码: 51-1FBJF064YX）| 2026-11-29 | 编码区间 SK061098~MED061345 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061098', '调漆与色差控制', '["调漆"]', 'SKILL', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000006]'),
  ('SK061099', '喷漆作业执行', '["喷涂作业"]', 'SKILL', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061100', '打磨与原子灰施工', '["打磨刮灰"]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061101', '烤漆房操作', '[]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061102', '漆面缺陷处理', '["流挂处理"]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('SK061103', '抛光与还原处理', '["抛光还原"]', 'SKILL', NULL, '["51-1FBJF064YX","51-2RRRUN4OS4"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('SK061104', '喷漆安全防护', '["喷漆防护"]', 'SKILL', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000006]'),
  ('MED061105', '油漆材料管理', '[]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('EXP061106', '喷漆工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成200面以上喷漆且返工率低"}', '["51-1FBJF064YX"]', 'LLM_GEN', 'SK061048', 3, 2, NULL),
  ('MED061343', '补漆与快修工艺', '["补漆快修"]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061344', '整车涂装翻新', '[]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061345', '喷漆房与环境控制', '["环境控制"]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061106 喷漆工艺经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 钣金工（职位码: 51-2CPMOG1Y8I）| 2026-11-29 | 编码区间 SK061107~MED061347 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061107', '钣金整形与校正', '["钣金整形"]', 'SKILL', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000006]'),
  ('MED061108', '车身测量与校正架使用', '["大梁校正"]', 'METHOD', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061109', '事故车拆装', '["拆装作业"]', 'METHOD', NULL, '["51-2CPMOG1Y8I","51-CBO9E2BUQ"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('SK061110', '焊接与切割作业', '["焊接作业"]', 'SKILL', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000006]'),
  ('MED061111', '钣金件更换与适配', '[]', 'METHOD', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061112', '车身防腐处理', '[]', 'METHOD', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('SK061113', '铝车身修复认知', '["铝车身修复"]', 'SKILL', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('EXP061114', '钣金作业经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成事故车钣金修复50台以上"}', '["51-2CPMOG1Y8I"]', 'LLM_GEN', 'SK061048', 3, 2, NULL),
  ('MED061346', '事故钣金报价配合', '[]', 'METHOD', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061347', '车窗与玻璃更换', '["玻璃更换"]', 'METHOD', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061114 钣金作业经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 二手车评估师（职位码: 51-1IM5O8TP74）| 2026-11-29 | 编码区间 SK061064~MED061372 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061064', '二手车车况鉴定', '["车况鉴定"]', 'SKILL', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'STANDARD', 'SK061049', 3, 2, '[990000017,990000015]'),
  ('MED061065', '二手车手续与过户', '["过户手续"]', 'METHOD', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000015]'),
  ('MED061066', '二手车市场行情分析', '["行情分析"]', 'METHOD', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061067', '客户需求匹配', '[]', 'METHOD', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('TOL061068', '二手车平台应用', '[]', 'TOOL', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('SK061069', '二手车业务合规认知', '["二手车合规"]', 'SKILL', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'STANDARD', 'SK061049', 3, 2, '[990000015]'),
  ('EXP061070', '二手车业务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"月均完成5台以上二手车交易闭环"}', '["51-1IM5O8TP74","51-46OK2TLX5","JC-1UN0KM87F1"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('SK061115', '静态检测执行', '["静态检测"]', 'SKILL', NULL, '["51-1IM5O8TP74"]', 'STANDARD', 'SK061049', 3, 2, '[990000017]'),
  ('SK061116', '动态路试评估', '["路试评估"]', 'SKILL', NULL, '["51-1IM5O8TP74"]', 'STANDARD', 'SK061049', 3, 2, '[990000017]'),
  ('SK061117', '事故车排查', '["事故车鉴别"]', 'SKILL', NULL, '["51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000017]'),
  ('SK061118', '泡水与火烧车鉴别', '[]', 'SKILL', NULL, '["51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000017]'),
  ('SK061119', '里程表与调表鉴别', '["调表鉴别"]', 'SKILL', NULL, '["51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061120', '评估报告撰写', '[]', 'METHOD', NULL, '["51-1IM5O8TP74","JC-1E341I2O8B"]', 'STANDARD', 'SK061049', 3, 2, '[990000017]'),
  ('MED061121', '残值评估计算', '["残值计算"]', 'METHOD', NULL, '["51-1IM5O8TP74","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000017]'),
  ('TOL061122', '漆膜仪检测应用', '["漆膜仪"]', 'TOOL', NULL, '["51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('EXP061123', '评估师经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"累计评估1000台以上且重大误判为零"}', '["51-1IM5O8TP74"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('MED061348', '检测报告与凭证管理', '[]', 'METHOD', NULL, '["51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[990000017]'),
  ('MED061349', '维保记录查询', '["保养记录查询"]', 'METHOD', NULL, '["51-1IM5O8TP74","51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061350', '保险与年检状态核验', '["年检核验"]', 'METHOD', NULL, '["51-1IM5O8TP74","51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061372', '事故车维修流程协调', '["维修流程协调"]', 'METHOD', NULL, '["51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061070 二手车业务经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061123 评估师经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 二手车经纪人（职位码: 51-46OK2TLX5）| 2026-11-29 | 编码区间 MED061124~MED061352 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061124', '收车渠道开发', '["收车渠道"]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061125', '收车谈判', '[]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061126', '车源信息发布', '[]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061127', '带看与试驾安排', '[]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061128', '成交撮合', '[]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061129', '质保方案介绍', '[]', 'METHOD', NULL, '["51-46OK2TLX5","JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061130', '客户回访与口碑', '[]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('EXP061131', '收售业务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"月均收车8台且周转30天内"}', '["51-46OK2TLX5"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('MED061351', '交车与售后承诺', '[]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061352', '库存车整备计划', '[]', 'METHOD', NULL, '["51-46OK2TLX5","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061131 收售业务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 车险定损/理赔（职位码: 51-CBO9E2BUQ）| 2026-11-29 | 编码区间 MED061071~MED061381 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061071', '事故现场处理规范', '["现场规范"]', 'METHOD', NULL, '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'STANDARD', 'SK061050', 3, 2, '[990000002]'),
  ('MED061072', '客户安抚与沟通', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('SK061073', '保险条款认知', '["保险条款"]', 'SKILL', NULL, '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('EXP061074', '保险救援业务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"处理50起以上事故或救援案件"}', '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'LLM_GEN', 'SK061050', 3, 2, NULL),
  ('SK061160', '事故查勘与定损', '["查勘定损"]', 'SKILL', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061161', '定损报价与核价', '["核价"]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061162', '理赔资料收集', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061163', '维修方案与费用审核', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061164', '免赔与责任协商', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('SK061165', '保险欺诈识别', '["骗保识别"]', 'SKILL', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('TOL061166', '理赔系统操作', '[]', 'TOOL', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('SK061167', '人伤案件处理认知', '[]', 'SKILL', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('EXP061168', '定损理赔经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年定损300案以上且复核差错率低"}', '["51-CBO9E2BUQ"]', 'LLM_GEN', 'SK061050', 3, 2, NULL),
  ('SK061278', '交强险与商业险区分', '["交强险认知"]', 'SKILL', NULL, '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061354', '现场拍照与取证', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061355', '定损系统工单流转', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061356', '重大案件升级处理', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061380', '理赔回访与结案', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061381', '核损与复勘', '["复勘核损"]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061074 保险救援业务经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061168 定损理赔经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 汽车救援员（职位码: 51-KDK6ADAUV）| 2026-11-29 | 编码区间 MED061169~MED061384 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061169', '道路救援调度', '["救援调度"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('SK061170', '拖车与牵引作业', '["拖车作业"]', 'SKILL', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001,990000006]'),
  ('MED061171', '搭电与换胎服务', '["搭电换胎"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('SK061172', '困境脱困作业', '["脱困作业"]', 'SKILL', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061173', '高速公路救援安全', '["高速救援安全"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'STANDARD', 'SK061050', 3, 2, '[990000002,990000006]'),
  ('MED061174', '救援装备管理', '[]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('EXP061175', '救援服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行各类救援200次以上"}', '["51-KDK6ADAUV"]', 'LLM_GEN', 'SK061050', 3, 2, NULL),
  ('MED061279', '救援网点与协作管理', '[]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061357', '救援费用与结算', '["救援结算"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061358', '拖车驾驶与安全操作', '["拖车驾驶"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'STANDARD', 'SK061050', 3, 2, '[990000002,990000006]'),
  ('MED061382', '夜间救援与安全防护', '["夜间救援"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061383', '救援旺季值班调度', '[]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061384', '水库山区特殊地形救援', '["特殊地形救援"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061175 救援服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 洗车工（职位码: 51-2RRRUN4OS4）| 2026-11-29 | 编码区间 MED061075~MED061375 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061075', '客户接待与服务话术', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4","51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061076', '作业安全与环境保护', '["环保作业"]', 'SKILL', NULL, '["51-2RRRUN4OS4","51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001,990000006]'),
  ('MED061077', '门店产品推荐', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4","51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('EXP061078', '美容服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"日均完成8台以上精洗服务"}', '["51-2RRRUN4OS4"]', 'LLM_GEN', 'SK061051', 3, 2, NULL),
  ('SK061176', '精细洗车作业', '["精洗作业"]', 'SKILL', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001,990000006]'),
  ('MED061177', '高压水枪与泡沫操作', '["高压清洗"]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061178', '内饰清洁与杀菌', '["内饰清洁"]', 'SKILL', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061179', '漆面预处理', '["漆面预洗"]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061180', '轮毂与发动机舱清洗', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061181', '工具与耗材管理', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061182', '完工交车检查', '["完工检查"]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('EXP061183', '洗车服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"熟练完成普通与精洗全流程"}', '["51-2RRRUN4OS4"]', 'LLM_GEN', 'SK061051', 3, 2, NULL),
  ('SK061359', '漆面镀晶与打蜡', '["镀晶打蜡"]', 'SKILL', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061360', '玻璃贴膜防爆', '["贴膜防爆"]', 'SKILL', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061361', '内饰桑拿与除味', '["除味杀菌"]', 'SKILL', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061362', '轮胎轮毂清洁养护', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061373', '展车与网红单品运营', '["网红养护项目"]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061374', '洗护设备维护', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061375', '门店耗材盘点', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061078 美容服务经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061183 洗车服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 汽车改装（职位码: 51-M3MVMX6SY）| 2026-11-29 | 编码区间 MED061184~MED061379 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061184', '改装方案设计', '[]', 'METHOD', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061185', '合法改装范围认知', '["合法改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'STANDARD', 'SK061051', 3, 2, '[990000002]'),
  ('SK061186', '音响与隔音改装', '["音响改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061187', '灯光升级改装', '["灯光改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061188', '外观包围与贴膜施工', '["贴膜施工"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061189', '底盘与操控改装认知', '["操控改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061190', '电子产品加装', '[]', 'METHOD', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061191', '改装售后与调试', '[]', 'METHOD', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('EXP061192', '改装施工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成100台以上整车改装项目"}', '["51-M3MVMX6SY"]', 'LLM_GEN', 'SK061051', 3, 2, NULL),
  ('MED061363', '改装备案与年检提示', '["改装备案"]', 'METHOD', NULL, '["51-M3MVMX6SY"]', 'STANDARD', 'SK061051', 3, 2, '[990000002]'),
  ('SK061364', '性能改装与调校认知', '["性能调校认知"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061365', '越野改装与装备', '["越野改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061366', '房车与旅居改装认知', '["房车改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061376', '电动尾门与踏板加装', '[]', 'METHOD', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061377', '内饰升级与真皮包覆', '["内饰升级"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061378', '轮毂与卡罩升级', '["轮毂升级"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061379', '整车改色备案办理', '["改色备案"]', 'METHOD', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061192 改装施工经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 汽车检验/检测（职位码: 51-24WP1W0DT7）| 2026-11-29 | 编码区间 SK061193~MED061371 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061193', '机动车检验流程执行', '["年检流程"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002,990000006]'),
  ('MED061194', '外观与底盘检验', '["外检作业"]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('SK061195', '排放检测作业', '["排放检测"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('SK061196', '制动与灯光检测', '["灯光制动检测"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('TOL061197', '检测线设备操作', '["检测设备"]', 'TOOL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('MED061198', '检测报告出具', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('MED061199', '不合格项告知与复检', '["复检管理"]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[990000001]'),
  ('MED061200', '检测数据上传合规', '["检测数据上传"]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('SK061201', '检测站服务规范', '[]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[990000001,990000015]'),
  ('EXP061202', '检验检测经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作检测线全流程1年以上"}', '["51-24WP1W0DT7"]', 'LLM_GEN', 'SK061052', 3, 2, NULL),
  ('SK061280', '摩托车与两轮车检验认知', '["两轮车检验"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[990000002]'),
  ('SK061281', '营运车辆与技术等级评定', '["技术等级评定"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002,990000018]'),
  ('MED061282', '客户等候与告知服务', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[990000001]'),
  ('MED061283', '检测收费与票据管理', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[990000001]'),
  ('MED061284', '复检整改建议', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[990000001]'),
  ('SK061285', '环保限值标准更新跟踪', '["限值标准跟踪"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('MED061286', '检验检测报告存档', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('SK061367', '新能源车辆检验项目', '["新能源检验"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002,990000007]'),
  ('SK061368', 'OBD与污染控制装置检查', '["OBD检查"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('MED061369', '摩托车检验作业', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('SK061370', '危险品运输车辆检验认知', '["危货车辆检验"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('MED061371', '检测异常数据处理', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]');
COMMIT;
-- [REVIEW] EXP061202 检验检测经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 二手车定价策略专员（职位码: JC-1E341I2O8B）| 2026-11-29 | 编码区间 MED061132~MED061353 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061132', '定价模型搭建', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061133', '车型残值数据分析', '["残值数据"]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061134', '促销与降价策略', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061135', '库龄与周转管理', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061136', '区域价差分析', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061137', '定价策略输出', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('EXP061138', '定价分析经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支撑500台以上库存定价决策"}', '["JC-1E341I2O8B"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('MED061287', '过户与迁档办理', '[]', 'METHOD', NULL, '["JC-1E341I2O8B","JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061288', '拍卖与批售渠道', '["拍卖渠道"]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061289', '金融与物流协同', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061335', '残值曲线与保值率研究', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061353', '拍卖行情跟踪', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061138 定价分析经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 二手车内容运营（职位码: JC-1TXOUOURY1）| 2026-11-29 | 编码区间 MED061139~MED061330 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061139', '车辆内容策划', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061140', '直播卖车运营', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061141', '账号运营与涨粉', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061142', '评论区与私信转化', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061143', '车型讲解脚本', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('EXP061144', '内容运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"打造过10万粉以上二手车账号"}', '["JC-1TXOUOURY1"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('MED061290', '二手车电商运营', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('SK061291', '内容合规与广告法', '["内容合规"]', 'SKILL', NULL, '["JC-1TXOUOURY1","JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000015]'),
  ('MED061292', '直播话术与节奏', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061329', '选题库与热点追踪', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061330', '粉丝社群运营', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061144 内容运营经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 二手车品牌营销经理（职位码: JC-1QUCRBO1TB）| 2026-11-29 | 编码区间 MED061145~MED061336 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061145', '品牌定位与传播', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061146', '营销活动策划', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061147', '媒体投放管理', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061148', '门店形象与物料', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061149', '行业展会参与', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061150', '品牌口碑监测', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('EXP061151', '品牌营销经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过区域品牌焕新项目"}', '["JC-1QUCRBO1TB"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('MED061293', '口碑与点评平台运营', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061294', '异业合作与资源置换', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061331', '联合投放与异业引流', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061332', '会员体系与复购运营', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061336', '品牌大事件营销', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061151 品牌营销经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 新能源二手车销售顾问（职位码: JC-1UN0KM87F1）| 2026-11-29 | 编码区间 SK061152~MED061297 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061152', '新能源二手车车况评估认知', '["电池健康评估"]', 'SKILL', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000007]'),
  ('MED061153', '续航与充电讲解', '["续航讲解"]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061154', '三电质保转让说明', '["质保转让"]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061155', '新能源政策补贴解读', '["政策解读"]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061156', '电池衰减与价值沟通', '[]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061157', '新能源客群需求分析', '[]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061158', '展示与试驾安排', '[]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('EXP061159', '新能源二手车销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"新能源二手车月销5台以上"}', '["JC-1UN0KM87F1"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('MED061295', '电池健康报告解读', '[]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000007]'),
  ('MED061296', '二手车置换链条协同', '[]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061297', '新能源二手车收购评估', '[]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061159 新能源二手车销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 售后服务专员（职位码: JC-1V84H8TUSW）| 2026-11-29 | 编码区间 SK061079~MED061338 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061079', '售后服务体系认知', '["售后体系"]', 'SKILL', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001,990000018]'),
  ('MED061080', '服务流程管理', '["服务流程"]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061081', '客户之声管理', '["VOC管理"]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061082', '售后数据分析', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061083', '质保与三包政策应用', '["质保三包"]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'STANDARD', 'SK061053', 3, 2, '[990000016]'),
  ('MED061084', '增值服务设计', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('SK061085', '售后团队协作', '[]', 'SKILL', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061203', '客户来电受理', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061204', '服务预约安排', '["预约安排"]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061205', '维修进度反馈', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061206', '投诉工单处理', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061207', '活动通知触达', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061208', '客户档案维护', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('EXP061209', '服务专员经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"日均处理30通以上客户来电"}', '["JC-1V84H8TUSW"]', 'LLM_GEN', 'SK061053', 3, 2, NULL),
  ('MED061298', '服务目视化管理', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061299', '工位与交车区管理', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061300', '保险与金融协同推荐', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061333', '服务现场巡查', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061337', '预约到场与提醒服务', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061338', '结算争议协调', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061209 服务专员经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 售后服务经理（职位码: JC-1PN1Q0QGFQ）| 2026-11-29 | 编码区间 EXP061086~MED061303 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP061086', '售后运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营售后业务1个完整年度并达标"}', '["JC-1PN1Q0QGFQ","JC-1J0HD34VJV","JC-1IJXX4HCOD"]', 'LLM_GEN', 'SK061053', 3, 2, NULL),
  ('MED061210', '售后目标与产值管理', '["产值目标管理"]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061211', '团队管理与培训', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061212', '服务质量监控', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061213', '关键客户维护', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061214', '索赔与厂家对接', '["厂家对接"]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061215', '重大投诉处理', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061216', '售后指标复盘', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('EXP061217', '售后管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理10人以上售后团队达标"}', '["JC-1PN1Q0QGFQ"]', 'LLM_GEN', 'SK061053', 3, 2, NULL),
  ('MED061301', '客户生命周期运营', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ","JC-1J0HD34VJV","JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061302', '备件与工时价格体系', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061303', '厂家CSI与KPI达标', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061086 售后运营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061217 售后管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 售后运营主管（职位码: JC-1J0HD34VJV）| 2026-11-29 | 编码区间 MED061218~MED061304 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061218', '运营指标体系搭建', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061219', '排班与产能规划', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061220', '流程SOP制定', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061221', '工时与成本核算', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061222', '客户流失分析', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061223', '储值与套餐运营', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('TOL061224', '数字化系统推进', '["DMS系统"]', 'TOOL', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('EXP061225', '运营主管经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过1次门店运营体系升级"}', '["JC-1J0HD34VJV"]', 'LLM_GEN', 'SK061053', 3, 2, NULL),
  ('MED061304', '渠道与小程序运营', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV","JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061225 运营主管经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 售后服务体验运营经理（职位码: JC-1IJXX4HCOD）| 2026-11-29 | 编码区间 MED061226~MED061309 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061226', '服务旅程设计', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061227', '触点体验优化', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061228', 'NPS与满意度调研', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061229', '神秘客检查', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061230', '服务创新项目', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061231', '线上线下体验融合', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061232', '体验指标监测', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('EXP061233', '体验运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导1个服务体验项目并提升NPS"}', '["JC-1IJXX4HCOD"]', 'LLM_GEN', 'SK061053', 3, 2, NULL),
  ('MED061308', '服务白皮书与标准发布', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061309', '服务培训与认证体系', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061233 体验运营经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 海外售后服务工程师（职位码: JC-10QS1NWOLN）| 2026-11-29 | 编码区间 MED061234~MED061334 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061234', '海外服务网络支持', '["海外网络支持"]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061235', '出口车辆技术培训', '["技术培训"]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061236', '海外索赔与备件支持', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061237', '跨时区远程支持', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061238', '海外市场质量反馈', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061239', '出差与驻外服务', '["驻外服务"]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('EXP061240', '海外服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"驻外或出差支持3个月以上"}', '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK061053', 3, 2, NULL),
  ('MED061305', '海外技术资料翻译', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061306', '海外服务标准输出', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061307', '跨国协作与会议组织', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061310', '海外质保政策差异管理', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061311', '海外备件物流协同', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('SK061312', '当地法规与认证支持', '["海外法规支持"]', 'SKILL', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061313', '海外经销商技术考核', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('TOL061314', '远程诊断工具应用', '[]', 'TOOL', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061334', '备件催办与紧急调度', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]');
COMMIT;
-- [REVIEW] EXP061240 海外服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 摩托车修理工（职位码: JO-RZ7GV5AIQ）| 2026-11-29 | 编码区间 SK061241~MED061321 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061241', '两轮车结构认知', '["两轮车结构"]', 'SKILL', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001,990000006]'),
  ('SK061242', '两轮车维修安全规范', '["维修安全规范"]', 'SKILL', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'STANDARD', 'SK061054', 3, 2, '[990000006]'),
  ('TOL061243', '手动工具使用', '["五金工具"]', 'TOOL', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061244', '维修接待与报价', '["门店接待"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('EXP061245', '两轮车维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成两轮车维修300台以上"}', '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'LLM_GEN', 'SK061054', 3, 2, NULL),
  ('SK061246', '摩托车发动机检修', '["两轮发动机维修"]', 'SKILL', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001,990000006]'),
  ('SK061247', '传动与离合器维修', '["离合器维修"]', 'SKILL', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('SK061248', '化油器与电喷调校', '["电喷调校"]', 'SKILL', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061249', '两轮制动系统维修', '["鼓刹碟刹维修"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061250', '电路与点火检修', '["点火检修"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061251', '车架与悬挂检查', '[]', 'METHOD', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061252', '轮胎与轮组维修', '[]', 'METHOD', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061253', '试车与路试检验', '["路试检验"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061315', '摩托车电路图识读', '["两轮电路图"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061316', '摩托车常见故障速查', '[]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061317', '改装与升级咨询', '["两轮改装咨询"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061318', '老旧车整备与翻新', '[]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061319', '防盗与锁具维修', '["锁具维修"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061320', '季节性保养推荐', '[]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061321', '两轮车年检与合规咨询', '["两轮车合规咨询"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001,990000002]');
COMMIT;
-- [REVIEW] EXP061245 两轮车维修经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 摩托车维修（职位码: YL-1V8MN766E9）| 2026-11-29 | 编码区间 MED061254~MED061260 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新7+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061254', '电喷系统诊断', '["电喷诊断"]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061255', '摩托车定期保养', '["摩托保养"]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061256', '链条与齿轮保养', '["链条保养"]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061257', '故障灯与诊断接口', '["车载诊断使用"]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061258', '零件订购与库存', '["零件订购"]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061259', '维修台账管理', '[]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061260', '维修交付与讲解', '[]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]');
COMMIT;
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 电动车维修（职位码: YL-26AR2PKHIJ）| 2026-11-29 | 编码区间 MED061261~MED061324 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED061261', '电池检测与更换', '["电池检测"]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001,990000007]'),
  ('SK061262', '电机与控制器检修', '["控制器检修"]', 'SKILL', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061263', '线束与插接件检修', '[]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061264', '电动车制动调校', '["碟刹调校"]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061265', '充电器检测', '[]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061266', '仪表与灯光检修', '[]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061267', '骑行故障诊断', '[]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('SK061268', '电池安全操作规范', '["电池作业安全"]', 'SKILL', NULL, '["YL-26AR2PKHIJ"]', 'STANDARD', 'SK061054', 3, 2, '[990000006,990000007]'),
  ('MED061322', '控制器程序刷写', '["程序刷写"]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061323', '电机霍尔更换', '["霍尔更换"]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061324', '旧电池回收与置换', '["电池置换"]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001,990000007]');
COMMIT;
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 自行车与电动自行车维修工（职位码: JO-I2YMXPEBQ）| 2026-11-29 | 编码区间 SK061269~MED061328 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK061269', '自行车机械维修', '["机械维修"]', 'SKILL', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('SK061270', '变速器调校', '["变速调校"]', 'SKILL', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('SK061271', '刹车系统调校', '[]', 'SKILL', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061272', '车轮与辐条校正', '["辐条校正"]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061273', '中轴与牙盘维修', '["中轴维修"]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('SK061274', '电动助力系统检修', '["助力检修"]', 'SKILL', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061275', '内胎与外胎更换', '["补胎换胎"]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061276', '整车保养与润滑', '[]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061277', '安全检查与交付', '["交付检查"]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061325', '自行车保养套餐推荐', '[]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('SK061326', '碳纤维部件维护认知', '["碳纤维维护"]', 'SKILL', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061327', '童车与折叠车检修', '[]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061328', '骑行装备推荐', '[]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]');
COMMIT;
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车后市场JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-109 汽车后市场 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480115~EXP480122 | 来源清单 [998300001] | 覆盖: 维修钣喷/二手车/保险救援/美容改装/检验检测/售后运营 6 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量25条中18条无行业限定通用词(EXP061097/061106/061114/061123/061131/061074/061168/061175/061078/061192/061202/061138/061144/061151/061209/061225/061233/061240)已列违规清单；L1缺保险理赔定损类经验码(残差)
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480115', '有新能源三电维修诊断经验', '["三电维修诊断经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成20台以上新能源车三电系统故障诊断维修"}', '["51-1HQH8YJ286","YL-26AR2PKHIJ"]', 'MINED', 'SK061048', 3, 2, '[998300001]'),
  ('EXP480116', '有事故车定损估价比价经验', '["事故车定损估价经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成100台以上事故车定损估价并多方比价"}', '["51-CBO9E2BUQ","51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[998300001]'),
  ('EXP480117', '有二手车检测与车况鉴定经验', '["二手车车况鉴定经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成200台以上二手车检测并出具车况鉴定报告"}', '["51-1IM5O8TP74","51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[998300001]'),
  ('EXP480118', '有道路救援现场处置与调度经验', '["道路救援调度经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行100次以上道路救援现场处置或调度指挥"}', '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[998300001]'),
  ('EXP480119', '有汽车贴膜与漆面美容施工经验', '["汽车贴膜美容经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成100台以上贴膜或漆面美容施工零返工"}', '["51-2RRRUN4OS4","51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[998300001]'),
  ('EXP480120', '有售后工单调度与技师派工经验', '["售后工单调度经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理售后工单调度与技师派工满1年且及时率达标"}', '["JC-1J0HD34VJV","JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[998300001]'),
  ('EXP480121', '有二手车过户与置换流程办理经验', '["二手车过户置换经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"办理100台以上二手车过户或置换业务零差错"}', '["51-46OK2TLX5","JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[998300001]'),
  ('EXP480122', '有海外市场售后备件支持经验', '["海外备件支持经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支持1个以上海外市场售后备件计划与供应满1年"}', '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480115 有新能源三电维修诊断经验 待人工复核
-- [REVIEW] EXP480116 有事故车定损估价比价经验 待人工复核
-- [REVIEW] EXP480117 有二手车检测与车况鉴定经验 待人工复核
-- [REVIEW] EXP480118 有道路救援现场处置与调度经验 待人工复核
-- [REVIEW] EXP480119 有汽车贴膜与漆面美容施工经验 待人工复核
-- [REVIEW] EXP480120 有售后工单调度与技师派工经验 待人工复核
-- [REVIEW] EXP480121 有二手车过户与置换流程办理经验 待人工复核
-- [REVIEW] EXP480122 有海外市场售后备件支持经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-109 汽车后市场 技能树 | 2026-11-29 | N4 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK060001~SK090000

-- =============================================================

-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK061047 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 行业根+7个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK061048', '维修钣喷域', '[]', 'SKILL', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'LLM_GEN', 'SK061047', 2, 2, NULL),
  ('SK061049', '二手车业务域', '[]', 'SKILL', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'LLM_GEN', 'SK061047', 2, 2, NULL),


  ('SK061051', '美容改装域', '[]', 'SKILL', NULL, '["51-2RRRUN4OS4","51-M3MVMX6SY"]', 'LLM_GEN', 'SK061047', 2, 2, NULL),
  ('SK061052', '检验检测域', '[]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'LLM_GEN', 'SK061047', 2, 2, NULL),


  ('SK061054', '两轮车维修域', '[]', 'SKILL', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'LLM_GEN', 'SK061047', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK061048 维修钣喷域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK061049 二手车业务域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061050 保险救援域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061051 美容改装域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061052 检验检测域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061053 售后运营域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK061054 两轮车维修域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 汽车维修（职位码: 51-1HQH8YJ286）| 2026-11-29 | 编码区间 SK061055~MED061342 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新24+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK061055', '整车结构认知', '["汽车构造基础"]', 'SKILL', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000006]'),

  ('SK061056', '维修安全操作规范', '["安全操作"]', 'SKILL', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'STANDARD', 'SK061048', 3, 2, '[990000018]'),

  ('MED061057', '举升与起重作业', '[]', 'METHOD', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),

  ('MED061058', '维修工单执行', '[]', 'METHOD', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),


  ('MED061060', '配件更换与安装', '[]', 'METHOD', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061061', '维修质量自检', '[]', 'METHOD', NULL, '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000018]'),


  ('EXP061063', '钣喷维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立上岗维修作业1年以上"}', '["51-1HQH8YJ286","51-1FBJF064YX","51-2CPMOG1Y8I"]', 'LLM_GEN', 'SK061048', 3, 2, NULL),
  ('SK061087', '发动机检修', '["发动机维修"]', 'SKILL', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000006]'),


  ('MED061089', '底盘异响诊断', '[]', 'METHOD', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('SK061090', '汽车电路检修', '["汽车电工"]', 'SKILL', NULL, '["51-1HQH8YJ286","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),


  ('MED061092', '保养机油机滤作业', '["保养作业"]', 'METHOD', NULL, '["51-1HQH8YJ286","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('SK061093', '制动系统维修', '["刹车维修"]', 'SKILL', NULL, '["51-1HQH8YJ286","JO-RZ7GV5AIQ","YL-1V8MN766E9"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),


  ('MED061095', '电瓶与充电系统检修', '["电瓶检修"]', 'METHOD', NULL, '["51-1HQH8YJ286","YL-26AR2PKHIJ"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('TOL061096', '诊断仪应用', '["OBD诊断仪"]', 'TOOL', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),


  ('MED061340', '正时与皮带更换', '[]', 'METHOD', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061341', '变速箱油与滤芯更换', '[]', 'METHOD', NULL, '["51-1HQH8YJ286"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP061063 钣喷维修经验 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 汽车喷漆（职位码: 51-1FBJF064YX）| 2026-11-29 | 编码区间 SK061098~MED061345 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK061099', '喷漆作业执行', '["喷涂作业"]', 'SKILL', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061100', '打磨与原子灰施工', '["打磨刮灰"]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),


  ('MED061102', '漆面缺陷处理', '["流挂处理"]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('SK061103', '抛光与还原处理', '["抛光还原"]', 'SKILL', NULL, '["51-1FBJF064YX","51-2RRRUN4OS4"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),


  ('MED061105', '油漆材料管理', '[]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),

  ('MED061343', '补漆与快修工艺', '["补漆快修"]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),

  ('MED061344', '整车涂装翻新', '[]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),

  ('MED061345', '喷漆房与环境控制', '["环境控制"]', 'METHOD', NULL, '["51-1FBJF064YX"]', 'MINED', 'SK061048', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP061106 喷漆工艺经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 钣金工（职位码: 51-2CPMOG1Y8I）| 2026-11-29 | 编码区间 SK061107~MED061347 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK061107', '钣金整形与校正', '["钣金整形"]', 'SKILL', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000006]'),
  ('MED061108', '车身测量与校正架使用', '["大梁校正"]', 'METHOD', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),


  ('SK061110', '焊接与切割作业', '["焊接作业"]', 'SKILL', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001,990000006]'),
  ('MED061111', '钣金件更换与适配', '[]', 'METHOD', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),


  ('SK061113', '铝车身修复认知', '["铝车身修复"]', 'SKILL', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),
  ('MED061346', '事故钣金报价配合', '[]', 'METHOD', NULL, '["51-2CPMOG1Y8I"]', 'MINED', 'SK061048', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP061114 钣金作业经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK061064', '二手车车况鉴定', '["车况鉴定"]', 'SKILL', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'STANDARD', 'SK061049', 3, 2, '[990000017,990000015]'),

  ('MED061065', '二手车手续与过户', '["过户手续"]', 'METHOD', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000015]'),

  ('MED061066', '二手车市场行情分析', '["行情分析"]', 'METHOD', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061067', '客户需求匹配', '[]', 'METHOD', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('TOL061068', '二手车平台应用', '[]', 'TOOL', NULL, '["51-1IM5O8TP74","51-46OK2TLX5","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


  ('EXP061070', '二手车业务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"月均完成5台以上二手车交易闭环"}', '["51-1IM5O8TP74","51-46OK2TLX5","JC-1UN0KM87F1"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('SK061115', '静态检测执行', '["静态检测"]', 'SKILL', NULL, '["51-1IM5O8TP74"]', 'STANDARD', 'SK061049', 3, 2, '[990000017]'),


  ('SK061117', '事故车排查', '["事故车鉴别"]', 'SKILL', NULL, '["51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000017]'),
  ('SK061118', '泡水与火烧车鉴别', '[]', 'SKILL', NULL, '["51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000017]'),


  ('MED061120', '评估报告撰写', '[]', 'METHOD', NULL, '["51-1IM5O8TP74","JC-1E341I2O8B"]', 'STANDARD', 'SK061049', 3, 2, '[990000017]'),
  ('MED061121', '残值评估计算', '["残值计算"]', 'METHOD', NULL, '["51-1IM5O8TP74","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000017]'),


  ('MED061348', '检测报告与凭证管理', '[]', 'METHOD', NULL, '["51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[990000017]'),
  ('MED061349', '维保记录查询', '["保养记录查询"]', 'METHOD', NULL, '["51-1IM5O8TP74","51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


  ('MED061372', '事故车维修流程协调', '["维修流程协调"]', 'METHOD', NULL, '["51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP061070 二手车业务经验 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP061123 评估师经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 二手车经纪人（职位码: 51-46OK2TLX5）| 2026-11-29 | 编码区间 MED061124~MED061352 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED061125', '收车谈判', '[]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061126', '车源信息发布', '[]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


  ('MED061128', '成交撮合', '[]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061129', '质保方案介绍', '[]', 'METHOD', NULL, '["51-46OK2TLX5","JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


  ('MED061351', '交车与售后承诺', '[]', 'METHOD', NULL, '["51-46OK2TLX5"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061352', '库存车整备计划', '[]', 'METHOD', NULL, '["51-46OK2TLX5","JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]');


-- [REVIEW] EXP061131 收售业务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 车险定损/理赔（职位码: 51-CBO9E2BUQ）| 2026-11-29 | 编码区间 MED061071~MED061381 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED061071', '事故现场处理规范', '["现场规范"]', 'METHOD', NULL, '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'STANDARD', 'SK061050', 3, 2, '[990000002]'),
  ('MED061072', '客户安抚与沟通', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),


  ('SK061160', '事故查勘与定损', '["查勘定损"]', 'SKILL', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061161', '定损报价与核价', '["核价"]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),


  ('MED061163', '维修方案与费用审核', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('MED061164', '免赔与责任协商', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),


  ('TOL061166', '理赔系统操作', '[]', 'TOOL', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),
  ('SK061167', '人伤案件处理认知', '[]', 'SKILL', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),

  ('SK061278', '交强险与商业险区分', '["交强险认知"]', 'SKILL', NULL, '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),

  ('MED061354', '现场拍照与取证', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),

  ('MED061355', '定损系统工单流转', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),

  ('MED061356', '重大案件升级处理', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),

  ('MED061380', '理赔回访与结案', '[]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),

  ('MED061381', '核损与复勘', '["复勘核损"]', 'METHOD', NULL, '["51-CBO9E2BUQ"]', 'MINED', 'SK061050', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP061074 保险救援业务经验 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 汽车救援员（职位码: 51-KDK6ADAUV）| 2026-11-29 | 编码区间 MED061169~MED061384 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK061170', '拖车与牵引作业', '["拖车作业"]', 'SKILL', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001,990000006]'),
  ('MED061171', '搭电与换胎服务', '["搭电换胎"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),


  ('MED061173', '高速公路救援安全', '["高速救援安全"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'STANDARD', 'SK061050', 3, 2, '[990000002,990000006]'),
  ('MED061174', '救援装备管理', '[]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),


  ('MED061357', '救援费用与结算', '["救援结算"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),

  ('MED061358', '拖车驾驶与安全操作', '["拖车驾驶"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'STANDARD', 'SK061050', 3, 2, '[990000002,990000006]'),

  ('MED061382', '夜间救援与安全防护', '["夜间救援"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),

  ('MED061383', '救援旺季值班调度', '[]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]'),

  ('MED061384', '水库山区特殊地形救援', '["特殊地形救援"]', 'METHOD', NULL, '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP061175 救援服务经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 洗车工（职位码: 51-2RRRUN4OS4）| 2026-11-29 | 编码区间 MED061075~MED061375 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK061076', '作业安全与环境保护', '["环保作业"]', 'SKILL', NULL, '["51-2RRRUN4OS4","51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001,990000006]'),
  ('MED061077', '门店产品推荐', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4","51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),


  ('MED061177', '高压水枪与泡沫操作', '["高压清洗"]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061178', '内饰清洁与杀菌', '["内饰清洁"]', 'SKILL', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),


  ('MED061180', '轮毂与发动机舱清洗', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061181', '工具与耗材管理', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),


  ('EXP061183', '洗车服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"熟练完成普通与精洗全流程"}', '["51-2RRRUN4OS4"]', 'LLM_GEN', 'SK061051', 3, 2, NULL),
  ('SK061359', '漆面镀晶与打蜡', '["镀晶打蜡"]', 'SKILL', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),


  ('SK061361', '内饰桑拿与除味', '["除味杀菌"]', 'SKILL', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061362', '轮胎轮毂清洁养护', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),


  ('MED061374', '洗护设备维护', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061375', '门店耗材盘点', '[]', 'METHOD', NULL, '["51-2RRRUN4OS4"]', 'MINED', 'SK061051', 3, 2, '[990000001]');


-- [REVIEW] EXP061078 美容服务经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP061183 洗车服务经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 汽车改装（职位码: 51-M3MVMX6SY）| 2026-11-29 | 编码区间 MED061184~MED061379 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061184', '改装方案设计', '[]', 'METHOD', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),

  ('SK061185', '合法改装范围认知', '["合法改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'STANDARD', 'SK061051', 3, 2, '[990000002]'),

  ('SK061186', '音响与隔音改装', '["音响改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),


  ('SK061188', '外观包围与贴膜施工', '["贴膜施工"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061189', '底盘与操控改装认知', '["操控改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),


  ('MED061191', '改装售后与调试', '[]', 'METHOD', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('MED061363', '改装备案与年检提示', '["改装备案"]', 'METHOD', NULL, '["51-M3MVMX6SY"]', 'STANDARD', 'SK061051', 3, 2, '[990000002]'),


  ('SK061365', '越野改装与装备', '["越野改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061366', '房车与旅居改装认知', '["房车改装"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),


  ('SK061377', '内饰升级与真皮包覆', '["内饰升级"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),
  ('SK061378', '轮毂与卡罩升级', '["轮毂升级"]', 'SKILL', NULL, '["51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP061192 改装施工经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK061193', '机动车检验流程执行', '["年检流程"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002,990000006]'),

  ('MED061194', '外观与底盘检验', '["外检作业"]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),

  ('SK061195', '排放检测作业', '["排放检测"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),

  ('SK061196', '制动与灯光检测', '["灯光制动检测"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),

  ('TOL061197', '检测线设备操作', '["检测设备"]', 'TOOL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),


  ('MED061199', '不合格项告知与复检', '["复检管理"]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[990000001]'),
  ('MED061200', '检测数据上传合规', '["检测数据上传"]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),


  ('SK061280', '摩托车与两轮车检验认知', '["两轮车检验"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[990000002]'),
  ('SK061281', '营运车辆与技术等级评定', '["技术等级评定"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002,990000018]'),


  ('MED061283', '检测收费与票据管理', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[990000001]'),
  ('MED061284', '复检整改建议', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[990000001]'),


  ('MED061286', '检验检测报告存档', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('SK061367', '新能源车辆检验项目', '["新能源检验"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002,990000007]'),


  ('MED061369', '摩托车检验作业', '[]', 'METHOD', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),
  ('SK061370', '危险品运输车辆检验认知', '["危货车辆检验"]', 'SKILL', NULL, '["51-24WP1W0DT7"]', 'STANDARD', 'SK061052', 3, 2, '[990000002]'),


COMMIT;
-- [REVIEW] EXP061202 检验检测经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061132', '定价模型搭建', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


  ('MED061134', '促销与降价策略', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061135', '库龄与周转管理', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061136', '区域价差分析', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061137', '定价策略输出', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061287', '过户与迁档办理', '[]', 'METHOD', NULL, '["JC-1E341I2O8B","JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061288', '拍卖与批售渠道', '["拍卖渠道"]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061289', '金融与物流协同', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061335', '残值曲线与保值率研究', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061353', '拍卖行情跟踪', '[]', 'METHOD', NULL, '["JC-1E341I2O8B"]', 'MINED', 'SK061049', 3, 2, '[990000001]');

COMMIT;


-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 二手车内容运营（职位码: JC-1TXOUOURY1）| 2026-11-29 | 编码区间 MED061139~MED061330 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED061140', '直播卖车运营', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061141', '账号运营与涨粉', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


  ('MED061143', '车型讲解脚本', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061290', '二手车电商运营', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


  ('MED061292', '直播话术与节奏', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061329', '选题库与热点追踪', '[]', 'METHOD', NULL, '["JC-1TXOUOURY1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP061144 内容运营经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061145', '品牌定位与传播', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061146', '营销活动策划', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061147', '媒体投放管理', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061148', '门店形象与物料', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061149', '行业展会参与', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061150', '品牌口碑监测', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061293', '口碑与点评平台运营', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),

  ('MED061294', '异业合作与资源置换', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


  ('MED061332', '会员体系与复购运营', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061336', '品牌大事件营销', '[]', 'METHOD', NULL, '["JC-1QUCRBO1TB"]', 'MINED', 'SK061049', 3, 2, '[990000001]');


-- [REVIEW] EXP061151 品牌营销经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 新能源二手车销售顾问（职位码: JC-1UN0KM87F1）| 2026-11-29 | 编码区间 SK061152~MED061297 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK061152', '新能源二手车车况评估认知', '["电池健康评估"]', 'SKILL', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001,990000007]'),
  ('MED061153', '续航与充电讲解', '["续航讲解"]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


  ('MED061155', '新能源政策补贴解读', '["政策解读"]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061156', '电池衰减与价值沟通', '[]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),


  ('MED061158', '展示与试驾安排', '[]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('EXP061159', '新能源二手车销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"新能源二手车月销5台以上"}', '["JC-1UN0KM87F1"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),


  ('MED061296', '二手车置换链条协同', '[]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]'),
  ('MED061297', '新能源二手车收购评估', '[]', 'METHOD', NULL, '["JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[990000001]');


-- [REVIEW] EXP061159 新能源二手车销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 售后服务专员（职位码: JC-1V84H8TUSW）| 2026-11-29 | 编码区间 SK061079~MED061338 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK061079', '售后服务体系认知', '["售后体系"]', 'SKILL', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001,990000018]'),
  ('MED061080', '服务流程管理', '["服务流程"]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('MED061082', '售后数据分析', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061083', '质保与三包政策应用', '["质保三包"]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'STANDARD', 'SK061053', 3, 2, '[990000016]'),

  ('MED061084', '增值服务设计', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('SK061085', '售后团队协作', '[]', 'SKILL', NULL, '["JC-1V84H8TUSW","JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061203', '客户来电受理', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061204', '服务预约安排', '["预约安排"]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061205', '维修进度反馈', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061206', '投诉工单处理', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061207', '活动通知触达', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('MED061298', '服务目视化管理', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061299', '工位与交车区管理', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('MED061333', '服务现场巡查', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061337', '预约到场与提醒服务', '[]', 'METHOD', NULL, '["JC-1V84H8TUSW"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP061209 服务专员经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('EXP061086', '售后运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营售后业务1个完整年度并达标"}', '["JC-1PN1Q0QGFQ","JC-1J0HD34VJV","JC-1IJXX4HCOD"]', 'LLM_GEN', 'SK061053', 3, 2, NULL),

  ('MED061210', '售后目标与产值管理', '["产值目标管理"]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061211', '团队管理与培训', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061212', '服务质量监控', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061213', '关键客户维护', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061214', '索赔与厂家对接', '["厂家对接"]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061215', '重大投诉处理', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061216', '售后指标复盘', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('MED061301', '客户生命周期运营', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ","JC-1J0HD34VJV","JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061302', '备件与工时价格体系', '[]', 'METHOD', NULL, '["JC-1PN1Q0QGFQ","JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP061086 售后运营经验 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 售后运营主管（职位码: JC-1J0HD34VJV）| 2026-11-29 | 编码区间 MED061218~MED061304 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED061219', '排班与产能规划', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061220', '流程SOP制定', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061221', '工时与成本核算', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061222', '客户流失分析', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061223', '储值与套餐运营', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('TOL061224', '数字化系统推进', '["DMS系统"]', 'TOOL', NULL, '["JC-1J0HD34VJV"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061304', '渠道与小程序运营', '[]', 'METHOD', NULL, '["JC-1J0HD34VJV","JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]');

COMMIT;

-- [REVIEW] EXP061225 运营主管经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061226', '服务旅程设计', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('MED061228', 'NPS与满意度调研', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061229', '神秘客检查', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('MED061231', '线上线下体验融合', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061232', '体验指标监测', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('MED061309', '服务培训与认证体系', '[]', 'METHOD', NULL, '["JC-1IJXX4HCOD"]', 'MINED', 'SK061053', 3, 2, '[990000001]');
COMMIT;


-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 海外售后服务工程师（职位码: JC-10QS1NWOLN）| 2026-11-29 | 编码区间 MED061234~MED061334 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED061234', '海外服务网络支持', '["海外网络支持"]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061235', '出口车辆技术培训', '["技术培训"]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),

  ('MED061236', '海外索赔与备件支持', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061237', '跨时区远程支持', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('MED061239', '出差与驻外服务', '["驻外服务"]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061305', '海外技术资料翻译', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('MED061307', '跨国协作与会议组织', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061310', '海外质保政策差异管理', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('SK061312', '当地法规与认证支持', '["海外法规支持"]', 'SKILL', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),
  ('MED061313', '海外经销商技术考核', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]'),


  ('MED061334', '备件催办与紧急调度', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[990000001]');
COMMIT;


-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 摩托车修理工（职位码: JO-RZ7GV5AIQ）| 2026-11-29 | 编码区间 SK061241~MED061321 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK061241', '两轮车结构认知', '["两轮车结构"]', 'SKILL', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001,990000006]'),

  ('SK061242', '两轮车维修安全规范', '["维修安全规范"]', 'SKILL', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'STANDARD', 'SK061054', 3, 2, '[990000006]'),

  ('TOL061243', '手动工具使用', '["五金工具"]', 'TOOL', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),

  ('MED061244', '维修接待与报价', '["门店接待"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


  ('SK061246', '摩托车发动机检修', '["两轮发动机维修"]', 'SKILL', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001,990000006]'),
  ('SK061247', '传动与离合器维修', '["离合器维修"]', 'SKILL', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


  ('MED061249', '两轮制动系统维修', '["鼓刹碟刹维修"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061250', '电路与点火检修', '["点火检修"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


  ('MED061252', '轮胎与轮组维修', '[]', 'METHOD', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061253', '试车与路试检验', '["路试检验"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


  ('MED061316', '摩托车常见故障速查', '[]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061317', '改装与升级咨询', '["两轮改装咨询"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


  ('MED061319', '防盗与锁具维修', '["锁具维修"]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061320', '季节性保养推荐', '[]', 'METHOD', NULL, '["JO-RZ7GV5AIQ","YL-1V8MN766E9","YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


COMMIT;
-- [REVIEW] EXP061245 两轮车维修经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED061254', '电喷系统诊断', '["电喷诊断"]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


  ('MED061256', '链条与齿轮保养', '["链条保养"]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061257', '故障灯与诊断接口', '["车载诊断使用"]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


  ('MED061259', '维修台账管理', '[]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),

  ('MED061260', '维修交付与讲解', '[]', 'METHOD', NULL, '["YL-1V8MN766E9"]', 'MINED', 'SK061054', 3, 2, '[990000001]');

COMMIT;

-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 电动车维修（职位码: YL-26AR2PKHIJ）| 2026-11-29 | 编码区间 MED061261~MED061324 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新11+复用11) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES
  ('MED061261', '电池检测与更换', '["电池检测"]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001,990000007]'),


  ('MED061263', '线束与插接件检修', '[]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061264', '电动车制动调校', '["碟刹调校"]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


  ('MED061266', '仪表与灯光检修', '[]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061267', '骑行故障诊断', '[]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


  ('MED061322', '控制器程序刷写', '["程序刷写"]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061323', '电机霍尔更换', '["霍尔更换"]', 'METHOD', NULL, '["YL-26AR2PKHIJ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


COMMIT;
-- BATCH: 行业 BOSS-109 汽车后市场 × 职位 自行车与电动自行车维修工（职位码: JO-I2YMXPEBQ）| 2026-11-29 | 编码区间 SK061269~MED061328 | 来源清单 [990000001] 汽车后市场与维修岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/ [990000017] GB/T 30323 二手车鉴定评估技术规范 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000018] 机动车维修管理规定 | 交通运输部 | https://www.mot.gov.cn/ [990000016] 家用汽车产品修理更换退货责任规定 | 国家市场监督管理总局 | https://www.samr.gov.cn/ [990000002] GB 7258 机动车运行安全技术条件 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000007] GB 18384 电动汽车安全要求 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/bzgk/gb/ [990000015] 中国汽车流通协会行业规范 | 中国汽车流通协会 | https://www.cada.cn/ [990000006] 职业技能标准与职业资格目录 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK061269', '自行车机械维修', '["机械维修"]', 'SKILL', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),

  ('SK061270', '变速器调校', '["变速调校"]', 'SKILL', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),

  ('SK061271', '刹车系统调校', '[]', 'SKILL', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),

  ('MED061272', '车轮与辐条校正', '["辐条校正"]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),

  ('MED061273', '中轴与牙盘维修', '["中轴维修"]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),

  ('SK061274', '电动助力系统检修', '["助力检修"]', 'SKILL', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),

  ('MED061275', '内胎与外胎更换', '["补胎换胎"]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),

  ('MED061276', '整车保养与润滑', '[]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),

  ('MED061277', '安全检查与交付', '["交付检查"]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061325', '自行车保养套餐推荐', '[]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),


  ('MED061327', '童车与折叠车检修', '[]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]'),
  ('MED061328', '骑行装备推荐', '[]', 'METHOD', NULL, '["JO-I2YMXPEBQ"]', 'MINED', 'SK061054', 3, 2, '[990000001]');


-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+汽车后市场JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-109 汽车后市场 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480115~EXP480122 | 来源清单 [998300001] | 覆盖: 维修钣喷/二手车/保险救援/美容改装/检验检测/售后运营 6 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量25条中18条无行业限定通用词(EXP061097/061106/061114/061123/061131/061074/061168/061175/061078/061192/061202/061138/061144/061151/061209/061225/061233/061240)已列违规清单；L1缺保险理赔定损类经验码(残差)


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('EXP480115', '有新能源三电维修诊断经验', '["三电维修诊断经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成20台以上新能源车三电系统故障诊断维修"}', '["51-1HQH8YJ286","YL-26AR2PKHIJ"]', 'MINED', 'SK061048', 3, 2, '[998300001]'),

  ('EXP480116', '有事故车定损估价比价经验', '["事故车定损估价经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成100台以上事故车定损估价并多方比价"}', '["51-CBO9E2BUQ","51-1IM5O8TP74"]', 'MINED', 'SK061049', 3, 2, '[998300001]'),

  ('EXP480117', '有二手车检测与车况鉴定经验', '["二手车车况鉴定经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成200台以上二手车检测并出具车况鉴定报告"}', '["51-1IM5O8TP74","51-24WP1W0DT7"]', 'MINED', 'SK061052', 3, 2, '[998300001]'),

  ('EXP480118', '有道路救援现场处置与调度经验', '["道路救援调度经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行100次以上道路救援现场处置或调度指挥"}', '["51-KDK6ADAUV"]', 'MINED', 'SK061050', 3, 2, '[998300001]'),

  ('EXP480119', '有汽车贴膜与漆面美容施工经验', '["汽车贴膜美容经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成100台以上贴膜或漆面美容施工零返工"}', '["51-2RRRUN4OS4","51-M3MVMX6SY"]', 'MINED', 'SK061051', 3, 2, '[998300001]'),

  ('EXP480120', '有售后工单调度与技师派工经验', '["售后工单调度经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理售后工单调度与技师派工满1年且及时率达标"}', '["JC-1J0HD34VJV","JC-1PN1Q0QGFQ"]', 'MINED', 'SK061053', 3, 2, '[998300001]'),

  ('EXP480121', '有二手车过户与置换流程办理经验', '["二手车过户置换经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"办理100台以上二手车过户或置换业务零差错"}', '["51-46OK2TLX5","JC-1UN0KM87F1"]', 'MINED', 'SK061049', 3, 2, '[998300001]'),

  ('EXP480122', '有海外市场售后备件支持经验', '["海外备件支持经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支持1个以上海外市场售后备件计划与供应满1年"}', '["JC-10QS1NWOLN"]', 'MINED', 'SK061053', 3, 2, '[998300001]');
COMMIT;


-- [REVIEW] EXP480116 有事故车定损估价比价经验 待人工复核
-- [REVIEW] EXP480117 有二手车检测与车况鉴定经验 待人工复核


-- [REVIEW] EXP480119 有汽车贴膜与漆面美容施工经验 待人工复核
-- [REVIEW] EXP480120 有售后工单调度与技师派工经验 待人工复核


-- [REVIEW] EXP480122 有海外市场售后备件支持经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
  ('EXP061097', '机电维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成大中小修各10台以上"}', '["51-1HQH8YJ286"]', 'LLM_GEN', 'SK061048', 3, 2, NULL),
  ('EXP061106', '喷漆工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成200面以上喷漆且返工率低"}', '["51-1FBJF064YX"]', 'LLM_GEN', 'SK061048', 3, 2, NULL),
  ('EXP061114', '钣金作业经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成事故车钣金修复50台以上"}', '["51-2CPMOG1Y8I"]', 'LLM_GEN', 'SK061048', 3, 2, NULL),
  ('EXP061123', '评估师经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"累计评估1000台以上且重大误判为零"}', '["51-1IM5O8TP74"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('EXP061131', '收售业务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"月均收车8台且周转30天内"}', '["51-46OK2TLX5"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('EXP061074', '保险救援业务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"处理50起以上事故或救援案件"}', '["51-CBO9E2BUQ","51-KDK6ADAUV"]', 'LLM_GEN', 'SK061050', 3, 2, NULL),
  ('EXP061168', '定损理赔经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年定损300案以上且复核差错率低"}', '["51-CBO9E2BUQ"]', 'LLM_GEN', 'SK061050', 3, 2, NULL),
  ('EXP061175', '救援服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行各类救援200次以上"}', '["51-KDK6ADAUV"]', 'LLM_GEN', 'SK061050', 3, 2, NULL),
  ('EXP061078', '美容服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"日均完成8台以上精洗服务"}', '["51-2RRRUN4OS4"]', 'LLM_GEN', 'SK061051', 3, 2, NULL),
  ('EXP061192', '改装施工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成100台以上整车改装项目"}', '["51-M3MVMX6SY"]', 'LLM_GEN', 'SK061051', 3, 2, NULL),
  ('EXP061202', '检验检测经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作检测线全流程1年以上"}', '["51-24WP1W0DT7"]', 'LLM_GEN', 'SK061052', 3, 2, NULL),
  ('EXP061138', '定价分析经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支撑500台以上库存定价决策"}', '["JC-1E341I2O8B"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('EXP061144', '内容运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"打造过10万粉以上二手车账号"}', '["JC-1TXOUOURY1"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('EXP061151', '品牌营销经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过区域品牌焕新项目"}', '["JC-1QUCRBO1TB"]', 'LLM_GEN', 'SK061049', 3, 2, NULL),
  ('EXP061209', '服务专员经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"日均处理30通以上客户来电"}', '["JC-1V84H8TUSW"]', 'LLM_GEN', 'SK061053', 3, 2, NULL),
  ('EXP061225', '运营主管经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过1次门店运营体系升级"}', '["JC-1J0HD34VJV"]', 'LLM_GEN', 'SK061053', 3, 2, NULL),
  ('EXP061240', '海外服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"驻外或出差支持3个月以上"}', '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK061053', 3, 2, NULL);
COMMIT;
