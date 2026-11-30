-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-013 计算机服务 技能树 | 2026-11-29 | N3 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK045001~SK060000 
-- =============================================================
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK046709 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046709', '计算机服务行业技能域', '[]', 'SKILL', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-18Q1ID7QHL"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK046710', 'IT支持与桌面服务域', '[]', 'SKILL', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-18Q1ID7QHL"]', 'LLM_GEN', 'SK046709', 2, 2, NULL),
  ('SK046711', '系统与网络运维域', '[]', 'SKILL', NULL, '["JC-174A26A9VP","JC-13WA6POKR6","JC-118H9FFC86"]', 'LLM_GEN', 'SK046709', 2, 2, NULL),
  ('SK046712', '实施与交付域', '[]', 'SKILL', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046709', 2, 2, NULL),
  ('SK046713', '售后与技术支持域', '[]', 'SKILL', NULL, '["JC-8JJLNMQ2Q","JC-10QS1NWOLN","JC-139X5JGTFI"]', 'LLM_GEN', 'SK046709', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK046709 计算机服务行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046710 IT支持与桌面服务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046711 系统与网络运维域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046712 实施与交付域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046713 售后与技术支持域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 IT技术支持工程师（职位码: JC-1MIT7K5G71）| 2026-11-29 | 编码区间 TOL046714~MED046737 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 29条(新23+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL046714', 'Windows 系统支持', '["Windows"]', 'TOOL', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-18Q1ID7QHL"]', 'MINED', 'SK046710', 3, 2, '[980000024]'),
  ('MED046715', '打印机维护', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-2KDONK0Y85"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046716', '工单处理流程', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-2KDONK0Y85"]', 'MINED', 'SK046710', 3, 2, '[980000025]'),
  ('MED046717', 'IT服务台运营', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-2KDONK0Y85","JC-1Y0H467GMB"]', 'MINED', 'SK046710', 3, 2, '[980000025]'),
  ('MED046718', '用户账号管理', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-18Q1ID7QHL","JC-2KDONK0Y85"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046719', '终端安全管理', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-18Q1ID7QHL","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046720', '现场支持', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-18Q1ID7QHL"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046721', '企业邮箱维护', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-18Q1ID7QHL","JC-2KDONK0Y85"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046722', '会议保障', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-2KDONK0Y85","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('SK046724', '服务响应时效', '[]', 'SKILL', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-18Q1ID7QHL"]', 'MINED', 'SK046710', 3, 2, '[980000025]'),
  ('MED046725', '知识库建设', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-2KDONK0Y85","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('SK046726', '服务意识', '[]', 'SKILL', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-18Q1ID7QHL"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046727', '故障诊断流程', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-18Q1ID7QHL","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046728', '系统重装', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046729', '数据备份恢复', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-18Q1ID7QHL","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046730', '病毒查杀', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046731', '硬件维修协调', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-18Q1ID7QHL","JC-8JJLNMQ2Q"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046732', '软件部署', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-18Q1ID7QHL","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046733', '网络连接排查', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046734', '外设支持', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-15C79D83EX","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046735', 'IT使用培训', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-2KDONK0Y85","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046736', '系统升级', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-18Q1ID7QHL","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046737', '周期服务报告', '[]', 'METHOD', NULL, '["JC-1MIT7K5G71","JC-2KDONK0Y85","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046715 打印机维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046718 用户账号管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046719 终端安全管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046720 现场支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046721 企业邮箱维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046722 会议保障 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046725 知识库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046726 服务意识 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046727 故障诊断流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046728 系统重装 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046729 数据备份恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046730 病毒查杀 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046731 硬件维修协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046732 软件部署 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046733 网络连接排查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046734 外设支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046735 IT使用培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046736 系统升级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046737 周期服务报告 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 助理IT工程师（职位码: JC-15C79D83EX）| 2026-11-29 | 编码区间 MED046738~MED046746 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046738', '设备台账记录', '[]', 'METHOD', NULL, '["JC-15C79D83EX","JC-2KDONK0Y85"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046739', '线缆整理', '[]', 'METHOD', NULL, '["JC-15C79D83EX","JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046740', '工单记录', '[]', 'METHOD', NULL, '["JC-15C79D83EX","JC-1LTBK3ATFG","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046741', '助理协助规范', '[]', 'METHOD', NULL, '["JC-15C79D83EX"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046742', '耗材更换', '[]', 'METHOD', NULL, '["JC-15C79D83EX","JC-2KDONK0Y85"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046743', '电话支持', '[]', 'METHOD', NULL, '["JC-15C79D83EX","JC-1LTBK3ATFG","JC-136GEER1X"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046744', '库房整理', '[]', 'METHOD', NULL, '["JC-15C79D83EX","JC-2KDONK0Y85"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046745', '工单分派', '[]', 'METHOD', NULL, '["JC-15C79D83EX","JC-136GEER1X","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046746', '初步排查', '[]', 'METHOD', NULL, '["JC-15C79D83EX","JC-1LTBK3ATFG"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046738 设备台账记录 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046739 线缆整理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046740 工单记录 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046741 助理协助规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046742 耗材更换 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046743 电话支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046744 库房整理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046745 工单分派 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046746 初步排查 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 IT工程师（职位码: JC-18Q1ID7QHL）| 2026-11-29 | 编码区间 MED046747~MED046757 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 27条(新11+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046747', '服务器基础维护', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL","JC-174A26A9VP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046748', '虚拟机使用', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL","JC-13WA6POKR6"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046749', 'NAS 维护', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046750', '域控维护', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046751', '组策略配置', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046752', '权限分配', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL","JC-2KDONK0Y85","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046753', '监控巡检', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL","JC-174A26A9VP","JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046754', '故障升级处理', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL","JC-1LTBK3ATFG","JC-136GEER1X"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046755', 'IT 流程制定', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046756', '备份策略执行', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL","JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046757', '补丁更新', '[]', 'METHOD', NULL, '["JC-18Q1ID7QHL","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046747 服务器基础维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046748 虚拟机使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046749 NAS 维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046750 域控维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046751 组策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046752 权限分配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046753 监控巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046754 故障升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046755 IT 流程制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046756 备份策略执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046757 补丁更新 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 IT专员（职位码: JC-2KDONK0Y85）| 2026-11-29 | 编码区间 MED046723~MED046770 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 31条(新11+复用20) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046723', 'IT 采购协助', '[]', 'METHOD', NULL, '["JC-2KDONK0Y85","JC-1Y0H467GMB","JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046758', '会议室支持', '[]', 'METHOD', NULL, '["JC-2KDONK0Y85"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046759', 'IT 制度执行', '[]', 'METHOD', NULL, '["JC-2KDONK0Y85","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046760', '用户服务回访', '[]', 'METHOD', NULL, '["JC-2KDONK0Y85","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046761', '设备调拨', '[]', 'METHOD', NULL, '["JC-2KDONK0Y85","JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046762', '供应商对接', '[]', 'METHOD', NULL, '["JC-2KDONK0Y85","JC-1Y0H467GMB","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046763', '满意度调查', '[]', 'METHOD', NULL, '["JC-2KDONK0Y85","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046764', '需求收集', '[]', 'METHOD', NULL, '["JC-2KDONK0Y85","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046765', '数据统计上报', '[]', 'METHOD', NULL, '["JC-2KDONK0Y85","JC-1HATVJUVC","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046766', '培训组织协助', '[]', 'METHOD', NULL, '["JC-2KDONK0Y85","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046770', '软件正版化', '[]', 'METHOD', NULL, '["JC-1Y0H467GMB","JC-2KDONK0Y85"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046723 IT 采购协助 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046758 会议室支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046759 IT 制度执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046760 用户服务回访 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046761 设备调拨 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046762 供应商对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046763 满意度调查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046764 需求收集 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046765 数据统计上报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046766 培训组织协助 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046770 软件正版化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 桌面运维工程师（职位码: JC-1Y0H467GMB）| 2026-11-29 | 编码区间 MED046767~MED046774 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 38条(新7+复用31) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046767', '桌面标准化', '[]', 'METHOD', NULL, '["JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046768', '批量装机', '[]', 'METHOD', NULL, '["JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046769', '终端准入控制', '[]', 'METHOD', NULL, '["JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046771', '打印服务管理', '[]', 'METHOD', NULL, '["JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046772', '桌面虚拟化', '[]', 'METHOD', NULL, '["JC-1Y0H467GMB"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046773', '用户数据迁移', '[]', 'METHOD', NULL, '["JC-1Y0H467GMB","JC-11RSA9JNZL"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046774', '办公网维护', '[]', 'METHOD', NULL, '["JC-1Y0H467GMB","JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046767 桌面标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046768 批量装机 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046769 终端准入控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046771 打印服务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046772 桌面虚拟化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046773 用户数据迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046774 办公网维护 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 信息化专员（职位码: JC-UR10CBCEP）| 2026-11-29 | 编码区间 MED046775~MED046967 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046775', '信息化规划协助', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('TOL046776', 'OA 系统管理', '[]', 'TOOL', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046777', '业务系统支持', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046778', '信息化培训', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046779', '数字化工具推广', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046780', '流程线上化', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046781', '信息系统权限', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046782', '报表收集汇总', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046962', '信息化项目管理协助', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046963', '信息系统台账', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046964', '内网门户维护', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046965', '数据安全意识宣导', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046966', '供应商发票登记', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046967', 'IT 年度预算协助', '[]', 'METHOD', NULL, '["JC-UR10CBCEP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046775 信息化规划协助 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046776 OA 系统管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046777 业务系统支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046778 信息化培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046779 数字化工具推广 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046780 流程线上化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046781 信息系统权限 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046782 报表收集汇总 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046962 信息化项目管理协助 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046963 信息系统台账 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046964 内网门户维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046965 数据安全意识宣导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046966 供应商发票登记 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046967 IT 年度预算协助 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 网络管理支持岗（职位码: JC-174A26A9VP）| 2026-11-29 | 编码区间 TOL046783~MED046951 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL046783', '交换机配置', '[]', 'TOOL', NULL, '["JC-174A26A9VP","JC-2HGT8WRX5S","JC-11RSA9JNZL"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046784', '路由配置', '[]', 'METHOD', NULL, '["JC-174A26A9VP"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046785', '网络故障排查', '[]', 'METHOD', NULL, '["JC-174A26A9VP","JC-13WA6POKR6","JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046787', '网络设备维护', '[]', 'METHOD', NULL, '["JC-174A26A9VP","JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046788', 'IP 地址规划', '[]', 'METHOD', NULL, '["JC-174A26A9VP"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046789', '拓扑管理', '[]', 'METHOD', NULL, '["JC-174A26A9VP","JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('TOL046792', '上网行为管理', '[]', 'TOOL', NULL, '["JC-174A26A9VP"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046793', '防火墙维护', '[]', 'METHOD', NULL, '["JC-174A26A9VP"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046794', 'VLAN 划分', '[]', 'METHOD', NULL, '["JC-174A26A9VP"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046795', '无线网络管理', '[]', 'METHOD', NULL, '["JC-174A26A9VP"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046796', '带宽监控', '[]', 'METHOD', NULL, '["JC-174A26A9VP","JC-13WA6POKR6"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046797', '网络割接', '[]', 'METHOD', NULL, '["JC-174A26A9VP","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046798', '链路冗余设计', '[]', 'METHOD', NULL, '["JC-174A26A9VP"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046799', '网络台账', '[]', 'METHOD', NULL, '["JC-174A26A9VP"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046800', '厂商工单跟进', '[]', 'METHOD', NULL, '["JC-174A26A9VP","JC-8JJLNMQ2Q"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046801', 'VPN 维护', '[]', 'METHOD', NULL, '["JC-174A26A9VP"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046951', '系统资源查看', '[]', 'METHOD', NULL, '["JC-13WA6POKR6","JC-174A26A9VP"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL046783 交换机配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046784 路由配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046785 网络故障排查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046787 网络设备维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046788 IP 地址规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046789 拓扑管理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046792 上网行为管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046793 防火墙维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046794 VLAN 划分 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046795 无线网络管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046796 带宽监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046797 网络割接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046798 链路冗余设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046799 网络台账 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046800 厂商工单跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046801 VPN 维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046951 系统资源查看 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 系统运维专员（职位码: JC-13WA6POKR6）| 2026-11-29 | 编码区间 MED046790~MED046952 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046790', '备份恢复演练', '[]', 'METHOD', NULL, '["JC-13WA6POKR6","JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046791', '安全基线核查', '[]', 'METHOD', NULL, '["JC-13WA6POKR6","JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046802', '系统巡检', '[]', 'METHOD', NULL, '["JC-13WA6POKR6","JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046803', '服务监控', '[]', 'METHOD', NULL, '["JC-13WA6POKR6","JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046804', '日志查看分析', '[]', 'METHOD', NULL, '["JC-13WA6POKR6","JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046805', '进程排查', '[]', 'METHOD', NULL, '["JC-13WA6POKR6"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046806', '磁盘空间管理', '[]', 'METHOD', NULL, '["JC-13WA6POKR6","JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046807', '系统加固', '[]', 'METHOD', NULL, '["JC-13WA6POKR6","JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046808', '中间件支持', '[]', 'METHOD', NULL, '["JC-13WA6POKR6","JC-1HG860EXDE"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046948', '数据库基础支持', '[]', 'METHOD', NULL, '["JC-13WA6POKR6"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046949', '中间件重启操作', '[]', 'METHOD', NULL, '["JC-13WA6POKR6"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046950', '证书更换协助', '[]', 'METHOD', NULL, '["JC-13WA6POKR6"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046952', '服务重启流程', '[]', 'METHOD', NULL, '["JC-13WA6POKR6"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046790 备份恢复演练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046791 安全基线核查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046802 系统巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046803 服务监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046804 日志查看分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046805 进程排查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046806 磁盘空间管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046807 系统加固 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046808 中间件支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046948 数据库基础支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046949 中间件重启操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046950 证书更换协助 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046952 服务重启流程 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 系统运维开发工程师（职位码: JC-118H9FFC86）| 2026-11-29 | 编码区间 SK046809~MED046955 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046809', '运维脚本开发', '[]', 'SKILL', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('TOL046810', '自动化运维工具', '[]', 'TOOL', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('SK046811', '监控平台开发', '[]', 'SKILL', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('SK046812', 'API 运维集成', '[]', 'SKILL', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046813', '发布支持', '[]', 'METHOD', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046814', '容量统计', '[]', 'METHOD', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046815', '故障自愈脚本', '[]', 'METHOD', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046816', '数据采集脚本', '[]', 'METHOD', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046817', '值班系统开发', '[]', 'METHOD', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046953', '运维数据报表', '[]', 'METHOD', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046954', '平台权限配置', '[]', 'METHOD', NULL, '["JC-118H9FFC86"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046955', '值班告警对接', '[]', 'METHOD', NULL, '["JC-118H9FFC86","JC-1LTBK3ATFG"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046809 运维脚本开发 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046810 自动化运维工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046811 监控平台开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046812 API 运维集成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046813 发布支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046814 容量统计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046815 故障自愈脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046816 数据采集脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046817 值班系统开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046953 运维数据报表 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046954 平台权限配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046955 值班告警对接 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 机房运维工程师（职位码: JC-2HGT8WRX5S）| 2026-11-29 | 编码区间 MED046818~MED046956 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046818', '服务器上下架', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046819', '上电操作', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046820', '线缆管理', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S","JC-11RSA9JNZL","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046821', '机柜管理', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046822', '硬件更换', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S","JC-8JJLNMQ2Q"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046823', '远程配合', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S","JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('SK046824', '消防安全', '[]', 'SKILL', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046825', '出入登记', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S","JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046826', '温湿度监控', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046956', '机房卫生管理', '[]', 'METHOD', NULL, '["JC-2HGT8WRX5S"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046818 服务器上下架 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046819 上电操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046820 线缆管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046821 机柜管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046822 硬件更换 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046823 远程配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046824 消防安全 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046825 出入登记 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046826 温湿度监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046956 机房卫生管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 弱电助理工程师（职位码: JC-11RSA9JNZL）| 2026-11-29 | 编码区间 SK046786~MED046960 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046786', '弱电系统', '[]', 'SKILL', NULL, '["JC-11RSA9JNZL","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046827', '桥架安装', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046828', '监控摄像头安装', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046829', '门禁系统', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046830', '广播系统', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046831', '电话布线', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046832', '光纤熔接', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046833', '图纸识读', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046834', '电动工具规范', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046835', '现场清理', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046711', 3, 2, NULL),
  ('MED046957', '弱电验收协助', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046958', '综合管线保护', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046959', '现场标识粘贴', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL"]', 'LLM_GEN', 'SK046710', 3, 2, NULL),
  ('MED046960', '工具领用登记', '[]', 'METHOD', NULL, '["JC-11RSA9JNZL"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046786 弱电系统 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046827 桥架安装 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046828 监控摄像头安装 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046829 门禁系统 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046830 广播系统 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046831 电话布线 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046832 光纤熔接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046833 图纸识读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046834 电动工具规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046835 现场清理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046957 弱电验收协助 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046958 综合管线保护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046959 现场标识粘贴 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046960 工具领用登记 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 软件实施工程师（职位码: JC-1HG860EXDE）| 2026-11-29 | 编码区间 MED046836~MED046866 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 23条(新17+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046836', '实施方案理解', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046837', '现场部署', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046838', '用户培训交付', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046839', '验收测试', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046840', '问题跟踪', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046841', '文档交付', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('SK046842', '客户沟通', '[]', 'SKILL', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046843', '项目进度反馈', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046844', '现场安全规范', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046845', '系统安装', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046846', '数据初始化', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046847', '用户操作培训', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046848', '运行保障期', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046849', '定制需求反馈', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046850', '环境检查', '[]', 'METHOD', NULL, '["JC-1HG860EXDE","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046865', '第三方对接', '[]', 'METHOD', NULL, '["JC-1INWZ3S2IM","JC-1HG860EXDE"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046866', '部署文档', '[]', 'METHOD', NULL, '["JC-1INWZ3S2IM","JC-1HG860EXDE"]', 'LLM_GEN', 'SK046712', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046836 实施方案理解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046837 现场部署 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046838 用户培训交付 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046839 验收测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046840 问题跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046841 文档交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046842 客户沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046843 项目进度反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046844 现场安全规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046845 系统安装 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046846 数据初始化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046847 用户操作培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046848 运行保障期 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046849 定制需求反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046850 环境检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046865 第三方对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046866 部署文档 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 SAP实施工程师（职位码: JC-14YXC1DEKD）| 2026-11-29 | 编码区间 TOL046851~MED046882 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 27条(新10+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL046851', 'SAP 模块配置', '[]', 'TOOL', NULL, '["JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046852', 'SAP 权限设计', '[]', 'METHOD', NULL, '["JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046853', '物料主数据', '[]', 'METHOD', NULL, '["JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046854', '财务集成配置', '[]', 'METHOD', NULL, '["JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046855', '关键用户培训', '[]', 'METHOD', NULL, '["JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046856', 'SAP 上线支持', '[]', 'METHOD', NULL, '["JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046857', '期初数据导入', '[]', 'METHOD', NULL, '["JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046858', '业务流程梳理', '[]', 'METHOD', NULL, '["JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('TOL046859', 'ABAP 基础认知', '[]', 'TOOL', NULL, '["JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046882', '安全巡查', '[]', 'METHOD', NULL, '["JC-QZE9P3RVN","JC-14YXC1DEKD"]', 'LLM_GEN', 'SK046712', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL046851 SAP 模块配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046852 SAP 权限设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046853 物料主数据 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046854 财务集成配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046855 关键用户培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046856 SAP 上线支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046857 期初数据导入 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046858 业务流程梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046859 ABAP 基础认知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046882 安全巡查 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 系统实施工程师（职位码: JC-1INWZ3S2IM）| 2026-11-29 | 编码区间 MED046860~MED046878 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 38条(新6+复用32) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046860', '硬件安装', '[]', 'METHOD', NULL, '["JC-1INWZ3S2IM","JC-8JJLNMQ2Q"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046861', '操作系统安装', '[]', 'METHOD', NULL, '["JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046862', '集群部署', '[]', 'METHOD', NULL, '["JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046863', '网络调试', '[]', 'METHOD', NULL, '["JC-1INWZ3S2IM","JC-139X5JGTFI"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046864', '系统割接', '[]', 'METHOD', NULL, '["JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046878', '变更配合', '[]', 'METHOD', NULL, '["JC-QZE9P3RVN","JC-1INWZ3S2IM"]', 'LLM_GEN', 'SK046712', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046860 硬件安装 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046861 操作系统安装 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046862 集群部署 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046863 网络调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046864 系统割接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046878 变更配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 驻场工程师（职位码: JC-11FEBNPTTE）| 2026-11-29 | 编码区间 MED046867~MED046873 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 21条(新7+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046867', '驻场服务规范', '[]', 'METHOD', NULL, '["JC-11FEBNPTTE","JC-QZE9P3RVN","JC-1LTBK3ATFG"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046868', '现场巡检', '[]', 'METHOD', NULL, '["JC-11FEBNPTTE","JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046869', '例会汇报', '[]', 'METHOD', NULL, '["JC-11FEBNPTTE","JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046870', '考勤报到', '[]', 'METHOD', NULL, '["JC-11FEBNPTTE","JC-QZE9P3RVN","JC-1LTBK3ATFG"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046871', '服务台账', '[]', 'METHOD', NULL, '["JC-11FEBNPTTE","JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046872', '应急支援', '[]', 'METHOD', NULL, '["JC-11FEBNPTTE","JC-QZE9P3RVN","JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046873', '二线协同', '[]', 'METHOD', NULL, '["JC-11FEBNPTTE","JC-QZE9P3RVN","JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046867 驻场服务规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046868 现场巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046869 例会汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046870 考勤报到 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046871 服务台账 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046872 应急支援 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046873 二线协同 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 驻场运维工程师（职位码: JC-QZE9P3RVN）| 2026-11-29 | 编码区间 MED046874~MED046881 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 37条(新7+复用30) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046874', '日常运维执行', '[]', 'METHOD', NULL, '["JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046875', '故障现场处置', '[]', 'METHOD', NULL, '["JC-QZE9P3RVN","JC-8JJLNMQ2Q"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046876', '备份执行', '[]', 'METHOD', NULL, '["JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046877', '监控值守', '[]', 'METHOD', NULL, '["JC-QZE9P3RVN","JC-1LTBK3ATFG","JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046879', '资产核对', '[]', 'METHOD', NULL, '["JC-QZE9P3RVN"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046880', '报表提交', '[]', 'METHOD', NULL, '["JC-QZE9P3RVN","JC-1LTBK3ATFG"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046881', '用户支持', '[]', 'METHOD', NULL, '["JC-QZE9P3RVN","JC-1LTBK3ATFG","JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046874 日常运维执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046875 故障现场处置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046876 备份执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046877 监控值守 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046879 资产核对 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046880 报表提交 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046881 用户支持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 驻场IT运维值班（职位码: JC-1LTBK3ATFG）| 2026-11-29 | 编码区间 MED046883~MED046891 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 26条(新9+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046883', '值班表执行', '[]', 'METHOD', NULL, '["JC-1LTBK3ATFG","JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046884', '事件接报', '[]', 'METHOD', NULL, '["JC-1LTBK3ATFG","JC-136GEER1X","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046885', '一线处置', '[]', 'METHOD', NULL, '["JC-1LTBK3ATFG","JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046886', '升级派单', '[]', 'METHOD', NULL, '["JC-1LTBK3ATFG","JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046887', '值班日志', '[]', 'METHOD', NULL, '["JC-1LTBK3ATFG","JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046888', '夜间巡检', '[]', 'METHOD', NULL, '["JC-1LTBK3ATFG"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046889', '远程协助', '[]', 'METHOD', NULL, '["JC-1LTBK3ATFG","JC-136GEER1X","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046890', '突发事件上报', '[]', 'METHOD', NULL, '["JC-1LTBK3ATFG","JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046891', 'SLA 达成统计', '[]', 'METHOD', NULL, '["JC-1LTBK3ATFG","JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046883 值班表执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046884 事件接报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046885 一线处置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046886 升级派单 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046887 值班日志 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046888 夜间巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046889 远程协助 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046890 突发事件上报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046891 SLA 达成统计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 7x24IT运维工程师（职位码: JC-136GEER1X）| 2026-11-29 | 编码区间 MED046892~MED046899 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 37条(新8+复用29) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046892', '轮班管理', '[]', 'METHOD', NULL, '["JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046893', '事件分级', '[]', 'METHOD', NULL, '["JC-136GEER1X","JC-1HATVJUVC"]', 'MINED', 'SK046712', 3, 2, '[980000025]'),
  ('MED046894', '重大事件响应', '[]', 'METHOD', NULL, '["JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046895', '服务台接听', '[]', 'METHOD', NULL, '["JC-136GEER1X","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046896', '工单闭环', '[]', 'METHOD', NULL, '["JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046897', '知识库检索', '[]', 'METHOD', NULL, '["JC-136GEER1X","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046898', '现场支援调度', '[]', 'METHOD', NULL, '["JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL),
  ('MED046899', '服务报告输出', '[]', 'METHOD', NULL, '["JC-136GEER1X"]', 'LLM_GEN', 'SK046712', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046892 轮班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046894 重大事件响应 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046895 服务台接听 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046896 工单闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046897 知识库检索 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046898 现场支援调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046899 服务报告输出 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 售后服务工程师（职位码: JC-8JJLNMQ2Q）| 2026-11-29 | 编码区间 SK046900~MED046914 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 30条(新15+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046900', '产品技术原理', '[]', 'SKILL', NULL, '["JC-8JJLNMQ2Q","JC-10QS1NWOLN","JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046901', '客户现场服务', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-10QS1NWOLN","JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046902', '维修流程', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046903', '备件申请', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046904', '技术文档阅读', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-10QS1NWOLN","JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046905', '质量反馈', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-139X5JGTFI","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046906', '故障维修', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046907', '维修报告', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046908', '保修政策执行', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046909', '定期巡检维护', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046910', '远程诊断', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046911', '客户使用指导', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046912', '产品升级服务', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046913', '投诉安抚', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046914', '二次销售线索', '[]', 'METHOD', NULL, '["JC-8JJLNMQ2Q","JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046900 产品技术原理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046901 客户现场服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046902 维修流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046903 备件申请 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046904 技术文档阅读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046905 质量反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046906 故障维修 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046907 维修报告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046908 保修政策执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046909 定期巡检维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046910 远程诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046911 客户使用指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046912 产品升级服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046913 投诉安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046914 二次销售线索 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 海外售后服务工程师（职位码: JC-10QS1NWOLN）| 2026-11-29 | 编码区间 TOL046915~MED046961 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL046915', '英语技术沟通', '[]', 'TOOL', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046916', '跨时区服务', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046917', '国际物流跟进', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046918', '当地合规认知', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046919', '技术资料翻译', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046920', '海外差旅服务', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046921', '跨国远程支持', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('SK046922', '文化适应', '[]', 'SKILL', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046923', '海外备件协调', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046924', '英文文档汇报', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046961', '海外备件盘点', '[]', 'METHOD', NULL, '["JC-10QS1NWOLN"]', 'LLM_GEN', 'SK046710', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL046915 英语技术沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046916 跨时区服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046917 国际物流跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046918 当地合规认知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046919 技术资料翻译 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046920 海外差旅服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046921 跨国远程支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046922 文化适应 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046923 海外备件协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046924 英文文档汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046961 海外备件盘点 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 FAE技术支持工程师（职位码: JC-139X5JGTFI）| 2026-11-29 | 编码区间 SK046925~MED046933 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 25条(新9+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046925', '芯片原理认知', '[]', 'SKILL', NULL, '["JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046926', '参考设计支持', '[]', 'METHOD', NULL, '["JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('TOL046927', '硬件调试仪器', '["示波器","万用表"]', 'TOOL', NULL, '["JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046928', '客户方案支持', '[]', 'METHOD', NULL, '["JC-139X5JGTFI","JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046929', '样品申请管理', '[]', 'METHOD', NULL, '["JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046930', '技术培训会', '[]', 'METHOD', NULL, '["JC-139X5JGTFI","JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046931', '客户测试跟进', '[]', 'METHOD', NULL, '["JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046932', '规格书解读', '[]', 'METHOD', NULL, '["JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046933', '失效分析', '[]', 'METHOD', NULL, '["JC-139X5JGTFI"]', 'LLM_GEN', 'SK046713', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046925 芯片原理认知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046926 参考设计支持 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046927 硬件调试仪器 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046928 客户方案支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046929 样品申请管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046930 技术培训会 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046931 客户测试跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046932 规格书解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046933 失效分析 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 技术支持专员（职位码: JC-1HATVJUVC）| 2026-11-29 | 编码区间 MED046934~MED046939 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 47条(新6+复用41) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046934', '知识库撰写', '[]', 'METHOD', NULL, '["JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046935', '电话技术支持', '[]', 'METHOD', NULL, '["JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046936', '升级处理', '[]', 'METHOD', NULL, '["JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046937', '服务数据统计', '[]', 'METHOD', NULL, '["JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046938', '内部协同流转', '[]', 'METHOD', NULL, '["JC-1HATVJUVC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046939', '培训素材制作', '[]', 'METHOD', NULL, '["JC-1HATVJUVC","JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046934 知识库撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046935 电话技术支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046936 升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046937 服务数据统计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046938 内部协同流转 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046939 培训素材制作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-013 计算机服务 × 职位 售前技术支持工程师（职位码: JC-15UYSYZOXC）| 2026-11-29 | 编码区间 MED046940~MED046947 | 来源清单 [980000024] Microsoft Learn 中文文档 | Microsoft | https://learn.microsoft.com/zh-cn/windows/ [980000025] ITIL 服务管理 | Axelos | https://www.axelos.com/certifications/itil-service-management | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046940', '技术方案编写', '[]', 'METHOD', NULL, '["JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046941', '招投标支持', '[]', 'METHOD', NULL, '["JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046942', '产品演示', '[]', 'METHOD', NULL, '["JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046943', '技术答疑', '[]', 'METHOD', NULL, '["JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046944', '竞品技术对比', '[]', 'METHOD', NULL, '["JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046945', '方案报价支持', '[]', 'METHOD', NULL, '["JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046946', '试点部署', '[]', 'METHOD', NULL, '["JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL),
  ('MED046947', '行业案例讲解', '[]', 'METHOD', NULL, '["JC-15UYSYZOXC"]', 'LLM_GEN', 'SK046713', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046940 技术方案编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046941 招投标支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046942 产品演示 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046943 技术答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046944 竞品技术对比 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046945 方案报价支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046946 试点部署 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046947 行业案例讲解 | LLM_GEN 待人工补充来源

-- 来源登记: [998000013] BOSS直聘计算机服务行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-013 计算机服务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210161~EXP210183 | 新增 23 条 | 来源清单 [998000013] | 覆盖: 23 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210161', '海外驻场售后服务经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖海外驻场售后服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-10QS1NWOLN"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210162', '系统运维自动化开发经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖系统运维自动化开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-118H9FFC86"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210163', '客户驻场运维支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖客户驻场运维支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-11FEBNPTTE"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210164', '弱电系统集成施工经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖弱电系统集成施工核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-11RSA9JNZL"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210165', '7x24小时IT运维值守经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖7x24小时IT运维值守核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-136GEER1X"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210166', 'FAE现场技术支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖FAE现场技术支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-139X5JGTFI"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210167', '系统运维与故障处置经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖系统运维与故障处置核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-13WA6POKR6"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210168', 'SAP系统实施经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖SAP系统实施核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-14YXC1DEKD"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210169', 'IT终端支持与工单处理经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖IT终端支持与工单处理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-15C79D83EX"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210170', '售前技术支持与方案讲解经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖售前技术支持与方案讲解核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-15UYSYZOXC"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210171', '网络管理与服务保障经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖网络管理与服务保障核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-174A26A9VP"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210172', '产线IT系统运维支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖产线IT系统运维支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-18Q1ID7QHL"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210173', '技术支持工单与SLA管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖技术支持工单与SLA管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1HATVJUVC"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210174', '软件实施与客户培训经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖软件实施与客户培训核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1HG860EXDE"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210175', '系统实施与数据迁移经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖系统实施与数据迁移核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1INWZ3S2IM"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210176', 'IT运维值班与应急响应经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖IT运维值班与应急响应核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1LTBK3ATFG"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210177', 'IT技术支持与桌面服务经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖IT技术支持与桌面服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1MIT7K5G71"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210178', '桌面运维与终端安全管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖桌面运维与终端安全管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1Y0H467GMB"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210179', '机房设备巡检与维护经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖机房设备巡检与维护核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2HGT8WRX5S"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210180', '企业IT综合支持经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖企业IT综合支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2KDONK0Y85"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210181', '售后服务与备件管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖售后服务与备件管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-8JJLNMQ2Q"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210182', '驻场运维与巡检报告经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖驻场运维与巡检报告核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-QZE9P3RVN"]', 'MINED', NULL, 1, 2, '[998000013]'),
  ('EXP210183', '企业信息化建设推进经验', '[]', 'EXPERIENCE', '{"scope":"任职于计算机服务行业相关职位","evidence_criteria":["简历任职记录覆盖企业信息化建设推进核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-UR10CBCEP"]', 'MINED', NULL, 1, 2, '[998000013]');
COMMIT;
-- [REVIEW] EXP210161 海外驻场售后服务经验 待人工复核
-- [REVIEW] EXP210162 系统运维自动化开发经验 待人工复核
-- [REVIEW] EXP210163 客户驻场运维支持经验 待人工复核
-- [REVIEW] EXP210164 弱电系统集成施工经验 待人工复核
-- [REVIEW] EXP210165 7x24小时IT运维值守经验 待人工复核
-- [REVIEW] EXP210166 FAE现场技术支持经验 待人工复核
-- [REVIEW] EXP210167 系统运维与故障处置经验 待人工复核
-- [REVIEW] EXP210168 SAP系统实施经验 待人工复核
-- [REVIEW] EXP210169 IT终端支持与工单处理经验 待人工复核
-- [REVIEW] EXP210170 售前技术支持与方案讲解经验 待人工复核
-- [REVIEW] EXP210171 网络管理与服务保障经验 待人工复核
-- [REVIEW] EXP210172 产线IT系统运维支持经验 待人工复核
-- [REVIEW] EXP210173 技术支持工单与SLA管理经验 待人工复核
-- [REVIEW] EXP210174 软件实施与客户培训经验 待人工复核
-- [REVIEW] EXP210175 系统实施与数据迁移经验 待人工复核
-- [REVIEW] EXP210176 IT运维值班与应急响应经验 待人工复核
-- [REVIEW] EXP210177 IT技术支持与桌面服务经验 待人工复核
-- [REVIEW] EXP210178 桌面运维与终端安全管理经验 待人工复核
-- [REVIEW] EXP210179 机房设备巡检与维护经验 待人工复核
-- [REVIEW] EXP210180 企业IT综合支持经验 待人工复核
-- [REVIEW] EXP210181 售后服务与备件管理经验 待人工复核
-- [REVIEW] EXP210182 驻场运维与巡检报告经验 待人工复核
-- [REVIEW] EXP210183 企业信息化建设推进经验 待人工复核
