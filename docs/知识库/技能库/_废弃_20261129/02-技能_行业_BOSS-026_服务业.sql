-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-026 服务业 行业技能树 | 2026-11-29 | Agent G7
-- 行业码: BOSS-026 及子行业 BOSS-027~BOSS-039 / GB-61,GB-62,GB-78,GB-80~82,GB-88~90
-- 职能格: 餐饮门店运营、美容美体服务、美发造型与门店服务、酒店住宿与民宿服务、休闲娱乐运营、运动健身门店服务、保健养生服务、家政上门服务、旅游出行与景区服务、婚庆礼仪与影像服务、宠物生活服务、回收与维修保养、安保保洁与养老照护
-- 来源:
-- [910000110] 家政服务员职业技能等级认定报考指南 | 北京市职业技能鉴定中心 | http://dfs.bjcscn.com/group1/M00/0F/D3/CgAAamPZ9jyAMsGmAARqsFPheXY709.pdf
-- [910000111] 美发师国家职业技能标准 | 人力资源社会保障部 | https://baike.baidu.com/planet/issue?issueId=4554063
-- [910000112] 中式烹调师国家职业技能标准 | 人力资源社会保障部 | https://www.chinaadec.com/n/19024.html
-- [910000113] 餐厅服务员国家职业技能标准 | 人力资源社会保障部 | https://www.gdjnpx.com/pdf/6229ca6fd528d.pdf
-- [910000114] 前厅服务员国家职业标准 | 人社部职业技能鉴定中心 | https://www.cdp.edu.cn/__local/0/5F/D8/3213171BD80C975382D9DBCAB19_91250DDB_64346.pdf
-- [910000115] 客房服务员国家职业技能标准 | 人力资源社会保障部 | https://www.lnmtc.com/uploadfile/ueditor/file/202508/17563621788cd225.pdf
-- [910000116] 健身教练国家职业资格培训鉴定工作手册 | 北京市体育局 | http://tyj.beijing.gov.cn/bjsports/resource/cms/article/460080/1251754/2018101615572243298.pdf
-- [910000117] 保健按摩师国家职业技能标准 | 人力资源社会保障部 | https://shfwypxzx.jnmc.edu.cn/_upload/article/files/c5/37/e3db0c5d4401850799f42055e899/995e98c7-ed25-4708-8bb7-db3e279b5b7a.pdf
-- [910000118] 导游服务规范 GB/T 15971 | 国家标准 | https://baike.baidu.com/item/%E5%AF%BC%E6%B8%B8%E6%9C%8D%E5%8A%A1%E8%A7%84%E8%8C%83/60771589
-- [910000119] 旅游景区讲解服务规范 LB/T 014-2011 | 文化和旅游部 | https://zwgk.mct.gov.cn/zfxxgkml/hybz/202112/t20211207_929623.html
-- [910000120] 旅游民宿基本要求与等级划分 GB/T 41648 | 国家市场监管总局 | https://www.smsy.gov.cn/zwgk/ly/202403/t20240320_2010842.htm
-- [910000121] 宠物美容师国家职业技能标准 | 人力资源社会保障部 | http://114.255.111.133/SYrlzyhshbzb/zcfg/SYzhengqiuyijian/202207/W020220729647207999988.pdf
-- [910000122] 婚庆与影楼服务公开岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- [910000123] 家电维修服务业管理办法 | 商务部 | https://www.moj.gov.cn
-- [910000124] 保安员国家职业技能标准 | 人力资源社会保障部 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020241218499693868026.pdf
-- [910000125] 养老护理员国家职业技能标准（2019年版） | 人力资源社会保障部 | https://mzj.wuhan.gov.cn/zwgk_918/fdzdgk/gysyjs/shbz/shfl/201910/t20191023_1000650.shtml
-- [910000126] 游乐园（场）安全和服务质量标准 | 商务部政策库 | https://policy.mofcom.gov.cn/claw/clawContent.shtml?id=8742
-- [910000127] 娱乐场所管理条例 | 文化和旅游部 | https://zwgk.mct.gov.cn/zfxxgkml/zcfg/xzfg/202012/t20201214_919532.html
-- [910000128] 服务业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 130 条新概念（13 个二级行业职能格） | 缺口: 门店品牌级 SOP 细则、区域特色业态留待后续批次
-- ============================================================

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-027 × 职能 餐饮门店运营 | 2026-11-29 | 行业码: BOSS-027/GB-62 | 编码区间 SK014551-SK014563 | 来源: 910000112 | 覆盖: 13 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014551', '餐饮门店运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014552', '火锅与烧烤门店服务', '["火锅店服务","烧烤店服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014551', 2, 2, '[910000112,910000128]'),
  ('SK014553', '涮制与蘸料调配', '["涮煮火候"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK014552', 3, 2, '[910000112]'),
  ('SK014554', '烤制与炭火管理', '["炭火烤制"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK014552', 3, 2, '[910000112]'),
  ('SK014555', '自助餐服务管理', '["自助餐厅服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014551', 2, 2, '[910000113]'),
  ('SK014556', '快餐出餐时效管控', '["快餐出餐"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014551', 2, 2, '[910000112]'),
  ('SK014557', '小吃档口制作管理', '["档口制作"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK014551', 2, 2, '[910000113]'),
  ('SK014558', '外卖接单核对管理', '["外卖接单"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014551', 2, 2, '[910000112]'),
  ('SK014559', '打包封签管理', '["食安封签"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014558', 3, 2, '[910000112]'),
  ('SK014560', '餐厅开场收档管理', '["开店收档"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014551', 2, 2, '[910000113]'),
  ('SK014561', '餐饮燃气安全检查', '["燃气安全检查"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014560', 3, 2, '[910000128]'),
  ('SK014562', '等位叫号管理', '["排队叫号"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014551', 2, 2, '[910000128]'),
  ('SK014563', '前厅督导实操经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["运营"]', 'MINED', 'SK014551', 2, 2, '[910000128]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014551 餐饮门店运营

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-028 × 职能 美容美体服务 | 2026-11-29 | 行业码: BOSS-028/GB-80 | 编码区间 SK014564-SK014572 | 来源: 910000128 | 覆盖: 9 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014564', '美容美体服务', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014565', '面部经络美容按摩', '["经络美容"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014564', 2, 2, '[910000128]'),
  ('SK014566', '纤体塑形项目服务', '["纤体项目"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014564', 2, 2, '[910000128]'),
  ('SK014567', '减脂塑形项目操作', '[]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014566', 3, 2, '[910000128]'),
  ('SK014568', '体型评估与方案定制', '["体型评估"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014566', 3, 2, '[910000128]'),
  ('SK014569', 'SPA水疗项目服务', '["水疗服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014564', 2, 2, '[910000128]'),
  ('SK014570', '芳香理疗应用', '["芳疗应用"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'LLM_GEN', 'SK014569', 3, 2, NULL),
  ('SK014571', '体验客转化管理', '["体验客转化"]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK014564', 2, 2, '[910000128]'),
  ('SK014572', '美容手法带教考核', '["手法带教"]', 'METHOD', NULL, '["运营","教育/培训"]', 'MINED', 'SK014564', 2, 2, '[910000128]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014564 美容美体服务 / SK014570 芳香理疗应用

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-029 × 职能 美发造型与门店服务 | 2026-11-29 | 行业码: BOSS-029/GB-80 | 编码区间 SK014573-SK014581 | 来源: 910000111 | 覆盖: 9 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014573', '美发造型与门店服务', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014574', '女发设计裁剪', '["女发裁剪"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014573', 2, 2, '[910000111]'),
  ('SK014575', '刘海轮廓修饰', '["刘海修剪"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014574', 3, 2, '[910000111]'),
  ('SK014576', '烫染修复护理', '["烫染修复"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014573', 2, 2, '[910000111]'),
  ('SK014577', '受损发质修护', '["受损发护理"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014576', 3, 2, '[910000111]'),
  ('SK014578', '中式传统理发服务', '["传统理发"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014573', 2, 2, '[910000111]'),
  ('SK014579', '刮脸修面服务', '["修面刮脸"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014578', 3, 2, '[910000111]'),
  ('SK014580', '候客叫号服务', '["门店叫号"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014573', 2, 2, '[910000128]'),
  ('SK014581', '美发电器工具保养', '["美发工具保养"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014573', 2, 2, '[910000111]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014573 美发造型与门店服务

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-030 × 职能 酒店住宿与民宿服务 | 2026-11-29 | 行业码: BOSS-030/GB-61 | 编码区间 SK014582-SK014589 | 来源: 910000120 | 覆盖: 8 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014582', '酒店住宿与民宿服务', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014583', '民宿管家服务', '["民宿管家"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014582', 2, 2, '[910000120]'),
  ('SK014584', '民宿特色体验组织', '["民宿体验活动"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014583', 3, 2, '[910000120]'),
  ('SK014585', '民宿房源线上运营', '["民宿线上运营"]', 'METHOD', NULL, '["运营","市场/品牌"]', 'MINED', 'SK014583', 3, 2, '[910000120]'),
  ('SK014586', '民宿安全自查管理', '["民宿安全自查"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014583', 3, 2, '[910000120]'),
  ('SK014587', '公寓长租住宿服务', '["长租公寓服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014582', 2, 2, '[910000128]'),
  ('SK014588', '公寓入住退租办理', '["公寓入住办理"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014587', 3, 2, '[910000128]'),
  ('SK014589', '民宿经营实操经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"min_years":2}', '["运营"]', 'MINED', 'SK014583', 3, 2, '[910000120]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014582 酒店住宿与民宿服务

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-031 × 职能 休闲娱乐运营 | 2026-11-29 | 行业码: BOSS-031/GB-90 | 编码区间 SK014590-SK014602 | 来源: 910000126 | 覆盖: 13 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014590', '休闲娱乐运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014591', '游乐园运营服务', '["游乐园运营"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014590', 2, 2, '[910000126]'),
  ('SK014592', '游乐设施操作日检', '["游乐设施日检"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014591', 3, 2, '[910000126]'),
  ('SK014593', '游客排队疏导', '["排队疏导"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014591', 3, 2, '[910000126]'),
  ('SK014594', '游乐园应急处置', '["游乐园应急"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014591', 3, 2, '[910000126]'),
  ('SK014595', '游艺电玩场馆服务', '["电玩场馆服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014590', 2, 2, '[910000127]'),
  ('SK014596', '游艺设备币票管理', '["游戏币票管理"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014595', 3, 2, '[910000127]'),
  ('SK014597', '影院放映巡场服务', '["影院巡场"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014590', 2, 2, '[910000128]'),
  ('SK014598', '影院卖品运营', '["卖品运营"]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK014597', 3, 2, '[910000128]'),
  ('SK014599', 'KTV包厢服务', '["量贩KTV服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014590', 2, 2, '[910000127]'),
  ('SK014600', '包厢点歌酒水服务', '[]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014599', 3, 2, '[910000127]'),
  ('SK014601', '包厢轮转清洁管理', '["包厢清洁"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014599', 3, 2, '[910000127]'),
  ('SK014602', '游乐设施操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"min_years":2}', '["运营"]', 'MINED', 'SK014592', 4, 2, '[910000126]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014590 休闲娱乐运营

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-032 × 职能 运动健身门店服务 | 2026-11-29 | 行业码: BOSS-032/GB-89 | 编码区间 SK014603-SK014609 | 来源: 910000116 | 覆盖: 7 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014603', '运动健身门店服务', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014604', '巡场安全督导', '["巡场指导"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014603', 2, 2, '[910000116]'),
  ('SK014605', '健身器械巡检维护', '["器械巡检"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014604', 3, 2, '[910000116]'),
  ('SK014606', '运动康复训练指导', '["康复训练指导"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014603', 2, 2, '[910000116]'),
  ('SK014607', '会籍销售管理', '["会籍销售"]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK014603', 2, 2, '[910000116]'),
  ('SK014608', '会籍卡种设计', '["卡种设计"]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK014607', 3, 2, '[910000116]'),
  ('SK014609', '到店体验转化管理', '["体验转化"]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK014607', 3, 2, '[910000116]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014603 运动健身门店服务

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-033 × 职能 保健养生服务 | 2026-11-29 | 行业码: BOSS-033/GB-80 | 编码区间 SK014610-SK014615 | 来源: 910000117 | 覆盖: 6 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014610', '保健养生服务', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014611', '足部反射区按摩操作', '["反射区按摩"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014610', 2, 2, '[910000117]'),
  ('SK014612', '肩颈舒缓放松手法', '["肩颈放松"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014610', 2, 2, '[910000117]'),
  ('SK014613', '头面部放松推拿', '["头面推拿"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014612', 3, 2, '[910000117]'),
  ('SK014614', '足浴门店服务流程管控', '["足浴服务流程"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014610', 2, 2, '[910000117]'),
  ('SK014615', '养生顾客禁忌筛查', '["禁忌筛查"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014614', 3, 2, '[910000117]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014610 保健养生服务

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-034 × 职能 家政上门服务 | 2026-11-29 | 行业码: BOSS-034/GB-80 | 编码区间 SK014616-SK014624 | 来源: 910000110 | 覆盖: 9 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014616', '家政上门服务', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014617', '居室除尘清洁流程', '["居室清洁"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014616', 2, 2, '[910000110]'),
  ('SK014618', '厨卫深度清洁', '["厨卫清洁"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014617', 3, 2, '[910000110]'),
  ('SK014619', '居家衣物洗涤熨烫', '["居家洗熨"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014616', 2, 2, '[910000110]'),
  ('SK014620', '换季收纳实施', '["换季收纳"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014619', 3, 2, '[910000110]'),
  ('SK014621', '衣橱整理服务', '[]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014619', 3, 2, '[910000110]'),
  ('SK014622', '家宴代厨服务', '["代厨服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014616', 2, 2, '[910000110]'),
  ('SK014623', '上门服务礼仪与边界', '["上户礼仪"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014616', 2, 2, '[910000110]'),
  ('SK014624', '母婴上户实操经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"min_years":2}', '["运营"]', 'MINED', 'SK014616', 2, 2, '[910000110]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014616 家政上门服务

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-035 × 职能 旅游出行与景区服务 | 2026-11-29 | 行业码: BOSS-035/GB-78 | 编码区间 SK014625-SK014633 | 来源: 910000118 | 覆盖: 9 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014625', '旅游出行与景区服务', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014626', '景区门票检票服务', '["检票服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014625', 2, 2, '[910000119]'),
  ('SK014627', '景区定点讲解服务', '["定点讲解"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014625', 2, 2, '[910000119]'),
  ('SK014628', '景区客流疏导巡查', '["客流疏导"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014625', 2, 2, '[910000119]'),
  ('SK014629', '景区应急救助处置', '["景区应急救助"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014628', 3, 2, '[910000119]'),
  ('SK014630', '出境领队服务', '["领队服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014625', 2, 2, '[910000118]'),
  ('SK014631', '出入境行程协助', '["出入境协助"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014630', 3, 2, '[910000118]'),
  ('SK014632', '境外突发事件处置', '["境外应急"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014630', 3, 2, '[910000118]'),
  ('SK014633', '定制行程方案设计', '["定制游设计"]', 'SKILL', NULL, '["运营","设计"]', 'MINED', 'SK014625', 2, 2, '[910000118]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014625 旅游出行与景区服务

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-036 × 职能 婚庆礼仪与影像服务 | 2026-11-29 | 行业码: BOSS-036/GB-88 | 编码区间 SK014634-SK014641 | 来源: 910000122 | 覆盖: 8 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014634', '婚庆礼仪与影像服务', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014635', '婚礼司仪主持执行', '["司仪主持"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014634', 2, 2, '[910000122]'),
  ('SK014636', '婚礼致辞串场设计', '["婚礼串场"]', 'SKILL', NULL, '["运营","设计"]', 'MINED', 'SK014635', 3, 2, '[910000122]'),
  ('SK014637', '手捧花胸花制作', '["手捧花制作"]', 'SKILL', NULL, '["运营","设计"]', 'MINED', 'SK014634', 2, 2, '[910000122]'),
  ('SK014638', '婚礼花艺设计与布置', '["婚礼花艺"]', 'SKILL', NULL, '["运营","设计"]', 'MINED', 'SK014634', 2, 2, '[910000122]'),
  ('SK014639', '写真套系拍摄服务', '["写真拍摄"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014634', 2, 2, '[910000122]'),
  ('SK014640', '写真客片交付管理', '["客片交付"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014639', 3, 2, '[910000122]'),
  ('SK014641', '婚礼执行实操经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"min_years":2}', '["运营"]', 'MINED', 'SK014634', 2, 2, '[910000122]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014634 婚庆礼仪与影像服务

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-037 × 职能 宠物生活服务 | 2026-11-29 | 行业码: BOSS-037/GB-80 | 编码区间 SK014642-SK014647 | 来源: 910000121 | 覆盖: 6 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014642', '宠物生活服务', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014643', '犬种造型修剪技法', '["犬种修剪"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014642', 2, 2, '[910000121]'),
  ('SK014644', '宠物染色装饰服务', '["宠物染色"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014643', 3, 2, '[910000121]'),
  ('SK014645', '上门喂养遛犬服务', '["上门遛犬"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014642', 2, 2, '[910000121]'),
  ('SK014646', '代遛犬只安全管理', '["遛犬安全"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014645', 3, 2, '[910000121]'),
  ('SK014647', '上门喂养照护流程', '["上门喂养"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014645', 3, 2, '[910000121]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014642 宠物生活服务

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-038 × 职能 回收与维修保养 | 2026-11-29 | 行业码: BOSS-038/GB-81+GB-42 | 编码区间 SK014648-SK014667 | 来源: 910000123 | 覆盖: 20 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014648', '回收与维修保养', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014649', '家电上门检修服务', '["家电检修"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014648', 2, 2, '[910000123]'),
  ('SK014650', '家电拆装换件操作', '["家电换件"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014649', 3, 2, '[910000123]'),
  ('SK014651', '上门维修服务规范', '["上门维修规范"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014649', 3, 2, '[910000123]'),
  ('SK014652', '上门维修安全作业规范', '["维修安全作业"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014649', 3, 2, '[910000123]'),
  ('SK014653', '家电清洗保养服务', '["家电清洗养护"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014649', 3, 2, '[910000123]'),
  ('SK014654', '家电安装调试服务', '["安装调试"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014649', 3, 2, '[910000123]'),
  ('SK014655', '制冷设备检修操作', '["制冷检修"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014648', 2, 2, '[910000123]'),
  ('SK014656', '手机屏幕电池更换', '["屏幕电池更换"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014648', 2, 2, '[910000123]'),
  ('SK014657', '数码产品检测维修', '["数码检测维修"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014648', 2, 2, '[910000123]'),
  ('SK014658', '上门取送机服务', '["取送机服务"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK014657', 3, 2, '[910000123]'),
  ('SK014659', '维修配件防伪核验', '["配件核验"]', 'METHOD', NULL, '["运营","质量/工艺"]', 'MINED', 'SK014657', 3, 2, '[910000123]'),
  ('SK014660', '二手手机数据清除服务', '["数据清除"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014657', 3, 2, '[910000123]'),
  ('SK014661', '二手家电回收估价', '["二手家电估价"]', 'SKILL', NULL, '["运营","销售"]', 'MINED', 'SK014648', 2, 2, '[910000123]'),
  ('SK014662', '二手数码质检定级', '["二手质检定级"]', 'SKILL', NULL, '["运营","质量/工艺"]', 'MINED', 'SK014648', 2, 2, '[910000123]'),
  ('SK014663', '废旧物资分类分拣', '["废品分拣"]', 'SKILL', NULL, '["运营","生产/制造"]', 'MINED', 'SK014648', 2, 2, '[910000123]'),
  ('SK014664', '回收物资计量结算', '["回收计量结算"]', 'METHOD', NULL, '["运营","财务/审计"]', 'MINED', 'SK014663', 3, 2, '[910000123]'),
  ('SK014665', '以旧换新业务办理', '["以旧换新"]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK014648', 2, 2, '[910000128]'),
  ('SK014666', '维修带教实操经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"min_years":3}', '["运营"]', 'MINED', 'SK014648', 2, 2, '[910000123]'),
  ('SK014667', '二手回收定价经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"min_years":2}', '["运营"]', 'MINED', 'SK014648', 2, 2, '[910000123]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014648 回收与维修保养

-- BATCH: 行业 BOSS-026 服务业 × 二级行业 BOSS-039 × 职能 安保保洁与养老照护 | 2026-11-29 | 行业码: BOSS-039/GB-82+GB-85 | 编码区间 SK014668-SK014680 | 来源: 910000124 | 覆盖: 13 条 | 缺口: 门店品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK014668', '安保保洁与养老照护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK014669', '出入登记证件查验', '["出入查验"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014668', 2, 2, '[910000124]'),
  ('SK014670', '车辆进出指挥管理', '["车辆指挥"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014669', 3, 2, '[910000124]'),
  ('SK014671', '目标守护执勤', '["守护执勤"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014668', 2, 2, '[910000124]'),
  ('SK014672', '押运交接点验操作', '["押运点验"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014668', 2, 2, '[910000124]'),
  ('SK014673', '通道安全检查操作', '["通道安检"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014668', 2, 2, '[910000124]'),
  ('SK014674', '监控回放取证操作', '["监控取证"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014673', 3, 2, '[910000124]'),
  ('SK014675', '楼道大堂清洁作业', '["楼道清洁"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK014668', 2, 2, '[910000128]'),
  ('SK014676', '楼宇垃圾收集清运', '["垃圾清运"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK014675', 3, 2, '[910000128]'),
  ('SK014677', '上门助洁助浴服务', '["助洁助浴"]', 'SKILL', NULL, '["运营","医疗/护理"]', 'MINED', 'SK014668', 2, 2, '[910000125]'),
  ('SK014678', '上门巡视探访', '["巡视探访"]', 'METHOD', NULL, '["运营","医疗/护理"]', 'MINED', 'SK014668', 2, 2, '[910000125]'),
  ('SK014679', '居家养老风险排查', '["居家风险排查"]', 'METHOD', NULL, '["运营","医疗/护理"]', 'MINED', 'SK014678', 3, 2, '[910000125]'),
  ('SK014680', '失智照护实操经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"min_years":2}', '["医疗/护理"]', 'MINED', 'SK014668', 2, 2, '[910000125]');

COMMIT;
-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK014668 安保保洁与养老照护
