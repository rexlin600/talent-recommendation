-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-124 储能 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-124/GB-3821/GB-384 | 职能格: 储能系统集成、储能电气与PCS、储能热管理与消防、储能项目开发与商务、储能施工与调试、储能运维与交易、新兴储能技术
-- 来源:
-- [920000273] GB/T 36276-2023 电力储能用锂离子电池 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=866D1F702E193B6EAE5BA96D516D07B0
-- [920000274] GB/T 36547-2024 电化学储能电站接入电网技术规定 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=CB74C96A65064FE060BBB544E57BAE1C
-- [920000275] 储能行业公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 67 条新概念 | 缺口: 长时储能与液流电池工程化、虚拟电厂聚合运营细则留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-124 储能 × 职能 储能系统集成 | 2026-11-29 | 行业码: BOSS-124/GB-3821/GB-384 | 编码区间 SK210161-SK210171 | 来源: 920000273,920000275 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210161', '储能系统集成', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210162', '系统集成设计', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK210161', 2, 2, '["920000273"]'),
  ('SK210163', '储能集装箱总体设计', '["舱体布局"]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK210162', 3, 2, '["920000273"]'),
  ('SK210164', '电池簇与架体设计', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK210162', 3, 2, '["920000273"]'),
  ('SK210165', '高压箱与直流汇流设计', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', 'SK210162', 3, 2, NULL),
  ('SK210166', '储能连接器与线束选型', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210162', 3, 2, '["920000275"]'),
  ('SK210167', '系统防护等级设计', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK210162', 3, 2, '["920000273"]'),
  ('SK210168', '储能电池选型验证', '[]', 'METHOD', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210161', 2, 2, '["920000273"]'),
  ('SK210169', '储能电芯选型测试', '["循环寿命评估"]', 'METHOD', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210168', 3, 2, '["920000273"]'),
  ('SK210170', '簇级一致性管理', '["簇间均衡"]', 'METHOD', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', 'SK210168', 3, 2, NULL),
  ('SK210171', '储能电池到货验收', '[]', 'METHOD', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210168', 3, 2, '["920000275"]');

COMMIT;

-- BATCH: 行业 BOSS-124 储能 × 职能 储能电气与PCS | 2026-11-29 | 行业码: BOSS-124/GB-3821/GB-384 | 编码区间 SK210172-SK210181 | 来源: 920000274,920000275 | 覆盖: 10 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210172', '储能电气与PCS', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210173', '储能变流器PCS', '[]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK210172', 2, 2, '["920000274"]'),
  ('SK210174', 'PCS并网控制', '["恒功率充放电"]', 'SKILL', NULL, '["研发/技术"]', 'STANDARD', 'SK210173', 3, 2, '["920000274"]'),
  ('SK210175', '一次调频与惯量响应', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210173', 3, 2, '["920000274"]'),
  ('SK210176', '故障穿越能力调试', '["高低穿测试"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210173', 3, 2, '["920000274"]'),
  ('SK210177', '离网与黑启动功能', '["构网型控制"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210173', 3, 2, NULL),
  ('SK210178', 'EMS能量管理', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210172', 2, 2, NULL),
  ('SK210179', 'EMS调度策略开发', '["削峰填谷策略"]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210178', 3, 2, NULL),
  ('SK210180', 'AGC AVC指令执行', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210178', 3, 2, '["920000274"]'),
  ('SK210181', '储能监控后台', '["SCADA储能"]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210178', 3, 2, '["920000275"]');

COMMIT;

-- BATCH: 行业 BOSS-124 储能 × 职能 储能热管理与消防 | 2026-11-29 | 行业码: BOSS-124/GB-3821/GB-384 | 编码区间 SK210182-SK210190 | 来源: 920000273,920000275 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210182', '储能热管理与消防', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210183', '液冷温控系统', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210182', 2, 2, '["920000275"]'),
  ('SK210184', '储能液冷机组配置', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210183', 3, 2, '["920000275"]'),
  ('SK210185', '簇级温差控制策略', '[]', 'METHOD', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', 'SK210183', 3, 2, NULL),
  ('SK210186', '凝露与保温防护', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210183', 3, 2, '["920000275"]'),
  ('SK210187', '储能消防与安全', '[]', 'METHOD', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210182', 2, 2, '["920000273"]'),
  ('SK210188', '可燃气体探测联动', '["H2 CO探测"]', 'METHOD', NULL, '["研发/技术","生产/制造"]', 'MINED', 'SK210187', 3, 2, '["920000273"]'),
  ('SK210189', '全氟己酮与水消防配置', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'LLM_GEN', 'SK210187', 3, 2, NULL),
  ('SK210190', '防爆泄压设计', '[]', 'SKILL', NULL, '["研发/技术","生产/制造"]', 'STANDARD', 'SK210187', 3, 2, '["920000273"]');

COMMIT;

-- BATCH: 行业 BOSS-124 储能 × 职能 储能项目开发与商务 | 2026-11-29 | 行业码: BOSS-124/GB-3821/GB-384 | 编码区间 SK210191-SK210199 | 来源: 920000274,920000275 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210191', '储能项目开发与商务', '[]', 'SKILL', NULL, '["项目管理","销售"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210192', '项目开发与并网', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210191', 2, 2, '["920000274"]'),
  ('SK210193', '储能备案与并网手续', '["并网手续办理"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210192', 3, 2, '["920000275"]'),
  ('SK210194', '接入电网方案审查', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210192', 3, 2, '["920000274"]'),
  ('SK210195', '商务与收益模型', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210191', 2, 2, '["920000275"]'),
  ('SK210196', '独立储能收益测算', '["容量租赁"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210195', 3, 2, '["920000275"]'),
  ('SK210197', '峰谷价差套利模型', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK210195', 3, 2, NULL),
  ('SK210198', '储能电站投标管理', '["投标文件编制"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210195', 3, 2, '["920000275"]'),
  ('SK210199', '合同能源管理', '["EMC模式"]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK210195', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-124 储能 × 职能 储能施工与调试 | 2026-11-29 | 行业码: BOSS-124/GB-3821/GB-384 | 编码区间 SK210200-SK210210 | 来源: 920000274,920000275 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210200', '储能施工与调试', '[]', 'SKILL', NULL, '["生产/制造","项目管理"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210201', '储能电站施工', '[]', 'SKILL', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK210200', 2, 2, '["920000275"]'),
  ('SK210202', '电池舱吊装就位', '[]', 'SKILL', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK210201', 3, 2, '["920000275"]'),
  ('SK210203', '直流侧电缆敷设接线', '[]', 'SKILL', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK210201', 3, 2, '["920000275"]'),
  ('SK210204', 'PCS与箱变安装调试', '[]', 'SKILL', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK210201', 3, 2, '["920000275"]'),
  ('SK210205', '储能站接地与防雷施工', '[]', 'SKILL', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK210201', 3, 2, '["920000275"]'),
  ('SK210206', '系统联调与投运', '[]', 'METHOD', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK210200', 2, 2, '["920000274"]'),
  ('SK210207', '充放电联合调试', '["满充满放试验"]', 'METHOD', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK210206', 3, 2, '["920000274"]'),
  ('SK210208', '能量效率标定', '["系统效率RTE"]', 'METHOD', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK210206', 3, 2, '["920000274"]'),
  ('SK210209', '涉网性能联调', '[]', 'METHOD', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK210206', 3, 2, '["920000274"]'),
  ('SK210210', '储能站投产移交', '["240小时试运行"]', 'METHOD', NULL, '["生产/制造","项目管理"]', 'MINED', 'SK210206', 3, 2, '["920000275"]');

COMMIT;

-- BATCH: 行业 BOSS-124 储能 × 职能 储能运维与交易 | 2026-11-29 | 行业码: BOSS-124/GB-3821/GB-384 | 编码区间 SK210211-SK210221 | 来源: 920000275 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210211', '储能运维与交易', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210212', '储能站运行', '[]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210211', 2, 2, '["920000275"]'),
  ('SK210213', '储能充放电计划执行', '["充放电计划"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210212', 3, 2, '["920000275"]'),
  ('SK210214', '电池健康度跟踪', '["SOH跟踪"]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210212', 3, 2, NULL),
  ('SK210215', '告警与缺陷闭环', '[]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210212', 3, 2, '["920000275"]'),
  ('SK210216', '辅机与温控维护', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK210212', 3, 2, '["920000275"]'),
  ('SK210217', '电力市场交易', '[]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210211', 2, 2, NULL),
  ('SK210218', '现货市场充放电策略', '["价差策略"]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210217', 3, 2, NULL),
  ('SK210219', '辅助服务申报', '["调峰调频交易"]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210217', 3, 2, NULL),
  ('SK210220', '需求响应参与', '[]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210217', 3, 2, NULL),
  ('SK210221', '虚拟电厂聚合', '[]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210217', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-124 储能 × 职能 新兴储能技术 | 2026-11-29 | 行业码: BOSS-124/GB-3821/GB-384 | 编码区间 SK210222-SK210227 | 来源:  | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210222', '新兴储能技术', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210223', '非锂储能技术', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210222', 2, 2, NULL),
  ('SK210224', '全钒液流电池系统', '["液流电池"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210223', 3, 2, NULL),
  ('SK210225', '压缩空气储能', '["压缩空气"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210223', 3, 2, NULL),
  ('SK210226', '飞轮储能应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210223', 3, 2, NULL),
  ('SK210227', '钠离子电池储能', '["钠电"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210223', 3, 2, NULL);

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK210161 储能系统集成
-- [REVIEW] SK210165 高压箱与直流汇流设计
-- [REVIEW] SK210170 簇级一致性管理
-- [REVIEW] SK210172 储能电气与PCS
-- [REVIEW] SK210177 离网与黑启动功能
-- [REVIEW] SK210178 EMS能量管理
-- [REVIEW] SK210179 EMS调度策略开发
-- [REVIEW] SK210182 储能热管理与消防
-- [REVIEW] SK210185 簇级温差控制策略
-- [REVIEW] SK210189 全氟己酮与水消防配置
-- [REVIEW] SK210191 储能项目开发与商务
-- [REVIEW] SK210197 峰谷价差套利模型
-- [REVIEW] SK210199 合同能源管理
-- [REVIEW] SK210200 储能施工与调试
-- [REVIEW] SK210211 储能运维与交易
-- [REVIEW] SK210214 电池健康度跟踪
-- [REVIEW] SK210217 电力市场交易
-- [REVIEW] SK210218 现货市场充放电策略
-- [REVIEW] SK210219 辅助服务申报
-- [REVIEW] SK210220 需求响应参与
-- [REVIEW] SK210221 虚拟电厂聚合
-- [REVIEW] SK210222 新兴储能技术
-- [REVIEW] SK210223 非锂储能技术
-- [REVIEW] SK210224 全钒液流电池系统
-- [REVIEW] SK210225 压缩空气储能
-- [REVIEW] SK210226 飞轮储能应用
-- [REVIEW] SK210227 钠离子电池储能
