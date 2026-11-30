-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-03 畜牧业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-03（国标门类 GB-A）| 继承源: 02-技能_批次B_实体产业.sql/SK202254畜牧养殖树+SK202261动物防疫树、02-技能_行业_BOSS-145/SK014763畜牧渔业服务
-- 来源:
-- [940000033] 家畜繁殖员等8个国家职业技能标准（人社厅发〔2020〕21号） | 人力资源社会保障部办公厅 农业农村部办公厅 | https://www.chinaabr.org.cn/zhiye/42.html
-- [940000051] 国家职业技能标准查询平台（农林牧渔与矿山工种全文） | 人力资源社会保障部技能人才评价工作网 | https://www.osta.org.cn
-- 覆盖: 新概念共 37 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-03 畜牧业 × 职能 生猪养殖 | 2026-11-29 | 行业码: GB-03（继承自 02-技能_批次B_实体产业.sql/SK202254畜牧养殖树+SK202261动物防疫树、02-技能_行业_BOSS-145/SK014763畜牧渔业服务）| 编码区间 SK600869-SK600874 | 来源: [940000033] | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600869', '生猪养殖', '["养猪生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000033"]'),
  ('SK600870', '母猪饲养管理', '["能繁母猪管理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600869', 2, 2, '["940000033"]'),
  ('SK600871', '哺乳仔猪护理', '["仔猪护理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600869', 2, 2, '["940000033"]'),
  ('SK600872', '保育猪管理', '["保育舍管理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600869', 2, 2, '["940000033"]'),
  ('SK600873', '育肥猪饲养管理', '["育肥舍管理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600869', 2, 2, '["940000033"]'),
  ('SK600874', '批次化生产管理', '["猪场批次生产"]', 'METHOD', NULL, '["生产/制造","运营"]', 'MINED', 'SK600869', 2, 2, '["940000033"]');

COMMIT;

