-- 审核候选增量。仅在隔离库执行，不属于自动初始化或生产发布。
SET NAMES utf8mb4;
SET time_zone = '+08:00';
START TRANSACTION;
INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-excel-pivot', '数据透视表', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-MS_EXCEL' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-excel-pivot' OR (x.is_deleted = 0 AND x.concept_name = '数据透视表'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-excel-pivot-refresh', '刷新数据透视表', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-MS_EXCEL' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-excel-pivot-refresh' OR (x.is_deleted = 0 AND x.concept_name = '刷新数据透视表'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-excel-pivot-field', '配置数据透视表字段', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-MS_EXCEL' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-excel-pivot-field' OR (x.is_deleted = 0 AND x.concept_name = '配置数据透视表字段'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-power-query', 'Power Query', 'TOOL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-MS_PQ' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-power-query' OR (x.is_deleted = 0 AND x.concept_name = 'Power Query'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-power-query-import', 'Power Query 数据导入', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-MS_PQ' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-power-query-import' OR (x.is_deleted = 0 AND x.concept_name = 'Power Query 数据导入'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-power-query-edit', 'Power Query 查询编辑', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-MS_PQ' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-power-query-edit' OR (x.is_deleted = 0 AND x.concept_name = 'Power Query 查询编辑'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-python-list', 'Python 列表推导式', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-PY_DOC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-python-list' OR (x.is_deleted = 0 AND x.concept_name = 'Python 列表推导式'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-python-dict', 'Python 字典操作', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-PY_DOC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-python-dict' OR (x.is_deleted = 0 AND x.concept_name = 'Python 字典操作'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-python-exception', 'Python 异常处理', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-PY_DOC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-python-exception' OR (x.is_deleted = 0 AND x.concept_name = 'Python 异常处理'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-python-class', 'Python 类定义', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-PY_DOC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-python-class' OR (x.is_deleted = 0 AND x.concept_name = 'Python 类定义'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-python-module', 'Python 模块导入', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-PY_DOC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-python-module' OR (x.is_deleted = 0 AND x.concept_name = 'Python 模块导入'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-python-file', 'Python 文件读写', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-PY_DOC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-python-file' OR (x.is_deleted = 0 AND x.concept_name = 'Python 文件读写'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-python-json', 'Python JSON 序列化', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-PY_DOC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-python-json' OR (x.is_deleted = 0 AND x.concept_name = 'Python JSON 序列化'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-restaurant-table', '餐桌摆台', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_FOOD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-restaurant-table' OR (x.is_deleted = 0 AND x.concept_name = '餐桌摆台'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-chinese-table', '中餐摆台', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_FOOD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-chinese-table' OR (x.is_deleted = 0 AND x.concept_name = '中餐摆台'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-napkin-fold', '餐巾折花', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_FOOD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-napkin-fold' OR (x.is_deleted = 0 AND x.concept_name = '餐巾折花'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-tray-handling', '餐饮托盘操作', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_FOOD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-tray-handling' OR (x.is_deleted = 0 AND x.concept_name = '餐饮托盘操作'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-guest-reception', '餐厅迎宾', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_FOOD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-guest-reception' OR (x.is_deleted = 0 AND x.concept_name = '餐厅迎宾'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-guest-seating', '餐厅引位', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_FOOD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-guest-seating' OR (x.is_deleted = 0 AND x.concept_name = '餐厅引位'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-take-order', '餐饮点单', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_FOOD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-take-order' OR (x.is_deleted = 0 AND x.concept_name = '餐饮点单'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-menu-intro', '菜品介绍', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_FOOD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-menu-intro' OR (x.is_deleted = 0 AND x.concept_name = '菜品介绍'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-beverage-service', '餐厅酒水服务', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_FOOD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-beverage-service' OR (x.is_deleted = 0 AND x.concept_name = '餐厅酒水服务'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-banquet-layout', '宴会餐桌布置', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_FOOD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-banquet-layout' OR (x.is_deleted = 0 AND x.concept_name = '宴会餐桌布置'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-complaints', '客户投诉处理', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_COMPLAINT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-complaints' OR (x.is_deleted = 0 AND x.concept_name = '客户投诉处理'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-complaint-assess', '按服务政策评估投诉', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_COMPLAINT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-complaint-assess' OR (x.is_deleted = 0 AND x.concept_name = '按服务政策评估投诉'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-complaint-impact', '评估投诉影响', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_COMPLAINT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-complaint-impact' OR (x.is_deleted = 0 AND x.concept_name = '评估投诉影响'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-receipt-check', '进货单据核对', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_STOCK' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-receipt-check' OR (x.is_deleted = 0 AND x.concept_name = '进货单据核对'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-damage', '来货破损检查', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_STOCK' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-damage' OR (x.is_deleted = 0 AND x.concept_name = '来货破损检查'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-expiry', '来货有效期检查', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_STOCK' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-expiry' OR (x.is_deleted = 0 AND x.concept_name = '来货有效期检查'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-temperature', '易腐货品测温', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_STOCK' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-temperature' OR (x.is_deleted = 0 AND x.concept_name = '易腐货品测温'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-temp-log', '易腐货品温度记录', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_STOCK' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-temp-log' OR (x.is_deleted = 0 AND x.concept_name = '易腐货品温度记录'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-discrepancy', '进货差异识别', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_STOCK' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-discrepancy' OR (x.is_deleted = 0 AND x.concept_name = '进货差异识别'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-reject', '不合格来货拒收', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_STOCK' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-reject' OR (x.is_deleted = 0 AND x.concept_name = '不合格来货拒收'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-rotation', '库存轮换', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-AU_STOCK' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-rotation' OR (x.is_deleted = 0 AND x.concept_name = '库存轮换'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-audit', '仓库库存盘点', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-audit' OR (x.is_deleted = 0 AND x.concept_name = '仓库库存盘点'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-wms', '仓库管理系统', 'TOOL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-wms' OR (x.is_deleted = 0 AND x.concept_name = '仓库管理系统'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-wms-admin', '仓库管理系统维护', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-wms-admin' OR (x.is_deleted = 0 AND x.concept_name = '仓库管理系统维护'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cargo-receipt', '货物收货', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cargo-receipt' OR (x.is_deleted = 0 AND x.concept_name = '货物收货'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cargo-inspection', '货物验收检验', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cargo-inspection' OR (x.is_deleted = 0 AND x.concept_name = '货物验收检验'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cargo-dispatch', '货物发运', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cargo-dispatch' OR (x.is_deleted = 0 AND x.concept_name = '货物发运'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cargo-tracking', '货物运输跟踪', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cargo-tracking' OR (x.is_deleted = 0 AND x.concept_name = '货物运输跟踪'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cold-pack', '冷链货品包装', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cold-pack' OR (x.is_deleted = 0 AND x.concept_name = '冷链货品包装'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-schedule-dispatch', '向承运人员传达运输排程', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-schedule-dispatch' OR (x.is_deleted = 0 AND x.concept_name = '向承运人员传达运输排程'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-import-export-docs', '进出口运输单证管理', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-import-export-docs' OR (x.is_deleted = 0 AND x.concept_name = '进出口运输单证管理'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-freight-insurance-docs', '货运保险单证处理', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-freight-insurance-docs' OR (x.is_deleted = 0 AND x.concept_name = '货运保险单证处理'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-freight-claims', '货运索赔申报', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-freight-claims' OR (x.is_deleted = 0 AND x.concept_name = '货运索赔申报'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cargo-rigging', '货物吊装索具作业', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cargo-rigging' OR (x.is_deleted = 0 AND x.concept_name = '货物吊装索具作业'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-safety-report', '作业安全事故报告', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_LOGISTICS' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-safety-report' OR (x.is_deleted = 0 AND x.concept_name = '作业安全事故报告'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-retail-fulfillment', '零售订单履约', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_RETAIL' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-retail-fulfillment' OR (x.is_deleted = 0 AND x.concept_name = '零售订单履约'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-retail-returns', '零售退货处理', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_RETAIL' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-retail-returns' OR (x.is_deleted = 0 AND x.concept_name = '零售退货处理'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-customer-feedback', '顾客反馈收集', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_RETAIL' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-customer-feedback' OR (x.is_deleted = 0 AND x.concept_name = '顾客反馈收集'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-service-recovery-design', '服务补救机制设计', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_RETAIL' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-service-recovery-design' OR (x.is_deleted = 0 AND x.concept_name = '服务补救机制设计'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-loyalty-ops', '客户忠诚计划运营', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_RETAIL' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-loyalty-ops' OR (x.is_deleted = 0 AND x.concept_name = '客户忠诚计划运营'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-supplier-metrics', '供应商绩效指标设计', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-SG_RETAIL' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-supplier-metrics' OR (x.is_deleted = 0 AND x.concept_name = '供应商绩效指标设计'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-welding', '焊接', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_WELD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-welding' OR (x.is_deleted = 0 AND x.concept_name = '焊接'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-smaw', '焊条电弧焊', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_WELD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-smaw' OR (x.is_deleted = 0 AND x.concept_name = '焊条电弧焊'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-gmaw', '熔化极气体保护焊', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_WELD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-gmaw' OR (x.is_deleted = 0 AND x.concept_name = '熔化极气体保护焊'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-gmaw-co2', '实心焊丝二氧化碳气体保护焊', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_WELD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-gmaw-co2' OR (x.is_deleted = 0 AND x.concept_name = '实心焊丝二氧化碳气体保护焊'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-fcaw', '药芯焊丝电弧焊', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_WELD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-fcaw' OR (x.is_deleted = 0 AND x.concept_name = '药芯焊丝电弧焊'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-fcaw-co2', '药芯焊丝二氧化碳气体保护焊', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_WELD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-fcaw-co2' OR (x.is_deleted = 0 AND x.concept_name = '药芯焊丝二氧化碳气体保护焊'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-tig', '钨极惰性气体保护焊', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_WELD' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-tig' OR (x.is_deleted = 0 AND x.concept_name = '钨极惰性气体保护焊'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-wire-check', '用万用表检查连接线', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-wire-check' OR (x.is_deleted = 0 AND x.concept_name = '用万用表检查连接线'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cold-crimp-inspect', '冷压连接质量检查', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cold-crimp-inspect' OR (x.is_deleted = 0 AND x.concept_name = '冷压连接质量检查'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-solder-joint-inspect', '电子焊点质量检查', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-solder-joint-inspect' OR (x.is_deleted = 0 AND x.concept_name = '电子焊点质量检查'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-circuit-diagram-prep', '电路原理图准备', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-circuit-diagram-prep' OR (x.is_deleted = 0 AND x.concept_name = '电路原理图准备'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-debug-instructions', '识读整机调试工艺文件', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-debug-instructions' OR (x.is_deleted = 0 AND x.concept_name = '识读整机调试工艺文件'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-test-instrument-selection', '选用整机调试仪表', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-test-instrument-selection' OR (x.is_deleted = 0 AND x.concept_name = '选用整机调试仪表'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-machine-assembly', '整机装配', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-machine-assembly' OR (x.is_deleted = 0 AND x.concept_name = '整机装配'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-machine-assembly-sequence', '制定整机装配顺序', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-machine-assembly-sequence' OR (x.is_deleted = 0 AND x.concept_name = '制定整机装配顺序'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-machine-io-test', '建立整机输入输出测试系统', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-machine-io-test' OR (x.is_deleted = 0 AND x.concept_name = '建立整机输入输出测试系统'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-machine-leakage', '检查整机漏电', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-machine-leakage' OR (x.is_deleted = 0 AND x.concept_name = '检查整机漏电'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-machine-insulation', '检查整机绝缘性能', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-machine-insulation' OR (x.is_deleted = 0 AND x.concept_name = '检查整机绝缘性能'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-machine-diagnosis', '分析整机故障原因', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-machine-diagnosis' OR (x.is_deleted = 0 AND x.concept_name = '分析整机故障原因'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-hmi-plc', '配置触摸屏与 PLC 通信', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-hmi-plc' OR (x.is_deleted = 0 AND x.concept_name = '配置触摸屏与 PLC 通信'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-hmi-edit', '触摸屏组态画面编辑', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-hmi-edit' OR (x.is_deleted = 0 AND x.concept_name = '触摸屏组态画面编辑'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-hmi-diagnosis', '触摸屏功能故障排查', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_ELECT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-hmi-diagnosis' OR (x.is_deleted = 0 AND x.concept_name = '触摸屏功能故障排查'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-receive-barcode', '入库商品条码扫描', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'JP_JILPT_N700' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-receive-barcode' OR (x.is_deleted = 0 AND x.concept_name = '入库商品条码扫描'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-count-order', '入库数量与采购订单核对', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'JP_JILPT_N700' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-count-order' OR (x.is_deleted = 0 AND x.concept_name = '入库数量与采购订单核对'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-sort-destination', '按发往目的地分拣货物', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'JP_JILPT_N700' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-sort-destination' OR (x.is_deleted = 0 AND x.concept_name = '按发往目的地分拣货物'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-label-outbound-count', '粘贴出库数量标签', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'JP_JILPT_N700' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-label-outbound-count' OR (x.is_deleted = 0 AND x.concept_name = '粘贴出库数量标签'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-price-tag', '出货商品价格标记', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'JP_JILPT_N700' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-price-tag' OR (x.is_deleted = 0 AND x.concept_name = '出货商品价格标记'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-stock-outbound-pack', '出库货品包装', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'JP_JILPT_N700' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-stock-outbound-pack' OR (x.is_deleted = 0 AND x.concept_name = '出库货品包装'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-complaint-root-cause', '核查客户投诉原因', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-HK_COMPLAINT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-complaint-root-cause' OR (x.is_deleted = 0 AND x.concept_name = '核查客户投诉原因'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-complaint-escalation', '客户投诉升级转办', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-HK_COMPLAINT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-complaint-escalation' OR (x.is_deleted = 0 AND x.concept_name = '客户投诉升级转办'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-complaint-remedy', '提出客诉解决方案', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-HK_COMPLAINT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-complaint-remedy' OR (x.is_deleted = 0 AND x.concept_name = '提出客诉解决方案'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-complaint-progress', '向客户通报客诉进度', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-HK_COMPLAINT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-complaint-progress' OR (x.is_deleted = 0 AND x.concept_name = '向客户通报客诉进度'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-complaint-record', '记录客户投诉', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-HK_COMPLAINT' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-complaint-record' OR (x.is_deleted = 0 AND x.concept_name = '记录客户投诉'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cnc-fixture-mount', '用通用夹具装夹零件', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_CNC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cnc-fixture-mount' OR (x.is_deleted = 0 AND x.concept_name = '用通用夹具装夹零件'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cnc-clamp-precision', '校核零件装夹精度', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_CNC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cnc-clamp-precision' OR (x.is_deleted = 0 AND x.concept_name = '校核零件装夹精度'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cnc-tool-card', '按刀具卡选用刀具', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_CNC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cnc-tool-card' OR (x.is_deleted = 0 AND x.concept_name = '按刀具卡选用刀具'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cnc-tool-interference', '检查数控刀具干涉', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_CNC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cnc-tool-interference' OR (x.is_deleted = 0 AND x.concept_name = '检查数控刀具干涉'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cnc-tool-interference-clear', '排除数控刀具干涉', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_CNC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cnc-tool-interference-clear' OR (x.is_deleted = 0 AND x.concept_name = '排除数控刀具干涉'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cnc-tool-resharpen', '数控切削刀具刃磨', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_CNC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cnc-tool-resharpen' OR (x.is_deleted = 0 AND x.concept_name = '数控切削刀具刃磨'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cnc-thread-measure', '单线螺纹量具检测', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_CNC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cnc-thread-measure' OR (x.is_deleted = 0 AND x.concept_name = '单线螺纹量具检测'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cnc-inline-measure', '运行零件在线检测程序', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_CNC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cnc-inline-measure' OR (x.is_deleted = 0 AND x.concept_name = '运行零件在线检测程序'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cnc-tool-wear-offset', '数控刀具磨损误差补偿', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_CNC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cnc-tool-wear-offset' OR (x.is_deleted = 0 AND x.concept_name = '数控刀具磨损误差补偿'));

INSERT INTO kb_skill (concept_code, concept_name, skill_kind, state, source_ids, created_by, updated_by)
SELECT 'TRS-cnc-sim-validate', '多轴数控加工程序仿真校验', 'SKILL', 2, JSON_ARRAY(s.id), 'knowledge-draft', 'knowledge-draft'
FROM kb_source AS s
WHERE s.scope_key = 'GLOBAL' AND s.source_code = 'TRS-20261127-CN_CNC' AND s.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_skill AS x WHERE x.concept_code = 'TRS-cnc-sim-validate' OR (x.is_deleted = 0 AND x.concept_name = '多轴数控加工程序仿真校验'));
COMMIT;
