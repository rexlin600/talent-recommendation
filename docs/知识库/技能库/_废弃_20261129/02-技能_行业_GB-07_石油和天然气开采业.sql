-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-07 石油和天然气开采业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-07（国标门类 GB-B）| 继承源: 02-技能_行业_BOSS-131_石油·石化.sql/SK210805勘探与钻完井+SK210816油气田开发生产
-- 来源:
-- [940000044] SY/T 5087 含硫化氢油气井钻井井控装置配套安装使用维护规范 | 石油工业标准化技术委员会 | https://std.samr.gov.cn/hb/hbQuery
-- [940000045] 海洋石油安全生产规定与海上油气作业规程 | 应急管理部 | https://www.mem.gov.cn
-- 覆盖: 新概念共 33 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-07 石油和天然气开采业 × 职能 地震勘探工程 | 2026-11-29 | 行业码: GB-07（继承自 02-技能_行业_BOSS-131_石油·石化.sql/SK210805勘探与钻完井+SK210816油气田开发生产）| 编码区间 SK601005-SK601007 | 来源: [940000044] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601005', '地震勘探工程', '["物探工程"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', NULL, 1, 2, '["940000044"]'),
  ('SK601006', '三维地震数据采集', '["地震采集施工"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK601005', 2, 2, '["940000044"]'),
  ('SK601007', '静校正与偏移处理', '["地震资料处理"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601005', 2, 2, '["940000044"]');

COMMIT;

-- BATCH: 行业 GB-07 石油和天然气开采业 × 职能 测录井作业 | 2026-11-29 | 行业码: GB-07（继承自 02-技能_行业_BOSS-131_石油·石化.sql/SK210805勘探与钻完井+SK210816油气田开发生产）| 编码区间 SK601008-SK601012 | 来源: [940000044] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601008', '测录井作业', '["测井录井"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', NULL, 1, 2, '["940000044"]'),
  ('SK601009', '综合录井作业', '["录井值守"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601008', 2, 2, '["940000044"]'),
  ('SK601010', '气测录井解释', '["气测解释"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601008', 2, 2, '["940000044"]'),
  ('SK601011', '测井施工作业', '["测井采集"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601008', 2, 2, '["940000044"]'),
  ('SK601012', '岩屑录井描述', '["岩屑描述"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601008', 2, 2, '["940000044"]');

COMMIT;

-- BATCH: 行业 GB-07 石油和天然气开采业 × 职能 海洋油气作业 | 2026-11-29 | 行业码: GB-07（继承自 02-技能_行业_BOSS-131_石油·石化.sql/SK210805勘探与钻完井+SK210816油气田开发生产）| 编码区间 SK601013-SK601017 | 来源: [940000044],[940000045] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601013', '海洋油气作业', '["海上油气生产"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', NULL, 1, 2, '["940000045"]'),
  ('SK601014', '海上钻井平台作业', '["平台钻井作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601013', 2, 2, '["940000045"]'),
  ('SK601015', '水下生产系统安装', '["水下井口安装"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601013', 2, 2, '["940000045"]'),
  ('SK601016', '硫化氢防护作业', '["H2S防护"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK601013', 2, 2, '["940000044"]'),
  ('SK601017', '海上油气集输外输', '["海底管线输油"]', 'SKILL', NULL, '["生产/制造","供应链/采购"]', 'MINED', 'SK601013', 2, 2, '["940000045"]');

COMMIT;

-- BATCH: 行业 GB-07 石油和天然气开采业 × 职能 非常规油气开发 | 2026-11-29 | 行业码: GB-07（继承自 02-技能_行业_BOSS-131_石油·石化.sql/SK210805勘探与钻完井+SK210816油气田开发生产）| 编码区间 SK601018-SK601022 | 来源: [940000044] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601018', '非常规油气开发', '["页岩油气开发"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', NULL, 1, 2, '["940000044"]'),
  ('SK601019', '页岩气水平井开发', '["水平井分段压裂"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK601018', 2, 2, '["940000044"]'),
  ('SK601020', '体积压裂设计与施工', '["工厂化压裂作业"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK601018', 2, 2, '["940000044"]'),
  ('SK601021', '致密油气开发', '["致密储层改造"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK601018', 2, 2, '["940000044"]'),
  ('SK601022', '煤层气排采管理', '["煤层气井排采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601018', 2, 2, '["940000044"]');

COMMIT;

-- BATCH: 行业 GB-07 石油和天然气开采业 × 职能 井下作业 | 2026-11-29 | 行业码: GB-07（继承自 02-技能_行业_BOSS-131_石油·石化.sql/SK210805勘探与钻完井+SK210816油气田开发生产）| 编码区间 SK601023-SK601027 | 来源: [940000044] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601023', '井下作业', '["油水井作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000044"]'),
  ('SK601024', '打捞解卡作业', '["井下打捞"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601023', 2, 2, '["940000044"]'),
  ('SK601025', '堵水调剖施工', '["调剖堵水"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601023', 2, 2, '["940000044"]'),
  ('SK601026', '套损检测修复', '["套管损坏修复"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601023', 2, 2, '["940000044"]'),
  ('SK601027', '连续油管作业', '["连油作业"]', 'TOOL', NULL, '["生产/制造"]', 'MINED', 'SK601023', 2, 2, '["940000044"]');

COMMIT;

-- BATCH: 行业 GB-07 石油和天然气开采业 × 职能 油气处理与集输 | 2026-11-29 | 行业码: GB-07（继承自 02-技能_行业_BOSS-131_石油·石化.sql/SK210805勘探与钻完井+SK210816油气田开发生产）| 编码区间 SK601028-SK601032 | 来源: [940000045] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601028', '油气处理与集输', '["油气田地面工程"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000045"]'),
  ('SK601029', '原油电脱水操作', '["原油脱水"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601028', 2, 2, '["940000045"]'),
  ('SK601030', '天然气脱硫脱水', '["脱硫脱碳操作"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601028', 2, 2, '["940000045"]'),
  ('SK601031', '轻烃回收操作', '["凝析油回收"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601028', 2, 2, '["940000045"]'),
  ('SK601032', '集输管网完整性管理', '["管道完整性评价"]', 'METHOD', NULL, '["质量/工艺","运营"]', 'MINED', 'SK601028', 2, 2, '["940000045"]');

COMMIT;

-- BATCH: 行业 GB-07 石油和天然气开采业 × 职能 注水与井筒完整性 | 2026-11-29 | 行业码: GB-07（继承自 02-技能_行业_BOSS-131_石油·石化.sql/SK210805勘探与钻完井+SK210816油气田开发生产）| 编码区间 SK601033-SK601037 | 来源: [940000044] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601033', '注水与井筒完整性', '["注采井筒管理"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', NULL, 1, 2, '["940000044"]'),
  ('SK601034', '分层注水调配', '["分层配注"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK601033', 2, 2, '["940000044"]'),
  ('SK601035', '注水水质达标处理', '["注入水处理"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK601033', 2, 2, '["940000044"]'),
  ('SK601036', '井口装置维护', '["采油树维护"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601033', 2, 2, '["940000044"]'),
  ('SK601037', '井下安全阀测试', '["安全阀校验"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK601033', 2, 2, '["940000044"]');

COMMIT;

