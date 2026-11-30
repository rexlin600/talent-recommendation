-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-036 婚庆·摄影 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK122894~SK122901 | 来源清单 [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf | 覆盖: 行业根+7个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122894', '婚庆·摄影技能域', '["婚庆摄影技能树"]', 'SKILL', NULL, '["LI-2EBLXBNEX9","FJ-2KVQE9VXNN","LI-16W0GJ3OLJ"]', 'STANDARD', NULL, 1, 2, '[992000010]'),
  ('SK122895', '婚礼策划统筹', '[]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122894', 2, 2, '[992000010]'),
  ('SK122896', '花艺与现场布置', '[]', 'SKILL', NULL, '["FJ-2KVQE9VXNN","LI-16W0GJ3OLJ","LI-1NB6L5HL46"]', 'STANDARD', 'SK122894', 2, 2, '[992000010]'),
  ('SK122897', '婚礼礼仪与宴会运营', '[]', 'SKILL', NULL, '["JM-EXUS9B1P0","LI-2A2R6PDHJ5","LI-2H6TE0QVSW"]', 'STANDARD', 'SK122894', 2, 2, '[992000010]'),
  ('SK122898', '婚宴销售', '[]', 'SKILL', NULL, '["JC-22R14696RJ","JC-12F4995Y9Z"]', 'STANDARD', 'SK122894', 2, 2, '[992000010]'),
  ('SK122899', '新娘造型跟妆', '[]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122894', 2, 2, '[992000010]'),
  ('SK122900', '婚礼摄影摄像', '[]', 'SKILL', NULL, '["JC-18AOPCHT42","JC-2I4OEZEAON"]', 'STANDARD', 'SK122894', 2, 2, '[992000010]'),
  ('SK122901', '门店写真与旅拍', '[]', 'SKILL', NULL, '["JC-17GWA2K85O","JC-1QJ3AXUADE"]', 'STANDARD', 'SK122894', 2, 2, '[992000010]');
COMMIT;
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 婚礼策划师（职位码: LI-2EBLXBNEX9）| 2026-11-29 | 编码区间 SK122902~SK122920 | 来源清单 [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122902', '新人需求访谈与主题定位', '["需求主题定位"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122903', '婚礼方案与流程设计', '["婚礼方案设计"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122904', '婚庆服务合同签订与条款说明', '["婚庆合同签订"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122905', '婚礼预算拆解与费用清单', '["婚礼预算拆解"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122906', '场地勘景与酒店对接', '["场地勘景对接"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122907', '四大金刚统筹与档期锁定', '["四大金刚统筹"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'LLM_GEN', 'SK122895', 3, 2, NULL),
  ('SK122908', '婚礼时间轴与彩排安排', '["婚礼时间轴彩排"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122909', '现场安全与消防通道确认', '["现场安全确认"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122910', '应急预案与雨天备案', '["应急雨天备案"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122911', '婚礼物料清单与进场管理', '["物料进场管理"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122912', '婚礼当天总控与调度', '["当天总控调度"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122913', '服务验收与尾款结算', '["验收尾款结算"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000003]'),
  ('SK122914', '婚礼复盘与满意度回访', '["复盘满意度回访"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122915', '新人隐私与影像授权确认', '["隐私影像授权"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122916', '定制主题与创意提案', '["定制创意提案"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'LLM_GEN', 'SK122895', 3, 2, NULL),
  ('EXP122917', '有婚礼策划经验与执行场次', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["策划两年以上","百场执行经验"]}', '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122918', '临时改需求与加项处理', '["改需求加项处理"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000003]'),
  ('SK122919', '婚品采购与质量把关', '["婚品采购把关"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'STANDARD', 'SK122895', 3, 2, '[992000010]'),
  ('SK122920', '多婚礼并行档期管理', '["并行档期管理"]', 'SKILL', NULL, '["LI-2EBLXBNEX9"]', 'LLM_GEN', 'SK122895', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122907 四大金刚统筹与档期锁定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122916 定制主题与创意提案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122920 多婚礼并行档期管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 婚礼/花艺（职位码: FJ-2KVQE9VXNN）| 2026-11-29 | 编码区间 SK122921~SK122940 | 来源清单 [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122921', '婚礼花艺方案与配色', '["花艺方案配色"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('MED122922', '手捧花与胸花制作', '["手捧胸花制作"]', 'METHOD', NULL, '["FJ-2KVQE9VXNN"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122923', '拱门与路引花艺搭建', '["拱门路引搭建"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122924', '主桌花与宾客桌花布置', '["主桌桌花布置"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122925', '舞台背景与花墙安装', '["花墙背景安装"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122926', '鲜花采购与养护醒花', '["鲜花采购养护"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122927', '仿真花与混合花材运用', '["仿真花材运用"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122928', '布置撤场与场地复原', '["布置撤场复原"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122929', '花材损耗与成本控制', '["花材成本控制"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122930', '婚礼日装花与补花应急', '["装花补花应急"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('EXP122931', '有婚礼花艺执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["婚礼花艺两年以上","百场布置经验"]}', '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('MED122932', '婚车花装饰与固定', '["婚车花装饰"]', 'METHOD', NULL, '["FJ-2KVQE9VXNN"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122933', '灯光与花艺氛围配合', '["灯光花艺配合"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122934', '吊顶与悬垂结构安全', '["吊顶悬垂安全"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122935', '花艺工具与耗材管理', '["花艺工具管理"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122936', '与策划师的方案对接', '["策划方案对接"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122937', '客户改稿与加项报价', '["改稿加项报价"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000003]'),
  ('SK122938', '季节花材替代方案', '["花材替代方案"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122939', '酒店进场时间与电梯报备', '["进场电梯报备"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122940', '撤场垃圾清运与押金退回', '["清运押金退回"]', 'SKILL', NULL, '["FJ-2KVQE9VXNN"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]');
COMMIT;
-- [REVIEW] MED122922 手捧花与胸花制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122926 鲜花采购与养护醒花 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122927 仿真花与混合花材运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122929 花材损耗与成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED122932 婚车花装饰与固定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122935 花艺工具与耗材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122938 季节花材替代方案 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 花艺设计师（职位码: LI-16W0GJ3OLJ）| 2026-11-29 | 编码区间 SK122941~SK122960 | 来源清单 [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122941', '花艺风格趋势研究', '["花艺风格研究"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('MED122942', '花艺手绘与效果图', '["花艺手绘效果"]', 'METHOD', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122943', '花材属性与季节性知识', '["花材季节属性"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122944', '花艺色彩理论与搭配', '["花艺色彩搭配"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122945', '架构花艺与装置设计', '["架构花艺设计"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122946', '宴会与商业空间花艺', '["商业空间花艺"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122947', '花艺成本核算与报价单', '["花艺成本报价"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122948', '花艺课程与沙龙授课', '["花艺沙龙授课"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('EXP122949', '有花艺设计经验与作品集', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["花艺设计两年以上","有婚礼作品集"]}', '["LI-16W0GJ3OLJ"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122950', '永生花与香薰蜡定制', '["永生花定制"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122951', '花艺样品间陈列更新', '["样品间陈列更新"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122952', '客户预算与方案平衡', '["预算方案平衡"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'STANDARD', 'SK122896', 3, 2, '[992000003]'),
  ('SK122953', '花艺竞品与市场调研', '["花艺竞品调研"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122954', '新婚礼花材测试与打样', '["新花材打样"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122955', '大型吊装花艺安全计算', '["吊装安全计算"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122956', '花艺摄影与作品拍摄', '["花艺作品拍摄"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122957', '跨门店花艺标准输出', '["花艺标准输出"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122958', '淡季花艺主题开发', '["淡季主题开发"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122959', '供应商花田与进口渠道', '["进口花材渠道"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122960', '婚礼花艺现场监造', '["花艺现场监造"]', 'SKILL', NULL, '["LI-16W0GJ3OLJ"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]');
COMMIT;
-- [REVIEW] SK122941 花艺风格趋势研究 | LLM_GEN 待人工补充来源
-- [REVIEW] MED122942 花艺手绘与效果图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122948 花艺课程与沙龙授课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122950 永生花与香薰蜡定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122951 花艺样品间陈列更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122953 花艺竞品与市场调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122954 新婚礼花材测试与打样 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122956 花艺摄影与作品拍摄 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122957 跨门店花艺标准输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122958 淡季花艺主题开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122959 供应商花田与进口渠道 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 花艺经理（职位码: LI-1NB6L5HL46）| 2026-11-29 | 编码区间 SK122961~SK122980 | 来源清单 [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122961', '花艺团队排班与调度', '["花艺团队排班"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122962', '花艺订单与产能管理', '["订单产能管理"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122963', '花材供应商与采购议价', '["采购议价"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122964', '花艺质量标准与验收', '["花艺质量验收"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122965', '花艺损耗统计与成本分析', '["损耗成本分析"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122966', '婚礼旺季人力与仓储保障', '["旺季人力仓储"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122967', '花艺培训体系与晋升', '["花艺培训晋升"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('EXP122968', '有花艺管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["花艺管理两年以上","团队十人以上"]}', '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122969', '多项目并行交付管理', '["多项目交付管理"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122970', '客户投诉与返工处理', '["投诉返工处理"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000003]'),
  ('SK122971', '花艺报价体系与毛利管控', '["报价毛利管控"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122972', '冷藏柜与养花区管理', '["冷藏养花管理"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122973', '节日订单峰值应对', '["节日峰值应对"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122974', '异业合作与酒店渠道', '["异业酒店渠道"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122975', '花艺安全与工具规范', '["花艺安全规范"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122976', '月度复盘与经营分析', '["月度经营分析"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122977', '新媒体花艺内容策划', '["花艺内容策划"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122978', '样品制作与客户提案', '["样品客户提案"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'STANDARD', 'SK122896', 3, 2, '[992000010]'),
  ('SK122979', '库房盘点与效期清理', '["库房盘点清理"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'LLM_GEN', 'SK122896', 3, 2, NULL),
  ('SK122980', '环保与花材余料利用', '["余料环保利用"]', 'SKILL', NULL, '["LI-1NB6L5HL46"]', 'LLM_GEN', 'SK122896', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122965 花艺损耗统计与成本分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122972 冷藏柜与养花区管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122976 月度复盘与经营分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122977 新媒体花艺内容策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122979 库房盘点与效期清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122980 环保与花材余料利用 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 礼仪（职位码: JM-EXUS9B1P0）| 2026-11-29 | 编码区间 SK122981~SK122999 | 来源清单 [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122981', '婚礼仪式流程与站位', '["仪式流程站位"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122982', '迎宾引导与签到台服务', '["迎宾签到服务"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('MED122983', '礼仪姿态与走位训练', '["礼仪姿态走位"]', 'METHOD', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122984', '敬茶改口与习俗引导', '["敬茶改口引导"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122985', '交换戒指与仪式道具管理', '["仪式道具管理"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122986', '宾客入席与桌位引导', '["宾客入席引导"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122987', '婚礼突发与流程救场', '["突发流程救场"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122988', '服装仪容与礼仪着装', '["礼仪服装仪容"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('EXP122989', '有婚礼礼仪服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["礼仪服务一年以上","五十场以上"]}', '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122990', '彩排走场与音乐对点', '["彩排音乐对点"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122991', '贵宾接待与长辈礼数', '["贵宾长辈礼数"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122992', '席位卡与伴手礼发放', '["席位伴手礼发放"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122993', '紧急医药与缝补包准备', '["医药缝补包准备"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'LLM_GEN', 'SK122897', 3, 2, NULL),
  ('SK122994', '彩带礼炮安全使用', '["彩带礼炮安全"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122995', '礼仪团队分工与口令', '["礼仪分工口令"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122996', '与司仪灯光的 cue 配合', '["司仪灯光配合"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122997', '儿童花童引导与照看', '["花童引导照看"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'LLM_GEN', 'SK122897', 3, 2, NULL),
  ('SK122998', '撤席收尾与物品归还', '["撤席收尾归还"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK122999', '礼仪话术与敬语规范', '["礼仪话术敬语"]', 'SKILL', NULL, '["JM-EXUS9B1P0"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]');
COMMIT;
-- [REVIEW] SK122993 紧急医药与缝补包准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122997 儿童花童引导与照看 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 宴会主管（职位码: LI-2A2R6PDHJ5）| 2026-11-29 | 编码区间 SK123000~SK123018 | 来源清单 [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123000', '宴会摆台与台型布置', '["宴会摆台台型"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123001', '宴会出菜节奏与传菜指挥', '["出菜传菜指挥"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123002', '婚宴上菜与仪式环节配合', '["上菜仪式配合"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123003', '宴会服务员排班与分工', '["服务员排班分工"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123004', '宴会预摆与撤场时间表', '["预摆撤场时间表"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123005', '酒水保管与开瓶服务', '["酒水保管开瓶"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123006', '宴会现场安全与防滑', '["现场安全防滑"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123007', '客诉现场处理与升级', '["客诉现场处理"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000003]'),
  ('EXP123008', '有宴会主管经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["宴会主管一年以上","五十桌以上经验"]}', '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123009', '宴会厅设备与音响配合', '["设备音响配合"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'LLM_GEN', 'SK122897', 3, 2, NULL),
  ('SK123010', '试菜与菜单确认组织', '["试菜菜单确认"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123011', '宴会成本与酒水毛利', '["宴会酒水毛利"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'LLM_GEN', 'SK122897', 3, 2, NULL),
  ('SK123012', '突发事件与急救响应', '["突发事件急救"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123013', '多厅并行的资源调配', '["多厅资源调配"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123014', '宴会台账与损耗统计', '["宴会损耗统计"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'LLM_GEN', 'SK122897', 3, 2, NULL),
  ('SK123015', '婚宴习俗与地方禁忌', '["婚宴习俗禁忌"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123016', '与策划团队的流程对接会', '["策划流程对接会"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123017', '餐前会与仪容检查', '["餐前仪容检查"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123018', '宴会区灯光空调调节', '["灯光空调调节"]', 'SKILL', NULL, '["LI-2A2R6PDHJ5"]', 'LLM_GEN', 'SK122897', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK123009 宴会厅设备与音响配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123011 宴会成本与酒水毛利 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123014 宴会台账与损耗统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123018 宴会区灯光空调调节 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 宴会总监（职位码: LI-2H6TE0QVSW）| 2026-11-29 | 编码区间 SK123019~SK123037 | 来源清单 [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123019', '宴会经营指标与档期管理', '["经营指标档期"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123020', '宴会销售与运营协同机制', '["销售运营协同"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123021', '大型婚宴筹备启动会组织', '["筹备启动会组织"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123022', '宴会厅改造与档期排布', '["宴会厅档期排布"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123023', '菜单研发与菜品结构', '["菜单研发结构"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123024', '宴会人力模型与钟点工', '["人力钟点工模型"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123025', '高价值客户与名流宴请接待', '["名流宴请接待"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123026', '宴会品牌与口碑经营', '["宴会品牌口碑"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('EXP123027', '有宴会总监经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["宴会总监两年以上","百桌婚宴经验"]}', '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123028', '宴会安全与消防总责', '["安全消防总责"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123029', '成本毛利与酒水管控', '["成本酒水管控"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123030', '投诉重大事件处置决策', '["重大事件处置"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000003]'),
  ('SK123031', '旺季档期加价与策略', '["旺季档期策略"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000003]'),
  ('SK123032', '跨部门例会与经营汇报', '["例会经营汇报"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'LLM_GEN', 'SK122897', 3, 2, NULL),
  ('SK123033', '宴会数据与复购分析', '["宴会数据分析"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123034', '战略合作与婚庆公司联盟', '["婚庆公司联盟"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123035', '宴会现场总指挥', '["现场总指挥"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123036', '仪式效果与客户期待管理', '["客户期待管理"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'STANDARD', 'SK122897', 3, 2, '[992000010]'),
  ('SK123037', '年度宴会日历与主题规划', '["年度主题规划"]', 'SKILL', NULL, '["LI-2H6TE0QVSW"]', 'LLM_GEN', 'SK122897', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK123032 跨部门例会与经营汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123037 年度宴会日历与主题规划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 宴会销售经理（职位码: JC-22R14696RJ）| 2026-11-29 | 编码区间 SK123038~SK123057 | 来源清单 [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123038', '婚宴产品与套餐设计', '["婚宴套餐设计"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123039', '婚宴报价与议价策略', '["婚宴报价议价"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123040', '婚宴合同签订与定金规范', '["婚宴合同定金"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123041', '档期查询与资源锁位', '["档期资源锁位"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123042', '客户到店带看与试菜安排', '["带看试菜安排"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123043', '婚庆公司与司仪渠道拓展', '["婚庆渠道拓展"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123044', '销售团队目标与考核', '["销售目标考核"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123045', '婚宴客户档案与跟进节奏', '["客户跟进节奏"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123046', '预订变更与取消政策执行', '["变更取消政策"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('EXP123047', '有婚宴销售管理经验与业绩', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["婚宴销售两年以上","业绩达标"]}', '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123048', '旺季价格策略与档期溢价', '["旺季溢价策略"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123049', '婚博会与获客活动', '["婚博会获客"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123050', '客户投诉与赔偿谈判', '["投诉赔偿谈判"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123051', '社交媒体与口碑管理', '["社交媒体口碑"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123052', '宴会场地介绍与沙盘讲解', '["场地沙盘讲解"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123053', '淡季宴会推广与宝宝宴拓展', '["宝宝宴拓展"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123054', '跨部门交接单与执行标准', '["交接执行标准"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123055', '客户信用与欠款催收', '["欠款催收"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123056', '竞争酒店与市场情报', '["竞争酒店情报"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'LLM_GEN', 'SK122898', 3, 2, NULL),
  ('SK123057', '客户答谢与复购转介绍', '["答谢转介绍"]', 'SKILL', NULL, '["JC-22R14696RJ"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123056 竞争酒店与市场情报 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 宴会销售协调员（职位码: JC-12F4995Y9Z）| 2026-11-29 | 编码区间 SK123058~SK123076 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123058', '客户来电与到店接待登记', '["来电到店登记"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123059', '档期查询与暂锁回复', '["档期暂锁回复"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123060', '报价单与套餐说明', '["报价套餐说明"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('TOL123061', '订单录入与系统维护', '["订单系统维护"]', 'TOOL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123062', '试菜试场预约安排', '["试菜试场预约"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123063', '合同资料收集与签署协助', '["合同签署协助"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123064', '婚宴跟进电话与微信节奏', '["跟进微信节奏"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123065', '与运营厨房的订单交底', '["订单交底"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123066', '客户到访与看场引导', '["看场引导"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('EXP123067', '有宴会销售协调经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["销售协调一年以上","成单转化达标"]}', '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123068', '婚宴物料与请柬协助', '["请柬物料协助"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123069', '档期冲突协调与升级', '["档期冲突协调"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123070', '婚礼当天对接人确认', '["对接人确认"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123071', '尾款结算与发票协助', '["尾款发票协助"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123072', '销售数据统计与日报', '["销售数据日报"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'LLM_GEN', 'SK122898', 3, 2, NULL),
  ('SK123073', '婚庆同行接待与回佣政策', '["同行回佣政策"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123074', '客户微信社群维护', '["微信社群维护"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]'),
  ('SK123075', '场地档期日历更新', '["档期日历更新"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000010]'),
  ('SK123076', '客户答谢活动执行配合', '["答谢活动配合"]', 'SKILL', NULL, '["JC-12F4995Y9Z"]', 'STANDARD', 'SK122898', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123072 销售数据统计与日报 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 化妆师（职位码: LI-RIRXBWTY）| 2026-11-29 | 编码区间 SK123077~SK123096 | 来源清单 [992000010] 婚姻庆典服务 GB/T 23860-2009 | 国家质检总局 国家标准委 | https://i7.antpedia.com/standard/files/pdfs_ora/CN-GB/950/GB_T%2023860-2009_7500.pdf [992000011] 摄影业服务规范 SB/T 10438(行业标准信息服务平台) | 商务部 | https://dbba.sacinfo.org.cn/ [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123077', '新娘出门妆与仪式妆流程', '["出门仪式妆流程"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123078', '中式秀禾与龙凤褂造型', '["秀禾龙凤褂造型"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123079', '头纱固定与发饰佩戴', '["头纱发饰固定"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123080', '跟妆时间轴与换妆节奏', '["跟妆时间轴管理"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123081', '敬酒服快速改妆', '["敬酒快速改妆"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123082', '婚礼灯光与妆效浓淡适配', '["灯光妆效适配"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123083', '摄像镜头与妆面细节把控', '["镜头妆面把控"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123084', '假发发包与假睫毛管理', '["假发假睫管理"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123085', '伴娘与母亲妆造型', '["伴娘母亲妆"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123086', '婚礼晨接与提前到位', '["晨接到位"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('EXP123087', '有新娘跟妆经验与档期口碑', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["跟妆两年以上","档期零失误"]}', '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123088', '妆品工具双备份与应急', '["工具双备份应急"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123089', '试妆影像与造型板确认', '["试妆造型确认"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123090', '泪汗脱妆应急修补', '["脱妆应急修补"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123091', '新人肤质与过敏史复核', '["过敏史复核"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000003]'),
  ('SK123092', '嫁接美睫与美甲协调', '["美睫美甲协调"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'LLM_GEN', 'SK122899', 3, 2, NULL),
  ('SK123093', '全天跟妆体力与档期管理', '["全天档期管理"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'LLM_GEN', 'SK122899', 3, 2, NULL),
  ('SK123094', '与摄像师的机位效果配合', '["机位效果配合"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000010,992000011]'),
  ('SK123095', '敬酒服与二次造型收纳', '["二次造型收纳"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'LLM_GEN', 'SK122899', 3, 2, NULL),
  ('SK123096', '婚礼季预约与定金管理', '["预约定金管理"]', 'SKILL', NULL, '["LI-RIRXBWTY"]', 'STANDARD', 'SK122899', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123092 嫁接美睫与美甲协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123093 全天跟妆体力与档期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123095 敬酒服与二次造型收纳 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 摄像师（职位码: JC-18AOPCHT42）| 2026-11-29 | 编码区间 SK123097~SK123116 | 来源清单 [992000011] 摄影业服务规范 SB/T 10438(行业标准信息服务平台) | 商务部 | https://dbba.sacinfo.org.cn/ [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123097', '婚礼摄像双机位部署', '["双机位部署"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123098', '晨拍与接亲跟拍', '["接亲跟拍"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123099', '仪式多角度运镜与切换', '["仪式运镜切换"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123100', '誓言与重要环节特写', '["誓言特写"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123101', '收音与同期声录制', '["同期声录制"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123102', '现场灯光与补光应对', '["灯光补光应对"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123103', '素材备份与双卡策略', '["素材双卡备份"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123104', '快剪预告片与当天出片', '["快剪当天出片"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123105', '婚礼纪录片剪辑叙事', '["纪录片剪辑叙事"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('TOL123106', '航拍与无人机安全使用', '["航拍安全使用"]', 'TOOL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('EXP123107', '有婚礼摄像经验与作品', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["婚礼摄像两年以上","有完整作品"]}', '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123108', '客户风格需求与脚本沟通', '["风格脚本沟通"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123109', '电池存储卡备件管理', '["电池备件管理"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123110', '低光教堂酒店环境拍摄', '["低光环境拍摄"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123111', '与摄影团队的机位分工', '["机位分工配合"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123112', '户外逆光与风雨应对', '["逆光风雨应对"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123113', '素材交付与底片约定', '["素材底片交付"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000003]'),
  ('SK123114', '婚礼当天时间轴卡点', '["时间轴卡点"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123115', '设备租赁与镜头选型', '["设备镜头选型"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK122900', 3, 2, NULL),
  ('SK123116', '客片修改与交付周期', '["客片交付周期"]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'STANDARD', 'SK122900', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123115 设备租赁与镜头选型 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 摄影师助理（职位码: JC-2I4OEZEAON）| 2026-11-29 | 编码区间 SK123117~SK123136 | 来源清单 [992000011] 摄影业服务规范 SB/T 10438(行业标准信息服务平台) | 商务部 | https://dbba.sacinfo.org.cn/ [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123117', '器材清点与电池充电', '["器材清点充电"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123118', '灯架反光板搬运架设', '["灯架反光板架设"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123119', '镜头更换与清洁保护', '["镜头更换清洁"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123120', '拍摄现场补光辅助', '["现场补光辅助"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123121', '机位递送与备用机身', '["备用机位递送"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123122', '背景布置与道具摆放', '["背景道具摆放"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123123', '引导客人站位与姿势', '["站位姿势引导"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123124', '素材导入与初筛整理', '["素材导入初筛"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123125', '存储卡读卡与备份登记', '["读卡备份登记"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('EXP123126', '有摄影助理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["摄影助理一年以上","器材操作熟练"]}', '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123127', '拍摄清单与拍摄进度核对', '["拍摄清单核对"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123128', '外景出行与装备装车', '["外景装备装车"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123129', '客户衣物与随行物品看管', '["随行物品看管"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000003]'),
  ('SK123130', '婚鞋婚戒等小物特写摆拍', '["小物特写摆拍"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123131', '雨天防水与器材保护', '["雨天器材保护"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123132', '现场秩序与人流避让', '["现场秩序避让"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123133', '修图软件基础调色', '["基础调色修图"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123134', '拍摄场地勘景记录', '["场地勘景记录"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123135', '与化妆师的时间配合', '["化妆师时间配合"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]'),
  ('SK123136', '器材租赁与归还登记', '["器材租赁归还"]', 'SKILL', NULL, '["JC-2I4OEZEAON"]', 'STANDARD', 'SK122900', 3, 2, '[992000011]');
COMMIT;
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 深圳深业上城大师店-签约-摄影师（职位码: JC-17GWA2K85O）| 2026-11-29 | 编码区间 SK123137~SK123156 | 来源清单 [992000011] 摄影业服务规范 SB/T 10438(行业标准信息服务平台) | 商务部 | https://dbba.sacinfo.org.cn/ [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123137', '门店写真套系拍摄', '["写真套系拍摄"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123138', '证件照与形象照快拍', '["证件形象快拍"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123139', '儿童与家庭写真引导', '["儿童家庭写真"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123140', '孕妇照与写真风格指导', '["孕妇写真指导"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123141', '棚拍灯光布光方案', '["棚拍布光方案"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123142', '客片拍摄节奏与张数达标', '["客片张数达标"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123143', '选片与加片销售配合', '["选片加片配合"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000003]'),
  ('SK123144', '底片交付与授权说明', '["底片交付授权"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000003]'),
  ('SK123145', '预约排期与拍摄时长管理', '["预约拍摄时长"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000003]'),
  ('EXP123146', '有门店签约摄影师经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["门店摄影一年以上","客片好评达标"]}', '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123147', '服装造型与场景搭配建议', '["服装场景搭配"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('TOL123148', '影棚设备开关与报修', '["影棚设备报修"]', 'TOOL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123149', '拍摄合同要点与告知', '["拍摄合同告知"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000003]'),
  ('SK123150', '客诉重拍与质量处理', '["客诉重拍处理"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000003]'),
  ('SK123151', '样片研发与棚景更新', '["样片棚景更新"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'LLM_GEN', 'SK122901', 3, 2, NULL),
  ('SK123152', '旺季排期与延时拍摄', '["旺季延时拍摄"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000003]'),
  ('SK123153', '儿童情绪安抚与抓拍', '["儿童安抚抓拍"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123154', '修图标准与后期交付', '["修图后期交付"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123155', '取件与产品制作跟进', '["取件产品跟进"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000003]'),
  ('SK123156', '门店卫生与影棚整洁', '["影棚整洁维护"]', 'SKILL', NULL, '["JC-17GWA2K85O"]', 'STANDARD', 'SK122901', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123151 样片研发与棚景更新 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 职位 短视频摄影师（职位码: JC-1QJ3AXUADE）| 2026-11-29 | 编码区间 SK123157~SK123176 | 来源清单 [992000011] 摄影业服务规范 SB/T 10438(行业标准信息服务平台) | 商务部 | https://dbba.sacinfo.org.cn/ [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123157', '旅拍短视频脚本与分镜', '["旅拍脚本分镜"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('TOL123158', '运镜与稳定器操作', '["运镜稳定器操作"]', 'TOOL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123159', '竖屏构图与光影运用', '["竖屏光影构图"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123160', '婚礼花絮短视频拍摄', '["婚礼花絮拍摄"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123161', '口播与采访机位布设', '["口播采访机位"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123162', '外景转场与长镜头设计', '["转场长镜设计"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123163', '手机与微单双机协作', '["双机协作拍摄"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123164', '剪辑节奏与配卡点音乐', '["剪辑卡点配乐"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123165', '平台发布与话题运营', '["平台话题运营"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'LLM_GEN', 'SK122901', 3, 2, NULL),
  ('EXP123166', '有旅拍短视频经验与爆款案例', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["旅拍短视频一年以上","有爆款案例"]}', '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123167', '客户出镜指导与情绪调动', '["出镜情绪调动"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123168', '天气与光线时段规划', '["光线时段规划"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('TOL123169', '无人机航拍素材配合', '["航拍素材配合"]', 'TOOL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123170', '版权音乐与肖像授权确认', '["版权肖像授权"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000003]'),
  ('SK123171', '素材管理与工程归档', '["素材工程归档"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('TOL123172', '直播推流与收音保障', '["直播推流保障"]', 'TOOL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123173', '旅拍行程与机位踩点', '["旅拍踩点"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123174', '客户二次传播与投稿激励', '["二次传播激励"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000003]'),
  ('SK123175', '器材防抖与户外防护', '["器材户外防护"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'STANDARD', 'SK122901', 3, 2, '[992000011]'),
  ('SK123176', '短视频数据复盘与迭代', '["数据复盘迭代"]', 'SKILL', NULL, '["JC-1QJ3AXUADE"]', 'LLM_GEN', 'SK122901', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK123165 平台发布与话题运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123176 短视频数据复盘与迭代 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100018] BOSS-036 婚庆·摄影 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-036_婚庆·摄影.sql
-- BATCH: 行业 BOSS-036 婚庆·摄影 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420264~EXP420277 | 来源清单 [998100018] | 覆盖: 14条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420264', '婚礼当天统筹经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"统筹执行 30 场以上婚礼当天的全流程"}', '["LI-2EBLXBNEX9"]', 'MINED', 'SK122895', 3, 2, '[998100018]'),
  ('EXP420265', '婚礼拱门花艺搭建经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 50 场以上婚礼拱门花艺搭建"}', '["FJ-2KVQE9VXNN"]', 'MINED', 'SK122896', 3, 2, '[998100018]'),
  ('EXP420266', '宴会厅桌花设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"设计并交付 100 场以上宴会厅桌花方案"}', '["LI-16W0GJ3OLJ"]', 'MINED', 'SK122896', 3, 2, '[998100018]'),
  ('EXP420267', '花材采购与养护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责花材采购养护 1 年以上损耗达标"}', '["LI-1NB6L5HL46"]', 'MINED', 'SK122896', 3, 2, '[998100018]'),
  ('EXP420268', '婚礼迎宾礼仪经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 50 场以上婚礼迎宾礼仪服务"}', '["JM-EXUS9B1P0"]', 'MINED', 'SK122897', 3, 2, '[998100018]'),
  ('EXP420269', '宴会动线管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 30 场以上宴会动线与上菜节奏管理"}', '["LI-2A2R6PDHJ5"]', 'MINED', 'SK122897', 3, 2, '[998100018]'),
  ('EXP420270', '多宴会厅并行运营经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"同时运营 3 个以上宴会厅并零失误"}', '["LI-2H6TE0QVSW"]', 'MINED', 'SK122897', 3, 2, '[998100018]'),
  ('EXP420271', '婚宴档期管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 200 场以上婚宴档期且冲突率为零"}', '["JC-22R14696RJ"]', 'MINED', 'SK122898', 3, 2, '[998100018]'),
  ('EXP420272', '婚宴试菜组织经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"组织 50 场以上婚宴试菜并确认菜单"}', '["JC-12F4995Y9Z"]', 'MINED', 'SK122898', 3, 2, '[998100018]'),
  ('EXP420273', '婚纱试妆定型经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 100 位以上新娘试妆与造型定型"}', '["LI-RIRXBWTY"]', 'MINED', 'SK122899', 3, 2, '[998100018]'),
  ('EXP420274', '婚礼双机位拍摄经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 50 场以上婚礼双机位拍摄交付"}', '["JC-18AOPCHT42"]', 'MINED', 'SK122900', 3, 2, '[998100018]'),
  ('EXP420275', '灯光布景协助经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"协助完成 50 场以上拍摄灯光布景搭建"}', '["JC-2I4OEZEAON"]', 'MINED', 'SK122900', 3, 2, '[998100018]'),
  ('EXP420276', '写真客片修图交付经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 500 套以上写真客片修图并按期交付"}', '["JC-17GWA2K85O"]', 'MINED', 'SK122901', 3, 2, '[998100018]'),
  ('EXP420277', '旅拍行程拍摄经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 20 次以上旅拍行程的全程拍摄"}', '["JC-1QJ3AXUADE"]', 'MINED', 'SK122901', 3, 2, '[998100018]');
COMMIT;
-- [REVIEW] EXP420264 婚礼当天统筹经验 待人工复核
-- [REVIEW] EXP420265 婚礼拱门花艺搭建经验 待人工复核
-- [REVIEW] EXP420266 宴会厅桌花设计经验 待人工复核
-- [REVIEW] EXP420267 花材采购与养护经验 待人工复核
-- [REVIEW] EXP420268 婚礼迎宾礼仪经验 待人工复核
-- [REVIEW] EXP420269 宴会动线管理经验 待人工复核
-- [REVIEW] EXP420270 多宴会厅并行运营经验 待人工复核
-- [REVIEW] EXP420271 婚宴档期管理经验 待人工复核
-- [REVIEW] EXP420272 婚宴试菜组织经验 待人工复核
-- [REVIEW] EXP420273 婚纱试妆定型经验 待人工复核
-- [REVIEW] EXP420274 婚礼双机位拍摄经验 待人工复核
-- [REVIEW] EXP420275 灯光布景协助经验 待人工复核
-- [REVIEW] EXP420276 写真客片修图交付经验 待人工复核
-- [REVIEW] EXP420277 旅拍行程拍摄经验 待人工复核
