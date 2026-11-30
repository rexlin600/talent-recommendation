-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- 行业: BOSS-017 新零售 | Agent N1 | 2026-11-29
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
-- 来源登记: [960000046] GS1 全球标准(条码/零售) | GS1 | https://www.gs1.org/standards
-- BATCH: 行业 BOSS-017 新零售 × 职位 新零售专员（职位码: JC-24VZSI7B2U）| 2026-11-29 | 编码区间 SK015021~EXP015835 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 10/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015826', '全渠道运营', '[]', 'SKILL', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015827', '线上线下融合', '[]', 'METHOD', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015828', '门店数字化', '[]', 'METHOD', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015829', '会员数字化', '[]', 'METHOD', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015830', '小程序商城运营', '[]', 'SKILL', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015831', '即时零售配送', '[]', 'SKILL', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015832', '全渠道库存共享', '[]', 'SKILL', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015833', '到店自提', '[]', 'SKILL', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015834', '门店促销执行', '[]', 'SKILL', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015835', '一年新零售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"1年以上新零售或连锁门店运营经验"}', '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015826 全渠道运营
-- [REVIEW] MED015827 线上线下融合
-- [REVIEW] MED015828 门店数字化
-- [REVIEW] MED015829 会员数字化
-- [REVIEW] SK015830 小程序商城运营
-- [REVIEW] SK015831 即时零售配送
-- [REVIEW] SK015832 全渠道库存共享
-- [REVIEW] SK015833 到店自提
-- [REVIEW] SK015834 门店促销执行
-- [REVIEW] EXP015835 一年新零售经验
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 零售运营（职位码: JC-2F0VK1D57N）| 2026-11-29 | 编码区间 SK015021~EXP015842 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 7/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015836', '零售数据分析', '[]', 'SKILL', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015837', '坪效提升', '[]', 'METHOD', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015838', '客单价管理', '[]', 'METHOD', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015839', '开店选址', '[]', 'METHOD', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015840', '门店损益管理', '[]', 'SKILL', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015841', '门店排班管理', '[]', 'METHOD', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015842', '两年零售运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"2年以上零售连锁运营管理经验"}', '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015836 零售数据分析
-- [REVIEW] MED015837 坪效提升
-- [REVIEW] MED015838 客单价管理
-- [REVIEW] MED015839 开店选址
-- [REVIEW] SK015840 门店损益管理
-- [REVIEW] MED015841 门店排班管理
-- [REVIEW] EXP015842 两年零售运营经验
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 门店运营经理（职位码: JC-2FNW9RQL3R）| 2026-11-29 | 编码区间 SK015021~SK015848 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 10 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015843', '门店目标管理', '[]', 'METHOD', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015844', '店员激励设计', '[]', 'METHOD', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015845', '巡店管理', '[]', 'METHOD', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015846', '门店培训带教', '[]', 'SKILL', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015847', '门店服务标准', '[]', 'SKILL', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015848', '客流管理', '[]', 'SKILL', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015843 门店目标管理
-- [REVIEW] MED015844 店员激励设计
-- [REVIEW] MED015845 巡店管理
-- [REVIEW] SK015846 门店培训带教
-- [REVIEW] SK015847 门店服务标准
-- [REVIEW] SK015848 客流管理
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 门店主管（职位码: JC-22Y2RUX4QB）| 2026-11-29 | 编码区间 SK015160~MED015856 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 8/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015849', '门店现场管理', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015850', '开闭店流程', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015851', '收银复核', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015852', '陈列维护执行', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015853', '店员带教', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015854', '损耗控制', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015855', '交接班管理', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015856', '排班管理', '[]', 'METHOD', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015849 门店现场管理
-- [REVIEW] SK015850 开闭店流程
-- [REVIEW] SK015851 收银复核
-- [REVIEW] SK015852 陈列维护执行
-- [REVIEW] SK015853 店员带教
-- [REVIEW] SK015854 损耗控制
-- [REVIEW] SK015855 交接班管理
-- [REVIEW] MED015856 排班管理
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 店长（职位码: LI-2G3ABA4C55）| 2026-11-29 | 编码区间 SK015160~SK015859 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 3/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015857', '门店经营分析', '[]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015858', '店员招聘', '[]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015859', '外卖平台店铺运营', '[]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015857 门店经营分析
-- [REVIEW] SK015858 店员招聘
-- [REVIEW] SK015859 外卖平台店铺运营
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 导购（职位码: FJ-2BW5SLX8ZU）| 2026-11-29 | 编码区间 SK015241~SK015866 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 7/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015860', '顾客接待', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015861', '顾客需求探询', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015862', '连带销售', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015863', '会员开卡推广', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015864', '试穿试用', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015865', '老客户维护', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015866', '商品讲解', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015860 顾客接待
-- [REVIEW] SK015861 顾客需求探询
-- [REVIEW] SK015862 连带销售
-- [REVIEW] SK015863 会员开卡推广
-- [REVIEW] SK015864 试穿试用
-- [REVIEW] SK015865 老客户维护
-- [REVIEW] SK015866 商品讲解
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 促销（职位码: JM-OLGB13LFJ）| 2026-11-29 | 编码区间 SK015054~SK015874 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 8/复用 7 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015867', '促销活动执行', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015868', '地推派发', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015869', '试吃推广', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015870', '促销话术', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015871', '现场氛围营造', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015872', '客流引导', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015873', '促销物料管理', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015874', '赠品管理', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015867 促销活动执行
-- [REVIEW] SK015868 地推派发
-- [REVIEW] SK015869 试吃推广
-- [REVIEW] SK015870 促销话术
-- [REVIEW] SK015871 现场氛围营造
-- [REVIEW] SK015872 客流引导
-- [REVIEW] SK015873 促销物料管理
-- [REVIEW] SK015874 赠品管理
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 陈列师（职位码: JC-SROR683HA）| 2026-11-29 | 编码区间 SK015021~SK015881 | 来源清单 [960000017]Figma 帮助中心 | 覆盖: 新增 7/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015875', '卖场陈列设计', '[]', 'SKILL', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015876', '顾客动线规划', '[]', 'METHOD', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015877', '橱窗设计', '[]', 'SKILL', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015878', '主题陈列策划', '[]', 'METHOD', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015879', '陈列道具管理', '[]', 'SKILL', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015880', '陈列灯光布置', '[]', 'SKILL', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015881', '陈列标准执行', '[]', 'SKILL', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015875 卖场陈列设计
-- [REVIEW] MED015876 顾客动线规划
-- [REVIEW] SK015877 橱窗设计
-- [REVIEW] MED015878 主题陈列策划
-- [REVIEW] SK015879 陈列道具管理
-- [REVIEW] SK015880 陈列灯光布置
-- [REVIEW] SK015881 陈列标准执行
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 理货员（职位码: 51-1T4KCK4VP4）| 2026-11-29 | 编码区间 SK015320~SK015890 | 来源清单 [960000034]电子商务师国家职业技能标准 [960000046]GS1 全球标准(条码/零售) | 覆盖: 新增 9/复用 6 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015882', '商品上架', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'STANDARD', NULL, 1, 2, '["960000046"]'),
  ('SK015883', '保质期检查', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015884', '价签核对', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015885', '缺货登记', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015886', '货架整理', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015887', '卖场清洁维护', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015888', '补货执行', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015889', '商品知识掌握', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015890', '冷链管理', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015883 保质期检查
-- [REVIEW] SK015884 价签核对
-- [REVIEW] SK015885 缺货登记
-- [REVIEW] SK015886 货架整理
-- [REVIEW] SK015887 卖场清洁维护
-- [REVIEW] SK015888 补货执行
-- [REVIEW] SK015889 商品知识掌握
-- [REVIEW] SK015890 冷链管理
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 补货员（职位码: IN-2P3U7EQGFU）| 2026-11-29 | 编码区间 SK015021~MED015891 | 来源清单 [960000034]电子商务师国家职业技能标准 [960000046]GS1 全球标准(条码/零售) | 覆盖: 新增 1/复用 14 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015891', '订货建议', '[]', 'METHOD', NULL, '["IN-2P3U7EQGFU"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015891 订货建议
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 收银员（职位码: LI-2AA71LATPI）| 2026-11-29 | 编码区间 SK015318~SK033263 | 来源清单 [960000034]电子商务师国家职业技能标准 [960000046]GS1 全球标准(条码/零售) | 覆盖: 新增 7/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015892', '收银操作', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015893', '移动支付受理', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015894', '扫码核销', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'STANDARD', NULL, 1, 2, '["960000046"]'),
  ('SK015895', '发票开具', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015896', '优惠核销操作', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015897', '收银现金管理', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015898', '假钞识别', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015892 收银操作
-- [REVIEW] SK015893 移动支付受理
-- [REVIEW] SK015895 发票开具
-- [REVIEW] SK015896 优惠核销操作
-- [REVIEW] SK015897 收银现金管理
-- [REVIEW] SK015898 假钞识别
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 社区团购（职位码: QL-ZXXA456ZZ）| 2026-11-29 | 编码区间 SK015054~SK015905 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 7/复用 9 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015899', '团长招募', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015900', '社群接龙运营', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015901', '预售管理', '[]', 'METHOD', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015902', '自提点管理', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015903', '社区团购分拣', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015904', '团购售后处理', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015905', '团长佣金结算', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015899 团长招募
-- [REVIEW] SK015900 社群接龙运营
-- [REVIEW] MED015901 预售管理
-- [REVIEW] SK015902 自提点管理
-- [REVIEW] SK015903 社区团购分拣
-- [REVIEW] SK015904 团购售后处理
-- [REVIEW] SK015905 团长佣金结算
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 渠道运营（职位码: JC-M39DYX2U0）| 2026-11-29 | 编码区间 SK015021~SK015912 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 7/复用 8 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015906', '渠道开发', '[]', 'SKILL', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015907', '经销商管理', '[]', 'SKILL', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015908', '渠道政策设计', '[]', 'METHOD', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015909', '防串货管控', '[]', 'METHOD', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015910', '渠道返利管理', '[]', 'METHOD', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015911', '渠道库存管理', '[]', 'SKILL', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015912', '渠道培训', '[]', 'SKILL', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015906 渠道开发
-- [REVIEW] SK015907 经销商管理
-- [REVIEW] MED015908 渠道政策设计
-- [REVIEW] MED015909 防串货管控
-- [REVIEW] MED015910 渠道返利管理
-- [REVIEW] SK015911 渠道库存管理
-- [REVIEW] SK015912 渠道培训
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 商品专员（职位码: JC-1WNNTFOGQA）| 2026-11-29 | 编码区间 SK015021~SK015915 | 来源清单 [960000046]GS1 全球标准(条码/零售) | 覆盖: 新增 3/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015913', '商品信息建档', '[]', 'SKILL', NULL, '["JC-1WNNTFOGQA"]', 'STANDARD', NULL, 1, 2, '["960000046"]'),
  ('SK015914', '价格管理', '[]', 'SKILL', NULL, '["JC-1WNNTFOGQA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015915', '商品调拨', '[]', 'SKILL', NULL, '["JC-1WNNTFOGQA"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015914 价格管理
-- [REVIEW] SK015915 商品调拨
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 库存管理专员（职位码: JC-515KF4RR2）| 2026-11-29 | 编码区间 SK015021~MED015917 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 2/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015916', '库存盘点', '[]', 'SKILL', NULL, '["JC-515KF4RR2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015917', '安全库存', '[]', 'METHOD', NULL, '["JC-515KF4RR2"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015916 库存盘点
-- [REVIEW] MED015917 安全库存
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 防损专家（职位码: LI-4T7DJ0I86）| 2026-11-29 | 编码区间 SK015021~SK034122 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 9/复用 6 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015918', '防损体系', '[]', 'METHOD', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015919', '视频监控巡查', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015920', '内盗调查', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015921', '外盗防范', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015922', '收银稽核', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015923', '损耗数据分析', '[]', 'METHOD', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015924', '门店应急处置', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015925', '报警系统联动', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015926', '异常行为识别', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015918 防损体系
-- [REVIEW] SK015919 视频监控巡查
-- [REVIEW] SK015920 内盗调查
-- [REVIEW] SK015921 外盗防范
-- [REVIEW] SK015922 收银稽核
-- [REVIEW] MED015923 损耗数据分析
-- [REVIEW] SK015924 门店应急处置
-- [REVIEW] SK015925 报警系统联动
-- [REVIEW] SK015926 异常行为识别
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 督导专员（职位码: JC-2FK908IM76）| 2026-11-29 | 编码区间 SK015021~SK034053 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 2/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015927', '门店标准落地', '[]', 'METHOD', NULL, '["JC-2FK908IM76"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015928', '督导报告', '[]', 'SKILL', NULL, '["JC-2FK908IM76"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015927 门店标准落地
-- [REVIEW] SK015928 督导报告
COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 店员（职位码: JM-OK31XOBE5）| 2026-11-29 | 编码区间 SK015244~SK015892 | 来源清单 [960000046]GS1 全球标准(条码/零售) | 覆盖: 新增 0/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
COMMIT;

-- 来源登记: [998000017] BOSS直聘新零售行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-017 新零售 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210240~EXP210255 | 新增 16 条 | 来源清单 [998000017] | 覆盖: 16 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210240', '新零售门店理货与陈列维护经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖新零售门店理货与陈列维护核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-1T4KCK4VP4"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210241', '新零售门店导购销售经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖新零售门店导购销售核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-2BW5SLX8ZU"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210242', '门店补货与库存盘点经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店补货与库存盘点核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["IN-2P3U7EQGFU"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210243', '零售商品管理与订货经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖零售商品管理与订货核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1WNNTFOGQA"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210244', '门店团队管理与业绩达成经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店团队管理与业绩达成核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-22Y2RUX4QB"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210245', '门店运营督导与标准落地经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店运营督导与标准落地核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2FK908IM76"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210246', '新零售门店全渠道运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖新零售门店全渠道运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2FNW9RQL3R"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210247', '零售库存周转管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖零售库存周转管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-515KF4RR2"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210248', '零售渠道运营与分销经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖零售渠道运营与分销核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-M39DYX2U0"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210249', '门店视觉陈列与主题布置经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店视觉陈列与主题布置核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-SROR683HA"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210250', '门店零售服务与收银经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店零售服务与收银核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JM-OK31XOBE5"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210251', '门店促销执行与转化经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店促销执行与转化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JM-OLGB13LFJ"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210252', '门店收银与日结对账经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店收银与日结对账核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-2AA71LATPI"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210253', '连锁门店经营管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖连锁门店经营管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-2G3ABA4C55"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210254', '零售门店防损与库存稽核经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖零售门店防损与库存稽核核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-4T7DJ0I86"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210255', '社区团购团长运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖社区团购团长运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["QL-ZXXA456ZZ"]', 'MINED', NULL, 1, 2, '[998000017]');
COMMIT;
-- [REVIEW] EXP210240 新零售门店理货与陈列维护经验 待人工复核
-- [REVIEW] EXP210241 新零售门店导购销售经验 待人工复核
-- [REVIEW] EXP210242 门店补货与库存盘点经验 待人工复核
-- [REVIEW] EXP210243 零售商品管理与订货经验 待人工复核
-- [REVIEW] EXP210244 门店团队管理与业绩达成经验 待人工复核
-- [REVIEW] EXP210245 门店运营督导与标准落地经验 待人工复核
-- [REVIEW] EXP210246 新零售门店全渠道运营经验 待人工复核
-- [REVIEW] EXP210247 零售库存周转管理经验 待人工复核
-- [REVIEW] EXP210248 零售渠道运营与分销经验 待人工复核
-- [REVIEW] EXP210249 门店视觉陈列与主题布置经验 待人工复核
-- [REVIEW] EXP210250 门店零售服务与收银经验 待人工复核
-- [REVIEW] EXP210251 门店促销执行与转化经验 待人工复核
-- [REVIEW] EXP210252 门店收银与日结对账经验 待人工复核
-- [REVIEW] EXP210253 连锁门店经营管理经验 待人工复核
-- [REVIEW] EXP210254 零售门店防损与库存稽核经验 待人工复核
-- [REVIEW] EXP210255 社区团购团长运营经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- 行业: BOSS-017 新零售 | Agent N1 | 2026-11-29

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

-- 来源登记: [960000046] GS1 全球标准(条码/零售) | GS1 | https://www.gs1.org/standards

-- BATCH: 行业 BOSS-017 新零售 × 职位 新零售专员（职位码: JC-24VZSI7B2U）| 2026-11-29 | 编码区间 SK015021~EXP015835 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 10/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('MED015827', '线上线下融合', '[]', 'METHOD', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015828', '门店数字化', '[]', 'METHOD', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015830', '小程序商城运营', '[]', 'SKILL', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015831', '即时零售配送', '[]', 'SKILL', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015833', '到店自提', '[]', 'SKILL', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015834', '门店促销执行', '[]', 'SKILL', NULL, '["JC-24VZSI7B2U"]', 'LLM_GEN', NULL, 1, 2, NULL),


-- [REVIEW] SK015826 全渠道运营
-- [REVIEW] MED015827 线上线下融合


-- [REVIEW] MED015829 会员数字化
-- [REVIEW] SK015830 小程序商城运营

-- [REVIEW] SK015831 即时零售配送

-- [REVIEW] SK015832 全渠道库存共享

-- [REVIEW] SK015833 到店自提

-- [REVIEW] SK015834 门店促销执行

-- [REVIEW] EXP015835 一年新零售经验

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 零售运营（职位码: JC-2F0VK1D57N）| 2026-11-29 | 编码区间 SK015021~EXP015842 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 7/复用 9 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015836', '零售数据分析', '[]', 'SKILL', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015837', '坪效提升', '[]', 'METHOD', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015838', '客单价管理', '[]', 'METHOD', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015839', '开店选址', '[]', 'METHOD', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015840', '门店损益管理', '[]', 'SKILL', NULL, '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL),


-- [REVIEW] SK015836 零售数据分析
-- [REVIEW] MED015837 坪效提升


-- [REVIEW] MED015839 开店选址
-- [REVIEW] SK015840 门店损益管理


-- [REVIEW] EXP015842 两年零售运营经验
COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 门店运营经理（职位码: JC-2FNW9RQL3R）| 2026-11-29 | 编码区间 SK015021~SK015848 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 10 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015843', '门店目标管理', '[]', 'METHOD', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015844', '店员激励设计', '[]', 'METHOD', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015845', '巡店管理', '[]', 'METHOD', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015846', '门店培训带教', '[]', 'SKILL', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015847', '门店服务标准', '[]', 'SKILL', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015848', '客流管理', '[]', 'SKILL', NULL, '["JC-2FNW9RQL3R"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015843 门店目标管理

-- [REVIEW] MED015844 店员激励设计


-- [REVIEW] SK015846 门店培训带教
-- [REVIEW] SK015847 门店服务标准


COMMIT;
-- BATCH: 行业 BOSS-017 新零售 × 职位 门店主管（职位码: JC-22Y2RUX4QB）| 2026-11-29 | 编码区间 SK015160~MED015856 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 8/复用 7 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015849', '门店现场管理', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015850', '开闭店流程', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015851', '收银复核', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015852', '陈列维护执行', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015853', '店员带教', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015854', '损耗控制', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015855', '交接班管理', '[]', 'SKILL', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015856', '排班管理', '[]', 'METHOD', NULL, '["JC-22Y2RUX4QB"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015849 门店现场管理

-- [REVIEW] SK015850 开闭店流程

-- [REVIEW] SK015851 收银复核


-- [REVIEW] SK015853 店员带教
-- [REVIEW] SK015854 损耗控制


-- [REVIEW] MED015856 排班管理
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK015857', '门店经营分析', '[]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015858', '店员招聘', '[]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015859', '外卖平台店铺运营', '[]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015857 门店经营分析

-- [REVIEW] SK015858 店员招聘

-- [REVIEW] SK015859 外卖平台店铺运营

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 导购（职位码: FJ-2BW5SLX8ZU）| 2026-11-29 | 编码区间 SK015241~SK015866 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 7/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015860', '顾客接待', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015861', '顾客需求探询', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015862', '连带销售', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015864', '试穿试用', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015865', '老客户维护', '[]', 'SKILL', NULL, '["FJ-2BW5SLX8ZU"]', 'LLM_GEN', NULL, 1, 2, NULL),


-- [REVIEW] SK015860 顾客接待

-- [REVIEW] SK015861 顾客需求探询

-- [REVIEW] SK015862 连带销售

-- [REVIEW] SK015863 会员开卡推广

-- [REVIEW] SK015864 试穿试用

-- [REVIEW] SK015865 老客户维护

-- [REVIEW] SK015866 商品讲解

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 促销（职位码: JM-OLGB13LFJ）| 2026-11-29 | 编码区间 SK015054~SK015874 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 8/复用 7 | 缺口: 见 [REVIEW]

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK015867', '促销活动执行', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015869', '试吃推广', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015870', '促销话术', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015872', '客流引导', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015873', '促销物料管理', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015874', '赠品管理', '[]', 'SKILL', NULL, '["JM-OLGB13LFJ"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015867 促销活动执行

-- [REVIEW] SK015868 地推派发

-- [REVIEW] SK015869 试吃推广

-- [REVIEW] SK015870 促销话术

-- [REVIEW] SK015871 现场氛围营造

-- [REVIEW] SK015872 客流引导

-- [REVIEW] SK015873 促销物料管理

-- [REVIEW] SK015874 赠品管理

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 陈列师（职位码: JC-SROR683HA）| 2026-11-29 | 编码区间 SK015021~SK015881 | 来源清单 [960000017]Figma 帮助中心 | 覆盖: 新增 7/复用 9 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('SK015875', '卖场陈列设计', '[]', 'SKILL', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015877', '橱窗设计', '[]', 'SKILL', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015878', '主题陈列策划', '[]', 'METHOD', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015880', '陈列灯光布置', '[]', 'SKILL', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015881', '陈列标准执行', '[]', 'SKILL', NULL, '["JC-SROR683HA"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] MED015876 顾客动线规划
-- [REVIEW] SK015877 橱窗设计

-- [REVIEW] MED015878 主题陈列策划

-- [REVIEW] SK015879 陈列道具管理

-- [REVIEW] SK015880 陈列灯光布置

-- [REVIEW] SK015881 陈列标准执行

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 理货员（职位码: 51-1T4KCK4VP4）| 2026-11-29 | 编码区间 SK015320~SK015890 | 来源清单 [960000034]电子商务师国家职业技能标准 [960000046]GS1 全球标准(条码/零售) | 覆盖: 新增 9/复用 6 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015882', '商品上架', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'STANDARD', NULL, 1, 2, '["960000046"]'),

  ('SK015883', '保质期检查', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015884', '价签核对', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015885', '缺货登记', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015887', '卖场清洁维护', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015888', '补货执行', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015890', '冷链管理', '[]', 'SKILL', NULL, '["51-1T4KCK4VP4"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015883 保质期检查


-- [REVIEW] SK015885 缺货登记
-- [REVIEW] SK015886 货架整理


-- [REVIEW] SK015888 补货执行

-- [REVIEW] SK015889 商品知识掌握

-- [REVIEW] SK015890 冷链管理

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 补货员（职位码: IN-2P3U7EQGFU）| 2026-11-29 | 编码区间 SK015021~MED015891 | 来源清单 [960000034]电子商务师国家职业技能标准 [960000046]GS1 全球标准(条码/零售) | 覆盖: 新增 1/复用 14 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015891', '订货建议', '[]', 'METHOD', NULL, '["IN-2P3U7EQGFU"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015891 订货建议

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 收银员（职位码: LI-2AA71LATPI）| 2026-11-29 | 编码区间 SK015318~SK033263 | 来源清单 [960000034]电子商务师国家职业技能标准 [960000046]GS1 全球标准(条码/零售) | 覆盖: 新增 7/复用 8 | 缺口: 见 [REVIEW]

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK015892', '收银操作', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015894', '扫码核销', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'STANDARD', NULL, 1, 2, '["960000046"]'),
  ('SK015895', '发票开具', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015897', '收银现金管理', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015898', '假钞识别', '[]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] SK015893 移动支付受理
-- [REVIEW] SK015895 发票开具

-- [REVIEW] SK015896 优惠核销操作

-- [REVIEW] SK015897 收银现金管理

-- [REVIEW] SK015898 假钞识别

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 社区团购（职位码: QL-ZXXA456ZZ）| 2026-11-29 | 编码区间 SK015054~SK015905 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 7/复用 9 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015899', '团长招募', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015900', '社群接龙运营', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015901', '预售管理', '[]', 'METHOD', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015902', '自提点管理', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015903', '社区团购分拣', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015905', '团长佣金结算', '[]', 'SKILL', NULL, '["QL-ZXXA456ZZ"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015899 团长招募

-- [REVIEW] SK015900 社群接龙运营

-- [REVIEW] MED015901 预售管理

-- [REVIEW] SK015902 自提点管理

-- [REVIEW] SK015903 社区团购分拣

-- [REVIEW] SK015904 团购售后处理

-- [REVIEW] SK015905 团长佣金结算
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK015906', '渠道开发', '[]', 'SKILL', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015908', '渠道政策设计', '[]', 'METHOD', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015909', '防串货管控', '[]', 'METHOD', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015910', '渠道返利管理', '[]', 'METHOD', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015911', '渠道库存管理', '[]', 'SKILL', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015912', '渠道培训', '[]', 'SKILL', NULL, '["JC-M39DYX2U0"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015906 渠道开发

-- [REVIEW] SK015907 经销商管理

-- [REVIEW] MED015908 渠道政策设计

-- [REVIEW] MED015909 防串货管控

-- [REVIEW] MED015910 渠道返利管理

-- [REVIEW] SK015911 渠道库存管理

-- [REVIEW] SK015912 渠道培训

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 商品专员（职位码: JC-1WNNTFOGQA）| 2026-11-29 | 编码区间 SK015021~SK015915 | 来源清单 [960000046]GS1 全球标准(条码/零售) | 覆盖: 新增 3/复用 12 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK015913', '商品信息建档', '[]', 'SKILL', NULL, '["JC-1WNNTFOGQA"]', 'STANDARD', NULL, 1, 2, '["960000046"]'),
  ('SK015914', '价格管理', '[]', 'SKILL', NULL, '["JC-1WNNTFOGQA"]', 'LLM_GEN', NULL, 1, 2, NULL),


-- [REVIEW] SK015914 价格管理
-- [REVIEW] SK015915 商品调拨


-- BATCH: 行业 BOSS-017 新零售 × 职位 库存管理专员（职位码: JC-515KF4RR2）| 2026-11-29 | 编码区间 SK015021~MED015917 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 2/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015916', '库存盘点', '[]', 'SKILL', NULL, '["JC-515KF4RR2"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015917', '安全库存', '[]', 'METHOD', NULL, '["JC-515KF4RR2"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015916 库存盘点

-- [REVIEW] MED015917 安全库存

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 防损专家（职位码: LI-4T7DJ0I86）| 2026-11-29 | 编码区间 SK015021~SK034122 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 9/复用 6 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK015919', '视频监控巡查', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015920', '内盗调查', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015922', '收银稽核', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015923', '损耗数据分析', '[]', 'METHOD', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015925', '报警系统联动', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015926', '异常行为识别', '[]', 'SKILL', NULL, '["LI-4T7DJ0I86"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015918 防损体系

-- [REVIEW] SK015919 视频监控巡查

-- [REVIEW] SK015920 内盗调查

-- [REVIEW] SK015921 外盗防范

-- [REVIEW] SK015922 收银稽核

-- [REVIEW] MED015923 损耗数据分析

-- [REVIEW] SK015924 门店应急处置

-- [REVIEW] SK015925 报警系统联动

-- [REVIEW] SK015926 异常行为识别

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 督导专员（职位码: JC-2FK908IM76）| 2026-11-29 | 编码区间 SK015021~SK034053 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 2/复用 13 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('MED015927', '门店标准落地', '[]', 'METHOD', NULL, '["JC-2FK908IM76"]', 'LLM_GEN', NULL, 1, 2, NULL),


-- [REVIEW] MED015927 门店标准落地

-- [REVIEW] SK015928 督导报告

COMMIT;

-- BATCH: 行业 BOSS-017 新零售 × 职位 店员（职位码: JM-OK31XOBE5）| 2026-11-29 | 编码区间 SK015244~SK015892 | 来源清单 [960000046]GS1 全球标准(条码/零售) | 覆盖: 新增 0/复用 15 | 缺口: 见 [REVIEW]

START TRANSACTION;

COMMIT;



-- 来源登记: [998000017] BOSS直聘新零售行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/

-- BATCH: 行业 BOSS-017 新零售 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210240~EXP210255 | 新增 16 条 | 来源清单 [998000017] | 覆盖: 16 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('EXP210240', '新零售门店理货与陈列维护经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖新零售门店理货与陈列维护核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-1T4KCK4VP4"]', 'MINED', NULL, 1, 2, '[998000017]'),

  ('EXP210241', '新零售门店导购销售经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖新零售门店导购销售核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-2BW5SLX8ZU"]', 'MINED', NULL, 1, 2, '[998000017]'),

  ('EXP210242', '门店补货与库存盘点经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店补货与库存盘点核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["IN-2P3U7EQGFU"]', 'MINED', NULL, 1, 2, '[998000017]'),

  ('EXP210243', '零售商品管理与订货经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖零售商品管理与订货核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1WNNTFOGQA"]', 'MINED', NULL, 1, 2, '[998000017]'),

  ('EXP210244', '门店团队管理与业绩达成经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店团队管理与业绩达成核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-22Y2RUX4QB"]', 'MINED', NULL, 1, 2, '[998000017]'),

  ('EXP210245', '门店运营督导与标准落地经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店运营督导与标准落地核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2FK908IM76"]', 'MINED', NULL, 1, 2, '[998000017]'),

  ('EXP210246', '新零售门店全渠道运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖新零售门店全渠道运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2FNW9RQL3R"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210247', '零售库存周转管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖零售库存周转管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-515KF4RR2"]', 'MINED', NULL, 1, 2, '[998000017]'),


  ('EXP210249', '门店视觉陈列与主题布置经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店视觉陈列与主题布置核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-SROR683HA"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210250', '门店零售服务与收银经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店零售服务与收银核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JM-OK31XOBE5"]', 'MINED', NULL, 1, 2, '[998000017]'),


  ('EXP210252', '门店收银与日结对账经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖门店收银与日结对账核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-2AA71LATPI"]', 'MINED', NULL, 1, 2, '[998000017]'),
  ('EXP210253', '连锁门店经营管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖连锁门店经营管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-2G3ABA4C55"]', 'MINED', NULL, 1, 2, '[998000017]'),


  ('EXP210255', '社区团购团长运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于新零售行业相关职位","evidence_criteria":["简历任职记录覆盖社区团购团长运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["QL-ZXXA456ZZ"]', 'MINED', NULL, 1, 2, '[998000017]');
COMMIT;


-- [REVIEW] EXP210241 新零售门店导购销售经验 待人工复核
-- [REVIEW] EXP210242 门店补货与库存盘点经验 待人工复核

-- [REVIEW] EXP210243 零售商品管理与订货经验 待人工复核

-- [REVIEW] EXP210244 门店团队管理与业绩达成经验 待人工复核

-- [REVIEW] EXP210245 门店运营督导与标准落地经验 待人工复核

-- [REVIEW] EXP210246 新零售门店全渠道运营经验 待人工复核

-- [REVIEW] EXP210247 零售库存周转管理经验 待人工复核

-- [REVIEW] EXP210248 零售渠道运营与分销经验 待人工复核

-- [REVIEW] EXP210249 门店视觉陈列与主题布置经验 待人工复核

-- [REVIEW] EXP210250 门店零售服务与收银经验 待人工复核

-- [REVIEW] EXP210251 门店促销执行与转化经验 待人工复核

-- [REVIEW] EXP210252 门店收银与日结对账经验 待人工复核

-- [REVIEW] EXP210253 连锁门店经营管理经验 待人工复核

-- [REVIEW] EXP210254 零售门店防损与库存稽核经验 待人工复核

-- [REVIEW] EXP210255 社区团购团长运营经验 待人工复核


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
VALUES
  ('EXP015842', '两年零售运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"2年以上零售连锁运营管理经验"}', '["JC-2F0VK1D57N"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
