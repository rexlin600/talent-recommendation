-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-014 大数据 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 33843 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-014 | 国标等价: GB-65
-- =============================================================
-- BATCH: 行业 BOSS-014 大数据 × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-014、GB-65 | 编码区间 SK012458~SK012458 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012458', '大数据行业技能域', '["数据行业技能"]', 'SKILL', NULL, '["研发/技术","数据/算法"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK012458 大数据行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职能 大数据平台与离线引擎 | 2026-11-29 | 行业码: BOSS-014、GB-65 | 编码区间 SK012459~SK012572 | 来源清单
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: Hadoop 生态/Spark/调度系统/湖仓约100词 | 缺口: 数仓建模方法论归 BOSS-001 数据格，本批聚焦引擎与平台工程
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012459', '大数据平台与离线引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012458', 2, 2, NULL),
  ('SK012460', 'Hadoop 生态组件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012459', 3, 2, NULL),
  ('SK012461', 'HDFS 存储架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012462', 'NameNode 高可用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012463', 'DataNode 扩容缩容', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012464', '小文件治理合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012465', 'Erasure Coding 纠删', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012466', 'Hierarchical 冷热分层', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012467', '队列资源分配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012468', 'AM 资源申请', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012469', '调度器选型对比', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012470', 'Container 资源隔离', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012471', '大集群公平调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012472', 'Zookeeper 集群运维', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012473', 'Znode 会话管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012474', '脑裂问题防范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012475', 'Hive 数仓运维', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012476', 'Hive SQL 优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012477', '分区裁剪优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012478', 'MapReduce 原理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012479', 'Shuffle 调优实践', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012480', 'Combiner 使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012481', '压缩格式选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012482', '列式存储优势', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012483', 'HBase 列族设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012484', 'RowKey 设计原则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012485', '热点 Region 处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012486', 'Region 拆分合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012487', 'Bloom Filter 使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012488', 'Phoenix 二级索引', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012460', 4, 2, NULL),
  ('SK012489', 'Spark 批处理引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012459', 3, 2, NULL),
  ('SK012490', 'Spark Core 编程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012491', 'RDD 算子优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012492', '宽窄依赖理解', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012493', 'Stage 划分原理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012494', 'Catalyst 优化器理解', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012495', '自适应查询执行', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012496', 'AQE 动态调整', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012497', 'Join 策略选择', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012498', 'Broadcast Join 调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012499', 'Skew Join 处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012500', '数据倾斜加盐', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012501', '内存管理模型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012502', '统一内存调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012503', '序列化优化配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012504', 'Shuffle 算子调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012505', 'SortShuffle 原理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012506', 'External Shuffle 服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012507', 'Spark Streaming DStream', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012508', '批处理时间语义', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012509', 'checkpoint 恢复', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012510', 'Spark on YARN 部署', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012511', 'Dynamic Allocation 动态资源', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012512', 'Spark 任务监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012513', 'PySpark 数据处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012514', 'Pandas UDF 应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012515', 'Arrow 加速传输', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012516', 'Spark Thrift Server', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012517', 'JDBC 访问服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012518', '多租户队列治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012489', 4, 2, NULL),
  ('SK012519', '调度与数据质量', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012459', 3, 2, NULL),
  ('SK012520', 'DolphinScheduler 调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012521', '工作流 DAG 定义', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012522', '依赖任务编排', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012523', '定时调度配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012524', '补数重跑机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012525', '优先级抢占', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012526', 'Airflow DAG 编写', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012527', 'XCom 传参使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012528', 'Sensor 依赖探测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012529', '任务超时告警', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012530', 'SLA 达成监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012531', '调度血缘采集', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012532', '任务依赖图谱', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012533', '关键链路识别', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012534', '循环依赖检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012535', '调度资源评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012536', '并发瓶颈治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012537', '数据质量引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012538', '完整性稽核规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012539', '唯一性校验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012540', '一致性比对', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012541', '波动性阈值', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012542', '质量分报告', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012543', '稽核失败处置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012544', '阻断下游策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012545', '脏数据隔离', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012546', '修复后回刷', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012547', '质量周报输出', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012548', '问题根因归类', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012519', 4, 2, NULL),
  ('SK012549', '湖仓与表格式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012459', 3, 2, NULL),
  ('SK012550', '数据湖概念架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012551', 'Schema on Read', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012552', '湖仓一体演进', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012553', 'Iceberg 表格式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012554', '隐藏分区特性', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012555', '快照回滚能力', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012556', 'Hudi 表格式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012557', 'COW MOR 写入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012558', '增量查询能力', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012559', 'Compaction 合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012560', 'Delta Lake 表', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012561', 'ACID 事务支持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012562', '并发写冲突处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012563', '小文件自动合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012564', 'Time Travel 查询', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012565', '分区演进操作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012566', '字段演进兼容', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012567', '表属性治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012568', '统一元数据中心', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012569', 'Metastore 治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012570', '血缘自动解析', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012571', '表权限中心', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL),
  ('SK012572', '敏感列加密', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012549', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK012459 大数据平台与离线引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012460 Hadoop 生态组件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012461 HDFS 存储架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012462 NameNode 高可用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012463 DataNode 扩容缩容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012464 小文件治理合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012465 Erasure Coding 纠删 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012466 Hierarchical 冷热分层 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012467 队列资源分配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012468 AM 资源申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012469 调度器选型对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012470 Container 资源隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012471 大集群公平调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012472 Zookeeper 集群运维 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012473 Znode 会话管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012474 脑裂问题防范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012475 Hive 数仓运维 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012476 Hive SQL 优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012477 分区裁剪优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012478 MapReduce 原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012479 Shuffle 调优实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012480 Combiner 使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012481 压缩格式选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012482 列式存储优势 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012483 HBase 列族设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012484 RowKey 设计原则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012485 热点 Region 处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012486 Region 拆分合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012487 Bloom Filter 使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012488 Phoenix 二级索引 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012489 Spark 批处理引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012490 Spark Core 编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012491 RDD 算子优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012492 宽窄依赖理解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012493 Stage 划分原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012494 Catalyst 优化器理解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012495 自适应查询执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012496 AQE 动态调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012497 Join 策略选择 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012498 Broadcast Join 调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012499 Skew Join 处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012500 数据倾斜加盐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012501 内存管理模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012502 统一内存调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012503 序列化优化配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012504 Shuffle 算子调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012505 SortShuffle 原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012506 External Shuffle 服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012507 Spark Streaming DStream | LLM_GEN 待人工补充来源
-- [REVIEW] SK012508 批处理时间语义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012509 checkpoint 恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012510 Spark on YARN 部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012511 Dynamic Allocation 动态资源 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012512 Spark 任务监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012513 PySpark 数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012514 Pandas UDF 应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012515 Arrow 加速传输 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012516 Spark Thrift Server | LLM_GEN 待人工补充来源
-- [REVIEW] SK012517 JDBC 访问服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012518 多租户队列治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012519 调度与数据质量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012520 DolphinScheduler 调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012521 工作流 DAG 定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012522 依赖任务编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012523 定时调度配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012524 补数重跑机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012525 优先级抢占 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012526 Airflow DAG 编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012527 XCom 传参使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012528 Sensor 依赖探测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012529 任务超时告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012530 SLA 达成监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012531 调度血缘采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012532 任务依赖图谱 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012533 关键链路识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012534 循环依赖检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012535 调度资源评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012536 并发瓶颈治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012537 数据质量引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012538 完整性稽核规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012539 唯一性校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012540 一致性比对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012541 波动性阈值 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012542 质量分报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012543 稽核失败处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012544 阻断下游策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012545 脏数据隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012546 修复后回刷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012547 质量周报输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012548 问题根因归类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012549 湖仓与表格式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012550 数据湖概念架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012551 Schema on Read | LLM_GEN 待人工补充来源
-- [REVIEW] SK012552 湖仓一体演进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012553 Iceberg 表格式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012554 隐藏分区特性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012555 快照回滚能力 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012556 Hudi 表格式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012557 COW MOR 写入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012558 增量查询能力 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012559 Compaction 合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012560 Delta Lake 表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012561 ACID 事务支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012562 并发写冲突处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012563 小文件自动合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012564 Time Travel 查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012565 分区演进操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012566 字段演进兼容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012567 表属性治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012568 统一元数据中心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012569 Metastore 治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012570 血缘自动解析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012571 表权限中心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012572 敏感列加密 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职能 实时计算与流处理 | 2026-11-29 | 行业码: BOSS-014、GB-65 | 编码区间 SK012573~SK012655 | 来源清单
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: Flink/消息队列/实时数仓约90词 | 缺口: 通用消息队列选型归 BOSS-001 后端格
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012573', '实时计算与流处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012458', 2, 2, NULL),
  ('SK012574', 'Flink 流计算引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012573', 3, 2, NULL),
  ('SK012575', 'Flink DataStream API', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012576', '算子链优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012577', '时间语义 EventTime', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012578', 'Watermark 机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012579', '乱序数据处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012580', '窗口类型选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012581', '滚动窗口应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012582', '滑动窗口应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012583', '会话窗口应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012584', '迟到数据处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012585', '侧输出流分流', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012586', '状态管理机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012587', 'Keyed State 使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012588', 'Operator State 使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012589', 'RocksDB 状态后端', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012590', '状态过期清理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012591', 'Checkpoint 机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012592', 'Barrier 对齐原理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012593', '两阶段提交 Sink', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012594', 'Savepoint 恢复', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012595', '升级兼容变更', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012596', '状态迁移重构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012597', '反压排查治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012598', '并行度设置策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012599', 'Slot 资源分配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012600', '内存模型调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012601', 'Network Buffer 调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012602', 'Flink CDC 入湖', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012603', '全量增量一体化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012574', 4, 2, NULL),
  ('SK012604', '消息队列与日志流', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012573', 3, 2, NULL),
  ('SK012605', 'Kafka 架构原理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012606', 'Partition 分区策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012607', 'Consumer Group 机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012608', 'Rebalance 机制治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012609', 'Offset 提交语义', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012610', 'ISR 副本同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012611', 'Leader 选举机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012612', '消息压缩配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012613', '分区扩容迁移', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012614', '跨机房同步 MirrorMaker', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012615', 'RocketMQ 事务消息', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012616', '延迟消息等级', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012617', '顺序消息分片', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012618', '消息轨迹查询', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012619', 'Pulsar 分层存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012620', 'BookKeeper 原理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012621', 'Schema Registry 管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012622', '兼容性策略配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012623', 'Avro 格式演进', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012624', 'Protobuf 消息流', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012625', '流表二元性', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012626', 'KSQL 流处理 SQL', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012627', '数据管道 Exactly-Once', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012628', '端到端一致性', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012629', '幂等生产者配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012630', '消息回溯重放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012631', 'TTL 清理策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012604', 4, 2, NULL),
  ('SK012632', '实时数仓建设业务域', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012573', 3, 2, NULL),
  ('SK012633', '实时数仓分层', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012634', 'ODS 实时接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012635', 'DWD 明细宽表', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012636', 'DWS 汇总层', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012637', '实时指标口径', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012638', '流批一体口径对齐', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012639', 'Lambda 架构权衡', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012640', 'Kappa 架构实践', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012641', '流批统一 SQL', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012642', 'UDF 自定义函数', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012643', '维表关联方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012644', '维表缓存更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012645', 'Broadcast 维表', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012646', '异步 IO 关联', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012647', '热维表本地缓存', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012648', '实时大屏服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012649', '指标即席查询', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012650', '实时任务监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012651', '消费延迟告警', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012652', 'Checkpoint 失败排查', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012653', '实时任务升级', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012654', '双跑一致性验证', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL),
  ('SK012655', '流量切换灰度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012632', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK012573 实时计算与流处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012574 Flink 流计算引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012575 Flink DataStream API | LLM_GEN 待人工补充来源
-- [REVIEW] SK012576 算子链优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012577 时间语义 EventTime | LLM_GEN 待人工补充来源
-- [REVIEW] SK012578 Watermark 机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012579 乱序数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012580 窗口类型选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012581 滚动窗口应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012582 滑动窗口应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012583 会话窗口应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012584 迟到数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012585 侧输出流分流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012586 状态管理机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012587 Keyed State 使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012588 Operator State 使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012589 RocksDB 状态后端 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012590 状态过期清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012591 Checkpoint 机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012592 Barrier 对齐原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012593 两阶段提交 Sink | LLM_GEN 待人工补充来源
-- [REVIEW] SK012594 Savepoint 恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012595 升级兼容变更 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012596 状态迁移重构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012597 反压排查治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012598 并行度设置策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012599 Slot 资源分配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012600 内存模型调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012601 Network Buffer 调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012602 Flink CDC 入湖 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012603 全量增量一体化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012604 消息队列与日志流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012605 Kafka 架构原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012606 Partition 分区策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012607 Consumer Group 机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012608 Rebalance 机制治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012609 Offset 提交语义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012610 ISR 副本同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012611 Leader 选举机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012612 消息压缩配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012613 分区扩容迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012614 跨机房同步 MirrorMaker | LLM_GEN 待人工补充来源
-- [REVIEW] SK012615 RocketMQ 事务消息 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012616 延迟消息等级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012617 顺序消息分片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012618 消息轨迹查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012619 Pulsar 分层存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012620 BookKeeper 原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012621 Schema Registry 管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012622 兼容性策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012623 Avro 格式演进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012624 Protobuf 消息流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012625 流表二元性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012626 KSQL 流处理 SQL | LLM_GEN 待人工补充来源
-- [REVIEW] SK012627 数据管道 Exactly-Once | LLM_GEN 待人工补充来源
-- [REVIEW] SK012628 端到端一致性 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012629 幂等生产者配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012630 消息回溯重放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012631 TTL 清理策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012632 实时数仓建设业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012633 实时数仓分层 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012634 ODS 实时接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012635 DWD 明细宽表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012636 DWS 汇总层 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012637 实时指标口径 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012638 流批一体口径对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012639 Lambda 架构权衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012640 Kappa 架构实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012641 流批统一 SQL | LLM_GEN 待人工补充来源
-- [REVIEW] SK012642 UDF 自定义函数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012643 维表关联方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012644 维表缓存更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012645 Broadcast 维表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012646 异步 IO 关联 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012647 热维表本地缓存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012648 实时大屏服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012649 指标即席查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012650 实时任务监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012651 消费延迟告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012652 Checkpoint 失败排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012653 实时任务升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012654 双跑一致性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012655 流量切换灰度 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职能 OLAP 与查询服务 | 2026-11-29 | 行业码: BOSS-014、GB-65 | 编码区间 SK012656~SK012722 | 来源清单
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: MPP 引擎/交互式分析/BI 加速约70词 | 缺口: BI 报表应用归 BOSS-001 数据格
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012656', 'OLAP 与查询服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012458', 2, 2, NULL),
  ('SK012657', 'MPP 与交互引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012656', 3, 2, NULL),
  ('SK012658', 'ClickHouse 表引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012659', 'MergeTree 原理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012660', '分区键设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012661', '主键稀疏索引', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012662', '数据跳数索引', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012663', '副本与分片', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012664', 'Distributed 表配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012665', 'Zookeeper 协调', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012666', '导入导出优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012667', '存储压缩调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012668', 'Doris 架构实践', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012669', 'FE BE 角色分工', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012670', 'Rollup 预聚合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012671', '物化视图同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012672', 'Colocate Join', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012673', '动态分区管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012674', 'Presto Trino 查询', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012675', '连接器配置管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012676', '跨源联邦查询', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012677', '内存调优配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012678', 'Spill 落盘机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012679', 'CBO 代价优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012680', 'StarRocks 选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012681', 'Impala 场景对比', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012682', 'Greptime 时序引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012683', 'TDengine 时序选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012684', 'InfluxDB 保留策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012685', 'Prometheus 长期存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012686', 'Kylin Cube 建模', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012687', '维度爆炸控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012688', '增量构建调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012689', 'HBase 存储调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012690', '查询命中统计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012691', 'Cube 生命周期', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012657', 4, 2, NULL),
  ('SK012692', '数据服务化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012656', 3, 2, NULL),
  ('SK012693', '数据服务 API 网关', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012694', '指标服务化输出', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012695', '取数机器人对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012696', '自助取数平台', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012697', 'SQL 零售平台', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012698', '查询权限审批', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012699', '查询资源排队', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012700', '大查询限制策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012701', '结果缓存加速', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012702', '分页深查询优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012703', '导出异步任务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012704', '数据脱敏输出', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012705', 'API 限流配额', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012706', '调用计量计费', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012707', '服务 SLA 监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012708', '元数据接口', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012709', '指标字典服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012710', '口径检索服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012711', '标签服务平台', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012712', '人群圈选服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012713', '标签离线生产', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012714', '实时标签更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012715', '标签质量监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012716', '人群包导出', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012717', 'A/B 平台数据服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012718', '实验分流服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012719', '埋点元数据服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012720', '采集协议管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012721', '埋点测试工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL),
  ('SK012722', '数据回归验证', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012692', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK012656 OLAP 与查询服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012657 MPP 与交互引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012658 ClickHouse 表引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012659 MergeTree 原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012660 分区键设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012661 主键稀疏索引 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012662 数据跳数索引 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012663 副本与分片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012664 Distributed 表配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012665 Zookeeper 协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012666 导入导出优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012667 存储压缩调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012668 Doris 架构实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012669 FE BE 角色分工 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012670 Rollup 预聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012671 物化视图同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012672 Colocate Join | LLM_GEN 待人工补充来源
-- [REVIEW] SK012673 动态分区管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012674 Presto Trino 查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012675 连接器配置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012676 跨源联邦查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012677 内存调优配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012678 Spill 落盘机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012679 CBO 代价优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012680 StarRocks 选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012681 Impala 场景对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012682 Greptime 时序引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012683 TDengine 时序选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012684 InfluxDB 保留策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012685 Prometheus 长期存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012686 Kylin Cube 建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012687 维度爆炸控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012688 增量构建调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012689 HBase 存储调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012690 查询命中统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012691 Cube 生命周期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012692 数据服务化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012693 数据服务 API 网关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012694 指标服务化输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012695 取数机器人对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012696 自助取数平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012697 SQL 零售平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012698 查询权限审批 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012699 查询资源排队 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012700 大查询限制策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012701 结果缓存加速 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012702 分页深查询优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012703 导出异步任务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012704 数据脱敏输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012705 API 限流配额 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012706 调用计量计费 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012707 服务 SLA 监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012708 元数据接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012709 指标字典服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012710 口径检索服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012711 标签服务平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012712 人群圈选服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012713 标签离线生产 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012714 实时标签更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012715 标签质量监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012716 人群包导出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012717 A/B 平台数据服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012718 实验分流服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012719 埋点元数据服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012720 采集协议管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012721 埋点测试工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012722 数据回归验证 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职能 数据治理与数据安全 | 2026-11-29 | 行业码: BOSS-014、GB-65 | 编码区间 SK012723~SK012782 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 治理体系/安全合规/资产运营约70词 | 缺口: 算法模型偏见治理归 BOSS-010，本批聚焦数据治理工程
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012723', '数据治理与数据安全业务域', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012458', 2, 2, NULL),
  ('SK012724', '治理体系建设', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012723', 3, 2, NULL),
  ('SK012725', '数据治理规划', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012726', '组织角色定义', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012727', '数据Owner机制', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012728', '数据标准制定', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012729', '词根词缀规范', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012730', '命名规范落地', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012731', '指标标准管理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012732', '口径冲突仲裁', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012733', '数据分级分类', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012734', '敏感等级定义', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012735', '识别规则配置', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012736', '打标任务管理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012737', '数据资产门户', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012738', '资产检索使用', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012739', '资产热度统计', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012740', '资产评分模型', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012741', '僵尸表治理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012742', '重复表合并', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012743', '数据退役归档', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012744', '存储降本治理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012745', '生命周期策略', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012746', '权限最小化', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012747', '权限定期审计', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012748', '高危权限收紧', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012749', '临时授权过期', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012750', '越权访问告警', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012751', '水印溯源能力', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012752', '泄露事件溯源', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012724', 4, 2, NULL),
  ('SK012753', '数据安全合规', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012723', 3, 2, NULL),
  ('SK012754', '个保法数据映射', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012755', '收集清单梳理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012756', '告知同意记录', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012757', '敏感数据加密', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012758', '传输加密通道', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012759', '存储加密落盘', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012760', '脱敏算法选择', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012761', '动态脱敏策略', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012762', '静态脱敏批次', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012763', '假名化映射管理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012764', '数据出境评估', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012765', '出境标准合同', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012766', '等保数据要求', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012767', '密码应用评估', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012768', '密评整改落地', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012769', '日志留存六个月', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012770', '审计日志规范', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012771', '数据接口安全', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012772', 'API 鉴权治理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012773', '批量导出管控', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012774', '爬虫出口限制', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012775', '三方共享协议', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012776', '共享最小必要', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012777', '事件应急响应', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012778', '泄露应急演练', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012779', '监管报告流程', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012780', '影响评估报告', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012781', '整改闭环管理', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL),
  ('SK012782', '安全责任矩阵', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK012753', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK012723 数据治理与数据安全业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012724 治理体系建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012725 数据治理规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012726 组织角色定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012727 数据Owner机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012728 数据标准制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012729 词根词缀规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012730 命名规范落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012731 指标标准管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012732 口径冲突仲裁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012733 数据分级分类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012734 敏感等级定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012735 识别规则配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012736 打标任务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012737 数据资产门户 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012738 资产检索使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012739 资产热度统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012740 资产评分模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012741 僵尸表治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012742 重复表合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012743 数据退役归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012744 存储降本治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012745 生命周期策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012746 权限最小化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012747 权限定期审计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012748 高危权限收紧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012749 临时授权过期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012750 越权访问告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012751 水印溯源能力 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012752 泄露事件溯源 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012753 数据安全合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012754 个保法数据映射 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012755 收集清单梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012756 告知同意记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012757 敏感数据加密 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012758 传输加密通道 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012759 存储加密落盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012760 脱敏算法选择 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012761 动态脱敏策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012762 静态脱敏批次 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012763 假名化映射管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012764 数据出境评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012765 出境标准合同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012766 等保数据要求 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012767 密码应用评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012768 密评整改落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012769 日志留存六个月 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012770 审计日志规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012771 数据接口安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012772 API 鉴权治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012773 批量导出管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012774 爬虫出口限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012775 三方共享协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012776 共享最小必要 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012777 事件应急响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012778 泄露应急演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012779 监管报告流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012780 影响评估报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012781 整改闭环管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012782 安全责任矩阵 | LLM_GEN 待人工补充来源
