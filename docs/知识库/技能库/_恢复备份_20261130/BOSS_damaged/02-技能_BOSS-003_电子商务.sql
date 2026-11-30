-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- 行业: BOSS-003 电子商务 | Agent N1 | 2026-11-29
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
-- BATCH: 行业 BOSS-003 电子商务 × 职位 电商运营专员（职位码: JC-1XKTK0RT8V）| 2026-11-29 | 编码区间 SK015021~EXP015470 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 13/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015456', '店铺运营', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('MED015459', '大促活动运营', '[]', 'METHOD', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015460', '付费推广投放', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015461', '商品上下架管理', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('SK015462', '店铺评分维护', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015463', '电商数据分析', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('MED015464', '详情页优化', '[]', 'METHOD', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015465', '评价管理', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015466', 'SKU 管理', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015467', '优惠促销设置', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015468', '库存管理', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('SK015469', '发货管理', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('EXP015470', '一年电商运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015459 大促活动运营
-- [REVIEW] SK015460 付费推广投放
-- [REVIEW] SK015462 店铺评分维护
-- [REVIEW] MED015464 详情页优化
-- [REVIEW] SK015465 评价管理
-- [REVIEW] SK015466 SKU 管理
-- [REVIEW] SK015467 优惠促销设置
-- [REVIEW] EXP015470 一年电商运营经验
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 淘宝/天猫运营（职位码: CZ-16T4XIQ0ZQ）| 2026-11-29 | 编码区间 MED015037~EXP015476 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 6/复用 14 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015471', '电商后台操作', '[]', 'SKILL', NULL, '["CZ-16T4XIQ0ZQ"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('MED015472', '分销推广', '[]', 'METHOD', NULL, '["CZ-16T4XIQ0ZQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015473', '新品推广', '[]', 'METHOD', NULL, '["CZ-16T4XIQ0ZQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015474', '电商搜索排名', '[]', 'METHOD', NULL, '["CZ-16T4XIQ0ZQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015475', '内容种草', '[]', 'METHOD', NULL, '["CZ-16T4XIQ0ZQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015476', '淘宝天猫运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["CZ-16T4XIQ0ZQ"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015472 分销推广
-- [REVIEW] MED015473 新品推广
-- [REVIEW] MED015474 电商搜索排名
-- [REVIEW] MED015475 内容种草
-- [REVIEW] EXP015476 淘宝天猫运营经验
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 亚马逊运营专员（职位码: JC-909GFXE4D）| 2026-11-29 | 编码区间 MED015004~EXP015490 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 14/复用 6 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015477', '跨境平台运营', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015478', 'Listing 优化', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015479', '站内广告投放', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015480', 'FBA 物流管理', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015481', '海外市场选品', '[]', 'METHOD', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015482', '跨境合规', '[]', 'METHOD', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015483', '跨境收款结算', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015484', '海外评价管理', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015485', '跨境品牌备案', '[]', 'METHOD', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015486', 'ERP 系统操作', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015487', '店铺矩阵管理', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015488', '外贸英语沟通', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015489', '站外引流', '[]', 'METHOD', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015490', '跨境运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015477 跨境平台运营
-- [REVIEW] SK015478 Listing 优化
-- [REVIEW] SK015479 站内广告投放
-- [REVIEW] SK015480 FBA 物流管理
-- [REVIEW] MED015481 海外市场选品
-- [REVIEW] MED015482 跨境合规
-- [REVIEW] SK015483 跨境收款结算
-- [REVIEW] SK015484 海外评价管理
-- [REVIEW] MED015485 跨境品牌备案
-- [REVIEW] SK015486 ERP 系统操作
-- [REVIEW] SK015487 店铺矩阵管理
-- [REVIEW] SK015488 外贸英语沟通
-- [REVIEW] MED015489 站外引流
-- [REVIEW] EXP015490 跨境运营经验
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 主播（职位码: JM-9QZOEAR8T）| 2026-11-29 | 编码区间 SK015241~EXP015506 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 16/复用 4 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015491', '直播话术', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015492', '产品讲解', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015493', '互动控场', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015494', '直播节奏把控', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015495', '商品卖点提炼', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015496', '促单话术', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015497', '直播活动玩法', '[]', 'METHOD', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015498', '镜头形象管理', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015499', '直播复盘', '[]', 'METHOD', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015500', '直播合规用语', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015501', '直播数据分析', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015502', '直播排品', '[]', 'METHOD', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015503', '直播脚本撰写', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015504', '普通话表达', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015505', '直播突发应对', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015506', '一年直播带货经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015491 直播话术
-- [REVIEW] SK015492 产品讲解
-- [REVIEW] SK015493 互动控场
-- [REVIEW] SK015494 直播节奏把控
-- [REVIEW] SK015495 商品卖点提炼
-- [REVIEW] SK015496 促单话术
-- [REVIEW] MED015497 直播活动玩法
-- [REVIEW] SK015498 镜头形象管理
-- [REVIEW] MED015499 直播复盘
-- [REVIEW] SK015500 直播合规用语
-- [REVIEW] SK015501 直播数据分析
-- [REVIEW] MED015502 直播排品
-- [REVIEW] SK015503 直播脚本撰写
-- [REVIEW] SK015504 普通话表达
-- [REVIEW] SK015505 直播突发应对
-- [REVIEW] EXP015506 一年直播带货经验
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 直播中控（职位码: 51-25QKF9XVKM）| 2026-11-29 | 编码区间 SK015021~SK015513 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 7/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015507', '直播场控', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015508', '中控台操作', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015509', '直播评论管理', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015510', '直播应急处理', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015511', '直播数据记录', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015512', '直播设备调试', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015513', '直播库存同步', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015507 直播场控
-- [REVIEW] SK015508 中控台操作
-- [REVIEW] SK015509 直播评论管理
-- [REVIEW] SK015510 直播应急处理
-- [REVIEW] SK015511 直播数据记录
-- [REVIEW] SK015512 直播设备调试
-- [REVIEW] SK015513 直播库存同步
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 直播运营（职位码: 51-T4A4OTK4U）| 2026-11-29 | 编码区间 SK015021~EXP015518 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015514', '主播招募管理', '[]', 'SKILL', NULL, '["51-T4A4OTK4U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015515', '直播排期', '[]', 'METHOD', NULL, '["51-T4A4OTK4U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015516', '直播投流', '[]', 'SKILL', NULL, '["51-T4A4OTK4U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015517', '直播GMV管理', '[]', 'SKILL', NULL, '["51-T4A4OTK4U"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015518', '一年直播运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["51-T4A4OTK4U"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015514 主播招募管理
-- [REVIEW] MED015515 直播排期
-- [REVIEW] SK015516 直播投流
-- [REVIEW] SK015517 直播GMV管理
-- [REVIEW] EXP015518 一年直播运营经验
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 电商客服专员（职位码: JC-UKQAET0M4）| 2026-11-29 | 编码区间 MED015245~SK015525 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015519', '售前咨询接待', '[]', 'SKILL', NULL, '["JC-UKQAET0M4"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('SK015520', '订单处理', '[]', 'SKILL', NULL, '["JC-UKQAET0M4"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('SK015521', '物流查询跟进', '[]', 'SKILL', NULL, '["JC-UKQAET0M4"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('SK015522', '退换货处理', '[]', 'SKILL', NULL, '["JC-UKQAET0M4"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('MED015523', '催付挽回', '[]', 'METHOD', NULL, '["JC-UKQAET0M4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015524', '好评引导', '[]', 'SKILL', NULL, '["JC-UKQAET0M4"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015525', '物流时效监控', '[]', 'SKILL', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015523 催付挽回
-- [REVIEW] SK015524 好评引导
-- [REVIEW] SK015525 物流时效监控
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 售后客服（职位码: 58-21V5D46338）| 2026-11-29 | 编码区间 SK015244~SK015529 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 4/复用 16 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015526', '售后政策解读', '[]', 'SKILL', NULL, '["58-21V5D46338"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015527', '退款审核', '[]', 'SKILL', NULL, '["58-21V5D46338"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015528', '售后维修跟进', '[]', 'SKILL', NULL, '["58-21V5D46338"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015529', '平台纠纷处理', '[]', 'SKILL', NULL, '["58-21V5D46338"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015526 售后政策解读
-- [REVIEW] SK015527 退款审核
-- [REVIEW] SK015528 售后维修跟进
-- [REVIEW] SK015529 平台纠纷处理
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 选品师（职位码: CZ-FFBZME26G）| 2026-11-29 | 编码区间 MED015004~MED015537 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015530', '市场选品分析', '[]', 'METHOD', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015531', '供应商比价', '[]', 'METHOD', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015532', '毛利测算', '[]', 'METHOD', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015533', '潮流趋势捕捉', '[]', 'METHOD', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015534', '样品评估', '[]', 'METHOD', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015535', '季节选品规划', '[]', 'METHOD', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015536', '货品质量验收', '[]', 'SKILL', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015537', '商品企划', '[]', 'METHOD', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015530 市场选品分析
-- [REVIEW] MED015531 供应商比价
-- [REVIEW] MED015532 毛利测算
-- [REVIEW] MED015533 潮流趋势捕捉
-- [REVIEW] MED015534 样品评估
-- [REVIEW] MED015535 季节选品规划
-- [REVIEW] SK015536 货品质量验收
-- [REVIEW] MED015537 商品企划
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 采购专员（职位码: LI-1KZ40Z7FQC）| 2026-11-29 | 编码区间 SK015021~SK015547 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 10/复用 10 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015538', '采购计划制定', '[]', 'METHOD', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015539', '供应商开发', '[]', 'SKILL', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015540', '采购合同管理', '[]', 'SKILL', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015541', '比价议价', '[]', 'METHOD', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015542', '采购订单跟进', '[]', 'SKILL', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015543', '到货验收', '[]', 'SKILL', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015544', '供应商考核', '[]', 'METHOD', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015545', '采购成本核算', '[]', 'SKILL', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015546', 'WMS 系统操作', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015547', '履约管理', '[]', 'SKILL', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015538 采购计划制定
-- [REVIEW] SK015539 供应商开发
-- [REVIEW] SK015540 采购合同管理
-- [REVIEW] MED015541 比价议价
-- [REVIEW] SK015542 采购订单跟进
-- [REVIEW] SK015543 到货验收
-- [REVIEW] MED015544 供应商考核
-- [REVIEW] SK015545 采购成本核算
-- [REVIEW] SK015546 WMS 系统操作
-- [REVIEW] SK015547 履约管理
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 电商美工（职位码: GJ-2LNMQS8MCC）| 2026-11-29 | 编码区间 MED015214~MED015553 | 来源清单 [960000017]Figma 帮助中心 | 覆盖: 新增 6/复用 14 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015548', '详情页设计', '[]', 'SKILL', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015549', '主图设计', '[]', 'SKILL', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015550', '推广素材设计', '[]', 'SKILL', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015551', '大促视觉包装', '[]', 'SKILL', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015552', '视频封面设计', '[]', 'SKILL', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015553', '平台图片规范', '[]', 'METHOD', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015548 详情页设计
-- [REVIEW] SK015549 主图设计
-- [REVIEW] SK015550 推广素材设计
-- [REVIEW] SK015551 大促视觉包装
-- [REVIEW] SK015552 视频封面设计
-- [REVIEW] MED015553 平台图片规范
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 商品运营（职位码: JC-1P0BZ7H5MO）| 2026-11-29 | 编码区间 MED015004~MED015558 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015554', '商品毛利管理', '[]', 'SKILL', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015555', '库存周转优化', '[]', 'METHOD', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015556', '爆款打造', '[]', 'METHOD', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015557', '商品结构优化', '[]', 'METHOD', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015558', '滞销清理', '[]', 'METHOD', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015554 商品毛利管理
-- [REVIEW] MED015555 库存周转优化
-- [REVIEW] MED015556 爆款打造
-- [REVIEW] MED015557 商品结构优化
-- [REVIEW] MED015558 滞销清理
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 品类运营（职位码: 51-20FGZMHFOU）| 2026-11-29 | 编码区间 MED015004~MED015563 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015559', '品类规划', '[]', 'METHOD', NULL, '["51-20FGZMHFOU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015560', '品牌池管理', '[]', 'SKILL', NULL, '["51-20FGZMHFOU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015561', '类目招商', '[]', 'SKILL', NULL, '["51-20FGZMHFOU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015562', '品类增长策略', '[]', 'METHOD', NULL, '["51-20FGZMHFOU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015563', '流量结构分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015559 品类规划
-- [REVIEW] SK015560 品牌池管理
-- [REVIEW] SK015561 类目招商
-- [REVIEW] MED015562 品类增长策略
-- [REVIEW] MED015563 流量结构分析
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 供应链（职位码: 51-2BOQM5J5FN）| 2026-11-29 | 编码区间 SK015021~SK015571 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015564', '供需计划', '[]', 'METHOD', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015565', '库存优化', '[]', 'METHOD', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015566', '物流供应商管理', '[]', 'SKILL', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015567', '仓储规划', '[]', 'SKILL', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015568', '供应链成本优化', '[]', 'METHOD', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015569', '补货计划', '[]', 'METHOD', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015570', '线路规划', '[]', 'METHOD', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015571', '运费核算', '[]', 'SKILL', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015564 供需计划
-- [REVIEW] MED015565 库存优化
-- [REVIEW] SK015566 物流供应商管理
-- [REVIEW] SK015567 仓储规划
-- [REVIEW] MED015568 供应链成本优化
-- [REVIEW] MED015569 补货计划
-- [REVIEW] MED015570 线路规划
-- [REVIEW] SK015571 运费核算
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 仓储（职位码: 51-L2Q8RY23X）| 2026-11-29 | 编码区间 SK015021~MED015580 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015572', '入库验收', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('SK015573', '库位管理', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015574', '拣货打包', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('SK015575', '盘点管理', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('SK015576', '出库复核', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015577', '退货入库处理', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015578', '仓储设备操作', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015579', '仓储安全管理', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015580', '仓内排班管理', '[]', 'METHOD', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015573 库位管理
-- [REVIEW] SK015576 出库复核
-- [REVIEW] SK015577 退货入库处理
-- [REVIEW] SK015578 仓储设备操作
-- [REVIEW] SK015579 仓储安全管理
-- [REVIEW] MED015580 仓内排班管理
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 物流（职位码: FJ-F3KTJ455J）| 2026-11-29 | 编码区间 SK015021~MED015583 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 3/复用 17 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015581', '异常件处理', '[]', 'SKILL', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015582', '揽收交接管理', '[]', 'SKILL', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015583', '物流成本优化', '[]', 'METHOD', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015581 异常件处理
-- [REVIEW] SK015582 揽收交接管理
-- [REVIEW] MED015583 物流成本优化
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 买手（职位码: 51-MVL2YLX8Z）| 2026-11-29 | 编码区间 MED015004~SK015586 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 3/复用 17 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015584', '货源开发', '[]', 'SKILL', NULL, '["51-MVL2YLX8Z"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015585', '品牌方关系维护', '[]', 'SKILL', NULL, '["51-MVL2YLX8Z"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015586', '商品陈列搭配', '[]', 'SKILL', NULL, '["51-MVL2YLX8Z"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015584 货源开发
-- [REVIEW] SK015585 品牌方关系维护
-- [REVIEW] SK015586 商品陈列搭配
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 电商数据分析师（职位码: JC-1BQHP78RXI）| 2026-11-29 | 编码区间 MED015017~MED015591 | 来源清单 [960000006]MySQL 参考手册 [960000018]Python 官方文档 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015587', 'GMV 拆解', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015588', '客单价分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015589', '复购分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015590', '大促复盘分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015591', '竞品销量监控', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015587 GMV 拆解
-- [REVIEW] MED015588 客单价分析
-- [REVIEW] MED015589 复购分析
-- [REVIEW] MED015590 大促复盘分析
-- [REVIEW] MED015591 竞品销量监控
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 会员运营专员（职位码: JC-12QDWYRN7D）| 2026-11-29 | 编码区间 MED015017~MED015595 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 4/复用 12 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015592', '会员权益设计', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015593', '积分运营', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015594', '储值卡运营', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015595', '权益成本测算', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015592 会员权益设计
-- [REVIEW] MED015593 积分运营
-- [REVIEW] MED015594 储值卡运营
-- [REVIEW] MED015595 权益成本测算
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 电商产品经理（职位码: LI-2FOGIP6IQQ）| 2026-11-29 | 编码区间 SK015001~SK015600 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015596', '交易流程设计', '[]', 'SKILL', NULL, '["LI-2FOGIP6IQQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015597', '购物车优化', '[]', 'SKILL', NULL, '["LI-2FOGIP6IQQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015598', '支付体验设计', '[]', 'SKILL', NULL, '["LI-2FOGIP6IQQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015599', '订单中台设计', '[]', 'SKILL', NULL, '["LI-2FOGIP6IQQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015600', '营销工具设计', '[]', 'SKILL', NULL, '["LI-2FOGIP6IQQ"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015596 交易流程设计
-- [REVIEW] SK015597 购物车优化
-- [REVIEW] SK015598 支付体验设计
-- [REVIEW] SK015599 订单中台设计
-- [REVIEW] SK015600 营销工具设计
COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 私域运营（职位码: JC-1IX0UPGSGY）| 2026-11-29 | 编码区间 MED015037~MED015606 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 14 | 缺口: 见 [REVIEW]
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED015601', '私域引流', '[]', 'METHOD', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015602', '企业微信运营', '[]', 'SKILL', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015603', '朋友圈运营', '[]', 'SKILL', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015604', '私域 SOP 设计', '[]', 'METHOD', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015605', '社群激活', '[]', 'METHOD', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015606', '私聊转化', '[]', 'METHOD', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015601 私域引流
-- [REVIEW] SK015602 企业微信运营
-- [REVIEW] SK015603 朋友圈运营
-- [REVIEW] MED015604 私域 SOP 设计
-- [REVIEW] MED015605 社群激活
-- [REVIEW] MED015606 私聊转化
COMMIT;

-- 来源登记: [998000003] BOSS直聘电子商务行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-003 电子商务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210028~EXP210043 | 新增 16 条 | 来源清单 [998000003] | 覆盖: 16 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210028', '电商平台品类运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商平台品类运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-20FGZMHFOU"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210029', '电商直播间中控执行经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商直播间中控执行核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-25QKF9XVKM"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210030', '电商供应链协同管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商供应链协同管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-2BOQM5J5FN"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210031', '电商仓配库存管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商仓配库存管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-L2Q8RY23X"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210032', '电商选品与采买议价经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商选品与采买议价核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-MVL2YLX8Z"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210033', '电商平台售后客服处理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商平台售后客服处理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["58-21V5D46338"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210034', '电商货品选品与上新测款经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商货品选品与上新测款核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["CZ-FFBZME26G"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210035', '电商物流履约时效管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商物流履约时效管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-F3KTJ455J"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210036', '电商视觉设计与详情页优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商视觉设计与详情页优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["GJ-2LNMQS8MCC"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210037', '电商会员体系运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商会员体系运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12QDWYRN7D"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210038', '电商业务数据分析与诊断经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商业务数据分析与诊断核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1BQHP78RXI"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210039', '电商私域流量运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商私域流量运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1IX0UPGSGY"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210040', '电商商品运营与动销管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商商品运营与动销管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1P0BZ7H5MO"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210041', '电商平台售前客服咨询转化经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商平台售前客服咨询转化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-UKQAET0M4"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210042', '电商采购与供应商管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商采购与供应商管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-1KZ40Z7FQC"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210043', '电商产品需求与功能迭代经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商产品需求与功能迭代核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-2FOGIP6IQQ"]', 'MINED', NULL, 1, 2, '[998000003]');
COMMIT;
-- [REVIEW] EXP210028 电商平台品类运营经验 待人工复核
-- [REVIEW] EXP210029 电商直播间中控执行经验 待人工复核
-- [REVIEW] EXP210030 电商供应链协同管理经验 待人工复核
-- [REVIEW] EXP210031 电商仓配库存管理经验 待人工复核
-- [REVIEW] EXP210032 电商选品与采买议价经验 待人工复核
-- [REVIEW] EXP210033 电商平台售后客服处理经验 待人工复核
-- [REVIEW] EXP210034 电商货品选品与上新测款经验 待人工复核
-- [REVIEW] EXP210035 电商物流履约时效管理经验 待人工复核
-- [REVIEW] EXP210036 电商视觉设计与详情页优化经验 待人工复核
-- [REVIEW] EXP210037 电商会员体系运营经验 待人工复核
-- [REVIEW] EXP210038 电商业务数据分析与诊断经验 待人工复核
-- [REVIEW] EXP210039 电商私域流量运营经验 待人工复核
-- [REVIEW] EXP210040 电商商品运营与动销管理经验 待人工复核
-- [REVIEW] EXP210041 电商平台售前客服咨询转化经验 待人工复核
-- [REVIEW] EXP210042 电商采购与供应商管理经验 待人工复核
-- [REVIEW] EXP210043 电商产品需求与功能迭代经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- 行业: BOSS-003 电子商务 | Agent N1 | 2026-11-29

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

-- BATCH: 行业 BOSS-003 电子商务 × 职位 电商运营专员（职位码: JC-1XKTK0RT8V）| 2026-11-29 | 编码区间 SK015021~EXP015470 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 13/复用 11 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('MED015459', '大促活动运营', '[]', 'METHOD', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015460', '付费推广投放', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015462', '店铺评分维护', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015463', '电商数据分析', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),


  ('SK015465', '评价管理', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015466', 'SKU 管理', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015468', '库存管理', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),
  ('SK015469', '发货管理', '[]', 'SKILL', NULL, '["JC-1XKTK0RT8V"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),


-- [REVIEW] SK015460 付费推广投放
-- [REVIEW] SK015462 店铺评分维护


-- [REVIEW] SK015465 评价管理
-- [REVIEW] SK015466 SKU 管理

-- [REVIEW] SK015467 优惠促销设置

-- [REVIEW] EXP015470 一年电商运营经验

COMMIT;

-- BATCH: 行业 BOSS-003 电子商务 × 职位 淘宝/天猫运营（职位码: CZ-16T4XIQ0ZQ）| 2026-11-29 | 编码区间 MED015037~EXP015476 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 6/复用 14 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015471', '电商后台操作', '[]', 'SKILL', NULL, '["CZ-16T4XIQ0ZQ"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),

  ('MED015472', '分销推广', '[]', 'METHOD', NULL, '["CZ-16T4XIQ0ZQ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015473', '新品推广', '[]', 'METHOD', NULL, '["CZ-16T4XIQ0ZQ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015474', '电商搜索排名', '[]', 'METHOD', NULL, '["CZ-16T4XIQ0ZQ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015475', '内容种草', '[]', 'METHOD', NULL, '["CZ-16T4XIQ0ZQ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('EXP015476', '淘宝天猫运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["CZ-16T4XIQ0ZQ"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] MED015473 新品推广
-- [REVIEW] MED015474 电商搜索排名


-- [REVIEW] EXP015476 淘宝天猫运营经验
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015477', '跨境平台运营', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015478', 'Listing 优化', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015479', '站内广告投放', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015480', 'FBA 物流管理', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015481', '海外市场选品', '[]', 'METHOD', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015482', '跨境合规', '[]', 'METHOD', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015483', '跨境收款结算', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015484', '海外评价管理', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015485', '跨境品牌备案', '[]', 'METHOD', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015487', '店铺矩阵管理', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015488', '外贸英语沟通', '[]', 'SKILL', NULL, '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('EXP015490', '跨境运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JC-909GFXE4D"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015477 跨境平台运营


-- [REVIEW] SK015479 站内广告投放
-- [REVIEW] SK015480 FBA 物流管理


-- [REVIEW] MED015482 跨境合规
-- [REVIEW] SK015483 跨境收款结算


-- [REVIEW] MED015485 跨境品牌备案
-- [REVIEW] SK015486 ERP 系统操作


-- [REVIEW] SK015488 外贸英语沟通
-- [REVIEW] MED015489 站外引流


COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 主播（职位码: JM-9QZOEAR8T）| 2026-11-29 | 编码区间 SK015241~EXP015506 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 16/复用 4 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015491', '直播话术', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015492', '产品讲解', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015493', '互动控场', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015494', '直播节奏把控', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015495', '商品卖点提炼', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015496', '促单话术', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015497', '直播活动玩法', '[]', 'METHOD', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015498', '镜头形象管理', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015499', '直播复盘', '[]', 'METHOD', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015500', '直播合规用语', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015501', '直播数据分析', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015502', '直播排品', '[]', 'METHOD', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015503', '直播脚本撰写', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015504', '普通话表达', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015505', '直播突发应对', '[]', 'SKILL', NULL, '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),

-- [REVIEW] SK015491 直播话术


-- [REVIEW] SK015493 互动控场
-- [REVIEW] SK015494 直播节奏把控


-- [REVIEW] SK015496 促单话术
-- [REVIEW] MED015497 直播活动玩法


-- [REVIEW] MED015499 直播复盘
-- [REVIEW] SK015500 直播合规用语


-- [REVIEW] MED015502 直播排品
-- [REVIEW] SK015503 直播脚本撰写


-- [REVIEW] SK015505 直播突发应对
-- [REVIEW] EXP015506 一年直播带货经验


-- BATCH: 行业 BOSS-003 电子商务 × 职位 直播中控（职位码: 51-25QKF9XVKM）| 2026-11-29 | 编码区间 SK015021~SK015513 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 7/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK015508', '中控台操作', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015509', '直播评论管理', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015510', '直播应急处理', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015511', '直播数据记录', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015512', '直播设备调试', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015513', '直播库存同步', '[]', 'SKILL', NULL, '["51-25QKF9XVKM"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015507 直播场控

-- [REVIEW] SK015508 中控台操作

-- [REVIEW] SK015509 直播评论管理

-- [REVIEW] SK015510 直播应急处理

-- [REVIEW] SK015511 直播数据记录

-- [REVIEW] SK015512 直播设备调试

-- [REVIEW] SK015513 直播库存同步

COMMIT;

-- BATCH: 行业 BOSS-003 电子商务 × 职位 直播运营（职位码: 51-T4A4OTK4U）| 2026-11-29 | 编码区间 SK015021~EXP015518 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015514', '主播招募管理', '[]', 'SKILL', NULL, '["51-T4A4OTK4U"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015515', '直播排期', '[]', 'METHOD', NULL, '["51-T4A4OTK4U"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015516', '直播投流', '[]', 'SKILL', NULL, '["51-T4A4OTK4U"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015517', '直播GMV管理', '[]', 'SKILL', NULL, '["51-T4A4OTK4U"]', 'LLM_GEN', NULL, 1, 2, NULL),
-- [REVIEW] SK015514 主播招募管理


-- [REVIEW] SK015516 直播投流
-- [REVIEW] SK015517 直播GMV管理


COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 电商客服专员（职位码: JC-UKQAET0M4）| 2026-11-29 | 编码区间 MED015245~SK015525 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 7/复用 13 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015519', '售前咨询接待', '[]', 'SKILL', NULL, '["JC-UKQAET0M4"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),

  ('SK015520', '订单处理', '[]', 'SKILL', NULL, '["JC-UKQAET0M4"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),

  ('SK015521', '物流查询跟进', '[]', 'SKILL', NULL, '["JC-UKQAET0M4"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),

  ('SK015522', '退换货处理', '[]', 'SKILL', NULL, '["JC-UKQAET0M4"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),

  ('MED015523', '催付挽回', '[]', 'METHOD', NULL, '["JC-UKQAET0M4"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015524', '好评引导', '[]', 'SKILL', NULL, '["JC-UKQAET0M4"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015525', '物流时效监控', '[]', 'SKILL', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015523 催付挽回

-- [REVIEW] SK015524 好评引导

-- [REVIEW] SK015525 物流时效监控

COMMIT;

-- BATCH: 行业 BOSS-003 电子商务 × 职位 售后客服（职位码: 58-21V5D46338）| 2026-11-29 | 编码区间 SK015244~SK015529 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 4/复用 16 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK015526', '售后政策解读', '[]', 'SKILL', NULL, '["58-21V5D46338"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK015527', '退款审核', '[]', 'SKILL', NULL, '["58-21V5D46338"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015528', '售后维修跟进', '[]', 'SKILL', NULL, '["58-21V5D46338"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015529', '平台纠纷处理', '[]', 'SKILL', NULL, '["58-21V5D46338"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015526 售后政策解读

-- [REVIEW] SK015527 退款审核

-- [REVIEW] SK015528 售后维修跟进

-- [REVIEW] SK015529 平台纠纷处理

COMMIT;

-- BATCH: 行业 BOSS-003 电子商务 × 职位 选品师（职位码: CZ-FFBZME26G）| 2026-11-29 | 编码区间 MED015004~MED015537 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 8/复用 12 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED015530', '市场选品分析', '[]', 'METHOD', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015531', '供应商比价', '[]', 'METHOD', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015533', '潮流趋势捕捉', '[]', 'METHOD', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015534', '样品评估', '[]', 'METHOD', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015536', '货品质量验收', '[]', 'SKILL', NULL, '["CZ-FFBZME26G"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015537', '商品企划', '[]', 'METHOD', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] MED015531 供应商比价

-- [REVIEW] MED015532 毛利测算

-- [REVIEW] MED015533 潮流趋势捕捉

-- [REVIEW] MED015534 样品评估

-- [REVIEW] MED015535 季节选品规划

-- [REVIEW] SK015536 货品质量验收

-- [REVIEW] MED015537 商品企划

COMMIT;

-- BATCH: 行业 BOSS-003 电子商务 × 职位 采购专员（职位码: LI-1KZ40Z7FQC）| 2026-11-29 | 编码区间 SK015021~SK015547 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 10/复用 10 | 缺口: 见 [REVIEW]

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED015538', '采购计划制定', '[]', 'METHOD', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015540', '采购合同管理', '[]', 'SKILL', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015541', '比价议价', '[]', 'METHOD', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015542', '采购订单跟进', '[]', 'SKILL', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015543', '到货验收', '[]', 'SKILL', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015544', '供应商考核', '[]', 'METHOD', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015545', '采购成本核算', '[]', 'SKILL', NULL, '["LI-1KZ40Z7FQC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015546', 'WMS 系统操作', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015547', '履约管理', '[]', 'SKILL', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015538 采购计划制定

-- [REVIEW] SK015539 供应商开发

-- [REVIEW] SK015540 采购合同管理
-- [REVIEW] MED015541 比价议价


-- [REVIEW] SK015543 到货验收
-- [REVIEW] MED015544 供应商考核


-- [REVIEW] SK015546 WMS 系统操作
-- [REVIEW] SK015547 履约管理


-- BATCH: 行业 BOSS-003 电子商务 × 职位 电商美工（职位码: GJ-2LNMQS8MCC）| 2026-11-29 | 编码区间 MED015214~MED015553 | 来源清单 [960000017]Figma 帮助中心 | 覆盖: 新增 6/复用 14 | 缺口: 见 [REVIEW]
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015548', '详情页设计', '[]', 'SKILL', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015549', '主图设计', '[]', 'SKILL', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015550', '推广素材设计', '[]', 'SKILL', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015551', '大促视觉包装', '[]', 'SKILL', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015552', '视频封面设计', '[]', 'SKILL', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015553', '平台图片规范', '[]', 'METHOD', NULL, '["GJ-2LNMQS8MCC"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015548 详情页设计

-- [REVIEW] SK015549 主图设计

-- [REVIEW] SK015550 推广素材设计

-- [REVIEW] SK015551 大促视觉包装

-- [REVIEW] SK015552 视频封面设计

-- [REVIEW] MED015553 平台图片规范

COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 商品运营（职位码: JC-1P0BZ7H5MO）| 2026-11-29 | 编码区间 MED015004~MED015558 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK015554', '商品毛利管理', '[]', 'SKILL', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015555', '库存周转优化', '[]', 'METHOD', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015557', '商品结构优化', '[]', 'METHOD', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015558', '滞销清理', '[]', 'METHOD', NULL, '["JC-1P0BZ7H5MO"]', 'LLM_GEN', NULL, 1, 2, NULL);


-- [REVIEW] MED015555 库存周转优化
-- [REVIEW] MED015556 爆款打造


-- [REVIEW] MED015558 滞销清理

COMMIT;

-- BATCH: 行业 BOSS-003 电子商务 × 职位 品类运营（职位码: 51-20FGZMHFOU）| 2026-11-29 | 编码区间 MED015004~MED015563 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015559', '品类规划', '[]', 'METHOD', NULL, '["51-20FGZMHFOU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015560', '品牌池管理', '[]', 'SKILL', NULL, '["51-20FGZMHFOU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015561', '类目招商', '[]', 'SKILL', NULL, '["51-20FGZMHFOU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015562', '品类增长策略', '[]', 'METHOD', NULL, '["51-20FGZMHFOU"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015563', '流量结构分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015559 品类规划

-- [REVIEW] SK015560 品牌池管理

-- [REVIEW] SK015561 类目招商

-- [REVIEW] MED015562 品类增长策略

-- [REVIEW] MED015563 流量结构分析
COMMIT;


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED015564', '供需计划', '[]', 'METHOD', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015566', '物流供应商管理', '[]', 'SKILL', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015567', '仓储规划', '[]', 'SKILL', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015568', '供应链成本优化', '[]', 'METHOD', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015569', '补货计划', '[]', 'METHOD', NULL, '["51-2BOQM5J5FN"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015570', '线路规划', '[]', 'METHOD', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015571', '运费核算', '[]', 'SKILL', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015564 供需计划

-- [REVIEW] MED015565 库存优化

-- [REVIEW] SK015566 物流供应商管理

-- [REVIEW] SK015567 仓储规划

-- [REVIEW] MED015568 供应链成本优化

-- [REVIEW] MED015569 补货计划

-- [REVIEW] MED015570 线路规划
-- [REVIEW] SK015571 运费核算


-- BATCH: 行业 BOSS-003 电子商务 × 职位 仓储（职位码: 51-L2Q8RY23X）| 2026-11-29 | 编码区间 SK015021~MED015580 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 9/复用 11 | 缺口: 见 [REVIEW]
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES

  ('SK015572', '入库验收', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),

  ('SK015573', '库位管理', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015574', '拣货打包', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),

  ('SK015575', '盘点管理', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'STANDARD', NULL, 1, 2, '["960000034"]'),

  ('SK015576', '出库复核', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015577', '退货入库处理', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015578', '仓储设备操作', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015579', '仓储安全管理', '[]', 'SKILL', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015580', '仓内排班管理', '[]', 'METHOD', NULL, '["51-L2Q8RY23X"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015573 库位管理

-- [REVIEW] SK015576 出库复核


-- [REVIEW] SK015578 仓储设备操作
-- [REVIEW] SK015579 仓储安全管理


COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 物流（职位码: FJ-F3KTJ455J）| 2026-11-29 | 编码区间 SK015021~MED015583 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 3/复用 17 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015581', '异常件处理', '[]', 'SKILL', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015582', '揽收交接管理', '[]', 'SKILL', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015583', '物流成本优化', '[]', 'METHOD', NULL, '["FJ-F3KTJ455J"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015581 异常件处理

-- [REVIEW] SK015582 揽收交接管理

-- [REVIEW] MED015583 物流成本优化

COMMIT;

-- BATCH: 行业 BOSS-003 电子商务 × 职位 买手（职位码: 51-MVL2YLX8Z）| 2026-11-29 | 编码区间 MED015004~SK015586 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 3/复用 17 | 缺口: 见 [REVIEW]

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK015584', '货源开发', '[]', 'SKILL', NULL, '["51-MVL2YLX8Z"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('SK015586', '商品陈列搭配', '[]', 'SKILL', NULL, '["51-MVL2YLX8Z"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] SK015584 货源开发


-- [REVIEW] SK015586 商品陈列搭配
COMMIT;


START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015587', 'GMV 拆解', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015588', '客单价分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015589', '复购分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015590', '大促复盘分析', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015591', '竞品销量监控', '[]', 'METHOD', NULL, '["JC-1BQHP78RXI"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] MED015587 GMV 拆解

-- [REVIEW] MED015588 客单价分析

-- [REVIEW] MED015589 复购分析

-- [REVIEW] MED015590 大促复盘分析

-- [REVIEW] MED015591 竞品销量监控

COMMIT;
-- BATCH: 行业 BOSS-003 电子商务 × 职位 会员运营专员（职位码: JC-12QDWYRN7D）| 2026-11-29 | 编码区间 MED015017~MED015595 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 4/复用 12 | 缺口: 见 [REVIEW]


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED015592', '会员权益设计', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015593', '积分运营', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', NULL, 1, 2, NULL),


  ('MED015595', '权益成本测算', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [REVIEW] MED015592 会员权益设计


-- [REVIEW] MED015594 储值卡运营
-- [REVIEW] MED015595 权益成本测算

COMMIT;

-- BATCH: 行业 BOSS-003 电子商务 × 职位 电商产品经理（职位码: LI-2FOGIP6IQQ）| 2026-11-29 | 编码区间 SK015001~SK015600 | 来源清单 [960000034]电子商务师国家职业技能标准 | 覆盖: 新增 5/复用 15 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK015596', '交易流程设计', '[]', 'SKILL', NULL, '["LI-2FOGIP6IQQ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015597', '购物车优化', '[]', 'SKILL', NULL, '["LI-2FOGIP6IQQ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015598', '支付体验设计', '[]', 'SKILL', NULL, '["LI-2FOGIP6IQQ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015599', '订单中台设计', '[]', 'SKILL', NULL, '["LI-2FOGIP6IQQ"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015600', '营销工具设计', '[]', 'SKILL', NULL, '["LI-2FOGIP6IQQ"]', 'LLM_GEN', NULL, 1, 2, NULL);

-- [REVIEW] SK015596 交易流程设计


-- [REVIEW] SK015598 支付体验设计
-- [REVIEW] SK015599 订单中台设计


COMMIT;

-- BATCH: 行业 BOSS-003 电子商务 × 职位 私域运营（职位码: JC-1IX0UPGSGY）| 2026-11-29 | 编码区间 MED015037~MED015606 | 来源清单 无（LLM_GEN 为主） | 覆盖: 新增 6/复用 14 | 缺口: 见 [REVIEW]

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED015601', '私域引流', '[]', 'METHOD', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015602', '企业微信运营', '[]', 'SKILL', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK015603', '朋友圈运营', '[]', 'SKILL', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('MED015604', '私域 SOP 设计', '[]', 'METHOD', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('MED015605', '社群激活', '[]', 'METHOD', NULL, '["JC-1IX0UPGSGY"]', 'LLM_GEN', NULL, 1, 2, NULL),


-- [REVIEW] MED015601 私域引流
-- [REVIEW] SK015602 企业微信运营

-- [REVIEW] SK015603 朋友圈运营

-- [REVIEW] MED015604 私域 SOP 设计

-- [REVIEW] MED015605 社群激活

-- [REVIEW] MED015606 私聊转化

COMMIT;



-- 来源登记: [998000003] BOSS直聘电子商务行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/

-- BATCH: 行业 BOSS-003 电子商务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210028~EXP210043 | 新增 16 条 | 来源清单 [998000003] | 覆盖: 16 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次

START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('EXP210029', '电商直播间中控执行经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商直播间中控执行核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-25QKF9XVKM"]', 'MINED', NULL, 1, 2, '[998000003]'),
  ('EXP210030', '电商供应链协同管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商供应链协同管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-2BOQM5J5FN"]', 'MINED', NULL, 1, 2, '[998000003]'),


  ('EXP210032', '电商选品与采买议价经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商选品与采买议价核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["51-MVL2YLX8Z"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210033', '电商平台售后客服处理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商平台售后客服处理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["58-21V5D46338"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210034', '电商货品选品与上新测款经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商货品选品与上新测款核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["CZ-FFBZME26G"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210035', '电商物流履约时效管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商物流履约时效管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["FJ-F3KTJ455J"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210036', '电商视觉设计与详情页优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商视觉设计与详情页优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["GJ-2LNMQS8MCC"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210037', '电商会员体系运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商会员体系运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12QDWYRN7D"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210038', '电商业务数据分析与诊断经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商业务数据分析与诊断核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1BQHP78RXI"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210039', '电商私域流量运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商私域流量运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1IX0UPGSGY"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210040', '电商商品运营与动销管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商商品运营与动销管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1P0BZ7H5MO"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210041', '电商平台售前客服咨询转化经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商平台售前客服咨询转化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-UKQAET0M4"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210042', '电商采购与供应商管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商采购与供应商管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-1KZ40Z7FQC"]', 'MINED', NULL, 1, 2, '[998000003]'),

  ('EXP210043', '电商产品需求与功能迭代经验', '[]', 'EXPERIENCE', '{"scope":"任职于电子商务行业相关职位","evidence_criteria":["简历任职记录覆盖电商产品需求与功能迭代核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["LI-2FOGIP6IQQ"]', 'MINED', NULL, 1, 2, '[998000003]');
COMMIT;


-- [REVIEW] EXP210029 电商直播间中控执行经验 待人工复核
-- [REVIEW] EXP210030 电商供应链协同管理经验 待人工复核


-- [REVIEW] EXP210032 电商选品与采买议价经验 待人工复核

-- [REVIEW] EXP210033 电商平台售后客服处理经验 待人工复核

-- [REVIEW] EXP210034 电商货品选品与上新测款经验 待人工复核

-- [REVIEW] EXP210035 电商物流履约时效管理经验 待人工复核

-- [REVIEW] EXP210036 电商视觉设计与详情页优化经验 待人工复核

-- [REVIEW] EXP210037 电商会员体系运营经验 待人工复核

-- [REVIEW] EXP210038 电商业务数据分析与诊断经验 待人工复核

-- [REVIEW] EXP210039 电商私域流量运营经验 待人工复核

-- [REVIEW] EXP210040 电商商品运营与动销管理经验 待人工复核

-- [REVIEW] EXP210041 电商平台售前客服咨询转化经验 待人工复核

-- [REVIEW] EXP210042 电商采购与供应商管理经验 待人工复核
-- [REVIEW] EXP210043 电商产品需求与功能迭代经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP015506', '一年直播带货经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["JM-9QZOEAR8T"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('EXP015518', '一年直播运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false}', '["51-T4A4OTK4U"]', 'LLM_GEN', NULL, 1, 2, NULL);
-- [改名修正] 2026-11-30 修复波：本树 3 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
