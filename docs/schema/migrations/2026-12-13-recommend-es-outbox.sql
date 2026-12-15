-- 推荐索引事务变更队列，MySQL 8.0.29 以上（支持 CREATE TRIGGER IF NOT EXISTS）。
-- 在 1 至 6 号基准 DDL 及 kb_skill_source 之后执行。可重入，不修改历史业务记录。
-- 应使用具备 ALTER、INDEX、TRIGGER 权限的部署账号，执行器需能读取触发器元数据。
-- 先安装，随后运行 python -m tools.sync_recommendation_es --rebuild。
-- 每个源库绑定一组主推荐索引。触发器不完整或不可见时定时任务回到原全量对照。
SET @rec_previous_lock_wait = @@SESSION.lock_wait_timeout;
SET SESSION lock_wait_timeout = 5;

CREATE TABLE IF NOT EXISTS sys_recommendation_change (
  domain VARCHAR(8) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'job 或 talent',
  subject_id BIGINT NOT NULL COMMENT '来源业务对象',
  revision BIGINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '同一对象未消费的变更代次',
  urgent TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '优先复核撤回或失效',
  due_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '最早处理时间',
  PRIMARY KEY (domain,subject_id),
  KEY idx_rec_due (domain,urgent,due_at,subject_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='与业务写入同事务合并变更，按代次确认';

CREATE TABLE IF NOT EXISTS sys_recommendation_cursor (
  domain VARCHAR(8) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'job 或 talent',
  namespace VARCHAR(160) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '单一消费者的 ES 岗位别名',
  last_id BIGINT NOT NULL COMMENT '已对账的最大主键',
  epoch CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '词库、倒排及向量版本摘要',
  due_at DATETIME(6) NOT NULL COMMENT '下次分区对账时间',
  PRIMARY KEY (domain)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='有界补偿扫描位置';

-- 将原词项和向量交付的待处理谓词转为索引范围。在线 DDL 不支持时直接失败，不降级为表复制。
SET @rec_ddl = IF(EXISTS(
  SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE()
  AND table_name='sys_talent_search_refresh' AND column_name='rec_lexical_due'
), 'DO 0', 'ALTER TABLE sys_talent_search_refresh ADD COLUMN rec_lexical_due DATETIME(3)
  GENERATED ALWAYS AS (IF(generation > applied_generation, COALESCE(retry_at, ''1000-01-01 00:00:00''), NULL)) VIRTUAL,
  ALGORITHM=INPLACE, LOCK=NONE');
PREPARE rec_stmt FROM @rec_ddl;
EXECUTE rec_stmt;
DEALLOCATE PREPARE rec_stmt;

SET @rec_ddl = IF(EXISTS(
  SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE()
  AND table_name='sys_talent_search_refresh' AND index_name='idx_rec_lexical_due'
), 'DO 0', 'ALTER TABLE sys_talent_search_refresh ADD INDEX idx_rec_lexical_due (rec_lexical_due, talent_id), ALGORITHM=INPLACE, LOCK=NONE');
PREPARE rec_stmt FROM @rec_ddl;
EXECUTE rec_stmt;
DEALLOCATE PREPARE rec_stmt;

SET @rec_ddl = IF(EXISTS(
  SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE()
  AND table_name='sys_talent_search_refresh' AND column_name='rec_vector_due'
), 'DO 0', 'ALTER TABLE sys_talent_search_refresh ADD COLUMN rec_vector_due DATETIME(3)
  GENERATED ALWAYS AS (IF(generation > vector_applied_generation, COALESCE(vector_retry_at, ''1000-01-01 00:00:00''), NULL)) VIRTUAL,
  ALGORITHM=INPLACE, LOCK=NONE');
PREPARE rec_stmt FROM @rec_ddl;
EXECUTE rec_stmt;
DEALLOCATE PREPARE rec_stmt;

SET @rec_ddl = IF(EXISTS(
  SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE()
  AND table_name='sys_talent_search_refresh' AND index_name='idx_rec_vector_due'
), 'DO 0', 'ALTER TABLE sys_talent_search_refresh ADD INDEX idx_rec_vector_due (rec_vector_due, talent_id), ALGORITHM=INPLACE, LOCK=NONE');
PREPARE rec_stmt FROM @rec_ddl;
EXECUTE rec_stmt;
DEALLOCATE PREPARE rec_stmt;

-- 轻量触发器只记录受影响的主键。写入失败或业务事务回滚时，队列和来源一起回滚。
-- 已发布的岗位、画像和采纳来源以业务版本令牌为准，词典正式发布另由 kb_release 触发分区刷新。

CREATE TRIGGER IF NOT EXISTS rec_job_i AFTER INSERT ON job
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('job',NEW.id,IF(NEW.is_deleted<>0,1,0))
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,IF(NEW.is_deleted<>0,1,0)), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_job_u AFTER UPDATE ON job
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('job',NEW.id,IF(NEW.is_deleted<>0,1,0))
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,IF(NEW.is_deleted<>0,1,0)), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_job_d AFTER DELETE ON job
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('job',OLD.id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_job_basic_i AFTER INSERT ON job_basic
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('job',NEW.job_id,IF(NEW.status<>2,1,0))
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,IF(NEW.status<>2,1,0)), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_job_basic_u AFTER UPDATE ON job_basic
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('job',OLD.job_id,IF(NEW.status<>2,1,0)), ('job',NEW.job_id,IF(NEW.status<>2,1,0))
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,IF(NEW.status<>2,1,0)), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_job_basic_d AFTER DELETE ON job_basic
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('job',OLD.job_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_job_portrait_i AFTER INSERT ON job_portrait
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('job',NEW.job_id,0)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,0), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_job_portrait_u AFTER UPDATE ON job_portrait
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('job',OLD.job_id,0), ('job',NEW.job_id,0)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,0), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_job_portrait_d AFTER DELETE ON job_portrait
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('job',OLD.job_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_i AFTER INSERT ON talent
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',NEW.id,IF(NEW.is_deleted<>0 OR NEW.do_not_contact<>0 OR NEW.state<>1 OR NEW.job_search_status=3,1,0))
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,IF(NEW.is_deleted<>0 OR NEW.do_not_contact<>0 OR NEW.state<>1 OR NEW.job_search_status=3,1,0)), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_u AFTER UPDATE ON talent
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',NEW.id,IF(NEW.is_deleted<>0 OR NEW.do_not_contact<>0 OR NEW.state<>1 OR NEW.job_search_status=3,1,0))
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,IF(NEW.is_deleted<>0 OR NEW.do_not_contact<>0 OR NEW.state<>1 OR NEW.job_search_status=3,1,0)), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_d AFTER DELETE ON talent
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',OLD.id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_resume_i AFTER INSERT ON talent_resume
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',NEW.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_resume_u AFTER UPDATE ON talent_resume
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',OLD.talent_id,1), ('talent',NEW.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_resume_d AFTER DELETE ON talent_resume
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',OLD.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_contact_preference_i AFTER INSERT ON talent_contact_preference
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',NEW.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_contact_preference_u AFTER UPDATE ON talent_contact_preference
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',OLD.talent_id,1), ('talent',NEW.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_contact_preference_d AFTER DELETE ON talent_contact_preference
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',OLD.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_portrait_i AFTER INSERT ON talent_portrait
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',NEW.talent_id,IF(NEW.is_deleted<>0 OR NEW.state<>2,1,0))
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,IF(NEW.is_deleted<>0 OR NEW.state<>2,1,0)), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_portrait_u AFTER UPDATE ON talent_portrait
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',OLD.talent_id,IF(NEW.is_deleted<>0 OR NEW.state<>2,1,0)), ('talent',NEW.talent_id,IF(NEW.is_deleted<>0 OR NEW.state<>2,1,0))
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,IF(NEW.is_deleted<>0 OR NEW.state<>2,1,0)), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_portrait_d AFTER DELETE ON talent_portrait
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',OLD.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_portrait_supplement_i AFTER INSERT ON talent_portrait_supplement
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',NEW.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_portrait_supplement_u AFTER UPDATE ON talent_portrait_supplement
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',OLD.talent_id,1), ('talent',NEW.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_talent_portrait_supplement_d AFTER DELETE ON talent_portrait_supplement
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',OLD.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_sys_talent_search_refresh_i AFTER INSERT ON sys_talent_search_refresh
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',NEW.talent_id,0)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,0), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_sys_talent_search_refresh_u AFTER UPDATE ON sys_talent_search_refresh
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',NEW.talent_id,0)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,0), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_sys_talent_search_refresh_d AFTER DELETE ON sys_talent_search_refresh
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES ('talent',OLD.talent_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_kb_skill_source_i AFTER INSERT ON kb_skill_source
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES (NEW.subject_type,NEW.subject_id,0)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,0), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_kb_skill_source_u AFTER UPDATE ON kb_skill_source
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES (OLD.subject_type,OLD.subject_id,0), (NEW.subject_type,NEW.subject_id,0)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,0), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_kb_skill_source_d AFTER DELETE ON kb_skill_source
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  VALUES (OLD.subject_type,OLD.subject_id,1)
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_resume_u AFTER UPDATE ON resume
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  SELECT 'talent',talent_id,1 FROM talent_resume WHERE resume_id=NEW.id AND is_deleted=0
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_resume_d AFTER DELETE ON resume
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  SELECT 'talent',talent_id,1 FROM talent_resume WHERE resume_id=OLD.id AND is_deleted=0
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_resume_archive_state_u AFTER UPDATE ON resume_archive_state
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  SELECT 'talent',talent_id,1 FROM talent_resume WHERE resume_id=NEW.resume_id AND is_deleted=0
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_resume_archive_state_d AFTER DELETE ON resume_archive_state
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  SELECT 'talent',talent_id,1 FROM talent_resume WHERE resume_id=OLD.resume_id AND is_deleted=0
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_kb_skill_u AFTER UPDATE ON kb_skill
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  SELECT subject_type,subject_id,0 FROM kb_skill_source WHERE concept_code=OLD.concept_code
    AND (NOT (OLD.state<=>NEW.state) OR NOT (OLD.is_deleted<=>NEW.is_deleted) OR NOT (OLD.concept_name<=>NEW.concept_name)
      OR NOT (OLD.aliases<=>NEW.aliases) OR NOT (OLD.skill_kind<=>NEW.skill_kind))
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,0), due_at=CURRENT_TIMESTAMP(6);

CREATE TRIGGER IF NOT EXISTS rec_kb_skill_d AFTER DELETE ON kb_skill
FOR EACH ROW INSERT INTO sys_recommendation_change (domain,subject_id,urgent)
  SELECT subject_type,subject_id,0 FROM kb_skill_source WHERE concept_code=OLD.concept_code
  ON DUPLICATE KEY UPDATE revision=revision+1, urgent=GREATEST(urgent,1), due_at=CURRENT_TIMESTAMP(6);

SET SESSION lock_wait_timeout = @rec_previous_lock_wait;
