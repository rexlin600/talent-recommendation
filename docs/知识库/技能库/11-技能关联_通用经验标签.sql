-- kb_concept_relation L1 经验标签关联增量，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 来源登记: [999000002] 职能定义库73个fn职能节点 | 本仓库 | file:docs/知识库/06-职能_kb_function.sql
-- L1 经验标签 → fn 职能 CLASSIFIED_AS 映射 | 2026-11-30 | 共 92 行 | 仅挂 fn- 正式职能码（PLAT-7-* 平台别名不挂）
-- RELBATCH: L1 B1 技术研发 → 职能映射 26 行 | 2026-11-30
START TRANSACTION;
INSERT INTO kb_concept_relation
  (source_concept_type, source_concept_code, target_concept_type, target_concept_code, relation_type, state, source_ids)
VALUES
  (1, 'EXP900001', 7, 'fn-software-development', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900002', 7, 'fn-software-development', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900003', 7, 'fn-software-development', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900004', 7, 'fn-software-development', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900005', 7, 'fn-software-development', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900005', 7, 'fn-data-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900006', 7, 'fn-software-development', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900006', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900007', 7, 'fn-software-testing', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900008', 7, 'fn-cloud-operations', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900009', 7, 'fn-cloud-operations', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900010', 7, 'fn-data-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900011', 7, 'fn-data-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900012', 7, 'fn-software-development', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900013', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900014', 7, 'fn-software-development', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900015', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900016', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900017', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900018', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900019', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900020', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900021', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900022', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900023', 7, 'fn-engineering', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900023', 7, 'fn-customer-success', 'CLASSIFIED_AS', 2, NULL);
COMMIT;
-- RELBATCH: L1 B2 产品项目 → 职能映射 5 行 | 2026-11-30
START TRANSACTION;
INSERT INTO kb_concept_relation
  (source_concept_type, source_concept_code, target_concept_type, target_concept_code, relation_type, state, source_ids)
VALUES
  (1, 'EXP900024', 7, 'fn-product-management', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900025', 7, 'fn-product-project', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900025', 7, 'fn-digital-project', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900026', 7, 'fn-digital-project', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900027', 7, 'fn-construction-project', 'CLASSIFIED_AS', 2, NULL);
COMMIT;
-- RELBATCH: L1 B3 销售 → 职能映射 13 行 | 2026-11-30
START TRANSACTION;
INSERT INTO kb_concept_relation
  (source_concept_type, source_concept_code, target_concept_type, target_concept_code, relation_type, state, source_ids)
VALUES
  (1, 'EXP900028', 7, 'fn-sales-market', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900028', 7, 'fn-customer-sales', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900029', 7, 'fn-customer-sales', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900030', 7, 'fn-channel-sales', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900031', 7, 'fn-customer-sales', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900032', 7, 'fn-customer-sales', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900033', 7, 'fn-market-marketing', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900034', 7, 'fn-market-marketing', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900035', 7, 'fn-market-marketing', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900036', 7, 'fn-channel-sales', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900037', 7, 'fn-market-marketing', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900038', 7, 'fn-customer-sales', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900038', 7, 'fn-channel-sales', 'CLASSIFIED_AS', 2, NULL);
COMMIT;
-- RELBATCH: L1 B4 运营客服 → 职能映射 12 行 | 2026-11-30
START TRANSACTION;
INSERT INTO kb_concept_relation
  (source_concept_type, source_concept_code, target_concept_type, target_concept_code, relation_type, state, source_ids)
