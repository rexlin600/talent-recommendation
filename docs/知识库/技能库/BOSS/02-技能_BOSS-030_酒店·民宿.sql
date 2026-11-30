-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-030 酒店·民宿 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK120345~SK120350 | 来源清单 - | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120345', '酒店·民宿技能域', '["酒店民宿技能树"]', 'SKILL', NULL, '["JC-16P706P0SJ","JC-16911V8820","JC-1GK8LQ6O37"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK120346', '前厅与宾客服务', '[]', 'SKILL', NULL, '["JC-16P706P0SJ","JC-16911V8820","JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120345', 2, 2, NULL),
  ('SK120347', '客房与公共卫生', '[]', 'SKILL', NULL, '["JC-1J9FOG9WVT","JC-1L6NT0XTA7","JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120345', 2, 2, NULL),
  ('SK120348', '预订与通讯', '[]', 'SKILL', NULL, '["JC-2JT3MSROSH","JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120345', 2, 2, NULL),
  ('SK120349', '洗衣与布草', '[]', 'SKILL', NULL, '["JC-HYG6GI3QT","LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120345', 2, 2, NULL),
  ('SK120350', '会议与宴会服务', '[]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120345', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK120345 酒店·民宿技能域 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120346 前厅与宾客服务 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120347 客房与公共卫生 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120348 预订与通讯 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120349 洗衣与布草 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK120350 会议与宴会服务 | 结构节点 LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 前台接待员（职位码: JC-16P706P0SJ）| 2026-11-29 | 编码区间 SK120351~EXP120369 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120351', '入住登记与证件核验', '["登记核验"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120352', '退房结账与账单解释', '["退房结账"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120353', '房态查询与排房', '["排房"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('TOL120354', 'PMS系统操作', '["PMS系统"]', 'TOOL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120355', '房卡制作与权限管理', '["房卡管理"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120356', '押金收取与退款处理', '["押金处理"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120357', '团队入住与批量登记', '["团队入住"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120358', '外宾登记与证件常识', '["外宾登记"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120359', '叫醒服务与留言转达', '["叫醒服务"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120360', '问询服务与市内导览', '["问询导览"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120361', '投诉接待与升级转介', '["投诉接待"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120362', '大堂秩序与安全观察', '["大堂秩序"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120363', '夜审与日结协助', '["夜审日结"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120364', '邮件包裹代收转交', '["代收转交"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120365', '备用金与钱箱管理', '["备用金管理"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120366', '行李寄存与寄存牌管理', '["行李寄存"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120367', '火灾应急与疏散引导常识', '["应急疏散"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120368', '交接班日志与信息传递', '["交接班日志"]', 'SKILL', NULL, '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('EXP120369', '有酒店前台经验与PMS熟练', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["前台一年以上","PMS操作熟练"]}', '["JC-16P706P0SJ"]', 'LLM_GEN', 'SK120346', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120351 入住登记与证件核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120352 退房结账与账单解释 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120353 房态查询与排房 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120354 PMS系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120355 房卡制作与权限管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120356 押金收取与退款处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120357 团队入住与批量登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120358 外宾登记与证件常识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120359 叫醒服务与留言转达 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120360 问询服务与市内导览 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120361 投诉接待与升级转介 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120362 大堂秩序与安全观察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120363 夜审与日结协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120364 邮件包裹代收转交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120365 备用金与钱箱管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120366 行李寄存与寄存牌管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120367 火灾应急与疏散引导常识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120368 交接班日志与信息传递 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120369 有酒店前台经验与PMS熟练 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 前厅部前台主管（职位码: JC-16911V8820）| 2026-11-29 | 编码区间 SK120370~EXP120389 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120370', '前台排班与岗位督导', '["前台排班"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120371', '入退高峰分流与调度', '["高峰分流"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120372', '账务稽核与夜审管理', '["夜审管理"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120373', '前厅服务标准检查', '["标准检查"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120374', '现金审计与保险箱管理', '["保险箱管理"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120375', '客史档案与偏好维护', '["客史档案"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120376', '贵宾接待流程组织', '["贵宾接待"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120377', '前厅人员培训与考核', '["前厅培训"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120378', '与客房部的房态协调', '["房态协调"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120379', '突发事件处理与上报', '["突发事件处理"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120380', '旅客纠纷与报警协助', '["纠纷报警协助"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120381', '前厅物资与印刷品管理', '["前厅物资"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120382', 'OTA订单与渠道房量维护', '["渠道房量"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120383', '大堂副理职责代理', '["大堂副理代理"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120384', '访客登记与治安联动', '["访客登记"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120385', '前台绩效考核与排休', '["绩效考核"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120386', '遗失物品招领流程', '["招领流程"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120387', '跨部门沟通例会', '["跨部门例会"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120388', '旅客信息与公安系统报送', '["公安报送"]', 'SKILL', NULL, '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('EXP120389', '有星级酒店前厅管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["前厅管理两年以上","投诉闭环率达标"]}', '["JC-16911V8820"]', 'LLM_GEN', 'SK120346', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120370 前台排班与岗位督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120371 入退高峰分流与调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120372 账务稽核与夜审管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120373 前厅服务标准检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120374 现金审计与保险箱管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120375 客史档案与偏好维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120376 贵宾接待流程组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120377 前厅人员培训与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120378 与客房部的房态协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120379 突发事件处理与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120380 旅客纠纷与报警协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120381 前厅物资与印刷品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120382 OTA订单与渠道房量维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120383 大堂副理职责代理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120384 访客登记与治安联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120385 前台绩效考核与排休 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120386 遗失物品招领流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120387 跨部门沟通例会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120388 旅客信息与公安系统报送 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120389 有星级酒店前厅管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 礼宾部主管（职位码: JC-1GK8LQ6O37）| 2026-11-29 | 编码区间 SK120390~EXP120408 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120390', '行李服务标准与流程', '["行李服务"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120391', '带房与设施介绍', '["带房介绍"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120392', '金钥匙服务理念与案例', '["金钥匙服务"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120393', '代客泊车与车辆调度', '["代客泊车"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120394', '票务代订协助', '["票务代订"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120395', '旅游咨询与行程建议', '["旅游咨询"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120396', '快递与物品递送调度', '["物品递送"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120397', '行李房管理与寄存安全', '["行李房管理"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120398', '雨具轮椅婴儿床借用管理', '["借用管理"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120399', '机场接送协调', '["机场接送"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120400', '到店信息与前台的同步', '["到店信息同步"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120401', '贵重品护送与特殊搬运', '["贵重品护送"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120402', '礼宾形象与仪态标准', '["礼宾仪态"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120403', '周边商户资源维护', '["商户资源"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120404', '团队行李集中收运组织', '["团队行李"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120405', '邮寄代寄与资费管理', '["邮寄代寄"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120406', '用车调度与网约车礼仪', '["用车调度"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120407', '宾客迎送仪式组织', '["迎送仪式"]', 'SKILL', NULL, '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('EXP120408', '有金钥匙或礼宾主管经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["礼宾主管一年以上","金钥匙案例储备"]}', '["JC-1GK8LQ6O37"]', 'LLM_GEN', 'SK120346', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120390 行李服务标准与流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120391 带房与设施介绍 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120392 金钥匙服务理念与案例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120393 代客泊车与车辆调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120394 票务代订协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120395 旅游咨询与行程建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120396 快递与物品递送调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120397 行李房管理与寄存安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120398 雨具轮椅婴儿床借用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120399 机场接送协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120400 到店信息与前台的同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120401 贵重品护送与特殊搬运 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120402 礼宾形象与仪态标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120403 周边商户资源维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120404 团队行李集中收运组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120405 邮寄代寄与资费管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120406 用车调度与网约车礼仪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120407 宾客迎送仪式组织 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120408 有金钥匙或礼宾主管经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 礼宾部副经理（职位码: JC-16O6LB62SL）| 2026-11-29 | 编码区间 SK120409~EXP120427 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120409', '礼宾排班与人力调配', '["礼宾排班"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120410', '服务质量抽检与投诉复盘', '["质量抽检"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120411', '行李差错与赔付处理', '["行李差错处理"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120412', '外包车队合同与考核', '["外包车队考核"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120413', '大型团队抵达预案', '["团队抵达预案"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120414', '员工带训与案例教学', '["礼宾带训"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120415', '与销售部的会议接待配合', '["会议接待配合"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120416', '礼宾设备清点与损耗申报', '["设备损耗申报"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120417', '夜间礼宾值守安排', '["夜间值守"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120418', '礼宾台账与交班记录', '["礼宾台账"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120419', '恶劣天气预案与防滑防冻', '["恶劣天气预案"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120420', '卸货区与消防通道秩序管理', '["卸货区秩序"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120421', '行李车维修与报修跟进', '["行李车报修"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120422', '礼宾月度报表', '["礼宾报表"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120423', '班组竞赛与激励组织', '["班组竞赛"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120424', '遗失行李追查与保险对接', '["行李追查"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120425', '宾客纪念日惊喜服务', '["惊喜服务"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120426', '门童迎送与车辆指挥', '["车辆指挥"]', 'SKILL', NULL, '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('EXP120427', '有大型酒店礼宾管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["礼宾管理两年以上","满意度达标"]}', '["JC-16O6LB62SL"]', 'LLM_GEN', 'SK120346', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120409 礼宾排班与人力调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120410 服务质量抽检与投诉复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120411 行李差错与赔付处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120412 外包车队合同与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120413 大型团队抵达预案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120414 员工带训与案例教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120415 与销售部的会议接待配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120416 礼宾设备清点与损耗申报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120417 夜间礼宾值守安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120418 礼宾台账与交班记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120419 恶劣天气预案与防滑防冻 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120420 卸货区与消防通道秩序管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120421 行李车维修与报修跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120422 礼宾月度报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120423 班组竞赛与激励组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120424 遗失行李追查与保险对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120425 宾客纪念日惊喜服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120426 门童迎送与车辆指挥 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120427 有大型酒店礼宾管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 客房部客房服务员（职位码: JC-1J9FOG9WVT）| 2026-11-29 | 编码区间 MED120428~EXP120447 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED120428', '客房清扫与铺床', '["客房清扫"]', 'METHOD', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120429', '卫生间清洁与消毒', '["卫生间消毒"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120430', '布草更换与床品标准', '["布草更换"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120431', '客用品补充与摆放', '["客用品补充"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120432', '查退房与遗留物品报告', '["查退房"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120433', '住客房与空房差异服务', '["住客房服务"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120434', '免打扰与进房规范', '["进房规范"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120435', '客房杯具消毒', '["杯具消毒"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120436', '家具地毯除尘保养', '["家具保养"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120437', '布草车管理与用量控制', '["布草车管理"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120438', '客房报修发现与工程单提交', '["客房报修"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120439', '客房酒水消耗登记', '["酒水登记"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120440', '失物保管与移交', '["失物移交"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120441', '客房安全检查与消防常识', '["客房安全"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120442', '清扫顺序与挂牌规划', '["清扫顺序"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120443', '婴幼儿用品与特殊布件处理', '["婴幼儿用品"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120444', '宠物房与异味处理规范', '["宠物房处理"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120445', '节能关灯与窗帘规范', '["节能规范"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120446', '敲门礼仪与客房服务用语', '["敲门礼仪"]', 'SKILL', NULL, '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('EXP120447', '有酒店客房经验与查房合格率达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["客房服务一年以上","查房合格率达标"]}', '["JC-1J9FOG9WVT"]', 'LLM_GEN', 'SK120347', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED120428 客房清扫与铺床 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120429 卫生间清洁与消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120430 布草更换与床品标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120431 客用品补充与摆放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120432 查退房与遗留物品报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120433 住客房与空房差异服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120434 免打扰与进房规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120435 客房杯具消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120436 家具地毯除尘保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120437 布草车管理与用量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120438 客房报修发现与工程单提交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120439 客房酒水消耗登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120440 失物保管与移交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120441 客房安全检查与消防常识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120442 清扫顺序与挂牌规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120443 婴幼儿用品与特殊布件处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120444 宠物房与异味处理规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120445 节能关灯与窗帘规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120446 敲门礼仪与客房服务用语 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120447 有酒店客房经验与查房合格率达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 客房主管（职位码: JC-1L6NT0XTA7）| 2026-11-29 | 编码区间 SK120448~EXP120466 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120448', '客房排班与楼层分配', '["客房排班"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120449', '查房与质量评分', '["查房评分"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120450', '客房物资盘点申领', '["客房物资盘点"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120451', '布草送洗与交接核对', '["布草送洗"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120452', '工程报修跟进与验收', '["报修验收"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120453', 'VIP房与大修房安排', '["VIP房安排"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120454', '楼层钥匙与万能钥匙管理', '["钥匙管理"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120455', '异常访客与楼层安全识别', '["异常访客识别"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120456', '客房部培训与实操考核', '["客房培训"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120457', '物品损坏定责与赔偿处理', '["损坏定责"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120458', '淡旺季人力弹性调配', '["弹性调配"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120459', '客房卫生检查表管理', '["检查表管理"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120460', '房态更新与前台的协同', '["房态更新"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120461', '客房能耗与用品成本', '["客房成本"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120462', '虫害防治配合与记录', '["虫害防治"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120463', '布件报废与库存置换', '["布件报废"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120464', '新员工清扫实操带教', '["清扫带教"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120465', '员工宿舍与后勤事务', '["后勤事务"]', 'SKILL', NULL, '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('EXP120466', '有客房主管经验与质检达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["客房主管一年以上","质检成绩达标"]}', '["JC-1L6NT0XTA7"]', 'LLM_GEN', 'SK120347', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120448 客房排班与楼层分配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120449 查房与质量评分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120450 客房物资盘点申领 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120451 布草送洗与交接核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120452 工程报修跟进与验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120453 VIP房与大修房安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120454 楼层钥匙与万能钥匙管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120455 异常访客与楼层安全识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120456 客房部培训与实操考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120457 物品损坏定责与赔偿处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120458 淡旺季人力弹性调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120459 客房卫生检查表管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120460 房态更新与前台的协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120461 客房能耗与用品成本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120462 虫害防治配合与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120463 布件报废与库存置换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120464 新员工清扫实操带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120465 员工宿舍与后勤事务 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120466 有客房主管经验与质检达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 客房部布草员（职位码: JC-1AWD5NTZ4T）| 2026-11-29 | 编码区间 SK120467~EXP120485 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120467', '布草分类收发', '["布草收发"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120468', '污染与报废布草分拣', '["污染分拣"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120469', '布草数量清点与交接', '["布草清点"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120470', '洗涤质量检查', '["洗涤质检"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120471', '布草储存与防潮', '["布草储存"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120472', '楼层送房与备量管理', '["楼层备量"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120473', '布草盘点与月度报表', '["布草盘点"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120474', '洗涤剂与漂洗常识', '["洗涤常识"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('MED120475', '特殊污渍预处理', '["污渍预处理"]', 'METHOD', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120476', '布草车清洁维护', '["布草车维护"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120477', '与洗衣房的账目核对', '["洗衣账目"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120478', '客衣收发与标签核对', '["客衣收发"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120479', '脏净分离与交叉感染防控', '["脏净分离"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120480', '布草寿命记录与更新建议', '["布草寿命"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120481', '宴会布草应急调拨', '["宴会布草调拨"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120482', '储藏室温湿度与防火管理', '["储藏室管理"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120483', '季度大盘点与盈亏分析', '["大盘点分析"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120484', '洗房耗材领用登记', '["耗材领用"]', 'SKILL', NULL, '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('EXP120485', '有酒店布草房经验与差异率达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["布草房两年以上","账实差异率达标"]}', '["JC-1AWD5NTZ4T"]', 'LLM_GEN', 'SK120347', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120467 布草分类收发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120468 污染与报废布草分拣 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120469 布草数量清点与交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120470 洗涤质量检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120471 布草储存与防潮 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120472 楼层送房与备量管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120473 布草盘点与月度报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120474 洗涤剂与漂洗常识 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120475 特殊污渍预处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120476 布草车清洁维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120477 与洗衣房的账目核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120478 客衣收发与标签核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120479 脏净分离与交叉感染防控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120480 布草寿命记录与更新建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120481 宴会布草应急调拨 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120482 储藏室温湿度与防火管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120483 季度大盘点与盈亏分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120484 洗房耗材领用登记 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120485 有酒店布草房经验与差异率达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 客房部文员（职位码: JC-DGKMXV15S）| 2026-11-29 | 编码区间 SK120486~EXP120505 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120486', '客房部文书记录与归档', '["文书记录"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120487', '报修单与工程单流转', '["工程单流转"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120488', '客房部排班表编制', '["排班表编制"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120489', '物品申领与库存台账', '["库存台账"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120490', '客房部例会记录', '["例会记录"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('TOL120491', '失物登记与失物系统', '["失物系统"]', 'TOOL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120492', '员工考勤统计', '["考勤统计"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120493', '客房状态表更新', '["房态表更新"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120494', '部门耗材成本统计', '["成本统计"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120495', '与前厅财务的单据传递', '["单据传递"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('TOL120496', '办公软件与报表制作', '["报表制作"]', 'TOOL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120497', '内部通知与公告发布', '["通知发布"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120498', '客房部培训档案管理', '["培训档案"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120499', '布草洗涤费用对账', '["洗涤对账"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120500', '客房部月度数据汇总', '["月度汇总"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120501', '物料到货验收登记', '["到货登记"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120502', '供应商档案与合同管理', '["供应商档案"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120503', '客史资料保密管理', '["资料保密"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120504', '多部门协同与电话礼仪', '["电话礼仪"]', 'SKILL', NULL, '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('EXP120505', '有酒店文职经验与Office熟练', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["酒店文员一年以上","办公软件熟练"]}', '["JC-DGKMXV15S"]', 'LLM_GEN', 'SK120347', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120486 客房部文书记录与归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120487 报修单与工程单流转 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120488 客房部排班表编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120489 物品申领与库存台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120490 客房部例会记录 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120491 失物登记与失物系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120492 员工考勤统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120493 客房状态表更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120494 部门耗材成本统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120495 与前厅财务的单据传递 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120496 办公软件与报表制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120497 内部通知与公告发布 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120498 客房部培训档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120499 布草洗涤费用对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120500 客房部月度数据汇总 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120501 物料到货验收登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120502 供应商档案与合同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120503 客史资料保密管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120504 多部门协同与电话礼仪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120505 有酒店文职经验与Office熟练 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 PA经理（职位码: JC-2MT6W3HRJ5）| 2026-11-29 | 编码区间 SK120506~EXP120524 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120506', '公区清洁计划与标准', '["公区清洁计划"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('MED120507', '大堂地面养护与晶面处理', '["晶面处理"]', 'METHOD', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120508', '公区卫生间清洁巡检', '["公区卫生间"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120509', '外包清洁商管理与考核', '["外包清洁考核"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('TOL120510', '清洁剂与清洁机械管理', '["清洁设备管理"]', 'TOOL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120511', '高空与外墙清洁安全', '["高空清洁安全"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120512', '石材地毯养护计划', '["石材地毯养护"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120513', '公区虫害防治', '["公区虫害"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120514', '消杀作业与疫情应急预案', '["疫情消杀"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120515', 'PA团队排班与督导', '["PA排班"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120516', '清洁质量抽检评分', '["清洁抽检"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120517', '大型活动公区保障', '["活动公区保障"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120518', '清洁耗材成本控制', '["清洁成本"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120519', '设施缺陷巡查与工程联动', '["设施缺陷巡查"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120520', '雨雪天气公区防滑处置', '["雨雪防滑"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120521', '玻璃幕墙与灯具清洁', '["玻璃灯具清洁"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120522', '垃圾分类与清运合同管理', '["垃圾分类清运"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120523', '水景泳池周边清洁安全', '["水景清洁安全"]', 'SKILL', NULL, '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('EXP120524', '有酒店PA管理经验与外包考核经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["PA管理两年以上","外包考核经验"]}', '["JC-2MT6W3HRJ5"]', 'LLM_GEN', 'SK120347', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120506 公区清洁计划与标准 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120507 大堂地面养护与晶面处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120508 公区卫生间清洁巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120509 外包清洁商管理与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120510 清洁剂与清洁机械管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120511 高空与外墙清洁安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120512 石材地毯养护计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120513 公区虫害防治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120514 消杀作业与疫情应急预案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120515 PA团队排班与督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120516 清洁质量抽检评分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120517 大型活动公区保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120518 清洁耗材成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120519 设施缺陷巡查与工程联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120520 雨雪天气公区防滑处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120521 玻璃幕墙与灯具清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120522 垃圾分类与清运合同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120523 水景泳池周边清洁安全 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120524 有酒店PA管理经验与外包考核经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 客房环境主管（职位码: JC-2OTGFGQFTG）| 2026-11-29 | 编码区间 SK120525~EXP120544 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120525', '环境质量标准与巡检路线', '["环境巡检"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120526', '空气质量与异味管控', '["异味管控"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120527', '客房与公区消杀计划', '["消杀计划"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120528', '环境卫生检测与报告', '["环境检测"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120529', '清洁标准化SOP制定', '["清洁SOP"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120530', '环境用品选型与安全评估', '["环境用品选型"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120531', '除四害与药械安全', '["除四害药械"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120532', '隔音照明舒适度改善', '["舒适度改善"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120533', '环境类投诉处理', '["环境投诉"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120534', '节能减排与绿色酒店创建', '["绿色酒店"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120535', '环境整改闭环跟踪', '["整改闭环"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120536', '新风与空调滤网更换计划', '["新风滤网"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120537', '水质与二次供水检测配合', '["水质检测"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120538', '室内空气治理与甲醛防控', '["甲醛防控"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120539', '洗衣排放与环保合规', '["环保合规"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120540', '环境卫生培训课程', '["环境培训"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('TOL120541', '检测仪器使用与记录', '["检测仪器"]', 'TOOL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120542', '布草洗涤质量环境抽查', '["洗涤环境抽查"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120543', '隔音门缝与密封检查', '["隔音密封检查"]', 'SKILL', NULL, '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('EXP120544', '有星评或集团质检对接经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["环境管理两年以上","质检迎检经验"]}', '["JC-2OTGFGQFTG"]', 'LLM_GEN', 'SK120347', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120525 环境质量标准与巡检路线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120526 空气质量与异味管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120527 客房与公区消杀计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120528 环境卫生检测与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120529 清洁标准化SOP制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120530 环境用品选型与安全评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120531 除四害与药械安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120532 隔音照明舒适度改善 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120533 环境类投诉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120534 节能减排与绿色酒店创建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120535 环境整改闭环跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120536 新风与空调滤网更换计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120537 水质与二次供水检测配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120538 室内空气治理与甲醛防控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120539 洗衣排放与环保合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120540 环境卫生培训课程 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120541 检测仪器使用与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120542 布草洗涤质量环境抽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120543 隔音门缝与密封检查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120544 有星评或集团质检对接经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 预订部主管（职位码: JC-2JT3MSROSH）| 2026-11-29 | 编码区间 SK120545~EXP120564 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120545', '房量预测与收益建议', '["房量预测"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120546', '预订单录入与确认', '["预订单确认"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120547', 'OTA渠道订单处理', '["OTA订单"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120548', '超售控制与补救安置', '["超售控制"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120549', '团队预订与会议室档期', '["团队预订"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120550', '价格政策与房型差价执行', '["价格政策"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120551', '预订变更与取消处理', '["预订变更"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120552', '渠道对账与佣金核对', '["渠道对账"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120553', '特殊要求备注传递', '["特殊要求传递"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120554', '协议公司与长包房管理', '["协议公司管理"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120555', '预订报表与数据统计', '["预订报表"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120556', '促销房量投放策略', '["促销房量"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120557', '团队房与销售部协同', '["团队房协同"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120558', '预订话术与电话礼仪培训', '["预订话术培训"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120559', '会员房价与积分权益执行', '["会员权益执行"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120560', '节假日房量封顶策略', '["房量封顶"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120561', '无障碍房与特殊房型安排', '["特殊房型安排"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120562', '预订纠纷与平台申诉处理', '["平台申诉"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120563', '多语言邮件确认与回复', '["多语言邮件"]', 'SKILL', NULL, '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('EXP120564', '有收益管理与OTA运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["预订部两年以上","超售零赔付"]}', '["JC-2JT3MSROSH"]', 'LLM_GEN', 'SK120348', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120545 房量预测与收益建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120546 预订单录入与确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120547 OTA渠道订单处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120548 超售控制与补救安置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120549 团队预订与会议室档期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120550 价格政策与房型差价执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120551 预订变更与取消处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120552 渠道对账与佣金核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120553 特殊要求备注传递 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120554 协议公司与长包房管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120555 预订报表与数据统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120556 促销房量投放策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120557 团队房与销售部协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120558 预订话术与电话礼仪培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120559 会员房价与积分权益执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120560 节假日房量封顶策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120561 无障碍房与特殊房型安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120562 预订纠纷与平台申诉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120563 多语言邮件确认与回复 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120564 有收益管理与OTA运营经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 总机主管（职位码: JC-1BKE5IZ41E）| 2026-11-29 | 编码区间 SK120565~EXP120583 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120565', '话务接听与转接规范', '["话务接听"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120566', '叫醒服务登记与执行', '["叫醒登记执行"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120567', '留言系统与信息传递', '["留言系统"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120568', '话务量统计与排班', '["话务排班"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120569', '紧急电话与应急联动', '["紧急电话联动"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120570', '电话收费与账务登记', '["电话账务"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120571', '话务员服务用语培训', '["话务培训"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120572', '寻呼与内部通讯调度', '["内部通讯"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120573', '客人查询与保密原则', '["查询保密"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120574', '与前台工程部的联动转接', '["联动转接"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('TOL120575', '话务设备维护与报修', '["话务设备"]', 'TOOL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120576', '多语言话务与翻译协助', '["多语言话务"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120577', '免打扰与勿扰设置管理', '["勿扰设置"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120578', '话务录音与质检', '["话务质检"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120579', '夜间话务值守安排', '["夜间值守安排"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120580', '话务知识库与常见问题应答', '["话务知识库"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120581', '叫醒异常与客房部追踪', '["叫醒异常追踪"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('SK120582', '话务台账与交接班规范', '["话务台账"]', 'SKILL', NULL, '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL),
  ('EXP120583', '有酒店总机管理经验与响应达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["总机管理一年以上","接通率达标"]}', '["JC-1BKE5IZ41E"]', 'LLM_GEN', 'SK120348', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120565 话务接听与转接规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120566 叫醒服务登记与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120567 留言系统与信息传递 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120568 话务量统计与排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120569 紧急电话与应急联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120570 电话收费与账务登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120571 话务员服务用语培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120572 寻呼与内部通讯调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120573 客人查询与保密原则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120574 与前台工程部的联动转接 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120575 话务设备维护与报修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120576 多语言话务与翻译协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120577 免打扰与勿扰设置管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120578 话务录音与质检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120579 夜间话务值守安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120580 话务知识库与常见问题应答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120581 叫醒异常与客房部追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120582 话务台账与交接班规范 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120583 有酒店总机管理经验与响应达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 宾客服务支持经理（职位码: JC-2P9WZQIC1L）| 2026-11-29 | 编码区间 SK120584~EXP120600 | 来源清单 - | 覆盖: 新建17词复用3词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120584', '宾客旅程触点管理', '["宾客旅程"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120585', '好评引导与点评回复', '["点评回复"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120586', '服务补救与补偿标准', '["服务补救"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120587', '跨部门服务协调机制', '["服务协调机制"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120588', '宾客数据分析与报告', '["宾客数据分析"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120589', '服务标准迭代与SOP更新', '["SOP更新"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120590', '宾客忠诚计划运营', '["忠诚计划"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120591', '一线服务培训课程', '["服务培训课程"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120592', 'OTA评分提升专项', '["评分提升专项"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120593', '宾客生日与里程碑关怀', '["里程碑关怀"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120594', '服务创新案例收集推广', '["服务创新案例"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120595', '差评舆情与平台应对', '["舆情应对"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120596', '高价值客户识别与接待', '["高价值客户"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120597', '服务之星评选与激励', '["服务之星评选"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120598', '淡旺季服务波动应对', '["淡旺季波动"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120599', '宾客隐私与信息安全保护', '["隐私保护"]', 'SKILL', NULL, '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('EXP120600', '有酒店宾客体验管理经验与评分提升成果', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["宾客服务两年以上","有评分提升成果"]}', '["JC-2P9WZQIC1L"]', 'LLM_GEN', 'SK120346', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120584 宾客旅程触点管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120585 好评引导与点评回复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120586 服务补救与补偿标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120587 跨部门服务协调机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120588 宾客数据分析与报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120589 服务标准迭代与SOP更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120590 宾客忠诚计划运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120591 一线服务培训课程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120592 OTA评分提升专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120593 宾客生日与里程碑关怀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120594 服务创新案例收集推广 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120595 差评舆情与平台应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120596 高价值客户识别与接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120597 服务之星评选与激励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120598 淡旺季服务波动应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120599 宾客隐私与信息安全保护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120600 有酒店宾客体验管理经验与评分提升成果 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 行政管家（职位码: JC-1H3V8E7HV6）| 2026-11-29 | 编码区间 SK120601~SK120620 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120601', '客房部预算与人工成本', '["客房预算"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120602', '楼层检查与样板房管理', '["样板房管理"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120603', '客房资产与家具台账', '["资产台账"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120604', '客房制度与服务手册修订', '["手册修订"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120605', '年度大修与工程计划', '["年度大修计划"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120606', '客房用品采购与合同', '["用品采购合同"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120607', '客房部人事与晋升评定', '["晋升评定"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120608', '星评与集团质检迎检', '["质检迎检"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120609', '出租率联动的保洁调度', '["出租率联动"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120610', '外包保洁与洗涤合同管理', '["外包合同管理"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120611', '客房部钥匙与安全体系', '["钥匙体系"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120612', '客房筹开与改造经验', '["筹开经验"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120613', '客房质量季度审计', '["季度审计"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120614', '布草生命周期与采购计划', '["布草采购计划"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120615', '客房异味与湿度治理', '["湿度治理"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120616', '楼层主管培养与考核', '["主管培养"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120617', '绿色客房与一次性用品管控', '["一次性用品管控"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120618', '自然灾害与客房应急预案', '["自然灾害预案"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('TOL120619', '客房智能设备与机器人管理', '["智能设备管理"]', 'TOOL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL),
  ('SK120620', '保险箱与客房安全设施巡检', '["保险箱巡检"]', 'SKILL', NULL, '["JC-1H3V8E7HV6"]', 'LLM_GEN', 'SK120347', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120601 客房部预算与人工成本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120602 楼层检查与样板房管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120603 客房资产与家具台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120604 客房制度与服务手册修订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120605 年度大修与工程计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120606 客房用品采购与合同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120607 客房部人事与晋升评定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120608 星评与集团质检迎检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120609 出租率联动的保洁调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120610 外包保洁与洗涤合同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120611 客房部钥匙与安全体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120612 客房筹开与改造经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120613 客房质量季度审计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120614 布草生命周期与采购计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120615 客房异味与湿度治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120616 楼层主管培养与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120617 绿色客房与一次性用品管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120618 自然灾害与客房应急预案 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120619 客房智能设备与机器人管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120620 保险箱与客房安全设施巡检 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 洗衣房服务员（职位码: JC-HYG6GI3QT）| 2026-11-29 | 编码区间 SK120621~EXP120640 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120621', '客衣收发与打号', '["客衣打号"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120622', '洗涤分类与程序选择', '["洗涤程序"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('MED120623', '熨烫与定型', '["熨烫定型"]', 'METHOD', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('TOL120624', '洗衣设备操作', '[]', 'TOOL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('MED120625', '去渍处理', '[]', 'METHOD', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120626', '干洗与水洗分离', '["干洗水洗"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120627', '化学品防护与洗衣房安全', '["化学品防护"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120628', '洗涤质量检查与返洗', '["返洗处理"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120629', '交接单据与洗衣计费', '["洗衣计费"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120630', '快洗服务与时效承诺', '["快洗时效"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120631', '织物破损与赔付登记', '["破损赔付"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120632', '毛絮清理与设备清洁', '["毛絮清理"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120633', '大宗布草批量洗涤', '["布草批量洗涤"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120634', '烘干温度与缩水防控', '["缩水防控"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120635', '特殊面料护理', '[]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120636', '洗涤溶剂与环保排放', '["溶剂环保"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120637', '高峰期洗涤排程', '["洗涤排程"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120638', '与客房部的送衣衔接', '["送衣衔接"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120639', '洗涤标签与洗护说明识别', '["洗护标签"]', 'SKILL', NULL, '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('EXP120640', '有酒店洗衣房经验与客衣零差错', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["洗衣房一年以上","客衣零差错"]}', '["JC-HYG6GI3QT"]', 'LLM_GEN', 'SK120349', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120621 客衣收发与打号 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120622 洗涤分类与程序选择 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120623 熨烫与定型 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120624 洗衣设备操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120625 去渍处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120626 干洗与水洗分离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120627 化学品防护与洗衣房安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120628 洗涤质量检查与返洗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120629 交接单据与洗衣计费 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120630 快洗服务与时效承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120631 织物破损与赔付登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120632 毛絮清理与设备清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120633 大宗布草批量洗涤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120634 烘干温度与缩水防控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120635 特殊面料护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120636 洗涤溶剂与环保排放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120637 高峰期洗涤排程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120638 与客房部的送衣衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120639 洗涤标签与洗护说明识别 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120640 有酒店洗衣房经验与客衣零差错 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 洗衣房经理（职位码: LI-1SPF28YEEA）| 2026-11-29 | 编码区间 SK120641~MED120660 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120641', '洗衣房产能与排产', '["洗衣排产"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120642', '洗涤成本与单件成本核算', '["洗涤成本核算"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120643', '洗涤合同与外包比价', '["洗涤合同"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120644', '洗衣房班组管理', '["洗衣班组管理"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120645', '返洗率控制与质量标准', '["返洗率控制"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120646', '洗衣设备维保与大修计划', '["洗衣设备维保"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120647', '客衣纠纷与高值赔付处理', '["高值赔付"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120648', '洗涤剂采购与库存', '["洗涤剂采购"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120649', '蒸气安全与防火防爆', '["蒸气安全"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120650', '布草流转与各部门协调', '["布草流转协调"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120651', '洗衣房报表与KPI管理', '["洗衣KPI"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120652', '新设备选型与投资测算', '["设备选型测算"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120653', '排污许可与环保合规', '["排污许可"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120654', '客衣时效与服务标准提升', '["时效提升"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120655', '水洗干洗工艺路线优化', '["工艺优化"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120656', '员工劳保与工伤防护', '["劳保防护"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120657', '洗衣房布局与动线设计', '["洗衣动线"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('SK120658', '质量追溯与流程单管理', '["质量追溯"]', 'SKILL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('TOL120659', '客衣条码系统使用', '["客衣条码系统"]', 'TOOL', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL),
  ('MED120660', '织补与简单缝纫支持', '["织补缝纫"]', 'METHOD', NULL, '["LI-1SPF28YEEA"]', 'LLM_GEN', 'SK120349', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120641 洗衣房产能与排产 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120642 洗涤成本与单件成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120643 洗涤合同与外包比价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120644 洗衣房班组管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120645 返洗率控制与质量标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120646 洗衣设备维保与大修计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120647 客衣纠纷与高值赔付处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120648 洗涤剂采购与库存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120649 蒸气安全与防火防爆 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120650 布草流转与各部门协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120651 洗衣房报表与KPI管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120652 新设备选型与投资测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120653 排污许可与环保合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120654 客衣时效与服务标准提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120655 水洗干洗工艺路线优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120656 员工劳保与工伤防护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120657 洗衣房布局与动线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120658 质量追溯与流程单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120659 客衣条码系统使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED120660 织补与简单缝纫支持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 会议服务员（职位码: JC-2NNISC0CQ7）| 2026-11-29 | 编码区间 SK120661~EXP120679 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120661', '会场布置与台型摆放', '["会场布置"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120662', '会议茶歇准备与补给', '["会议茶歇"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('TOL120663', '话筒投影会议设备协助', '["会议设备协助"]', 'TOOL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120664', '会议签到与指引', '["会议签到"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120665', '会议用水续添与补给', '["用水补给"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120666', '会中巡场与应急响应', '["会中巡场"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120667', '会后撤场与复位', '["会后撤场"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120668', '横幅席卡与背景板布置', '["横幅席卡"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120669', '会议与宴会转场衔接', '["会议转场"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120670', '会议物资清点回收', '["物资清点回收"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120671', '会场灯光空调环境调节', '["会场环境调节"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120672', '相邻会场隔音与秩序', '["相邻会场秩序"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120673', '贵宾会议服务与保密意识', '["会议保密"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120674', '会场消防与安全通道检查', '["会场安全检查"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120675', '视频会议与网络支持配合', '["视频会议支持"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120676', '会议用品租借与计费登记', '["会议租借计费"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120677', '多会场并行调度配合', '["多会场调度"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('SK120678', '会议纪要与交接记录', '["会议交接记录"]', 'SKILL', NULL, '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL),
  ('EXP120679', '有大型年会会议服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["会议服务一年以上","百人以上会执行经验"]}', '["JC-2NNISC0CQ7"]', 'LLM_GEN', 'SK120350', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120661 会场布置与台型摆放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120662 会议茶歇准备与补给 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL120663 话筒投影会议设备协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120664 会议签到与指引 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120665 会议用水续添与补给 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120666 会中巡场与应急响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120667 会后撤场与复位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120668 横幅席卡与背景板布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120669 会议与宴会转场衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120670 会议物资清点回收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120671 会场灯光空调环境调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120672 相邻会场隔音与秩序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120673 贵宾会议服务与保密意识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120674 会场消防与安全通道检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120675 视频会议与网络支持配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120676 会议用品租借与计费登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120677 多会场并行调度配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120678 会议纪要与交接记录 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120679 有大型年会会议服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-030 酒店·民宿 × 职位 管家（职位码: JC-1F7GOP80ZB）| 2026-11-29 | 编码区间 SK120680~EXP120699 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK120680', '宾客入住全程陪同', '["入住陪同"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120681', '行李搬运与房间介绍', '["行李搬运介绍"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120682', '定制服务与个性化安排', '["定制服务"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120683', '需求预判与主动服务', '["主动服务"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120684', '餐饮预订与行程代订', '["行程代订"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120685', '民宿客房打扫与布草更换', '["民宿打扫"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120686', '门锁密码与钥匙管理', '["门锁密码管理"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120687', '民宿设备操作指导', '["民宿设备指导"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120688', '周边游玩推荐与攻略', '["周边攻略"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120689', '退房查房与押金结算', '["退房结算"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120690', '评价引导与复购维护', '["复购维护"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120691', '民宿安全与消防检查', '["民宿安全检查"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120692', '平台订单与房东沟通', '["房东沟通"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120693', '耗品补充与采购清单', '["耗品采购清单"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120694', '服务日志与偏好档案', '["偏好档案"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120695', '品牌调性与讲解话术', '["讲解话术"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120696', '突发客诉与平台申诉', '["平台申诉处理"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120697', '宠物入住与特殊客群接待', '["特殊客群接待"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('SK120698', '夜间值守与远程响应', '["夜间值守响应"]', 'SKILL', NULL, '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL),
  ('EXP120699', '有高端管家或民宿主理经验与高好评率', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["管家或民宿一年以上","好评率95以上"]}', '["JC-1F7GOP80ZB"]', 'LLM_GEN', 'SK120346', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK120680 宾客入住全程陪同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120681 行李搬运与房间介绍 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120682 定制服务与个性化安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120683 需求预判与主动服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120684 餐饮预订与行程代订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120685 民宿客房打扫与布草更换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120686 门锁密码与钥匙管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120687 民宿设备操作指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120688 周边游玩推荐与攻略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120689 退房查房与押金结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120690 评价引导与复购维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120691 民宿安全与消防检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120692 平台订单与房东沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120693 耗品补充与采购清单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120694 服务日志与偏好档案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120695 品牌调性与讲解话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120696 突发客诉与平台申诉 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120697 宠物入住与特殊客群接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK120698 夜间值守与远程响应 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP120699 有高端管家或民宿主理经验与高好评率 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100012] BOSS-030 酒店·民宿 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-030_酒店·民宿.sql
-- BATCH: 行业 BOSS-030 酒店·民宿 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420172~EXP420189 | 来源清单 [998100012] | 覆盖: 18条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽; 行政管家/洗衣房经理原缺L2关联已补
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420172', 'PMS 系统操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"熟练操作 2 种以上酒店 PMS 系统并独立过账"}', '["JC-16P706P0SJ"]', 'MINED', 'SK120346', 3, 2, '[998100012]'),
  ('EXP420173', '前厅交班审计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行 6 个月以上前厅交班与夜审"}', '["JC-16911V8820"]', 'MINED', 'SK120346', 3, 2, '[998100012]'),
  ('EXP420174', '金钥匙服务标准执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"按金钥匙标准服务 1 年以上且无有效投诉"}', '["JC-1GK8LQ6O37"]', 'MINED', 'SK120346', 3, 2, '[998100012]'),
  ('EXP420175', '团队接待统筹经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 20 批次以上团队客人的接待统筹"}', '["JC-16O6LB62SL"]', 'MINED', 'SK120346', 3, 2, '[998100012]'),
  ('EXP420176', '客房做床查房经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 20 间/天以上做床并查房合格率达标"}', '["JC-1J9FOG9WVT"]', 'MINED', 'SK120347', 3, 2, '[998100012]'),
  ('EXP420177', '客房质检评分经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责客房质检评分体系运行 6 个月以上"}', '["JC-1L6NT0XTA7"]', 'MINED', 'SK120347', 3, 2, '[998100012]'),
  ('EXP420178', '布草洗涤交接经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责布草收发交接 6 个月以上差异率达标"}', '["JC-1AWD5NTZ4T"]', 'MINED', 'SK120349', 3, 2, '[998100012]'),
  ('EXP420179', '房态报表制作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 6 个月以上房态与物资报表制作"}', '["JC-DGKMXV15S"]', 'MINED', 'SK120347', 3, 2, '[998100012]'),
  ('EXP420180', '公区清洁外包管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 2 家以上公区清洁外包并完成考核"}', '["JC-2MT6W3HRJ5"]', 'MINED', 'SK120347', 3, 2, '[998100012]'),
  ('EXP420181', '星评质检迎检经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 2 次以上星评或集团质检迎检并通过"}', '["JC-2OTGFGQFTG"]', 'MINED', 'SK120347', 3, 2, '[998100012]'),
  ('EXP420182', 'OTA 渠道运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营 3 个以上 OTA 渠道并提升评分与转化"}', '["JC-2JT3MSROSH"]', 'MINED', 'SK120348', 3, 2, '[998100012]'),
  ('EXP420183', '酒店总机话务管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 1 条以上总机话务线并响应达标"}', '["JC-1BKE5IZ41E"]', 'MINED', 'SK120348', 3, 2, '[998100012]'),
  ('EXP420184', '宾客投诉跟进经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"闭环处理 50 起以上宾客投诉且满意度回升"}', '["JC-2P9WZQIC1L"]', 'MINED', 'SK120346', 3, 2, '[998100012]'),
  ('EXP420185', '客衣洗涤分类处理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 1000 件以上客衣分类洗涤零差错"}', '["JC-HYG6GI3QT"]', 'MINED', 'SK120349', 3, 2, '[998100012]'),
  ('EXP420186', '宴会厅摆台服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 30 场以上宴会厅摆台与现场服务"}', '["JC-2NNISC0CQ7"]', 'MINED', 'SK120350', 3, 2, '[998100012]'),
  ('EXP420187', '民宿线上接待运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营民宿线上接待 1 年以上好评率 95% 以上"}', '["JC-1F7GOP80ZB"]', 'MINED', 'SK120346', 3, 2, '[998100012]'),
  ('EXP420188', '行政酒廊服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在行政酒廊独立服务 1 年以上无有效投诉"}', '["JC-1H3V8E7HV6"]', 'MINED', 'SK120346', 3, 2, '[998100012]'),
  ('EXP420189', '洗衣房产能管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理洗衣房产能与排期 6 个月以上达成率达标"}', '["LI-1SPF28YEEA"]', 'MINED', 'SK120349', 3, 2, '[998100012]');
COMMIT;
-- [REVIEW] EXP420172 PMS 系统操作经验 待人工复核
-- [REVIEW] EXP420173 前厅交班审计经验 待人工复核
-- [REVIEW] EXP420174 金钥匙服务标准执行经验 待人工复核
-- [REVIEW] EXP420175 团队接待统筹经验 待人工复核
-- [REVIEW] EXP420176 客房做床查房经验 待人工复核
-- [REVIEW] EXP420177 客房质检评分经验 待人工复核
-- [REVIEW] EXP420178 布草洗涤交接经验 待人工复核
-- [REVIEW] EXP420179 房态报表制作经验 待人工复核
-- [REVIEW] EXP420180 公区清洁外包管理经验 待人工复核
-- [REVIEW] EXP420181 星评质检迎检经验 待人工复核
-- [REVIEW] EXP420182 OTA 渠道运营经验 待人工复核
-- [REVIEW] EXP420183 酒店总机话务管理经验 待人工复核
-- [REVIEW] EXP420184 宾客投诉跟进经验 待人工复核
-- [REVIEW] EXP420185 客衣洗涤分类处理经验 待人工复核
-- [REVIEW] EXP420186 宴会厅摆台服务经验 待人工复核
-- [REVIEW] EXP420187 民宿线上接待运营经验 待人工复核
-- [REVIEW] EXP420188 行政酒廊服务经验 待人工复核
-- [REVIEW] EXP420189 洗衣房产能管理经验 待人工复核
