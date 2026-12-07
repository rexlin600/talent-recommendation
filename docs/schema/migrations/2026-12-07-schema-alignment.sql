-- 选择已完成岗位当前档案及画像校准迁移的业务库后执行。
-- 同步字段和表说明，并统一历史库的 CHECK 名称。
SET NAMES utf8mb4;

ALTER TABLE job
  MODIFY COLUMN facts_token INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '结构化事实变更令牌，用于拒绝过期画像和推荐计算',
  MODIFY COLUMN id BIGINT NOT NULL AUTO_INCREMENT COMMENT '岗位主键',
  MODIFY COLUMN valid_until DATETIME(3) NULL COMMENT '岗位事实有效截止时间';

ALTER TABLE job_basic
  COMMENT = '岗位基本信息、用工方式与招聘计划',
  MODIFY COLUMN job_category_path JSON NULL COMMENT '岗位类型层级路径，字符串数组',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID',
  MODIFY COLUMN job_notes TEXT NULL COMMENT '其他岗位备注',
  MODIFY COLUMN keywords JSON NULL COMMENT '岗位关键词，字符串数组',
  MODIFY COLUMN planned_headcount INT UNSIGNED NULL COMMENT '计划招聘人数',
  MODIFY COLUMN position_coefficient DECIMAL(8,4) NULL COMMENT '岗位系数',
  MODIFY COLUMN source_job_no VARCHAR(128) COLLATE utf8mb4_bin NULL COMMENT '来源岗位编号',
  MODIFY COLUMN title VARCHAR(192) NULL COMMENT '岗位名称',
  MODIFY COLUMN title_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT '标准岗位编码';

ALTER TABLE job_client
  COMMENT = '原始岗位事实的客户与发布信息',
  MODIFY COLUMN introduction TEXT NULL COMMENT '岗位介绍',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE job_compensation
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE job_compensation_item
  COMMENT = '原始岗位事实的薪资组成与福利',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID，对应 job_compensation.job_id';

ALTER TABLE job_duty
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE job_employment_plan
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE job_employment_stage
  COMMENT = '原始岗位事实的试用、试岗与培训条件',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID，对应 job_employment_plan.job_id';

ALTER TABLE job_interview
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE job_interview_round
  COMMENT = '原始岗位事实的面试轮次',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID，对应 job_interview.job_id';

ALTER TABLE job_onboarding
  COMMENT = '原始岗位事实的入职条件与材料',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE job_parse_snapshot
  MODIFY COLUMN id BIGINT NOT NULL AUTO_INCREMENT COMMENT '单份岗位解析快照主键',
  MODIFY COLUMN input_id BIGINT NOT NULL COMMENT '同一份岗位输入的稳定编号',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '岗位 ID',
  MODIFY COLUMN parser_version VARCHAR(64) NOT NULL COMMENT '岗位原文抽取或映射规则版本';

ALTER TABLE job_parse_task
  COMMENT = '岗位解析批次任务';

ALTER TABLE job_portrait_build
  MODIFY COLUMN id BIGINT NOT NULL AUTO_INCREMENT COMMENT '画像构建 ID',
  MODIFY COLUMN state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '画像构建状态 1 排队、2 推理中、3 可用、4 失败、5 已替代';

ALTER TABLE job_portrait_condition
  COMMENT = '岗位画像条件、人才召回信号与事实证据',
  MODIFY COLUMN enabled TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '条件启用状态 0 已停用、1 启用',
  MODIFY COLUMN priority TINYINT UNSIGNED NOT NULL DEFAULT 2 COMMENT '优先级 1 补充、2 常规、3 高';

ALTER TABLE job_profile
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '岗位 ID，每岗一条';

