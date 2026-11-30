-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-123 光伏 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-123/GB-3825/GB-4416 | 职能格: 硅料与硅片制造、电池片工艺、组件封装制造、逆变器与电气设备、电站开发与投资、电站设计、EPC工程与施工、电站运维与经营、检测认证与实验室
-- 来源:
-- [920000259] GB/T 9535.1-2025 地面用光伏组件设计鉴定和定型 第1部分：测试要求 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=A33BD53E6B625D650788ACB08848EBFD
-- [920000260] GB/T 37408-2019 光伏发电并网逆变器技术要求 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=A782EFB804C2F95B11D80C5EA9DEBFB2
-- [920000261] GB 50797-2012 光伏发电站设计规范 | 国家标准（建标库在线阅读） | http://www.jianbiaoku.com/webarbs/book/23081.shtml
-- [920000262] 光伏行业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 132 条新概念 | 缺口: 钙钛矿叠层工艺、光伏制氢耦合、绿证交易细则留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-123 光伏 × 职能 硅料与硅片制造 | 2026-11-29 | 行业码: BOSS-123/GB-3825/GB-4416 | 编码区间 SK209763-SK209776 | 来源: 920000262 | 覆盖: 14 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209763', '硅料与硅片制造', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209764', '拉晶与铸锭工艺', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209763', 2, 2, NULL),
  ('SK209765', '直拉单晶生长控制', '["CZ拉晶"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209764', 3, 2, NULL),
  ('SK209766', '热场设计与维护', '["热场管理"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209764', 3, 2, NULL),
  ('SK209767', '多晶硅铸锭工艺', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209764', 3, 2, NULL),
  ('SK209768', '籽晶与晶棒检测', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209764', 3, 2, NULL),
  ('SK209769', '加料与配料管理', '[]', 'METHOD', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209764', 3, 2, NULL),
  ('SK209770', '硅片切片加工', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209763', 2, 2, NULL),
  ('SK209771', '金刚线切片操作', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209770', 3, 2, NULL),
  ('SK209772', '硅片薄型化工艺', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209770', 3, 2, NULL),
  ('SK209773', '制绒与清洗', '["硅片清洗"]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209770', 3, 2, NULL),
  ('SK209774', '硅片分选与检测', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209770', 3, 2, NULL),
  ('SK209775', '硅片产线管理经验', '[]', 'EXPERIENCE', '{"scope": "硅料与硅片制造相关岗位", "evidence_criteria": ["具有可复盘的独立实践案例或项目成果"], "auto_apply": false, "exclusions": ["仅理论认知或辅助参与"]}', '["生产/制造"]', 'MINED', 'SK209763', 2, 2, '["920000262"]'),
  ('SK209776', '拉晶车间生产管理经验', '[]', 'EXPERIENCE', '{"scope": "硅料与硅片制造相关岗位", "evidence_criteria": ["管理过单晶炉群产线并达成良率目标"], "auto_apply": false, "exclusions": ["仅单台设备操作"]}', '["生产/制造"]', 'MINED', 'SK209775', 3, 2, '["920000262"]');

COMMIT;

-- BATCH: 行业 BOSS-123 光伏 × 职能 电池片工艺 | 2026-11-29 | 行业码: BOSS-123/GB-3825/GB-4416 | 编码区间 SK209777-SK209794 | 来源: 920000262 | 覆盖: 18 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209777', '电池片工艺', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209778', '电池片制程工序', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209777', 2, 2, NULL),
  ('SK209779', '制绒与陷光结构', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209778', 3, 2, NULL),
  ('SK209780', '扩散制结工艺', '["磷扩散"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209778', 3, 2, NULL),
  ('SK209781', 'PECVD镀膜', '["减反射膜"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209778', 3, 2, NULL),
  ('SK209782', '刻蚀与边缘隔离', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209778', 3, 2, NULL),
  ('SK209783', '丝网印刷与烧结', '["印刷烧结"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209778', 3, 2, NULL),
  ('SK209784', '激光掺杂与开槽', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209778', 3, 2, NULL),
  ('SK209785', '电池技术路线', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209777', 2, 2, NULL),
  ('SK209786', 'PERC电池工艺', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209785', 3, 2, NULL),
  ('SK209787', 'TOPCon电池工艺', '["隧道氧化钝化接触"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209785', 3, 2, NULL),
  ('SK209788', 'HJT异质结工艺', '["异质结电池"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209785', 3, 2, NULL),
  ('SK209789', 'BC背接触电池工艺', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209785', 3, 2, NULL),
  ('SK209790', '电池片质量与效率提升', '[]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK209777', 2, 2, '["920000262"]'),
  ('SK209791', '电池效率分析与提升', '["效率提升"]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK209790', 3, 2, '["920000262"]'),
  ('SK209792', 'EL与PL缺陷判读', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK209790', 3, 2, '["920000262"]'),
  ('SK209793', '栅线与接触电阻优化', '[]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK209790', 3, 2, NULL),
  ('SK209794', '电池片良率改善经验', '[]', 'EXPERIENCE', '{"scope": "电池片工艺相关岗位", "evidence_criteria": ["主导过电池效率或良率专项改善并量化成果"], "auto_apply": false, "exclusions": ["仅执行标准工艺"]}', '["生产/制造","研发/技术"]', 'MINED', 'SK209790', 3, 2, '["920000262"]');

COMMIT;

-- BATCH: 行业 BOSS-123 光伏 × 职能 组件封装制造 | 2026-11-29 | 行业码: BOSS-123/GB-3825/GB-4416 | 编码区间 SK209795-SK209813 | 来源: 920000259,920000262 | 覆盖: 19 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209795', '组件封装制造', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209796', '组件封装工序', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209795', 2, 2, NULL),
  ('SK209797', '电池片分选配片', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209796', 3, 2, NULL),
  ('SK209798', '串焊与汇流带焊接', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209796', 3, 2, NULL),
  ('SK209799', '敷设与叠层', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209796', 3, 2, NULL),
  ('SK209800', '层压工艺控制', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209796', 3, 2, NULL),
  ('SK209801', '装框与装接线盒', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209796', 3, 2, NULL),
  ('SK209802', '组件固化与清洗', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209796', 3, 2, NULL),
  ('SK209803', 'IV测试与功率分档', '[]', 'SKILL', NULL, '["生产/制造"]', 'STANDARD', 'SK209796', 3, 2, '["920000259"]'),
  ('SK209804', '组件封装材料应用', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209795', 2, 2, NULL),
  ('SK209805', 'EVA与POE胶膜选用', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209804', 3, 2, NULL),
  ('SK209806', '背板材料选用', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209804', 3, 2, NULL),
  ('SK209807', '光伏玻璃与减反射镀膜', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209804', 3, 2, NULL),
  ('SK209808', '焊带与汇流带选型', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209804', 3, 2, NULL),
  ('SK209809', '接线盒选型与防水', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209804', 3, 2, NULL),
  ('SK209810', '组件可靠性与认证', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK209795', 2, 2, '["920000259"]'),
  ('SK209811', '组件定型试验管理', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK209810', 3, 2, '["920000259"]'),
  ('SK209812', '双玻与双面组件工艺', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK209810', 3, 2, NULL),
  ('SK209813', '组件EL与外观判级', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK209810', 3, 2, '["920000262"]');

COMMIT;

-- BATCH: 行业 BOSS-123 光伏 × 职能 逆变器与电气设备 | 2026-11-29 | 行业码: BOSS-123/GB-3825/GB-4416 | 编码区间 SK209814-SK209826 | 来源: 920000260,920000261 | 覆盖: 13 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209814', '逆变器与电气设备', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209815', '逆变器研发与测试', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209814', 2, 2, '["920000260"]'),
  ('SK209816', '并网逆变器控制算法', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209815', 3, 2, '["920000260"]'),
  ('SK209817', '逆变器功率模块设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209815', 3, 2, NULL),
  ('SK209818', 'MPPT算法开发', '["最大功率点跟踪"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209815', 3, 2, NULL),
  ('SK209819', '逆变器并网测试', '["低电压穿越测试"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK209815', 3, 2, '["920000260"]'),
  ('SK209820', '逆变器防护与散热设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209815', 3, 2, NULL),
  ('SK209821', '光伏电气系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209814', 2, 2, '["920000261"]'),
  ('SK209822', '组串式与集中式方案设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209821', 3, 2, '["920000261"]'),
  ('SK209823', '汇流箱与直流电缆选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209821', 3, 2, '["920000261"]'),
  ('SK209824', '箱变与升压站配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209821', 3, 2, '["920000261"]'),
  ('SK209825', '防雷与接地设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209821', 3, 2, '["920000261"]'),
  ('SK209826', 'SVG与无功补偿配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209821', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-123 光伏 × 职能 电站开发与投资 | 2026-11-29 | 行业码: BOSS-123/GB-3825/GB-4416 | 编码区间 SK209827-SK209840 | 来源: 920000261,920000262 | 覆盖: 14 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209827', '电站开发与投资', '[]', 'SKILL', NULL, '["项目管理","销售"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209828', '资源评估与选址', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK209827', 2, 2, '["920000261"]'),
  ('SK209829', '太阳能资源评估', '["测光数据分析"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK209828', 3, 2, '["920000261"]'),
  ('SK209830', '场址踏勘与比选', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK209828', 3, 2, '["920000262"]'),
  ('SK209831', '土地与并网条件尽调', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK209828', 3, 2, '["920000262"]'),
  ('SK209832', '项目报批与备案', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK209827', 2, 2, '["920000262"]'),
  ('SK209833', '备案与核准办理', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK209832', 3, 2, '["920000262"]'),
  ('SK209834', '接入系统申请', '["并网意向函"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK209832', 3, 2, '["920000262"]'),
  ('SK209835', '用地与林业手续', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK209832', 3, 2, '["920000262"]'),
  ('SK209836', '投资测算与商务', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK209827', 2, 2, NULL),
  ('SK209837', '电站收益测算', '["IRR测算"]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK209836', 3, 2, NULL),
  ('SK209838', '电价与消纳分析', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK209836', 3, 2, NULL),
  ('SK209839', '合作开发与路条交易', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK209836', 3, 2, '["920000262"]'),
  ('SK209840', '融资与电站交易', '["电站收购"]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK209836', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-123 光伏 × 职能 电站设计 | 2026-11-29 | 行业码: BOSS-123/GB-3825/GB-4416 | 编码区间 SK209841-SK209856 | 来源: 920000261,920000262 | 覆盖: 16 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209841', '电站设计', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209842', '发电量与系统设计', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK209841', 2, 2, '["920000261"]'),
  ('SK209843', 'PVsyst发电量仿真', '["发电量模拟"]', 'TOOL', NULL, '["设计","研发/技术"]', 'MINED', 'SK209842', 3, 2, '["920000262"]'),
  ('SK209844', '组件排布与倾角设计', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK209842', 3, 2, '["920000261"]'),
  ('SK209845', '容配比与超配设计', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'LLM_GEN', 'SK209842', 3, 2, NULL),
  ('SK209846', '阴影分析与间距计算', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK209842', 3, 2, '["920000261"]'),
  ('SK209847', '线损与系统效率优化', '["PR优化"]', 'METHOD', NULL, '["设计","研发/技术"]', 'MINED', 'SK209842', 3, 2, '["920000261"]'),
  ('SK209848', '结构与土建设计', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK209841', 2, 2, '["920000261"]'),
  ('SK209849', '支架结构设计', '["光伏支架"]', 'SKILL', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK209848', 3, 2, '["920000261"]'),
  ('SK209850', '基础与桩基设计', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK209848', 3, 2, '["920000261"]'),
  ('SK209851', '固定与跟踪支架选型', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'LLM_GEN', 'SK209848', 3, 2, NULL),
  ('SK209852', '抗风雪荷载校核', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK209848', 3, 2, '["920000261"]'),
  ('SK209853', '电气一次二次设计', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK209841', 2, 2, '["920000261"]'),
  ('SK209854', '电气主接线设计', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'STANDARD', 'SK209853', 3, 2, '["920000261"]'),
  ('SK209855', '继电保护配置', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'LLM_GEN', 'SK209853', 3, 2, NULL),
  ('SK209856', '监控与AGC AVC设计', '[]', 'SKILL', NULL, '["设计","研发/技术"]', 'LLM_GEN', 'SK209853', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-123 光伏 × 职能 EPC工程与施工 | 2026-11-29 | 行业码: BOSS-123/GB-3825/GB-4416 | 编码区间 SK209857-SK209868 | 来源: 920000262 | 覆盖: 12 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209857', 'EPC工程与施工', '[]', 'SKILL', NULL, '["项目管理","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209858', '光伏工程施工', '[]', 'METHOD', NULL, '["项目管理","生产/制造"]', 'MINED', 'SK209857', 2, 2, '["920000262"]'),
  ('SK209859', '支架安装与调平', '[]', 'SKILL', NULL, '["项目管理","生产/制造"]', 'MINED', 'SK209858', 3, 2, '["920000262"]'),
  ('SK209860', '组件安装作业', '["组件安装"]', 'SKILL', NULL, '["项目管理","生产/制造"]', 'MINED', 'SK209858', 3, 2, '["920000262"]'),
  ('SK209861', '直流侧敷设与接线', '[]', 'SKILL', NULL, '["项目管理","生产/制造"]', 'MINED', 'SK209858', 3, 2, '["920000262"]'),
  ('SK209862', '逆变器与箱变安装', '[]', 'SKILL', NULL, '["项目管理","生产/制造"]', 'MINED', 'SK209858', 3, 2, '["920000262"]'),
  ('SK209863', '屋顶光伏施工要点', '["彩钢瓦屋顶"]', 'SKILL', NULL, '["项目管理","生产/制造"]', 'MINED', 'SK209858', 3, 2, '["920000262"]'),
  ('SK209864', '光伏工程管理', '[]', 'METHOD', NULL, '["项目管理","生产/制造"]', 'MINED', 'SK209857', 2, 2, '["920000262"]'),
  ('SK209865', '并网验收组织', '["并网调试"]', 'METHOD', NULL, '["项目管理","生产/制造"]', 'MINED', 'SK209864', 3, 2, '["920000262"]'),
  ('SK209866', '施工安全与动火管理', '[]', 'METHOD', NULL, '["项目管理","生产/制造"]', 'LLM_GEN', 'SK209864', 3, 2, NULL),
  ('SK209867', '工程进度与结算管理', '[]', 'METHOD', NULL, '["项目管理","生产/制造"]', 'MINED', 'SK209864', 3, 2, '["920000262"]'),
  ('SK209868', 'EPC项目经理经验', '[]', 'EXPERIENCE', '{"scope": "EPC工程与施工相关岗位", "evidence_criteria": ["独立管理过光伏电站EPC全过程并按期并网"], "auto_apply": false, "exclusions": ["仅分包或单项施工"]}', '["项目管理","生产/制造"]', 'MINED', 'SK209864', 3, 2, '["920000262"]');

COMMIT;

-- BATCH: 行业 BOSS-123 光伏 × 职能 电站运维与经营 | 2026-11-29 | 行业码: BOSS-123/GB-3825/GB-4416 | 编码区间 SK209869-SK209883 | 来源: 920000261,920000262 | 覆盖: 15 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209869', '电站运维与经营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209870', '电站运行管理', '[]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK209869', 2, 2, '["920000261"]'),
  ('SK209871', 'PR性能比分析', '["系统效率分析"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK209870', 3, 2, '["920000261"]'),
  ('SK209872', '组串离散率分析', '[]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK209870', 3, 2, NULL),
  ('SK209873', '故障工单闭环管理', '[]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK209870', 3, 2, '["920000262"]'),
  ('SK209874', '无人值守运维模式', '[]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK209870', 3, 2, NULL),
  ('SK209875', '电站检修作业', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK209869', 2, 2, '["920000262"]'),
  ('SK209876', '红外热斑排查', '["红外热成像巡检"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK209875', 3, 2, '["920000262"]'),
  ('SK209877', '清洗机器人作业管理', '[]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK209875', 3, 2, NULL),
  ('SK209878', '逆变器故障检修', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK209875', 3, 2, '["920000262"]'),
  ('SK209879', '直流侧绝缘故障处理', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK209875', 3, 2, '["920000262"]'),
  ('SK209880', '电力交易与结算', '[]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK209869', 2, 2, NULL),
  ('SK209881', '电费结算与补贴申报', '[]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK209880', 3, 2, NULL),
  ('SK209882', '电力市场化交易', '["电力现货交易"]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK209880', 3, 2, NULL),
  ('SK209883', '电站保险与理赔', '[]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK209880', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-123 光伏 × 职能 检测认证与实验室 | 2026-11-29 | 行业码: BOSS-123/GB-3825/GB-4416 | 编码区间 SK209884-SK209894 | 来源: 920000259,920000262 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209884', '检测认证与实验室', '[]', 'SKILL', NULL, '["质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209885', '组件实验室检测', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209884', 2, 2, '["920000259"]'),
  ('SK209886', '组件定型测试项目执行', '["热循环与湿冷"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209885', 3, 2, '["920000259"]'),
  ('SK209887', 'PID测试与评估', '["电位诱发衰减"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209885', 3, 2, '["920000259"]'),
  ('SK209888', '紫外与湿热老化试验', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209885', 3, 2, '["920000259"]'),
  ('SK209889', '组件安全鉴定测试', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209885', 3, 2, '["920000259"]'),
  ('SK209890', '来料与制程质量', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209884', 2, 2, '["920000262"]'),
  ('SK209891', '辅材来料检验', '["IQC检验"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209890', 3, 2, '["920000262"]'),
  ('SK209892', '制程SPC管控', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209890', 3, 2, '["920000262"]'),
  ('SK209893', '8D问题分析与改善', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209890', 3, 2, '["920000262"]'),
  ('SK209894', '客户验厂与审核应对', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209890', 3, 2, '["920000262"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK209763 硅料与硅片制造
-- [REVIEW] SK209764 拉晶与铸锭工艺
-- [REVIEW] SK209765 直拉单晶生长控制
-- [REVIEW] SK209766 热场设计与维护
-- [REVIEW] SK209767 多晶硅铸锭工艺
-- [REVIEW] SK209768 籽晶与晶棒检测
-- [REVIEW] SK209769 加料与配料管理
-- [REVIEW] SK209770 硅片切片加工
-- [REVIEW] SK209771 金刚线切片操作
-- [REVIEW] SK209772 硅片薄型化工艺
-- [REVIEW] SK209773 制绒与清洗
-- [REVIEW] SK209774 硅片分选与检测
-- [REVIEW] SK209777 电池片工艺
-- [REVIEW] SK209778 电池片制程工序
-- [REVIEW] SK209779 制绒与陷光结构
-- [REVIEW] SK209780 扩散制结工艺
-- [REVIEW] SK209781 PECVD镀膜
-- [REVIEW] SK209782 刻蚀与边缘隔离
-- [REVIEW] SK209783 丝网印刷与烧结
-- [REVIEW] SK209784 激光掺杂与开槽
-- [REVIEW] SK209785 电池技术路线
-- [REVIEW] SK209786 PERC电池工艺
-- [REVIEW] SK209787 TOPCon电池工艺
-- [REVIEW] SK209788 HJT异质结工艺
-- [REVIEW] SK209789 BC背接触电池工艺
-- [REVIEW] SK209793 栅线与接触电阻优化
-- [REVIEW] SK209795 组件封装制造
-- [REVIEW] SK209796 组件封装工序
-- [REVIEW] SK209797 电池片分选配片
-- [REVIEW] SK209798 串焊与汇流带焊接
-- [REVIEW] SK209799 敷设与叠层
-- [REVIEW] SK209800 层压工艺控制
-- [REVIEW] SK209801 装框与装接线盒
-- [REVIEW] SK209802 组件固化与清洗
-- [REVIEW] SK209804 组件封装材料应用
-- [REVIEW] SK209805 EVA与POE胶膜选用
-- [REVIEW] SK209806 背板材料选用
-- [REVIEW] SK209807 光伏玻璃与减反射镀膜
-- [REVIEW] SK209808 焊带与汇流带选型
-- [REVIEW] SK209809 接线盒选型与防水
-- [REVIEW] SK209812 双玻与双面组件工艺
-- [REVIEW] SK209814 逆变器与电气设备
-- [REVIEW] SK209817 逆变器功率模块设计
-- [REVIEW] SK209818 MPPT算法开发
-- [REVIEW] SK209820 逆变器防护与散热设计
-- [REVIEW] SK209826 SVG与无功补偿配置
-- [REVIEW] SK209827 电站开发与投资
-- [REVIEW] SK209836 投资测算与商务
-- [REVIEW] SK209837 电站收益测算
-- [REVIEW] SK209838 电价与消纳分析
-- [REVIEW] SK209840 融资与电站交易
-- [REVIEW] SK209841 电站设计
-- [REVIEW] SK209845 容配比与超配设计
-- [REVIEW] SK209851 固定与跟踪支架选型
-- [REVIEW] SK209855 继电保护配置
-- [REVIEW] SK209856 监控与AGC AVC设计
-- [REVIEW] SK209857 EPC工程与施工
-- [REVIEW] SK209866 施工安全与动火管理
-- [REVIEW] SK209869 电站运维与经营
-- [REVIEW] SK209872 组串离散率分析
-- [REVIEW] SK209874 无人值守运维模式
-- [REVIEW] SK209877 清洗机器人作业管理
-- [REVIEW] SK209880 电力交易与结算
-- [REVIEW] SK209881 电费结算与补贴申报
-- [REVIEW] SK209882 电力市场化交易
-- [REVIEW] SK209883 电站保险与理赔
-- [REVIEW] SK209884 检测认证与实验室
