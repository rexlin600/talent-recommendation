-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- 行业: BOSS-011 云计算 | Agent N1 | 2026-11-29
-- 来源登记: [960000001] 计算机软件测试员国家职业技能标准 | 人力资源社会保障部·技能人才评价工作网 | https://www.osta.org.cn/zcwj/attachment/20240325_12.pdf
-- 来源登记: [960000002] 计算机程序设计员国家职业技能标准(职业代码4-04-05-01) | 人力资源社会保障部·技能人才评价工作网 | https://www.osta.org.cn/skillStandard
-- 来源登记: [960000003] MDN Web Docs 开发者文档 | Mozilla | https://developer.mozilla.org/zh-CN/
-- 来源登记: [960000004] Android Developers 官方文档 | Google | https://developer.android.com/docs
-- 来源登记: [960000005] Java SE 官方文档 | Oracle | https://docs.oracle.com/en/java/javase/21/
-- 来源登记: [960000006] MySQL 参考手册 | Oracle | https://dev.mysql.com/doc/
-- 来源登记: [960000007] Docker 官方文档 | Docker Inc | https://docs.docker.com/
-- 来源登记: [960000008] Kubernetes 官方文档 | CNCF | https://kubernetes.io/zh-cn/docs/
-- 来源登记: [960000009] Redis 官方文档 | Redis Ltd | https://redis.io/docs/
-- 来源登记: [960000010] Apache Spark 官方文档 | Apache 软件基金会 | https://spark.apache.org/docs/latest/
-- 来源登记: [960000011] Scrum 指南 | Scrum.org | https://scrumguides.org/
-- 来源登记: [960000012] Apache Kafka 官方文档 | Apache 软件基金会 | https://kafka.apache.org/documentation/
-- 来源登记: [960000013] OWASP Web 安全测试指南 | OWASP 基金会 | https://owasp.org/www-project-web-security-testing-guide/
-- 来源登记: [960000014] Git 官方文档 | Software Freedom Conservancy | https://git-scm.com/doc
-- 来源登记: [960000015] Linux man 手册 | kernel.org | https://man7.org/linux/man-pages/
-- 来源登记: [960000016] Apple Developer 官方文档 | Apple | https://developer.apple.com/documentation/
-- 来源登记: [960000017] Figma 帮助中心 | Figma Inc | https://help.figma.com/
-- 来源登记: [960000018] Python 官方文档 | Python 软件基金会 | https://docs.python.org/zh-cn/3/
-- 来源登记: [960000019] WCAG 2.1 无障碍指南 | W3C | https://www.w3.org/TR/WCAG21/
-- 来源登记: [960000020] Google 搜索中心文档(SEO) | Google | https://developers.google.com/search/docs
-- 来源登记: [960000021] Elasticsearch 官方文档 | Elastic | https://www.elastic.co/guide/index.html
-- 来源登记: [960000022] FFmpeg 官方文档 | FFmpeg 项目组 | https://ffmpeg.org/documentation.html
-- 来源登记: [960000023] WebRTC 官方文档 | W3C/Google | https://www.w3.org/TR/webrtc/
-- 来源登记: [960000024] Ethereum 开发者文档 | Ethereum Foundation | https://ethereum.org/zh/developers/docs/
-- 来源登记: [960000025] Go 官方文档 | Google | https://go.dev/doc/
-- 来源登记: [960000026] 人工智能训练师国家职业技能标准 | 人力资源社会保障部·技能人才评价工作网 | https://www.osta.org.cn/skillStandard
-- 来源登记: [960000027] Hugging Face Transformers 文档 | Hugging Face | https://huggingface.co/docs/transformers/index
-- 来源登记: [960000028] PyTorch 官方文档 | PyTorch 基金会 | https://pytorch.org/docs/stable/index.html
-- 来源登记: [960000029] OpenCV 官方文档 | OpenCV.org | https://docs.opencv.org/
-- 来源登记: [960000030] NVIDIA CUDA 文档 | NVIDIA | https://docs.nvidia.com/cuda/
-- 来源登记: [960000031] ROS 2 官方文档 | Open Robotics | https://docs.ros.org/
-- 来源登记: [960000032] MLflow 官方文档 | LF AI & Data | https://mlflow.org/docs/latest/index.html
-- 来源登记: [960000033] NVIDIA TensorRT 文档 | NVIDIA | https://docs.nvidia.com/deeplearning/tensorrt/
-- 来源登记: [960000034] 电子商务师国家职业技能标准 | 人力资源社会保障部·技能人才评价工作网 | https://www.osta.org.cn/skillStandard
-- 来源登记: [960000036] Terraform 官方文档 | HashiCorp | https://developer.hashicorp.com/terraform/docs
-- 来源登记: [960000037] Prometheus 官方文档 | CNCF | https://prometheus.io/docs/
-- BATCH: 行业 BOSS-011 云计算 × 职位 云计算工程师（职位码: JC-13X7BWX1JC）| 2026-11-29 | 编码区间 TOL015071~SK015711 | 来源清单 [960000007]Docker 官方文档 [960000008]Kubernetes 官方文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015710', '云平台架构', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015711', '虚拟化技术', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015607', '弹性伸缩', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015608', '负载均衡配置', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015609', '对象存储应用', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015610', 'CDN 配置优化', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015611', 'VPC 网络规划', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015612', '云资源成本优化', '["FinOps实践"]', 'METHOD', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015613', '云数据库管理', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015710 云平台架构
-- [REVIEW] SK015711 虚拟化技术
-- [REVIEW] SK015607 弹性伸缩
-- [REVIEW] SK015608 负载均衡配置
-- [REVIEW] SK015609 对象存储应用
-- [REVIEW] SK015610 CDN 配置优化
-- [REVIEW] SK015611 VPC 网络规划
-- [REVIEW] MED015612 云资源成本优化
-- [REVIEW] SK015613 云数据库管理
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云计算虚拟化研发工程师（职位码: JC-WJJSYVWXR）| 2026-11-29 | 编码区间 TOL015067~SK015710 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000025]Go 官方文档 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015614', 'KVM 虚拟化', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015615', '容器运行时', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015616', '虚拟化平台开发', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015617', '存储虚拟化', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015618', 'SDN 网络虚拟化', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015619', '性能基准测试', '[]', 'METHOD', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015620', '内核调优', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015614 KVM 虚拟化
-- [REVIEW] SK015615 容器运行时
-- [REVIEW] SK015616 虚拟化平台开发
-- [REVIEW] SK015617 存储虚拟化
-- [REVIEW] SK015618 SDN 网络虚拟化
-- [REVIEW] MED015619 性能基准测试
-- [REVIEW] SK015620 内核调优
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云计算虚拟化运维工程师（职位码: JC-128TL0F8OI）| 2026-11-29 | 编码区间 SK015077~SK015711 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000015]Linux man 手册 | 覆盖: 新增 7/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015621', '裸金属交付', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015622', '虚拟机生命周期管理', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015623', '计算资源调度', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015624', '物理机云化迁移', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015625', '镜像制作管理', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015626', '服务器硬件选型', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015627', '运维值班协作', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015621 裸金属交付
-- [REVIEW] SK015622 虚拟机生命周期管理
-- [REVIEW] SK015623 计算资源调度
-- [REVIEW] SK015624 物理机云化迁移
-- [REVIEW] SK015625 镜像制作管理
-- [REVIEW] SK015626 服务器硬件选型
-- [REVIEW] SK015627 运维值班协作
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云运维工程师（职位码: JC-3K732MCM4）| 2026-11-29 | 编码区间 SK015078~SK032318 | 来源清单 [960000008]Kubernetes 官方文档 [960000015]Linux man 手册 [960000036]Terraform 官方文档 | 覆盖: 新增 3/复用 17 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015628', '上云迁移', '[]', 'SKILL', NULL, '["JC-3K732MCM4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015629', '基础设施即代码', '[]', 'METHOD', NULL, '["JC-3K732MCM4"]', 'STANDARD', NULL, 1, 2, '["960000036"]'),
  ('SK015630', '云账号权限治理', '[]', 'SKILL', NULL, '["JC-3K732MCM4"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015628 上云迁移
-- [REVIEW] SK015630 云账号权限治理
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 SRE（职位码: JC-JLW9U5LKP）| 2026-11-29 | 编码区间 TOL015067~MED045117 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000008]Kubernetes 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000025]Go 官方文档 [960000037]Prometheus 官方文档 | 覆盖: 新增 5/复用 16 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015631', '可观测性建设', '[]', 'SKILL', NULL, '["JC-JLW9U5LKP"]', 'STANDARD', NULL, 1, 2, '["960000037"]'),
  ('MED015632', 'SLO 管理', '[]', 'METHOD', NULL, '["JC-JLW9U5LKP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015633', '混沌工程', '[]', 'METHOD', NULL, '["JC-JLW9U5LKP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015634', '值班响应机制', '[]', 'METHOD', NULL, '["JC-JLW9U5LKP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015635', '故障复盘', '[]', 'METHOD', NULL, '["JC-JLW9U5LKP"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015632 SLO 管理
-- [REVIEW] MED015633 混沌工程
-- [REVIEW] MED015634 值班响应机制
-- [REVIEW] MED015635 故障复盘
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云架构师（职位码: JC-2DWWU0XX4O）| 2026-11-29 | 编码区间 SK015021~SK015710 | 来源清单 [960000008]Kubernetes 官方文档 | 覆盖: 新增 6/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015636', '迁移方案设计', '[]', 'SKILL', NULL, '["JC-2DWWU0XX4O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015637', '云原生架构设计', '[]', 'METHOD', NULL, '["JC-2DWWU0XX4O"]', 'STANDARD', NULL, 1, 2, '["960000008"]'),
  ('SK015638', '混合云设计', '[]', 'SKILL', NULL, '["JC-2DWWU0XX4O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015639', 'Serverless 架构', '[]', 'SKILL', NULL, '["JC-2DWWU0XX4O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015640', '服务网格', '[]', 'SKILL', NULL, '["JC-2DWWU0XX4O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015641', '云安全架构', '[]', 'SKILL', NULL, '["JC-2DWWU0XX4O"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015636 迁移方案设计
-- [REVIEW] SK015638 混合云设计
-- [REVIEW] SK015639 Serverless 架构
-- [REVIEW] SK015640 服务网格
-- [REVIEW] SK015641 云安全架构
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云安全工程师（职位码: JC-V7670S1TE）| 2026-11-29 | 编码区间 SK015077~SK015654 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 | 覆盖: 新增 13/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015642', '云安全基线', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015643', 'IAM 权限治理', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015644', '安全组策略', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015645', '数据加密传输', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015646', '密钥管理', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015647', '云日志审计', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015648', '攻防演练', '[]', 'METHOD', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015649', '漏洞扫描管理', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015650', 'DDoS 防护', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015651', '等保测评', '[]', 'METHOD', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015652', 'WAF 配置', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015653', '安全事件调查', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015654', '渗透测试基础', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015642 云安全基线
-- [REVIEW] SK015643 IAM 权限治理
-- [REVIEW] SK015644 安全组策略
-- [REVIEW] SK015645 数据加密传输
-- [REVIEW] SK015646 密钥管理
-- [REVIEW] SK015647 云日志审计
-- [REVIEW] MED015648 攻防演练
-- [REVIEW] SK015649 漏洞扫描管理
-- [REVIEW] SK015650 DDoS 防护
-- [REVIEW] MED015651 等保测评
-- [REVIEW] SK015652 WAF 配置
-- [REVIEW] SK015653 安全事件调查
-- [REVIEW] SK015654 渗透测试基础
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云原生开发工程师（职位码: JC-27Z69MSKJ5）| 2026-11-29 | 编码区间 SK015056~SK015659 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000005]Java SE 官方文档 [960000007]Docker 官方文档 [960000008]Kubernetes 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000025]Go 官方文档 [960000037]Prometheus 官方文档 | 覆盖: 新增 5/复用 16 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015655', 'DevOps 工具链', '[]', 'SKILL', NULL, '["JC-27Z69MSKJ5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015656', 'API 网关配置', '[]', 'SKILL', NULL, '["JC-27Z69MSKJ5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015657', 'GitOps', '[]', 'METHOD', NULL, '["JC-27Z69MSKJ5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015658', '多集群管理', '[]', 'SKILL', NULL, '["JC-27Z69MSKJ5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015659', '云中间件托管', '[]', 'SKILL', NULL, '["JC-27Z69MSKJ5"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015655 DevOps 工具链
-- [REVIEW] SK015656 API 网关配置
-- [REVIEW] MED015657 GitOps
-- [REVIEW] SK015658 多集群管理
-- [REVIEW] SK015659 云中间件托管
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云解决方案工程师（职位码: JC-15MRU6NP0A）| 2026-11-29 | 编码区间 MED015004~SK015664 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015660', '云架构评估', '[]', 'SKILL', NULL, '["JC-15MRU6NP0A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015661', '云安全方案设计', '[]', 'SKILL', NULL, '["JC-15MRU6NP0A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015662', 'POC 验证', '[]', 'METHOD', NULL, '["JC-15MRU6NP0A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015663', '云产品体系掌握', '[]', 'SKILL', NULL, '["JC-15MRU6NP0A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015664', '演示文档制作', '[]', 'SKILL', NULL, '["JC-15MRU6NP0A"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015660 云架构评估
-- [REVIEW] SK015661 云安全方案设计
-- [REVIEW] MED015662 POC 验证
-- [REVIEW] SK015663 云产品体系掌握
-- [REVIEW] SK015664 演示文档制作
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云计算销售经理（职位码: JC-ZN3X248WR）| 2026-11-29 | 编码区间 MED015004~SK015665 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 1/复用 19 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015665', '云计费模式讲解', '[]', 'SKILL', NULL, '["JC-ZN3X248WR"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015665 云计费模式讲解
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 机房工程师（职位码: JC-13QSPVOJQ1）| 2026-11-29 | 编码区间 SK015021~SK015676 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000015]Linux man 手册 | 覆盖: 新增 11/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015666', '机房建设标准', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015667', '动环监控', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015668', '服务器上架下架', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015669', '综合布线', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015670', '电力与UPS维护', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015671', '机房环境管理', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015672', '机房资产盘点', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015673', '机房出入管理', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015674', '硬件故障更换', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015675', '机房巡检', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015676', '企业数据备份制度', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015666 机房建设标准
-- [REVIEW] SK015667 动环监控
-- [REVIEW] SK015668 服务器上架下架
-- [REVIEW] SK015669 综合布线
-- [REVIEW] SK015670 电力与UPS维护
-- [REVIEW] SK015671 机房环境管理
-- [REVIEW] SK015672 机房资产盘点
-- [REVIEW] SK015673 机房出入管理
-- [REVIEW] SK015674 硬件故障更换
-- [REVIEW] SK015675 机房巡检
-- [REVIEW] SK015676 企业数据备份制度
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 服务器运维工程师（职位码: JC-PYFP36CX2）| 2026-11-29 | 编码区间 TOL015071~SK015678 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000007]Docker 官方文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 [960000036]Terraform 官方文档 | 覆盖: 新增 2/复用 18 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015677', '服务器硬件诊断', '[]', 'SKILL', NULL, '["JC-PYFP36CX2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015678', 'RAID 配置', '[]', 'SKILL', NULL, '["JC-PYFP36CX2"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015677 服务器硬件诊断
-- [REVIEW] SK015678 RAID 配置
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 桌面运维（职位码: JC-118GPEMGBG）| 2026-11-29 | 编码区间 MED015245~SK015687 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015679', '桌面系统装机', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015680', '办公软件支持', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015681', '打印外设维护', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015682', '终端安全管控', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015683', 'AD 域管理', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015684', 'IT工单响应', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015685', '会议设备支持', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015686', 'IT资产台账', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015687', '用户培训指导', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015679 桌面系统装机
-- [REVIEW] SK015680 办公软件支持
-- [REVIEW] SK015681 打印外设维护
-- [REVIEW] SK015682 终端安全管控
-- [REVIEW] SK015683 AD 域管理
-- [REVIEW] SK015684 IT工单响应
-- [REVIEW] SK015685 会议设备支持
-- [REVIEW] SK015686 IT资产台账
-- [REVIEW] SK015687 用户培训指导
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 实施工程师（职位码: FJ-9VTOBXUS8）| 2026-11-29 | 编码区间 SK015021~SK015695 | 来源清单 [960000006]MySQL 参考手册 [960000015]Linux man 手册 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015688', '项目实施交付', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015689', '现场环境部署', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015690', '系统配置调试', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015691', '验收文档编制', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015692', '现场问题处理', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015693', '客户沟通协调', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015694', '实施需求确认', '[]', 'METHOD', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015695', '基础数据导入', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015688 项目实施交付
-- [REVIEW] SK015689 现场环境部署
-- [REVIEW] SK015690 系统配置调试
-- [REVIEW] SK015691 验收文档编制
-- [REVIEW] SK015692 现场问题处理
-- [REVIEW] SK015693 客户沟通协调
-- [REVIEW] MED015694 实施需求确认
-- [REVIEW] SK015695 基础数据导入
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 CDN建设交付工程师（职位码: JC-269AKTIYGD）| 2026-11-29 | 编码区间 SK015021~SK015702 | 来源清单 [960000015]Linux man 手册 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015696', '节点部署管理', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015697', '缓存策略配置', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015698', '回源调度', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015699', '域名接入管理', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015700', '边缘计算', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015701', 'CDN效果评估', '[]', 'METHOD', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015702', '客户上线交付', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015696 节点部署管理
-- [REVIEW] SK015697 缓存策略配置
-- [REVIEW] SK015698 回源调度
-- [REVIEW] SK015699 域名接入管理
-- [REVIEW] SK015700 边缘计算
-- [REVIEW] MED015701 CDN效果评估
-- [REVIEW] SK015702 客户上线交付
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 信息技术主管（职位码: JC-1LUB0N5GNW）| 2026-11-29 | 编码区间 SK015021~SK015708 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 14 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015703', '基础架构规划', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015704', 'IT供应商管理', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015705', '企业网络规划', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015706', '信息安全管理制度', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015707', '信息系统选型', '[]', 'METHOD', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015708', '企业数字化规划', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015703 基础架构规划
-- [REVIEW] SK015704 IT供应商管理
-- [REVIEW] SK015705 企业网络规划
-- [REVIEW] SK015706 信息安全管理制度
-- [REVIEW] MED015707 信息系统选型
-- [REVIEW] SK015708 企业数字化规划
COMMIT;

-- 来源登记: [998000011] BOSS直聘云计算行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-011 云计算 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210124~EXP210139 | 新增 16 条 | 来源清单 [998000011] | 覆盖: 16 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210124', '云平台虚拟化与裸金属交付经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖云平台虚拟化与裸金属交付核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-128TL0F8OI"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210125', '云计算架构设计与迁移经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖云计算架构设计与迁移核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-13X7BWX1JC"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210126', '机房基础设施运维经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖机房基础设施运维核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-13QSPVOJQ1"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210127', '云解决方案设计与售前经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖云解决方案设计与售前核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-15MRU6NP0A"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210128', '企业基础架构管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖企业基础架构管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1LUB0N5GNW"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210129', 'CDN建设与加速交付经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖CDN建设与加速交付核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-269AKTIYGD"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210130', '云原生应用开发与容器化经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖云原生应用开发与容器化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-27Z69MSKJ5"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210131', '云上架构设计与成本优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖云上架构设计与成本优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2DWWU0XX4O"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210132', '云平台运维与告警治理经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖云平台运维与告警治理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-3K732MCM4"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210133', 'SRE稳定性与SLA保障经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖SRE稳定性与SLA保障核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-JLW9U5LKP"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210134', '服务器硬件运维经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖服务器硬件运维核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-PYFP36CX2"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210135', '云安全防护与合规配置经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖云安全防护与合规配置核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-V7670S1TE"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210136', '云计算虚拟化底层研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖云计算虚拟化底层研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-WJJSYVWXR"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210137', '云服务销售与客户拓展经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖云服务销售与客户拓展核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-ZN3X248WR"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210138', '企业IT桌面与终端支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖企业IT桌面与终端支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-118GPEMGBG"]', 'MINED', NULL, 1, 2, '[998000011]'),
  ('EXP210139', '云产品实施交付验收经验', '[]', 'EXPERIENCE', '{"scope":"任职于云计算行业相关职位","evidence_criteria":["简历任职记录覆盖云产品实施交付验收核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-9VTOBXUS8"]', 'MINED', NULL, 1, 2, '[998000011]');
COMMIT;
-- [REVIEW] EXP210124 云平台虚拟化与裸金属交付经验 待人工复核
-- [REVIEW] EXP210125 云计算架构设计与迁移经验 待人工复核
-- [REVIEW] EXP210126 机房基础设施运维经验 待人工复核
-- [REVIEW] EXP210127 云解决方案设计与售前经验 待人工复核
-- [REVIEW] EXP210128 企业基础架构管理经验 待人工复核
-- [REVIEW] EXP210129 CDN建设与加速交付经验 待人工复核
-- [REVIEW] EXP210130 云原生应用开发与容器化经验 待人工复核
-- [REVIEW] EXP210131 云上架构设计与成本优化经验 待人工复核
-- [REVIEW] EXP210132 云平台运维与告警治理经验 待人工复核
-- [REVIEW] EXP210133 SRE稳定性与SLA保障经验 待人工复核
-- [REVIEW] EXP210134 服务器硬件运维经验 待人工复核
-- [REVIEW] EXP210135 云安全防护与合规配置经验 待人工复核
-- [REVIEW] EXP210136 云计算虚拟化底层研发经验 待人工复核
-- [REVIEW] EXP210137 云服务销售与客户拓展经验 待人工复核
-- [REVIEW] EXP210138 企业IT桌面与终端支持经验 待人工复核
-- [REVIEW] EXP210139 云产品实施交付验收经验 待人工复核
