-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-025 计算机硬件 技能树 | 2026-11-29 | N5 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+
-- =============================================================
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK091666~SK091670 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091666', '计算机硬件行业技能域', '["计算机硬件行业","服务器行业"]', 'SKILL', NULL, '["JC-125VJWHOJD","JC-145L7L8AQ8","JC-1AI9S4DLXX"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK091667', '服务器与系统技能域', '[]', 'SKILL', NULL, '["JC-125VJWHOJD","JC-145L7L8AQ8","JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091666', 2, 2, NULL),
  ('SK091668', '部件与工艺技能域', '[]', 'SKILL', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091666', 2, 2, NULL),
  ('SK091669', '散热与结构技能域', '[]', 'SKILL', NULL, '["JC-1BQUD65QQ1","JC-1G3IJVL8IZ","JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091666', 2, 2, NULL),
  ('SK091670', '产品与商务技能域', '[]', 'SKILL', NULL, '["JC-1C5L4LM639","JC-15ZC70ET61","JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091666', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK091666 计算机硬件行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091667 服务器与系统技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091668 部件与工艺技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091669 散热与结构技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091670 产品与商务技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 服务器管理工程师（职位码: JC-125VJWHOJD）| 2026-11-29 | 编码区间 SK091671~EXP091685 | 来源清单 | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091671', '服务器运维管理', '["服务器运维"]', 'SKILL', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('MED091672', '服务器部署与配置', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('SK091673', '带外管理', '["BMC/IPMI"]', 'SKILL', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091674', '系统监控与告警', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091675', '服务器性能调优', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('SK091676', '存储与 RAID 管理', '[]', 'SKILL', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091677', '虚拟化平台支持', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091678', '容器环境支持', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091679', '服务器故障处理', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091680', '硬件更换与扩容', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091681', '补丁与版本管理', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091682', '日志分析与审计', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091683', '上架规范执行', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091684', '配置管理与标准化', '["基线配置"]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('EXP091685', '服务器运维经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运维 500 台以上服务器 1 年以上"}', '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091671 服务器运维管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091672 服务器部署与配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091673 带外管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091674 系统监控与告警 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091675 服务器性能调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091676 存储与 RAID 管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091677 虚拟化平台支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091678 容器环境支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091679 服务器故障处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091680 硬件更换与扩容 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091681 补丁与版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091682 日志分析与审计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091683 上架规范执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091684 配置管理与标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091685 服务器运维经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 AI服务器硬件工程师（职位码: JC-145L7L8AQ8）| 2026-11-29 | 编码区间 SK091686~EXP091700 | 来源清单 [991000057] UEFI 规范 | UEFI Forum | https://uefi.org/specifications | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091686', 'AI 服务器硬件设计', '["GPU服务器硬件"]', 'SKILL', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('SK091687', 'GPU 系统架构设计', '[]', 'SKILL', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('SK091688', '高速互联拓扑设计', '["PCIe/NVLink互联"]', 'SKILL', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('MED091689', '固件协作开发', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'MINED', 'SK091686', 4, 2, '[991000057]'),
  ('SK091690', '供电与 VR 设计', '[]', 'SKILL', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('MED091691', '风冷散热设计', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8","JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('MED091692', '机箱协作设计', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('MED091693', 'BMC 接口联调', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('MED091694', '整机功耗评估', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('MED091695', '服务器可靠性测试', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('MED091696', '服务器认证支持', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('MED091697', '云厂商联调支持', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('MED091698', '整机装配与调试', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('MED091699', 'GPU 健康诊断', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('EXP091700', 'AI 服务器硬件经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上 AI 服务器整机硬件开发"}', '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091686 AI 服务器硬件设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091687 GPU 系统架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091688 高速互联拓扑设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091690 供电与 VR 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091691 风冷散热设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091692 机箱协作设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091693 BMC 接口联调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091694 整机功耗评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091695 服务器可靠性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091696 服务器认证支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091697 云厂商联调支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091698 整机装配与调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091699 GPU 健康诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091700 AI 服务器硬件经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 硬件研发工程师(主板)（职位码: JC-1AI9S4DLXX）| 2026-11-29 | 编码区间 SK091701~EXP091714 | 来源清单 [991000059] PCI-SIG 规范 | PCI-SIG | https://pcisig.com/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091701', '主板硬件设计', '["服务器主板"]', 'SKILL', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('SK091702', 'CPU 供电电路', '[]', 'SKILL', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),
  ('SK091703', '主板时钟复位', '[]', 'SKILL', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),
  ('MED091704', 'DIMM 布线设计', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),
  ('MED091705', 'PCIe 电路设计', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'MINED', 'SK091701', 4, 2, '[991000059]'),
  ('MED091706', '存储接口电路', '["SATA/M.2接口"]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),
  ('MED091707', '网卡 USB 电路', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),
  ('MED091708', 'BIOS 硬件调试支持', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),
  ('SK091709', '电源时序设计', '[]', 'SKILL', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),
  ('SK091710', '监控与传感电路', '[]', 'SKILL', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),
  ('MED091711', '主板散热配合', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),
  ('MED091712', '电源纹波测量', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('MED091713', '时序测量与分析', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('EXP091714', '主板硬件经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 3 款以上主板设计并量产"}', '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091701 主板硬件设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091702 CPU 供电电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091703 主板时钟复位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091704 DIMM 布线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091706 存储接口电路 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091707 网卡 USB 电路 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091708 BIOS 硬件调试支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091709 电源时序设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091710 监控与传感电路 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091711 主板散热配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091712 电源纹波测量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091713 时序测量与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091714 主板硬件经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 BIOS开发工程师（职位码: JC-17P6O7JQXG）| 2026-11-29 | 编码区间 SK091715~EXP091734 | 来源清单 [991000057] UEFI 规范 | UEFI Forum | https://uefi.org/specifications | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091715', 'BIOS 固件开发', '["BIOS固件"]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'MINED', 'SK091667', 3, 2, '[991000057]'),
  ('SK091716', 'BIOS 开发', '[]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('SK091717', 'UEFI 规范与架构', '[]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'MINED', 'SK091715', 4, 2, '[991000057]'),
  ('SK091718', 'ACPI 电源管理', '[]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'MINED', 'SK091715', 4, 2, '[991000057]'),
  ('SK091719', '启动引导流程', '[]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091720', 'BIOS Setup 开发', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('SK091721', '选项 ROM 支持', '[]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091722', '内存初始化调试', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091723', 'BMC 联动开发', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('SK091724', '安全启动与签名', '[]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091725', 'BIOS 刷新机制', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091726', 'SMBIOS 信息管理', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091727', '调试接口配置', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091728', 'BIOS 兼容性测试', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091729', 'BIOS 问题定位', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091730', '启动速度优化', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091731', 'BIOS 发布管理', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091732', 'BIOS 自动化测试', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('MED091733', 'ODM 协作', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),
  ('EXP091734', 'BIOS 开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 个以上平台 BIOS 量产版本"}', '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091716 BIOS 开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091719 启动引导流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091720 BIOS Setup 开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091721 选项 ROM 支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091722 内存初始化调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091723 BMC 联动开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091724 安全启动与签名 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091725 BIOS 刷新机制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091726 SMBIOS 信息管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091727 调试接口配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091728 BIOS 兼容性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091729 BIOS 问题定位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091730 启动速度优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091731 BIOS 发布管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091732 BIOS 自动化测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091733 ODM 协作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091734 BIOS 开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 Linux驱动工程师（职位码: JC-1IBKBCFACF）| 2026-11-29 | 编码区间 SK091735~EXP091752 | 来源清单 [991000059] PCI-SIG 规范 | PCI-SIG | https://pcisig.com/ | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091735', 'Linux 驱动开发', '["内核驱动"]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('SK091736', 'Linux 内核架构', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('SK091737', '字符与块设备驱动', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('SK091738', '网络驱动开发', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('SK091739', 'PCI/PCIe 驱动', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'MINED', 'SK091735', 4, 2, '[991000059]'),
  ('SK091740', '中断与 DMA 处理', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('SK091741', '设备树与 ACPI', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('SK091742', '用户态与内核态通信', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('SK091743', '电源管理驱动', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('SK091744', '内存管理子系统', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('MED091745', '固件加载机制', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('MED091746', '热插拔支持', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('TOL091747', '内核调试技术', '[]', 'TOOL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('MED091748', '内核性能剖析', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('MED091749', '并发与锁优化', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('MED091750', '驱动测试与验证', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('MED091751', '驱动文档编写', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('EXP091752', '驱动开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 个以上进入内核或产品线的驱动"}', '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091735 Linux 驱动开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091736 Linux 内核架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091737 字符与块设备驱动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091738 网络驱动开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091740 中断与 DMA 处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091741 设备树与 ACPI | LLM_GEN 待人工补充来源
-- [REVIEW] SK091742 用户态与内核态通信 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091743 电源管理驱动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091744 内存管理子系统 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091745 固件加载机制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091746 热插拔支持 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL091747 内核调试技术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091748 内核性能剖析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091749 并发与锁优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091750 驱动测试与验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091751 驱动文档编写 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091752 驱动开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 负载均衡产品高级开发工程师(服务器)（职位码: JC-16WPC4IZGM）| 2026-11-29 | 编码区间 SK091753~EXP091769 | 来源清单 | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091753', '负载均衡开发', '["LB产品开发"]', 'SKILL', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('SK091754', '四层负载均衡', '[]', 'SKILL', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('SK091755', '七层负载均衡', '[]', 'SKILL', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('SK091756', '健康检查机制', '[]', 'SKILL', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('SK091757', '会话保持技术', '[]', 'SKILL', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('SK091758', '全局负载调度', '["DNS/GSLB调度"]', 'SKILL', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091759', '转发性能优化', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091760', 'SSL 加速处理', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091761', '网络协议栈优化', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091762', '容器化交付', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091763', 'LB 监控告警', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091764', '故障注入演练', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091765', '代码评审实践', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091766', '灰度与回滚策略', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('MED091767', '容量评估与压测', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('MED091768', '多活与容灾设计', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('EXP091769', 'LB 开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 个以上上线运行的 LB 版本"}', '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091753 负载均衡开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091754 四层负载均衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091755 七层负载均衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091756 健康检查机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091757 会话保持技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091758 全局负载调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091759 转发性能优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091760 SSL 加速处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091761 网络协议栈优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091762 容器化交付 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091763 LB 监控告警 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091764 故障注入演练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091765 代码评审实践 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091766 灰度与回滚策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091767 容量评估与压测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091768 多活与容灾设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091769 LB 开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 SSD兼容性测试工程师（职位码: JC-1AGIXZVFJU）| 2026-11-29 | 编码区间 SK091770~EXP091785 | 来源清单 [991000058] NVM Express 规范 | NVM Express | https://nvmexpress.org/ [991000059] PCI-SIG 规范 | PCI-SIG | https://pcisig.com/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091770', 'SSD 兼容性测试', '["存储兼容性"]', 'SKILL', NULL, '["JC-1AGIXZVFJU"]', 'MINED', 'SK091667', 3, 2, '[991000058]'),
  ('SK091771', 'NVMe 协议测试', '[]', 'SKILL', NULL, '["JC-1AGIXZVFJU"]', 'MINED', 'SK091770', 4, 2, '[991000058]'),
  ('SK091772', 'SATA 协议测试', '[]', 'SKILL', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091773', 'PCIe 一致性测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'MINED', 'SK091770', 4, 2, '[991000059]'),
  ('MED091774', '兼容性测试平台', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091775', '多平台适配测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091776', 'SSD 性能测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091777', 'SSD 稳定性测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091778', '掉电保护测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091779', 'SSD 固件验证', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091780', 'SSD 温度功耗测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091781', 'SSD 耐久测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091782', 'SSD 安全功能测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091783', '分区对齐验证', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('MED091784', '工具链与脚本开发', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('EXP091785', 'SSD 测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 30 款以上 SSD 与平台兼容性认证"}', '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091772 SATA 协议测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091774 兼容性测试平台 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091775 多平台适配测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091776 SSD 性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091777 SSD 稳定性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091778 掉电保护测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091779 SSD 固件验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091780 SSD 温度功耗测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091781 SSD 耐久测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091782 SSD 安全功能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091783 分区对齐验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091784 工具链与脚本开发 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091785 SSD 测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 GPU服务器维修工程师(华鑫)（职位码: JC-18JH7HXNIL）| 2026-11-29 | 编码区间 SK091786~EXP091798 | 来源清单 | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091786', 'GPU 服务器维修', '["服务器维修"]', 'SKILL', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('MED091787', '故障诊断定位', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),
  ('MED091788', 'GPU 模组更换', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),
  ('MED091789', '部件更换作业', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),
  ('MED091790', 'BMC 日志分析', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),
  ('MED091791', '修后整机测试', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),
  ('MED091792', '驱动固件恢复', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),
  ('MED091793', '液冷组件维护', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),
  ('MED091794', '维修记录管理', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),
  ('MED091795', '显存与散热检查', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('MED091796', '线缆与背板检查', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('MED091797', '现场服务规范', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('EXP091798', '服务器维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"维修服务器板卡 300 块以上且返修率达标"}', '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091786 GPU 服务器维修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091787 故障诊断定位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091788 GPU 模组更换 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091789 部件更换作业 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091790 BMC 日志分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091791 修后整机测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091792 驱动固件恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091793 液冷组件维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091794 维修记录管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091795 显存与散热检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091796 线缆与背板检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091797 现场服务规范 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091798 服务器维修经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 整机生产工艺工程师（职位码: JC-1IE5964XUL）| 2026-11-29 | 编码区间 SK091799~EXP091812 | 来源清单 | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091799', '整机生产工艺', '["整机工艺"]', 'SKILL', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091668', 3, 2, NULL),
  ('MED091800', '装配工艺设计', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091801', 'SOP 编制', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091802', '产线节拍优化', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091803', '装配不良分析', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091804', '扭矩规范管理', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091805', '打包与包装工艺', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091806', '烤机流程管理', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091807', '直通率提升', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091808', '研发制造协同', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091809', '工装治具设计', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091668', 3, 2, NULL),
  ('MED091810', '静电与无尘管理', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091668', 3, 2, NULL),
  ('MED091811', '工艺文件培训', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091668', 3, 2, NULL),
  ('EXP091812', '整机工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 2 款以上整机的工艺导入与爬坡"}', '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091668', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091799 整机生产工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091800 装配工艺设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091801 SOP 编制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091802 产线节拍优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091803 装配不良分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091804 扭矩规范管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091805 打包与包装工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091806 烤机流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091807 直通率提升 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091808 研发制造协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091809 工装治具设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091810 静电与无尘管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091811 工艺文件培训 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091812 整机工艺经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 金刚石散热材料研发工程师（职位码: JC-1BQUD65QQ1）| 2026-11-29 | 编码区间 SK091813~EXP091824 | 来源清单 [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091813', '散热材料研发', '["热管理材料"]', 'SKILL', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),
  ('SK091814', '金刚石热材特性', '[]', 'SKILL', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091815', '复合热材制备', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091816', '热导率测试', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091817', '热材可靠性评估', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091818', '封装热界面配合', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091819', '界面热阻分析', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091820', '烧结与钎焊工艺', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091821', '热材成本分析', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091822', '热材供应商管理', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091823', '实验设计与 DOE', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),
  ('EXP091824', '热材研发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 1 项以上新型热材从实验室到中试"}', '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091669', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091813 散热材料研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091814 金刚石热材特性 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091815 复合热材制备 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091816 热导率测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091817 热材可靠性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091818 封装热界面配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091819 界面热阻分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091820 烧结与钎焊工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091821 热材成本分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091822 热材供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091823 实验设计与 DOE | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091824 热材研发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 散热设计工程师（职位码: JC-1G3IJVL8IZ）| 2026-11-29 | 编码区间 SK091825~EXP091841 | 来源清单 [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ [991000060] 数据中心热管理指南 | ASHRAE | https://www.ashrae.org/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091825', '散热设计', '["热设计"]', 'SKILL', NULL, '["JC-1G3IJVL8IZ"]', 'MINED', 'SK091669', 3, 2, '[991000060]'),
  ('MED091826', '热阻网络分析', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('SK091827', '液冷系统基础', '[]', 'SKILL', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('SK091828', '热管与均温板', '[]', 'SKILL', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091829', '风扇选型与调速', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('SK091830', 'TIM 材料应用', '["导热界面材料"]', 'SKILL', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091831', '温度场测试', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091832', '风噪与风量平衡', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091833', '服务器散热规范', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091834', '散热结构协作', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091835', '无风扇散热设计', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091836', '热设计规范编写', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091837', '高温环境散热', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091838', '热预算分配', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091839', '风洞测试配合', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),
  ('MED091840', '红外热像测试', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),
  ('EXP091841', '散热设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 5 款以上整机散热设计并量产"}', '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091669', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED091826 热阻网络分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091827 液冷系统基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091828 热管与均温板 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091829 风扇选型与调速 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091830 TIM 材料应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091831 温度场测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091832 风噪与风量平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091833 服务器散热规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091834 散热结构协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091835 无风扇散热设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091836 热设计规范编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091837 高温环境散热 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091838 热预算分配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091839 风洞测试配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091840 红外热像测试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091841 散热设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 结构设计工程师(服务器电源)（职位码: JC-1HDX3HEDJE）| 2026-11-29 | 编码区间 SK091842~EXP091856 | 来源清单 | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091842', '电源结构设计', '["PSU结构"]', 'SKILL', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),
  ('SK091843', '电源外壳结构', '[]', 'SKILL', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091844', '电源风道设计', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091845', '绝缘结构设计', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091846', '端子布局设计', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091847', '安规结构配合', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091848', '钣金结构设计', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091849', '模具评审配合', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091850', '结构振动评估', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091851', '结构样机试装', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091852', '结构成本平衡', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('SK091853', '冗余电源框架', '[]', 'SKILL', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091854', '热插拔结构设计', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091855', '包装运输配合', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('EXP091856', '电源结构经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 3 款以上电源结构设计与量产"}', '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091669', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091842 电源结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091843 电源外壳结构 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091844 电源风道设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091845 绝缘结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091846 端子布局设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091847 安规结构配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091848 钣金结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091849 模具评审配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091850 结构振动评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091851 结构样机试装 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091852 结构成本平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091853 冗余电源框架 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091854 热插拔结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091855 包装运输配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091856 电源结构经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 液冷散热产品经理（职位码: JC-1LC0AO3ANT）| 2026-11-29 | 编码区间 SK091857~EXP091873 | 来源清单 [991000060] 数据中心热管理指南 | ASHRAE | https://www.ashrae.org/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091857', '液冷技术产品化', '["液冷产品"]', 'SKILL', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),
  ('SK091858', '冷板式液冷方案', '[]', 'SKILL', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('SK091859', '浸没式液冷方案', '[]', 'SKILL', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('SK091860', '管路与快接头设计', '[]', 'SKILL', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091861', '冷却液选型', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091862', '液冷整机架构', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091863', '机柜液冷方案', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091864', '液冷运维方案', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091865', '漏液检测与防护', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091866', '液冷标准与规范', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'MINED', 'SK091857', 4, 2, '[991000060]'),
  ('MED091867', '数据中心适配', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091868', '成本与 TCO 分析', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091869', '液冷供应链管理', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091870', '液冷试点项目', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091871', '液冷生态合作', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091872', '水质与过滤管理', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),
  ('EXP091873', '液冷产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 1 条以上液冷产品线落地"}', '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091669', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091857 液冷技术产品化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091858 冷板式液冷方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091859 浸没式液冷方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091860 管路与快接头设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091861 冷却液选型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091862 液冷整机架构 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091863 机柜液冷方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091864 液冷运维方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091865 漏液检测与防护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091867 数据中心适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091868 成本与 TCO 分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091869 液冷供应链管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091870 液冷试点项目 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091871 液冷生态合作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091872 水质与过滤管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091873 液冷产品经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 企业级SSD产品经理（职位码: JC-1C5L4LM639）| 2026-11-29 | 编码区间 SK091874~EXP091888 | 来源清单 [991000058] NVM Express 规范 | NVM Express | https://nvmexpress.org/ [991000005] JEDEC 固态技术协会标准 | JEDEC | https://www.jedec.org/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091874', 'SSD 产品规划', '["存储产品规划"]', 'SKILL', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091670', 3, 2, NULL),
  ('MED091875', '存储市场分析', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('MED091876', '客户需求分析', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('MED091877', 'SSD 定价策略', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('MED091878', 'SSD 生命周期管理', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('MED091879', '软硬件路线规划', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('MED091880', '质保与 RMA 策略', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('MED091881', '客户准入认证', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('MED091882', 'SSD 量产支持', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('MED091883', '销售培训赋能', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('SK091884', '云与数据库场景', '[]', 'SKILL', NULL, '["JC-1C5L4LM639"]', 'MINED', 'SK091874', 4, 2, '[991000058]'),
  ('MED091885', '标准组织参与', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'MINED', 'SK091874', 4, 2, '[991000005]'),
  ('MED091886', '颗粒行情跟踪', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('MED091887', '生态伙伴认证', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),
  ('EXP091888', 'SSD 产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上企业级 SSD 产品定义到量产"}', '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091670', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091874 SSD 产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091875 存储市场分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091876 客户需求分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091877 SSD 定价策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091878 SSD 生命周期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091879 软硬件路线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091880 质保与 RMA 策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091881 客户准入认证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091882 SSD 量产支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091883 销售培训赋能 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091886 颗粒行情跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091887 生态伙伴认证 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091888 SSD 产品经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 销售经理(服务器)（职位码: JC-15ZC70ET61）| 2026-11-29 | 编码区间 SK091889~EXP091905 | 来源清单 | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091889', '服务器销售管理', '["服务器销售"]', 'SKILL', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091670', 3, 2, NULL),
  ('MED091890', '客户开发管理', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091891', '渠道与分销管理', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091892', '配置单报价', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091893', '投标与集采响应', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091894', '交付回款管理', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091895', '备货计划管理', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091896', '市场情报收集', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091897', '原厂协同销售', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091898', '行业客户开拓', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091899', '目标与复盘', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091900', '售前资源调配', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('SK091901', '服务器配置知识', '[]', 'SKILL', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091902', '行业趋势解读', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091903', '展会与市场活动', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('MED091904', '客户账期管理', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),
  ('EXP091905', '服务器销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度服务器销售业绩达标 2 年以上"}', '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091670', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091889 服务器销售管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091890 客户开发管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091891 渠道与分销管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091892 配置单报价 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091893 投标与集采响应 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091894 交付回款管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091895 备货计划管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091896 市场情报收集 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091897 原厂协同销售 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091898 行业客户开拓 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091899 目标与复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091900 售前资源调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091901 服务器配置知识 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091902 行业趋势解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091903 展会与市场活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091904 客户账期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091905 服务器销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 服务器类采购商务经理（职位码: JC-1BGJOJ2EXN）| 2026-11-29 | 编码区间 SK091906~EXP091922 | 来源清单 | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091906', '服务器采购管理', '["硬件采购"]', 'SKILL', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091670', 3, 2, NULL),
  ('MED091907', '供应商开发评估', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091908', '询比价与议价', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091909', '采购合同谈判', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091910', '交期跟踪管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091911', '品质与索赔', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091912', '采购降本管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091913', '采购计划对接', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091914', '供应商绩效评估', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091915', '进出口报关配合', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091916', '呆滞物料管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091917', '招采合规管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091918', '样品与小批量管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091919', '供应商大会与沟通', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091920', '关键器件战略备货', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091921', '付款与账期管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('EXP091922', '采购经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导服务器类物料采购 2 年以上且降本达标"}', '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091670', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091906 服务器采购管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091907 供应商开发评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091908 询比价与议价 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091909 采购合同谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091910 交期跟踪管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091911 品质与索赔 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091912 采购降本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091913 采购计划对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091914 供应商绩效评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091915 进出口报关配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091916 呆滞物料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091917 招采合规管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091918 样品与小批量管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091919 供应商大会与沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091920 关键器件战略备货 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091921 付款与账期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091922 采购经验 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100007] BOSS-025 计算机硬件 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-025_计算机硬件.sql
-- BATCH: 行业 BOSS-025 计算机硬件 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420100~EXP420115 | 来源清单 [998100007] | 覆盖: 16条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420100', '服务器集群部署经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 10 套以上服务器集群的部署与调优"}', '["JC-125VJWHOJD"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420101', 'AI 服务器整机调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 台以上 AI 服务器的整机调试交付"}', '["JC-145L7L8AQ8"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420102', '服务器主板设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上服务器主板的原理图与Layout"}', '["JC-1AI9S4DLXX"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420103', 'BIOS 固件适配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 10 款以上服务器平台的 BIOS 固件适配"}', '["JC-17P6O7JQXG"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420104', 'Linux 内核驱动开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上 Linux 内核驱动的开发合入"}', '["JC-1IBKBCFACF"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420105', '负载均衡调优经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上负载均衡集群的性能调优"}', '["JC-16WPC4IZGM"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420106', 'SSD 固件兼容性测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 20 款以上 SSD 固件兼容性测试与报告"}', '["JC-1AGIXZVFJU"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420107', 'GPU 服务器板卡维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 100 块以上 GPU 服务器板卡的元件级维修"}', '["JC-18JH7HXNIL"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420108', '整机装配工艺优化经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 条以上整机装配工艺的优化与放量"}', '["JC-1IE5964XUL"]', 'MINED', 'SK091668', 3, 2, '[998100007]'),
  ('EXP420109', '散热材料配方验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上散热材料配方的验证与定型"}', '["JC-1BQUD65QQ1"]', 'MINED', 'SK091669', 3, 2, '[998100007]'),
  ('EXP420110', '风冷散热仿真经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 10 款以上整机风冷散热的仿真与实测"}', '["JC-1G3IJVL8IZ"]', 'MINED', 'SK091669', 3, 2, '[998100007]'),
  ('EXP420111', '电源结构堆叠设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 款以上服务器电源的结构堆叠设计"}', '["JC-1HDX3HEDJE"]', 'MINED', 'SK091669', 3, 2, '[998100007]'),
  ('EXP420112', '液冷方案落地经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上液冷散热方案的落地部署"}', '["JC-1LC0AO3ANT"]', 'MINED', 'SK091669', 3, 2, '[998100007]'),
  ('EXP420113', '企业级 SSD 路标规划经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上企业级 SSD 产品的路标规划"}', '["JC-1C5L4LM639"]', 'MINED', 'SK091670', 3, 2, '[998100007]'),
  ('EXP420114', '服务器大客户方案销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上服务器大客户方案销售并签单"}', '["JC-15ZC70ET61"]', 'MINED', 'SK091670', 3, 2, '[998100007]'),
  ('EXP420115', '服务器供应商比价经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 20 个以上服务器类供应商的比价与谈判"}', '["JC-1BGJOJ2EXN"]', 'MINED', 'SK091670', 3, 2, '[998100007]');
COMMIT;
-- [REVIEW] EXP420100 服务器集群部署经验 待人工复核
-- [REVIEW] EXP420101 AI 服务器整机调试经验 待人工复核
-- [REVIEW] EXP420102 服务器主板设计经验 待人工复核
-- [REVIEW] EXP420103 BIOS 固件适配经验 待人工复核
-- [REVIEW] EXP420104 Linux 内核驱动开发经验 待人工复核
-- [REVIEW] EXP420105 负载均衡调优经验 待人工复核
-- [REVIEW] EXP420106 SSD 固件兼容性测试经验 待人工复核
-- [REVIEW] EXP420107 GPU 服务器板卡维修经验 待人工复核
-- [REVIEW] EXP420108 整机装配工艺优化经验 待人工复核
-- [REVIEW] EXP420109 散热材料配方验证经验 待人工复核
-- [REVIEW] EXP420110 风冷散热仿真经验 待人工复核
-- [REVIEW] EXP420111 电源结构堆叠设计经验 待人工复核
-- [REVIEW] EXP420112 液冷方案落地经验 待人工复核
-- [REVIEW] EXP420113 企业级 SSD 路标规划经验 待人工复核
-- [REVIEW] EXP420114 服务器大客户方案销售经验 待人工复核
-- [REVIEW] EXP420115 服务器供应商比价经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-025 计算机硬件 技能树 | 2026-11-29 | N5 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+

-- =============================================================

-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK091666~SK091670 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK091667', '服务器与系统技能域', '[]', 'SKILL', NULL, '["JC-125VJWHOJD","JC-145L7L8AQ8","JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091666', 2, 2, NULL),
  ('SK091668', '部件与工艺技能域', '[]', 'SKILL', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091666', 2, 2, NULL),


  ('SK091670', '产品与商务技能域', '[]', 'SKILL', NULL, '["JC-1C5L4LM639","JC-15ZC70ET61","JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091666', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK091667 服务器与系统技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091668 部件与工艺技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091669 散热与结构技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091670 产品与商务技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 服务器管理工程师（职位码: JC-125VJWHOJD）| 2026-11-29 | 编码区间 SK091671~EXP091685 | 来源清单 | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091671', '服务器运维管理', '["服务器运维"]', 'SKILL', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),

  ('MED091672', '服务器部署与配置', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),

  ('SK091673', '带外管理', '["BMC/IPMI"]', 'SKILL', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091674', '系统监控与告警', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),


  ('SK091676', '存储与 RAID 管理', '[]', 'SKILL', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091677', '虚拟化平台支持', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),


  ('MED091679', '服务器故障处理', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091680', '硬件更换与扩容', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),


  ('MED091682', '日志分析与审计', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),
  ('MED091683', '上架规范执行', '[]', 'METHOD', NULL, '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091671', 4, 2, NULL),


  ('EXP091685', '服务器运维经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运维 500 台以上服务器 1 年以上"}', '["JC-125VJWHOJD"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;


-- [REVIEW] MED091672 服务器部署与配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091673 带外管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091675 服务器性能调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091676 存储与 RAID 管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091678 容器环境支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091679 服务器故障处理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091680 硬件更换与扩容 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091681 补丁与版本管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091682 日志分析与审计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091683 上架规范执行 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091684 配置管理与标准化 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091685 服务器运维经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 AI服务器硬件工程师（职位码: JC-145L7L8AQ8）| 2026-11-29 | 编码区间 SK091686~EXP091700 | 来源清单 [991000057] UEFI 规范 | UEFI Forum | https://uefi.org/specifications | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091686', 'AI 服务器硬件设计', '["GPU服务器硬件"]', 'SKILL', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),

  ('SK091687', 'GPU 系统架构设计', '[]', 'SKILL', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),

  ('SK091688', '高速互联拓扑设计', '["PCIe/NVLink互联"]', 'SKILL', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),

  ('MED091689', '固件协作开发', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'MINED', 'SK091686', 4, 2, '[991000057]'),

  ('SK091690', '供电与 VR 设计', '[]', 'SKILL', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),

  ('MED091691', '风冷散热设计', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8","JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),

  ('MED091692', '机箱协作设计', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),

  ('MED091693', 'BMC 接口联调', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),

  ('MED091694', '整机功耗评估', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),

  ('MED091695', '服务器可靠性测试', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),


  ('MED091697', '云厂商联调支持', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091686', 4, 2, NULL),
  ('MED091698', '整机装配与调试', '[]', 'METHOD', NULL, '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),


  ('EXP091700', 'AI 服务器硬件经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上 AI 服务器整机硬件开发"}', '["JC-145L7L8AQ8"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK091687 GPU 系统架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091688 高速互联拓扑设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091691 风冷散热设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091692 机箱协作设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091694 整机功耗评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091695 服务器可靠性测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091697 云厂商联调支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091698 整机装配与调试 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP091700 AI 服务器硬件经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 硬件研发工程师(主板)（职位码: JC-1AI9S4DLXX）| 2026-11-29 | 编码区间 SK091701~EXP091714 | 来源清单 [991000059] PCI-SIG 规范 | PCI-SIG | https://pcisig.com/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091701', '主板硬件设计', '["服务器主板"]', 'SKILL', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),

  ('SK091702', 'CPU 供电电路', '[]', 'SKILL', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),

  ('SK091703', '主板时钟复位', '[]', 'SKILL', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),

  ('MED091704', 'DIMM 布线设计', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),

  ('MED091705', 'PCIe 电路设计', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'MINED', 'SK091701', 4, 2, '[991000059]'),

  ('MED091706', '存储接口电路', '["SATA/M.2接口"]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),

  ('MED091707', '网卡 USB 电路', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),

  ('MED091708', 'BIOS 硬件调试支持', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),

  ('SK091709', '电源时序设计', '[]', 'SKILL', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),

  ('SK091710', '监控与传感电路', '[]', 'SKILL', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),

  ('MED091711', '主板散热配合', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091701', 4, 2, NULL),

  ('MED091712', '电源纹波测量', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),

  ('MED091713', '时序测量与分析', '[]', 'METHOD', NULL, '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),

  ('EXP091714', '主板硬件经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 3 款以上主板设计并量产"}', '["JC-1AI9S4DLXX"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK091701 主板硬件设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091702 CPU 供电电路 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091703 主板时钟复位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091704 DIMM 布线设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091707 网卡 USB 电路 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091708 BIOS 硬件调试支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK091710 监控与传感电路 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091711 主板散热配合 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091713 时序测量与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091714 主板硬件经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK091715', 'BIOS 固件开发', '["BIOS固件"]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'MINED', 'SK091667', 3, 2, '[991000057]'),


  ('SK091717', 'UEFI 规范与架构', '[]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'MINED', 'SK091715', 4, 2, '[991000057]'),
  ('SK091718', 'ACPI 电源管理', '[]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'MINED', 'SK091715', 4, 2, '[991000057]'),


  ('MED091720', 'BIOS Setup 开发', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('SK091721', '选项 ROM 支持', '[]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091722', '内存初始化调试', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091723', 'BMC 联动开发', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('SK091724', '安全启动与签名', '[]', 'SKILL', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091725', 'BIOS 刷新机制', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091726', 'SMBIOS 信息管理', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091727', '调试接口配置', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091728', 'BIOS 兼容性测试', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091729', 'BIOS 问题定位', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091730', '启动速度优化', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091731', 'BIOS 发布管理', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091732', 'BIOS 自动化测试', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('MED091733', 'ODM 协作', '[]', 'METHOD', NULL, '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091715', 4, 2, NULL),

  ('EXP091734', 'BIOS 开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 个以上平台 BIOS 量产版本"}', '["JC-17P6O7JQXG"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK091716 BIOS 开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091719 启动引导流程 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091720 BIOS Setup 开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091721 选项 ROM 支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091722 内存初始化调试 | LLM_GEN 待人工补充来源


-- [REVIEW] SK091724 安全启动与签名 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091725 BIOS 刷新机制 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091727 调试接口配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091728 BIOS 兼容性测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091730 启动速度优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091731 BIOS 发布管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091733 ODM 协作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091734 BIOS 开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK091735', 'Linux 驱动开发', '["内核驱动"]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),


  ('SK091737', '字符与块设备驱动', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('SK091738', '网络驱动开发', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),


  ('SK091740', '中断与 DMA 处理', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('SK091741', '设备树与 ACPI', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),


  ('SK091743', '电源管理驱动', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),
  ('SK091744', '内存管理子系统', '[]', 'SKILL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),


  ('MED091746', '热插拔支持', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),

  ('TOL091747', '内核调试技术', '[]', 'TOOL', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),

  ('MED091748', '内核性能剖析', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),

  ('MED091749', '并发与锁优化', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),

  ('MED091750', '驱动测试与验证', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),

  ('MED091751', '驱动文档编写', '[]', 'METHOD', NULL, '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091735', 4, 2, NULL),

  ('EXP091752', '驱动开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 个以上进入内核或产品线的驱动"}', '["JC-1IBKBCFACF"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK091735 Linux 驱动开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091736 Linux 内核架构 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091737 字符与块设备驱动 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091738 网络驱动开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091740 中断与 DMA 处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091741 设备树与 ACPI | LLM_GEN 待人工补充来源

-- [REVIEW] SK091742 用户态与内核态通信 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091743 电源管理驱动 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091744 内存管理子系统 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091745 固件加载机制 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091746 热插拔支持 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL091747 内核调试技术 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091748 内核性能剖析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091749 并发与锁优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091750 驱动测试与验证 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091751 驱动文档编写 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091752 驱动开发经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK091753', '负载均衡开发', '["LB产品开发"]', 'SKILL', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),


  ('SK091755', '七层负载均衡', '[]', 'SKILL', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('SK091756', '健康检查机制', '[]', 'SKILL', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),


  ('SK091758', '全局负载调度', '["DNS/GSLB调度"]', 'SKILL', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091759', '转发性能优化', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),


  ('MED091761', '网络协议栈优化', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091762', '容器化交付', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),


  ('MED091764', '故障注入演练', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),
  ('MED091765', '代码评审实践', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091753', 4, 2, NULL),


  ('MED091767', '容量评估与压测', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),
  ('MED091768', '多活与容灾设计', '[]', 'METHOD', NULL, '["JC-16WPC4IZGM"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK091753 负载均衡开发 | LLM_GEN 待人工补充来源


-- [REVIEW] SK091755 七层负载均衡 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091756 健康检查机制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091757 会话保持技术 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091758 全局负载调度 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091759 转发性能优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091760 SSL 加速处理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091761 网络协议栈优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091762 容器化交付 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091763 LB 监控告警 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091764 故障注入演练 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091765 代码评审实践 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091766 灰度与回滚策略 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091767 容量评估与压测 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091768 多活与容灾设计 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091769 LB 开发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 SSD兼容性测试工程师（职位码: JC-1AGIXZVFJU）| 2026-11-29 | 编码区间 SK091770~EXP091785 | 来源清单 [991000058] NVM Express 规范 | NVM Express | https://nvmexpress.org/ [991000059] PCI-SIG 规范 | PCI-SIG | https://pcisig.com/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091770', 'SSD 兼容性测试', '["存储兼容性"]', 'SKILL', NULL, '["JC-1AGIXZVFJU"]', 'MINED', 'SK091667', 3, 2, '[991000058]'),

  ('SK091771', 'NVMe 协议测试', '[]', 'SKILL', NULL, '["JC-1AGIXZVFJU"]', 'MINED', 'SK091770', 4, 2, '[991000058]'),

  ('SK091772', 'SATA 协议测试', '[]', 'SKILL', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),

  ('MED091773', 'PCIe 一致性测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'MINED', 'SK091770', 4, 2, '[991000059]'),
  ('MED091774', '兼容性测试平台', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),


  ('MED091776', 'SSD 性能测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091777', 'SSD 稳定性测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),


  ('MED091779', 'SSD 固件验证', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091780', 'SSD 温度功耗测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),


  ('MED091782', 'SSD 安全功能测试', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091770', 4, 2, NULL),
  ('MED091783', '分区对齐验证', '[]', 'METHOD', NULL, '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),


  ('EXP091785', 'SSD 测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 30 款以上 SSD 与平台兼容性认证"}', '["JC-1AGIXZVFJU"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);
COMMIT;


-- [REVIEW] MED091774 兼容性测试平台 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091775 多平台适配测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091777 SSD 稳定性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091778 掉电保护测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091780 SSD 温度功耗测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091781 SSD 耐久测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091783 分区对齐验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091784 工具链与脚本开发 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091785 SSD 测试经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 GPU服务器维修工程师(华鑫)（职位码: JC-18JH7HXNIL）| 2026-11-29 | 编码区间 SK091786~EXP091798 | 来源清单 | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091786', 'GPU 服务器维修', '["服务器维修"]', 'SKILL', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),

  ('MED091787', '故障诊断定位', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),

  ('MED091788', 'GPU 模组更换', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),

  ('MED091789', '部件更换作业', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),

  ('MED091790', 'BMC 日志分析', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),

  ('MED091791', '修后整机测试', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),

  ('MED091792', '驱动固件恢复', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),

  ('MED091793', '液冷组件维护', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),

  ('MED091794', '维修记录管理', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091786', 4, 2, NULL),

  ('MED091795', '显存与散热检查', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),

  ('MED091796', '线缆与背板检查', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),

  ('MED091797', '现场服务规范', '[]', 'METHOD', NULL, '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091667', 3, 2, NULL),

  ('EXP091798', '服务器维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"维修服务器板卡 300 块以上且返修率达标"}', '["JC-18JH7HXNIL"]', 'LLM_GEN', 'SK091667', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK091786 GPU 服务器维修 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091787 故障诊断定位 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091788 GPU 模组更换 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091790 BMC 日志分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091791 修后整机测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091793 液冷组件维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091794 维修记录管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091796 线缆与背板检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091797 现场服务规范 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 整机生产工艺工程师（职位码: JC-1IE5964XUL）| 2026-11-29 | 编码区间 SK091799~EXP091812 | 来源清单 | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED091800', '装配工艺设计', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091801', 'SOP 编制', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),


  ('MED091803', '装配不良分析', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091804', '扭矩规范管理', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),


  ('MED091806', '烤机流程管理', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),
  ('MED091807', '直通率提升', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),

  ('MED091808', '研发制造协同', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091799', 4, 2, NULL),

  ('MED091809', '工装治具设计', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091668', 3, 2, NULL),

  ('MED091810', '静电与无尘管理', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091668', 3, 2, NULL),

  ('MED091811', '工艺文件培训', '[]', 'METHOD', NULL, '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091668', 3, 2, NULL),

  ('EXP091812', '整机工艺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 2 款以上整机的工艺导入与爬坡"}', '["JC-1IE5964XUL"]', 'LLM_GEN', 'SK091668', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK091799 整机生产工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091800 装配工艺设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091801 SOP 编制 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091802 产线节拍优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091803 装配不良分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091804 扭矩规范管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091805 打包与包装工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091806 烤机流程管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091807 直通率提升 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091808 研发制造协同 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091809 工装治具设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091810 静电与无尘管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091811 工艺文件培训 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 金刚石散热材料研发工程师（职位码: JC-1BQUD65QQ1）| 2026-11-29 | 编码区间 SK091813~EXP091824 | 来源清单 [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK091814', '金刚石热材特性', '[]', 'SKILL', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091815', '复合热材制备', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),


  ('MED091817', '热材可靠性评估', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091818', '封装热界面配合', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),


  ('MED091820', '烧结与钎焊工艺', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),
  ('MED091821', '热材成本分析', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091813', 4, 2, NULL),


  ('MED091823', '实验设计与 DOE', '[]', 'METHOD', NULL, '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),
  ('EXP091824', '热材研发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 1 项以上新型热材从实验室到中试"}', '["JC-1BQUD65QQ1"]', 'LLM_GEN', 'SK091669', 3, 2, NULL);


-- [REVIEW] SK091813 散热材料研发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091814 金刚石热材特性 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091815 复合热材制备 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091816 热导率测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091817 热材可靠性评估 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091818 封装热界面配合 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091819 界面热阻分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091820 烧结与钎焊工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091821 热材成本分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091822 热材供应商管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091823 实验设计与 DOE | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091824 热材研发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 散热设计工程师（职位码: JC-1G3IJVL8IZ）| 2026-11-29 | 编码区间 SK091825~EXP091841 | 来源清单 [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ [991000060] 数据中心热管理指南 | ASHRAE | https://www.ashrae.org/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091825', '散热设计', '["热设计"]', 'SKILL', NULL, '["JC-1G3IJVL8IZ"]', 'MINED', 'SK091669', 3, 2, '[991000060]'),

  ('MED091826', '热阻网络分析', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),

  ('SK091827', '液冷系统基础', '[]', 'SKILL', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('SK091828', '热管与均温板', '[]', 'SKILL', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),


  ('SK091830', 'TIM 材料应用', '["导热界面材料"]', 'SKILL', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091831', '温度场测试', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),


  ('MED091833', '服务器散热规范', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091834', '散热结构协作', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),


  ('MED091836', '热设计规范编写', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),
  ('MED091837', '高温环境散热', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091825', 4, 2, NULL),


  ('MED091839', '风洞测试配合', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),
  ('MED091840', '红外热像测试', '[]', 'METHOD', NULL, '["JC-1G3IJVL8IZ"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),


COMMIT;
-- [REVIEW] MED091826 热阻网络分析 | LLM_GEN 待人工补充来源


-- [REVIEW] SK091828 热管与均温板 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091829 风扇选型与调速 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091831 温度场测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091832 风噪与风量平衡 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091833 服务器散热规范 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091834 散热结构协作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091835 无风扇散热设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091836 热设计规范编写 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091837 高温环境散热 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091838 热预算分配 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091839 风洞测试配合 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091840 红外热像测试 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091841 散热设计经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 结构设计工程师(服务器电源)（职位码: JC-1HDX3HEDJE）| 2026-11-29 | 编码区间 SK091842~EXP091856 | 来源清单 | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091842', '电源结构设计', '["PSU结构"]', 'SKILL', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),

  ('SK091843', '电源外壳结构', '[]', 'SKILL', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),

  ('MED091844', '电源风道设计', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),

  ('MED091845', '绝缘结构设计', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),

  ('MED091846', '端子布局设计', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091847', '安规结构配合', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),


  ('MED091849', '模具评审配合', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('MED091850', '结构振动评估', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),


  ('MED091852', '结构成本平衡', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('SK091853', '冗余电源框架', '[]', 'SKILL', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),


  ('MED091855', '包装运输配合', '[]', 'METHOD', NULL, '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091842', 4, 2, NULL),
  ('EXP091856', '电源结构经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 3 款以上电源结构设计与量产"}', '["JC-1HDX3HEDJE"]', 'LLM_GEN', 'SK091669', 3, 2, NULL);


-- [REVIEW] SK091842 电源结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091843 电源外壳结构 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091845 绝缘结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091846 端子布局设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091848 钣金结构设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091849 模具评审配合 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091850 结构振动评估 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091851 结构样机试装 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091852 结构成本平衡 | LLM_GEN 待人工补充来源

-- [REVIEW] SK091853 冗余电源框架 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091854 热插拔结构设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091855 包装运输配合 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091856 电源结构经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 液冷散热产品经理（职位码: JC-1LC0AO3ANT）| 2026-11-29 | 编码区间 SK091857~EXP091873 | 来源清单 [991000060] 数据中心热管理指南 | ASHRAE | https://www.ashrae.org/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091857', '液冷技术产品化', '["液冷产品"]', 'SKILL', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091669', 3, 2, NULL),

  ('SK091858', '冷板式液冷方案', '[]', 'SKILL', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),

  ('SK091859', '浸没式液冷方案', '[]', 'SKILL', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),

  ('SK091860', '管路与快接头设计', '[]', 'SKILL', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),

  ('MED091861', '冷却液选型', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091862', '液冷整机架构', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),


  ('MED091864', '液冷运维方案', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091865', '漏液检测与防护', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),


  ('MED091867', '数据中心适配', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091868', '成本与 TCO 分析', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),


  ('MED091870', '液冷试点项目', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),
  ('MED091871', '液冷生态合作', '[]', 'METHOD', NULL, '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091857', 4, 2, NULL),


  ('EXP091873', '液冷产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 1 条以上液冷产品线落地"}', '["JC-1LC0AO3ANT"]', 'LLM_GEN', 'SK091669', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK091858 冷板式液冷方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091859 浸没式液冷方案 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091861 冷却液选型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091862 液冷整机架构 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091864 液冷运维方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091865 漏液检测与防护 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091868 成本与 TCO 分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091869 液冷供应链管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091870 液冷试点项目 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091871 液冷生态合作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091872 水质与过滤管理 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP091873 液冷产品经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 企业级SSD产品经理（职位码: JC-1C5L4LM639）| 2026-11-29 | 编码区间 SK091874~EXP091888 | 来源清单 [991000058] NVM Express 规范 | NVM Express | https://nvmexpress.org/ [991000005] JEDEC 固态技术协会标准 | JEDEC | https://www.jedec.org/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK091874', 'SSD 产品规划', '["存储产品规划"]', 'SKILL', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091670', 3, 2, NULL),

  ('MED091875', '存储市场分析', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),

  ('MED091876', '客户需求分析', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),

  ('MED091877', 'SSD 定价策略', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),

  ('MED091878', 'SSD 生命周期管理', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),

  ('MED091879', '软硬件路线规划', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),

  ('MED091880', '质保与 RMA 策略', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),

  ('MED091881', '客户准入认证', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),

  ('MED091882', 'SSD 量产支持', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),

  ('MED091883', '销售培训赋能', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),

  ('SK091884', '云与数据库场景', '[]', 'SKILL', NULL, '["JC-1C5L4LM639"]', 'MINED', 'SK091874', 4, 2, '[991000058]'),

  ('MED091885', '标准组织参与', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'MINED', 'SK091874', 4, 2, '[991000005]'),

  ('MED091886', '颗粒行情跟踪', '[]', 'METHOD', NULL, '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091874', 4, 2, NULL),


  ('EXP091888', 'SSD 产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上企业级 SSD 产品定义到量产"}', '["JC-1C5L4LM639"]', 'LLM_GEN', 'SK091670', 3, 2, NULL);
COMMIT;


-- [REVIEW] MED091875 存储市场分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091876 客户需求分析 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091878 SSD 生命周期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091879 软硬件路线规划 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091881 客户准入认证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091882 SSD 量产支持 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091886 颗粒行情跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091887 生态伙伴认证 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 销售经理(服务器)（职位码: JC-15ZC70ET61）| 2026-11-29 | 编码区间 SK091889~EXP091905 | 来源清单 | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED091890', '客户开发管理', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091891', '渠道与分销管理', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091892', '配置单报价', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091893', '投标与集采响应', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091894', '交付回款管理', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091895', '备货计划管理', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091896', '市场情报收集', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091897', '原厂协同销售', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091898', '行业客户开拓', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091899', '目标与复盘', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091900', '售前资源调配', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('SK091901', '服务器配置知识', '[]', 'SKILL', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091902', '行业趋势解读', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091903', '展会与市场活动', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

  ('MED091904', '客户账期管理', '[]', 'METHOD', NULL, '["JC-15ZC70ET61"]', 'LLM_GEN', 'SK091889', 4, 2, NULL),

COMMIT;

-- [REVIEW] SK091889 服务器销售管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091890 客户开发管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091891 渠道与分销管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091892 配置单报价 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091893 投标与集采响应 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091894 交付回款管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091895 备货计划管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091897 原厂协同销售 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091898 行业客户开拓 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091900 售前资源调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091901 服务器配置知识 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091903 展会与市场活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091904 客户账期管理 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-025 计算机硬件 × 职位 服务器类采购商务经理（职位码: JC-1BGJOJ2EXN）| 2026-11-29 | 编码区间 SK091906~EXP091922 | 来源清单 | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED091907', '供应商开发评估', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091908', '询比价与议价', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),


  ('MED091910', '交期跟踪管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091911', '品质与索赔', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),


  ('MED091913', '采购计划对接', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),
  ('MED091914', '供应商绩效评估', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),

  ('MED091915', '进出口报关配合', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),

  ('MED091916', '呆滞物料管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),

  ('MED091917', '招采合规管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),

  ('MED091918', '样品与小批量管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),

  ('MED091919', '供应商大会与沟通', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),

  ('MED091920', '关键器件战略备货', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),

  ('MED091921', '付款与账期管理', '[]', 'METHOD', NULL, '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091906', 4, 2, NULL),

COMMIT;

-- [REVIEW] SK091906 服务器采购管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091907 供应商开发评估 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091908 询比价与议价 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091909 采购合同谈判 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091910 交期跟踪管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091911 品质与索赔 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091912 采购降本管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091913 采购计划对接 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091914 供应商绩效评估 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091915 进出口报关配合 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091916 呆滞物料管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091917 招采合规管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091918 样品与小批量管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED091919 供应商大会与沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] MED091921 付款与账期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091922 采购经验 | LLM_GEN 待人工补充来源


-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片


-- BATCH: 行业 BOSS-025 计算机硬件 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420100~EXP420115 | 来源清单 [998100007] | 覆盖: 16条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('EXP420100', '服务器集群部署经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 10 套以上服务器集群的部署与调优"}', '["JC-125VJWHOJD"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420101', 'AI 服务器整机调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 台以上 AI 服务器的整机调试交付"}', '["JC-145L7L8AQ8"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),


  ('EXP420103', 'BIOS 固件适配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 10 款以上服务器平台的 BIOS 固件适配"}', '["JC-17P6O7JQXG"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420104', 'Linux 内核驱动开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上 Linux 内核驱动的开发合入"}', '["JC-1IBKBCFACF"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),


  ('EXP420106', 'SSD 固件兼容性测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 20 款以上 SSD 固件兼容性测试与报告"}', '["JC-1AGIXZVFJU"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),
  ('EXP420107', 'GPU 服务器板卡维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 100 块以上 GPU 服务器板卡的元件级维修"}', '["JC-18JH7HXNIL"]', 'MINED', 'SK091667', 3, 2, '[998100007]'),


  ('EXP420109', '散热材料配方验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上散热材料配方的验证与定型"}', '["JC-1BQUD65QQ1"]', 'MINED', 'SK091669', 3, 2, '[998100007]'),

  ('EXP420110', '风冷散热仿真经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 10 款以上整机风冷散热的仿真与实测"}', '["JC-1G3IJVL8IZ"]', 'MINED', 'SK091669', 3, 2, '[998100007]'),

  ('EXP420111', '电源结构堆叠设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 款以上服务器电源的结构堆叠设计"}', '["JC-1HDX3HEDJE"]', 'MINED', 'SK091669', 3, 2, '[998100007]'),

  ('EXP420112', '液冷方案落地经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上液冷散热方案的落地部署"}', '["JC-1LC0AO3ANT"]', 'MINED', 'SK091669', 3, 2, '[998100007]'),

  ('EXP420113', '企业级 SSD 路标规划经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上企业级 SSD 产品的路标规划"}', '["JC-1C5L4LM639"]', 'MINED', 'SK091670', 3, 2, '[998100007]'),

  ('EXP420114', '服务器大客户方案销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上服务器大客户方案销售并签单"}', '["JC-15ZC70ET61"]', 'MINED', 'SK091670', 3, 2, '[998100007]'),

  ('EXP420115', '服务器供应商比价经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 20 个以上服务器类供应商的比价与谈判"}', '["JC-1BGJOJ2EXN"]', 'MINED', 'SK091670', 3, 2, '[998100007]');

COMMIT;

-- [REVIEW] EXP420100 服务器集群部署经验 待人工复核

-- [REVIEW] EXP420101 AI 服务器整机调试经验 待人工复核

-- [REVIEW] EXP420102 服务器主板设计经验 待人工复核

-- [REVIEW] EXP420103 BIOS 固件适配经验 待人工复核

-- [REVIEW] EXP420104 Linux 内核驱动开发经验 待人工复核

-- [REVIEW] EXP420105 负载均衡调优经验 待人工复核

-- [REVIEW] EXP420106 SSD 固件兼容性测试经验 待人工复核

-- [REVIEW] EXP420107 GPU 服务器板卡维修经验 待人工复核

-- [REVIEW] EXP420108 整机装配工艺优化经验 待人工复核

-- [REVIEW] EXP420109 散热材料配方验证经验 待人工复核

-- [REVIEW] EXP420110 风冷散热仿真经验 待人工复核

-- [REVIEW] EXP420111 电源结构堆叠设计经验 待人工复核
-- [REVIEW] EXP420112 液冷方案落地经验 待人工复核


-- [REVIEW] EXP420114 服务器大客户方案销售经验 待人工复核
-- [REVIEW] EXP420115 服务器供应商比价经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP091922', '采购经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导服务器类物料采购 2 年以上且降本达标"}', '["JC-1BGJOJ2EXN"]', 'LLM_GEN', 'SK091670', 3, 2, NULL);
COMMIT;