ALTER TABLE job_qualification
  COMMENT = '原始岗位事实的补充任职条件',
  MODIFY COLUMN education_level_min TINYINT UNSIGNED NULL COMMENT '最低学历层次 1 高中、2 大专、3 本科、4 硕士、5 博士',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE job_recruiting
  COMMENT = '岗位招聘执行状态与当前缺口',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE job_recruiting_contact
  COMMENT = '原始岗位事实的招聘联系人',
  MODIFY COLUMN interview_round_no SMALLINT UNSIGNED NULL COMMENT '同一岗位面试轮次，关联 job_interview_round.round_no',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE job_requirement
  COMMENT = '原始岗位资料明示或人工登记的结构化要求',
  MODIFY COLUMN evidence_origin TINYINT UNSIGNED NOT NULL COMMENT '证据来源 1 JD 明示、2 招聘方补充或确认、3 模型建议（历史）',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID，对应 job_qualification.job_id';

ALTER TABLE job_work_address
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE job_work_location
  COMMENT = '原始岗位事实的工作地点',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID，对应 job_work_address.job_id';

ALTER TABLE job_work_schedule
  COMMENT = '原始岗位事实的工作时间和休息安排',
  MODIFY COLUMN job_id BIGINT NOT NULL COMMENT '所属岗位 ID';

ALTER TABLE kb_mapping_occurrence
  MODIFY COLUMN catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
      COMMENT '词库类型，school 院校、major 专业、company 企业、position 职位、industry 行业、function 职能、skill 技能、language 语言、certificate 证书资质、ethnicity 民族、region 地区',
  MODIFY COLUMN path VARCHAR(128) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '字段映射路径，semantic. 前缀用于兼容历史候选记录',
  MODIFY COLUMN source_field VARCHAR(128) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '原值字段路径或来源经历表、行及证据字段',
  MODIFY COLUMN subject_type VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
      COMMENT '业务对象类型，resume 简历、talent 人才画像';

ALTER TABLE kb_mapping_review
  MODIFY COLUMN catalog VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
      COMMENT '词库类型，school 院校、major 专业、company 企业、position 职位、industry 行业、function 职能、skill 技能、language 语言、certificate 证书资质、ethnicity 民族、region 地区',
  MODIFY COLUMN subject_type VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
      COMMENT '业务对象类型，resume 简历、talent 人才画像';

ALTER TABLE recommend_window
  COMMENT = '固定岗位档案和岗位画像版本的推荐窗口、资格扫描游标',
  MODIFY COLUMN replacement_window_id BIGINT NULL COMMENT '同一档案按新生效画像重算的推荐窗口 ID';

ALTER TABLE recommend_window_item
  MODIFY COLUMN decision VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
      COMMENT '资格核验 eligible 已通过、unknown 待核验、excluded 不符合';

ALTER TABLE resume
  MODIFY COLUMN platform_code SMALLINT UNSIGNED NOT NULL DEFAULT 500
      COMMENT '来源平台 201 BOSS直聘、202 智联招聘、203 58同城、204 鱼泡网、205 拉勾网、206 猎聘、207 前程无忧、208 赶集网、300 小红书、301 快手、302 抖音、303 微信公众号、304 微博、305 知乎、500 其他（含手动导入或未知）',
  MODIFY COLUMN portrait_knowledge_snapshot JSON NULL COMMENT '当前档案的词库依据、确定性引用及可用原文证据',
  MODIFY COLUMN status TINYINT UNSIGNED NOT NULL DEFAULT 1
      COMMENT '简历状态 1 待解析、2 解析中、3 已入库、4 解析失败、5 待复核、6 无效',
  MODIFY COLUMN structured_content JSON NULL COMMENT '没有文件原件时的加密结构化来源，用于解析与重放';

ALTER TABLE resume_basic
  MODIFY COLUMN current_location VARCHAR(128) NULL COMMENT '地区知识库标准名称',
  MODIFY COLUMN ethnicity VARCHAR(64) NULL COMMENT '民族知识库标准名称',
  MODIFY COLUMN work_start_month TINYINT UNSIGNED NULL COMMENT '首次工作月份 缺失时取1月';

ALTER TABLE resume_education
  MODIFY COLUMN major_concept_code CHAR(8) COLLATE utf8mb4_bin NULL COMMENT 'kb_major.major_code 标准专业编码';

