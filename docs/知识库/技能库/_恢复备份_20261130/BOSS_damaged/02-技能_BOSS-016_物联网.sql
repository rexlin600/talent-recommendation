-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- 行业: BOSS-016 物联网 | Agent N1 | 2026-11-29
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
-- 来源登记: [960000042] MQTT 协议官网 | OASIS/MQTT.org | https://mqtt.org/
-- 来源登记: [960000043] Modbus 官方规范 | Modbus Organization | https://www.modbus.org/specs.php
-- 来源登记: [960000044] 蓝牙核心规范 | Bluetooth SIG | https://www.bluetooth.com/specifications/specs/
-- 来源登记: [960000045] FreeRTOS 官方文档 | FreeRTOS/AWS | https://www.freertos.org/
-- BATCH: 行业 BOSS-016 物联网 × 职位 物联网工程师（职位码: JC-24JP9ICC64）| 2026-11-29 | 编码区间 TOL015070~MED046360 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000007]Docker 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000042]MQTT 协议官网 | 覆盖: 新增 15/复用 5 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015709', '物联网架构', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015712', '设备接入管理', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015713', 'MQTT 协议应用', '["MQTT"]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'STANDARD', NULL, 1, 2, '["960000042"]'),
  ('SK015714', 'CoAP 协议', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015715', '物联网通信协议', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015716', '边缘网关配置', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015717', '传感器数据采集', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015718', '设备影子', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015719', 'OTA 升级', '["固件OTA"]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015720', '物联网平台应用', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015721', 'NB-IoT 接入', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015722', '低功耗广域网', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015723', '规则引擎配置', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015724', '时序数据库应用', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015725', '两年物联网经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"2年以上物联网设备或平台开发经验"}', '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015709 物联网架构
-- [REVIEW] SK015712 设备接入管理
-- [REVIEW] SK015714 CoAP 协议
-- [REVIEW] SK015715 物联网通信协议
-- [REVIEW] SK015716 边缘网关配置
-- [REVIEW] SK015717 传感器数据采集
-- [REVIEW] SK015718 设备影子
-- [REVIEW] SK015719 OTA 升级
-- [REVIEW] SK015720 物联网平台应用
-- [REVIEW] SK015721 NB-IoT 接入
-- [REVIEW] SK015722 低功耗广域网
-- [REVIEW] SK015723 规则引擎配置
-- [REVIEW] SK015724 时序数据库应用
-- [REVIEW] EXP015725 两年物联网经验
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 嵌入式开发（职位码: JC-2CRFZ2NHFO）| 2026-11-29 | 编码区间 TOL015067~SK032115 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000014]Git 官方文档 [960000042]MQTT 协议官网 | 覆盖: 新增 10/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015726', 'C 语言开发', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015727', '嵌入式Linux开发', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015728', '设备驱动开发', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015729', 'Bootloader 开发', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015730', '嵌入式内存优化', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015731', '中断处理', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015732', '电路原理图阅读', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015733', '示波器使用', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015734', 'JTAG 调试', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015735', '两年嵌入式经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"2年以上嵌入式软件开发经验"}', '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015726 C 语言开发
-- [REVIEW] SK015727 嵌入式Linux开发
-- [REVIEW] SK015728 设备驱动开发
-- [REVIEW] SK015729 Bootloader 开发
-- [REVIEW] SK015730 嵌入式内存优化
-- [REVIEW] SK015731 中断处理
-- [REVIEW] SK015732 电路原理图阅读
-- [REVIEW] SK015733 示波器使用
-- [REVIEW] SK015734 JTAG 调试
-- [REVIEW] EXP015735 两年嵌入式经验
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 单片机开发工程师（职位码: JC-15S53XXOSH）| 2026-11-29 | 编码区间 TOL015067~SK032115 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000014]Git 官方文档 | 覆盖: 新增 12/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015736', 'STM32 平台开发', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015737', '51 单片机开发', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015738', 'GPIO 编程', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015739', 'ADC 采集', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015740', 'PWM 控制', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015741', '嵌入式总线协议', '["I2C","SPI"]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015742', 'UART 通信', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015743', '裸机编程', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015744', '嵌入式IDE应用', '["Keil"]', 'TOOL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015745', 'MCU 低功耗设计', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015746', '芯片手册阅读', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015747', '电路焊接', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015736 STM32 平台开发
-- [REVIEW] SK015737 51 单片机开发
-- [REVIEW] SK015738 GPIO 编程
-- [REVIEW] SK015739 ADC 采集
-- [REVIEW] SK015740 PWM 控制
-- [REVIEW] SK015741 嵌入式总线协议
-- [REVIEW] SK015742 UART 通信
-- [REVIEW] SK015743 裸机编程
-- [REVIEW] TOL015744 嵌入式IDE应用
-- [REVIEW] SK015745 MCU 低功耗设计
-- [REVIEW] SK015746 芯片手册阅读
-- [REVIEW] SK015747 电路焊接
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 固件工程师（职位码: JC-SS5F4B3NJ）| 2026-11-29 | 编码区间 MED015015~SK032115 | 来源清单 [960000014]Git 官方文档 | 覆盖: 新增 4/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015748', '固件版本管理', '[]', 'METHOD', NULL, '["JC-SS5F4B3NJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015749', 'AB 分区升级', '[]', 'SKILL', NULL, '["JC-SS5F4B3NJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015750', '固件加密', '[]', 'SKILL', NULL, '["JC-SS5F4B3NJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015751', '工厂测试固件', '[]', 'SKILL', NULL, '["JC-SS5F4B3NJ"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015748 固件版本管理
-- [REVIEW] SK015749 AB 分区升级
-- [REVIEW] SK015750 固件加密
-- [REVIEW] SK015751 工厂测试固件
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 MCU工程师（职位码: JC-5I50O9JNC）| 2026-11-29 | 编码区间 SK015726~SK032114 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 3/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015752', '传感器调试', '[]', 'SKILL', NULL, '["JC-5I50O9JNC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015753', 'CAN 总线', '[]', 'SKILL', NULL, '["JC-5I50O9JNC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015754', 'EMC 基础', '[]', 'SKILL', NULL, '["JC-5I50O9JNC"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015752 传感器调试
-- [REVIEW] SK015753 CAN 总线
-- [REVIEW] SK015754 EMC 基础
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 蓝牙开发工程师（职位码: JC-1BDRWGB4S9）| 2026-11-29 | 编码区间 TOL015067~SK032115 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000014]Git 官方文档 [960000044]蓝牙核心规范 | 覆盖: 新增 8/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015755', 'BLE 协议栈', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'STANDARD', NULL, 1, 2, '["960000044"]'),
  ('SK015756', 'GATT 配置', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'STANDARD', NULL, 1, 2, '["960000044"]'),
  ('SK015757', '蓝牙配对管理', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015758', 'BLE 低功耗优化', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015759', '蓝牙音频传输', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015760', '蓝牙Mesh', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015761', 'BLE 联调测试', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015762', 'App 联调', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015757 蓝牙配对管理
-- [REVIEW] SK015758 BLE 低功耗优化
-- [REVIEW] SK015759 蓝牙音频传输
-- [REVIEW] SK015760 蓝牙Mesh
-- [REVIEW] MED015761 BLE 联调测试
-- [REVIEW] MED015762 App 联调
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 传感器工程师（职位码: JC-Q5QC0DQ17）| 2026-11-29 | 编码区间 SK015134~MED015768 | 来源清单 [960000018]Python 官方文档 | 覆盖: 新增 6/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015763', '传感器选型', '[]', 'METHOD', NULL, '["JC-Q5QC0DQ17"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015764', '信号调理', '[]', 'SKILL', NULL, '["JC-Q5QC0DQ17"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015765', '数字滤波', '[]', 'METHOD', NULL, '["JC-Q5QC0DQ17"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015766', '传感器误差分析', '[]', 'METHOD', NULL, '["JC-Q5QC0DQ17"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015767', '传感器校准', '[]', 'METHOD', NULL, '["JC-Q5QC0DQ17"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015768', '环境试验', '[]', 'METHOD', NULL, '["JC-Q5QC0DQ17"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015763 传感器选型
-- [REVIEW] SK015764 信号调理
-- [REVIEW] MED015765 数字滤波
-- [REVIEW] MED015766 传感器误差分析
-- [REVIEW] MED015767 传感器校准
-- [REVIEW] MED015768 环境试验
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 嵌入式硬件（职位码: CZ-1TBCRJEJKM）| 2026-11-29 | 编码区间 SK015732~MED015780 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 12/复用 3 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015769', '原理图设计', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015770', 'PCB Layout', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015771', '元器件选型', '[]', 'METHOD', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015772', '电路仿真', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015773', '电源设计', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015774', '高速信号设计', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015775', 'EMC 电磁兼容', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015776', '打样与贴片管理', '[]', 'METHOD', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015777', '硬件调试', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015778', 'BOM 管理', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('TOL015779', 'EDA 工具应用', '[]', 'TOOL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015780', 'BOM 成本控制', '[]', 'METHOD', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015769 原理图设计
-- [REVIEW] SK015770 PCB Layout
-- [REVIEW] MED015771 元器件选型
-- [REVIEW] SK015772 电路仿真
-- [REVIEW] SK015773 电源设计
-- [REVIEW] SK015774 高速信号设计
-- [REVIEW] SK015775 EMC 电磁兼容
-- [REVIEW] MED015776 打样与贴片管理
-- [REVIEW] SK015777 硬件调试
-- [REVIEW] SK015778 BOM 管理
-- [REVIEW] TOL015779 EDA 工具应用
-- [REVIEW] MED015780 BOM 成本控制
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 智能硬件工程师（职位码: JC-1T9XMXZFQG）| 2026-11-29 | 编码区间 SK015021~MED015788 | 来源清单 [960000001]计算机软件测试员国家职业技能标准 | 覆盖: 新增 8/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015781', '智能硬件架构', '[]', 'SKILL', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015782', '软硬件联调', '[]', 'SKILL', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015783', '通信模组选型', '[]', 'METHOD', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015784', '设备配网开发', '[]', 'SKILL', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015785', '云平台对接', '[]', 'SKILL', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015786', '结构设计协同', '[]', 'METHOD', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015787', 'NPI 量产导入', '[]', 'METHOD', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015788', '入网认证测试', '[]', 'METHOD', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015781 智能硬件架构
-- [REVIEW] SK015782 软硬件联调
-- [REVIEW] MED015783 通信模组选型
-- [REVIEW] SK015784 设备配网开发
-- [REVIEW] SK015785 云平台对接
-- [REVIEW] MED015786 结构设计协同
-- [REVIEW] MED015787 NPI 量产导入
-- [REVIEW] MED015788 入网认证测试
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 硬件产品经理（职位码: 51-1BH84N9GD7）| 2026-11-29 | 编码区间 SK015001~MED015792 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 4/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015789', '硬件需求定义', '[]', 'METHOD', NULL, '["51-1BH84N9GD7"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015790', '产品规格书撰写', '[]', 'SKILL', NULL, '["51-1BH84N9GD7"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015791', 'BOM 目标成本', '[]', 'METHOD', NULL, '["51-1BH84N9GD7"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015792', '认证测试计划', '[]', 'METHOD', NULL, '["51-1BH84N9GD7"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015789 硬件需求定义
-- [REVIEW] SK015790 产品规格书撰写
-- [REVIEW] MED015791 BOM 目标成本
-- [REVIEW] MED015792 认证测试计划
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 硬件测试（职位码: FJ-HMKW5RCBR）| 2026-11-29 | 编码区间 SK015021~MED015799 | 来源清单 [960000001]计算机软件测试员国家职业技能标准 | 覆盖: 新增 7/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015793', '硬件测试用例', '[]', 'METHOD', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015794', '信号完整性测试', '[]', 'SKILL', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015795', '老化测试', '[]', 'METHOD', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015796', '高低温测试', '[]', 'METHOD', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015797', 'EMC 测试与整改', '[]', 'SKILL', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015798', '安规测试', '[]', 'METHOD', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015799', '产线测试指导', '[]', 'METHOD', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015793 硬件测试用例
-- [REVIEW] SK015794 信号完整性测试
-- [REVIEW] MED015795 老化测试
-- [REVIEW] MED015796 高低温测试
-- [REVIEW] SK015797 EMC 测试与整改
-- [REVIEW] MED015798 安规测试
-- [REVIEW] MED015799 产线测试指导
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 车联网工程师（职位码: 51-10OC03J2CJ）| 2026-11-29 | 编码区间 SK015077~SK015807 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000042]MQTT 协议官网 | 覆盖: 新增 8/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015800', '车联网架构', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015801', 'TBOX 开发', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015802', 'OBD 协议', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015803', '车云协议对接', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015804', '远程诊断系统', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015805', '定位系统应用', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015806', '蜂窝模组应用', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015807', '车联网安全', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015800 车联网架构
-- [REVIEW] SK015801 TBOX 开发
-- [REVIEW] SK015802 OBD 协议
-- [REVIEW] SK015803 车云协议对接
-- [REVIEW] SK015804 远程诊断系统
-- [REVIEW] SK015805 定位系统应用
-- [REVIEW] SK015806 蜂窝模组应用
-- [REVIEW] SK015807 车联网安全
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 设备运维工程师（职位码: JC-2E5BMQI2IX）| 2026-11-29 | 编码区间 SK015021~SK037370 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015808', '设备台账管理', '[]', 'SKILL', NULL, '["JC-2E5BMQI2IX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015809', '设备故障维修', '[]', 'SKILL', NULL, '["JC-2E5BMQI2IX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015810', '设备点检', '[]', 'METHOD', NULL, '["JC-2E5BMQI2IX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015811', '设备运行报表', '[]', 'SKILL', NULL, '["JC-2E5BMQI2IX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015812', '设备安全操作', '[]', 'SKILL', NULL, '["JC-2E5BMQI2IX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015813', '设备能耗监测', '[]', 'SKILL', NULL, '["JC-2E5BMQI2IX"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015808 设备台账管理
-- [REVIEW] SK015809 设备故障维修
-- [REVIEW] MED015810 设备点检
-- [REVIEW] SK015811 设备运行报表
-- [REVIEW] SK015812 设备安全操作
-- [REVIEW] SK015813 设备能耗监测
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 数据采集（职位码: FJ-1EYC5CDCM8）| 2026-11-29 | 编码区间 TOL015070~SK015819 | 来源清单 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000043]Modbus 官方规范 | 覆盖: 新增 6/复用 10 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015814', '采集方案设计', '[]', 'METHOD', NULL, '["FJ-1EYC5CDCM8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015815', 'PLC 数据采集', '[]', 'SKILL', NULL, '["FJ-1EYC5CDCM8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015816', '工业协议解析', '[]', 'SKILL', NULL, '["FJ-1EYC5CDCM8"]', 'STANDARD', NULL, 1, 2, '["960000043"]'),
  ('SK015817', 'Modbus 协议', '[]', 'SKILL', NULL, '["FJ-1EYC5CDCM8"]', 'STANDARD', NULL, 1, 2, '["960000043"]'),
  ('SK015818', '采集数据入库', '[]', 'SKILL', NULL, '["FJ-1EYC5CDCM8"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015819', '采集链路监控', '[]', 'SKILL', NULL, '["FJ-1EYC5CDCM8"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015814 采集方案设计
-- [REVIEW] SK015815 PLC 数据采集
-- [REVIEW] SK015818 采集数据入库
-- [REVIEW] SK015819 采集链路监控
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 系统集成岗（职位码: JC-29DX3OYJD2）| 2026-11-29 | 编码区间 SK015021~SK032108 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 4/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015820', '系统集成方案', '[]', 'SKILL', NULL, '["JC-29DX3OYJD2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015821', '设备安装调试', '[]', 'SKILL', NULL, '["JC-29DX3OYJD2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015822', '现场勘察', '[]', 'METHOD', NULL, '["JC-29DX3OYJD2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015823', '现场网络配置', '[]', 'SKILL', NULL, '["JC-29DX3OYJD2"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015820 系统集成方案
-- [REVIEW] SK015821 设备安装调试
-- [REVIEW] MED015822 现场勘察
-- [REVIEW] SK015823 现场网络配置
COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 调试工程师（职位码: JC-2KZ7Q2P0RJ）| 2026-11-29 | 编码区间 SK015124~SK032115 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 2/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015824', '现场故障诊断', '[]', 'SKILL', NULL, '["JC-2KZ7Q2P0RJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015825', '调试报告输出', '[]', 'SKILL', NULL, '["JC-2KZ7Q2P0RJ"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015824 现场故障诊断
-- [REVIEW] SK015825 调试报告输出
COMMIT;

-- 来源登记: [998000016] BOSS直聘物联网行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-016 物联网 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210226~EXP210239 | 新增 14 条 | 来源清单 [998000016] | 覆盖: 14 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210226', '车联网终端联调与协议对接经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖车联网终端联调与协议对接核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-10OC03J2CJ"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210227', '智能硬件产品定义与量产经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖智能硬件产品定义与量产核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-1BH84N9GD7"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210228', '嵌入式硬件电路设计经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖嵌入式硬件电路设计核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["CZ-1TBCRJEJKM"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210229', '物联网数据采集与清洗经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖物联网数据采集与清洗核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-1EYC5CDCM8"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210230', '智能硬件测试与认证经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖智能硬件测试与认证核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-HMKW5RCBR"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210231', '单片机固件开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖单片机固件开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-15S53XXOSH"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210232', '蓝牙连接协议开发调试经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖蓝牙连接协议开发调试核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1BDRWGB4S9"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210233', '智能硬件整机研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖智能硬件整机研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1T9XMXZFQG"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210234', '物联网系统集成与部署经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖物联网系统集成与部署核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-29DX3OYJD2"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210235', '物联网设备远程运维经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖物联网设备远程运维核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2E5BMQI2IX"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210236', '设备现场调试与交付经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖设备现场调试与交付核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2KZ7Q2P0RJ"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210237', 'MCU低功耗固件开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖MCU低功耗固件开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-5I50O9JNC"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210238', '传感器选型与标定经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖传感器选型与标定核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-Q5QC0DQ17"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210239', '嵌入式固件OTA升级经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖嵌入式固件OTA升级核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-SS5F4B3NJ"]', 'MINED', NULL, 1, 2, '[998000016]');
COMMIT;
-- [REVIEW] EXP210226 车联网终端联调与协议对接经验 待人工复核
-- [REVIEW] EXP210227 智能硬件产品定义与量产经验 待人工复核
-- [REVIEW] EXP210228 嵌入式硬件电路设计经验 待人工复核
-- [REVIEW] EXP210229 物联网数据采集与清洗经验 待人工复核
-- [REVIEW] EXP210230 智能硬件测试与认证经验 待人工复核
-- [REVIEW] EXP210231 单片机固件开发经验 待人工复核
-- [REVIEW] EXP210232 蓝牙连接协议开发调试经验 待人工复核
-- [REVIEW] EXP210233 智能硬件整机研发经验 待人工复核
-- [REVIEW] EXP210234 物联网系统集成与部署经验 待人工复核
-- [REVIEW] EXP210235 物联网设备远程运维经验 待人工复核
-- [REVIEW] EXP210236 设备现场调试与交付经验 待人工复核
-- [REVIEW] EXP210237 MCU低功耗固件开发经验 待人工复核
-- [REVIEW] EXP210238 传感器选型与标定经验 待人工复核
-- [REVIEW] EXP210239 嵌入式固件OTA升级经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- 行业: BOSS-016 物联网 | Agent N1 | 2026-11-29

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

-- 来源登记: [960000042] MQTT 协议官网 | OASIS/MQTT.org | https://mqtt.org/

-- 来源登记: [960000043] Modbus 官方规范 | Modbus Organization | https://www.modbus.org/specs.php

-- 来源登记: [960000044] 蓝牙核心规范 | Bluetooth SIG | https://www.bluetooth.com/specifications/specs/

-- 来源登记: [960000045] FreeRTOS 官方文档 | FreeRTOS/AWS | https://www.freertos.org/

-- BATCH: 行业 BOSS-016 物联网 × 职位 物联网工程师（职位码: JC-24JP9ICC64）| 2026-11-29 | 编码区间 TOL015070~MED046360 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000007]Docker 官方文档 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000042]MQTT 协议官网 | 覆盖: 新增 15/复用 5 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK015712', '设备接入管理', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015713', 'MQTT 协议应用', '["MQTT"]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'STANDARD', NULL, 1, 2, '["960000042"]'),


  ('SK015715', '物联网通信协议', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015716', '边缘网关配置', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015718', '设备影子', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015719', 'OTA 升级', '["固件OTA"]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015721', 'NB-IoT 接入', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015722', '低功耗广域网', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015724', '时序数据库应用', '[]', 'SKILL', NULL, '["JC-24JP9ICC64"]', 'LLM_GEN', NULL, 1, 2, NULL),
-- [REVIEW] SK015709 物联网架构


-- [REVIEW] SK015714 CoAP 协议
-- [REVIEW] SK015715 物联网通信协议


-- [REVIEW] SK015717 传感器数据采集
-- [REVIEW] SK015718 设备影子

-- [REVIEW] SK015719 OTA 升级

-- [REVIEW] SK015720 物联网平台应用

-- [REVIEW] SK015721 NB-IoT 接入

-- [REVIEW] SK015722 低功耗广域网

-- [REVIEW] SK015723 规则引擎配置

-- [REVIEW] SK015724 时序数据库应用

-- [REVIEW] EXP015725 两年物联网经验

COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 嵌入式开发（职位码: JC-2CRFZ2NHFO）| 2026-11-29 | 编码区间 TOL015067~SK032115 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000014]Git 官方文档 [960000042]MQTT 协议官网 | 覆盖: 新增 10/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015726', 'C 语言开发', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015727', '嵌入式Linux开发', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015728', '设备驱动开发', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015729', 'Bootloader 开发', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015730', '嵌入式内存优化', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015731', '中断处理', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015732', '电路原理图阅读', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015734', 'JTAG 调试', '[]', 'SKILL', NULL, '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL),
-- [REVIEW] SK015726 C 语言开发


-- [REVIEW] SK015728 设备驱动开发
-- [REVIEW] SK015729 Bootloader 开发


-- [REVIEW] SK015731 中断处理
-- [REVIEW] SK015732 电路原理图阅读


-- [REVIEW] SK015734 JTAG 调试
-- [REVIEW] EXP015735 两年嵌入式经验


-- BATCH: 行业 BOSS-016 物联网 × 职位 单片机开发工程师（职位码: JC-15S53XXOSH）| 2026-11-29 | 编码区间 TOL015067~SK032115 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000014]Git 官方文档 | 覆盖: 新增 12/复用 7 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015736', 'STM32 平台开发', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015737', '51 单片机开发', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015738', 'GPIO 编程', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015739', 'ADC 采集', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015740', 'PWM 控制', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015741', '嵌入式总线协议', '["I2C","SPI"]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015742', 'UART 通信', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015743', '裸机编程', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('TOL015744', '嵌入式IDE应用', '["Keil"]', 'TOOL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015745', 'MCU 低功耗设计', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015746', '芯片手册阅读', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015747', '电路焊接', '[]', 'SKILL', NULL, '["JC-15S53XXOSH"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015736 STM32 平台开发


-- [REVIEW] SK015738 GPIO 编程
-- [REVIEW] SK015739 ADC 采集


-- [REVIEW] SK015741 嵌入式总线协议
-- [REVIEW] SK015742 UART 通信


-- [REVIEW] TOL015744 嵌入式IDE应用
-- [REVIEW] SK015745 MCU 低功耗设计


-- [REVIEW] SK015747 电路焊接
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('MED015748', '固件版本管理', '[]', 'METHOD', NULL, '["JC-SS5F4B3NJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015749', 'AB 分区升级', '[]', 'SKILL', NULL, '["JC-SS5F4B3NJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015750', '固件加密', '[]', 'SKILL', NULL, '["JC-SS5F4B3NJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015751', '工厂测试固件', '[]', 'SKILL', NULL, '["JC-SS5F4B3NJ"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015748 固件版本管理

-- [REVIEW] SK015749 AB 分区升级

-- [REVIEW] SK015750 固件加密

-- [REVIEW] SK015751 工厂测试固件

COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 MCU工程师（职位码: JC-5I50O9JNC）| 2026-11-29 | 编码区间 SK015726~SK032114 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 3/复用 15 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015752', '传感器调试', '[]', 'SKILL', NULL, '["JC-5I50O9JNC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015753', 'CAN 总线', '[]', 'SKILL', NULL, '["JC-5I50O9JNC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015754', 'EMC 基础', '[]', 'SKILL', NULL, '["JC-5I50O9JNC"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015752 传感器调试
-- [REVIEW] SK015753 CAN 总线


COMMIT;
-- BATCH: 行业 BOSS-016 物联网 × 职位 蓝牙开发工程师（职位码: JC-1BDRWGB4S9）| 2026-11-29 | 编码区间 TOL015067~SK032115 | 来源清单 [960000002]计算机程序设计员国家职业技能标准(职业代码4-04-05-01) [960000014]Git 官方文档 [960000044]蓝牙核心规范 | 覆盖: 新增 8/复用 7 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015755', 'BLE 协议栈', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'STANDARD', NULL, 1, 2, '["960000044"]'),

  ('SK015756', 'GATT 配置', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'STANDARD', NULL, 1, 2, '["960000044"]'),

  ('SK015757', '蓝牙配对管理', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015758', 'BLE 低功耗优化', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015759', '蓝牙音频传输', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015760', '蓝牙Mesh', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015761', 'BLE 联调测试', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015762', 'App 联调', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015757 蓝牙配对管理


-- [REVIEW] SK015759 蓝牙音频传输
-- [REVIEW] SK015760 蓝牙Mesh

-- [REVIEW] MED015761 BLE 联调测试

-- [REVIEW] MED015762 App 联调

COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 传感器工程师（职位码: JC-Q5QC0DQ17）| 2026-11-29 | 编码区间 SK015134~MED015768 | 来源清单 [960000018]Python 官方文档 | 覆盖: 新增 6/复用 9 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015763', '传感器选型', '[]', 'METHOD', NULL, '["JC-Q5QC0DQ17"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015765', '数字滤波', '[]', 'METHOD', NULL, '["JC-Q5QC0DQ17"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015766', '传感器误差分析', '[]', 'METHOD', NULL, '["JC-Q5QC0DQ17"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015768', '环境试验', '[]', 'METHOD', NULL, '["JC-Q5QC0DQ17"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015763 传感器选型


-- [REVIEW] MED015765 数字滤波
-- [REVIEW] MED015766 传感器误差分析


-- [REVIEW] MED015768 环境试验
COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 嵌入式硬件（职位码: CZ-1TBCRJEJKM）| 2026-11-29 | 编码区间 SK015732~MED015780 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 12/复用 3 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015769', '原理图设计', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015770', 'PCB Layout', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015771', '元器件选型', '[]', 'METHOD', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015772', '电路仿真', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015773', '电源设计', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015774', '高速信号设计', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015775', 'EMC 电磁兼容', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015777', '硬件调试', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015778', 'BOM 管理', '[]', 'SKILL', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015780', 'BOM 成本控制', '[]', 'METHOD', NULL, '["CZ-1TBCRJEJKM"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015769 原理图设计


-- [REVIEW] MED015771 元器件选型
-- [REVIEW] SK015772 电路仿真

-- [REVIEW] SK015773 电源设计

-- [REVIEW] SK015774 高速信号设计

-- [REVIEW] SK015775 EMC 电磁兼容

-- [REVIEW] MED015776 打样与贴片管理

-- [REVIEW] SK015777 硬件调试

-- [REVIEW] SK015778 BOM 管理

-- [REVIEW] TOL015779 EDA 工具应用

-- [REVIEW] MED015780 BOM 成本控制

COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 智能硬件工程师（职位码: JC-1T9XMXZFQG）| 2026-11-29 | 编码区间 SK015021~MED015788 | 来源清单 [960000001]计算机软件测试员国家职业技能标准 | 覆盖: 新增 8/复用 7 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('SK015781', '智能硬件架构', '[]', 'SKILL', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015783', '通信模组选型', '[]', 'METHOD', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015784', '设备配网开发', '[]', 'SKILL', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015786', '结构设计协同', '[]', 'METHOD', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015787', 'NPI 量产导入', '[]', 'METHOD', NULL, '["JC-1T9XMXZFQG"]', 'LLM_GEN', NULL, 1, 2, NULL),


-- [REVIEW] SK015781 智能硬件架构
-- [REVIEW] SK015782 软硬件联调


-- [REVIEW] SK015784 设备配网开发
-- [REVIEW] SK015785 云平台对接


-- [REVIEW] MED015787 NPI 量产导入
-- [REVIEW] MED015788 入网认证测试

COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 硬件产品经理（职位码: 51-1BH84N9GD7）| 2026-11-29 | 编码区间 SK015001~MED015792 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 4/复用 11 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015789', '硬件需求定义', '[]', 'METHOD', NULL, '["51-1BH84N9GD7"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015790', '产品规格书撰写', '[]', 'SKILL', NULL, '["51-1BH84N9GD7"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015791', 'BOM 目标成本', '[]', 'METHOD', NULL, '["51-1BH84N9GD7"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015792', '认证测试计划', '[]', 'METHOD', NULL, '["51-1BH84N9GD7"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015789 硬件需求定义

-- [REVIEW] SK015790 产品规格书撰写

-- [REVIEW] MED015791 BOM 目标成本

-- [REVIEW] MED015792 认证测试计划

COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 硬件测试（职位码: FJ-HMKW5RCBR）| 2026-11-29 | 编码区间 SK015021~MED015799 | 来源清单 [960000001]计算机软件测试员国家职业技能标准 | 覆盖: 新增 7/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('MED015793', '硬件测试用例', '[]', 'METHOD', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015795', '老化测试', '[]', 'METHOD', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015796', '高低温测试', '[]', 'METHOD', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015798', '安规测试', '[]', 'METHOD', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015799', '产线测试指导', '[]', 'METHOD', NULL, '["FJ-HMKW5RCBR"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] SK015794 信号完整性测试
-- [REVIEW] MED015795 老化测试

-- [REVIEW] MED015796 高低温测试

-- [REVIEW] SK015797 EMC 测试与整改

-- [REVIEW] MED015798 安规测试

-- [REVIEW] MED015799 产线测试指导

COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 车联网工程师（职位码: 51-10OC03J2CJ）| 2026-11-29 | 编码区间 SK015077~SK015807 | 来源清单 [960000003]MDN Web Docs 开发者文档 [960000042]MQTT 协议官网 | 覆盖: 新增 8/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015800', '车联网架构', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015801', 'TBOX 开发', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015802', 'OBD 协议', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015803', '车云协议对接', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015805', '定位系统应用', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015806', '蜂窝模组应用', '[]', 'SKILL', NULL, '["51-10OC03J2CJ"]', 'LLM_GEN', NULL, 1, 2, NULL),


-- [REVIEW] SK015800 车联网架构
-- [REVIEW] SK015801 TBOX 开发

-- [REVIEW] SK015802 OBD 协议

-- [REVIEW] SK015803 车云协议对接

-- [REVIEW] SK015804 远程诊断系统

-- [REVIEW] SK015805 定位系统应用

-- [REVIEW] SK015806 蜂窝模组应用

-- [REVIEW] SK015807 车联网安全

COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 设备运维工程师（职位码: JC-2E5BMQI2IX）| 2026-11-29 | 编码区间 SK015021~SK037370 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 9 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('SK015808', '设备台账管理', '[]', 'SKILL', NULL, '["JC-2E5BMQI2IX"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015810', '设备点检', '[]', 'METHOD', NULL, '["JC-2E5BMQI2IX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015811', '设备运行报表', '[]', 'SKILL', NULL, '["JC-2E5BMQI2IX"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015813', '设备能耗监测', '[]', 'SKILL', NULL, '["JC-2E5BMQI2IX"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015808 设备台账管理


-- [REVIEW] MED015810 设备点检

-- [REVIEW] SK015811 设备运行报表

-- [REVIEW] SK015812 设备安全操作

-- [REVIEW] SK015813 设备能耗监测

COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 数据采集（职位码: FJ-1EYC5CDCM8）| 2026-11-29 | 编码区间 TOL015070~SK015819 | 来源清单 [960000015]Linux man 手册 [960000018]Python 官方文档 [960000043]Modbus 官方规范 | 覆盖: 新增 6/复用 10 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015814', '采集方案设计', '[]', 'METHOD', NULL, '["FJ-1EYC5CDCM8"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015815', 'PLC 数据采集', '[]', 'SKILL', NULL, '["FJ-1EYC5CDCM8"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015816', '工业协议解析', '[]', 'SKILL', NULL, '["FJ-1EYC5CDCM8"]', 'STANDARD', NULL, 1, 2, '["960000043"]'),

  ('SK015817', 'Modbus 协议', '[]', 'SKILL', NULL, '["FJ-1EYC5CDCM8"]', 'STANDARD', NULL, 1, 2, '["960000043"]'),
  ('SK015818', '采集数据入库', '[]', 'SKILL', NULL, '["FJ-1EYC5CDCM8"]', 'LLM_GEN', NULL, 1, 2, NULL),


-- [REVIEW] MED015814 采集方案设计
-- [REVIEW] SK015815 PLC 数据采集


-- [REVIEW] SK015819 采集链路监控
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill


VALUES

  ('SK015820', '系统集成方案', '[]', 'SKILL', NULL, '["JC-29DX3OYJD2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015821', '设备安装调试', '[]', 'SKILL', NULL, '["JC-29DX3OYJD2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015822', '现场勘察', '[]', 'METHOD', NULL, '["JC-29DX3OYJD2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015823', '现场网络配置', '[]', 'SKILL', NULL, '["JC-29DX3OYJD2"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015820 系统集成方案

-- [REVIEW] SK015821 设备安装调试

-- [REVIEW] MED015822 现场勘察

-- [REVIEW] SK015823 现场网络配置

COMMIT;

-- BATCH: 行业 BOSS-016 物联网 × 职位 调试工程师（职位码: JC-2KZ7Q2P0RJ）| 2026-11-29 | 编码区间 SK015124~SK032115 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 2/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES
  ('SK015824', '现场故障诊断', '[]', 'SKILL', NULL, '["JC-2KZ7Q2P0RJ"]', 'LLM_GEN', NULL, 1, 2, NULL),


-- [REVIEW] SK015824 现场故障诊断
-- [REVIEW] SK015825 调试报告输出



-- 来源登记: [998000016] BOSS直聘物联网行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/


START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('EXP210226', '车联网终端联调与协议对接经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖车联网终端联调与协议对接核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-10OC03J2CJ"]', 'MINED', NULL, 1, 2, '[998000016]'),

  ('EXP210227', '智能硬件产品定义与量产经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖智能硬件产品定义与量产核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-1BH84N9GD7"]', 'MINED', NULL, 1, 2, '[998000016]'),

  ('EXP210228', '嵌入式硬件电路设计经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖嵌入式硬件电路设计核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["CZ-1TBCRJEJKM"]', 'MINED', NULL, 1, 2, '[998000016]'),

  ('EXP210229', '物联网数据采集与清洗经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖物联网数据采集与清洗核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-1EYC5CDCM8"]', 'MINED', NULL, 1, 2, '[998000016]'),

  ('EXP210230', '智能硬件测试与认证经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖智能硬件测试与认证核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-HMKW5RCBR"]', 'MINED', NULL, 1, 2, '[998000016]'),

  ('EXP210231', '单片机固件开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖单片机固件开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-15S53XXOSH"]', 'MINED', NULL, 1, 2, '[998000016]'),

  ('EXP210232', '蓝牙连接协议开发调试经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖蓝牙连接协议开发调试核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1BDRWGB4S9"]', 'MINED', NULL, 1, 2, '[998000016]'),

  ('EXP210233', '智能硬件整机研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖智能硬件整机研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1T9XMXZFQG"]', 'MINED', NULL, 1, 2, '[998000016]'),

  ('EXP210234', '物联网系统集成与部署经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖物联网系统集成与部署核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-29DX3OYJD2"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210235', '物联网设备远程运维经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖物联网设备远程运维核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2E5BMQI2IX"]', 'MINED', NULL, 1, 2, '[998000016]'),


  ('EXP210237', 'MCU低功耗固件开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖MCU低功耗固件开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-5I50O9JNC"]', 'MINED', NULL, 1, 2, '[998000016]'),
  ('EXP210238', '传感器选型与标定经验', '[]', 'EXPERIENCE', '{"scope":"任职于物联网行业相关职位","evidence_criteria":["简历任职记录覆盖传感器选型与标定核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-Q5QC0DQ17"]', 'MINED', NULL, 1, 2, '[998000016]'),


COMMIT;
-- [REVIEW] EXP210226 车联网终端联调与协议对接经验 待人工复核


-- [REVIEW] EXP210228 嵌入式硬件电路设计经验 待人工复核

-- [REVIEW] EXP210229 物联网数据采集与清洗经验 待人工复核

-- [REVIEW] EXP210230 智能硬件测试与认证经验 待人工复核

-- [REVIEW] EXP210231 单片机固件开发经验 待人工复核

-- [REVIEW] EXP210232 蓝牙连接协议开发调试经验 待人工复核

-- [REVIEW] EXP210233 智能硬件整机研发经验 待人工复核

-- [REVIEW] EXP210234 物联网系统集成与部署经验 待人工复核

-- [REVIEW] EXP210235 物联网设备远程运维经验 待人工复核

-- [REVIEW] EXP210236 设备现场调试与交付经验 待人工复核

-- [REVIEW] EXP210237 MCU低功耗固件开发经验 待人工复核

-- [REVIEW] EXP210238 传感器选型与标定经验 待人工复核
-- [REVIEW] EXP210239 嵌入式固件OTA升级经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP015735', '两年嵌入式经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"2年以上嵌入式软件开发经验"}', '["JC-2CRFZ2NHFO"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 2 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
