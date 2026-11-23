-- 人才推荐系统完整物理DDL。目标引擎为PolarDB MySQL 8.0兼容版。
-- 在全新隔离schema执行。本文件不CREATE DATABASE、不USE、不DROP旧表。
-- 首次建表执行一次。MySQL DDL可能隐式提交，失败时核对已建对象。
-- 业务关联由同域校验、事务和唯一约束维护。时间统一UTC。
SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- 01 简历域

CREATE TABLE resume_source (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  source_category_code TINYINT NOT NULL COMMENT '枚举：1-手动导入；2-招聘平台；3-新媒体；4-社交私域；5-合作渠道；6-内部及人才库；7-外部系统；8-校园与公共就业；9-其他',
  source_channel_code SMALLINT NOT NULL COMMENT '枚举：101-本地文件；102-手工录入；103-批量文件；199-其他手动；201-BOSS直聘；202-智联招聘；203-前程无忧；204-58同城；205-鱼泡；206-猎聘；207-拉勾；208-脉脉；209-赶集直招；210-店长直聘；211-实习僧；212-应届生求职；299-其他招聘平台；301-小红书；302-抖音；303-快手；304-微信视频号；305-哔哩哔哩；306-微博；307-知乎；308-微信公众号；399-其他新媒体；401-微信个人；402-微信群；403-QQ个人；404-QQ群；405-企业微信；406-电子邮件；499-其他私域；501-渠道客户；502-猎头；503-劳务中介；504-合作伙伴；599-其他合作渠道；601-员工内推；602-历史人才库；603-主动搜索；604-线下活动；699-其他内部来源；701-原招聘系统；702-其他ATS；703-开放API；799-其他外部系统；801-国家就业平台；802-地方公共就业；803-高校就业网；804-校园双选会；899-其他校园公共就业；901-其他',
  source_channel_name VARCHAR(128) NULL COMMENT '其他或未列渠道的原始名称',
  intake_mode TINYINT NOT NULL COMMENT '枚举：1-直接上传；2-手工文本；3-外部资源ID；4-开放接口；5-批量导入',
  source_system VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '来源系统；直接上传为NEW_SYSTEM',
  external_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源稳定键；直接上传生成内部UUID',
  source_version VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源版本或内容摘要',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源授权隔离域',
  authorization_version BIGINT NOT NULL COMMENT '来源授权版本',
  object_ref VARCHAR(512) NOT NULL COMMENT '新受控对象引用；文件字节',
  sha256 CHAR(64) NOT NULL COMMENT '原始字节SHA256',
  file_name VARCHAR(256) NULL COMMENT '原始文件名',
  parent_source_id BIGINT NULL COMMENT 'ZIP成员所属原包来源ID；普通文件为空',
  member_path VARCHAR(768) NULL COMMENT 'ZIP成员安全路径；普通文件为空',
  mime_type VARCHAR(128) NULL COMMENT '实测MIME；手工文本为text/plain',
  size_bytes BIGINT NOT NULL COMMENT '原件字节数',
  source_observed_at DATETIME(3) NOT NULL COMMENT '来源观察时间UTC',
  state TINYINT NOT NULL COMMENT '枚举：1-已接收；2-可处理；3-不可用；4-已撤权；5-已删除',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_source (source_system,external_key,scope_key,source_version),
  KEY idx_resume_source_scope (scope_key,state,id),
  KEY idx_resume_source_sha (scope_key,sha256,id),
  CONSTRAINT ck_asset_source_code CHECK (source_channel_code DIV 100 = source_category_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='受控简历原件；同一来源的更新追加原件记录';

-- resume
CREATE TABLE resume (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  origin_source_id BIGINT NOT NULL COMMENT '初次建档的来源原件ID；当前原件从版本读取',
  lineage_key CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '授权域内独立简历谱系键；换解析器或改归属不变',
  source_category_code TINYINT NOT NULL COMMENT '来源大类，完整枚举：1-手动导入；2-招聘平台；3-新媒体；4-社交私域；5-合作渠道；6-内部及人才库；7-外部系统；8-校园与公共就业；9-其他',
  source_channel_code SMALLINT NOT NULL COMMENT '枚举：101-本地文件；102-手工录入；103-批量文件；199-其他手动；201-BOSS直聘；202-智联招聘；203-前程无忧；204-58同城；205-鱼泡；206-猎聘；207-拉勾；208-脉脉；209-赶集直招；210-店长直聘；211-实习僧；212-应届生求职；299-其他招聘平台；301-小红书；302-抖音；303-快手；304-微信视频号；305-哔哩哔哩；306-微博；307-知乎；308-微信公众号；399-其他新媒体；401-微信个人；402-微信群；403-QQ个人；404-QQ群；405-企业微信；406-电子邮件；499-其他私域；501-渠道客户；502-猎头；503-劳务中介；504-合作伙伴；599-其他合作渠道；601-员工内推；602-历史人才库；603-主动搜索；604-线下活动；699-其他内部来源；701-原招聘系统；702-其他ATS；703-开放API；799-其他外部系统；801-国家就业平台；802-地方公共就业；803-高校就业网；804-校园双选会；899-其他校园公共就业；901-其他',
  current_version_id BIGINT NULL COMMENT '当前已确认简历版本；首次确认前为空',
  working_version_id BIGINT NULL COMMENT '最近可复核版本；草稿供查看及发布',
  record_state TINYINT NOT NULL DEFAULT 1 COMMENT '枚举：1-有效；2-标记无效；3-归档；4-已撤权',
  identity_state TINYINT NOT NULL DEFAULT 1 COMMENT '枚举：1-待识别；2-待人工复核；3-待补料；4-已关联；5-已拒绝归人',
  identity_version_id BIGINT NULL COMMENT '最近归人处理依据简历版本',
  identity_reason_code VARCHAR(64) NULL COMMENT '身份暂缓、补料或拒绝原因码',
  invalid_reason VARCHAR(500) NULL COMMENT '标记无效原因；未标记时为空',
  version_no BIGINT NOT NULL DEFAULT 1 COMMENT '简历管理CAS版本',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_lineage (scope_key,lineage_key),
  KEY idx_resume_list (scope_key,record_state,created_at,id),
  KEY idx_resume_identity (scope_key,identity_state,record_state,id),
  KEY idx_resume_channel (scope_key,source_category_code,source_channel_code,id),
  KEY idx_resume_origin (origin_source_id,id),
  CONSTRAINT ck_resume_channel CHECK (source_channel_code DIV 100 = source_category_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='独立简历主档；绑定人才前后保持同一ID';

-- resume_version
CREATE TABLE resume_version (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  resume_id BIGINT NOT NULL COMMENT '关联简历resume.id',
  version_no BIGINT NOT NULL COMMENT '简历内单调版本号',
  source_id BIGINT NOT NULL COMMENT '本版本使用的原件resume_source.id',
  parse_item_id BIGINT NULL COMMENT '产出人员项resume_parse_item.id；纯手工修订可为空，继承基版来源',
  quality_report_id BIGINT NULL COMMENT '与当前版本摘要匹配的质量报告；待评估时为空',
  base_version_id BIGINT NULL COMMENT '编辑、重解析或恢复所依据的简历版本ID',
  unit_content_hash CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '保留事实顺序的规范原文内容指纹',
  content_hash CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '规范化结构化内容摘要',
  revision_key CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '按简历、修订方式、基版和内容计算的幂等键',
  schema_version VARCHAR(32) COLLATE utf8mb4_bin NOT NULL COMMENT '结构化简历字段契约版',
  revision_kind TINYINT NOT NULL COMMENT '枚举：1-首次解析；2-人工修订；3-重新解析；4-历史恢复',
  state TINYINT NOT NULL COMMENT '枚举：1-待确认；2-已发布；3-已替代；4-已撤权；5-已放弃草稿',
  published_at DATETIME(3) NULL COMMENT '确认发布时间UTC',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_version (resume_id,version_no),
  UNIQUE KEY uk_resume_revision (resume_id,revision_key),
  KEY idx_resume_version_source (source_id,id),
  KEY idx_resume_version_item (parse_item_id,id),
  KEY idx_resume_version_content (unit_content_hash,content_hash)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='不可变简历内容版本；结构化字段和多值明细随版本提交';

-- resume_profile
CREATE TABLE resume_profile (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  resume_version_id BIGINT NOT NULL COMMENT '关联简历版本resume_version.id',
  display_name_cipher VARBINARY(1024) NULL COMMENT '获权展示的姓名密文',
  name_hmac CHAR(64) COLLATE utf8mb4_bin NULL COMMENT '规范姓名按授权域生成的精确检索值',
  name_key_version VARCHAR(32) COLLATE utf8mb4_bin NULL COMMENT '姓名检索密钥与规范化版本',
  city_code VARCHAR(32) NULL COMMENT '行政区划代码；未知为空',
  education_level TINYINT NULL COMMENT '枚举：1-小学；2-初中；3-高中；4-中专；5-大专；6-本科；7-硕士；8-博士；9-其他；未知为空',
  work_months INT UNSIGNED NULL COMMENT '从本版经历合并区间后的已知工作月数；不完整为空',
  birth_year SMALLINT UNSIGNED NULL COMMENT '原文明示出生年份；不得推断',
  gender_code TINYINT NULL COMMENT '枚举：1-男；2-女；3-本人自述其他；未披露为空',
  subject_at DATETIME(3) NULL COMMENT '简历事实对应时间UTC；可从来源日期确认时才填',
  source_refs_json JSON NOT NULL COMMENT '原文引用、字段状态和未规范化原词；不存联系方式明文',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_profile_version (resume_version_id),
  KEY idx_resume_profile_name (scope_key,name_key_version,name_hmac,resume_version_id),
  KEY idx_resume_profile_location (scope_key,city_code,education_level,resume_version_id),
  KEY idx_resume_profile_education (scope_key,education_level,resume_version_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='单版简历的结构化基本事实；未归人可查';

-- resume_contact
CREATE TABLE resume_contact (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  resume_version_id BIGINT NOT NULL COMMENT '关联简历版本resume_version.id',
  sort_no INT NOT NULL COMMENT '同版内明细排序序号',
  contact_type TINYINT NOT NULL COMMENT '枚举：1-手机号；2-微信号；3-邮箱；4-QQ号；5-固定电话；6-其他',
  value_cipher VARBINARY(2048) NOT NULL COMMENT '联系方式密文',
  masked_value VARCHAR(128) NOT NULL COMMENT '默认显示的脱敏内容',
  value_hmac CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '按授权域、类型及密钥版本生成的等值检索值',
  key_version VARCHAR(32) COLLATE utf8mb4_bin NOT NULL COMMENT '规范化与密钥版本',
  verification_state TINYINT NOT NULL COMMENT '枚举：1-原文提取；2-人工核对；3-本人验证；4-冲突',
  source_refs_json JSON NOT NULL COMMENT '原文引用、字段状态和未规范化原词；不存联系方式明文',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_contact_order (resume_version_id,sort_no),
  KEY idx_resume_contact_value (scope_key,contact_type,key_version,value_hmac,resume_version_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='简历版本联系方式；未归人可按授权精确检索';

-- resume_intent
CREATE TABLE resume_intent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  resume_version_id BIGINT NOT NULL COMMENT '关联简历版本resume_version.id',
  sort_no INT NOT NULL COMMENT '同版内明细排序序号',
  expected_title VARCHAR(192) NULL COMMENT '期望职位规范检索词；原始写法见来源',
  title_concept_code VARCHAR(64) NULL COMMENT '经可靠识别的职位概念；未知为空',
  city_code VARCHAR(32) NULL COMMENT '行政区划代码；未知为空',
  salary_min DECIMAL(12,2) NULL COMMENT '期望薪资下界；未知为空',
  salary_max DECIMAL(12,2) NULL COMMENT '期望薪资上界；未知为空',
  salary_currency CHAR(3) NULL COMMENT 'ISO4217币种',
  salary_period TINYINT NULL COMMENT '枚举：1-月；2-年；3-日；4-小时',
  seeking_state TINYINT NULL COMMENT '枚举：1-求职中；2-在看机会；3-暂不考虑；4-未确认',
  availability_text VARCHAR(128) NULL COMMENT '到岗时间原意摘要',
  employment_type TINYINT NULL COMMENT '枚举：1-全职；2-兼职；3-劳务合同；4-实习；5-其他',
  source_refs_json JSON NOT NULL COMMENT '原文引用、字段状态和未规范化原词；不存联系方式明文',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_intent_order (resume_version_id,sort_no),

  KEY idx_resume_intent_title (scope_key,expected_title,resume_version_id),
  KEY idx_resume_intent_city (scope_key,city_code,seeking_state,resume_version_id),
  KEY idx_resume_intent_salary (scope_key,salary_currency,salary_period,salary_min,resume_version_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='单版简历内明确表达的各条求职意向';

-- resume_work_experience
CREATE TABLE resume_work_experience (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  resume_version_id BIGINT NOT NULL COMMENT '关联简历版本resume_version.id',
  sort_no INT NOT NULL COMMENT '同版内明细排序序号',
  company_name VARCHAR(192) NULL COMMENT '任职公司规范检索词；原名见来源',
  company_concept_code VARCHAR(64) NULL COMMENT '已确认的公司概念',
  title VARCHAR(192) NULL COMMENT '任职职位规范检索词；原词见来源',
  title_concept_code VARCHAR(64) NULL COMMENT '已确认的任职职位概念',
  industry_concept_code VARCHAR(64) NULL COMMENT '有证据支持的该段行业概念',
  city_code VARCHAR(32) NULL COMMENT '行政区划代码；未知为空',
  start_month INT UNSIGNED NULL COMMENT '起始年月YYYYMM；月份不明存YYYY00；未披露为空',
  end_month INT UNSIGNED NULL COMMENT '结束年月YYYYMM；月份不明存YYYY00；未知或至今为空',
  is_ongoing TINYINT NULL COMMENT '枚举：0-已结束；1-至今；未知为空',
  responsibilities_json JSON NULL COMMENT '该段职责、任务和产出事实；不放联系方式',
  source_refs_json JSON NOT NULL COMMENT '原文引用、字段状态和未规范化原词；不存联系方式明文',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_work_experience_order (resume_version_id,sort_no),

  KEY idx_resume_work_company (scope_key,company_name,resume_version_id),
  KEY idx_resume_work_title (scope_key,title,resume_version_id),
  KEY idx_resume_work_industry (scope_key,industry_concept_code,resume_version_id),
  KEY idx_resume_work_city (scope_key,city_code,resume_version_id),
  KEY idx_resume_work_period (scope_key,start_month,resume_version_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='逐段任职经历；公司和任职职位可同段组合查询';

-- resume_project_experience
CREATE TABLE resume_project_experience (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  resume_version_id BIGINT NOT NULL COMMENT '关联简历版本resume_version.id',
  sort_no INT NOT NULL COMMENT '同版内明细排序序号',
  project_name VARCHAR(192) NULL COMMENT '项目名称或规范检索词',
  project_role VARCHAR(192) NULL COMMENT '该项目的实际角色',
  start_month INT UNSIGNED NULL COMMENT '起始年月YYYYMM；月份不明存YYYY00；未披露为空',
  end_month INT UNSIGNED NULL COMMENT '结束年月YYYYMM；月份不明存YYYY00；未知或至今为空',
  is_ongoing TINYINT NULL COMMENT '枚举：0-已结束；1-至今；未知为空',
  activities_json JSON NULL COMMENT '项目内个人职责和成果',
  source_refs_json JSON NOT NULL COMMENT '原文引用、字段状态和未规范化原词；不存联系方式明文',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_project_experience_order (resume_version_id,sort_no),

  KEY idx_resume_project_name (scope_key,project_name,resume_version_id),
  KEY idx_resume_project_role (scope_key,project_role,resume_version_id),
  KEY idx_resume_project_period (scope_key,start_month,resume_version_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='单版简历内逐段项目经历';

-- resume_education
CREATE TABLE resume_education (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  resume_version_id BIGINT NOT NULL COMMENT '关联简历版本resume_version.id',
  sort_no INT NOT NULL COMMENT '同版内明细排序序号',
  school_name VARCHAR(192) NULL COMMENT '院校规范检索词；原词见来源',
  major_name VARCHAR(192) NULL COMMENT '专业规范检索词；原词见来源',
  education_level TINYINT NULL COMMENT '枚举：1-小学；2-初中；3-高中；4-中专；5-大专；6-本科；7-硕士；8-博士；9-其他；未知为空',
  graduation_month INT UNSIGNED NULL COMMENT '毕业年月YYYYMM；仅年份时YYYY00',
  completion_state TINYINT NULL COMMENT '枚举：1-已毕业；2-在读；3-肄业；4-未确认',
  source_refs_json JSON NOT NULL COMMENT '原文引用、字段状态和未规范化原词；不存联系方式明文',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_education_order (resume_version_id,sort_no),

  KEY idx_resume_edu_school (scope_key,school_name,resume_version_id),
  KEY idx_resume_edu_major (scope_key,major_name,resume_version_id),
  KEY idx_resume_edu_level (scope_key,education_level,resume_version_id),
  KEY idx_resume_edu_grad (scope_key,graduation_month,resume_version_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='单版简历逐段教育经历';

-- resume_qualification
CREATE TABLE resume_qualification (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  resume_version_id BIGINT NOT NULL COMMENT '关联简历版本resume_version.id',
  sort_no INT NOT NULL COMMENT '同版内明细排序序号',
  qualification_type TINYINT NOT NULL COMMENT '枚举：1-技能；2-证书',
  name VARCHAR(192) NOT NULL COMMENT '简历技能或证书规范检索词',
  concept_code VARCHAR(64) NULL COMMENT '已确认的标准技能或证书概念',
  level_text VARCHAR(128) NULL COMMENT '原文等级；技能熟练度缺失时为空',
  issuer_name VARCHAR(192) NULL COMMENT '证书颁发方；仅证书使用',
  valid_until DATE NULL COMMENT '证书到期日；原文未给出时为空',
  work_experience_id BIGINT NULL COMMENT '技能对应同版任职经历ID',
  project_experience_id BIGINT NULL COMMENT '技能对应同版项目经历ID',
  source_refs_json JSON NOT NULL COMMENT '原文引用、字段状态和未规范化原词；不存联系方式明文',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_qualification_order (resume_version_id,sort_no),

  KEY idx_resume_qualification_name (scope_key,qualification_type,name,resume_version_id),
  KEY idx_resume_qualification_concept (scope_key,qualification_type,concept_code,resume_version_id),
  KEY idx_resume_qualification_valid (scope_key,qualification_type,valid_until,resume_version_id),
  KEY idx_resume_qualification_project (project_experience_id,resume_version_id),
  CONSTRAINT ck_resume_qualification_anchor CHECK (work_experience_id IS NULL OR project_experience_id IS NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='单版简历的技能与证书；技能支持定位到项目或任职';

-- resume_parse_batch
CREATE TABLE resume_parse_batch (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  batch_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权域内幂等批次键',
  batch_kind TINYINT NOT NULL COMMENT '枚举：1-页面上传；2-外部导入；3-重解析',
  state TINYINT NOT NULL COMMENT '枚举：1-排队；2-运行；3-部分完成；4-完成；5-失败；6-取消',
  file_count INT UNSIGNED NOT NULL COMMENT '批次主文件项数；人员子项不重复计入',
  receipt_json JSON NULL COMMENT '有界逐文件受理摘要；含未建原件的拒收项',
  report_ref VARCHAR(512) NULL COMMENT '批次对账报告对象引用',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_parse_batch (scope_key,batch_key),
  KEY idx_resume_parse_batch_scope (scope_key,state,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='简历导入或重解析批次；按文件统计';

-- resume_parse_item
CREATE TABLE resume_parse_item (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  batch_id BIGINT NOT NULL COMMENT '所属resume_parse_batch.id',
  source_id BIGINT NOT NULL COMMENT '对应resume_source.id',
  parent_item_id BIGINT NULL COMMENT '人员项所属的文件尝试ID；文件项为空',
  item_type TINYINT NOT NULL COMMENT '枚举：1-文件尝试；2-人员单元',
  attempt_no INT UNSIGNED NOT NULL COMMENT '原件下递增尝试；人员项继承父项编号',
  unit_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '文件项固定@file；人员项为本次尝试内唯一边界键',
  resume_id BIGINT NULL COMMENT '已确定对应简历主体ID；未知或边界待定时为空',
  pipeline_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '冻结路由、解析器和模型配置的版本',
  document_ir_ref VARCHAR(512) NULL COMMENT '受控文档IR引用；文件层生成',
  output_ref VARCHAR(512) NULL COMMENT '受控不可变抽取输出引用；人员项仅对应自己的内容',
  input_hash CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '本次冻结的输入摘要',
  output_hash CHAR(64) COLLATE utf8mb4_bin NULL COMMENT '抽取输出或单元确认快照摘要',
  state TINYINT NOT NULL COMMENT '枚举：1-待处理；2-运行中；3-待复核；4-成功；5-失败；6-已拒绝；7-取消；8-复用已接入原件',
  error_code VARCHAR(64) NULL COMMENT '当前失败或待复核原因码',
  progress_json JSON NULL COMMENT '阶段、页级进度、失败范围等摘要',
  lease_token BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '文件worker租约代次',
  lease_until DATETIME(3) NULL COMMENT '文件任务租约到期UTC',
  version_no BIGINT NOT NULL DEFAULT 1 COMMENT '状态与边界提交CAS版本',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_parse_attempt_unit (source_id,attempt_no,unit_key),
  KEY idx_resume_parse_batch_file (batch_id,item_type,state,id),
  KEY idx_resume_parse_parent (parent_item_id,id),
  KEY idx_resume_parse_work (item_type,state,lease_until,id),
  KEY idx_resume_parse_resume (resume_id,id),
  CONSTRAINT ck_resume_parse_parent CHECK ((item_type=1 AND parent_item_id IS NULL AND unit_key='@file') OR (item_type=2 AND parent_item_id IS NOT NULL AND unit_key<>'@file'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文件尝试与该尝试下的人员单元；两层采用不同状态口径';

-- resume_parse_quality_report
CREATE TABLE resume_parse_quality_report (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  parse_item_id BIGINT NULL COMMENT '文件或人员解析项ID；纯人工版本评估可为空',
  resume_version_id BIGINT NULL COMMENT '被评估简历版本ID；整件或未产出版本时为空',
  report_key CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '授权域、评估对象、输入摘要与评估器版本计算的幂等键',
  input_fingerprint CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '冻结评估输入、版本内容和边界摘要',
  evaluator_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '评估器及质量策略版本',
  score DECIMAL(5,2) NULL COMMENT '可计算时的质量分0到100；不可计算为空',
  decision TINYINT NOT NULL COMMENT '枚举：1-通过；2-人工复核；3-失败',
  metrics_json JSON NOT NULL COMMENT '字段准确、完整、来源和延迟等统计',
  issues_json JSON NOT NULL COMMENT '问题、严重性及原文引用',
  readiness_json JSON NOT NULL COMMENT '身份归人、画像用途及阻断字段',
  report_ref VARCHAR(512) NULL COMMENT '完整质量报告受控对象引用',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_quality_key (scope_key,report_key),
  KEY idx_resume_quality_item (parse_item_id,id),
  KEY idx_resume_quality_version (resume_version_id,id),
  CONSTRAINT ck_resume_quality_subject CHECK (parse_item_id IS NOT NULL OR resume_version_id IS NOT NULL),
  CONSTRAINT ck_resume_quality_score CHECK (score BETWEEN 0 AND 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='简历文件、人员单元或修订版本的不可变质量结果';

-- 02 人才域

CREATE TABLE talent (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  state TINYINT NOT NULL COMMENT '枚举：1-活跃；2-冻结；3-已合并；4-已删除',
  display_name_cipher VARBINARY(1024) NULL COMMENT '获权展示姓名密文',
  canonical_talent_id BIGINT NULL COMMENT '合并后规范根ID；未合并为空',
  manual_assertions_json JSON NULL COMMENT '当前人工更正的客观断言与求职意向；逐项有操作者、依据、有效期和scope；历史留画像版与审计',
  current_profile_id BIGINT NULL COMMENT '唯一当前有效画像指针；待构建或撤回时为空',
  profile_head_version BIGINT NOT NULL DEFAULT 0 COMMENT '当前画像指针修订序号',
  authorization_version BIGINT NOT NULL DEFAULT 1 COMMENT '当前画像来源授权清单修订号',
  profile_input_version BIGINT NOT NULL DEFAULT 1 COMMENT '正式简历事实输入单调版本',
  identity_version BIGINT NOT NULL DEFAULT 1 COMMENT '身份合并/拆分单调版本',
  version_no BIGINT NOT NULL DEFAULT 1 COMMENT '人才管理CAS版本',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '人才身份隔离范围；不得跨范围合并',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  KEY idx_talent_root (canonical_talent_id,state),
  KEY idx_talent_scope (scope_key,state,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='新系统规范人才；不继承旧人才主键';

-- talent_resume
CREATE TABLE talent_resume (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  resume_id BIGINT NOT NULL COMMENT '独立简历ID；同一简历只有一个当前关系记录',
  talent_id BIGINT NOT NULL COMMENT '归属的规范人才ID；解除时保留上次归属供管理',
  basis_resume_version_id BIGINT NOT NULL COMMENT '最近一次关系决定所用简历版本',
  state TINYINT NOT NULL COMMENT '枚举：1-有效归属；2-已解除；3-已撤权',
  decision_kind TINYINT NOT NULL COMMENT '枚举：1-自动新建；2-自动关联；3-人工新建；4-人工关联；5-纠正重绑；6-人才合并；7-人工解除；8-撤权',
  version_no BIGINT NOT NULL DEFAULT 1 COMMENT '归属关系CAS版本',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_resume_resume (resume_id),
  KEY idx_talent_resume_owner (scope_key,talent_id,state,resume_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='独立简历的唯一当前归属和并发版本；历史写审计';

-- talent_identity
CREATE TABLE talent_identity (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权隔离域',
  talent_id BIGINT NOT NULL COMMENT '规范人才ID',
  source_resume_version_id BIGINT NULL COMMENT '证据来自该版简历；人才人工录入时为空',
  resume_contact_id BIGINT NULL COMMENT '引用简历联系方式；只有简历来源的联系线索使用',
  key_type TINYINT NOT NULL COMMENT '枚举：1-手机号；2-微信号；3-邮箱；4-QQ号；5-姓名；6-姓名教育；7-姓名工作；8-单元内容指纹；9-结构化事实指纹；10-固定电话；11-其他联系方式',
  key_version VARCHAR(32) COLLATE utf8mb4_bin NOT NULL COMMENT '规范化和HMAC密钥版本',
  key_hash CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '授权域内等值摘要；跨人才不唯一',
  observation_key CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '授权域、人才、线索种类及来源构成的稳定幂等键',
  manual_value_cipher VARBINARY(2048) NULL COMMENT '直接录入的联系值密文；简历来源仅引用',
  manual_masked_value VARCHAR(128) NULL COMMENT '直接录入联系值的脱敏显示',
  verification_state TINYINT NOT NULL COMMENT '枚举：1-简历线索；2-人工核对；3-本人验证；4-冲突',
  change_seq BIGINT NOT NULL COMMENT '本次变更所用授权域身份序号',
  state TINYINT NOT NULL COMMENT '枚举：1-有效；2-已替代；3-已撤权',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_identity_observation (scope_key,observation_key),
  KEY idx_talent_identity_lookup (scope_key,key_type,key_version,key_hash,state,talent_id),
  KEY idx_talent_identity_delta (scope_key,change_seq,talent_id),
  KEY idx_talent_identity_owner (scope_key,talent_id,state,id),
  KEY idx_talent_identity_source (source_resume_version_id,state,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='人才身份线索；同号可以在多个归属下独立存在并追溯来源';

CREATE TABLE talent_identity_guard (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '身份隔离范围标识',
  change_seq BIGINT NOT NULL DEFAULT 1 COMMENT '身份有效数据单调变更水位',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_identity_guard (scope_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='身份隔离范围的提交锁与变更水位';

CREATE TABLE talent_profile (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  talent_id BIGINT NOT NULL COMMENT '规范人ID',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '画像授权范围',
  version_no BIGINT NOT NULL COMMENT '此人此范围画像版',
  profile_input_version BIGINT NOT NULL COMMENT '构建时人物正式事实输入版',
  identity_version BIGINT NOT NULL COMMENT '构建时身份版',
  knowledge_release_id BIGINT NOT NULL COMMENT '知识版本',
  source_manifest_json JSON NOT NULL COMMENT '贡献简历版、字段来源、冲突及撤权依赖',
  objective_json JSON NOT NULL COMMENT '姓名之外的客观基础信息、教育与资历',
  intent_json JSON NOT NULL COMMENT '期望职位/地点/薪资/工作方式及时效',
  experience_json JSON NOT NULL COMMENT '从业与项目经历；时间粒度和原文来源',
  skills_json JSON NOT NULL COMMENT '技能原词、标准概念、熟练度和证据状态',
  strengths_json JSON NOT NULL COMMENT '优势推断及依据；不冒充客观履历',
  capability_json JSON NOT NULL COMMENT '人才能力维度评分、证据引用、缺失原因及策略快照',
  risks_json JSON NOT NULL COMMENT '冲突、空档、失效及不确定性；禁止敏感推断',
  current_title VARCHAR(256) NULL COMMENT '高频展示冗余当前职位',
  capability_score DECIMAL(5,2) NULL COMMENT '人才能力评分0至100；画像版本内快照，不代替岗位匹配分',
  capability_confidence DECIMAL(5,4) NULL COMMENT '人才能力评分经校准置信度0至1；未校准为空',
  capability_policy_version VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '人才能力评分规则版本',
  city_code VARCHAR(32) NULL COMMENT '高频过滤冗余当前城市',
  education_level TINYINT NULL COMMENT '枚举：1-小学；2-初中；3-高中；4-中专；5-大专；6-本科；7-硕士；8-博士；9-其他；未知为空',
  work_months INT NULL COMMENT '去重工作月数；未知为空',
  state TINYINT NOT NULL COMMENT '枚举：1-草稿；2-已发布；3-待重建；4-已撤权',
  current_company VARCHAR(256) NULL COMMENT '已确认当前公司展示冗余',
  title_concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '当前职位规范概念；未知为空',
  industry_concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '主要行业规范概念；不代替经历行业明细',
  experience_years DECIMAL(5,2) NULL COMMENT '由去重工作月数除12生成；未知为空',
  intent_updated_at DATETIME(3) NULL COMMENT '当前求职期望最后确认时间UTC',
  intent_valid_until DATETIME(3) NULL COMMENT '求职期望有效期UTC',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_profile (talent_id,scope_key,version_no),
  KEY idx_profile_filter (scope_key,state,city_code,education_level),
  CONSTRAINT ck_capability_score CHECK ((capability_score IS NULL AND capability_confidence IS NULL) OR (capability_score IS NOT NULL AND capability_score BETWEEN 0 AND 100 AND (capability_confidence IS NULL OR capability_confidence BETWEEN 0 AND 1)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='按人和授权域发布的全面人才画像版本';

-- 03 岗位域

CREATE TABLE job_source (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  source_category_code TINYINT NOT NULL COMMENT '枚举：1-手动导入；2-招聘平台；3-新媒体；4-社交私域；5-合作渠道；6-内部及人才库；7-外部系统；8-校园与公共就业；9-其他',
  source_channel_code SMALLINT NOT NULL COMMENT '枚举：101-本地文件；102-手工录入；103-批量文件；199-其他手动；201-BOSS直聘；202-智联招聘；203-前程无忧；204-58同城；205-鱼泡；206-猎聘；207-拉勾；208-脉脉；209-赶集直招；210-店长直聘；211-实习僧；212-应届生求职；299-其他招聘平台；301-小红书；302-抖音；303-快手；304-微信视频号；305-哔哩哔哩；306-微博；307-知乎；308-微信公众号；399-其他新媒体；401-微信个人；402-微信群；403-QQ个人；404-QQ群；405-企业微信；406-电子邮件；499-其他私域；501-渠道客户；502-猎头；503-劳务中介；504-合作伙伴；599-其他合作渠道；601-员工内推；602-历史人才库；603-主动搜索；604-线下活动；699-其他内部来源；701-原招聘系统；702-其他ATS；703-开放API；799-其他外部系统；801-国家就业平台；802-地方公共就业；803-高校就业网；804-校园双选会；899-其他校园公共就业；901-其他',
  source_channel_name VARCHAR(128) NULL COMMENT '其他或未列渠道的原始名称',
  intake_mode TINYINT NOT NULL COMMENT '枚举：1-直接上传；2-手工文本；3-外部资源ID；4-开放接口；5-批量导入',
  source_system VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '来源系统；直接上传为NEW_SYSTEM',
  external_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源稳定键；直接上传生成内部UUID',
  source_version VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源版本或内容摘要',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '来源授权隔离域',
  authorization_version BIGINT NOT NULL COMMENT '来源授权版本',
  object_ref VARCHAR(512) NOT NULL COMMENT '新受控对象引用；文件字节或原JD正文',
  sha256 CHAR(64) NOT NULL COMMENT '原始字节或规范原文SHA256',
  file_name VARCHAR(256) NULL COMMENT '原始文件名或职位标题',
  mime_type VARCHAR(128) NULL COMMENT '实测MIME；手工文本为text/plain',
  size_bytes BIGINT NOT NULL COMMENT '原件字节数',
  source_observed_at DATETIME(3) NOT NULL COMMENT '来源观察时间UTC',
  state TINYINT NOT NULL COMMENT '枚举：1-已接收；2-可处理；3-不可用；4-已撤权；5-已删除',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_source (source_system,external_key,scope_key,source_version),
  KEY idx_asset_scope (scope_key,state,id),
  CONSTRAINT ck_job_source_code CHECK (source_channel_code DIV 100 = source_category_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='受控岗位原文及来源授权';

CREATE TABLE job_parse_batch (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  batch_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '调用方批次键',
  source_system VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '来源代码',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '批次授权范围',
  state TINYINT NOT NULL COMMENT '枚举：1-待处理；2-运行中；3-部分完成；4-完成；5-失败；6-取消',
  expected_count BIGINT NULL COMMENT '预计来源项数',
  processed_count BIGINT NOT NULL DEFAULT 0 COMMENT '已处理来源项数',
  cursor_json JSON NULL COMMENT '来源水位、异常ID和重试信息',
  report_ref VARCHAR(512) NULL COMMENT '不可变批次对账报告引用',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_parse_batch (source_system,batch_key,scope_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='历史清单或新上传的批次和例外汇总';

CREATE TABLE job_parse_run (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  asset_id BIGINT NOT NULL COMMENT '岗位原文job_source.id',
  batch_id BIGINT NULL COMMENT '所属job_parse_batch.id；单次直接接入也可按来源建批次',
  attempt_no INT NOT NULL COMMENT '同来源资产解析尝试序号',
  pipeline_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '格式路由和步骤策略版本',
  parser_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '文档抽取器版本',
  model_version VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT 'OCR或多模态模型版本',
  input_sha256 CHAR(64) NOT NULL COMMENT '冻结输入摘要',
  document_ir_ref VARCHAR(512) NULL COMMENT '原文块、表格、页和定位的不可变对象引用',
  extract_json JSON NULL COMMENT '原始抽取字段；不能直接当正式画像',
  schema_version VARCHAR(32) COLLATE utf8mb4_bin NOT NULL COMMENT 'DocumentIR及抽取JSON Schema版',
  state TINYINT NOT NULL COMMENT '枚举：1-待处理；2-运行中；3-待复核；4-成功；5-失败',
  error_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '失败或需复核原因',
  lease_token BIGINT NOT NULL DEFAULT 0 COMMENT 'worker单调租约号',
  version_no BIGINT NOT NULL DEFAULT 1 COMMENT '解析复核和重试CAS版本',
  progress_json JSON NULL COMMENT '页级状态、完成数、失败页、重试次数和阶段耗时',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_parse_attempt (asset_id,attempt_no),
  KEY idx_parse_state (state,asset_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='JD解析执行；策略路由及输出均可回放';

CREATE TABLE job_parse_quality_report (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  parse_run_id BIGINT NOT NULL COMMENT '评估的解析执行ID',
  evaluator_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '质量规则及评测器版本',
  quality_score DECIMAL(5,2) NULL COMMENT '解析质量评分0至100；依据不足为空，硬错误仍单独阻断',
  quality_confidence DECIMAL(5,4) NULL COMMENT '经校准的评分可信度0至1；未校准为空',
  metrics_json JSON NOT NULL COMMENT '字段完整、准确、归属及格式维度指标',
  issues_json JSON NOT NULL COMMENT '阻断和非阻断问题、原文定位',
  decision TINYINT NOT NULL COMMENT '枚举：1-通过；2-人工复核；3-失败',
  reviewed_by VARCHAR(64) NULL COMMENT '人工复核人',
  reviewed_at DATETIME(3) NULL COMMENT '人工复核时间UTC',
  report_ref VARCHAR(512) NOT NULL COMMENT '不可变完整质量报告对象引用',
  input_fingerprint CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '被评估的输出、单元边界和复核上下文规范摘要',
  evaluated_version BIGINT NOT NULL COMMENT '被评估的job_parse_run.version_no；不等于报告ID',
  evaluated_snapshot_ref VARCHAR(512) NOT NULL COMMENT '不可变评估输入快照；含IR、字段和边界摘要',
  readiness_json JSON NOT NULL COMMENT '岗位原文完整性、各岗位单元可确认性及阻断字段',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_quality_snapshot (parse_run_id,input_fingerprint,evaluator_version),
  KEY idx_quality_run (parse_run_id,decision),
  CONSTRAINT ck_quality_score CHECK ((quality_score IS NULL OR quality_score BETWEEN 0 AND 100) AND (quality_confidence IS NULL OR quality_confidence BETWEEN 0 AND 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='单次解析或单元的质量评估与人工复核';

CREATE TABLE job (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '职位可见与管理范围',
  current_version_id BIGINT NULL COMMENT '当前确认或草稿职位版',
  state TINYINT NOT NULL COMMENT '枚举：1-草稿；2-开放；3-暂停；4-关闭；5-已删除',
  version_no BIGINT NOT NULL DEFAULT 1 COMMENT '职位主体CAS版本',
  owner_id VARCHAR(64) NOT NULL COMMENT '负责招聘人员',
  source_binding_json JSON NULL COMMENT '来源绑定、管理模式、单调来源序号和外部状态；模式枚举：1-新系统自主；2-外部状态跟随',
  job_key CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '来源系统、稳定外部键与岗位单元或手工UUID组成的职位键；不含来源版本',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_key (scope_key,job_key),
  KEY idx_job_scope (scope_key,state,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='新系统职位主体；手工或外部来源统一管理';

CREATE TABLE job_version (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  job_id BIGINT NOT NULL COMMENT '关联记录：job.id',
  version_no BIGINT NOT NULL COMMENT '职位内部单调版本',
  job_source_id BIGINT NOT NULL COMMENT '手工JD或外部职位原文来源资产',
  parse_run_id BIGINT NULL COMMENT '岗位原文抽取执行',
  raw_jd_ref VARCHAR(512) NOT NULL COMMENT '不可变原JD对象引用',
  raw_sha256 CHAR(64) NOT NULL COMMENT '原JD规范内容摘要',
  extract_json JSON NOT NULL COMMENT '原文抽取与不确定项；不自动升级硬条件',
  profile_json JSON NOT NULL COMMENT '确认后的任务/行业/职位/技能/合作及工作场景画像',
  requirements_json JSON NOT NULL COMMENT '逐项MUST SHOULD EXCLUDE、原句、操作者和未知策略',
  schema_version VARCHAR(32) COLLATE utf8mb4_bin NOT NULL COMMENT '岗位画像及要求JSON Schema版',
  title VARCHAR(256) NOT NULL COMMENT '高频展示冗余职位名称',
  title_concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '已确认职位概念代码',
  industry_concept_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '已确认行业概念代码',
  city_code VARCHAR(32) NULL COMMENT '高频过滤主地点',
  salary_min DECIMAL(12,2) NULL COMMENT '已确认薪资下界',
  salary_max DECIMAL(12,2) NULL COMMENT '已确认薪资上界',
  salary_currency CHAR(3) NULL COMMENT 'ISO4217币种',
  salary_period TINYINT NULL COMMENT '枚举：1-月；2-年；3-日；4-小时',
  employment_type TINYINT NULL COMMENT '枚举：1-全职；2-兼职；3-劳务合同；4-实习；5-其他',
  state TINYINT NOT NULL COMMENT '枚举：1-草稿；2-已确认；3-关闭；4-已替代',
  confirmed_by VARCHAR(64) NULL COMMENT '需求确认人',
  confirmed_at DATETIME(3) NULL COMMENT '确认时间UTC',
  valid_until DATETIME(3) NULL COMMENT '招聘有效期UTC',
  source_unit_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL DEFAULT 'root' COMMENT '本来源内的岗位单元键；单岗位为root',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_job_version (job_id,version_no),
  KEY idx_job_version_filter (state,city_code,title_concept_code,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='原JD、抽取、全面岗位画像与确认要求的版本';

-- ====================================================================
-- 04 知识发布与匹配规则
-- ====================================================================

-- knowledge_release：字段、数值枚举和索引见下方中文注释。
CREATE TABLE knowledge_release (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  release_key VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '知识发布代码',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '知识可用范围；GLOBAL为可共享公共知识，其余为授权域',
  source_manifest_json JSON NOT NULL COMMENT '来源、许可、有效期、审查人及撤回入口',
  checksum CHAR(64) NOT NULL COMMENT '发布内容规范摘要',
  state TINYINT NOT NULL COMMENT '枚举：1-草稿；2-已审核；3-已发布；4-已退役；5-已撤回',
  published_at DATETIME(3) NULL COMMENT '发布时间UTC',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_knowledge_release (release_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='职业/技能/行业等知识的可追溯发布包';

-- knowledge_term：字段、数值枚举和索引见下方中文注释。
CREATE TABLE knowledge_term (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  release_id BIGINT NOT NULL COMMENT '知识发布包ID',
  concept_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '稳定概念码',
  concept_type TINYINT NOT NULL COMMENT '枚举：1-职位；2-行业；3-技能；4-公司；5-学历；6-证书；7-地点；8-业务领域；9-职能族；10-语言',
  display_name VARCHAR(256) NOT NULL COMMENT '标准展示词',
  aliases_json JSON NOT NULL COMMENT '别名、词形与上下文消歧',
  metadata_json JSON NOT NULL COMMENT '概念定义、来源引用、类型属性、有效期及替代概念；不含个人事实',
  state TINYINT NOT NULL COMMENT '枚举：1-有效；2-已废弃',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_knowledge_term (release_id,concept_code),
  KEY idx_term_type (release_id,concept_type,state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='发布包内职位、行业、技能等标准概念及别名';

-- knowledge_relation：字段、数值枚举和索引见下方中文注释。
CREATE TABLE knowledge_relation (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  release_id BIGINT NOT NULL COMMENT '知识发布包ID',
  from_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '起点概念码',
  to_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '终点概念码',
  relation_type TINYINT NOT NULL COMMENT '枚举：1-等价；2-相关；3-上位；4-下位；5-冲突；6-业务归属',
  strength DECIMAL(6,4) NOT NULL COMMENT '相关边强度；等价不靠阈值推断',
  context_json JSON NOT NULL COMMENT '适用行业、职位、否定条件和证据来源',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_knowledge_relation (release_id,from_code,to_code,relation_type),
  CONSTRAINT ck_relation_strength CHECK (strength BETWEEN 0 AND 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='概念间等价、相关、层级和冲突边';

-- match_policy：字段、数值枚举和索引见下方中文注释。
CREATE TABLE match_policy (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  policy_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '岗位策略或授权域模板的稳定键',
  version_no BIGINT NOT NULL COMMENT '策略版本',
  rule_tree_json JSON NOT NULL COMMENT '已确认MUST SHOULD EXCLUDE的三值AST',
  weight_json JSON NOT NULL COMMENT '软维度权重、不适用维度归一与未知覆盖规则',
  recall_budget_json JSON NOT NULL COMMENT '结构、词法、概念、向量、兜底通道预算',
  knowledge_release_id BIGINT NOT NULL COMMENT '编译时知识发布包',
  state TINYINT NOT NULL COMMENT '枚举：1-草稿；2-已验证；3-已发布；4-已退役',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_match_policy (policy_key,version_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='岗位推荐的硬规则、软权重及各路召回预算版本';


-- ====================================================================
-- 05 检索投影、推荐会话与本地动作
-- ====================================================================

-- index_generation：字段、数值枚举和索引见下方中文注释。
CREATE TABLE index_generation (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  generation_key VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '索引代稳定键',
  mapping_sha256 CHAR(64) NOT NULL COMMENT 'ES mapping及分析器摘要',
  embedding_model VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '嵌入模型版本',
  chunk_policy_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '语义切块版本',
  knowledge_release_id BIGINT NOT NULL COMMENT '索引概念/同义知识版',
  es_alias VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT 'ES读别名',
  vector_collection VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '向量集合名',
  watermark_json JSON NOT NULL COMMENT 'ES与向量构建/追平水位',
  validation_ref VARCHAR(512) NULL COMMENT '兼容性、覆盖和撤权验证报告',
  state TINYINT NOT NULL COMMENT '枚举：1-构建中；2-就绪；3-已激活；4-已退役；5-失败',
  activated_at DATETIME(3) NULL COMMENT '激活时间UTC',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_index_generation (generation_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='ES/向量同代配置、构建水位和激活控制';

-- resume_semantic_chunk：字段、数值枚举和索引见下方中文注释。
CREATE TABLE resume_semantic_chunk (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  resume_version_id BIGINT NOT NULL COMMENT '关联记录：当前合法贡献的resume_version.id',
  chunk_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '版本内稳定块键',
  chunk_type TINYINT NOT NULL COMMENT '枚举：1-从业经历；2-项目经历；3-技能证据',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '授权范围',
  text_ref VARCHAR(512) NOT NULL COMMENT '脱敏语义文本受控引用',
  text_sha256 CHAR(64) NOT NULL COMMENT '语义文本摘要',
  embedding_model VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '嵌入模型与版本',
  index_generation_id BIGINT NOT NULL COMMENT '当前向量索引代',
  vector_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '向量索引稳定文档键',
  state TINYINT NOT NULL COMMENT '枚举：1-有效；2-待重建；3-已撤权',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_resume_semantic_chunk (resume_version_id,chunk_key,scope_key,index_generation_id),
  KEY idx_chunk_vector (index_generation_id,vector_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='简历经历、项目与技能实践的语义块血缘';

-- recommendation_session：字段、数值枚举和索引见下方中文注释。
CREATE TABLE recommendation_session (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  anchor_job_version_id BIGINT NOT NULL COMMENT '关联记录：锚点已确认的job_version.id',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '查询授权范围',
  authorization_version BIGINT NOT NULL COMMENT '会话创建时授权版本',
  anchor_input_version BIGINT NOT NULL COMMENT '锚点确认岗位内容版序号',
  match_policy_id BIGINT NOT NULL COMMENT '冻结的岗位规则和权重版',
  knowledge_release_id BIGINT NOT NULL COMMENT '冻结知识版',
  index_generation_id BIGINT NOT NULL COMMENT '冻结ES/向量索引代',
  capacity INT NOT NULL COMMENT '活跃窗口上限1至500；默认500',
  active_count INT NOT NULL DEFAULT 0 COMMENT '窗口内占用数；包含未处理及待定候选',
  window_version BIGINT NOT NULL DEFAULT 1 COMMENT '窗口CAS版本',
  next_order_seq BIGINT NOT NULL DEFAULT 1 COMMENT '单调候选顺序号',
  coverage_json JSON NOT NULL COMMENT '各路召回、兜底、asOf和缺口',
  state TINYINT NOT NULL COMMENT '枚举：1-已创建；2-运行中；3-已暂停；4-已关闭；5-已过期',
  version_no BIGINT NOT NULL DEFAULT 1 COMMENT '会话配置和状态CAS版本',
  expires_at DATETIME(3) NULL COMMENT '会话失效时间UTC',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  KEY idx_session_scope (scope_key,state,id),
  KEY idx_session_anchor (anchor_job_version_id,id),
  CONSTRAINT ck_session_capacity CHECK (capacity BETWEEN 1 AND 500 AND active_count BETWEEN 0 AND capacity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='以岗找人会话及动态窗口';

-- recommendation_candidate：字段、数值枚举和索引见下方中文注释。
CREATE TABLE recommendation_candidate (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  session_id BIGINT NOT NULL COMMENT '推荐会话ID',
  candidate_id BIGINT NOT NULL COMMENT '关联记录：规范人才talent.id',
  candidate_profile_id BIGINT NOT NULL COMMENT '本次匹配使用的不可变人才画像ID',
  candidate_version BIGINT NOT NULL COMMENT '用于匹配的不可变人才画像版本序号；非动作CAS',
  match_decision TINYINT NOT NULL COMMENT '枚举：1-满足；2-不满足；3-未知待核',
  score DECIMAL(10,6) NULL COMMENT '当前岗位与人才的匹配分；仅在同岗位策略版本内可比',
  dimension_json JSON NOT NULL COMMENT '行业/职位/技能/地点/意向分项和未知',
  channel_json JSON NOT NULL COMMENT '召回通道、排名及独有贡献',
  reason_json JSON NOT NULL COMMENT '可展示匹配与未满足原因；带事实/知识来源',
  pool_status TINYINT NOT NULL COMMENT '枚举：1-窗口内；2-已释放；3-已失效；4-候选池',
  action_status TINYINT NOT NULL COMMENT '枚举：1-未处理；2-待定；3-已拒绝；4-已入选',
  order_seq BIGINT NOT NULL COMMENT '会话内不可复用顺序',
  version_no BIGINT NOT NULL DEFAULT 1 COMMENT '候选动作CAS版本',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_session_candidate (session_id,candidate_id),
  UNIQUE KEY uk_session_order (session_id,order_seq),
  KEY idx_session_window (session_id,pool_status,order_seq),
  KEY idx_candidate_entity (candidate_id,session_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='会话内唯一人才候选、三值判定和可解释得分';

-- recommendation_action：字段、数值枚举和索引见下方中文注释。
CREATE TABLE recommendation_action (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  candidate_id BIGINT NOT NULL COMMENT '关联记录：recommendation_candidate.id',
  actor_id VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '执行候选处理的招聘操作人',
  request_id VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '动作幂等请求键',
  action_type TINYINT NOT NULL COMMENT '枚举：1-待定；2-拒绝；3-入选；6-撤销处理',
  reason_code VARCHAR(64) COLLATE utf8mb4_bin NULL COMMENT '排除或撤销原因码',
  reason_text VARCHAR(512) NULL COMMENT '补充说明；按授权展示',
  before_version BIGINT NOT NULL COMMENT '期待候选CAS版本',
  basis_input_version BIGINT NOT NULL COMMENT '提交时人才事实输入版',
  context_key CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '授权域、岗位主体与规范人才组成的跨会话处理键',
  context_json JSON NOT NULL COMMENT '处理对象、事实摘要、前后状态、撤销目标和重评原因快照',
  state TINYINT NOT NULL COMMENT '枚举：1-已完成；2-已取消；3-失败',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_recommendation_action (actor_id,request_id),
  KEY idx_action_candidate (candidate_id,id),
  KEY idx_action_context (context_key,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='推荐候选的本地处理与幂等记录';


-- ====================================================================
-- 06 运行配置、评测与治理
-- ====================================================================

-- runtime_binding：字段、数值枚举和索引见下方中文注释。
CREATE TABLE runtime_binding (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '生效范围；同一范围只保留一个当前绑定',
  revision BIGINT NOT NULL DEFAULT 1 COMMENT '生效清单CAS修订号；首次激活为一',
  manifest_json JSON NOT NULL COMMENT '完整生效清单：知识、索引代、解析画像策略、默认岗位匹配策略模板及评测依据；不含密钥',
  manifest_sha256 CHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '规范清单SHA256；不含修订号与审计时间',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_runtime_scope (scope_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='授权范围内当前生效的运行版本清单；单行原子切换';

-- evaluation_run：字段、数值枚举和索引见下方中文注释。
CREATE TABLE evaluation_run (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '评测数据与报告授权范围',
  evaluation_type TINYINT NOT NULL COMMENT '枚举：1-简历解析；2-解析质量评分；3-身份归人；4-人才画像；5-人才能力评分；6-岗位解析；7-岗位画像；8-以岗找人；10-人才库检索；11-知识体系；12-推荐窗口；13-治理撤权',
  dataset_ref VARCHAR(512) NOT NULL COMMENT '授权脱敏金标数据集和切片清单',
  dataset_sha256 CHAR(64) NOT NULL COMMENT '冻结集摘要',
  config_json JSON NOT NULL COMMENT '不可变策略、模型、知识、索引、评分器及门禁配置',
  execution_json JSON NOT NULL COMMENT '租约代号、进度、失败摘要、报告有效性与审查记录',
  version_no BIGINT NOT NULL DEFAULT 1 COMMENT '评测状态和审查CAS版本',
  metric_json JSON NULL COMMENT '分层指标、分母、置信区间和严重错误',
  report_ref VARCHAR(512) NULL COMMENT '不可变逐样本报告引用',
  state TINYINT NOT NULL COMMENT '枚举：1-待处理；2-运行中；3-完成；4-失败；5-已取消',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  KEY idx_eval_type (scope_key,evaluation_type,state,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全流程冻结数据集评测运行及审查状态';

-- deletion_job：字段、数值枚举和索引见下方中文注释。
CREATE TABLE deletion_job (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  resource_type TINYINT NOT NULL COMMENT '枚举：1-简历原件；2-人才；3-职位；4-岗位原文',
  resource_id BIGINT NOT NULL COMMENT '来源或主体ID',
  authorization_version BIGINT NOT NULL COMMENT '阻断提交版本：来源取授权版；人才或职位取资源更新版',
  state TINYINT NOT NULL COMMENT '枚举：1-阻断读取；2-清理中；3-核验中；4-完成；5-失败',
  manifest_ref VARCHAR(512) NULL COMMENT '冻结清理清单引用；阻断事务提交后异步生成，生成前为空',
  progress_json JSON NOT NULL COMMENT '阶段状态、租约代次、回执、保留限制和核验结果',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '资源所属授权范围',
  version_no BIGINT NOT NULL DEFAULT 1 COMMENT '人工重试命令CAS版本',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_deletion_job (resource_type,resource_id,authorization_version),
  KEY idx_deletion_scope (scope_key,state,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='来源撤权或人才删除的分阶段清理作业';

-- outbox：字段、数值枚举和索引见下方中文注释。
CREATE TABLE outbox (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  aggregate_type VARCHAR(32) COLLATE utf8mb4_bin NOT NULL COMMENT '聚合类型',
  aggregate_id BIGINT NOT NULL COMMENT '聚合主键',
  event_type VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '事件类型',
  event_version BIGINT NOT NULL COMMENT '聚合版本',
  schema_version VARCHAR(32) COLLATE utf8mb4_bin NOT NULL COMMENT '事件协议版',
  payload_json JSON NOT NULL COMMENT '最小必要事件载荷',
  state TINYINT NOT NULL COMMENT '枚举：1-新建；2-已投递；3-失败',
  retry_count INT NOT NULL DEFAULT 0 COMMENT '投递次数',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_outbox_event (aggregate_type,aggregate_id,event_type,event_version),
  KEY idx_outbox_state (state,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='权威事务内写出的可重放领域事件';

-- audit_event：字段、数值枚举和索引见下方中文注释。
CREATE TABLE audit_event (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  actor_id VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '访问或操作主体',
  action_code VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '操作代码',
  resource_type VARCHAR(32) COLLATE utf8mb4_bin NOT NULL COMMENT '资源类别',
  resource_id BIGINT NOT NULL COMMENT '资源ID',
  scope_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '访问授权范围',
  request_id VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '请求追踪ID',
  summary_json JSON NOT NULL COMMENT '字段路径、版本与结论；不存简历或联系明文',
  occurred_at DATETIME(3) NOT NULL COMMENT '实际事件时间UTC',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  KEY idx_audit_resource (scope_key,resource_type,resource_id,occurred_at,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='个人数据访问、决定和管理操作审计';

-- request_dedup：字段、数值枚举和索引见下方中文注释。
CREATE TABLE request_dedup (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '自增主键',
  caller_id VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '调用主体',
  command_type VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '命令类别',
  request_id VARCHAR(128) COLLATE utf8mb4_bin NOT NULL COMMENT '调用方幂等键',
  request_sha256 CHAR(64) NOT NULL COMMENT '规范请求摘要',
  state TINYINT NOT NULL COMMENT '枚举：1-运行中；2-成功；3-失败',
  result_ref VARCHAR(512) NULL COMMENT '结果资源ID引用；不缓存敏感响应',
  created_by VARCHAR(64) NOT NULL COMMENT '创建人或系统主体',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间UTC',
  updated_by VARCHAR(64) NOT NULL COMMENT '更新人或系统主体',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间UTC',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记：0-未删除；1-已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_request_dedup (caller_id,command_type,request_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='前端写命令的通用幂等结果登记';
