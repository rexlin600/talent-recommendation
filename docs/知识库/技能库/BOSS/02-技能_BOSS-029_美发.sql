-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-029 美发 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-029 美发 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK122402~SK122407 | 来源清单 [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122402', '美发技能域', '["美发技能树"]', 'SKILL', NULL, '["LI-10RH6Y9HLU","LI-1B7PYC9UX3","58-7WI2SDGPF"]', 'STANDARD', NULL, 1, 2, '[992000006]'),
  ('SK122403', '洗剪吹与助理服务', '[]', 'SKILL', NULL, '["LI-1B7PYC9UX3","58-7WI2SDGPF","51-2BARBJ7KSA"]', 'STANDARD', 'SK122402', 2, 2, '[992000006]'),
  ('SK122404', '烫染造型技术', '[]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122402', 2, 2, '[992000006]'),
  ('SK122405', '头皮养护与头疗', '[]', 'SKILL', NULL, '["IN-1I5K57420N","FJ-L42ATX1XP"]', 'STANDARD', 'SK122402', 2, 2, '[992000006]'),
  ('SK122406', '咨询与发质诊断', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122402', 2, 2, '[992000006]'),
  ('SK122407', '美发门店经营管理', '[]', 'SKILL', NULL, '["LI-27NQ4688KD","LI-2H5LGG7IMY"]', 'STANDARD', 'SK122402', 2, 2, '[992000006]');
COMMIT;
-- BATCH: 行业 BOSS-029 美发 × 职位 发型师（职位码: LI-10RH6Y9HLU）| 2026-11-29 | 编码区间 SK122408~SK122427 | 来源清单 [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122408', '发式设计与脸型适配', '["发式脸型设计"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122409', '男士推剪与渐变', '["男士推剪渐变"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122410', '层次修剪与刘海设计', '["层次刘海修剪"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122411', '冷烫与热烫操作', '["冷热烫操作"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122412', '杠具排列与上卷技巧', '["杠具排列上卷"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122413', '烫前测试与药水配比', '["烫前测试配比"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122414', '漂发与褪色控制', '["漂发褪色控制"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122415', '染膏调配与刷染手法', '["染膏调配刷染"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122416', '补染与发根打底', '["补染发根打底"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122417', '吹风造型与打理教学', '["吹风打理教学"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('TOL122418', '电棒卷与造型工具运用', '["电棒造型运用"]', 'TOOL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122419', '头皮隔离与染烫防护', '["头皮隔离防护"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122420', '受损发质评估与方案调整', '["受损发评估调整"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('TOL122421', '剪发工具磨剪与保养', '["磨剪保养"]', 'TOOL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122422', '发型拍照与作品积累', '["发型作品积累"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'LLM_GEN', 'SK122404', 3, 2, NULL),
  ('SK122423', '接发与无痕接发', '["无痕接发"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122424', '刘海烫与空气感造型', '["刘海烫造型"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122425', '染烫投诉与修复处理', '["染烫投诉修复"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000005]'),
  ('EXP122426', '有发型师经验与高级认证', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["发型师三年以上","持美发师高级证"]}', '["LI-10RH6Y9HLU"]', 'STANDARD', 'SK122404', 3, 2, '[992000006]'),
  ('SK122427', '助理带教与晋升辅导', '["助理带教晋升"]', 'SKILL', NULL, '["LI-10RH6Y9HLU"]', 'LLM_GEN', 'SK122404', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122422 发型拍照与作品积累 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122427 助理带教与晋升辅导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容美发师（职位码: LI-1B7PYC9UX3）| 2026-11-29 | 编码区间 SK122428~SK122447 | 来源清单 [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122428', '洗发冲水与水温控制', '["洗发冲水水温"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122429', '坐洗躺洗流程规范', '["坐躺洗流程"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122430', '头部按摩与穴位按压', '["头部穴位按摩"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122431', '护发素发膜涂抹蒸焗', '["发膜蒸焗操作"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122432', '毛巾围布与衣领防护', '["围布衣领防护"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122433', '吹风机梳具使用基础', '["吹风梳具基础"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122434', '发型师跟学持剪站位', '["持剪站位跟学"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122435', '工具清洁与梳子消毒', '["梳子清洁消毒"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122436', '顾客发型需求转述', '["发型需求转述"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122437', '洗护产品卖点介绍', '["洗护卖点介绍"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('EXP122438', '有美发助理与美容双岗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["双岗一年以上","洗护手法达标"]}', '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122439', '碎发清扫与工位整理', '["碎发清扫整理"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122440', '预约到店与排号通知', '["预约排号通知"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122441', '一次性围布纸巾管理', '["一次性围布管理"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122442', '头皮屑与头皮异常提示', '["头皮异常提示"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122443', '烫染药水领取与登记', '["药水领取登记"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122444', '打蜡护理项目辅助', '["打蜡项目辅助"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122445', '门店卫生轮值与消毒', '["卫生轮值消毒"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122446', '顾客饮品与杂志服务', '["饮品杂志服务"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122447', '晚班收档与工具归位', '["收档工具归位"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK122403', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122439 碎发清扫与工位整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122440 预约到店与排号通知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122442 头皮屑与头皮异常提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122446 顾客饮品与杂志服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122447 晚班收档与工具归位 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美发/美容（职位码: 58-7WI2SDGPF）| 2026-11-29 | 编码区间 SK122448~SK122467 | 来源清单 [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122448', '男女士洗剪吹全流程', '["洗剪吹全流程"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('TOL122449', '推剪电剪使用与刀头保养', '["电剪刀头保养"]', 'TOOL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122450', '修面刮脸与热毛巾敷面', '["修面刮脸热敷"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122451', '吹风直发与卷发造型', '["直卷吹风造型"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122452', '染发辅助与刷药配合', '["染发刷药配合"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122453', '健康证与卫生规范执行', '["健康证卫生执行"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122454', '顾客头皮敏感询问', '["头皮敏感询问"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122455', '工具酒精喷消毒流程', '["工具酒精消毒"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122456', '发廊动线与轮位安排', '["发廊轮位安排"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122457', '发型产品推销配合', '["发型产品推销"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('EXP122458', '有美发美容双项服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["双项服务一年以上","洗剪吹考核达标"]}', '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('TOL122459', '碎发吸尘器使用', '["碎发吸尘使用"]', 'TOOL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122460', '洗头床清洁与毛巾更换', '["洗头床清洁更换"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122461', '老人儿童剪发耐心服务', '["老幼剪发服务"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122462', '节日延时与会员短信', '["延时会员短信"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122463', '产品试用与头皮护理推荐', '["头皮护理推荐"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122464', '新手排位与客流高峰补位', '["高峰补位"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122465', '发型相册与选款引导', '["选款相册引导"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122466', '剪发价格体系介绍', '["剪发价格介绍"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122467', '店内转介绍与好评引导', '["转介绍好评引导"]', 'SKILL', NULL, '["58-7WI2SDGPF"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]');
COMMIT;
-- [REVIEW] SK122456 发廊动线与轮位安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122461 老人儿童剪发耐心服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122462 节日延时与会员短信 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122464 新手排位与客流高峰补位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122465 发型相册与选款引导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容美发（职位码: 51-2BARBJ7KSA）| 2026-11-29 | 编码区间 SK122468~SK122487 | 来源清单 [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122468', '门店晨会与当日目标宣导', '["晨会目标宣导"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122469', '洗发剪吹标准流程执行', '["标准洗剪吹执行"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122470', '烫染助理与卷杠辅助', '["烫染卷杠辅助"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122471', '染后护色洗护建议', '["染后护色建议"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122472', '头皮清洁与去屑服务', '["头皮去屑服务"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122473', '工位消毒与剪具浸泡', '["剪具浸泡消毒"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122474', '发型师助理升级考核', '["助理升级考核"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122475', '顾客资料与消费频次记录', '["消费频次记录"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('EXP122476', '有连锁美发门店经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["连锁美发一年以上","流程考核达标"]}', '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122477', '洗护套盒与年卡销售', '["套盒年卡销售"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122478', '晚间预约与到店确认', '["晚间预约确认"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122479', '新员工消毒规范培训', '["消毒规范培训"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122480', '毛巾浴巾分类收纳', '["毛巾分类收纳"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122481', '节日主题发型活动执行', '["主题发型活动"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122482', '顾客烫染间隔提醒', '["烫染间隔提醒"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122483', '碎发处理与颈部清扫', '["碎发颈部清扫"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122484', '发型产品开瓶与效期', '["产品开瓶效期"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122485', '会员生日剪发权益执行', '["生日剪发权益"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122486', '门店灯光音乐氛围调节', '["灯光氛围调节"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122487', '店内安全生产与防火', '["店内安全生产防火"]', 'SKILL', NULL, '["51-2BARBJ7KSA"]', 'LLM_GEN', 'SK122403', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122468 门店晨会与当日目标宣导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122478 晚间预约与到店确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122481 节日主题发型活动执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122483 碎发处理与颈部清扫 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122486 门店灯光音乐氛围调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122487 店内安全生产与防火 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容/美发/保健（职位码: DZ-2HYYAKHO71）| 2026-11-29 | 编码区间 SK122488~SK122506 | 来源清单 [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122488', '男士精剪与造型定型', '["男士精剪定型"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122489', '洗护按摩与头皮放松', '["洗护头皮放松"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122490', '染发后锁色护理', '["染后锁色护理"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122491', '免洗护发与精油涂抹', '["免洗精油涂抹"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122492', '工具高温消毒柜使用', '["高温消毒柜使用"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122493', '门店价目表与项目讲解', '["价目表讲解"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122494', '顾客发型史与禁忌登记', '["发型史禁忌登记"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('EXP122495', '有美发保健复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["复合岗位一年以上","美发技能达标"]}', '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122496', '剪发推剪角度与手位', '["推剪角度手位"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('TOL122497', '头皮检测仪初步观察', '["头皮检测观察"]', 'TOOL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122498', '顾客饮品与休息安排', '["饮品休息安排"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122499', '淡场外呼与预约邀约', '["外呼预约邀约"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122500', '新人跟岗与流程培训', '["跟岗流程培训"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122501', '卫生公示与健康证上墙', '["公示健康证上墙"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122502', '碎发地面随时清扫', '["碎发地面清扫"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122503', '染烫药水开单与领用', '["药水开单领用"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122504', '顾客储值与升单话术', '["储值升单话术"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122505', '店内活动物料摆放', '["活动物料摆放"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122506', '晚班断电与安全检查', '["断电安全检查"]', 'SKILL', NULL, '["DZ-2HYYAKHO71"]', 'LLM_GEN', 'SK122403', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122498 顾客饮品与休息安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122500 新人跟岗与流程培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122502 碎发地面随时清扫 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122505 店内活动物料摆放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122506 晚班断电与安全检查 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容/美发/保健（职位码: YP-1OY5MXONB2）| 2026-11-29 | 编码区间 SK122507~SK122522 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml | 覆盖: 新建16词复用4词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122507', '接待问询与发型诉求记录', '["发型诉求记录"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122508', '基础洗吹与简单修剪', '["基础洗吹修剪"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122509', '烫染辅助与看管计时', '["烫染看管计时"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122510', '护发发膜项目操作', '["发膜项目操作"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122511', '公共用具与围布消毒', '["围布公共消毒"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122512', '门店海报与活动讲解', '["海报活动讲解"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('EXP122513', '有美发洗护岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["洗护岗一年以上","手法流程达标"]}', '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('TOL122514', '剪刀推剪清洁上油', '["剪刀清洁上油"]', 'TOOL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122515', '发质干枯受损提醒', '["干枯受损提醒"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122516', '顾客发型拍照留存', '["发型拍照留存"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122517', '排班补位与高峰支援', '["排班高峰支援"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122518', '跟师学习与手法打卡', '["跟师手法打卡"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122519', '茶水与休息区整理', '["休息区整理"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122520', '卫生死角与下水口清洁', '["下水口清洁"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122521', '产品陈列与效期检查', '["陈列效期检查"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122522', '平台核销与好评引导', '["平台好评引导"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]');
COMMIT;
-- [REVIEW] SK122512 门店海报与活动讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122516 顾客发型拍照留存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122517 排班补位与高峰支援 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122519 茶水与休息区整理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容/保健/护理类（职位码: JB-1O95DNMER1）| 2026-11-29 | 编码区间 SK122523~SK122541 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122523', '洗剪吹接待与轮位叫号', '["轮位叫号接待"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122524', '洗发双水与护发素选择', '["双水护发选择"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122525', '头部经络放松按摩', '["头部经络放松"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122526', '发尾修剪与打薄', '["发尾修剪打薄"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122527', '工具与毛巾高温消毒', '["毛巾高温消毒"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122528', '顾客皮肤发质复合档案', '["皮肤发质复合档案"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122529', '美容美发项目交叉推荐', '["项目交叉推荐"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('EXP122530', '有美容保健美发三岗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["三岗复合一年以上","多项目操作达标"]}', '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122531', '吹风定型与免打理发型的打理教学', '["免打理教学"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000006]'),
  ('SK122532', '碎发清理与颈刷使用', '["颈刷碎发清理"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122533', '消毒台账与晨检记录', '["消毒台账晨检"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122534', '老客偏好与忌口发记录', '["老客偏好记录"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122535', '店内培训与新品学习', '["新品学习培训"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122536', '染烫过敏史确认', '[]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122537', '产品试用装管理', '["试用装管理"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122538', '顾客休息与手机充电服务', '["手机充电服务"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122539', '转卡转店与退卡初判', '["转卡退卡初判"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
  ('SK122540', '晚班收档与次日备品', '["收档次日备品"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122403', 3, 2, NULL),
  ('SK122541', '突发停电与顾客安抚', '["停电顾客安抚"]', 'SKILL', NULL, '["JB-1O95DNMER1"]', 'LLM_GEN', 'SK122403', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122532 碎发清理与颈刷使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122535 店内培训与新品学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122538 顾客休息与手机充电服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122540 晚班收档与次日备品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122541 突发停电与顾客安抚 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容顾问（职位码: LI-B20GG40YD）| 2026-11-29 | 编码区间 SK122542~SK122561 | 来源清单 [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122542', '发质诊断与头皮检测解读', '["发质头皮诊断"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000006]'),
  ('SK122543', '烫染方案定制与报价', '["烫染方案报价"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000006]'),
  ('SK122544', '发质受损评估与修复疗程', '["受损修复疗程"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000006]'),
  ('SK122545', '头皮护理卡项设计', '["头皮卡项设计"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('SK122546', '发型顾问式沟通与期望管理', '["顾问期望管理"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000006]'),
  ('SK122547', '染烫风险与效果告知', '["染烫风险告知"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('SK122548', '发型照片与风格库管理', '["风格照片库"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK122406', 3, 2, NULL),
  ('SK122549', '顾客发史与过敏档案', '["发史过敏档案"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('SK122550', '发型师排单与档期协调', '["发型师档期协调"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK122406', 3, 2, NULL),
  ('SK122551', '体验客到店转化与升单', '["体验客升单"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('SK122552', '老客回访与护理复购', '["护理复购回访"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('EXP122553', '有美发顾问经验与客单达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["美发顾问一年以上","客单达标"]}', '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('SK122554', '洗护家居产品搭配销售', '["家居洗护搭配"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('SK122555', '社群发型打卡运营', '["社群发型打卡"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK122406', 3, 2, NULL),
  ('SK122556', '差评与染烫纠纷协助', '["染烫纠纷协助"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('SK122557', '会员权益与生日发型权益', '["生日发型权益"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('SK122558', '竞店价格与活动调研', '["竞店活动调研"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK122406', 3, 2, NULL),
  ('SK122559', '团购客接待与核销', '["团购客核销"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('SK122560', '开学季与春节档营销执行', '["节日档营销执行"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]'),
  ('SK122561', '店内转介绍与带新奖励', '["转介绍带新奖励"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'STANDARD', 'SK122406', 3, 2, '[992000005]');
COMMIT;
-- [REVIEW] SK122548 发型照片与风格库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122550 发型师排单与档期协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122555 社群发型打卡运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122558 竞店价格与活动调研 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容与康养（职位码: IN-1I5K57420N）| 2026-11-29 | 编码区间 SK122562~SK122581 | 来源清单 [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122562', '头疗SPA操作流程', '["头疗SPA流程"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('TOL122563', '头皮检测仪操作与报告', '["头皮检测报告"]', 'TOOL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('TOL122564', '水氧头疗与仪器清洗', '["水氧头疗清洗"]', 'TOOL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122565', '头部刮痧与经络疏通', '["头部刮痧疏通"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122566', '养发馆项目组合与讲解', '["养发项目讲解"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122567', '脱发焦虑顾客沟通与转介', '["脱发沟通转介"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122568', '头疗房布草与消毒', '["头疗房布草消毒"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122569', '养生头疗套餐设计', '["头疗套餐设计"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122570', '精油选择与剂量控制', '["精油剂量控制"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('EXP122571', '有养发头疗项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["头疗一年以上","头皮知识考核达标"]}', '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122572', '头皮清洁剂与药液管理', '["头皮药液管理"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122573', '疗程效果影像对比记录', '["疗程影像对比"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122574', '头疗后吹整与造型', '["头疗后吹整"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122575', '顾客睡眠与压力询问', '["睡眠压力询问"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122576', '头部按摩手法培训参与', '["按摩手法培训"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122577', '疗程卡进度与续单提醒', '["疗程续单提醒"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122578', '养发知识晨课与考核', '["养发晨课考核"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'LLM_GEN', 'SK122405', 3, 2, NULL),
  ('TOL122579', '高温蒸焗仪安全操作', '["蒸焗仪安全操作"]', 'TOOL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122580', '顾客档案与隐私保护', '["档案隐私保护"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122581', '淡旺季头疗主题活动', '["头疗主题活动"]', 'SKILL', NULL, '["IN-1I5K57420N"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]');
COMMIT;
-- [REVIEW] SK122578 养发知识晨课与考核 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容保健（职位码: FJ-L42ATX1XP）| 2026-11-29 | 编码区间 SK122582~SK122601 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122582', '头疗接待与疗程介绍', '["头疗接待介绍"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122583', '头皮清洁与角质调理', '["头皮角质调理"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122584', '头部穴位按摩手法', '["头部穴位手法"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122585', '养发膜与蒸汽焗油', '["蒸汽焗油操作"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122586', '控油去屑防脱项目操作', '["防脱项目操作"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('TOL122587', '头疗仪器日常保养', '["头疗仪器保养"]', 'TOOL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122588', '养发产品搭配推荐', '["养发产品推荐"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122589', '疗程记录与回访', '["疗程记录回访"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122590', '头疗区卫生与毛巾消毒', '["头疗毛巾消毒"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('EXP122591', '有养发馆服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["养发馆一年以上","手法考核达标"]}', '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122592', '顾客头皮类型判断', '["头皮类型判断"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122593', '护发素精华开瓶效期', '["精华开瓶效期"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122594', '顾客吹整与出门整理', '["吹整出门整理"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122595', '头疗与美发服务衔接', '["头疗美发衔接"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000005]'),
  ('SK122596', '排队高峰与加位安排', '["高峰加位安排"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'LLM_GEN', 'SK122405', 3, 2, NULL),
  ('SK122597', '新人头疗手法带教', '["头疗手法带教"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'STANDARD', 'SK122405', 3, 2, '[992000006]'),
  ('SK122598', '顾客感受反馈与力度调整', '["力度反馈调整"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'LLM_GEN', 'SK122405', 3, 2, NULL),
  ('SK122599', '养生茶饮与头部护理搭配', '["茶饮头部搭配"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'LLM_GEN', 'SK122405', 3, 2, NULL),
  ('SK122600', '淡场朋友圈头疗素材', '["头疗素材运营"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'LLM_GEN', 'SK122405', 3, 2, NULL),
  ('SK122601', '夜间收档与仪器断电', '["仪器断电收档"]', 'SKILL', NULL, '["FJ-L42ATX1XP"]', 'LLM_GEN', 'SK122405', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122596 排队高峰与加位安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122598 顾客感受反馈与力度调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122599 养生茶饮与头部护理搭配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122600 淡场朋友圈头疗素材 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122601 夜间收档与仪器断电 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容美发店经理（职位码: LI-27NQ4688KD）| 2026-11-29 | 编码区间 SK122602~SK122618 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html [992000006] 美发师国家职业技能标准(2018年版) | 人社部办公厅 | https://chinajob.mohrss.gov.cn/h5/c/2019-01-04/232782.shtml | 覆盖: 新建17词复用3词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122602', '发型师排班与工位管理', '["发型师排班工位"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122603', '助理培养与升级体系', '["助理升级体系"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000006]'),
  ('SK122604', '客单价与连单率管理', '["客单连单管理"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122605', '卡项设计与预售活动', '["卡项预售活动"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122606', '顾客投诉与染烫事故处理', '["染烫事故处理"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122607', '卫生许可与证照管理', '["证照卫生管理"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122608', '耗材采购与库存盘点', '["耗材采购盘点"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('SK122609', '选址商圈与客流分析', '["商圈客流分析"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('SK122610', '员工招聘与离职管理', '["招聘离职管理"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('SK122611', '发型师提成与薪酬设计', '["提成薪酬设计"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122612', '线上平台与团购运营', '["平台团购运营"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('EXP122613', '有美发门店经理经验与盈利记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["店长经理两年以上","盈利门店记录"]}', '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122614', '晨夕会与目标追踪', '["晨夕会目标追踪"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('SK122615', '防疫消毒制度落实', '["消毒制度落实"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122616', '水电能耗与成本控制', '["水电能耗控制"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('SK122617', '会员体系与储值风控', '["储值风控管理"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122618', '周边商户异业联盟', '["异业商户联盟"]', 'SKILL', NULL, '["LI-27NQ4688KD"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]');
COMMIT;
-- [REVIEW] SK122608 耗材采购与库存盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122609 选址商圈与客流分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122610 员工招聘与离职管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122614 晨夕会与目标追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122616 水电能耗与成本控制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容美发店经营者（职位码: LI-2H5LGG7IMY）| 2026-11-29 | 编码区间 SK122619~SK122638 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122619', '美发店选址与装修规划', '["选址装修规划"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122620', '开店证照与消防手续', '["证照消防手续"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122621', '合伙人协议与股权分配', '["合伙股权分配"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('SK122622', '加盟品牌与自营决策', '["加盟自营决策"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('SK122623', '启动资金与现金流测算', '["资金现金流测算"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('SK122624', '定价策略与客单模型', '["定价客单模型"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122625', '开业活动与蓄客方案', '["开业蓄客方案"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122626', '人员编制与师傅合伙模式', '["人员合伙模式"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122627', '供应链与产品品牌选择', '["供应链品牌选择"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122628', '盈亏平衡与月度复盘', '["盈亏月度复盘"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122629', '连锁复制与第二门店筹划', '["第二门店筹划"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('EXP122630', '有开店与持续盈利经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["经营美发店三年以上","持续盈利记录"]}', '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122631', '税费记账与合规经营', '["税费合规经营"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122632', '劳动用工与社保合规', '["用工社保合规"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122633', '客诉舆情与品牌口碑', '["客诉舆情口碑"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('TOL122634', '数字化收银与会员系统选型', '["会员系统选型"]', 'TOOL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122635', '装修风格与客群定位', '["装修客群定位"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('SK122636', '社区关系与异业资源', '["社区异业资源"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'STANDARD', 'SK122407', 3, 2, '[992000005]'),
  ('SK122637', '风险预案与退租止损', '["退租止损预案"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'LLM_GEN', 'SK122407', 3, 2, NULL),
  ('SK122638', '行业展会与技术采购', '["展会技术采购"]', 'SKILL', NULL, '["LI-2H5LGG7IMY"]', 'LLM_GEN', 'SK122407', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122621 合伙人协议与股权分配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122622 加盟品牌与自营决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122623 启动资金与现金流测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122629 连锁复制与第二门店筹划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122635 装修风格与客群定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122637 风险预案与退租止损 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122638 行业展会与技术采购 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-029 美发 × 职位 美容/美发/保健（职位码: YP-1OY5MXONB2）修正批次 | 2026-11-29 | 编码区间 SK122639~SK122642 | 来源清单 [992000005] 美容美发业管理暂行办法 商务部令2004年第19号 | 商务部 | https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/200503/t20050316_143838.html | 覆盖: 跨文件配对去重后补4词至20关联 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
('SK122639', '洗发椅高度与姿势调节', '["洗发椅姿势调节"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
('SK122640', '药水气味与通风管理', '["药水通风管理"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
('SK122641', '发型预约到场提醒', '["预约到场提醒"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]'),
('SK122642', '洗护小样赠送与讲解', '["洗护小样赠送"]', 'SKILL', NULL, '["YP-1OY5MXONB2"]', 'STANDARD', 'SK122403', 3, 2, '[992000005]');
COMMIT;

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100011] BOSS-029 美发 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-029_美发.sql
-- BATCH: 行业 BOSS-029 美发 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420160~EXP420171 | 来源清单 [998100011] | 覆盖: 12条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420160', '精剪造型经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 500 人次以上精剪造型服务"}', '["LI-10RH6Y9HLU"]', 'MINED', 'SK122404', 3, 2, '[998100011]'),
  ('EXP420161', '洗剪吹标准服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行 6 个月以上洗剪吹标准服务流程"}', '["LI-1B7PYC9UX3"]', 'MINED', 'SK122403', 3, 2, '[998100011]'),
  ('EXP420162', '染发色度调配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 200 人次以上染发色度调配"}', '["58-7WI2SDGPF"]', 'MINED', 'SK122404', 3, 2, '[998100011]'),
  ('EXP420163', '连锁门店标准化服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在连锁美发门店执行标准化服务 1 年以上"}', '["51-2BARBJ7KSA"]', 'MINED', 'SK122403', 3, 2, '[998100011]'),
  ('EXP420164', '头皮检测诊断经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 人次以上头皮检测与方案建议"}', '["DZ-2HYYAKHO71"]', 'MINED', 'SK122405', 3, 2, '[998100011]'),
  ('EXP420165', '助理洗护带教经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带教 3 名以上助理完成洗护岗位晋升"}', '["YP-1OY5MXONB2"]', 'MINED', 'SK122403', 3, 2, '[998100011]'),
  ('EXP420166', '烫发杠具排列经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 200 人次以上烫发杠具排列设计"}', '["JB-1O95DNMER1"]', 'MINED', 'SK122404', 3, 2, '[998100011]'),
  ('EXP420167', '发型方案推介经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"累计达成 100 单以上发型方案推介转化"}', '["LI-B20GG40YD"]', 'MINED', 'SK122406', 3, 2, '[998100011]'),
  ('EXP420168', '头疗项目操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 人次以上头疗项目操作"}', '["IN-1I5K57420N"]', 'MINED', 'SK122405', 3, 2, '[998100011]'),
  ('EXP420169', '养发产品销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续 2 个季度以上达成养发产品销售目标"}', '["FJ-L42ATX1XP"]', 'MINED', 'SK122405', 3, 2, '[998100011]'),
  ('EXP420170', '美发门店业绩管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理美发门店业绩 4 个季度以上并达标"}', '["LI-27NQ4688KD"]', 'MINED', 'SK122407', 3, 2, '[998100011]'),
  ('EXP420171', '美发门店选址开业经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 2 家以上美发门店的选址与开业"}', '["LI-2H5LGG7IMY"]', 'MINED', 'SK122407', 3, 2, '[998100011]');
COMMIT;
-- [REVIEW] EXP420160 精剪造型经验 待人工复核
-- [REVIEW] EXP420161 洗剪吹标准服务经验 待人工复核
-- [REVIEW] EXP420162 染发色度调配经验 待人工复核
-- [REVIEW] EXP420163 连锁门店标准化服务经验 待人工复核
-- [REVIEW] EXP420164 头皮检测诊断经验 待人工复核
-- [REVIEW] EXP420165 助理洗护带教经验 待人工复核
-- [REVIEW] EXP420166 烫发杠具排列经验 待人工复核
-- [REVIEW] EXP420167 发型方案推介经验 待人工复核
-- [REVIEW] EXP420168 头疗项目操作经验 待人工复核
-- [REVIEW] EXP420169 养发产品销售经验 待人工复核
-- [REVIEW] EXP420170 美发门店业绩管理经验 待人工复核
-- [REVIEW] EXP420171 美发门店选址开业经验 待人工复核
