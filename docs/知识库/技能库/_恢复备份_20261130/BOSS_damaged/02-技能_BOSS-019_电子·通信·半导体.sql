-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-019 电子·通信·半导体 技能树 | 2026-11-29 | N5 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+
-- =============================================================
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK090573~SK090577 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090573', '电子·通信·半导体行业技能域', '["电子信息行业","通信电子行业"]', 'SKILL', NULL, '["JC-19IXLTFBCX","JC-1SUSMOHF25","JC-1DRLUY5BW2"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK090574', '硬件研发与验证技能域', '[]', 'SKILL', NULL, '["JC-19IXLTFBCX","JC-1SUSMOHF25","JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090573', 2, 2, NULL),
  ('SK090575', '光电子与光通信技能域', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT","JC-2GK0OIN8MB","JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090573', 2, 2, NULL),
  ('SK090576', '射频与天线技能域', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E","JC-1FDQ0I1NLO","JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090573', 2, 2, NULL),
  ('SK090577', '感知与器件技能域', '[]', 'SKILL', NULL, '["JC-1LD46LOEGL","JC-QTC0714TW","JC-1G55NQR55T"]', 'LLM_GEN', 'SK090573', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK090573 电子·通信·半导体行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090574 硬件研发与验证技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090575 光电子与光通信技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090576 射频与天线技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090577 感知与器件技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 FPGA研发工程师（职位码: JC-19IXLTFBCX）| 2026-11-29 | 编码区间 SK090578~EXP090589 | 来源清单 | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090578', 'FPGA 逻辑设计', '["FPGA开发"]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090574', 3, 2, NULL),
  ('SK090579', '高速接口 FPGA 实现', '["SerDes/PCIe实现"]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('SK090580', '数字信号处理实现', '["FIR/FFT流水线"]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('SK090581', '图像处理流水线实现', '[]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('SK090582', 'SoC FPGA 开发', '["软硬协同开发"]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('MED090583', '低功耗 FPGA 设计', '[]', 'METHOD', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('SK090584', 'IP 核集成与应用', '[]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('MED090585', 'FPGA 板级协作', '[]', 'METHOD', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('MED090586', '模数混合设计协作', '[]', 'METHOD', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('MED090587', 'FPGA 工程管理', '["代码版本与CI"]', 'METHOD', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090574', 3, 2, NULL),
  ('MED090588', 'FPGA 量产配置支持', '[]', 'METHOD', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090574', 3, 2, NULL),
  ('EXP090589', 'FPGA 研发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 个以上量产 FPGA 项目"}', '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090574', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090578 FPGA 逻辑设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090579 高速接口 FPGA 实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090580 数字信号处理实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090581 图像处理流水线实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090582 SoC FPGA 开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090583 低功耗 FPGA 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090584 IP 核集成与应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090585 FPGA 板级协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090586 模数混合设计协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090587 FPGA 工程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090588 FPGA 量产配置支持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090589 FPGA 研发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 [人形机器人]硬件项目经理（职位码: JC-1SUSMOHF25）| 2026-11-29 | 编码区间 SK090590~EXP090604 | 来源清单 | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090590', '硬件项目管理', '["硬件研发项目管理"]', 'SKILL', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090574', 3, 2, NULL),
  ('MED090591', '项目计划与里程碑', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090592', '风险与问题管理', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090593', '研发成本控制', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090594', '供应商协同管理', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090595', '打样与试产管理', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090596', '质量目标管理', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090597', '项目状态汇报', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090598', '团队任务分解', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090599', '研发文档体系', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090600', '项目结项与复盘', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090601', '供应链交付协同', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090602', '立项与可行性分析', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090603', '技术评审组织', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('EXP090604', '硬件项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整管理过 3 个以上硬件研发项目"}', '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090574', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090590 硬件项目管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090591 项目计划与里程碑 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090592 风险与问题管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090593 研发成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090594 供应商协同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090595 打样与试产管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090596 质量目标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090597 项目状态汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090598 团队任务分解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090599 研发文档体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090600 项目结项与复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090601 供应链交付协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090602 立项与可行性分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090603 技术评审组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090604 硬件项目管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 硬件FAE工程师（职位码: JC-1DRLUY5BW2）| 2026-11-29 | 编码区间 SK090605~EXP090617 | 来源清单 | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090605', '硬件应用技术支持', '["硬件FAE支持"]', 'SKILL', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090574', 3, 2, NULL),
  ('MED090606', '原理图评审支持', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('MED090607', '器件选型建议', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('MED090608', '硬件故障排查支持', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('MED090609', '样机测试支持', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('MED090610', '技术方案讲解', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('MED090611', '电源完整性排查', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('MED090612', '信号完整性测量', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('MED090613', 'EMC 整改支持', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('MED090614', '认证测试支持', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('MED090615', 'BOM 成本优化建议', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('MED090616', '供应短缺替代方案', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),
  ('EXP090617', '硬件 FAE 经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立支持 5 家以上客户的硬件问题闭环"}', '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090574', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090605 硬件应用技术支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090606 原理图评审支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090607 器件选型建议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090608 硬件故障排查支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090609 样机测试支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090610 技术方案讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090611 电源完整性排查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090612 信号完整性测量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090613 EMC 整改支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090614 认证测试支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090615 BOM 成本优化建议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090616 供应短缺替代方案 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090617 硬件 FAE 经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 国际认证工程师（职位码: JC-1RISCIUV2T）| 2026-11-29 | 编码区间 SK090618~EXP090635 | 来源清单 | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090618', '国际认证', '["海外认证"]', 'SKILL', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090574', 3, 2, NULL),
  ('MED090619', 'CE 认证流程', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090620', 'FCC 认证流程', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090621', 'UL 认证流程', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090622', 'CB 体系认证', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090623', 'RoHS 与 REACH 合规', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090624', '各国认证差异分析', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090625', '认证预测试协调', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090626', '认证机构沟通', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090627', '英文技术文档编制', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090628', '测试报告审核', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090629', '工厂审查协调', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090630', '证书维护与变更', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090631', '新法规跟踪', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090632', '认证成本与周期管理', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090633', '无线电设备指令协调', '["RED指令"]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090634', '能效法规跟踪', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('EXP090635', '国际认证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上国家或地区的认证项目"}', '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090574', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090618 国际认证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090619 CE 认证流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090620 FCC 认证流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090621 UL 认证流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090622 CB 体系认证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090623 RoHS 与 REACH 合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090624 各国认证差异分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090625 认证预测试协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090626 认证机构沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090627 英文技术文档编制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090628 测试报告审核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090629 工厂审查协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090630 证书维护与变更 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090631 新法规跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090632 认证成本与周期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090633 无线电设备指令协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090634 能效法规跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090635 国际认证经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 光模块硬件开发工程师（职位码: JC-28X1V6L5MT）| 2026-11-29 | 编码区间 SK090636~EXP090652 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000040] 光与射频测量仪器资料 | Anritsu | https://www.anritsu.com/ [991000039] QSFP-DD MSA 规范 | QSFP-DD MSA | https://www.qsfp-dd.com/ [991000038] OIF 光互联与网络标准 | 光互联论坛 | https://www.oiforum.org/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090636', '光模块硬件设计', '["光模块开发"]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('SK090637', '光模块原理与结构', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090638', '光器件封装应用', '["TOSA/ROSA应用"]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090639', '激光器驱动电路', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090640', 'TIA 与限幅放大电路', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090641', '数字信号处理芯片应用', '["DSP/CDR电路"]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090642', '光口与金手指设计', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090643', '温控与 TEC 设计', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090644', '监控与 DDM 电路', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090645', '模块监控协议实现', '["I2C监控接口"]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090646', '高速光模块速率演进', '["100G/400G/800G"]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('MED090647', '眼图与抖动测试', '[]', 'METHOD', NULL, '["JC-28X1V6L5MT","JC-1LD46LOEGL"]', 'MINED', 'SK090575', 3, 2, '[991000024]'),
  ('MED090648', '误码率测试', '[]', 'METHOD', NULL, '["JC-28X1V6L5MT","JC-1LD46LOEGL"]', 'MINED', 'SK090575', 3, 2, '[991000040]'),
  ('MED090649', '光模块老化筛选', '[]', 'METHOD', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090650', '光模块温循测试', '[]', 'METHOD', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090651', '光模块 MSA 规范', '[]', 'METHOD', NULL, '["JC-28X1V6L5MT"]', 'MINED', 'SK090575', 3, 2, '[991000039,991000038]'),
  ('EXP090652', '光模块开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上光模块产品开发"}', '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090575', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090636 光模块硬件设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090637 光模块原理与结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090638 光器件封装应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090639 激光器驱动电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090640 TIA 与限幅放大电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090641 数字信号处理芯片应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090642 光口与金手指设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090643 温控与 TEC 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090644 监控与 DDM 电路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090645 模块监控协议实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090646 高速光模块速率演进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090649 光模块老化筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090650 光模块温循测试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090652 光模块开发经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 光电器件工程师（职位码: JC-2GK0OIN8MB）| 2026-11-29 | 编码区间 SK090653~EXP090671 | 来源清单 [991000044] 多物理场仿真资料 | COMSOL | https://www.comsol.com/ [991000037] IEEE 标准库 | IEEE | https://standards.ieee.org/ [991000035] ITU-T 建议书 | 国际电信联盟 | https://www.itu.int/rec/T-REC | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090653', '光电器件设计', '["光电子器件"]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('SK090654', '激光器原理与设计', '["LD/VCSEL设计"]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('SK090655', '探测器设计', '["PIN/APD设计"]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('SK090656', '光波导与耦合', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB","JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('SK090657', '光器件封装设计', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('SK090658', '光芯片制造工艺', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('SK090659', '光电子外延材料', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('SK090660', '铌酸锂器件基础', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('SK090661', '集成光路设计', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('MED090662', '光器件可靠性评估', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('MED090663', '光电参数测试', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB","JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090664', '耦合效率优化', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('MED090665', '光电器件仿真', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB","JC-TL7G3JKXB"]', 'MINED', 'SK090653', 4, 2, '[991000044]'),
  ('SK090666', '硅光集成基础', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB","JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090667', '光芯片流片协作', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('MED090668', '器件成本分析', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('MED090669', '光器件标准解读', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB"]', 'MINED', 'SK090575', 3, 2, '[991000037,991000035]'),
  ('MED090670', '器件散热设计', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('EXP090671', '光电器件设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上光电器件的设计定型"}', '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090653 光电器件设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090654 激光器原理与设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090655 探测器设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090656 光波导与耦合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090657 光器件封装设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090658 光芯片制造工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090659 光电子外延材料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090660 铌酸锂器件基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090661 集成光路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090662 光器件可靠性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090663 光电参数测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090664 耦合效率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090666 硅光集成基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090667 光芯片流片协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090668 器件成本分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090670 器件散热设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090671 光电器件设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 光电器件测试验证工程师（职位码: JC-1ZGHS3IQMG）| 2026-11-29 | 编码区间 SK090672~EXP090688 | 来源清单 [991000041] 光通信测试仪器资料 | EXFO | https://www.exfo.com/ [991000040] 光与射频测量仪器资料 | Anritsu | https://www.anritsu.com/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090672', '光电器件测试', '["光器件测试"]', 'SKILL', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090673', '光功率与波长测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG","JC-OR08GSSF0"]', 'MINED', 'SK090672', 4, 2, '[991000041]'),
  ('MED090674', '光谱特性测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG","JC-OR08GSSF0"]', 'MINED', 'SK090672', 4, 2, '[991000040]'),
  ('MED090675', '器件带宽测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090676', '器件灵敏度测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090677', '光器件可靠性试验', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090678', '光器件自动化测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('TOL090679', '光耦合测试台操作', '[]', 'TOOL', NULL, '["JC-1ZGHS3IQMG","JC-OR08GSSF0"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090680', '光器件测试规格', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090681', '光器件失效分析', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090682', '功率稳定性测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090683', '光器件老化筛选', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090684', '光测试治具设计', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090685', '光模块一致性验证', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090686', '客户规格对接', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090687', '远场与近场测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('EXP090688', '光电器件测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"搭建过光器件测试线并量产支持 1 年以上"}', '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090575', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090672 光电器件测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090675 器件带宽测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090676 器件灵敏度测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090677 光器件可靠性试验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090678 光器件自动化测试 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL090679 光耦合测试台操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090680 光器件测试规格 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090681 光器件失效分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090682 功率稳定性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090683 光器件老化筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090684 光测试治具设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090685 光模块一致性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090686 客户规格对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090687 远场与近场测试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090688 光电器件测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 硅光设计工程师（职位码: JC-TL7G3JKXB）| 2026-11-29 | 编码区间 SK090689~EXP090705 | 来源清单 [991000044] 多物理场仿真资料 | COMSOL | https://www.comsol.com/ [991000043] 光学设计软件资料 | Ansys Zemax | https://www.zemax.com/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090689', '硅光子设计', '["硅光设计"]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('SK090690', '硅光工艺平台', '[]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('SK090691', '无源波导器件设计', '[]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('SK090692', '硅光调制器设计', '[]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('SK090693', '锗探测器集成', '[]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('SK090694', '光栅耦合设计', '[]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('MED090695', '硅光版图设计', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('MED090696', '波导模式仿真', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'MINED', 'SK090689', 4, 2, '[991000044,991000043]'),
  ('MED090697', '光链路系统仿真', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('MED090698', '硅光 PDK 应用', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('MED090699', '硅光流片协作', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('MED090700', '光电协同设计', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('MED090701', '硅光测试验证协作', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('MED090702', '硅光设计规则检查', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('SK090703', '光电共封装知识', '["CPO共封装光学"]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090704', '硅光可靠性基础', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('EXP090705', '硅光设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过至少一次硅光芯片流片全流程"}', '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090689 硅光子设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090690 硅光工艺平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090691 无源波导器件设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090692 硅光调制器设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090693 锗探测器集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090694 光栅耦合设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090695 硅光版图设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090697 光链路系统仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090698 硅光 PDK 应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090699 硅光流片协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090700 光电协同设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090701 硅光测试验证协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090702 硅光设计规则检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090703 光电共封装知识 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090704 硅光可靠性基础 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090705 硅光设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 硅光测试工程师（职位码: JC-OR08GSSF0）| 2026-11-29 | 编码区间 SK090706~EXP090723 | 来源清单 [991000041] 光通信测试仪器资料 | EXFO | https://www.exfo.com/ [991000040] 光与射频测量仪器资料 | Anritsu | https://www.anritsu.com/ | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090706', '硅光芯片测试', '["硅光测试"]', 'SKILL', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090707', '插入损耗测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090708', 'PDL 测试', '["偏振相关损耗"]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090709', '耦合效率测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090710', '硅光高速测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090711', '硅光温漂测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090712', '硅光晶圆级测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090713', '硅光测试程序开发', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090714', '硅光良率分析', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090715', '硅光失效定位', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090716', '硅光测试规范', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090717', '激光安全操作', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090718', '保偏测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090719', '硅光封装后测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090720', '偏振态测量', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090721', '群时延测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('MED090722', '硅光测试自动化脚本', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),
  ('EXP090723', '硅光测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过硅光芯片晶圆级到封装级测试体系"}', '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090575', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090706 硅光芯片测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090707 插入损耗测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090708 PDL 测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090709 耦合效率测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090710 硅光高速测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090711 硅光温漂测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090712 硅光晶圆级测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090713 硅光测试程序开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090714 硅光良率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090715 硅光失效定位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090716 硅光测试规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090717 激光安全操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090718 保偏测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090719 硅光封装后测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090720 偏振态测量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090721 群时延测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090722 硅光测试自动化脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090723 硅光测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 射频电路设计工程师（职位码: JC-1GG00UOL2E）| 2026-11-29 | 编码区间 SK090724~EXP090743 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090724', '射频电路设计', '["RF电路设计"]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090576', 3, 2, NULL),
  ('SK090725', '射频器件基础', '["LNA/PA/滤波器"]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('SK090726', '阻抗匹配设计', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E","JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('MED090727', 'S 参数与史密斯圆图', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E","JC-1FER7LNO1U","JC-QTC0714TW"]', 'MINED', 'SK090724', 4, 2, '[991000024]'),
  ('MED090728', '噪声系数分析', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E","JC-1FER7LNO1U","JC-QTC0714TW"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('MED090729', '线性度与交调分析', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E","JC-1FER7LNO1U","JC-QTC0714TW"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('SK090730', '滤波器设计', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('SK090731', '功放设计', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('SK090732', '低噪放设计', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('SK090733', '锁相环与频率合成', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('SK090734', '传输线与微带设计', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('MED090735', '射频 PCB 布局规范', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('MED090736', '射频隔离设计', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('MED090737', '射频电路仿真', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E","JC-1FER7LNO1U","JC-QTC0714TW"]', 'MINED', 'SK090724', 4, 2, '[991000024]'),
  ('MED090738', '射频版图协同', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('MED090739', '射频器件建模', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('MED090740', '射频电路调试', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('SK090741', '无线前端模组设计', '["WiFi/BT前端"]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('MED090742', '射频开关与控制电路', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),
  ('EXP090743', '射频设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上量产射频电路"}', '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090576', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090724 射频电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090725 射频器件基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090726 阻抗匹配设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090728 噪声系数分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090729 线性度与交调分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090730 滤波器设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090731 功放设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090732 低噪放设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090733 锁相环与频率合成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090734 传输线与微带设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090735 射频 PCB 布局规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090736 射频隔离设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090738 射频版图协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090739 射频器件建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090740 射频电路调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090741 无线前端模组设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090742 射频开关与控制电路 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090743 射频设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 射频测试工程师（职位码: JC-1FDQ0I1NLO）| 2026-11-29 | 编码区间 SK090744~EXP090758 | 来源清单 [991000040] 光与射频测量仪器资料 | Anritsu | https://www.anritsu.com/ [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000036] 3GPP 规范 | 3GPP | https://www.3gpp.org/specifications | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090744', '射频测试方案', '["射频测试规划"]', 'SKILL', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090576', 3, 2, NULL),
  ('TOL090745', '网络分析仪应用', '[]', 'TOOL', NULL, '["JC-1FDQ0I1NLO"]', 'MINED', 'SK090576', 3, 2, '[991000024]'),
  ('TOL090746', '信号发生器应用', '[]', 'TOOL', NULL, '["JC-1FDQ0I1NLO"]', 'MINED', 'SK090576', 3, 2, '[991000024]'),
  ('MED090747', '功率测量', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('MED090748', '灵敏度测试', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('MED090749', 'EVM 测试', '["误差向量幅度"]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('MED090750', 'ACLR 与杂散测试', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('MED090751', '阻塞与互调测试', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('MED090752', '射频一致性测试', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'MINED', 'SK090744', 4, 2, '[991000036]'),
  ('MED090753', '射频产测校准', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('MED090754', '射频器件与附件使用', '["衰减器/耦合器"]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('MED090755', '屏蔽箱与暗室测试', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('MED090756', '多协议射频测试', '["GPS/BT/WiFi测试"]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('MED090757', '射频测试报告', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('EXP090758', '射频测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上无线产品的射频测试认证"}', '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090576', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090744 射频测试方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090747 功率测量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090748 灵敏度测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090749 EVM 测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090750 ACLR 与杂散测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090751 阻塞与互调测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090753 射频产测校准 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090754 射频器件与附件使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090755 屏蔽箱与暗室测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090756 多协议射频测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090757 射频测试报告 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090758 射频测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 天线设计工程师（职位码: JC-16U6ZZZK92）| 2026-11-29 | 编码区间 SK090759~EXP090777 | 来源清单 [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090759', '天线设计', '["天线开发"]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090576', 3, 2, NULL),
  ('SK090760', '天线原理与参数', '[]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('SK090761', '倒 F 天线设计', '["PIFA/IFA设计"]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('SK090762', '阵列天线设计', '[]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('SK090763', '波束赋形基础', '[]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('SK090764', '毫米波天线设计', '[]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('SK090765', '大规模 MIMO 天线', '[]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('SK090766', '馈电网络设计', '["阻抗匹配与馈电"]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('MED090767', '无源互调控制', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('MED090768', '天线隔离与去耦', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('MED090769', '方向图测量', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('MED090770', '整机共形设计', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('MED090771', '天线材料选型', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('MED090772', '天线电磁仿真', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92","JC-QTC0714TW"]', 'MINED', 'SK090759', 4, 2, '[991000031]'),
  ('MED090773', '天线环境测试', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('SK090774', '车载天线设计', '[]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('MED090775', '基站天线工艺知识', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('MED090776', '天线馈电转接设计', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('EXP090777', '天线设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 5 款以上量产天线"}', '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090576', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090759 天线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090760 天线原理与参数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090761 倒 F 天线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090762 阵列天线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090763 波束赋形基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090764 毫米波天线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090765 大规模 MIMO 天线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090766 馈电网络设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090767 无源互调控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090768 天线隔离与去耦 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090769 方向图测量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090770 整机共形设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090771 天线材料选型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090773 天线环境测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090774 车载天线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090775 基站天线工艺知识 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090776 天线馈电转接设计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090777 天线设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 射频仿真设计师（职位码: JC-1FER7LNO1U）| 2026-11-29 | 编码区间 SK090778~EXP090792 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000032] MathWorks 文档 | MathWorks | https://www.mathworks.com/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090778', '射频系统仿真', '["RF系统仿真"]', 'SKILL', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090576', 3, 2, NULL),
  ('MED090779', '链路预算分析', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090780', '射频系统级仿真', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090781', '调制解调链路仿真', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('SK090782', '信道建模', '[]', 'SKILL', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090783', '相控阵仿真分析', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090784', '仿真实测对标', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090785', '仿真自动化脚本', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090786', '射频后仿真', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090787', '射频模型提取', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090788', '仿真报告输出', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090789', '系统算法建模', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'MINED', 'SK090778', 4, 2, '[991000032]'),
  ('MED090790', '天线阵列协同仿真', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090791', '杂散与互调仿真', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('EXP090792', '射频仿真经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支撑过 3 款以上射频系统的仿真定型"}', '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090576', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090778 射频系统仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090779 链路预算分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090780 射频系统级仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090781 调制解调链路仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090782 信道建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090783 相控阵仿真分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090784 仿真实测对标 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090785 仿真自动化脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090786 射频后仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090787 射频模型提取 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090788 仿真报告输出 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090790 天线阵列协同仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090791 杂散与互调仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090792 射频仿真经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 摄像头工程师（职位码: JC-1LD46LOEGL）| 2026-11-29 | 编码区间 SK090793~EXP090810 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000040] 光与射频测量仪器资料 | Anritsu | https://www.anritsu.com/ | 覆盖: 22条(新18+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090793', '摄像头模组设计', '["camera模组"]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090577', 3, 2, NULL),
  ('SK090794', '图像传感器原理', '["CMOS sensor"]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090795', '镜头选型', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('SK090796', '摄像头封装工艺', '["CSP/COB工艺"]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090797', '摄像头 FPC 设计', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090798', '传感器时序调试', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090799', '成像调优', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090800', '噪点与坏点分析', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('SK090801', 'AF/OIS 调试', '["自动对焦与防抖"]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090802', '色彩校准与 ISP 联调', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090803', '低照与 HDR 测试', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090804', '摄像头可靠性测试', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090805', '摄像头产线标定', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090806', '竞品模组拆解', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('SK090807', '红外与特殊光谱应用', '[]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('SK090808', '车载摄像头要求', '[]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('MED090809', '模组供应商管理', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('EXP090810', '摄像头模组经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上摄像头模组量产导入"}', '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090577', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090793 摄像头模组设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090794 图像传感器原理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090795 镜头选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090796 摄像头封装工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090797 摄像头 FPC 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090798 传感器时序调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090799 成像调优 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090800 噪点与坏点分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090801 AF/OIS 调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090802 色彩校准与 ISP 联调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090803 低照与 HDR 测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090804 摄像头可靠性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090805 摄像头产线标定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090806 竞品模组拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090807 红外与特殊光谱应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090808 车载摄像头要求 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090809 模组供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090810 摄像头模组经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 声学工程师（职位码: JC-QTC0714TW）| 2026-11-29 | 编码区间 SK090811~EXP090828 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ [991000044] 多物理场仿真资料 | COMSOL | https://www.comsol.com/ | 覆盖: 25条(新18+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090811', '声学设计', '["电声设计"]', 'SKILL', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090577', 3, 2, NULL),
  ('SK090812', '电声器件原理', '["扬声器/麦克风原理"]', 'SKILL', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('SK090813', '麦克风结构设计', '[]', 'SKILL', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090814', '扬声器选型与布局', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090815', '音腔仿真', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'MINED', 'SK090811', 4, 2, '[991000044]'),
  ('SK090816', '主动降噪基础', '[]', 'SKILL', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('SK090817', '多麦克风阵列设计', '[]', 'SKILL', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090818', '语音质量测试', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090819', '消声室测量', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090820', '失真与谐振分析', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090821', '防水声学设计', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090822', '通话降噪调试', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090823', '声学自动化测试', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090824', '声学供应商管理', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090825', '低功耗音频设计', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090826', '声学器件可靠性', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('MED090827', '语音入网认证', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),
  ('EXP090828', '声学设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上整机声学方案落地"}', '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090577', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090811 声学设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090812 电声器件原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090813 麦克风结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090814 扬声器选型与布局 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090816 主动降噪基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090817 多麦克风阵列设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090818 语音质量测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090819 消声室测量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090820 失真与谐振分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090821 防水声学设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090822 通话降噪调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090823 声学自动化测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090824 声学供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090825 低功耗音频设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090826 声学器件可靠性 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090827 语音入网认证 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090828 声学设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 显示技术工程师（职位码: JC-1G55NQR55T）| 2026-11-29 | 编码区间 SK090829~EXP090846 | 来源清单 | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK090829', '显示技术设计', '["显示方案设计"]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090577', 3, 2, NULL),
  ('SK090830', '显示面板原理', '["LCD/OLED原理"]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('SK090831', '触控技术集成', '[]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090832', '亮度与色域调优', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090833', '显示画质评价', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090834', '低功耗显示设计', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('SK090835', '柔性与折叠显示', '[]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090836', '显示可靠性测试', '["烧屏残影评估"]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090837', '面板供应商管理', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090838', '显示量产良率', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090839', '新型显示技术跟踪', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('SK090840', '屏下指纹集成', '[]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('SK090841', '光学膜材知识', '[]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090842', '色彩管理标准应用', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090843', '显示产线审核', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090844', '护眼与频闪评估', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090845', '显示触控一体调试', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('EXP090846', '显示技术经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上整机显示屏方案导入"}', '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090577', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK090829 显示技术设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090830 显示面板原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090831 触控技术集成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090832 亮度与色域调优 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090833 显示画质评价 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090834 低功耗显示设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090835 柔性与折叠显示 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090836 显示可靠性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090837 面板供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090838 显示量产良率 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090839 新型显示技术跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090840 屏下指纹集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090841 光学膜材知识 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090842 色彩管理标准应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090843 显示产线审核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090844 护眼与频闪评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090845 显示触控一体调试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090846 显示技术经验 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100001] BOSS-019 电子·通信·半导体 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-019_电子·通信·半导体.sql
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420001~EXP420016 | 来源清单 [998100001] | 覆盖: 16条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420001', 'FPGA 原型验证经验', '["FPGA原型验证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 2 个以上 FPGA 原型板的开发与验证闭环"}', '["JC-19IXLTFBCX"]', 'MINED', 'SK090574', 3, 2, '[998100001]'),
  ('EXP420002', '人形机器人硬件集成经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 1 个以上人形机器人整机的硬件集成与联调"}', '["JC-1SUSMOHF25"]', 'MINED', 'SK090574', 3, 2, '[998100001]'),
  ('EXP420003', '硬件现场调试支持经验', '["FAE现场支持经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立支持 5 家以上客户现场的硬件调试与问题闭环"}', '["JC-1DRLUY5BW2"]', 'MINED', 'SK090574', 3, 2, '[998100001]'),
  ('EXP420004', '海外认证整改经验', '["国际认证整改经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上海外市场认证整改并取得证书"}', '["JC-1RISCIUV2T"]', 'MINED', 'SK090574', 3, 2, '[998100001]'),
  ('EXP420005', '光模块可靠性测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上光模块高低温与老化可靠性测试"}', '["JC-28X1V6L5MT"]', 'MINED', 'SK090575', 3, 2, '[998100001]'),
  ('EXP420006', '光电器件封装经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上光电器件的封装工艺导入"}', '["JC-2GK0OIN8MB"]', 'MINED', 'SK090575', 3, 2, '[998100001]'),
  ('EXP420007', '光电器件可靠性验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"搭建过光电器件可靠性验证体系并运行 1 年以上"}', '["JC-1ZGHS3IQMG"]', 'MINED', 'SK090575', 3, 2, '[998100001]'),
  ('EXP420008', '硅光芯片封装耦合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过 2 款以上硅光芯片的封装耦合与对光调试"}', '["JC-TL7G3JKXB"]', 'MINED', 'SK090575', 3, 2, '[998100001]'),
  ('EXP420009', '硅光晶圆测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过硅光晶圆级测试方案设计并量产落地"}', '["JC-OR08GSSF0"]', 'MINED', 'SK090575', 3, 2, '[998100001]'),
  ('EXP420010', '射频功放设计经验', '["PA设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 款以上量产射频功放电路设计"}', '["JC-1GG00UOL2E"]', 'MINED', 'SK090576', 3, 2, '[998100001]'),
  ('EXP420011', '射频认证测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上无线产品的射频法规认证测试"}', '["JC-1FDQ0I1NLO"]', 'MINED', 'SK090576', 3, 2, '[998100001]'),
  ('EXP420012', '天线阵列调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 套以上天线阵列的方向图调试与定型"}', '["JC-16U6ZZZK92"]', 'MINED', 'SK090576', 3, 2, '[998100001]'),
  ('EXP420013', '毫米波射频测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上毫米波频段产品的射频测试方案"}', '["JC-1FER7LNO1U"]', 'MINED', 'SK090576', 3, 2, '[998100001]'),
  ('EXP420014', '摄像头成像调校经验', '["摄像头调校经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上摄像头模组的成像效果调校"}', '["JC-1LD46LOEGL"]', 'MINED', 'SK090577', 3, 2, '[998100001]'),
  ('EXP420015', '整机声学调音经验', '["声学调音经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上整机的声学调音与量产验收"}', '["JC-QTC0714TW"]', 'MINED', 'SK090577', 3, 2, '[998100001]'),
  ('EXP420016', '显示屏光学调校经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上整机显示屏的光学调校与量产导入"}', '["JC-1G55NQR55T"]', 'MINED', 'SK090577', 3, 2, '[998100001]');
COMMIT;
-- [REVIEW] EXP420001 FPGA 原型验证经验 待人工复核
-- [REVIEW] EXP420002 人形机器人硬件集成经验 待人工复核
-- [REVIEW] EXP420003 硬件现场调试支持经验 待人工复核
-- [REVIEW] EXP420004 海外认证整改经验 待人工复核
-- [REVIEW] EXP420005 光模块可靠性测试经验 待人工复核
-- [REVIEW] EXP420006 光电器件封装经验 待人工复核
-- [REVIEW] EXP420007 光电器件可靠性验证经验 待人工复核
-- [REVIEW] EXP420008 硅光芯片封装耦合经验 待人工复核
-- [REVIEW] EXP420009 硅光晶圆测试经验 待人工复核
-- [REVIEW] EXP420010 射频功放设计经验 待人工复核
-- [REVIEW] EXP420011 射频认证测试经验 待人工复核
-- [REVIEW] EXP420012 天线阵列调试经验 待人工复核
-- [REVIEW] EXP420013 毫米波射频测试经验 待人工复核
-- [REVIEW] EXP420014 摄像头成像调校经验 待人工复核
-- [REVIEW] EXP420015 整机声学调音经验 待人工复核
-- [REVIEW] EXP420016 显示屏光学调校经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-019 电子·通信·半导体 技能树 | 2026-11-29 | N5 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+

-- =============================================================

-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK090573~SK090577 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK090574', '硬件研发与验证技能域', '[]', 'SKILL', NULL, '["JC-19IXLTFBCX","JC-1SUSMOHF25","JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090573', 2, 2, NULL),
  ('SK090575', '光电子与光通信技能域', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT","JC-2GK0OIN8MB","JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090573', 2, 2, NULL),


  ('SK090577', '感知与器件技能域', '[]', 'SKILL', NULL, '["JC-1LD46LOEGL","JC-QTC0714TW","JC-1G55NQR55T"]', 'LLM_GEN', 'SK090573', 2, 2, NULL);
COMMIT;


-- [REVIEW] SK090574 硬件研发与验证技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090575 光电子与光通信技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090576 射频与天线技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090577 感知与器件技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 FPGA研发工程师（职位码: JC-19IXLTFBCX）| 2026-11-29 | 编码区间 SK090578~EXP090589 | 来源清单 | 覆盖: 21条(新12+复用9) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090578', 'FPGA 逻辑设计', '["FPGA开发"]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090574', 3, 2, NULL),

  ('SK090579', '高速接口 FPGA 实现', '["SerDes/PCIe实现"]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),

  ('SK090580', '数字信号处理实现', '["FIR/FFT流水线"]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('SK090581', '图像处理流水线实现', '[]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),


  ('MED090583', '低功耗 FPGA 设计', '[]', 'METHOD', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('SK090584', 'IP 核集成与应用', '[]', 'SKILL', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),


  ('MED090586', '模数混合设计协作', '[]', 'METHOD', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090578', 4, 2, NULL),
  ('MED090587', 'FPGA 工程管理', '["代码版本与CI"]', 'METHOD', NULL, '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090574', 3, 2, NULL),


  ('EXP090589', 'FPGA 研发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 个以上量产 FPGA 项目"}', '["JC-19IXLTFBCX"]', 'LLM_GEN', 'SK090574', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK090579 高速接口 FPGA 实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090580 数字信号处理实现 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090582 SoC FPGA 开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090583 低功耗 FPGA 设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090585 FPGA 板级协作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090586 模数混合设计协作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090587 FPGA 工程管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090588 FPGA 量产配置支持 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090589 FPGA 研发经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 [人形机器人]硬件项目经理（职位码: JC-1SUSMOHF25）| 2026-11-29 | 编码区间 SK090590~EXP090604 | 来源清单 | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090590', '硬件项目管理', '["硬件研发项目管理"]', 'SKILL', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090574', 3, 2, NULL),

  ('MED090591', '项目计划与里程碑', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),

  ('MED090592', '风险与问题管理', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),

  ('MED090593', '研发成本控制', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),

  ('MED090594', '供应商协同管理', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),

  ('MED090595', '打样与试产管理', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),

  ('MED090596', '质量目标管理', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),

  ('MED090597', '项目状态汇报', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),

  ('MED090598', '团队任务分解', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090599', '研发文档体系', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),


  ('MED090601', '供应链交付协同', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),
  ('MED090602', '立项与可行性分析', '[]', 'METHOD', NULL, '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090590', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK090590 硬件项目管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090592 风险与问题管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090593 研发成本控制 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090595 打样与试产管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090596 质量目标管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090598 团队任务分解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090599 研发文档体系 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090601 供应链交付协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090602 立项与可行性分析 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP090604 硬件项目管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 硬件FAE工程师（职位码: JC-1DRLUY5BW2）| 2026-11-29 | 编码区间 SK090605~EXP090617 | 来源清单 | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090605', '硬件应用技术支持', '["硬件FAE支持"]', 'SKILL', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090574', 3, 2, NULL),

  ('MED090606', '原理图评审支持', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('MED090607', '器件选型建议', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('MED090608', '硬件故障排查支持', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('MED090609', '样机测试支持', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('MED090610', '技术方案讲解', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('MED090611', '电源完整性排查', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('MED090612', '信号完整性测量', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('MED090613', 'EMC 整改支持', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('MED090614', '认证测试支持', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('MED090615', 'BOM 成本优化建议', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('MED090616', '供应短缺替代方案', '[]', 'METHOD', NULL, '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090605', 4, 2, NULL),

  ('EXP090617', '硬件 FAE 经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立支持 5 家以上客户的硬件问题闭环"}', '["JC-1DRLUY5BW2"]', 'LLM_GEN', 'SK090574', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090605 硬件应用技术支持 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090606 原理图评审支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090607 器件选型建议 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090609 样机测试支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090610 技术方案讲解 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090612 信号完整性测量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090613 EMC 整改支持 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090615 BOM 成本优化建议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090616 供应短缺替代方案 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 国际认证工程师（职位码: JC-1RISCIUV2T）| 2026-11-29 | 编码区间 SK090618~EXP090635 | 来源清单 | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('MED090619', 'CE 认证流程', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),
  ('MED090620', 'FCC 认证流程', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090621', 'UL 认证流程', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090622', 'CB 体系认证', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090623', 'RoHS 与 REACH 合规', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090624', '各国认证差异分析', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090625', '认证预测试协调', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090626', '认证机构沟通', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090627', '英文技术文档编制', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090628', '测试报告审核', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090629', '工厂审查协调', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090630', '证书维护与变更', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090631', '新法规跟踪', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090632', '认证成本与周期管理', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090633', '无线电设备指令协调', '["RED指令"]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('MED090634', '能效法规跟踪', '[]', 'METHOD', NULL, '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090618', 4, 2, NULL),

  ('EXP090635', '国际认证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 个以上国家或地区的认证项目"}', '["JC-1RISCIUV2T"]', 'LLM_GEN', 'SK090574', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090618 国际认证 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090619 CE 认证流程 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090620 FCC 认证流程 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090622 CB 体系认证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090623 RoHS 与 REACH 合规 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090625 认证预测试协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090626 认证机构沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090628 测试报告审核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090629 工厂审查协调 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090631 新法规跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090632 认证成本与周期管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090634 能效法规跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090635 国际认证经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK090636', '光模块硬件设计', '["光模块开发"]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),


  ('SK090638', '光器件封装应用', '["TOSA/ROSA应用"]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090639', '激光器驱动电路', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),


  ('SK090641', '数字信号处理芯片应用', '["DSP/CDR电路"]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),
  ('SK090642', '光口与金手指设计', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),

  ('SK090643', '温控与 TEC 设计', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),

  ('SK090644', '监控与 DDM 电路', '[]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),

  ('SK090645', '模块监控协议实现', '["I2C监控接口"]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),

  ('SK090646', '高速光模块速率演进', '["100G/400G/800G"]', 'SKILL', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090636', 4, 2, NULL),

  ('MED090647', '眼图与抖动测试', '[]', 'METHOD', NULL, '["JC-28X1V6L5MT","JC-1LD46LOEGL"]', 'MINED', 'SK090575', 3, 2, '[991000024]'),

  ('MED090648', '误码率测试', '[]', 'METHOD', NULL, '["JC-28X1V6L5MT","JC-1LD46LOEGL"]', 'MINED', 'SK090575', 3, 2, '[991000040]'),

  ('MED090649', '光模块老化筛选', '[]', 'METHOD', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),

  ('MED090650', '光模块温循测试', '[]', 'METHOD', NULL, '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),

  ('MED090651', '光模块 MSA 规范', '[]', 'METHOD', NULL, '["JC-28X1V6L5MT"]', 'MINED', 'SK090575', 3, 2, '[991000039,991000038]'),

  ('EXP090652', '光模块开发经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上光模块产品开发"}', '["JC-28X1V6L5MT"]', 'LLM_GEN', 'SK090575', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090636 光模块硬件设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090637 光模块原理与结构 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090638 光器件封装应用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090639 激光器驱动电路 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090640 TIA 与限幅放大电路 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090641 数字信号处理芯片应用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090642 光口与金手指设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090643 温控与 TEC 设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090644 监控与 DDM 电路 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090645 模块监控协议实现 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090646 高速光模块速率演进 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090649 光模块老化筛选 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090650 光模块温循测试 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 光电器件工程师（职位码: JC-2GK0OIN8MB）| 2026-11-29 | 编码区间 SK090653~EXP090671 | 来源清单 [991000044] 多物理场仿真资料 | COMSOL | https://www.comsol.com/ [991000037] IEEE 标准库 | IEEE | https://standards.ieee.org/ [991000035] ITU-T 建议书 | 国际电信联盟 | https://www.itu.int/rec/T-REC | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK090654', '激光器原理与设计', '["LD/VCSEL设计"]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('SK090655', '探测器设计', '["PIN/APD设计"]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),


  ('SK090657', '光器件封装设计', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('SK090658', '光芯片制造工艺', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),


  ('SK090660', '铌酸锂器件基础', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),
  ('SK090661', '集成光路设计', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),


  ('MED090663', '光电参数测试', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB","JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090664', '耦合效率优化', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),


  ('SK090666', '硅光集成基础', '[]', 'SKILL', NULL, '["JC-2GK0OIN8MB","JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090667', '光芯片流片协作', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090653', 4, 2, NULL),


  ('MED090669', '光器件标准解读', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB"]', 'MINED', 'SK090575', 3, 2, '[991000037,991000035]'),
  ('MED090670', '器件散热设计', '[]', 'METHOD', NULL, '["JC-2GK0OIN8MB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),


COMMIT;

-- [REVIEW] SK090653 光电器件设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090654 激光器原理与设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090655 探测器设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090656 光波导与耦合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090657 光器件封装设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090658 光芯片制造工艺 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090659 光电子外延材料 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090660 铌酸锂器件基础 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090661 集成光路设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090662 光器件可靠性评估 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090663 光电参数测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090664 耦合效率优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090666 硅光集成基础 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090667 光芯片流片协作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090668 器件成本分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090670 器件散热设计 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090671 光电器件设计经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 光电器件测试验证工程师（职位码: JC-1ZGHS3IQMG）| 2026-11-29 | 编码区间 SK090672~EXP090688 | 来源清单 [991000041] 光通信测试仪器资料 | EXFO | https://www.exfo.com/ [991000040] 光与射频测量仪器资料 | Anritsu | https://www.anritsu.com/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090672', '光电器件测试', '["光器件测试"]', 'SKILL', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('MED090673', '光功率与波长测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG","JC-OR08GSSF0"]', 'MINED', 'SK090672', 4, 2, '[991000041]'),


  ('MED090675', '器件带宽测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090676', '器件灵敏度测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),


  ('MED090678', '光器件自动化测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('TOL090679', '光耦合测试台操作', '[]', 'TOOL', NULL, '["JC-1ZGHS3IQMG","JC-OR08GSSF0"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),


  ('MED090681', '光器件失效分析', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090682', '功率稳定性测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),


  ('MED090684', '光测试治具设计', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('MED090685', '光模块一致性验证', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),


  ('MED090687', '远场与近场测试', '[]', 'METHOD', NULL, '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090672', 4, 2, NULL),
  ('EXP090688', '光电器件测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"搭建过光器件测试线并量产支持 1 年以上"}', '["JC-1ZGHS3IQMG"]', 'LLM_GEN', 'SK090575', 3, 2, NULL);


-- [REVIEW] SK090672 光电器件测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090675 器件带宽测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090677 光器件可靠性试验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090678 光器件自动化测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090680 光器件测试规格 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090681 光器件失效分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090682 功率稳定性测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090683 光器件老化筛选 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090684 光测试治具设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090685 光模块一致性验证 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090686 客户规格对接 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090687 远场与近场测试 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090688 光电器件测试经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 硅光设计工程师（职位码: JC-TL7G3JKXB）| 2026-11-29 | 编码区间 SK090689~EXP090705 | 来源清单 [991000044] 多物理场仿真资料 | COMSOL | https://www.comsol.com/ [991000043] 光学设计软件资料 | Ansys Zemax | https://www.zemax.com/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090689', '硅光子设计', '["硅光设计"]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),

  ('SK090690', '硅光工艺平台', '[]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),

  ('SK090691', '无源波导器件设计', '[]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),

  ('SK090692', '硅光调制器设计', '[]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),

  ('SK090693', '锗探测器集成', '[]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),

  ('SK090694', '光栅耦合设计', '[]', 'SKILL', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),

  ('MED090695', '硅光版图设计', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),

  ('MED090696', '波导模式仿真', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'MINED', 'SK090689', 4, 2, '[991000044,991000043]'),

  ('MED090697', '光链路系统仿真', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),

  ('MED090698', '硅光 PDK 应用', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),

  ('MED090699', '硅光流片协作', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),


  ('MED090701', '硅光测试验证协作', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),
  ('MED090702', '硅光设计规则检查', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090689', 4, 2, NULL),


  ('MED090704', '硅光可靠性基础', '[]', 'METHOD', NULL, '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),
  ('EXP090705', '硅光设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过至少一次硅光芯片流片全流程"}', '["JC-TL7G3JKXB"]', 'LLM_GEN', 'SK090575', 3, 2, NULL);


-- [REVIEW] SK090689 硅光子设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090690 硅光工艺平台 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090692 硅光调制器设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090693 锗探测器集成 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090695 硅光版图设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090697 光链路系统仿真 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090699 硅光流片协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090700 光电协同设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090702 硅光设计规则检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090703 光电共封装知识 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP090705 硅光设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 硅光测试工程师（职位码: JC-OR08GSSF0）| 2026-11-29 | 编码区间 SK090706~EXP090723 | 来源清单 [991000041] 光通信测试仪器资料 | EXFO | https://www.exfo.com/ [991000040] 光与射频测量仪器资料 | Anritsu | https://www.anritsu.com/ | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注


INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090706', '硅光芯片测试', '["硅光测试"]', 'SKILL', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),

  ('MED090707', '插入损耗测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090708', 'PDL 测试', '["偏振相关损耗"]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090709', '耦合效率测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090710', '硅光高速测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090711', '硅光温漂测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090712', '硅光晶圆级测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090713', '硅光测试程序开发', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090714', '硅光良率分析', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090715', '硅光失效定位', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090716', '硅光测试规范', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090717', '激光安全操作', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090575', 3, 2, NULL),

  ('MED090718', '保偏测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090719', '硅光封装后测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090720', '偏振态测量', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090721', '群时延测试', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('MED090722', '硅光测试自动化脚本', '[]', 'METHOD', NULL, '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090706', 4, 2, NULL),

  ('EXP090723', '硅光测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过硅光芯片晶圆级到封装级测试体系"}', '["JC-OR08GSSF0"]', 'LLM_GEN', 'SK090575', 3, 2, NULL);

COMMIT;
-- [REVIEW] SK090706 硅光芯片测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090708 PDL 测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090709 耦合效率测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090711 硅光温漂测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090712 硅光晶圆级测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090714 硅光良率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090715 硅光失效定位 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090717 激光安全操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090718 保偏测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090720 偏振态测量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090721 群时延测试 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP090723 硅光测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 射频电路设计工程师（职位码: JC-1GG00UOL2E）| 2026-11-29 | 编码区间 SK090724~EXP090743 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090724', '射频电路设计', '["RF电路设计"]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090576', 3, 2, NULL),
  ('SK090725', '射频器件基础', '["LNA/PA/滤波器"]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('SK090726', '阻抗匹配设计', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E","JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('MED090727', 'S 参数与史密斯圆图', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E","JC-1FER7LNO1U","JC-QTC0714TW"]', 'MINED', 'SK090724', 4, 2, '[991000024]'),

  ('MED090728', '噪声系数分析', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E","JC-1FER7LNO1U","JC-QTC0714TW"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('MED090729', '线性度与交调分析', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E","JC-1FER7LNO1U","JC-QTC0714TW"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('SK090730', '滤波器设计', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('SK090731', '功放设计', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('SK090732', '低噪放设计', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('SK090733', '锁相环与频率合成', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('SK090734', '传输线与微带设计', '[]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('MED090735', '射频 PCB 布局规范', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('MED090736', '射频隔离设计', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('MED090737', '射频电路仿真', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E","JC-1FER7LNO1U","JC-QTC0714TW"]', 'MINED', 'SK090724', 4, 2, '[991000024]'),

  ('MED090738', '射频版图协同', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('MED090739', '射频器件建模', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('MED090740', '射频电路调试', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('SK090741', '无线前端模组设计', '["WiFi/BT前端"]', 'SKILL', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('MED090742', '射频开关与控制电路', '[]', 'METHOD', NULL, '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090724', 4, 2, NULL),

  ('EXP090743', '射频设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 3 款以上量产射频电路"}', '["JC-1GG00UOL2E"]', 'LLM_GEN', 'SK090576', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090724 射频电路设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090725 射频器件基础 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090726 阻抗匹配设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090729 线性度与交调分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090730 滤波器设计 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090732 低噪放设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090733 锁相环与频率合成 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090735 射频 PCB 布局规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090736 射频隔离设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090739 射频器件建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090740 射频电路调试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090742 射频开关与控制电路 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090743 射频设计经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK090744', '射频测试方案', '["射频测试规划"]', 'SKILL', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090576', 3, 2, NULL),


  ('TOL090746', '信号发生器应用', '[]', 'TOOL', NULL, '["JC-1FDQ0I1NLO"]', 'MINED', 'SK090576', 3, 2, '[991000024]'),
  ('MED090747', '功率测量', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),


  ('MED090749', 'EVM 测试', '["误差向量幅度"]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),
  ('MED090750', 'ACLR 与杂散测试', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),

  ('MED090751', '阻塞与互调测试', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),

  ('MED090752', '射频一致性测试', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'MINED', 'SK090744', 4, 2, '[991000036]'),

  ('MED090753', '射频产测校准', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),

  ('MED090754', '射频器件与附件使用', '["衰减器/耦合器"]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),

  ('MED090755', '屏蔽箱与暗室测试', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),

  ('MED090756', '多协议射频测试', '["GPS/BT/WiFi测试"]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),

  ('MED090757', '射频测试报告', '[]', 'METHOD', NULL, '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090744', 4, 2, NULL),

  ('EXP090758', '射频测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上无线产品的射频测试认证"}', '["JC-1FDQ0I1NLO"]', 'LLM_GEN', 'SK090576', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090744 射频测试方案 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090747 功率测量 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090748 灵敏度测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090749 EVM 测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090750 ACLR 与杂散测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090751 阻塞与互调测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090753 射频产测校准 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090754 射频器件与附件使用 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090755 屏蔽箱与暗室测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090756 多协议射频测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090757 射频测试报告 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090758 射频测试经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 天线设计工程师（职位码: JC-16U6ZZZK92）| 2026-11-29 | 编码区间 SK090759~EXP090777 | 来源清单 [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('SK090759', '天线设计', '["天线开发"]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090576', 3, 2, NULL),


  ('SK090761', '倒 F 天线设计', '["PIFA/IFA设计"]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('SK090762', '阵列天线设计', '[]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),


  ('SK090764', '毫米波天线设计', '[]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('SK090765', '大规模 MIMO 天线', '[]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),


  ('MED090767', '无源互调控制', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('MED090768', '天线隔离与去耦', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),


  ('MED090770', '整机共形设计', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('MED090771', '天线材料选型', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),


  ('MED090773', '天线环境测试', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('SK090774', '车载天线设计', '[]', 'SKILL', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),


  ('MED090776', '天线馈电转接设计', '[]', 'METHOD', NULL, '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090759', 4, 2, NULL),
  ('EXP090777', '天线设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 5 款以上量产天线"}', '["JC-16U6ZZZK92"]', 'LLM_GEN', 'SK090576', 3, 2, NULL);


-- [REVIEW] SK090759 天线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090760 天线原理与参数 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090762 阵列天线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090763 波束赋形基础 | LLM_GEN 待人工补充来源


-- [REVIEW] SK090765 大规模 MIMO 天线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090766 馈电网络设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090767 无源互调控制 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090768 天线隔离与去耦 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090769 方向图测量 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090770 整机共形设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090771 天线材料选型 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090773 天线环境测试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090774 车载天线设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090775 基站天线工艺知识 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090776 天线馈电转接设计 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP090777 天线设计经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 射频仿真设计师（职位码: JC-1FER7LNO1U）| 2026-11-29 | 编码区间 SK090778~EXP090792 | 来源清单 [991000024] Keysight 测试测量仪器资料 | Keysight | https://www.keysight.com/ [991000032] MathWorks 文档 | MathWorks | https://www.mathworks.com/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090778', '射频系统仿真', '["RF系统仿真"]', 'SKILL', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090576', 3, 2, NULL),

  ('MED090779', '链路预算分析', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),

  ('MED090780', '射频系统级仿真', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),

  ('MED090781', '调制解调链路仿真', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),

  ('SK090782', '信道建模', '[]', 'SKILL', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),

  ('MED090783', '相控阵仿真分析', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),

  ('MED090784', '仿真实测对标', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),

  ('MED090785', '仿真自动化脚本', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),

  ('MED090786', '射频后仿真', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),


  ('MED090788', '仿真报告输出', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('MED090789', '系统算法建模', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'MINED', 'SK090778', 4, 2, '[991000032]'),


  ('MED090791', '杂散与互调仿真', '[]', 'METHOD', NULL, '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090778', 4, 2, NULL),
  ('EXP090792', '射频仿真经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"支撑过 3 款以上射频系统的仿真定型"}', '["JC-1FER7LNO1U"]', 'LLM_GEN', 'SK090576', 3, 2, NULL);


-- [REVIEW] SK090778 射频系统仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090779 链路预算分析 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090781 调制解调链路仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090782 信道建模 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090784 仿真实测对标 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090785 仿真自动化脚本 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090787 射频模型提取 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090788 仿真报告输出 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090791 杂散与互调仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090792 射频仿真经验 | LLM_GEN 待人工补充来源


START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK090793', '摄像头模组设计', '["camera模组"]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090577', 3, 2, NULL),

  ('SK090794', '图像传感器原理', '["CMOS sensor"]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('MED090795', '镜头选型', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('SK090796', '摄像头封装工艺', '["CSP/COB工艺"]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('MED090797', '摄像头 FPC 设计', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('MED090798', '传感器时序调试', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('MED090799', '成像调优', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('MED090800', '噪点与坏点分析', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('SK090801', 'AF/OIS 调试', '["自动对焦与防抖"]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('MED090802', '色彩校准与 ISP 联调', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('MED090803', '低照与 HDR 测试', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('MED090804', '摄像头可靠性测试', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('MED090805', '摄像头产线标定', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('MED090806', '竞品模组拆解', '[]', 'METHOD', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),

  ('SK090807', '红外与特殊光谱应用', '[]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),
  ('SK090808', '车载摄像头要求', '[]', 'SKILL', NULL, '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090793', 4, 2, NULL),


  ('EXP090810', '摄像头模组经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上摄像头模组量产导入"}', '["JC-1LD46LOEGL"]', 'LLM_GEN', 'SK090577', 3, 2, NULL);
COMMIT;


-- [REVIEW] SK090794 图像传感器原理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090795 镜头选型 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090797 摄像头 FPC 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090798 传感器时序调试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090800 噪点与坏点分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090801 AF/OIS 调试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090803 低照与 HDR 测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090804 摄像头可靠性测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090806 竞品模组拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090807 红外与特殊光谱应用 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090809 模组供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090810 摄像头模组经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK090811', '声学设计', '["电声设计"]', 'SKILL', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090577', 3, 2, NULL),

  ('SK090812', '电声器件原理', '["扬声器/麦克风原理"]', 'SKILL', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('SK090813', '麦克风结构设计', '[]', 'SKILL', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090814', '扬声器选型与布局', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090815', '音腔仿真', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'MINED', 'SK090811', 4, 2, '[991000044]'),

  ('SK090816', '主动降噪基础', '[]', 'SKILL', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('SK090817', '多麦克风阵列设计', '[]', 'SKILL', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090818', '语音质量测试', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090819', '消声室测量', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090820', '失真与谐振分析', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090821', '防水声学设计', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090822', '通话降噪调试', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090823', '声学自动化测试', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090824', '声学供应商管理', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090825', '低功耗音频设计', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090826', '声学器件可靠性', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('MED090827', '语音入网认证', '[]', 'METHOD', NULL, '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090811', 4, 2, NULL),

  ('EXP090828', '声学设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上整机声学方案落地"}', '["JC-QTC0714TW"]', 'LLM_GEN', 'SK090577', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090811 声学设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090812 电声器件原理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090813 麦克风结构设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090814 扬声器选型与布局 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090816 主动降噪基础 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090817 多麦克风阵列设计 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090819 消声室测量 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090820 失真与谐振分析 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090822 通话降噪调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090823 声学自动化测试 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090825 低功耗音频设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090826 声学器件可靠性 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP090828 声学设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 职位 显示技术工程师（职位码: JC-1G55NQR55T）| 2026-11-29 | 编码区间 SK090829~EXP090846 | 来源清单 | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK090829', '显示技术设计', '["显示方案设计"]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090577', 3, 2, NULL),
  ('SK090830', '显示面板原理', '["LCD/OLED原理"]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),


  ('MED090832', '亮度与色域调优', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),
  ('MED090833', '显示画质评价', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),


  ('SK090835', '柔性与折叠显示', '[]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('MED090836', '显示可靠性测试', '["烧屏残影评估"]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('MED090837', '面板供应商管理', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('MED090838', '显示量产良率', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('MED090839', '新型显示技术跟踪', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('SK090840', '屏下指纹集成', '[]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('SK090841', '光学膜材知识', '[]', 'SKILL', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('MED090842', '色彩管理标准应用', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('MED090843', '显示产线审核', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('MED090844', '护眼与频闪评估', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('MED090845', '显示触控一体调试', '[]', 'METHOD', NULL, '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090829', 4, 2, NULL),

  ('EXP090846', '显示技术经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上整机显示屏方案导入"}', '["JC-1G55NQR55T"]', 'LLM_GEN', 'SK090577', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK090829 显示技术设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090830 显示面板原理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090831 触控技术集成 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090832 亮度与色域调优 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090833 显示画质评价 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090834 低功耗显示设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK090835 柔性与折叠显示 | LLM_GEN 待人工补充来源

-- [REVIEW] MED090836 显示可靠性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090837 面板供应商管理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090839 新型显示技术跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK090840 屏下指纹集成 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090842 色彩管理标准应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED090843 显示产线审核 | LLM_GEN 待人工补充来源


-- [REVIEW] MED090845 显示触控一体调试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP090846 显示技术经验 | LLM_GEN 待人工补充来源


-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片


-- BATCH: 行业 BOSS-019 电子·通信·半导体 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420001~EXP420016 | 来源清单 [998100001] | 覆盖: 16条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('EXP420001', 'FPGA 原型验证经验', '["FPGA原型验证经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 2 个以上 FPGA 原型板的开发与验证闭环"}', '["JC-19IXLTFBCX"]', 'MINED', 'SK090574', 3, 2, '[998100001]'),
  ('EXP420002', '人形机器人硬件集成经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 1 个以上人形机器人整机的硬件集成与联调"}', '["JC-1SUSMOHF25"]', 'MINED', 'SK090574', 3, 2, '[998100001]'),


  ('EXP420004', '海外认证整改经验', '["国际认证整改经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上海外市场认证整改并取得证书"}', '["JC-1RISCIUV2T"]', 'MINED', 'SK090574', 3, 2, '[998100001]'),
  ('EXP420005', '光模块可靠性测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上光模块高低温与老化可靠性测试"}', '["JC-28X1V6L5MT"]', 'MINED', 'SK090575', 3, 2, '[998100001]'),


  ('EXP420007', '光电器件可靠性验证经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"搭建过光电器件可靠性验证体系并运行 1 年以上"}', '["JC-1ZGHS3IQMG"]', 'MINED', 'SK090575', 3, 2, '[998100001]'),

  ('EXP420008', '硅光芯片封装耦合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成过 2 款以上硅光芯片的封装耦合与对光调试"}', '["JC-TL7G3JKXB"]', 'MINED', 'SK090575', 3, 2, '[998100001]'),

  ('EXP420009', '硅光晶圆测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过硅光晶圆级测试方案设计并量产落地"}', '["JC-OR08GSSF0"]', 'MINED', 'SK090575', 3, 2, '[998100001]'),

  ('EXP420010', '射频功放设计经验', '["PA设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 款以上量产射频功放电路设计"}', '["JC-1GG00UOL2E"]', 'MINED', 'SK090576', 3, 2, '[998100001]'),

  ('EXP420011', '射频认证测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上无线产品的射频法规认证测试"}', '["JC-1FDQ0I1NLO"]', 'MINED', 'SK090576', 3, 2, '[998100001]'),

  ('EXP420012', '天线阵列调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 套以上天线阵列的方向图调试与定型"}', '["JC-16U6ZZZK92"]', 'MINED', 'SK090576', 3, 2, '[998100001]'),

  ('EXP420013', '毫米波射频测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上毫米波频段产品的射频测试方案"}', '["JC-1FER7LNO1U"]', 'MINED', 'SK090576', 3, 2, '[998100001]'),

  ('EXP420014', '摄像头成像调校经验', '["摄像头调校经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上摄像头模组的成像效果调校"}', '["JC-1LD46LOEGL"]', 'MINED', 'SK090577', 3, 2, '[998100001]'),

  ('EXP420015', '整机声学调音经验', '["声学调音经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上整机的声学调音与量产验收"}', '["JC-QTC0714TW"]', 'MINED', 'SK090577', 3, 2, '[998100001]'),

  ('EXP420016', '显示屏光学调校经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上整机显示屏的光学调校与量产导入"}', '["JC-1G55NQR55T"]', 'MINED', 'SK090577', 3, 2, '[998100001]');

COMMIT;

-- [REVIEW] EXP420001 FPGA 原型验证经验 待人工复核

-- [REVIEW] EXP420002 人形机器人硬件集成经验 待人工复核

-- [REVIEW] EXP420003 硬件现场调试支持经验 待人工复核

-- [REVIEW] EXP420004 海外认证整改经验 待人工复核

-- [REVIEW] EXP420005 光模块可靠性测试经验 待人工复核

-- [REVIEW] EXP420006 光电器件封装经验 待人工复核

-- [REVIEW] EXP420007 光电器件可靠性验证经验 待人工复核

-- [REVIEW] EXP420008 硅光芯片封装耦合经验 待人工复核

-- [REVIEW] EXP420009 硅光晶圆测试经验 待人工复核

-- [REVIEW] EXP420010 射频功放设计经验 待人工复核

-- [REVIEW] EXP420011 射频认证测试经验 待人工复核

-- [REVIEW] EXP420012 天线阵列调试经验 待人工复核

-- [REVIEW] EXP420013 毫米波射频测试经验 待人工复核

-- [REVIEW] EXP420014 摄像头成像调校经验 待人工复核
-- [REVIEW] EXP420015 整机声学调音经验 待人工复核



START TRANSACTION;
INSERT INTO kb_skill
VALUES
  ('EXP090604', '硬件项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整管理过 3 个以上硬件研发项目"}', '["JC-1SUSMOHF25"]', 'LLM_GEN', 'SK090574', 3, 2, NULL);
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
