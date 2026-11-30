-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-020 半导体·芯片 技能树 | 2026-11-29 | N5 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+
-- =============================================================
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK090001~SK090005 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090001', '半导体·芯片行业技能域', '["半导体行业","芯片行业","集成电路行业"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A","JC-14B93KPP8Q"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK090002', '芯片设计与验证技能域', '[]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A","JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090001', 2, 2, NULL),
  ('SK090003', '晶圆制造技能域', '[]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090001', 2, 2, NULL),
  ('SK090004', '封装测试技能域', '[]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN","JC-162R8PF7N"]', 'LLM_GEN', 'SK090001', 2, 2, NULL),
  ('SK090005', '芯片产品与市场技能域', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN","JC-17WAWH4BQZ","JC-178U5PZW3M"]', 'LLM_GEN', 'SK090001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK090001 半导体·芯片行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090002 芯片设计与验证技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090003 晶圆制造技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090004 封装测试技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090005 芯片产品与市场技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 数字IC工程师（职位码: JC-16ISK0XS08）| 2026-11-29 | 编码区间 SK090006~SK090274 | 来源清单 [991000006] IEEE Xplore 数字文献库 | IEEE | https://ieeexplore.ieee.org/ [991000009] Synopsys SolvNetPlus 技术文档 | Synopsys | https://solvnetplus.synopsys.com/ [991000005] JEDEC 固态技术协会标准 | JEDEC | https://www.jedec.org/ [991000007] UVM 与 SystemVerilog 标准 | Accellera | https://www.accellera.org/downloads/standards/uvm | 覆盖: 28条(新28+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090006', 'RTL 代码编写', '["RTL设计","逻辑设计"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('TOL090007', 'Verilog 硬件描述语言', '["Verilog"]', 'TOOL', NULL, '["JC-16ISK0XS08"]', 'MINED', 'SK090006', 4, 2, '[991000006]'),
  ('TOL090008', 'VHDL 硬件描述语言', '["VHDL"]', 'TOOL', NULL, '["JC-16ISK0XS08","JC-234N4CUNZR"]', 'MINED', 'SK090006', 4, 2, '[991000006]'),
  ('SK090009', '数字电路设计基础', '["数字逻辑设计"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090010', '时序逻辑设计', '["状态机设计"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090009', 4, 2, NULL),
  ('SK090011', '跨时钟域设计', '["CDC设计","时钟域 crossing"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090009', 4, 2, NULL),
  ('SK090012', '低功耗设计', '["功耗优化设计"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-1A7025NM0G"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090013', '综合与时序分析', '["逻辑综合"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'MINED', 'SK090002', 3, 2, '[991000009]'),
  ('SK090014', '静态时序分析', '["STA分析","时序签核"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-1A7025NM0G"]', 'MINED', 'SK090013', 4, 2, '[991000009]'),
  ('TOL090015', '逻辑综合工具应用', '["综合工具"]', 'TOOL', NULL, '["JC-16ISK0XS08"]', 'MINED', 'SK090013', 4, 2, '[991000009]'),
  ('MED090016', '代码规范与 lint 检查', '["代码质量检查"]', 'METHOD', NULL, '["JC-16ISK0XS08","JC-18DC1I354A"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090017', 'IP 集成与复用', '["IP复用","模块集成"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090018', 'SoC 架构分析', '["片上系统架构"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090019', '总线协议应用', '["AMBA总线","AHB/APB协议"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090018', 4, 2, NULL),
  ('SK090020', '数字信号处理基础', '["DSP基础"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090021', '处理器架构基础', '["CPU架构","嵌入式处理器内核"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090022', '存储控制器设计', '["存储子系统设计"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'MINED', 'SK090009', 4, 2, '[991000005]'),
  ('SK090023', '验证计划制定', '["验证策略制定"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A","JC-234N4CUNZR"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090024', 'UVM 验证方法学', '["UVM环境搭建"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A"]', 'MINED', 'SK090023', 4, 2, '[991000007]'),
  ('MED090025', '功能覆盖率分析', '["覆盖率闭环"]', 'METHOD', NULL, '["JC-16ISK0XS08","JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('SK090026', 'SystemVerilog 断言', '["SVA断言"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A"]', 'MINED', 'SK090023', 4, 2, '[991000007]'),
  ('TOL090027', '仿真器应用', '["逻辑仿真工具"]', 'TOOL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A","JC-234N4CUNZR"]', 'MINED', 'SK090023', 4, 2, '[991000009]'),
  ('MED090028', '回归测试管理', '["回归管理"]', 'METHOD', NULL, '["JC-16ISK0XS08","JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('SK090029', '门级仿真与后仿', '["门级仿真"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A","JC-1A7025NM0G"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('SK090039', '数字IC流片支持', '["流片支持","tapeout"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-1A7025NM0G"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('MED090040', '硅前硅后一致性调试', '["硅后调试"]', 'METHOD', NULL, '["JC-16ISK0XS08","JC-18DC1I354A"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('EXP090041', '芯片验证项目实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整参与至少一次流片全流程的设计或验证工作"}', '["JC-16ISK0XS08","JC-18DC1I354A"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090274', '产品规格定义', '["规格书制定"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090006 RTL 代码编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090009 数字电路设计基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090010 时序逻辑设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090011 跨时钟域设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090012 低功耗设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090016 代码规范与 lint 检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090017 IP 集成与复用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090018 SoC 架构分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090019 总线协议应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090020 数字信号处理基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090021 处理器架构基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090023 验证计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090025 功能覆盖率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090028 回归测试管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090029 门级仿真与后仿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090039 数字IC流片支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090040 硅前硅后一致性调试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090041 芯片验证项目实战经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090274 产品规格定义 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 数字芯片验证工程师（职位码: JC-18DC1I354A）| 2026-11-29 | 编码区间 SK090030~SK090098 | 来源清单 [991000007] UVM 与 SystemVerilog 标准 | Accellera | https://www.accellera.org/downloads/standards/uvm [991000009] Synopsys SolvNetPlus 技术文档 | Synopsys | https://solvnetplus.synopsys.com/ [991000008] Cadence 支持文档门户 | Cadence | https://support.cadence.com/ [991000017] AMD(Xilinx) FPGA 自适应计算文档 | AMD | https://docs.amd.com/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090030', '随机约束测试', '["随机化激励"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('MED090031', '参考模型比对', '["C模型比对"]', 'METHOD', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('SK090032', '形式验证', '["形式化等价检查"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'MINED', 'SK090023', 4, 2, '[991000009]'),
  ('SK090033', '硬件仿真加速', '["硬件仿真器","emulation"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'MINED', 'SK090023', 4, 2, '[991000008]'),
  ('SK090034', '低功耗验证', '["UPF验证"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('SK090035', '安全机制验证', '[]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('SK090036', '硅后验证', '["硅后测试验证"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('SK090037', '验证环境搭建', '["测试平台搭建"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('MED090038', '验证文档撰写', '[]', 'METHOD', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('SK090098', 'FPGA 原型验证', '["FPGA原型平台"]', 'SKILL', NULL, '["JC-18DC1I354A","JC-234N4CUNZR"]', 'MINED', 'SK090002', 3, 2, '[991000017]');
COMMIT;
-- [REVIEW] SK090030 随机约束测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090031 参考模型比对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090034 低功耗验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090035 安全机制验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090036 硅后验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090037 验证环境搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090038 验证文档撰写 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 模拟版图设计高级工程师（职位码: JC-14B93KPP8Q）| 2026-11-29 | 编码区间 SK090042~SK090222 | 来源清单 [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ [991000010] Siemens EDA Calibre 与 Tessent 资源 | Siemens EDA | https://eda.sw.siemens.com/ [991000008] Cadence 支持文档门户 | Cadence | https://support.cadence.com/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090042', '模拟版图设计', '["模拟IC版图"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090043', 'CMOS 模拟电路基础', '["模拟电路原理"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090044', '器件版图绘制', '["MOS管版图"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('SK090045', '对称与匹配版图技术', '["共质心布局"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('SK090046', '保护环与闩锁防护', '["防闩锁设计"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('SK090047', '电源地线规划', '["电源网络规划"]', 'SKILL', NULL, '["JC-14B93KPP8Q","JC-1A7025NM0G"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('SK090048', '噪声隔离版图设计', '["版图屏蔽隔离"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('SK090049', 'ESD 器件版图', '["静电防护版图"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'MINED', 'SK090042', 4, 2, '[991000016]'),
  ('SK090050', '电感与无源器件版图', '["射频无源版图"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('SK090051', '混合信号布局规划', '["数模混合布局"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('SK090052', '顶层集成与模块拼版', '["版图拼版"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('SK090053', '工艺库与 PDK 应用', '["PDK工艺设计包"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('MED090054', '版图设计规则检查', '["DRC检查"]', 'METHOD', NULL, '["JC-14B93KPP8Q","JC-1A7025NM0G"]', 'MINED', 'SK090042', 4, 2, '[991000010]'),
  ('MED090055', '版图原理图一致性检查', '["LVS检查"]', 'METHOD', NULL, '["JC-14B93KPP8Q","JC-1A7025NM0G"]', 'MINED', 'SK090042', 4, 2, '[991000010]'),
  ('MED090056', '寄生参数提取', '["PEX提取"]', 'METHOD', NULL, '["JC-14B93KPP8Q","JC-1A7025NM0G"]', 'MINED', 'SK090042', 4, 2, '[991000008]'),
  ('SK090057', '光刻友好版图设计', '["DFM可制造性设计"]', 'SKILL', NULL, '["JC-14B93KPP8Q","JC-1413T9A4DH"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('MED090058', '版图后仿真协作', '["后仿真支持"]', 'METHOD', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('MED090059', '版图验证签核流程', '["版图签核"]', 'METHOD', NULL, '["JC-14B93KPP8Q","JC-1A7025NM0G"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('TOL090060', 'Virtuoso 版图工具', '["版图编辑工具"]', 'TOOL', NULL, '["JC-14B93KPP8Q"]', 'MINED', 'SK090042', 4, 2, '[991000008]'),
  ('MED090061', '模拟版图评审与优化', '[]', 'METHOD', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('EXP090062', '模拟版图交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 3 款以上芯片的版图设计并通过签核"}', '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090222', '掩模版管理', '["光罩管理"]', 'SKILL', NULL, '["JC-14B93KPP8Q","JC-1413T9A4DH"]', 'LLM_GEN', 'SK090002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090042 模拟版图设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090043 CMOS 模拟电路基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090044 器件版图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090045 对称与匹配版图技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090046 保护环与闩锁防护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090047 电源地线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090048 噪声隔离版图设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090050 电感与无源器件版图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090051 混合信号布局规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090052 顶层集成与模块拼版 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090053 工艺库与 PDK 应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090057 光刻友好版图设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090058 版图后仿真协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090059 版图验证签核流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090061 模拟版图评审与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090062 模拟版图交付经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090222 掩模版管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 芯片物理设计工程师（职位码: JC-1A7025NM0G）| 2026-11-29 | 编码区间 SK090063~EXP090079 | 来源清单 [991000009] Synopsys SolvNetPlus 技术文档 | Synopsys | https://solvnetplus.synopsys.com/ [991000010] Siemens EDA Calibre 与 Tessent 资源 | Siemens EDA | https://eda.sw.siemens.com/ [991000008] Cadence 支持文档门户 | Cadence | https://support.cadence.com/ | 覆盖: 26条(新17+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090063', '物理实现流程管理', '["后端设计流程"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090064', '布局规划', '["floorplan规划"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('SK090065', '时钟树综合', '["CTS时钟树"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('SK090066', '布局布线', '["PnR自动布线"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'MINED', 'SK090063', 4, 2, '[991000008]'),
  ('SK090067', '时序收敛优化', '["时序违例修复"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('MED090068', '拥塞分析与优化', '["布线拥塞优化"]', 'METHOD', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('SK090069', 'IR压降与电迁移分析', '["EM/IR分析"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('SK090070', '多电压域物理实现', '["多电源域设计"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('MED090071', '可测性物理实现', '["扫描链物理实现"]', 'METHOD', NULL, '["JC-1A7025NM0G","JC-2EGZOAG443"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('SK090072', '工艺库与 LEF/DEF 应用', '["LEF/DEF库"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('TOL090073', '后端布局布线工具', '["PnR工具"]', 'TOOL', NULL, '["JC-1A7025NM0G"]', 'MINED', 'SK090063', 4, 2, '[991000008]'),
  ('SK090074', '天线效应修复', '["antenna修复"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('SK090075', 'ECO 工程变更订单', '["ECO修改"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('MED090076', '芯片面积与良率优化', '[]', 'METHOD', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('SK090077', '芯片封装协同设计', '["封装协同设计"]', 'SKILL', NULL, '["JC-1A7025NM0G","JC-162R8PF7N"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('MED090078', '版图数据交付', '["GDSII交付"]', 'METHOD', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('EXP090079', '物理设计签核经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责至少一颗芯片的后端实现并完成签核交付"}', '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090063 物理实现流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090064 布局规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090065 时钟树综合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090067 时序收敛优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090068 拥塞分析与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090069 IR压降与电迁移分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090070 多电压域物理实现 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090071 可测性物理实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090072 工艺库与 LEF/DEF 应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090074 天线效应修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090075 ECO 工程变更订单 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090076 芯片面积与良率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090077 芯片封装协同设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090078 版图数据交付 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090079 物理设计签核经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 芯片DFT工程师（职位码: JC-2EGZOAG443）| 2026-11-29 | 编码区间 SK090080~MED090116 | 来源清单 [991000010] Siemens EDA Calibre 与 Tessent 资源 | Siemens EDA | https://eda.sw.siemens.com/ [991000006] IEEE Xplore 数字文献库 | IEEE | https://ieeexplore.ieee.org/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090080', '可测性设计 DFT', '["测试性设计"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090081', '扫描链插入', '["scan插入"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('SK090082', 'ATPG 自动测试图形生成', '["测试向量生成"]', 'SKILL', NULL, '["JC-2EGZOAG443","JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'MINED', 'SK090080', 4, 2, '[991000010]'),
  ('SK090083', '内建自测试 BIST', '["BIST设计"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090084', '存储器内建自测 MBIST', '["MBIST设计"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090083', 4, 2, NULL),
  ('SK090085', '边界扫描测试', '["JTAG边界扫描","IEEE1500"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'MINED', 'SK090080', 4, 2, '[991000006]'),
  ('MED090086', '测试覆盖率分析', '["测试覆盖率评估"]', 'METHOD', NULL, '["JC-2EGZOAG443","JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('MED090087', '扫描规则检查', '["DFT规则检查"]', 'METHOD', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('MED090088', '测试压缩与时长优化', '["测试数据压缩"]', 'METHOD', NULL, '["JC-2EGZOAG443","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('SK090089', '缺陷模型与故障建模', '["故障模型"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('SK090090', 'At-speed 高速测试', '["高速扫描测试"]', 'SKILL', NULL, '["JC-2EGZOAG443","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('SK090091', '存储器冗余修复设计', '["memory repair设计"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('TOL090092', 'DFT 工具链应用', '["DFT工具"]', 'TOOL', NULL, '["JC-2EGZOAG443"]', 'MINED', 'SK090080', 4, 2, '[991000010]'),
  ('MED090093', 'DFT 架构评审', '[]', 'METHOD', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('MED090094', '良率学习支持', '["良率提升支持"]', 'METHOD', NULL, '["JC-2EGZOAG443","JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('MED090095', '可控性与可观测性分析', '["可控可观测设计"]', 'METHOD', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('MED090096', '测试功耗评估', '[]', 'METHOD', NULL, '["JC-2EGZOAG443","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('EXP090097', 'DFT 流片交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成至少一次流片项目的 DFT 全流程交付"}', '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('MED090116', '测试规格制定', '["测试规格书"]', 'METHOD', NULL, '["JC-2EGZOAG443","JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090080 可测性设计 DFT | LLM_GEN 待人工补充来源
-- [REVIEW] SK090081 扫描链插入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090083 内建自测试 BIST | LLM_GEN 待人工补充来源
-- [REVIEW] SK090084 存储器内建自测 MBIST | LLM_GEN 待人工补充来源
-- [REVIEW] MED090086 测试覆盖率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090087 扫描规则检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090088 测试压缩与时长优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090089 缺陷模型与故障建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090090 At-speed 高速测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090091 存储器冗余修复设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090093 DFT 架构评审 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090094 良率学习支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090095 可控性与可观测性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090096 测试功耗评估 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090097 DFT 流片交付经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090116 测试规格制定 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 FPGA原型验证工程师（职位码: JC-234N4CUNZR）| 2026-11-29 | 编码区间 SK090099~EXP090114 | 来源清单 [991000006] IEEE Xplore 数字文献库 | IEEE | https://ieeexplore.ieee.org/ [991000009] Synopsys SolvNetPlus 技术文档 | Synopsys | https://solvnetplus.synopsys.com/ [991000017] AMD(Xilinx) FPGA 自适应计算文档 | AMD | https://docs.amd.com/ | 覆盖: 21条(新16+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090099', 'FPGA 开发流程', '["FPGA设计流程"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'MINED', 'SK090098', 4, 2, '[991000017]'),
  ('SK090100', '设计分割与切分', '["原型分割"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('SK090101', 'FPGA 时序约束与收敛', '["FPGA时序收敛"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('MED090102', 'FPGA 资源占用优化', '["LUT/BRAM优化"]', 'METHOD', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('MED090103', '在线逻辑分析调试', '["ILA调试"]', 'METHOD', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('SK090104', 'FPGA 时钟复位架构', '[]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('SK090105', '高速接口原型实现', '["PCIe原型","以太网原型"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('TOL090106', 'FPGA 综合实现工具', '["FPGA工具链"]', 'TOOL', NULL, '["JC-234N4CUNZR"]', 'MINED', 'SK090098', 4, 2, '[991000017]'),
  ('MED090107', '原型与硅前联合调试', '[]', 'METHOD', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('SK090108', '原型系统板级搭建', '["原型板搭建"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('SK090109', 'HDL 代码移植', '["代码可综合改造"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('MED090110', '原型性能瓶颈分析', '["原型性能测量"]', 'METHOD', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('MED090111', 'FPGA 功耗测量优化', '[]', 'METHOD', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('SK090112', '多FPGA互联调试', '["多片分割联调"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('MED090113', '原型平台环境管理', '["原型机房管理"]', 'METHOD', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('EXP090114', 'FPGA 原型交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成至少一个 SoC 级设计的 FPGA 原型系统搭建与交付"}', '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090100 设计分割与切分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090101 FPGA 时序约束与收敛 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090102 FPGA 资源占用优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090103 在线逻辑分析调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090104 FPGA 时钟复位架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090105 高速接口原型实现 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090107 原型与硅前联合调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090108 原型系统板级搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090109 HDL 代码移植 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090110 原型性能瓶颈分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090111 FPGA 功耗测量优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090112 多FPGA互联调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090113 原型平台环境管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090114 FPGA 原型交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 IC测试工程师（职位码: JC-15RI53Z5WM）| 2026-11-29 | 编码区间 SK090115~SK090283 | 来源清单 [991000010] Siemens EDA Calibre 与 Tessent 资源 | Siemens EDA | https://eda.sw.siemens.com/ [991000014] ATE 测试系统技术资料 | Advantest | https://www.advantest.com/ [991000015] ATE 测试系统技术资料 | Teradyne | https://www.teradyne.com/ [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ | 覆盖: 26条(新21+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090115', '芯片测试方案设计', '["测试方案制定"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('SK090117', 'ATE 测试程序开发', '["ATE程序开发"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'MINED', 'SK090004', 3, 2, '[991000014]'),
  ('SK090118', '直流参数测试', '["DC参数测试"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('SK090119', '交流参数测试', '["AC参数测试"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('SK090120', '功能测试开发', '["功能向量测试"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('SK090121', '晶圆测试 CP', '["CP测试","针测"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('SK090122', '成品测试 FT', '["FT测试","终测"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('TOL090123', '测试机台应用', '["ATE机台"]', 'TOOL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'MINED', 'SK090117', 4, 2, '[991000015]'),
  ('MED090124', '探针卡选型与管理', '[]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('SK090125', 'ESD 与闩锁测试', '["ESD/LU测试"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'MINED', 'SK090117', 4, 2, '[991000016]'),
  ('SK090126', '老化测试管理', '["burn-in管理"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('MED090127', '测试量产导入', '["测试移交量产"]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('MED090128', '测试程序调试与优化', '[]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('SK090129', '良率分析与提升', '["测试良率改善"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('MED090130', '测试数据分析', '["测试dat分析"]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN","JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('MED090131', '测试数据管理', '[]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('MED090132', '机台相关性分析', '["correlation分析"]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('SK090133', '系统级测试 SLT', '["系统级测试"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('EXP090139', '测试工程实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过至少一个芯片产品的量产测试导入"}', '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('MED090185', 'SPC 统计过程控制', '["统计制程管制"]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN","JC-1BLM7TOUWQ"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('SK090283', '车规认证知识', '["AEC-Q认证"]', 'SKILL', NULL, '["JC-17WAWH4BQZ","JC-15RI53Z5WM"]', 'LLM_GEN', 'SK090005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090115 芯片测试方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090118 直流参数测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090119 交流参数测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090120 功能测试开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090121 晶圆测试 CP | LLM_GEN 待人工补充来源
-- [REVIEW] SK090122 成品测试 FT | LLM_GEN 待人工补充来源
-- [REVIEW] MED090124 探针卡选型与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090126 老化测试管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090127 测试量产导入 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090128 测试程序调试与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090129 良率分析与提升 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090130 测试数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090131 测试数据管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090132 机台相关性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090133 系统级测试 SLT | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090139 测试工程实战经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090185 SPC 统计过程控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090283 车规认证知识 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 ATE测试工程师（职位码: JC-1B9DZNE2WN）| 2026-11-29 | 编码区间 MED090134~TOL090138 | 来源清单 [991000010] Siemens EDA Calibre 与 Tessent 资源 | Siemens EDA | https://eda.sw.siemens.com/ [991000014] ATE 测试系统技术资料 | Advantest | https://www.advantest.com/ [991000015] ATE 测试系统技术资料 | Teradyne | https://www.teradyne.com/ [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ | 覆盖: 32条(新5+复用27) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED090134', '测试系统硬件调试', '[]', 'METHOD', NULL, '["JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('MED090135', '测试板卡设计与验证', '["负载板设计"]', 'METHOD', NULL, '["JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('MED090136', '分选机与探针台协作', '["handler/prober协作"]', 'METHOD', NULL, '["JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),
  ('MED090137', '测试产能规划', '[]', 'METHOD', NULL, '["JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('TOL090138', '测试软件开发', '["测试程序语言"]', 'TOOL', NULL, '["JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL);
COMMIT;
-- [REVIEW] MED090134 测试系统硬件调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090135 测试板卡设计与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090136 分选机与探针台协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090137 测试产能规划 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL090138 测试软件开发 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 先进封装工艺工程师（职位码: JC-162R8PF7N）| 2026-11-29 | 编码区间 SK090140~MED090191 | 来源清单 [991000018] 引线键合与封装互联技术资料 | Kulicke & Soffa | https://www.kns.com/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090140', '先进封装工艺', '["先进封装技术"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('SK090141', '晶圆级封装', '["WLP封装"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090142', '凸点工艺', '["bumping工艺"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090143', '再布线工艺', '["RDL布线"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090144', '硅通孔工艺', '["TSV工艺"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090145', '2.5D/3D 封装集成', '["三维封装"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090146', '扇出型封装', '["fan-out封装"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090147', '倒装焊工艺', '["flip-chip工艺"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090148', '引线键合工艺', '["wire bonding工艺"]', 'SKILL', NULL, '["JC-162R8PF7N","JC-13JLNOMM0R"]', 'MINED', 'SK090140', 4, 2, '[991000018]'),
  ('SK090149', '底部填充工艺', '["underfill工艺"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090150', '混合键合工艺', '["hybrid bonding"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('MED090151', '封装材料选择', '[]', 'METHOD', NULL, '["JC-162R8PF7N","JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090152', '封装基板工艺', '["封装载板工艺"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('MED090153', '封装可靠性测试', '["封装可靠性验证"]', 'METHOD', NULL, '["JC-162R8PF7N","JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('MED090154', '封装良率分析', '[]', 'METHOD', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('SK090155', '热管理与封装散热', '["封装散热设计"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('EXP090156', '先进封装导入经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过至少一项先进封装工艺的量产导入"}', '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('MED090184', '实验设计 DOE', '["DOE实验设计"]', 'METHOD', NULL, '["JC-162R8PF7N","JC-1BLM7TOUWQ","JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090191', '洁净室规范作业', '["无尘室作业"]', 'METHOD', NULL, '["JC-162R8PF7N","JC-13JLNOMM0R","JC-1BLM7TOUWQ"]', 'LLM_GEN', 'SK090003', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090140 先进封装工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090141 晶圆级封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090142 凸点工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090143 再布线工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090144 硅通孔工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090145 2.5D/3D 封装集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090146 扇出型封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090147 倒装焊工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090149 底部填充工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090150 混合键合工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090151 封装材料选择 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090152 封装基板工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090153 封装可靠性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090154 封装良率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090155 热管理与封装散热 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090156 先进封装导入经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090184 实验设计 DOE | LLM_GEN 待人工补充来源
-- [REVIEW] MED090191 洁净室规范作业 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 封装设备工程师（职位码: JC-13JLNOMM0R）| 2026-11-29 | 编码区间 SK090157~EXP090174 | 来源清单 [991000018] 引线键合与封装互联技术资料 | Kulicke & Soffa | https://www.kns.com/ | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090157', '封装设备维护管理', '["封装设备管理"]', 'SKILL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('TOL090158', '固晶机操作与维护', '[]', 'TOOL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('TOL090159', '焊线机操作与维护', '[]', 'TOOL', NULL, '["JC-13JLNOMM0R"]', 'MINED', 'SK090157', 4, 2, '[991000018]'),
  ('TOL090160', '塑封设备与工艺', '[]', 'TOOL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('TOL090161', '切割与减薄设备', '["dicing/grinding设备"]', 'TOOL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('TOL090162', '电镀设备管理', '[]', 'TOOL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('MED090163', '设备点检与故障排除', '[]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('MED090164', '设备备件管理', '[]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('MED090165', '设备预防性维护', '["PM计划维护"]', 'METHOD', NULL, '["JC-13JLNOMM0R","JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('MED090166', '设备稼动率提升', '["OEE提升"]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('SK090167', '精密机械调试', '[]', 'SKILL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('SK090168', '视觉对位系统调试', '[]', 'SKILL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('MED090169', '设备参数优化', '[]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('MED090170', '产线自动化联机', '["设备联机自动化"]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('MED090171', '设备安全操作规范', '[]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('MED090172', '设备改造与升级', '[]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('MED090173', '新设备导入验收', '["设备验收"]', 'METHOD', NULL, '["JC-13JLNOMM0R","JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('EXP090174', '封装设备管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责封装产线设备管理 1 年以上并完成过新设备导入"}', '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090004', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090157 封装设备维护管理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL090158 固晶机操作与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL090160 塑封设备与工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL090161 切割与减薄设备 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL090162 电镀设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090163 设备点检与故障排除 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090164 设备备件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090165 设备预防性维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090166 设备稼动率提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090167 精密机械调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090168 视觉对位系统调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090169 设备参数优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090170 产线自动化联机 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090171 设备安全操作规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090172 设备改造与升级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090173 新设备导入验收 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090174 封装设备管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 晶圆工艺工程师（职位码: JC-1BLM7TOUWQ）| 2026-11-29 | 编码区间 SK090175~SK090217 | 来源清单 [991000013] 薄膜沉积技术资料 | Applied Materials | https://www.appliedmaterials.com/ [991000012] 刻蚀与薄膜技术资料 | Lam Research | https://www.lamresearch.com/ [991000011] 光刻原理技术资料 | ASML | https://www.asml.com/technology/lithography-principles | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090175', '晶圆制造工艺', '["晶圆厂工艺"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('SK090176', 'CMOS 工艺流程', '["CMOS工艺集成"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090175', 4, 2, NULL),
  ('SK090177', '氧化工艺', '[]', 'SKILL', NULL, '["JC-1BLM7TOUWQ"]', 'LLM_GEN', 'SK090175', 4, 2, NULL),
  ('SK090178', '离子注入工艺', '["掺杂工艺"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ"]', 'LLM_GEN', 'SK090175', 4, 2, NULL),
  ('SK090179', '化学机械抛光', '["CMP抛光"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ"]', 'LLM_GEN', 'SK090175', 4, 2, NULL),
  ('SK090180', '清洗工艺', '["wafer清洗"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ"]', 'LLM_GEN', 'SK090175', 4, 2, NULL),
  ('SK090181', '硅片与衬底材料知识', '["衬底材料"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090182', '工艺参数调试', '["工艺调机"]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090183', '工艺窗口评估', '["工艺窗口"]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090186', '晶圆良率分析', '[]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090187', '缺陷检测与分析', '["wafer缺陷分析"]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090188', '新工艺导入验证', '[]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090189', '跨部门工艺协作', '[]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090190', '工艺安全与化学品管理', '["化学品安全"]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090192', '晶圆量测技术', '["metrology量测"]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1413T9A4DH"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('EXP090193', '晶圆工艺实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在晶圆厂一线工艺岗位连续工作 1 年以上"}', '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('SK090194', '薄膜沉积工艺', '["薄膜工艺"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1CYERR1DDO"]', 'MINED', 'SK090003', 3, 2, '[991000013]'),
  ('SK090207', '刻蚀工艺', '["etch工艺"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1RS4XLX0G7","JC-1CYERR1DDO"]', 'MINED', 'SK090003', 3, 2, '[991000012]'),
  ('SK090217', '光刻工艺', '["litho工艺"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1413T9A4DH","JC-1CYERR1DDO"]', 'MINED', 'SK090003', 3, 2, '[991000011]');
COMMIT;
-- [REVIEW] SK090175 晶圆制造工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090176 CMOS 工艺流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090177 氧化工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090178 离子注入工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090179 化学机械抛光 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090180 清洗工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090181 硅片与衬底材料知识 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090182 工艺参数调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090183 工艺窗口评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090186 晶圆良率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090187 缺陷检测与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090188 新工艺导入验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090189 跨部门工艺协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090190 工艺安全与化学品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090192 晶圆量测技术 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090193 晶圆工艺实战经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 CVD工艺工程师（职位码: JC-1XNFMN4JAP）| 2026-11-29 | 编码区间 SK090195~TOL090206 | 来源清单 [991000013] 薄膜沉积技术资料 | Applied Materials | https://www.appliedmaterials.com/ [991000012] 刻蚀与薄膜技术资料 | Lam Research | https://www.lamresearch.com/ | 覆盖: 26条(新12+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090195', '化学气相沉积', '["CVD工艺","PECVD"]', 'SKILL', NULL, '["JC-1XNFMN4JAP"]', 'MINED', 'SK090194', 4, 2, '[991000013]'),
  ('SK090196', '物理气相沉积', '["PVD溅射"]', 'SKILL', NULL, '["JC-1XNFMN4JAP"]', 'MINED', 'SK090194', 4, 2, '[991000013]'),
  ('SK090197', '原子层沉积', '["ALD工艺"]', 'SKILL', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),
  ('SK090198', '外延生长工艺', '["EPI外延"]', 'SKILL', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),
  ('MED090199', '沉积速率与均匀性控制', '[]', 'METHOD', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),
  ('MED090200', '薄膜性能表征', '["薄膜应力与台阶覆盖"]', 'METHOD', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),
  ('MED090201', '前驱体与气体管理', '[]', 'METHOD', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),
  ('MED090202', '真空系统维护', '[]', 'METHOD', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),
  ('MED090203', '颗粒与缺陷控制', '[]', 'METHOD', NULL, '["JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090204', '工艺配方开发', '["recipe开发"]', 'METHOD', NULL, '["JC-1XNFMN4JAP","JC-1RS4XLX0G7","JC-1413T9A4DH"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090205', '沉积材料体系选择', '[]', 'METHOD', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),
  ('TOL090206', 'CVD 设备操作与维护', '[]', 'TOOL', NULL, '["JC-1XNFMN4JAP"]', 'MINED', 'SK090194', 4, 2, '[991000012]');
COMMIT;
-- [REVIEW] SK090197 原子层沉积 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090198 外延生长工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090199 沉积速率与均匀性控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090200 薄膜性能表征 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090201 前驱体与气体管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090202 真空系统维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090203 颗粒与缺陷控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090204 工艺配方开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090205 沉积材料体系选择 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 刻蚀工艺工程师（职位码: JC-1RS4XLX0G7）| 2026-11-29 | 编码区间 SK090208~TOL090216 | 来源清单 [991000012] 刻蚀与薄膜技术资料 | Lam Research | https://www.lamresearch.com/ | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090208', '干法刻蚀', '["等离子刻蚀"]', 'SKILL', NULL, '["JC-1RS4XLX0G7"]', 'MINED', 'SK090207', 4, 2, '[991000012]'),
  ('SK090209', '湿法清洗刻蚀', '["湿法刻蚀"]', 'SKILL', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),
  ('SK090210', '等离子体物理基础', '[]', 'SKILL', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),
  ('MED090211', '刻蚀选择比控制', '[]', 'METHOD', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),
  ('MED090212', '刻蚀速率与均匀性控制', '[]', 'METHOD', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),
  ('SK090213', '刻蚀形貌控制', '["侧壁形貌控制"]', 'SKILL', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),
  ('SK090214', '高深宽比刻蚀', '["深孔刻蚀"]', 'SKILL', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),
  ('MED090215', '等离子体损伤评估', '[]', 'METHOD', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),
  ('TOL090216', '刻蚀设备操作与维护', '[]', 'TOOL', NULL, '["JC-1RS4XLX0G7"]', 'MINED', 'SK090207', 4, 2, '[991000012]');
COMMIT;
-- [REVIEW] SK090209 湿法清洗刻蚀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090210 等离子体物理基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090211 刻蚀选择比控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090212 刻蚀速率与均匀性控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090213 刻蚀形貌控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090214 高深宽比刻蚀 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090215 等离子体损伤评估 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 光刻工程师（职位码: JC-1413T9A4DH）| 2026-11-29 | 编码区间 SK090218~MED090226 | 来源清单 [991000011] 光刻原理技术资料 | ASML | https://www.asml.com/technology/lithography-principles | 覆盖: 23条(新8+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090218', '光刻胶与涂胶显影', '["涂胶显影工艺"]', 'SKILL', NULL, '["JC-1413T9A4DH","JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090217', 4, 2, NULL),
  ('SK090219', '曝光与光学邻近校正', '["OPC校正"]', 'SKILL', NULL, '["JC-1413T9A4DH"]', 'MINED', 'SK090217', 4, 2, '[991000011]'),
  ('SK090220', '浸没式光刻', '["浸没曝光"]', 'SKILL', NULL, '["JC-1413T9A4DH"]', 'LLM_GEN', 'SK090217', 4, 2, NULL),
  ('SK090221', 'EUV 工艺基础', '["极紫外光刻"]', 'SKILL', NULL, '["JC-1413T9A4DH"]', 'MINED', 'SK090217', 4, 2, '[991000011]'),
  ('MED090223', '对准与套刻精度控制', '["套刻精度"]', 'METHOD', NULL, '["JC-1413T9A4DH"]', 'LLM_GEN', 'SK090217', 4, 2, NULL),
  ('MED090224', '显影工艺控制', '[]', 'METHOD', NULL, '["JC-1413T9A4DH"]', 'LLM_GEN', 'SK090217', 4, 2, NULL),
  ('TOL090225', '光刻机操作与维护', '[]', 'TOOL', NULL, '["JC-1413T9A4DH"]', 'MINED', 'SK090217', 4, 2, '[991000011]'),
  ('MED090226', '光刻仿真', '["litho仿真"]', 'METHOD', NULL, '["JC-1413T9A4DH"]', 'LLM_GEN', 'SK090217', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK090218 光刻胶与涂胶显影 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090220 浸没式光刻 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090223 对准与套刻精度控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090224 显影工艺控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090226 光刻仿真 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 半导体工艺整合工程师（职位码: JC-1CYERR1DDO）| 2026-11-29 | 编码区间 SK090227~EXP090235 | 来源清单 [991000013] 薄膜沉积技术资料 | Applied Materials | https://www.appliedmaterials.com/ [991000012] 刻蚀与薄膜技术资料 | Lam Research | https://www.lamresearch.com/ [991000011] 光刻原理技术资料 | ASML | https://www.asml.com/technology/lithography-principles | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090227', '工艺整合', '["PIE工艺集成"]', 'SKILL', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090228', '良率提升项目主导', '["良率改善项目"]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090227', 4, 2, NULL),
  ('MED090229', '新产品导入协作', '["NTO协作"]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090227', 4, 2, NULL),
  ('MED090230', '试产支持', '["试生产线支持"]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090227', 4, 2, NULL),
  ('MED090231', '工艺规格书编写', '["工艺规范文档"]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090227', 4, 2, NULL),
  ('MED090232', '缺陷密度分析', '[]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090227', 4, 2, NULL),
  ('MED090233', '工艺数据分析', '[]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090234', '量产异常处理', '["生产异常响应"]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('EXP090235', '工艺整合实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过至少一个技术节点的工艺整合或良率提升专项"}', '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090227 工艺整合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090228 良率提升项目主导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090229 新产品导入协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090230 试产支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090231 工艺规格书编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090232 缺陷密度分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090233 工艺数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090234 量产异常处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090235 工艺整合实战经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 半导体材料研发工程师/专家（职位码: JC-150ZP2ZKFN）| 2026-11-29 | 编码区间 SK090236~MED090282 | 来源清单 [991000003] IEEE 国际器件与系统路线图 IRDS | IEEE | https://irds.ieee.org/ | 覆盖: 23条(新19+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090236', '半导体材料研发', '["材料研发"]', 'SKILL', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('SK090237', '化合物半导体材料', '["GaN/SiC材料"]', 'SKILL', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090238', '材料表征分析', '["XRD/SEM/TEM表征"]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('SK090239', '材料合成与提纯', '[]', 'SKILL', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090240', '新材料配方开发', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090241', '材料可靠性评估', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090242', '实验室安全管理', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090243', '文献调研与专利分析', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN","JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090244', '实验数据处理', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090245', '纯度与杂质控制', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090246', '供应商材料评估', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090247', '材料成本分析', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090248', '中试放大', '["量产工艺放大"]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090249', '产学研协作', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090250', '技术路线规划', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN","JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('SK090251', '晶体生长工艺', '["直拉法CZ生长"]', 'SKILL', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('SK090252', '光刻胶材料评估', '[]', 'SKILL', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('EXP090253', '材料研发项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过至少一项新材料的实验室到中试开发"}', '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090282', '技术趋势跟踪', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN","JC-17WAWH4BQZ"]', 'MINED', 'SK090005', 3, 2, '[991000003]');
COMMIT;
-- [REVIEW] SK090236 半导体材料研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090237 化合物半导体材料 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090238 材料表征分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090239 材料合成与提纯 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090240 新材料配方开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090241 材料可靠性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090242 实验室安全管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090243 文献调研与专利分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090244 实验数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090245 纯度与杂质控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090246 供应商材料评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090247 材料成本分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090248 中试放大 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090249 产学研协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090250 技术路线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090251 晶体生长工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090252 光刻胶材料评估 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090253 材料研发项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 现场应用工程师（职位码: JC-2H9F9EJ9GN）| 2026-11-29 | 编码区间 SK090254~EXP090272 | 来源清单 | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090254', '现场应用支持', '["FAE技术支持"]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('SK090255', '芯片规格书解读', '["datasheet解读"]', 'SKILL', NULL, '["JC-2H9F9EJ9GN","JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('MED090256', '参考设计应用', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('MED090257', '方案设计与推荐', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('SK090258', '硬件调试支持', '["客户板级调试支持"]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('SK090259', '驱动与固件支持', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('SK090260', '疑难问题分析定位', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('MED090261', '客户培训与宣讲', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('MED090262', '技术文档撰写', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('MED090263', '应用笔记编写', '["设计指南编写"]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('MED090264', '产品问题反馈闭环', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('SK090265', '电源管理芯片应用', '["PMIC应用"]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('SK090266', '信号链应用设计', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('SK090267', 'MCU 应用开发支持', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('MED090268', 'PCB 应用布局建议', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('SK090269', '售前技术支持', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('MED090270', '展会与技术交流支持', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('MED090271', '客户评估板测试', '["样机评审支持"]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('EXP090272', 'FAE 客户实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立支持过 3 家以上客户端的方案导入"}', '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090254 现场应用支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090255 芯片规格书解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090256 参考设计应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090257 方案设计与推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090258 硬件调试支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090259 驱动与固件支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090260 疑难问题分析定位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090261 客户培训与宣讲 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090262 技术文档撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090263 应用笔记编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090264 产品问题反馈闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090265 电源管理芯片应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090266 信号链应用设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090267 MCU 应用开发支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090268 PCB 应用布局建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090269 售前技术支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090270 展会与技术交流支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090271 客户评估板测试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090272 FAE 客户实战经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 芯片产品经理（职位码: JC-17WAWH4BQZ）| 2026-11-29 | 编码区间 SK090273~EXP090286 | 来源清单 [991000003] IEEE 国际器件与系统路线图 IRDS | IEEE | https://irds.ieee.org/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090273', '芯片产品规划', '["产品定义"]', 'SKILL', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('MED090275', '产品路线图管理', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090273', 4, 2, NULL),
  ('MED090276', '定价与商业模式', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090273', 4, 2, NULL),
  ('MED090277', '供应链与产能协调', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ","JC-178U5PZW3M"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('MED090278', '成本与毛利分析', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ","JC-178U5PZW3M"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('MED090279', '产品发布与推广', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090273', 4, 2, NULL),
  ('MED090280', '样品与量产节奏管理', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ","JC-178U5PZW3M"]', 'LLM_GEN', 'SK090273', 4, 2, NULL),
  ('MED090281', '产品跨部门协同', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('MED090284', '进出口合规知识', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ","JC-178U5PZW3M"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('MED090285', '应用市场洞察', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090273', 4, 2, NULL),
  ('EXP090286', '芯片产品管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整主导过至少一款芯片产品从定义到量产"}', '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090273 芯片产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090275 产品路线图管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090276 定价与商业模式 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090277 供应链与产能协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090278 成本与毛利分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090279 产品发布与推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090280 样品与量产节奏管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090281 产品跨部门协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090284 进出口合规知识 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090285 应用市场洞察 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090286 芯片产品管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 芯片主计划工程师（职位码: JC-178U5PZW3M）| 2026-11-29 | 编码区间 SK090287~EXP090303 | 来源清单 | 覆盖: 24条(新17+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090287', '芯片主计划管理', '["主生产计划"]', 'SKILL', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('MED090288', '产能规划与负荷分析', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090289', '生产排程', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090290', '晶圆代工协调', '["代工厂订单管理"]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('SK090291', '交期管理', '["交付周期管理"]', 'SKILL', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('SK090292', '物料需求计划', '["MRP管理"]', 'SKILL', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090293', '紧急插单处理', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090294', '产能瓶颈分析', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090295', '投片计划管理', '["wafer投片计划"]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090296', '封测厂协调', '["封测排产"]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090297', '需求预测', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090298', '供应风险预案', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090299', '出货物流协调', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090300', '客户订单评审', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090301', '主计划会议组织', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090302', '关键绩效指标跟踪', '["KPI跟踪"]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('EXP090303', '供应链计划实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立运作芯片产品主计划 1 年以上"}', '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090287 芯片主计划管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090288 产能规划与负荷分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090289 生产排程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090290 晶圆代工协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090291 交期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090292 物料需求计划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090293 紧急插单处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090294 产能瓶颈分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090295 投片计划管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090296 封测厂协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090297 需求预测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090298 供应风险预案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090299 出货物流协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090300 客户订单评审 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090301 主计划会议组织 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090302 关键绩效指标跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090303 供应链计划实战经验 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100002] BOSS-020 半导体·芯片 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-020_半导体·芯片.sql
-- BATCH: 行业 BOSS-020 半导体·芯片 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420017~EXP420035 | 来源清单 [998100002] | 覆盖: 19条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420017', '数字芯片前端设计经验', '["RTL设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上数字芯片 RTL 前端设计并量产"}', '["JC-16ISK0XS08"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),
  ('EXP420018', '数字芯片回归验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上数字芯片回归验证体系搭建"}', '["JC-18DC1I354A"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),
  ('EXP420019', '先进工艺版图适配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过 2 个以上先进工艺节点的模拟版图适配交付"}', '["JC-14B93KPP8Q"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),
  ('EXP420020', '低功耗物理设计经验', '["低功耗设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上芯片低功耗物理设计并签核"}', '["JC-1A7025NM0G"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),
  ('EXP420021', 'DFT 故障覆盖率调优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上芯片 DFT 故障覆盖率调优达标"}', '["JC-2EGZOAG443"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),
  ('EXP420022', 'FPGA 系统级联调经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过 2 个以上 FPGA 原型与整机系统级联调"}', '["JC-234N4CUNZR"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),
  ('EXP420023', '量产测试程序开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"开发过 3 款以上芯片量产测试程序并投产"}', '["JC-15RI53Z5WM"]', 'MINED', 'SK090004', 3, 2, '[998100002]'),
  ('EXP420024', 'ATE 量产爬坡经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上 ATE 量产爬坡并达成良率目标"}', '["JC-1B9DZNE2WN"]', 'MINED', 'SK090004', 3, 2, '[998100002]'),
  ('EXP420025', '先进封装良率提升经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上先进封装良率提升专项并达标"}', '["JC-162R8PF7N"]', 'MINED', 'SK090004', 3, 2, '[998100002]'),
  ('EXP420026', '封装设备保养经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 5 台以上封装设备的保养体系运行 1 年以上"}', '["JC-13JLNOMM0R"]', 'MINED', 'SK090004', 3, 2, '[998100002]'),
  ('EXP420027', '光刻工艺窗口调优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上光刻层工艺窗口调优并量产"}', '["JC-1413T9A4DH"]', 'MINED', 'SK090003', 3, 2, '[998100002]'),
  ('EXP420028', '刻蚀均匀性控制经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上刻蚀均匀性控制专项并达标"}', '["JC-1RS4XLX0G7"]', 'MINED', 'SK090003', 3, 2, '[998100002]'),
  ('EXP420029', 'CVD 薄膜沉积调优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 种以上 CVD 薄膜沉积工艺调优量产"}', '["JC-1XNFMN4JAP"]', 'MINED', 'SK090003', 3, 2, '[998100002]'),
  ('EXP420030', '晶圆良率分析经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上晶圆良率分析专项并闭环改善"}', '["JC-1BLM7TOUWQ"]', 'MINED', 'SK090003', 3, 2, '[998100002]'),
  ('EXP420031', '量产工艺切换经验', '["工艺转换经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 次以上新产品量产工艺切换导入"}', '["JC-1CYERR1DDO"]', 'MINED', 'SK090003', 3, 2, '[998100002]'),
  ('EXP420032', '半导体材料配方开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上半导体材料配方开发并验证通过"}', '["JC-150ZP2ZKFN"]', 'MINED', 'SK090003', 3, 2, '[998100002]'),
  ('EXP420033', '芯片客户方案导入经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支持 10 家以上客户完成芯片应用方案导入"}', '["JC-2H9F9EJ9GN"]', 'MINED', 'SK090005', 3, 2, '[998100002]'),
  ('EXP420034', '芯片生命周期管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理过 3 款以上芯片产品的生命周期与退市节奏"}', '["JC-17WAWH4BQZ"]', 'MINED', 'SK090005', 3, 2, '[998100002]'),
  ('EXP420035', '芯片产能协调经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 4 个季度以上芯片产能排配与协调"}', '["JC-178U5PZW3M"]', 'MINED', 'SK090005', 3, 2, '[998100002]');
COMMIT;
-- [REVIEW] EXP420017 数字芯片前端设计经验 待人工复核
-- [REVIEW] EXP420018 数字芯片回归验证经验 待人工复核
-- [REVIEW] EXP420019 先进工艺版图适配经验 待人工复核
-- [REVIEW] EXP420020 低功耗物理设计经验 待人工复核
-- [REVIEW] EXP420021 DFT 故障覆盖率调优经验 待人工复核
-- [REVIEW] EXP420022 FPGA 系统级联调经验 待人工复核
-- [REVIEW] EXP420023 量产测试程序开发经验 待人工复核
-- [REVIEW] EXP420024 ATE 量产爬坡经验 待人工复核
-- [REVIEW] EXP420025 先进封装良率提升经验 待人工复核
-- [REVIEW] EXP420026 封装设备保养经验 待人工复核
-- [REVIEW] EXP420027 光刻工艺窗口调优经验 待人工复核
-- [REVIEW] EXP420028 刻蚀均匀性控制经验 待人工复核
-- [REVIEW] EXP420029 CVD 薄膜沉积调优经验 待人工复核
-- [REVIEW] EXP420030 晶圆良率分析经验 待人工复核
-- [REVIEW] EXP420031 量产工艺切换经验 待人工复核
-- [REVIEW] EXP420032 半导体材料配方开发经验 待人工复核
-- [REVIEW] EXP420033 芯片客户方案导入经验 待人工复核
-- [REVIEW] EXP420034 芯片生命周期管理经验 待人工复核
-- [REVIEW] EXP420035 芯片产能协调经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-020 半导体·芯片 技能树 | 2026-11-29 | N5 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+

-- =============================================================

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK090001~SK090005 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK090002', '芯片设计与验证技能域', '[]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A","JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090001', 2, 2, NULL),
  ('SK090003', '晶圆制造技能域', '[]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090001', 2, 2, NULL),


  ('SK090005', '芯片产品与市场技能域', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN","JC-17WAWH4BQZ","JC-178U5PZW3M"]', 'LLM_GEN', 'SK090001', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK090002 芯片设计与验证技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090003 晶圆制造技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090004 封装测试技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090005 芯片产品与市场技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 数字IC工程师（职位码: JC-16ISK0XS08）| 2026-11-29 | 编码区间 SK090006~SK090274 | 来源清单 [991000006] IEEE Xplore 数字文献库 | IEEE | https://ieeexplore.ieee.org/ [991000009] Synopsys SolvNetPlus 技术文档 | Synopsys | https://solvnetplus.synopsys.com/ [991000005] JEDEC 固态技术协会标准 | JEDEC | https://www.jedec.org/ [991000007] UVM 与 SystemVerilog 标准 | Accellera | https://www.accellera.org/downloads/standards/uvm | 覆盖: 28条(新28+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090006', 'RTL 代码编写', '["RTL设计","逻辑设计"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),

  ('TOL090007', 'Verilog 硬件描述语言', '["Verilog"]', 'TOOL', NULL, '["JC-16ISK0XS08"]', 'MINED', 'SK090006', 4, 2, '[991000006]'),

  ('TOL090008', 'VHDL 硬件描述语言', '["VHDL"]', 'TOOL', NULL, '["JC-16ISK0XS08","JC-234N4CUNZR"]', 'MINED', 'SK090006', 4, 2, '[991000006]'),
  ('SK090009', '数字电路设计基础', '["数字逻辑设计"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),


  ('SK090011', '跨时钟域设计', '["CDC设计","时钟域 crossing"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090009', 4, 2, NULL),
  ('SK090012', '低功耗设计', '["功耗优化设计"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-1A7025NM0G"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),


  ('SK090014', '静态时序分析', '["STA分析","时序签核"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-1A7025NM0G"]', 'MINED', 'SK090013', 4, 2, '[991000009]'),
  ('TOL090015', '逻辑综合工具应用', '["综合工具"]', 'TOOL', NULL, '["JC-16ISK0XS08"]', 'MINED', 'SK090013', 4, 2, '[991000009]'),


  ('SK090017', 'IP 集成与复用', '["IP复用","模块集成"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090018', 'SoC 架构分析', '["片上系统架构"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),


  ('SK090020', '数字信号处理基础', '["DSP基础"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090021', '处理器架构基础', '["CPU架构","嵌入式处理器内核"]', 'SKILL', NULL, '["JC-16ISK0XS08"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),


  ('SK090023', '验证计划制定', '["验证策略制定"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A","JC-234N4CUNZR"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090024', 'UVM 验证方法学', '["UVM环境搭建"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A"]', 'MINED', 'SK090023', 4, 2, '[991000007]'),


  ('SK090026', 'SystemVerilog 断言', '["SVA断言"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A"]', 'MINED', 'SK090023', 4, 2, '[991000007]'),
  ('TOL090027', '仿真器应用', '["逻辑仿真工具"]', 'TOOL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A","JC-234N4CUNZR"]', 'MINED', 'SK090023', 4, 2, '[991000009]'),


  ('SK090029', '门级仿真与后仿', '["门级仿真"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-18DC1I354A","JC-1A7025NM0G"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),
  ('SK090039', '数字IC流片支持', '["流片支持","tapeout"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-1A7025NM0G"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),


  ('EXP090041', '芯片验证项目实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整参与至少一次流片全流程的设计或验证工作"}', '["JC-16ISK0XS08","JC-18DC1I354A"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090274', '产品规格定义', '["规格书制定"]', 'SKILL', NULL, '["JC-16ISK0XS08","JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090005', 3, 2, NULL);


-- [REVIEW] SK090006 RTL 代码编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090009 数字电路设计基础 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090011 跨时钟域设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090012 低功耗设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090017 IP 集成与复用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090018 SoC 架构分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090020 数字信号处理基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090021 处理器架构基础 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090025 功能覆盖率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090028 回归测试管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090039 数字IC流片支持 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090040 硅前硅后一致性调试 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090041 芯片验证项目实战经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090274 产品规格定义 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 数字芯片验证工程师（职位码: JC-18DC1I354A）| 2026-11-29 | 编码区间 SK090030~SK090098 | 来源清单 [991000007] UVM 与 SystemVerilog 标准 | Accellera | https://www.accellera.org/downloads/standards/uvm [991000009] Synopsys SolvNetPlus 技术文档 | Synopsys | https://solvnetplus.synopsys.com/ [991000008] Cadence 支持文档门户 | Cadence | https://support.cadence.com/ [991000017] AMD(Xilinx) FPGA 自适应计算文档 | AMD | https://docs.amd.com/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090030', '随机约束测试', '["随机化激励"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),

  ('MED090031', '参考模型比对', '["C模型比对"]', 'METHOD', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),

  ('SK090032', '形式验证', '["形式化等价检查"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'MINED', 'SK090023', 4, 2, '[991000009]'),

  ('SK090033', '硬件仿真加速', '["硬件仿真器","emulation"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'MINED', 'SK090023', 4, 2, '[991000008]'),

  ('SK090034', '低功耗验证', '["UPF验证"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),

  ('SK090035', '安全机制验证', '[]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),

  ('SK090036', '硅后验证', '["硅后测试验证"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),

  ('SK090037', '验证环境搭建', '["测试平台搭建"]', 'SKILL', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),

  ('MED090038', '验证文档撰写', '[]', 'METHOD', NULL, '["JC-18DC1I354A"]', 'LLM_GEN', 'SK090023', 4, 2, NULL),

  ('SK090098', 'FPGA 原型验证', '["FPGA原型平台"]', 'SKILL', NULL, '["JC-18DC1I354A","JC-234N4CUNZR"]', 'MINED', 'SK090002', 3, 2, '[991000017]');

COMMIT;

-- [REVIEW] SK090030 随机约束测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090031 参考模型比对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090034 低功耗验证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090035 安全机制验证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090036 硅后验证 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090037 验证环境搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090038 验证文档撰写 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK090042', '模拟版图设计', '["模拟IC版图"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),


  ('SK090044', '器件版图绘制', '["MOS管版图"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('SK090045', '对称与匹配版图技术', '["共质心布局"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),


  ('SK090047', '电源地线规划', '["电源网络规划"]', 'SKILL', NULL, '["JC-14B93KPP8Q","JC-1A7025NM0G"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),
  ('SK090048', '噪声隔离版图设计', '["版图屏蔽隔离"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),


  ('SK090050', '电感与无源器件版图', '["射频无源版图"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),

  ('SK090051', '混合信号布局规划', '["数模混合布局"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),

  ('SK090052', '顶层集成与模块拼版', '["版图拼版"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),

  ('SK090053', '工艺库与 PDK 应用', '["PDK工艺设计包"]', 'SKILL', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),

  ('MED090054', '版图设计规则检查', '["DRC检查"]', 'METHOD', NULL, '["JC-14B93KPP8Q","JC-1A7025NM0G"]', 'MINED', 'SK090042', 4, 2, '[991000010]'),

  ('MED090055', '版图原理图一致性检查', '["LVS检查"]', 'METHOD', NULL, '["JC-14B93KPP8Q","JC-1A7025NM0G"]', 'MINED', 'SK090042', 4, 2, '[991000010]'),

  ('MED090056', '寄生参数提取', '["PEX提取"]', 'METHOD', NULL, '["JC-14B93KPP8Q","JC-1A7025NM0G"]', 'MINED', 'SK090042', 4, 2, '[991000008]'),

  ('SK090057', '光刻友好版图设计', '["DFM可制造性设计"]', 'SKILL', NULL, '["JC-14B93KPP8Q","JC-1413T9A4DH"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),

  ('MED090058', '版图后仿真协作', '["后仿真支持"]', 'METHOD', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),

  ('MED090059', '版图验证签核流程', '["版图签核"]', 'METHOD', NULL, '["JC-14B93KPP8Q","JC-1A7025NM0G"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),

  ('TOL090060', 'Virtuoso 版图工具', '["版图编辑工具"]', 'TOOL', NULL, '["JC-14B93KPP8Q"]', 'MINED', 'SK090042', 4, 2, '[991000008]'),

  ('MED090061', '模拟版图评审与优化', '[]', 'METHOD', NULL, '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090042', 4, 2, NULL),

  ('EXP090062', '模拟版图交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 3 款以上芯片的版图设计并通过签核"}', '["JC-14B93KPP8Q"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),

  ('SK090222', '掩模版管理', '["光罩管理"]', 'SKILL', NULL, '["JC-14B93KPP8Q","JC-1413T9A4DH"]', 'LLM_GEN', 'SK090002', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK090043 CMOS 模拟电路基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090044 器件版图绘制 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090046 保护环与闩锁防护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090047 电源地线规划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090050 电感与无源器件版图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090051 混合信号布局规划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090053 工艺库与 PDK 应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090057 光刻友好版图设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090059 版图验证签核流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090061 模拟版图评审与优化 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090222 掩模版管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 芯片物理设计工程师（职位码: JC-1A7025NM0G）| 2026-11-29 | 编码区间 SK090063~EXP090079 | 来源清单 [991000009] Synopsys SolvNetPlus 技术文档 | Synopsys | https://solvnetplus.synopsys.com/ [991000010] Siemens EDA Calibre 与 Tessent 资源 | Siemens EDA | https://eda.sw.siemens.com/ [991000008] Cadence 支持文档门户 | Cadence | https://support.cadence.com/ | 覆盖: 26条(新17+复用9) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090063', '物理实现流程管理', '["后端设计流程"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090064', '布局规划', '["floorplan规划"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),


  ('SK090066', '布局布线', '["PnR自动布线"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'MINED', 'SK090063', 4, 2, '[991000008]'),
  ('SK090067', '时序收敛优化', '["时序违例修复"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),


  ('SK090069', 'IR压降与电迁移分析', '["EM/IR分析"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),
  ('SK090070', '多电压域物理实现', '["多电源域设计"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),


  ('SK090072', '工艺库与 LEF/DEF 应用', '["LEF/DEF库"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),

  ('TOL090073', '后端布局布线工具', '["PnR工具"]', 'TOOL', NULL, '["JC-1A7025NM0G"]', 'MINED', 'SK090063', 4, 2, '[991000008]'),

  ('SK090074', '天线效应修复', '["antenna修复"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),

  ('SK090075', 'ECO 工程变更订单', '["ECO修改"]', 'SKILL', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),

  ('MED090076', '芯片面积与良率优化', '[]', 'METHOD', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),

  ('SK090077', '芯片封装协同设计', '["封装协同设计"]', 'SKILL', NULL, '["JC-1A7025NM0G","JC-162R8PF7N"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),

  ('MED090078', '版图数据交付', '["GDSII交付"]', 'METHOD', NULL, '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090063', 4, 2, NULL),

  ('EXP090079', '物理设计签核经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责至少一颗芯片的后端实现并完成签核交付"}', '["JC-1A7025NM0G"]', 'LLM_GEN', 'SK090002', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090063 物理实现流程管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090064 布局规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090065 时钟树综合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090067 时序收敛优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090068 拥塞分析与优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090069 IR压降与电迁移分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090070 多电压域物理实现 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090071 可测性物理实现 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090072 工艺库与 LEF/DEF 应用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090074 天线效应修复 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090075 ECO 工程变更订单 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090076 芯片面积与良率优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090077 芯片封装协同设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090078 版图数据交付 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090079 物理设计签核经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 芯片DFT工程师（职位码: JC-2EGZOAG443）| 2026-11-29 | 编码区间 SK090080~MED090116 | 来源清单 [991000010] Siemens EDA Calibre 与 Tessent 资源 | Siemens EDA | https://eda.sw.siemens.com/ [991000006] IEEE Xplore 数字文献库 | IEEE | https://ieeexplore.ieee.org/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090080', '可测性设计 DFT', '["测试性设计"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090081', '扫描链插入', '["scan插入"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),


  ('SK090083', '内建自测试 BIST', '["BIST设计"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090002', 3, 2, NULL),
  ('SK090084', '存储器内建自测 MBIST', '["MBIST设计"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090083', 4, 2, NULL),


  ('MED090086', '测试覆盖率分析', '["测试覆盖率评估"]', 'METHOD', NULL, '["JC-2EGZOAG443","JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('MED090087', '扫描规则检查', '["DFT规则检查"]', 'METHOD', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),


  ('SK090089', '缺陷模型与故障建模', '["故障模型"]', 'SKILL', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('SK090090', 'At-speed 高速测试', '["高速扫描测试"]', 'SKILL', NULL, '["JC-2EGZOAG443","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),


  ('TOL090092', 'DFT 工具链应用', '["DFT工具"]', 'TOOL', NULL, '["JC-2EGZOAG443"]', 'MINED', 'SK090080', 4, 2, '[991000010]'),
  ('MED090093', 'DFT 架构评审', '[]', 'METHOD', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),


  ('MED090095', '可控性与可观测性分析', '["可控可观测设计"]', 'METHOD', NULL, '["JC-2EGZOAG443"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),
  ('MED090096', '测试功耗评估', '[]', 'METHOD', NULL, '["JC-2EGZOAG443","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090080', 4, 2, NULL),


  ('MED090116', '测试规格制定', '["测试规格书"]', 'METHOD', NULL, '["JC-2EGZOAG443","JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL);
COMMIT;

-- [REVIEW] SK090080 可测性设计 DFT | LLM_GEN 待人工补充来源

-- [REVIEW] SK090081 扫描链插入 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090083 内建自测试 BIST | LLM_GEN 待人工补充来源

-- [REVIEW] SK090084 存储器内建自测 MBIST | LLM_GEN 待人工补充来源

-- [REVIEW] MED090086 测试覆盖率分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090087 扫描规则检查 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090088 测试压缩与时长优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090089 缺陷模型与故障建模 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090090 At-speed 高速测试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090091 存储器冗余修复设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090093 DFT 架构评审 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090094 良率学习支持 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090095 可控性与可观测性分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090096 测试功耗评估 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090097 DFT 流片交付经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090116 测试规格制定 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 FPGA原型验证工程师（职位码: JC-234N4CUNZR）| 2026-11-29 | 编码区间 SK090099~EXP090114 | 来源清单 [991000006] IEEE Xplore 数字文献库 | IEEE | https://ieeexplore.ieee.org/ [991000009] Synopsys SolvNetPlus 技术文档 | Synopsys | https://solvnetplus.synopsys.com/ [991000017] AMD(Xilinx) FPGA 自适应计算文档 | AMD | https://docs.amd.com/ | 覆盖: 21条(新16+复用5) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK090100', '设计分割与切分', '["原型分割"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('SK090101', 'FPGA 时序约束与收敛', '["FPGA时序收敛"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),


  ('MED090103', '在线逻辑分析调试', '["ILA调试"]', 'METHOD', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('SK090104', 'FPGA 时钟复位架构', '[]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),


  ('TOL090106', 'FPGA 综合实现工具', '["FPGA工具链"]', 'TOOL', NULL, '["JC-234N4CUNZR"]', 'MINED', 'SK090098', 4, 2, '[991000017]'),
  ('MED090107', '原型与硅前联合调试', '[]', 'METHOD', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),


  ('SK090109', 'HDL 代码移植', '["代码可综合改造"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('MED090110', '原型性能瓶颈分析', '["原型性能测量"]', 'METHOD', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),


  ('SK090112', '多FPGA互联调试', '["多片分割联调"]', 'SKILL', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),
  ('MED090113', '原型平台环境管理', '["原型机房管理"]', 'METHOD', NULL, '["JC-234N4CUNZR"]', 'LLM_GEN', 'SK090098', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK090100 设计分割与切分 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090102 FPGA 资源占用优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090103 在线逻辑分析调试 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090105 高速接口原型实现 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090107 原型与硅前联合调试 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090109 HDL 代码移植 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090110 原型性能瓶颈分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090112 多FPGA互联调试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090113 原型平台环境管理 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090114 FPGA 原型交付经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 IC测试工程师（职位码: JC-15RI53Z5WM）| 2026-11-29 | 编码区间 SK090115~SK090283 | 来源清单 [991000010] Siemens EDA Calibre 与 Tessent 资源 | Siemens EDA | https://eda.sw.siemens.com/ [991000014] ATE 测试系统技术资料 | Advantest | https://www.advantest.com/ [991000015] ATE 测试系统技术资料 | Teradyne | https://www.teradyne.com/ [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ | 覆盖: 26条(新21+复用5) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090115', '芯片测试方案设计', '["测试方案制定"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),

  ('SK090117', 'ATE 测试程序开发', '["ATE程序开发"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'MINED', 'SK090004', 3, 2, '[991000014]'),

  ('SK090118', '直流参数测试', '["DC参数测试"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('SK090119', '交流参数测试', '["AC参数测试"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('SK090120', '功能测试开发', '["功能向量测试"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('SK090121', '晶圆测试 CP', '["CP测试","针测"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('SK090122', '成品测试 FT', '["FT测试","终测"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('TOL090123', '测试机台应用', '["ATE机台"]', 'TOOL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'MINED', 'SK090117', 4, 2, '[991000015]'),

  ('MED090124', '探针卡选型与管理', '[]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('SK090125', 'ESD 与闩锁测试', '["ESD/LU测试"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'MINED', 'SK090117', 4, 2, '[991000016]'),

  ('SK090126', '老化测试管理', '["burn-in管理"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('MED090127', '测试量产导入', '["测试移交量产"]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('MED090128', '测试程序调试与优化', '[]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('SK090129', '良率分析与提升', '["测试良率改善"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),

  ('MED090130', '测试数据分析', '["测试dat分析"]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN","JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('MED090131', '测试数据管理', '[]', 'METHOD', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),


  ('SK090133', '系统级测试 SLT', '["系统级测试"]', 'SKILL', NULL, '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('EXP090139', '测试工程实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过至少一个芯片产品的量产测试导入"}', '["JC-15RI53Z5WM","JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),


  ('SK090283', '车规认证知识', '["AEC-Q认证"]', 'SKILL', NULL, '["JC-17WAWH4BQZ","JC-15RI53Z5WM"]', 'LLM_GEN', 'SK090005', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK090118 直流参数测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090119 交流参数测试 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090121 晶圆测试 CP | LLM_GEN 待人工补充来源
-- [REVIEW] SK090122 成品测试 FT | LLM_GEN 待人工补充来源


-- [REVIEW] SK090126 老化测试管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090127 测试量产导入 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090129 良率分析与提升 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090130 测试数据分析 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090132 机台相关性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090133 系统级测试 SLT | LLM_GEN 待人工补充来源


-- [REVIEW] MED090185 SPC 统计过程控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090283 车规认证知识 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 ATE测试工程师（职位码: JC-1B9DZNE2WN）| 2026-11-29 | 编码区间 MED090134~TOL090138 | 来源清单 [991000010] Siemens EDA Calibre 与 Tessent 资源 | Siemens EDA | https://eda.sw.siemens.com/ [991000014] ATE 测试系统技术资料 | Advantest | https://www.advantest.com/ [991000015] ATE 测试系统技术资料 | Teradyne | https://www.teradyne.com/ [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ | 覆盖: 32条(新5+复用27) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED090134', '测试系统硬件调试', '[]', 'METHOD', NULL, '["JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('MED090135', '测试板卡设计与验证', '["负载板设计"]', 'METHOD', NULL, '["JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('MED090136', '分选机与探针台协作', '["handler/prober协作"]', 'METHOD', NULL, '["JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL),

  ('MED090137', '测试产能规划', '[]', 'METHOD', NULL, '["JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),

  ('TOL090138', '测试软件开发', '["测试程序语言"]', 'TOOL', NULL, '["JC-1B9DZNE2WN"]', 'LLM_GEN', 'SK090117', 4, 2, NULL);

COMMIT;

-- [REVIEW] MED090134 测试系统硬件调试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090135 测试板卡设计与验证 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090136 分选机与探针台协作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090137 测试产能规划 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL090138 测试软件开发 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 先进封装工艺工程师（职位码: JC-162R8PF7N）| 2026-11-29 | 编码区间 SK090140~MED090191 | 来源清单 [991000018] 引线键合与封装互联技术资料 | Kulicke & Soffa | https://www.kns.com/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090140', '先进封装工艺', '["先进封装技术"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),
  ('SK090141', '晶圆级封装', '["WLP封装"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),


  ('SK090143', '再布线工艺', '["RDL布线"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090144', '硅通孔工艺', '["TSV工艺"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),


  ('SK090146', '扇出型封装', '["fan-out封装"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090147', '倒装焊工艺', '["flip-chip工艺"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),


  ('SK090149', '底部填充工艺', '["underfill工艺"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('SK090150', '混合键合工艺', '["hybrid bonding"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),


  ('SK090152', '封装基板工艺', '["封装载板工艺"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('MED090153', '封装可靠性测试', '["封装可靠性验证"]', 'METHOD', NULL, '["JC-162R8PF7N","JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),


  ('SK090155', '热管理与封装散热', '["封装散热设计"]', 'SKILL', NULL, '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090140', 4, 2, NULL),
  ('EXP090156', '先进封装导入经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过至少一项先进封装工艺的量产导入"}', '["JC-162R8PF7N"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),


  ('MED090191', '洁净室规范作业', '["无尘室作业"]', 'METHOD', NULL, '["JC-162R8PF7N","JC-13JLNOMM0R","JC-1BLM7TOUWQ"]', 'LLM_GEN', 'SK090003', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK090141 晶圆级封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090142 凸点工艺 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090144 硅通孔工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090145 2.5D/3D 封装集成 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090147 倒装焊工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090149 底部填充工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090150 混合键合工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090151 封装材料选择 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090152 封装基板工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090153 封装可靠性测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090154 封装良率分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090155 热管理与封装散热 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090156 先进封装导入经验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090184 实验设计 DOE | LLM_GEN 待人工补充来源

-- [REVIEW] MED090191 洁净室规范作业 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 封装设备工程师（职位码: JC-13JLNOMM0R）| 2026-11-29 | 编码区间 SK090157~EXP090174 | 来源清单 [991000018] 引线键合与封装互联技术资料 | Kulicke & Soffa | https://www.kns.com/ | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090157', '封装设备维护管理', '["封装设备管理"]', 'SKILL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),

  ('TOL090158', '固晶机操作与维护', '[]', 'TOOL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),

  ('TOL090159', '焊线机操作与维护', '[]', 'TOOL', NULL, '["JC-13JLNOMM0R"]', 'MINED', 'SK090157', 4, 2, '[991000018]'),

  ('TOL090160', '塑封设备与工艺', '[]', 'TOOL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),

  ('TOL090161', '切割与减薄设备', '["dicing/grinding设备"]', 'TOOL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),

  ('TOL090162', '电镀设备管理', '[]', 'TOOL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),

  ('MED090163', '设备点检与故障排除', '[]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),

  ('MED090164', '设备备件管理', '[]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),

  ('MED090165', '设备预防性维护', '["PM计划维护"]', 'METHOD', NULL, '["JC-13JLNOMM0R","JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090004', 3, 2, NULL),

  ('MED090166', '设备稼动率提升', '["OEE提升"]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),


  ('SK090168', '视觉对位系统调试', '[]', 'SKILL', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('MED090169', '设备参数优化', '[]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),


  ('MED090171', '设备安全操作规范', '[]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),
  ('MED090172', '设备改造与升级', '[]', 'METHOD', NULL, '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090157', 4, 2, NULL),


  ('EXP090174', '封装设备管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责封装产线设备管理 1 年以上并完成过新设备导入"}', '["JC-13JLNOMM0R"]', 'LLM_GEN', 'SK090004', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090157 封装设备维护管理 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL090158 固晶机操作与维护 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL090160 塑封设备与工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL090161 切割与减薄设备 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL090162 电镀设备管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090163 设备点检与故障排除 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090164 设备备件管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090165 设备预防性维护 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090166 设备稼动率提升 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090167 精密机械调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090168 视觉对位系统调试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090170 产线自动化联机 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090171 设备安全操作规范 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090173 新设备导入验收 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090174 封装设备管理经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK090175', '晶圆制造工艺', '["晶圆厂工艺"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),


  ('SK090177', '氧化工艺', '[]', 'SKILL', NULL, '["JC-1BLM7TOUWQ"]', 'LLM_GEN', 'SK090175', 4, 2, NULL),
  ('SK090178', '离子注入工艺', '["掺杂工艺"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ"]', 'LLM_GEN', 'SK090175', 4, 2, NULL),


  ('SK090180', '清洗工艺', '["wafer清洗"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ"]', 'LLM_GEN', 'SK090175', 4, 2, NULL),
  ('SK090181', '硅片与衬底材料知识', '["衬底材料"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),


  ('MED090183', '工艺窗口评估', '["工艺窗口"]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090186', '晶圆良率分析', '[]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),


  ('MED090188', '新工艺导入验证', '[]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090189', '跨部门工艺协作', '[]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),


  ('MED090192', '晶圆量测技术', '["metrology量测"]', 'METHOD', NULL, '["JC-1BLM7TOUWQ","JC-1413T9A4DH"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('EXP090193', '晶圆工艺实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在晶圆厂一线工艺岗位连续工作 1 年以上"}', '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),

  ('SK090194', '薄膜沉积工艺', '["薄膜工艺"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1XNFMN4JAP","JC-1CYERR1DDO"]', 'MINED', 'SK090003', 3, 2, '[991000013]'),

  ('SK090207', '刻蚀工艺', '["etch工艺"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1RS4XLX0G7","JC-1CYERR1DDO"]', 'MINED', 'SK090003', 3, 2, '[991000012]'),

  ('SK090217', '光刻工艺', '["litho工艺"]', 'SKILL', NULL, '["JC-1BLM7TOUWQ","JC-1413T9A4DH","JC-1CYERR1DDO"]', 'MINED', 'SK090003', 3, 2, '[991000011]');

COMMIT;

-- [REVIEW] SK090175 晶圆制造工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090176 CMOS 工艺流程 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090177 氧化工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090178 离子注入工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090179 化学机械抛光 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090180 清洗工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090181 硅片与衬底材料知识 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090182 工艺参数调试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090183 工艺窗口评估 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090186 晶圆良率分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090187 缺陷检测与分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090188 新工艺导入验证 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090189 跨部门工艺协作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090190 工艺安全与化学品管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090192 晶圆量测技术 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090193 晶圆工艺实战经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 CVD工艺工程师（职位码: JC-1XNFMN4JAP）| 2026-11-29 | 编码区间 SK090195~TOL090206 | 来源清单 [991000013] 薄膜沉积技术资料 | Applied Materials | https://www.appliedmaterials.com/ [991000012] 刻蚀与薄膜技术资料 | Lam Research | https://www.lamresearch.com/ | 覆盖: 26条(新12+复用14) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090195', '化学气相沉积', '["CVD工艺","PECVD"]', 'SKILL', NULL, '["JC-1XNFMN4JAP"]', 'MINED', 'SK090194', 4, 2, '[991000013]'),
  ('SK090196', '物理气相沉积', '["PVD溅射"]', 'SKILL', NULL, '["JC-1XNFMN4JAP"]', 'MINED', 'SK090194', 4, 2, '[991000013]'),


  ('SK090198', '外延生长工艺', '["EPI外延"]', 'SKILL', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),
  ('MED090199', '沉积速率与均匀性控制', '[]', 'METHOD', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),


  ('MED090201', '前驱体与气体管理', '[]', 'METHOD', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),
  ('MED090202', '真空系统维护', '[]', 'METHOD', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),


  ('MED090204', '工艺配方开发', '["recipe开发"]', 'METHOD', NULL, '["JC-1XNFMN4JAP","JC-1RS4XLX0G7","JC-1413T9A4DH"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090205', '沉积材料体系选择', '[]', 'METHOD', NULL, '["JC-1XNFMN4JAP"]', 'LLM_GEN', 'SK090194', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK090197 原子层沉积 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090199 沉积速率与均匀性控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090200 薄膜性能表征 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090202 真空系统维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090203 颗粒与缺陷控制 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090205 沉积材料体系选择 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 刻蚀工艺工程师（职位码: JC-1RS4XLX0G7）| 2026-11-29 | 编码区间 SK090208~TOL090216 | 来源清单 [991000012] 刻蚀与薄膜技术资料 | Lam Research | https://www.lamresearch.com/ | 覆盖: 22条(新9+复用13) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090208', '干法刻蚀', '["等离子刻蚀"]', 'SKILL', NULL, '["JC-1RS4XLX0G7"]', 'MINED', 'SK090207', 4, 2, '[991000012]'),

  ('SK090209', '湿法清洗刻蚀', '["湿法刻蚀"]', 'SKILL', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),

  ('SK090210', '等离子体物理基础', '[]', 'SKILL', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),

  ('MED090211', '刻蚀选择比控制', '[]', 'METHOD', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),

  ('MED090212', '刻蚀速率与均匀性控制', '[]', 'METHOD', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),

  ('SK090213', '刻蚀形貌控制', '["侧壁形貌控制"]', 'SKILL', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),

  ('SK090214', '高深宽比刻蚀', '["深孔刻蚀"]', 'SKILL', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),

  ('MED090215', '等离子体损伤评估', '[]', 'METHOD', NULL, '["JC-1RS4XLX0G7"]', 'LLM_GEN', 'SK090207', 4, 2, NULL),

  ('TOL090216', '刻蚀设备操作与维护', '[]', 'TOOL', NULL, '["JC-1RS4XLX0G7"]', 'MINED', 'SK090207', 4, 2, '[991000012]');

COMMIT;

-- [REVIEW] SK090209 湿法清洗刻蚀 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090210 等离子体物理基础 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090211 刻蚀选择比控制 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090212 刻蚀速率与均匀性控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090213 刻蚀形貌控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090214 高深宽比刻蚀 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090215 等离子体损伤评估 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 光刻工程师（职位码: JC-1413T9A4DH）| 2026-11-29 | 编码区间 SK090218~MED090226 | 来源清单 [991000011] 光刻原理技术资料 | ASML | https://www.asml.com/technology/lithography-principles | 覆盖: 23条(新8+复用15) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK090219', '曝光与光学邻近校正', '["OPC校正"]', 'SKILL', NULL, '["JC-1413T9A4DH"]', 'MINED', 'SK090217', 4, 2, '[991000011]'),
  ('SK090220', '浸没式光刻', '["浸没曝光"]', 'SKILL', NULL, '["JC-1413T9A4DH"]', 'LLM_GEN', 'SK090217', 4, 2, NULL),


  ('MED090223', '对准与套刻精度控制', '["套刻精度"]', 'METHOD', NULL, '["JC-1413T9A4DH"]', 'LLM_GEN', 'SK090217', 4, 2, NULL),
  ('MED090224', '显影工艺控制', '[]', 'METHOD', NULL, '["JC-1413T9A4DH"]', 'LLM_GEN', 'SK090217', 4, 2, NULL),


  ('MED090226', '光刻仿真', '["litho仿真"]', 'METHOD', NULL, '["JC-1413T9A4DH"]', 'LLM_GEN', 'SK090217', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK090220 浸没式光刻 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090223 对准与套刻精度控制 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090226 光刻仿真 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 半导体工艺整合工程师（职位码: JC-1CYERR1DDO）| 2026-11-29 | 编码区间 SK090227~EXP090235 | 来源清单 [991000013] 薄膜沉积技术资料 | Applied Materials | https://www.appliedmaterials.com/ [991000012] 刻蚀与薄膜技术资料 | Lam Research | https://www.lamresearch.com/ [991000011] 光刻原理技术资料 | ASML | https://www.asml.com/technology/lithography-principles | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090227', '工艺整合', '["PIE工艺集成"]', 'SKILL', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090228', '良率提升项目主导', '["良率改善项目"]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090227', 4, 2, NULL),


  ('MED090230', '试产支持', '["试生产线支持"]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090227', 4, 2, NULL),
  ('MED090231', '工艺规格书编写', '["工艺规范文档"]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090227', 4, 2, NULL),


  ('MED090233', '工艺数据分析', '[]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),
  ('MED090234', '量产异常处理', '["生产异常响应"]', 'METHOD', NULL, '["JC-1CYERR1DDO"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),


COMMIT;

-- [REVIEW] SK090227 工艺整合 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090228 良率提升项目主导 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090229 新产品导入协作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090230 试产支持 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090231 工艺规格书编写 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090232 缺陷密度分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090233 工艺数据分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090234 量产异常处理 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090235 工艺整合实战经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 半导体材料研发工程师/专家（职位码: JC-150ZP2ZKFN）| 2026-11-29 | 编码区间 SK090236~MED090282 | 来源清单 [991000003] IEEE 国际器件与系统路线图 IRDS | IEEE | https://irds.ieee.org/ | 覆盖: 23条(新19+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090236', '半导体材料研发', '["材料研发"]', 'SKILL', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),

  ('SK090237', '化合物半导体材料', '["GaN/SiC材料"]', 'SKILL', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),

  ('MED090238', '材料表征分析', '["XRD/SEM/TEM表征"]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),

  ('SK090239', '材料合成与提纯', '[]', 'SKILL', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),

  ('MED090240', '新材料配方开发', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),

  ('MED090241', '材料可靠性评估', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),

  ('MED090242', '实验室安全管理', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),

  ('MED090243', '文献调研与专利分析', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN","JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090244', '实验数据处理', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),


  ('MED090246', '供应商材料评估', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090247', '材料成本分析', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),


  ('MED090249', '产学研协作', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('MED090250', '技术路线规划', '[]', 'METHOD', NULL, '["JC-150ZP2ZKFN","JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),


  ('SK090252', '光刻胶材料评估', '[]', 'SKILL', NULL, '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090236', 4, 2, NULL),
  ('EXP090253', '材料研发项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过至少一项新材料的实验室到中试开发"}', '["JC-150ZP2ZKFN"]', 'LLM_GEN', 'SK090003', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK090236 半导体材料研发 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090238 材料表征分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090239 材料合成与提纯 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090241 材料可靠性评估 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090242 实验室安全管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090243 文献调研与专利分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090244 实验数据处理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090245 纯度与杂质控制 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090246 供应商材料评估 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090247 材料成本分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090248 中试放大 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090249 产学研协作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090250 技术路线规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090251 晶体生长工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090252 光刻胶材料评估 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090253 材料研发项目经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 现场应用工程师（职位码: JC-2H9F9EJ9GN）| 2026-11-29 | 编码区间 SK090254~EXP090272 | 来源清单 | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090254', '现场应用支持', '["FAE技术支持"]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('SK090255', '芯片规格书解读', '["datasheet解读"]', 'SKILL', NULL, '["JC-2H9F9EJ9GN","JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),


  ('MED090257', '方案设计与推荐', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('SK090258', '硬件调试支持', '["客户板级调试支持"]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),


  ('SK090260', '疑难问题分析定位', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('MED090261', '客户培训与宣讲', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),


  ('MED090263', '应用笔记编写', '["设计指南编写"]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),
  ('MED090264', '产品问题反馈闭环', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),

  ('SK090265', '电源管理芯片应用', '["PMIC应用"]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),

  ('SK090266', '信号链应用设计', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),

  ('SK090267', 'MCU 应用开发支持', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),

  ('MED090268', 'PCB 应用布局建议', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),

  ('SK090269', '售前技术支持', '[]', 'SKILL', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090254', 4, 2, NULL),

  ('MED090270', '展会与技术交流支持', '[]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),

  ('MED090271', '客户评估板测试', '["样机评审支持"]', 'METHOD', NULL, '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),

  ('EXP090272', 'FAE 客户实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立支持过 3 家以上客户端的方案导入"}', '["JC-2H9F9EJ9GN"]', 'LLM_GEN', 'SK090005', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090254 现场应用支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090255 芯片规格书解读 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090256 参考设计应用 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090257 方案设计与推荐 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090259 驱动与固件支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090260 疑难问题分析定位 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090262 技术文档撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090263 应用笔记编写 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090265 电源管理芯片应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090266 信号链应用设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090268 PCB 应用布局建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090269 售前技术支持 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090270 展会与技术交流支持 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090271 客户评估板测试 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090272 FAE 客户实战经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 芯片产品经理（职位码: JC-17WAWH4BQZ）| 2026-11-29 | 编码区间 SK090273~EXP090286 | 来源清单 [991000003] IEEE 国际器件与系统路线图 IRDS | IEEE | https://irds.ieee.org/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090273', '芯片产品规划', '["产品定义"]', 'SKILL', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),

  ('MED090275', '产品路线图管理', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090273', 4, 2, NULL),

  ('MED090276', '定价与商业模式', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090273', 4, 2, NULL),


  ('MED090278', '成本与毛利分析', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ","JC-178U5PZW3M"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('MED090279', '产品发布与推广', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090273', 4, 2, NULL),


  ('MED090281', '产品跨部门协同', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),
  ('MED090284', '进出口合规知识', '[]', 'METHOD', NULL, '["JC-17WAWH4BQZ","JC-178U5PZW3M"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK090273 芯片产品规划 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090276 定价与商业模式 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090277 供应链与产能协调 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090279 产品发布与推广 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090280 样品与量产节奏管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090281 产品跨部门协同 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090284 进出口合规知识 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090285 应用市场洞察 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090286 芯片产品管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-020 半导体·芯片 × 职位 芯片主计划工程师（职位码: JC-178U5PZW3M）| 2026-11-29 | 编码区间 SK090287~EXP090303 | 来源清单 | 覆盖: 24条(新17+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090287', '芯片主计划管理', '["主生产计划"]', 'SKILL', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090005', 3, 2, NULL),

  ('MED090288', '产能规划与负荷分析', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),

  ('MED090289', '生产排程', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),

  ('MED090290', '晶圆代工协调', '["代工厂订单管理"]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),

  ('SK090291', '交期管理', '["交付周期管理"]', 'SKILL', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('SK090292', '物料需求计划', '["MRP管理"]', 'SKILL', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),


  ('MED090294', '产能瓶颈分析', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090295', '投片计划管理', '["wafer投片计划"]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),


  ('MED090297', '需求预测', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090298', '供应风险预案', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),


  ('MED090300', '客户订单评审', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),
  ('MED090301', '主计划会议组织', '[]', 'METHOD', NULL, '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090287', 4, 2, NULL),


  ('EXP090303', '供应链计划实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立运作芯片产品主计划 1 年以上"}', '["JC-178U5PZW3M"]', 'LLM_GEN', 'SK090005', 3, 2, NULL);
COMMIT;


-- [REVIEW] MED090288 产能规划与负荷分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090289 生产排程 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090291 交期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090292 物料需求计划 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090294 产能瓶颈分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090295 投片计划管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090297 需求预测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090298 供应风险预案 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090300 客户订单评审 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090301 主计划会议组织 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090302 关键绩效指标跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090303 供应链计划实战经验 | LLM_GEN 待人工补充来源



-- =============================================================

-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片

-- 来源登记: [998100002] BOSS-020 半导体·芯片 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-020_半导体·芯片.sql

-- BATCH: 行业 BOSS-020 半导体·芯片 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420017~EXP420035 | 来源清单 [998100002] | 覆盖: 19条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽

-- =============================================================

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('EXP420017', '数字芯片前端设计经验', '["RTL设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上数字芯片 RTL 前端设计并量产"}', '["JC-16ISK0XS08"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),

  ('EXP420018', '数字芯片回归验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上数字芯片回归验证体系搭建"}', '["JC-18DC1I354A"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),

  ('EXP420019', '先进工艺版图适配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过 2 个以上先进工艺节点的模拟版图适配交付"}', '["JC-14B93KPP8Q"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),

  ('EXP420020', '低功耗物理设计经验', '["低功耗设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上芯片低功耗物理设计并签核"}', '["JC-1A7025NM0G"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),

  ('EXP420021', 'DFT 故障覆盖率调优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上芯片 DFT 故障覆盖率调优达标"}', '["JC-2EGZOAG443"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),

  ('EXP420022', 'FPGA 系统级联调经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过 2 个以上 FPGA 原型与整机系统级联调"}', '["JC-234N4CUNZR"]', 'MINED', 'SK090002', 3, 2, '[998100002]'),

  ('EXP420023', '量产测试程序开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"开发过 3 款以上芯片量产测试程序并投产"}', '["JC-15RI53Z5WM"]', 'MINED', 'SK090004', 3, 2, '[998100002]'),

  ('EXP420024', 'ATE 量产爬坡经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上 ATE 量产爬坡并达成良率目标"}', '["JC-1B9DZNE2WN"]', 'MINED', 'SK090004', 3, 2, '[998100002]'),

  ('EXP420025', '先进封装良率提升经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上先进封装良率提升专项并达标"}', '["JC-162R8PF7N"]', 'MINED', 'SK090004', 3, 2, '[998100002]'),

  ('EXP420026', '封装设备保养经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 5 台以上封装设备的保养体系运行 1 年以上"}', '["JC-13JLNOMM0R"]', 'MINED', 'SK090004', 3, 2, '[998100002]'),

  ('EXP420027', '光刻工艺窗口调优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上光刻层工艺窗口调优并量产"}', '["JC-1413T9A4DH"]', 'MINED', 'SK090003', 3, 2, '[998100002]'),

  ('EXP420028', '刻蚀均匀性控制经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上刻蚀均匀性控制专项并达标"}', '["JC-1RS4XLX0G7"]', 'MINED', 'SK090003', 3, 2, '[998100002]'),


  ('EXP420030', '晶圆良率分析经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上晶圆良率分析专项并闭环改善"}', '["JC-1BLM7TOUWQ"]', 'MINED', 'SK090003', 3, 2, '[998100002]'),
  ('EXP420031', '量产工艺切换经验', '["工艺转换经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 次以上新产品量产工艺切换导入"}', '["JC-1CYERR1DDO"]', 'MINED', 'SK090003', 3, 2, '[998100002]'),


  ('EXP420033', '芯片客户方案导入经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支持 10 家以上客户完成芯片应用方案导入"}', '["JC-2H9F9EJ9GN"]', 'MINED', 'SK090005', 3, 2, '[998100002]'),
  ('EXP420034', '芯片生命周期管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理过 3 款以上芯片产品的生命周期与退市节奏"}', '["JC-17WAWH4BQZ"]', 'MINED', 'SK090005', 3, 2, '[998100002]'),


COMMIT;
-- [REVIEW] EXP420017 数字芯片前端设计经验 待人工复核


-- [REVIEW] EXP420019 先进工艺版图适配经验 待人工复核
-- [REVIEW] EXP420020 低功耗物理设计经验 待人工复核


-- [REVIEW] EXP420022 FPGA 系统级联调经验 待人工复核
-- [REVIEW] EXP420023 量产测试程序开发经验 待人工复核


-- [REVIEW] EXP420025 先进封装良率提升经验 待人工复核
-- [REVIEW] EXP420026 封装设备保养经验 待人工复核


-- [REVIEW] EXP420028 刻蚀均匀性控制经验 待人工复核
-- [REVIEW] EXP420029 CVD 薄膜沉积调优经验 待人工复核


-- [REVIEW] EXP420031 量产工艺切换经验 待人工复核
-- [REVIEW] EXP420032 半导体材料配方开发经验 待人工复核


-- [REVIEW] EXP420034 芯片生命周期管理经验 待人工复核
-- [REVIEW] EXP420035 芯片产能协调经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP090286', '芯片产品管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整主导过至少一款芯片产品从定义到量产"}', '["JC-17WAWH4BQZ"]', 'LLM_GEN', 'SK090005', 3, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
