ALTER TABLE parse_snapshot
  ADD COLUMN parse_duration_ms INT UNSIGNED NULL COMMENT '简历本次解析与映射耗时（毫秒），扣除文件上传和清理，NULL 未采集',
  ADD COLUMN parse_total_tokens BIGINT UNSIGNED NULL COMMENT '简历本次解析与映射的输入输出 Token 总量，0 无模型调用，NULL 未知';