ALTER TABLE resume_intent
  MODIFY COLUMN expected_city VARCHAR(128) NULL COMMENT '期望城市对应的地区知识库标准名称';

ALTER TABLE resume_parse_snapshot
  MODIFY COLUMN parsed_json JSON NULL COMMENT '结构化映射结果，含明示档案字段及逐字段证据';

ALTER TABLE sys_talent_search_refresh
  MODIFY COLUMN applied_generation BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '词法索引已应用的代次';

ALTER TABLE talent
  COMMENT = '人才主档与业务状态';

ALTER TABLE talent_job_match
  COMMENT = '岗位与人才的推荐匹配结果';

ALTER TABLE talent_profile
  COMMENT = '人才当前画像发布版与规则指标',
  MODIFY COLUMN published_resume_id BIGINT COMMENT '已发布画像采用的主简历 ID';

ALTER TABLE talent_profile_finding
  MODIFY COLUMN review_status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '人工复核状态 0 未复核',
  MODIFY COLUMN verdict VARCHAR(24) CHARACTER SET ascii COLLATE ascii_bin
      COMMENT '随结论类型记录风险判定、风险规则键或待核实标记';

ALTER TABLE talent_profile_signal
  MODIFY COLUMN publish_status VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL
      COMMENT '信号发布状态 published 已发布、context 上下文';

-- 历史归档可能保留最初的约束名。现行约束使用 ck_current_job_ 前缀。
DROP PROCEDURE IF EXISTS align_legacy_job_check;
DELIMITER $$
CREATE PROCEDURE align_legacy_job_check(
  IN target_table VARCHAR(64), IN legacy_name VARCHAR(64),
  IN previous_name VARCHAR(64), IN current_name VARCHAR(64), IN check_expression TEXT
)
BEGIN
  DECLARE existing_name VARCHAR(64);
  SELECT MAX(CONSTRAINT_NAME) INTO existing_name
  FROM information_schema.TABLE_CONSTRAINTS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = target_table
    AND CONSTRAINT_NAME IN (legacy_name, previous_name) AND CONSTRAINT_TYPE = 'CHECK';

  IF existing_name IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM information_schema.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = target_table
      AND CONSTRAINT_NAME = current_name AND CONSTRAINT_TYPE = 'CHECK'
  ) THEN
    SET @align_check_ddl = CONCAT(
      'ALTER TABLE `', target_table, '` DROP CHECK `', existing_name,
      '`, ADD CONSTRAINT `', current_name, '` CHECK (', check_expression, ')'
    );
    PREPARE align_check_ddl FROM @align_check_ddl;
    EXECUTE align_check_ddl;
    DEALLOCATE PREPARE align_check_ddl;
  END IF;
END$$
DELIMITER ;

CALL align_legacy_job_check('job_basic', 'ck_chapter_basic_employment_type',
  'ck_job_basic_employment_type', 'ck_current_job_basic_employment_type', 'employment_type IN (1, 2, 3, 4)');
CALL align_legacy_job_check('job_basic', 'ck_chapter_basic_performance_coefficient',
  'ck_job_basic_performance_coefficient', 'ck_current_job_basic_performance_coefficient', 'performance_coefficient >= 0');
CALL align_legacy_job_check('job_basic', 'ck_chapter_basic_position_coefficient',
  'ck_job_basic_position_coefficient', 'ck_current_job_basic_position_coefficient', 'position_coefficient >= 0');
CALL align_legacy_job_check('job_basic', 'ck_chapter_basic_recruitment_purpose',
  'ck_job_basic_recruitment_purpose', 'ck_current_job_basic_recruitment_purpose', 'recruitment_purpose IN (1, 2)');
CALL align_legacy_job_check('job_basic', 'ck_chapter_basic_urgency',
  'ck_job_basic_urgency', 'ck_current_job_basic_urgency', 'urgency IN (1, 2, 3)');
