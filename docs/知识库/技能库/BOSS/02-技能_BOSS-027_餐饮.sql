-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-027 餐饮 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-027 餐饮 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK120001~SK120006 | 来源清单 - | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120001', '餐饮技能域', '["餐饮技能树"]', 'SKILL', NULL, '["JM-1YVOOOQI9N","JC-138TF7AMLI","JC-1Y11XIKDVJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK120002', '厨政与烹饪', '[]', 'SKILL', NULL, '["JM-1YVOOOQI9N","JC-138TF7AMLI","JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120001', 2, 2, NULL),
  ('SK120003', '面点与烘焙', '[]', 'SKILL', NULL, '["JC-129Z32XP88","JC-XFCQKTFEP","LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120001', 2, 2, NULL),
  ('SK120004', '楼面服务', '[]', 'SKILL', NULL, '["JC-QJPH7WWTU","LI-104D3UR6B5","JC-273MM4LQLR"]', 'LLM_GEN', 'SK120001', 2, 2, NULL),
  ('SK120005', '酒水与饮品', '[]', 'SKILL', NULL, '["LI-2ROHX4H51B","LI-V6RHOUGGF","JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120001', 2, 2, NULL),
  ('SK120006', '门店经营管理', '[]', 'SKILL', NULL, '["JC-16SFND6L9","LI-2G3ABA4C55","JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK120001 餐饮技能域 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120002 厨政与烹饪 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120003 面点与烘焙 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120004 楼面服务 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120005 酒水与饮品 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120006 门店经营管理 | 结构节点 LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 厨师（职位码: JM-1YVOOOQI9N）| 2026-11-29 | 编码区间 MED120007~EXP120028 | 来源清单 - | 覆盖: 新建22词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120007', '刀工与食材成型', '["刀工"]', 'METHOD', NULL, '["JM-1YVOOOQI9N","JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('MED120008', '直刀推刀与花刀技法', '["花刀"]', 'METHOD', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'MED120007', 4, 2, NULL),
  ('SK120009', '食材鉴别与选料', '["选料"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('MED120010', '腌制与上浆挂糊', '["上浆挂糊"]', 'METHOD', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120011', '火候控制与油温判断', '["火候"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('MED120012', '炒爆熘炸等烹调技法', '["烹调技法"]', 'METHOD', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120013', '调味与味型调配', '["调味"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120014', '高汤吊制与勾芡', '["勾芡"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120015', '菜品出品质量控制', '["出品质量"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120016', '食材初加工与整理', '["初加工"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120017', '冷菜制作与拼摆', '["冷菜拼摆"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120018', '菜单理解与按单出菜', '["按单出菜"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120019', '出菜速度与走菜节奏', '["走菜节奏"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120020', '厨房卫生与消毒操作', '["厨房卫生"]', 'SKILL', NULL, '["JM-1YVOOOQI9N","JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120021', '生熟分开与交叉污染防控', '["生熟分开"]', 'SKILL', NULL, '["JM-1YVOOOQI9N","JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120022', '食材储存与保鲜', '["储存保鲜"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120023', '余料利用与成本节约', '["余料利用"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('TOL120024', '厨房设备安全操作', '["设备安全"]', 'TOOL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120025', '明火作业与防烫伤', '["防烫伤"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120026', '与前厅的出品沟通', '["前后堂沟通"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120027', '新菜品试制协助', '["试菜"]', 'SKILL', NULL, '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('EXP120028', '有中餐烹调经验与出品稳定', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["两年以上热菜岗位","出品口味稳定返修率低"]}', '["JM-1YVOOOQI9N"]', 'LLM_GEN', 'SK120002', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120007 刀工与食材成型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120008 直刀推刀与花刀技法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120009 食材鉴别与选料 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120010 腌制与上浆挂糊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120011 火候控制与油温判断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120012 炒爆熘炸等烹调技法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120013 调味与味型调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120014 高汤吊制与勾芡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120015 菜品出品质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120016 食材初加工与整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120017 冷菜制作与拼摆 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120018 菜单理解与按单出菜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120019 出菜速度与走菜节奏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120020 厨房卫生与消毒操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120021 生熟分开与交叉污染防控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120022 食材储存与保鲜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120023 余料利用与成本节约 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120024 厨房设备安全操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120025 明火作业与防烫伤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120026 与前厅的出品沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120027 新菜品试制协助 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120028 有中餐烹调经验与出品稳定 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 中厨房厨师长（职位码: JC-138TF7AMLI）| 2026-11-29 | 编码区间 SK120029~EXP120046 | 来源清单 - | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120029', '厨房生产调度与排班', '["排班调度"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120030', '标准菜谱制定与量化', '["标准菜谱"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120031', '出品质量检查与退菜处理', '["退菜处理"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120032', '食材采购计划与验收标准', '["采购计划"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120033', '厨房成本核算与毛利控制', '["成本核算"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120034', '食品安全管理与留样制度', '["留样制度"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120035', '厨房5S与卫生检查', '["5S管理"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120036', '团队培训与晋升带教', '["带教培训"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120037', '高峰出餐指挥与应急补位', '["高峰指挥"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120038', '与前厅经理的菜单沟通', '["前厅协同"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120039', '供应商比价与索证索票', '["索证索票"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120040', '厨房设备维保计划', '["设备维保"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120041', '突发食安事件处置', '["食安应急"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120042', '宴会菜单与定制套餐设计', '["宴会菜单"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120043', '跨厨区协调与多厨房联动', '["多厨区协调"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120044', '明档与出品展示管理', '["明档管理"]', 'SKILL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('TOL120045', '厨政表单与库存系统使用', '["厨政表单"]', 'TOOL', NULL, '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('EXP120046', '有厨师长任职与团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["三年以上厨房管理","带过八人以上班组"]}', '["JC-138TF7AMLI"]', 'LLM_GEN', 'SK120002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120029 厨房生产调度与排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120030 标准菜谱制定与量化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120031 出品质量检查与退菜处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120032 食材采购计划与验收标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120033 厨房成本核算与毛利控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120034 食品安全管理与留样制度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120035 厨房5S与卫生检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120036 团队培训与晋升带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120037 高峰出餐指挥与应急补位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120038 与前厅经理的菜单沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120039 供应商比价与索证索票 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120040 厨房设备维保计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120041 突发食安事件处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120042 宴会菜单与定制套餐设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120043 跨厨区协调与多厨房联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120044 明档与出品展示管理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120045 厨政表单与库存系统使用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120046 有厨师长任职与团队管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 砧板厨师（职位码: JC-1Y11XIKDVJ）| 2026-11-29 | 编码区间 MED120047~EXP120062 | 来源清单 - | 覆盖: 新建16词复用4词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120047', '食材分档取料', '["分档取料"]', 'METHOD', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120048', '配菜与分量控制', '["配菜分量"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120049', '腌制入味处理', '["腌制入味"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120050', '海鲜禽肉水产初加工', '["生鲜初加工"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120051', '冰台管理与原料保鲜', '["冰台管理"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120052', '每日原料申领与备料', '["备料申领"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120053', '刀具磨养与案板消毒', '["刀具养护"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120054', '干货发制与涨发', '["干货涨发"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120055', '半成品腌制与预制备', '["半成品预制"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120056', '验收退换与质量把关', '["验收把关"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120057', '蔬果清洗与农残处理', '["蔬果清洗"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120058', '解冻与回温控制', '["解冻回温"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120059', '原料规格与净料率计算', '["净料率"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120060', '高峰备料与补位切配', '["高峰备料"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120061', '与炒锅的配菜沟通', '["配菜沟通"]', 'SKILL', NULL, '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('EXP120062', '有砧板岗位经验与刀工达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["一年以上砧板岗位","刀工考核达标"]}', '["JC-1Y11XIKDVJ"]', 'LLM_GEN', 'SK120002', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120047 食材分档取料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120048 配菜与分量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120049 腌制入味处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120050 海鲜禽肉水产初加工 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120051 冰台管理与原料保鲜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120052 每日原料申领与备料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120053 刀具磨养与案板消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120054 干货发制与涨发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120055 半成品腌制与预制备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120056 验收退换与质量把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120057 蔬果清洗与农残处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120058 解冻与回温控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120059 原料规格与净料率计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120060 高峰备料与补位切配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120061 与炒锅的配菜沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120062 有砧板岗位经验与刀工达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 打荷厨师（职位码: JC-2AHG9ZJ1TF）| 2026-11-29 | 编码区间 SK120063~EXP120082 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120063', '荷台秩序与出菜协调', '["荷台协调"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('MED120064', '菜品装盘与围边装饰', '["装盘装饰"]', 'METHOD', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120065', '走菜顺序与桌号核对', '["走菜核对"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120066', '酱汁调配与味料准备', '["酱汁准备"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120067', '传菜衔接与催菜响应', '["催菜响应"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120068', '炉台辅助与传锅递料', '["炉台辅助"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120069', '出品前视觉检查', '["视觉检查"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120070', '器具选用与器皿配套', '["器皿配套"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120071', '高峰期间荷台调度', '["荷台调度"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('TOL120072', '单据管理与叫单系统操作', '["叫单系统"]', 'TOOL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120073', '收档清洁与荷台归位', '["收档清洁"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120074', '烫制与汆煮协助', '["汆烫协助"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120075', '装盘标准与份量统一', '["装盘标准"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120076', '与传菜员的出品交接', '["出品交接"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120077', '打荷速度与出错控制', '["出错控制"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120078', '可食用装饰与花草准备', '["装饰准备"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120079', '忌口与加急特殊单处理', '["忌口处理"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('TOL120080', '蒸柜与焗炉协助操作', '["蒸焗协助"]', 'TOOL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('SK120081', '荷台用具消毒存放', '["用具消毒"]', 'SKILL', NULL, '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL),
  ('EXP120082', '有打荷经验与出品零差错', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["一年以上打荷岗位","无上错桌记录"]}', '["JC-2AHG9ZJ1TF"]', 'LLM_GEN', 'SK120002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120063 荷台秩序与出菜协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120064 菜品装盘与围边装饰 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120065 走菜顺序与桌号核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120066 酱汁调配与味料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120067 传菜衔接与催菜响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120068 炉台辅助与传锅递料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120069 出品前视觉检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120070 器具选用与器皿配套 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120071 高峰期间荷台调度 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120072 单据管理与叫单系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120073 收档清洁与荷台归位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120074 烫制与汆煮协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120075 装盘标准与份量统一 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120076 与传菜员的出品交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120077 打荷速度与出错控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120078 可食用装饰与花草准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120079 忌口与加急特殊单处理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120080 蒸柜与焗炉协助操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120081 荷台用具消毒存放 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120082 有打荷经验与出品零差错 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 面点主管（职位码: JC-129Z32XP88）| 2026-11-29 | 编码区间 MED120083~EXP120102 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120083', '中式面点坯皮制作', '["坯皮制作"]', 'METHOD', NULL, '["JC-129Z32XP88","JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120084', '发面与老面管理', '["发面管理"]', 'SKILL', NULL, '["JC-129Z32XP88","JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120085', '馅料调制与咸甜口味', '["馅料调制"]', 'SKILL', NULL, '["JC-129Z32XP88","JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('MED120086', '包捏成型技法', '["包捏成型"]', 'METHOD', NULL, '["JC-129Z32XP88","JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120087', '蒸煮炸烙煎成熟工艺', '["成熟工艺"]', 'SKILL', NULL, '["JC-129Z32XP88","JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120088', '面点出品质量与规格', '["面点出品"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120089', '面点房排班与分工', '["面点排班"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120090', '面点配方标准化', '["配方标准化"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120091', '面粉辅料验收储存', '["面粉储存"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120092', '酵母添加与发酵环境控制', '["发酵控制"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120093', '早市批量出品组织', '["批量出品"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('TOL120094', '面点设备使用与保养', '["面点设备"]', 'TOOL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120095', '季节性点心与节令面点', '["节令面点"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120096', '出品率与成本控制', '["出品率控制"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120097', '学徒带教与手法矫正', '["面点带教"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120098', '冷冻面团与半成品管理', '["冷冻面团"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120099', '茶点与套餐点心搭配', '["点心搭配"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120100', '面点间温湿度管理', '["温湿度管理"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120101', '新品试制与品鉴组织', '["新品试制"]', 'SKILL', NULL, '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('EXP120102', '有面点管理经验与中式面点师证书', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["面点管理两年以上","持中式面点师资格"]}', '["JC-129Z32XP88"]', 'LLM_GEN', 'SK120003', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120083 中式面点坯皮制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120084 发面与老面管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120085 馅料调制与咸甜口味 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120086 包捏成型技法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120087 蒸煮炸烙煎成熟工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120088 面点出品质量与规格 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120089 面点房排班与分工 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120090 面点配方标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120091 面粉辅料验收储存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120092 酵母添加与发酵环境控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120093 早市批量出品组织 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120094 面点设备使用与保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120095 季节性点心与节令面点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120096 出品率与成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120097 学徒带教与手法矫正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120098 冷冻面团与半成品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120099 茶点与套餐点心搭配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120100 面点间温湿度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120101 新品试制与品鉴组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120102 有面点管理经验与中式面点师证书 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 食堂面点师（职位码: JC-XFCQKTFEP）| 2026-11-29 | 编码区间 SK120103~EXP120117 | 来源清单 - | 覆盖: 新建15词复用5词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120103', '大批量主食生产组织', '["批量主食"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120104', '馒头花卷包子等大众面点', '["大众面点"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120105', '面条水饺馄饨现制', '["现制面食"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120106', '按食谱计划投料', '["按食谱投料"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120107', '开餐时间节点控制', '["开餐节点"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('TOL120108', '蒸箱与压面机安全操作', '["蒸箱安全"]', 'TOOL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120109', '面点间卫生与防虫防鼠', '["面点卫生"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120110', '留样与食品追溯配合', '["留样配合"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120111', '剩余面点处置规范', '["余料处置"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120112', '粗粮杂粮主食搭配', '["粗粮搭配"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('TOL120113', '炊事机械清洁保养', '["机械保养"]', 'TOOL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120114', '面糊类与油炸点心制作', '["油炸点心"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120115', '地方口味与大众口味兼顾', '["口味兼顾"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120116', '与厨师长的供应协调', '["供应协调"]', 'SKILL', NULL, '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('EXP120117', '有食堂面点经验与有效健康证', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["集体食堂两年以上","健康证在有效期内"]}', '["JC-XFCQKTFEP"]', 'LLM_GEN', 'SK120003', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120103 大批量主食生产组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120104 馒头花卷包子等大众面点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120105 面条水饺馄饨现制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120106 按食谱计划投料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120107 开餐时间节点控制 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120108 蒸箱与压面机安全操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120109 面点间卫生与防虫防鼠 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120110 留样与食品追溯配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120111 剩余面点处置规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120112 粗粮杂粮主食搭配 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120113 炊事机械清洁保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120114 面糊类与油炸点心制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120115 地方口味与大众口味兼顾 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120116 与厨师长的供应协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120117 有食堂面点经验与有效健康证 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 烘焙师（职位码: LI-GZP4MVTS9）| 2026-11-29 | 编码区间 MED120118~EXP120136 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120118', '面团搅拌与面筋判断', '["面团搅拌"]', 'METHOD', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120119', '直接法与中种发酵', '["发酵工艺"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120120', '烤炉温度与烘烤曲线', '["烘烤控制"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('MED120121', '面包整形与割包', '["整形割包"]', 'METHOD', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('MED120122', '酥皮与丹麦开酥', '["开酥"]', 'METHOD', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120123', '蛋糕胚打发与烘烤', '["蛋糕胚"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120124', '乳制品与烘焙原料储存', '["烘焙原料储存"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120125', '配方换算与批量投料', '["配方换算"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120126', '不良品分析与失败复盘', '["不良分析"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120127', '门店日配生产计划', '["日配计划"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120128', '展示柜陈列与补货', '["陈列补货"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120129', '试吃推广与新品介绍', '["试吃推荐"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('TOL120130', '烘焙设备安全操作', '["烘焙设备安全"]', 'TOOL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120131', '过敏原防控与清洁消毒', '["过敏原防控"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120132', '包装与标签合规', '["包装标签"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120133', '曲奇挞派辅助品类制作', '["曲奇挞派"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120134', '季节限定产品制作', '["季节限定"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120135', '与店长的订货量预估', '["订货预估"]', 'SKILL', NULL, '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('EXP120136', '有连锁烘焙门店经验与零过期记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["烘焙门店一年以上","效期零过期"]}', '["LI-GZP4MVTS9"]', 'LLM_GEN', 'SK120003', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120118 面团搅拌与面筋判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120119 直接法与中种发酵 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120120 烤炉温度与烘烤曲线 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120121 面包整形与割包 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120122 酥皮与丹麦开酥 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120123 蛋糕胚打发与烘烤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120124 乳制品与烘焙原料储存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120125 配方换算与批量投料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120126 不良品分析与失败复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120127 门店日配生产计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120128 展示柜陈列与补货 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120129 试吃推广与新品介绍 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120130 烘焙设备安全操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120131 过敏原防控与清洁消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120132 包装与标签合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120133 曲奇挞派辅助品类制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120134 季节限定产品制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120135 与店长的订货量预估 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120136 有连锁烘焙门店经验与零过期记录 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 西点厨师（职位码: LI-HZ9CQFP7）| 2026-11-29 | 编码区间 MED120137~EXP120156 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120137', '裱花与挤制技法', '["裱花技法"]', 'METHOD', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120138', '慕斯与吉利丁使用', '["慕斯制作"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('MED120139', '巧克力调温与塑形', '["巧克力调温"]', 'METHOD', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120140', '塔派皮制作', '["塔派皮"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120141', '泡芙制作与注馅', '["泡芙制作"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120142', '奶油打发与状态控制', '["奶油打发"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('MED120143', '淋面与甜点酱汁', '["淋面酱汁"]', 'METHOD', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120144', '冷藏定型与脱模', '["定型脱模"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120145', '水果处理与装饰', '["水果装饰"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120146', '西点出品摆盘', '["西点摆盘"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120147', '冷藏展示与温度合规', '["冷藏合规"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120148', '精准称量与配方执行', '["精准称量"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120149', '定制蛋糕与字牌书写', '["定制蛋糕"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120150', '过敏原与忌口核对', '["忌口核对"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120151', '与出单口的单据衔接', '["出单衔接"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120152', '冰品与雪芭制作', '["冰品制作"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120153', '节日主题甜品台制作', '["甜品台"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120154', '原料替代与成本平衡', '["原料替代"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120155', '烤箱性质与受热均匀度调整', '["烤箱调整"]', 'SKILL', NULL, '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('EXP120156', '有西点岗位经验与裱花达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["西点岗位一年以上","裱花考核达标"]}', '["LI-HZ9CQFP7"]', 'LLM_GEN', 'SK120003', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120137 裱花与挤制技法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120138 慕斯与吉利丁使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120139 巧克力调温与塑形 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120140 塔派皮制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120141 泡芙制作与注馅 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120142 奶油打发与状态控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120143 淋面与甜点酱汁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120144 冷藏定型与脱模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120145 水果处理与装饰 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120146 西点出品摆盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120147 冷藏展示与温度合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120148 精准称量与配方执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120149 定制蛋糕与字牌书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120150 过敏原与忌口核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120151 与出单口的单据衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120152 冰品与雪芭制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120153 节日主题甜品台制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120154 原料替代与成本平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120155 烤箱性质与受热均匀度调整 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120156 有西点岗位经验与裱花达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 饼房厨师长（职位码: JC-13KQFUVERB）| 2026-11-29 | 编码区间 SK120157~EXP120176 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120157', '饼房生产计划与排期', '["饼房排期"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120158', '西点面包配方库管理', '["配方库"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120159', '定制蛋糕接单与排产', '["定制排产"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120160', '饼房成本与原料损耗控制', '["饼房成本"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120161', '宴会甜品与茶歇设计', '["茶歇设计"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120162', '饼房团队分工与带教', '["饼房带教"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120163', '出品标准与留影存档', '["出品标准"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120164', '进口原料与供应商管理', '["原料供应商"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120165', '效期标签与先进先出执行', '["效期标签"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120166', '饼房卫生与冷藏链管理', '["冷藏链"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120167', '节日礼盒与伴手礼开发', '["礼盒开发"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120168', '与宴会部的甜品协调', '["宴会协调"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('TOL120169', '模具与设备管理', '["模具管理"]', 'TOOL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120170', '新品研发与试做评估', '["新品研发"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120171', '面包类日常出品督导', '["面包督导"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120172', '食安自查与品控记录', '["品控记录"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120173', '考勤与人力调配', '["人力调配"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120174', '婚宴展会甜品台执行', '["甜品台执行"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('SK120175', '保质期测试与留样观察', '["保质期测试"]', 'SKILL', NULL, '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL),
  ('EXP120176', '有酒店饼房管理经验与西式面点师证书', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["酒店饼房三年以上","持西式面点师资格"]}', '["JC-13KQFUVERB"]', 'LLM_GEN', 'SK120003', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120157 饼房生产计划与排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120158 西点面包配方库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120159 定制蛋糕接单与排产 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120160 饼房成本与原料损耗控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120161 宴会甜品与茶歇设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120162 饼房团队分工与带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120163 出品标准与留影存档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120164 进口原料与供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120165 效期标签与先进先出执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120166 饼房卫生与冷藏链管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120167 节日礼盒与伴手礼开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120168 与宴会部的甜品协调 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120169 模具与设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120170 新品研发与试做评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120171 面包类日常出品督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120172 食安自查与品控记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120173 考勤与人力调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120174 婚宴展会甜品台执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120175 保质期测试与留样观察 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120176 有酒店饼房管理经验与西式面点师证书 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 中餐厅服务员（职位码: JC-QJPH7WWTU）| 2026-11-29 | 编码区间 SK120177~EXP120195 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120177', '餐前摆台与备品准备', '["摆台备品"]', 'SKILL', NULL, '["JC-QJPH7WWTU","LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120178', '迎宾入座与斟茶', '["迎宾斟茶"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120179', '上菜报菜名与位置规范', '["上菜规范"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120180', '斟茶续水与换骨碟', '["斟茶换碟"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120181', '分菜与派菜服务', '["分菜服务"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120182', '酒水开瓶与斟倒', '["酒水斟倒"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120183', '转盘使用与桌面整理', '["转盘整理"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120184', '结账买单与开票协助', '["结账协助"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120185', '客诉首响与安抚', '["客诉安抚"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120186', '餐中巡台与撤盘服务', '["巡台撤盘"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120187', '收台翻台与复位', '["翻台收台"]', 'SKILL', NULL, '["JC-QJPH7WWTU","LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120188', '忌口与过敏提醒传递', '["过敏提醒"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120189', '宴会台型与摆位', '["宴会摆位"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120190', '会员介绍与活动告知', '["会员介绍"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120191', '仪容仪表与服务礼仪', '["仪容仪表"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120192', '餐具清点与破损登记', '["餐具清点"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120193', '包厢与团体餐服务', '["包厢服务"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120194', '招牌菜与菜品知识讲解', '["菜品知识"]', 'SKILL', NULL, '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('EXP120195', '有中餐服务经验与好评记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["中餐服务一年以上","平台好评率达标"]}', '["JC-QJPH7WWTU"]', 'LLM_GEN', 'SK120004', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120177 餐前摆台与备品准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120178 迎宾入座与斟茶 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120179 上菜报菜名与位置规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120180 斟茶续水与换骨碟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120181 分菜与派菜服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120182 酒水开瓶与斟倒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120183 转盘使用与桌面整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120184 结账买单与开票协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120185 客诉首响与安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120186 餐中巡台与撤盘服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120187 收台翻台与复位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120188 忌口与过敏提醒传递 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120189 宴会台型与摆位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120190 会员介绍与活动告知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120191 仪容仪表与服务礼仪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120192 餐具清点与破损登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120193 包厢与团体餐服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120194 招牌菜与菜品知识讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120195 有中餐服务经验与好评记录 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 餐厅服务员（职位码: LI-104D3UR6B5）| 2026-11-29 | 编码区间 SK120196~EXP120213 | 来源清单 - | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120196', '引座与菜单递送', '["引座递单"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('TOL120197', '点单系统操作', '["点单系统"]', 'TOOL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120198', '西餐刀叉摆位与撤换', '["刀叉摆位"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120199', '上菜顺序与位上服务', '["位上服务"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120200', '酒水推荐与杯具配套', '["杯具配套"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120201', '台面清洁与面包续添', '["台面清洁"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120202', '顾客问候与微笑服务', '["微笑服务"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120203', '结账与移动支付协助', '["支付协助"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120204', '排队叫号与等位安抚', '["等位安抚"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120205', '外带与打包规范', '["打包规范"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120206', '区域支援与团队协作', '["区域支援"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120207', '地面防滑与安全隐患处理', '["防滑安全"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120208', '促销信息传达', '["促销传达"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120209', '餐具消毒与摆放规范', '["餐具消毒"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120210', '特殊顾客关照与无障碍协助', '["特殊顾客关照"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120211', '遗留物品处理与归还', '["遗留物品"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120212', '儿童座椅与婴幼儿客人服务', '["婴童服务"]', 'SKILL', NULL, '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('EXP120213', '有连锁餐厅服务经验与零投诉', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["连锁餐厅一年以上","投诉为零"]}', '["LI-104D3UR6B5"]', 'LLM_GEN', 'SK120004', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120196 引座与菜单递送 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120197 点单系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120198 西餐刀叉摆位与撤换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120199 上菜顺序与位上服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120200 酒水推荐与杯具配套 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120201 台面清洁与面包续添 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120202 顾客问候与微笑服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120203 结账与移动支付协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120204 排队叫号与等位安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120205 外带与打包规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120206 区域支援与团队协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120207 地面防滑与安全隐患处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120208 促销信息传达 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120209 餐具消毒与摆放规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120210 特殊顾客关照与无障碍协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120211 遗留物品处理与归还 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120212 儿童座椅与婴幼儿客人服务 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120213 有连锁餐厅服务经验与零投诉 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 宴会服务员（职位码: JC-273MM4LQLR）| 2026-11-29 | 编码区间 MED120214~EXP120233 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120214', '宴会摆台与餐巾折花', '["餐巾折花"]', 'METHOD', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120215', '宴会流程与走菜节奏', '["宴会走菜"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120216', '大型上菜与同步服务', '["同步上菜"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120217', '桌上补酒与酒水续斟', '["宴会斟酒"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120218', '换盘撤碟与桌面翻新', '["换盘服务"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120219', '贵宾桌重点服务', '["贵宾服务"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120220', '舞台与主桌视线配合', '["舞台配合"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120221', '传菜队形与通道安全', '["通道安全"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120222', '宴前会议与分工确认', '["宴前分工"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120223', '冷餐台与自助餐台补餐', '["自助餐台"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120224', '婚宴习俗与流程配合', '["婚宴配合"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120225', '宴会收撤与物资回库', '["宴会收撤"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120226', '临时加位与应急响应', '["宴会应急"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120227', '席位卡与桌号核对', '["席位核对"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120228', '灯光音响配合常识', '["灯光音响配合"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120229', '客户临时需求响应', '["临时需求"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120230', '酒水控台与用量登记', '["酒水控台"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120231', '展台装饰与主题布置协助', '["展台布置"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('SK120232', '服务敬语与用语规范', '["敬语规范"]', 'SKILL', NULL, '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL),
  ('EXP120233', '有五星酒店宴会服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["高星酒店宴会一年以上","百人档期执行经验"]}', '["JC-273MM4LQLR"]', 'LLM_GEN', 'SK120004', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120214 宴会摆台与餐巾折花 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120215 宴会流程与走菜节奏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120216 大型上菜与同步服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120217 桌上补酒与酒水续斟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120218 换盘撤碟与桌面翻新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120219 贵宾桌重点服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120220 舞台与主桌视线配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120221 传菜队形与通道安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120222 宴前会议与分工确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120223 冷餐台与自助餐台补餐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120224 婚宴习俗与流程配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120225 宴会收撤与物资回库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120226 临时加位与应急响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120227 席位卡与桌号核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120228 灯光音响配合常识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120229 客户临时需求响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120230 酒水控台与用量登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120231 展台装饰与主题布置协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120232 服务敬语与用语规范 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120233 有五星酒店宴会服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 调酒师（职位码: LI-2ROHX4H51B）| 2026-11-29 | 编码区间 SK120234~EXP120253 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120234', '基酒与辅料识别', '["基酒识别"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('MED120235', '经典鸡尾酒配方调制', '["鸡尾酒调制"]', 'METHOD', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('MED120236', '摇和与搅拌技法', '["摇和搅拌"]', 'METHOD', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('MED120237', '花式调酒与抛瓶', '["花式调酒"]', 'METHOD', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120238', '用冰控制与酒体温度', '["用冰控制"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120239', '酒单设计与季节特调', '["酒单设计"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120240', '吧台卫生与器具消毒', '["吧台卫生"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120241', '酒水盘点与库存申领', '["酒水盘点"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120242', '果盘小食与佐酒搭配', '["佐酒小食"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120243', '未成年人饮酒甄别', '["未成年人甄别"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120244', '醉酒应对与劝导', '["醉酒应对"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120245', '酒水成本与倒酒量化', '["倒酒量化"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120246', '清吧氛围与音乐灯光配合', '["氛围配合"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120247', '与厨房的出品联动', '["出品联动"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120248', '无酒精特调与软饮制作', '["无酒精特调"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120249', '酒水推介与品鉴讲解', '["酒水推介"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('TOL120250', '吧台设备保养与报修', '["吧台设备"]', 'TOOL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120251', '高峰期出酒速度控制', '["出酒速度"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120252', '茶咖基底创意酒饮开发', '["创意酒饮"]', 'SKILL', NULL, '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('EXP120253', '有清吧夜场调酒经验与调酒师证书', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["调酒一年以上","持调酒师资格"]}', '["LI-2ROHX4H51B"]', 'LLM_GEN', 'SK120005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120234 基酒与辅料识别 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120235 经典鸡尾酒配方调制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120236 摇和与搅拌技法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120237 花式调酒与抛瓶 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120238 用冰控制与酒体温度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120239 酒单设计与季节特调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120240 吧台卫生与器具消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120241 酒水盘点与库存申领 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120242 果盘小食与佐酒搭配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120243 未成年人饮酒甄别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120244 醉酒应对与劝导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120245 酒水成本与倒酒量化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120246 清吧氛围与音乐灯光配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120247 与厨房的出品联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120248 无酒精特调与软饮制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120249 酒水推介与品鉴讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120250 吧台设备保养与报修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120251 高峰期出酒速度控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120252 茶咖基底创意酒饮开发 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120253 有清吧夜场调酒经验与调酒师证书 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 侍酒师（职位码: LI-V6RHOUGGF）| 2026-11-29 | 编码区间 SK120254~EXP120273 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120254', '葡萄酒产区与品种知识', '["产区品种"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120255', '酒单管理与采购建议', '["酒单管理"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120256', '醒酒与换瓶操作', '["醒酒换瓶"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120257', '侍酒温度与杯型选择', '["侍酒温度"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120258', '餐酒搭配建议', '["餐酒搭配"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120259', '开瓶与老酒处理', '["老酒处理"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120260', '酒窖储存与温湿度管理', '["酒窖管理"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120261', '会员品鉴会与酒会执行', '["品鉴活动"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120262', '酒具清洁与醒酒器保养', '["酒具保养"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120263', '客人口味画像与推荐', '["口味画像"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120264', '伪劣酒识别与退换处理', '["伪劣识别"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120265', '起泡酒与香槟服务', '["香槟服务"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120266', '加强酒与甜酒配餐', '["甜酒配餐"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120267', '酒品介绍与品鉴话术', '["品鉴话术"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120268', '存酒服务与客存管理', '["存酒管理"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120269', '品酒笔记与酒评记录', '["品酒笔记"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120270', '与主厨的菜单配酒协商', '["配酒协商"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120271', '水晶酒具盘点与破损管理', '["晶器盘点"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120272', '白葡萄酒与桃红酒服务规范', '["桃红服务"]', 'SKILL', NULL, '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('EXP120273', '有WSET认证或百款酒单管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持WSET二级以上","百款以上酒单管理"]}', '["LI-V6RHOUGGF"]', 'LLM_GEN', 'SK120005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120254 葡萄酒产区与品种知识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120255 酒单管理与采购建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120256 醒酒与换瓶操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120257 侍酒温度与杯型选择 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120258 餐酒搭配建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120259 开瓶与老酒处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120260 酒窖储存与温湿度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120261 会员品鉴会与酒会执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120262 酒具清洁与醒酒器保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120263 客人口味画像与推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120264 伪劣酒识别与退换处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120265 起泡酒与香槟服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120266 加强酒与甜酒配餐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120267 酒品介绍与品鉴话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120268 存酒服务与客存管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120269 品酒笔记与酒评记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120270 与主厨的菜单配酒协商 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120271 水晶酒具盘点与破损管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120272 白葡萄酒与桃红酒服务规范 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120273 有WSET认证或百款酒单管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 门店咖啡师（职位码: JC-1H5FWZ4QOC）| 2026-11-29 | 编码区间 MED120274~EXP120293 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120274', '意式浓缩萃取参数', '["浓缩萃取"]', 'METHOD', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('MED120275', '奶泡打发与拉花', '["拉花"]', 'METHOD', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120276', '研磨校准与布粉压粉', '["布粉压粉"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('MED120277', '手冲与单品冲煮', '["手冲冲煮"]', 'METHOD', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120278', '咖啡豆风味描述与豆卡讲解', '["豆卡风味"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('TOL120279', '咖啡机开关机与日常保养', '["咖啡机保养"]', 'TOOL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120280', '吧台清洗与卫生流程', '["吧台清洗"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120281', '出杯速度与高峰排队管理', '["出杯速度"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120282', '糖浆配料与定制口味', '["定制口味"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120283', '茶饮及其他饮品制作', '["茶饮制作"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120284', '效期管理与原料申领', '["原料申领"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('TOL120285', '会员系统与点单收银操作', '["点单收银"]', 'TOOL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120286', '熟客偏好记忆与维护', '["熟客维护"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120287', '新品上线与推广话术', '["新品话术"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120288', '冰饮与季节限定制作', '["冰饮制作"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120289', '咖啡渣回收与环保操作', '["咖啡渣回收"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120290', '设备故障初判与报修', '["故障报修"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120291', '个人卫生与健康规范', '["个人卫生"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('SK120292', '烘焙加热与搭配售卖', '["搭配售卖"]', 'SKILL', NULL, '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL),
  ('EXP120293', '有连锁咖啡门店经验与出品稳定', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["咖啡门店一年以上","出品口味稳定"]}', '["JC-1H5FWZ4QOC"]', 'LLM_GEN', 'SK120005', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120274 意式浓缩萃取参数 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120275 奶泡打发与拉花 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120276 研磨校准与布粉压粉 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120277 手冲与单品冲煮 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120278 咖啡豆风味描述与豆卡讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120279 咖啡机开关机与日常保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120280 吧台清洗与卫生流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120281 出杯速度与高峰排队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120282 糖浆配料与定制口味 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120283 茶饮及其他饮品制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120284 效期管理与原料申领 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120285 会员系统与点单收银操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120286 熟客偏好记忆与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120287 新品上线与推广话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120288 冰饮与季节限定制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120289 咖啡渣回收与环保操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120290 设备故障初判与报修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120291 个人卫生与健康规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120292 烘焙加热与搭配售卖 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120293 有连锁咖啡门店经验与出品稳定 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 中餐厅经理（职位码: JC-16SFND6L9）| 2026-11-29 | 编码区间 SK120294~EXP120309 | 来源清单 - | 覆盖: 新建16词复用4词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120294', '餐厅经营指标管理', '["经营指标"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120295', '排班与人力调配', '["人力调配"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120296', '服务标准制定与巡检', '["标准巡检"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120297', '客诉升级处理与补偿授权', '["客诉升级处理"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120298', '餐厅成本与酒水毛利管理', '["酒水毛利"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120299', '营销活动与节日宴席推广', '["宴席推广"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120300', '宴会预订与档期管理', '["宴会档期"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120301', '会员体系与回头客经营', '["回头客经营"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120302', '食安自查与证照管理', '["证照管理"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120303', '与厨房的出品协调会', '["出品协调"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120304', '员工培训与绩效评估', '["绩效评估"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120305', '大客户与单位团餐维护', '["大客户维护"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120306', '翻台率与坪效提升', '["翻台率提升"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120307', '线上平台运营与评价管理', '["线上运营"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120308', '包厢定制与商务宴请服务', '["商务宴请"]', 'SKILL', NULL, '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('EXP120309', '有中餐厅经理经验与营收达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["餐厅经理两年以上","营收预算达标"]}', '["JC-16SFND6L9"]', 'LLM_GEN', 'SK120006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120294 餐厅经营指标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120295 排班与人力调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120296 服务标准制定与巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120297 客诉升级处理与补偿授权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120298 餐厅成本与酒水毛利管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120299 营销活动与节日宴席推广 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120300 宴会预订与档期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120301 会员体系与回头客经营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120302 食安自查与证照管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120303 与厨房的出品协调会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120304 员工培训与绩效评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120305 大客户与单位团餐维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120306 翻台率与坪效提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120307 线上平台运营与评价管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120308 包厢定制与商务宴请服务 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120309 有中餐厅经理经验与营收达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 店长（职位码: LI-2G3ABA4C55）| 2026-11-29 | 编码区间 SK120310~EXP120325 | 来源清单 - | 覆盖: 新建16词复用4词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120310', '门店目标与业绩拆解', '["业绩拆解"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120311', '排班考勤与用工成本', '["用工成本"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120312', '食安落地与晨会检查', '["食安晨检"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120313', '库存盘点与订货管理', '["订货盘点"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120314', '门店QSC巡查', '["QSC巡查"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120315', '员工招聘与入职带训', '["招聘带训"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120316', '神秘客与督导检查应对', '["督导应对"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120317', '促销执行与物料布置', '["促销执行"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120318', '外卖平台门店运营', '["外卖门店运营"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120319', '顾客投诉现场处理', '["投诉现场处理"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120320', '设备报修与维保跟进', '["维保跟进"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120321', '门店安全与防损管理', '["门店防损"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120322', '高峰动员与岗位补位', '["高峰动员"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120323', '新员工岗位认证考核', '["岗位认证"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120324', '食安与消防演练组织', '["演练组织"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('EXP120325', '有餐饮门店店长经验与盈利门店记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["店长一年以上","有盈利门店记录"]}', '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120310 门店目标与业绩拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120311 排班考勤与用工成本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120312 食安落地与晨会检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120313 库存盘点与订货管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120314 门店QSC巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120315 员工招聘与入职带训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120316 神秘客与督导检查应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120317 促销执行与物料布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120318 外卖平台门店运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120319 顾客投诉现场处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120320 设备报修与维保跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120321 门店安全与防损管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120322 高峰动员与岗位补位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120323 新员工岗位认证考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120324 食安与消防演练组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120325 有餐饮门店店长经验与盈利门店记录 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 前厅主管（职位码: JC-1SC0RYENJF）| 2026-11-29 | 编码区间 SK120326~EXP120343 | 来源清单 - | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120326', '前厅排班与岗位安排', '["前厅排班"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120327', '迎宾与等位区管理', '["等位管理"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120328', '开档收档检查', '["开收档检查"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120329', '服务质量现场督导', '["现场督导"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120330', '顾客投诉即时处理', '["即时处理"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120331', '预订管理与桌位安排', '["预订管理"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120332', '传菜部协调与出品衔接', '["传菜协调"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120333', '餐具破损统计与物资申领', '["物资申领"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120334', '员工仪容与服务用语检查', '["仪容检查"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120335', '高峰人流疏导', '["人流疏导"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120336', '遗失物品登记归还', '["遗失归还"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120337', '包厢预订与重要客情接待', '["重要客情"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120338', '服务流程SOP执行检查', '["SOP检查"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120339', '新员工排岗与磨合带教', '["磨合带教"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120340', '顾客动线与翻台协调', '["动线协调"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('SK120341', '酒水销售任务分配', '["销售任务分配"]', 'SKILL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('TOL120342', '等位系统与排队软件操作', '["等位系统"]', 'TOOL', NULL, '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL),
  ('EXP120343', '有前厅主管经验与团队稳定记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["前厅主管一年以上","团队流失率低"]}', '["JC-1SC0RYENJF"]', 'LLM_GEN', 'SK120006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120326 前厅排班与岗位安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120327 迎宾与等位区管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120328 开档收档检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120329 服务质量现场督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120330 顾客投诉即时处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120331 预订管理与桌位安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120332 传菜部协调与出品衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120333 餐具破损统计与物资申领 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120334 员工仪容与服务用语检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120335 高峰人流疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120336 遗失物品登记归还 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120337 包厢预订与重要客情接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120338 服务流程SOP执行检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120339 新员工排岗与磨合带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120340 顾客动线与翻台协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120341 酒水销售任务分配 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120342 等位系统与排队软件操作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120343 有前厅主管经验与团队稳定记录 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-027 餐饮 × 职位 店长（职位码: LI-2G3ABA4C55）修正批次 | 2026-11-29 | 编码区间 SK120344~SK120344 | 来源清单 - | 覆盖: 关联去重后补1词至20关联 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120344', '门店例会与班前会主持', '["班前会"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK120006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120344 门店例会与班前会主持 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100009] BOSS-027 餐饮 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-027_餐饮.sql
-- BATCH: 行业 BOSS-027 餐饮 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420130~EXP420147 | 来源清单 [998100009] | 覆盖: 18条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420130', '宴席菜单设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导设计 10 场以上宴席菜单并执行落地"}', '["JM-1YVOOOQI9N"]', 'MINED', 'SK120002', 3, 2, '[998100009]'),
  ('EXP420131', '后厨成本控制经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 6 个月以上后厨成本控制并达标"}', '["JC-138TF7AMLI"]', 'MINED', 'SK120002', 3, 2, '[998100009]'),
  ('EXP420132', '冰鲜原料分割加工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 1 年以上冰鲜原料的分割与初加工"}', '["JC-1Y11XIKDVJ"]', 'MINED', 'SK120002', 3, 2, '[998100009]'),
  ('EXP420133', '出品摆盘标准化经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行 6 个月以上出品摆盘标准化并零差错"}', '["JC-2AHG9ZJ1TF"]', 'MINED', 'SK120002', 3, 2, '[998100009]'),
  ('EXP420134', '酥点开酥工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 3 种以上酥点的开酥工艺量产"}', '["JC-129Z32XP88"]', 'MINED', 'SK120003', 3, 2, '[998100009]'),
  ('EXP420135', '大批量主食量产经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"承担 500 人以上食堂的主食量产出品"}', '["JC-XFCQKTFEP"]', 'MINED', 'SK120003', 3, 2, '[998100009]'),
  ('EXP420136', '天然酵母发酵管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 6 个月以上天然酵母发酵流程稳定"}', '["LI-GZP4MVTS9"]', 'MINED', 'SK120003', 3, 2, '[998100009]'),
  ('EXP420137', '翻糖蛋糕制作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 20 个以上翻糖蛋糕的制作交付"}', '["LI-HZ9CQFP7"]', 'MINED', 'SK120003', 3, 2, '[998100009]'),
  ('EXP420138', '饼房原料库存管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 6 个月以上饼房原料库存与效期管理"}', '["JC-13KQFUVERB"]', 'MINED', 'SK120003', 3, 2, '[998100009]'),
  ('EXP420139', '包间服务流程管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 10 间以上包间的服务流程管理"}', '["JC-QJPH7WWTU"]', 'MINED', 'SK120004', 3, 2, '[998100009]'),
  ('EXP420140', '餐厅翻台提速经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与翻台提速专项并提升 15% 以上"}', '["LI-104D3UR6B5"]', 'MINED', 'SK120004', 3, 2, '[998100009]'),
  ('EXP420141', '婚宴摆台经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 20 场以上婚宴摆台与现场配合"}', '["JC-273MM4LQLR"]', 'MINED', 'SK120004', 3, 2, '[998100009]'),
  ('EXP420142', '花式调酒出品经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"稳定出品 30 款以上花式调酒并驻场执行"}', '["LI-2ROHX4H51B"]', 'MINED', 'SK120005', 3, 2, '[998100009]'),
  ('EXP420143', '酒单配餐设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导设计 5 套以上酒单与菜品搭配方案"}', '["LI-V6RHOUGGF"]', 'MINED', 'SK120005', 3, 2, '[998100009]'),
  ('EXP420144', '咖啡机维护保养经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 2 台以上商用咖啡机的日常维护保养"}', '["JC-1H5FWZ4QOC"]', 'MINED', 'SK120005', 3, 2, '[998100009]'),
  ('EXP420145', '餐厅营收分析经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 4 个季度以上餐厅营收与毛利分析"}', '["JC-16SFND6L9"]', 'MINED', 'SK120006', 3, 2, '[998100009]'),
  ('EXP420146', '外卖平台运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营 2 个以上外卖平台门店并持续提升单量"}', '["LI-2G3ABA4C55"]', 'MINED', 'SK120006', 3, 2, '[998100009]'),
  ('EXP420147', '排队等位管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理高峰期排队等位 6 个月以上无客诉升级"}', '["JC-1SC0RYENJF"]', 'MINED', 'SK120006', 3, 2, '[998100009]');
COMMIT;
-- [REVIEW] EXP420130 宴席菜单设计经验 待人工复核
-- [REVIEW] EXP420131 后厨成本控制经验 待人工复核
-- [REVIEW] EXP420132 冰鲜原料分割加工经验 待人工复核
-- [REVIEW] EXP420133 出品摆盘标准化经验 待人工复核
-- [REVIEW] EXP420134 酥点开酥工艺经验 待人工复核
-- [REVIEW] EXP420135 大批量主食量产经验 待人工复核
-- [REVIEW] EXP420136 天然酵母发酵管理经验 待人工复核
-- [REVIEW] EXP420137 翻糖蛋糕制作经验 待人工复核
-- [REVIEW] EXP420138 饼房原料库存管理经验 待人工复核
-- [REVIEW] EXP420139 包间服务流程管理经验 待人工复核
-- [REVIEW] EXP420140 餐厅翻台提速经验 待人工复核
-- [REVIEW] EXP420141 婚宴摆台经验 待人工复核
-- [REVIEW] EXP420142 花式调酒出品经验 待人工复核
-- [REVIEW] EXP420143 酒单配餐设计经验 待人工复核
-- [REVIEW] EXP420144 咖啡机维护保养经验 待人工复核
-- [REVIEW] EXP420145 餐厅营收分析经验 待人工复核
-- [REVIEW] EXP420146 外卖平台运营经验 待人工复核
-- [REVIEW] EXP420147 排队等位管理经验 待人工复核
