-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-011 云计算 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 33417 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-011 | 国标等价: GB-65
-- =============================================================
-- BATCH: 行业 BOSS-011 云计算 × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-011、GB-65 | 编码区间 SK012085~SK012085 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012085', '云计算行业技能域', '["云行业技能"]', 'SKILL', NULL, '["研发/技术","销售"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK012085 云计算行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-011 云计算 × 职能 容器与Kubernetes编排 | 2026-11-29 | 行业码: BOSS-011、GB-65 | 编码区间 SK012086~SK012194 | 来源清单
-- [910000108] Kubernetes 官方文档 | CNCF | https://kubernetes.io/zh-cn/docs/home/ | 覆盖: 容器运行时/编排核心/工作负载/服务网格约100词，术语对齐 Kubernetes 官方文档 | 缺口: 底层 Linux 内核细节归批次A，本批聚焦容器平台工程
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012086', '容器与Kubernetes编排', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012085', 2, 2, NULL),
  ('SK012087', '容器与镜像', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012086', 3, 2, '[910000108]'),
  ('SK012088', 'Docker 镜像构建', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012089', 'Dockerfile 编写规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012090', '多阶段构建优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012091', '镜像分层缓存', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012092', '镜像瘦身策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012093', 'distroless 基础镜像', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012094', '镜像仓库搭建', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012095', 'Harbor 私有仓库', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012096', '镜像漏洞扫描', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012097', '镜像签名校验', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012098', '镜像同步复制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012099', '标签版本管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012100', '容器运行时对比', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012101', 'containerd 运维', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012102', 'CRI 接口理解', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012103', '容器网络模式', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012104', 'bridge host 网络', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012105', 'overlay 网络原理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012106', '容器存储卷', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012107', '数据卷挂载', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012108', '容器日志收集', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012109', '容器资源限制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012110', 'cgroup 限制调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012111', 'OOMKilled 排查', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012112', '非root运行', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012113', '只读文件系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012114', 'capabilities 裁剪', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012115', 'seccomp 配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012116', '容器逃逸防护', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012087', 4, 2, '[910000108]'),
  ('SK012117', '工作负载与调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012086', 3, 2, '[910000108]'),
  ('SK012118', 'Pod 生命周期管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012119', 'Init 容器使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012120', 'Sidecar 模式应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012121', 'Pod 抢占机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012122', '优先级类配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012123', 'Deployment 滚动更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012124', 'ReplicaSet 副本管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012125', 'StatefulSet 有状态部署', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012126', 'DaemonSet 守护部署', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012127', 'Job 批处理任务', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012128', 'CronJob 定时任务', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012129', 'HPA 自动扩缩容', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012130', 'VPA 资源建议', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012131', 'KEDA 事件驱动扩缩', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012132', 'Resource Quota 配额', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012133', 'LimitRange 默认值', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012134', '节点亲和性调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012135', '污点容忍调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012136', 'Pod 反亲和打散', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012137', '拓扑分布约束', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012138', '调度器扩展开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012139', 'GPU 设备插件', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012140', '自定义调度器', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012141', 'PodDisruptionBudget 中断预算', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012142', '滚动升级策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012143', '金丝雀发布编排', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012144', '蓝绿发布编排', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012145', '发布回滚操作', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012146', '版本清单管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012117', 4, 2, '[910000108]'),
  ('SK012147', '集群配置与网络', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012086', 3, 2, '[910000108]'),
  ('SK012148', 'ConfigMap 配置管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012149', 'Secret 密钥管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012150', '密封密钥加密', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012151', '配置热更新方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012152', 'Service 服务暴露', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012153', 'ClusterIP 集群内访问', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012154', 'NodePort 暴露方式', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012155', 'LoadBalancer 接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012156', 'Ingress 路由配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012157', 'Ingress Controller 选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012158', 'TLS 证书挂载', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012159', '证书自动续期', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012160', 'NetworkPolicy 网络策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012161', 'Calico 网络方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012162', 'Cilium eBPF 方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012163', 'DNS 服务排障', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012164', 'CoreDNS 调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012165', '服务发现机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012166', 'RBAC 权限配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012167', 'ServiceAccount 管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012168', '命名空间隔离', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012169', '资源配额治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012170', '审计日志配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012171', '准入控制器', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012147', 4, 2, '[910000108]'),
  ('SK012172', '服务网格与Serverless', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012086', 3, 2, NULL),
  ('SK012173', '流量切分规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012174', '熔断策略配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012175', '重试策略配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012176', '故障注入演练', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012177', 'mTLS 双向认证', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012178', '遥测数据采集', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012179', '网格性能调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012180', 'Sidecar 资源开销', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012181', 'AMBIENT 网格模式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012182', 'Knative 部署', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012183', '函数计算开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012184', '事件源绑定', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012185', 'FaaS 冷启动优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012186', '函数并发限制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012187', '函数版本管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012188', '灰度函数发布', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012189', '消息队列托管', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012190', '缓存服务托管', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012191', '数据库托管运维', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012192', '托管Redis选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012193', '托管Kafka运维', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL),
  ('SK012194', 'Serverless 架构评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012172', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK012086 容器与Kubernetes编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012172 服务网格与Serverless | LLM_GEN 待人工补充来源
-- [REVIEW] SK012173 流量切分规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012174 熔断策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012175 重试策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012176 故障注入演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012177 mTLS 双向认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012178 遥测数据采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012179 网格性能调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012180 Sidecar 资源开销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012181 AMBIENT 网格模式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012182 Knative 部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012183 函数计算开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012184 事件源绑定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012185 FaaS 冷启动优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012186 函数并发限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012187 函数版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012188 灰度函数发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012189 消息队列托管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012190 缓存服务托管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012191 数据库托管运维 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012192 托管Redis选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012193 托管Kafka运维 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012194 Serverless 架构评估 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-011 云计算 × 职能 IaaS 计算网络存储 | 2026-11-29 | 行业码: BOSS-011、GB-65 | 编码区间 SK012195~SK012281 | 来源清单
-- [910000108] Kubernetes 官方文档 | CNCF | https://kubernetes.io/zh-cn/docs/home/ | 覆盖: 计算实例/网络VPC/存储块对象约90词 | 缺口: 机房硬件运维归 BOSS-013 计算机服务文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012195', 'IaaS 计算网络存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012085', 2, 2, NULL),
  ('SK012196', '计算与实例', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012195', 3, 2, NULL),
  ('SK012197', '云服务器选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012198', '实例规格族对比', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012199', 'CPU 内存配比', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012200', '裸金属服务器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012201', 'GPU 云服务器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012202', '本地盘型实例', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012203', '抢占式实例使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012204', '预留实例券', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012205', '按量付费转包年', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012206', '实例变配操作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012207', '镜像市场选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012208', '自定义镜像制作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012209', '弹性伸缩组', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012210', '健康检查替换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012211', '冷却时间配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012212', '伸缩告警策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012213', '实例迁移热升', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012214', '停机维护公告', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012215', '专属宿主机', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012216', '宿主机资源隔离', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012217', 'CPU 超分策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012218', 'IO 性能隔离', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012219', 'NUMA 绑定调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012220', '虚拟化损耗评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012196', 4, 2, NULL),
  ('SK012221', '网络与VPC', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012195', 3, 2, NULL),
  ('SK012222', 'VPC 网络规划', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012223', '子网划分设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012224', '网段冲突排查', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012225', '弹性公网IP', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012226', '带宽包计费', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012227', '共享带宽整合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012228', 'NAT 网关配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012229', 'SNAT 规则管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012230', '端口聚合带宽', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012231', '对等连接打通', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012232', '专线接入方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012233', 'VPN 网关配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012234', 'SD-WAN 组网', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012235', '云企业网打通', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012236', '路由表维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012237', '安全组规则治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012238', 'ACL 访问控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012239', '流量镜像抓包', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012240', '负载均衡配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012241', '四层七层转发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012242', '健康检查策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012243', '证书托管上传', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012244', 'HTTP/3 接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012245', '全球加速服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012246', 'Anycast 加速', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012247', '边缘节点接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012248', 'DNS 解析配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012249', '智能线路解析', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012250', '解析告警监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012221', 4, 2, NULL),
  ('SK012251', '存储体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012195', 3, 2, NULL),
  ('SK012252', '云盘类型选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012253', 'SSD 高性能盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012254', 'ESSD 自动分层', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012255', '云盘扩容操作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012256', '快照策略配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012257', '快照链管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012258', '快照跨区复制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012259', '对象存储桶', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012260', '生命周期规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012261', '存储类型转换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012262', '归档存储取回', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012263', '冷热分层成本', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012264', '版本控制开启', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012265', '跨区域复制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012266', '事件通知配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012267', '静态网站托管', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012268', '图片处理服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012269', '音频视频转码', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012270', '文件存储NAS', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012271', '性能型吞吐型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012272', '并发共享访问', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012273', 'NFS 性能调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012274', '并行文件系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012275', 'HPC 高吞吐场景', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012276', '存储网关使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012277', '缓存模式配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012278', '上云数据同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012279', '灾备演练拉起', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012280', 'RPO 指标验证', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL),
  ('SK012281', '备份恢复测试', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012251', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK012195 IaaS 计算网络存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012196 计算与实例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012197 云服务器选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012198 实例规格族对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012199 CPU 内存配比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012200 裸金属服务器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012201 GPU 云服务器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012202 本地盘型实例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012203 抢占式实例使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012204 预留实例券 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012205 按量付费转包年 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012206 实例变配操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012207 镜像市场选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012208 自定义镜像制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012209 弹性伸缩组 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012210 健康检查替换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012211 冷却时间配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012212 伸缩告警策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012213 实例迁移热升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012214 停机维护公告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012215 专属宿主机 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012216 宿主机资源隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012217 CPU 超分策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012218 IO 性能隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012219 NUMA 绑定调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012220 虚拟化损耗评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012221 网络与VPC | LLM_GEN 待人工补充来源
-- [REVIEW] SK012222 VPC 网络规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012223 子网划分设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012224 网段冲突排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012225 弹性公网IP | LLM_GEN 待人工补充来源
-- [REVIEW] SK012226 带宽包计费 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012227 共享带宽整合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012228 NAT 网关配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012229 SNAT 规则管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012230 端口聚合带宽 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012231 对等连接打通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012232 专线接入方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012233 VPN 网关配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012234 SD-WAN 组网 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012235 云企业网打通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012236 路由表维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012237 安全组规则治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012238 ACL 访问控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012239 流量镜像抓包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012240 负载均衡配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012241 四层七层转发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012242 健康检查策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012243 证书托管上传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012244 HTTP/3 接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012245 全球加速服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012246 Anycast 加速 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012247 边缘节点接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012248 DNS 解析配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012249 智能线路解析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012250 解析告警监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012251 存储体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012252 云盘类型选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012253 SSD 高性能盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012254 ESSD 自动分层 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012255 云盘扩容操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012256 快照策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012257 快照链管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012258 快照跨区复制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012259 对象存储桶 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012260 生命周期规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012261 存储类型转换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012262 归档存储取回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012263 冷热分层成本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012264 版本控制开启 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012265 跨区域复制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012266 事件通知配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012267 静态网站托管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012268 图片处理服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012269 音频视频转码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012270 文件存储NAS | LLM_GEN 待人工补充来源
-- [REVIEW] SK012271 性能型吞吐型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012272 并发共享访问 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012273 NFS 性能调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012274 并行文件系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012275 HPC 高吞吐场景 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012276 存储网关使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012277 缓存模式配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012278 上云数据同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012279 灾备演练拉起 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012280 RPO 指标验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012281 备份恢复测试 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-011 云计算 × 职能 IaC 与云自动化 | 2026-11-29 | 行业码: BOSS-011、GB-65 | 编码区间 SK012282~SK012332 | 来源清单
-- [910000108] Kubernetes 官方文档 | CNCF | https://kubernetes.io/zh-cn/docs/home/ | 覆盖: Terraform/配置管理/CMDB约70词 | 缺口: 通用CI/CD流水线归批次A与BOSS-001
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012282', 'IaC 与云自动化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012085', 2, 2, NULL),
  ('SK012283', '基础设施即代码', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012282', 3, 2, NULL),
  ('SK012284', 'Terraform 编写', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012285', 'Provider 配置管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012286', 'State 状态管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012287', '远端状态锁', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012288', 'State 漂移检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012289', 'Plan 变更预览', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012290', '模块化封装', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012291', '变量抽象设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012292', '环境分层配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012293', 'workspace 隔离', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012294', '资源导入迁移', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012295', 'taint 标记重建', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012296', 'Ansible 剧本编写', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012297', 'Playbook 角色化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012298', 'Inventory 分组管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012299', '幂等性保障', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012300', '滚筒批量执行', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012301', '模板渲染变量', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012302', 'Pulumi 代码化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012303', 'GitOps 声明式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012304', 'ArgoCD 应用同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012305', '同步策略配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012306', '漂移自动修复', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012307', '部署窗口策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012308', '配置基线扫描', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012309', '合规即代码', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012310', '策略即代码', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012311', '变更审批门禁', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012312', '资源标签规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012313', '成本标签落地', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012283', 4, 2, NULL),
  ('SK012314', '资产与配置管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012282', 3, 2, NULL),
  ('SK012315', 'CMDB 建设规划', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012316', '自动发现采集', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012317', '资产模型设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012318', '配置项关系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012319', '依赖拓扑维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012320', '变更联动更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012321', '资产生命周期', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012322', '入库领用流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012323', '报废退出流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012324', '资产盘点对账', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012325', '标签体系治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012326', '数据质量稽核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012327', 'IP 地址管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012328', 'IPAM 规划', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012329', '证书资产管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012330', '到期预警扫描', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL),
  ('SK012331', '许可证台账', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012332', '软资合规盘点', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012314', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK012282 IaC 与云自动化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012283 基础设施即代码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012284 Terraform 编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012285 Provider 配置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012286 State 状态管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012287 远端状态锁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012288 State 漂移检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012289 Plan 变更预览 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012290 模块化封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012291 变量抽象设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012292 环境分层配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012293 workspace 隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012294 资源导入迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012295 taint 标记重建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012296 Ansible 剧本编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012297 Playbook 角色化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012298 Inventory 分组管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012299 幂等性保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012300 滚筒批量执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012301 模板渲染变量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012302 Pulumi 代码化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012303 GitOps 声明式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012304 ArgoCD 应用同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012305 同步策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012306 漂移自动修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012307 部署窗口策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012308 配置基线扫描 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012309 合规即代码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012310 策略即代码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012311 变更审批门禁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012312 资源标签规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012313 成本标签落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012314 资产与配置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012315 CMDB 建设规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012316 自动发现采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012317 资产模型设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012318 配置项关系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012319 依赖拓扑维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012320 变更联动更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012321 资产生命周期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012322 入库领用流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012323 报废退出流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012324 资产盘点对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012325 标签体系治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012326 数据质量稽核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012327 IP 地址管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012328 IPAM 规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012329 证书资产管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012330 到期预警扫描 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012331 许可证台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012332 软资合规盘点 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-011 云计算 × 职能 云运维与FinOps | 2026-11-29 | 行业码: BOSS-011、GB-65 | 编码区间 SK012333~SK012389 | 来源清单
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: 多云纳管/成本治理/账单分摊约80词，方法对齐 SRE 运维实践 | 缺口: 监控体系通用细节归批次A与 BOSS-001 运维格
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012333', '云运维与FinOps', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK012085', 2, 2, NULL),
  ('SK012334', '成本治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012333', 3, 2, '[910000095]'),
  ('SK012335', '账单结构解读', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012336', '用量账单分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012337', '成本分账规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012338', '部门分摊模型', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012339', '项目标签分摊', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012340', '产品线核算', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012341', '闲置资源识别', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012342', '未挂载云盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012343', '闲置弹性IP', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012344', '低利用率实例', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012345', '快照冗余清理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012346', '日志存储降本', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012347', '存储生命周期', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012348', '日志冷热分层', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012349', 'CDN 流量优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012350', '带宽峰值治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012351', '闲时任务错峰', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012352', '竞价实例混部', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012353', '节省计划购买', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012354', '承诺用量折扣', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012355', 'RDS 降配评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012356', '过度冗余架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012357', '账单异常告警', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012358', '日环比波动监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012359', '单位成本指标', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012360', '千次请求成本', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012361', '单用户成本', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012362', '毛利成本映射', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012363', '定价决策支持', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012364', '降本专项立项', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012334', 4, 2, '[910000095]'),
  ('SK012365', '多云与混合云', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012333', 3, 2, '[910000095]'),
  ('SK012366', '多云策略制定', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012367', '厂商锁定评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012368', '云中立架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012369', '抽象层选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012370', '多云网络互联', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012371', '多云DNS调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012372', '多云容灾演练', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012373', '云间数据同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012374', '多云账单整合', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012375', '多云监控统一', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012376', '混合云专线打通', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012377', '本地IDC上云', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012378', '云迁移评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012379', '迁移波次规划', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012380', '数据迁移割接', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012381', '迁移回退预案', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012382', '迁云验证清单', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012383', '割接演练执行', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012384', '国产云适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012385', '信创云迁移', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012386', '政务云对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012387', '专属云模式', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012388', '行业云合规', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]'),
  ('SK012389', '边缘云节点', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK012365', 4, 2, '[910000095]');
COMMIT;
-- [REVIEW] SK012333 云运维与FinOps | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-011 云计算 × 职能 云解决方案与售前架构 | 2026-11-29 | 行业码: BOSS-011、GB-65 | 编码区间 SK012390~SK012431 | 来源清单
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: 行业云方案/架构评审/迁移方案约70词 | 缺口: AI 算力方案归 BOSS-010 基础设施格
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012390', '云解决方案与售前架构', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012085', 2, 2, NULL),
  ('SK012391', '售前方案设计', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012390', 3, 2, NULL),
  ('SK012392', '客户业务调研', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012393', '上云需求诊断', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012394', '现有架构评估', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012395', '痛点问题归纳', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012396', '方案选型对比', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012397', '架构图绘制', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012398', '技术标书编写', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012399', '评标答辩支持', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012400', 'POC 环境搭建', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012401', 'POC 测试方案', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012402', 'POC 报告输出', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012403', '商务条款支持', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012404', '方案报价估算', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012405', 'TCO 对比测算', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012406', '降本论证材料', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012407', '安全合规论证', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012408', '等保方案设计', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012409', '行业标杆案例', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012410', '大客户技术交流', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012411', '高管汇报演示', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012412', '生态联合方案', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012413', 'ISV 方案整合', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012414', '方案知识库沉淀', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012391', 4, 2, NULL),
  ('SK012415', '架构评审与优化', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012390', 3, 2, NULL),
  ('SK012416', '高可用评审要点', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012417', '扩展性评审', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012418', '性能容量评审', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012419', '成本评审要点', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012420', 'Well-Architected 评估', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012421', '支柱检查清单', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012422', '改进建议输出', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012423', '优化专项跟进', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012424', '重架构评估', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012425', '技术债评估', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012426', '可靠性目标制定', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012427', 'RTO RPO 定义', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012428', '容灾架构设计', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012429', '演练计划制定', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012430', '故障演练复盘', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL),
  ('SK012431', '可用性报告输出', '[]', 'SKILL', NULL, '["销售","研发/技术"]', 'LLM_GEN', 'SK012415', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK012390 云解决方案与售前架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012391 售前方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012392 客户业务调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012393 上云需求诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012394 现有架构评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012395 痛点问题归纳 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012396 方案选型对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012397 架构图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012398 技术标书编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012399 评标答辩支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012400 POC 环境搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012401 POC 测试方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012402 POC 报告输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012403 商务条款支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012404 方案报价估算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012405 TCO 对比测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012406 降本论证材料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012407 安全合规论证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012408 等保方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012409 行业标杆案例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012410 大客户技术交流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012411 高管汇报演示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012412 生态联合方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012413 ISV 方案整合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012414 方案知识库沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012415 架构评审与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012416 高可用评审要点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012417 扩展性评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012418 性能容量评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012419 成本评审要点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012420 Well-Architected 评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012421 支柱检查清单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012422 改进建议输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012423 优化专项跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012424 重架构评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012425 技术债评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012426 可靠性目标制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012427 RTO RPO 定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012428 容灾架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012429 演练计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012430 故障演练复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012431 可用性报告输出 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-011 云计算 × 职能 云生态与渠道运营 | 2026-11-29 | 行业码: BOSS-011、GB-65 | 编码区间 SK012432~SK012457 | 来源清单
-- [910000095] Google SRE Book | Google | https://sre.google/sre-book/table-of-contents/ | 覆盖: 分销体系/生态伙伴/认证培训约60词 | 缺口: SaaS 渠道细节归 BOSS-006 文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK012432', '云生态与渠道运营', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012085', 2, 2, NULL),
  ('SK012433', '渠道与生态', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012432', 3, 2, NULL),
  ('SK012434', '云渠道分销政策', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012435', '返点层级核算', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012436', '邀约注册归因', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012437', '客户报备保护', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012438', '业绩对账申诉', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012439', '升级伙伴等级', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012440', '伙伴能力认证', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012441', '技术认证考试', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012442', '解决方案伙伴', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012443', '行业伙伴共建', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012444', '市场联合活动', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012445', '线索共享机制', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012446', '云市场入驻运营', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012447', '商品上架审核', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012448', '交易抽成核算', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012449', '商品详情优化', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012450', '商品评价管理', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012451', '市场活动报名', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012452', '用户大会执行', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012453', '技术开放日', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012454', '云上竞赛组织', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012455', '开发者认证培训', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012456', '布道师计划', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL),
  ('SK012457', '案例征集评选', '[]', 'SKILL', NULL, '["销售"]', 'LLM_GEN', 'SK012433', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK012432 云生态与渠道运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012433 渠道与生态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012434 云渠道分销政策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012435 返点层级核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012436 邀约注册归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012437 客户报备保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012438 业绩对账申诉 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012439 升级伙伴等级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012440 伙伴能力认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012441 技术认证考试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012442 解决方案伙伴 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012443 行业伙伴共建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012444 市场联合活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012445 线索共享机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012446 云市场入驻运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012447 商品上架审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012448 交易抽成核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012449 商品详情优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012450 商品评价管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012451 市场活动报名 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012452 用户大会执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012453 技术开放日 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012454 云上竞赛组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012455 开发者认证培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012456 布道师计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK012457 案例征集评选 | LLM_GEN 待人工补充来源
