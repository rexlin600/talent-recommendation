-- 推荐字段字典种子。由 app.cli.render_facet_seed 从代码定义生成，请勿直接修改。
-- 只用于空表初始化。已有库请先检查 app.cli.prune_kb_facets，不要重导。
SET NAMES utf8mb4;
START TRANSACTION;

INSERT INTO kb_facet (version, facet_code, facet_name, dimension, pair_kind, value_kind, comparator, catalogs, allowed_uses, qualifier, unit) VALUES
  (1, 'BASIC.EDU_DEGREE', '学位', 'education', 'REQ_CAP', 'ENUM', 'EQ', '[]', '["qualification","ranking"]', NULL, NULL),
  (1, 'BASIC.EDU_LEVEL', '学历', 'education', 'REQ_CAP', 'ORDERED_ENUM', 'ORDER_GTE', '[]', '["qualification","ranking"]', NULL, NULL),
  (1, 'BASIC.EDU_MAJOR', '专业', 'education', 'REQ_CAP', 'CONCEPT', 'CONCEPT_COVERS', '["major"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'BASIC.EDU_STUDY_MODE', '学习方式', 'education', 'REQ_CAP', 'ENUM', 'EQ', '[]', '["qualification","review"]', NULL, NULL),
  (1, 'BASIC.LOCATION', '当前所在地', 'education', 'REQ_CAP', 'CONCEPT', 'GEO_COVERS', '["region"]', '["qualification","review"]', NULL, NULL),
  (1, 'BASIC.WORK_MONTHS', '工作年限', 'education', 'REQ_CAP', 'RANGE', 'RANGE_CONTAINS', '[]', '["qualification","ranking"]', NULL, 'month'),
  (1, 'COMPANY.ATTR', '企业属性', 'industry_company', 'REQ_CAP', 'SET', 'INTERSECTS', '["company"]', '["review","ranking"]', NULL, NULL),
  (1, 'COMPANY.EMPLOYER', '任职企业', 'industry_company', 'REQ_CAP', 'CONCEPT', 'CONCEPT_COVERS', '["company"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'CRED.CERTIFICATE', '证书与资质', 'credential_language', 'REQ_CAP', 'CREDENTIAL', 'HELD_VALID', '["certificate"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'CRED.LANGUAGE', '语言', 'credential_language', 'REQ_CAP', 'PRACTICE', 'LANGUAGE', '["language"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'EXP.ACHIEVEMENT', '个人成果', 'experience', 'REQ_CAP', 'PRACTICE', 'MEASUREMENT', '[]', '["qualification","ranking","recall","display"]', NULL, NULL),
  (1, 'EXP.EMPLOYMENT_HISTORY', '任职经历与性质', 'experience', 'REQ_CAP', 'PRACTICE', 'PRACTICE', '["skill"]', '["qualification","ranking","recall","display"]', 'EXPERIENCE', NULL),
  (1, 'EXP.PROJECT', '相关项目经历', 'experience', 'REQ_CAP', 'PRACTICE', 'PRACTICE', '["industry","skill"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'INDUSTRY.BUSINESS', '本人业务与产品', 'industry_company', 'REQ_CAP', 'CONCEPT', 'CONCEPT_COVERS', '["industry"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'INDUSTRY.CUSTOMER', '客户行业与服务场景', 'industry_company', 'REQ_CAP', 'CONCEPT', 'CONCEPT_COVERS', '["industry"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'INDUSTRY.EMPLOYER', '雇主行业', 'industry_company', 'REQ_CAP', 'CONCEPT', 'CONCEPT_COVERS', '["industry"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'INTENT.AVAILABLE', '到岗时间', 'intent', 'OFFER_INTENT', 'DATE_OR_NOTICE', 'DATE_NOT_AFTER', '[]', '["opportunity"]', NULL, NULL),
  (1, 'INTENT.CITY', '工作地点', 'intent', 'OFFER_INTENT', 'CONCEPT', 'GEO_COVERS', '["region"]', '["opportunity"]', NULL, NULL),
  (1, 'INTENT.EMPLOYMENT', '用工类型', 'intent', 'OFFER_INTENT', 'SET', 'INTERSECTS', '[]', '["opportunity"]', NULL, NULL),
  (1, 'INTENT.FUNCTION', '期望职能', 'intent', 'OFFER_INTENT', 'CONCEPT', 'CONCEPT_COVERS', '["function"]', '["opportunity","recall"]', NULL, NULL),
  (1, 'INTENT.INDUSTRY', '期望行业', 'intent', 'OFFER_INTENT', 'CONCEPT', 'CONCEPT_COVERS', '["industry"]', '["opportunity","recall"]', NULL, NULL),
  (1, 'INTENT.POSITION', '期望岗位', 'intent', 'OFFER_INTENT', 'CONCEPT', 'CONCEPT_COVERS', '["position"]', '["opportunity","recall"]', NULL, NULL),
  (1, 'INTENT.SALARY', '薪资', 'intent', 'OFFER_INTENT', 'RANGE', 'SALARY_OVERLAP', '[]', '["opportunity"]', NULL, NULL),
  (1, 'INTENT.SCHEDULE', '班次与工时', 'intent', 'OFFER_INTENT', 'SCHEDULE', 'SCHEDULE', '[]', '["opportunity","review"]', NULL, NULL),
  (1, 'INTENT.TRAVEL', '出差与驻场', 'intent', 'OFFER_INTENT', 'SCHEDULE', 'SCHEDULE', '[]', '["opportunity","review"]', NULL, NULL),
  (1, 'INTENT.WORK_MODE', '办公方式', 'intent', 'OFFER_INTENT', 'SET', 'INTERSECTS', '[]', '["opportunity"]', NULL, NULL),
  (1, 'ROLE.FUNCTION', '职能', 'position_function', 'REQ_CAP', 'CONCEPT', 'CONCEPT_COVERS', '["function"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'ROLE.MANAGEMENT', '直接管理经验', 'position_function', 'REQ_CAP', 'RANGE', 'RANGE_CONTAINS', '[]', '["qualification","ranking"]', NULL, NULL),
  (1, 'ROLE.POSITION', '任职岗位', 'position_function', 'REQ_CAP', 'CONCEPT', 'CONCEPT_COVERS', '["position"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'ROLE.RESPONSIBILITY', '责任范围', 'position_function', 'REQ_CAP', 'PRACTICE', 'PRACTICE', '["function"]', '["qualification","ranking","recall"]', NULL, NULL),
  (1, 'SKILL.METHOD', '方法', 'skill_method', 'REQ_CAP', 'PRACTICE', 'PRACTICE', '["skill"]', '["qualification","ranking","recall"]', 'METHOD', NULL),
  (1, 'SKILL.TOOL', '工具', 'skill_method', 'REQ_CAP', 'PRACTICE', 'PRACTICE', '["skill"]', '["qualification","ranking","recall"]', 'TOOL', NULL),
  (1, 'SKILL.USED', '技能', 'skill_method', 'REQ_CAP', 'PRACTICE', 'PRACTICE', '["skill"]', '["qualification","ranking","recall"]', 'SKILL', NULL);

COMMIT;
