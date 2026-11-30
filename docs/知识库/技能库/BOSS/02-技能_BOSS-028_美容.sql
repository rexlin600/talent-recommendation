-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-028 美容 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-028 美容 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK122160~SK122165 | 来源清单 [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122160', '美容技能域', '["美容技能树"]', 'SKILL', NULL, '["LI-1B7PYC9UX3","JM-27C534VV9N","JB-1O95DNMER1"]', 'STANDARD', NULL, 1, 2, '[992000004]'),
  ('SK122161', '美容技术服务', '[]', 'SKILL', NULL, '["LI-1B7PYC9UX3","JM-27C534VV9N","JB-1O95DNMER1"]', 'STANDARD', 'SK122160', 2, 2, '[992000004]'),
  ('SK122162', '咨询与顾客经营', '[]', 'SKILL', NULL, '["LI-B20GG40YD","MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122160', 2, 2, '[992000004]'),
  ('SK122163', '美甲美睫', '[]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122160', 2, 2, '[992000004]'),
  ('SK122164', '康养与身体护理', '[]', 'SKILL', NULL, '["IN-1I5K57420N","NS-27J4RSX4QN"]', 'STANDARD', 'SK122160', 2, 2, '[992000004]'),
  ('SK122165', '化妆与形象设计', '[]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122160', 2, 2, '[992000004]');
COMMIT;
-- BATCH: 行业 BOSS-028 美容 × 职位 美容美发师（职位码: LI-1B7PYC9UX3）| 2026-11-29 | 编码区间 SK122166~SK122185 | 来源清单 [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122166', '接待咨询与皮肤分析', '["接待皮肤分析"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122167', '面部清洁与卸妆操作', '["面部清洁卸妆"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('MED122168', '面部按摩手法', '[]', 'METHOD', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122169', '面膜调制与敷涂', '["面膜调制敷涂"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122170', '补水保湿护理流程', '["补水保湿护理"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122171', '祛痘控油护理方案', '["祛痘控油方案"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122172', '敏感肌护理与产品选择', '["敏感肌护理"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('TOL122173', '美容仪器操作与消毒', '["美容仪器消毒"]', 'TOOL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122174', '肩颈放松与头部按摩', '["肩颈头部按摩"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122175', '护理档案与皮肤记录', '["护理档案记录"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122176', '消毒卫生与一人一巾', '["一人一巾消毒"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122177', '产品功效知识与推荐', '["产品功效推荐"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122178', '护理流程时间管理', '["护理时间管理"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122179', '顾客过敏史询问登记', '["过敏史登记"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122180', '护理后注意事项交代', '["护理后交代"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122181', '家用护肤指导', '[]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('EXP122182', '有美容师经验与有效健康证', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["美容师一年以上","健康证有效"]}', '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122183', '设备维护与耗材盘点', '["设备耗材盘点"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122184', '续卡销售与疗程设计', '["续卡疗程设计"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122185', '服务礼仪与话术规范', '["服务礼仪话术"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]');
COMMIT;
-- [REVIEW] SK122178 护理流程时间管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122181 家用护肤指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122183 设备维护与耗材盘点 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 美容美甲（职位码: JM-27C534VV9N）| 2026-11-29 | 编码区间 SK122186~SK122203 | 来源清单 [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122186', '手部护理与指缘保养', '["手部指缘保养"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122187', '甲型修剪与打磨塑形', '["甲型修剪塑形"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122188', '甲油胶涂抹与照灯', '["甲油胶照灯"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122189', '卸甲与甲面修复', '["卸甲甲面修复"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122190', '彩绘与贴片工艺', '["彩绘贴片工艺"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122191', '美甲工具一人一消毒', '["美甲工具消毒"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122192', '甲油胶品牌与色板管理', '["色板管理"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122193', '睫毛卷翘与嫁接护理交代', '["嫁接护理交代"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122194', '手部按摩与护手霜护理', '["手部按摩护理"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122195', '指甲健康异常提示转介', '["甲健异常转介"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122196', '款式图册与新款学习', '["款式图册学习"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122197', '美甲台位与排单管理', '["美甲排单管理"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('EXP122198', '有美甲美睫经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["美甲一年以上","款式考核达标"]}', '["JM-27C534VV9N"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122199', '过敏测试与胶水敏感处理', '["胶水过敏处理"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122200', '工作台消毒与通风', '["工作台通风消毒"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122201', '顾客手型与肤色搭配建议', '["手型肤色搭配"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122202', '节日主题款式设计', '["节日主题款式"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122203', '团购到店核销接待', '["团购核销接待"]', 'SKILL', NULL, '["JM-27C534VV9N"]', 'LLM_GEN', 'SK122161', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122192 甲油胶品牌与色板管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122193 睫毛卷翘与嫁接护理交代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122195 指甲健康异常提示转介 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122196 款式图册与新款学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122197 美甲台位与排单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122201 顾客手型与肤色搭配建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122202 节日主题款式设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122203 团购到店核销接待 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 美容/保健/护理类（职位码: JB-1O95DNMER1）| 2026-11-29 | 编码区间 SK122204~SK122222 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122204', '美容院接待与流程引导', '["接待流程引导"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122205', '面部基础护理执行', '["面部基础护理"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122206', '身体保湿与去角质', '["身体保湿去角质"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122207', '肩颈按摩放松服务', '["肩颈按摩放松"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('MED122208', '淋巴引流基础手法', '["淋巴引流手法"]', 'METHOD', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122209', '养生壶与热敷服务', '["热敷服务配合"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122210', '护理室卫生与床品更换', '["护理床品更换"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122211', '香薰与氛围布置', '["香薰氛围布置"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122212', '护理前后对比记录', '["前后对比记录"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122213', '顾客体质与禁忌询问', '["体质禁忌询问"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('EXP122214', '有美容保健复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["美容保健一年以上","手法考核达标"]}', '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('TOL122215', '仪器清洁与维修报修', '["仪器清洁报修"]', 'TOOL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122216', '耗材领用与库存登记', '["耗材库存登记"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122217', '疗程卡管理与排期', '["疗程卡排期"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122218', '转介绍与老客维护', '["转介绍老客维护"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122219', '投诉先响应与安抚', '["投诉先响应安抚"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122220', '仪器安全与皮肤测试', '["仪器皮肤测试"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122221', '护肤知识与话术培训参与', '["话术培训参与"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122222', '淡旺季引流活动执行', '["引流活动执行"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122161', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122209 养生壶与热敷服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122211 香薰与氛围布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122216 耗材领用与库存登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122217 疗程卡管理与排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122221 护肤知识与话术培训参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122222 淡旺季引流活动执行 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 美容/美发/保健（职位码: DZ-2HYYAKHO71）| 2026-11-29 | 编码区间 SK122223~SK122241 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122223', '美容美发双岗服务切换', '["双岗服务切换"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122224', '洗头与头皮放松服务', '["洗头头皮放松"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122225', '吹风造型基础', '[]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122226', '面部护理标准流程执行', '["面部护理流程"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122227', '修面与眉部修整', '["修面眉部修整"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122228', '顾客档案建立与登记', '["顾客档案登记"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122229', '护理与剪发的衔接推荐', '["剪护衔接推荐"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122230', '店内动线与翻台管理', '["动线翻台管理"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122231', '卡项介绍与升单配合', '["卡项升单配合"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('EXP122232', '有美容美发复合岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["双岗复合一年以上","双技能考核达标"]}', '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122233', '卫生检查与公示配合', '["卫生公示配合"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122234', '消毒柜与毛巾管理', '["消毒柜毛巾管理"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122235', '淡场时的电话回访', '["电话回访维护"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122236', '新手带教与流程演示', '["带教流程演示"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122237', '夜间延时服务与预约管理', '["延时预约管理"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122238', '产品试用装与体验卡执行', '["体验卡执行"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122239', '顾客休息区服务', '["休息区服务"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('TOL122240', '设备开关与能耗管理', '["设备能耗管理"]', 'TOOL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122241', '店内促销物料更新', '["促销物料更新"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122161', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122223 美容美发双岗服务切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122230 店内动线与翻台管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122235 淡场时的电话回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122236 新手带教与流程演示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122237 夜间延时服务与预约管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122239 顾客休息区服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122241 店内促销物料更新 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 美容/美发/保健（职位码: YP-1OY5MXONB2）| 2026-11-29 | 编码区间 SK122242~SK122261 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122242', '到店接待与需求询问', '["到店需求询问"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122243', '基础面部护理操作', '["基础面部护理"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122244', '美发洗剪吹辅助', '["洗剪吹辅助"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122245', '保健养生项目介绍', '["养生项目介绍"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122246', '肩颈舒缓操作', '[]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122247', '卫生消毒与公共用具管理', '["公共用具消毒"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122248', '服务记录与卡项核销', '["卡项核销记录"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122249', '店内活动与海报讲解', '["活动海报讲解"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122250', '顾客皮肤与发质档案', '["皮肤发质档案"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('EXP122251', '有综合门店服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["综合门店一年以上","多项目操作达标"]}', '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('TOL122252', '仪器与工具日常保养', '["仪器工具保养"]', 'TOOL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122253', '收银与开单协助', '["收银开单协助"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122254', '团购平台核销与评价引导', '["平台核销评价"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122255', '加班与节庆排班配合', '["节庆排班配合"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122256', '新手跟学与手法练习', '["跟学手法练习"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122257', '顾客休息茶水服务', '["茶水休息服务"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122258', '门店卫生死角清洁', '["卫生死角清洁"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122259', '消毒记录与公示牌更新', '["消毒公示更新"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122260', '产品陈列与补货', '["产品陈列补货"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122261', '顾客投诉登记与转达', '["投诉登记转达"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]');
COMMIT;
-- [REVIEW] SK122249 店内活动与海报讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122253 收银与开单协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122255 加班与节庆排班配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122256 新手跟学与手法练习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122257 顾客休息茶水服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122260 产品陈列与补货 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 美容美发（职位码: 51-2BARBJ7KSA）| 2026-11-29 | 编码区间 SK122262~SK122281 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122262', '综合美容美发门店接待', '["综合门店接待"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122263', '洗发剪发助理操作', '["洗发剪发助理"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122264', '面部护理与仪器配合', '["护理仪器配合"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122265', '美甲美睫基础操作', '["美甲美睫基础"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122266', '养生头疗项目操作', '["头疗项目操作"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122267', '工位消毒与卫生轮值', '["工位卫生轮值"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122268', '顾客卡项与消费记录管理', '["卡项消费记录"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122269', '店内培训与晨会参与', '["培训晨会参与"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122270', '顾客分流与预约协调', '["分流预约协调"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('EXP122271', '有美容美发综合店经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["综合店一年以上","跨项目操作达标"]}', '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122272', '耗材申领与货架整理', '["耗材货架整理"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122273', '毛巾工服送洗与领取', '["毛巾工服送洗"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('TOL122274', '仪器开关机与清洁', '["仪器开关清洁"]', 'TOOL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000004]'),
  ('SK122275', '顾客休息与饮品服务', '["休息饮品服务"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122276', '老客生日与节日关怀', '["生日节日关怀"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122277', '体验客到店转化配合', '["体验客转化配合"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122278', '卫生检查迎检准备', '["卫生迎检准备"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122279', '项目价格与卡项话术', '["卡项价格话术"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122161', 3, 2, '[992000005]'),
  ('SK122280', '新员工操作模拟带训', '["新员工带训"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122161', 3, 2, NULL),
  ('SK122281', '夜间闭店安全检查', '["闭店安全检查"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122161', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122269 店内培训与晨会参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122270 顾客分流与预约协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122272 耗材申领与货架整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122275 顾客休息与饮品服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122280 新员工操作模拟带训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122281 夜间闭店安全检查 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 美容顾问（职位码: LI-B20GG40YD）| 2026-11-29 | 编码区间 SK122282~SK122301 | 来源清单 [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122282', '顾客肤质诊断与报告解读', '["肤质诊断解读"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122283', '护理方案与疗程定制', '["疗程方案定制"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122284', '产品成分与功效讲解', '["成分功效讲解"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122285', '卡项设计与价格组合', '["卡项价格组合"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122286', '到店体验客接待与转化', '["体验客转化"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122287', '老客回访与复购提醒', '["回访复购提醒"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122288', '顾客异议与价格谈判', '["异议价格谈判"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('TOL122289', '美容仪器效果展示', '["仪器效果展示"]', 'TOOL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122290', '会员权益与活动介绍', '["会员权益介绍"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122291', '客户档案与消费偏好记录', '["偏好档案记录"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122292', '投诉与过敏纠纷协助处理', '["过敏纠纷协助"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122293', '销售目标与业绩达成', '["销售业绩达成"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122294', '门店引流活动策划参与', '["引流活动策划"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK122162', 3, 2, NULL),
  ('EXP122295', '有美容顾问经验与转化率达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["顾问一年以上","转化率达标"]}', '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122296', '朋友圈与社群内容运营', '["社群内容运营"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK122162', 3, 2, NULL),
  ('SK122297', '竞品价格与项目调研', '["竞品项目调研"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK122162', 3, 2, NULL),
  ('SK122298', '新客建档与首次沟通', '["新客建档沟通"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122299', '家居护肤搭配建议', '["家居护肤搭配"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122300', '淡季促销话术执行', '["淡季话术执行"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122301', '与护理师的排单衔接', '["排单衔接配合"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK122162', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122294 门店引流活动策划参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122296 朋友圈与社群内容运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122297 竞品价格与项目调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122301 与护理师的排单衔接 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 美容、婚礼、酒店与交通服务（职位码: MN-1QQ0FJ9E3M）| 2026-11-29 | 编码区间 SK122302~SK122321 | 来源清单 [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122302', '新娘跟妆与婚礼化妆服务', '["新娘跟妆服务"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122303', '酒店客房与美容服务衔接', '["客房美容衔接"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'LLM_GEN', 'SK122162', 3, 2, NULL),
  ('SK122304', '交通接送与礼仪服务配合', '["接送礼仪配合"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'LLM_GEN', 'SK122162', 3, 2, NULL),
  ('SK122305', '多场景妆容切换', '[]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122306', '化妆工具消毒与卫生', '["化妆工具消毒"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122307', '顾客肤质评估与妆前护肤', '["妆前护肤评估"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122308', '婚纱造型与头饰搭配', '["婚纱造型搭配"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'LLM_GEN', 'SK122162', 3, 2, NULL),
  ('SK122309', '婚礼当天随行补妆', '["随行补妆服务"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('EXP122310', '有婚礼跟妆经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["跟妆两年以上","婚礼档期零迟到"]}', '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122311', '化妆间整洁与用品归位', '["化妆间归位"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'LLM_GEN', 'SK122162', 3, 2, NULL),
  ('SK122312', '客户试妆与方案确认', '["试妆方案确认"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122313', '多层次粉底与修容技术', '["粉底修容技术"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122314', '假发与发包使用', '["假发发包使用"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122315', '服务时间节点与流程把控', '["时间节点把控"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'LLM_GEN', 'SK122162', 3, 2, NULL),
  ('SK122316', '新人沟通与情绪安抚', '["新人情绪安抚"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'LLM_GEN', 'SK122162', 3, 2, NULL),
  ('SK122317', '酒店入住与行程衔接常识', '["入住行程衔接"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'LLM_GEN', 'SK122162', 3, 2, NULL),
  ('SK122318', '反光与摄影妆效适配', '["摄影妆效适配"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122319', '卸妆与妆后护理交代', '["妆后护理交代"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000004]'),
  ('SK122320', '套餐报价与服务确认单', '["套餐报价确认"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'STANDARD', 'SK122162', 3, 2, '[992000005]'),
  ('SK122321', '婚礼彩排与流程彩排配合', '["婚礼彩排配合"]', 'SKILL', NULL, '["MN-1QQ0FJ9E3M"]', 'LLM_GEN', 'SK122162', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122303 酒店客房与美容服务衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122304 交通接送与礼仪服务配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122308 婚纱造型与头饰搭配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122311 化妆间整洁与用品归位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122315 服务时间节点与流程把控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122316 新人沟通与情绪安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122317 酒店入住与行程衔接常识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122321 婚礼彩排与流程彩排配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 美甲师（职位码: LI-K6U9V1427）| 2026-11-29 | 编码区间 SK122322~SK122341 | 来源清单 [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122322', '手部消毒与美甲前处理', '["美甲前处理消毒"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000004]'),
  ('SK122323', '甲面打磨与上胶工艺', '["甲面打磨上胶"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000004]'),
  ('SK122324', '雕花与立体装饰', '["雕花立体装饰"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000004]'),
  ('SK122325', '日本胶与进口胶操作', '["进口胶操作"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK122163', 3, 2, NULL),
  ('SK122326', '穿戴甲定制与试戴', '["穿戴甲定制"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK122163', 3, 2, NULL),
  ('SK122327', '延长甲加固与修补', '["延长甲修补"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000004]'),
  ('SK122328', '美甲摄影与作品集', '["美甲摄影作品集"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK122163', 3, 2, NULL),
  ('SK122329', '胶量控制与成本节约', '["胶量成本控制"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK122163', 3, 2, NULL),
  ('SK122330', '美睫款式设计与嫁接', '["美睫款式嫁接"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000004]'),
  ('SK122331', '卸甲钳与死皮剪安全使用', '["死皮剪安全使用"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000005]'),
  ('EXP122332', '有美甲师资格与经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["美甲两年以上","持美甲师培训证"]}', '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000004]'),
  ('SK122333', '工作台一人一换消毒', '["一人一换消毒"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000005]'),
  ('SK122334', '新款研发与打卡练习', '["新款研发练习"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK122163', 3, 2, NULL),
  ('SK122335', '顾客档案与款式偏好记录', '["款式偏好记录"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000005]'),
  ('SK122336', '旺季排单与加班管理', '["旺季排单加班"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK122163', 3, 2, NULL),
  ('SK122337', '甲油胶库存与色号管理', '["色号库存管理"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK122163', 3, 2, NULL),
  ('SK122338', '指甲受损与养护建议', '["指甲养护建议"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000004]'),
  ('SK122339', '团购与平台评价维护', '["平台评价维护"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000005]'),
  ('SK122340', '美甲灯光与拍摄背景', '["拍摄灯光背景"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK122163', 3, 2, NULL),
  ('SK122341', '店内卫生与锐器处置', '["锐器处置规范"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'STANDARD', 'SK122163', 3, 2, '[992000005]');
COMMIT;
-- [REVIEW] SK122325 日本胶与进口胶操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122326 穿戴甲定制与试戴 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122328 美甲摄影与作品集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122329 胶量控制与成本节约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122334 新款研发与打卡练习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122336 旺季排单与加班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122337 甲油胶库存与色号管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122340 美甲灯光与拍摄背景 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 美容与康养（职位码: IN-1I5K57420N）| 2026-11-29 | 编码区间 SK122342~SK122361 | 来源清单 [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122342', '养生美容项目组合设计', '["养生美容组合"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122343', '经络疏通与刮痧基础', '["经络刮痧基础"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122344', '艾灸辅助与温灸服务', '["艾灸温灸服务"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122345', '泡浴与足浴服务流程', '["泡浴足浴流程"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122346', '身体排毒项目讲解', '["排毒项目讲解"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122164', 3, 2, NULL),
  ('SK122347', '亚健康顾客接待与转介', '["亚健康转介"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122348', '养生房温度与卫生管理', '["养生房卫生管理"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122349', '美容与康养双卡设计', '["双卡组合设计"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122350', '顾客体质辨识与登记', '["体质辨识登记"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('EXP122351', '有美容康养复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["康养美容一年以上","手法与理论双达标"]}', '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122352', '孕期与经期服务禁忌', '["孕经服务禁忌"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122353', '养生茶饮与餐单推荐', '["养生茶饮推荐"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122164', 3, 2, NULL),
  ('TOL122354', '仪器类养生项目操作', '["仪器养生操作"]', 'TOOL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122355', '疗程效果追踪与回访', '["疗程追踪回访"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122356', '康养知识晨课与培训', '["康知晨课培训"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122164', 3, 2, NULL),
  ('SK122357', '养生房布草与消毒', '["养生房布草消毒"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122358', '顾客睡眠与作息建议', '["睡眠作息建议"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122164', 3, 2, NULL),
  ('SK122359', '淡旺季养生主题月执行', '["主题月执行"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122164', 3, 2, NULL),
  ('SK122360', '护理意外与应急处理', '["护理应急处理"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122361', '顾客隐私与档案保密', '["隐私档案保密"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]');
COMMIT;
-- [REVIEW] SK122346 身体排毒项目讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122353 养生茶饮与餐单推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122356 康养知识晨课与培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122358 顾客睡眠与作息建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122359 淡旺季养生主题月执行 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 医疗卫生/美容保健类（职位码: NS-27J4RSX4QN）| 2026-11-29 | 编码区间 SK122362~SK122381 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122362', '医美与生美边界常识', '["医美生美边界"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122363', '皮肤类型与常见问题识别', '["皮肤问题识别"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122364', '消毒隔离与院感基础', '["消毒隔离院感"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122365', '美容器械卫生管理', '["器械卫生管理"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122366', '顾客健康史询问记录', '["健康史询问记录"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122367', '护理异常与就医提示', '["异常就医提示"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122368', '面颈部护理规范操作', '["面颈护理规范"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122369', '美容产品索证与台账', '["产品索证台账"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('EXP122370', '有医疗美容机构辅助经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["医美机构辅助一年以上","无菌操作合格"]}', '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122371', '术前术后皮肤管理配合', '["术后皮肤管理"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122372', '一次性耗材使用与处置', '["一次性耗材处置"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122373', '顾客知情同意引导', '["知情同意引导"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122374', '美容室空气与物表消毒', '["空气物表消毒"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122375', '投诉与不良事件上报', '["不良事件上报"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122376', '医用敷料与护肤品区分', '["敷料护肤区分"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'LLM_GEN', 'SK122164', 3, 2, NULL),
  ('SK122377', '紫外线与光疗防护常识', '["光疗防护常识"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000004]'),
  ('SK122378', '养生与美容顾客分流接待', '["顾客分流接待"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'LLM_GEN', 'SK122164', 3, 2, NULL),
  ('SK122379', '健康宣教材料讲解', '["健康宣教讲解"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'LLM_GEN', 'SK122164', 3, 2, NULL),
  ('EXP122380', '有护理员或卫训背景加分项', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有卫训背景","护理机构经历"]}', '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]'),
  ('SK122381', '门店与机构的转诊衔接', '["转诊衔接配合"]', 'SKILL', NULL, '["NS-27J4RSX4QN"]', 'STANDARD', 'SK122164', 3, 2, '[992000005]');
COMMIT;
-- [REVIEW] SK122376 医用敷料与护肤品区分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122378 养生与美容顾客分流接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122379 健康宣教材料讲解 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-028 美容 × 职位 化妆师（职位码: LI-RIRXBWTY）| 2026-11-29 | 编码区间 SK122382~SK122401 | 来源清单 [992000004] 美容师国家职业技能标准(2019年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232781.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122382', '妆前护肤与底妆打底', '["妆前打底"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122383', '粉底选色与遮瑕', '["粉底遮瑕"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122384', '眉形设计与描画', '["眉形设计描画"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122385', '眼影眼线与睫毛处理', '["眼妆睫毛处理"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122386', '腮红修容与高光', '["腮红修容高光"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122387', '唇妆设计与持久定妆', '["唇妆定妆"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122388', '发型与整体造型搭配', '["发型造型搭配"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122389', '影楼写真妆容', '[]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122390', '舞台妆与浓妆技巧', '["舞台浓妆技巧"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122391', '化妆刷具清洗消毒', '["刷具清洗消毒"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000005]'),
  ('SK122392', '彩妆产品备妆箱管理', '["备妆箱管理"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'LLM_GEN', 'SK122165', 3, 2, NULL),
  ('SK122393', '新娘妆与敬酒妆切换', '["新娘敬酒切换"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('EXP122394', '有化妆师经验与作品集', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["化妆师两年以上","有婚礼或影楼作品"]}', '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122395', '试妆与妆面确认单', '["试妆确认单"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000005]'),
  ('SK122396', '补妆跟妆服务流程', '["跟妆补妆流程"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122397', '肤色与脸型适配分析', '["肤色脸型分析"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122398', '卸妆与皮肤护理建议', '["卸妆护理建议"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000004]'),
  ('SK122399', '化妆间卫生与耗材清点', '["化妆间耗材清点"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000005]'),
  ('SK122400', '顾客皮肤过敏预处理测试', '["过敏预处理测试"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122165', 3, 2, '[992000005]'),
  ('SK122401', '新妆面研究与潮流跟进', '["新妆面研究"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'LLM_GEN', 'SK122165', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122392 彩妆产品备妆箱管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122401 新妆面研究与潮流跟进 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100010] BOSS-028 美容 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-028_美容.sql
-- BATCH: 行业 BOSS-028 美容 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420148~EXP420159 | 来源清单 [998100010] | 覆盖: 12条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420148', '面部护理手法经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 人次以上面部护理服务"}', '["LI-1B7PYC9UX3"]', 'MINED', 'SK122161', 3, 2, '[998100010]'),
  ('EXP420149', '嫁接睫毛操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 200 人次以上嫁接睫毛服务"}', '["JM-27C534VV9N"]', 'MINED', 'SK122163', 3, 2, '[998100010]'),
  ('EXP420150', '身体经络推拿经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 人次以上身体经络推拿"}', '["JB-1O95DNMER1"]', 'MINED', 'SK122164', 3, 2, '[998100010]'),
  ('EXP420151', '头皮养护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 200 人次以上头皮养护服务"}', '["DZ-2HYYAKHO71"]', 'MINED', 'SK122161', 3, 2, '[998100010]'),
  ('EXP420152', '美容仪器操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"熟练操作 3 种以上美容仪器并完成培训带教"}', '["YP-1OY5MXONB2"]', 'MINED', 'SK122161', 3, 2, '[998100010]'),
  ('EXP420153', '美发烫染操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 人次以上烫染操作与效果达标"}', '["51-2BARBJ7KSA"]', 'MINED', 'SK122161', 3, 2, '[998100010]'),
  ('EXP420154', '美容卡项销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续 2 个季度以上达成卡项销售目标"}', '["LI-B20GG40YD"]', 'MINED', 'SK122162', 3, 2, '[998100010]'),
  ('EXP420155', '日式美甲款式定制经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 款以上日式美甲款式定制"}', '["LI-K6U9V1427"]', 'MINED', 'SK122163', 3, 2, '[998100010]'),
  ('EXP420156', '新娘跟妆全流程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 30 场以上新娘跟妆全流程服务"}', '["LI-RIRXBWTY"]', 'MINED', 'SK122165', 3, 2, '[998100010]'),
  ('EXP420157', '婚礼现场造型补妆经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"驻场完成 20 场以上婚礼现场造型与补妆"}', '["MN-1QQ0FJ9E3M"]', 'MINED', 'SK122165', 3, 2, '[998100010]'),
  ('EXP420158', '医美皮肤管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在医美机构从事皮肤管理 1 年以上"}', '["NS-27J4RSX4QN"]', 'MINED', 'SK122164', 3, 2, '[998100010]'),
  ('EXP420159', '养生 SPA 服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 人次以上养生 SPA 服务"}', '["IN-1I5K57420N"]', 'MINED', 'SK122164', 3, 2, '[998100010]');
COMMIT;
-- [REVIEW] EXP420148 面部护理手法经验 待人工复核
-- [REVIEW] EXP420149 嫁接睫毛操作经验 待人工复核
-- [REVIEW] EXP420150 身体经络推拿经验 待人工复核
-- [REVIEW] EXP420151 头皮养护经验 待人工复核
-- [REVIEW] EXP420152 美容仪器操作经验 待人工复核
-- [REVIEW] EXP420153 美发烫染操作经验 待人工复核
-- [REVIEW] EXP420154 美容卡项销售经验 待人工复核
-- [REVIEW] EXP420155 日式美甲款式定制经验 待人工复核
-- [REVIEW] EXP420156 新娘跟妆全流程经验 待人工复核
-- [REVIEW] EXP420157 婚礼现场造型补妆经验 待人工复核
-- [REVIEW] EXP420158 医美皮肤管理经验 待人工复核
-- [REVIEW] EXP420159 养生 SPA 服务经验 待人工复核
