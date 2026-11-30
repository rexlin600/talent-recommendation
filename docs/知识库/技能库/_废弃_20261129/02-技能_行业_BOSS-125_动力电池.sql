-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-125 动力电池 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-125/GB-3841 | 职能格: 电芯设计与材料、电芯制造工程、电池Pack工程、BMS与电池软件、电池设备工程、电池回收与梯次利用、电池质量与认证
-- 来源:
-- [920000266] GB 38031-2025 电动汽车用动力蓄电池安全要求（新版） | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=3AB693FAFF5D9716DF61C61D6FD2187A
-- [920000267] GB/T 34015 车用动力电池回收利用系列标准 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=A62FD663BD4648CC1C026D8AEBCEE762
-- [920000268] 动力电池行业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 87 条新概念 | 缺口: 钠电与固态电芯设计细则、海外认证UL2580细则留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-125 动力电池 × 职能 电芯设计与材料 | 2026-11-29 | 行业码: BOSS-125/GB-3841 | 编码区间 SK209996-SK210013 | 来源: 920000266,920000268 | 覆盖: 18 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209996', '电芯设计与材料', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209997', '电芯产品设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209996', 2, 2, NULL),
  ('SK209998', '电芯容量与内阻设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209997', 3, 2, NULL),
  ('SK209999', '极片与卷芯结构设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209997', 3, 2, NULL),
  ('SK210000', '电芯壳体与安全阀设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209997', 3, 2, NULL),
  ('SK210001', '方壳与软包电芯设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209997', 3, 2, NULL),
  ('SK210002', '大圆柱电芯设计', '["46系圆柱"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209997', 3, 2, NULL),
  ('SK210003', '电池材料工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209996', 2, 2, NULL),
  ('SK210004', '正极材料技术', '["三元材料","磷酸铁锂正极"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210003', 3, 2, NULL),
  ('SK210005', '负极材料技术', '["石墨负极","硅基负极"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210003', 3, 2, NULL),
  ('SK210006', '电解液配方开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210003', 3, 2, NULL),
  ('SK210007', '隔膜选型与应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210003', 3, 2, NULL),
  ('SK210008', '导电剂与粘结剂应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210003', 3, 2, NULL),
  ('SK210009', '电芯测试验证', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK209996', 2, 2, '["920000266"]'),
  ('SK210010', '电芯安全测试执行', '["挤压针刺测试"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210009', 3, 2, '["920000266"]'),
  ('SK210011', '倍率与循环性能测试', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210009', 3, 2, '["920000268"]'),
  ('SK210012', '高低温与储存性能测试', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210009', 3, 2, '["920000268"]'),
  ('SK210013', '快充循环后安全评估', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210009', 3, 2, '["920000266"]');

COMMIT;

-- BATCH: 行业 BOSS-125 动力电池 × 职能 电芯制造工程 | 2026-11-29 | 行业码: BOSS-125/GB-3841 | 编码区间 SK210014-SK210029 | 来源: 920000268 | 覆盖: 16 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210014', '电芯制造工程', '[]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210015', '前段制程工程', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210014', 2, 2, '["920000268"]'),
  ('SK210016', '匀浆工艺参数管理', '["搅拌工艺"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210015', 3, 2, '["920000268"]'),
  ('SK210017', '涂布面密度控制', '["涂布头管理"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210015', 3, 2, '["920000268"]'),
  ('SK210018', '辊压厚度与压实密度', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210015', 3, 2, '["920000268"]'),
  ('SK210019', '极片分切毛刺控制', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210015', 3, 2, '["920000268"]'),
  ('SK210020', '中后段制程工程', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210014', 2, 2, '["920000268"]'),
  ('SK210021', '卷绕与叠片精度控制', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210020', 3, 2, '["920000268"]'),
  ('SK210022', '装配短路率管控', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210020', 3, 2, '["920000268"]'),
  ('SK210023', '注液量与环境水分控制', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210020', 3, 2, '["920000268"]'),
  ('SK210024', '化成与分容工艺', '["化成曲线分析"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210020', 3, 2, '["920000268"]'),
  ('SK210025', '老化与自放电筛查', '["K值筛选"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210020', 3, 2, '["920000268"]'),
  ('SK210026', '电芯制程质量', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210014', 2, 2, '["920000268"]'),
  ('SK210027', '电芯良率与不良分析', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210026', 3, 2, '["920000268"]'),
  ('SK210028', '制程能力CPK管理', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210026', 3, 2, '["920000268"]'),
  ('SK210029', '锂电产线洁净度管理', '["干燥房管理"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK210026', 3, 2, '["920000268"]');

COMMIT;

-- BATCH: 行业 BOSS-125 动力电池 × 职能 电池Pack工程 | 2026-11-29 | 行业码: BOSS-125/GB-3841 | 编码区间 SK210030-SK210041 | 来源: 920000266 | 覆盖: 12 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210030', '电池Pack工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210031', 'Pack结构工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK210030', 2, 2, '["920000266"]'),
  ('SK210032', '电池包结构与强度设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK210031', 3, 2, '["920000266"]'),
  ('SK210033', '底部球击与抗冲击设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK210031', 3, 2, '["920000266"]'),
  ('SK210034', 'CTP与CTC集成设计', '["底盘一体化电池"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210031', 3, 2, NULL),
  ('SK210035', '箱体密封与防护等级', '["IP防护设计"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK210031', 3, 2, '["920000266"]'),
  ('SK210036', '熔断与继电器选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210031', 3, 2, NULL),
  ('SK210037', 'Pack热与电设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210030', 2, 2, NULL),
  ('SK210038', '液冷板流道设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210037', 3, 2, NULL),
  ('SK210039', '热扩散与隔热材料布置', '["气凝胶应用"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK210037', 3, 2, '["920000266"]'),
  ('SK210040', '高压采样线束设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210037', 3, 2, NULL),
  ('SK210041', '热失控报警策略', '["烟气不伤乘员要求"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210037', 3, 2, '["920000266"]');

COMMIT;

-- BATCH: 行业 BOSS-125 动力电池 × 职能 BMS与电池软件 | 2026-11-29 | 行业码: BOSS-125/GB-3841 | 编码区间 SK210042-SK210054 | 来源: 920000266,920000268 | 覆盖: 13 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210042', 'BMS与电池软件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210043', '状态估计算法', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210042', 2, 2, NULL),
  ('SK210044', '卡尔曼滤波SOC估算', '["扩展卡尔曼"]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210043', 3, 2, NULL),
  ('SK210045', '内阻与SOH联合估计', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210043', 3, 2, NULL),
  ('SK210046', '功率状态SOP估算', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210043', 3, 2, NULL),
  ('SK210047', '电池安全与诊断', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210042', 2, 2, '["920000266"]'),
  ('SK210048', '过充过放保护策略', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210047', 3, 2, '["920000266"]'),
  ('SK210049', '绝缘阻抗监测算法', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210047', 3, 2, NULL),
  ('SK210083', '充电插座CC信号诊断', '["充电口CC诊断"]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210047', 3, 2, NULL),
  ('SK210051', '云端电池诊断', '["电池大数据诊断"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210047', 3, 2, '["920000268"]'),
  ('SK210052', '电池标定与测试', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210042', 2, 2, '["920000268"]'),
  ('SK210053', 'BMS标定流程管理', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210052', 3, 2, '["920000268"]'),
  ('SK210054', 'HIL硬件在环测试', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210052', 3, 2, '["920000268"]');

COMMIT;

-- BATCH: 行业 BOSS-125 动力电池 × 职能 电池设备工程 | 2026-11-29 | 行业码: BOSS-125/GB-3841 | 编码区间 SK210055-SK210065 | 来源: 920000268 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210055', '电池设备工程', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210056', '锂电设备装调', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210055', 2, 2, '["920000268"]'),
  ('SK210057', '涂布机装调与维护', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210056', 3, 2, '["920000268"]'),
  ('SK210058', '辊压机精度调整', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210056', 3, 2, '["920000268"]'),
  ('SK210059', '卷绕叠片机调试', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210056', 3, 2, '["920000268"]'),
  ('SK210060', '激光焊接工艺参数', '["极耳焊接参数"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210056', 3, 2, '["920000268"]'),
  ('SK210061', '注液机与化成分容柜调试', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210056', 3, 2, '["920000268"]'),
  ('SK210062', '设备管理与改造', '[]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210055', 2, 2, '["920000268"]'),
  ('SK210063', '设备OEE与稼动率管理', '[]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210062', 3, 2, '["920000268"]'),
  ('SK210064', '设备技改与节拍提升', '[]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210062', 3, 2, '["920000268"]'),
  ('SK210065', '海外设备验收经验', '[]', 'EXPERIENCE', '{"scope": "电池设备工程相关岗位", "evidence_criteria": ["主导过整线设备FAT与SAT验收"], "auto_apply": false, "exclusions": ["仅单机点检"]}', '["生产/制造","研发/技术"]', 'MINED', 'SK210062', 3, 2, '["920000268"]');

COMMIT;

-- BATCH: 行业 BOSS-125 动力电池 × 职能 电池回收与梯次利用 | 2026-11-29 | 行业码: BOSS-125/GB-3841 | 编码区间 SK210066-SK210074 | 来源: 920000267 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210066', '电池回收与梯次利用', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210067', '回收检测与拆解', '[]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210066', 2, 2, '["920000267"]'),
  ('SK210068', '余能检测与残值评估', '[]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210067', 3, 2, '["920000267"]'),
  ('SK210069', '废旧电池包安全拆解', '[]', 'METHOD', NULL, '["生产/制造","研发/技术"]', 'MINED', 'SK210067', 3, 2, '["920000267"]'),
  ('SK210070', '梯次与再生利用', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'STANDARD', 'SK210066', 2, 2, '["920000267"]'),
  ('SK210071', '梯次电池重组技术', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'STANDARD', 'SK210070', 3, 2, '["920000267"]'),
  ('SK210072', '湿法冶金提取工艺', '["湿法回收"]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK210070', 3, 2, NULL),
  ('SK210073', '火法与修复工艺', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK210070', 3, 2, NULL),
  ('SK210074', '黑粉与碳酸锂回收', '[]', 'SKILL', NULL, '["生产/制造","研发/技术"]', 'LLM_GEN', 'SK210070', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-125 动力电池 × 职能 电池质量与认证 | 2026-11-29 | 行业码: BOSS-125/GB-3841 | 编码区间 SK210075-SK210082 | 来源: 920000266,920000268 | 覆盖: 8 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210075', '电池质量与认证', '[]', 'SKILL', NULL, '["质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210076', '电池质量管理', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210075', 2, 2, '["920000266"]'),
  ('SK210077', '电池安全法规符合性管理', '["新版国标切换"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210076', 3, 2, '["920000266"]'),
  ('SK210078', '电芯批次追溯管理', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210076', 3, 2, '["920000268"]'),
  ('SK210079', '市场失效分析与召回', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210076', 3, 2, '["920000268"]'),
  ('SK210080', '测试认证管理', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210075', 2, 2, '["920000266"]'),
  ('SK210081', '强检与型式试验管理', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210080', 3, 2, '["920000266"]'),
  ('SK210082', '海外认证管理', '["UL认证","UN38.3运输"]', 'METHOD', NULL, '["质量/工艺"]', 'LLM_GEN', 'SK210080', 3, 2, NULL);

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK209996 电芯设计与材料
-- [REVIEW] SK209997 电芯产品设计
-- [REVIEW] SK209998 电芯容量与内阻设计
-- [REVIEW] SK209999 极片与卷芯结构设计
-- [REVIEW] SK210000 电芯壳体与安全阀设计
-- [REVIEW] SK210001 方壳与软包电芯设计
-- [REVIEW] SK210002 大圆柱电芯设计
-- [REVIEW] SK210003 电池材料工程
-- [REVIEW] SK210004 正极材料技术
-- [REVIEW] SK210005 负极材料技术
-- [REVIEW] SK210006 电解液配方开发
-- [REVIEW] SK210007 隔膜选型与应用
-- [REVIEW] SK210008 导电剂与粘结剂应用
-- [REVIEW] SK210014 电芯制造工程
-- [REVIEW] SK210030 电池Pack工程
-- [REVIEW] SK210034 CTP与CTC集成设计
-- [REVIEW] SK210036 熔断与继电器选型
-- [REVIEW] SK210037 Pack热与电设计
-- [REVIEW] SK210038 液冷板流道设计
-- [REVIEW] SK210040 高压采样线束设计
-- [REVIEW] SK210042 BMS与电池软件
-- [REVIEW] SK210043 状态估计算法
-- [REVIEW] SK210044 卡尔曼滤波SOC估算
-- [REVIEW] SK210045 内阻与SOH联合估计
-- [REVIEW] SK210046 功率状态SOP估算
-- [REVIEW] SK210049 绝缘阻抗监测算法
-- [REVIEW] SK210083 充电插座CC信号诊断
-- [REVIEW] SK210055 电池设备工程
-- [REVIEW] SK210066 电池回收与梯次利用
-- [REVIEW] SK210072 湿法冶金提取工艺
-- [REVIEW] SK210073 火法与修复工艺
-- [REVIEW] SK210074 黑粉与碳酸锂回收
-- [REVIEW] SK210075 电池质量与认证
-- [REVIEW] SK210082 海外认证管理
