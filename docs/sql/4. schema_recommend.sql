-- 推荐域建表脚本，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 在同一新库按文件编号执行建表脚本。
-- 审计时间和应用连接统一使用东八区（UTC+08:00）。逻辑删除时将 is_deleted 更新为该行 ID。
-- 首期 tenant_id 固定为 0。应用在写入事务中校验职位、人才、匹配结果的归属及数据范围。
SET NAMES utf8mb4;
SET time_zone = '+08:00';

-- 每组职位、画像和模型版本保留一条有效结果。排序按招聘中岗位的当前已确认画像版本筛选，并校验人才画像和模型版本。
-- 版本记录用于定位计算依据，完整重算需要对应的历史输入。
-- 推荐结果首次对使用方可见时填写 first_recommended_at，同一结果再次提供时沿用首次时间。
-- 人工评价针对该版本的岗位与人才匹配程度。修订反馈时一并更新结论、说明、评价人和时间。
CREATE TABLE talent_job_match (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  job_id BIGINT NOT NULL COMMENT '关联 job.id',
  talent_id BIGINT NOT NULL COMMENT '关联 talent.id',
  job_version INT UNSIGNED NOT NULL COMMENT '计算时使用的已确认 job_profile.profile_version，与 job_id 共同定位岗位画像',
  profile_version INT UNSIGNED NOT NULL COMMENT '计算时使用的 talent_profile.profile_version',
  model_version VARCHAR(64) COLLATE utf8mb4_bin NOT NULL COMMENT '召回与排序的规则或模型版本',
  score DECIMAL(6,3) NOT NULL COMMENT '综合得分',
  score_detail JSON NULL COMMENT '分项得分，如技能、经验、地点、薪资、学历',
  reason_summary VARCHAR(1000) NULL COMMENT '推荐理由，可引用所用画像证据',
  status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '推荐结果处理状态，1 待查看，2 已查看，3 已采纳，4 已忽略，5 已过期',
  first_recommended_at DATETIME(3) NULL COMMENT '首次正式提供该结果的时间 UTC+08:00，预计算候补为空',
  fit_verdict TINYINT UNSIGNED NULL COMMENT '最近一次人工匹配评价，1 匹配，2 不匹配，3 信息不足，NULL 尚未评价',
  feedback_reason VARCHAR(500) NULL COMMENT '评价依据，如缺少岗位要求的项目经验',
  reviewed_by VARCHAR(64) NULL COMMENT '最近一次评价的操作人',
  reviewed_at DATETIME(3) NULL COMMENT '最近一次评价时间 UTC+08:00',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人或系统账号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间 UTC+08:00',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人或系统账号',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间 UTC+08:00',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 未删除，正整数表示已删除，取该行 ID',
  PRIMARY KEY (id),
  UNIQUE KEY uk_talent_job_match (job_id, talent_id, job_version, profile_version, model_version, is_deleted),
  KEY idx_talent_job_match_rank (job_id, is_deleted, job_version, status, score, id),
  KEY idx_talent_job_match_talent (talent_id, is_deleted, status),
  KEY idx_talent_job_match_recommended (first_recommended_at, is_deleted),
  CONSTRAINT ck_talent_job_match_status CHECK (
    status IN (1, 5) OR (status IN (2, 3, 4) AND first_recommended_at IS NOT NULL)
  ),
  CONSTRAINT ck_talent_job_match_feedback CHECK (
    (fit_verdict IS NULL AND feedback_reason IS NULL AND reviewed_by IS NULL AND reviewed_at IS NULL)
    OR (fit_verdict IS NOT NULL AND fit_verdict IN (1, 2, 3)
        AND first_recommended_at IS NOT NULL
        AND reviewed_by IS NOT NULL AND CHAR_LENGTH(TRIM(reviewed_by)) > 0
        AND reviewed_at IS NOT NULL AND reviewed_at >= first_recommended_at)
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职位与人才的推荐匹配结果';
