-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-022 通信·网络设备 技能树 | 2026-11-29 | N5 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+
-- =============================================================
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK090847~SK090851 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090847', '通信·网络设备行业技能域', '["通信设备行业","网络设备行业"]', 'SKILL', NULL, '["JC-1C1TAG9K60","JC-1UXZIBNZY1","JC-1Y6LJ5CEK"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK090848', '无线通信技术技能域', '[]', 'SKILL', NULL, '["JC-1C1TAG9K60","JC-1UXZIBNZY1","JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090847', 2, 2, NULL),
  ('SK090849', '网络设备与网络技术技能域', '[]', 'SKILL', NULL, '["JC-1QGSYHBFO","JC-22T6GUXNTB","JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090847', 2, 2, NULL),
  ('SK090850', '光传输技能域', '[]', 'SKILL', NULL, '["JC-1VX3PKNMYH","JC-FMPVEC33K","JC-26B7059OS9"]', 'LLM_GEN', 'SK090847', 2, 2, NULL),
  ('SK090851', '通信工程与运维技能域', '[]', 'SKILL', NULL, '["JC-1Z6X3BZQ9M","JC-1M5ZFPQ732","JC-28JL81VS27"]', 'LLM_GEN', 'SK090847', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK090847 通信·网络设备行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090848 无线通信技术技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090849 网络设备与网络技术技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090850 光传输技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090851 通信工程与运维技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 无线通信科研工程师（职位码: JC-1C1TAG9K60）| 2026-11-29 | 编码区间 SK090852~EXP090865 | 来源清单 [991000036] 3GPP 规范 | 3GPP | https://www.3gpp.org/specifications | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090852', '无线通信系统研究', '["无线通信研究"]', 'SKILL', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('SK090853', '调制解调技术', '[]', 'SKILL', NULL, '["JC-1C1TAG9K60","JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('SK090854', 'MIMO 技术研究', '[]', 'SKILL', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('SK090855', 'OFDM 与多载波', '[]', 'SKILL', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('MED090856', '5G NR 标准跟踪', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'MINED', 'SK090852', 4, 2, '[991000036]'),
  ('MED090857', '频谱规划与共享', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('MED090858', '无线系统级仿真', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('MED090859', '链路级仿真', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('MED090860', '无线原型验证', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('MED090861', '外场路测', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60","JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('MED090862', '标准提案输出', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('MED090863', '研究报告评审', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('SK090864', '载波聚合与双连接', '[]', 'SKILL', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('EXP090865', '无线技术研究经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 项以上无线通信预研课题"}', '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090848', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090852 无线通信系统研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090853 调制解调技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090854 MIMO 技术研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090855 OFDM 与多载波 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090857 频谱规划与共享 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090858 无线系统级仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090859 链路级仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090860 无线原型验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090861 外场路测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090862 标准提案输出 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090863 研究报告评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090864 载波聚合与双连接 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090865 无线技术研究经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 无线通信算法工程师（职位码: JC-1UXZIBNZY1）| 2026-11-29 | 编码区间 SK090866~EXP090883 | 来源清单 [991000036] 3GPP 规范 | 3GPP | https://www.3gpp.org/specifications | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090866', '无线通信算法', '["通信算法"]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('SK090867', '物理层算法设计', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('SK090868', '信道估计与均衡', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('SK090869', '编码与译码算法', '["LDPC/Turbo"]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('SK090870', '同步算法设计', '["时频同步"]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('SK090871', 'MIMO 检测算法', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('SK090872', '链路自适应算法', '["AMC自适应"]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('SK090873', '资源调度算法', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('SK090874', 'AI 通信算法', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('SK090875', '定位算法基础', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('MED090876', '浮点定点化', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('MED090877', 'DSP 平台移植', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('MED090878', '算法性能测试评估', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('MED090879', '3GPP 协议解读', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'MINED', 'SK090866', 4, 2, '[991000036]'),
  ('MED090880', '算法专利撰写', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('MED090881', '软硬件协同优化', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('MED090882', '信道编解码优化', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('EXP090883', '无线算法经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 个以上上机运行的物理层算法模块"}', '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090848', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090866 无线通信算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090867 物理层算法设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090868 信道估计与均衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090869 编码与译码算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090870 同步算法设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090871 MIMO 检测算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090872 链路自适应算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090873 资源调度算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090874 AI 通信算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090875 定位算法基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090876 浮点定点化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090877 DSP 平台移植 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090878 算法性能测试评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090880 算法专利撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090881 软硬件协同优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090882 信道编解码优化 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090883 无线算法经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 无线网络工程师（职位码: JC-1Y6LJ5CEK）| 2026-11-29 | 编码区间 SK090884~EXP090900 | 来源清单 | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090884', '无线网络规划与优化', '["网规网优"]', 'SKILL', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('MED090885', '网络规划仿真', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090886', '站址勘察', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090887', '覆盖与容量评估', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090888', '参数核查与优化', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090889', '路测数据分析', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090890', 'KPI 指标优化', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090891', '邻区与切换优化', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090892', '干扰排查', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090893', '网优报告', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090894', '业务测试', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090895', '基站告警处理', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090896', '网络性能监控', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090897', '用户投诉处理', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('MED090898', '弱覆盖专项治理', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),
  ('TOL090899', '网优工具应用', '[]', 'TOOL', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('EXP090900', '网优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责过一个以上区域的网络优化"}', '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090848', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090884 无线网络规划与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090885 网络规划仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090886 站址勘察 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090887 覆盖与容量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090888 参数核查与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090889 路测数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090890 KPI 指标优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090891 邻区与切换优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090892 干扰排查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090893 网优报告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090894 业务测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090895 基站告警处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090896 网络性能监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090897 用户投诉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090898 弱覆盖专项治理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL090899 网优工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090900 网优经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 FPGA软件设计师(通信领域)（职位码: JC-2EU0CJJICY）| 2026-11-29 | 编码区间 SK090901~EXP090913 | 来源清单 | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090901', '通信 FPGA 开发', '["通信逻辑设计"]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('SK090902', '基带数据处理', '[]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('SK090903', '数字预失真实现', '["DPD实现"]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('SK090904', '高速采样接口实现', '["JESD204接口"]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('SK090905', '成帧解帧处理', '[]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('SK090906', '前传协议实现', '["CPRI/eCPRI实现"]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('SK090907', '同步与定时处理', '[]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('SK090908', '滤波与多速率处理', '[]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('MED090909', '低功耗逻辑设计', '[]', 'METHOD', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('MED090910', '外场联调支持', '[]', 'METHOD', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('MED090911', '版本管理与回归', '[]', 'METHOD', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('MED090912', '逻辑综合与静态检查', '[]', 'METHOD', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('EXP090913', '通信 FPGA 经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 款以上通信设备的 FPGA 逻辑"}', '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090848', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090901 通信 FPGA 开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090902 基带数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090903 数字预失真实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090904 高速采样接口实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090905 成帧解帧处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090906 前传协议实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090907 同步与定时处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090908 滤波与多速率处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090909 低功耗逻辑设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090910 外场联调支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090911 版本管理与回归 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090912 逻辑综合与静态检查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090913 通信 FPGA 经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 蓝牙开发工程师（职位码: JC-1BDRWGB4S9）| 2026-11-29 | 编码区间 SK090914~EXP090929 | 来源清单 [991000047] 蓝牙核心规范 | 蓝牙技术联盟 | https://www.bluetooth.com/specifications/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090914', '蓝牙技术开发', '["蓝牙开发"]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('SK090915', '蓝牙协议栈架构', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'MINED', 'SK090914', 4, 2, '[991000047]'),
  ('SK090916', 'BLE 应用开发', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('SK090917', '蓝牙音频 profile', '["A2DP/HFP"]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('SK090918', '蓝牙配对与安全', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('SK090919', 'GATT 服务设计', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('SK090920', 'LE Audio 基础', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('SK090921', '2.4G 共存设计', '["WiFi/BT共存"]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('MED090922', '蓝牙 BQB 认证', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'MINED', 'SK090914', 4, 2, '[991000047]'),
  ('MED090923', '音频链路调试', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('MED090924', '连接稳定性调优', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('MED090925', '蓝牙功耗优化', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('MED090926', '蓝牙产测支持', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('SK090927', '蓝牙定位服务开发', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('SK090928', '音频编解码基础', '["LC3/SBC编解码"]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('EXP090929', '蓝牙开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上蓝牙产品量产固件"}', '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090848', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090914 蓝牙技术开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090916 BLE 应用开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090917 蓝牙音频 profile | LLM_GEN 待人工补充来源
-- [REVIEW] SK090918 蓝牙配对与安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090919 GATT 服务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090920 LE Audio 基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090921 2.4G 共存设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090923 音频链路调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090924 连接稳定性调优 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090925 蓝牙功耗优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090926 蓝牙产测支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090927 蓝牙定位服务开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090928 音频编解码基础 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090929 蓝牙开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 WiFi软件工程师(路由器芯片)（职位码: JC-1GJM6RARSE）| 2026-11-29 | 编码区间 SK090930~EXP090947 | 来源清单 [991000037] IEEE 标准库 | IEEE | https://standards.ieee.org/ [991000048] Wi-Fi Alliance 认证与测试 | Wi-Fi Alliance | https://www.wi-fi.org/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090930', 'WiFi 驱动开发', '["无线驱动开发"]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('SK090931', '802.11 协议栈', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'MINED', 'SK090930', 4, 2, '[991000037]'),
  ('SK090932', '无线驱动框架', '["mac80211框架"]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('SK090933', 'MAC 层机制', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090934', '漫游与快速切换', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('SK090935', 'WPA3 与加密', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('SK090936', 'WiFi Mesh 组网', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('SK090937', 'QoS 与调度', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090938', 'WiFi 射频校准', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090939', '吞吐量测试', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090940', '长稳测试', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090941', '互通性测试', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'MINED', 'SK090930', 4, 2, '[991000048]'),
  ('SK090942', 'Linux 网络内核', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090943', '多模式功能开发', '["热点与中继"]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090944', '芯片 bring-up 支持', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('SK090945', '驱动抽象层设计', '["HAL层"]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090946', '射频共存调试', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('EXP090947', 'WiFi 开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 款以上路由器或终端 WiFi 软件"}', '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090848', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090930 WiFi 驱动开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090932 无线驱动框架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090933 MAC 层机制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090934 漫游与快速切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090935 WPA3 与加密 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090936 WiFi Mesh 组网 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090937 QoS 与调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090938 WiFi 射频校准 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090939 吞吐量测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090940 长稳测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090942 Linux 网络内核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090943 多模式功能开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090944 芯片 bring-up 支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090945 驱动抽象层设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090946 射频共存调试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090947 WiFi 开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 硬件工程师(EMC)（职位码: JC-1QGSYHBFO）| 2026-11-29 | 编码区间 SK090948~EXP090960 | 来源清单 | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090948', '网络设备硬件设计', '["网络硬件开发"]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090849', 3, 2, NULL),
  ('SK090949', '以太网接口电路', '["RJ45/光口电路"]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('SK090950', 'PHY/MAC 电路设计', '[]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('SK090951', 'POE 供电电路', '["变压器与POE"]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('SK090952', 'SFP 光口电路', '[]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('SK090953', '网络时钟电路', '["时钟与同步"]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('SK090954', '高速背板设计', '[]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('MED090955', '浪涌与防雷设计', '[]', 'METHOD', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('MED090956', '结构屏蔽协作', '[]', 'METHOD', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('MED090957', '网络设备认证支持', '[]', 'METHOD', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('MED090958', '时钟抖动与噪声抑制', '[]', 'METHOD', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('SK090959', '单板热插拔设计', '[]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('EXP090960', '网络硬件经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上网络设备单板硬件设计"}', '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090849', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090948 网络设备硬件设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090949 以太网接口电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090950 PHY/MAC 电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090951 POE 供电电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090952 SFP 光口电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090953 网络时钟电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090954 高速背板设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090955 浪涌与防雷设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090956 结构屏蔽协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090957 网络设备认证支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090958 时钟抖动与噪声抑制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090959 单板热插拔设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090960 网络硬件经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 传输工程师（职位码: JC-22T6GUXNTB）| 2026-11-29 | 编码区间 SK090961~EXP090979 | 来源清单 | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090961', '传输网络设计', '["传输网设计"]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090849', 3, 2, NULL),
  ('SK090962', 'SDH 与 OTN 原理', '[]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('SK090963', '波分 DWDM 技术', '[]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('SK090964', '分组传送网 PTN', '[]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('SK090965', '保护倒换机制', '[]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090966', '带宽与时隙规划', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090967', '传输网元配置', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090968', '光功率预算', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('SK090969', '同步与时钟分配', '[]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090970', '传输性能测试', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090971', '传输割接升级', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090972', '传输故障定位', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090973', '传输网管操作', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090974', '与客户方协调', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090975', '组网方案设计', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090976', '接入环规划', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090977', '中继段测试', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('MED090978', '传输规划仿真', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),
  ('EXP090979', '传输工程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上传输网工程项目"}', '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090849', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090961 传输网络设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090962 SDH 与 OTN 原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090963 波分 DWDM 技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090964 分组传送网 PTN | LLM_GEN 待人工补充来源
-- [REVIEW] SK090965 保护倒换机制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090966 带宽与时隙规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090967 传输网元配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090968 光功率预算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090969 同步与时钟分配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090970 传输性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090971 传输割接升级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090972 传输故障定位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090973 传输网管操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090974 与客户方协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090975 组网方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090976 接入环规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090977 中继段测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090978 传输规划仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090979 传输工程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 网络通讯工程师（职位码: JC-1U4TW2CQDZ）| 2026-11-29 | 编码区间 SK090980~EXP090998 | 来源清单 | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090980', '网络通讯集成', '["企业网络集成"]', 'SKILL', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090849', 3, 2, NULL),
  ('SK090981', 'TCP/IP 协议栈', '[]', 'SKILL', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('SK090982', '路由与交换配置', '[]', 'SKILL', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090983', 'VLAN 与子网规划', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('SK090984', '动态路由协议', '["OSPF/BGP"]', 'SKILL', NULL, '["JC-1U4TW2CQDZ","JC-FMPVEC33K"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('SK090985', 'VPN 与加密传输', '[]', 'SKILL', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090986', '无线 AP 部署', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090987', '网络监控配置', '["SNMP监控"]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090988', '抓包分析', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ","JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090989', '带宽与流量管理', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090990', '网络安全加固', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ","JC-FMPVEC33K"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090991', '统一通信支持', '["视频会议与语音"]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090992', '综合布线实施', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090993', '网络方案设计', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090994', 'IPv6 过渡部署', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090995', '多分支组网', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090996', '网络文档与拓扑图', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090997', '出口与边界设计', '["边界防火墙"]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('EXP090998', '网络通讯经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立交付过 5 个以上企业网络项目"}', '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090849', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090980 网络通讯集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090981 TCP/IP 协议栈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090982 路由与交换配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090983 VLAN 与子网规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090984 动态路由协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090985 VPN 与加密传输 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090986 无线 AP 部署 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090987 网络监控配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090988 抓包分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090989 带宽与流量管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090990 网络安全加固 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090991 统一通信支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090992 综合布线实施 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090993 网络方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090994 IPv6 过渡部署 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090995 多分支组网 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090996 网络文档与拓扑图 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090997 出口与边界设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090998 网络通讯经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 AI网络工程师（职位码: JC-1MDFOPZWSB）| 2026-11-29 | 编码区间 SK090999~EXP091018 | 来源清单 | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090999', 'AI 集群网络设计', '["智算网络"]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090849', 3, 2, NULL),
  ('SK091000', 'RDMA 与 RoCE', '[]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('SK091001', '无损网络技术', '[]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('SK091002', '高速链路聚合', '[]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091003', '存算网分离设计', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091004', '数据中心拥塞控制', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('SK091005', '胖树组网设计', '[]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('SK091006', '智能网卡与 DPU', '[]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091007', '集合通信网络调优', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091008', '集合通信库支持', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091009', '集群网络监控', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091010', '带外管理网络', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091011', '集群光互联', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091012', '大规模组网验证', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091013', 'GPU 集群布线规范', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091014', '集群网络仿真', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091015', '多租户网络隔离', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091016', 'GPU 直通与虚拟网络', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('MED091017', '拓扑发现与可视化', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),
  ('EXP091018', 'AI 网络经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与过千卡级以上智算集群网络建设"}', '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090849', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090999 AI 集群网络设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091000 RDMA 与 RoCE | LLM_GEN 待人工补充来源
-- [REVIEW] SK091001 无损网络技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091002 高速链路聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091003 存算网分离设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091004 数据中心拥塞控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091005 胖树组网设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091006 智能网卡与 DPU | LLM_GEN 待人工补充来源
-- [REVIEW] MED091007 集合通信网络调优 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091008 集合通信库支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091009 集群网络监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091010 带外管理网络 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091011 集群光互联 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091012 大规模组网验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091013 GPU 集群布线规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091014 集群网络仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091015 多租户网络隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091016 GPU 直通与虚拟网络 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091017 拓扑发现与可视化 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091018 AI 网络经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 数据中心网络与容器网络工程师（职位码: JC-1HVEWXP0KY）| 2026-11-29 | 编码区间 SK091019~EXP091037 | 来源清单 | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091019', '数据中心网络架构', '["DCN架构"]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK090849', 3, 2, NULL),
  ('SK091020', 'Spine-Leaf 架构', '[]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('SK091021', 'VXLAN 与 Overlay', '[]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('SK091022', 'SDN 控制器', '[]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('SK091023', '容器网络 CNI', '[]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091024', 'K8s 网络策略实施', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091025', '服务发现与 DNS', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091026', '网络自动化运维', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091027', '多云网络互联', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091028', '网络遥测分析', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('SK091029', '微分段与零信任', '[]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091030', '数据中心网络排障', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091031', '网络容量规划', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091032', '网络变更管理', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091033', '网络分段与 VPC', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091034', '高可用与冗余设计', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091035', '配置基线与合规', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('MED091036', 'SRE 协作流程', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('EXP091037', 'DC 网络经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运维过 500 节点以上数据中心网络"}', '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK090849', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091019 数据中心网络架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091020 Spine-Leaf 架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091021 VXLAN 与 Overlay | LLM_GEN 待人工补充来源
-- [REVIEW] SK091022 SDN 控制器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091023 容器网络 CNI | LLM_GEN 待人工补充来源
-- [REVIEW] MED091024 K8s 网络策略实施 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091025 服务发现与 DNS | LLM_GEN 待人工补充来源
-- [REVIEW] MED091026 网络自动化运维 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091027 多云网络互联 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091028 网络遥测分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091029 微分段与零信任 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091030 数据中心网络排障 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091031 网络容量规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091032 网络变更管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091033 网络分段与 VPC | LLM_GEN 待人工补充来源
-- [REVIEW] MED091034 高可用与冗余设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091035 配置基线与合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091036 SRE 协作流程 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091037 DC 网络经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 光传输运维工程师（职位码: JC-1VX3PKNMYH）| 2026-11-29 | 编码区间 SK091038~EXP091055 | 来源清单 [991000041] 光通信测试仪器资料 | EXFO | https://www.exfo.com/ | 覆盖: 22条(新18+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091038', '光传输网络运维', '["传输网运维"]', 'SKILL', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK090850', 3, 2, NULL),
  ('MED091039', '光传输巡检', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091040', '告警监控与分析', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091041', '光路调度', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091042', 'OTDR 测试', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH","JC-26B7059OS9"]', 'MINED', 'SK091038', 4, 2, '[991000041]'),
  ('MED091043', '光端机维护', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091044', '机房动环检查', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091045', '传输抢修', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091046', '备品备件管理', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH","JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091047', '电路保障', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091048', '告警治理', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091049', '联合抢修协同', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091050', '运维台账', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091051', '应急预案演练', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('SK091052', '无源光网络维护', '[]', 'SKILL', NULL, '["JC-1VX3PKNMYH","JC-FMPVEC33K"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091053', '光缆线路巡线', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091054', '光路性能分析', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('EXP091055', '光传输运维经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责传输网运维 1 年以上"}', '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK090850', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091038 光传输网络运维 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091039 光传输巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091040 告警监控与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091041 光路调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091043 光端机维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091044 机房动环检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091045 传输抢修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091046 备品备件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091047 电路保障 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091048 告警治理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091049 联合抢修协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091050 运维台账 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091051 应急预案演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091052 无源光网络维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091053 光缆线路巡线 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091054 光路性能分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091055 光传输运维经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 光互连工程师(无源光纤网络方向)（职位码: JC-FMPVEC33K）| 2026-11-29 | 编码区间 SK091056~EXP091074 | 来源清单 | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091056', 'PON 网络设计', '["无源光网络"]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK090850', 3, 2, NULL),
  ('SK091057', 'PON 传输原理', '["GPON/EPON"]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('SK091058', 'OLT 配置与管理', '[]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('SK091059', 'ONU 开通与适配', '[]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091060', '分光与光衰设计', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091061', 'FTTH 规划', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('SK091062', 'ODN 网络设计', '[]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091063', 'PON 故障排查', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091064', 'PON 性能测试', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091065', '家庭宽带组网', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091066', 'PON 网管操作', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091067', '装维协同', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091068', 'PON 演进', '["10G PON"]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091069', '企业专线接入', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091070', 'PON 安全与隔离', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('SK091071', '光链路保护设计', '[]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091072', '交接箱与配线管理', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091073', 'PON 话音业务开通', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('EXP091074', 'PON 工程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过万户级 FTTH 网络规划或交付"}', '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK090850', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091056 PON 网络设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091057 PON 传输原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091058 OLT 配置与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091059 ONU 开通与适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091060 分光与光衰设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091061 FTTH 规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091062 ODN 网络设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091063 PON 故障排查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091064 PON 性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091065 家庭宽带组网 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091066 PON 网管操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091067 装维协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091068 PON 演进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091069 企业专线接入 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091070 PON 安全与隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091071 光链路保护设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091072 交接箱与配线管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091073 PON 话音业务开通 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091074 PON 工程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 光模块固件工程师（职位码: JC-26B7059OS9）| 2026-11-29 | 编码区间 SK091075~EXP091089 | 来源清单 [991000041] 光通信测试仪器资料 | EXFO | https://www.exfo.com/ [991000039] QSFP-DD MSA 规范 | QSFP-DD MSA | https://www.qsfp-dd.com/ [991000038] OIF 光互联与网络标准 | 光互联论坛 | https://www.oiforum.org/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091075', '光模块固件开发', '["光模块嵌入式"]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK090850', 3, 2, NULL),
  ('SK091076', '光模块 MCU 固件', '[]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('SK091077', '数字诊断监控实现', '["DDM/DOM"]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('SK091078', 'I2C 协议实现', '[]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('SK091079', '光模块校准算法', '[]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('SK091080', '发射功率控制', '["APC/ACC"]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('SK091081', '光模块固件升级', '[]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('MED091082', 'MSA 寄存器实现', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'MINED', 'SK091075', 4, 2, '[991000039]'),
  ('MED091083', 'CMIS 协议实现', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'MINED', 'SK091075', 4, 2, '[991000038]'),
  ('MED091084', '光模块低功耗实现', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('MED091085', '故障告警上报', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('MED091086', '软硬联调', '["光模块联调"]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('MED091087', '一致性测试配合', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('MED091088', '量产固件发布', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('EXP091089', '光模块固件经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上量产光模块固件"}', '["JC-26B7059OS9"]', 'LLM_GEN', 'SK090850', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091075 光模块固件开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091076 光模块 MCU 固件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091077 数字诊断监控实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091078 I2C 协议实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091079 光模块校准算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091080 发射功率控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091081 光模块固件升级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091084 光模块低功耗实现 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091085 故障告警上报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091086 软硬联调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091087 一致性测试配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091088 量产固件发布 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091089 光模块固件经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 卫星测控通信工程师（职位码: JC-1Z6X3BZQ9M）| 2026-11-29 | 编码区间 SK091090~EXP091104 | 来源清单 | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091090', '卫星测控通信', '["卫星测控"]', 'SKILL', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK090851', 3, 2, NULL),
  ('SK091091', '测控体制基础', '[]', 'SKILL', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('SK091092', '天线伺服控制', '[]', 'SKILL', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('MED091093', '星地链路计算', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('SK091094', '遥测遥控处理', '[]', 'SKILL', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('MED091095', '目标跟踪捕获', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('MED091096', '频率申请协调', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('MED091097', '时统与时间同步', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('MED091098', '地面站运维', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('MED091099', '弱信号处理', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('MED091100', '星地干扰分析', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('MED091101', '卫星链路仿真', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('TOL091102', '测控设备操作', '[]', 'TOOL', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('MED091103', '应急通信保障', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),
  ('EXP091104', '卫星测控经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与过 2 个以上地面站或测控任务"}', '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK090851', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091090 卫星测控通信 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091091 测控体制基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091092 天线伺服控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091093 星地链路计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091094 遥测遥控处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091095 目标跟踪捕获 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091096 频率申请协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091097 时统与时间同步 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091098 地面站运维 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091099 弱信号处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091100 星地干扰分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091101 卫星链路仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL091102 测控设备操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091103 应急通信保障 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091104 卫星测控经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 现场管理工程师-通信工程师（职位码: JC-1M5ZFPQ732）| 2026-11-29 | 编码区间 SK091105~EXP091122 | 来源清单 | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091105', '通信工程现场管理', '["通信工程管理"]', 'SKILL', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK090851', 3, 2, NULL),
  ('MED091106', '施工方案审核', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091107', '工程进度管理', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091108', '施工质量检查', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091109', '安全文明施工', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091110', '设备开箱验收', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091111', '光缆敷设管理', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091112', '基站安装督导', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091113', '隐蔽工程验收', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091114', '监理协调', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091115', '业主方沟通', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091116', '竣工资料编制', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091117', '工程量核算', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091118', '初验与终验', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091119', '分包商管理', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091120', '现场问题闭环', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091121', '临近带电作业协调', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('EXP091122', '通信工程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理过 5 个以上通信工程施工现场"}', '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK090851', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091105 通信工程现场管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091106 施工方案审核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091107 工程进度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091108 施工质量检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091109 安全文明施工 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091110 设备开箱验收 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091111 光缆敷设管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091112 基站安装督导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091113 隐蔽工程验收 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091114 监理协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091115 业主方沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091116 竣工资料编制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091117 工程量核算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091118 初验与终验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091119 分包商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091120 现场问题闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091121 临近带电作业协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091122 通信工程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 维修工程师(通信工程)（职位码: JC-28JL81VS27）| 2026-11-29 | 编码区间 SK091123~EXP091140 | 来源清单 | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091123', '通信设备维修', '["通信维修"]', 'SKILL', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK090851', 3, 2, NULL),
  ('SK091124', '板卡级维修', '[]', 'SKILL', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091125', '元器件更换焊接', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091126', 'BGA 返修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091127', '板卡故障诊断', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091128', '电源模块维修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091129', '光模块维修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091130', '传输设备维修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091131', '基站设备维修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091132', '交换与路由设备维修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091133', '天馈系统维修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091134', '维修台账', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091135', '修后测试验证', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091136', '静电防护操作规范', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK090851', 3, 2, NULL),
  ('MED091137', '维修工具仪表', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091138', '返修率控制', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091139', '厂商返修协作', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('EXP091140', '维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立维修板卡 200 块以上且返修率达标"}', '["JC-28JL81VS27"]', 'LLM_GEN', 'SK090851', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091123 通信设备维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091124 板卡级维修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091125 元器件更换焊接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091126 BGA 返修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091127 板卡故障诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091128 电源模块维修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091129 光模块维修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091130 传输设备维修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091131 基站设备维修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091132 交换与路由设备维修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091133 天馈系统维修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091134 维修台账 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091135 修后测试验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091136 静电防护操作规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091137 维修工具仪表 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091138 返修率控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091139 厂商返修协作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091140 维修经验 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100004] BOSS-022 通信·网络设备 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-022_通信·网络设备.sql
-- BATCH: 行业 BOSS-022 通信·网络设备 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420052~EXP420068 | 来源清单 [998100004] | 覆盖: 17条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420052', '5G 基站开通调测经验', '["基站开通经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 10 个以上 5G 基站的开通调测"}', '["JC-1Y6LJ5CEK"]', 'MINED', 'SK090848', 3, 2, '[998100004]'),
  ('EXP420053', '无线信道建模经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上无线信道建模与仿真专项"}', '["JC-1UXZIBNZY1"]', 'MINED', 'SK090848', 3, 2, '[998100004]'),
  ('EXP420054', '3GPP 标准提案经验', '["通信标准预研经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导或参与过 3 篇以上 3GPP 标准提案"}', '["JC-1C1TAG9K60"]', 'MINED', 'SK090848', 3, 2, '[998100004]'),
  ('EXP420055', '蓝牙协议栈移植经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过 3 个以上蓝牙协议栈的跨平台移植"}', '["JC-1BDRWGB4S9"]', 'MINED', 'SK090848', 3, 2, '[998100004]'),
  ('EXP420056', 'WiFi 驱动调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上 WiFi 驱动的调试与量产"}', '["JC-1GJM6RARSE"]', 'MINED', 'SK090848', 3, 2, '[998100004]'),
  ('EXP420057', '通信板卡 EMC 设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 款以上通信板卡 EMC 设计一次通过"}', '["JC-1QGSYHBFO"]', 'MINED', 'SK090849', 3, 2, '[998100004]'),
  ('EXP420058', '光传输开通调测经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 10 套以上光传输设备的开通调测"}', '["JC-22T6GUXNTB"]', 'MINED', 'SK090849', 3, 2, '[998100004]'),
  ('EXP420059', '企业网组网交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 10 个以上企业网组网项目的交付验收"}', '["JC-1U4TW2CQDZ"]', 'MINED', 'SK090849', 3, 2, '[998100004]'),
  ('EXP420060', '智能运维平台落地经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上智能运维平台的落地运行"}', '["JC-1MDFOPZWSB"]', 'MINED', 'SK090849', 3, 2, '[998100004]'),
  ('EXP420061', '数据中心网络割接经验', '["网络割接经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 次以上数据中心网络的割接实施"}', '["JC-1HVEWXP0KY"]', 'MINED', 'SK090849', 3, 2, '[998100004]'),
  ('EXP420062', '光缆线路抢修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与 20 次以上光缆线路抢修并恢复业务"}', '["JC-1VX3PKNMYH"]', 'MINED', 'SK090850', 3, 2, '[998100004]'),
  ('EXP420063', 'PON 网络规划经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上 PON 网络的规划与设计"}', '["JC-FMPVEC33K"]', 'MINED', 'SK090850', 3, 2, '[998100004]'),
  ('EXP420064', '光模块产测经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上光模块的产测方案与量产"}', '["JC-26B7059OS9"]', 'MINED', 'SK090850', 3, 2, '[998100004]'),
  ('EXP420065', '卫星地面站联调经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上卫星地面站的联调对接"}', '["JC-1Z6X3BZQ9M"]', 'MINED', 'SK090851', 3, 2, '[998100004]'),
  ('EXP420066', '通信工程随工验收经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 20 个以上通信工程随工与隐蔽验收"}', '["JC-1M5ZFPQ732"]', 'MINED', 'SK090851', 3, 2, '[998100004]'),
  ('EXP420067', '通信设备板级维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 100 块以上通信设备板级的元件级维修"}', '["JC-28JL81VS27"]', 'MINED', 'SK090851', 3, 2, '[998100004]'),
  ('EXP420068', '通信 FPGA 时序收敛经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上通信 FPGA 的时序收敛达标"}', '["JC-2EU0CJJICY"]', 'MINED', 'SK090848', 3, 2, '[998100004]');
COMMIT;
-- [REVIEW] EXP420052 5G 基站开通调测经验 待人工复核
-- [REVIEW] EXP420053 无线信道建模经验 待人工复核
-- [REVIEW] EXP420054 3GPP 标准提案经验 待人工复核
-- [REVIEW] EXP420055 蓝牙协议栈移植经验 待人工复核
-- [REVIEW] EXP420056 WiFi 驱动调试经验 待人工复核
-- [REVIEW] EXP420057 通信板卡 EMC 设计经验 待人工复核
-- [REVIEW] EXP420058 光传输开通调测经验 待人工复核
-- [REVIEW] EXP420059 企业网组网交付经验 待人工复核
-- [REVIEW] EXP420060 智能运维平台落地经验 待人工复核
-- [REVIEW] EXP420061 数据中心网络割接经验 待人工复核
-- [REVIEW] EXP420062 光缆线路抢修经验 待人工复核
-- [REVIEW] EXP420063 PON 网络规划经验 待人工复核
-- [REVIEW] EXP420064 光模块产测经验 待人工复核
-- [REVIEW] EXP420065 卫星地面站联调经验 待人工复核
-- [REVIEW] EXP420066 通信工程随工验收经验 待人工复核
-- [REVIEW] EXP420067 通信设备板级维修经验 待人工复核
-- [REVIEW] EXP420068 通信 FPGA 时序收敛经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-022 通信·网络设备 技能树 | 2026-11-29 | N5 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+

-- =============================================================

-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK090847~SK090851 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK090848', '无线通信技术技能域', '[]', 'SKILL', NULL, '["JC-1C1TAG9K60","JC-1UXZIBNZY1","JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090847', 2, 2, NULL),
  ('SK090849', '网络设备与网络技术技能域', '[]', 'SKILL', NULL, '["JC-1QGSYHBFO","JC-22T6GUXNTB","JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090847', 2, 2, NULL),


  ('SK090851', '通信工程与运维技能域', '[]', 'SKILL', NULL, '["JC-1Z6X3BZQ9M","JC-1M5ZFPQ732","JC-28JL81VS27"]', 'LLM_GEN', 'SK090847', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK090848 无线通信技术技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090849 网络设备与网络技术技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090850 光传输技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090851 通信工程与运维技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 无线通信科研工程师（职位码: JC-1C1TAG9K60）| 2026-11-29 | 编码区间 SK090852~EXP090865 | 来源清单 [991000036] 3GPP 规范 | 3GPP | https://www.3gpp.org/specifications | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090852', '无线通信系统研究', '["无线通信研究"]', 'SKILL', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),

  ('SK090853', '调制解调技术', '[]', 'SKILL', NULL, '["JC-1C1TAG9K60","JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),

  ('SK090854', 'MIMO 技术研究', '[]', 'SKILL', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('SK090855', 'OFDM 与多载波', '[]', 'SKILL', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),


  ('MED090857', '频谱规划与共享', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('MED090858', '无线系统级仿真', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),


  ('MED090860', '无线原型验证', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('MED090861', '外场路测', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60","JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),


  ('MED090863', '研究报告评审', '[]', 'METHOD', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),
  ('SK090864', '载波聚合与双连接', '[]', 'SKILL', NULL, '["JC-1C1TAG9K60"]', 'LLM_GEN', 'SK090852', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK090852 无线通信系统研究 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090854 MIMO 技术研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090855 OFDM 与多载波 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090858 无线系统级仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090859 链路级仿真 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090861 外场路测 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090862 标准提案输出 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090863 研究报告评审 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090864 载波聚合与双连接 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090865 无线技术研究经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 无线通信算法工程师（职位码: JC-1UXZIBNZY1）| 2026-11-29 | 编码区间 SK090866~EXP090883 | 来源清单 [991000036] 3GPP 规范 | 3GPP | https://www.3gpp.org/specifications | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090866', '无线通信算法', '["通信算法"]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),

  ('SK090867', '物理层算法设计', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),

  ('SK090868', '信道估计与均衡', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),

  ('SK090869', '编码与译码算法', '["LDPC/Turbo"]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),

  ('SK090870', '同步算法设计', '["时频同步"]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),

  ('SK090871', 'MIMO 检测算法', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),

  ('SK090872', '链路自适应算法', '["AMC自适应"]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),

  ('SK090873', '资源调度算法', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),

  ('SK090874', 'AI 通信算法', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),

  ('SK090875', '定位算法基础', '[]', 'SKILL', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('MED090876', '浮点定点化', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),


  ('MED090878', '算法性能测试评估', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('MED090879', '3GPP 协议解读', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'MINED', 'SK090866', 4, 2, '[991000036]'),


  ('MED090881', '软硬件协同优化', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),
  ('MED090882', '信道编解码优化', '[]', 'METHOD', NULL, '["JC-1UXZIBNZY1"]', 'LLM_GEN', 'SK090866', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK090866 无线通信算法 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090868 信道估计与均衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090869 编码与译码算法 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090871 MIMO 检测算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090872 链路自适应算法 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090874 AI 通信算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090875 定位算法基础 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090877 DSP 平台移植 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090878 算法性能测试评估 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090881 软硬件协同优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090882 信道编解码优化 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 无线网络工程师（职位码: JC-1Y6LJ5CEK）| 2026-11-29 | 编码区间 SK090884~EXP090900 | 来源清单 | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090884', '无线网络规划与优化', '["网规网优"]', 'SKILL', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),

  ('MED090885', '网络规划仿真', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090886', '站址勘察', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090887', '覆盖与容量评估', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090888', '参数核查与优化', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090889', '路测数据分析', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090890', 'KPI 指标优化', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090891', '邻区与切换优化', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090892', '干扰排查', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090893', '网优报告', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090894', '业务测试', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090895', '基站告警处理', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090896', '网络性能监控', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090897', '用户投诉处理', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('MED090898', '弱覆盖专项治理', '[]', 'METHOD', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090884', 4, 2, NULL),

  ('TOL090899', '网优工具应用', '[]', 'TOOL', NULL, '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),

  ('EXP090900', '网优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责过一个以上区域的网络优化"}', '["JC-1Y6LJ5CEK"]', 'LLM_GEN', 'SK090848', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090884 无线网络规划与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090885 网络规划仿真 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090887 覆盖与容量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090888 参数核查与优化 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090890 KPI 指标优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090891 邻区与切换优化 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090893 网优报告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090894 业务测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090896 网络性能监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090897 用户投诉处理 | LLM_GEN 待人工补充来源


-- [REVIEW] TOL090899 网优工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090900 网优经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK090901', '通信 FPGA 开发', '["通信逻辑设计"]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),


  ('SK090903', '数字预失真实现', '["DPD实现"]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),
  ('SK090904', '高速采样接口实现', '["JESD204接口"]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),

  ('SK090905', '成帧解帧处理', '[]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),

  ('SK090906', '前传协议实现', '["CPRI/eCPRI实现"]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),

  ('SK090907', '同步与定时处理', '[]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),

  ('SK090908', '滤波与多速率处理', '[]', 'SKILL', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),

  ('MED090909', '低功耗逻辑设计', '[]', 'METHOD', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),

  ('MED090910', '外场联调支持', '[]', 'METHOD', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),

  ('MED090911', '版本管理与回归', '[]', 'METHOD', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090901', 4, 2, NULL),

  ('MED090912', '逻辑综合与静态检查', '[]', 'METHOD', NULL, '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),

  ('EXP090913', '通信 FPGA 经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 款以上通信设备的 FPGA 逻辑"}', '["JC-2EU0CJJICY"]', 'LLM_GEN', 'SK090848', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090901 通信 FPGA 开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090902 基带数据处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090903 数字预失真实现 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090904 高速采样接口实现 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090905 成帧解帧处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090906 前传协议实现 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090907 同步与定时处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090908 滤波与多速率处理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090909 低功耗逻辑设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090910 外场联调支持 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090911 版本管理与回归 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090912 逻辑综合与静态检查 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090913 通信 FPGA 经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK090914', '蓝牙技术开发', '["蓝牙开发"]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),


  ('SK090916', 'BLE 应用开发', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('SK090917', '蓝牙音频 profile', '["A2DP/HFP"]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),


  ('SK090919', 'GATT 服务设计', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('SK090920', 'LE Audio 基础', '[]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),


  ('MED090922', '蓝牙 BQB 认证', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'MINED', 'SK090914', 4, 2, '[991000047]'),
  ('MED090923', '音频链路调试', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),


  ('MED090925', '蓝牙功耗优化', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),
  ('MED090926', '蓝牙产测支持', '[]', 'METHOD', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),


  ('SK090928', '音频编解码基础', '["LC3/SBC编解码"]', 'SKILL', NULL, '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090914', 4, 2, NULL),

  ('EXP090929', '蓝牙开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上蓝牙产品量产固件"}', '["JC-1BDRWGB4S9"]', 'LLM_GEN', 'SK090848', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090914 蓝牙技术开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090916 BLE 应用开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090917 蓝牙音频 profile | LLM_GEN 待人工补充来源

-- [REVIEW] SK090918 蓝牙配对与安全 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090919 GATT 服务设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090920 LE Audio 基础 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090921 2.4G 共存设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090923 音频链路调试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090924 连接稳定性调优 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090925 蓝牙功耗优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090926 蓝牙产测支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090927 蓝牙定位服务开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090928 音频编解码基础 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090929 蓝牙开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 WiFi软件工程师(路由器芯片)（职位码: JC-1GJM6RARSE）| 2026-11-29 | 编码区间 SK090930~EXP090947 | 来源清单 [991000037] IEEE 标准库 | IEEE | https://standards.ieee.org/ [991000048] Wi-Fi Alliance 认证与测试 | Wi-Fi Alliance | https://www.wi-fi.org/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090930', 'WiFi 驱动开发', '["无线驱动开发"]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),
  ('SK090931', '802.11 协议栈', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'MINED', 'SK090930', 4, 2, '[991000037]'),


  ('SK090933', 'MAC 层机制', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090934', '漫游与快速切换', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),


  ('SK090936', 'WiFi Mesh 组网', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('SK090937', 'QoS 与调度', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),


  ('MED090939', '吞吐量测试', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090940', '长稳测试', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),


  ('SK090942', 'Linux 网络内核', '[]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090943', '多模式功能开发', '["热点与中继"]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),


  ('SK090945', '驱动抽象层设计', '["HAL层"]', 'SKILL', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090930', 4, 2, NULL),
  ('MED090946', '射频共存调试', '[]', 'METHOD', NULL, '["JC-1GJM6RARSE"]', 'LLM_GEN', 'SK090848', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK090930 WiFi 驱动开发 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090933 MAC 层机制 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090934 漫游与快速切换 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090935 WPA3 与加密 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090936 WiFi Mesh 组网 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090937 QoS 与调度 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090938 WiFi 射频校准 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090939 吞吐量测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090940 长稳测试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090942 Linux 网络内核 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090943 多模式功能开发 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090944 芯片 bring-up 支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090945 驱动抽象层设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090946 射频共存调试 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090947 WiFi 开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 硬件工程师(EMC)（职位码: JC-1QGSYHBFO）| 2026-11-29 | 编码区间 SK090948~EXP090960 | 来源清单 | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090948', '网络设备硬件设计', '["网络硬件开发"]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090849', 3, 2, NULL),

  ('SK090949', '以太网接口电路', '["RJ45/光口电路"]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('SK090950', 'PHY/MAC 电路设计', '[]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),


  ('SK090952', 'SFP 光口电路', '[]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('SK090953', '网络时钟电路', '["时钟与同步"]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),


  ('MED090955', '浪涌与防雷设计', '[]', 'METHOD', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('MED090956', '结构屏蔽协作', '[]', 'METHOD', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),


  ('MED090958', '时钟抖动与噪声抑制', '[]', 'METHOD', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),
  ('SK090959', '单板热插拔设计', '[]', 'SKILL', NULL, '["JC-1QGSYHBFO"]', 'LLM_GEN', 'SK090948', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK090948 网络设备硬件设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090950 PHY/MAC 电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090951 POE 供电电路 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090953 网络时钟电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090954 高速背板设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090956 结构屏蔽协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090957 网络设备认证支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090959 单板热插拔设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090960 网络硬件经验 | LLM_GEN 待人工补充来源


START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090961', '传输网络设计', '["传输网设计"]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090849', 3, 2, NULL),

  ('SK090962', 'SDH 与 OTN 原理', '[]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('SK090963', '波分 DWDM 技术', '[]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('SK090964', '分组传送网 PTN', '[]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('SK090965', '保护倒换机制', '[]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090966', '带宽与时隙规划', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090967', '传输网元配置', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090968', '光功率预算', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('SK090969', '同步与时钟分配', '[]', 'SKILL', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090970', '传输性能测试', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090971', '传输割接升级', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090972', '传输故障定位', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090973', '传输网管操作', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090974', '与客户方协调', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090975', '组网方案设计', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090976', '接入环规划', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090977', '中继段测试', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('MED090978', '传输规划仿真', '[]', 'METHOD', NULL, '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090961', 4, 2, NULL),

  ('EXP090979', '传输工程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上传输网工程项目"}', '["JC-22T6GUXNTB"]', 'LLM_GEN', 'SK090849', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK090962 SDH 与 OTN 原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090963 波分 DWDM 技术 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090965 保护倒换机制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090966 带宽与时隙规划 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090968 光功率预算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090969 同步与时钟分配 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090971 传输割接升级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090972 传输故障定位 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090974 与客户方协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090975 组网方案设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090977 中继段测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090978 传输规划仿真 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090979 传输工程经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 网络通讯工程师（职位码: JC-1U4TW2CQDZ）| 2026-11-29 | 编码区间 SK090980~EXP090998 | 来源清单 | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090980', '网络通讯集成', '["企业网络集成"]', 'SKILL', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090849', 3, 2, NULL),

  ('SK090981', 'TCP/IP 协议栈', '[]', 'SKILL', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('SK090982', '路由与交换配置', '[]', 'SKILL', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('MED090983', 'VLAN 与子网规划', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('SK090984', '动态路由协议', '["OSPF/BGP"]', 'SKILL', NULL, '["JC-1U4TW2CQDZ","JC-FMPVEC33K"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('SK090985', 'VPN 与加密传输', '[]', 'SKILL', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('MED090986', '无线 AP 部署', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('MED090987', '网络监控配置', '["SNMP监控"]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('MED090988', '抓包分析', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ","JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('MED090989', '带宽与流量管理', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('MED090990', '网络安全加固', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ","JC-FMPVEC33K"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('MED090991', '统一通信支持', '["视频会议与语音"]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),

  ('MED090992', '综合布线实施', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),


  ('MED090994', 'IPv6 过渡部署', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('MED090995', '多分支组网', '[]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),


  ('MED090997', '出口与边界设计', '["边界防火墙"]', 'METHOD', NULL, '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090980', 4, 2, NULL),
  ('EXP090998', '网络通讯经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立交付过 5 个以上企业网络项目"}', '["JC-1U4TW2CQDZ"]', 'LLM_GEN', 'SK090849', 3, 2, NULL);


-- [REVIEW] SK090980 网络通讯集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090981 TCP/IP 协议栈 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090983 VLAN 与子网规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090984 动态路由协议 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090986 无线 AP 部署 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090987 网络监控配置 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090989 带宽与流量管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090990 网络安全加固 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090992 综合布线实施 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090993 网络方案设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090995 多分支组网 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090996 网络文档与拓扑图 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP090998 网络通讯经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 AI网络工程师（职位码: JC-1MDFOPZWSB）| 2026-11-29 | 编码区间 SK090999~EXP091018 | 来源清单 | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090999', 'AI 集群网络设计', '["智算网络"]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090849', 3, 2, NULL),

  ('SK091000', 'RDMA 与 RoCE', '[]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('SK091001', '无损网络技术', '[]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('SK091002', '高速链路聚合', '[]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091003', '存算网分离设计', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091004', '数据中心拥塞控制', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('SK091005', '胖树组网设计', '[]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('SK091006', '智能网卡与 DPU', '[]', 'SKILL', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091007', '集合通信网络调优', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091008', '集合通信库支持', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091009', '集群网络监控', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091010', '带外管理网络', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091011', '集群光互联', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091012', '大规模组网验证', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091013', 'GPU 集群布线规范', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091014', '集群网络仿真', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091015', '多租户网络隔离', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091016', 'GPU 直通与虚拟网络', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('MED091017', '拓扑发现与可视化', '[]', 'METHOD', NULL, '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090999', 4, 2, NULL),

  ('EXP091018', 'AI 网络经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与过千卡级以上智算集群网络建设"}', '["JC-1MDFOPZWSB"]', 'LLM_GEN', 'SK090849', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090999 AI 集群网络设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091000 RDMA 与 RoCE | LLM_GEN 待人工补充来源
-- [REVIEW] SK091001 无损网络技术 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091003 存算网分离设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091004 数据中心拥塞控制 | LLM_GEN 待人工补充来源


-- [REVIEW] SK091006 智能网卡与 DPU | LLM_GEN 待人工补充来源
-- [REVIEW] MED091007 集合通信网络调优 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091009 集群网络监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091010 带外管理网络 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091012 大规模组网验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091013 GPU 集群布线规范 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091015 多租户网络隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091016 GPU 直通与虚拟网络 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP091018 AI 网络经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 数据中心网络与容器网络工程师（职位码: JC-1HVEWXP0KY）| 2026-11-29 | 编码区间 SK091019~EXP091037 | 来源清单 | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK091019', '数据中心网络架构', '["DCN架构"]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK090849', 3, 2, NULL),
  ('SK091020', 'Spine-Leaf 架构', '[]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),


  ('SK091022', 'SDN 控制器', '[]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),
  ('SK091023', '容器网络 CNI', '[]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091024', 'K8s 网络策略实施', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091025', '服务发现与 DNS', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091026', '网络自动化运维', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091027', '多云网络互联', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091028', '网络遥测分析', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('SK091029', '微分段与零信任', '[]', 'SKILL', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091030', '数据中心网络排障', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091031', '网络容量规划', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091032', '网络变更管理', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091033', '网络分段与 VPC', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091034', '高可用与冗余设计', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091035', '配置基线与合规', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('MED091036', 'SRE 协作流程', '[]', 'METHOD', NULL, '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK091019', 4, 2, NULL),

  ('EXP091037', 'DC 网络经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运维过 500 节点以上数据中心网络"}', '["JC-1HVEWXP0KY"]', 'LLM_GEN', 'SK090849', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK091019 数据中心网络架构 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091020 Spine-Leaf 架构 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091021 VXLAN 与 Overlay | LLM_GEN 待人工补充来源

-- [REVIEW] SK091022 SDN 控制器 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091023 容器网络 CNI | LLM_GEN 待人工补充来源

-- [REVIEW] MED091024 K8s 网络策略实施 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091025 服务发现与 DNS | LLM_GEN 待人工补充来源

-- [REVIEW] MED091026 网络自动化运维 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091027 多云网络互联 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091028 网络遥测分析 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091030 数据中心网络排障 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091031 网络容量规划 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091033 网络分段与 VPC | LLM_GEN 待人工补充来源
-- [REVIEW] MED091034 高可用与冗余设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091036 SRE 协作流程 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091037 DC 网络经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK091038', '光传输网络运维', '["传输网运维"]', 'SKILL', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK090850', 3, 2, NULL),


  ('MED091040', '告警监控与分析', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091041', '光路调度', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),


  ('MED091043', '光端机维护', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091044', '机房动环检查', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),


  ('MED091046', '备品备件管理', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH","JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091047', '电路保障', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),


  ('MED091049', '联合抢修协同', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091050', '运维台账', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),


  ('SK091052', '无源光网络维护', '[]', 'SKILL', NULL, '["JC-1VX3PKNMYH","JC-FMPVEC33K"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),
  ('MED091053', '光缆线路巡线', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),

  ('MED091054', '光路性能分析', '[]', 'METHOD', NULL, '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK091038', 4, 2, NULL),

  ('EXP091055', '光传输运维经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责传输网运维 1 年以上"}', '["JC-1VX3PKNMYH"]', 'LLM_GEN', 'SK090850', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK091038 光传输网络运维 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091039 光传输巡检 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091040 告警监控与分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091041 光路调度 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091043 光端机维护 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091044 机房动环检查 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091045 传输抢修 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091046 备品备件管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091047 电路保障 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091048 告警治理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091049 联合抢修协同 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091050 运维台账 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091051 应急预案演练 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091052 无源光网络维护 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091053 光缆线路巡线 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091054 光路性能分析 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091055 光传输运维经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 光互连工程师(无源光纤网络方向)（职位码: JC-FMPVEC33K）| 2026-11-29 | 编码区间 SK091056~EXP091074 | 来源清单 | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091056', 'PON 网络设计', '["无源光网络"]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK090850', 3, 2, NULL),


  ('SK091058', 'OLT 配置与管理', '[]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('SK091059', 'ONU 开通与适配', '[]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),


  ('MED091061', 'FTTH 规划', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('SK091062', 'ODN 网络设计', '[]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),


  ('MED091064', 'PON 性能测试', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091065', '家庭宽带组网', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),


  ('MED091067', '装维协同', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('MED091068', 'PON 演进', '["10G PON"]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),


  ('MED091070', 'PON 安全与隔离', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('SK091071', '光链路保护设计', '[]', 'SKILL', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),


  ('MED091073', 'PON 话音业务开通', '[]', 'METHOD', NULL, '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK091056', 4, 2, NULL),
  ('EXP091074', 'PON 工程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过万户级 FTTH 网络规划或交付"}', '["JC-FMPVEC33K"]', 'LLM_GEN', 'SK090850', 3, 2, NULL);


-- [REVIEW] SK091056 PON 网络设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091057 PON 传输原理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK091059 ONU 开通与适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091060 分光与光衰设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK091062 ODN 网络设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091063 PON 故障排查 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091065 家庭宽带组网 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091066 PON 网管操作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091067 装维协同 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091068 PON 演进 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091069 企业专线接入 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091070 PON 安全与隔离 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091071 光链路保护设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091072 交接箱与配线管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091073 PON 话音业务开通 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091074 PON 工程经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 光模块固件工程师（职位码: JC-26B7059OS9）| 2026-11-29 | 编码区间 SK091075~EXP091089 | 来源清单 [991000041] 光通信测试仪器资料 | EXFO | https://www.exfo.com/ [991000039] QSFP-DD MSA 规范 | QSFP-DD MSA | https://www.qsfp-dd.com/ [991000038] OIF 光互联与网络标准 | 光互联论坛 | https://www.oiforum.org/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091075', '光模块固件开发', '["光模块嵌入式"]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK090850', 3, 2, NULL),

  ('SK091076', '光模块 MCU 固件', '[]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),

  ('SK091077', '数字诊断监控实现', '["DDM/DOM"]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),

  ('SK091078', 'I2C 协议实现', '[]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),

  ('SK091079', '光模块校准算法', '[]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),

  ('SK091080', '发射功率控制', '["APC/ACC"]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),

  ('SK091081', '光模块固件升级', '[]', 'SKILL', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),

  ('MED091082', 'MSA 寄存器实现', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'MINED', 'SK091075', 4, 2, '[991000039]'),

  ('MED091083', 'CMIS 协议实现', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'MINED', 'SK091075', 4, 2, '[991000038]'),

  ('MED091084', '光模块低功耗实现', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),

  ('MED091085', '故障告警上报', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('MED091086', '软硬联调', '["光模块联调"]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),


  ('MED091088', '量产固件发布', '[]', 'METHOD', NULL, '["JC-26B7059OS9"]', 'LLM_GEN', 'SK091075', 4, 2, NULL),
  ('EXP091089', '光模块固件经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上量产光模块固件"}', '["JC-26B7059OS9"]', 'LLM_GEN', 'SK090850', 3, 2, NULL);


-- [REVIEW] SK091075 光模块固件开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091076 光模块 MCU 固件 | LLM_GEN 待人工补充来源


-- [REVIEW] SK091078 I2C 协议实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091079 光模块校准算法 | LLM_GEN 待人工补充来源


-- [REVIEW] SK091081 光模块固件升级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091084 光模块低功耗实现 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091086 软硬联调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091087 一致性测试配合 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP091089 光模块固件经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 卫星测控通信工程师（职位码: JC-1Z6X3BZQ9M）| 2026-11-29 | 编码区间 SK091090~EXP091104 | 来源清单 | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK091090', '卫星测控通信', '["卫星测控"]', 'SKILL', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK090851', 3, 2, NULL),
  ('SK091091', '测控体制基础', '[]', 'SKILL', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),


  ('MED091093', '星地链路计算', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('SK091094', '遥测遥控处理', '[]', 'SKILL', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('MED091095', '目标跟踪捕获', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('MED091096', '频率申请协调', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('MED091097', '时统与时间同步', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('MED091098', '地面站运维', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('MED091099', '弱信号处理', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('MED091100', '星地干扰分析', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('MED091101', '卫星链路仿真', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('TOL091102', '测控设备操作', '[]', 'TOOL', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('MED091103', '应急通信保障', '[]', 'METHOD', NULL, '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK091090', 4, 2, NULL),

  ('EXP091104', '卫星测控经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与过 2 个以上地面站或测控任务"}', '["JC-1Z6X3BZQ9M"]', 'LLM_GEN', 'SK090851', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK091090 卫星测控通信 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091091 测控体制基础 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091092 天线伺服控制 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091093 星地链路计算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091094 遥测遥控处理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091095 目标跟踪捕获 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091096 频率申请协调 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091097 时统与时间同步 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091098 地面站运维 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091099 弱信号处理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091100 星地干扰分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091101 卫星链路仿真 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091103 应急通信保障 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091104 卫星测控经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK091105', '通信工程现场管理', '["通信工程管理"]', 'SKILL', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK090851', 3, 2, NULL),


  ('MED091107', '工程进度管理', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091108', '施工质量检查', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),


  ('MED091110', '设备开箱验收', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091111', '光缆敷设管理', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),


  ('MED091113', '隐蔽工程验收', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091114', '监理协调', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),


  ('MED091116', '竣工资料编制', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091117', '工程量核算', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),


  ('MED091119', '分包商管理', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),
  ('MED091120', '现场问题闭环', '[]', 'METHOD', NULL, '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK091105', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK091105 通信工程现场管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091106 施工方案审核 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091107 工程进度管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091108 施工质量检查 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091109 安全文明施工 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091110 设备开箱验收 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091111 光缆敷设管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091112 基站安装督导 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091113 隐蔽工程验收 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091114 监理协调 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091115 业主方沟通 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091116 竣工资料编制 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091117 工程量核算 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091118 初验与终验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091119 分包商管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091120 现场问题闭环 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091121 临近带电作业协调 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091122 通信工程经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-022 通信·网络设备 × 职位 维修工程师(通信工程)（职位码: JC-28JL81VS27）| 2026-11-29 | 编码区间 SK091123~EXP091140 | 来源清单 | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091123', '通信设备维修', '["通信维修"]', 'SKILL', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK090851', 3, 2, NULL),

  ('SK091124', '板卡级维修', '[]', 'SKILL', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),

  ('MED091125', '元器件更换焊接', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),


  ('MED091127', '板卡故障诊断', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091128', '电源模块维修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),


  ('MED091130', '传输设备维修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091131', '基站设备维修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),


  ('MED091133', '天馈系统维修', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('MED091134', '维修台账', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),


  ('MED091136', '静电防护操作规范', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK090851', 3, 2, NULL),
  ('MED091137', '维修工具仪表', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),


  ('MED091139', '厂商返修协作', '[]', 'METHOD', NULL, '["JC-28JL81VS27"]', 'LLM_GEN', 'SK091123', 4, 2, NULL),
  ('EXP091140', '维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立维修板卡 200 块以上且返修率达标"}', '["JC-28JL81VS27"]', 'LLM_GEN', 'SK090851', 3, 2, NULL);


-- [REVIEW] SK091123 通信设备维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091124 板卡级维修 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091126 BGA 返修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091127 板卡故障诊断 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091129 光模块维修 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091130 传输设备维修 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091131 基站设备维修 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091132 交换与路由设备维修 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091133 天馈系统维修 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091134 维修台账 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091135 修后测试验证 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091136 静电防护操作规范 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091137 维修工具仪表 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091138 返修率控制 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091139 厂商返修协作 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091140 维修经验 | LLM_GEN 待人工补充来源



-- =============================================================

-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片

-- 来源登记: [998100004] BOSS-022 通信·网络设备 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-022_通信·网络设备.sql

-- BATCH: 行业 BOSS-022 通信·网络设备 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420052~EXP420068 | 来源清单 [998100004] | 覆盖: 17条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽

-- =============================================================

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('EXP420052', '5G 基站开通调测经验', '["基站开通经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 10 个以上 5G 基站的开通调测"}', '["JC-1Y6LJ5CEK"]', 'MINED', 'SK090848', 3, 2, '[998100004]'),
  ('EXP420053', '无线信道建模经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上无线信道建模与仿真专项"}', '["JC-1UXZIBNZY1"]', 'MINED', 'SK090848', 3, 2, '[998100004]'),


  ('EXP420055', '蓝牙协议栈移植经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过 3 个以上蓝牙协议栈的跨平台移植"}', '["JC-1BDRWGB4S9"]', 'MINED', 'SK090848', 3, 2, '[998100004]'),
  ('EXP420056', 'WiFi 驱动调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上 WiFi 驱动的调试与量产"}', '["JC-1GJM6RARSE"]', 'MINED', 'SK090848', 3, 2, '[998100004]'),


  ('EXP420058', '光传输开通调测经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 10 套以上光传输设备的开通调测"}', '["JC-22T6GUXNTB"]', 'MINED', 'SK090849', 3, 2, '[998100004]'),
  ('EXP420059', '企业网组网交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 10 个以上企业网组网项目的交付验收"}', '["JC-1U4TW2CQDZ"]', 'MINED', 'SK090849', 3, 2, '[998100004]'),


  ('EXP420061', '数据中心网络割接经验', '["网络割接经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 次以上数据中心网络的割接实施"}', '["JC-1HVEWXP0KY"]', 'MINED', 'SK090849', 3, 2, '[998100004]'),
  ('EXP420062', '光缆线路抢修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与 20 次以上光缆线路抢修并恢复业务"}', '["JC-1VX3PKNMYH"]', 'MINED', 'SK090850', 3, 2, '[998100004]'),


  ('EXP420064', '光模块产测经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上光模块的产测方案与量产"}', '["JC-26B7059OS9"]', 'MINED', 'SK090850', 3, 2, '[998100004]'),
  ('EXP420065', '卫星地面站联调经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上卫星地面站的联调对接"}', '["JC-1Z6X3BZQ9M"]', 'MINED', 'SK090851', 3, 2, '[998100004]'),


  ('EXP420067', '通信设备板级维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 100 块以上通信设备板级的元件级维修"}', '["JC-28JL81VS27"]', 'MINED', 'SK090851', 3, 2, '[998100004]'),
  ('EXP420068', '通信 FPGA 时序收敛经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上通信 FPGA 的时序收敛达标"}', '["JC-2EU0CJJICY"]', 'MINED', 'SK090848', 3, 2, '[998100004]');


-- [REVIEW] EXP420052 5G 基站开通调测经验 待人工复核
-- [REVIEW] EXP420053 无线信道建模经验 待人工复核

-- [REVIEW] EXP420054 3GPP 标准提案经验 待人工复核

-- [REVIEW] EXP420055 蓝牙协议栈移植经验 待人工复核

-- [REVIEW] EXP420056 WiFi 驱动调试经验 待人工复核

-- [REVIEW] EXP420057 通信板卡 EMC 设计经验 待人工复核

-- [REVIEW] EXP420058 光传输开通调测经验 待人工复核

-- [REVIEW] EXP420059 企业网组网交付经验 待人工复核

-- [REVIEW] EXP420060 智能运维平台落地经验 待人工复核

-- [REVIEW] EXP420061 数据中心网络割接经验 待人工复核

-- [REVIEW] EXP420062 光缆线路抢修经验 待人工复核

-- [REVIEW] EXP420063 PON 网络规划经验 待人工复核

-- [REVIEW] EXP420064 光模块产测经验 待人工复核

-- [REVIEW] EXP420065 卫星地面站联调经验 待人工复核

-- [REVIEW] EXP420066 通信工程随工验收经验 待人工复核

-- [REVIEW] EXP420067 通信设备板级维修经验 待人工复核

-- [REVIEW] EXP420068 通信 FPGA 时序收敛经验 待人工复核


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP091122', '通信工程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理过 5 个以上通信工程施工现场"}', '["JC-1M5ZFPQ732"]', 'LLM_GEN', 'SK090851', 3, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
