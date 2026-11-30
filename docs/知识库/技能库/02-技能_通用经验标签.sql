-- 跨行业 L1 经验标签层 | EXP 保留段（EXP900001~EXP999999）
-- L1 最终码表见本文件批次头「L1 码表」注释块；各行业树 L2 经验标签统一挂接本层对应码
SET NAMES utf8mb4;
-- 来源登记: [999000001] BOSS直聘69行业树EXPERIENCE词条语料(JD抽样X经验句式聚类) | 本仓库 | file:docs/知识库/技能库/BOSS/
-- 来源登记: [999000002] 职能定义库73个fn职能节点 | 本仓库 | file:docs/知识库/06-职能_kb_function.sql
-- 来源登记: [999000003] 平台职位名高频索引43166职位 | 修复波工作区 | file:/tmp/kb_coverage_r2/position_index.tsv
-- 来源登记: [999000004] 中华人民共和国职业分类大典(2022年版)职业与工种目录 | 技能人才评价工作网 | http://www.osta.org.cn
-- 来源登记: [999000005] 存量行业树946条L2经验标签逆向归并 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: L1 通用经验标签 × 域 B1 技术研发 | 2026-11-30 | 编码区间 EXP900001~EXP900023 | 新增 23 条 | 来源清单 [999000001][999000002][999000003][999000005] | 覆盖: 软件全栈/算法AI/测试运维/数据/安全/芯片半导体/通信硬件/技术管理支持 23 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900001 软件开发经验 | EXP900002 前端开发经验 | EXP900003 后端开发经验 | EXP900004 移动应用开发经验 | EXP900005 算法工程经验 | EXP900006 人工智能应用经验 | EXP900007 软件测试经验 | EXP900008 系统运维经验 | EXP900009 网络运维经验 | EXP900010 数据开发与治理经验 | EXP900011 数据分析经验 | EXP900012 系统架构设计经验 | EXP900013 信息安全经验 | EXP900014 嵌入式开发经验 | EXP900015 物联网开发经验 | EXP900016 芯片设计经验 | EXP900017 芯片验证测试经验 | EXP900018 半导体工艺经验 | EXP900019 通信工程经验 | EXP900020 硬件开发经验 | EXP900021 硬件测试经验 | EXP900022 技术管理经验 | EXP900023 技术支持经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900001', '软件开发经验', '["Software Development Experience","编程开发经验","软件研发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的软件开发类职位","evidence_criteria":["简历任职记录覆盖软件开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900002', '前端开发经验', '["Frontend Development Experience","Web前端开发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的前端开发类职位","evidence_criteria":["简历任职记录覆盖前端开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900003', '后端开发经验', '["Backend Development Experience","服务端开发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的后端开发类职位","evidence_criteria":["简历任职记录覆盖后端开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900004', '移动应用开发经验', '["Mobile App Development Experience","App开发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的移动应用开发类职位","evidence_criteria":["简历任职记录覆盖移动应用开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900005', '算法工程经验', '["Algorithm Engineering Experience","算法研发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的算法工程类职位","evidence_criteria":["简历任职记录覆盖算法工程核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900006', '人工智能应用经验', '["AI Application Experience","大模型应用经验","人工智能工程经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的人工智能应用类职位","evidence_criteria":["简历任职记录覆盖人工智能应用核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900007', '软件测试经验', '["Software Testing Experience","测试工程经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的软件测试类职位","evidence_criteria":["简历任职记录覆盖软件测试核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900008', '系统运维经验', '["IT Operations Experience","服务器运维经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的系统运维类职位","evidence_criteria":["简历任职记录覆盖系统运维核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900009', '网络运维经验', '["Network Operations Experience","网络工程经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的网络运维类职位","evidence_criteria":["简历任职记录覆盖网络运维核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900010', '数据开发与治理经验', '["Data Engineering Experience","数仓建设经验","数据治理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的数据开发与治理类职位","evidence_criteria":["简历任职记录覆盖数据开发与治理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900011', '数据分析经验', '["Data Analysis Experience","数据挖掘经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的数据分析类职位","evidence_criteria":["简历任职记录覆盖数据分析核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900012', '系统架构设计经验', '["System Architecture Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的系统架构设计类职位","evidence_criteria":["简历任职记录覆盖系统架构设计核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900013', '信息安全经验', '["Information Security Experience","网络安全经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的信息安全类职位","evidence_criteria":["简历任职记录覆盖信息安全核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900014', '嵌入式开发经验', '["Embedded Development Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的嵌入式开发类职位","evidence_criteria":["简历任职记录覆盖嵌入式开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900015', '物联网开发经验', '["IoT Development Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的物联网开发类职位","evidence_criteria":["简历任职记录覆盖物联网开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900016', '芯片设计经验', '["Chip Design Experience","集成电路设计经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的芯片设计类职位","evidence_criteria":["简历任职记录覆盖芯片设计核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900017', '芯片验证测试经验', '["Chip Verification Experience","芯片测试经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的芯片验证测试类职位","evidence_criteria":["简历任职记录覆盖芯片验证测试核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900018', '半导体工艺经验', '["Semiconductor Process Experience","晶圆制造经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的半导体工艺类职位","evidence_criteria":["简历任职记录覆盖半导体工艺核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900019', '通信工程经验', '["Communication Engineering Experience","无线网络优化经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的通信工程类职位","evidence_criteria":["简历任职记录覆盖通信工程核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900020', '硬件开发经验', '["Hardware Development Experience","电子硬件开发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的硬件开发类职位","evidence_criteria":["简历任职记录覆盖硬件开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900021', '硬件测试经验', '["Hardware Testing Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的硬件测试类职位","evidence_criteria":["简历任职记录覆盖硬件测试核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900022', '技术管理经验', '["Technical Management Experience","研发管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的技术管理类职位","evidence_criteria":["简历任职记录覆盖技术管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900023', '技术支持经验', '["Technical Support Experience","售前售后技术支持经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的技术支持类职位","evidence_criteria":["简历任职记录覆盖技术支持核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900001 软件开发经验 待人工复核
-- [REVIEW] EXP900002 前端开发经验 待人工复核
-- [REVIEW] EXP900003 后端开发经验 待人工复核
-- [REVIEW] EXP900004 移动应用开发经验 待人工复核
-- [REVIEW] EXP900005 算法工程经验 待人工复核
-- [REVIEW] EXP900006 人工智能应用经验 待人工复核
-- [REVIEW] EXP900007 软件测试经验 待人工复核
-- [REVIEW] EXP900008 系统运维经验 待人工复核
-- [REVIEW] EXP900009 网络运维经验 待人工复核
-- [REVIEW] EXP900010 数据开发与治理经验 待人工复核
-- [REVIEW] EXP900011 数据分析经验 待人工复核
-- [REVIEW] EXP900012 系统架构设计经验 待人工复核
-- [REVIEW] EXP900013 信息安全经验 待人工复核
-- [REVIEW] EXP900014 嵌入式开发经验 待人工复核
-- [REVIEW] EXP900015 物联网开发经验 待人工复核
-- [REVIEW] EXP900016 芯片设计经验 待人工复核
-- [REVIEW] EXP900017 芯片验证测试经验 待人工复核
-- [REVIEW] EXP900018 半导体工艺经验 待人工复核
-- [REVIEW] EXP900019 通信工程经验 待人工复核
-- [REVIEW] EXP900020 硬件开发经验 待人工复核
-- [REVIEW] EXP900021 硬件测试经验 待人工复核
-- [REVIEW] EXP900022 技术管理经验 待人工复核
-- [REVIEW] EXP900023 技术支持经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B2 产品项目 | 2026-11-30 | 编码区间 EXP900024~EXP900027 | 新增 4 条 | 来源清单 [999000001][999000002][999000003][999000005] | 覆盖: 产品/项目/数字化实施/工程项目 4 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900024 产品管理经验 | EXP900025 项目管理经验 | EXP900026 数字化项目实施经验 | EXP900027 工程项目管理经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900024', '产品管理经验', '["Product Management Experience","产品规划经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的产品管理类职位","evidence_criteria":["简历任职记录覆盖产品管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900025', '项目管理经验', '["Project Management Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的项目管理类职位","evidence_criteria":["简历任职记录覆盖项目管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900026', '数字化项目实施经验', '["Digital Project Delivery Experience","系统实施交付经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的数字化项目实施类职位","evidence_criteria":["简历任职记录覆盖数字化项目实施核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900027', '工程项目管理经验', '["Construction Project Management Experience","施工项目管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的工程项目管理类职位","evidence_criteria":["简历任职记录覆盖工程项目管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900024 产品管理经验 待人工复核
-- [REVIEW] EXP900025 项目管理经验 待人工复核
-- [REVIEW] EXP900026 数字化项目实施经验 待人工复核
-- [REVIEW] EXP900027 工程项目管理经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B3 销售 | 2026-11-30 | 编码区间 EXP900028~EXP900038 | 新增 11 条 | 来源清单 [999000001][999000002][999000003][999000005] | 覆盖: 销售/大客户/渠道/电销/售前/市场品牌投放/招商活动/销售管理 11 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900028 销售经验 | EXP900029 大客户销售经验 | EXP900030 渠道销售经验 | EXP900031 电话销售经验 | EXP900032 售前方案经验 | EXP900033 市场营销经验 | EXP900034 品牌公关经验 | EXP900035 广告投放经验 | EXP900036 招商拓展经验 | EXP900037 活动策划执行经验 | EXP900038 销售管理经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900028', '销售经验', '["Sales Experience","销售工作经历","商务拓展经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的销售类职位","evidence_criteria":["简历任职记录覆盖销售核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900029', '大客户销售经验', '["Key Account Sales Experience","大客户开发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的大客户销售类职位","evidence_criteria":["简历任职记录覆盖大客户销售核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900030', '渠道销售经验', '["Channel Sales Experience","渠道开发经验","生态合作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的渠道销售类职位","evidence_criteria":["简历任职记录覆盖渠道销售核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900031', '电话销售经验', '["Telesales Experience","电销经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的电话销售类职位","evidence_criteria":["简历任职记录覆盖电话销售核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900032', '售前方案经验', '["Pre-sales Experience","售前技术方案经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的售前方案类职位","evidence_criteria":["简历任职记录覆盖售前方案核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900033', '市场营销经验', '["Marketing Experience","市场推广经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的市场营销类职位","evidence_criteria":["简历任职记录覆盖市场营销核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900034', '品牌公关经验', '["Brand & PR Experience","公关传播经验","品牌策划经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的品牌公关类职位","evidence_criteria":["简历任职记录覆盖品牌公关核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900035', '广告投放经验', '["Advertising Operations Experience","信息流投放经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的广告投放类职位","evidence_criteria":["简历任职记录覆盖广告投放核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900036', '招商拓展经验', '["Business Recruitment Experience","加盟招商经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的招商拓展类职位","evidence_criteria":["简历任职记录覆盖招商拓展核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900037', '活动策划执行经验', '["Event Planning Experience","活动运营经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的活动策划执行类职位","evidence_criteria":["简历任职记录覆盖活动策划执行核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900038', '销售管理经验', '["Sales Management Experience","销售团队管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的销售管理类职位","evidence_criteria":["简历任职记录覆盖销售管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900028 销售经验 待人工复核
-- [REVIEW] EXP900029 大客户销售经验 待人工复核
-- [REVIEW] EXP900030 渠道销售经验 待人工复核
-- [REVIEW] EXP900031 电话销售经验 待人工复核
-- [REVIEW] EXP900032 售前方案经验 待人工复核
-- [REVIEW] EXP900033 市场营销经验 待人工复核
-- [REVIEW] EXP900034 品牌公关经验 待人工复核
-- [REVIEW] EXP900035 广告投放经验 待人工复核
-- [REVIEW] EXP900036 招商拓展经验 待人工复核
-- [REVIEW] EXP900037 活动策划执行经验 待人工复核
-- [REVIEW] EXP900038 销售管理经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B4 运营客服 | 2026-11-30 | 编码区间 EXP900039~EXP900047 | 新增 9 条 | 来源清单 [999000001][999000002][999000003][999000005] | 覆盖: 用户内容电商直播跨境运营/客服售后交付 9 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900039 用户运营经验 | EXP900040 内容运营经验 | EXP900041 电商运营经验 | EXP900042 直播运营经验 | EXP900043 直播带货经验 | EXP900044 跨境电商运营经验 | EXP900045 客户服务经验 | EXP900046 售后服务经验 | EXP900047 项目交付验收经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900039', '用户运营经验', '["User Operations Experience","用户增长经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的用户运营类职位","evidence_criteria":["简历任职记录覆盖用户运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900040', '内容运营经验', '["Content Operations Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的内容运营类职位","evidence_criteria":["简历任职记录覆盖内容运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900041', '电商运营经验', '["E-commerce Operations Experience","外卖运营经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的电商运营类职位","evidence_criteria":["简历任职记录覆盖电商运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900042', '直播运营经验', '["Livestream Operations Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的直播运营类职位","evidence_criteria":["简历任职记录覆盖直播运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900043', '直播带货经验', '["Livestream Selling Experience","直播出镜经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的直播带货类职位","evidence_criteria":["简历任职记录覆盖直播带货核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900044', '跨境电商运营经验', '["Cross-border E-commerce Experience","跨境运营经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的跨境电商运营类职位","evidence_criteria":["简历任职记录覆盖跨境电商运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900045', '客户服务经验', '["Customer Service Experience","呼叫中心运营经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的客户服务类职位","evidence_criteria":["简历任职记录覆盖客户服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900046', '售后服务经验', '["After-sales Service Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的售后服务类职位","evidence_criteria":["简历任职记录覆盖售后服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900047', '项目交付验收经验', '["Project Delivery Experience","交付实施经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的项目交付验收类职位","evidence_criteria":["简历任职记录覆盖项目交付验收核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900039 用户运营经验 待人工复核
-- [REVIEW] EXP900040 内容运营经验 待人工复核
-- [REVIEW] EXP900041 电商运营经验 待人工复核
-- [REVIEW] EXP900042 直播运营经验 待人工复核
-- [REVIEW] EXP900043 直播带货经验 待人工复核
-- [REVIEW] EXP900044 跨境电商运营经验 待人工复核
-- [REVIEW] EXP900045 客户服务经验 待人工复核
-- [REVIEW] EXP900046 售后服务经验 待人工复核
-- [REVIEW] EXP900047 项目交付验收经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B5 生产供应链 | 2026-11-30 | 编码区间 EXP900048~EXP900059 | 新增 12 条 | 来源清单 [999000001][999000002][999000003][999000005] | 覆盖: 生产/装配机修工艺模具/质量检验体系/采购供应链仓储物流货代 12 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900048 生产制造管理经验 | EXP900049 装配操作经验 | EXP900050 机修维护经验 | EXP900051 制造工艺经验 | EXP900052 模具设计与制造经验 | EXP900053 质量检验经验 | EXP900054 质量管理体系经验 | EXP900055 采购经验 | EXP900056 供应链管理经验 | EXP900057 仓储管理经验 | EXP900058 物流配送经验 | EXP900059 货代单证经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900048', '生产制造管理经验', '["Production Management Experience","生产管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的生产制造管理类职位","evidence_criteria":["简历任职记录覆盖生产制造管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900049', '装配操作经验', '["Assembly Operations Experience","装配作业经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的装配操作类职位","evidence_criteria":["简历任职记录覆盖装配操作核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900050', '机修维护经验', '["Machinery Maintenance Experience","机修经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的机修维护类职位","evidence_criteria":["简历任职记录覆盖机修维护核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900051', '制造工艺经验', '["Manufacturing Process Experience","工艺开发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的制造工艺类职位","evidence_criteria":["简历任职记录覆盖制造工艺核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900052', '模具设计与制造经验', '["Tooling & Molding Experience","模具开发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的模具设计与制造类职位","evidence_criteria":["简历任职记录覆盖模具设计与制造核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900053', '质量检验经验', '["Quality Inspection Experience","质检经验","检验检测经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的质量检验类职位","evidence_criteria":["简历任职记录覆盖质量检验核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900054', '质量管理体系经验', '["Quality Management Experience","质量体系运行经验","计量管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的质量管理体系类职位","evidence_criteria":["简历任职记录覆盖质量管理体系核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900055', '采购经验', '["Procurement Experience","采购管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的采购类职位","evidence_criteria":["简历任职记录覆盖采购核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900056', '供应链管理经验', '["Supply Chain Management Experience","医疗耗材管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的供应链管理类职位","evidence_criteria":["简历任职记录覆盖供应链管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900057', '仓储管理经验', '["Warehousing Experience","仓储保管经验","分拣作业经验","装卸搬运经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的仓储管理类职位","evidence_criteria":["简历任职记录覆盖仓储管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900058', '物流配送经验', '["Logistics & Delivery Experience","快递配送经验","即时配送经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的物流配送类职位","evidence_criteria":["简历任职记录覆盖物流配送核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900059', '货代单证经验', '["Freight Forwarding Documentation Experience","国际货运单证经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的货代单证类职位","evidence_criteria":["简历任职记录覆盖货代单证核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900048 生产制造管理经验 待人工复核
-- [REVIEW] EXP900049 装配操作经验 待人工复核
-- [REVIEW] EXP900050 机修维护经验 待人工复核
-- [REVIEW] EXP900051 制造工艺经验 待人工复核
-- [REVIEW] EXP900052 模具设计与制造经验 待人工复核
-- [REVIEW] EXP900053 质量检验经验 待人工复核
-- [REVIEW] EXP900054 质量管理体系经验 待人工复核
-- [REVIEW] EXP900055 采购经验 待人工复核
-- [REVIEW] EXP900056 供应链管理经验 待人工复核
-- [REVIEW] EXP900057 仓储管理经验 待人工复核
-- [REVIEW] EXP900058 物流配送经验 待人工复核
-- [REVIEW] EXP900059 货代单证经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B6 财务法务 | 2026-11-30 | 编码区间 EXP900060~EXP900064 | 新增 5 条 | 来源清单 [999000001][999000002][999000003][999000005] | 覆盖: 会计审计财务/法务合规知识产权 5 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900060 会计核算经验 | EXP900061 审计经验 | EXP900062 财务管理经验 | EXP900063 法务合规经验 | EXP900064 知识产权经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900060', '会计核算经验', '["Accounting Experience","会计工作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的会计核算类职位","evidence_criteria":["简历任职记录覆盖会计核算核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900061', '审计经验', '["Audit Experience","审计项目经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的审计类职位","evidence_criteria":["简历任职记录覆盖审计核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900062', '财务管理经验', '["Financial Management Experience","财务分析经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的财务管理类职位","evidence_criteria":["简历任职记录覆盖财务管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900063', '法务合规经验', '["Legal & Compliance Experience","法律事务经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的法务合规类职位","evidence_criteria":["简历任职记录覆盖法务合规核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900064', '知识产权经验', '["Intellectual Property Experience","知产管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的知识产权类职位","evidence_criteria":["简历任职记录覆盖知识产权核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900060 会计核算经验 待人工复核
-- [REVIEW] EXP900061 审计经验 待人工复核
-- [REVIEW] EXP900062 财务管理经验 待人工复核
-- [REVIEW] EXP900063 法务合规经验 待人工复核
-- [REVIEW] EXP900064 知识产权经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B7 人力行政 | 2026-11-30 | 编码区间 EXP900065~EXP900071 | 新增 7 条 | 来源清单 [999000001][999000002][999000003][999000005] | 覆盖: 人力综合/招聘寻访/培训/薪酬绩效/劳动关系/行政前台 7 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900065 人力资源综合经验 | EXP900066 招聘寻访经验 | EXP900067 培训开发经验 | EXP900068 薪酬绩效管理经验 | EXP900069 劳动关系管理经验 | EXP900070 行政管理经验 | EXP900071 前台接待经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900065', '人力资源综合经验', '["HR Experience","人事管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的人力资源综合类职位","evidence_criteria":["简历任职记录覆盖人力资源综合核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900066', '招聘寻访经验', '["Recruiting Experience","人才寻访经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的招聘寻访类职位","evidence_criteria":["简历任职记录覆盖招聘寻访核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900067', '培训开发经验', '["Training & Development Experience","培训管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的培训开发类职位","evidence_criteria":["简历任职记录覆盖培训开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900068', '薪酬绩效管理经验', '["Compensation & Performance Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的薪酬绩效管理类职位","evidence_criteria":["简历任职记录覆盖薪酬绩效管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900069', '劳动关系管理经验', '["Labor Relations Experience","员工关系管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的劳动关系管理类职位","evidence_criteria":["简历任职记录覆盖劳动关系管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900070', '行政管理经验', '["Administrative Experience","行政后勤管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的行政管理类职位","evidence_criteria":["简历任职记录覆盖行政管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]'),
  ('EXP900071', '前台接待经验', '["Reception Experience","前台工作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的前台接待类职位","evidence_criteria":["简历任职记录覆盖前台接待核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900065 人力资源综合经验 待人工复核
-- [REVIEW] EXP900066 招聘寻访经验 待人工复核
-- [REVIEW] EXP900067 培训开发经验 待人工复核
-- [REVIEW] EXP900068 薪酬绩效管理经验 待人工复核
-- [REVIEW] EXP900069 劳动关系管理经验 待人工复核
-- [REVIEW] EXP900070 行政管理经验 待人工复核
-- [REVIEW] EXP900071 前台接待经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B8 医疗健康 | 2026-11-30 | 编码区间 EXP900072~EXP900090 | 新增 19 条 | 来源清单 [999000001][999000003][999000004][999000005] | 覆盖: 临床护理药学检验影像/陪护康复中医口腔医美/器械注册临床试验药研生物/设备健康心理兽医 19 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900072 临床诊疗经验 | EXP900073 护理工作经验 | EXP900074 药学服务经验 | EXP900075 医学检验经验 | EXP900076 医学影像经验 | EXP900077 病患陪护经验 | EXP900078 康复治疗经验 | EXP900079 中医诊疗经验 | EXP900080 口腔诊疗经验 | EXP900081 医疗美容经验 | EXP900082 医疗咨询顾问经验 | EXP900083 医疗器械注册经验 | EXP900084 临床试验经验 | EXP900085 药物研发经验 | EXP900086 生物实验经验 | EXP900087 医疗设备维修经验 | EXP900088 健康管理经验 | EXP900089 心理咨询经验 | EXP900090 兽医诊疗经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900072', '临床诊疗经验', '["Clinical Practice Experience","临床医疗经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的临床诊疗类职位","evidence_criteria":["简历任职记录覆盖临床诊疗核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900073', '护理工作经验', '["Nursing Experience","临床护理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的护理工作类职位","evidence_criteria":["简历任职记录覆盖护理工作核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900074', '药学服务经验', '["Pharmacy Practice Experience","药房调剂经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的药学服务类职位","evidence_criteria":["简历任职记录覆盖药学服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900075', '医学检验经验', '["Medical Laboratory Experience","病理技术经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的医学检验类职位","evidence_criteria":["简历任职记录覆盖医学检验核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900076', '医学影像经验', '["Medical Imaging Experience","超声诊断经验","影像诊断经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的医学影像类职位","evidence_criteria":["简历任职记录覆盖医学影像核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900077', '病患陪护经验', '["Patient Care Experience","护工陪护经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的病患陪护类职位","evidence_criteria":["简历任职记录覆盖病患陪护核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900078', '康复治疗经验', '["Rehabilitation Therapy Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的康复治疗类职位","evidence_criteria":["简历任职记录覆盖康复治疗核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900079', '中医诊疗经验', '["TCM Clinical Experience","中医执业经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的中医诊疗类职位","evidence_criteria":["简历任职记录覆盖中医诊疗核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900080', '口腔诊疗经验', '["Dental Practice Experience","口腔临床经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的口腔诊疗类职位","evidence_criteria":["简历任职记录覆盖口腔诊疗核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900081', '医疗美容经验', '["Medical Aesthetics Experience","医美临床经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的医疗美容类职位","evidence_criteria":["简历任职记录覆盖医疗美容核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900082', '医疗咨询顾问经验', '["Medical Consulting Experience","医美咨询经验","口腔咨询经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的医疗咨询顾问类职位","evidence_criteria":["简历任职记录覆盖医疗咨询顾问核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900083', '医疗器械注册经验', '["Medical Device Registration Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的医疗器械注册类职位","evidence_criteria":["简历任职记录覆盖医疗器械注册核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900084', '临床试验经验', '["Clinical Trial Experience","药物警戒经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的临床试验类职位","evidence_criteria":["简历任职记录覆盖临床试验核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900085', '药物研发经验', '["Drug R&D Experience","创新药研发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的药物研发类职位","evidence_criteria":["简历任职记录覆盖药物研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900086', '生物实验经验', '["Biotech Laboratory Experience","细胞培养经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的生物实验类职位","evidence_criteria":["简历任职记录覆盖生物实验核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900087', '医疗设备维修经验', '["Medical Equipment Maintenance Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的医疗设备维修类职位","evidence_criteria":["简历任职记录覆盖医疗设备维修核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900088', '健康管理经验', '["Health Management Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的健康管理类职位","evidence_criteria":["简历任职记录覆盖健康管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900089', '心理咨询经验', '["Psychological Counseling Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的心理咨询类职位","evidence_criteria":["简历任职记录覆盖心理咨询核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900090', '兽医诊疗经验', '["Veterinary Practice Experience","宠物医疗经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的兽医诊疗类职位","evidence_criteria":["简历任职记录覆盖兽医诊疗核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900072 临床诊疗经验 待人工复核
-- [REVIEW] EXP900073 护理工作经验 待人工复核
-- [REVIEW] EXP900074 药学服务经验 待人工复核
-- [REVIEW] EXP900075 医学检验经验 待人工复核
-- [REVIEW] EXP900076 医学影像经验 待人工复核
-- [REVIEW] EXP900077 病患陪护经验 待人工复核
-- [REVIEW] EXP900078 康复治疗经验 待人工复核
-- [REVIEW] EXP900079 中医诊疗经验 待人工复核
-- [REVIEW] EXP900080 口腔诊疗经验 待人工复核
-- [REVIEW] EXP900081 医疗美容经验 待人工复核
-- [REVIEW] EXP900082 医疗咨询顾问经验 待人工复核
-- [REVIEW] EXP900083 医疗器械注册经验 待人工复核
-- [REVIEW] EXP900084 临床试验经验 待人工复核
-- [REVIEW] EXP900085 药物研发经验 待人工复核
-- [REVIEW] EXP900086 生物实验经验 待人工复核
-- [REVIEW] EXP900087 医疗设备维修经验 待人工复核
-- [REVIEW] EXP900088 健康管理经验 待人工复核
-- [REVIEW] EXP900089 心理咨询经验 待人工复核
-- [REVIEW] EXP900090 兽医诊疗经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B9 教育培训 | 2026-11-30 | 编码区间 EXP900091~EXP900097 | 新增 7 条 | 来源清单 [999000001][999000003][999000004][999000005] | 覆盖: 学科幼儿素质教育/教研教务升学/职业培训 7 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900091 学科教学经验 | EXP900092 幼儿教育经验 | EXP900093 素质教育教学经验 | EXP900094 课程教研经验 | EXP900095 教务管理经验 | EXP900096 升学规划指导经验 | EXP900097 职业技能培训经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900091', '学科教学经验', '["Teaching Experience","双语教学经验","专任教师经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的学科教学类职位","evidence_criteria":["简历任职记录覆盖学科教学核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900092', '幼儿教育经验', '["Early Childhood Education Experience","幼师工作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的幼儿教育类职位","evidence_criteria":["简历任职记录覆盖幼儿教育核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900093', '素质教育教学经验', '["Enrichment Education Experience","素质教育任教经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的素质教育教学类职位","evidence_criteria":["简历任职记录覆盖素质教育教学核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900094', '课程教研经验', '["Curriculum Development Experience","教研经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的课程教研类职位","evidence_criteria":["简历任职记录覆盖课程教研核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900095', '教务管理经验', '["Academic Affairs Experience","学管续班经验","托管带班经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的教务管理类职位","evidence_criteria":["简历任职记录覆盖教务管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900096', '升学规划指导经验', '["Admission Counseling Experience","升学指导经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的升学规划指导类职位","evidence_criteria":["简历任职记录覆盖升学规划指导核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900097', '职业技能培训经验', '["Vocational Training Experience","技能培训管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的职业技能培训类职位","evidence_criteria":["简历任职记录覆盖职业技能培训核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900091 学科教学经验 待人工复核
-- [REVIEW] EXP900092 幼儿教育经验 待人工复核
-- [REVIEW] EXP900093 素质教育教学经验 待人工复核
-- [REVIEW] EXP900094 课程教研经验 待人工复核
-- [REVIEW] EXP900095 教务管理经验 待人工复核
-- [REVIEW] EXP900096 升学规划指导经验 待人工复核
-- [REVIEW] EXP900097 职业技能培训经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B10 餐饮酒店 | 2026-11-30 | 编码区间 EXP900098~EXP900103 | 新增 6 条 | 来源清单 [999000001][999000003][999000004][999000005] | 覆盖: 餐饮烹饪面点调饮/酒店民宿 6 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900098 餐饮服务经验 | EXP900099 烹饪料理经验 | EXP900100 面点烘焙经验 | EXP900101 调酒与饮品制作经验 | EXP900102 酒店服务经验 | EXP900103 民宿管家服务经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900098', '餐饮服务经验', '["Food & Beverage Service Experience","宴会服务经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的餐饮服务类职位","evidence_criteria":["简历任职记录覆盖餐饮服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900099', '烹饪料理经验', '["Culinary Experience","厨师工作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的烹饪料理类职位","evidence_criteria":["简历任职记录覆盖烹饪料理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900100', '面点烘焙经验', '["Pastry & Baking Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的面点烘焙类职位","evidence_criteria":["简历任职记录覆盖面点烘焙核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900101', '调酒与饮品制作经验', '["Bartending & Beverage Experience","咖啡饮品制作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的调酒与饮品制作类职位","evidence_criteria":["简历任职记录覆盖调酒与饮品制作核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900102', '酒店服务经验', '["Hotel Service Experience","前厅客房服务经验","收益管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的酒店服务类职位","evidence_criteria":["简历任职记录覆盖酒店服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900103', '民宿管家服务经验', '["Homestay & Butler Service Experience","民宿运营经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的民宿管家服务类职位","evidence_criteria":["简历任职记录覆盖民宿管家服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900098 餐饮服务经验 待人工复核
-- [REVIEW] EXP900099 烹饪料理经验 待人工复核
-- [REVIEW] EXP900100 面点烘焙经验 待人工复核
-- [REVIEW] EXP900101 调酒与饮品制作经验 待人工复核
-- [REVIEW] EXP900102 酒店服务经验 待人工复核
-- [REVIEW] EXP900103 民宿管家服务经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B11 个护美业 | 2026-11-30 | 编码区间 EXP900104~EXP900109 | 新增 6 条 | 来源清单 [999000001][999000003][999000004][999000005] | 覆盖: 美发美容化妆美甲/保健按摩/宠物服务 6 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900104 美发服务经验 | EXP900105 美容美体服务经验 | EXP900106 化妆造型经验 | EXP900107 美甲美睫服务经验 | EXP900108 保健按摩经验 | EXP900109 宠物服务经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900104', '美发服务经验', '["Hairdressing Experience","头皮养护经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的美发服务类职位","evidence_criteria":["简历任职记录覆盖美发服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900105', '美容美体服务经验', '["Beauty Service Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的美容美体服务类职位","evidence_criteria":["简历任职记录覆盖美容美体服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900106', '化妆造型经验', '["Makeup & Styling Experience","化妆师工作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的化妆造型类职位","evidence_criteria":["简历任职记录覆盖化妆造型核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900107', '美甲美睫服务经验', '["Nail & Lash Service Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的美甲美睫服务类职位","evidence_criteria":["简历任职记录覆盖美甲美睫服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900108', '保健按摩经验', '["Massage & Wellness Experience","养生保健服务经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的保健按摩类职位","evidence_criteria":["简历任职记录覆盖保健按摩核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900109', '宠物服务经验', '["Pet Service Experience","宠物洗护寄养经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的宠物服务类职位","evidence_criteria":["简历任职记录覆盖宠物服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900104 美发服务经验 待人工复核
-- [REVIEW] EXP900105 美容美体服务经验 待人工复核
-- [REVIEW] EXP900106 化妆造型经验 待人工复核
-- [REVIEW] EXP900107 美甲美睫服务经验 待人工复核
-- [REVIEW] EXP900108 保健按摩经验 待人工复核
-- [REVIEW] EXP900109 宠物服务经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B12 家政照护 | 2026-11-30 | 编码区间 EXP900110~EXP900113 | 新增 4 条 | 来源清单 [999000001][999000003][999000004][999000005] | 覆盖: 家政/母婴/养老/保洁 4 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900110 家政服务经验 | EXP900111 母婴护理经验 | EXP900112 养老照护经验 | EXP900113 保洁服务经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900110', '家政服务经验', '["Housekeeping Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的家政服务类职位","evidence_criteria":["简历任职记录覆盖家政服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900111', '母婴护理经验', '["Maternal & Infant Care Experience","育婴经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的母婴护理类职位","evidence_criteria":["简历任职记录覆盖母婴护理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900112', '养老照护经验', '["Elderly Care Experience","养老护理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的养老照护类职位","evidence_criteria":["简历任职记录覆盖养老照护核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900113', '保洁服务经验', '["Cleaning Service Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的保洁服务类职位","evidence_criteria":["简历任职记录覆盖保洁服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]');
COMMIT;
-- [REVIEW] EXP900110 家政服务经验 待人工复核
-- [REVIEW] EXP900111 母婴护理经验 待人工复核
-- [REVIEW] EXP900112 养老照护经验 待人工复核
-- [REVIEW] EXP900113 保洁服务经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B13 维修安保物业 | 2026-11-30 | 编码区间 EXP900114~EXP900122 | 新增 9 条 | 来源清单 [999000001][999000003][999000004][999000005] | 覆盖: 电工家电综合维修/汽修/安保消防/物业搬迁休闲 9 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900114 电工作业经验 | EXP900115 家电维修经验 | EXP900116 综合维修经验 | EXP900117 汽车维修保养经验 | EXP900118 安保服务经验 | EXP900119 消防设施操作经验 | EXP900120 物业管理经验 | EXP900121 搬迁服务经验 | EXP900122 休闲娱乐服务经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900114', '电工作业经验', '["Electrician Experience","电工操作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的电工作业类职位","evidence_criteria":["简历任职记录覆盖电工作业核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900115', '家电维修经验', '["Appliance Repair Experience","家电清洗服务经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的家电维修类职位","evidence_criteria":["简历任职记录覆盖家电维修核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900116', '综合维修经验', '["General Maintenance Experience","综合维修工经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的综合维修类职位","evidence_criteria":["简历任职记录覆盖综合维修核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900117', '汽车维修保养经验', '["Auto Repair & Maintenance Experience","汽车机电维修经验","钣喷维修经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的汽车维修保养类职位","evidence_criteria":["简历任职记录覆盖汽车维修保养核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900118', '安保服务经验', '["Security Service Experience","保安工作经验","案场安保经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的安保服务类职位","evidence_criteria":["简历任职记录覆盖安保服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900119', '消防设施操作经验', '["Fire Facility Operation Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的消防设施操作类职位","evidence_criteria":["简历任职记录覆盖消防设施操作核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900120', '物业管理经验', '["Property Management Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的物业管理类职位","evidence_criteria":["简历任职记录覆盖物业管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900121', '搬迁服务经验', '["Moving Service Experience","搬家服务经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的搬迁服务类职位","evidence_criteria":["简历任职记录覆盖搬迁服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900122', '休闲娱乐服务经验', '["Leisure Venue Service Experience","会所服务经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的休闲娱乐服务类职位","evidence_criteria":["简历任职记录覆盖休闲娱乐服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900114 电工作业经验 待人工复核
-- [REVIEW] EXP900115 家电维修经验 待人工复核
-- [REVIEW] EXP900116 综合维修经验 待人工复核
-- [REVIEW] EXP900117 汽车维修保养经验 待人工复核
-- [REVIEW] EXP900118 安保服务经验 待人工复核
-- [REVIEW] EXP900119 消防设施操作经验 待人工复核
-- [REVIEW] EXP900120 物业管理经验 待人工复核
-- [REVIEW] EXP900121 搬迁服务经验 待人工复核
-- [REVIEW] EXP900122 休闲娱乐服务经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B14 文旅体育 | 2026-11-30 | 编码区间 EXP900123~EXP900132 | 新增 10 条 | 来源清单 [999000001][999000003][999000004][999000005] | 覆盖: 导游计调/健身体育赛事/场馆营地/婚庆殡葬园林 10 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900123 导游带团经验 | EXP900124 旅游计调经验 | EXP900125 健身指导经验 | EXP900126 体育专项教学经验 | EXP900127 赛事运营经验 | EXP900128 场馆运营经验 | EXP900129 营地运营经验 | EXP900130 婚庆服务经验 | EXP900131 殡葬服务经验 | EXP900132 园林绿化经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900123', '导游带团经验', '["Tour Guiding Experience","领队带团经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的导游带团类职位","evidence_criteria":["简历任职记录覆盖导游带团核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900124', '旅游计调经验', '["Tour Operations Experience","旅行社计调经验","文旅项目经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的旅游计调类职位","evidence_criteria":["简历任职记录覆盖旅游计调核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900125', '健身指导经验', '["Fitness Coaching Experience","私人教练经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的健身指导类职位","evidence_criteria":["简历任职记录覆盖健身指导核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900126', '体育专项教学经验', '["Sports Coaching Experience","青少年体育培训经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的体育专项教学类职位","evidence_criteria":["简历任职记录覆盖体育专项教学核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900127', '赛事运营经验', '["Sports Event Operations Experience","赛事执行经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的赛事运营类职位","evidence_criteria":["简历任职记录覆盖赛事运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900128', '场馆运营经验', '["Venue Operations Experience","美术馆博物馆运营经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的场馆运营类职位","evidence_criteria":["简历任职记录覆盖场馆运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900129', '营地运营经验', '["Camp Operation Experience","营地管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的营地运营类职位","evidence_criteria":["简历任职记录覆盖营地运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900130', '婚庆服务经验', '["Wedding Service Experience","婚礼策划经验","花艺设计经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的婚庆服务类职位","evidence_criteria":["简历任职记录覆盖婚庆服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900131', '殡葬服务经验', '["Funeral Service Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的殡葬服务类职位","evidence_criteria":["简历任职记录覆盖殡葬服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900132', '园林绿化经验', '["Landscaping Experience","园林养护经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的园林绿化类职位","evidence_criteria":["简历任职记录覆盖园林绿化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900123 导游带团经验 待人工复核
-- [REVIEW] EXP900124 旅游计调经验 待人工复核
-- [REVIEW] EXP900125 健身指导经验 待人工复核
-- [REVIEW] EXP900126 体育专项教学经验 待人工复核
-- [REVIEW] EXP900127 赛事运营经验 待人工复核
-- [REVIEW] EXP900128 场馆运营经验 待人工复核
-- [REVIEW] EXP900129 营地运营经验 待人工复核
-- [REVIEW] EXP900130 婚庆服务经验 待人工复核
-- [REVIEW] EXP900131 殡葬服务经验 待人工复核
-- [REVIEW] EXP900132 园林绿化经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B15 建筑安装 | 2026-11-30 | 编码区间 EXP900133~EXP900134 | 新增 2 条 | 来源清单 [999000001][999000003][999000004][999000005] | 覆盖: 建筑施工/设备安装 2 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900133 建筑施工经验 | EXP900134 建筑设备安装经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900133', '建筑施工经验', '["Construction Operations Experience","土建施工经验","工程资料管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的建筑施工类职位","evidence_criteria":["简历任职记录覆盖建筑施工核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'STANDARD', NULL, 1, 2, '[999000001,999000003,999000004,999000005]'),
  ('EXP900134', '建筑设备安装经验', '["Building Installation Experience","管道安装经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的建筑设备安装类职位","evidence_criteria":["简历任职记录覆盖建筑设备安装核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900133 建筑施工经验 待人工复核
-- [REVIEW] EXP900134 建筑设备安装经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B16 零售门店 | 2026-11-30 | 编码区间 EXP900135~EXP900139 | 新增 5 条 | 来源清单 [999000001][999000003][999000005] | 覆盖: 门店/零售/收银/汽车销售 5 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900135 门店经营管理经验 | EXP900136 零售运营经验 | EXP900137 零售销售经验 | EXP900138 收银经验 | EXP900139 汽车销售经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900135', '门店经营管理经验', '["Store Management Experience","店长经验","本地生活运营经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的门店经营管理类职位","evidence_criteria":["简历任职记录覆盖门店经营管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900136', '零售运营经验', '["Retail Operations Experience","新零售运营经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的零售运营类职位","evidence_criteria":["简历任职记录覆盖零售运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900137', '零售销售经验', '["Retail Sales Experience","门店销售经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的零售销售类职位","evidence_criteria":["简历任职记录覆盖零售销售核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900138', '收银经验', '["Cashier Experience","收银结算经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的收银类职位","evidence_criteria":["简历任职记录覆盖收银核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900139', '汽车销售经验', '["Automotive Sales Experience","展厅销售经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的汽车销售类职位","evidence_criteria":["简历任职记录覆盖汽车销售核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900135 门店经营管理经验 待人工复核
-- [REVIEW] EXP900136 零售运营经验 待人工复核
-- [REVIEW] EXP900137 零售销售经验 待人工复核
-- [REVIEW] EXP900138 收银经验 待人工复核
-- [REVIEW] EXP900139 汽车销售经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B17 汽车 | 2026-11-30 | 编码区间 EXP900140~EXP900145 | 新增 6 条 | 来源清单 [999000001][999000003][999000005] | 覆盖: 汽车研发电子智驾/试验认证/售后/二手车 6 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900140 汽车研发经验 | EXP900141 汽车电子开发经验 | EXP900142 自动驾驶开发经验 | EXP900143 整车试验认证经验 | EXP900144 汽车售后服务经验 | EXP900145 二手车评估经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900140', '汽车研发经验', '["Automotive R&D Experience","整车开发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的汽车研发类职位","evidence_criteria":["简历任职记录覆盖汽车研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900141', '汽车电子开发经验', '["Automotive Electronics Experience","车载电子开发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的汽车电子开发类职位","evidence_criteria":["简历任职记录覆盖汽车电子开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900142', '自动驾驶开发经验', '["Autonomous Driving Experience","智能驾驶开发经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的自动驾驶开发类职位","evidence_criteria":["简历任职记录覆盖自动驾驶开发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900143', '整车试验认证经验', '["Vehicle Testing Experience","整车试验经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的整车试验认证类职位","evidence_criteria":["简历任职记录覆盖整车试验认证核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900144', '汽车售后服务经验', '["Auto After-sales Service Experience","汽车交付服务经验","充电桩运维经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的汽车售后服务类职位","evidence_criteria":["简历任职记录覆盖汽车售后服务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900145', '二手车评估经验', '["Used Car Appraisal Experience","二手车评估师经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的二手车评估类职位","evidence_criteria":["简历任职记录覆盖二手车评估核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900140 汽车研发经验 待人工复核
-- [REVIEW] EXP900141 汽车电子开发经验 待人工复核
-- [REVIEW] EXP900142 自动驾驶开发经验 待人工复核
-- [REVIEW] EXP900143 整车试验认证经验 待人工复核
-- [REVIEW] EXP900144 汽车售后服务经验 待人工复核
-- [REVIEW] EXP900145 二手车评估经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B18 传媒设计 | 2026-11-30 | 编码区间 EXP900146~EXP900154 | 新增 9 条 | 来源清单 [999000001][999000003][999000005] | 覆盖: 采编编导后期摄制/平面设计/翻译会展出版舞台 9 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900146 内容编辑采编经验 | EXP900147 内容编导经验 | EXP900148 影视后期制作经验 | EXP900149 摄影摄像经验 | EXP900150 平面视觉设计经验 | EXP900151 翻译经验 | EXP900152 展会会务经验 | EXP900153 图书出版发行经验 | EXP900154 舞台演出执行经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900146', '内容编辑采编经验', '["Editorial Experience","新闻采编经验","文献整理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的内容编辑采编类职位","evidence_criteria":["简历任职记录覆盖内容编辑采编核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900147', '内容编导经验', '["Content Directing Experience","编导经验","节目制作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的内容编导类职位","evidence_criteria":["简历任职记录覆盖内容编导核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900148', '影视后期制作经验', '["Post-production Experience","视频剪辑经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的影视后期制作类职位","evidence_criteria":["简历任职记录覆盖影视后期制作核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900149', '摄影摄像经验', '["Photography & Videography Experience"]', 'EXPERIENCE', '{"scope":"任职于任意行业的摄影摄像类职位","evidence_criteria":["简历任职记录覆盖摄影摄像核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900150', '平面视觉设计经验', '["Graphic Design Experience","视觉设计经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的平面视觉设计类职位","evidence_criteria":["简历任职记录覆盖平面视觉设计核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900151', '翻译经验', '["Translation Experience","翻译工作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的翻译类职位","evidence_criteria":["简历任职记录覆盖翻译核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900152', '展会会务经验', '["Exhibition & Conference Experience","会展运营经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的展会会务类职位","evidence_criteria":["简历任职记录覆盖展会会务核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900153', '图书出版发行经验', '["Publishing Experience","图书发行经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的图书出版发行类职位","evidence_criteria":["简历任职记录覆盖图书出版发行核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900154', '舞台演出执行经验', '["Stage Production Experience","舞台灯光音响经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的舞台演出执行类职位","evidence_criteria":["简历任职记录覆盖舞台演出执行核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900146 内容编辑采编经验 待人工复核
-- [REVIEW] EXP900147 内容编导经验 待人工复核
-- [REVIEW] EXP900148 影视后期制作经验 待人工复核
-- [REVIEW] EXP900149 摄影摄像经验 待人工复核
-- [REVIEW] EXP900150 平面视觉设计经验 待人工复核
-- [REVIEW] EXP900151 翻译经验 待人工复核
-- [REVIEW] EXP900152 展会会务经验 待人工复核
-- [REVIEW] EXP900153 图书出版发行经验 待人工复核
-- [REVIEW] EXP900154 舞台演出执行经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B19 科研咨询 | 2026-11-30 | 编码区间 EXP900155~EXP900158 | 新增 4 条 | 来源清单 [999000001][999000002][999000003][999000005] | 覆盖: 科研项目/实验室/学术/管理咨询 4 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900155 科研项目经验 | EXP900156 实验室技术经验 | EXP900157 学术研究经验 | EXP900158 管理咨询交付经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900155', '科研项目经验', '["Research Management Experience","科研管理经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的科研项目类职位","evidence_criteria":["简历任职记录覆盖科研项目核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900156', '实验室技术经验', '["Laboratory Technician Experience","实验室操作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的实验室技术类职位","evidence_criteria":["简历任职记录覆盖实验室技术核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900157', '学术研究经验', '["Academic Research Experience","科研工作经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的学术研究类职位","evidence_criteria":["简历任职记录覆盖学术研究核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]'),
  ('EXP900158', '管理咨询交付经验', '["Consulting Delivery Experience","咨询项目经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的管理咨询交付类职位","evidence_criteria":["简历任职记录覆盖管理咨询交付核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000002,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900155 科研项目经验 待人工复核
-- [REVIEW] EXP900156 实验室技术经验 待人工复核
-- [REVIEW] EXP900157 学术研究经验 待人工复核
-- [REVIEW] EXP900158 管理咨询交付经验 待人工复核
-- BATCH: L1 通用经验标签 × 域 B20 跨职能 | 2026-11-30 | 编码区间 EXP900159~EXP900159 | 新增 1 条 | 来源清单 [999000001][999000003][999000005] | 覆盖: 跨职能团队管理 1 域 | 缺口: 见 [REVIEW] 待人工复核
-- L1 码表: EXP900159 团队管理经验
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP900159', '团队管理经验', '["Team Management Experience","团队带领经验"]', 'EXPERIENCE', '{"scope":"任职于任意行业的团队管理类职位","evidence_criteria":["简历任职记录覆盖团队管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', NULL, 'MINED', NULL, 1, 2, '[999000001,999000003,999000005]');
COMMIT;
-- [REVIEW] EXP900159 团队管理经验 待人工复核
