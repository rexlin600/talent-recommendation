-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-014 大数据 技能树 | 2026-11-29 | N3 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK045001~SK060000 
-- =============================================================
-- BATCH: 行业 BOSS-014 大数据 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK045978 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045978', '大数据行业技能域', '[]', 'SKILL', NULL, '["JC-17ZM8P9LCD","JC-2EJZZ893OM","JC-13B7DIPMTY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK045979', '数据研发技能域', '[]', 'SKILL', NULL, '["JC-17ZM8P9LCD","JC-2EJZZ893OM","JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045978', 2, 2, NULL),
  ('SK045980', '数据分析技能域', '[]', 'SKILL', NULL, '["JC-117O4PSGSM","JC-1BQHP78RXI","JC-14CU3KG43U"]', 'LLM_GEN', 'SK045978', 2, 2, NULL),
  ('SK045981', '商业分析技能域', '[]', 'SKILL', NULL, '["JC-24S46GL5UJ","JC-17PBLQ3U2I","JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045978', 2, 2, NULL),
  ('SK045982', '数据治理与运营技能域', '[]', 'SKILL', NULL, '["JC-19QYGQZBY8","JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045978', 2, 2, NULL),
  ('SK045983', '数据产品与项目管理技能域', '[]', 'SKILL', NULL, '["JC-19QGSHOOQJ","JC-1402MRBEOM","JC-1GKJI777ST"]', 'LLM_GEN', 'SK045978', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK045978 大数据行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045979 数据研发技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045980 数据分析技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045981 商业分析技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045982 数据治理与运营技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045983 数据产品与项目管理技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 大数据开发工程师（职位码: JC-17ZM8P9LCD）| 2026-11-29 | 编码区间 TOL045984~MED046004 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 25条(新13+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL045984', 'Hadoop 生态', '["HDFS","YARN"]', 'TOOL', NULL, '["JC-17ZM8P9LCD","JC-2EJZZ893OM","JC-YGKU7Y673"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED045985', '数据表设计', '[]', 'METHOD', NULL, '["JC-17ZM8P9LCD","JC-2EJZZ893OM","JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED045986', '指标口径对齐', '[]', 'METHOD', NULL, '["JC-17ZM8P9LCD","JC-2EJZZ893OM","JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('TOL045987', 'Python 数据处理', '["Pandas"]', 'TOOL', NULL, '["JC-17ZM8P9LCD","JC-2EJZZ893OM","JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('SK045988', '数据管道开发', '[]', 'SKILL', NULL, '["JC-17ZM8P9LCD"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('TOL045989', 'ClickHouse 应用', '["ClickHouse"]', 'TOOL', NULL, '["JC-17ZM8P9LCD"]', 'MINED', 'SK045979', 3, 2, '[980000019]'),
  ('MED045990', '数据倾斜优化', '[]', 'METHOD', NULL, '["JC-17ZM8P9LCD"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED045991', '分区与索引设计', '[]', 'METHOD', NULL, '["JC-17ZM8P9LCD"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED045992', '海量数据去重', '[]', 'METHOD', NULL, '["JC-17ZM8P9LCD"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED045993', '增量与全量同步', '[]', 'METHOD', NULL, '["JC-17ZM8P9LCD"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED045994', '数据回溯补数', '[]', 'METHOD', NULL, '["JC-17ZM8P9LCD","JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED045995', '任务告警配置', '[]', 'METHOD', NULL, '["JC-17ZM8P9LCD","JC-YGKU7Y673"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046004', '大表JOIN优化', '[]', 'METHOD', NULL, '["JC-17ZM8P9LCD","JC-2EJZZ893OM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL045984 Hadoop 生态 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045985 数据表设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045986 指标口径对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045987 Python 数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045988 数据管道开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045990 数据倾斜优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045991 分区与索引设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045992 海量数据去重 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045993 增量与全量同步 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045994 数据回溯补数 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045995 任务告警配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046004 大表JOIN优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 数据开发工程师（职位码: JC-2EJZZ893OM）| 2026-11-29 | 编码区间 MED045996~MED046005 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 25条(新9+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045996', '数仓分层设计', '["ODS/DWD"]', 'METHOD', NULL, '["JC-2EJZZ893OM","JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED045997', '拉链表设计', '["缓慢变化维"]', 'METHOD', NULL, '["JC-2EJZZ893OM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('SK045998', '数据服务接口', '[]', 'SKILL', NULL, '["JC-2EJZZ893OM","JC-1CTJXLRRH3"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED045999', '指标计算逻辑', '[]', 'METHOD', NULL, '["JC-2EJZZ893OM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('SK046000', '实时数仓', '["Lambda架构"]', 'SKILL', NULL, '["JC-2EJZZ893OM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('SK046001', '离线数仓', '[]', 'SKILL', NULL, '["JC-2EJZZ893OM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046002', '任务依赖管理', '["DAG依赖"]', 'METHOD', NULL, '["JC-2EJZZ893OM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046003', '数据对账', '["一致性校验"]', 'METHOD', NULL, '["JC-2EJZZ893OM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046005', '存储压缩优化', '["ORC/Parquet"]', 'METHOD', NULL, '["JC-2EJZZ893OM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045996 数仓分层设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045997 拉链表设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045998 数据服务接口 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045999 指标计算逻辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046000 实时数仓 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046001 离线数仓 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046002 任务依赖管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046003 数据对账 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046005 存储压缩优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 数仓工程师（职位码: JC-13B7DIPMTY）| 2026-11-29 | 编码区间 MED046006~MED046015 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046006', '主题域划分', '[]', 'METHOD', NULL, '["JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046007', '数据仓库规划', '[]', 'METHOD', NULL, '["JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046008', '命名规范制定', '[]', 'METHOD', NULL, '["JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046009', '元数据管理', '[]', 'METHOD', NULL, '["JC-13B7DIPMTY","JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046010', '数据模型评审', '[]', 'METHOD', NULL, '["JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046011', '指标字典', '[]', 'METHOD', NULL, '["JC-13B7DIPMTY","JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046012', '历史数据归档', '[]', 'METHOD', NULL, '["JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046013', '宽表设计', '["大宽表"]', 'METHOD', NULL, '["JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046014', '数据集市建设', '[]', 'METHOD', NULL, '["JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046015', '存储治理', '[]', 'METHOD', NULL, '["JC-13B7DIPMTY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046006 主题域划分 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046007 数据仓库规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046008 命名规范制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046009 元数据管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046010 数据模型评审 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046011 指标字典 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046012 历史数据归档 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046013 宽表设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046014 数据集市建设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046015 存储治理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 数据仓库开发工程师（职位码: JC-1CTJXLRRH3）| 2026-11-29 | 编码区间 SK046016~MED046024 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046016', '用户行为数仓', '[]', 'SKILL', NULL, '["JC-1CTJXLRRH3"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046017', '埋点数据处理', '[]', 'METHOD', NULL, '["JC-1CTJXLRRH3"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046018', '日志解析', '[]', 'METHOD', NULL, '["JC-1CTJXLRRH3"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046019', '实验数据支持', '[]', 'METHOD', NULL, '["JC-1CTJXLRRH3","JC-1402MRBEOM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046020', '用户标签计算', '[]', 'METHOD', NULL, '["JC-1CTJXLRRH3"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('TOL046021', '数据湖技术', '["Iceberg","Hudi"]', 'TOOL', NULL, '["JC-1CTJXLRRH3"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046022', '流批一体', '[]', 'METHOD', NULL, '["JC-1CTJXLRRH3"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046023', '集群资源评估', '[]', 'METHOD', NULL, '["JC-1CTJXLRRH3"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046024', '数据准确性测试', '[]', 'METHOD', NULL, '["JC-1CTJXLRRH3"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046016 用户行为数仓 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046017 埋点数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046018 日志解析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046019 实验数据支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046020 用户标签计算 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046021 数据湖技术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046022 流批一体 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046023 集群资源评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046024 数据准确性测试 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 报表开发工程师（职位码: JC-15XF60OGUY）| 2026-11-29 | 编码区间 TOL046025~MED046176 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL046025', '报表工具', '["FineReport","Tableau"]', 'TOOL', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('SK046026', '看板设计', '["Dashboard"]', 'SKILL', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046027', '图表可视化', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046028', '指标口径管理', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046029', '数据导出服务', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('TOL046030', '自助分析平台', '[]', 'TOOL', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046031', '报表权限管理', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046032', '定时报表推送', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046033', '移动端报表', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046034', '数据汇报材料', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('SK046171', '数据大屏', '[]', 'SKILL', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046172', '数据填报支持', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046173', '报表性能优化', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046174', '权限矩阵设计', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046175', '指标变更通知', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046176', '报表使用培训', '[]', 'METHOD', NULL, '["JC-15XF60OGUY"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL046025 报表工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046026 看板设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046027 图表可视化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046028 指标口径管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046029 数据导出服务 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046030 自助分析平台 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046031 报表权限管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046032 定时报表推送 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046033 移动端报表 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046034 数据汇报材料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046171 数据大屏 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046172 数据填报支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046173 报表性能优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046174 权限矩阵设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046175 指标变更通知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046176 报表使用培训 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 数据工程师（职位码: JC-YGKU7Y673）| 2026-11-29 | 编码区间 MED046035~MED046041 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新7+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046035', '多源数据采集', '[]', 'METHOD', NULL, '["JC-YGKU7Y673"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('TOL046036', 'CDC 实时同步', '["Canal","Debezium"]', 'TOOL', NULL, '["JC-YGKU7Y673"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046037', 'Schema 管理', '[]', 'METHOD', NULL, '["JC-YGKU7Y673"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046038', '数据管道监控', '[]', 'METHOD', NULL, '["JC-YGKU7Y673"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('SK046039', '数据平台搭建', '[]', 'SKILL', NULL, '["JC-YGKU7Y673"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('SK046040', '云原生数据仓库', '[]', 'SKILL', NULL, '["JC-YGKU7Y673"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046041', '存储计算成本治理', '[]', 'METHOD', NULL, '["JC-YGKU7Y673"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046035 多源数据采集 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046036 CDC 实时同步 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046037 Schema 管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046038 数据管道监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046039 数据平台搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046040 云原生数据仓库 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046041 存储计算成本治理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 数据分析师（职位码: JC-117O4PSGSM）| 2026-11-29 | 编码区间 MED046042~MED046053 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046042', '统计分析方法', '["描述统计"]', 'METHOD', NULL, '["JC-117O4PSGSM","JC-1BQHP78RXI","JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046043', '可视化呈现', '[]', 'METHOD', NULL, '["JC-117O4PSGSM","JC-1BQHP78RXI","JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046044', '分析报告撰写', '[]', 'METHOD', NULL, '["JC-117O4PSGSM","JC-1BQHP78RXI","JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046045', '指标解读', '[]', 'METHOD', NULL, '["JC-117O4PSGSM","JC-1BQHP78RXI","JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046046', '用户行为分析', '[]', 'METHOD', NULL, '["JC-117O4PSGSM","JC-1BQHP78RXI","JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046047', '转化率分析', '[]', 'METHOD', NULL, '["JC-117O4PSGSM","JC-1BQHP78RXI"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046048', '相关性分析', '[]', 'METHOD', NULL, '["JC-117O4PSGSM"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046049', '异动归因', '[]', 'METHOD', NULL, '["JC-117O4PSGSM","JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046050', '指标体系搭建', '[]', 'METHOD', NULL, '["JC-117O4PSGSM"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046051', '例行数据报告', '["周报月报"]', 'METHOD', NULL, '["JC-117O4PSGSM","JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046052', '专题分析', '[]', 'METHOD', NULL, '["JC-117O4PSGSM"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046053', '跨部门数据支持', '[]', 'METHOD', NULL, '["JC-117O4PSGSM","JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046042 统计分析方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046043 可视化呈现 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046044 分析报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046045 指标解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046046 用户行为分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046047 转化率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046048 相关性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046049 异动归因 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046050 指标体系搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046051 例行数据报告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046052 专题分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046053 跨部门数据支持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 电商数据分析师（职位码: JC-1BQHP78RXI）| 2026-11-29 | 编码区间 MED046054~MED046059 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 23条(新6+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046054', '库存周转分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046055', '营销活动分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046056', '商品分析', '["SKU分析"]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046057', '直播带货分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046058', '竞品价格监控', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046059', '用户生命周期分析', '["LTV分析"]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', 'SK045980', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046054 库存周转分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046055 营销活动分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046056 商品分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046057 直播带货分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046058 竞品价格监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046059 用户生命周期分析 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 运营数据分析专员（职位码: JC-14CU3KG43U）| 2026-11-29 | 编码区间 MED046060~MED046067 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 24条(新8+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046060', '拉新成本分析', '["CAC分析"]', 'METHOD', NULL, '["JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046061', '渠道效果分析', '[]', 'METHOD', NULL, '["JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046062', '用户活跃分析', '["DAU/MAU"]', 'METHOD', NULL, '["JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046063', '功能使用分析', '[]', 'METHOD', NULL, '["JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046064', '运营策略评估', '[]', 'METHOD', NULL, '["JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046065', '推送效果分析', '[]', 'METHOD', NULL, '["JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046066', '社群数据分析', '[]', 'METHOD', NULL, '["JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046067', '北极星指标管理', '[]', 'METHOD', NULL, '["JC-14CU3KG43U"]', 'LLM_GEN', 'SK045980', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046060 拉新成本分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046061 渠道效果分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046062 用户活跃分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046063 功能使用分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046064 运营策略评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046065 推送效果分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046066 社群数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046067 北极星指标管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 财务数据分析师（职位码: JC-13SPM9AB4E）| 2026-11-29 | 编码区间 MED046068~MED046179 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046068', '财务报表分析', '["三大表"]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046069', '预实差异分析', '[]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046070', '成本费用分析', '[]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046071', '收入结构分析', '[]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046072', '财务指标计算', '[]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046073', '经营分析报告', '[]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046074', '财务风险监测', '[]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046075', '现金流分析', '[]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('TOL046076', 'ERP 数据提取', '["SAP取数"]', 'TOOL', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045980', 3, 2, NULL),
  ('MED046177', '合并报表支持', '[]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046178', '预算编制支持', '[]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046179', '业财数据对齐', '[]', 'METHOD', NULL, '["JC-13SPM9AB4E"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046068 财务报表分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046069 预实差异分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046070 成本费用分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046071 收入结构分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046072 财务指标计算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046073 经营分析报告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046074 财务风险监测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046075 现金流分析 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046076 ERP 数据提取 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046177 合并报表支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046178 预算编制支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046179 业财数据对齐 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 商业分析师（职位码: JC-24S46GL5UJ）| 2026-11-29 | 编码区间 MED046077~MED046095 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046077', '行业研究方法', '["行业分析"]', 'METHOD', NULL, '["JC-24S46GL5UJ","JC-17PBLQ3U2I","JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046078', '竞争格局分析', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ","JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046079', '商业模式分析', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ","JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046080', '战略分析框架', '["SWOT","波特五力"]', 'METHOD', NULL, '["JC-24S46GL5UJ","JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046081', '数据洞察提炼', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ","JC-17PBLQ3U2I","JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046082', '高管汇报呈现', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ","JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046083', '项目调研管理', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ","JC-17PBLQ3U2I","JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('SK046084', '业务架构理解', '[]', 'SKILL', NULL, '["JC-24S46GL5UJ","JC-17PBLQ3U2I","JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046085', '增长机会识别', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ","JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046086', '经营数据复盘', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046087', '业务预测建模', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046088', '价格分析', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046089', '渠道策略分析', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046090', '用户价值分析', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046091', '成本效益分析', '["ROI分析"]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046092', '尽职调查支持', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('TOL046093', '财务建模', '["Excel建模"]', 'TOOL', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046094', '财报解读', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046095', '战略专题研究', '[]', 'METHOD', NULL, '["JC-24S46GL5UJ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046077 行业研究方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046078 竞争格局分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046079 商业模式分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046080 战略分析框架 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046081 数据洞察提炼 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046082 高管汇报呈现 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046083 项目调研管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046084 业务架构理解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046085 增长机会识别 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046086 经营数据复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046087 业务预测建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046088 价格分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046089 渠道策略分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046090 用户价值分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046091 成本效益分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046092 尽职调查支持 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046093 财务建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046094 财报解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046095 战略专题研究 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 商业分析专家（职位码: JC-17PBLQ3U2I）| 2026-11-29 | 编码区间 MED046096~MED046105 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046096', '战略规划支持', '["战略解码"]', 'METHOD', NULL, '["JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046097', '业务诊断', '[]', 'METHOD', NULL, '["JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046098', '指标体系治理', '[]', 'METHOD', NULL, '["JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046099', '跨市场分析', '[]', 'METHOD', NULL, '["JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046100', '投资回报评估', '[]', 'METHOD', NULL, '["JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046101', '组织效能分析', '[]', 'METHOD', NULL, '["JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('SK046102', '商业敏感度', '[]', 'SKILL', NULL, '["JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('SK046103', '向上沟通', '[]', 'SKILL', NULL, '["JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046104', '分析方法沉淀', '[]', 'METHOD', NULL, '["JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046105', '深度洞察输出', '[]', 'METHOD', NULL, '["JC-17PBLQ3U2I"]', 'LLM_GEN', 'SK045981', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046096 战略规划支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046097 业务诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046098 指标体系治理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046099 跨市场分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046100 投资回报评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046101 组织效能分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046102 商业敏感度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046103 向上沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046104 分析方法沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046105 深度洞察输出 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 大数据应用分析（职位码: JC-1E9IPEPTOZ）| 2026-11-29 | 编码区间 MED046106~MED046185 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046106', '数据应用场景设计', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046107', '指标平台应用', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046108', '数据产品运营', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046109', '业务需求转化', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046110', '分析模型落地', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046111', '数据赋能培训', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046112', '报表体系规划', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046113', '数据价值量化', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046114', '跨系统数据整合', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046115', '分析项目管理', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045981', 3, 2, NULL),
  ('MED046180', '应用效果跟踪', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046181', '数据需求优先级', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046182', '指标口径培训', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046183', '用户反馈收集', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046184', '平台活跃统计', '[]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046185', '数据大使机制', '["推广机制"]', 'METHOD', NULL, '["JC-1E9IPEPTOZ"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046106 数据应用场景设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046107 指标平台应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046108 数据产品运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046109 业务需求转化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046110 分析模型落地 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046111 数据赋能培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046112 报表体系规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046113 数据价值量化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046114 跨系统数据整合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046115 分析项目管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046180 应用效果跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046181 数据需求优先级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046182 指标口径培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046183 用户反馈收集 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046184 平台活跃统计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046185 数据大使机制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 数据治理高级工程师（职位码: JC-19QYGQZBY8）| 2026-11-29 | 编码区间 MED046116~MED046189 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046116', '数据标准制定', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8","JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046117', '数据质量管理体系', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8","JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046118', '主数据管理', '["MDM"]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046119', '数据安全分级', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8","JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046120', '敏感数据识别', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046121', '数据资产目录', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8","JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046122', '治理框架落地', '["DCMM"]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046123', '质量规则配置', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046124', '血缘影响分析', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046125', '数据责任机制', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046126', '治理度量指标', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046127', '隐私保护合规', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046128', '数据架构治理', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046129', '监管报送', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046186', '分级授权管理', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046187', '数据安全演练', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046188', '质量问题工单', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046189', '治理工具选型', '[]', 'METHOD', NULL, '["JC-19QYGQZBY8"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046116 数据标准制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046117 数据质量管理体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046118 主数据管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046119 数据安全分级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046120 敏感数据识别 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046121 数据资产目录 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046122 治理框架落地 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046123 质量规则配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046124 血缘影响分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046125 数据责任机制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046126 治理度量指标 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046127 隐私保护合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046128 数据架构治理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046129 监管报送 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046186 分级授权管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046187 数据安全演练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046188 质量问题工单 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046189 治理工具选型 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 数据运营工程师（职位码: JC-13M4SNUWN5）| 2026-11-29 | 编码区间 MED046130~MED046196 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046130', '数据需求受理', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046131', '数据推广运营', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046132', '用户数据洞察', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046133', '数据服务保障', '["SLA"]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046134', '内部满意度管理', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046135', '看板运营', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046136', '数据答疑支持', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046137', '埋点治理', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046138', '数据文化建设', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045982', 3, 2, NULL),
  ('MED046190', '数据值班安排', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046191', '需求SLA统计', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046192', '推广物料制作', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046193', '数据培训组织', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046194', '数据内容推送', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046195', '跨团队接口人', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046196', '数据资产盘点', '[]', 'METHOD', NULL, '["JC-13M4SNUWN5"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046130 数据需求受理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046131 数据推广运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046132 用户数据洞察 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046133 数据服务保障 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046134 内部满意度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046135 看板运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046136 数据答疑支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046137 埋点治理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046138 数据文化建设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046190 数据值班安排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046191 需求SLA统计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046192 推广物料制作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046193 数据培训组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046194 数据内容推送 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046195 跨团队接口人 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046196 数据资产盘点 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 大数据产品规划（职位码: JC-19QGSHOOQJ）| 2026-11-29 | 编码区间 MED046139~MED046197 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046139', '数据产品规划', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ","JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046140', '需求排序', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ","JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046141', '项目计划管理', '["排期"]', 'METHOD', NULL, '["JC-19QGSHOOQJ","JC-1402MRBEOM","JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046142', '风险与进度管控', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ","JC-1402MRBEOM","JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('SK046143', '团队协作', '[]', 'SKILL', NULL, '["JC-19QGSHOOQJ","JC-1402MRBEOM","JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046144', '验收上线管理', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ","JC-1402MRBEOM","JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046145', '数据产品市场调研', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046146', '竞品数据产品分析', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046147', '产品路线规划', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046148', '数据产品商业化', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046149', '指标产品设计', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046150', '平台功能设计', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046151', '客户访谈', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046152', '跨产品数据打通', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046153', '产品白皮书', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046154', '发布管理', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046197', '需求文档评审', '[]', 'METHOD', NULL, '["JC-19QGSHOOQJ"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046139 数据产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046140 需求排序 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046141 项目计划管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046142 风险与进度管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046143 团队协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046144 验收上线管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046145 数据产品市场调研 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046146 竞品数据产品分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046147 产品路线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046148 数据产品商业化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046149 指标产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046150 平台功能设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046151 客户访谈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046152 跨产品数据打通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046153 产品白皮书 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046154 发布管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046197 需求文档评审 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 大数据项目经理（职位码: JC-1402MRBEOM）| 2026-11-29 | 编码区间 MED046155~MED046200 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新9+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046155', '项目立项', '[]', 'METHOD', NULL, '["JC-1402MRBEOM"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046156', 'WBS 任务分解', '[]', 'METHOD', NULL, '["JC-1402MRBEOM"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046157', '项目验收交付', '[]', 'METHOD', NULL, '["JC-1402MRBEOM"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046158', '风险登记跟踪', '[]', 'METHOD', NULL, '["JC-1402MRBEOM"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046159', '敏捷管理', '[]', 'METHOD', NULL, '["JC-1402MRBEOM"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046160', '多项目群管理', '[]', 'METHOD', NULL, '["JC-1402MRBEOM"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046198', '关键路径管理', '[]', 'METHOD', NULL, '["JC-1402MRBEOM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046199', '采购协同', '[]', 'METHOD', NULL, '["JC-1402MRBEOM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046200', '沟通机制建设', '[]', 'METHOD', NULL, '["JC-1402MRBEOM"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046155 项目立项 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046156 WBS 任务分解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046157 项目验收交付 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046158 风险登记跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046159 敏捷管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046160 多项目群管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046198 关键路径管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046199 采购协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046200 沟通机制建设 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-014 大数据 × 职位 大数据AI工程师（职位码: JC-1GKJI777ST）| 2026-11-29 | 编码区间 SK046161~MED046202 | 来源清单 [980000016] Spark 官方文档 | Apache Software Foundation | https://spark.apache.org/docs/latest/ [980000017] Flink 官方文档 | Apache Software Foundation | https://nightlies.apache.org/flink/flink-docs-stable/ [980000018] Hive 官方文档 | Apache Software Foundation | https://hive.apache.org/ [980000019] ClickHouse 官方文档 | ClickHouse Inc | https://clickhouse.com/docs | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046161', '机器学习应用', '[]', 'SKILL', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046162', '特征平台建设', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046163', '样本生产管道', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046164', '模型训练支持', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046165', '推理服务对接', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046166', 'AI 工程化整合', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046167', '实时特征计算', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046168', '向量检索应用', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046169', '大模型数据支持', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046170', 'AI 项目落地', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045983', 3, 2, NULL),
  ('MED046201', '离线特征生产', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045979', 3, 2, NULL),
  ('MED046202', '特征一致性校验', '[]', 'METHOD', NULL, '["JC-1GKJI777ST"]', 'LLM_GEN', 'SK045979', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046161 机器学习应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046162 特征平台建设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046163 样本生产管道 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046164 模型训练支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046165 推理服务对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046166 AI 工程化整合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046167 实时特征计算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046168 向量检索应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046169 大模型数据支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046170 AI 项目落地 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046201 离线特征生产 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046202 特征一致性校验 | LLM_GEN 待人工补充来源

-- 来源登记: [998000014] BOSS直聘大数据行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-014 大数据 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210184~EXP210201 | 新增 18 条 | 来源清单 [998000014] | 覆盖: 18 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210184', '业务数据分析与报表洞察经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖业务数据分析与报表洞察核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-117O4PSGSM"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210185', '数仓分层建模与ETL开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖数仓分层建模与ETL开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-13B7DIPMTY"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210186', '数据化运营支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖数据化运营支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-13M4SNUWN5"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210187', '财务业务数据分析经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖财务业务数据分析核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-13SPM9AB4E"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210188', '大数据项目管理与交付经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖大数据项目管理与交付核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1402MRBEOM"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210189', '运营数据分析与指标监控经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖运营数据分析与指标监控核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-14CU3KG43U"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210190', '报表平台开发与口径治理经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖报表平台开发与口径治理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-15XF60OGUY"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210191', '商业分析与经营决策支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖商业分析与经营决策支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-17PBLQ3U2I"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210192', '大数据平台开发与调优经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖大数据平台开发与调优核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-17ZM8P9LCD"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210193', '大数据产品规划经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖大数据产品规划核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-19QGSHOOQJ"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210194', '数据治理与元数据管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖数据治理与元数据管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-19QYGQZBY8"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210195', '电商数据分析与大促复盘经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖电商数据分析与大促复盘核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1BQHP78RXI"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210196', '电商数仓开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖电商数仓开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1CTJXLRRH3"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210197', '大数据应用分析与策略输出经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖大数据应用分析与策略输出核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1E9IPEPTOZ"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210198', '用户增长数据分析经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖用户增长数据分析核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1GKJI777ST"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210199', '商业分析与行业洞察经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖商业分析与行业洞察核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-24S46GL5UJ"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210200', '数据开发与实时计算经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖数据开发与实时计算核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2EJZZ893OM"]', 'MINED', NULL, 1, 2, '[998000014]'),
  ('EXP210201', '数据管道开发与调度运维经验', '[]', 'EXPERIENCE', '{"scope":"任职于大数据行业相关职位","evidence_criteria":["简历任职记录覆盖数据管道开发与调度运维核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-YGKU7Y673"]', 'MINED', NULL, 1, 2, '[998000014]');
COMMIT;
-- [REVIEW] EXP210184 业务数据分析与报表洞察经验 待人工复核
-- [REVIEW] EXP210185 数仓分层建模与ETL开发经验 待人工复核
-- [REVIEW] EXP210186 数据化运营支持经验 待人工复核
-- [REVIEW] EXP210187 财务业务数据分析经验 待人工复核
-- [REVIEW] EXP210188 大数据项目管理与交付经验 待人工复核
-- [REVIEW] EXP210189 运营数据分析与指标监控经验 待人工复核
-- [REVIEW] EXP210190 报表平台开发与口径治理经验 待人工复核
-- [REVIEW] EXP210191 商业分析与经营决策支持经验 待人工复核
-- [REVIEW] EXP210192 大数据平台开发与调优经验 待人工复核
-- [REVIEW] EXP210193 大数据产品规划经验 待人工复核
-- [REVIEW] EXP210194 数据治理与元数据管理经验 待人工复核
-- [REVIEW] EXP210195 电商数据分析与大促复盘经验 待人工复核
-- [REVIEW] EXP210196 电商数仓开发经验 待人工复核
-- [REVIEW] EXP210197 大数据应用分析与策略输出经验 待人工复核
-- [REVIEW] EXP210198 用户增长数据分析经验 待人工复核
-- [REVIEW] EXP210199 商业分析与行业洞察经验 待人工复核
-- [REVIEW] EXP210200 数据开发与实时计算经验 待人工复核
-- [REVIEW] EXP210201 数据管道开发与调度运维经验 待人工复核
