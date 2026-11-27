-- 知识库建表脚本，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 知识库保存已确认的标准概念、语义关系、实体及其别名，供简历、人才和岗位模块归一化与检索。
-- 应用校验概念层级、关系方向与别名归属。逻辑删除时将 is_deleted 更新为该行 ID。
SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 七类概念共用新词审核、别名归一和关系校验。parent_code 记录同类型层级，概念编码永久唯一，停用和逻辑删除后仍供历史业务引用。
CREATE TABLE kb_concept (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_type TINYINT UNSIGNED NOT NULL COMMENT '1 技能，2 工具，3 方法，4 语言，5 职位，6 行业，7 职能',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码，顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级，顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用，2 停用',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_concept_code (concept_code),
  KEY idx_kb_concept_type_name (concept_type, concept_name, is_deleted),
  KEY idx_kb_concept_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_concept_type CHECK (concept_type BETWEEN 1 AND 7)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='分层标准概念词典';

CREATE TABLE kb_concept_alias (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '关联 kb_concept.concept_code',
  alias_name VARCHAR(192) NOT NULL COMMENT '同义词或常见写法',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_concept_alias (alias_name, concept_code, is_deleted),
  KEY idx_kb_concept_alias_code (concept_code, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='标准概念同义词';

-- 每行表示一条有向关系，允许跨概念类型。应用按 relation_type 校验两端的概念类型。
CREATE TABLE kb_concept_relation (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  source_concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '起点 kb_concept.concept_code',
  target_concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '终点 kb_concept.concept_code',
  relation_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '如 REQUIRES_SKILL 职业所需技能，RELATED_SKILL 相关技能，IN_DOMAIN 所属领域，ALTERNATIVE_TO 工具替代',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用，2 停用',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_concept_relation (source_concept_code, relation_type, target_concept_code, is_deleted),
  KEY idx_kb_concept_relation_source (source_concept_code, is_deleted, state, relation_type),
  KEY idx_kb_concept_relation_target (target_concept_code, is_deleted, state, relation_type),
  CONSTRAINT ck_kb_concept_relation_distinct CHECK (source_concept_code <> target_concept_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='标准概念关系';

-- 应用校验实体及别名归属。同名实体和别名可以并存，归一时结合登记标识、地区或颁发机构消歧。
CREATE TABLE kb_company (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  company_name VARCHAR(192) NOT NULL COMMENT '公司标准名称，有登记信息时使用登记名称',
  unified_social_credit_code CHAR(18) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '中国统一社会信用代码，采用大写形式',
  country_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '登记国家或地区的两位代码',
  registered_city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '登记城市行政区划代码',
  registration_status VARCHAR(64) NULL COMMENT '登记机关公布的状态，如存续、注销、吊销',
  established_on DATE NULL COMMENT '登记成立日期',
  industry_concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '公司所属行业，引用类型为行业的 kb_concept.concept_code',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '主数据状态，1 启用，2 停用',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_company_credit_code (unified_social_credit_code, is_deleted),
  KEY idx_kb_company_name (company_name, is_deleted, state, id),
  KEY idx_kb_company_industry (industry_concept_code, is_deleted, state, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='公司主数据';

CREATE TABLE kb_company_listing (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  company_id BIGINT NOT NULL COMMENT '上市主体 kb_company.id',
  exchange_code VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '证券交易所代码，采用市场识别码 MIC',
  stock_code VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '交易所证券代码，保留字母和前导零',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_company_listing (exchange_code, stock_code, is_deleted),
  KEY idx_kb_company_listing_owner (company_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='公司当前上市证券，每个市场和证券代码一行';

CREATE TABLE kb_company_alias (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  company_id BIGINT NOT NULL COMMENT '关联 kb_company.id',
  alias_name VARCHAR(192) NOT NULL COMMENT '简称、曾用名或其他经确认的别名',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_company_alias (alias_name, is_deleted, company_id),
  KEY idx_kb_company_alias_owner (company_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='公司别名';

CREATE TABLE kb_school (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  school_name VARCHAR(192) NOT NULL COMMENT '院校标准名称',
  country_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在国家或地区的两位代码',
  province_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在省级行政区代码，由名单省份分组规范化',
  city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在城市行政区划代码',
  official_code VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '教育主管部门公布的院校标识码，中国内地取教育部名单的学校标识码',
  school_category VARCHAR(32) NULL COMMENT '院校类别，如普通高校、成人高校',
  school_level VARCHAR(32) NULL COMMENT '院校办学层次，如本科、专科，来源未披露时为空',
  supervising_authority VARCHAR(192) NULL COMMENT '主管部门名称',
  ownership_type VARCHAR(64) NULL COMMENT '有明确依据的办学性质，如公办、民办、中外合作办学',
  is_985 TINYINT UNSIGNED NULL COMMENT '是否 985 院校，0 否，1 是，NULL 未知或不适用',
  is_211 TINYINT UNSIGNED NULL COMMENT '是否 211 院校，0 否，1 是，NULL 未知或不适用',
  is_double_first_class TINYINT UNSIGNED NULL COMMENT '是否双一流建设高校，0 否，1 是，NULL 未知或不适用',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用，2 停用',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_school_official_code (country_code, official_code, is_deleted),
  KEY idx_kb_school_name (school_name, is_deleted, state, id),
  KEY idx_kb_school_filter (province_code, school_level, ownership_type, is_deleted),
  CONSTRAINT ck_kb_school_code_country CHECK (official_code IS NULL OR country_code IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校主数据';

CREATE TABLE kb_school_alias (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  school_id BIGINT NOT NULL COMMENT '关联 kb_school.id',
  alias_name VARCHAR(192) NOT NULL COMMENT '简称、曾用名或其他经确认的别名',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_school_alias (alias_name, is_deleted, school_id),
  KEY idx_kb_school_alias_owner (school_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校别名';

CREATE TABLE kb_certificate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  certificate_name VARCHAR(192) NOT NULL COMMENT '证书标准名称',
  certificate_type TINYINT UNSIGNED NOT NULL COMMENT '1 职业资格，2 专业认证，3 其他证书，与画像资质类型对应',
  issuer_name VARCHAR(192) NOT NULL COMMENT '颁发机构标准名称',
  catalog_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '颁发机构范围内的稳定项目编码，无官方编码时可分配并持久保留内部编码',
  validity_months SMALLINT UNSIGNED NULL COMMENT '标准有效期月数，0 长期有效，NULL 未知或因发证批次而异',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用，2 停用',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_certificate_catalog (issuer_name, catalog_code, is_deleted),
  KEY idx_kb_certificate_name (certificate_name, is_deleted, issuer_name),
  CONSTRAINT ck_kb_certificate_type CHECK (certificate_type BETWEEN 1 AND 3)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='证书主数据';

CREATE TABLE kb_certificate_alias (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  certificate_id BIGINT NOT NULL COMMENT '关联 kb_certificate.id',
  alias_name VARCHAR(192) NOT NULL COMMENT '简称、旧称或其他经确认的别名',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_certificate_alias (alias_name, is_deleted, certificate_id),
  KEY idx_kb_certificate_alias_owner (certificate_id, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='证书别名';