-- BATCH: 行业 GB-03 畜牧业 × 职能 牛羊养殖 | 2026-11-29 | 行业码: GB-03（继承自 02-技能_批次B_实体产业.sql/SK202254畜牧养殖树+SK202261动物防疫树、02-技能_行业_BOSS-145/SK014763畜牧渔业服务）| 编码区间 SK600875-SK600880 | 来源: [940000033],[940000051] | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600875', '牛羊养殖', '["牛羊饲养"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000033"]'),
  ('SK600876', '奶牛饲养管理', '["奶牛养殖"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600875', 2, 2, '["940000033"]'),
  ('SK600877', '肉牛育肥饲养', '["肉牛育肥"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600875', 2, 2, '["940000033"]'),
  ('SK600878', '肉羊舍饲饲养', '["肉羊养殖"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600875', 2, 2, '["940000033"]'),
  ('SK600879', '羔羊培育护理', '["羔羊护理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600875', 2, 2, '["940000033"]'),
  ('SK600880', '草场轮牧管理', '["轮牧计划"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600875', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-03 畜牧业 × 职能 家禽养殖 | 2026-11-29 | 行业码: GB-03（继承自 02-技能_批次B_实体产业.sql/SK202254畜牧养殖树+SK202261动物防疫树、02-技能_行业_BOSS-145/SK014763畜牧渔业服务）| 编码区间 SK600881-SK600885 | 来源: [940000033] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600881', '家禽养殖', '["养鸡生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000033"]'),
  ('SK600882', '蛋鸡饲养管理', '["蛋鸡养殖"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600881', 2, 2, '["940000033"]'),
  ('SK600883', '肉鸡饲养管理', '["白羽肉鸡饲养"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600881', 2, 2, '["940000033"]'),
  ('SK600884', '水禽饲养管理', '["鸭鹅饲养"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600881', 2, 2, '["940000033"]'),
  ('SK600885', '产蛋期光照管理', '["光照程序管理"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600881', 2, 2, '["940000033"]');

COMMIT;

-- BATCH: 行业 GB-03 畜牧业 × 职能 特种经济动物养殖 | 2026-11-29 | 行业码: GB-03（继承自 02-技能_批次B_实体产业.sql/SK202254畜牧养殖树+SK202261动物防疫树、02-技能_行业_BOSS-145/SK014763畜牧渔业服务）| 编码区间 SK600886-SK600889 | 来源: [940000051] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600886', '特种经济动物养殖', '["特养"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000051"]'),
  ('SK600887', '蜜蜂养殖管理', '["养蜂生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600886', 2, 2, '["940000051"]'),
  ('SK600888', '家蚕饲养管理', '["养蚕生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600886', 2, 2, '["940000051"]'),
  ('SK600889', '特种毛皮动物饲养', '["狐貉饲养"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600886', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-03 畜牧业 × 职能 饲草料保障 | 2026-11-29 | 行业码: GB-03（继承自 02-技能_批次B_实体产业.sql/SK202254畜牧养殖树+SK202261动物防疫树、02-技能_行业_BOSS-145/SK014763畜牧渔业服务）| 编码区间 SK600890-SK600893 | 来源: [940000033] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600890', '饲草料保障', '["饲草料生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000033"]'),
  ('SK600891', '粗饲料加工调制', '["秸秆氨化"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600890', 2, 2, '["940000033"]'),
  ('SK600892', '精饲料配合设计', '["配方设计"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600890', 2, 2, '["940000033"]'),
  ('SK600893', '全混合日粮制作', '["TMR制作"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600890', 2, 2, '["940000033"]');

COMMIT;

-- BATCH: 行业 GB-03 畜牧业 × 职能 繁育技术 | 2026-11-29 | 行业码: GB-03（继承自 02-技能_批次B_实体产业.sql/SK202254畜牧养殖树+SK202261动物防疫树、02-技能_行业_BOSS-145/SK014763畜牧渔业服务）| 编码区间 SK600894-SK600898 | 来源: [940000033] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600894', '繁育技术', '["繁殖技术"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', NULL, 1, 2, '["940000033"]'),
  ('SK600895', '家畜人工授精', '["人工输精"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600894', 2, 2, '["940000033"]'),
  ('SK600896', '胚胎移植作业', '["胚移作业"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600894', 2, 2, '["940000033"]'),
  ('SK600897', '同期发情处理', '["同步发情"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600894', 2, 2, '["940000033"]'),
  ('SK600898', '种畜禽选育管理', '["种畜禽管理"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600894', 2, 2, '["940000033"]');

COMMIT;

-- BATCH: 行业 GB-03 畜牧业 × 职能 兽医临床 | 2026-11-29 | 行业码: GB-03（继承自 02-技能_批次B_实体产业.sql/SK202254畜牧养殖树+SK202261动物防疫树、02-技能_行业_BOSS-145/SK014763畜牧渔业服务）| 编码区间 SK600899-SK600902 | 来源: [940000033],[940000051] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600899', '兽医临床', '["兽医诊疗"]', 'SKILL', NULL, '["医疗/护理"]', 'MINED', NULL, 1, 2, '["940000033"]'),
  ('SK600900', '家畜普通病诊疗', '["内科病诊疗"]', 'SKILL', NULL, '["医疗/护理"]', 'MINED', 'SK600899', 2, 2, '["940000033"]'),
  ('SK600901', '家禽疫病诊疗', '["禽病诊疗"]', 'SKILL', NULL, '["医疗/护理"]', 'MINED', 'SK600899', 2, 2, '["940000033"]'),
  ('SK600902', '兽用检验与影像辅助', '["兽医化验"]', 'TOOL', NULL, '["医疗/护理"]', 'MINED', 'SK600899', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-03 畜牧业 × 职能 智慧养殖 | 2026-11-29 | 行业码: GB-03（继承自 02-技能_批次B_实体产业.sql/SK202254畜牧养殖树+SK202261动物防疫树、02-技能_行业_BOSS-145/SK014763畜牧渔业服务）| 编码区间 SK600903-SK600905 | 来源: [940000051] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600903', '智慧养殖', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK600904', '精准饲喂系统使用', '["智能饲喂站"]', 'TOOL', NULL, '["生产/制造"]', 'MINED', 'SK600903', 2, 2, '["940000051"]'),
  ('SK600905', '养殖环控系统运维', '["环控器运维"]', 'TOOL', NULL, '["生产/制造"]', 'MINED', 'SK600903', 2, 2, '["940000051"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条（source_ids=NULL 待人工复核）: SK600903 智慧养殖

