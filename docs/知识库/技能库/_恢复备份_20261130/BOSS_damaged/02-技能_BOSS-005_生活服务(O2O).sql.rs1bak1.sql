-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-005 生活服务(O2O) 技能树 | 2026-11-29 | 新架构 Agent N2 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- =============================================================
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 外卖（职位码: DZ-1W6TKLAANF）| 2026-11-29 | 编码区间 SK033001~EXP033022 | 来源清单 - | 覆盖: 新建22词复用0词，即时配送：接单路线、准时履约、异常处置 | 缺口: 运力组织与调度细节留城市经理批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033001', '配送与即时履约', '[]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033002', '配送接单与路线规划', '["接单","路线规划"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033003', '准时送达与超时管控', '["准时送达","超时管控"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033004', '餐品核对与封签检查', '["餐品核对","封签检查"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('TOL033005', '保温箱与装备管理', '["保温箱管理"]', 'TOOL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033006', '电动车安全骑行', '["安全骑行"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033007', '客户沟通与放餐确认', '["放餐确认"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033008', '异常订单上报与处理', '["异常订单处理"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033009', '恶劣天气与高峰应对', '["高峰应对"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('TOL033010', '平台骑手App操作', '["骑手App"]', 'TOOL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033011', '送达服务礼仪', '["服务礼仪"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033012', '交通事故规避与应急', '["交通应急"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033013', '多平台接单切换', '["多平台接单"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033014', '物品丢失与损坏赔付处理', '["赔付处理"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033015', '商圈路线记忆与优化', '["商圈路线"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033016', '调度指令响应', '["调度响应"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033017', '卫生规范与餐箱消毒', '["餐箱消毒"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033018', '团队早会与安全宣讲', '["安全宣讲"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033019', '客户服务与售后', '[]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033020', '评价回复与差评处理', '["评价管理","差评应对"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033019', 2, 2, NULL),
  ('SK033021', '客诉升级处理', '["客诉升级","疑难客诉"]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033019', 2, 2, NULL),
  ('EXP033022', '有区域路况熟悉与准时率达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["熟悉负责区域路况","准时率与好评率达标"]}', '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033001 配送与即时履约 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033002 配送接单与路线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033003 准时送达与超时管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033004 餐品核对与封签检查 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033005 保温箱与装备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033006 电动车安全骑行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033007 客户沟通与放餐确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033008 异常订单上报与处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033009 恶劣天气与高峰应对 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033010 平台骑手App操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033011 送达服务礼仪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033012 交通事故规避与应急 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033013 多平台接单切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033014 物品丢失与损坏赔付处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033015 商圈路线记忆与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033016 调度指令响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033017 卫生规范与餐箱消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033018 团队早会与安全宣讲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033019 客户服务与售后 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033020 评价回复与差评处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033021 客诉升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033022 有区域路况熟悉与准时率达标经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 快递配送（职位码: JM-12HX3N5CA2）| 2026-11-29 | 编码区间 SK033023~EXP033041 | 来源清单 - | 覆盖: 新建19词复用2词，快件收派：分拣派送、签收指标、问题件处理 | 缺口: 仓内分拨细节留物流批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033023', '快件分拣与装车', '["分拣装车"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033024', '路由扫描与轨迹更新', '["轨迹扫描"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033025', '派件上门与签收入库', '["派件签收"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033026', '签收率与投诉指标达标', '["签收率达标"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033027', '破损件与问题件处理', '["问题件处理"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033028', '代收与驿站交接', '["驿站交接"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033029', '高峰期爆仓应对', '["爆仓应对"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033030', '客户通知与投柜确认', '["投柜确认"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033031', '丢失与延误赔付处理', '["延误赔付"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('TOL033032', '巴枪与配送终端使用', '["巴枪操作"]', 'TOOL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033033', '区域路线规划', '["片区路线"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033034', '大件与重货搬运规范', '["重货搬运"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033035', '禁寄物品识别', '["禁寄识别"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033036', '上门揽收与打包', '["揽收打包"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033037', '电动车与车辆保养', '["车辆保养"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033038', '面单与地址信息核对', '["面单核对"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033039', '客户地址与留言核对', '["地址核对","留言核对"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033019', 2, 2, NULL),
  ('SK033040', '客户咨询接待', '["咨询接待","首响接待"]', 'SKILL', NULL, '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033019', 2, 2, NULL),
  ('EXP033041', '有片区分包与签收率达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["承包过片区收派","签收率与投诉率达标"]}', '["JM-12HX3N5CA2"]', 'LLM_GEN', 'SK033001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033023 快件分拣与装车 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033024 路由扫描与轨迹更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033025 派件上门与签收入库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033026 签收率与投诉指标达标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033027 破损件与问题件处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033028 代收与驿站交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033029 高峰期爆仓应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033030 客户通知与投柜确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033031 丢失与延误赔付处理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033032 巴枪与配送终端使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033033 区域路线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033034 大件与重货搬运规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033035 禁寄物品识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033036 上门揽收与打包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033037 电动车与车辆保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033038 面单与地址信息核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033039 客户地址与留言核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033040 客户咨询接待 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033041 有片区分包与签收率达标经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 代驾司机（职位码: FJ-1V1WRUKBJ）| 2026-11-29 | 编码区间 SK033042~EXP033058 | 来源清单 - | 覆盖: 新建17词复用3词，代驾服务：准时到场、安全驾驶、结算与照护 | 缺口: 长途包车细则留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033042', '代驾接单与准时到场', '["准时到场"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033043', '车辆检查与交接确认', '["车辆交接"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033044', '安全驾驶与平稳驾驶', '["安全驾驶"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033045', '夜间与雨天驾驶应对', '["夜间驾驶"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033046', '客户沟通与行程确认', '["行程确认"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('TOL033047', '路况与导航工具使用', '["导航工具"]', 'TOOL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033048', '费用计算与订单结算', '["订单结算"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033049', '代驾保险与事故处理', '["事故处理"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033050', '客户物品保管与交接', '["物品保管"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033051', '醉酒客户照护', '["醉酒照护"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033052', '平台规则与考核达标', '["考核达标"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033053', '服务礼仪与着装规范', '["着装规范"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033054', '城市道路与停车环境熟悉', '["停车环境"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033055', '折叠车与装备管理', '["装备管理"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033056', '恶劣天气驾驶应对', '["恶劣天气"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK033057', '长途代驾与跨城服务', '["跨城服务"]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('EXP033058', '有安全驾驶记录与好评率达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["无重大事故记录","好评率达标"]}', '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033042 代驾接单与准时到场 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033043 车辆检查与交接确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033044 安全驾驶与平稳驾驶 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033045 夜间与雨天驾驶应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033046 客户沟通与行程确认 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033047 路况与导航工具使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033048 费用计算与订单结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033049 代驾保险与事故处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033050 客户物品保管与交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033051 醉酒客户照护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033052 平台规则与考核达标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033053 服务礼仪与着装规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033054 城市道路与停车环境熟悉 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033055 折叠车与装备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033056 恶劣天气驾驶应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033057 长途代驾与跨城服务 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033058 有安全驾驶记录与好评率达标经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 家政（职位码: JM-2MTEBOKD8K）| 2026-11-29 | 编码区间 SK033059~EXP033077 | 来源清单 [970000007] 国家职业标准查询系统（家政服务员-2019年版等） | 技能人才评价工作网 | https://www.osta.org.cn/skillStandard | 覆盖: 新建19词复用2词，到家保洁与家务：作业标准、深度清洁、验收 | 缺口: 母婴与养老深护留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033059', '到家服务作业', '[]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033060', '家庭保洁作业标准', '["保洁标准"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'STANDARD', 'SK033059', 2, 2, '[970000007]'),
  ('SK033061', '厨房与卫生间深度清洁', '["深度清洁"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033062', '家电与家具养护', '["家具养护"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033063', '衣物洗涤与熨烫收纳', '["洗涤熨烫"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('TOL033064', '保洁工具与药剂使用', '["清洁工具"]', 'TOOL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033065', '上门服务预约与时间管理', '["预约管理"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033066', '客户需求沟通确认', '["需求确认"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033067', '贵重物品与安全注意', '["贵重物品注意"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033068', '服务验收与客户签字', '["服务验收"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033069', '烹饪与家庭餐制作', '["家庭餐制作"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033070', '照顾老人与儿童基础协助', '["老幼照护协助"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033071', '客户隐私与边界规范', '["隐私边界"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033072', '服务记录与反馈', '["服务记录"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033073', '绿植养护', '[]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033074', '宠物临时照看协助', '["宠物照看"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033075', '二次保洁与返工处理', '["返工处理"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033076', '服务报价与工时说明', '["报价说明"]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('EXP033077', '有家庭服务经验与健康证', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有家政上门经验","持有效健康证明"]}', '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033059 到家服务作业 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033061 厨房与卫生间深度清洁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033062 家电与家具养护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033063 衣物洗涤与熨烫收纳 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033064 保洁工具与药剂使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033065 上门服务预约与时间管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033066 客户需求沟通确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033067 贵重物品与安全注意 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033068 服务验收与客户签字 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033069 烹饪与家庭餐制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033070 照顾老人与儿童基础协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033071 客户隐私与边界规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033072 服务记录与反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033073 绿植养护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033074 宠物临时照看协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033075 二次保洁与返工处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033076 服务报价与工时说明 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033077 有家庭服务经验与健康证 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 月嫂（职位码: 51-1R8J2313IF）| 2026-11-29 | 编码区间 SK033078~EXP033094 | 来源清单 [970000007] 国家职业标准查询系统（家政服务员-2019年版等） | 技能人才评价工作网 | https://www.osta.org.cn/skillStandard | 覆盖: 新建17词复用3词，母婴照护：月子餐、新生儿护理、产妇恢复 | 缺口: 医疗级护理留医疗健康树
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033078', '产妇月子餐制作', '["月子餐"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'STANDARD', 'SK033059', 2, 2, '[970000007]'),
  ('SK033079', '产妇生活照护', '["产妇照护"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033080', '新生儿喂养与拍嗝', '["新生儿喂养"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033081', '新生儿脐部与臀部护理', '["脐部护理"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033082', '新生儿洗浴与抚触', '["洗浴抚触"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033083', '黄疸与异常观察上报', '["黄疸观察"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033084', '产妇心理疏导', '["心理疏导"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033085', '母乳喂养指导', '["母乳指导"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033086', '乳房护理与堵奶应对', '["乳房护理"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033087', '睡眠引导与哭闹安抚', '["哭闹安抚"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033088', '常见病观察与就医提醒', '["就医提醒"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033089', '月子房环境与消毒', '["环境消毒"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033090', '产后恢复协助', '["产后恢复"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033091', '奶具消毒与配方冲调', '["奶具消毒"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033092', '新生儿抚触操与早教启蒙', '["早教启蒙"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033093', '客户沟通与服务记录', '["服务记录"]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('EXP033094', '有母婴护理证书与多户照护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持母婴护理类证书","完成多户整月服务"]}', '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033059', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033079 产妇生活照护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033080 新生儿喂养与拍嗝 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033081 新生儿脐部与臀部护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033082 新生儿洗浴与抚触 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033083 黄疸与异常观察上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033084 产妇心理疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033085 母乳喂养指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033086 乳房护理与堵奶应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033087 睡眠引导与哭闹安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033088 常见病观察与就医提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033089 月子房环境与消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033090 产后恢复协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033091 奶具消毒与配方冲调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033092 新生儿抚触操与早教启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033093 客户沟通与服务记录 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033094 有母婴护理证书与多户照护经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 育婴师（职位码: FJ-2B88PNUGV0）| 2026-11-29 | 编码区间 SK033095~EXP033109 | 来源清单 [970000007] 国家职业标准查询系统（家政服务员-2019年版等） | 技能人才评价工作网 | https://www.osta.org.cn/skillStandard | 覆盖: 新建15词复用5词，婴幼儿照料与早期启蒙 | 缺口: 医疗保健留医疗健康树
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033095', '婴幼儿生活照料', '["生活照料"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'STANDARD', 'SK033059', 2, 2, '[970000007]'),
  ('SK033096', '辅食制作与喂养', '["辅食制作"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033097', '婴幼儿抚触与被动操', '["被动操"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033098', '大动作与精细动作训练', '["动作训练"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033099', '语言与认知启蒙', '["认知启蒙"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033100', '习惯养成与作息管理', '["作息管理"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033101', '婴幼儿常见病观察', '["常见病观察"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033102', '安全防护与意外预防', '["意外预防"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033103', '玩具与用品消毒', '["用品消毒"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033104', '早期阅读与游戏互动', '["游戏互动"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033105', '婴幼儿情绪安抚', '["情绪安抚"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033106', '辅食营养搭配', '["营养搭配"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033107', '断奶与转奶协助', '["转奶协助"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033108', '幼儿如厕训练', '["如厕训练"]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('EXP033109', '有育婴证书与长期带养经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持育婴类证书","有连续带养记录"]}', '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033059', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033096 辅食制作与喂养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033097 婴幼儿抚触与被动操 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033098 大动作与精细动作训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033099 语言与认知启蒙 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033100 习惯养成与作息管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033101 婴幼儿常见病观察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033102 安全防护与意外预防 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033103 玩具与用品消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033104 早期阅读与游戏互动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033105 婴幼儿情绪安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033106 辅食营养搭配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033107 断奶与转奶协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033108 幼儿如厕训练 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033109 有育婴证书与长期带养经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 收纳师（职位码: DZ-138GQYOLWL）| 2026-11-29 | 编码区间 SK033110~EXP033125 | 来源清单 - | 覆盖: 新建16词复用4词，全屋整理收纳与维持指导 | 缺口: 全案设计深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033110', '全屋收纳规划', '["收纳规划"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033111', '衣橱整理与折叠', '["衣橱整理"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033112', '儿童房与书房整理', '["儿童房整理"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033113', '厨房与冰箱收纳', '["冰箱收纳"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033114', '断舍离沟通与决策引导', '["断舍离引导"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033115', '收纳用品选型与采购建议', '["用品选型"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033116', '空间动线与使用习惯分析', '["动线分析"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033117', '搬家打包与还原', '["搬家打包"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033118', '换季衣物收纳', '["换季收纳"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033119', '贵重品与证件分类保管', '["证件保管"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033120', '整理前后对比与交付', '["整理交付"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033121', '维持习惯回访指导', '["回访指导"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033122', '收纳工具与耗材管理', '["耗材管理"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033123', '空间测量与方案图纸', '["空间测量"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033124', '团队多人协作整理', '["多人协作"]', 'SKILL', NULL, '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('EXP033125', '有全案整理案例与客户复购', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有全案整理交付案例","有客户复购或转介绍"]}', '["DZ-138GQYOLWL"]', 'LLM_GEN', 'SK033059', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033110 全屋收纳规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033111 衣橱整理与折叠 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033112 儿童房与书房整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033113 厨房与冰箱收纳 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033114 断舍离沟通与决策引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033115 收纳用品选型与采购建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033116 空间动线与使用习惯分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033117 搬家打包与还原 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033118 换季衣物收纳 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033119 贵重品与证件分类保管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033120 整理前后对比与交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033121 维持习惯回访指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033122 收纳工具与耗材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033123 空间测量与方案图纸 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033124 团队多人协作整理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033125 有全案整理案例与客户复购 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 家电维修（职位码: 51-12MFBR693X）| 2026-11-29 | 编码区间 SK033126~EXP033142 | 来源清单 - | 覆盖: 新建17词复用3词，家电上门维修：诊断、拆装、保修管理 | 缺口: 中央空调等大型设备留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033126', '家电故障诊断', '["故障诊断"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033127', '制冷系统维修', '["制冷维修"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033128', '电路板检测与更换', '["电路板维修"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033129', '拆装与复原规范', '["拆装规范"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033130', '上门维修服务礼仪', '["上门礼仪"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033131', '配件查询与真伪辨别', '["配件辨别"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033132', '维修报价与工单开单', '["维修报价"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033133', '保修政策与保修单管理', '["保修管理"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033134', '冰箱洗衣机空调维修', '["白电维修"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033135', '厨电与小家电维修', '["小家电维修"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('TOL033136', '焊接与仪表工具使用', '["焊接工具"]', 'TOOL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033137', '安全用电与防触电规范', '["安全用电"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033138', '维修记录与回访', '["维修记录"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033139', '旧机回收与置换建议', '["旧机回收"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033140', '清洗保养增值服务', '["清洗保养"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033141', '多品牌机型适配', '["多品牌适配"]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('EXP033142', '有家电维修证书与上门服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持维修类证书","有上门维修工单经验"]}', '["51-12MFBR693X"]', 'LLM_GEN', 'SK033059', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033126 家电故障诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033127 制冷系统维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033128 电路板检测与更换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033129 拆装与复原规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033130 上门维修服务礼仪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033131 配件查询与真伪辨别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033132 维修报价与工单开单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033133 保修政策与保修单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033134 冰箱洗衣机空调维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033135 厨电与小家电维修 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033136 焊接与仪表工具使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033137 安全用电与防触电规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033138 维修记录与回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033139 旧机回收与置换建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033140 清洗保养增值服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033141 多品牌机型适配 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033142 有家电维修证书与上门服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 手机维修（职位码: 51-VHJEC7O7K）| 2026-11-29 | 编码区间 SK033143~EXP033159 | 来源清单 - | 覆盖: 新建17词复用3词，手机与数码维修：主板级检修、数据恢复 | 缺口: 工厂级返修留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033143', '手机主板检修', '["主板检修"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033144', '屏幕与电池更换', '["屏幕电池更换"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033145', '进水与摔损处理', '["进水处理"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033146', '软件刷机与系统修复', '["刷机修复"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033147', '数据备份与恢复', '["数据恢复"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033148', '显微焊接与飞线', '["显微焊接"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('TOL033149', '拆机工具与防静电操作', '["拆机工具"]', 'TOOL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033150', '配件质量与渠道鉴别', '["配件鉴别"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033151', '报价与维修周期说明', '["报价说明"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033152', '旧机估价与回收', '["旧机估价"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033153', '现场快修与门店接待', '["快修接待"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033154', '保修与返修处理', '["返修处理"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033155', '隐私数据保护规范', '["数据保护"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033156', '新机型拆解学习', '["新机型学习"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033157', '平板与穿戴设备维修', '["穿戴维修"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033158', '防尘防水检测', '["防水检测"]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('EXP033159', '有主板级维修与月修机量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有主板级维修能力","有月修机量佐证"]}', '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033059', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033143 手机主板检修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033144 屏幕与电池更换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033145 进水与摔损处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033146 软件刷机与系统修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033147 数据备份与恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033148 显微焊接与飞线 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033149 拆机工具与防静电操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033150 配件质量与渠道鉴别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033151 报价与维修周期说明 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033152 旧机估价与回收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033153 现场快修与门店接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033154 保修与返修处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033155 隐私数据保护规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033156 新机型拆解学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033157 平板与穿戴设备维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033158 防尘防水检测 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033159 有主板级维修与月修机量经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 综合维修工（职位码: IN-E7DUKH8E2）| 2026-11-29 | 编码区间 SK033160~EXP033173 | 来源清单 - | 覆盖: 新建14词复用6词，物业与上门综合维修：水电木瓦油 | 缺口: 工程改造留工程序列
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033160', '水路维修与管道疏通', '["水路维修"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033161', '电路检修与照明更换', '["电路检修"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033162', '门窗五金维修', '["门窗维修"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033163', '墙面修补与油漆', '["墙面修补"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033164', '卫浴洁具安装维修', '["洁具维修"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033165', '家具安装与五金调试', '["家具安装"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('TOL033166', '电动工具使用与保养', '["电动工具"]', 'TOOL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033167', '高处作业安全规范', '["高处作业"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033168', '维修工单与材料领用', '["工单领用"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033169', '紧急报修响应', '["紧急报修"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033170', '空调移机与加氟', '["空调移机"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033171', '防水补漏处理', '["防水补漏"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('SK033172', '智能锁安装调试', '["智能锁安装"]', 'SKILL', NULL, '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL),
  ('EXP033173', '有物业或上门综合维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有综合维修上岗经验","有报修响应记录"]}', '["IN-E7DUKH8E2"]', 'LLM_GEN', 'SK033059', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033160 水路维修与管道疏通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033161 电路检修与照明更换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033162 门窗五金维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033163 墙面修补与油漆 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033164 卫浴洁具安装维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033165 家具安装与五金调试 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033166 电动工具使用与保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033167 高处作业安全规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033168 维修工单与材料领用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033169 紧急报修响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033170 空调移机与加氟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033171 防水补漏处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033172 智能锁安装调试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033173 有物业或上门综合维修经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 美容师（职位码: FJ-ZIJFU4YEM）| 2026-11-29 | 编码区间 SK033174~EXP033192 | 来源清单 - | 覆盖: 新建19词复用2词，到店面部与身体护理服务 | 缺口: 医美类留医疗健康树
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033174', '到店服务接待', '[]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033175', '面部护理操作', '["面部护理"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033176', '皮肤分析与方案定制', '["皮肤分析"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033177', '清洁补水与按摩手法', '["按摩手法"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('TOL033178', '仪器操作与参数调节', '["美容仪器"]', 'TOOL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033179', '产品成分与适用建议', '["产品建议"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033180', '客户档案与护理记录', '["客户档案"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033181', '卡项与疗程推荐', '["疗程推荐"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033182', '敏感肌与问题肌应对', '["敏感肌应对"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033183', '卫生消毒与用品管理', '["卫生消毒"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033184', '顾客接待礼仪', '["接待礼仪"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033185', '会员复购邀约', '["复购邀约"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033019', 2, 2, NULL),
  ('SK033186', '售后问题受理与安抚', '["售后受理","安抚沟通"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033019', 2, 2, NULL),
  ('SK033187', '美体与身体护理', '["美体护理"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033188', '眉眼唇半永久协助', '["半永久协助"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033189', '店内陈列与库存盘点', '["陈列盘点"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033190', '预约排班与到店提醒', '["到店提醒"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033191', '手法培训带教', '["手法带教"]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('EXP033192', '有美容师资格与手法考核通过经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持美容师资格","手法考核通过"]}', '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033174', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033174 到店服务接待 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033175 面部护理操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033176 皮肤分析与方案定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033177 清洁补水与按摩手法 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033178 仪器操作与参数调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033179 产品成分与适用建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033180 客户档案与护理记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033181 卡项与疗程推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033182 敏感肌与问题肌应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033183 卫生消毒与用品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033184 顾客接待礼仪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033185 会员复购邀约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033186 售后问题受理与安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033187 美体与身体护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033188 眉眼唇半永久协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033189 店内陈列与库存盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033190 预约排班与到店提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033191 手法培训带教 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033192 有美容师资格与手法考核通过经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 美甲师（职位码: LI-K6U9V1427）| 2026-11-29 | 编码区间 SK033193~EXP033205 | 来源清单 - | 覆盖: 新建13词复用7词，美甲款式与手足护理 | 缺口: 赛事级彩绘留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033193', '美甲款式设计与绘制', '["款式绘制"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033194', '修甲与手部护理', '["手部护理"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033195', '甲油胶与卸甲操作', '["甲油胶操作"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033196', '贴片与延长甲制作', '["延长甲制作"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('TOL033197', '光疗灯与工具消毒', '["光疗灯"]', 'TOOL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033198', '流行款式与色彩搭配', '["色彩搭配"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033199', '脚部护理与足甲', '["足甲护理"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033200', '甲面修复与卸除保护', '["甲面修复"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033201', '新款学习与打版', '["新款打版"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033202', '手模拍摄与作品展示', '["作品展示"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033203', '美睫嫁接基础', '["美睫嫁接"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033204', '耗材库存与补货', '["耗材补货"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('EXP033205', '有美甲作品集与客户留存经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有作品集","有固定回头客记录"]}', '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033174', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033193 美甲款式设计与绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033194 修甲与手部护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033195 甲油胶与卸甲操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033196 贴片与延长甲制作 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033197 光疗灯与工具消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033198 流行款式与色彩搭配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033199 脚部护理与足甲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033200 甲面修复与卸除保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033201 新款学习与打版 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033202 手模拍摄与作品展示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033203 美睫嫁接基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033204 耗材库存与补货 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033205 有美甲作品集与客户留存经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 按摩师（职位码: 51-1UY3Y6SR5H）| 2026-11-29 | 编码区间 SK033206~EXP033218 | 来源清单 - | 覆盖: 新建13词复用7词，推拿按摩与身体放松服务 | 缺口: 医疗康复留医疗健康树
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033206', '全身推拿手法', '["推拿手法"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033207', '经络穴位定位', '["穴位定位"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033208', '肩颈腰背放松程序', '["肩颈放松"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033209', '力度与耐受度沟通', '["力度沟通"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033210', '禁忌症识别与规避', '["禁忌症识别"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033211', '精油与介质选择', '["精油选择"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033212', '床品更换', '[]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033213', '客户身体状态询问', '["状态询问"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033214', '服务时长与项目介绍', '["项目介绍"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033215', '刮痧拔罐基础操作', '["刮痧拔罐"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033216', '产后与运动恢复按摩', '["恢复按摩"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033217', '团队排班与轮位配合', '["轮位配合"]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('EXP033218', '有按摩师证书与手法考核经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持保健按摩类证书","手法考核通过"]}', '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033174', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033206 全身推拿手法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033207 经络穴位定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033208 肩颈腰背放松程序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033209 力度与耐受度沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033210 禁忌症识别与规避 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033211 精油与介质选择 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033212 床品更换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033213 客户身体状态询问 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033214 服务时长与项目介绍 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033215 刮痧拔罐基础操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033216 产后与运动恢复按摩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033217 团队排班与轮位配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033218 有按摩师证书与手法考核经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 足疗师（职位码: FJ-1RQR60AP5T）| 2026-11-29 | 编码区间 SK033219~EXP033228 | 来源清单 - | 覆盖: 新建10词复用10词，足部保健与修脚服务 | 缺口: 医疗足病留医疗健康树
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033219', '足部反射区按摩', '["反射区按摩"]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033220', '泡脚药浴配比', '["药浴配比"]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033221', '修脚与工具消毒', '["修脚消毒"]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033222', '足部问题识别', '["茧与嵌甲识别"]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033223', '服务流程与时长控制', '["流程时长控制"]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033224', '上钟与翻台协同', '["翻台协同"]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033225', '茶水与辅食服务配合', '["茶水服务"]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033226', '加项推荐与话术', '["加项推荐"]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033227', '足部保健知识讲解', '["保健讲解"]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('EXP033228', '有足疗岗位经验与手法达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有足疗岗位经历","手法考核达标"]}', '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033174', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033219 足部反射区按摩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033220 泡脚药浴配比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033221 修脚与工具消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033222 足部问题识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033223 服务流程与时长控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033224 上钟与翻台协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033225 茶水与辅食服务配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033226 加项推荐与话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033227 足部保健知识讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033228 有足疗岗位经验与手法达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 健身教练（职位码: LI-1Y2AY9MYIU）| 2026-11-29 | 编码区间 SK033229~EXP033247 | 来源清单 - | 覆盖: 新建19词复用2词，私教训练与会员管理 | 缺口: 运动康复处留医疗健康树
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033229', '运动与健康指导', '[]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033230', '体测与身体评估', '["体测评估"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033231', '训练计划制定', '["训练计划"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033232', '器械教学与保护', '["器械教学"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033233', '动作纠错与示范', '["动作纠错"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033234', '增肌减脂方案设计', '["增肌减脂方案"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033235', '拉伸与放松指导', '["拉伸放松"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033236', '饮食建议与营养基础', '["饮食建议"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033237', '私教课程销售与续课', '["私教续课"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033238', '特殊人群训练注意', '["特殊人群训练"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033239', '运动损伤预防与应急', '["损伤预防"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033240', '团操课带课', '["团操带课"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033241', '会员到店维护', '["会员维护"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033242', '场地器械巡检', '["器械巡检"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033243', '训练数据记录与复盘', '["训练复盘"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033244', '会籍接待与参观引导', '["参观引导"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033245', '活动与赛事组织', '["赛事组织"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033246', '社群打卡运营', '["社群打卡"]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('EXP033247', '有私教证书与课时消耗达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持私教类证书","课时与续课达标"]}', '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033229', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033229 运动与健康指导 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033230 体测与身体评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033231 训练计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033232 器械教学与保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033233 动作纠错与示范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033234 增肌减脂方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033235 拉伸与放松指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033236 饮食建议与营养基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033237 私教课程销售与续课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033238 特殊人群训练注意 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033239 运动损伤预防与应急 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033240 团操课带课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033241 会员到店维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033242 场地器械巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033243 训练数据记录与复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033244 会籍接待与参观引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033245 活动与赛事组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033246 社群打卡运营 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033247 有私教证书与课时消耗达标经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 瑜伽教练（职位码: LI-2HEUON5JDJ）| 2026-11-29 | 编码区间 SK033248~EXP033263 | 来源清单 - | 覆盖: 新建16词复用4词，瑜伽课程与会员练习指导 | 缺口: 理疗认证深修留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033248', '瑜伽课程编排', '["课程编排"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033249', '体式示范与调整手法', '["体式调整"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033250', '呼吸引导与冥想', '["呼吸冥想"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033251', '零基础会员教学', '["零基础教学"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033252', '辅具使用指导', '["辅具指导"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033253', '受伤风险规避与替代体式', '["替代体式"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033254', '小班与私教课程设计', '["私教课程设计"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033255', '会员进度跟踪', '["进度跟踪"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033256', '课堂氛围营造', '["课堂氛围"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033257', '音乐与灯光课室布置', '["课室布置"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033258', '线上直播课带课', '["直播带课"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033259', '体态评估与建议', '["体态评估"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033260', '孕产瑜伽专项', '["孕产瑜伽"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033261', '理疗瑜伽方向', '["理疗瑜伽"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('SK033262', '会员社群运营', '["社群运营"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL),
  ('EXP033263', '有瑜伽证书与稳定带课量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持瑜伽类证书","有稳定周课量"]}', '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033229', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033248 瑜伽课程编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033249 体式示范与调整手法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033250 呼吸引导与冥想 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033251 零基础会员教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033252 辅具使用指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033253 受伤风险规避与替代体式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033254 小班与私教课程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033255 会员进度跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033256 课堂氛围营造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033257 音乐与灯光课室布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033258 线上直播课带课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033259 体态评估与建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033260 孕产瑜伽专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033261 理疗瑜伽方向 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033262 会员社群运营 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033263 有瑜伽证书与稳定带课量经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 店长（职位码: LI-2G3ABA4C55）| 2026-11-29 | 编码区间 SK033264~EXP033285 | 来源清单 - | 覆盖: 新建22词复用2词，门店全盘经营与团队管理 | 缺口: 连锁多店管理留区域批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033264', '门店运营管理', '[]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033265', '门店营业目标与达成', '["营业目标管理"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033266', '门店排班与人力调配', '["排班调配"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033267', '门店陈列与卫生标准', '["陈列卫生"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033268', '库存盘点与订货', '["库存订货"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033269', '收银与日结对账', '["日结对账"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033270', '会员招募与维护', '["会员招募"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033271', '员工培训与带教', '["员工带教"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033272', '巡店整改与标准落地', '["巡店整改"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033273', '促销活动落地', '["活动落地"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033274', '设备报修与安全检查', '["安全检查"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033275', '证照与合规管理', '["证照合规"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033276', '供应商对接与验收', '["供应商验收"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033277', '损耗控制与效期管理', '["效期管理"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033278', '开店筹备与验收', '["开店筹备"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033279', '员工激励与排班公平', '["员工激励"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033280', '外卖平台店铺联动', '["外卖联动"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033281', '数据分析与生意诊断', '[]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033282', '数据日报整理', '["日报整理","数据整理"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033281', 2, 2, NULL),
  ('SK033283', '店铺运营与活动推广', '[]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033284', '会员与私域引流', '["会员运营","私域引流"]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033283', 2, 2, NULL),
  ('EXP033285', '有单店全盘管理与业绩达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["独立负责单店经营","业绩与损耗达标"]}', '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033264', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033264 门店运营管理 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033265 门店营业目标与达成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033266 门店排班与人力调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033267 门店陈列与卫生标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033268 库存盘点与订货 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033269 收银与日结对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033270 会员招募与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033271 员工培训与带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033272 巡店整改与标准落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033273 促销活动落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033274 设备报修与安全检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033275 证照与合规管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033276 供应商对接与验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033277 损耗控制与效期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033278 开店筹备与验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033279 员工激励与排班公平 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033280 外卖平台店铺联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033281 数据分析与生意诊断 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033282 数据日报整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033283 店铺运营与活动推广 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033284 会员与私域引流 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033285 有单店全盘管理与业绩达标经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 外卖运营（职位码: DZ-7N1AQ86BO）| 2026-11-29 | 编码区间 SK033286~EXP033301 | 来源清单 - | 覆盖: 新建16词复用4词，外卖平台店铺线上运营 | 缺口: 连锁品牌外卖线留品牌批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033286', '外卖平台店铺搭建', '["店铺搭建"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033287', '菜单结构与套餐设计', '["菜单设计"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033288', '满减与折扣活动配置', '["活动配置"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033289', '曝光与进店转化优化', '["进店转化"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033290', '下单转化与客单提升', '["客单提升"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033291', '出餐与配送范围协同', '["配送协同"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033292', '图片与菜品详情优化', '["菜品图片优化"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033293', '补贴与投产核算', '["补贴核算"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033294', '峰值出餐与骑手等待优化', '["出餐优化"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033295', '新店起量与流量卡使用', '["新店起量"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033296', '平台规则与违规规避', '["违规规避"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033297', '竞品与市场监测', '["竞品分析","市场监测"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033281', 2, 2, NULL),
  ('SK033298', '老客召回与复购营销', '["老客召回","复购营销"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033019', 2, 2, NULL),
  ('SK033299', '平台活动报名与提报', '["大促报名","活动提报"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033283', 2, 2, NULL),
  ('SK033300', '促销价格与优惠设置', '["促销设置","优惠券配置"]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033283', 2, 2, NULL),
  ('EXP033301', '有外卖店铺月销提升案例', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有单店或品牌外卖增长案例","能说明关键动作"]}', '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033264', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033286 外卖平台店铺搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033287 菜单结构与套餐设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033288 满减与折扣活动配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033289 曝光与进店转化优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033290 下单转化与客单提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033291 出餐与配送范围协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033292 图片与菜品详情优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033293 补贴与投产核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033294 峰值出餐与骑手等待优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033295 新店起量与流量卡使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033296 平台规则与违规规避 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033297 竞品与市场监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033298 老客召回与复购营销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033299 平台活动报名与提报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033300 促销价格与优惠设置 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033301 有外卖店铺月销提升案例 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 奶茶店店员（职位码: FJ-117WM6FC3D）| 2026-11-29 | 编码区间 SK033302~EXP033315 | 来源清单 - | 覆盖: 新建14词复用7词，饮品出品与门店服务 | 缺口: 咖啡茶艺专业线留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033302', '饮品配方与标准化制作', '["饮品制作"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033303', '封口与出品检查', '["出品检查"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033304', '点单收银与推荐', '["点单推荐"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033305', '设备清洗与保养', '["设备清洗"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033306', '高峰期多单并行', '["多单并行"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033307', '门店卫生与消毒', '["门店卫生"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033308', '外卖单打包与贴单', '["外卖打包"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033309', '新品学习与试做', '["新品试做"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033310', '制冰机与冷藏设备巡检', '["设备巡检"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033311', '打烊收尾与闭店流程', '["闭店流程"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033312', '团购券核销', '["团购核销"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL),
  ('SK033313', '供应链与履约', '[]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033314', '库存盘点协助', '["盘点协助"]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033313', 2, 2, NULL),
  ('EXP033315', '有饮品店出品与高峰值守经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有饮品出品岗位经历","高峰期出品稳定"]}', '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033264', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033302 饮品配方与标准化制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033303 封口与出品检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033304 点单收银与推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033305 设备清洗与保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033306 高峰期多单并行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033307 门店卫生与消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033308 外卖单打包与贴单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033309 新品学习与试做 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033310 制冰机与冷藏设备巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033311 打烊收尾与闭店流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033312 团购券核销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033313 供应链与履约 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033314 库存盘点协助 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033315 有饮品店出品与高峰值守经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 地推专员（职位码: 51-1JJR0R38SB）| 2026-11-29 | 编码区间 SK033316~EXP033333 | 来源清单 - | 覆盖: 新建18词复用3词，商户拓展与用户拉新 | 缺口: 渠道大客户留企业服务树
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033316', '市场拓展与商户合作', '[]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033317', '商户陌生拜访与破冰', '["陌生拜访"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033318', '商户需求挖掘与话术', '["需求挖掘"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033319', '平台价值讲解与签约', '["签约转化"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033320', '物料铺设与二维码布点', '["物料铺设"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033321', '地推活动组织与执行', '["活动执行"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033322', '商户异议处理', '["异议处理"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033323', '用户拉新与注册转化', '["用户拉新"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033324', '竞对地推情报反馈', '["情报反馈"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033325', '拜访路线与区域规划', '["拜访路线"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033326', '签约商户回访与激活', '["商户激活"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033327', '战报与业绩追踪', '["业绩追踪"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033328', '商户培训与上线辅导', '["上线辅导"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033329', '佣金与激励政策讲解', '["政策讲解"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033330', '商圈情报与点位选择', '["点位选择"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033331', '与商户结算对账', '["结算对账"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033332', '证件资质收集与审核', '["资质审核"]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('EXP033333', '有地推拉新或签约达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有拉新或签约量化达标记录"]}', '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033316', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033316 市场拓展与商户合作 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033317 商户陌生拜访与破冰 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033318 商户需求挖掘与话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033319 平台价值讲解与签约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033320 物料铺设与二维码布点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033321 地推活动组织与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033322 商户异议处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033323 用户拉新与注册转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033324 竞对地推情报反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033325 拜访路线与区域规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033326 签约商户回访与激活 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033327 战报与业绩追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033328 商户培训与上线辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033329 佣金与激励政策讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033330 商圈情报与点位选择 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033331 与商户结算对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033332 证件资质收集与审核 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033333 有地推拉新或签约达标经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 城市经理（职位码: FJ-1T8T0SWOX9）| 2026-11-29 | 编码区间 SK033334~EXP033350 | 来源清单 - | 覆盖: 新建17词复用3词，城市业务操盘与团队管理 | 缺口: 多城市统筹留区域批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033334', '城市业务目标与拆解', '["城市目标拆解"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033335', '团队搭建与招聘', '["团队搭建"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033336', '商户拓展策略制定', '["拓展策略"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033337', '区域市场分析与竞对动态', '["区域市场分析"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033338', '骑手运力组织与储备', '["运力组织"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033339', '大客户与连锁商户谈判', '["连锁谈判"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033340', '城市营销活动统筹', '["活动统筹"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033341', '预算与费控管理', '["费控管理"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033342', '政府与社区关系维护', '["关系维护"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033343', '团队考核与激励设计', '["激励设计"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033344', '服务质量与舆情处理', '["舆情处理"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033345', '新城市开城筹备', '["开城筹备"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033346', '佣金与补贴政策落地', '["政策落地"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033347', '经营例会与复盘机制', '["经营复盘","例会机制"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033281', 2, 2, NULL),
  ('SK033348', '客户分层运营', '["客户分层","分层触达"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033019', 2, 2, NULL),
  ('SK033349', '跨部门协同推进', '["跨部门协同"]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033283', 2, 2, NULL),
  ('EXP033350', '有城市级业务操盘与团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["操盘过城市级业务","带过一线团队"]}', '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033316', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033334 城市业务目标与拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033335 团队搭建与招聘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033336 商户拓展策略制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033337 区域市场分析与竞对动态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033338 骑手运力组织与储备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033339 大客户与连锁商户谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033340 城市营销活动统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033341 预算与费控管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033342 政府与社区关系维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033343 团队考核与激励设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033344 服务质量与舆情处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033345 新城市开城筹备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033346 佣金与补贴政策落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033347 经营例会与复盘机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033348 客户分层运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033349 跨部门协同推进 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033350 有城市级业务操盘与团队管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 团购业务员（职位码: 51-OFGBZW56B）| 2026-11-29 | 编码区间 SK033351~EXP033361 | 来源清单 - | 覆盖: 新建11词复用9词，团购套餐销售与商户服务 | 缺口: 广告销售留广告批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033351', '商户拜访与团购方案讲解', '["方案讲解"]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033352', '团购套餐设计与定价', '["套餐设计"]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033353', '上架素材准备', '["素材准备"]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033354', '核销与到店转化跟进', '["到店转化"]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033355', '佣金结算与对账', '["佣金对账"]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033356', '商户续单与增单', '["续单增单"]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033357', '达人与探店合作', '["探店合作"]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033358', '活动档期与流量争取', '["档期争取"]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033359', '客户异动与流失挽回', '["流失挽回"]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('SK033360', '商户回访与满意度', '["商户回访"]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL),
  ('EXP033361', '有团购签约与核销达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有签约户数与核销达标记录"]}', '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033316', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033351 商户拜访与团购方案讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033352 团购套餐设计与定价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033353 上架素材准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033354 核销与到店转化跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033355 佣金结算与对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033356 商户续单与增单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033357 达人与探店合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033358 活动档期与流量争取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033359 客户异动与流失挽回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033360 商户回访与满意度 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033361 有团购签约与核销达标经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 婚庆（职位码: 51-11TBRCVNW9）| 2026-11-29 | 编码区间 SK033362~EXP033378 | 来源清单 - | 覆盖: 新建17词复用4词，婚礼全案策划与现场执行 | 缺口: 会展活动留会展批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033362', '婚庆与会展服务', '[]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033363', '婚礼方案与预算制定', '["婚礼方案"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033364', '婚礼场地布置', '["场地布置"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033365', '婚礼人员统筹协调', '["人员协调"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033366', '婚礼流程与彩排', '["婚礼彩排"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033367', '客户需求访谈与定制', '["需求访谈"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033368', '供应商比价与签约', '["供应商签约"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033369', '现场执行与突发应对', '["现场执行"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033370', '花艺与布置风格设计', '["花艺设计"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033371', '婚礼当日内场控场', '["内场控场"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033372', '售后与素材交付', '["素材交付"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033373', '客户转介绍经营', '["转介绍经营"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033374', '报价与合同签订', '["合同签订"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033375', '淡旺季档期管理', '["档期管理"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033376', '案例作品集维护', '["作品集维护"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('SK033377', '线上获客与社群运营', '["线上获客"]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL),
  ('EXP033378', '有婚礼全案落地与转介绍经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有全案婚礼落地案例","有转介绍订单"]}', '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033362', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033362 婚庆与会展服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033363 婚礼方案与预算制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033364 婚礼场地布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033365 婚礼人员统筹协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033366 婚礼流程与彩排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033367 客户需求访谈与定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033368 供应商比价与签约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033369 现场执行与突发应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033370 花艺与布置风格设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033371 婚礼当日内场控场 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033372 售后与素材交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033373 客户转介绍经营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033374 报价与合同签订 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033375 淡旺季档期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033376 案例作品集维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033377 线上获客与社群运营 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033378 有婚礼全案落地与转介绍经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 宠物美容（职位码: 51-OZK4RM5DT）| 2026-11-29 | 编码区间 SK033379~EXP033392 | 来源清单 - | 覆盖: 新建14词复用7词，犬猫美容洗护与造型 | 缺口: 赛场级造型留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033379', '宠物服务', '[]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK033380', '犬猫洗护与吹干定型', '["洗护定型"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033381', '造型修剪与品种造型', '["造型修剪"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033382', '毛结处理与剃毛安全', '["毛结处理"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033383', '耳道清理与肛门腺', '["耳道清理"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033384', '指甲修剪与足底毛', '["指甲修剪"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033385', '宠物行为安抚与保定', '["行为安抚"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033386', '皮肤异常观察与告知', '["皮肤观察"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('TOL033387', '美容工具与消毒', '["美容工具"]', 'TOOL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033388', '服务前健康确认', '["健康确认"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033389', '洗护记录与回访提醒', '["洗护提醒"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033390', '宠物SPA与药浴项目', '["宠物SPA"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033391', '美容事故应急处理', '["事故应急"]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('EXP033392', '有宠物美容经验与洗护量达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有稳定洗护量","持相关培训记录"]}', '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033379', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033379 宠物服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK033380 犬猫洗护与吹干定型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033381 造型修剪与品种造型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033382 毛结处理与剃毛安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033383 耳道清理与肛门腺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033384 指甲修剪与足底毛 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033385 宠物行为安抚与保定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033386 皮肤异常观察与告知 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL033387 美容工具与消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033388 服务前健康确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033389 洗护记录与回访提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033390 宠物SPA与药浴项目 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033391 美容事故应急处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033392 有宠物美容经验与洗护量达标 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 宠物服务（职位码: 51-2F0I5POC21）| 2026-11-29 | 编码区间 SK033393~EXP033405 | 来源清单 - | 覆盖: 新建13词复用7词，宠物门店综合服务与寄养 | 缺口: 医疗诊疗留宠物医疗专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033393', '宠物寄养与看护', '["宠物寄养"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033394', '喂养与日常照料', '["日常照料"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033395', '遛犬与户外活动', '["遛犬活动"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033396', '宠物用品销售与推荐', '["用品推荐"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033397', '洗护预约与排队管理', '["预约排队"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033398', '寄养环境消毒通风', '["环境消毒"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033399', '宠物健康异常上报', '["健康上报"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033400', '活体与用品进货验收', '["进货验收"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033401', '宠物保险与协议签署', '["保险协议"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033402', '离店交接与注意事项告知', '["离店交接"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033403', '宠物摄影与社群内容', '["宠物摄影"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('SK033404', '宠物食品效期管理', '["食品效期"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL),
  ('EXP033405', '有宠物门店综合服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有门店寄养洗护综合经验"]}', '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033379', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033393 宠物寄养与看护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033394 喂养与日常照料 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033395 遛犬与户外活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033396 宠物用品销售与推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033397 洗护预约与排队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033398 寄养环境消毒通风 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033399 宠物健康异常上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033400 活体与用品进货验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033401 宠物保险与协议签署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033402 离店交接与注意事项告知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033403 宠物摄影与社群内容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033404 宠物食品效期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033405 有宠物门店综合服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-005 生活服务(O2O) × 职位 美容美发师（职位码: LI-1B7PYC9UX3）| 2026-11-29 | 编码区间 SK033406~EXP033419 | 来源清单 [970000006] 美发师国家职业技能标准 | 中国就业培训技术指导中心 | https://www.osta.org.cn/zcwj/attachment/20240410_35.pdf | 覆盖: 新建14词复用6词，美发洗剪吹烫染与头皮护理 | 缺口: 沙龙总监级造型留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033406', '洗剪吹标准化操作', '["洗剪吹"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK033174', 2, 2, '[970000006]'),
  ('SK033407', '烫发与染发操作', '["烫染操作"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK033174', 2, 2, '[970000006]'),
  ('SK033408', '发型设计与脸型适配', '["发型设计"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'STANDARD', 'SK033174', 2, 2, '[970000006]'),
  ('SK033409', '头皮护理与染烫损伤修复', '["头皮护理"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033410', '工具消毒与卫生规范', '["工具消毒"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033411', '药水配比与过敏测试', '["过敏测试"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033412', '顾客发型沟通与建议', '["发型沟通"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033413', '助理洗发与按摩服务', '["洗发按摩"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033414', '办卡与项目推荐', '["办卡推荐"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033415', '门店轮位与业绩目标', '["轮位目标"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033416', '新流行发型学习', '["流行发型学习"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033417', '儿童与老人理发适配', '["老幼理发"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('SK033418', '耗材领用与盘点', '["耗材盘点"]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL),
  ('EXP033419', '有美发师资格与剪烫染实操经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持美发师类资格","有剪烫染实操"]}', '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033174', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK033409 头皮护理与染烫损伤修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033410 工具消毒与卫生规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033411 药水配比与过敏测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033412 顾客发型沟通与建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033413 助理洗发与按摩服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033414 办卡与项目推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033415 门店轮位与业绩目标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033416 新流行发型学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033417 儿童与老人理发适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK033418 耗材领用与盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP033419 有美发师资格与剪烫染实操经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-005 生活服务(O2O) × 修正批次（补足被外科移除行后的职位关联至20行）| 2026-11-29 | 编码区间 SK033415~SK033417 | 来源清单 - | 覆盖: 追加修正3词 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033415', '会员体式对比拍照服务', '["体式对比"]', 'SKILL', NULL, '["LI-2HEUON5JDJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK033415 会员体式对比拍照服务 | LLM_GEN 待人工补充来源
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033416', '手部护理套餐组合', '["护理套餐"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK033416 手部护理套餐组合 | LLM_GEN 待人工补充来源
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK033417', '美甲工具采购与验收', '["工具验收"]', 'SKILL', NULL, '["LI-K6U9V1427"]', 'LLM_GEN', 'SK033001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK033417 美甲工具采购与验收 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-005 生活服务(O2O) × 修正批次（补足关联移除后职位至20行）| 2026-11-29 | 编码区间 SK044958~SK044987 | 来源清单 - | 覆盖: 追加修正30词 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK044987', '婚礼物料清单管理', '[]', 'SKILL', NULL, '["51-11TBRCVNW9"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044986', '维修满意度回访', '[]', 'SKILL', NULL, '["51-12MFBR693X"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044985', '地推战报复盘', '[]', 'SKILL', NULL, '["51-1JJR0R38SB"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044984', '母婴用品使用指导', '[]', 'SKILL', NULL, '["51-1R8J2313IF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044983', '热石与艾灸配合服务', '[]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044982', '客户偏好档案记录', '[]', 'SKILL', NULL, '["51-1UY3Y6SR5H"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044981', '宠物寄养每日播报', '[]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044980', '多宠分离照护', '[]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044979', '到店核销数据周报', '[]', 'SKILL', NULL, '["51-OFGBZW56B"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044978', '美容前后对比留档', '[]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044977', '疑难毛结处理台账', '[]', 'SKILL', NULL, '["51-OZK4RM5DT"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044976', '主板维修返修率统计', '[]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044975', '屏幕总成品质抽检', '[]', 'SKILL', NULL, '["51-VHJEC7O7K"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044974', '餐箱温度维持技巧', '[]', 'SKILL', NULL, '["DZ-1W6TKLAANF"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044973', '出餐与调度联动优化', '[]', 'SKILL', NULL, '["DZ-7N1AQ86BO"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044972', '饮品冰甜度标准执行', '[]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044971', '班次交接核对', '[]', 'SKILL', NULL, '["FJ-117WM6FC3D"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044970', '足浴水温与时长控制', '[]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044969', '修脚工具一对一消毒', '[]', 'SKILL', NULL, '["FJ-1RQR60AP5T"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044968', '骑手满意度座谈', '[]', 'SKILL', NULL, '["FJ-1T8T0SWOX9"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044967', '代驾服务费争议处理', '[]', 'SKILL', NULL, '["FJ-1V1WRUKBJ"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044966', '辅食过敏观察记录', '[]', 'SKILL', NULL, '["FJ-2B88PNUGV0"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044965', '护理排程与卡项核销', '[]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044964', '皮肤管理前后对比留档', '[]', 'SKILL', NULL, '["FJ-ZIJFU4YEM"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044963', '家政服务交接清单', '[]', 'SKILL', NULL, '["JM-2MTEBOKD8K"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044962', '剪发模型练习记录', '[]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044961', '染烫过敏复测流程', '[]', 'SKILL', NULL, '["LI-1B7PYC9UX3"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044960', '体测数据月度对比', '[]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044959', '训练器械消毒轮值', '[]', 'SKILL', NULL, '["LI-1Y2AY9MYIU"]', 'LLM_GEN', 'SK033001', 2, 2, NULL),
  ('SK044958', '店铺损耗日清点', '[]', 'SKILL', NULL, '["LI-2G3ABA4C55"]', 'LLM_GEN', 'SK033001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK044987 婚礼物料清单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044986 维修满意度回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044985 地推战报复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044984 母婴用品使用指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044983 热石与艾灸配合服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044982 客户偏好档案记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044981 宠物寄养每日播报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044980 多宠分离照护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044979 到店核销数据周报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044978 美容前后对比留档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044977 疑难毛结处理台账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044976 主板维修返修率统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044975 屏幕总成品质抽检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044974 餐箱温度维持技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044973 出餐与调度联动优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044972 饮品冰甜度标准执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044971 班次交接核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044970 足浴水温与时长控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044969 修脚工具一对一消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044968 骑手满意度座谈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044967 代驾服务费争议处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044966 辅食过敏观察记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044965 护理排程与卡项核销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044964 皮肤管理前后对比留档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044963 家政服务交接清单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044962 剪发模型练习记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044961 染烫过敏复测流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044960 体测数据月度对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044959 训练器械消毒轮值 | LLM_GEN 待人工补充来源
-- [REVIEW] SK044958 店铺损耗日清点 | LLM_GEN 待人工补充来源
