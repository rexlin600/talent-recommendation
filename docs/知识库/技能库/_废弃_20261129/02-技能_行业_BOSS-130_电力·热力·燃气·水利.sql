-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-130 电力·热力·燃气·水利 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-130/GB-44/GB-45/GB-76 | 职能格: 发电运行、输变电运维、配电与用电营销、燃气场站与输配、热力供热、水务水利运营、电力建设与交易
-- 来源:
-- [920000285] 电力热力燃气水利公开招聘岗位JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 54 条新概念 | 缺口: 核电运行、特高压细节留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-130 电力·热力·燃气·水利 × 职能 发电运行 | 2026-11-29 | 行业码: BOSS-130/GB-44/GB-45/GB-76 | 编码区间 SK210676-SK210685 | 来源: 920000285 | 覆盖: 10 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210676', '电力公用发电运行', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210677', '机组运行操作', '[]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210676', 2, 2, '["920000285"]'),
  ('SK210678', '集控监盘与参数调整', '["监盘"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210677', 3, 2, '["920000285"]'),
  ('SK210679', '机组启停操作', '["冷态开机"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210677', 3, 2, '["920000285"]'),
  ('SK210680', '汽轮机运行监视', '["振动监视"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210677', 3, 2, '["920000285"]'),
  ('SK210681', '辅机与阀门操作', '["联动试验"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210677', 3, 2, '["920000285"]'),
  ('SK210682', '电力公用运行管理', '[]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210676', 2, 2, NULL),
  ('SK210683', '交接班与运行日志', '["运行台账"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210682', 3, 2, '["920000285"]'),
  ('SK210684', '事故预案与演练', '["反事故演习"]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210682', 3, 2, NULL),
  ('SK210685', '值长调度指挥', '["调度指令"]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210682', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-130 电力·热力·燃气·水利 × 职能 输变电运维 | 2026-11-29 | 行业码: BOSS-130/GB-44/GB-45/GB-76 | 编码区间 SK210686-SK210694 | 来源: 920000285 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210686', '输变电运维', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210687', '电力公用变电运维', '[]', 'METHOD', NULL, '["运营","研发/技术"]', 'MINED', 'SK210686', 2, 2, '["920000285"]'),
  ('SK210688', '变电站设备维护', '["设备清扫"]', 'METHOD', NULL, '["运营","研发/技术"]', 'MINED', 'SK210687', 3, 2, '["920000285"]'),
  ('SK210689', '保护与试验', '[]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210686', 2, 2, '["920000285"]'),
  ('SK210690', '继电保护校验', '["保护定值"]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210689', 3, 2, '["920000285"]'),
  ('SK210691', '高压试验作业', '["耐压试验"]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210689', 3, 2, '["920000285"]'),
  ('SK210692', '二次回路查线', '["回路图识读"]', 'SKILL', NULL, '["运营","研发/技术"]', 'MINED', 'SK210689', 3, 2, '["920000285"]'),
  ('SK210693', '线路运维', '[]', 'METHOD', NULL, '["运营","研发/技术"]', 'MINED', 'SK210686', 2, 2, '["920000285"]'),
  ('SK210694', '线路缺陷消除', '["带电作业"]', 'METHOD', NULL, '["运营","研发/技术"]', 'MINED', 'SK210693', 3, 2, '["920000285"]');

COMMIT;

-- BATCH: 行业 BOSS-130 电力·热力·燃气·水利 × 职能 配电与用电营销 | 2026-11-29 | 行业码: BOSS-130/GB-44/GB-45/GB-76 | 编码区间 SK210695-SK210702 | 来源: 920000285 | 覆盖: 8 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210695', '配电与用电营销', '[]', 'SKILL', NULL, '["运营","销售"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210696', '用电服务', '[]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK210695', 2, 2, '["920000285"]'),
  ('SK210697', '业扩报装流程', '["供电方案"]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK210696', 3, 2, '["920000285"]'),
  ('SK210698', '台区线损治理', '["同期线损"]', 'METHOD', NULL, '["运营","销售"]', 'LLM_GEN', 'SK210696', 3, 2, NULL),
  ('SK210699', '配网运维抢修', '[]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK210695', 2, 2, '["920000285"]'),
  ('SK210700', '配电抢修指挥', '["故障研判"]', 'METHOD', NULL, '["运营","销售"]', 'MINED', 'SK210699', 3, 2, '["920000285"]'),
  ('SK210701', '配网不停电作业', '["旁路作业"]', 'SKILL', NULL, '["运营","销售"]', 'LLM_GEN', 'SK210699', 3, 2, NULL),
  ('SK210702', '柱上设备操作维护', '["柱上开关"]', 'SKILL', NULL, '["运营","销售"]', 'MINED', 'SK210699', 3, 2, '["920000285"]');

COMMIT;

-- BATCH: 行业 BOSS-130 电力·热力·燃气·水利 × 职能 燃气场站与输配 | 2026-11-29 | 行业码: BOSS-130/GB-44/GB-45/GB-76 | 编码区间 SK210703-SK210709 | 来源: 920000285 | 覆盖: 7 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210703', '燃气场站与输配', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210704', '电力公用燃气场站运行', '[]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210703', 2, 2, '["920000285"]'),
  ('SK210705', '燃气场站运行巡检', '["门站运行"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210704', 3, 2, '["920000285"]'),
  ('SK210706', '调压设备维护', '["调压器"]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK210704', 3, 2, '["920000285"]'),
  ('SK210707', '管网与用户服务', '[]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210703', 2, 2, '["920000285"]'),
  ('SK210708', '燃气置换与带气碰接', '["停气作业"]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210707', 3, 2, NULL),
  ('SK210709', '燃气抢修处置', '["泄漏处置"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210707', 3, 2, '["920000285"]');

