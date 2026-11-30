-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-050 房地产·建筑 技能树 | 2026-11-29 | N9 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+
-- =============================================================
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK330001~SK330006 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330001', '房地产·建筑行业技能域', '["房地产建筑行业","建筑地产行业"]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","JB-1EZRD3LTVV"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK330002', '施工项目管理域', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330001', 2, 2, NULL),
  ('SK330003', '现场技术施工域', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD","CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330001', 2, 2, NULL),
  ('SK330004', '质量安全控制域', '[]', 'SKILL', NULL, '["YL-2ME0PCO561","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330001', 2, 2, NULL),
  ('SK330005', '工程资料物资域', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ","51-M2G1X6V85","51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330001', 2, 2, NULL),
  ('SK330006', '机械与数字建造域', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","51-RSZ4A58N8"]', 'LLM_GEN', 'SK330001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK330001 房地产·建筑行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330002 施工项目管理域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330003 现场技术施工域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330004 质量安全控制域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330005 工程资料物资域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330006 机械与数字建造域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 建筑项目经理（职位码: JC-1O00PKH5LR）| 2026-11-29 | 编码区间 SK330007~SK330180 | 来源清单 | 覆盖: 28条(新28+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330007', '工程项目组织协调', '["多单位协调"]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330008', '施工总进度计划管控', '["进度管控"]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330009', '工程合同履约管理', '["合同履约"]', 'SKILL', NULL, '["JC-1O00PKH5LR","BS-ACQ2PYO1Q","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330010', '工程变更与签证管理', '["变更签证"]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330011', '工程成本控制', '["成本管控"]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330012', '分包单位管理与考核', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330014', '工程竣工验收组织', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","YL-2ME0PCO561","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330015', '工程例会与专题协调', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330017', '工程风险与索赔管理', '["索赔管理"]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330019', '项目开发报建统筹', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330020', '项目团队组建与授权', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330021', '项目目标责任考核', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330022', '交付与开盘配合组织', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330023', '总承包资源整合', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330024', '项目重大风险决策', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330025', '多方干系人关系维护', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330026', '项目资金计划与现金流配合', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330027', '营销与工程节点衔接', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330028', '项目保险与担保管理', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330029', '代建与总包界面协调', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('EXP330030', '房建项目全过程管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整主导过一个建筑面积5万平方米以上房建项目从开工到竣工交付"}', '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330041', '市政配套接驳协调', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330053', '施工许可手续配合', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330059', '创优评奖策划', '["创优策划"]', 'SKILL', NULL, '["JC-1O00PKH5LR","YL-2ME0PCO561","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('EXP330060', '优质工程创优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与过市级以上优质工程奖项申报并获奖"}', '["JC-1O00PKH5LR","YL-2ME0PCO561","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330073', '工程节点考核与奖惩', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330079', '销售展示区工程统筹', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330180', '甲供材料核对与移交', '[]', 'SKILL', NULL, '["51-M2G1X6V85","JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330007 工程项目组织协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330008 施工总进度计划管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330009 工程合同履约管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330010 工程变更与签证管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330011 工程成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330012 分包单位管理与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330014 工程竣工验收组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330015 工程例会与专题协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330017 工程风险与索赔管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330019 项目开发报建统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330020 项目团队组建与授权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330021 项目目标责任考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330022 交付与开盘配合组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330023 总承包资源整合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330024 项目重大风险决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330025 多方干系人关系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330026 项目资金计划与现金流配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330027 营销与工程节点衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330028 项目保险与担保管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330029 代建与总包界面协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP330030 房建项目全过程管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330041 市政配套接驳协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330053 施工许可手续配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330059 创优评奖策划 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP330060 优质工程创优经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330073 工程节点考核与奖惩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330079 销售展示区工程统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330180 甲供材料核对与移交 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 工程项目经理（职位码: ZL-1FWH4BLJEC）| 2026-11-29 | 编码区间 SK330013~SK330111 | 来源清单 | 覆盖: 24条(新14+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330013', '施工组织设计审查', '["施组审查"]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","JB-1EZRD3LTVV","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330031', '施工总平面布置管理', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330032', '关键线路工期压缩', '["抢工期"]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330033', '季节性施工部署', '["冬雨季施工"]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330034', '大型机械进出场组织', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330035', '临水临电布置管理', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330036', '穿插施工组织', '["穿插施工"]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330037', '工序穿插与移交管理', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330038', '施工场地移交与划分', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330039', '现场签证审核', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330040', '专业分包界面划分', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330042', '机电与土建交叉配合', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('EXP330043', '危大工程管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"组织过深基坑或高支模等危大工程的方案论证与实施"}', '["ZL-1FWH4BLJEC","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330111', '周计划与日计划编排', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330013 施工组织设计审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330031 施工总平面布置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330032 关键线路工期压缩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330033 季节性施工部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330034 大型机械进出场组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330035 临水临电布置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330036 穿插施工组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330037 工序穿插与移交管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330038 施工场地移交与划分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330039 现场签证审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330040 专业分包界面划分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330042 机电与土建交叉配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP330043 危大工程管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330111 周计划与日计划编排 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 土建工程师（职位码: JB-1EZRD3LTVV）| 2026-11-29 | 编码区间 SK330018~SK330231 | 来源清单 [995000001] JGJ 59-2011 建筑施工安全检查标准 | 聊城市政府公开PDF | https://xxgk.lczf.gov.cn/gzbm/lczjj/fdzdgknr/sqxzjcgszl/xzjcbz/202506/P020250627572645838125.pdf | 覆盖: 29条(新28+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330018', '样板引路管理', '["样板引路"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330061', '设计图纸专业会签', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330062', '地基与基础分部技术把关', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330065', '技术标准宣贯培训', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330080', '施工图纸会审', '["图纸会审"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330081', '施工技术交底', '["技术交底"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD"]', 'STANDARD', 'SK330003', 3, 2, '[995000001]'),
  ('SK330082', '测量放线与轴线控制', '["测量放线"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD","CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330083', '隐蔽工程验收组织', '["隐蔽验收"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330084', '混凝土浇筑组织', '["打灰"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330085', '混凝土试块管理', '["试块制作"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330086', '施工缝与后浇带管理', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330088', '地基验槽', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330089', '钢筋工程质量控制', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330090', '模板支架方案审核', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330091', '大体积混凝土温控', '["大体积混凝土"]', 'SKILL', NULL, '["JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330092', '二次结构与砌筑质量控制', '["二次结构"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330093', '混凝土强度评定', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330094', '屋面与外墙防水质量控制', '["防水质量控制"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330095', '沉降观测数据分析', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330096', '结构实体检验组织', '["实体检测"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('EXP330097', '土建专业技术负责经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"担任过一个项目土建专业技术负责人并完成竣工"}', '["JB-1EZRD3LTVV","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330108', '砌筑与抹灰作业交底', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330109', '模板拆除申请与检查', '["拆模管理"]', 'SKILL', NULL, '["51-2AH4O6O1LD","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330138', '质量通病防治', '[]', 'SKILL', NULL, '["YL-2ME0PCO561","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330151', '基坑监测数据巡查', '[]', 'SKILL', NULL, '["JO-22A8982ZSC","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330222', '三维可视化技术交底', '[]', 'SKILL', NULL, '["51-RSZ4A58N8","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330229', '复杂节点钢筋深化', '[]', 'SKILL', NULL, '["51-RSZ4A58N8","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330231', '模板与铝模深化设计配合', '[]', 'SKILL', NULL, '["51-RSZ4A58N8","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330018 样板引路管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330061 设计图纸专业会签 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330062 地基与基础分部技术把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330065 技术标准宣贯培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330080 施工图纸会审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330082 测量放线与轴线控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330083 隐蔽工程验收组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330084 混凝土浇筑组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330085 混凝土试块管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330086 施工缝与后浇带管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330088 地基验槽 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330089 钢筋工程质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330090 模板支架方案审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330091 大体积混凝土温控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330092 二次结构与砌筑质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330093 混凝土强度评定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330094 屋面与外墙防水质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330095 沉降观测数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330096 结构实体检验组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP330097 土建专业技术负责经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330108 砌筑与抹灰作业交底 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330109 模板拆除申请与检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330138 质量通病防治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330151 基坑监测数据巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330222 三维可视化技术交底 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330229 复杂节点钢筋深化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330231 模板与铝模深化设计配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 施工员（职位码: 51-2AH4O6O1LD）| 2026-11-29 | 编码区间 SK330087~SK330209 | 来源清单 [995000001] JGJ 59-2011 建筑施工安全检查标准 | 聊城市政府公开PDF | https://xxgk.lczf.gov.cn/gzbm/lczjj/fdzdgknr/sqxzjcgszl/xzjcbz/202506/P020250627572645838125.pdf | 覆盖: 27条(新16+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330087', '成品保护管理', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330098', '作业面任务安排', '["派工"]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330099', '班组进度协调', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330100', '材料进场计划提报', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330101', '现场签证与影像记录', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330102', '混凝土坍落度检查', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330103', '洞口与临边防护检查', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330104', '夜间施工组织', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330105', '小型机具调配', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330106', '施工放线复核', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330107', '楼层清理与场容管理', '["场容场貌"]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330110', '施工电梯与马道使用管理', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('EXP330112', '主体结构施工员经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在两个以上主体结构项目中担任施工员并独立负责作业面"}', '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330122', '标高引测与抄平', '["抄平"]', 'SKILL', NULL, '["CZ-1RBMJU2V7F","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330200', '恶劣天气停复工劳务安排', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330209', '起重机械吊装指挥信号', '["吊装指挥"]', 'SKILL', NULL, '["YP-9M82N6D4O","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330087 成品保护管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330098 作业面任务安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330099 班组进度协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330100 材料进场计划提报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330101 现场签证与影像记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330102 混凝土坍落度检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330103 洞口与临边防护检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330104 夜间施工组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330105 小型机具调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330106 施工放线复核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330107 楼层清理与场容管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330110 施工电梯与马道使用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP330112 主体结构施工员经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330122 标高引测与抄平 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330200 恶劣天气停复工劳务安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330209 起重机械吊装指挥信号 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 质量员（职位码: YL-2ME0PCO561）| 2026-11-29 | 编码区间 SK330050~SK330182 | 来源清单 [995000002] GB 50300-2013 建筑工程施工质量验收统一标准配套公告 | 山西建设工程质量安全监督总站 | https://www.sxjzy.org/h-nd-10303.html | 覆盖: 34条(新20+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330050', '工程质量杯与安全评比', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","YL-2ME0PCO561","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330052', '第三方评估迎检组织', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330063', '试验检测计划审批', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330064', '建筑物渗漏与开裂治理决策', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330072', '交付前质量风险评估', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330130', '质量安全检查整改闭环', '[]', 'SKILL', NULL, '["YL-2ME0PCO561","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330131', '质量安全教育培训组织', '[]', 'SKILL', NULL, '["YL-2ME0PCO561","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330132', '专项方案与应急预案管理', '[]', 'SKILL', NULL, '["YL-2ME0PCO561","JO-22A8982ZSC","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330133', '进场材料复验把关', '["材料复验"]', 'SKILL', NULL, '["YL-2ME0PCO561","51-M2G1X6V85"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('EXP330134', '质量安全联合检查经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"同时承担过质量与安全两条线检查工作一年以上"}', '["YL-2ME0PCO561","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330135', '检验批与分项验收', '["检验批验收"]', 'SKILL', NULL, '["YL-2ME0PCO561","51-MMQQRV3SQ"]', 'STANDARD', 'SK330004', 3, 2, '[995000002]'),
  ('SK330136', '分部工程验收组织', '[]', 'SKILL', NULL, '["YL-2ME0PCO561"]', 'STANDARD', 'SK330004', 3, 2, '[995000002]'),
  ('SK330137', '质量整改通知与复验', '[]', 'SKILL', NULL, '["YL-2ME0PCO561"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330139', '回弹与钻芯检测配合', '["回弹检测"]', 'SKILL', NULL, '["YL-2ME0PCO561"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330140', '竣工预验收问题梳理', '[]', 'SKILL', NULL, '["YL-2ME0PCO561"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330141', '质量资料与验收记录填写', '[]', 'SKILL', NULL, '["YL-2ME0PCO561","51-MMQQRV3SQ"]', 'STANDARD', 'SK330005', 3, 2, '[995000002]'),
  ('SK330142', '砌体与抹灰观感验收', '[]', 'SKILL', NULL, '["YL-2ME0PCO561"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330143', '门窗与栏杆安全性核查', '[]', 'SKILL', NULL, '["YL-2ME0PCO561"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330173', '材料复试送样', '[]', 'SKILL', NULL, '["51-M2G1X6V85","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330182', '钢材与水泥进场复验见证', '[]', 'SKILL', NULL, '["51-M2G1X6V85","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330050 工程质量杯与安全评比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330052 第三方评估迎检组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330063 试验检测计划审批 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330064 建筑物渗漏与开裂治理决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330072 交付前质量风险评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330130 质量安全检查整改闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330131 质量安全教育培训组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330132 专项方案与应急预案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330133 进场材料复验把关 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP330134 质量安全联合检查经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330137 质量整改通知与复验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330139 回弹与钻芯检测配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330140 竣工预验收问题梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330142 砌体与抹灰观感验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330143 门窗与栏杆安全性核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330173 材料复试送样 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330182 钢材与水泥进场复验见证 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 安全员（职位码: JO-22A8982ZSC）| 2026-11-29 | 编码区间 SK330078~SK330233 | 来源清单 [995000001] JGJ 59-2011 建筑施工安全检查标准 | 聊城市政府公开PDF | https://xxgk.lczf.gov.cn/gzbm/lczjj/fdzdgknr/sqxzjcgszl/xzjcbz/202506/P020250627572645838125.pdf | 覆盖: 30条(新20+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330078', '工程应急指挥', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330144', '危大工程盯控', '[]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'STANDARD', 'SK330004', 3, 2, '[995000001]'),
  ('SK330145', '临时用电安全巡查', '["用电巡查"]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'STANDARD', 'SK330004', 3, 2, '[995000001]'),
  ('SK330146', '大型机械安拆旁站', '[]', 'SKILL', NULL, '["JO-22A8982ZSC","YP-9M82N6D4O"]', 'STANDARD', 'SK330004', 3, 2, '[995000001]'),
  ('SK330147', '隐患排查与整改台账', '[]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330148', '特种作业证件核查', '[]', 'SKILL', NULL, '["JO-22A8982ZSC","51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330149', '动火审批与消防管理', '["动火管理"]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330150', '脚手架验收检查', '[]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'STANDARD', 'SK330004', 3, 2, '[995000001]'),
  ('SK330152', '高处作业吊篮检查', '[]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330153', '有限空间作业管理', '[]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330154', '扬尘与噪声防治措施落实', '["扬尘治理"]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330181', '危险品与油料存放管理', '[]', 'SKILL', NULL, '["51-M2G1X6V85","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330192', '劳动保护用品发放管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330194', '工人教育与岗前考核', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330196', '工伤事故申报配合', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330208', '设备安全装置检查', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330211', '塔吊与电梯基础验收', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330217', '临电负荷与设备匹配核算', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330230', '脚手架方案BIM模拟', '[]', 'SKILL', NULL, '["51-RSZ4A58N8","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330233', '智慧工地平台应用', '[]', 'SKILL', NULL, '["51-RSZ4A58N8","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330078 工程应急指挥 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330147 隐患排查与整改台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330148 特种作业证件核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330149 动火审批与消防管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330152 高处作业吊篮检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330153 有限空间作业管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330154 扬尘与噪声防治措施落实 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330181 危险品与油料存放管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330192 劳动保护用品发放管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330194 工人教育与岗前考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330196 工伤事故申报配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330208 设备安全装置检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330211 塔吊与电梯基础验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330217 临电负荷与设备匹配核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330230 脚手架方案BIM模拟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330233 智慧工地平台应用 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 资料员（职位码: 51-MMQQRV3SQ）| 2026-11-29 | 编码区间 SK330127~SK330215 | 来源清单 [995000002] GB 50300-2013 建筑工程施工质量验收统一标准配套公告 | 山西建设工程质量安全监督总站 | https://www.sxjzy.org/h-nd-10303.html | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330127', '测量成果资料整理', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F","51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330155', '台账建立与更新', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ","51-M2G1X6V85","51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330156', '报审报验流程管理', '["报审报验"]', 'SKILL', NULL, '["51-MMQQRV3SQ","51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330157', '施工资料收集与组卷', '["资料组卷"]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330158', '竣工图整理与移交', '["竣工图整理"]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330159', '图纸收发登记', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330160', '试验报告归集', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330161', '工程影像资料管理', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330162', '档案验收配合', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330163', '电子资料系统录入', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330164', '竣工验收备案资料准备', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330165', '会议纪要与函件管理', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330166', '资料借阅与保密管理', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330167', '施工许可与规划验收资料', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330168', '电梯与消防专项验收资料', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330169', '工程结算资料汇总', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330170', '保养手册与使用说明书归集', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('EXP330171', '工程资料员实操经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成过一个项目的施工资料组卷并一次性通过档案验收"}', '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330215', '设备台账与档案管理', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330127 测量成果资料整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330155 台账建立与更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330156 报审报验流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330157 施工资料收集与组卷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330158 竣工图整理与移交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330159 图纸收发登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330160 试验报告归集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330161 工程影像资料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330162 档案验收配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330163 电子资料系统录入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330164 竣工验收备案资料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330165 会议纪要与函件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330166 资料借阅与保密管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330167 施工许可与规划验收资料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330168 电梯与消防专项验收资料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330169 工程结算资料汇总 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330170 保养手册与使用说明书归集 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP330171 工程资料员实操经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330215 设备台账与档案管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 材料员（职位码: 51-M2G1X6V85）| 2026-11-29 | 编码区间 SK330172~SK330212 | 来源清单 | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330172', '材料采购计划编制', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330174', '限额领料管理', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330175', '周转材料管理', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330176', '库房与堆场管理', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330177', '材料标识与可追溯管理', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330178', '余料退库与调配', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330179', '主要材料价格信息跟踪', '[]', 'SKILL', NULL, '["51-M2G1X6V85","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330183', '材料损耗统计与分析', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330184', '夜间卸料与交通协调', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330185', '苗木与装饰材料进场验收', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330212', '油料与配件采购计划', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330172 材料采购计划编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330174 限额领料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330175 周转材料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330176 库房与堆场管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330177 材料标识与可追溯管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330178 余料退库与调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330179 主要材料价格信息跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330183 材料损耗统计与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330184 夜间卸料与交通协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330185 苗木与装饰材料进场验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330212 油料与配件采购计划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 测量员（职位码: CZ-1RBMJU2V7F）| 2026-11-29 | 编码区间 SK330113~SK330129 | 来源清单 | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330113', '控制网布设与复核', '["控制网"]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330114', '建筑物垂直度观测', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('TOL330115', '全站仪操作', '[]', 'TOOL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('TOL330116', '水准仪操作', '[]', 'TOOL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330117', '沉降观测', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330118', '竣工测量与竣工图测绘', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330119', '变形监测数据处理', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('TOL330120', 'GPS-RTK测量作业', '["RTK测量"]', 'TOOL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330121', '基槽与土方测量收方', '["测量收方"]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330123', '测量仪器检定与保养', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330124', '钢结构安装测量配合', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330125', '电梯井与结构净空复核', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('TOL330126', 'CAD与南方CASS成图', '[]', 'TOOL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330128', '基坑变形监测', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330129', '道路与管网定位放线', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330113 控制网布设与复核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330114 建筑物垂直度观测 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL330115 全站仪操作 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL330116 水准仪操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330117 沉降观测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330118 竣工测量与竣工图测绘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330119 变形监测数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL330120 GPS-RTK测量作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330121 基槽与土方测量收方 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330123 测量仪器检定与保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330124 钢结构安装测量配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330125 电梯井与结构净空复核 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL330126 CAD与南方CASS成图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330128 基坑变形监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330129 道路与管网定位放线 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 机械员（职位码: YP-9M82N6D4O）| 2026-11-29 | 编码区间 SK330195~SK330236 | 来源清单 [995000001] JGJ 59-2011 建筑施工安全检查标准 | 聊城市政府公开PDF | https://xxgk.lczf.gov.cn/gzbm/lczjj/fdzdgknr/sqxzjcgszl/xzjcbz/202506/P020250627572645838125.pdf | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330195', '实名制通道与考勤设备管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","YP-9M82N6D4O"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330202', '施工设备管理制度执行', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330203', '机械设备选型与调配', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330204', '设备租赁与进退场验收', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330205', '特种设备检验备案', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330206', '机械维修保养计划', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330207', '群塔作业协调', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330210', '设备能耗与台班统计', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330213', '机械事故调查与处理', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330214', '加工机械进场验收', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330216', '机操人员排班与调配', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330236', '装配式构件吊装模拟', '[]', 'SKILL', NULL, '["51-RSZ4A58N8","YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330195 实名制通道与考勤设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330202 施工设备管理制度执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330203 机械设备选型与调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330204 设备租赁与进退场验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330205 特种设备检验备案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330206 机械维修保养计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330207 群塔作业协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330210 设备能耗与台班统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330213 机械事故调查与处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330214 加工机械进场验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330216 机操人员排班与调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330236 装配式构件吊装模拟 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 劳务员（职位码: 51-1ON2XTUGWZ）| 2026-11-29 | 编码区间 SK330186~SK330201 | 来源清单 | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330186', '劳务实名制管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330187', '农民工工资发放监督', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330188', '劳务队伍进退场管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330189', '人工费结算核对', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330190', '劳务纠纷协调处理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330191', '劳务人员考勤统计', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330193', '劳务合同与花名册审核', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330197', '工人宿舍与生活区管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330198', '劳务分包结算台账', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330199', '工资保证金与专户管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330201', '工人技能比武与评优', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330186 劳务实名制管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330187 农民工工资发放监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330188 劳务队伍进退场管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330189 人工费结算核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330190 劳务纠纷协调处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330191 劳务人员考勤统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330193 劳务合同与花名册审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330197 工人宿舍与生活区管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330198 劳务分包结算台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330199 工资保证金与专户管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330201 工人技能比武与评优 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 BIM工程师（职位码: 51-RSZ4A58N8）| 2026-11-29 | 编码区间 SK330054~EXP330238 | 来源清单 | 覆盖: 23条(新17+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330054', '工程数据看板管理', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","51-RSZ4A58N8"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330076', '工程数字化管理推进', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","51-RSZ4A58N8"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330218', 'BIM建模与翻模', '["BIM建模"]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330219', '碰撞检查与问题报告', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330220', '管线综合排布优化', '["机电管线综合"]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330221', 'BIM进度模拟', '["4D模拟"]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330223', 'BIM算量提资', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330224', 'BIM协同平台管理', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('TOL330225', 'Revit建模工具应用', '[]', 'TOOL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('TOL330226', '广联达BIM算量软件应用', '[]', 'TOOL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('TOL330227', 'Tekla钢结构建模', '[]', 'TOOL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330228', 'BIM出图与标注规范', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('TOL330232', '无人机航拍进度留证', '[]', 'TOOL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330234', '构件预制加工清单输出', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330235', '竣工BIM模型交付', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330237', 'BIM标准与样板文件维护', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('EXP330238', '施工现场BIM实施经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在施工现场完成过一个项目的机电管线综合碰撞检查并落地优化"}', '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330054 工程数据看板管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330076 工程数字化管理推进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330218 BIM建模与翻模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330219 碰撞检查与问题报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330220 管线综合排布优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330221 BIM进度模拟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330223 BIM算量提资 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330224 BIM协同平台管理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL330225 Revit建模工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL330226 广联达BIM算量软件应用 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL330227 Tekla钢结构建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330228 BIM出图与标注规范 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL330232 无人机航拍进度留证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330234 构件预制加工清单输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330235 竣工BIM模型交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330237 BIM标准与样板文件维护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP330238 施工现场BIM实施经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 工程管理（职位码: BS-ACQ2PYO1Q）| 2026-11-29 | 编码区间 SK330016~SK330077 | 来源清单 | 覆盖: 29条(新11+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330016', '工程款支付审核', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330044', '工程管理体系建设', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330045', '项目后评估', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330046', '工程管理制度编制', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330047', '供应商资源库管理', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330048', '工程巡检考评组织', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330049', '工程月度经营分析', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330051', '设计单位对接管理', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330070', '工程采购与招标配合', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330075', '合作方履约评价', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330077', '竣工项目复盘组织', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330016 工程款支付审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330044 工程管理体系建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330045 项目后评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330046 工程管理制度编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330047 供应商资源库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330048 工程巡检考评组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330049 工程月度经营分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330051 设计单位对接管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330070 工程采购与招标配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330075 合作方履约评价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330077 竣工项目复盘组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 总工程师（职位码: YP-2F70TLRXDM）| 2026-11-29 | 编码区间 SK330055~SK330058 | 来源清单 | 覆盖: 22条(新4+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330055', '施工技术标准体系管理', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330056', '重大技术方案论证', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330057', '四新技术推广应用', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330058', '技术难题攻关组织', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330055 施工技术标准体系管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330056 重大技术方案论证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330057 四新技术推广应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330058 技术难题攻关组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 工程部经理（职位码: YL-1BFJQBKNU6）| 2026-11-29 | 编码区间 SK330066~SK330074 | 来源清单 | 覆盖: 21条(新6+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK330066', '多项目工程统筹', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330067', '项目启动策划评审', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330068', '工程团队培训考核', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330069', '工程条线绩效管理', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330071', '工程月度例会主持', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330074', '跨项目资源调配', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK330066 多项目工程统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330067 项目启动策划评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330068 工程团队培训考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330069 工程条线绩效管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330071 工程月度例会主持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330074 跨项目资源调配 | LLM_GEN 待人工补充来源
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-050 房地产·建筑 技能树 | 2026-11-29 | N9 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+

-- =============================================================

-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK330001~SK330006 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK330002', '施工项目管理域', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330001', 2, 2, NULL),
  ('SK330003', '现场技术施工域', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD","CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330001', 2, 2, NULL),


  ('SK330005', '工程资料物资域', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ","51-M2G1X6V85","51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330001', 2, 2, NULL),
  ('SK330006', '机械与数字建造域', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","51-RSZ4A58N8"]', 'LLM_GEN', 'SK330001', 2, 2, NULL);


-- [REVIEW] SK330001 房地产·建筑行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330002 施工项目管理域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330003 现场技术施工域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330004 质量安全控制域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330005 工程资料物资域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330006 机械与数字建造域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 建筑项目经理（职位码: JC-1O00PKH5LR）| 2026-11-29 | 编码区间 SK330007~SK330180 | 来源清单 | 覆盖: 28条(新28+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK330007', '工程项目组织协调', '["多单位协调"]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330008', '施工总进度计划管控', '["进度管控"]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330009', '工程合同履约管理', '["合同履约"]', 'SKILL', NULL, '["JC-1O00PKH5LR","BS-ACQ2PYO1Q","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330011', '工程成本控制', '["成本管控"]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330012', '分包单位管理与考核', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330015', '工程例会与专题协调', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330017', '工程风险与索赔管理', '["索赔管理"]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330020', '项目团队组建与授权', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330021', '项目目标责任考核', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330023', '总承包资源整合', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330024', '项目重大风险决策', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330026', '项目资金计划与现金流配合', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330027', '营销与工程节点衔接', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330029', '代建与总包界面协调', '[]', 'SKILL', NULL, '["JC-1O00PKH5LR","ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('EXP330030', '房建项目全过程管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整主导过一个建筑面积5万平方米以上房建项目从开工到竣工交付"}', '["JC-1O00PKH5LR","ZL-1FWH4BLJEC","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330053', '施工许可手续配合', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330059', '创优评奖策划', '["创优策划"]', 'SKILL', NULL, '["JC-1O00PKH5LR","YL-2ME0PCO561","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330073', '工程节点考核与奖惩', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330079', '销售展示区工程统筹', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","JC-1O00PKH5LR"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK330007 工程项目组织协调 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330009 工程合同履约管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330010 工程变更与签证管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330012 分包单位管理与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330014 工程竣工验收组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330017 工程风险与索赔管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330019 项目开发报建统筹 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330021 项目目标责任考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330022 交付与开盘配合组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330024 项目重大风险决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330025 多方干系人关系维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330026 项目资金计划与现金流配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330027 营销与工程节点衔接 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330028 项目保险与担保管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330029 代建与总包界面协调 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP330030 房建项目全过程管理经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330041 市政配套接驳协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330053 施工许可手续配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330059 创优评奖策划 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP330060 优质工程创优经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330073 工程节点考核与奖惩 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330079 销售展示区工程统筹 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330180 甲供材料核对与移交 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 工程项目经理（职位码: ZL-1FWH4BLJEC）| 2026-11-29 | 编码区间 SK330013~SK330111 | 来源清单 | 覆盖: 24条(新14+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK330013', '施工组织设计审查', '["施组审查"]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","JB-1EZRD3LTVV","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330031', '施工总平面布置管理', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330032', '关键线路工期压缩', '["抢工期"]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330033', '季节性施工部署', '["冬雨季施工"]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330034', '大型机械进出场组织', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330035', '临水临电布置管理', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330036', '穿插施工组织', '["穿插施工"]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330037', '工序穿插与移交管理', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330038', '施工场地移交与划分', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330039', '现场签证审核', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330040', '专业分包界面划分', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330042', '机电与土建交叉配合', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('EXP330043', '危大工程管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"组织过深基坑或高支模等危大工程的方案论证与实施"}', '["ZL-1FWH4BLJEC","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330111', '周计划与日计划编排', '[]', 'SKILL', NULL, '["ZL-1FWH4BLJEC","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330002', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK330013 施工组织设计审查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330031 施工总平面布置管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330033 季节性施工部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330034 大型机械进出场组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330036 穿插施工组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330037 工序穿插与移交管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330039 现场签证审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330040 专业分包界面划分 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP330043 危大工程管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330111 周计划与日计划编排 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK330018', '样板引路管理', '["样板引路"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330062', '地基与基础分部技术把关', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330065', '技术标准宣贯培训', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330080', '施工图纸会审', '["图纸会审"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330081', '施工技术交底', '["技术交底"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD"]', 'STANDARD', 'SK330003', 3, 2, '[995000001]'),

  ('SK330082', '测量放线与轴线控制', '["测量放线"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD","CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330083', '隐蔽工程验收组织', '["隐蔽验收"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330084', '混凝土浇筑组织', '["打灰"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330085', '混凝土试块管理', '["试块制作"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330086', '施工缝与后浇带管理', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330088', '地基验槽', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330089', '钢筋工程质量控制', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330090', '模板支架方案审核', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330091', '大体积混凝土温控', '["大体积混凝土"]', 'SKILL', NULL, '["JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330092', '二次结构与砌筑质量控制', '["二次结构"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330093', '混凝土强度评定', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330094', '屋面与外墙防水质量控制', '["防水质量控制"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330095', '沉降观测数据分析', '[]', 'SKILL', NULL, '["JB-1EZRD3LTVV","CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330096', '结构实体检验组织', '["实体检测"]', 'SKILL', NULL, '["JB-1EZRD3LTVV","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('EXP330097', '土建专业技术负责经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"担任过一个项目土建专业技术负责人并完成竣工"}', '["JB-1EZRD3LTVV","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330108', '砌筑与抹灰作业交底', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330109', '模板拆除申请与检查', '["拆模管理"]', 'SKILL', NULL, '["51-2AH4O6O1LD","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330138', '质量通病防治', '[]', 'SKILL', NULL, '["YL-2ME0PCO561","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),


  ('SK330222', '三维可视化技术交底', '[]', 'SKILL', NULL, '["51-RSZ4A58N8","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330229', '复杂节点钢筋深化', '[]', 'SKILL', NULL, '["51-RSZ4A58N8","JB-1EZRD3LTVV"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK330018 样板引路管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330062 地基与基础分部技术把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330065 技术标准宣贯培训 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330082 测量放线与轴线控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330083 隐蔽工程验收组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330085 混凝土试块管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330086 施工缝与后浇带管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330089 钢筋工程质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330090 模板支架方案审核 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330092 二次结构与砌筑质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330093 混凝土强度评定 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330095 沉降观测数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330096 结构实体检验组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330108 砌筑与抹灰作业交底 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330109 模板拆除申请与检查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330151 基坑监测数据巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330222 三维可视化技术交底 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330231 模板与铝模深化设计配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 施工员（职位码: 51-2AH4O6O1LD）| 2026-11-29 | 编码区间 SK330087~SK330209 | 来源清单 [995000001] JGJ 59-2011 建筑施工安全检查标准 | 聊城市政府公开PDF | https://xxgk.lczf.gov.cn/gzbm/lczjj/fdzdgknr/sqxzjcgszl/xzjcbz/202506/P020250627572645838125.pdf | 覆盖: 27条(新16+复用11) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK330087', '成品保护管理', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330098', '作业面任务安排', '["派工"]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),


  ('SK330100', '材料进场计划提报', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330101', '现场签证与影像记录', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330102', '混凝土坍落度检查', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330103', '洞口与临边防护检查', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),

  ('SK330104', '夜间施工组织', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330105', '小型机具调配', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330106', '施工放线复核', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330107', '楼层清理与场容管理', '["场容场貌"]', 'SKILL', NULL, '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330110', '施工电梯与马道使用管理', '[]', 'SKILL', NULL, '["51-2AH4O6O1LD","YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('EXP330112', '主体结构施工员经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在两个以上主体结构项目中担任施工员并独立负责作业面"}', '["51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330122', '标高引测与抄平', '["抄平"]', 'SKILL', NULL, '["CZ-1RBMJU2V7F","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),

  ('SK330200', '恶劣天气停复工劳务安排', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330209', '起重机械吊装指挥信号', '["吊装指挥"]', 'SKILL', NULL, '["YP-9M82N6D4O","51-2AH4O6O1LD"]', 'LLM_GEN', 'SK330006', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK330087 成品保护管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330098 作业面任务安排 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330099 班组进度协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330100 材料进场计划提报 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330101 现场签证与影像记录 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330102 混凝土坍落度检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330103 洞口与临边防护检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330104 夜间施工组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330105 小型机具调配 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330106 施工放线复核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330107 楼层清理与场容管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330110 施工电梯与马道使用管理 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP330112 主体结构施工员经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330122 标高引测与抄平 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330200 恶劣天气停复工劳务安排 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330209 起重机械吊装指挥信号 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 质量员（职位码: YL-2ME0PCO561）| 2026-11-29 | 编码区间 SK330050~SK330182 | 来源清单 [995000002] GB 50300-2013 建筑工程施工质量验收统一标准配套公告 | 山西建设工程质量安全监督总站 | https://www.sxjzy.org/h-nd-10303.html | 覆盖: 34条(新20+复用14) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK330052', '第三方评估迎检组织', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330063', '试验检测计划审批', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330072', '交付前质量风险评估', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330130', '质量安全检查整改闭环', '[]', 'SKILL', NULL, '["YL-2ME0PCO561","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),


  ('SK330132', '专项方案与应急预案管理', '[]', 'SKILL', NULL, '["YL-2ME0PCO561","JO-22A8982ZSC","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330133', '进场材料复验把关', '["材料复验"]', 'SKILL', NULL, '["YL-2ME0PCO561","51-M2G1X6V85"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),


  ('SK330136', '分部工程验收组织', '[]', 'SKILL', NULL, '["YL-2ME0PCO561"]', 'STANDARD', 'SK330004', 3, 2, '[995000002]'),
  ('SK330137', '质量整改通知与复验', '[]', 'SKILL', NULL, '["YL-2ME0PCO561"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),


  ('SK330140', '竣工预验收问题梳理', '[]', 'SKILL', NULL, '["YL-2ME0PCO561"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330141', '质量资料与验收记录填写', '[]', 'SKILL', NULL, '["YL-2ME0PCO561","51-MMQQRV3SQ"]', 'STANDARD', 'SK330005', 3, 2, '[995000002]'),


  ('SK330143', '门窗与栏杆安全性核查', '[]', 'SKILL', NULL, '["YL-2ME0PCO561"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330173', '材料复试送样', '[]', 'SKILL', NULL, '["51-M2G1X6V85","YL-2ME0PCO561"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK330050 工程质量杯与安全评比 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330063 试验检测计划审批 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330064 建筑物渗漏与开裂治理决策 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330072 交付前质量风险评估 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330130 质量安全检查整改闭环 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330131 质量安全教育培训组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330132 专项方案与应急预案管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330133 进场材料复验把关 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP330134 质量安全联合检查经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330137 质量整改通知与复验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330139 回弹与钻芯检测配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330140 竣工预验收问题梳理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330142 砌体与抹灰观感验收 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330143 门窗与栏杆安全性核查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330173 材料复试送样 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330182 钢材与水泥进场复验见证 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 安全员（职位码: JO-22A8982ZSC）| 2026-11-29 | 编码区间 SK330078~SK330233 | 来源清单 [995000001] JGJ 59-2011 建筑施工安全检查标准 | 聊城市政府公开PDF | https://xxgk.lczf.gov.cn/gzbm/lczjj/fdzdgknr/sqxzjcgszl/xzjcbz/202506/P020250627572645838125.pdf | 覆盖: 30条(新20+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK330078', '工程应急指挥', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330144', '危大工程盯控', '[]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'STANDARD', 'SK330004', 3, 2, '[995000001]'),

  ('SK330145', '临时用电安全巡查', '["用电巡查"]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'STANDARD', 'SK330004', 3, 2, '[995000001]'),

  ('SK330146', '大型机械安拆旁站', '[]', 'SKILL', NULL, '["JO-22A8982ZSC","YP-9M82N6D4O"]', 'STANDARD', 'SK330004', 3, 2, '[995000001]'),


  ('SK330148', '特种作业证件核查', '[]', 'SKILL', NULL, '["JO-22A8982ZSC","51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330149', '动火审批与消防管理', '["动火管理"]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),


  ('SK330152', '高处作业吊篮检查', '[]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),
  ('SK330153', '有限空间作业管理', '[]', 'SKILL', NULL, '["JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL),


  ('SK330181', '危险品与油料存放管理', '[]', 'SKILL', NULL, '["51-M2G1X6V85","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330192', '劳动保护用品发放管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),


  ('SK330196', '工伤事故申报配合', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330208', '设备安全装置检查', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),


  ('SK330217', '临电负荷与设备匹配核算', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330230', '脚手架方案BIM模拟', '[]', 'SKILL', NULL, '["51-RSZ4A58N8","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK330078 工程应急指挥 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330148 特种作业证件核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330149 动火审批与消防管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330153 有限空间作业管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330154 扬尘与噪声防治措施落实 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330192 劳动保护用品发放管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330194 工人教育与岗前考核 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330208 设备安全装置检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330211 塔吊与电梯基础验收 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330217 临电负荷与设备匹配核算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330230 脚手架方案BIM模拟 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330233 智慧工地平台应用 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 资料员（职位码: 51-MMQQRV3SQ）| 2026-11-29 | 编码区间 SK330127~SK330215 | 来源清单 [995000002] GB 50300-2013 建筑工程施工质量验收统一标准配套公告 | 山西建设工程质量安全监督总站 | https://www.sxjzy.org/h-nd-10303.html | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK330127', '测量成果资料整理', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F","51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330155', '台账建立与更新', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ","51-M2G1X6V85","51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330156', '报审报验流程管理', '["报审报验"]', 'SKILL', NULL, '["51-MMQQRV3SQ","51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330157', '施工资料收集与组卷', '["资料组卷"]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330158', '竣工图整理与移交', '["竣工图整理"]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330159', '图纸收发登记', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330160', '试验报告归集', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330161', '工程影像资料管理', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330162', '档案验收配合', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330163', '电子资料系统录入', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330164', '竣工验收备案资料准备', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330165', '会议纪要与函件管理', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330166', '资料借阅与保密管理', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330167', '施工许可与规划验收资料', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('SK330168', '电梯与消防专项验收资料', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),


  ('SK330170', '保养手册与使用说明书归集', '[]', 'SKILL', NULL, '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),
  ('EXP330171', '工程资料员实操经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成过一个项目的施工资料组卷并一次性通过档案验收"}', '["51-MMQQRV3SQ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK330127 测量成果资料整理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330156 报审报验流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330157 施工资料收集与组卷 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330159 图纸收发登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330160 试验报告归集 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330162 档案验收配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330163 电子资料系统录入 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330165 会议纪要与函件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330166 资料借阅与保密管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330168 电梯与消防专项验收资料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330169 工程结算资料汇总 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP330171 工程资料员实操经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330215 设备台账与档案管理 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('SK330172', '材料采购计划编制', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330174', '限额领料管理', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330175', '周转材料管理', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330176', '库房与堆场管理', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330177', '材料标识与可追溯管理', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330178', '余料退库与调配', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330179', '主要材料价格信息跟踪', '[]', 'SKILL', NULL, '["51-M2G1X6V85","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330183', '材料损耗统计与分析', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330184', '夜间卸料与交通协调', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330185', '苗木与装饰材料进场验收', '[]', 'SKILL', NULL, '["51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330212', '油料与配件采购计划', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","51-M2G1X6V85"]', 'LLM_GEN', 'SK330005', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK330172 材料采购计划编制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330174 限额领料管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330175 周转材料管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330176 库房与堆场管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330177 材料标识与可追溯管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330178 余料退库与调配 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330179 主要材料价格信息跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330183 材料损耗统计与分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330184 夜间卸料与交通协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330185 苗木与装饰材料进场验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330212 油料与配件采购计划 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK330113', '控制网布设与复核', '["控制网"]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),


  ('TOL330115', '全站仪操作', '[]', 'TOOL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('TOL330116', '水准仪操作', '[]', 'TOOL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),


  ('SK330118', '竣工测量与竣工图测绘', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330119', '变形监测数据处理', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),


  ('SK330121', '基槽与土方测量收方', '["测量收方"]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('SK330123', '测量仪器检定与保养', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),


  ('SK330125', '电梯井与结构净空复核', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL),
  ('TOL330126', 'CAD与南方CASS成图', '[]', 'TOOL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),


  ('SK330129', '道路与管网定位放线', '[]', 'SKILL', NULL, '["CZ-1RBMJU2V7F"]', 'LLM_GEN', 'SK330003', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK330114 建筑物垂直度观测 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL330115 全站仪操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330117 沉降观测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330118 竣工测量与竣工图测绘 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330119 变形监测数据处理 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL330120 GPS-RTK测量作业 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330121 基槽与土方测量收方 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330123 测量仪器检定与保养 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330124 钢结构安装测量配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330125 电梯井与结构净空复核 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL330126 CAD与南方CASS成图 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330128 基坑变形监测 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330129 道路与管网定位放线 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 机械员（职位码: YP-9M82N6D4O）| 2026-11-29 | 编码区间 SK330195~SK330236 | 来源清单 [995000001] JGJ 59-2011 建筑施工安全检查标准 | 聊城市政府公开PDF | https://xxgk.lczf.gov.cn/gzbm/lczjj/fdzdgknr/sqxzjcgszl/xzjcbz/202506/P020250627572645838125.pdf | 覆盖: 22条(新12+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK330195', '实名制通道与考勤设备管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","YP-9M82N6D4O"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330202', '施工设备管理制度执行', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330203', '机械设备选型与调配', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330204', '设备租赁与进退场验收', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330205', '特种设备检验备案', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330206', '机械维修保养计划', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330207', '群塔作业协调', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330210', '设备能耗与台班统计', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330213', '机械事故调查与处理', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330214', '加工机械进场验收', '[]', 'SKILL', NULL, '["YP-9M82N6D4O"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330216', '机操人员排班与调配', '[]', 'SKILL', NULL, '["YP-9M82N6D4O","51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK330195 实名制通道与考勤设备管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330203 机械设备选型与调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330204 设备租赁与进退场验收 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330206 机械维修保养计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330207 群塔作业协调 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330213 机械事故调查与处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330214 加工机械进场验收 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330236 装配式构件吊装模拟 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 劳务员（职位码: 51-1ON2XTUGWZ）| 2026-11-29 | 编码区间 SK330186~SK330201 | 来源清单 | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK330186', '劳务实名制管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330187', '农民工工资发放监督', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330188', '劳务队伍进退场管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330189', '人工费结算核对', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330190', '劳务纠纷协调处理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330191', '劳务人员考勤统计', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330193', '劳务合同与花名册审核', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330197', '工人宿舍与生活区管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330198', '劳务分包结算台账', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330199', '工资保证金与专户管理', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),

  ('SK330201', '工人技能比武与评优', '[]', 'SKILL', NULL, '["51-1ON2XTUGWZ"]', 'LLM_GEN', 'SK330005', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK330186 劳务实名制管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330187 农民工工资发放监督 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330188 劳务队伍进退场管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330189 人工费结算核对 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330191 劳务人员考勤统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330193 劳务合同与花名册审核 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330198 劳务分包结算台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330199 工资保证金与专户管理 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 BIM工程师（职位码: 51-RSZ4A58N8）| 2026-11-29 | 编码区间 SK330054~EXP330238 | 来源清单 | 覆盖: 23条(新17+复用6) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK330076', '工程数字化管理推进', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","51-RSZ4A58N8"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330218', 'BIM建模与翻模', '["BIM建模"]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),


  ('SK330220', '管线综合排布优化', '["机电管线综合"]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('SK330221', 'BIM进度模拟', '["4D模拟"]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),


  ('SK330224', 'BIM协同平台管理', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),
  ('TOL330225', 'Revit建模工具应用', '[]', 'TOOL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('TOL330226', '广联达BIM算量软件应用', '[]', 'TOOL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('TOL330227', 'Tekla钢结构建模', '[]', 'TOOL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330228', 'BIM出图与标注规范', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('TOL330232', '无人机航拍进度留证', '[]', 'TOOL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330234', '构件预制加工清单输出', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330235', '竣工BIM模型交付', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('SK330237', 'BIM标准与样板文件维护', '[]', 'SKILL', NULL, '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL),

  ('EXP330238', '施工现场BIM实施经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在施工现场完成过一个项目的机电管线综合碰撞检查并落地优化"}', '["51-RSZ4A58N8"]', 'LLM_GEN', 'SK330006', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK330054 工程数据看板管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330076 工程数字化管理推进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330218 BIM建模与翻模 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330219 碰撞检查与问题报告 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330220 管线综合排布优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330221 BIM进度模拟 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330223 BIM算量提资 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330224 BIM协同平台管理 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL330225 Revit建模工具应用 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL330226 广联达BIM算量软件应用 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL330227 Tekla钢结构建模 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330228 BIM出图与标注规范 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330234 构件预制加工清单输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330235 竣工BIM模型交付 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP330238 施工现场BIM实施经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 工程管理（职位码: BS-ACQ2PYO1Q）| 2026-11-29 | 编码区间 SK330016~SK330077 | 来源清单 | 覆盖: 29条(新11+复用18) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK330016', '工程款支付审核', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330044', '工程管理体系建设', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330046', '工程管理制度编制', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330047', '供应商资源库管理', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330005', 3, 2, NULL),


  ('SK330049', '工程月度经营分析', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330051', '设计单位对接管理', '[]', 'SKILL', NULL, '["BS-ACQ2PYO1Q","YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330070', '工程采购与招标配合', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330075', '合作方履约评价', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330077', '竣工项目复盘组织', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6","BS-ACQ2PYO1Q"]', 'LLM_GEN', 'SK330002', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK330016 工程款支付审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330044 工程管理体系建设 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330045 项目后评估 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330046 工程管理制度编制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330047 供应商资源库管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330048 工程巡检考评组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330049 工程月度经营分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330051 设计单位对接管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330070 工程采购与招标配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330075 合作方履约评价 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330077 竣工项目复盘组织 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 总工程师（职位码: YP-2F70TLRXDM）| 2026-11-29 | 编码区间 SK330055~SK330058 | 来源清单 | 覆盖: 22条(新4+复用18) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('SK330055', '施工技术标准体系管理', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),


  ('SK330057', '四新技术推广应用', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),
  ('SK330058', '技术难题攻关组织', '[]', 'SKILL', NULL, '["YP-2F70TLRXDM"]', 'LLM_GEN', 'SK330002', 3, 2, NULL);


-- [REVIEW] SK330055 施工技术标准体系管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK330056 重大技术方案论证 | LLM_GEN 待人工补充来源


-- [REVIEW] SK330058 技术难题攻关组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-050 房地产·建筑 × 职位 工程部经理（职位码: YL-1BFJQBKNU6）| 2026-11-29 | 编码区间 SK330066~SK330074 | 来源清单 | 覆盖: 21条(新6+复用15) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK330066', '多项目工程统筹', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330067', '项目启动策划评审', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330068', '工程团队培训考核', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330069', '工程条线绩效管理', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330071', '工程月度例会主持', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL),

  ('SK330074', '跨项目资源调配', '[]', 'SKILL', NULL, '["YL-1BFJQBKNU6"]', 'LLM_GEN', 'SK330002', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK330066 多项目工程统筹 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330067 项目启动策划评审 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330068 工程团队培训考核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330069 工程条线绩效管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330071 工程月度例会主持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK330074 跨项目资源调配 | LLM_GEN 待人工补充来源


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP330134', '质量安全联合检查经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"同时承担过质量与安全两条线检查工作一年以上"}', '["YL-2ME0PCO561","JO-22A8982ZSC"]', 'LLM_GEN', 'SK330004', 3, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
