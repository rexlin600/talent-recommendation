-- 知识库建表脚本 适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 知识库保存标准概念、语义关系和实体。业务行通过 source_ids 关联来源字典。
-- 应用校验概念层级、关系方向与别名归属。逻辑删除时将 is_deleted 更新为该行 ID。
SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 六类词典分别存储。同一词典内编码永久唯一 parent_code 引用本表 concept_code。停用或删除后的编码供历史业务引用。
CREATE TABLE kb_skill (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases_json JSON NULL COMMENT '别名对象数组 含 alias_name 和可选 source_ids',
  definition TEXT NULL COMMENT '经核对的概念定义和适用范围',
  skill_kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '技能子类 SKILL、TOOL、METHOD 或 EXPERIENCE',
  evidence_rules_json JSON NULL COMMENT '实践标签的适用范围、证据判定和自动应用规则',
  job_families_json JSON NULL COMMENT '适用职能序列名称数组 为空表示通用',
  origin VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT 'MANUAL' COMMENT '词条来源 STANDARD 公开标准, LLM_GEN 模型生成, MINED 数据抽取, MANUAL 人工',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  source_ids JSON NULL COMMENT '去重的来源 ID 数组 引用 kb_source.id',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_skill_code (concept_code),
  KEY idx_kb_skill_name (concept_name, is_deleted),
  KEY idx_kb_skill_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_skill_kind CHECK (skill_kind IN ('SKILL', 'TOOL', 'METHOD', 'EXPERIENCE')),
  CONSTRAINT ck_kb_skill_evidence_rules CHECK (evidence_rules_json IS NULL OR JSON_TYPE(evidence_rules_json) = 'OBJECT'),
  CONSTRAINT ck_kb_skill_job_families CHECK (job_families_json IS NULL OR JSON_TYPE(job_families_json) = 'ARRAY'),
  CONSTRAINT ck_kb_skill_aliases CHECK (aliases_json IS NULL OR JSON_TYPE(aliases_json) = 'ARRAY'),
  CONSTRAINT ck_kb_skill_source_ids CHECK (source_ids IS NULL OR JSON_TYPE(source_ids) = 'ARRAY')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='技能知识库';

CREATE TABLE kb_language (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases_json JSON NULL COMMENT '别名对象数组 含 alias_name 和可选 source_ids',
  definition TEXT NULL COMMENT '经核对的概念定义和适用范围',
  language_kind VARCHAR(32) NULL COMMENT '语种或方言类别 如语种、方言区、地方方言',
  region VARCHAR(64) NULL COMMENT '有依据的语言或方言适用地区',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  source_ids JSON NULL COMMENT '去重的来源 ID 数组 引用 kb_source.id',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_language_code (concept_code),
  KEY idx_kb_language_name (concept_name, is_deleted),
  KEY idx_kb_language_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_language_aliases CHECK (aliases_json IS NULL OR JSON_TYPE(aliases_json) = 'ARRAY'),
  CONSTRAINT ck_kb_language_source_ids CHECK (source_ids IS NULL OR JSON_TYPE(source_ids) = 'ARRAY')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='语言知识库';

CREATE TABLE kb_position (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases_json JSON NULL COMMENT '别名对象数组 含 alias_name 和可选 source_ids',
  definition TEXT NULL COMMENT '经核对的概念定义和适用范围',
  is_platform_taxonomy TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '平台目录标识 0 标准或本地词条 1 平台原分类节点',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  source_ids JSON NULL COMMENT '去重的来源 ID 数组 引用 kb_source.id',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_position_code (concept_code),
  KEY idx_kb_position_name (concept_name, is_deleted),
  KEY idx_kb_position_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_position_platform_taxonomy CHECK (is_platform_taxonomy IN (0, 1)),
  CONSTRAINT ck_kb_position_aliases CHECK (aliases_json IS NULL OR JSON_TYPE(aliases_json) = 'ARRAY'),
  CONSTRAINT ck_kb_position_source_ids CHECK (source_ids IS NULL OR JSON_TYPE(source_ids) = 'ARRAY')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位知识库';

CREATE TABLE kb_industry (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases_json JSON NULL COMMENT '别名对象数组 含 alias_name 和可选 source_ids',
  definition TEXT NULL COMMENT '经核对的概念定义和适用范围',
  is_platform_taxonomy TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '平台目录标识 0 标准或本地词条 1 平台原分类、筛选项或行业标签',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  source_ids JSON NULL COMMENT '去重的来源 ID 数组 引用 kb_source.id',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_industry_code (concept_code),
  KEY idx_kb_industry_name (concept_name, is_deleted),
  KEY idx_kb_industry_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_industry_platform_taxonomy CHECK (is_platform_taxonomy IN (0, 1)),
  CONSTRAINT ck_kb_industry_aliases CHECK (aliases_json IS NULL OR JSON_TYPE(aliases_json) = 'ARRAY'),
  CONSTRAINT ck_kb_industry_source_ids CHECK (source_ids IS NULL OR JSON_TYPE(source_ids) = 'ARRAY')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='行业知识库';

CREATE TABLE kb_function (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases_json JSON NULL COMMENT '别名对象数组 含 alias_name 和可选 source_ids',
  definition TEXT NULL COMMENT '经核对的概念定义和适用范围',
  is_platform_taxonomy TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '平台目录标识 0 标准或本地词条 1 平台原分类节点',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  source_ids JSON NULL COMMENT '去重的来源 ID 数组 引用 kb_source.id',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_function_code (concept_code),
  KEY idx_kb_function_name (concept_name, is_deleted),
  KEY idx_kb_function_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_function_platform_taxonomy CHECK (is_platform_taxonomy IN (0, 1)),
  CONSTRAINT ck_kb_function_aliases CHECK (aliases_json IS NULL OR JSON_TYPE(aliases_json) = 'ARRAY'),
  CONSTRAINT ck_kb_function_source_ids CHECK (source_ids IS NULL OR JSON_TYPE(source_ids) = 'ARRAY')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职能知识库';

-- 应用校验实体及别名归属。同名实体和别名可以并存 归一时结合登记标识、地区或颁发机构消歧。
CREATE TABLE kb_company (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  company_key VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '登记标识缺失时可维护的稳定主体键 名称变化沿用主体键',
  company_name VARCHAR(192) NOT NULL COMMENT '公司标准名称 有登记信息时使用登记名称',
  aliases_json JSON NULL COMMENT '别名对象数组 含 alias_name 和可选 source_ids',
  unified_social_credit_code CHAR(18) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '中国统一社会信用代码 采用大写形式',
  country_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '登记国家或地区的两位代码',
  registered_city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '登记城市行政区划代码',
  registration_status VARCHAR(64) NULL COMMENT '登记机关公布的状态 如存续、注销、吊销',
  established_on DATE NULL COMMENT '登记成立日期',
  business_scope TEXT NULL COMMENT '工商登记经营范围原文或可定位摘要',
  main_business TEXT NULL COMMENT '正式披露的主营业务描述',
  industry_concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '经核对的主行业 引用 kb_industry.concept_code',
  business_industry_codes JSON NULL COMMENT '经核对的 kb_industry.concept_code 数组 用于候选召回',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '主数据状态 1 启用 2 停用',
  source_ids JSON NULL COMMENT '去重的来源 ID 数组 引用 kb_source.id',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_company_key (company_key, is_deleted),
  UNIQUE KEY uk_kb_company_credit_code (unified_social_credit_code, is_deleted),
  KEY idx_kb_company_name (company_name, is_deleted, state, id),
  KEY idx_kb_company_industry (industry_concept_code, is_deleted, state, id),
  CONSTRAINT ck_kb_company_business_industries CHECK (business_industry_codes IS NULL OR JSON_TYPE(business_industry_codes) = 'ARRAY'),
  CONSTRAINT ck_kb_company_aliases CHECK (aliases_json IS NULL OR JSON_TYPE(aliases_json) = 'ARRAY'),
  CONSTRAINT ck_kb_company_source_ids CHECK (source_ids IS NULL OR JSON_TYPE(source_ids) = 'ARRAY')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='公司主数据';

CREATE TABLE kb_school (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  school_name VARCHAR(192) NOT NULL COMMENT '院校标准名称',
  aliases_json JSON NULL COMMENT '别名对象数组 含 alias_name 和可选 source_ids',
  country_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在国家或地区的两位代码',
  province_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在省级行政区代码 由名单省份分组规范化',
  city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在城市行政区划代码',
  official_code VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '教育主管部门公布的院校标识码 中国内地取教育部名单的学校标识码',
  school_category VARCHAR(32) NULL COMMENT '院校类别 如普通高校、成人高校',
  school_level VARCHAR(32) NULL COMMENT '院校办学层次 如本科、专科 来源未披露时为空',
  supervising_authority VARCHAR(192) NULL COMMENT '主管部门名称',
  ownership_type VARCHAR(64) NULL COMMENT '有明确依据的办学性质 如公办、民办、中外合作办学',
  is_985 TINYINT UNSIGNED NULL COMMENT '是否 985 院校 0 否 1 是 NULL 未知或不适用',
  is_211 TINYINT UNSIGNED NULL COMMENT '是否 211 院校 0 否 1 是 NULL 未知或不适用',
  is_double_first_class TINYINT UNSIGNED NULL COMMENT '是否双一流建设高校 0 否 1 是 NULL 未知或不适用',
  qs_world_rank_edition SMALLINT UNSIGNED NULL COMMENT 'QS 世界大学排名版次年份 如 2027 NULL 未核实',
  qs_world_rank VARCHAR(16) NULL COMMENT '该版 QS 世界大学排名原始显示名次 保留并列标记和区间',
  major_filings JSON NULL COMMENT '专业设置事件数组 含 kb_major.concept_code、备案年度、记录类型及 source_ids',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  source_ids JSON NULL COMMENT '去重的来源 ID 数组 引用 kb_source.id',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_school_official_code (country_code, official_code, is_deleted),
  KEY idx_kb_school_name (school_name, is_deleted, state, id),
  KEY idx_kb_school_filter (province_code, school_level, ownership_type, is_deleted),
  CONSTRAINT ck_kb_school_code_country CHECK (official_code IS NULL OR country_code IS NOT NULL),
  CONSTRAINT ck_kb_school_major_filings CHECK (major_filings IS NULL OR JSON_TYPE(major_filings) = 'ARRAY'),
  CONSTRAINT ck_kb_school_qs_rank CHECK ((qs_world_rank_edition IS NULL AND qs_world_rank IS NULL)
    OR (qs_world_rank_edition IS NOT NULL AND qs_world_rank IS NOT NULL)),
  CONSTRAINT ck_kb_school_aliases CHECK (aliases_json IS NULL OR JSON_TYPE(aliases_json) = 'ARRAY'),
  CONSTRAINT ck_kb_school_source_ids CHECK (source_ids IS NULL OR JSON_TYPE(source_ids) = 'ARRAY')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校主数据';

CREATE TABLE kb_major (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases_json JSON NULL COMMENT '别名对象数组 含 alias_name 和可选 source_ids',
  definition TEXT NULL COMMENT '经核对的概念定义和适用范围',
  catalog_kind VARCHAR(32) NULL COMMENT '所属教育目录 如本科、研究生学术学位',
  node_kind VARCHAR(32) NULL COMMENT '目录节点类型 如专业、专业类或一级学科',
  catalog_note VARCHAR(128) NULL COMMENT '目录标注的授予学位或专业口径说明',
  former_codes JSON NULL COMMENT '经核对的曾用专业编码数组',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  source_ids JSON NULL COMMENT '去重的来源 ID 数组 引用 kb_source.id',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_major_code (concept_code),
  KEY idx_kb_major_name (concept_name, is_deleted),
  KEY idx_kb_major_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_major_former_codes CHECK (former_codes IS NULL OR JSON_TYPE(former_codes) = 'ARRAY'),
  CONSTRAINT ck_kb_major_aliases CHECK (aliases_json IS NULL OR JSON_TYPE(aliases_json) = 'ARRAY'),
  CONSTRAINT ck_kb_major_source_ids CHECK (source_ids IS NULL OR JSON_TYPE(source_ids) = 'ARRAY')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校专业知识库';

CREATE TABLE kb_certificate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  certificate_name VARCHAR(192) NOT NULL COMMENT '证书标准名称',
  aliases_json JSON NULL COMMENT '别名对象数组 含 alias_name 和可选 source_ids',
  certificate_type TINYINT UNSIGNED NOT NULL COMMENT '1 职业资格 2 专业认证 3 其他证书 与画像资质类型对应',
  issuer_name VARCHAR(192) NOT NULL COMMENT '颁发机构标准名称',
  catalog_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '颁发机构范围内的稳定项目编码 无官方编码时可分配并持久保留内部编码',
  validity_months SMALLINT UNSIGNED NULL COMMENT '标准有效期月数 0 长期有效 NULL 未知或因发证批次而异',
  usage_scope TINYINT UNSIGNED NULL COMMENT '推荐适用范围 1 通用 2 特定行业 NULL 待核',
  related_industry_codes JSON NULL COMMENT '适用行业的 kb_industry.concept_code 数组',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  source_ids JSON NULL COMMENT '去重的来源 ID 数组 引用 kb_source.id',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_certificate_catalog (issuer_name, catalog_code, is_deleted),
  KEY idx_kb_certificate_name (certificate_name, is_deleted, issuer_name),
  CONSTRAINT ck_kb_certificate_type CHECK (certificate_type BETWEEN 1 AND 3),
  CONSTRAINT ck_kb_certificate_scope CHECK (usage_scope IS NULL OR usage_scope IN (1, 2)),
  CONSTRAINT ck_kb_certificate_scope_industries CHECK (
    ((usage_scope IS NULL OR usage_scope = 1) AND related_industry_codes IS NULL)
    OR (usage_scope = 2 AND related_industry_codes IS NOT NULL
        AND JSON_TYPE(related_industry_codes) = 'ARRAY' AND JSON_LENGTH(related_industry_codes) > 0)
  ),
  CONSTRAINT ck_kb_certificate_aliases CHECK (aliases_json IS NULL OR JSON_TYPE(aliases_json) = 'ARRAY'),
  CONSTRAINT ck_kb_certificate_source_ids CHECK (source_ids IS NULL OR JSON_TYPE(source_ids) = 'ARRAY')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='证书主数据';

-- 每行表示一条有向关系。端点类型决定查询的知识表 应用按 relation_type 校验端点存在、方向和类型组合。
CREATE TABLE kb_concept_relation (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  source_concept_type TINYINT UNSIGNED NOT NULL COMMENT '起点类型 1 技能 4 语言 5 职位 6 行业 7 职能 9 院校专业',
  source_concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '起点类型对应知识表的 concept_code',
  target_concept_type TINYINT UNSIGNED NOT NULL COMMENT '终点类型 沿用起点类型的编码规则',
  target_concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '终点类型对应知识表的 concept_code',
  relation_type VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '受控关系 如职位或职能关联行业 同源目录映射 方言调查点 所需技能与相关技能',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  source_ids JSON NULL COMMENT '去重的来源 ID 数组 引用 kb_source.id',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_concept_relation (
    source_concept_type, source_concept_code, relation_type, target_concept_type, target_concept_code, is_deleted
  ),
  KEY idx_kb_concept_relation_source (source_concept_type, source_concept_code, is_deleted, state, relation_type),
  KEY idx_kb_concept_relation_target (target_concept_type, target_concept_code, is_deleted, state, relation_type),
  CONSTRAINT ck_kb_concept_relation_types CHECK (
    source_concept_type IN (1, 4, 5, 6, 7, 9) AND target_concept_type IN (1, 4, 5, 6, 7, 9)
  ),
  CONSTRAINT ck_kb_concept_relation_distinct CHECK (
    source_concept_type <> target_concept_type OR source_concept_code <> target_concept_code
  ),
  CONSTRAINT ck_kb_concept_relation_source_ids CHECK (source_ids IS NULL OR JSON_TYPE(source_ids) = 'ARRAY')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='标准概念关系';

CREATE TABLE kb_source (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL DEFAULT 'GLOBAL' COMMENT '共享范围或已授权的组织范围',
  source_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '稳定来源编码 如 GB4754 或 BOSS_JOB_CATEGORY',
  source_name VARCHAR(192) NOT NULL COMMENT '数据集名称 如国民经济行业分类或 BOSS 直聘职位分类',
  publisher_name VARCHAR(192) NOT NULL COMMENT '发布方或维护方',
  source_type TINYINT UNSIGNED NOT NULL COMMENT '1 国标 2 招聘平台 3 其他政府目录 4 主体公开披露 5 授权业务资料 6 项目自建 7 其他公开资料',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_source_code (scope_key, source_code),
  CONSTRAINT ck_kb_source_type CHECK (source_type BETWEEN 1 AND 7)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='知识数据来源';