VALUES
  (1, 'EXP900039', 7, 'fn-user-operations', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900040', 7, 'fn-content-operations', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900041', 7, 'fn-user-operations', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900041', 7, 'fn-content-operations', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900042', 7, 'fn-content-operations', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900043', 7, 'fn-content-operations', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900044', 7, 'fn-user-operations', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900045', 7, 'fn-customer-success', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900046', 7, 'fn-customer-success', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900046', 7, 'fn-operations-customer', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900047', 7, 'fn-customer-success', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900047', 7, 'fn-digital-project', 'CLASSIFIED_AS', 2, NULL);
COMMIT;
-- RELBATCH: L1 B5 生产供应链 → 职能映射 14 行 | 2026-11-30
START TRANSACTION;
INSERT INTO kb_concept_relation
  (source_concept_type, source_concept_code, target_concept_type, target_concept_code, relation_type, state, source_ids)
VALUES
  (1, 'EXP900048', 7, 'fn-production', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900049', 7, 'fn-production', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900050', 7, 'fn-production', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900051', 7, 'fn-production', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900051', 7, 'fn-manufacturing-quality', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900052', 7, 'fn-production', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900053', 7, 'fn-manufacturing-quality', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900054', 7, 'fn-manufacturing-quality', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900055', 7, 'fn-procurement-logistics', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900056', 7, 'fn-procurement-logistics', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900056', 7, 'fn-production-supply', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900057', 7, 'fn-procurement-logistics', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900058', 7, 'fn-procurement-logistics', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900059', 7, 'fn-procurement-logistics', 'CLASSIFIED_AS', 2, NULL);
COMMIT;
-- RELBATCH: L1 B6 财务法务 → 职能映射 6 行 | 2026-11-30
START TRANSACTION;
INSERT INTO kb_concept_relation
  (source_concept_type, source_concept_code, target_concept_type, target_concept_code, relation_type, state, source_ids)
VALUES
  (1, 'EXP900060', 7, 'fn-finance-accounting', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900061', 7, 'fn-finance-accounting', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900062', 7, 'fn-finance-accounting', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900063', 7, 'fn-legal-compliance', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900063', 7, 'fn-finance-legal', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900064', 7, 'fn-legal-compliance', 'CLASSIFIED_AS', 2, NULL);
COMMIT;
-- RELBATCH: L1 B7 人力行政 → 职能映射 15 行 | 2026-11-30
START TRANSACTION;
INSERT INTO kb_concept_relation
  (source_concept_type, source_concept_code, target_concept_type, target_concept_code, relation_type, state, source_ids)
VALUES
  (1, 'EXP900065', 7, 'fn-human-resources', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900065', 7, 'fn-people-admin', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900066', 7, 'fn-hr-recruitment', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900066', 7, 'fn-hr-sourcing', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900066', 7, 'fn-hr-headhunting', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900066', 7, 'fn-hr-intermediary', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900067', 7, 'fn-hr-development', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900067', 7, 'fn-hr-learning-delivery', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900068', 7, 'fn-hr-compensation', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900068', 7, 'fn-hr-performance', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900069', 7, 'fn-hr-labor-relations', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900069', 7, 'fn-hr-labor-disputes', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900070', 7, 'fn-administration', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900070', 7, 'fn-people-admin', 'CLASSIFIED_AS', 2, NULL),
  (1, 'EXP900071', 7, 'fn-administration', 'CLASSIFIED_AS', 2, NULL);
COMMIT;
-- RELBATCH: L1 B19 科研咨询 → 职能映射 1 行 | 2026-11-30
START TRANSACTION;
INSERT INTO kb_concept_relation
  (source_concept_type, source_concept_code, target_concept_type, target_concept_code, relation_type, state, source_ids)
VALUES
  (1, 'EXP900158', 7, 'fn-hr-consulting', 'CLASSIFIED_AS', 2, NULL);
COMMIT;
-- [REVIEW] L1→fn 映射全量待人工复核 | 已映射职能 38/73 | 未映射 35 个(多为 HR 三四级子职能及无对应通用经验域): fn-hr-assessment-selection、fn-hr-bargaining、fn-hr-benefits、fn-hr-campus-recruitment、fn-hr-career-development、fn-hr-comp-structure、fn-hr-comp-survey、fn-hr-counseling、fn-hr-dispatch、fn-hr-employment-contracts、fn-hr-employment-standards、fn-hr-exam-management、fn-hr-hiring-evaluation、fn-hr-hiring-plan、fn-hr-instruction-design、fn-hr-learning-cost、fn-hr-learning-evaluation、fn-hr-learning-needs、fn-hr-market-information、fn-hr-onboarding-allocation、fn-hr-organization-design、fn-hr-outsourcing、fn-hr-payroll、fn-hr-people-systems、fn-hr-performance-design、fn-hr-performance-feedback、fn-hr-performance-review、fn-hr-project-employment、fn-hr-service、fn-hr-staff-communication、fn-hr-staffing-quota、fn-hr-talent-testing-service、fn-hr-tax、fn-hr-workforce-demand、fn-hr-workforce-planning
