-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-107 汽车智能网联 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-107/GB-36/GB-6513 | 职能格: 智能驾驶感知、规划控制算法、智驾测试与数据闭环、智能座舱工程、车联网与OTA运营、汽车信息安全、域控硬件与电子架构、高精地图与定位
-- 来源:
-- [920000269] GB 44495-2024 汽车整车信息安全技术要求 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=2DB552CAA58F589705C3DC7AD47AC2AB
-- [920000270] GB 44496-2024 汽车软件升级通用技术要求 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=8BC0D8B44DD4E71F9557BADE5175565A
-- [920000271] GB/T 40429-2021 汽车驾驶自动化分级 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=4754CB1B7AD798F288C52D916BFECA34
-- [920000272] 智能网联汽车岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 77 条新概念 | 缺口: L3以上有条件自动驾驶工程化、舱驾一体细则留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-107 汽车智能网联 × 职能 智能驾驶感知 | 2026-11-29 | 行业码: BOSS-107/GB-36/GB-6513 | 编码区间 SK210084-SK210094 | 来源: 920000272 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210084', '智能驾驶感知', '[]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210085', '传感器与融合', '[]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210084', 2, 2, NULL),
  ('SK210086', '摄像头与图像采集链路', '[]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210085', 3, 2, NULL),
  ('SK210087', '毫米波雷达信号处理', '[]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210085', 3, 2, NULL),
  ('SK210088', '多传感器时空同步', '["时间同步"]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210085', 3, 2, NULL),
  ('SK210089', '目标跟踪与轨迹预测', '[]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210085', 3, 2, NULL),
  ('SK210090', '感知算法开发', '[]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'MINED', 'SK210084', 2, 2, '["920000272"]'),
  ('SK210091', '目标检测模型训练', '[]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'MINED', 'SK210090', 3, 2, '["920000272"]'),
  ('SK210092', 'BEV感知算法', '["占用网络"]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210090', 3, 2, NULL),
  ('SK210093', '车道线与可行驶区域识别', '[]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210090', 3, 2, NULL),
  ('SK210094', '感知误漏报分析', '[]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'MINED', 'SK210090', 3, 2, '["920000272"]');

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职能 规划控制算法 | 2026-11-29 | 行业码: BOSS-107/GB-36/GB-6513 | 编码区间 SK210095-SK210105 | 来源: 920000271,920000272 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210095', '规划控制算法', '[]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210096', '行为决策与规划', '[]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'MINED', 'SK210095', 2, 2, '["920000271"]'),
  ('SK210097', '驾驶自动化等级功能设计', '["L2功能定义"]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'MINED', 'SK210096', 3, 2, '["920000271"]'),
  ('SK210098', '换道与避障决策', '[]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210096', 3, 2, NULL),
  ('SK210099', '路径与轨迹规划', '[]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210096', 3, 2, NULL),
  ('SK210100', '最小风险策略MRC', '[]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210096', 3, 2, NULL),
  ('SK210101', '车辆控制', '[]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210095', 2, 2, NULL),
  ('SK210102', '横向控制与转向执行', '[]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210101', 3, 2, NULL),
  ('SK210103', '纵向控制与加减速执行', '[]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210101', 3, 2, NULL),
  ('SK210104', '线控底盘信号交互', '[]', 'SKILL', NULL, '["数据/算法","研发/技术"]', 'LLM_GEN', 'SK210101', 3, 2, NULL),
  ('SK210105', '控制平滑性调校', '[]', 'METHOD', NULL, '["数据/算法","研发/技术"]', 'MINED', 'SK210101', 3, 2, '["920000272"]');

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职能 智驾测试与数据闭环 | 2026-11-29 | 行业码: BOSS-107/GB-36/GB-6513 | 编码区间 SK210106-SK210116 | 来源: 920000271,920000272 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210106', '智驾测试与数据闭环', '[]', 'SKILL', NULL, '["质量/工艺","数据/算法"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210107', '智驾测试验证', '[]', 'METHOD', NULL, '["质量/工艺","数据/算法"]', 'MINED', 'SK210106', 2, 2, '["920000271"]'),
  ('SK210108', '实车场地测试', '["封闭场地测试"]', 'METHOD', NULL, '["质量/工艺","数据/算法"]', 'MINED', 'SK210107', 3, 2, '["920000272"]'),
  ('SK210109', '公开道路测试管理', '["道路测试牌照"]', 'METHOD', NULL, '["质量/工艺","数据/算法"]', 'MINED', 'SK210107', 3, 2, '["920000272"]'),
  ('SK210110', '影子模式数据分析', '[]', 'METHOD', NULL, '["质量/工艺","数据/算法"]', 'LLM_GEN', 'SK210107', 3, 2, NULL),
  ('SK210111', '感知标定作业', '["相机雷达标定"]', 'METHOD', NULL, '["质量/工艺","数据/算法"]', 'MINED', 'SK210107', 3, 2, '["920000272"]'),
  ('SK210112', '场景库建设与回放', '[]', 'METHOD', NULL, '["质量/工艺","数据/算法"]', 'LLM_GEN', 'SK210107', 3, 2, NULL),
  ('SK210113', '数据闭环工程', '[]', 'METHOD', NULL, '["质量/工艺","数据/算法"]', 'MINED', 'SK210106', 2, 2, '["920000272"]'),
  ('SK210114', '采集车队与数据回传', '[]', 'METHOD', NULL, '["质量/工艺","数据/算法"]', 'MINED', 'SK210113', 3, 2, '["920000272"]'),
  ('SK210115', '模型迭代与版本管理', '[]', 'METHOD', NULL, '["质量/工艺","数据/算法"]', 'MINED', 'SK210113', 3, 2, '["920000272"]'),
  ('SK210116', '自动驾驶数据记录合规', '["EDR数据"]', 'METHOD', NULL, '["质量/工艺","数据/算法"]', 'LLM_GEN', 'SK210113', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职能 智能座舱工程 | 2026-11-29 | 行业码: BOSS-107/GB-36/GB-6513 | 编码区间 SK210117-SK210126 | 来源: 920000272 | 覆盖: 10 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210117', '智能座舱工程', '[]', 'SKILL', NULL, '["研发/技术","设计"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210118', '座舱系统集成', '[]', 'SKILL', NULL, '["研发/技术","设计"]', 'MINED', 'SK210117', 2, 2, '["920000272"]'),
  ('SK210119', '仪表与HUD显示开发', '[]', 'SKILL', NULL, '["研发/技术","设计"]', 'MINED', 'SK210118', 3, 2, '["920000272"]'),
  ('SK210120', '多屏联动与显示管理', '[]', 'SKILL', NULL, '["研发/技术","设计"]', 'LLM_GEN', 'SK210118', 3, 2, NULL),
  ('SK210121', '座舱域控集成验证', '[]', 'METHOD', NULL, '["研发/技术","设计"]', 'MINED', 'SK210118', 3, 2, '["920000272"]'),
  ('SK210122', 'DMS驾驶员监测集成', '[]', 'SKILL', NULL, '["研发/技术","设计"]', 'LLM_GEN', 'SK210118', 3, 2, NULL),
  ('SK210123', '语音与交互', '[]', 'METHOD', NULL, '["研发/技术","设计"]', 'MINED', 'SK210117', 2, 2, '["920000272"]'),
  ('SK210124', '车载语音交互设计', '["语音助手"]', 'METHOD', NULL, '["研发/技术","设计"]', 'MINED', 'SK210123', 3, 2, '["920000272"]'),
  ('SK210125', '多音区与声源定位', '[]', 'METHOD', NULL, '["研发/技术","设计"]', 'LLM_GEN', 'SK210123', 3, 2, NULL),
  ('SK210126', 'HMI交互规范管理', '[]', 'METHOD', NULL, '["研发/技术","设计"]', 'MINED', 'SK210123', 3, 2, '["920000272"]');

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职能 车联网与OTA运营 | 2026-11-29 | 行业码: BOSS-107/GB-36/GB-6513 | 编码区间 SK210127-SK210136 | 来源: 920000270,920000272 | 覆盖: 10 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210127', '车联网与OTA运营', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210128', '车联网平台', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK210127', 2, 2, NULL),
  ('SK210129', 'TSP平台建设', '["车联云平台"]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK210128', 3, 2, NULL),
  ('SK210130', '车云通信协议对接', '["MQTT车端"]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK210128', 3, 2, NULL),
  ('SK210131', 'V2X车路协同接入', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK210128', 3, 2, NULL),
  ('SK210132', 'OTA升级管理', '[]', 'METHOD', NULL, '["研发/技术","运营"]', 'MINED', 'SK210127', 2, 2, '["920000270"]'),
  ('SK210133', '整车OTA流程管理', '["软件升级管理体系"]', 'METHOD', NULL, '["研发/技术","运营"]', 'MINED', 'SK210132', 3, 2, '["920000270"]'),
  ('SK210134', '升级安全与回滚保障', '[]', 'METHOD', NULL, '["研发/技术","运营"]', 'MINED', 'SK210132', 3, 2, '["920000270"]'),
  ('SK210135', '升级影响评估与备案', '["OTA备案"]', 'METHOD', NULL, '["研发/技术","运营"]', 'MINED', 'SK210132', 3, 2, '["920000270"]'),
  ('SK210136', '灰度发布与用户通告', '[]', 'METHOD', NULL, '["研发/技术","运营"]', 'MINED', 'SK210132', 3, 2, '["920000272"]');

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职能 汽车信息安全 | 2026-11-29 | 行业码: BOSS-107/GB-36/GB-6513 | 编码区间 SK210137-SK210144 | 来源: 920000269,920000272 | 覆盖: 8 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210137', '汽车信息安全', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210138', '整车信息安全工程', '[]', 'METHOD', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK210137', 2, 2, '["920000269"]'),
  ('SK210139', '信息安全风险识别评估', '["TARA分析"]', 'METHOD', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK210138', 3, 2, '["920000269"]'),
  ('SK210140', '车端入侵检测防护', '["IDPS"]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK210138', 3, 2, NULL),
  ('SK210141', '安全启动与密钥管理', '["HSM应用"]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'LLM_GEN', 'SK210138', 3, 2, NULL),
  ('SK210142', '通信安全与证书体系', '[]', 'SKILL', NULL, '["研发/技术","法务/合规"]', 'STANDARD', 'SK210138', 3, 2, '["920000269"]'),
  ('SK210143', '渗透测试与漏洞管理', '[]', 'METHOD', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK210138', 3, 2, '["920000272"]'),
  ('SK210144', '信息安全事件响应', '[]', 'METHOD', NULL, '["研发/技术","法务/合规"]', 'MINED', 'SK210138', 3, 2, '["920000269"]');

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职能 域控硬件与电子架构 | 2026-11-29 | 行业码: BOSS-107/GB-36/GB-6513 | 编码区间 SK210145-SK210153 | 来源: 920000272 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210145', '域控硬件与电子架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210146', '域控硬件开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210145', 2, 2, '["920000272"]'),
  ('SK210147', '智驾域控硬件设计', '["Orin平台适配"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210146', 3, 2, '["920000272"]'),
  ('SK210148', '电源与散热设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210146', 3, 2, NULL),
  ('SK210149', '板级调试与信号完整性', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210146', 3, 2, '["920000272"]'),
  ('SK210150', '电子架构与总线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210145', 2, 2, NULL),
  ('SK210151', '整车电子架构设计', '["SOA架构"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210150', 3, 2, NULL),
  ('SK210152', 'CAN与CANFD通信设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210150', 3, 2, NULL),
  ('SK210153', '诊断协议与UDS实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210150', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-107 汽车智能网联 × 职能 高精地图与定位 | 2026-11-29 | 行业码: BOSS-107/GB-36/GB-6513 | 编码区间 SK210154-SK210160 | 来源: 920000272 | 覆盖: 7 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210154', '高精地图与定位', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210155', '智能网联定位与建图', '[]', 'METHOD', NULL, '["数据/算法"]', 'LLM_GEN', 'SK210154', 2, 2, NULL),
  ('SK210156', '组合定位算法', '["GNSS IMU融合"]', 'METHOD', NULL, '["数据/算法"]', 'LLM_GEN', 'SK210155', 3, 2, NULL),
  ('SK210157', 'SLAM建图作业', '[]', 'METHOD', NULL, '["数据/算法"]', 'LLM_GEN', 'SK210155', 3, 2, NULL),
  ('SK210158', '高精地图制作与更新', '[]', 'METHOD', NULL, '["数据/算法"]', 'LLM_GEN', 'SK210155', 3, 2, NULL),
  ('SK210159', '地图要素质检', '[]', 'METHOD', NULL, '["数据/算法"]', 'MINED', 'SK210155', 3, 2, '["920000272"]'),
  ('SK210160', '无图化方案适配', '[]', 'METHOD', NULL, '["数据/算法"]', 'LLM_GEN', 'SK210155', 3, 2, NULL);

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK210084 智能驾驶感知
-- [REVIEW] SK210085 传感器与融合
-- [REVIEW] SK210086 摄像头与图像采集链路
-- [REVIEW] SK210087 毫米波雷达信号处理
-- [REVIEW] SK210088 多传感器时空同步
-- [REVIEW] SK210089 目标跟踪与轨迹预测
-- [REVIEW] SK210092 BEV感知算法
-- [REVIEW] SK210093 车道线与可行驶区域识别
-- [REVIEW] SK210095 规划控制算法
-- [REVIEW] SK210098 换道与避障决策
-- [REVIEW] SK210099 路径与轨迹规划
-- [REVIEW] SK210100 最小风险策略MRC
-- [REVIEW] SK210101 车辆控制
-- [REVIEW] SK210102 横向控制与转向执行
-- [REVIEW] SK210103 纵向控制与加减速执行
-- [REVIEW] SK210104 线控底盘信号交互
-- [REVIEW] SK210106 智驾测试与数据闭环
-- [REVIEW] SK210110 影子模式数据分析
-- [REVIEW] SK210112 场景库建设与回放
-- [REVIEW] SK210116 自动驾驶数据记录合规
-- [REVIEW] SK210117 智能座舱工程
-- [REVIEW] SK210120 多屏联动与显示管理
-- [REVIEW] SK210122 DMS驾驶员监测集成
-- [REVIEW] SK210125 多音区与声源定位
-- [REVIEW] SK210127 车联网与OTA运营
-- [REVIEW] SK210128 车联网平台
-- [REVIEW] SK210129 TSP平台建设
-- [REVIEW] SK210130 车云通信协议对接
-- [REVIEW] SK210131 V2X车路协同接入
-- [REVIEW] SK210137 汽车信息安全
-- [REVIEW] SK210140 车端入侵检测防护
-- [REVIEW] SK210141 安全启动与密钥管理
-- [REVIEW] SK210145 域控硬件与电子架构
-- [REVIEW] SK210148 电源与散热设计
-- [REVIEW] SK210150 电子架构与总线
-- [REVIEW] SK210151 整车电子架构设计
-- [REVIEW] SK210152 CAN与CANFD通信设计
-- [REVIEW] SK210153 诊断协议与UDS实现
-- [REVIEW] SK210154 高精地图与定位
-- [REVIEW] SK210155 智能网联定位与建图
-- [REVIEW] SK210156 组合定位算法
-- [REVIEW] SK210157 SLAM建图作业
-- [REVIEW] SK210158 高精地图制作与更新
-- [REVIEW] SK210160 无图化方案适配
