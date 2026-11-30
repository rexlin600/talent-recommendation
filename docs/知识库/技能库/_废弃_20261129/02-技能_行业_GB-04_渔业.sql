-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-04 渔业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-04（国标门类 GB-A）| 继承源: 02-技能_批次B_实体产业.sql/SK202266水产养殖树、02-技能_行业_BOSS-145/SK014768水产养殖技术
-- 来源:
-- [940000037] SC/T 9101 淡水池塘养殖水排放要求 | 农业农村部渔业渔政管理局 | https://yyj.moa.gov.cn/tzgg/201803/P020190508600900289725.pdf
-- [940000038] 渔业捕捞许可管理规定 | 农业农村部 | https://yyj.moa.gov.cn
-- [940000051] 国家职业技能标准查询平台（农林牧渔与矿山工种全文） | 人力资源社会保障部技能人才评价工作网 | https://www.osta.org.cn
-- 覆盖: 新概念共 36 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-04 渔业 × 职能 水产苗种繁育 | 2026-11-29 | 行业码: GB-04（继承自 02-技能_批次B_实体产业.sql/SK202266水产养殖树、02-技能_行业_BOSS-145/SK014768水产养殖技术）| 编码区间 SK600906-SK600910 | 来源: [940000051] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600906', '水产苗种繁育', '["苗种生产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000051"]'),
  ('SK600907', '亲本选择培育', '["亲鱼培育"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600906', 2, 2, '["940000051"]'),
  ('SK600908', '人工催产孵化', '["人工繁殖催产"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600906', 2, 2, '["940000051"]'),
  ('SK600909', '苗种开口培育', '["水花培育"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600906', 2, 2, '["940000051"]'),
  ('SK600910', '苗种标粗分池', '["标粗培育"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600906', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-04 渔业 × 职能 池塘养殖 | 2026-11-29 | 行业码: GB-04（继承自 02-技能_批次B_实体产业.sql/SK202266水产养殖树、02-技能_行业_BOSS-145/SK014768水产养殖技术）| 编码区间 SK600911-SK600915 | 来源: [940000037],[940000051] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600911', '池塘养殖', '["池塘养鱼"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000037"]'),
  ('SK600912', '池塘工程化改造', '["池塘标准化改造"]', 'SKILL', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK600911', 2, 2, '["940000037"]'),
  ('SK600913', '增氧与底质管理', '["底质改良"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600911', 2, 2, '["940000037"]'),
  ('SK600914', '驯化投喂管理', '["投饵驯化"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600911', 2, 2, '["940000051"]'),
  ('SK600915', '越冬并塘管理', '["鱼类越冬管理"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600911', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-04 渔业 × 职能 工厂化养殖 | 2026-11-29 | 行业码: GB-04（继承自 02-技能_批次B_实体产业.sql/SK202266水产养殖树、02-技能_行业_BOSS-145/SK014768水产养殖技术）| 编码区间 SK600916-SK600919 | 来源: [940000037],[940000051] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600916', '工厂化养殖', '["设施渔业"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', NULL, 1, 2, '["940000037"]'),
  ('SK600917', '循环水系统运维', '["RAS运维"]', 'TOOL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK600916', 2, 2, '["940000037"]'),
  ('SK600918', '生物滤池管理', '["生物填料管理"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK600916', 2, 2, '["940000037"]'),
  ('SK600919', '工厂化苗种培育', '["室内育苗"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600916', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-04 渔业 × 职能 海水养殖 | 2026-11-29 | 行业码: GB-04（继承自 02-技能_批次B_实体产业.sql/SK202266水产养殖树、02-技能_行业_BOSS-145/SK014768水产养殖技术）| 编码区间 SK600920-SK600924 | 来源: [940000038] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600920', '海水养殖', '["海水增养殖"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000038"]'),
  ('SK600921', '海带紫菜养殖', '["藻类养殖"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600920', 2, 2, '["940000038"]'),
  ('SK600922', '对虾养殖管理', '["南美白对虾养殖"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600920', 2, 2, '["940000038"]'),
  ('SK600923', '贝类筏式养殖', '["扇贝养殖"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600920', 2, 2, '["940000038"]'),
  ('SK600924', '深水网箱养殖', '["抗风浪网箱"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600920', 2, 2, '["940000038"]');

COMMIT;

-- BATCH: 行业 GB-04 渔业 × 职能 捕捞作业 | 2026-11-29 | 行业码: GB-04（继承自 02-技能_批次B_实体产业.sql/SK202266水产养殖树、02-技能_行业_BOSS-145/SK014768水产养殖技术）| 编码区间 SK600925-SK600930 | 来源: [940000038],[940000051] | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600925', '捕捞作业', '["海洋捕捞"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000038"]'),
  ('SK600926', '渔网具装配修补', '["网具编织修补"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600925', 2, 2, '["940000051"]'),
  ('SK600927', '探鱼仪使用', '["鱼探仪操作"]', 'TOOL', NULL, '["生产/制造"]', 'MINED', 'SK600925', 2, 2, '["940000051"]'),
  ('SK600928', '拖网作业', '["底拖网作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600925', 2, 2, '["940000038"]'),
  ('SK600929', '围网作业', '["灯光围网"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600925', 2, 2, '["940000038"]'),
  ('SK600930', '钓具作业', '["延绳钓作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600925', 2, 2, '["940000038"]');

COMMIT;

-- BATCH: 行业 GB-04 渔业 × 职能 渔船安全 | 2026-11-29 | 行业码: GB-04（继承自 02-技能_批次B_实体产业.sql/SK202266水产养殖树、02-技能_行业_BOSS-145/SK014768水产养殖技术）| 编码区间 SK600931-SK600934 | 来源: [940000038],[940000051] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600931', '渔船安全', '["渔业船舶安全"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', NULL, 1, 2, '["940000038"]'),
  ('SK600932', '渔船轮机维护', '["渔船机舱管理"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600931', 2, 2, '["940000051"]'),
  ('SK600933', '渔船救生消防检查', '["救生设备检查"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK600931', 2, 2, '["940000038"]'),
  ('SK600934', '渔业通信值守', '["渔业电台值守"]', 'METHOD', NULL, '["生产/制造","运营"]', 'MINED', 'SK600931', 2, 2, '["940000038"]');

COMMIT;

-- BATCH: 行业 GB-04 渔业 × 职能 水产病害防治 | 2026-11-29 | 行业码: GB-04（继承自 02-技能_批次B_实体产业.sql/SK202266水产养殖树、02-技能_行业_BOSS-145/SK014768水产养殖技术）| 编码区间 SK600935-SK600938 | 来源: [940000051] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600935', '水产病害防治', '["鱼病防治服务"]', 'SKILL', NULL, '["生产/制造","医疗/护理"]', 'MINED', NULL, 1, 2, '["940000051"]'),
  ('SK600936', '水产药敏检测', '["药敏试验"]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK600935', 2, 2, '["940000051"]'),
  ('SK600937', '渔用疫苗免疫', '["鱼用疫苗注射"]', 'SKILL', NULL, '["生产/制造","医疗/护理"]', 'MINED', 'SK600935', 2, 2, '["940000051"]'),
  ('SK600938', '渔药处方用药管理', '["渔药使用记录"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK600935', 2, 2, '["940000051"]');

COMMIT;

-- BATCH: 行业 GB-04 渔业 × 职能 养殖尾水治理 | 2026-11-29 | 行业码: GB-04（继承自 02-技能_批次B_实体产业.sql/SK202266水产养殖树、02-技能_行业_BOSS-145/SK014768水产养殖技术）| 编码区间 SK600939-SK600941 | 来源: [940000037] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK600939', '养殖尾水治理', '["尾水处理"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', NULL, 1, 2, '["940000037"]'),
  ('SK600940', '尾水沉淀净化', '["生态沟渠净化"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK600939', 2, 2, '["940000037"]'),
  ('SK600941', '尾水排放监测', '["尾水水质监测"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK600939', 2, 2, '["940000037"]');

COMMIT;

