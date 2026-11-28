-- 审核候选增量。仅在隔离库执行，不属于自动初始化或生产发布。
SET NAMES utf8mb4;
SET time_zone = '+08:00';
START TRANSACTION;
INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-MS_EXCEL', 'Microsoft Support / Excel 数据透视表', 'Microsoft', 7, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-MS_EXCEL');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-MS_PQ', 'Microsoft Support / Excel Power Query', 'Microsoft', 7, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-MS_PQ');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-PY_DOC', 'Python 3.13 官方中文教程', 'Python Software Foundation', 7, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-PY_DOC');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-CN_FOOD', '人社部职业培训：餐厅服务员四级；上海人社 2020 正式标准', '中国政府公开资料', 1, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-CN_FOOD');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-CN_WELD', '人社部初级焊工课程；湖南政府转载国赛技术文件；全国标准平台', '中国政府公开资料', 1, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-CN_WELD');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-CN_ELECT', '人社部电子专用设备装调工国家职业技能标准（2021）', '中国政府公开资料', 1, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-CN_ELECT');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-SG_RETAIL', 'SkillsFuture Singapore / Skills Framework for Retail', 'SkillsFuture Singapore', 3, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-SG_RETAIL');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-SG_LOGISTICS', 'SkillsFuture Singapore / Skills Framework for Logistics', 'SkillsFuture Singapore', 3, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-SG_LOGISTICS');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-AU_STOCK', 'National Training Register / SITXINV006', 'Australian National Training Register', 3, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-AU_STOCK');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-AU_COMPLAINT', 'National Training Register / BSBOPS305', 'Australian National Training Register', 3, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-AU_COMPLAINT');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'JP_JILPT_N700', 'JILPT 職業情報データベース 簡易版数値系 ver.7.00', 'JILPT', 3, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'JP_JILPT_N700');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'JP_JILPT_D701', 'JILPT 職業情報データベース 解説系 ver.7.01', 'JILPT', 3, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'JP_JILPT_D701');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-HK_COMPLAINT', '香港资历架构 零售业能力标准 111333L3', '香港资历架构', 3, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-HK_COMPLAINT');

INSERT INTO kb_source (scope_key, source_code, source_name, publisher_name, source_type, created_by, updated_by)
SELECT 'GLOBAL', 'TRS-20261127-CN_CNC', '多工序数控机床操作调整工 2021', '中国政府公开资料', 1, 'knowledge-draft', 'knowledge-draft'
WHERE NOT EXISTS (SELECT 1 FROM kb_source WHERE scope_key = 'GLOBAL' AND source_code = 'TRS-20261127-CN_CNC');
COMMIT;
