SET NAMES utf8mb4;

ALTER TABLE recommend_window_item
  ADD COLUMN recall_score DOUBLE NOT NULL DEFAULT 0 COMMENT '本窗口复核有效的召回融合分，仅用于同分排序，未命中或历史未记录为 0',
  ALGORITHM=INSTANT;
