-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-021 电子·硬件开发 技能树 | 2026-11-29 | N5 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+
-- =============================================================
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK090304~SK090308 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090304', '电子·硬件开发行业技能域', '["电子行业","硬件开发行业"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-2050Z9J8RB","JC-12TZWPMEKA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK090305', '硬件设计与开发技能域', '[]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-2050Z9J8RB","JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090304', 2, 2, NULL),
  ('SK090306', '质量与合规技能域', '[]', 'SKILL', NULL, '["JC-14LYBIWL9L","JC-1PD5NRGCPQ","JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090304', 2, 2, NULL),
  ('SK090307', '电源与电气技能域', '[]', 'SKILL', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I","JC-10J11OVUE8"]', 'LLM_GEN', 'SK090304', 2, 2, NULL),
  ('SK090308', '产品与制造导入技能域', '[]', 'SKILL', NULL, '["JC-1VS5KWYGA3","JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090304', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK090304 电子·硬件开发行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090305 硬件设计与开发技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090306 质量与合规技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090307 电源与电气技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090308 产品与制造导入技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 硬件工程师（职位码: JC-2BSEQ0CKJP）| 2026-11-29 | 编码区间 SK090309~EXP090326 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000025] Tektronix 示波器应用指南 | Tektronix | https://www.tek.com/ [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ | 覆盖: 24条(新18+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090309', '硬件系统设计', '["整机硬件架构"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090310', '电路原理图设计', '["原理图绘制"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090309', 4, 2, NULL),
  ('SK090311', '模拟电路设计', '["模拟前端设计"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090312', '电源电路设计', '["LDO/DCDC电路"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090313', '接口电路设计', '["通信接口电路"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090314', '高速信号电路设计', '["高速接口设计"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090315', '传感器接口设计', '[]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090316', 'A/D 与 D/A 电路应用', '["模数转换电路"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090317', '硬件规格书编写', '[]', 'METHOD', NULL, '["JC-2BSEQ0CKJP"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090318', 'BOM 管理与器件替代', '[]', 'METHOD', NULL, '["JC-2BSEQ0CKJP"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090319', '打样与板级调试', '[]', 'METHOD', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('TOL090320', '示波器与万用表测量', '[]', 'TOOL', NULL, '["JC-2BSEQ0CKJP","JC-12TZWPMEKA","JC-15B8IZZEFJ"]', 'MINED', 'SK090305', 3, 2, '[991000024,991000025]'),
  ('TOL090321', '逻辑分析仪应用', '[]', 'TOOL', NULL, '["JC-2BSEQ0CKJP","JC-2050Z9J8RB"]', 'MINED', 'SK090305', 3, 2, '[991000024]'),
  ('SK090322', '硬件问题定位', '[]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090323', 'EMC 设计基础', '[]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090324', '热设计基础', '[]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-183KGOSYZY"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090325', 'ESD 防护设计', '[]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-12TZWPMEKA","JC-14LYBIWL9L"]', 'MINED', 'SK090305', 3, 2, '[991000016]'),
  ('EXP090326', '硬件开发实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上电子产品的硬件开发并量产"}', '["JC-2BSEQ0CKJP"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090309 硬件系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090310 电路原理图设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090311 模拟电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090312 电源电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090313 接口电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090314 高速信号电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090315 传感器接口设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090316 A/D 与 D/A 电路应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090317 硬件规格书编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090318 BOM 管理与器件替代 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090319 打样与板级调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090322 硬件问题定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090323 EMC 设计基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090324 热设计基础 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090326 硬件开发实战经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 嵌入式软件工程师（职位码: JC-2050Z9J8RB）| 2026-11-29 | 编码区间 SK090327~EXP090341 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000029] FreeRTOS 内核文档 | FreeRTOS | https://www.freertos.org/ [991000028] Arm 开发者文档 | Arm | https://developer.arm.com/ | 覆盖: 22条(新15+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090327', '嵌入式软件开发', '["固件开发"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090328', 'RTOS 应用开发', '["实时操作系统开发"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'MINED', 'SK090327', 4, 2, '[991000029]'),
  ('SK090329', '裸机程序开发', '["前后台程序"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('SK090330', '驱动程序开发', '["设备驱动"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('SK090331', '通信协议栈开发', '["协议栈移植"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('MED090332', '低功耗软件优化', '[]', 'METHOD', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('TOL090333', '嵌入式调试工具', '["JTAG/SWD调试"]', 'TOOL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('SK090334', '中断与实时性设计', '[]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('SK090335', '嵌入式安全基础', '["secure boot"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('SK090336', 'ARM 体系结构', '[]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'MINED', 'SK090327', 4, 2, '[991000028]'),
  ('MED090337', '交叉编译与环境搭建', '[]', 'METHOD', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('SK090338', '物联网云平台对接', '[]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('MED090339', '代码版本管理与协作', '[]', 'METHOD', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('MED090340', '单元测试与静态分析', '[]', 'METHOD', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('EXP090341', '嵌入式项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上量产产品的嵌入式软件"}', '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090327 嵌入式软件开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090329 裸机程序开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090330 驱动程序开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090331 通信协议栈开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090332 低功耗软件优化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL090333 嵌入式调试工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090334 中断与实时性设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090335 嵌入式安全基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090337 交叉编译与环境搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090338 物联网云平台对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090339 代码版本管理与协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090340 单元测试与静态分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090341 嵌入式项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 MCU硬件工程师（职位码: JC-12TZWPMEKA）| 2026-11-29 | 编码区间 SK090342~MED090362 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000025] Tektronix 示波器应用指南 | Tektronix | https://www.tek.com/ [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ [991000030] ST 微控制器文档 | STMicroelectronics | https://www.st.com/ [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ | 覆盖: 22条(新16+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090342', 'MCU 硬件设计', '["单片机硬件设计"]', 'SKILL', NULL, '["JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090343', '单片机外围电路设计', '["晶振复位电路"]', 'SKILL', NULL, '["JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090342', 4, 2, NULL),
  ('MED090344', 'MCU 选型', '["主控选型"]', 'METHOD', NULL, '["JC-12TZWPMEKA"]', 'MINED', 'SK090342', 4, 2, '[991000030]'),
  ('SK090345', '时钟与复位电路设计', '[]', 'SKILL', NULL, '["JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090342', 4, 2, NULL),
  ('SK090346', '电源完整性设计', '["PI设计"]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090342', 4, 2, NULL),
  ('SK090347', '信号完整性设计', '["SI设计"]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090348', 'PCB 叠层与阻抗控制', '[]', 'METHOD', NULL, '["JC-12TZWPMEKA","JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090342', 4, 2, NULL),
  ('SK090349', '电机驱动电路', '[]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-2LSBEWLL1I","JC-1WH79NYC1"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090350', '功率器件选型', '[]', 'METHOD', NULL, '["JC-12TZWPMEKA","JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('SK090351', '充电管理电路设计', '[]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-15B8IZZEFJ","JC-183KGOSYZY"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('SK090352', '存储电路设计', '["EEPROM/Flash电路"]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090353', '显示与按键接口电路', '[]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090354', '隔离与抗干扰设计', '[]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090355', '单片机最小系统调试', '[]', 'METHOD', NULL, '["JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090342', 4, 2, NULL),
  ('EXP090356', 'MCU 硬件经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 3 款以上 MCU 板卡硬件设计与量产"}', '["JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090362', 'SI/PI 仿真分析', '[]', 'METHOD', NULL, '["JC-12TZWPMEKA","JC-15GDTPOLZD"]', 'MINED', 'SK090305', 3, 2, '[991000031]');
COMMIT;
-- [REVIEW] SK090342 MCU 硬件设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090343 单片机外围电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090345 时钟与复位电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090346 电源完整性设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090347 信号完整性设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090348 PCB 叠层与阻抗控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090349 电机驱动电路 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090350 功率器件选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090351 充电管理电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090352 存储电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090353 显示与按键接口电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090354 隔离与抗干扰设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090355 单片机最小系统调试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090356 MCU 硬件经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 PCB设计高级工程师（职位码: JC-15GDTPOLZD）| 2026-11-29 | 编码区间 SK090357~EXP090377 | 来源清单 [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ [991000027] Altium Designer 官方文档 | Altium | https://www.altium.com/documentation [991000008] Cadence 支持文档门户 | Cadence | https://support.cadence.com/ [991000021] IPC 国际电子工业联接协会标准 | IPC | https://www.ipc.org/ | 覆盖: 26条(新20+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090357', 'PCB 设计', '["印制电路板设计"]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090358', '多层板设计', '["高多层板"]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('SK090359', '高速 PCB 设计', '["高速布线"]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('MED090360', '封装库与焊盘建库', '["footprint制作"]', 'METHOD', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('MED090361', '布局布线策略', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('SK090363', 'PCB 电源地平面设计', '[]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('SK090364', '刚柔结合板设计', '["FPC设计"]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('SK090365', 'HDI 板设计', '[]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('MED090366', 'PCB 散热设计', '["散热孔与铜箔"]', 'METHOD', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('MED090367', 'EMC 布线规范', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD","JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('MED090368', '拼板与工艺边设计', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('MED090369', '阻焊与丝印规范', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('MED090370', 'Gerber 输出与制板对接', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('MED090371', '板厂选型与成本评估', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('MED090372', '3D 结构协作', '["结构堆叠协作"]', 'METHOD', NULL, '["JC-15GDTPOLZD","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('SK090373', 'SMT 工艺知识', '[]', 'SKILL', NULL, '["JC-15GDTPOLZD","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090308', 3, 2, NULL),
  ('TOL090374', 'Altium Designer 应用', '[]', 'TOOL', NULL, '["JC-15GDTPOLZD"]', 'MINED', 'SK090357', 4, 2, '[991000027]'),
  ('TOL090375', 'Allegro 应用', '[]', 'TOOL', NULL, '["JC-15GDTPOLZD"]', 'MINED', 'SK090357', 4, 2, '[991000008]'),
  ('MED090376', 'IPC 标准应用', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD","JC-1VS5KWYGA3"]', 'MINED', 'SK090357', 4, 2, '[991000021]'),
  ('EXP090377', 'PCB 设计交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 10 款以上多层板 PCB 设计并投产"}', '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090357 PCB 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090358 多层板设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090359 高速 PCB 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090360 封装库与焊盘建库 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090361 布局布线策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090363 PCB 电源地平面设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090364 刚柔结合板设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090365 HDI 板设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090366 PCB 散热设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090367 EMC 布线规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090368 拼板与工艺边设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090369 阻焊与丝印规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090370 Gerber 输出与制板对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090371 板厂选型与成本评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090372 3D 结构协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090373 SMT 工艺知识 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090377 PCB 设计交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 硬件开发工程师(EE工程师)（职位码: JC-15B8IZZEFJ）| 2026-11-29 | 编码区间 SK090378~MED090539 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000025] Tektronix 示波器应用指南 | Tektronix | https://www.tek.com/ | 覆盖: 34条(新21+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090378', '电子整机硬件设计', '["消费电子硬件设计"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090379', '电源树设计', '["电源架构设计"]', 'METHOD', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090380', '显示接口设计', '["MIPI/eDP接口"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090381', '摄像头接口设计', '["MIPI CSI接口"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090382', 'USB 与 Type-C 接口设计', '["Type-C电路"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090383', '视频接口设计', '["HDMI/DP接口"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090384', '音频电路设计', '["Codec功放电路"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090385', '无线模组集成', '["WiFi/BT模组电路"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090386', '内存与存储电路设计', '["LPDDR/eMMC电路"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090387', '显示背光与驱动电路', '[]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090388', '马达与振动器件驱动', '["马达驱动电路"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('MED090389', '硬件评审与设计检查', '["设计评审DR"]', 'METHOD', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('MED090390', '打样与试产跟线', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('MED090391', '整机功耗测试', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090392', '温升测试', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090393', 'EMC 预测试', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090394', '器件失效分析', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-13YJAWAMMS","JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090395', '量产硬件支持', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090308', 3, 2, NULL),
  ('MED090396', '异常测试设计', '["异常场景测试"]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('EXP090397', '整机硬件开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程负责 2 款以上整机产品硬件从开发到量产"}', '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090539', '驱动板卡设计协作', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-1WH79NYC1"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090378 电子整机硬件设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090379 电源树设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090380 显示接口设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090381 摄像头接口设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090382 USB 与 Type-C 接口设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090383 视频接口设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090384 音频电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090385 无线模组集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090386 内存与存储电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090387 显示背光与驱动电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090388 马达与振动器件驱动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090389 硬件评审与设计检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090390 打样与试产跟线 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090391 整机功耗测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090392 温升测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090393 EMC 预测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090394 器件失效分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090395 量产硬件支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090396 异常测试设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090397 整机硬件开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090539 驱动板卡设计协作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 硬件测试专家（职位码: JC-13YJAWAMMS）| 2026-11-29 | 编码区间 SK090398~EXP090416 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000034] R&S 射频与频谱测试资料 | Rohde & Schwarz | https://www.rohde-schwarz.com/ | 覆盖: 24条(新19+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090398', '硬件测试策略制定', '["硬件测试规划"]', 'SKILL', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090399', '测试计划与排期', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090398', 4, 2, NULL),
  ('MED090400', '硬件性能测试', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090398', 4, 2, NULL),
  ('MED090401', '硬件压力测试', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090398', 4, 2, NULL),
  ('MED090402', '寿命与老化测试', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090403', '温循与冷热冲击', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090404', '恒温恒湿试验', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090405', '振动与冲击试验', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090406', '跌落与机械试验', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090407', 'EMC 测试实施', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090408', '射频参数测试基础', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090409', '音频测试', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090410', '成像质量测试', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090411', '测试治具设计', '["工装治具"]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090308', 3, 2, NULL),
  ('TOL090412', '频谱分析仪应用', '[]', 'TOOL', NULL, '["JC-13YJAWAMMS","JC-14LYBIWL9L"]', 'MINED', 'SK090305', 3, 2, '[991000024,991000034]'),
  ('MED090413', '测试报告与缺陷跟踪', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090414', '故障复现分析', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090415', '测试标准解读与应用', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('EXP090416', '硬件测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上整机的硬件测试全流程"}', '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090398 硬件测试策略制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090399 测试计划与排期 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090400 硬件性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090401 硬件压力测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090402 寿命与老化测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090403 温循与冷热冲击 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090404 恒温恒湿试验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090405 振动与冲击试验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090406 跌落与机械试验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090407 EMC 测试实施 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090408 射频参数测试基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090409 音频测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090410 成像质量测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090411 测试治具设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090413 测试报告与缺陷跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090414 故障复现分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090415 测试标准解读与应用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090416 硬件测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 电力电子工程师(低功率电源方向)（职位码: JC-183KGOSYZY）| 2026-11-29 | 编码区间 SK090417~EXP090436 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000032] MathWorks 文档 | MathWorks | https://www.mathworks.com/ | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090417', '电源设计开发', '["电源开发"]', 'SKILL', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('SK090418', 'DC-DC 变换器设计', '["buck/boost设计"]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('SK090419', 'LDO 线性稳压设计', '[]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('SK090420', 'PFC 功率因数校正', '[]', 'SKILL', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('SK090421', '开关电源变压器设计', '["磁件设计"]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('SK090422', '电源控制环路设计', '["环路补偿设计"]', 'SKILL', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('MED090423', '电源 IC 选型', '[]', 'METHOD', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('SK090424', '软启动与保护电路', '["OVP/OCP/OTP保护"]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('MED090425', '电源效率优化', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('MED090426', '电源纹波与噪声测量', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'MINED', 'SK090307', 3, 2, '[991000024]'),
  ('SK090427', '数字电源控制', '[]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('SK090428', '无线充电基础', '[]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('SK090429', 'LED 驱动电源设计', '[]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090430', '电源散热设计', '[]', 'METHOD', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090431', '电源 EMC 优化', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090432', '电源仿真分析', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'MINED', 'SK090307', 3, 2, '[991000032]'),
  ('MED090433', '样机调试', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090434', '能效认证知识', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I","JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090435', '器件降额设计', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('EXP090436', '电源开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上量产电源产品"}', '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090307', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090417 电源设计开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090418 DC-DC 变换器设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090419 LDO 线性稳压设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090420 PFC 功率因数校正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090421 开关电源变压器设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090422 电源控制环路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090423 电源 IC 选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090424 软启动与保护电路 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090425 电源效率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090427 数字电源控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090428 无线充电基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090429 LED 驱动电源设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090430 电源散热设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090431 电源 EMC 优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090433 样机调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090434 能效认证知识 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090435 器件降额设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090436 电源开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 电力电子工程师(大功率电源方向)（职位码: JC-2LSBEWLL1I）| 2026-11-29 | 编码区间 SK090437~MED090478 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000032] MathWorks 文档 | MathWorks | https://www.mathworks.com/ [991000026] Fluke 电气测量资料 | Fluke | https://www.fluke.com/ | 覆盖: 26条(新14+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090437', '大功率电源设计', '["大功率电力电子"]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('SK090438', '三相 PFC 设计', '[]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),
  ('SK090439', '功率器件应用设计', '["IGBT/SiC应用"]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),
  ('SK090440', 'LLC 谐振变换器', '[]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),
  ('SK090441', '三相逆变器设计', '[]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),
  ('SK090442', '数字控制实现', '["DSP数字控制"]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),
  ('MED090443', '功率回路布局', '["功率母排设计"]', 'METHOD', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),
  ('MED090444', '散热器设计与选型', '[]', 'METHOD', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),
  ('SK090445', '绝缘与爬电设计', '[]', 'SKILL', NULL, '["JC-2LSBEWLL1I","JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),
  ('SK090446', '并联均流技术', '[]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),
  ('MED090447', '母线电容选型', '[]', 'METHOD', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),
  ('MED090448', '三相电参数测量', '[]', 'METHOD', NULL, '["JC-2LSBEWLL1I"]', 'MINED', 'SK090307', 3, 2, '[991000026]'),
  ('EXP090449', '大功率电源项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 台以上大功率电源或逆变器整机开发"}', '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090478', 'EMC 整改与调试', '[]', 'METHOD', NULL, '["JC-2LSBEWLL1I","JC-14LYBIWL9L","JC-1WH79NYC1"]', 'LLM_GEN', 'SK090306', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090437 大功率电源设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090438 三相 PFC 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090439 功率器件应用设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090440 LLC 谐振变换器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090441 三相逆变器设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090442 数字控制实现 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090443 功率回路布局 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090444 散热器设计与选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090445 绝缘与爬电设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090446 并联均流技术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090447 母线电容选型 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090449 大功率电源项目经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090478 EMC 整改与调试 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 电气工程师(自动化)（职位码: JC-10J11OVUE8）| 2026-11-29 | 编码区间 SK090450~MED090540 | 来源清单 | 覆盖: 23条(新21+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090450', '电气控制系统设计', '["自动化电控设计"]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('SK090451', 'PLC 编程与应用', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('MED090452', '电气原理图绘制', '[]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('TOL090453', '电气设计软件应用', '["EPLAN应用"]', 'TOOL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('MED090454', '低压电气选型', '["断路器接触器选型"]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('SK090455', '电机控制回路设计', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('SK090456', '变频器应用与调试', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('MED090457', '伺服驱动调试', '[]', 'METHOD', NULL, '["JC-10J11OVUE8","JC-1WH79NYC1"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090458', '现场仪表接线与调试', '[]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('SK090459', '工业总线通信配置', '["Modbus/Profinet配置"]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('SK090460', '人机界面组态', '["HMI组态"]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('MED090461', '电气柜设计与配线', '[]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('SK090462', '数据采集与监控', '["SCADA监控"]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('MED090463', '电气故障诊断', '[]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('MED090464', 'IO 点表管理', '[]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('SK090465', '安全回路与急停设计', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('SK090466', '气动与液压基础', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('SK090467', '机械传动基础', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090468', '电气图纸归档与变更', '[]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('EXP090469', '电气项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 3 个以上自动化项目的电气设计与调试"}', '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090540', '现场调试与支持', '[]', 'METHOD', NULL, '["JC-1WH79NYC1","JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090450 电气控制系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090451 PLC 编程与应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090452 电气原理图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL090453 电气设计软件应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090454 低压电气选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090455 电机控制回路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090456 变频器应用与调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090457 伺服驱动调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090458 现场仪表接线与调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090459 工业总线通信配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090460 人机界面组态 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090461 电气柜设计与配线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090462 数据采集与监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090463 电气故障诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090464 IO 点表管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090465 安全回路与急停设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090466 气动与液压基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090467 机械传动基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090468 电气图纸归档与变更 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090469 电气项目经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090540 现场调试与支持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 EMC工程师（职位码: JC-14LYBIWL9L）| 2026-11-29 | 编码区间 SK090470~EXP090482 | 来源清单 [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000034] R&S 射频与频谱测试资料 | Rohde & Schwarz | https://www.rohde-schwarz.com/ [991000022] IEC 国际电工委员会标准 | IEC | https://www.iec.ch/ [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090470', 'EMC 设计与整改', '["电磁兼容设计"]', 'SKILL', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090471', 'EMC 标准解读', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'MINED', 'SK090470', 4, 2, '[991000022]'),
  ('MED090472', '传导骚扰测试', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),
  ('MED090473', '辐射骚扰测试', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),
  ('MED090474', '静电放电抗扰度测试', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'MINED', 'SK090470', 4, 2, '[991000016]'),
  ('MED090475', '浪涌与 EFT 测试', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),
  ('SK090476', '屏蔽与滤波设计', '[]', 'SKILL', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),
  ('MED090477', '近场测量定位', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),
  ('SK090479', '汽车电子 EMC 要求', '[]', 'SKILL', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),
  ('MED090480', '电波暗室测试知识', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),
  ('MED090481', '认证测试报告编制', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L","JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('EXP090482', 'EMC 工程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 款以上产品的 EMC 设计与认证通过"}', '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090306', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090470 EMC 设计与整改 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090472 传导骚扰测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090473 辐射骚扰测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090475 浪涌与 EFT 测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090476 屏蔽与滤波设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090477 近场测量定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090479 汽车电子 EMC 要求 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090480 电波暗室测试知识 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090481 认证测试报告编制 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090482 EMC 工程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 安规测试工程师（职位码: JC-1PD5NRGCPQ）| 2026-11-29 | 编码区间 MED090483~EXP090499 | 来源清单 [991000022] IEC 国际电工委员会标准 | IEC | https://www.iec.ch/ [991000023] UL Solutions 安全标准 | UL | https://www.ul.com/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED090483', '安规标准解读', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'MINED', 'SK090306', 3, 2, '[991000022,991000023]'),
  ('MED090484', '耐压测试', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090485', '绝缘电阻测试', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090486', '泄漏电流测试', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090487', '接地连续性测试', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090488', '安规温升测试', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090489', '单一故障测试', '["异常工作测试"]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090490', '机械安全评估', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090491', '灼热丝与燃烧测试', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090492', '安规器件认证要求', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('SK090493', '认证流程管理', '["CB/CE/CCC认证"]', 'SKILL', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090494', '认证资料准备', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090493', 4, 2, NULL),
  ('MED090495', '工厂检查支持', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090493', 4, 2, NULL),
  ('MED090496', '标签与说明书合规', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090493', 4, 2, NULL),
  ('MED090497', '安规整改对策', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090498', '产品认证计划', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ","JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('EXP090499', '安规测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 5 款以上产品的安规认证测试"}', '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED090484 耐压测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090485 绝缘电阻测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090486 泄漏电流测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090487 接地连续性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090488 安规温升测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090489 单一故障测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090490 机械安全评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090491 灼热丝与燃烧测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090492 安规器件认证要求 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090493 认证流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090494 认证资料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090495 工厂检查支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090496 标签与说明书合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090497 安规整改对策 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090498 产品认证计划 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090499 安规测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 产品可靠性工程师（职位码: JC-1BIBFXOLBP）| 2026-11-29 | 编码区间 SK090500~MED090551 | 来源清单 [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ [991000033] ReliaSoft 可靠性资源 | ReliaSoft | https://www.reliasoft.com/ | 覆盖: 22条(新14+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090500', '产品可靠性测试', '["可靠性试验"]', 'SKILL', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090501', '可靠性试验方案设计', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),
  ('MED090502', '高加速寿命测试', '["HALT试验"]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),
  ('MED090503', '防护等级与盐雾试验', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),
  ('MED090504', '包装运输试验', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),
  ('MED090505', 'EOS/ESD 测试评估', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'MINED', 'SK090500', 4, 2, '[991000016]'),
  ('MED090506', '可靠性建模与 MTBF', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'MINED', 'SK090306', 3, 2, '[991000033]'),
  ('MED090507', 'FMEA 分析', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090508', '寿命数据统计分析', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),
  ('MED090509', '交付质量标准制定', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),
  ('MED090510', '市场故障分析', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),
  ('MED090511', '抽样检验方案', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),
  ('EXP090512', '可靠性测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 类以上产品的可靠性试验体系搭建"}', '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090551', '检验标准制定', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3","JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090308', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090500 产品可靠性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090501 可靠性试验方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090502 高加速寿命测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090503 防护等级与盐雾试验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090504 包装运输试验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090507 FMEA 分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090508 寿命数据统计分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090509 交付质量标准制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090510 市场故障分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090511 抽样检验方案 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090512 可靠性测试经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090551 检验标准制定 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 可靠性设计工程师（职位码: JC-10Z0BVGJ0P）| 2026-11-29 | 编码区间 SK090513~EXP090526 | 来源清单 [991000033] ReliaSoft 可靠性资源 | ReliaSoft | https://www.reliasoft.com/ [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090513', '可靠性设计', '["可靠性设计评审"]', 'SKILL', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090514', '可靠性设计准则', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('SK090515', '冗余与容错设计', '[]', 'SKILL', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('SK090516', '热可靠性设计', '[]', 'SKILL', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('MED090517', '故障报告与闭环', '["FRACAS闭环"]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('MED090518', '应力仿真分析', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'MINED', 'SK090513', 4, 2, '[991000031]'),
  ('MED090519', '器件可靠性评估', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('MED090520', '板级可靠性设计', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('MED090521', '结构可靠性评估', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('MED090522', '可靠性预计', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('MED090523', '加速试验模型换算', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('MED090524', '元器件认证与筛选', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('MED090525', '系统可靠性分配', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('EXP090526', '可靠性设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在 2 个以上产品线落地可靠性设计准则"}', '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090513 可靠性设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090514 可靠性设计准则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090515 冗余与容错设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090516 热可靠性设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090517 故障报告与闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090519 器件可靠性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090520 板级可靠性设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090521 结构可靠性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090522 可靠性预计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090523 加速试验模型换算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090524 元器件认证与筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090525 系统可靠性分配 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090526 可靠性设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 FPGA高级工程师(伺服驱动器开发)（职位码: JC-1WH79NYC1）| 2026-11-29 | 编码区间 SK090527~EXP090541 | 来源清单 [991000017] AMD(Xilinx) FPGA 自适应计算文档 | AMD | https://docs.amd.com/ [991000006] IEEE Xplore 数字文献库 | IEEE | https://ieeexplore.ieee.org/ [991000032] MathWorks 文档 | MathWorks | https://www.mathworks.com/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090527', 'FPGA 工业应用开发', '["工业FPGA开发"]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'MINED', 'SK090305', 3, 2, '[991000017]'),
  ('SK090528', '伺服驱动器架构', '[]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('SK090529', '磁场定向控制', '["FOC算法实现"]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('SK090530', 'PWM 发生与死区控制', '[]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('SK090531', '编码器接口处理', '["ABI/EnDat接口"]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('SK090532', '工业总线 FPGA 实现', '["EtherCAT实现"]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('SK090533', '高精度 ADC 采样链路', '[]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('SK090534', '保护逻辑设计', '["过流过压保护"]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('MED090535', 'FPGA 仿真验证', '[]', 'METHOD', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('MED090536', '控制算法建模仿真', '[]', 'METHOD', NULL, '["JC-1WH79NYC1"]', 'MINED', 'SK090527', 4, 2, '[991000032]'),
  ('MED090537', '电流环与速度环调试', '[]', 'METHOD', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('SK090538', '功能安全设计基础', '[]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('EXP090541', '伺服驱动开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 款以上伺服驱动器 FPGA 控制系统"}', '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090528 伺服驱动器架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090529 磁场定向控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090530 PWM 发生与死区控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090531 编码器接口处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090532 工业总线 FPGA 实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090533 高精度 ADC 采样链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090534 保护逻辑设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090535 FPGA 仿真验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090537 电流环与速度环调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090538 功能安全设计基础 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090541 伺服驱动开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 NPI高级工程师（职位码: JC-1VS5KWYGA3）| 2026-11-29 | 编码区间 SK090542~EXP090556 | 来源清单 [991000021] IPC 国际电子工业联接协会标准 | IPC | https://www.ipc.org/ | 覆盖: 25条(新14+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090542', 'NPI 新产品导入', '["新品导入"]', 'SKILL', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090308', 3, 2, NULL),
  ('MED090543', '试产计划制定', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090544', '工艺流程设计', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090545', '试产问题闭环', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090546', '钢网设计验证', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090547', '回流焊曲线设定', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090548', 'AOI/X-ray 检验', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090549', '首件确认', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090550', '量产爬坡', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090552', '物料认证替代', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090553', '产线排布评估', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090554', '跨工厂协作', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090555', '试产报告与总结', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('EXP090556', 'NPI 导入经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 款以上产品的试产导入与量产爬坡"}', '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090308', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090542 NPI 新产品导入 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090543 试产计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090544 工艺流程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090545 试产问题闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090546 钢网设计验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090547 回流焊曲线设定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090548 AOI/X-ray 检验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090549 首件确认 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090550 量产爬坡 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090552 物料认证替代 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090553 产线排布评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090554 跨工厂协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090555 试产报告与总结 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090556 NPI 导入经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 电子产品经理（职位码: JC-1OXG52XOTN）| 2026-11-29 | 编码区间 SK090557~EXP090572 | 来源清单 | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090557', '电子产品规划', '["电子产品定义"]', 'SKILL', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090308', 3, 2, NULL),
  ('MED090558', '产品规格书编写', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090559', '竞品拆解分析', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090560', '产品成本目标设定', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090561', '产品项目排期', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090562', '供应链备料计划', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090563', '用户体验评估', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090564', '市场反馈闭环', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090565', 'EOL 管理', '["生命周期终止管理"]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090566', '跨部门产品协同', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090567', '销量数据分析', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090568', '行业展会情报', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090569', '包装与附件定义', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090570', '产品培训物料', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090571', '新品上市复盘', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('EXP090572', '电子产品管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整主导过 2 款以上电子产品从定义到退市"}', '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090308', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090557 电子产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090558 产品规格书编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090559 竞品拆解分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090560 产品成本目标设定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090561 产品项目排期 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090562 供应链备料计划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090563 用户体验评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090564 市场反馈闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090565 EOL 管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090566 跨部门产品协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090567 销量数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090568 行业展会情报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090569 包装与附件定义 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090570 产品培训物料 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090571 新品上市复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090572 电子产品管理经验 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100003] BOSS-021 电子·硬件开发 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-021_电子·硬件开发.sql
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420036~EXP420051 | 来源清单 [998100003] | 覆盖: 16条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420036', '高速信号完整性设计经验', '["信号完整性仿真经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 块以上高速单板的信号完整性仿真与设计"}', '["JC-15GDTPOLZD"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),
  ('EXP420037', '电源效率优化经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上电源产品效率优化并达标量产"}', '["JC-183KGOSYZY"]', 'MINED', 'SK090307', 3, 2, '[998100003]'),
  ('EXP420038', '大功率电源散热设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上大功率电源散热方案设计落地"}', '["JC-2LSBEWLL1I"]', 'MINED', 'SK090307', 3, 2, '[998100003]'),
  ('EXP420039', '自动化产线电气调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 3 条以上自动化产线的电气调试交付"}', '["JC-10J11OVUE8"]', 'MINED', 'SK090307', 3, 2, '[998100003]'),
  ('EXP420040', 'EMC 整改经验', '["电磁兼容整改经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上产品的 EMC 整改并一次通过"}', '["JC-14LYBIWL9L"]', 'MINED', 'SK090306', 3, 2, '[998100003]'),
  ('EXP420041', '安规认证申报经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上产品的安规认证申报并取证"}', '["JC-1PD5NRGCPQ"]', 'MINED', 'SK090306', 3, 2, '[998100003]'),
  ('EXP420042', '产品寿命加速试验经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上产品寿命加速试验方案与判定"}', '["JC-1BIBFXOLBP"]', 'MINED', 'SK090306', 3, 2, '[998100003]'),
  ('EXP420043', '硬件失效分析经验', '["失效分析经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 10 个以上硬件失效分析案例并闭环"}', '["JC-10Z0BVGJ0P"]', 'MINED', 'SK090306', 3, 2, '[998100003]'),
  ('EXP420044', '伺服驱动器调机经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 5 台以上伺服驱动器的现场调机"}', '["JC-1WH79NYC1"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),
  ('EXP420045', '单板调试经验', '["硬件单板调试经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 10 块以上单板的硬件调试与放量"}', '["JC-2BSEQ0CKJP"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),
  ('EXP420046', '嵌入式驱动移植经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过 5 个以上嵌入式驱动的跨平台移植"}', '["JC-2050Z9J8RB"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),
  ('EXP420047', 'MCU 低功耗设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上 MCU 低功耗方案设计并量产"}', '["JC-12TZWPMEKA"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),
  ('EXP420048', '硬件测试用例设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 款以上整机硬件测试用例体系设计"}', '["JC-13YJAWAMMS"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),
  ('EXP420049', '整机热设计经验', '["热设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上整机热设计仿真与实测达标"}', '["JC-15B8IZZEFJ"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),
  ('EXP420050', 'NPI 试产爬坡经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上新品的 NPI 试产爬坡量产"}', '["JC-1VS5KWYGA3"]', 'MINED', 'SK090308', 3, 2, '[998100003]'),
  ('EXP420051', '产品路标规划经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上产品线的路标规划并落地"}', '["JC-1OXG52XOTN"]', 'MINED', 'SK090308', 3, 2, '[998100003]');
COMMIT;
-- [REVIEW] EXP420036 高速信号完整性设计经验 待人工复核
-- [REVIEW] EXP420037 电源效率优化经验 待人工复核
-- [REVIEW] EXP420038 大功率电源散热设计经验 待人工复核
-- [REVIEW] EXP420039 自动化产线电气调试经验 待人工复核
-- [REVIEW] EXP420040 EMC 整改经验 待人工复核
-- [REVIEW] EXP420041 安规认证申报经验 待人工复核
-- [REVIEW] EXP420042 产品寿命加速试验经验 待人工复核
-- [REVIEW] EXP420043 硬件失效分析经验 待人工复核
-- [REVIEW] EXP420044 伺服驱动器调机经验 待人工复核
-- [REVIEW] EXP420045 单板调试经验 待人工复核
-- [REVIEW] EXP420046 嵌入式驱动移植经验 待人工复核
-- [REVIEW] EXP420047 MCU 低功耗设计经验 待人工复核
-- [REVIEW] EXP420048 硬件测试用例设计经验 待人工复核
-- [REVIEW] EXP420049 整机热设计经验 待人工复核
-- [REVIEW] EXP420050 NPI 试产爬坡经验 待人工复核
-- [REVIEW] EXP420051 产品路标规划经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-021 电子·硬件开发 技能树 | 2026-11-29 | N5 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+

-- =============================================================

-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK090304~SK090308 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK090305', '硬件设计与开发技能域', '[]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-2050Z9J8RB","JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090304', 2, 2, NULL),
  ('SK090306', '质量与合规技能域', '[]', 'SKILL', NULL, '["JC-14LYBIWL9L","JC-1PD5NRGCPQ","JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090304', 2, 2, NULL),


  ('SK090308', '产品与制造导入技能域', '[]', 'SKILL', NULL, '["JC-1VS5KWYGA3","JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090304', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK090305 硬件设计与开发技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090306 质量与合规技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090307 电源与电气技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090308 产品与制造导入技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 硬件工程师（职位码: JC-2BSEQ0CKJP）| 2026-11-29 | 编码区间 SK090309~EXP090326 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000025] Tektronix 示波器应用指南 | Tektronix | https://www.tek.com/ [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ | 覆盖: 24条(新18+复用6) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090309', '硬件系统设计', '["整机硬件架构"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),

  ('SK090310', '电路原理图设计', '["原理图绘制"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090309', 4, 2, NULL),

  ('SK090311', '模拟电路设计', '["模拟前端设计"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090312', '电源电路设计', '["LDO/DCDC电路"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),


  ('SK090314', '高速信号电路设计', '["高速接口设计"]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090315', '传感器接口设计', '[]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),


  ('MED090317', '硬件规格书编写', '[]', 'METHOD', NULL, '["JC-2BSEQ0CKJP"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090318', 'BOM 管理与器件替代', '[]', 'METHOD', NULL, '["JC-2BSEQ0CKJP"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),


  ('TOL090320', '示波器与万用表测量', '[]', 'TOOL', NULL, '["JC-2BSEQ0CKJP","JC-12TZWPMEKA","JC-15B8IZZEFJ"]', 'MINED', 'SK090305', 3, 2, '[991000024,991000025]'),
  ('TOL090321', '逻辑分析仪应用', '[]', 'TOOL', NULL, '["JC-2BSEQ0CKJP","JC-2050Z9J8RB"]', 'MINED', 'SK090305', 3, 2, '[991000024]'),


  ('SK090323', 'EMC 设计基础', '[]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('SK090324', '热设计基础', '[]', 'SKILL', NULL, '["JC-2BSEQ0CKJP","JC-183KGOSYZY"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),


  ('EXP090326', '硬件开发实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上电子产品的硬件开发并量产"}', '["JC-2BSEQ0CKJP"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK090310 电路原理图设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090311 模拟电路设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090313 接口电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090314 高速信号电路设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090316 A/D 与 D/A 电路应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090317 硬件规格书编写 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090319 打样与板级调试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090322 硬件问题定位 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090323 EMC 设计基础 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090324 热设计基础 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090326 硬件开发实战经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 嵌入式软件工程师（职位码: JC-2050Z9J8RB）| 2026-11-29 | 编码区间 SK090327~EXP090341 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000029] FreeRTOS 内核文档 | FreeRTOS | https://www.freertos.org/ [991000028] Arm 开发者文档 | Arm | https://developer.arm.com/ | 覆盖: 22条(新15+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090327', '嵌入式软件开发', '["固件开发"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),

  ('SK090328', 'RTOS 应用开发', '["实时操作系统开发"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'MINED', 'SK090327', 4, 2, '[991000029]'),

  ('SK090329', '裸机程序开发', '["前后台程序"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),

  ('SK090330', '驱动程序开发', '["设备驱动"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),

  ('SK090331', '通信协议栈开发', '["协议栈移植"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),

  ('MED090332', '低功耗软件优化', '[]', 'METHOD', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),

  ('TOL090333', '嵌入式调试工具', '["JTAG/SWD调试"]', 'TOOL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),

  ('SK090334', '中断与实时性设计', '[]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),

  ('SK090335', '嵌入式安全基础', '["secure boot"]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),

  ('SK090336', 'ARM 体系结构', '[]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'MINED', 'SK090327', 4, 2, '[991000028]'),

  ('MED090337', '交叉编译与环境搭建', '[]', 'METHOD', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),

  ('SK090338', '物联网云平台对接', '[]', 'SKILL', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),
  ('MED090339', '代码版本管理与协作', '[]', 'METHOD', NULL, '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090327', 4, 2, NULL),


  ('EXP090341', '嵌入式项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上量产产品的嵌入式软件"}', '["JC-2050Z9J8RB"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK090329 裸机程序开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090330 驱动程序开发 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090332 低功耗软件优化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL090333 嵌入式调试工具 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090335 嵌入式安全基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090337 交叉编译与环境搭建 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090339 代码版本管理与协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090340 单元测试与静态分析 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 MCU硬件工程师（职位码: JC-12TZWPMEKA）| 2026-11-29 | 编码区间 SK090342~MED090362 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000025] Tektronix 示波器应用指南 | Tektronix | https://www.tek.com/ [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ [991000030] ST 微控制器文档 | STMicroelectronics | https://www.st.com/ [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ | 覆盖: 22条(新16+复用6) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES

  ('SK090342', 'MCU 硬件设计', '["单片机硬件设计"]', 'SKILL', NULL, '["JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),

  ('SK090343', '单片机外围电路设计', '["晶振复位电路"]', 'SKILL', NULL, '["JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090342', 4, 2, NULL),

  ('MED090344', 'MCU 选型', '["主控选型"]', 'METHOD', NULL, '["JC-12TZWPMEKA"]', 'MINED', 'SK090342', 4, 2, '[991000030]'),

  ('SK090345', '时钟与复位电路设计', '[]', 'SKILL', NULL, '["JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090342', 4, 2, NULL),

  ('SK090346', '电源完整性设计', '["PI设计"]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090342', 4, 2, NULL),

  ('SK090347', '信号完整性设计', '["SI设计"]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),

  ('MED090348', 'PCB 叠层与阻抗控制', '[]', 'METHOD', NULL, '["JC-12TZWPMEKA","JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090342', 4, 2, NULL),

  ('SK090349', '电机驱动电路', '[]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-2LSBEWLL1I","JC-1WH79NYC1"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),

  ('MED090350', '功率器件选型', '[]', 'METHOD', NULL, '["JC-12TZWPMEKA","JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),

  ('SK090351', '充电管理电路设计', '[]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-15B8IZZEFJ","JC-183KGOSYZY"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),

  ('SK090352', '存储电路设计', '["EEPROM/Flash电路"]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),

  ('SK090353', '显示与按键接口电路', '[]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),

  ('SK090354', '隔离与抗干扰设计', '[]', 'SKILL', NULL, '["JC-12TZWPMEKA","JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),

  ('MED090355', '单片机最小系统调试', '[]', 'METHOD', NULL, '["JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090342', 4, 2, NULL),

  ('EXP090356', 'MCU 硬件经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 3 款以上 MCU 板卡硬件设计与量产"}', '["JC-12TZWPMEKA"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),

  ('MED090362', 'SI/PI 仿真分析', '[]', 'METHOD', NULL, '["JC-12TZWPMEKA","JC-15GDTPOLZD"]', 'MINED', 'SK090305', 3, 2, '[991000031]');

COMMIT;

-- [REVIEW] SK090342 MCU 硬件设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090343 单片机外围电路设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090346 电源完整性设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090347 信号完整性设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090349 电机驱动电路 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090350 功率器件选型 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090352 存储电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090353 显示与按键接口电路 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090355 单片机最小系统调试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090356 MCU 硬件经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK090357', 'PCB 设计', '["印制电路板设计"]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),


  ('SK090359', '高速 PCB 设计', '["高速布线"]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('MED090360', '封装库与焊盘建库', '["footprint制作"]', 'METHOD', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),


  ('SK090363', 'PCB 电源地平面设计', '[]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),
  ('SK090364', '刚柔结合板设计', '["FPC设计"]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),

  ('SK090365', 'HDI 板设计', '[]', 'SKILL', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),

  ('MED090366', 'PCB 散热设计', '["散热孔与铜箔"]', 'METHOD', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),

  ('MED090367', 'EMC 布线规范', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD","JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),

  ('MED090368', '拼板与工艺边设计', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),

  ('MED090369', '阻焊与丝印规范', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),

  ('MED090370', 'Gerber 输出与制板对接', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),

  ('MED090371', '板厂选型与成本评估', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),

  ('MED090372', '3D 结构协作', '["结构堆叠协作"]', 'METHOD', NULL, '["JC-15GDTPOLZD","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090357', 4, 2, NULL),

  ('SK090373', 'SMT 工艺知识', '[]', 'SKILL', NULL, '["JC-15GDTPOLZD","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090308', 3, 2, NULL),

  ('TOL090374', 'Altium Designer 应用', '[]', 'TOOL', NULL, '["JC-15GDTPOLZD"]', 'MINED', 'SK090357', 4, 2, '[991000027]'),

  ('TOL090375', 'Allegro 应用', '[]', 'TOOL', NULL, '["JC-15GDTPOLZD"]', 'MINED', 'SK090357', 4, 2, '[991000008]'),

  ('MED090376', 'IPC 标准应用', '[]', 'METHOD', NULL, '["JC-15GDTPOLZD","JC-1VS5KWYGA3"]', 'MINED', 'SK090357', 4, 2, '[991000021]'),

  ('EXP090377', 'PCB 设计交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 10 款以上多层板 PCB 设计并投产"}', '["JC-15GDTPOLZD"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090357 PCB 设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090358 多层板设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090359 高速 PCB 设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090360 封装库与焊盘建库 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090361 布局布线策略 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090363 PCB 电源地平面设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090365 HDI 板设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090366 PCB 散热设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090368 拼板与工艺边设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090369 阻焊与丝印规范 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090371 板厂选型与成本评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090372 3D 结构协作 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP090377 PCB 设计交付经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 硬件开发工程师(EE工程师)（职位码: JC-15B8IZZEFJ）| 2026-11-29 | 编码区间 SK090378~MED090539 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000025] Tektronix 示波器应用指南 | Tektronix | https://www.tek.com/ | 覆盖: 34条(新21+复用13) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090378', '电子整机硬件设计', '["消费电子硬件设计"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090379', '电源树设计', '["电源架构设计"]', 'METHOD', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),


  ('SK090381', '摄像头接口设计', '["MIPI CSI接口"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090382', 'USB 与 Type-C 接口设计', '["Type-C电路"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),


  ('SK090384', '音频电路设计', '["Codec功放电路"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090385', '无线模组集成', '["WiFi/BT模组电路"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),


  ('SK090387', '显示背光与驱动电路', '[]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('SK090388', '马达与振动器件驱动', '["马达驱动电路"]', 'SKILL', NULL, '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),


  ('MED090390', '打样与试产跟线', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090378', 4, 2, NULL),
  ('MED090391', '整机功耗测试', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),

  ('MED090392', '温升测试', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),

  ('MED090393', 'EMC 预测试', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),

  ('MED090394', '器件失效分析', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-13YJAWAMMS","JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),

  ('MED090395', '量产硬件支持', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090308', 3, 2, NULL),

  ('MED090396', '异常测试设计', '["异常场景测试"]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),

  ('EXP090397', '整机硬件开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程负责 2 款以上整机产品硬件从开发到量产"}', '["JC-15B8IZZEFJ"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),

  ('MED090539', '驱动板卡设计协作', '[]', 'METHOD', NULL, '["JC-15B8IZZEFJ","JC-1WH79NYC1"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090378 电子整机硬件设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090379 电源树设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090380 显示接口设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090381 摄像头接口设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090382 USB 与 Type-C 接口设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090383 视频接口设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090384 音频电路设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090385 无线模组集成 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090386 内存与存储电路设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090387 显示背光与驱动电路 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090388 马达与振动器件驱动 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090389 硬件评审与设计检查 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090390 打样与试产跟线 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090391 整机功耗测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090392 温升测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090394 器件失效分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090395 量产硬件支持 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP090397 整机硬件开发经验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090539 驱动板卡设计协作 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK090398', '硬件测试策略制定', '["硬件测试规划"]', 'SKILL', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),


  ('MED090400', '硬件性能测试', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090398', 4, 2, NULL),
  ('MED090401', '硬件压力测试', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090398', 4, 2, NULL),


  ('MED090403', '温循与冷热冲击', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090404', '恒温恒湿试验', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),


  ('MED090406', '跌落与机械试验', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090407', 'EMC 测试实施', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS","JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),


  ('MED090409', '音频测试', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('MED090410', '成像质量测试', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),


  ('TOL090412', '频谱分析仪应用', '[]', 'TOOL', NULL, '["JC-13YJAWAMMS","JC-14LYBIWL9L"]', 'MINED', 'SK090305', 3, 2, '[991000024,991000034]'),
  ('MED090413', '测试报告与缺陷跟踪', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),


  ('MED090415', '测试标准解读与应用', '[]', 'METHOD', NULL, '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
COMMIT;


-- [REVIEW] MED090399 测试计划与排期 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090400 硬件性能测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090401 硬件压力测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090402 寿命与老化测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090403 温循与冷热冲击 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090404 恒温恒湿试验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090405 振动与冲击试验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090406 跌落与机械试验 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090407 EMC 测试实施 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090408 射频参数测试基础 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090409 音频测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090410 成像质量测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090411 测试治具设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090413 测试报告与缺陷跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090414 故障复现分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090415 测试标准解读与应用 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090416 硬件测试经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 电力电子工程师(低功率电源方向)（职位码: JC-183KGOSYZY）| 2026-11-29 | 编码区间 SK090417~EXP090436 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000032] MathWorks 文档 | MathWorks | https://www.mathworks.com/ | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090417', '电源设计开发', '["电源开发"]', 'SKILL', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),

  ('SK090418', 'DC-DC 变换器设计', '["buck/boost设计"]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),

  ('SK090419', 'LDO 线性稳压设计', '[]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),

  ('SK090420', 'PFC 功率因数校正', '[]', 'SKILL', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),

  ('SK090421', '开关电源变压器设计', '["磁件设计"]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),

  ('SK090422', '电源控制环路设计', '["环路补偿设计"]', 'SKILL', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('MED090423', '电源 IC 选型', '[]', 'METHOD', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),


  ('MED090425', '电源效率优化', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090417', 4, 2, NULL),
  ('MED090426', '电源纹波与噪声测量', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'MINED', 'SK090307', 3, 2, '[991000024]'),


  ('SK090428', '无线充电基础', '[]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('SK090429', 'LED 驱动电源设计', '[]', 'SKILL', NULL, '["JC-183KGOSYZY"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),


  ('MED090431', '电源 EMC 优化', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090432', '电源仿真分析', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I"]', 'MINED', 'SK090307', 3, 2, '[991000032]'),


  ('MED090434', '能效认证知识', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I","JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090435', '器件降额设计', '[]', 'METHOD', NULL, '["JC-183KGOSYZY","JC-2LSBEWLL1I","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK090417 电源设计开发 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090419 LDO 线性稳压设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090420 PFC 功率因数校正 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090422 电源控制环路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090423 电源 IC 选型 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090425 电源效率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090427 数字电源控制 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090429 LED 驱动电源设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090430 电源散热设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090431 电源 EMC 优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090433 样机调试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090434 能效认证知识 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090435 器件降额设计 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090436 电源开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 电力电子工程师(大功率电源方向)（职位码: JC-2LSBEWLL1I）| 2026-11-29 | 编码区间 SK090437~MED090478 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000032] MathWorks 文档 | MathWorks | https://www.mathworks.com/ [991000026] Fluke 电气测量资料 | Fluke | https://www.fluke.com/ | 覆盖: 26条(新14+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090437', '大功率电源设计', '["大功率电力电子"]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),

  ('SK090438', '三相 PFC 设计', '[]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),

  ('SK090439', '功率器件应用设计', '["IGBT/SiC应用"]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),

  ('SK090440', 'LLC 谐振变换器', '[]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),

  ('SK090441', '三相逆变器设计', '[]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),

  ('SK090442', '数字控制实现', '["DSP数字控制"]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),

  ('MED090443', '功率回路布局', '["功率母排设计"]', 'METHOD', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),

  ('MED090444', '散热器设计与选型', '[]', 'METHOD', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),

  ('SK090445', '绝缘与爬电设计', '[]', 'SKILL', NULL, '["JC-2LSBEWLL1I","JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),

  ('SK090446', '并联均流技术', '[]', 'SKILL', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),

  ('MED090447', '母线电容选型', '[]', 'METHOD', NULL, '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090437', 4, 2, NULL),

  ('MED090448', '三相电参数测量', '[]', 'METHOD', NULL, '["JC-2LSBEWLL1I"]', 'MINED', 'SK090307', 3, 2, '[991000026]'),

  ('EXP090449', '大功率电源项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 台以上大功率电源或逆变器整机开发"}', '["JC-2LSBEWLL1I"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('MED090478', 'EMC 整改与调试', '[]', 'METHOD', NULL, '["JC-2LSBEWLL1I","JC-14LYBIWL9L","JC-1WH79NYC1"]', 'LLM_GEN', 'SK090306', 3, 2, NULL);


-- [REVIEW] SK090437 大功率电源设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090438 三相 PFC 设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090440 LLC 谐振变换器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090441 三相逆变器设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090443 功率回路布局 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090444 散热器设计与选型 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090446 并联均流技术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090447 母线电容选型 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090478 EMC 整改与调试 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 电气工程师(自动化)（职位码: JC-10J11OVUE8）| 2026-11-29 | 编码区间 SK090450~MED090540 | 来源清单 | 覆盖: 23条(新21+复用2) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090450', '电气控制系统设计', '["自动化电控设计"]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),
  ('SK090451', 'PLC 编程与应用', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),


  ('TOL090453', '电气设计软件应用', '["EPLAN应用"]', 'TOOL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('MED090454', '低压电气选型', '["断路器接触器选型"]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),


  ('SK090456', '变频器应用与调试', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),
  ('MED090457', '伺服驱动调试', '[]', 'METHOD', NULL, '["JC-10J11OVUE8","JC-1WH79NYC1"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),


  ('SK090459', '工业总线通信配置', '["Modbus/Profinet配置"]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),

  ('SK090460', '人机界面组态', '["HMI组态"]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),

  ('MED090461', '电气柜设计与配线', '[]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),

  ('SK090462', '数据采集与监控', '["SCADA监控"]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),

  ('MED090463', '电气故障诊断', '[]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),

  ('MED090464', 'IO 点表管理', '[]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),

  ('SK090465', '安全回路与急停设计', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),

  ('SK090466', '气动与液压基础', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),

  ('SK090467', '机械传动基础', '[]', 'SKILL', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),

  ('MED090468', '电气图纸归档与变更', '[]', 'METHOD', NULL, '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090450', 4, 2, NULL),

  ('EXP090469', '电气项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 3 个以上自动化项目的电气设计与调试"}', '["JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL),

  ('MED090540', '现场调试与支持', '[]', 'METHOD', NULL, '["JC-1WH79NYC1","JC-10J11OVUE8"]', 'LLM_GEN', 'SK090307', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090450 电气控制系统设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090451 PLC 编程与应用 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090452 电气原理图绘制 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL090453 电气设计软件应用 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090454 低压电气选型 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090455 电机控制回路设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090456 变频器应用与调试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090457 伺服驱动调试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090458 现场仪表接线与调试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090459 工业总线通信配置 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090460 人机界面组态 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090461 电气柜设计与配线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090462 数据采集与监控 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090464 IO 点表管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090465 安全回路与急停设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090467 机械传动基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090468 电气图纸归档与变更 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090540 现场调试与支持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 EMC工程师（职位码: JC-14LYBIWL9L）| 2026-11-29 | 编码区间 SK090470~EXP090482 | 来源清单 [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000034] R&S 射频与频谱测试资料 | Rohde & Schwarz | https://www.rohde-schwarz.com/ [991000022] IEC 国际电工委员会标准 | IEC | https://www.iec.ch/ [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090470', 'EMC 设计与整改', '["电磁兼容设计"]', 'SKILL', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090471', 'EMC 标准解读', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'MINED', 'SK090470', 4, 2, '[991000022]'),


  ('MED090473', '辐射骚扰测试', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),
  ('MED090474', '静电放电抗扰度测试', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'MINED', 'SK090470', 4, 2, '[991000016]'),


  ('SK090476', '屏蔽与滤波设计', '[]', 'SKILL', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),

  ('MED090477', '近场测量定位', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),

  ('SK090479', '汽车电子 EMC 要求', '[]', 'SKILL', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),

  ('MED090480', '电波暗室测试知识', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090470', 4, 2, NULL),

  ('MED090481', '认证测试报告编制', '[]', 'METHOD', NULL, '["JC-14LYBIWL9L","JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),

  ('EXP090482', 'EMC 工程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 款以上产品的 EMC 设计与认证通过"}', '["JC-14LYBIWL9L"]', 'LLM_GEN', 'SK090306', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090470 EMC 设计与整改 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090472 传导骚扰测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090473 辐射骚扰测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090475 浪涌与 EFT 测试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090476 屏蔽与滤波设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090477 近场测量定位 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090479 汽车电子 EMC 要求 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090480 电波暗室测试知识 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090481 认证测试报告编制 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090482 EMC 工程经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 安规测试工程师（职位码: JC-1PD5NRGCPQ）| 2026-11-29 | 编码区间 MED090483~EXP090499 | 来源清单 [991000022] IEC 国际电工委员会标准 | IEC | https://www.iec.ch/ [991000023] UL Solutions 安全标准 | UL | https://www.ul.com/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('MED090483', '安规标准解读', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'MINED', 'SK090306', 3, 2, '[991000022,991000023]'),
  ('MED090484', '耐压测试', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),


  ('MED090486', '泄漏电流测试', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090487', '接地连续性测试', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),


  ('MED090489', '单一故障测试', '["异常工作测试"]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('MED090490', '机械安全评估', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),


  ('MED090492', '安规器件认证要求', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('SK090493', '认证流程管理', '["CB/CE/CCC认证"]', 'SKILL', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),


  ('MED090495', '工厂检查支持', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090493', 4, 2, NULL),
  ('MED090496', '标签与说明书合规', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090493', 4, 2, NULL),


  ('MED090498', '产品认证计划', '[]', 'METHOD', NULL, '["JC-1PD5NRGCPQ","JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),
  ('EXP090499', '安规测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 5 款以上产品的安规认证测试"}', '["JC-1PD5NRGCPQ"]', 'LLM_GEN', 'SK090306', 3, 2, NULL);


-- [REVIEW] MED090484 耐压测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090485 绝缘电阻测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090487 接地连续性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090488 安规温升测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090490 机械安全评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090491 灼热丝与燃烧测试 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090493 认证流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090494 认证资料准备 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090495 工厂检查支持 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090496 标签与说明书合规 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090497 安规整改对策 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090498 产品认证计划 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090499 安规测试经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 产品可靠性工程师（职位码: JC-1BIBFXOLBP）| 2026-11-29 | 编码区间 SK090500~MED090551 | 来源清单 [991000016] ANSI/ESD 静电防护标准 | 美国静电放电协会 | https://www.esda.org/ [991000033] ReliaSoft 可靠性资源 | ReliaSoft | https://www.reliasoft.com/ | 覆盖: 22条(新14+复用8) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090500', '产品可靠性测试', '["可靠性试验"]', 'SKILL', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),

  ('MED090501', '可靠性试验方案设计', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),

  ('MED090502', '高加速寿命测试', '["HALT试验"]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),

  ('MED090503', '防护等级与盐雾试验', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),

  ('MED090504', '包装运输试验', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),

  ('MED090505', 'EOS/ESD 测试评估', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'MINED', 'SK090500', 4, 2, '[991000016]'),

  ('MED090506', '可靠性建模与 MTBF', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'MINED', 'SK090306', 3, 2, '[991000033]'),

  ('MED090507', 'FMEA 分析', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP","JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),

  ('MED090508', '寿命数据统计分析', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),

  ('MED090509', '交付质量标准制定', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),

  ('MED090510', '市场故障分析', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),

  ('MED090511', '抽样检验方案', '[]', 'METHOD', NULL, '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090500', 4, 2, NULL),

  ('EXP090512', '可靠性测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 类以上产品的可靠性试验体系搭建"}', '["JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090306', 3, 2, NULL),

  ('MED090551', '检验标准制定', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3","JC-1BIBFXOLBP"]', 'LLM_GEN', 'SK090308', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090500 产品可靠性测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090501 可靠性试验方案设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090503 防护等级与盐雾试验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090504 包装运输试验 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090508 寿命数据统计分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090509 交付质量标准制定 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090511 抽样检验方案 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090512 可靠性测试经验 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 可靠性设计工程师（职位码: JC-10Z0BVGJ0P）| 2026-11-29 | 编码区间 SK090513~EXP090526 | 来源清单 [991000033] ReliaSoft 可靠性资源 | ReliaSoft | https://www.reliasoft.com/ [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED090514', '可靠性设计准则', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),
  ('SK090515', '冗余与容错设计', '[]', 'SKILL', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),

  ('SK090516', '热可靠性设计', '[]', 'SKILL', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),

  ('MED090517', '故障报告与闭环', '["FRACAS闭环"]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),

  ('MED090518', '应力仿真分析', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'MINED', 'SK090513', 4, 2, '[991000031]'),

  ('MED090519', '器件可靠性评估', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),

  ('MED090520', '板级可靠性设计', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),

  ('MED090521', '结构可靠性评估', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),

  ('MED090522', '可靠性预计', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),

  ('MED090523', '加速试验模型换算', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),

  ('MED090524', '元器件认证与筛选', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),

  ('MED090525', '系统可靠性分配', '[]', 'METHOD', NULL, '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090513', 4, 2, NULL),

  ('EXP090526', '可靠性设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在 2 个以上产品线落地可靠性设计准则"}', '["JC-10Z0BVGJ0P"]', 'LLM_GEN', 'SK090306', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090513 可靠性设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090514 可靠性设计准则 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090515 冗余与容错设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090516 热可靠性设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090519 器件可靠性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090520 板级可靠性设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090522 可靠性预计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090523 加速试验模型换算 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090525 系统可靠性分配 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090526 可靠性设计经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK090527', 'FPGA 工业应用开发', '["工业FPGA开发"]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'MINED', 'SK090305', 3, 2, '[991000017]'),


  ('SK090529', '磁场定向控制', '["FOC算法实现"]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('SK090530', 'PWM 发生与死区控制', '[]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),


  ('SK090532', '工业总线 FPGA 实现', '["EtherCAT实现"]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('SK090533', '高精度 ADC 采样链路', '[]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),


  ('MED090535', 'FPGA 仿真验证', '[]', 'METHOD', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),
  ('MED090536', '控制算法建模仿真', '[]', 'METHOD', NULL, '["JC-1WH79NYC1"]', 'MINED', 'SK090527', 4, 2, '[991000032]'),


  ('SK090538', '功能安全设计基础', '[]', 'SKILL', NULL, '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090527', 4, 2, NULL),

  ('EXP090541', '伺服驱动开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 款以上伺服驱动器 FPGA 控制系统"}', '["JC-1WH79NYC1"]', 'LLM_GEN', 'SK090305', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090528 伺服驱动器架构 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090529 磁场定向控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090530 PWM 发生与死区控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090531 编码器接口处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090532 工业总线 FPGA 实现 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090533 高精度 ADC 采样链路 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090534 保护逻辑设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090535 FPGA 仿真验证 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090537 电流环与速度环调试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090538 功能安全设计基础 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090541 伺服驱动开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 NPI高级工程师（职位码: JC-1VS5KWYGA3）| 2026-11-29 | 编码区间 SK090542~EXP090556 | 来源清单 [991000021] IPC 国际电子工业联接协会标准 | IPC | https://www.ipc.org/ | 覆盖: 25条(新14+复用11) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090542', 'NPI 新产品导入', '["新品导入"]', 'SKILL', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090308', 3, 2, NULL),

  ('MED090543', '试产计划制定', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),

  ('MED090544', '工艺流程设计', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),

  ('MED090545', '试产问题闭环', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090546', '钢网设计验证', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),


  ('MED090548', 'AOI/X-ray 检验', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090549', '首件确认', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),


  ('MED090552', '物料认证替代', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('MED090553', '产线排布评估', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),


  ('MED090555', '试产报告与总结', '[]', 'METHOD', NULL, '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090542', 4, 2, NULL),
  ('EXP090556', 'NPI 导入经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 款以上产品的试产导入与量产爬坡"}', '["JC-1VS5KWYGA3"]', 'LLM_GEN', 'SK090308', 3, 2, NULL);


-- [REVIEW] SK090542 NPI 新产品导入 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090543 试产计划制定 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090545 试产问题闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090546 钢网设计验证 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090548 AOI/X-ray 检验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090549 首件确认 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090552 物料认证替代 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090553 产线排布评估 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090554 跨工厂协作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090555 试产报告与总结 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090556 NPI 导入经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-021 电子·硬件开发 × 职位 电子产品经理（职位码: JC-1OXG52XOTN）| 2026-11-29 | 编码区间 SK090557~EXP090572 | 来源清单 | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090557', '电子产品规划', '["电子产品定义"]', 'SKILL', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090308', 3, 2, NULL),

  ('MED090558', '产品规格书编写', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),

  ('MED090559', '竞品拆解分析', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),

  ('MED090560', '产品成本目标设定', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),

  ('MED090561', '产品项目排期', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),

  ('MED090562', '供应链备料计划', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),

  ('MED090563', '用户体验评估', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),

  ('MED090564', '市场反馈闭环', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),

  ('MED090565', 'EOL 管理', '["生命周期终止管理"]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090566', '跨部门产品协同', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),


  ('MED090568', '行业展会情报', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
  ('MED090569', '包装与附件定义', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),


  ('MED090571', '新品上市复盘', '[]', 'METHOD', NULL, '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090557', 4, 2, NULL),
COMMIT;


-- [REVIEW] MED090558 产品规格书编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090559 竞品拆解分析 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090561 产品项目排期 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090562 供应链备料计划 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090564 市场反馈闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090565 EOL 管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090567 销量数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090568 行业展会情报 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090570 产品培训物料 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090571 新品上市复盘 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090572 电子产品管理经验 | LLM_GEN 待人工补充来源



-- =============================================================

-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片

-- 来源登记: [998100003] BOSS-021 电子·硬件开发 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-021_电子·硬件开发.sql

-- BATCH: 行业 BOSS-021 电子·硬件开发 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420036~EXP420051 | 来源清单 [998100003] | 覆盖: 16条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽

-- =============================================================

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('EXP420036', '高速信号完整性设计经验', '["信号完整性仿真经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 块以上高速单板的信号完整性仿真与设计"}', '["JC-15GDTPOLZD"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),

  ('EXP420037', '电源效率优化经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上电源产品效率优化并达标量产"}', '["JC-183KGOSYZY"]', 'MINED', 'SK090307', 3, 2, '[998100003]'),

  ('EXP420038', '大功率电源散热设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上大功率电源散热方案设计落地"}', '["JC-2LSBEWLL1I"]', 'MINED', 'SK090307', 3, 2, '[998100003]'),

  ('EXP420039', '自动化产线电气调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 3 条以上自动化产线的电气调试交付"}', '["JC-10J11OVUE8"]', 'MINED', 'SK090307', 3, 2, '[998100003]'),

  ('EXP420040', 'EMC 整改经验', '["电磁兼容整改经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上产品的 EMC 整改并一次通过"}', '["JC-14LYBIWL9L"]', 'MINED', 'SK090306', 3, 2, '[998100003]'),

  ('EXP420041', '安规认证申报经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上产品的安规认证申报并取证"}', '["JC-1PD5NRGCPQ"]', 'MINED', 'SK090306', 3, 2, '[998100003]'),

  ('EXP420042', '产品寿命加速试验经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上产品寿命加速试验方案与判定"}', '["JC-1BIBFXOLBP"]', 'MINED', 'SK090306', 3, 2, '[998100003]'),
  ('EXP420043', '硬件失效分析经验', '["失效分析经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 10 个以上硬件失效分析案例并闭环"}', '["JC-10Z0BVGJ0P"]', 'MINED', 'SK090306', 3, 2, '[998100003]'),


  ('EXP420045', '单板调试经验', '["硬件单板调试经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 10 块以上单板的硬件调试与放量"}', '["JC-2BSEQ0CKJP"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),
  ('EXP420046', '嵌入式驱动移植经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过 5 个以上嵌入式驱动的跨平台移植"}', '["JC-2050Z9J8RB"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),


  ('EXP420048', '硬件测试用例设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 款以上整机硬件测试用例体系设计"}', '["JC-13YJAWAMMS"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),
  ('EXP420049', '整机热设计经验', '["热设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上整机热设计仿真与实测达标"}', '["JC-15B8IZZEFJ"]', 'MINED', 'SK090305', 3, 2, '[998100003]'),


  ('EXP420051', '产品路标规划经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上产品线的路标规划并落地"}', '["JC-1OXG52XOTN"]', 'MINED', 'SK090308', 3, 2, '[998100003]');
COMMIT;


-- [REVIEW] EXP420037 电源效率优化经验 待人工复核
-- [REVIEW] EXP420038 大功率电源散热设计经验 待人工复核


-- [REVIEW] EXP420040 EMC 整改经验 待人工复核
-- [REVIEW] EXP420041 安规认证申报经验 待人工复核


-- [REVIEW] EXP420043 硬件失效分析经验 待人工复核
-- [REVIEW] EXP420044 伺服驱动器调机经验 待人工复核

-- [REVIEW] EXP420045 单板调试经验 待人工复核

-- [REVIEW] EXP420046 嵌入式驱动移植经验 待人工复核

-- [REVIEW] EXP420047 MCU 低功耗设计经验 待人工复核

-- [REVIEW] EXP420048 硬件测试用例设计经验 待人工复核

-- [REVIEW] EXP420049 整机热设计经验 待人工复核

-- [REVIEW] EXP420050 NPI 试产爬坡经验 待人工复核

-- [REVIEW] EXP420051 产品路标规划经验 待人工复核


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP090416', '硬件测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上整机的硬件测试全流程"}', '["JC-13YJAWAMMS"]', 'LLM_GEN', 'SK090305', 3, 2, NULL),
  ('EXP090572', '电子产品管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整主导过 2 款以上电子产品从定义到退市"}', '["JC-1OXG52XOTN"]', 'LLM_GEN', 'SK090308', 3, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 2 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