CALL align_legacy_job_check('job_basic', 'ck_chapter_basic_work_mode',
  'ck_job_basic_work_mode', 'ck_current_job_basic_work_mode', 'work_mode IN (1, 2, 3)');
CALL align_legacy_job_check('job_basic', 'ck_chapter_basic_category_path',
  'ck_job_basic_category_path', 'ck_current_job_basic_category_path', 'JSON_TYPE(job_category_path) = ''ARRAY''');
CALL align_legacy_job_check('job_basic', 'ck_chapter_basic_keywords',
  'ck_job_basic_keywords', 'ck_current_job_basic_keywords', 'JSON_TYPE(keywords) = ''ARRAY''');
CALL align_legacy_job_check('job_client', 'job_client_chk_1',
  'ck_job_client_display_customer', 'ck_current_job_client_display_customer', 'display_customer_name IN (0, 1)');
CALL align_legacy_job_check('job_client', 'job_client_chk_2',
  'ck_job_client_public_display', 'ck_current_job_client_public_display', 'public_display IN (0, 1)');
CALL align_legacy_job_check('job_compensation_item', 'job_compensation_item_chk_1',
  'ck_job_compensation_item_code', 'ck_current_job_compensation_item_code', 'item_code IN (101, 102, 103, 104, 105, 199, 201, 202, 203, 204, 205, 206, 207, 299)');
CALL align_legacy_job_check('job_employment_stage', 'job_employment_stage_chk_1',
  'ck_job_employment_stage_duration', 'ck_current_job_employment_stage_duration', '(duration_value IS NULL AND duration_unit IS NULL) OR (duration_value IS NOT NULL AND duration_unit IS NOT NULL AND duration_value > 0)');
CALL align_legacy_job_check('job_employment_stage', 'job_employment_stage_chk_4',
  'ck_job_employment_stage_training', 'ck_current_job_employment_stage_training', 'off_job_training IS NULL OR (stage_type = 3 AND off_job_training IN (0, 1))');
CALL align_legacy_job_check('job_employment_stage', 'job_employment_stage_chk_2',
  'ck_job_employment_stage_duration_unit', 'ck_current_job_employment_stage_duration_unit', 'duration_unit IN (1, 2, 3, 4)');
CALL align_legacy_job_check('job_employment_stage', 'job_employment_stage_chk_3',
  'ck_job_employment_stage_pay_policy', 'ck_current_job_employment_stage_pay_policy', 'pay_policy IN (1, 2, 3)');
CALL align_legacy_job_check('job_employment_stage', 'job_employment_stage_chk_5',
  'ck_job_employment_stage_type', 'ck_current_job_employment_stage_type', 'stage_type IN (1, 2, 3)');
CALL align_legacy_job_check('job_interview_round', 'job_interview_round_chk_1',
  'ck_job_interview_round_mode', 'ck_current_job_interview_round_mode', 'mode IN (1, 2, 3)');
CALL align_legacy_job_check('job_interview_round', 'job_interview_round_chk_2',
  'ck_job_interview_round_no', 'ck_current_job_interview_round_no', 'round_no > 0');
CALL align_legacy_job_check('job_onboarding', 'job_onboarding_chk_1',
  'ck_job_onboarding_need_offer', 'ck_current_job_onboarding_need_offer', 'need_offer IN (0, 1)');
CALL align_legacy_job_check('job_parse_snapshot', 'job_parse_snapshot_chk_2',
  'ck_job_parse_snapshot_quality', 'ck_current_job_parse_snapshot_quality', 'quality_status IN (1, 2, 3)');
CALL align_legacy_job_check('job_parse_snapshot', 'job_parse_snapshot_chk_3',
  'ck_job_parse_snapshot_status', 'ck_current_job_parse_snapshot_status', 'status IN (1, 2, 3, 4, 5)');
CALL align_legacy_job_check('job_portrait_build', 'job_portrait_build_chk_1',
  'ck_job_portrait_build_state', 'ck_current_job_portrait_build_state', 'state IN (1, 2, 3, 4, 5)');
