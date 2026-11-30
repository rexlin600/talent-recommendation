-- 知识库建表脚本 适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 知识库保存标准概念和实体。职位、技能和证书以 industry_json 关联行业词典。
-- 应用校验概念层级、行业编码存在与别名归属。逻辑删除时将 is_deleted 更新为该行 ID。
use talent_recommendation;

SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 同一词典内编码永久唯一，停用或删除后仍可供历史业务引用。
CREATE TABLE kb_skill (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '标准概念编码 一经分配永不改变',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称 名词短语 不带熟练 优先 经验等修饰词',
  description VARCHAR(512) NULL COMMENT '一句话释义及与相近概念的区分 供链接判定和人工审核使用',
  aliases JSON NULL COMMENT '别名字符串数组 如 ["excel","Excel表格"] 含简称 英文 写法变体 行业黑话 常见错写 不含标准名称本身 仅 state=1 的概念参与匹配'
  skill_kind VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '技能子类 SKILL、TOOL、METHOD、EXPERIENCE 或 CONDITION',
  implies_json JSON NULL COMMENT '跨分支蕴含 拥有本概念即视为满足这些概念 skill 编码数组 同分支的上下位用 parent_code 不要重复写',
  related_json JSON NULL COMMENT '相关概念 软匹配 也用于隐含推断 skill 编码数组 单向填写 加载时自动对称',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  popularity TINYINT UNSIGNED NULL COMMENT '常见度 0-100 综合多次生成频次与真实文档命中 用于审核排序',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空 父子必须同 skill_kind 最多 3 层',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用 3 待审核 匹配只读取 1',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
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
  aliases JSON NULL COMMENT '别名字符串数组',
  language_kind VARCHAR(32) NULL COMMENT '语种或方言类别 如语种、方言区、地方方言',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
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
  CONSTRAINT ck_kb_language_concept_code
    CHECK (REGEXP_LIKE(CONCAT(concept_code, '-'), '^(lang-[a-z]{2,3}|([a-z0-9]+-){0,2}[0-9]+)-$', 'c'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='语言知识库';

CREATE TABLE kb_position (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '标准职位编码 ZW 加六位数字',
  source TINYINT UNSIGNED NULL COMMENT '招聘渠道编号 10 至 99 NULL 表示非招聘渠道或未知
    10-BOSS 直聘 | 11-58 同城 | 12-智联招聘 | 13-鱼泡直聘
    14-拉勾网 | 15-猎聘 | 16-前程无忧 | 17-赶集网
    18-Job Radar | 19-JobResearchHub | 20-中华英才网 | 21-中智招聘网
    22-DAIJOB | 23-店长直聘 | 24-597 直聘 | 25-中国公共招聘网
    26-国聘 | 27-高校人才网 | 28-汇博招聘 | 29-Indeed
    30-卓博人才网 | 31-兼职猫 | 32-就业在线 | 33-LinkedIn
    34-脉脉 | 35-MYNAVI | 36-南方人才网 | 37-牛客
    38-国家大学生就业服务平台 | 39-齐鲁人才网 | 40-SEEK | 41-实习僧
    42-应届生求职网 | 43-一览英才网 | 44-智通直聘',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  industry_json JSON NOT NULL COMMENT '适用行业的 kb_industry.concept_code 非空数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级职位编码 引用本表 concept_code 顶级为空',
  standard_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '归一到的标准职位编码 引用本表 concept_code 为空表示标准词条或尚未归一',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 职位族 2 具体职位',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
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
  KEY idx_kb_position_standard (standard_code, is_deleted),
  CONSTRAINT ck_kb_position_code_format CHECK (REGEXP_LIKE(concept_code, '^ZW[0-9]{6}$', 'c')),
  CONSTRAINT ck_kb_position_level CHECK (
    (level_no = 1 AND parent_code IS NULL) OR
    (level_no = 2 AND parent_code IS NOT NULL AND parent_code <> concept_code)
  ),
  CONSTRAINT ck_kb_position_industries CHECK (JSON_TYPE(industry_json) = 'ARRAY' AND JSON_LENGTH(industry_json) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位知识库';

CREATE TABLE kb_industry (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '标准行业编码 HY 加六位数字',
  source TINYINT UNSIGNED NULL COMMENT '唯一可归属的招聘渠道编号 10 至 99 多渠道或未知为空',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 行业门类 2 门类下的行业',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  review_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 待审 1 通过 2 驳回',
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
  CONSTRAINT ck_kb_industry_code_format CHECK (REGEXP_LIKE(concept_code, '^HY[0-9]{6}$', 'c')),
  CONSTRAINT ck_kb_industry_source CHECK (source BETWEEN 10 AND 99),
  CONSTRAINT ck_kb_industry_level CHECK (
    (level_no = 1 AND parent_code IS NULL) OR
    (level_no = 2 AND parent_code IS NOT NULL AND parent_code <> concept_code)
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='行业知识库';

CREATE TABLE kb_function (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  concept_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '8 位职能编码 仅允许数字 0-9 和大写字母 A-Z',
  concept_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  standard_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '归一到的标准职能编码 引用本表 concept_code 为空表示标准词条或尚未归一',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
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
  KEY idx_kb_function_standard (standard_code, is_deleted),
  CONSTRAINT ck_kb_function_code_format CHECK (
    (CHAR_LENGTH(concept_code) = 8 AND NOT REGEXP_LIKE(concept_code, '[^0-9A-Z]', 'c'))
    AND (parent_code IS NULL OR (CHAR_LENGTH(parent_code) = 8 AND NOT REGEXP_LIKE(parent_code, '[^0-9A-Z]', 'c')))
    AND (standard_code IS NULL OR (CHAR_LENGTH(standard_code) = 8 AND NOT REGEXP_LIKE(standard_code, '[^0-9A-Z]', 'c')))
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职能知识库';

-- 应用校验实体及别名归属。同名实体和别名可以并存 归一时结合企业编码或颁发机构消歧。
CREATE TABLE kb_company (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  company_code CHAR(18) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '企业编码 取统一社会信用代码 不加前缀 在用记录必填',
  company_name VARCHAR(192) NOT NULL COMMENT '公司标准名称 有登记信息时使用登记名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  unified_code CHAR(18) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '中国统一社会信用代码 采用大写形式 与企业编码一致',
  industry_json JSON NULL COMMENT '所属行业的 kb_industry.concept_code 数组 为空表示尚未关联',
  main_business TEXT NULL COMMENT '正式披露的主营业务描述',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '主数据状态 1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_company_code (company_code, is_deleted),
  KEY idx_kb_company_name (company_name, is_deleted, state, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='公司主数据';

CREATE TABLE kb_school (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  school_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '学校标识码 无标识码时使用内部编号',
  school_name VARCHAR(192) NOT NULL COMMENT '院校标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  country_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在国家或地区的两位代码',
  province_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在省级行政区代码 由名单省份分组规范化',
  city_code VARCHAR(12) CHARACTER SET ascii COLLATE ascii_bin NULL COMMENT '院校所在城市行政区划代码',
  school_category VARCHAR(32) NULL COMMENT '院校类别 如普通高校、成人高校',
  school_level VARCHAR(32) NULL COMMENT '院校办学层次 如本科、专科 来源未披露时为空',
  is_985 TINYINT UNSIGNED NULL COMMENT '是否 985 院校 0 否 1 是 NULL 未知或不适用',
  is_211 TINYINT UNSIGNED NULL COMMENT '是否 211 院校 0 否 1 是 NULL 未知或不适用',
  is_double TINYINT UNSIGNED NULL COMMENT '是否双一流建设高校 0 否 1 是 NULL 未知或不适用',
  qs_rank VARCHAR(16) NULL COMMENT 'QS 世界大学排名原始显示名次 保留并列标记和区间 种子取 2027 版',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_school_code (school_code, is_deleted),
  KEY idx_kb_school_name (school_name, is_deleted, state, id),
  KEY idx_kb_school_filter (province_code, school_level, is_deleted)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校主数据';

CREATE TABLE kb_major (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  major_code CHAR(8) COLLATE utf8mb4_bin NOT NULL COMMENT '8 位专业编码 仅允许数字 0-9 和大写字母 A-Z',
  major_name VARCHAR(192) NOT NULL COMMENT '标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  school_json JSON NULL COMMENT '有该专业备案审批记录的院校编码数组 引用 kb_school.school_code 无记录时为空',
  catalog_kind VARCHAR(32) NULL COMMENT '所属教育目录 如本科、研究生学术学位',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  parent_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '上级概念编码 顶级为空',
  level_no TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '层级 顶级为 1',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_major_code (major_code),
  KEY idx_kb_major_name (major_name, is_deleted),
  KEY idx_kb_major_parent (parent_code, is_deleted),
  CONSTRAINT ck_kb_major_code_format CHECK (REGEXP_LIKE(major_code, '^[0-9A-Z]{8}$', 'c'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='院校专业知识库';

CREATE TABLE kb_certificate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  certificate_name VARCHAR(192) NOT NULL COMMENT '证书标准名称',
  aliases JSON NULL COMMENT '别名字符串数组',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1-公开标准 2-模型生成 3-数据抽取 4-人工',
  certificate_type TINYINT UNSIGNED NOT NULL COMMENT '1 职业资格 2 专业认证 3 其他证书 与画像资质类型对应',
  issuer_name VARCHAR(192) NOT NULL COMMENT '颁发机构标准名称',
  validity_months SMALLINT UNSIGNED NULL COMMENT '标准有效期月数 0 长期有效 NULL 未知或因发证批次而异',
  usage_scope TINYINT UNSIGNED NULL COMMENT '推荐适用范围 1 通用 2 特定行业 NULL 待核',
  industry_json JSON NULL COMMENT '适用行业的 kb_industry.concept_code 数组',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '1 启用 2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除 正整数表示已删除 取该行 ID',
  PRIMARY KEY (id),
  KEY idx_kb_certificate_name (certificate_name, is_deleted, issuer_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='证书主数据';