COMMIT;

-- BATCH: 行业 BOSS-130 电力·热力·燃气·水利 × 职能 热力供热 | 2026-11-29 | 行业码: BOSS-130/GB-44/GB-45/GB-76 | 编码区间 SK210710-SK210716 | 来源: 920000285 | 覆盖: 7 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210710', '热力供热', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210711', '供热运行', '[]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210710', 2, 2, '["920000285"]'),
  ('SK210712', '换热站运行调节', '["二次网调节"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210711', 3, 2, '["920000285"]'),
  ('SK210713', '热网平衡与水力调节', '["水力平衡"]', 'METHOD', NULL, '["运营"]', 'LLM_GEN', 'SK210711', 3, 2, NULL),
  ('SK210714', '供热锅炉运行', '["热水锅炉"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210711', 3, 2, '["920000285"]'),
  ('SK210715', '供热抢修与漏水处置', '["跑冒滴漏"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210711', 3, 2, '["920000285"]'),
  ('SK210716', '供热收费与稽核', '["报停管理"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210711', 3, 2, '["920000285"]');

COMMIT;

-- BATCH: 行业 BOSS-130 电力·热力·燃气·水利 × 职能 水务水利运营 | 2026-11-29 | 行业码: BOSS-130/GB-44/GB-45/GB-76 | 编码区间 SK210717-SK210722 | 来源: 920000285 | 覆盖: 6 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210717', '水务水利运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210718', '供水运营', '[]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210717', 2, 2, '["920000285"]'),
  ('SK210719', '水厂制水运行', '["加药消毒"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210718', 3, 2, '["920000285"]'),
  ('SK210720', '供水管网检漏', '["听漏"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210718', 3, 2, '["920000285"]'),
  ('SK210721', '泵站运行维护', '["水泵机组"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210718', 3, 2, '["920000285"]'),
  ('SK210722', '排水管网养护', '["清淤疏通"]', 'METHOD', NULL, '["运营"]', 'MINED', 'SK210718', 3, 2, '["920000285"]');

COMMIT;

-- BATCH: 行业 BOSS-130 电力·热力·燃气·水利 × 职能 电力建设与交易 | 2026-11-29 | 行业码: BOSS-130/GB-44/GB-45/GB-76 | 编码区间 SK210723-SK210729 | 来源: 920000285 | 覆盖: 7 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210723', '电力建设与交易', '[]', 'SKILL', NULL, '["项目管理","销售"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210724', '建设与调试', '[]', 'SKILL', NULL, '["项目管理","销售"]', 'MINED', 'SK210723', 2, 2, '["920000285"]'),
  ('SK210725', '电气安装与调试', '["一次设备安装"]', 'SKILL', NULL, '["项目管理","销售"]', 'MINED', 'SK210724', 3, 2, '["920000285"]'),
  ('SK210726', '启动验收与送电', '["启动送电"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210724', 3, 2, '["920000285"]'),
  ('SK210727', '调度与交易', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK210723', 2, 2, NULL),
  ('SK210728', '电网调度指令执行', '["调度自动化"]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK210727', 3, 2, NULL),
  ('SK210729', '电力交易与售电套餐', '["现货报价"]', 'METHOD', NULL, '["项目管理","销售"]', 'LLM_GEN', 'SK210727', 3, 2, NULL);

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK210676 电力公用发电运行
-- [REVIEW] SK210682 电力公用运行管理
-- [REVIEW] SK210684 事故预案与演练
-- [REVIEW] SK210685 值长调度指挥
-- [REVIEW] SK210686 输变电运维
-- [REVIEW] SK210695 配电与用电营销
-- [REVIEW] SK210698 台区线损治理
-- [REVIEW] SK210701 配网不停电作业
-- [REVIEW] SK210703 燃气场站与输配
-- [REVIEW] SK210708 燃气置换与带气碰接
-- [REVIEW] SK210710 热力供热
-- [REVIEW] SK210713 热网平衡与水力调节
-- [REVIEW] SK210717 水务水利运营
-- [REVIEW] SK210723 电力建设与交易
-- [REVIEW] SK210727 调度与交易
-- [REVIEW] SK210728 电网调度指令执行
-- [REVIEW] SK210729 电力交易与售电套餐
