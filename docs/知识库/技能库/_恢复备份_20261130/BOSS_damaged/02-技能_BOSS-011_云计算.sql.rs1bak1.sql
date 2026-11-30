-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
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
-- BATCH: 行业 BOSS-011 云计算 × 职位 云计算工程师（职位码: JC-13X7BWX1JC）| 2026-11-29 | 编码区间 SK015071~SK015615 | 来源清单 [960000007]Docker 官方文档 [960000008]Kubernetes 官方文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015607', '云平台架构', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015608', '虚拟化技术', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015609', '弹性伸缩', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015610', '负载均衡配置', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015611', '对象存储应用', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015612', 'CDN 配置优化', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015613', 'VPC 网络规划', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015614', '云资源成本优化', '["FinOps实践"]', 'METHOD', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015615', '云数据库管理', '[]', 'SKILL', NULL, '["JC-13X7BWX1JC"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015607 云平台架构
-- [REVIEW] SK015608 虚拟化技术
-- [REVIEW] SK015609 弹性伸缩
-- [REVIEW] SK015610 负载均衡配置
-- [REVIEW] SK015611 对象存储应用
-- [REVIEW] SK015612 CDN 配置优化
-- [REVIEW] SK015613 VPC 网络规划
-- [REVIEW] SK015614 云资源成本优化
-- [REVIEW] SK015615 云数据库管理
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云计算虚拟化研发工程师（职位码: JC-WJJSYVWXR）| 2026-11-29 | 编码区间 SK015067~SK015622 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000003]MDN Web Docs 开发者文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000025]Go 官方文档 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015616', 'KVM 虚拟化', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015617', '容器运行时', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015618', '虚拟化平台开发', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015619', '存储虚拟化', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015620', 'SDN 网络虚拟化', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015621', '性能基准测试', '[]', 'METHOD', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015622', '内核调优', '[]', 'SKILL', NULL, '["JC-WJJSYVWXR"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015616 KVM 虚拟化
-- [REVIEW] SK015617 容器运行时
-- [REVIEW] SK015618 虚拟化平台开发
-- [REVIEW] SK015619 存储虚拟化
-- [REVIEW] SK015620 SDN 网络虚拟化
-- [REVIEW] SK015621 性能基准测试
-- [REVIEW] SK015622 内核调优
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云计算虚拟化运维工程师（职位码: JC-128TL0F8OI）| 2026-11-29 | 编码区间 SK015077~SK015629 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000015]Linux man 手册 | 覆盖: 新增 7/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015623', '裸金属交付', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015624', '虚拟机生命周期管理', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015625', '计算资源调度', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015626', '物理机云化迁移', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015627', '镜像制作管理', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015628', '服务器硬件选型', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015629', '运维值班协作', '[]', 'SKILL', NULL, '["JC-128TL0F8OI"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015623 裸金属交付
-- [REVIEW] SK015624 虚拟机生命周期管理
-- [REVIEW] SK015625 计算资源调度
-- [REVIEW] SK015626 物理机云化迁移
-- [REVIEW] SK015627 镜像制作管理
-- [REVIEW] SK015628 服务器硬件选型
-- [REVIEW] SK015629 运维值班协作
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云运维工程师（职位码: JC-3K732MCM4）| 2026-11-29 | 编码区间 SK015078~SK032318 | 来源清单 [960000008]Kubernetes 官方文档 [960000015]Linux man 手册 [960000036]Terraform 官方文档 | 覆盖: 新增 3/复用 17 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015630', '上云迁移', '[]', 'SKILL', NULL, '["JC-3K732MCM4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015631', '基础设施即代码', '[]', 'METHOD', NULL, '["JC-3K732MCM4"]', 'STANDARD', NULL, 1, 2, '["960000036"]'),
  ('SK015632', '云账号权限治理', '[]', 'SKILL', NULL, '["JC-3K732MCM4"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015630 上云迁移
-- [REVIEW] SK015632 云账号权限治理
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 SRE（职位码: JC-JLW9U5LKP）| 2026-11-29 | 编码区间 SK015067~SK045117 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000008]Kubernetes 官方文档 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000025]Go 官方文档 [960000037]Prometheus 官方文档 | 覆盖: 新增 5/复用 16 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015633', '可观测性建设', '[]', 'SKILL', NULL, '["JC-JLW9U5LKP"]', 'STANDARD', NULL, 1, 2, '["960000037"]'),
  ('SK015634', 'SLO 管理', '[]', 'METHOD', NULL, '["JC-JLW9U5LKP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015635', '混沌工程', '[]', 'METHOD', NULL, '["JC-JLW9U5LKP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015636', '值班响应机制', '[]', 'METHOD', NULL, '["JC-JLW9U5LKP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015637', '故障复盘', '[]', 'METHOD', NULL, '["JC-JLW9U5LKP"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015634 SLO 管理
-- [REVIEW] SK015635 混沌工程
-- [REVIEW] SK015636 值班响应机制
-- [REVIEW] SK015637 故障复盘
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云架构师（职位码: JC-2DWWU0XX4O）| 2026-11-29 | 编码区间 SK015021~SK015643 | 来源清单 [960000008]Kubernetes 官方文档 | 覆盖: 新增 6/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015638', '迁移方案设计', '[]', 'SKILL', NULL, '["JC-2DWWU0XX4O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015639', '云原生架构设计', '[]', 'METHOD', NULL, '["JC-2DWWU0XX4O"]', 'STANDARD', NULL, 1, 2, '["960000008"]'),
  ('SK015640', '混合云设计', '[]', 'SKILL', NULL, '["JC-2DWWU0XX4O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015641', 'Serverless 架构', '[]', 'SKILL', NULL, '["JC-2DWWU0XX4O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015642', '服务网格', '[]', 'SKILL', NULL, '["JC-2DWWU0XX4O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015643', '云安全架构', '[]', 'SKILL', NULL, '["JC-2DWWU0XX4O"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015638 迁移方案设计
-- [REVIEW] SK015640 混合云设计
-- [REVIEW] SK015641 Serverless 架构
-- [REVIEW] SK015642 服务网格
-- [REVIEW] SK015643 云安全架构
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云安全工程师（职位码: JC-V7670S1TE）| 2026-11-29 | 编码区间 SK015077~SK015656 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 | 覆盖: 新增 13/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015644', '云安全基线', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015645', 'IAM 权限治理', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015646', '安全组策略', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015647', '数据加密传输', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015648', '密钥管理', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015649', '云日志审计', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015650', '攻防演练', '[]', 'METHOD', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015651', '漏洞扫描管理', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015652', 'DDoS 防护', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015653', '等保测评', '[]', 'METHOD', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015654', 'WAF 配置', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015655', '安全事件调查', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015656', '渗透测试基础', '[]', 'SKILL', NULL, '["JC-V7670S1TE"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015644 云安全基线
-- [REVIEW] SK015645 IAM 权限治理
-- [REVIEW] SK015646 安全组策略
-- [REVIEW] SK015647 数据加密传输
-- [REVIEW] SK015648 密钥管理
-- [REVIEW] SK015649 云日志审计
-- [REVIEW] SK015650 攻防演练
-- [REVIEW] SK015651 漏洞扫描管理
-- [REVIEW] SK015652 DDoS 防护
-- [REVIEW] SK015653 等保测评
-- [REVIEW] SK015654 WAF 配置
-- [REVIEW] SK015655 安全事件调查
-- [REVIEW] SK015656 渗透测试基础
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云原生开发工程师（职位码: JC-27Z69MSKJ5）| 2026-11-29 | 编码区间 SK015056~SK015661 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000005]Java SE 官方文档 [960000007]Docker 官方文档 [960000008]Kubernetes 官方文档 [960000012]Apache Kafka 官方文档 [960000014]Git 官方文档 [960000025]Go 官方文档 [960000037]Prometheus 官方文档 | 覆盖: 新增 5/复用 16 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015657', 'DevOps 工具链', '[]', 'SKILL', NULL, '["JC-27Z69MSKJ5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015658', 'API 网关配置', '[]', 'SKILL', NULL, '["JC-27Z69MSKJ5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015659', 'GitOps', '[]', 'METHOD', NULL, '["JC-27Z69MSKJ5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015660', '多集群管理', '[]', 'SKILL', NULL, '["JC-27Z69MSKJ5"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015661', '云中间件托管', '[]', 'SKILL', NULL, '["JC-27Z69MSKJ5"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015657 DevOps 工具链
-- [REVIEW] SK015658 API 网关配置
-- [REVIEW] SK015659 GitOps
-- [REVIEW] SK015660 多集群管理
-- [REVIEW] SK015661 云中间件托管
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云解决方案工程师（职位码: JC-15MRU6NP0A）| 2026-11-29 | 编码区间 SK015004~SK015666 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015662', '云架构评估', '[]', 'SKILL', NULL, '["JC-15MRU6NP0A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015663', '云安全方案设计', '[]', 'SKILL', NULL, '["JC-15MRU6NP0A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015664', 'POC 验证', '[]', 'METHOD', NULL, '["JC-15MRU6NP0A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015665', '云产品体系掌握', '[]', 'SKILL', NULL, '["JC-15MRU6NP0A"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015666', '演示文档制作', '[]', 'SKILL', NULL, '["JC-15MRU6NP0A"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015662 云架构评估
-- [REVIEW] SK015663 云安全方案设计
-- [REVIEW] SK015664 POC 验证
-- [REVIEW] SK015665 云产品体系掌握
-- [REVIEW] SK015666 演示文档制作
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 云计算销售经理（职位码: JC-ZN3X248WR）| 2026-11-29 | 编码区间 SK015004~SK015667 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 1/复用 19 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015667', '云计费模式讲解', '[]', 'SKILL', NULL, '["JC-ZN3X248WR"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015667 云计费模式讲解
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 机房工程师（职位码: JC-13QSPVOJQ1）| 2026-11-29 | 编码区间 SK015021~SK015678 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000015]Linux man 手册 | 覆盖: 新增 11/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015668', '机房建设标准', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015669', '动环监控', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015670', '服务器上架下架', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015671', '综合布线', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015672', '电力与UPS维护', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015673', '机房环境管理', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015674', '机房资产盘点', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015675', '机房出入管理', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015676', '硬件故障更换', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015677', '机房巡检', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015678', '企业数据备份制度', '[]', 'SKILL', NULL, '["JC-13QSPVOJQ1"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015668 机房建设标准
-- [REVIEW] SK015669 动环监控
-- [REVIEW] SK015670 服务器上架下架
-- [REVIEW] SK015671 综合布线
-- [REVIEW] SK015672 电力与UPS维护
-- [REVIEW] SK015673 机房环境管理
-- [REVIEW] SK015674 机房资产盘点
-- [REVIEW] SK015675 机房出入管理
-- [REVIEW] SK015676 硬件故障更换
-- [REVIEW] SK015677 机房巡检
-- [REVIEW] SK015678 企业数据备份制度
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 服务器运维工程师（职位码: JC-PYFP36CX2）| 2026-11-29 | 编码区间 SK015071~SK015680 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000007]Docker 官方文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 [960000036]Terraform 官方文档 | 覆盖: 新增 2/复用 18 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015679', '服务器硬件诊断', '[]', 'SKILL', NULL, '["JC-PYFP36CX2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015680', 'RAID 配置', '[]', 'SKILL', NULL, '["JC-PYFP36CX2"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015679 服务器硬件诊断
-- [REVIEW] SK015680 RAID 配置
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 桌面运维（职位码: JC-118GPEMGBG）| 2026-11-29 | 编码区间 SK015245~SK015689 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015681', '桌面系统装机', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015682', '办公软件支持', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015683', '打印外设维护', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015684', '终端安全管控', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015685', 'AD 域管理', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015686', 'IT工单响应', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015687', '会议设备支持', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015688', 'IT资产台账', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015689', '用户培训指导', '[]', 'SKILL', NULL, '["JC-118GPEMGBG"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015681 桌面系统装机
-- [REVIEW] SK015682 办公软件支持
-- [REVIEW] SK015683 打印外设维护
-- [REVIEW] SK015684 终端安全管控
-- [REVIEW] SK015685 AD 域管理
-- [REVIEW] SK015686 IT工单响应
-- [REVIEW] SK015687 会议设备支持
-- [REVIEW] SK015688 IT资产台账
-- [REVIEW] SK015689 用户培训指导
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 实施工程师（职位码: FJ-9VTOBXUS8）| 2026-11-29 | 编码区间 SK015021~SK015697 | 来源清单 [960000006]MySQL 参考手册 [960000015]Linux man 手册 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015690', '项目实施交付', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015691', '现场环境部署', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015692', '系统配置调试', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015693', '验收文档编制', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015694', '现场问题处理', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015695', '客户沟通协调', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015696', '实施需求确认', '[]', 'METHOD', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015697', '基础数据导入', '[]', 'SKILL', NULL, '["FJ-9VTOBXUS8"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015690 项目实施交付
-- [REVIEW] SK015691 现场环境部署
-- [REVIEW] SK015692 系统配置调试
-- [REVIEW] SK015693 验收文档编制
-- [REVIEW] SK015694 现场问题处理
-- [REVIEW] SK015695 客户沟通协调
-- [REVIEW] SK015696 实施需求确认
-- [REVIEW] SK015697 基础数据导入
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 CDN建设交付工程师（职位码: JC-269AKTIYGD）| 2026-11-29 | 编码区间 SK015021~SK015704 | 来源清单 [960000015]Linux man 手册 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015698', '节点部署管理', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015699', '缓存策略配置', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015700', '回源调度', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015701', '域名接入管理', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015702', '边缘计算', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015703', 'CDN效果评估', '[]', 'METHOD', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015704', '客户上线交付', '[]', 'SKILL', NULL, '["JC-269AKTIYGD"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015698 节点部署管理
-- [REVIEW] SK015699 缓存策略配置
-- [REVIEW] SK015700 回源调度
-- [REVIEW] SK015701 域名接入管理
-- [REVIEW] SK015702 边缘计算
-- [REVIEW] SK015703 CDN效果评估
-- [REVIEW] SK015704 客户上线交付
COMMIT;
-- BATCH: 行业 BOSS-011 云计算 × 职位 信息技术主管（职位码: JC-1LUB0N5GNW）| 2026-11-29 | 编码区间 SK015021~SK015711 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 14 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015705', '基础架构规划', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015706', 'IT供应商管理', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015707', '企业网络规划', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015708', '信息安全管理制度', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015710', '信息系统选型', '[]', 'METHOD', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015711', '企业数字化规划', '[]', 'SKILL', NULL, '["JC-1LUB0N5GNW"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015705 基础架构规划
-- [REVIEW] SK015706 IT供应商管理
-- [REVIEW] SK015707 企业网络规划
-- [REVIEW] SK015708 信息安全管理制度
-- [REVIEW] SK015710 信息系统选型
-- [REVIEW] SK015711 企业数字化规划
COMMIT;
