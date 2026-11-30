-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-035 旅游·景区 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK121325~SK121331 | 来源清单 - | 覆盖: 行业根+6个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121325', '旅游·景区技能域', '["旅游景区技能树"]', 'SKILL', NULL, '["LI-28RN031G82","LI-139VHDRDWY","LI-R5ZLCQAGD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK121326', '导游与领队', '[]', 'SKILL', NULL, '["LI-28RN031G82","LI-139VHDRDWY"]', 'LLM_GEN', 'SK121325', 2, 2, NULL),
  ('SK121327', '旅行咨询与定制', '[]', 'SKILL', NULL, '["LI-R5ZLCQAGD","LI-3Z5DSAN77","JC-Z7IGTA101"]', 'LLM_GEN', 'SK121325', 2, 2, NULL),
  ('SK121328', '线路票务运营', '[]', 'SKILL', NULL, '["LI-1XB4V941WL","LI-2A230BOUYS","LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121325', 2, 2, NULL),
  ('SK121329', '展馆讲解', '[]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121325', 2, 2, NULL),
  ('SK121330', '研学与营地教育', '[]', 'SKILL', NULL, '["JC-2ON6GAKVC1","JC-22R8OUZK2G","JC-28OA7587A2"]', 'LLM_GEN', 'SK121325', 2, 2, NULL),
  ('SK121331', '旅游综合服务', '[]', 'SKILL', NULL, '["51-2M0E2ZJ9U0","FJ-11WQSQC63G","FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121325', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK121325 旅游·景区技能域 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121326 导游与领队 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121327 旅行咨询与定制 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121328 线路票务运营 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121329 展馆讲解 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121330 研学与营地教育 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121331 旅游综合服务 | 结构节点 LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 导游（职位码: LI-28RN031G82）| 2026-11-29 | 编码区间 SK121332~EXP121351 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121332', '接团服务与欢迎词', '["接团欢迎词"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121333', '沿途讲解与风光导游', '["沿途讲解"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121334', '景点讲解与历史文化', '["景点讲解"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121335', '行程安排与时间管控', '["行程时间管控"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121336', '乘车与游览安全提醒', '["乘车安全提醒"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121337', '购物与自费项目合规', '["合规带团"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121338', '门票预订与入园办理', '["门票入园办理"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121339', '餐住宿落实与确认', '["餐宿落实"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121340', '带团突发事件处理', '["导游突发事件"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121341', '行程变更协调', '[]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121342', '文明旅游宣导', '[]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121343', '导游词创作与更新', '["导游词创作"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121344', '外语接待与翻译协助', '["外语接待"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121345', '团队清点与走失预防', '["走失预防"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121346', '车上互动与途中娱乐', '["车上互动"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121347', '团款结算与财务保管', '["团款结算"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121348', '与司机地陪的配合', '["地陪配合"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121349', '应急医疗与保险理赔协助', '["保险理赔协助"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121350', '小包团与高端定制接待', '["高端定制接待"]', 'SKILL', NULL, '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('EXP121351', '有导游证与百团以上带团经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持导游证","百团以上带团"]}', '["LI-28RN031G82"]', 'LLM_GEN', 'SK121326', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121332 接团服务与欢迎词 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121333 沿途讲解与风光导游 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121334 景点讲解与历史文化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121335 行程安排与时间管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121336 乘车与游览安全提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121337 购物与自费项目合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121338 门票预订与入园办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121339 餐住宿落实与确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121340 带团突发事件处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121341 行程变更协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121342 文明旅游宣导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121343 导游词创作与更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121344 外语接待与翻译协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121345 团队清点与走失预防 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121346 车上互动与途中娱乐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121347 团款结算与财务保管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121348 与司机地陪的配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121349 应急医疗与保险理赔协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121350 小包团与高端定制接待 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121351 有导游证与百团以上带团经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 旅游领队（职位码: LI-139VHDRDWY）| 2026-11-29 | 编码区间 SK121352~EXP121371 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121352', '出境证件与签证核对', '["签证核对"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121353', '出团说明会组织', '["出团说明会"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121354', '航班值机与行李规范', '["值机行李"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121355', '海关出入境流程引导', '["出入境引导"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121356', '境外酒店入住安排', '["境外入住"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121357', '境外安全与领区提醒', '["境外安全提醒"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121358', '时差与行程衔接管理', '["时差行程衔接"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121359', '使领馆联络与突发协助', '["使领馆联络"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121360', '小费文化与境外礼仪', '["境外礼仪"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121361', '境外购物维权协助', '["境外购物维权"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121362', '团队护照统一保管', '["护照保管"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121363', '境外保险与医疗协助', '["境外医疗协助"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121364', '回团总结与满意度', '["回团总结"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121365', '免税店与退税流程', '["退税流程"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121366', '境外求助与事故流程', '["境外求助流程"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121367', '多国联游行程把控', '["多国联游把控"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121368', '邮轮领队服务', '["邮轮领队"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121369', '行李丢失与航空索赔协助', '["行李索赔协助"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('SK121370', '特殊时期带团预案执行', '["特殊时期预案"]', 'SKILL', NULL, '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL),
  ('EXP121371', '有领队证与出境长线经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持领队证","出境长线带团两年以上"]}', '["LI-139VHDRDWY"]', 'LLM_GEN', 'SK121326', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121352 出境证件与签证核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121353 出团说明会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121354 航班值机与行李规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121355 海关出入境流程引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121356 境外酒店入住安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121357 境外安全与领区提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121358 时差与行程衔接管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121359 使领馆联络与突发协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121360 小费文化与境外礼仪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121361 境外购物维权协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121362 团队护照统一保管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121363 境外保险与医疗协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121364 回团总结与满意度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121365 免税店与退税流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121366 境外求助与事故流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121367 多国联游行程把控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121368 邮轮领队服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121369 行李丢失与航空索赔协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121370 特殊时期带团预案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121371 有领队证与出境长线经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 旅行顾问（职位码: LI-R5ZLCQAGD）| 2026-11-29 | 编码区间 SK121372~EXP121389 | 来源清单 - | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121372', '客户需求挖掘与画像', '["需求画像"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121373', '行程定制与方案设计', '["行程定制"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121374', '机酒比价与预订', '["机酒比价预订"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121375', '签证材料与办理指导', '["签证指导"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121376', '报价单与合同签署', '["报价合同"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121377', '行中管家式服务', '["行中管家服务"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121378', '售后回访与复购经营', '["售后复购"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121379', '目的地知识与攻略储备', '["目的地知识"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121380', '特殊人群出行方案', '["特殊人群出行"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121381', '与地接社的协作', '["地接协作"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121382', '蜜月与主题游定制', '["主题游定制"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121383', '不可抗力与紧急改签处置', '["不可抗力处置"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('TOL121384', 'CRM客户系统使用', '["CRM客户系统"]', 'TOOL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121385', '客单价与转化率管理', '["转化率管理"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121386', '亲子游学与银发游方案', '["亲子银发方案"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121387', '商务差旅与会展行程', '["商务差旅行程"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121388', '口碑评价与案例包装', '["案例包装"]', 'SKILL', NULL, '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('EXP121389', '有独立定制师经验与客户资源', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["定制游两年以上","自有客户资源"]}', '["LI-R5ZLCQAGD"]', 'LLM_GEN', 'SK121327', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121372 客户需求挖掘与画像 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121373 行程定制与方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121374 机酒比价与预订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121375 签证材料与办理指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121376 报价单与合同签署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121377 行中管家式服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121378 售后回访与复购经营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121379 目的地知识与攻略储备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121380 特殊人群出行方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121381 与地接社的协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121382 蜜月与主题游定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121383 不可抗力与紧急改签处置 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121384 CRM客户系统使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121385 客单价与转化率管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121386 亲子游学与银发游方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121387 商务差旅与会展行程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121388 口碑评价与案例包装 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121389 有独立定制师经验与客户资源 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 旅行社专员（职位码: LI-3Z5DSAN77）| 2026-11-29 | 编码区间 SK121390~EXP121407 | 来源清单 - | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121390', '门店接待与线路咨询', '["门店咨询"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121391', '线路售卖与签约收费', '["售卖签约"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121392', '团队收客与成团控制', '["成团控制"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121393', '地接资源询价采购', '["地接询价"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121394', '团款结算与发票', '["团款发票"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121395', '店内营销与广告投放', '["店内营销"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121396', '电话与微信跟单', '["微信跟单"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121397', '投诉受理与总部协同', '["投诉受理"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121398', '票务保险代售', '[]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121399', '竞品线路调研', '[]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121400', '出团通知与行前说明', '["行前说明"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121401', '同业合作与切位', '["同业切位"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121402', '退款政策与退损计算', '["退损计算"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121403', '企事业团体接待', '["企事业团"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121404', '线路手册与宣传物料', '["宣传物料"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121405', '客户名单管理与保护', '["名单管理"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121406', '淡旺季促销方案执行', '["促销方案执行"]', 'SKILL', NULL, '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('EXP121407', '有旅行社门店销售经验与业绩达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["门店销售一年以上","业绩达标"]}', '["LI-3Z5DSAN77"]', 'LLM_GEN', 'SK121327', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121390 门店接待与线路咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121391 线路售卖与签约收费 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121392 团队收客与成团控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121393 地接资源询价采购 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121394 团款结算与发票 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121395 店内营销与广告投放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121396 电话与微信跟单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121397 投诉受理与总部协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121398 票务保险代售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121399 竞品线路调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121400 出团通知与行前说明 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121401 同业合作与切位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121402 退款政策与退损计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121403 企事业团体接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121404 线路手册与宣传物料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121405 客户名单管理与保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121406 淡旺季促销方案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121407 有旅行社门店销售经验与业绩达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 文旅管家（职位码: JC-Z7IGTA101）| 2026-11-29 | 编码区间 SK121408~SK121427 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121408', '文旅目的地资源整合', '["目的地资源整合"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121409', '客户文旅需求诊断', '["文旅需求诊断"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121410', '深度游线路私人定制', '["深度游定制"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121411', '文创产品推荐与讲解', '["文创推荐讲解"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121412', '民宿酒店资源协调', '["民宿酒店协调"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121413', '行程陪游与全程管家', '["全程陪游管家"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121414', '非遗体验活动组织', '["非遗体验组织"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121415', '旅拍摄影与跟拍协调', '["旅拍协调"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121416', '商务接待与会展文旅', '["会展文旅接待"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121417', '文旅客户档案与偏好', '["文旅客户档案"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121418', '应急与安全兜底', '["文旅应急兜底"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121419', '票务演出与包场安排', '["包场安排"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121420', '美食探店与宴请安排', '["美食宴请安排"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121421', '交通接驳与专车调度', '["专车调度"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121422', '讲解词与故事线设计', '["故事线设计"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121423', '文旅私域与社群运营', '["文旅私域运营"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121424', '景区运营方合作对接', '["景区合作对接"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121425', '季节限定线路开发', '["季节限定线路"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121426', '非遗手作课程协调', '["非遗手作协调"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL),
  ('SK121427', '夜间文旅消费场景安排', '["夜间文旅安排"]', 'SKILL', NULL, '["JC-Z7IGTA101"]', 'LLM_GEN', 'SK121327', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121408 文旅目的地资源整合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121409 客户文旅需求诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121410 深度游线路私人定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121411 文创产品推荐与讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121412 民宿酒店资源协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121413 行程陪游与全程管家 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121414 非遗体验活动组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121415 旅拍摄影与跟拍协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121416 商务接待与会展文旅 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121417 文旅客户档案与偏好 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121418 应急与安全兜底 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121419 票务演出与包场安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121420 美食探店与宴请安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121421 交通接驳与专车调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121422 讲解词与故事线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121423 文旅私域与社群运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121424 景区运营方合作对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121425 季节限定线路开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121426 非遗手作课程协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121427 夜间文旅消费场景安排 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 旅游线路运营专员（职位码: LI-1XB4V941WL）| 2026-11-29 | 编码区间 SK121428~EXP121445 | 来源清单 - | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121428', '线路设计与成本核算', '["线路设计"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121429', '产品说明书与卖点提炼', '["卖点提炼"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121430', '发团计划与控位', '["发团控位"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121431', '产品上架与页面维护', '["产品上架"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121432', '吃住行游核价', '["吃住行核价"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121433', '团队运行监控与预警', '["运行监控"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121434', '淡旺季产品结构调配', '["产品结构调配"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121435', '数据复盘与毛利分析', '["毛利分析"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121436', '新品试团与踩线', '["新品踩线"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121437', '突发情况应急协调', '["应急协调"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121438', '包机包列与专列产品', '["包机专列产品"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121439', '研学康养主题产品开发', '["主题产品开发"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121440', 'OTA渠道对接', '[]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121441', '质量标准与投诉率控制', '["投诉率控制"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121442', '季节性风险预案', '["季节风险预案"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121443', '结算单据与对账', '["对账管理"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121444', '收益管理与动态调价', '["动态调价"]', 'SKILL', NULL, '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('EXP121445', '有年发团千人级线路运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["线路运营两年以上","年发团千人级"]}', '["LI-1XB4V941WL"]', 'LLM_GEN', 'SK121328', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121428 线路设计与成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121429 产品说明书与卖点提炼 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121430 发团计划与控位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121431 产品上架与页面维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121432 吃住行游核价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121433 团队运行监控与预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121434 淡旺季产品结构调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121435 数据复盘与毛利分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121436 新品试团与踩线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121437 突发情况应急协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121438 包机包列与专列产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121439 研学康养主题产品开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121440 OTA渠道对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121441 质量标准与投诉率控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121442 季节性风险预案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121443 结算单据与对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121444 收益管理与动态调价 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121445 有年发团千人级线路运营经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 旅游协调员（职位码: LI-2A230BOUYS）| 2026-11-29 | 编码区间 SK121446~EXP121463 | 来源清单 - | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121446', '房型锁定与分房安排', '["分房安排"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121447', '餐厅预订与桌数确认', '["餐厅预订"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121448', '导游领队派团', '["派团安排"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121449', '行程时刻表编制', '["时刻表编制"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121450', '落地接团衔接', '["落地衔接"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121451', '临时改动多线协调', '["多线协调"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121452', '团队运行日报', '["运行日报"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121453', '紧急联络与值班', '["紧急联络值班"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121454', '团型与销售的沟通', '["团型沟通"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121455', '出票跟进', '[]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121456', '特殊餐食与无障碍安排', '["无障碍安排"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121457', '大型团队分批错峰', '["分批错峰"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121458', '淡旺季资源议价', '["资源议价"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121459', '高峰房车紧张调度', '["高峰资源调度"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121460', '多团并发作战表', '["作战表管理"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121461', '会奖旅游协调', '[]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121462', '质量回访与投诉转办', '["投诉转办"]', 'SKILL', NULL, '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('EXP121463', '有出入境计调两年以上经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["计调两年以上","出入境团调度经验"]}', '["LI-2A230BOUYS"]', 'LLM_GEN', 'SK121328', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121446 房型锁定与分房安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121447 餐厅预订与桌数确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121448 导游领队派团 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121449 行程时刻表编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121450 落地接团衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121451 临时改动多线协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121452 团队运行日报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121453 紧急联络与值班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121454 团型与销售的沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121455 出票跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121456 特殊餐食与无障碍安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121457 大型团队分批错峰 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121458 淡旺季资源议价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121459 高峰房车紧张调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121460 多团并发作战表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121461 会奖旅游协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121462 质量回访与投诉转办 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121463 有出入境计调两年以上经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 票务销售专员（职位码: LI-1XTNFUNCS8）| 2026-11-29 | 编码区间 SK121464~SK121483 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121464', '机票查询与出票', '["机票出票"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121465', '火车票候补与抢购', '["火车票候补"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121466', '景区门票与演出票代售', '["门票演出票"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121467', '退改签规则与操作', '["退改签操作"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121468', '舱位政策与特价解读', '["舱位政策解读"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121469', '客户出行方案组合', '["出行方案组合"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121470', '常旅客与会员里程', '["常旅客里程"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121471', '出票错误应急处理', '["出票应急处理"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121472', '票款对账', '[]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121473', '团队票与包舱', '["团队票包舱"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121474', '国际票与联程票', '["国际联程票"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('TOL121475', '分销与GDS系统操作', '["分销系统操作"]', 'TOOL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121476', '促销节点销售冲刺', '["销售冲刺"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121477', '婴儿票儿童票规则', '["婴儿儿童票规则"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121478', '客诉预防与失误赔付', '["客诉预防"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121479', '改签排队与递补策略', '["改签递补策略"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('TOL121480', '票务小程序与平台操作', '["票务小程序"]', 'TOOL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121481', '企业差旅票务协议', '["差旅票务协议"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121482', '乘客信息保密', '[]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121483', '票务台账与报表', '["票务台账报表"]', 'SKILL', NULL, '["LI-1XTNFUNCS8"]', 'LLM_GEN', 'SK121328', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121464 机票查询与出票 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121465 火车票候补与抢购 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121466 景区门票与演出票代售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121467 退改签规则与操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121468 舱位政策与特价解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121469 客户出行方案组合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121470 常旅客与会员里程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121471 出票错误应急处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121472 票款对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121473 团队票与包舱 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121474 国际票与联程票 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121475 分销与GDS系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121476 促销节点销售冲刺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121477 婴儿票儿童票规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121478 客诉预防与失误赔付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121479 改签排队与递补策略 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121480 票务小程序与平台操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121481 企业差旅票务协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121482 乘客信息保密 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121483 票务台账与报表 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 票务经理（职位码: LI-U8GV3HE81）| 2026-11-29 | 编码区间 SK121484~SK121502 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121484', '票务渠道建设与管理', '["渠道建设"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121485', '票务系统与库存配置', '["库存配置"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121486', '价格策略与阶梯定价', '["阶梯定价"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121487', '大客户与团体票销售', '["团体票销售"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121488', '票务结算与佣金管理', '["佣金管理"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121489', '演出赛事票务项目', '["演出票务项目"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121490', '防黄牛与实名制管理', '["实名制管理"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121491', '票务数据与复购分析', '["票务数据分析"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121492', '增值票务产品开发', '["增值票务产品"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121493', '售票窗口与人员管理', '["售票窗口管理"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121494', '退款纠纷与风控', '["退款风控"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121495', '电子票与闸机核销对接', '["电子票核销"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121496', '票务营销活动策划', '["票务营销活动"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121497', '动态票价与需求预测', '["动态票价预测"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121498', '票务实名与数据安全', '["票务数据安全"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121499', '退票资金池与现金流', '["退票现金流"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121500', 'OTA平台票务合作', '["OTA票务合作"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121501', '窗口现金与POS管理', '["窗口现金POS管理"]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL),
  ('SK121502', '票务应急预案', '[]', 'SKILL', NULL, '["LI-U8GV3HE81"]', 'LLM_GEN', 'SK121328', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121484 票务渠道建设与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121485 票务系统与库存配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121486 价格策略与阶梯定价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121487 大客户与团体票销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121488 票务结算与佣金管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121489 演出赛事票务项目 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121490 防黄牛与实名制管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121491 票务数据与复购分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121492 增值票务产品开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121493 售票窗口与人员管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121494 退款纠纷与风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121495 电子票与闸机核销对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121496 票务营销活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121497 动态票价与需求预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121498 票务实名与数据安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121499 退票资金池与现金流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121500 OTA平台票务合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121501 窗口现金与POS管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121502 票务应急预案 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 展厅讲解员（职位码: JC-21QRY5XJYN）| 2026-11-29 | 编码区间 SK121503~SK121522 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121503', '展览内容与展项知识', '["展项知识"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121504', '讲解词撰写与更新', '["讲解词撰写"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121505', '分龄分众讲解', '["分众讲解"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121506', '接待礼仪与引导动线', '["接待引导动线"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121507', '贵宾与政务讲解', '["政务讲解"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121508', '互动问答与延伸讲解', '["互动问答"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121509', '无障碍讲解与手语基础', '["无障碍讲解"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121510', '展厅秩序与安全提示', '["展厅安全提示"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121511', '多语言讲解', '[]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121512', '预约团队与场次管理', '["场次管理"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121513', '讲解考核与比赛', '["讲解考核"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('TOL121514', '展项设备操作演示', '["展项演示"]', 'TOOL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121515', '展厅投诉与突发处置', '["展厅突发处置"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121516', '讲解录音与自媒体配合', '["讲解自媒体配合"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121517', '展览主题研究与考据', '["主题考据"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121518', '志愿者讲解培训', '["志愿者培训"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121519', '夜场与特展讲解', '["特展讲解"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121520', '观众留言与反馈整理', '["观众反馈整理"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121521', '讲解评估表与录像复盘', '["讲解录像复盘"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL),
  ('SK121522', '文物保护常识与展厅环境', '["文物保护常识"]', 'SKILL', NULL, '["JC-21QRY5XJYN"]', 'LLM_GEN', 'SK121329', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121503 展览内容与展项知识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121504 讲解词撰写与更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121505 分龄分众讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121506 接待礼仪与引导动线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121507 贵宾与政务讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121508 互动问答与延伸讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121509 无障碍讲解与手语基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121510 展厅秩序与安全提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121511 多语言讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121512 预约团队与场次管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121513 讲解考核与比赛 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121514 展项设备操作演示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121515 展厅投诉与突发处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121516 讲解录音与自媒体配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121517 展览主题研究与考据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121518 志愿者讲解培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121519 夜场与特展讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121520 观众留言与反馈整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121521 讲解评估表与录像复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121522 文物保护常识与展厅环境 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 研学规划师（职位码: JC-2ON6GAKVC1）| 2026-11-29 | 编码区间 SK121523~SK121542 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121523', '研学课程设计', '[]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121524', '课标结合与教育目标', '["课标结合"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121525', '研学基地资源评估', '["基地资源评估"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121526', '课程手册与任务单设计', '["任务单设计"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121527', '安全预案与风险评级', '["安全风险评级"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121528', '师资与导师匹配', '["导师匹配"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121529', '学校沟通与方案投标', '["学校方案投标"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121530', '研学评价与成果展示', '["研学成果展示"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121531', '保险与资质合规', '["研学资质合规"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121532', '价格测算与家长沟通', '["价格测算沟通"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121533', '自然教育与户外课堂', '["自然教育课堂"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121534', '红色研学与爱国主义线路', '["红色研学线路"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121535', '科技馆与企业参访资源', '["参访资源"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121536', '研学教具与材料包', '["教具材料包"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121537', '线上预习与复盘课程', '["线上复盘课程"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121538', '课程质量评估与迭代', '["课程迭代"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121539', '教研员与专家论证', '["专家论证"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121540', '课例录像与成果归档', '["课例归档"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121541', '研学安全培训与演练', '["研学安全演练"]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121542', '亲子家庭日策划', '[]', 'SKILL', NULL, '["JC-2ON6GAKVC1"]', 'LLM_GEN', 'SK121330', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121523 研学课程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121524 课标结合与教育目标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121525 研学基地资源评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121526 课程手册与任务单设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121527 安全预案与风险评级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121528 师资与导师匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121529 学校沟通与方案投标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121530 研学评价与成果展示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121531 保险与资质合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121532 价格测算与家长沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121533 自然教育与户外课堂 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121534 红色研学与爱国主义线路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121535 科技馆与企业参访资源 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121536 研学教具与材料包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121537 线上预习与复盘课程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121538 课程质量评估与迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121539 教研员与专家论证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121540 课例录像与成果归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121541 研学安全培训与演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121542 亲子家庭日策划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 研学营地总控/营长（职位码: JC-22R8OUZK2G）| 2026-11-29 | 编码区间 SK121543~SK121562 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121543', '营地运营计划与营期排布', '["营期排布"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121544', '开营闭营仪式组织', '["开闭营仪式"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121545', '营地导师团队管理', '["导师团队管理"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121546', '营员安全管理总控', '["营员安全总控"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121547', '营地餐饮住宿统筹', '["营地食宿统筹"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121548', '应急事件指挥', '["应急指挥"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121549', '家长群通报与口碑', '["家长通报口碑"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121550', '营地物资与场地管理', '["营地物资管理"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121551', '营员行为规范与奖惩', '["营员行为管理"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121552', '医务室与用药管理', '["营地医务管理"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121553', '与学校的对接汇报', '["学校对接汇报"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121554', '课程执行质量抽检', '["课程质量抽检"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121555', '恶劣天气营内替代方案', '["天气替代方案"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121556', '营地消防与疏散演练', '["营地疏散演练"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121557', '营地成本与预算控制', '["营地预算控制"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121558', '结营汇报与影像记录', '["结营影像记录"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121559', '导师招募与培训体系', '["导师培训体系"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121560', '营地品牌与复购经营', '["营地复购经营"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121561', '营地照明与夜间安全', '["营地夜间安全"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121562', '消防市监检查对接', '["消防市监对接"]', 'SKILL', NULL, '["JC-22R8OUZK2G"]', 'LLM_GEN', 'SK121330', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121543 营地运营计划与营期排布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121544 开营闭营仪式组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121545 营地导师团队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121546 营员安全管理总控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121547 营地餐饮住宿统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121548 应急事件指挥 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121549 家长群通报与口碑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121550 营地物资与场地管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121551 营员行为规范与奖惩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121552 医务室与用药管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121553 与学校的对接汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121554 课程执行质量抽检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121555 恶劣天气营内替代方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121556 营地消防与疏散演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121557 营地成本与预算控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121558 结营汇报与影像记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121559 导师招募与培训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121560 营地品牌与复购经营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121561 营地照明与夜间安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121562 消防市监检查对接 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 文旅研学营地生活导师（职位码: JC-28OA7587A2）| 2026-11-29 | 编码区间 SK121563~SK121582 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121563', '营员生活照料', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121564', '内务整理与作息管理', '["内务作息管理"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121565', '情绪安抚与想家疏导', '["想家疏导"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121566', '课间看护与安全盯防', '["课间看护"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121567', '用餐照护与挑食引导', '["用餐照护"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121568', '生活技能教学', '[]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121569', '夜间值守与查房', '["夜间值守查房"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121570', '健康观察与就医陪同', '["就医陪同"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121571', '亲子沟通与每日反馈', '["每日反馈"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121572', '活动带领与破冰游戏', '["破冰游戏"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121573', '与总控课程导师协作', '["导师协作"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121574', '特殊体质营员关注', '["特殊体质关注"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121575', '冲突调解与伙伴关系', '["冲突调解"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121576', '营员财物与贵重品保管', '["财物保管"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121577', '防晒防暑与保暖照护', '["防晒防暑照护"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121578', '宿舍安全用电管理', '["宿舍用电管理"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121579', '集合口令与营地广播', '["集合口令管理"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121580', '离营交接与家长签字', '["离营交接"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121581', '营员照片视频记录', '["营员影像记录"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL),
  ('SK121582', '营地应急预案执行', '["应急预案执行"]', 'SKILL', NULL, '["JC-28OA7587A2"]', 'LLM_GEN', 'SK121330', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121563 营员生活照料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121564 内务整理与作息管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121565 情绪安抚与想家疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121566 课间看护与安全盯防 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121567 用餐照护与挑食引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121568 生活技能教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121569 夜间值守与查房 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121570 健康观察与就医陪同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121571 亲子沟通与每日反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121572 活动带领与破冰游戏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121573 与总控课程导师协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121574 特殊体质营员关注 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121575 冲突调解与伙伴关系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121576 营员财物与贵重品保管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121577 防晒防暑与保暖照护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121578 宿舍安全用电管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121579 集合口令与营地广播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121580 离营交接与家长签字 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121581 营员照片视频记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121582 营地应急预案执行 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 旅游（职位码: 51-2M0E2ZJ9U0）| 2026-11-29 | 编码区间 SK121583~EXP121601 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121583', '旅游咨询与线路推荐', '["线路推荐"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121584', '客户接待与需求了解', '["客户接待"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121585', '产品介绍与售卖', '["产品售卖"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121586', '签证与证件协助', '["签证证件协助"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121587', '行前准备与须知', '["行前准备"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121588', '售后与投诉受理', '["售后投诉受理"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121589', '旅游保险销售', '[]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121590', '客户档案与回访', '["客户档案回访"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121591', '平台订单处理', '[]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121592', '季节促销活动', '[]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121593', '微信社群客户经营', '["社群客户经营"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121594', '护照办理常识', '[]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121595', '目的地安全提醒', '["安全提醒"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121596', '老年游客服务要点', '["老年游客服务"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121597', '旅游合同规范签署', '["合同规范签署"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121598', '行程单与出行资料打包', '["出行资料打包"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121599', '客户数据录入与CRM', '["客户数据录入"]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121600', '旺季排班支持', '[]', 'SKILL', NULL, '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('EXP121601', '有综合旅游服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["旅游服务两年以上","多岗位轮岗经验"]}', '["51-2M0E2ZJ9U0"]', 'LLM_GEN', 'SK121331', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121583 旅游咨询与线路推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121584 客户接待与需求了解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121585 产品介绍与售卖 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121586 签证与证件协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121587 行前准备与须知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121588 售后与投诉受理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121589 旅游保险销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121590 客户档案与回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121591 平台订单处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121592 季节促销活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121593 微信社群客户经营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121594 护照办理常识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121595 目的地安全提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121596 老年游客服务要点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121597 旅游合同规范签署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121598 行程单与出行资料打包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121599 客户数据录入与CRM | LLM_GEN 待人工补充来源
-- [REVIEW] SK121600 旺季排班支持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121601 有综合旅游服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 旅游服务（职位码: FJ-11WQSQC63G）| 2026-11-29 | 编码区间 SK121602~SK121620 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121602', '游客中心接待', '[]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121603', '游线指引与导览图使用', '["游线指引"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121604', '广播寻人与失物招领', '["广播寻人失物"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121605', '轮椅婴儿车租借', '["租借服务"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121606', '投诉接待与现场调解', '["现场调解"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121607', '医疗点与紧急救助衔接', '["紧急救助衔接"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121608', '高峰限流与排队引导', '["限流排队引导"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121609', '环保与文明劝导', '["文明劝导"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('TOL121610', '智慧导览设备协助', '["智慧导览协助"]', 'TOOL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121611', '团队票与散客票协助', '["团队散客票协助"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121612', '节庆活动执行配合', '["节庆活动配合"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121613', '讲解服务转介', '[]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121614', '商铺业态引导', '[]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121615', '观光车与索道站点服务', '["观光车索道站点"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121616', '夜游场次服务', '[]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121617', '多语种服务基础', '[]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121618', '无障碍设施管理', '[]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121619', '景区导视与标识维护', '["导视维护"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121620', '景区投诉台账', '["投诉台账"]', 'SKILL', NULL, '["FJ-11WQSQC63G"]', 'LLM_GEN', 'SK121331', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121602 游客中心接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121603 游线指引与导览图使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121604 广播寻人与失物招领 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121605 轮椅婴儿车租借 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121606 投诉接待与现场调解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121607 医疗点与紧急救助衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121608 高峰限流与排队引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121609 环保与文明劝导 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121610 智慧导览设备协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121611 团队票与散客票协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121612 节庆活动执行配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121613 讲解服务转介 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121614 商铺业态引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121615 观光车与索道站点服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121616 夜游场次服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121617 多语种服务基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121618 无障碍设施管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121619 景区导视与标识维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121620 景区投诉台账 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-035 旅游·景区 × 职位 旅游产品开发/策划（职位码: FJ-2FC4X1BAN4）| 2026-11-29 | 编码区间 SK121621~EXP121639 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121621', '目的地踩线与资源调研', '["踩线调研"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121622', '产品概念与主题策划', '["主题策划"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121623', '成本报价与毛利模型', '["毛利模型"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121624', '行程文案与宣传物料', '["行程文案"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121625', '产品包装与命名', '["产品包装命名"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121626', '渠道路演与产品发布', '["产品发布"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121627', '试团与产品迭代', '["试团迭代"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121628', '竞品分析与差异化', '["竞品差异化"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121629', '用户调研与需求洞察', '["需求洞察"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121630', '合规审查与资质办理', '["合规审查"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121631', '与设计市场的协同', '["设计市场协同"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121632', '新媒体内容策划联动', '["内容策划联动"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121633', '节事活动与引流产品', '["节事引流产品"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121634', 'IP合作与联名线路', '["IP联名线路"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121635', '定价测试与AB策略', '["定价测试"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121636', '供应商整合与独家资源', '["独家资源整合"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('SK121637', '客户评价反哺产品', '["评价反哺产品"]', 'SKILL', NULL, '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('EXP121638', '有爆款产品与千万营收经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有爆款产品","千万级营收产品经验"]}', '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL),
  ('EXP121639', '有文旅融合策划案例', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["文旅融合案例","策划落地案例"]}', '["FJ-2FC4X1BAN4"]', 'LLM_GEN', 'SK121331', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121621 目的地踩线与资源调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121622 产品概念与主题策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121623 成本报价与毛利模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121624 行程文案与宣传物料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121625 产品包装与命名 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121626 渠道路演与产品发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121627 试团与产品迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121628 竞品分析与差异化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121629 用户调研与需求洞察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121630 合规审查与资质办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121631 与设计市场的协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121632 新媒体内容策划联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121633 节事活动与引流产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121634 IP合作与联名线路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121635 定价测试与AB策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121636 供应商整合与独家资源 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121637 客户评价反哺产品 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121638 有爆款产品与千万营收经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121639 有文旅融合策划案例 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100017] BOSS-035 旅游·景区 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-035_旅游·景区.sql
-- BATCH: 行业 BOSS-035 旅游·景区 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420248~EXP420263 | 来源清单 [998100017] | 覆盖: 16条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 树EXP仅9条偏薄, 8职位原缺L2关联已补, 后续按JD样本继续补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420248', '景区讲解词编创经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"编创 3 套以上景区讲解词并带团使用"}', '["LI-28RN031G82"]', 'MINED', 'SK121326', 3, 2, '[998100017]'),
  ('EXP420249', '出境团签证资料统筹经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"统筹 20 个以上出境团的签证资料与面签安排"}', '["LI-139VHDRDWY"]', 'MINED', 'SK121326', 3, 2, '[998100017]'),
  ('EXP420250', '定制游方案报价经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 100 单以上定制游方案与报价"}', '["LI-R5ZLCQAGD"]', 'MINED', 'SK121327', 3, 2, '[998100017]'),
  ('EXP420251', '旅行社门店客流转化经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"门店咨询转化率连续 2 季度达标"}', '["LI-3Z5DSAN77"]', 'MINED', 'SK121327', 3, 2, '[998100017]'),
  ('EXP420252', '旅游旺季运力调度经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 2 个旺季的车辆与导游运力调度"}', '["LI-1XB4V941WL"]', 'MINED', 'SK121328', 3, 2, '[998100017]'),
  ('EXP420253', '团队机票切位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 50 个以上团队机票切位与出票"}', '["LI-2A230BOUYS"]', 'MINED', 'SK121328', 3, 2, '[998100017]'),
  ('EXP420254', '一日游产品带团经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带团执行 100 次以上一日游产品"}', '["51-2M0E2ZJ9U0"]', 'MINED', 'SK121326', 3, 2, '[998100017]'),
  ('EXP420255', '文旅节庆活动策划经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 5 场以上文旅节庆活动的策划落地"}', '["FJ-2FC4X1BAN4"]', 'MINED', 'SK121331', 3, 2, '[998100017]'),
  ('EXP420256', '景区散客接待经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 1 个旺季以上景区散客接待无重大投诉"}', '["FJ-11WQSQC63G"]', 'MINED', 'SK121331', 3, 2, '[998100017]'),
  ('EXP420257', '博物馆展项讲解经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立讲解 300 场以上博物馆展项接待"}', '["JC-21QRY5XJYN"]', 'MINED', 'SK121329', 3, 2, '[998100017]'),
  ('EXP420258', '营地安全应急预案经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"制定并演练 2 个以上营地安全应急预案"}', '["JC-22R8OUZK2G"]', 'MINED', 'SK121330', 3, 2, '[998100017]'),
  ('EXP420259', '营员生活照管经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"照管 100 名以上营员的营地生活事务"}', '["JC-28OA7587A2"]', 'MINED', 'SK121330', 3, 2, '[998100017]'),
  ('EXP420260', '研学课程设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"设计 5 套以上研学课程并投入执行"}', '["JC-2ON6GAKVC1"]', 'MINED', 'SK121330', 3, 2, '[998100017]'),
  ('EXP420261', '文旅投诉协调处理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"闭环处理 50 起以上文旅客诉与协调"}', '["JC-Z7IGTA101"]', 'MINED', 'SK121331', 3, 2, '[998100017]'),
  ('EXP420262', '演出票务分销经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营 10 场以上演出票务分销并达标"}', '["LI-1XTNFUNCS8"]', 'MINED', 'SK121328', 3, 2, '[998100017]'),
  ('EXP420263', '票务系统操作与核销经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"熟练操作 2 套以上票务系统并完成核销对账"}', '["LI-U8GV3HE81"]', 'MINED', 'SK121328', 3, 2, '[998100017]');
COMMIT;
-- [REVIEW] EXP420248 景区讲解词编创经验 待人工复核
-- [REVIEW] EXP420249 出境团签证资料统筹经验 待人工复核
-- [REVIEW] EXP420250 定制游方案报价经验 待人工复核
-- [REVIEW] EXP420251 旅行社门店客流转化经验 待人工复核
-- [REVIEW] EXP420252 旅游旺季运力调度经验 待人工复核
-- [REVIEW] EXP420253 团队机票切位经验 待人工复核
-- [REVIEW] EXP420254 一日游产品带团经验 待人工复核
-- [REVIEW] EXP420255 文旅节庆活动策划经验 待人工复核
-- [REVIEW] EXP420256 景区散客接待经验 待人工复核
-- [REVIEW] EXP420257 博物馆展项讲解经验 待人工复核
-- [REVIEW] EXP420258 营地安全应急预案经验 待人工复核
-- [REVIEW] EXP420259 营员生活照管经验 待人工复核
-- [REVIEW] EXP420260 研学课程设计经验 待人工复核
-- [REVIEW] EXP420261 文旅投诉协调处理经验 待人工复核
-- [REVIEW] EXP420262 演出票务分销经验 待人工复核
-- [REVIEW] EXP420263 票务系统操作与核销经验 待人工复核
