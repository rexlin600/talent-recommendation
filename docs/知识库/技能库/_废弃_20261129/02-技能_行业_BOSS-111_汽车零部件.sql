-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- ============================================================
-- 行业 BOSS-111 汽车零部件 行业技能树 | 2026-11-29 | Agent G2
-- 行业码: BOSS-111/GB-3670 | 职能格: 零部件设计开发、汽车电子部件、成型与机加工制造、零部件试验验证、零部件质量管理、精益生产与现场、OEM配套与项目交付
-- 来源:
-- [920000276] IATF 16949 汽车行业质量管理体系标准 | 国际汽车工作组 IATF | https://www.iatfglobaloversight.org/
-- [920000277] GB 7258-2017 机动车运行安全技术条件 | 国家标准（国家标准全文公开系统） | https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=06A0C376A0CA7B14E93106194C99730F
-- [920000278] 汽车零部件岗位公开招聘JD抽样（2025-2026） | 招聘平台公开信息 | https://www.zhipin.com/
-- 覆盖: 共 77 条新概念 | 缺口: 模具设计细节、软件部件ASIL开发细节留待后续批次
-- ============================================================
-- BATCH: 行业 BOSS-111 汽车零部件 × 职能 零部件设计开发 | 2026-11-29 | 行业码: BOSS-111/GB-3670 | 编码区间 SK210228-SK210239 | 来源: 920000278 | 覆盖: 12 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210228', '零部件设计开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210229', '设计开发流程', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210228', 2, 2, NULL),
  ('SK210230', 'DFMEA设计失效分析', '["设计FMEA"]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210229', 3, 2, NULL),
  ('SK210231', 'DVP试验验证计划', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210229', 3, 2, '["920000278"]'),
  ('SK210232', '零部件图纸与公差设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210229', 3, 2, '["920000278"]'),
  ('SK210233', '材料选型与替代评估', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210229', 3, 2, '["920000278"]'),
  ('SK210234', 'BOM与配置管理', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210229', 3, 2, '["920000278"]'),
  ('SK210235', '零部件结构开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210228', 2, 2, '["920000278"]'),
  ('SK210236', '塑料件与卡扣结构设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210235', 3, 2, '["920000278"]'),
  ('SK210237', '金属冲压件结构设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210235', 3, 2, '["920000278"]'),
  ('SK210238', '橡胶减震件设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210235', 3, 2, NULL),
  ('SK210239', '轴承与衬套选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210235', 3, 2, NULL);

COMMIT;

-- BATCH: 行业 BOSS-111 汽车零部件 × 职能 汽车电子部件 | 2026-11-29 | 行业码: BOSS-111/GB-3670 | 编码区间 SK210240-SK210254 | 来源: 920000278 | 覆盖: 15 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210240', '汽车电子部件', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210241', 'ECU与嵌入式开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210240', 2, 2, '["920000278"]'),
  ('SK210242', '车规MCU嵌入式开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210241', 3, 2, '["920000278"]'),
  ('SK210243', '底层驱动与AUTOSAR适配', '["AUTOSAR"]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210241', 3, 2, NULL),
  ('SK210244', '控制算法嵌入式实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210241', 3, 2, NULL),
  ('SK210245', 'ECU硬件原理设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK210241', 3, 2, '["920000278"]'),
  ('SK210246', '传感器与执行器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210240', 2, 2, NULL),
  ('SK210247', '压力温度传感器设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210246', 3, 2, NULL),
  ('SK210248', '位置与角度传感器标定', '[]', 'METHOD', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210246', 3, 2, NULL),
  ('SK210249', '电磁阀与执行器设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210246', 3, 2, NULL),
  ('SK210250', '电机执行部件设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK210246', 3, 2, NULL),
  ('SK210251', '电子部件试验', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210240', 2, 2, '["920000278"]'),
  ('SK210252', '车规环境试验管理', '["温循振动"]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210251', 3, 2, '["920000278"]'),
  ('SK210253', 'EMC整改与验证', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210251', 3, 2, '["920000278"]'),
  ('SK210254', '电气耐久与寿命试验', '[]', 'METHOD', NULL, '["研发/技术"]', 'MINED', 'SK210251', 3, 2, '["920000278"]');

COMMIT;

-- BATCH: 行业 BOSS-111 汽车零部件 × 职能 成型与机加工制造 | 2026-11-29 | 行业码: BOSS-111/GB-3670 | 编码区间 SK210255-SK210266 | 来源: 920000278 | 覆盖: 12 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210255', '成型与机加工制造', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210256', '成型工艺', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210255', 2, 2, '["920000278"]'),
  ('SK210257', '铝压铸工艺与模具维护', '["高压压铸"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210256', 3, 2, '["920000278"]'),
  ('SK210258', '精锻与冷镦工艺', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK210256', 3, 2, NULL),
  ('SK210259', '粉末冶金成型与烧结', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK210256', 3, 2, NULL),
  ('SK210260', '注塑成型工艺调优', '["注塑调机"]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210256', 3, 2, '["920000278"]'),
  ('SK210261', '发泡与吹塑工艺', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', 'SK210256', 3, 2, NULL),
  ('SK210262', '精密机加工', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210255', 2, 2, '["920000278"]'),
  ('SK210263', '刀具寿命与切削参数管理', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210262', 3, 2, '["920000278"]'),
  ('SK210264', '缸体缸盖精加工线管理', '["发动机精加工"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210262', 3, 2, '["920000278"]'),
  ('SK210265', '齿轮加工与热后磨削', '[]', 'SKILL', NULL, '["生产/制造"]', 'MINED', 'SK210262', 3, 2, '["920000278"]'),
  ('SK210266', '去毛刺与清洗产线', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210262', 3, 2, '["920000278"]');

COMMIT;

-- BATCH: 行业 BOSS-111 汽车零部件 × 职能 零部件试验验证 | 2026-11-29 | 行业码: BOSS-111/GB-3670 | 编码区间 SK210267-SK210277 | 来源: 920000277,920000278 | 覆盖: 11 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210267', '零部件试验验证', '[]', 'SKILL', NULL, '["质量/工艺","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210268', 'DV PV试验管理', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210267', 2, 2, '["920000278"]'),
  ('SK210269', 'DV设计验证试验执行', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210268', 3, 2, '["920000278"]'),
  ('SK210270', 'PV产品验证试验执行', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210268', 3, 2, '["920000278"]'),
  ('SK210271', '台架耐久试验开发', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210268', 3, 2, '["920000278"]'),
  ('SK210272', '环境老化与盐雾试验', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210268', 3, 2, '["920000277"]'),
  ('SK210273', '振动噪声测试分析', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210268', 3, 2, '["920000278"]'),
  ('SK210274', '零部件失效分析', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210267', 2, 2, '["920000278"]'),
  ('SK210275', '断裂与疲劳失效分析', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210274', 3, 2, '["920000278"]'),
  ('SK210276', '材料成分与金相分析', '[]', 'METHOD', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210274', 3, 2, '["920000278"]'),
  ('SK210277', '三坐标与形位公差检测', '[]', 'SKILL', NULL, '["质量/工艺","研发/技术"]', 'MINED', 'SK210274', 3, 2, '["920000278"]');

COMMIT;

-- BATCH: 行业 BOSS-111 汽车零部件 × 职能 零部件质量管理 | 2026-11-29 | 行业码: BOSS-111/GB-3670 | 编码区间 SK210278-SK210287 | 来源: 920000276,920000278 | 覆盖: 10 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210278', '零部件质量管理', '[]', 'SKILL', NULL, '["质量/工艺"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210279', '质量体系与工具', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210278', 2, 2, '["920000276"]'),
  ('SK210280', 'APQP产品质量先期策划', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210279', 3, 2, '["920000276"]'),
  ('SK210281', 'PPAP提交与批准', '["生产件批准"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210279', 3, 2, '["920000276"]'),
  ('SK210282', '控制计划编制', '["Control Plan"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210279', 3, 2, '["920000276"]'),
  ('SK210283', 'CQI特殊过程审核', '["CQI-9"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210279', 3, 2, '["920000278"]'),
  ('SK210284', '供应商与客户端质量', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210278', 2, 2, '["920000278"]'),
  ('SK210285', '来料质量与供应商辅导', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210284', 3, 2, '["920000278"]'),
  ('SK210286', '客户端质量窗口', '["客户质量代表"]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210284', 3, 2, '["920000278"]'),
  ('SK210287', '批量质量问题追溯', '[]', 'METHOD', NULL, '["质量/工艺"]', 'MINED', 'SK210284', 3, 2, '["920000278"]');

COMMIT;

-- BATCH: 行业 BOSS-111 汽车零部件 × 职能 精益生产与现场 | 2026-11-29 | 行业码: BOSS-111/GB-3670 | 编码区间 SK210288-SK210296 | 来源: 920000278 | 覆盖: 9 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210288', '精益生产与现场', '[]', 'SKILL', NULL, '["生产/制造"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210289', '零部件精益改善', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210288', 2, 2, '["920000278"]'),
  ('SK210290', '精益生产推进', '["丰田生产方式"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210289', 3, 2, '["920000278"]'),
  ('SK210291', '工业工程与动作分析', '["IE改善"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210289', 3, 2, '["920000278"]'),
  ('SK210292', '安灯与异常响应', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210289', 3, 2, '["920000278"]'),
  ('SK210293', '标准作业与多能工', '[]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210289', 3, 2, '["920000278"]'),
  ('SK210294', '产线平衡与效率提升', '["UPH提升"]', 'METHOD', NULL, '["生产/制造"]', 'MINED', 'SK210289', 3, 2, '["920000278"]'),
  ('SK210295', '现场管理经验', '[]', 'EXPERIENCE', '{"scope": "精益生产与现场相关岗位", "evidence_criteria": ["具有可复盘的独立实践案例或项目成果"], "auto_apply": false, "exclusions": ["仅理论认知或辅助参与"]}', '["生产/制造"]', 'MINED', 'SK210288', 2, 2, '["920000278"]'),
  ('SK210296', '制造现场管理经验', '[]', 'EXPERIENCE', '{"scope": "精益生产与现场相关岗位", "evidence_criteria": ["带领班组达成质量与交付指标"], "auto_apply": false, "exclusions": ["无班组管理责任"]}', '["生产/制造"]', 'MINED', 'SK210295', 3, 2, '["920000278"]');

COMMIT;

-- BATCH: 行业 BOSS-111 汽车零部件 × 职能 OEM配套与项目交付 | 2026-11-29 | 行业码: BOSS-111/GB-3670 | 编码区间 SK210297-SK210304 | 来源: 920000278 | 覆盖: 8 条 | 缺口: 品牌级细则后续补充
START TRANSACTION;

INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK210297', 'OEM配套与项目交付', '[]', 'SKILL', NULL, '["项目管理","销售"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK210298', '配套项目开发', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210297', 2, 2, '["920000278"]'),
  ('SK210299', '整车厂定点与报价', '["RFQ报价"]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210298', 3, 2, '["920000278"]'),
  ('SK210300', '同步开发与联合设计', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210298', 3, 2, '["920000278"]'),
  ('SK210301', '产能规划与投资测算', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210298', 3, 2, '["920000278"]'),
  ('SK210302', '变更与交付管理', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210297', 2, 2, '["920000278"]'),
  ('SK210303', '模具开发与验收管理', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210302', 3, 2, '["920000278"]'),
  ('SK210304', '售后件与小批量交付', '[]', 'METHOD', NULL, '["项目管理","销售"]', 'MINED', 'SK210302', 3, 2, '["920000278"]');

COMMIT;

-- [REVIEW] LLM_GEN 词条清单（source_ids=NULL 待人工复核）:
-- [REVIEW] SK210228 零部件设计开发
-- [REVIEW] SK210229 设计开发流程
-- [REVIEW] SK210230 DFMEA设计失效分析
-- [REVIEW] SK210238 橡胶减震件设计
-- [REVIEW] SK210239 轴承与衬套选型
-- [REVIEW] SK210240 汽车电子部件
-- [REVIEW] SK210243 底层驱动与AUTOSAR适配
-- [REVIEW] SK210244 控制算法嵌入式实现
-- [REVIEW] SK210246 传感器与执行器
-- [REVIEW] SK210247 压力温度传感器设计
-- [REVIEW] SK210248 位置与角度传感器标定
-- [REVIEW] SK210249 电磁阀与执行器设计
-- [REVIEW] SK210250 电机执行部件设计
-- [REVIEW] SK210255 成型与机加工制造
-- [REVIEW] SK210258 精锻与冷镦工艺
-- [REVIEW] SK210259 粉末冶金成型与烧结
-- [REVIEW] SK210261 发泡与吹塑工艺
-- [REVIEW] SK210267 零部件试验验证
-- [REVIEW] SK210278 零部件质量管理
-- [REVIEW] SK210288 精益生产与现场
-- [REVIEW] SK210297 OEM配套与项目交付
