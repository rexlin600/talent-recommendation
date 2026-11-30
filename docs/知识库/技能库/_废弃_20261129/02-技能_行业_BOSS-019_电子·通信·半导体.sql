-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-019 电子/通信/半导体 行业技能树 | 2026-11-29 | Agent G4
-- 行业码: BOSS-019/BOSS-020/BOSS-021/BOSS-022/BOSS-023/BOSS-024/BOSS-025/GB-39/GB-65
-- 职能格: 芯片设计与验证、晶圆制造工艺补强、先进封装与测试、PCB与电子制造、通信设备与系统、射频与微波、光模块与光电子、电子硬件与嵌入式、消费电子与智能硬件、电信运营与网络服务、计算机硬件与服务器
-- 来源:
-- [950000003] IPC-2221C 印制板设计通用标准 | IPC国际电子工业联接协会 | https://www.ipc.org/
-- [950000004] IPC-A-610H 电子组装件验收标准 | IPC国际电子工业联接协会 | https://www.ipc.org/
-- [950000005] 3GPP TS 38系列 5G NR无线接入规范 | 3GPP | https://www.3gpp.org/
-- [950000006] IEEE 802.3 以太网标准 | IEEE | https://standards.ieee.org/
-- [950000007] IEEE 802.11 无线局域网标准 | IEEE | https://standards.ieee.org/
-- [950000008] SEMI 国际半导体设备与材料标准 | SEMI | https://www.semi.org/
-- [950000009] JEDEC JESD22 固态器件可靠性试验标准 | JEDEC | https://www.jedec.org/
-- [950000010] GB/T 17626 电磁兼容 试验和测量技术系列 | 国家标准全文公开系统 | https://openstd.samr.gov.cn/
-- [950000011] YD/T 通信行业标准 | 工业和信息化部 | https://www.miit.gov.cn/
-- [950000012] 电子/通信/半导体行业公开招聘岗位JD抽样(2025-2026) | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 88 条新概念 | 与主索引自然收敛复用约 40 个既有码(模拟电路设计/光刻工艺/引线键合/锡膏印刷等) | 缺口: 半导体零部件国产化、卫星通信、汽车电子测试细节留待后续
-- ============================================================
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 芯片设计与验证 | 2026-11-29 | 行业码: BOSS-019/BOSS-020/GB-39/GB-65 | 编码区间 SK804634-SK804653 | 来源: [950000012] | 覆盖: 20 条 | 缺口: 模拟混合信号细分留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804634', '芯片研发设计流程', '["芯片设计与验证"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804635', '数字芯片前端设计', '["数字前端"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804634', 2, 2, '[950000012]'),
  ('SK804636', 'RTL设计与编码规范', '["RTL编码"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804635', 3, 2, '[950000012]'),
  ('SK804637', '时序约束与SDC编写', '["时序约束"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804635', 3, 2, '[950000012]'),
  ('SK804638', '低功耗设计技术', '["UPF低功耗"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804635', 3, 2, '[950000012]'),
  ('SK804639', 'DFT可测性设计', '["扫描链插入","BIST内建自测试"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804635', 3, 2, '[950000012]'),
  ('SK804640', '数字功能验证', '["芯片验证"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804634', 2, 2, '[950000012]'),
  ('SK804641', 'UVM验证方法学', '["UVM"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804640', 3, 2, '[950000012]'),
  ('SK804642', '覆盖率收敛分析', '["代码覆盖率","功能覆盖率"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK804640', 3, 2, '[950000012]'),
  ('SK804643', 'FPGA原型验证', '["原型验证平台"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804640', 3, 2, '[950000012]'),
  ('SK804644', '模拟与混合信号设计', '["模拟设计"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804634', 2, 2, '[950000012]'),
  ('SK804645', '锁相环与时钟电路设计', '["PLL设计"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804644', 3, 2, '[950000012]'),
  ('SK804646', '芯片物理设计实现', '["数字后端"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804634', 2, 2, '[950000012]'),
  ('SK804647', '时序签核分析', '["STA签核"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK804646', 3, 2, '[950000012]'),
  ('SK804648', '物理验证签核', '["DRC与LVS签核"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK804646', 3, 2, '[950000012]'),
  ('SK804649', 'EDA与芯片IP', '["芯片IP"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804634', 2, 2, '[950000012]'),
  ('SK804650', 'EDA工具应用与开发', '["EDA软件开发"]', 'SKILL', NULL, '["研发/技术","数据/算法"]', 'MINED', 'SK804649', 3, 2, '[950000012]'),
  ('SK804651', 'AMBA总线协议', '["AXI协议","APB总线"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK804649', 3, 2, '[950000012]'),
  ('SK804652', 'IP集成与复用', '["IP集成"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK804649', 3, 2, '[950000012]'),
  ('SK804653', '多轮SoC流片交付经验', '["流片交付经验"]', 'EXPERIENCE', '{"auto_apply": false, "scope": "参与至少一轮完整流片并支撑量产交付", "match": "流片|tapeout|量产交付"}', '["研发/技术"]', 'MINED', 'SK804634', 2, 2, '[950000012]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804634 需人工复核层级归属
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 晶圆制造工艺补强 | 2026-11-29 | 行业码: BOSS-019/BOSS-020/GB-39 | 编码区间 SK804654-SK804657 | 来源: [950000008] [950000012] | 覆盖: 4 条 | 缺口: 12吋先进制程专有细节留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804654', '先进光刻技术', '["EUV光刻","浸没式光刻"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'STANDARD', NULL, 1, 2, '[950000008]'),
  ('SK804655', '原子层沉积ALD', '["ALD沉积"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'STANDARD', 'SK804654', 2, 2, '[950000008]'),
  ('SK804656', 'SPC过程控制应用', '["统计过程控制","控制图"]', 'METHOD', NULL, '["质量/工艺","生产/制造"]', 'STANDARD', NULL, 1, 2, '[950000012]'),
  ('SK804657', '半导体设备管理', '["晶圆厂设备管理"]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'MINED', NULL, 1, 2, '[950000012]');

COMMIT;
-- [REVIEW] 无 LLM_GEN 词条
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 先进封装与测试 | 2026-11-29 | 行业码: BOSS-019/BOSS-020/GB-39 | 编码区间 SK804658-SK804664 | 来源: [950000009] [950000012] | 覆盖: 7 条 | 缺口: 芯片级散热封装留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804658', '芯片封装与集成', '["先进封装技术"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804659', '倒装芯片封装', '["FlipChip封装"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK804658', 2, 2, '[950000009]'),
  ('SK804660', '晶圆级封装WLP', '["扇出封装","Fanout封装"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK804658', 2, 2, '[950000009]'),
  ('SK804661', '系统级封装SiP', '["SiP封装"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK804658', 2, 2, '[950000009]'),
  ('SK804662', '2.5D与3D集成封装', '["堆叠封装"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK804658', 2, 2, '[950000009]'),
  ('SK804663', 'ATE测试程序开发', '["测试程序开发"]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'MINED', 'SK804658', 2, 2, '[950000012]'),
  ('SK804664', '芯片可靠性认证', '["JEDEC认证","可靠性认证"]', 'METHOD', NULL, '["质量/工艺"]', 'STANDARD', 'SK804658', 2, 2, '[950000009]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804658 需人工复核层级归属
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 PCB与电子制造 | 2026-11-29 | 行业码: BOSS-019/BOSS-021/GB-39 | 编码区间 SK804665-SK804670 | 来源: [950000003] [950000012] | 覆盖: 6 条 | 缺口: 软板FPC细节留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804665', 'PCB与电子制造工程', '["电子制造工程"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804666', '高速PCB设计', '["高速板设计"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK804665', 2, 2, '[950000003]'),
  ('SK804667', '高多层板与HDI设计', '["HDI板","高多层板"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK804665', 2, 2, '[950000003]'),
  ('SK804668', 'PCB可制造性设计DFM', '["DFM分析"]', 'METHOD', NULL, '["研发/技术","质量/工艺"]', 'STANDARD', 'SK804665', 2, 2, '[950000003]'),
  ('SK804669', '信号完整性分析', '["SI仿真","串扰控制"]', 'METHOD', NULL, '["研发/技术"]', 'STANDARD', 'SK804665', 2, 2, '[950000003]'),
  ('SK804670', '新品试产导入管理', '["试产管理"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK804665', 2, 2, '[950000012]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804665 需人工复核层级归属
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 通信设备与系统 | 2026-11-29 | 行业码: BOSS-019/BOSS-022/GB-39/GB-65 | 编码区间 SK804671-SK804679 | 来源: [950000005] [950000006] [950000011] [950000012] | 覆盖: 9 条 | 缺口: 核心网与传输网细节留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804671', '通信设备与系统', '["通信系统"]', 'SKILL', NULL, '["研发/技术","客户成功/售后"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804672', '5G NR无线协议', '["5G协议","NR空口"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK804671', 2, 2, '[950000005]'),
  ('SK804673', '基站系统与开通调测', '["基站调测","基站开通"]', 'SKILL', NULL, '["研发/技术","客户成功/售后"]', 'MINED', 'SK804671', 2, 2, '[950000012]'),
  ('SK804674', '室分与小基站部署', '["室内分布系统"]', 'SKILL', NULL, '["研发/技术","客户成功/售后"]', 'MINED', 'SK804671', 2, 2, '[950000012]'),
  ('SK804675', '波束赋形与MassiveMIMO', '["大规模天线"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK804671', 2, 2, '[950000005]'),
  ('SK804676', '数据通信与交换路由', '["交换路由技术"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK804671', 2, 2, '[950000006]'),
  ('SK804677', '数据中心网络架构', '["数据中心网络"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK804671', 2, 2, '[950000006]'),
  ('SK804678', '网络规划与优化', '["网优","无线网络优化"]', 'METHOD', NULL, '["研发/技术","运营"]', 'MINED', 'SK804671', 2, 2, '[950000012]'),
  ('SK804679', '通信工程割接与运维', '["网络割接"]', 'METHOD', NULL, '["运营","客户成功/售后"]', 'MINED', 'SK804671', 2, 2, '[950000012]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804671 需人工复核层级归属
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 射频与微波 | 2026-11-29 | 行业码: BOSS-019/BOSS-021/BOSS-022/GB-39 | 编码区间 SK804680-SK804686 | 来源: [950000010] [950000012] | 覆盖: 7 条 | 缺口: 卫星与导航射频留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804680', '射频与微波工程', '["微波工程"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804681', '射频收发机设计', '["收发机架构"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804680', 2, 2, '[950000012]'),
  ('SK804682', '微波毫米波电路设计', '["毫米波电路"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804680', 2, 2, '[950000012]'),
  ('SK804683', '天线阵列与毫米波天线', '["毫米波天线","天线阵列"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804680', 2, 2, '[950000012]'),
  ('SK804684', 'OTA无线测试', '["OTA测试"]', 'METHOD', NULL, '["研发/技术","质量/工艺"]', 'STANDARD', 'SK804680', 2, 2, '[950000012]'),
  ('SK804685', '射频测试与仪表', '["矢量网络分析","频谱分析仪使用"]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'MINED', 'SK804680', 2, 2, '[950000012]'),
  ('SK804686', 'EMC整改与对策', '["电磁兼容整改"]', 'METHOD', NULL, '["研发/技术","质量/工艺"]', 'STANDARD', 'SK804680', 2, 2, '[950000010]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804680 需人工复核层级归属
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 光模块与光电子 | 2026-11-29 | 行业码: BOSS-019/BOSS-021/BOSS-022/GB-39 | 编码区间 SK804687-SK804693 | 来源: [950000012] | 覆盖: 7 条 | 缺口: 激光雷达光电细节留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804687', '光模块与光电子', '["光电子工程"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804688', '光收发模块设计', '["光模块设计","TOSA与ROSA"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804687', 2, 2, '[950000012]'),
  ('SK804689', '硅光子技术', '["硅光"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804687', 2, 2, '[950000012]'),
  ('SK804690', '光器件封装与耦合', '["光学耦合"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK804687', 2, 2, '[950000012]'),
  ('SK804691', 'DWDM与OTN传输网', '["波分网络"]', 'SKILL', NULL, '["研发/技术","运营"]', 'STANDARD', 'SK804687', 2, 2, '[950000011]'),
  ('SK804692', 'PON接入网络', '["无源光网络"]', 'SKILL', NULL, '["研发/技术","运营"]', 'STANDARD', 'SK804687', 2, 2, '[950000011]'),
  ('SK804693', '光电测试与误码率分析', '["光功率测试","眼图测试"]', 'METHOD', NULL, '["研发/技术","质量/工艺"]', 'MINED', 'SK804687', 2, 2, '[950000012]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804687 需人工复核层级归属
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 电子硬件与嵌入式 | 2026-11-29 | 行业码: BOSS-019/BOSS-021/GB-39/GB-65 | 编码区间 SK804694-SK804700 | 来源: [950000006] [950000012] | 覆盖: 7 条 | 缺口: FPGA逻辑开发细节留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804694', '电子硬件与嵌入式系统', '["硬件嵌入式"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804695', '原理图设计', '["电路原理图"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804694', 2, 2, '[950000012]'),
  ('SK804696', '高速接口电路设计', '["DDR设计","PCIe接口设计"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK804694', 2, 2, '[950000006]'),
  ('SK804697', '电源完整性分析', '["PI仿真"]', 'METHOD', NULL, '["研发/技术"]', 'STANDARD', 'SK804694', 2, 2, '[950000003]'),
  ('SK804698', 'MCU固件与RTOS开发', '["固件开发","RTOS开发"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804694', 2, 2, '[950000012]'),
  ('SK804699', 'Linux设备驱动开发', '["Linux驱动"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804694', 2, 2, '[950000012]'),
  ('SK804700', '测试仪器与信号测量', '["示波器使用","逻辑分析仪使用"]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'MINED', 'SK804694', 2, 2, '[950000012]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804694 需人工复核层级归属
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 消费电子与智能硬件 | 2026-11-29 | 行业码: BOSS-019/BOSS-023/GB-39 | 编码区间 SK804701-SK804707 | 来源: [950000012] | 覆盖: 7 条 | 缺口: 音频与显示调校细节留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804701', '消费电子与智能硬件', '["智能硬件工程"]', 'SKILL', NULL, '["研发/技术","设计"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804702', '整机结构设计', '["塑胶结构件设计"]', 'SKILL', NULL, '["研发/技术","设计"]', 'MINED', 'SK804701', 2, 2, '[950000012]'),
  ('SK804703', '金属与CNC结构件工艺', '["CNC结构件"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK804701', 2, 2, '[950000012]'),
  ('SK804704', '防水防尘与密封设计', '["IP等级防护"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK804701', 2, 2, '[950000012]'),
  ('SK804705', '整机散热设计', '["整机热设计"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804701', 2, 2, '[950000012]'),
  ('SK804706', '整机测试与可靠性验证', '["整机验证"]', 'METHOD', NULL, '["研发/技术","质量/工艺"]', 'MINED', 'SK804701', 2, 2, '[950000012]'),
  ('SK804707', '产品认证与合规', '["3C认证","CE认证"]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'STANDARD', 'SK804701', 2, 2, '[950000012]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804701 需人工复核层级归属
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 电信运营与网络服务 | 2026-11-29 | 行业码: BOSS-019/BOSS-024/GB-65 | 编码区间 SK804708-SK804712 | 来源: [950000012] | 覆盖: 5 条 | 缺口: 计费与CRM系统细分留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804708', '电信运营与网络服务', '["电信运营服务"]', 'SKILL', NULL, '["运营","客户成功/售后"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804709', 'BSS与OSS支撑系统', '["电信计费系统","营账系统"]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK804708', 2, 2, '[950000012]'),
  ('SK804710', '网络监控与告警管理', '["网管监控"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK804708', 2, 2, '[950000012]'),
  ('SK804711', '网络割接变更管理', '["变更管理"]', 'METHOD', NULL, '["运营","项目管理"]', 'MINED', 'SK804708', 2, 2, '[950000012]'),
  ('SK804712', '政企专线与ICT交付', '["政企网络交付"]', 'SKILL', NULL, '["运营","项目管理"]', 'MINED', 'SK804708', 2, 2, '[950000012]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804708 需人工复核层级归属
-- BATCH: 行业 BOSS-019 电子/通信/半导体 × 职能 计算机硬件与服务器 | 2026-11-29 | 行业码: BOSS-019/BOSS-025/GB-39 | 编码区间 SK804713-SK804721 | 来源: [950000012] | 覆盖: 9 条 | 缺口: 服务器整机柜与机柜级细节留待补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK804713', '计算机硬件与服务器', '["服务器硬件"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK804714', 'AI服务器硬件架构', '["GPU服务器"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804713', 2, 2, '[950000012]'),
  ('SK804715', 'BMC与带外管理', '["带外管理"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804713', 2, 2, '[950000012]'),
  ('SK804716', '服务器散热与液冷技术', '["服务器散热设计"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK804713', 2, 2, '[950000012]'),
  ('SK804717', 'SSD与存储硬件', '["固态硬盘技术"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK804713', 2, 2, '[950000012]'),
  ('SK804718', '板卡与整机测试', '["服务器测试"]', 'METHOD', NULL, '["研发/技术","质量/工艺"]', 'MINED', 'SK804713', 2, 2, '[950000012]'),
  ('SK804719', '大模型集群交付经验', '["算力集群交付"]', 'EXPERIENCE', '{"auto_apply": false, "scope": "交付或运维过百卡级以上GPU训练集群", "match": "GPU集群|算力集群|千卡集群"}', '["研发/技术","客户成功/售后"]', 'MINED', 'SK804713', 2, 2, '[950000012]');

COMMIT;
-- [REVIEW] LLM_GEN 根节点 SK804713 需人工复核层级归属