CALL align_legacy_job_check('job_portrait_condition', 'job_portrait_condition_chk_3',
  'ck_job_portrait_condition_hard', 'ck_current_job_portrait_condition_hard', 'tier <> _ascii''hard'' OR basis = _ascii''explicit''');
CALL align_legacy_job_check('job_portrait_condition', 'job_portrait_condition_chk_1',
  'ck_job_portrait_condition_basis', 'ck_current_job_portrait_condition_basis', 'basis IN (_ascii''explicit'', _ascii''inferred'')');
CALL align_legacy_job_check('job_portrait_condition', 'job_portrait_condition_chk_4',
  'ck_job_portrait_condition_range', 'ck_current_job_portrait_condition_range', 'min_value <= max_value');
CALL align_legacy_job_check('job_portrait_condition', 'job_portrait_condition_chk_5',
  'ck_job_portrait_condition_tier', 'ck_current_job_portrait_condition_tier', 'tier IN (_ascii''hard'', _ascii''required'', _ascii''requirement'', _ascii''preferred'', _ascii''bonus'')');
CALL align_legacy_job_check('job_qualification', 'job_qualification_chk_1',
  'ck_job_qualification_fresh_graduates', 'ck_current_job_qualification_fresh_graduates', 'accepts_fresh_graduates IN (0, 1, 2)');
CALL align_legacy_job_check('job_qualification', 'job_qualification_chk_2',
  'ck_job_qualification_interns', 'ck_current_job_qualification_interns', 'accepts_interns IN (0, 1, 2)');
CALL align_legacy_job_check('job_qualification', 'job_qualification_chk_3',
  'ck_job_qualification_self_study', 'ck_current_job_qualification_self_study', 'accepts_self_study IN (0, 1, 2)');
CALL align_legacy_job_check('job_recruiting', 'ck_chapter_recruiting_status',
  'ck_job_recruiting_status', 'ck_current_job_recruiting_status', 'status IN (1, 2, 3, 4, 5)');
CALL align_legacy_job_check('job_recruiting_contact', 'job_recruiting_contact_chk_2',
  'ck_job_recruiting_contact_type', 'ck_current_job_recruiting_contact_type', 'contact_type IN (1, 2, 3)');
CALL align_legacy_job_check('job_recruiting_contact', 'job_recruiting_contact_chk_1',
  'ck_job_recruiting_contact_round', 'ck_current_job_recruiting_contact_round', 'interview_round_no > 0');
CALL align_legacy_job_check('job_work_schedule', 'job_work_schedule_chk_1',
  'ck_job_work_schedule_end', 'ck_current_job_work_schedule_end_time', 'TIME_TO_SEC(end_time) >= 0 AND TIME_TO_SEC(end_time) < 86400');
CALL align_legacy_job_check('job_work_schedule', 'ck_current_job_work_schedule_end', NULL,
  'ck_current_job_work_schedule_end_time', 'TIME_TO_SEC(end_time) >= 0 AND TIME_TO_SEC(end_time) < 86400');
CALL align_legacy_job_check('job_work_schedule', 'job_work_schedule_chk_2',
  'ck_job_work_schedule_start', 'ck_current_job_work_schedule_start_time', 'TIME_TO_SEC(start_time) >= 0 AND TIME_TO_SEC(start_time) < 86400');
CALL align_legacy_job_check('job_work_schedule', 'ck_current_job_work_schedule_start', NULL,
  'ck_current_job_work_schedule_start_time', 'TIME_TO_SEC(start_time) >= 0 AND TIME_TO_SEC(start_time) < 86400');
CALL align_legacy_job_check('job_portrait_condition', 'ck_job_portrait_condition_evidence',
  NULL, 'ck_job_portrait_calibration_evidence', 'JSON_TYPE(evidence) = ''ARRAY'' AND (JSON_LENGTH(evidence) > 0 OR adjustment IS NOT NULL)');
DROP PROCEDURE align_legacy_job_check;
