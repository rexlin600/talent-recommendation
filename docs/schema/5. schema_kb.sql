-- 知识库表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 知识库保存标准概念和实体。职位、企业和证书以 industry_json 关联行业词典。
-- 应用校验概念层级、行业编码存在与别名归属。逻辑删除时将 is_deleted 更新为该行 ID。
-- 连接时选择目标业务库。

-- 同一词典内编码永久唯一，停用或删除后仍可供历史业务引用。
CREATE TABLE kb_skill (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  description VARCHAR(512) NULL COMMENT '概念释义',
  review_note VARCHAR(256) NULL COMMENT '审核结论或待人工原因',
  aliases JSON NULL COMMENT '别名',
  skill_kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '技能子类：SKILL 专业技能、TOOL 工具、METHOD 方法、EXPERIENCE 经历能力、CONDITION 条件术语',
  implies_json JSON NULL COMMENT '蕴含概念编码',
  related_json JSON NULL COMMENT '相关概念编码',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  popularity TINYINT UNSIGNED NULL COMMENT '常见度',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用、3 待审核',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖',
  catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  KEY idx_kb_skill_revision (catalog_revision),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_skill_code (concept_code),
  UNIQUE KEY uk_kb_skill_name (concept_name, is_deleted),
  KEY idx_kb_skill_parent (parent_code, is_deleted),
  KEY idx_kb_skill_state (state, origin, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='技能知识库';

CREATE TABLE kb_language (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名',
  language_kind VARCHAR(32) NULL COMMENT '语种或方言类别',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖',
  catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  KEY idx_kb_language_revision (catalog_revision),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_language_code (concept_code),
  KEY idx_kb_language_name (concept_name, is_deleted),
  KEY idx_kb_language_parent (parent_code, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='语言知识库';

CREATE TABLE kb_position (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '标准职位编码',
  source TINYINT UNSIGNED NULL COMMENT '招聘渠道编号
    10 BOSS 直聘、11 58 同城、12 智联招聘、13 鱼泡直聘、
    14 拉勾网、15 猎聘、16 前程无忧、17 赶集网、
    18 Job Radar、19 JobResearchHub、20 中华英才网、21 中智招聘网、
    22 DAIJOB、23 店长直聘、24 597 直聘、25 中国公共招聘网、
    26 国聘、27 高校人才网、28 汇博招聘、29 Indeed、
    30 卓博人才网、31 兼职猫、32 就业在线、33 LinkedIn、
    34 脉脉、35 MYNAVI、36 南方人才网、37 牛客、
    38 国家大学生就业服务平台、39 齐鲁人才网、40 SEEK、41 实习僧、
    42 应届生求职网、43 一览英才网、44 智通直聘、NULL 非招聘渠道或未知',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名',
  industry_json JSON NOT NULL COMMENT '适用行业编码',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级职位编码',
  standard_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '归一职位编码',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '职位层级 1 职位族、2 具体职位',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  function_json JSON NULL COMMENT '岗位适用职能编码',
  relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖',
  catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  KEY idx_kb_position_revision (catalog_revision),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_position_code (concept_code),
  KEY idx_kb_position_name (concept_name, is_deleted),
  KEY idx_kb_position_parent (parent_code, is_deleted),
  KEY idx_kb_position_standard (standard_code, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位知识库';

CREATE TABLE kb_industry (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '标准行业编码',
  source TINYINT UNSIGNED NULL COMMENT '唯一可归属的招聘渠道编号
    10 BOSS 直聘、11 58 同城、12 智联招聘、13 鱼泡直聘、
    14 拉勾网、15 猎聘、16 前程无忧、17 赶集网、
    18 Job Radar、19 JobResearchHub、20 中华英才网、21 中智招聘网、
    22 DAIJOB、23 店长直聘、24 597 直聘、25 中国公共招聘网、
    26 国聘、27 高校人才网、28 汇博招聘、29 Indeed、
    30 卓博人才网、31 兼职猫、32 就业在线、33 LinkedIn、
    34 脉脉、35 MYNAVI、36 南方人才网、37 牛客、
    38 国家大学生就业服务平台、39 齐鲁人才网、40 SEEK、41 实习僧、
    42 应届生求职网、43 一览英才网、44 智通直聘、NULL 多渠道或未知',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '行业层级 1 行业门类、2 门类下的行业',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  review_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '审核状态 0 待审、1 通过、2 驳回',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖',
  catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  KEY idx_kb_industry_revision (catalog_revision),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_industry_code (concept_code),
  KEY idx_kb_industry_name (concept_name, is_deleted),
  KEY idx_kb_industry_parent (parent_code, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='行业知识库';

CREATE TABLE kb_function (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '职能编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码',
  standard_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '归一职能编码',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖',
  catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  KEY idx_kb_function_revision (catalog_revision),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_function_code (concept_code),
  KEY idx_kb_function_name (concept_name, is_deleted),
  KEY idx_kb_function_parent (parent_code, is_deleted),
  KEY idx_kb_function_standard (standard_code, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职能知识库';

-- 应用校验实体及别名归属。同名实体和别名可以并存 归一时结合企业编码或颁发机构消歧。
CREATE TABLE kb_company (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  company_code CHAR(18) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '企业编码',
  company_name VARCHAR(192) NOT NULL COMMENT '公司标准名称',
  aliases JSON NULL COMMENT '别名',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  unified_code CHAR(18) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '统一社会信用代码',
  industry_json JSON NULL COMMENT '所属行业编码',
  main_business TEXT NULL COMMENT '主营业务',
  fortune_cn_year SMALLINT UNSIGNED NULL COMMENT '财富中国500强年度',
  fortune_cn_rank SMALLINT UNSIGNED NULL COMMENT '财富中国500强名次',
  fortune_global_year SMALLINT UNSIGNED NULL COMMENT '财富世界500强年度',
  fortune_global_rank SMALLINT UNSIGNED NULL COMMENT '财富世界500强名次',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖',
  catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  KEY idx_kb_company_revision (catalog_revision),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_company_code (company_code, is_deleted),
  KEY idx_kb_company_name (company_name, is_deleted, state, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='公司主数据';

CREATE TABLE kb_school (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  school_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '学校标识码',
  school_name VARCHAR(192) NOT NULL COMMENT '院校标准名称',
  aliases JSON NULL COMMENT '别名',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  country_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '国家或地区代码',
  province_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '省级行政区划代码',
  city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '城市行政区划代码',
  school_category VARCHAR(32) NULL COMMENT '院校类别',
  school_level VARCHAR(32) NULL COMMENT '院校办学层次',
  is_985 TINYINT UNSIGNED NULL COMMENT '是否 985 院校 0 否、1 是、NULL 未知或不适用',
  is_211 TINYINT UNSIGNED NULL COMMENT '是否 211 院校 0 否、1 是、NULL 未知或不适用',
  is_double TINYINT UNSIGNED NULL COMMENT '是否双一流建设高校 0 否、1 是、NULL 未知或不适用',
  qs_rank VARCHAR(16) NULL COMMENT 'QS 世界大学排名，等号前缀表示并列',
  qs_year SMALLINT UNSIGNED NULL COMMENT 'QS 世界大学排名年度',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖',
  catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  KEY idx_kb_school_revision (catalog_revision),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_school_code (school_code, is_deleted),
  KEY idx_kb_school_name (school_name, is_deleted, state, id),
  KEY idx_kb_school_filter (province_code, school_level, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校主数据';

CREATE TABLE kb_major (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  major_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '专业编码',
  major_name VARCHAR(192) NOT NULL COMMENT '专业标准名称',
  aliases JSON NULL COMMENT '别名',
  school_json JSON NULL COMMENT '开设院校编码',
  catalog_kind VARCHAR(32) NULL COMMENT '教育目录类别',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖',
  catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  KEY idx_kb_major_revision (catalog_revision),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_major_code (major_code),
  KEY idx_kb_major_name (major_name, is_deleted),
  KEY idx_kb_major_parent (parent_code, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校专业知识库';

CREATE TABLE kb_certificate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  certificate_name VARCHAR(192) NOT NULL COMMENT '证书标准名称',
  aliases JSON NULL COMMENT '别名',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  certificate_type TINYINT UNSIGNED NOT NULL COMMENT '证书类型 1 职业资格、2 专业认证、3 其他证书',
  issuer_name VARCHAR(192) NOT NULL COMMENT '颁发机构标准名称',
  validity_months SMALLINT UNSIGNED NULL COMMENT '标准有效期月数 0 长期有效、NULL 未知或因发证批次而异',
  usage_scope TINYINT UNSIGNED NULL COMMENT '适用范围 1 通用、2 特定行业、NULL 待核',
  industry_json JSON NULL COMMENT '适用行业编码',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖',
  catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  KEY idx_kb_certificate_revision (catalog_revision),
  PRIMARY KEY (id),
  KEY idx_kb_certificate_name (certificate_name, is_deleted, issuer_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='证书主数据';

-- 行政区划代码采用六位码 省级为 XX0000、地级为 XXYY00、县级为 XXYYZZ，上级编码为本级编码的前缀。
-- 直辖市辖区和省、自治区直辖县级单位的上级为省级代码 不设市辖区、省直辖县级行政区划等占位条目。
CREATE TABLE kb_region (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  region_code CHAR(6) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '行政区划代码',
  region_name VARCHAR(192) NOT NULL COMMENT '行政区划标准名称',
  aliases JSON NULL COMMENT '别名',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  parent_code CHAR(6) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '上级行政区划代码',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '区划层级 1 省级、2 地级、3 县级',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  standard_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '同库等价组的标准引用，保留原编码',
  related_json JSON NULL COMMENT '同类关联引用，仅用于召回',
  relation_rules JSON NULL COMMENT '特殊关系的方向、来源、使用限制及停用覆盖',
  catalog_revision INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本目录最近一次生效变更的修订号，初始词条为 0',
  KEY idx_kb_region_revision (catalog_revision),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_region_code (region_code),
  KEY idx_kb_region_name (region_name, is_deleted),
  KEY idx_kb_region_parent (parent_code, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='地区知识库';

-- 操作请求按业务对象类型及请求键去重 保存审核决定和应用结果。
CREATE TABLE audit_kb_mapping_review (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  subject_type VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '业务对象类型，resume 简历、talent 人才画像、job 岗位画像',
  request_key VARCHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '按业务对象类型去重的请求 UUID',
  request_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '审核请求参数的 SHA-256 摘要',
  catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '词库类型，school 院校、major 专业、company 企业、position 职位、industry 行业、function 职能、skill 技能、language 语言、certificate 证书资质、region 地区',
  action VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '单次映射、自动归一或目录维护动作',
  reason VARCHAR(1000) NOT NULL COMMENT '脱敏审核理由',
  result JSON NULL COMMENT '审核回执、所选出现项及别名发布选项',
  created_by VARCHAR(64) NOT NULL COMMENT '审核操作人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',

  decision_source VARCHAR(16) NOT NULL DEFAULT 'manual' COMMENT '决策来源 rule judge manual',
  target_reference VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '生效目标',
  decision_scope VARCHAR(16) NOT NULL DEFAULT 'local' COMMENT 'local 局部 catalog 全局',
  KEY idx_review_target (catalog,target_reference,id),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_mapping_request_key (subject_type, request_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='知识库词条映射审核决定及幂等回执';

-- 每个业务对象的字段路径最多一条活动记录 旧出现项可留作审核追溯。
-- source_hash 标识当前来源字段的内容和上下文 review_id 关联审核决定。
CREATE TABLE audit_kb_mapping_occurrence (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  subject_type VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '业务对象类型，resume 简历、talent 人才画像、job 岗位画像',
  subject_id BIGINT NOT NULL COMMENT '所属业务对象 ID',
  source_resume_id BIGINT NULL COMMENT '人才画像词条的证据简历 ID',
  job_portrait_token VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '该记录关联的岗位画像版本令牌',
  job_requirement_id BIGINT NULL COMMENT '关联的岗位画像条件 ID',
  job_requirement_term_id BIGINT NULL COMMENT '关联的岗位画像条件子项 ID',
  path VARCHAR(128) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '字段路径，semantic. 语义片段，mention. 画像技能原词',
  source_field VARCHAR(128) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '原值字段路径或来源经历表、行及证据字段',
  parse_task_id BIGINT NULL COMMENT '来源解析任务 ID',
  catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '词库类型，school 院校、major 专业、company 企业、position 职位、industry 行业、function 职能、skill 技能、language 语言、certificate 证书资质、region 地区',
  original VARCHAR(192) NOT NULL COMMENT '脱敏原词',
  term_key VARCHAR(512) COLLATE utf8mb4_bin NOT NULL COMMENT '原词规范化键，用于分组和检索',
  qualifiers JSON NOT NULL COMMENT '词条适用限定，如学历层次、技能类型或发证机构',
  context VARCHAR(256) NOT NULL COMMENT '来源字段的脱敏上下文',
  status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '处理状态，pending 待自动处理、manual 待人工、deferred 暂缓、ignored 忽略、mapped 已映射',
  reference VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '命中的词条编码或 ID',
  candidate_name VARCHAR(128) NULL COMMENT '候选人显示名称，经脱敏处理',
  review_id BIGINT NULL COMMENT '关联的人工审核决定 ID',
  source_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL
    COMMENT '来源字段、词库、原词、限定和上下文的 SHA-256 摘要，旧数据可为空',
  is_active TINYINT(1) NOT NULL DEFAULT 1 COMMENT '记录有效标记，1 当前活动、0 历史记录',
  active_key TINYINT GENERATED ALWAYS AS (IF(is_active, 1, NULL)) VIRTUAL
    COMMENT '活动行取 1，历史行取 NULL，保证同一对象的同一路径最多一条活动记录',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  review_note VARCHAR(256) NULL COMMENT '处理结论或待人工原因',
  auto_revision BIGINT NULL COMMENT '自动处理版本，人工处理后清空',
  mapping_method VARCHAR(24) NULL COMMENT '归一方式 name alias rule judge manual 或历史未知',
  issue_type VARCHAR(32) NULL COMMENT '待决策原因分类',
  sense_key CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '适用范围与词义摘要',
  suggestion_json JSON NULL COMMENT '待核实的同库目标与动作，不是生效映射',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最近更新',
  KEY idx_mapping_reference (catalog,reference,is_active,subject_type,subject_id),
  KEY idx_mapping_issue (is_active,status,issue_type,catalog,sense_key),
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_mapping_active_path (subject_type, subject_id, path, active_key),
  KEY idx_mapping_terms (is_active, status, catalog, term_key(128)),
  KEY idx_kb_mapping_queue (subject_type, is_active, status, catalog, term_key, id),
  KEY idx_kb_mapping_review (review_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='知识库词条映射出现项及其来源和处理状态';
