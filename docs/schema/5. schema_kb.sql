-- 知识库表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 知识库保存标准概念和实体。职位、技能和证书以 industry_json 关联行业词典。
-- 应用校验概念层级、行业编码存在与别名归属。逻辑删除时将 is_deleted 更新为该行 ID。
-- 连接时选择目标业务库。

-- 同一词典内编码永久唯一，停用或删除后仍可供历史业务引用。
CREATE TABLE kb_skill (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  description VARCHAR(512) NULL COMMENT '概念释义',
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
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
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
  qs_rank VARCHAR(16) NULL COMMENT 'QS 世界大学排名',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_school_code (school_code, is_deleted),
  KEY idx_kb_school_name (school_name, is_deleted, state, id),
  KEY idx_kb_school_filter (province_code, school_level, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校主数据';

CREATE TABLE kb_entity_listing (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  catalog VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '榜单实体类型：school 院校、company 企业',
  entity_id BIGINT NOT NULL COMMENT '对应院校或企业的精确实体 ID',
  listing_key VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '具名榜单代码',
  listing_name VARCHAR(128) NOT NULL COMMENT '发布机构使用的榜单名',
  edition_year SMALLINT UNSIGNED NOT NULL COMMENT '榜单届次',
  rank_no INT UNSIGNED NOT NULL COMMENT '该届次确切名次',
  is_tied TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '是否并列名次：0 否、1 是',
  source_url VARCHAR(512) NOT NULL COMMENT '发布机构可核验的来源',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 有效',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_entity_listing (catalog, entity_id, listing_key, edition_year, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校和企业具名榜单归属及原始来源';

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
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_region_code (region_code),
  KEY idx_kb_region_name (region_name, is_deleted),
  KEY idx_kb_region_parent (parent_code, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='地区知识库';

-- 民族代码采用 GB/T 3304-1991《中国各民族名称的罗马字母拼写法和代码》的两位字母代码，标准外的民族由人工分配未占用的字母代码。
CREATE TABLE kb_ethnicity (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  ethnicity_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '民族代码',
  ethnicity_name VARCHAR(192) NOT NULL COMMENT '民族标准名称',
  aliases JSON NULL COMMENT '别名',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_ethnicity_code (ethnicity_code),
  UNIQUE KEY uk_kb_ethnicity_name (ethnicity_name, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='民族知识库';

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
    COMMENT '词库类型，school 院校、major 专业、company 企业、position 职位、industry 行业、function 职能、skill 技能、language 语言、certificate 证书资质、ethnicity 民族、region 地区',
  action VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '审核动作，bind 绑定已有词条、create 新增并绑定、ignore 忽略、defer 暂缓',
  reason VARCHAR(1000) NOT NULL COMMENT '脱敏审核理由',
  result JSON NULL COMMENT '审核回执、所选出现项及别名发布选项',
  created_by VARCHAR(64) NOT NULL COMMENT '审核操作人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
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
  path VARCHAR(128) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '字段映射路径，semantic. 前缀用于兼容历史候选记录',
  source_field VARCHAR(128) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '原值字段路径或来源经历表、行及证据字段',
  parse_task_id BIGINT NULL COMMENT '来源解析任务 ID',
  catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '词库类型，school 院校、major 专业、company 企业、position 职位、industry 行业、function 职能、skill 技能、language 语言、certificate 证书资质、ethnicity 民族、region 地区',
  original VARCHAR(192) NOT NULL COMMENT '脱敏原词',
  term_key VARCHAR(512) COLLATE utf8mb4_bin NOT NULL COMMENT '原词规范化键，用于分组和检索',
  qualifiers JSON NOT NULL COMMENT '词条适用限定，如学历层次、技能类型或发证机构',
  context VARCHAR(256) NOT NULL COMMENT '来源字段的脱敏上下文',
  status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
    COMMENT '处理状态，pending 待审、deferred 暂缓、ignored 忽略、mapped 已映射',
  reference VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '命中的词条编码或 ID',
  candidate_name VARCHAR(128) NULL COMMENT '候选人显示名称，经脱敏处理',
  review_id BIGINT NULL COMMENT '关联的人工审核决定 ID',
  source_hash VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL
    COMMENT '来源字段、词库、原词、限定和上下文的 SHA-256 摘要，旧数据可为空',
  is_active TINYINT(1) NOT NULL DEFAULT 1 COMMENT '记录有效标记，1 当前活动、0 历史记录',
  active_key TINYINT GENERATED ALWAYS AS (IF(is_active, 1, NULL)) VIRTUAL
    COMMENT '活动行取 1，历史行取 NULL，保证同一对象的同一路径最多一条活动记录',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_mapping_active_path (subject_type, subject_id, path, active_key),
  KEY idx_kb_mapping_queue (subject_type, is_active, status, catalog, term_key, id),
  KEY idx_kb_mapping_review (review_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='知识库词条映射出现项及其来源和处理状态';

CREATE TABLE kb_facet (
	version INTEGER UNSIGNED NOT NULL COMMENT '该记录所属的不可变发布版本',
	facet_code VARCHAR(48) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '对应的画像字段编码',
	facet_name VARCHAR(64) NOT NULL COMMENT '画像字段的业务名称',
	dimension VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '画像维度：education 教育经历、intent 求职意向、industry_company 行业与企业、position_function 岗位与职能、experience 经历与项目、credential_language 证书与语言、skill_method 技能与方法',
	pair_kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '字段配对：REQ_CAP 岗位要求对比人才事实、OFFER_INTENT 岗位供给对比求职意向',
	value_kind VARCHAR(20) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '值类型：CONCEPT 概念、CREDENTIAL 证照、DATE_OR_NOTICE 日期或通知期、ENUM 枚举、ORDERED_ENUM 有序枚举、PRACTICE 实践经历、RANGE 区间、SCHEDULE 工作安排、SET 集合',
	comparator VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '比较规则：CONCEPT_COVERS 概念覆盖、DATE_NOT_AFTER 不晚于目标日期、EQ 等值、GEO_COVERS 地域覆盖、HELD_VALID 持有有效证照、INTERSECTS 集合相交、LANGUAGE 语言及等级、MEASUREMENT 成果量化、ORDER_GTE 有序值不低于、PRACTICE 实践事实核验、RANGE_CONTAINS 区间约束、SALARY_OVERLAP 薪资区间重叠、SCHEDULE 排班及出差相符',
	catalogs JSON NOT NULL COMMENT '该字段允许引用的知识词库类型列表',
	allowed_uses JSON NOT NULL COMMENT '允许用途数组：qualification 资格核验、ranking 排序、recall 召回、opportunity 意向对照；review 人工核验、display 展示可作为附加用途',
	qualifier VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin COMMENT '词条限定：SKILL 专业技能、TOOL 工具、METHOD 方法、EXPERIENCE 经历能力、NULL 无限定',
	unit VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin COMMENT '该比较字段的标准计量单位',
	PRIMARY KEY (version, facet_code)
)ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT='版本化的推荐字段字典及其比较规则和用途';

CREATE TABLE kb_release (
	version INTEGER UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '该记录所属的不可变发布版本',
	change_summary JSON NOT NULL COMMENT '本次知识库发布的变更摘要与统计信息',
	created_by VARCHAR(64) NOT NULL COMMENT '创建人标识',
	created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
	PRIMARY KEY (version)
)ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT='知识库发布版本和版本变更摘要';

CREATE TABLE kb_concept_edge (
	from_catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '关系来源词条所属的词库类型',
	from_ref VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '关系来源词条的标准引用',
	relation VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '关系类型：BROADER 来源为目标的下位词、EQUIVALENT 等价、IMPLIES 来源蕴含目标、RELATED 相关、INDUSTRY_OF 所属行业',
	to_catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '关系目标词条所属的词库类型',
	to_ref VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '关系目标词条的标准引用',
	origin VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '关系来源：catalog 为词库字段派生；其他值原样保留，用于外部或人工配置，非封闭枚举',
	allow_gate BOOL NOT NULL DEFAULT 0 COMMENT '是否允许该关系作为硬性资格核验依据：0 否、1 是',
	enabled BOOL NOT NULL DEFAULT 1 COMMENT '当前记录启用标记：0 停用、1 启用',
	PRIMARY KEY (from_catalog, from_ref, relation, to_catalog, to_ref)
)ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT='知识词条间的定向关系及其筛选使用权限';

CREATE TABLE kb_concept_expansion (
	lexicon_version INTEGER UNSIGNED NOT NULL COMMENT '生成或匹配时使用的知识词库版本',
	req_catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '岗位要求词条所属的词库类型',
	req_ref VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '岗位要求词条的标准引用',
	cand_catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '可用于人才比对的扩展词条所属词库类型',
	cand_ref VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '可用于人才比对的扩展词条标准引用',
	grade VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '概念匹配等级：EXACT 等价、NARROWER 候选词为岗位要求下位词、IMPLIES 候选词蕴含要求、BROADER 候选词为岗位要求上位词、RELATED 相关但不等价',
	allow_gate BOOL NOT NULL COMMENT '是否允许该扩展作为硬性资格核验依据：0 否、1 是',
	PRIMARY KEY (lexicon_version, req_catalog, req_ref, cand_catalog, cand_ref)
)ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT='按词库版本发布的岗位要求词条到人才词条的扩展关系';
