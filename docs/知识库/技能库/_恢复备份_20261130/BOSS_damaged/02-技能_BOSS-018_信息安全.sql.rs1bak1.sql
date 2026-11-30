-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 行业: BOSS-018 信息安全 | Agent N1 | 2026-11-29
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
-- 来源登记: [960000038] OWASP ASVS 应用安全验证标准 | OWASP 基金会 | https://owasp.org/www-project-application-security-verification-standard/
-- 来源登记: [960000039] MITRE ATT&CK 攻击知识库 | MITRE | https://attack.mitre.org/
-- 来源登记: [960000040] CWE 通用缺陷枚举 | MITRE | https://cwe.mitre.org/
-- 来源登记: [960000041] NIST SP 800-53 安全控制 | NIST | https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final
-- 来源登记: [960000042] MQTT 协议官网 | OASIS/MQTT.org | https://mqtt.org/
-- 来源登记: [960000043] Modbus 官方规范 | Modbus Organization | https://www.modbus.org/specs.php
-- 来源登记: [960000044] 蓝牙核心规范 | Bluetooth SIG | https://www.bluetooth.com/specifications/specs/
-- 来源登记: [960000045] FreeRTOS 官方文档 | FreeRTOS/AWS | https://www.freertos.org/
-- 来源登记: [960000046] GS1 全球标准(条码/零售) | GS1 | https://www.gs1.org/standards
-- BATCH: 行业 BOSS-018 信息安全 × 职位 网络安全（职位码: FJ-2INCPHMIBY）| 2026-11-29 | 编码区间 SK015077~SK015932 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 [960000041]NIST SP 800-53 安全控制 | 覆盖: 新增 4/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015929', '网络分区分段', '[]', 'SKILL', NULL, '["FJ-2INCPHMIBY"]', 'STANDARD', NULL, 1, 2, '["960000041"]'),
  ('SK015930', '入侵检测规则', '[]', 'SKILL', NULL, '["FJ-2INCPHMIBY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015931', '网络流量分析', '[]', 'SKILL', NULL, '["FJ-2INCPHMIBY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015932', '安全事件响应', '[]', 'SKILL', NULL, '["FJ-2INCPHMIBY"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015930 入侵检测规则
-- [REVIEW] SK015931 网络流量分析
-- [REVIEW] SK015932 安全事件响应
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 信息安全工程师（职位码: LI-1SI3V0L5IJ）| 2026-11-29 | 编码区间 SK015021~EXP015944 | 来源清单 [960000013]OWASP Web 安全测试指南 [960000041]NIST SP 800-53 安全控制 | 覆盖: 新增 12/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015933', 'ISMS 建设', '[]', 'SKILL', NULL, '["LI-1SI3V0L5IJ"]', 'STANDARD', NULL, 1, 2, '["960000041"]'),
  ('MED015934', '安全风险评估', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'STANDARD', NULL, 1, 2, '["960000041"]'),
  ('MED015935', '安全策略制定', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015936', '安全意识培训', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015937', '信息资产梳理', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'STANDARD', NULL, 1, 2, '["960000041"]'),
  ('MED015938', '漏洞闭环管理', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015939', '内部安全审计', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015940', '供应商安全评估', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015941', '安全应急预案', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015942', '等保合规管理', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015943', '安全制度编写', '[]', 'SKILL', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015944', '三年信息安全经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015935 安全策略制定
-- [REVIEW] MED015936 安全意识培训
-- [REVIEW] MED015938 漏洞闭环管理
-- [REVIEW] MED015939 内部安全审计
-- [REVIEW] MED015940 供应商安全评估
-- [REVIEW] MED015941 安全应急预案
-- [REVIEW] MED015942 等保合规管理
-- [REVIEW] SK015943 安全制度编写
-- [REVIEW] EXP015944 三年信息安全经验
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 渗透测试工程师（职位码: JC-V218HQCD6）| 2026-11-29 | 编码区间 SK015077~EXP015957 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000040]CWE 通用缺陷枚举 | 覆盖: 新增 13/复用 6 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015945', '渗透测试执行', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'STANDARD', NULL, 1, 2, '["960000013"]'),
  ('MED015946', '目标信息收集', '[]', 'METHOD', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015947', '漏洞利用', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015948', '提权测试', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015949', '内网渗透', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015950', '渗透测试报告', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015951', '漏洞复测', '[]', 'METHOD', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015952', '渗透测试工具应用', '[]', 'TOOL', NULL, '["JC-V218HQCD6"]', 'STANDARD', NULL, 1, 2, '["960000013"]'),
  ('SK015953', 'SQL 注入', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'STANDARD', NULL, 1, 2, '["960000040"]'),
  ('SK015954', 'XSS 攻防', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'STANDARD', NULL, 1, 2, '["960000040"]'),
  ('SK015955', '逻辑漏洞挖掘', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015956', '社会工程学测试', '[]', 'METHOD', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015957', '两年渗透测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015946 目标信息收集
-- [REVIEW] SK015947 漏洞利用
-- [REVIEW] SK015948 提权测试
-- [REVIEW] SK015949 内网渗透
-- [REVIEW] SK015950 渗透测试报告
-- [REVIEW] MED015951 漏洞复测
-- [REVIEW] SK015955 逻辑漏洞挖掘
-- [REVIEW] MED015956 社会工程学测试
-- [REVIEW] EXP015957 两年渗透测试经验
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全运营（职位码: JC-THR5CPSM）| 2026-11-29 | 编码区间 SK015134~MED015966 | 来源清单 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000039]MITRE ATT&CK 攻击知识库 | 覆盖: 新增 9/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015958', 'SIEM 平台运营', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015959', '告警研判', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015960', '事件分级响应', '[]', 'METHOD', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015961', '攻击封堵处置', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015962', '威胁情报应用', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'STANDARD', NULL, 1, 2, '["960000039"]'),
  ('SK015963', '蜜罐部署', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015964', '安全日志审计', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015965', '安全运营报告', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015966', '安全运营指标', '[]', 'METHOD', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015958 SIEM 平台运营
-- [REVIEW] SK015959 告警研判
-- [REVIEW] MED015960 事件分级响应
-- [REVIEW] SK015961 攻击封堵处置
-- [REVIEW] SK015963 蜜罐部署
-- [REVIEW] SK015964 安全日志审计
-- [REVIEW] SK015965 安全运营报告
-- [REVIEW] MED015966 安全运营指标
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全运维工程师（职位码: JC-1W9W3NHC2J）| 2026-11-29 | 编码区间 SK015078~TOL046792 | 来源清单 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 [960000041]NIST SP 800-53 安全控制 | 覆盖: 新增 6/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015967', '安全设备运维', '[]', 'SKILL', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015968', '安全策略变更', '[]', 'METHOD', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015969', 'HTTPS 证书管理', '[]', 'SKILL', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015970', '特权账号审计', '[]', 'SKILL', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015971', '漏洞修复跟踪', '[]', 'METHOD', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015972', '终端病毒防护', '[]', 'SKILL', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015967 安全设备运维
-- [REVIEW] MED015968 安全策略变更
-- [REVIEW] SK015969 HTTPS 证书管理
-- [REVIEW] SK015970 特权账号审计
-- [REVIEW] MED015971 漏洞修复跟踪
-- [REVIEW] SK015972 终端病毒防护
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全服务工程师（职位码: JC-2DH8A4GFIL）| 2026-11-29 | 编码区间 SK015077~MED046791 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 | 覆盖: 新增 7/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015973', '安全服务交付', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015974', '远程安全评估', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015975', '主机安全检查', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015976', '驻场安全服务', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015977', '安全巡检服务', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015978', '安全服务报告', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015979', '漏洞整改建议', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015973 安全服务交付
-- [REVIEW] SK015974 远程安全评估
-- [REVIEW] SK015975 主机安全检查
-- [REVIEW] SK015976 驻场安全服务
-- [REVIEW] SK015977 安全巡检服务
-- [REVIEW] SK015978 安全服务报告
-- [REVIEW] SK015979 漏洞整改建议
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 等保测评师（职位码: JC-2RLM3FX1A9）| 2026-11-29 | 编码区间 SK015021~MED046791 | 来源清单 [960000013]OWASP Web 安全测试指南 | 覆盖: 新增 10/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015980', '等保测评执行', '[]', 'SKILL', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015981', '等保定级备案', '[]', 'METHOD', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015982', '等保差距分析', '[]', 'METHOD', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015983', '等保测评报告', '[]', 'SKILL', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015984', '等保整改咨询', '[]', 'SKILL', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015985', '安全测评方法', '[]', 'METHOD', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015986', '安全管理制度测评', '[]', 'METHOD', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015987', '安全技术测评', '[]', 'METHOD', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015988', '网络安全法解读', '[]', 'SKILL', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015989', '商用密码应用评估', '[]', 'SKILL', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015980 等保测评执行
-- [REVIEW] MED015981 等保定级备案
-- [REVIEW] MED015982 等保差距分析
-- [REVIEW] SK015983 等保测评报告
-- [REVIEW] SK015984 等保整改咨询
-- [REVIEW] MED015985 安全测评方法
-- [REVIEW] MED015986 安全管理制度测评
-- [REVIEW] MED015987 安全技术测评
-- [REVIEW] SK015988 网络安全法解读
-- [REVIEW] SK015989 商用密码应用评估
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全开发工程师（职位码: JC-11V73F9GOM）| 2026-11-29 | 编码区间 SK015056~SK016001 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000005]Java SE 官方文档 [960000014]Git 官方文档 [960000024]Ethereum 开发者文档 [960000038]OWASP ASVS 应用安全验证标准 [960000040]CWE 通用缺陷枚举 | 覆盖: 新增 12/复用 6 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015990', '安全编码规范', '[]', 'METHOD', NULL, '["JC-11V73F9GOM"]', 'STANDARD', NULL, 1, 2, '["960000038"]'),
  ('MED015991', '代码安全扫描', '[]', 'METHOD', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015992', '动态安全测试', '[]', 'METHOD', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015993', '安全开发生命周期', '[]', 'METHOD', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015994', '组件漏洞审计', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015995', '加密算法应用', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015996', '身份认证开发', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015997', '安全输入校验', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'STANDARD', NULL, 1, 2, '["960000038"]'),
  ('SK015998', '接口安全设计', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015999', '代码审计基础', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016000', '漏洞修复', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016001', '常见漏洞防御', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'STANDARD', NULL, 1, 2, '["960000040"]');
-- [REVIEW] MED015991 代码安全扫描
-- [REVIEW] MED015992 动态安全测试
-- [REVIEW] MED015993 安全开发生命周期
-- [REVIEW] SK015994 组件漏洞审计
-- [REVIEW] SK015995 加密算法应用
-- [REVIEW] SK015996 身份认证开发
-- [REVIEW] SK015998 接口安全设计
-- [REVIEW] SK015999 代码审计基础
-- [REVIEW] SK016000 漏洞修复
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全架构师（职位码: JC-21PAE14K7H）| 2026-11-29 | 编码区间 SK015021~SK032389 | 来源清单 [960000039]MITRE ATT&CK 攻击知识库 | 覆盖: 新增 8/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016002', '零信任架构', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016003', '纵深防御', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016004', '安全域划分', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016005', '边界防护架构', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016006', '数据安全架构', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016007', 'IAM 架构设计', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016008', '威胁建模', '[]', 'METHOD', NULL, '["JC-21PAE14K7H"]', 'STANDARD', NULL, 1, 2, '["960000039"]'),
  ('SK016009', '安全合规架构', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK016002 零信任架构
-- [REVIEW] SK016003 纵深防御
-- [REVIEW] SK016004 安全域划分
-- [REVIEW] SK016005 边界防护架构
-- [REVIEW] SK016006 数据安全架构
-- [REVIEW] SK016007 IAM 架构设计
-- [REVIEW] SK016009 安全合规架构
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 数据安全专家（职位码: JC-1FYRR5LJCS）| 2026-11-29 | 编码区间 SK015021~SK032483 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 9/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED016010', '数据分类分级', '[]', 'METHOD', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016011', '加密存储', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016012', 'DLP 部署', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016013', '隐私计算', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016014', '数据出境评估', '[]', 'METHOD', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016015', '个人信息保护合规', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016016', '数据生命周期安全', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016017', '最小权限原则', '[]', 'METHOD', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016018', '数据访问审计', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED016010 数据分类分级
-- [REVIEW] SK016011 加密存储
-- [REVIEW] SK016012 DLP 部署
-- [REVIEW] SK016013 隐私计算
-- [REVIEW] MED016014 数据出境评估
-- [REVIEW] SK016015 个人信息保护合规
-- [REVIEW] SK016016 数据生命周期安全
-- [REVIEW] MED016017 最小权限原则
-- [REVIEW] SK016018 数据访问审计
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全研究员（职位码: JC-1WF79TAOI）| 2026-11-29 | 编码区间 TOL015067~MED045936 | 来源清单 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000040]CWE 通用缺陷枚举 | 覆盖: 新增 10/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016019', '漏洞挖掘', '[]', 'SKILL', NULL, '["JC-1WF79TAOI"]', 'STANDARD', NULL, 1, 2, '["960000040"]'),
  ('SK016020', '二进制分析', '[]', 'SKILL', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016021', '逆向工程', '[]', 'SKILL', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016022', 'Fuzzing 测试', '[]', 'METHOD', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016023', '漏洞复现', '[]', 'METHOD', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016024', 'CVE 漏洞跟踪', '[]', 'METHOD', NULL, '["JC-1WF79TAOI"]', 'STANDARD', NULL, 1, 2, '["960000040"]'),
  ('SK016025', '漏洞利用开发', '[]', 'SKILL', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016026', '汇编基础', '[]', 'SKILL', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016027', '文献调研', '[]', 'METHOD', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP016028', '两年安全研究经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK016020 二进制分析
-- [REVIEW] SK016021 逆向工程
-- [REVIEW] MED016022 Fuzzing 测试
-- [REVIEW] MED016023 漏洞复现
-- [REVIEW] SK016025 漏洞利用开发
-- [REVIEW] SK016026 汇编基础
-- [REVIEW] MED016027 文献调研
-- [REVIEW] EXP016028 两年安全研究经验
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全合规工程师（职位码: JC-MBQ4W56TU）| 2026-11-29 | 编码区间 SK015021~SK016032 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 4/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED016029', '合规体系搭建', '[]', 'METHOD', NULL, '["JC-MBQ4W56TU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016030', 'ISO27001 体系建设', '[]', 'SKILL', NULL, '["JC-MBQ4W56TU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016031', '法务协同审查', '[]', 'METHOD', NULL, '["JC-MBQ4W56TU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016032', '合规评估报告', '[]', 'SKILL', NULL, '["JC-MBQ4W56TU"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED016029 合规体系搭建
-- [REVIEW] SK016030 ISO27001 体系建设
-- [REVIEW] MED016031 法务协同审查
-- [REVIEW] SK016032 合规评估报告
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 病毒分析（职位码: LG-2I1KGNGNBR）| 2026-11-29 | 编码区间 SK015134~MED016040 | 来源清单 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000039]MITRE ATT&CK 攻击知识库 | 覆盖: 新增 8/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016033', '病毒样本分析', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016034', '恶意代码分析', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016035', '沙箱分析', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016036', '行为特征提取', '[]', 'METHOD', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016037', '查杀规则编写', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016038', '病毒应急清除', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016039', '样本分析报告', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016040', '溯源分析', '[]', 'METHOD', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK016033 病毒样本分析
-- [REVIEW] SK016034 恶意代码分析
-- [REVIEW] SK016035 沙箱分析
-- [REVIEW] MED016036 行为特征提取
-- [REVIEW] SK016037 查杀规则编写
-- [REVIEW] SK016038 病毒应急清除
-- [REVIEW] SK016039 样本分析报告
-- [REVIEW] MED016040 溯源分析
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 WEB安全（职位码: LG-1OZPVJKUNW）| 2026-11-29 | 编码区间 SK015135~SK016047 | 来源清单 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 [960000040]CWE 通用缺陷枚举 | 覆盖: 新增 7/复用 10 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016041', 'Web 漏洞挖掘', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016042', '中间件漏洞', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016043', 'CMS 安全', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016044', '弱口令治理', '[]', 'METHOD', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016045', '挂马处置', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016046', '网页防篡改', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016047', 'Web 日志审计', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK016041 Web 漏洞挖掘
-- [REVIEW] SK016042 中间件漏洞
-- [REVIEW] SK016043 CMS 安全
-- [REVIEW] MED016044 弱口令治理
-- [REVIEW] SK016045 挂马处置
-- [REVIEW] SK016046 网页防篡改
-- [REVIEW] SK016047 Web 日志审计
COMMIT;
-- BATCH: 行业 BOSS-018 信息安全 × 职位 信息安全经理（职位码: JC-10045IRPW4）| 2026-11-29 | 编码区间 SK015021~EXP016051 | 来源清单 [960000041]NIST SP 800-53 安全控制 | 覆盖: 新增 4/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016048', '安全体系建设', '[]', 'SKILL', NULL, '["JC-10045IRPW4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED016049', '安全预算管理', '[]', 'METHOD', NULL, '["JC-10045IRPW4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK016050', '安全团队建设', '[]', 'SKILL', NULL, '["JC-10045IRPW4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP016051', '三年安全管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-10045IRPW4"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK016048 安全体系建设
-- [REVIEW] MED016049 安全预算管理
-- [REVIEW] SK016050 安全团队建设
-- [REVIEW] EXP016051 三年安全管理经验
COMMIT;
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 行业: BOSS-018 信息安全 | Agent N1 | 2026-11-29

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

-- 来源登记: [960000038] OWASP ASVS 应用安全验证标准 | OWASP 基金会 | https://owasp.org/www-project-application-security-verification-standard/

-- 来源登记: [960000039] MITRE ATT&CK 攻击知识库 | MITRE | https://attack.mitre.org/

-- 来源登记: [960000040] CWE 通用缺陷枚举 | MITRE | https://cwe.mitre.org/

-- 来源登记: [960000041] NIST SP 800-53 安全控制 | NIST | https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final

-- 来源登记: [960000042] MQTT 协议官网 | OASIS/MQTT.org | https://mqtt.org/

-- 来源登记: [960000043] Modbus 官方规范 | Modbus Organization | https://www.modbus.org/specs.php

-- 来源登记: [960000044] 蓝牙核心规范 | Bluetooth SIG | https://www.bluetooth.com/specifications/specs/

-- 来源登记: [960000045] FreeRTOS 官方文档 | FreeRTOS/AWS | https://www.freertos.org/

-- 来源登记: [960000046] GS1 全球标准(条码/零售) | GS1 | https://www.gs1.org/standards

-- BATCH: 行业 BOSS-018 信息安全 × 职位 网络安全（职位码: FJ-2INCPHMIBY）| 2026-11-29 | 编码区间 SK015077~SK015932 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 [960000041]NIST SP 800-53 安全控制 | 覆盖: 新增 4/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015929', '网络分区分段', '[]', 'SKILL', NULL, '["FJ-2INCPHMIBY"]', 'STANDARD', NULL, 1, 2, '["960000041"]'),

  ('SK015930', '入侵检测规则', '[]', 'SKILL', NULL, '["FJ-2INCPHMIBY"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015931', '网络流量分析', '[]', 'SKILL', NULL, '["FJ-2INCPHMIBY"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015932', '安全事件响应', '[]', 'SKILL', NULL, '["FJ-2INCPHMIBY"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015930 入侵检测规则

-- [REVIEW] SK015931 网络流量分析

-- [REVIEW] SK015932 安全事件响应

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 信息安全工程师（职位码: LI-1SI3V0L5IJ）| 2026-11-29 | 编码区间 SK015021~EXP015944 | 来源清单 [960000013]OWASP Web 安全测试指南 [960000041]NIST SP 800-53 安全控制 | 覆盖: 新增 12/复用 7 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015933', 'ISMS 建设', '[]', 'SKILL', NULL, '["LI-1SI3V0L5IJ"]', 'STANDARD', NULL, 1, 2, '["960000041"]'),

  ('MED015934', '安全风险评估', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'STANDARD', NULL, 1, 2, '["960000041"]'),

  ('MED015935', '安全策略制定', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015936', '安全意识培训', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015937', '信息资产梳理', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'STANDARD', NULL, 1, 2, '["960000041"]'),

  ('MED015938', '漏洞闭环管理', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015939', '内部安全审计', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015940', '供应商安全评估', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015941', '安全应急预案', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015942', '等保合规管理', '[]', 'METHOD', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015943', '安全制度编写', '[]', 'SKILL', NULL, '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] MED015935 安全策略制定

-- [REVIEW] MED015936 安全意识培训

-- [REVIEW] MED015938 漏洞闭环管理

-- [REVIEW] MED015939 内部安全审计

-- [REVIEW] MED015940 供应商安全评估

-- [REVIEW] MED015941 安全应急预案

-- [REVIEW] MED015942 等保合规管理

-- [REVIEW] SK015943 安全制度编写

-- [REVIEW] EXP015944 三年信息安全经验

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 渗透测试工程师（职位码: JC-V218HQCD6）| 2026-11-29 | 编码区间 SK015077~EXP015957 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000040]CWE 通用缺陷枚举 | 覆盖: 新增 13/复用 6 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015945', '渗透测试执行', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'STANDARD', NULL, 1, 2, '["960000013"]'),

  ('MED015946', '目标信息收集', '[]', 'METHOD', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015947', '漏洞利用', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015948', '提权测试', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015949', '内网渗透', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015950', '渗透测试报告', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015951', '漏洞复测', '[]', 'METHOD', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015952', '渗透测试工具应用', '[]', 'TOOL', NULL, '["JC-V218HQCD6"]', 'STANDARD', NULL, 1, 2, '["960000013"]'),

  ('SK015953', 'SQL 注入', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'STANDARD', NULL, 1, 2, '["960000040"]'),

  ('SK015954', 'XSS 攻防', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'STANDARD', NULL, 1, 2, '["960000040"]'),

  ('SK015955', '逻辑漏洞挖掘', '[]', 'SKILL', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015956', '社会工程学测试', '[]', 'METHOD', NULL, '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] MED015946 目标信息收集

-- [REVIEW] SK015947 漏洞利用

-- [REVIEW] SK015948 提权测试

-- [REVIEW] SK015949 内网渗透

-- [REVIEW] SK015950 渗透测试报告

-- [REVIEW] MED015951 漏洞复测

-- [REVIEW] SK015955 逻辑漏洞挖掘

-- [REVIEW] MED015956 社会工程学测试

-- [REVIEW] EXP015957 两年渗透测试经验

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全运营（职位码: JC-THR5CPSM）| 2026-11-29 | 编码区间 SK015134~MED015966 | 来源清单 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000039]MITRE ATT&CK 攻击知识库 | 覆盖: 新增 9/复用 9 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015958', 'SIEM 平台运营', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015959', '告警研判', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015960', '事件分级响应', '[]', 'METHOD', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015961', '攻击封堵处置', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015962', '威胁情报应用', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'STANDARD', NULL, 1, 2, '["960000039"]'),

  ('SK015963', '蜜罐部署', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015964', '安全日志审计', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015965', '安全运营报告', '[]', 'SKILL', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015966', '安全运营指标', '[]', 'METHOD', NULL, '["JC-THR5CPSM"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015958 SIEM 平台运营

-- [REVIEW] SK015959 告警研判

-- [REVIEW] MED015960 事件分级响应

-- [REVIEW] SK015961 攻击封堵处置

-- [REVIEW] SK015963 蜜罐部署

-- [REVIEW] SK015964 安全日志审计

-- [REVIEW] SK015965 安全运营报告

-- [REVIEW] MED015966 安全运营指标

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全运维工程师（职位码: JC-1W9W3NHC2J）| 2026-11-29 | 编码区间 SK015078~TOL046792 | 来源清单 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 [960000041]NIST SP 800-53 安全控制 | 覆盖: 新增 6/复用 11 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015967', '安全设备运维', '[]', 'SKILL', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015968', '安全策略变更', '[]', 'METHOD', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015969', 'HTTPS 证书管理', '[]', 'SKILL', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015970', '特权账号审计', '[]', 'SKILL', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015971', '漏洞修复跟踪', '[]', 'METHOD', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015972', '终端病毒防护', '[]', 'SKILL', NULL, '["JC-1W9W3NHC2J"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015967 安全设备运维

-- [REVIEW] MED015968 安全策略变更

-- [REVIEW] SK015969 HTTPS 证书管理

-- [REVIEW] SK015970 特权账号审计

-- [REVIEW] MED015971 漏洞修复跟踪

-- [REVIEW] SK015972 终端病毒防护

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全服务工程师（职位码: JC-2DH8A4GFIL）| 2026-11-29 | 编码区间 SK015077~MED046791 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 | 覆盖: 新增 7/复用 9 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015973', '安全服务交付', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015974', '远程安全评估', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015975', '主机安全检查', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015976', '驻场安全服务', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015977', '安全巡检服务', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015978', '安全服务报告', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015979', '漏洞整改建议', '[]', 'SKILL', NULL, '["JC-2DH8A4GFIL"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015973 安全服务交付

-- [REVIEW] SK015974 远程安全评估

-- [REVIEW] SK015975 主机安全检查

-- [REVIEW] SK015976 驻场安全服务

-- [REVIEW] SK015977 安全巡检服务

-- [REVIEW] SK015978 安全服务报告

-- [REVIEW] SK015979 漏洞整改建议

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 等保测评师（职位码: JC-2RLM3FX1A9）| 2026-11-29 | 编码区间 SK015021~MED046791 | 来源清单 [960000013]OWASP Web 安全测试指南 | 覆盖: 新增 10/复用 7 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015980', '等保测评执行', '[]', 'SKILL', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015981', '等保定级备案', '[]', 'METHOD', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015982', '等保差距分析', '[]', 'METHOD', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015983', '等保测评报告', '[]', 'SKILL', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015984', '等保整改咨询', '[]', 'SKILL', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015985', '安全测评方法', '[]', 'METHOD', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015986', '安全管理制度测评', '[]', 'METHOD', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015987', '安全技术测评', '[]', 'METHOD', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015988', '网络安全法解读', '[]', 'SKILL', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015989', '商用密码应用评估', '[]', 'SKILL', NULL, '["JC-2RLM3FX1A9"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015980 等保测评执行

-- [REVIEW] MED015981 等保定级备案

-- [REVIEW] MED015982 等保差距分析

-- [REVIEW] SK015983 等保测评报告

-- [REVIEW] SK015984 等保整改咨询

-- [REVIEW] MED015985 安全测评方法

-- [REVIEW] MED015986 安全管理制度测评

-- [REVIEW] MED015987 安全技术测评

-- [REVIEW] SK015988 网络安全法解读

-- [REVIEW] SK015989 商用密码应用评估

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全开发工程师（职位码: JC-11V73F9GOM）| 2026-11-29 | 编码区间 SK015056~SK016001 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000005]Java SE 官方文档 [960000014]Git 官方文档 [960000024]Ethereum 开发者文档 [960000038]OWASP ASVS 应用安全验证标准 [960000040]CWE 通用缺陷枚举 | 覆盖: 新增 12/复用 6 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015990', '安全编码规范', '[]', 'METHOD', NULL, '["JC-11V73F9GOM"]', 'STANDARD', NULL, 1, 2, '["960000038"]'),

  ('MED015991', '代码安全扫描', '[]', 'METHOD', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015992', '动态安全测试', '[]', 'METHOD', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015993', '安全开发生命周期', '[]', 'METHOD', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015994', '组件漏洞审计', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015995', '加密算法应用', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015996', '身份认证开发', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015997', '安全输入校验', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'STANDARD', NULL, 1, 2, '["960000038"]'),

  ('SK015998', '接口安全设计', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015999', '代码审计基础', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016000', '漏洞修复', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016001', '常见漏洞防御', '[]', 'SKILL', NULL, '["JC-11V73F9GOM"]', 'STANDARD', NULL, 1, 2, '["960000040"]');

-- [REVIEW] MED015991 代码安全扫描

-- [REVIEW] MED015992 动态安全测试

-- [REVIEW] MED015993 安全开发生命周期

-- [REVIEW] SK015994 组件漏洞审计

-- [REVIEW] SK015995 加密算法应用

-- [REVIEW] SK015996 身份认证开发

-- [REVIEW] SK015998 接口安全设计

-- [REVIEW] SK015999 代码审计基础

-- [REVIEW] SK016000 漏洞修复

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全架构师（职位码: JC-21PAE14K7H）| 2026-11-29 | 编码区间 SK015021~SK032389 | 来源清单 [960000039]MITRE ATT&CK 攻击知识库 | 覆盖: 新增 8/复用 9 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK016002', '零信任架构', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016003', '纵深防御', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016004', '安全域划分', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016005', '边界防护架构', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016006', '数据安全架构', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016007', 'IAM 架构设计', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016008', '威胁建模', '[]', 'METHOD', NULL, '["JC-21PAE14K7H"]', 'STANDARD', NULL, 1, 2, '["960000039"]'),

  ('SK016009', '安全合规架构', '[]', 'SKILL', NULL, '["JC-21PAE14K7H"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK016002 零信任架构

-- [REVIEW] SK016003 纵深防御

-- [REVIEW] SK016004 安全域划分

-- [REVIEW] SK016005 边界防护架构

-- [REVIEW] SK016006 数据安全架构

-- [REVIEW] SK016007 IAM 架构设计

-- [REVIEW] SK016009 安全合规架构

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 数据安全专家（职位码: JC-1FYRR5LJCS）| 2026-11-29 | 编码区间 SK015021~SK032483 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 9/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED016010', '数据分类分级', '[]', 'METHOD', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016011', '加密存储', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016012', 'DLP 部署', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016013', '隐私计算', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016014', '数据出境评估', '[]', 'METHOD', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016015', '个人信息保护合规', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016016', '数据生命周期安全', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016017', '最小权限原则', '[]', 'METHOD', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016018', '数据访问审计', '[]', 'SKILL', NULL, '["JC-1FYRR5LJCS"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED016010 数据分类分级

-- [REVIEW] SK016011 加密存储

-- [REVIEW] SK016012 DLP 部署

-- [REVIEW] SK016013 隐私计算

-- [REVIEW] MED016014 数据出境评估

-- [REVIEW] SK016015 个人信息保护合规

-- [REVIEW] SK016016 数据生命周期安全

-- [REVIEW] MED016017 最小权限原则

-- [REVIEW] SK016018 数据访问审计

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全研究员（职位码: JC-1WF79TAOI）| 2026-11-29 | 编码区间 TOL015067~MED045936 | 来源清单 [960000014]Git 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000040]CWE 通用缺陷枚举 | 覆盖: 新增 10/复用 7 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK016019', '漏洞挖掘', '[]', 'SKILL', NULL, '["JC-1WF79TAOI"]', 'STANDARD', NULL, 1, 2, '["960000040"]'),

  ('SK016020', '二进制分析', '[]', 'SKILL', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016021', '逆向工程', '[]', 'SKILL', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016022', 'Fuzzing 测试', '[]', 'METHOD', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016023', '漏洞复现', '[]', 'METHOD', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016024', 'CVE 漏洞跟踪', '[]', 'METHOD', NULL, '["JC-1WF79TAOI"]', 'STANDARD', NULL, 1, 2, '["960000040"]'),

  ('SK016025', '漏洞利用开发', '[]', 'SKILL', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016026', '汇编基础', '[]', 'SKILL', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016027', '文献调研', '[]', 'METHOD', NULL, '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] SK016020 二进制分析

-- [REVIEW] SK016021 逆向工程

-- [REVIEW] MED016022 Fuzzing 测试

-- [REVIEW] MED016023 漏洞复现

-- [REVIEW] SK016025 漏洞利用开发

-- [REVIEW] SK016026 汇编基础

-- [REVIEW] MED016027 文献调研

-- [REVIEW] EXP016028 两年安全研究经验

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 安全合规工程师（职位码: JC-MBQ4W56TU）| 2026-11-29 | 编码区间 SK015021~SK016032 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 4/复用 12 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED016029', '合规体系搭建', '[]', 'METHOD', NULL, '["JC-MBQ4W56TU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016030', 'ISO27001 体系建设', '[]', 'SKILL', NULL, '["JC-MBQ4W56TU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016031', '法务协同审查', '[]', 'METHOD', NULL, '["JC-MBQ4W56TU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016032', '合规评估报告', '[]', 'SKILL', NULL, '["JC-MBQ4W56TU"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED016029 合规体系搭建

-- [REVIEW] SK016030 ISO27001 体系建设

-- [REVIEW] MED016031 法务协同审查

-- [REVIEW] SK016032 合规评估报告

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 病毒分析（职位码: LG-2I1KGNGNBR）| 2026-11-29 | 编码区间 SK015134~MED016040 | 来源清单 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000039]MITRE ATT&CK 攻击知识库 | 覆盖: 新增 8/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK016033', '病毒样本分析', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016034', '恶意代码分析', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016035', '沙箱分析', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016036', '行为特征提取', '[]', 'METHOD', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016037', '查杀规则编写', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016038', '病毒应急清除', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016039', '样本分析报告', '[]', 'SKILL', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016040', '溯源分析', '[]', 'METHOD', NULL, '["LG-2I1KGNGNBR"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK016033 病毒样本分析

-- [REVIEW] SK016034 恶意代码分析

-- [REVIEW] SK016035 沙箱分析

-- [REVIEW] MED016036 行为特征提取

-- [REVIEW] SK016037 查杀规则编写

-- [REVIEW] SK016038 病毒应急清除

-- [REVIEW] SK016039 样本分析报告

-- [REVIEW] MED016040 溯源分析

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 WEB安全（职位码: LG-1OZPVJKUNW）| 2026-11-29 | 编码区间 SK015135~SK016047 | 来源清单 [960000013]OWASP Web 安全测试指南 [960000015]Linux man 手册 [960000040]CWE 通用缺陷枚举 | 覆盖: 新增 7/复用 10 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK016041', 'Web 漏洞挖掘', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016042', '中间件漏洞', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016043', 'CMS 安全', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016044', '弱口令治理', '[]', 'METHOD', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016045', '挂马处置', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016046', '网页防篡改', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016047', 'Web 日志审计', '[]', 'SKILL', NULL, '["LG-1OZPVJKUNW"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK016041 Web 漏洞挖掘

-- [REVIEW] SK016042 中间件漏洞

-- [REVIEW] SK016043 CMS 安全

-- [REVIEW] MED016044 弱口令治理

-- [REVIEW] SK016045 挂马处置

-- [REVIEW] SK016046 网页防篡改

-- [REVIEW] SK016047 Web 日志审计

COMMIT;

-- BATCH: 行业 BOSS-018 信息安全 × 职位 信息安全经理（职位码: JC-10045IRPW4）| 2026-11-29 | 编码区间 SK015021~EXP016051 | 来源清单 [960000041]NIST SP 800-53 安全控制 | 覆盖: 新增 4/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK016048', '安全体系建设', '[]', 'SKILL', NULL, '["JC-10045IRPW4"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED016049', '安全预算管理', '[]', 'METHOD', NULL, '["JC-10045IRPW4"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK016050', '安全团队建设', '[]', 'SKILL', NULL, '["JC-10045IRPW4"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] SK016048 安全体系建设

-- [REVIEW] MED016049 安全预算管理

-- [REVIEW] SK016050 安全团队建设

-- [REVIEW] EXP016051 三年安全管理经验

COMMIT;


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP015944', '三年信息安全经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["LI-1SI3V0L5IJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015957', '两年渗透测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-V218HQCD6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP016028', '两年安全研究经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-1WF79TAOI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP016051', '三年安全管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-10045IRPW4"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 4 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。

-- 来源登记: [998000018] BOSS直聘信息安全行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-018 信息安全 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210256~EXP210266 | 新增 11 条 | 来源清单 [998000018] | 覆盖: 11 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210256', '网络边界安全防护运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖网络边界安全防护运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-2INCPHMIBY"]', 'MINED', NULL, 1, 2, '[998000018]'),
  ('EXP210257', '安全工具与检测引擎开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖安全工具与检测引擎开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-11V73F9GOM"]', 'MINED', NULL, 1, 2, '[998000018]'),
  ('EXP210258', '数据安全治理与脱敏落地经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖数据安全治理与脱敏落地核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1FYRR5LJCS"]', 'MINED', NULL, 1, 2, '[998000018]'),
  ('EXP210259', '安全设备运维与策略调优经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖安全设备运维与策略调优核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1W9W3NHC2J"]', 'MINED', NULL, 1, 2, '[998000018]'),
  ('EXP210260', '安全体系架构设计经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖安全体系架构设计核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-21PAE14K7H"]', 'MINED', NULL, 1, 2, '[998000018]'),
  ('EXP210261', '红蓝对抗与应急响应经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖红蓝对抗与应急响应核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2DH8A4GFIL"]', 'MINED', NULL, 1, 2, '[998000018]'),
  ('EXP210262', '等保测评与合规咨询经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖等保测评与合规咨询核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2RLM3FX1A9"]', 'MINED', NULL, 1, 2, '[998000018]'),
  ('EXP210263', '安全合规治理与制度建设经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖安全合规治理与制度建设核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-MBQ4W56TU"]', 'MINED', NULL, 1, 2, '[998000018]'),
  ('EXP210264', '安全事件监测与SOAR运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖安全事件监测与SOAR运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-THR5CPSM"]', 'MINED', NULL, 1, 2, '[998000018]'),
  ('EXP210265', 'Web安全漏洞挖掘与修复经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖Web安全漏洞挖掘与修复核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LG-1OZPVJKUNW"]', 'MINED', NULL, 1, 2, '[998000018]'),
  ('EXP210266', '病毒分析与样本研判经验', '[]', 'EXPERIENCE', '{"scope":"任职于信息安全行业相关职位","evidence_criteria":["简历任职记录覆盖病毒分析与样本研判核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LG-2I1KGNGNBR"]', 'MINED', NULL, 1, 2, '[998000018]');
COMMIT;
-- [REVIEW] EXP210256 网络边界安全防护运营经验 待人工复核
-- [REVIEW] EXP210257 安全工具与检测引擎开发经验 待人工复核
-- [REVIEW] EXP210258 数据安全治理与脱敏落地经验 待人工复核
-- [REVIEW] EXP210259 安全设备运维与策略调优经验 待人工复核
-- [REVIEW] EXP210260 安全体系架构设计经验 待人工复核
-- [REVIEW] EXP210261 红蓝对抗与应急响应经验 待人工复核
-- [REVIEW] EXP210262 等保测评与合规咨询经验 待人工复核
-- [REVIEW] EXP210263 安全合规治理与制度建设经验 待人工复核
-- [REVIEW] EXP210264 安全事件监测与SOAR运营经验 待人工复核
-- [REVIEW] EXP210265 Web安全漏洞挖掘与修复经验 待人工复核
-- [REVIEW] EXP210266 病毒分析与样本研判经验 待人工复核
