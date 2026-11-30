-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-106 新能源汽车 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-106/GB-36/GB-3612 | 职能格: 整车集成与性能研发、三电系统研发、整车热管理与轻量化、补能与充电工程、三电制造与产线导入、新能源汽车质量、直营销售与用户运营、售后与用户服务
-- 来源:
-- [920000254] GB 38031-2020 电动汽车用动力蓄电池安全要求 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=F15853431BDDCCEDD525298F719A9254
-- [920000255] GB/T 18487.1-2023 电动汽车传导充电系统 第1部分：通用要求 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=AEF144D5381E9FDBD265AFA5A87595A3
-- [920000256] GB/T 20234 充电接口系列标准 | 国家标准（国家标准全文公开系统检索页） | https://openstd.samr.gov.cn/bzgk/std/std_list_type?p.p2=20234
-- [920000257] GB/T 18386 电动汽车能量消耗量和续驶里程试验方法 | 国家标准 | https://i7.antpedia.com/standard/files/pdfs_ora/20211002/GB_T%2018386-2017.pdf
-- [920000258] 新能源汽车行业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 111 条新概念 | 缺口: 固态电池整车适配、兆瓦级超充站点级细则、出口认证细则留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-106 新能源汽车 × 职能 整车集成与性能研发 | 2026-11-29 | 行业码: BOSS-106/GB-36/GB-3612 | 编码区间 SK209621-SK209639 | 来源: 920000254,920000257 | 覆盖: 19 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209621', '整车集成与性能研发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209622', '整车目标定义与总布置', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209621', 2, 2, NULL),
  ('SK209623', '整车性能目标分解', '["整车指标分解"]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209622', 3, 2, NULL),
  ('SK209624', '续航与电耗目标管理', '[]', 'METHOD', NULL, '["研发/技术"]', 'STANDARD', 'SK209622', 3, 2, '["920000257"]'),
  ('SK209625', '人机工程与布置校核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209622', 3, 2, NULL),
  ('SK209626', '质量与轴荷分配设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209622', 3, 2, NULL),
  ('SK209627', '整车电性能与能量管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209621', 2, 2, NULL),
  ('SK209628', '整车能量流管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209627', 3, 2, NULL),
  ('SK209629', '低压电源与整车电气架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209627', 3, 2, NULL),
  ('SK209630', '高压架构设计', '["800V高压平台"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209627', 3, 2, NULL),
  ('SK209631', '整车绝缘配合设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209627', 3, 2, '["920000254"]'),
  ('SK209632', '整车性能集成试验', '[]', 'METHOD', NULL, '["研发/技术"]', 'STANDARD', 'SK209621', 2, 2, '["920000257"]'),
  ('SK209633', '续航试验规划与执行', '[]', 'METHOD', NULL, '["研发/技术"]', 'STANDARD', 'SK209632', 3, 2, '["920000257"]'),
  ('SK209634', '能量回收标定评价', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209632', 3, 2, NULL),
  ('SK209635', '整车EMC性能验证', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209632', 3, 2, NULL),
  ('SK209636', '整车预期功能安全评估', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209632', 3, 2, NULL),
  ('SK209637', '整车开发项目管理', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209621', 2, 2, NULL),
  ('SK209638', '整车开发流程管理', '["V字流程管理"]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209637', 3, 2, NULL),
  ('SK209639', '三电同步工程协调', '["SE同步工程"]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209637', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职能 三电系统研发 | 2026-11-29 | 行业码: BOSS-106/GB-36/GB-3612 | 编码区间 SK209640-SK209663 | 来源: 920000254,920000258 | 覆盖: 24 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209640', '三电系统研发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209641', '动力电池系统设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209640', 2, 2, '["920000254"]'),
  ('SK209642', '电池系统需求分解', '[]', 'METHOD', NULL, '["研发/技术"]', 'STANDARD', 'SK209641', 3, 2, '["920000254"]'),
  ('SK209643', '电芯选型与成组设计', '["成组设计"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209641', 3, 2, '["920000254"]'),
  ('SK209644', '电池包结构强度设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209641', 3, 2, '["920000254"]'),
  ('SK209645', 'CTP成组技术', '["无模组技术"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209641', 3, 2, NULL),
  ('SK209646', '电池系统热失控扩散防护', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK209641', 3, 2, '["920000254"]'),
  ('SK209647', 'SOH估算算法', '["健康状态估算"]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209641', 3, 2, NULL),
  ('SK209648', '电池系统开发经验', '[]', 'EXPERIENCE', '{"scope": "三电系统研发相关岗位", "evidence_criteria": ["主导过完整电池包系统开发并量产"], "auto_apply": false, "exclusions": ["仅参与单工序零部件设计"]}', '["研发/技术"]', 'MINED', 'SK209641', 3, 2, '["920000258"]'),
  ('SK209649', '驱动电机与减速器设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209640', 2, 2, NULL),
  ('SK209650', '车用电机电磁设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209649', 3, 2, NULL),
  ('SK209651', '电机冷却结构设计', '["油冷电机设计"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209649', 3, 2, NULL),
  ('SK209652', '减速器与传动轴系设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209649', 3, 2, NULL),
  ('SK209653', '电机效率MAP标定评估', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209649', 3, 2, NULL),
  ('SK209654', '电控与功率电子', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209640', 2, 2, NULL),
  ('SK209655', '电机控制器软硬件设计', '["MCU软硬件"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209654', 3, 2, NULL),
  ('SK209656', 'SiC功率器件应用', '["碳化硅应用"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209654', 3, 2, NULL),
  ('SK209657', '整车控制器VCU策略', '["VCU策略"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209654', 3, 2, NULL),
  ('SK209658', '扭矩分配与驱动策略', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209654', 3, 2, NULL),
  ('SK209659', '再生制动协调控制', '["能量回收控制策略"]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209654', 3, 2, NULL),
  ('SK209660', '三电集成与标定', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209640', 2, 2, NULL),
  ('SK209661', '三电系统匹配标定', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK209660', 3, 2, '["920000258"]'),
  ('SK209662', '整车OBD诊断策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209660', 3, 2, NULL),
  ('SK209663', '台架与实车联合调试', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK209660', 3, 2, '["920000258"]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职能 整车热管理与轻量化 | 2026-11-29 | 行业码: BOSS-106/GB-36/GB-3612 | 编码区间 SK209664-SK209677 | 来源:  | 覆盖: 14 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209664', '整车热管理与轻量化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209665', '整车热管理集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209664', 2, 2, NULL),
  ('SK209666', '热泵空调系统集成', '["热泵系统"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209665', 3, 2, NULL),
  ('SK209667', '电池冷却回路设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209665', 3, 2, NULL),
  ('SK209668', '整车热量分配策略', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209665', 3, 2, NULL),
  ('SK209669', '余热利用控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209665', 3, 2, NULL),
  ('SK209670', '轻量化工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209664', 2, 2, NULL),
  ('SK209671', '一体化压铸车身技术', '["大型压铸"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209670', 3, 2, NULL),
  ('SK209672', '铝合金车身连接工艺', '["铝点焊FDS"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209670', 3, 2, NULL),
  ('SK209673', '复合材料应用设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209670', 3, 2, NULL),
  ('SK209674', '仿真分析能力', '[]', 'TOOL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209664', 2, 2, NULL),
  ('SK209675', '整车CFD热仿真', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209674', 3, 2, NULL),
  ('SK209676', '碰撞仿真分析', '["碰撞CAE"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209674', 3, 2, NULL),
  ('SK209677', '疲劳耐久仿真', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK209674', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职能 补能与充电工程 | 2026-11-29 | 行业码: BOSS-106/GB-36/GB-3612 | 编码区间 SK209678-SK209688 | 来源: 920000255,920000256,920000258 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209678', '补能与充电工程', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209679', '车载充电系统', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'STANDARD', 'SK209678', 2, 2, '["920000255"]'),
  ('SK209680', '车载充电机OBC开发', '["OBC开发"]', 'SKILL', NULL, '["研发/技术","运营"]', 'STANDARD', 'SK209679', 3, 2, '["920000255"]'),
  ('SK209681', 'DCDC变换器开发', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK209679', 3, 2, NULL),
  ('SK209682', '充电接口与导引电路', '["CP信号调检"]', 'SKILL', NULL, '["研发/技术","运营"]', 'STANDARD', 'SK209679', 3, 2, '["920000256"]'),
  ('SK209683', '大功率快充技术', '["超充技术"]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK209679', 3, 2, NULL),
  ('SK209684', '换电与补能体系', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK209678', 2, 2, NULL),
  ('SK209685', '换电机构设计', '[]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK209684', 3, 2, NULL),
  ('SK209686', '补能网络规划', '[]', 'METHOD', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK209684', 3, 2, NULL),
  ('SK209687', '车网互动V2G', '["V2G技术"]', 'SKILL', NULL, '["研发/技术","运营"]', 'LLM_GEN', 'SK209684', 3, 2, NULL),
  ('SK209688', '家充装维服务管理', '[]', 'METHOD', NULL, '["研发/技术","运营"]', 'MINED', 'SK209684', 3, 2, '["920000258"]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职能 三电制造与产线导入 | 2026-11-29 | 行业码: BOSS-106/GB-36/GB-3612 | 编码区间 SK209689-SK209696 | 来源: 920000254,920000258 | 覆盖: 8 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209689', '三电制造与产线导入', '[]', 'SKILL', NULL, '["生产/制造","质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209690', '新能源产线导入', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK209689', 2, 2, '["920000254"]'),
  ('SK209691', '三电产线规划设计', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK209690', 3, 2, '["920000258"]'),
  ('SK209692', '试生产与爬坡管理', '["SOP爬坡"]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK209690', 3, 2, '["920000258"]'),
  ('SK209693', '电检与下线标定', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'MINED', 'SK209690', 3, 2, '["920000258"]'),
  ('SK209694', '高压制造安全', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'STANDARD', 'SK209689', 2, 2, '["920000254"]'),
  ('SK209695', '高压件装配防护', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'STANDARD', 'SK209694', 3, 2, '["920000254"]'),
  ('SK209696', '高压绝缘耐压产线测试', '[]', 'METHOD', NULL, '["生产/制造","质量/工艺"]', 'STANDARD', 'SK209694', 3, 2, '["920000254"]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职能 新能源汽车质量 | 2026-11-29 | 行业码: BOSS-106/GB-36/GB-3612 | 编码区间 SK209697-SK209705 | 来源: 920000254,920000258 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209697', '新能源汽车质量', '[]', 'SKILL', NULL, '["质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209698', '三电质量管理', '[]', 'METHOD', NULL, '["质量/工艺"]', 'STANDARD', 'SK209697', 2, 2, '["920000254"]'),
  ('SK209699', '电池安全法规符合性审核', '[]', 'METHOD', NULL, '["质量/工艺"]', 'STANDARD', 'SK209698', 3, 2, '["920000254"]'),
  ('SK209700', '三电售后质量闭环', '["市场质量分析"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209698', 3, 2, '["920000258"]'),
  ('SK209701', '软件版本质量门禁', '[]', 'METHOD', NULL, '["质量/工艺"]', 'LLM_GEN', 'SK209698', 3, 2, NULL),
  ('SK209702', '电检数据质量分析', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209698', 3, 2, '["920000258"]'),
  ('SK209703', '整车AUDIT评审', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209697', 2, 2, '["920000254"]'),
  ('SK209704', '整车静态评审', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209703', 3, 2, '["920000258"]'),
  ('SK209705', '整车动态评审', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK209703', 3, 2, '["920000258"]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职能 直营销售与用户运营 | 2026-11-29 | 行业码: BOSS-106/GB-36/GB-3612 | 编码区间 SK209706-SK209719 | 来源: 920000258 | 覆盖: 14 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209706', '直营销售与用户运营', '[]', 'SKILL', NULL, '["销售","运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209707', '直营渠道运营', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209706', 2, 2, '["920000258"]'),
  ('SK209708', '直营门店运营管理', '["门店运营"]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209707', 3, 2, '["920000258"]'),
  ('SK209709', '订单与交付管理', '["交付流程管理"]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209707', 3, 2, '["920000258"]'),
  ('SK209710', '商超店拓展', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209707', 3, 2, '["920000258"]'),
  ('SK209711', '用户运营与私域', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209706', 2, 2, '["920000258"]'),
  ('SK209712', '车主社群运营', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209711', 3, 2, '["920000258"]'),
  ('SK209713', '用户权益设计', '["充电权益"]', 'METHOD', NULL, '["销售","运营"]', 'LLM_GEN', 'SK209711', 3, 2, NULL),
  ('SK209714', 'NPS与口碑管理', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209711', 3, 2, '["920000258"]'),
  ('SK209715', '私域转化运营', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209711', 3, 2, '["920000258"]'),
  ('SK209716', '新能源销售技巧', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209706', 2, 2, '["920000258"]'),
  ('SK209717', '电车卖点讲解', '["三电卖点话术"]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209716', 3, 2, '["920000258"]'),
  ('SK209718', '对比竞品话术', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209716', 3, 2, '["920000258"]'),
  ('SK209719', '置换与金融方案推介', '[]', 'METHOD', NULL, '["销售","运营"]', 'MINED', 'SK209716', 3, 2, '["920000258"]');

COMMIT;

-- BATCH: 行业 BOSS-106 新能源汽车 × 职能 售后与用户服务 | 2026-11-29 | 行业码: BOSS-106/GB-36/GB-3612 | 编码区间 SK209720-SK209731 | 来源: 920000254,920000258 | 覆盖: 12 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK209720', '售后与用户服务', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK209721', '三电售后技术', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'STANDARD', 'SK209720', 2, 2, '["920000254"]'),
  ('SK209722', '整车高压系统诊断', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'STANDARD', 'SK209721', 3, 2, '["920000254"]'),
  ('SK209723', '电池售后检测评估', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'STANDARD', 'SK209721', 3, 2, '["920000254"]'),
  ('SK209724', '电驱售后维修', '[]', 'SKILL', NULL, '["客户成功/售后"]', 'MINED', 'SK209721', 3, 2, '["920000258"]'),
  ('SK209725', 'OTA远程诊断支持', '[]', 'METHOD', NULL, '["客户成功/售后"]', 'LLM_GEN', 'SK209721', 3, 2, NULL),
  ('SK209726', '服务运营', '[]', 'METHOD', NULL, '["客户成功/售后"]', 'MINED', 'SK209720', 2, 2, '["920000254"]'),
  ('SK209727', '道路救援调度', '[]', 'METHOD', NULL, '["客户成功/售后"]', 'MINED', 'SK209726', 3, 2, '["920000258"]'),
  ('SK209728', '服务门店管理', '[]', 'METHOD', NULL, '["客户成功/售后"]', 'MINED', 'SK209726', 3, 2, '["920000258"]'),
  ('SK209729', '保修与索赔处理', '[]', 'METHOD', NULL, '["客户成功/售后"]', 'MINED', 'SK209726', 3, 2, '["920000258"]'),
  ('SK209730', '三电维修实操经验', '[]', 'EXPERIENCE', '{"scope": "售后与用户服务相关岗位", "evidence_criteria": ["具有可复盘的独立实践案例或项目成果"], "auto_apply": false, "exclusions": ["仅理论认知或辅助参与"]}', '["客户成功/售后"]', 'MINED', 'SK209720', 2, 2, '["920000254"]'),
  ('SK209731', '新能源汽车维修经验', '[]', 'EXPERIENCE', '{"scope": "售后与用户服务相关岗位", "evidence_criteria": ["独立完成三电系统故障诊断与维修案例"], "auto_apply": false, "exclusions": ["仅燃油车维修经验"]}', '["客户成功/售后"]', 'MINED', 'SK209730', 3, 2, '["920000258"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK209621 整车集成与性能研发
-- [REVIEW] SK209622 整车目标定义与总布置
-- [REVIEW] SK209623 整车性能目标分解
-- [REVIEW] SK209625 人机工程与布置校核
-- [REVIEW] SK209626 质量与轴荷分配设计
-- [REVIEW] SK209627 整车电性能与能量管理
-- [REVIEW] SK209628 整车能量流管理
-- [REVIEW] SK209629 低压电源与整车电气架构
-- [REVIEW] SK209630 高压架构设计
-- [REVIEW] SK209634 能量回收标定评价
-- [REVIEW] SK209635 整车EMC性能验证
-- [REVIEW] SK209636 整车预期功能安全评估
-- [REVIEW] SK209637 整车开发项目管理
-- [REVIEW] SK209638 整车开发流程管理
-- [REVIEW] SK209639 三电同步工程协调
-- [REVIEW] SK209640 三电系统研发
-- [REVIEW] SK209645 CTP成组技术
-- [REVIEW] SK209647 SOH估算算法
-- [REVIEW] SK209649 驱动电机与减速器设计
-- [REVIEW] SK209650 车用电机电磁设计
-- [REVIEW] SK209651 电机冷却结构设计
-- [REVIEW] SK209652 减速器与传动轴系设计
-- [REVIEW] SK209653 电机效率MAP标定评估
-- [REVIEW] SK209654 电控与功率电子
-- [REVIEW] SK209655 电机控制器软硬件设计
-- [REVIEW] SK209656 SiC功率器件应用
-- [REVIEW] SK209657 整车控制器VCU策略
-- [REVIEW] SK209658 扭矩分配与驱动策略
-- [REVIEW] SK209659 再生制动协调控制
-- [REVIEW] SK209660 三电集成与标定
-- [REVIEW] SK209662 整车OBD诊断策略
-- [REVIEW] SK209664 整车热管理与轻量化
-- [REVIEW] SK209665 整车热管理集成
-- [REVIEW] SK209666 热泵空调系统集成
-- [REVIEW] SK209667 电池冷却回路设计
-- [REVIEW] SK209668 整车热量分配策略
-- [REVIEW] SK209669 余热利用控制
-- [REVIEW] SK209670 轻量化工程
-- [REVIEW] SK209671 一体化压铸车身技术
-- [REVIEW] SK209672 铝合金车身连接工艺
-- [REVIEW] SK209673 复合材料应用设计
-- [REVIEW] SK209674 仿真分析能力
-- [REVIEW] SK209675 整车CFD热仿真
-- [REVIEW] SK209676 碰撞仿真分析
-- [REVIEW] SK209677 疲劳耐久仿真
-- [REVIEW] SK209678 补能与充电工程
-- [REVIEW] SK209681 DCDC变换器开发
-- [REVIEW] SK209683 大功率快充技术
-- [REVIEW] SK209684 换电与补能体系
-- [REVIEW] SK209685 换电机构设计
-- [REVIEW] SK209686 补能网络规划
-- [REVIEW] SK209687 车网互动V2G
-- [REVIEW] SK209689 三电制造与产线导入
-- [REVIEW] SK209697 新能源汽车质量
-- [REVIEW] SK209701 软件版本质量门禁
-- [REVIEW] SK209706 直营销售与用户运营
-- [REVIEW] SK209713 用户权益设计
-- [REVIEW] SK209720 售后与用户服务
-- [REVIEW] SK209725 OTA远程诊断支持
