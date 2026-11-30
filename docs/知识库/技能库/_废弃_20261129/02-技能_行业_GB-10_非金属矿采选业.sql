-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 GB-10 非金属矿采选业 行业技能树（国标大类阶段） | 2026-11-29 | Agent G10
-- 行业码: GB-10（国标门类 GB-B）| 继承源: 02-技能_批次B_实体产业.sql/SK203161露天+SK203191破碎磨矿+SK203204分选树、02-技能_行业_BOSS-132/SK210860选矿+SK210871
-- 来源:
-- [940000046] GB 16423-2020 金属非金属矿山安全规程 | 应急管理部 国家矿山安全监察局 | https://www.chinamine-safety.gov.cn/zfxxgk/fdzdgknr/zcfg/hybz_01/fmks/202012/P020201223408397922917.pdf
-- [940000048] 非金属矿行业绿色矿山建设规范（DZ/T 0318 等） | 自然资源部 | https://www.mnr.gov.cn
-- 覆盖: 新概念共 23 条（EXPERIENCE 0 条）| 缺口: 品牌级与地方细则留待后续批次
-- ============================================================
-- BATCH: 行业 GB-10 非金属矿采选业 × 职能 石灰石与砂石矿山 | 2026-11-29 | 行业码: GB-10（继承自 02-技能_批次B_实体产业.sql/SK203161露天+SK203191破碎磨矿+SK203204分选树、02-技能_行业_BOSS-132/SK210860选矿+SK210871）| 编码区间 SK601085-SK601088 | 来源: [940000048] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601085', '石灰石与砂石矿山', '["灰岩砂石开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000048"]'),
  ('SK601086', '石灰石露天开采', '["灰岩采剥作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601085', 2, 2, '["940000048"]'),
  ('SK601087', '机制砂石骨料生产', '["机制砂加工"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601085', 2, 2, '["940000048"]'),
  ('SK601088', '砂岩矿开采', '["硅砂开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601085', 2, 2, '["940000048"]');

COMMIT;

-- BATCH: 行业 GB-10 非金属矿采选业 × 职能 饰面石材矿山 | 2026-11-29 | 行业码: GB-10（继承自 02-技能_批次B_实体产业.sql/SK203161露天+SK203191破碎磨矿+SK203204分选树、02-技能_行业_BOSS-132/SK210860选矿+SK210871）| 编码区间 SK601089-SK601092 | 来源: [940000048] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601089', '饰面石材矿山', '["石材矿山开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000048"]'),
  ('SK601090', '大理石荒料开采', '["大理石矿山锯切"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601089', 2, 2, '["940000048"]'),
  ('SK601091', '花岗石锯切开采', '["花岗石荒料开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601089', 2, 2, '["940000048"]'),
  ('SK601092', '荒料整形检验', '["荒料验收"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK601089', 2, 2, '["940000048"]');

COMMIT;

-- BATCH: 行业 GB-10 非金属矿采选业 × 职能 石墨滑石云母矿 | 2026-11-29 | 行业码: GB-10（继承自 02-技能_批次B_实体产业.sql/SK203161露天+SK203191破碎磨矿+SK203204分选树、02-技能_行业_BOSS-132/SK210860选矿+SK210871）| 编码区间 SK601093-SK601097 | 来源: [940000048] | 覆盖: 5 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601093', '石墨滑石云母矿', '["晶质石墨矿采选"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', NULL, 1, 2, '["940000048"]'),
  ('SK601094', '石墨浮选提纯', '["石墨选矿"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601093', 2, 2, '["940000048"]'),
  ('SK601095', '球形石墨加工', '["球形石墨制备"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601093', 2, 2, '["940000048"]'),
  ('SK601096', '滑石磨粉分级', '["滑石粉加工"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601093', 2, 2, '["940000048"]'),
  ('SK601097', '云母剥片加工', '["云母选矿"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601093', 2, 2, '["940000048"]');

COMMIT;

-- BATCH: 行业 GB-10 非金属矿采选业 × 职能 盐类矿产开采 | 2026-11-29 | 行业码: GB-10（继承自 02-技能_批次B_实体产业.sql/SK203161露天+SK203191破碎磨矿+SK203204分选树、02-技能_行业_BOSS-132/SK210860选矿+SK210871）| 编码区间 SK601098-SK601101 | 来源: [940000048] | 覆盖: 4 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601098', '盐类矿产开采', '["盐矿石膏矿开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000048"]'),
  ('SK601099', '岩盐水溶开采', '["井矿盐开采"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601098', 2, 2, '["940000048"]'),
  ('SK601100', '石膏矿开采', '["石膏矿房采作业"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601098', 2, 2, '["940000048"]'),
  ('SK601101', '芒硝矿开采', '["钙芒硝开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601098', 2, 2, '["940000048"]');

COMMIT;

-- BATCH: 行业 GB-10 非金属矿采选业 × 职能 萤石重晶石矿 | 2026-11-29 | 行业码: GB-10（继承自 02-技能_批次B_实体产业.sql/SK203161露天+SK203191破碎磨矿+SK203204分选树、02-技能_行业_BOSS-132/SK210860选矿+SK210871）| 编码区间 SK601102-SK601104 | 来源: [940000048] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601102', '萤石重晶石矿', '["萤石矿开采选别"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000048"]'),
  ('SK601103', '萤石浮选', '["萤石精选"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601102', 2, 2, '["940000048"]'),
  ('SK601104', '重晶石粉加工', '["重晶石磨粉"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601102', 2, 2, '["940000048"]');

COMMIT;

-- BATCH: 行业 GB-10 非金属矿采选业 × 职能 高岭土瓷土矿 | 2026-11-29 | 行业码: GB-10（继承自 02-技能_批次B_实体产业.sql/SK203161露天+SK203191破碎磨矿+SK203204分选树、02-技能_行业_BOSS-132/SK210860选矿+SK210871）| 编码区间 SK601105-SK601107 | 来源: [940000048] | 覆盖: 3 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK601105', '高岭土瓷土矿', '["陶瓷土高岭土开采"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', NULL, 1, 2, '["940000048"]'),
  ('SK601106', '高岭土除铁漂白', '["高岭土提纯"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK601105', 2, 2, '["940000048"]'),
  ('SK601107', '陶瓷土开采', '["瓷土采掘"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK601105', 2, 2, '["940000048"]');

COMMIT;

