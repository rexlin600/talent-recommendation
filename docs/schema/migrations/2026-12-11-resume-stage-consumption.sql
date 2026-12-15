SET NAMES utf8mb4;

ALTER TABLE parse_snapshot
  ADD COLUMN parse_started_at DATETIME(3) NULL COMMENT '简历解析阶段开始时间，NULL 未执行或未采集',
  ADD COLUMN parse_finished_at DATETIME(3) NULL COMMENT '简历解析阶段结束时间，含失败结束',
  ADD COLUMN mapping_started_at DATETIME(3) NULL COMMENT '简历映射阶段开始时间，NULL 未执行或未采集',
  ADD COLUMN mapping_finished_at DATETIME(3) NULL COMMENT '简历映射阶段结束时间，含失败结束',
  ADD COLUMN parse_token_usage JSON NULL COMMENT '简历解析阶段输入、输出和总 Token，0 无消耗，null 未知',
  ADD COLUMN mapping_token_usage JSON NULL COMMENT '简历映射阶段输入、输出和总 Token，含映射修复，0 无消耗，null 未知';
