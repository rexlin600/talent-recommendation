-- 推荐域表结构参考，适用于 MySQL 8.0 / PolarDB MySQL 8.0 兼容库。
-- 审计时间和应用连接统一使用东八区（UTC+08:00）。逻辑删除时将 is_deleted 更新为该行 ID。
-- 应用在写入事务中校验岗位、人才、匹配结果的归属及数据范围。
-- 以岗找人工作台：左栏项目沿用岗位域 job.id，并非独立的项目表。
-- 招聘状态在 job.status；可用画像在 job_portrait；两者的 DDL 见 3. schema_job.sql。
-- 项目列表只查询窗口，不在每次选岗时创建窗口；右栏经岗位 ID 与事实令牌恢复未替代窗口。
-- 连接时选择目标业务库。

-- 由岗位事实与画像变更令牌、人才画像和匹配模型标识一条有效结果。
-- 推荐结果首次对使用方可见时填写 first_recommended_at 同一结果再次提供时沿用首次时间。
-- 人工评价针对该条岗位与人才匹配结果。修订反馈时一并更新结论、说明、评价人和时间。
-- 本域存放匹配结果、窗口席位、核验快照与反馈；不改写人才或岗位事实。

CREATE TABLE `recommend_match` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `job_id` bigint NOT NULL COMMENT '岗位 ID',
  `talent_id` bigint NOT NULL COMMENT '人才 ID',
  `job_facts_token` int unsigned NOT NULL COMMENT '岗位事实变更令牌',
  `job_portrait_token` varchar(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '' COMMENT '匹配时的岗位画像变更令牌，空值表示早期记录',
  `profile_version` int unsigned NOT NULL COMMENT '人才画像版本',
  `model_version` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '匹配规则或模型版本',
  `facet_version` int unsigned DEFAULT NULL COMMENT '生成或匹配时使用的字段字典版本',
  `lexicon_version` int unsigned DEFAULT NULL COMMENT '生成或匹配时使用的知识词库版本',
  `assessed_on` date DEFAULT NULL COMMENT '本次核验日期，作为时效类条件的判断基准',
  `score` decimal(6,3) NOT NULL COMMENT '综合得分',
  `score_detail` json DEFAULT NULL COMMENT '分项得分',
  `reason_summary` varchar(1000) DEFAULT NULL COMMENT '推荐理由',
  `status` tinyint unsigned NOT NULL DEFAULT '1' COMMENT '推荐状态 1 待查看、2 已查看、3 已采纳、4 已忽略、5 已过期',
  `first_recommended_at` datetime(3) DEFAULT NULL COMMENT '首次推荐时间',
  `fit_verdict` tinyint unsigned DEFAULT NULL COMMENT '人工匹配评价 1 匹配、2 不匹配、3 信息不足、NULL 尚未评价',
  `feedback_reason` varchar(500) DEFAULT NULL COMMENT '评价依据',
  `reviewed_by` varchar(64) DEFAULT NULL COMMENT '评价人',
  `reviewed_at` datetime(3) DEFAULT NULL COMMENT '评价时间',
  `created_by` varchar(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_by` varchar(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  `is_deleted` bigint unsigned NOT NULL DEFAULT '0' COMMENT '删除标记 0 未删除、正整数 已删除',
  `calc_key` binary(32) DEFAULT NULL COMMENT '人岗、证据、核实、策略版本和适用时间的唯一摘要',
  `calc_slot` binary(32) GENERATED ALWAYS AS (coalesce(calc_key,unhex(repeat('00',32)))) STORED COMMENT '区分旧版全零键和新版计算结果的兼容键',
  `check_digest` binary(32) DEFAULT NULL COMMENT '不含分值的人岗核实结果版本摘要',
  `policy_version` bigint DEFAULT NULL COMMENT '当前评分策略版本',
  `valid_until` datetime(3) DEFAULT NULL COMMENT '人岗核实结论最早复核时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_rec_match_calc` (`calc_key`),
  KEY `idx_rec_match_check` (`job_id`,`talent_id`,`check_digest`),
  UNIQUE KEY `uk_talent_job_match` (`job_id`,`talent_id`,`job_facts_token`,`job_portrait_token`,`profile_version`,`model_version`,`facet_version`,`lexicon_version`,`assessed_on`,`is_deleted`,`calc_slot`),
  KEY `idx_talent_job_match_rank` (`job_id`,`is_deleted`,`job_facts_token`,`status`,`score`,`id`),
  KEY `idx_talent_job_match_talent` (`talent_id`,`is_deleted`,`status`),
  KEY `idx_talent_job_match_recommended` (`first_recommended_at`,`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位与人才的推荐匹配结果';

CREATE TABLE `recommend_window` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `job_id` bigint NOT NULL COMMENT '招聘中项目对应的岗位档案 job.id',
  `job_title` varchar(192) DEFAULT NULL COMMENT '创建窗口时的岗位名称，历史回看使用',
  `job_facts_token` int unsigned NOT NULL COMMENT '创建窗口时的岗位事实版本，不跨版本恢复窗口',
  `job_portrait_token` varchar(32) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '' COMMENT '打开窗口时的岗位画像变更令牌，空值表示早期窗口',
  `replacement_window_id` bigint DEFAULT NULL COMMENT '重算后的窗口 ID，NULL 表示尚未被替代',
  `model_version` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '窗口采用的匹配规则版本，版本变化时另建替代窗口',
  `facet_version` int unsigned DEFAULT NULL COMMENT '生成或匹配时使用的字段字典版本',
  `lexicon_version` int unsigned DEFAULT NULL COMMENT '生成或匹配时使用的知识词库版本',
  `assessed_on` date DEFAULT NULL COMMENT '本次核验日期，作为时效类条件的判断基准',
  `upper_talent_id` bigint NOT NULL COMMENT '创建窗口时确定的候选人才 ID 扫描上界',
  `after_talent_id` bigint NOT NULL DEFAULT '0' COMMENT '候选池已扫过的最后一个人才 ID',
  `scan_complete` tinyint unsigned NOT NULL DEFAULT '0' COMMENT '基础候选池扫描状态：0 未完成、1 已完成',
  `window_size` smallint unsigned NOT NULL COMMENT '该窗口正式席位上限，满席时不补位',
  `created_by` varchar(64) NOT NULL DEFAULT '9527' COMMENT '创建人标识',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_by` varchar(64) NOT NULL DEFAULT '9527' COMMENT '最后更新人标识',
  `updated_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '最后更新时间',
  `is_deleted` bigint unsigned NOT NULL DEFAULT '0' COMMENT '逻辑删除标记：0 未删除，非 0 已删除',
  `scope_hash` binary(32) DEFAULT NULL COMMENT '授权数据范围摘要',
  `request_key` varchar(96) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL COMMENT '同岗同范围幂等请求编号',
  `batch_key` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL COMMENT '本轮批量刷新编号',
  `target_rev` bigint DEFAULT NULL COMMENT '同岗位递增计算目标修订',
  `run_state` varchar(16) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL COMMENT '计算状态，空值为历史窗口',
  `active_slot` tinyint DEFAULT NULL COMMENT '当前可读窗口为 1，历史或在途为 NULL',
  `lease_until` datetime(3) DEFAULT NULL COMMENT '当前后台领取租约到期时间',
  `lease_epoch` bigint DEFAULT NULL COMMENT '每次领取递增的租约令牌',
  `next_check_at` datetime(3) DEFAULT NULL COMMENT '下次缺额检查或重试时间',
  `valid_until` datetime(3) DEFAULT NULL COMMENT '最早需要重新核实的时间',
  `content_rev` bigint DEFAULT NULL COMMENT '当前可见内容修订',
  `content_digest` binary(32) DEFAULT NULL COMMENT '已发布顺序、分值、关键结论与必要提示的摘要',
  `progress` json DEFAULT NULL COMMENT '目标依赖、检索进度、领取与发布信息',
  `route_stats` json DEFAULT NULL COMMENT '分路、整体漏斗与边界信息',
  `missing_parts` json DEFAULT NULL COMMENT '未完成请求与缺失材料摘要',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_rec_window_request` (`scope_hash`,`job_id`,`request_key`),
  UNIQUE KEY `uk_rec_window_active` (`scope_hash`,`job_id`,`active_slot`),
  KEY `idx_rec_window_due` (`run_state`,`next_check_at`,`id`),
  KEY `idx_rec_window_batch` (`batch_key`,`run_state`),
  KEY `idx_rec_window_target` (`scope_hash`,`job_id`,`target_rev`),
  KEY `idx_recommend_window_job` (`job_id`,`job_facts_token`,`is_deleted`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位推荐窗口、画像变更校验和资格扫描游标';

CREATE TABLE `recommend_window_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `window_id` bigint NOT NULL COMMENT '所属推荐窗口 ID',
  `talent_id` bigint NOT NULL COMMENT '所属人才档案 ID',
  `match_id` bigint DEFAULT NULL COMMENT '关联的人岗匹配结果 ID，旧版未通过的核验记录可为空',
  `profile_version` int unsigned DEFAULT NULL COMMENT '该记录绑定的人才画像版本',
  `decision` varchar(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'eligible 正式、reserve 候补、review 待核、gap 关键不符、excluded 资格排除、incomplete 材料缺件、unknown 历史缺证',
  `position` int unsigned DEFAULT NULL COMMENT '窗口内正式展示席位序号，无席位时为空',
  `recall_score` double NOT NULL DEFAULT '0' COMMENT '旧版融合分，新版固定为 0，不参与排序',
  `full_rank` int unsigned DEFAULT NULL COMMENT '所有符合关键要求的人选的完整名次，含候补',
  `evidence_digest` binary(32) DEFAULT NULL COMMENT '本人已采纳证据、岗位判据与适用期限摘要',
  `route_hits` json DEFAULT NULL COMMENT '同人各路命中、来源定位与路内名次',
  `check_summary` json DEFAULT NULL COMMENT '资格、缺件、待核原因和证据版本',
  PRIMARY KEY (`id`),
  KEY `idx_rec_item_reverse` (`talent_id`,`window_id`),
  KEY `idx_rec_item_reserve` (`window_id`,`decision`,`full_rank`),
  UNIQUE KEY `uk_recommend_window_talent` (`window_id`,`talent_id`),
  UNIQUE KEY `uk_recommend_window_position` (`window_id`,`position`),
  KEY `idx_recommend_window_item_match` (`match_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='推荐窗口的人才去重、匹配结果和可见状态';

CREATE TABLE `recommend_match_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `window_item_id` bigint NOT NULL COMMENT '所属推荐窗口候选条目 ID',
  `requirement_id` bigint NOT NULL COMMENT '关联的岗位条件 ID',
  `facet_code` varchar(48) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL COMMENT '对应的画像字段编码',
  `verdict` varchar(12) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '条件核验结论：supported 满足、partial 部分满足、gap 不满足、unknown 证据不足',
  `qualification` tinyint unsigned NOT NULL COMMENT '是否为硬性资格核验项：0 否、1 是',
  `label` varchar(192) NOT NULL COMMENT '匹配核验时的岗位条件文案快照',
  `result` json NOT NULL COMMENT '逐条匹配结果、人才事实与可追溯证据快照',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_window_requirement` (`window_item_id`,`requirement_id`),
  KEY `idx_match_item_requirement` (`requirement_id`,`verdict`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='通过硬性资格的人才逐条条件证据快照；兼容历史核验快照';

CREATE TABLE `recommend_match_feedback` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键 ID',
  `window_item_id` bigint NOT NULL COMMENT '所属推荐窗口候选条目 ID',
  `request_key` varchar(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '反馈请求幂等键，用于防止重复写入',
  `requirement_id` bigint DEFAULT NULL COMMENT '关联的岗位条件 ID',
  `kind` varchar(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '反馈类型：fit 整体匹配评价、follow_up 后续跟进、mapping 词条映射反馈、calibration 条件校准反馈',
  `verdict` tinyint unsigned DEFAULT NULL COMMENT '整体匹配评价：1 匹配、2 不匹配、3 信息不足；非 fit 逐条反馈必须为 NULL',
  `reason` varchar(500) NOT NULL COMMENT '招聘人员登记的反馈理由',
  `created_by` varchar(64) NOT NULL COMMENT '创建人标识',
  `created_at` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_window_feedback_request` (`window_item_id`,`request_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='逐条招聘反馈与整体验证历史';
