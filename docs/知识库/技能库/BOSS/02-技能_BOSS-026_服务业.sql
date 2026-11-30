-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-026 服务业 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-026 服务业 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK121879~SK121883 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121879', '服务业技能域', '["服务业技能树"]', 'SKILL', NULL, '["LI-D06OGVPNU","LI-2AA71LATPI","51-1V1A3ASQU"]', 'STANDARD', NULL, 1, 2, '[992000001]'),
  ('SK121880', '门店与服务运营', '[]', 'SKILL', NULL, '["LI-D06OGVPNU","LI-2AA71LATPI","51-1V1A3ASQU"]', 'STANDARD', 'SK121879', 2, 2, '[992000001]'),
  ('SK121881', '安保勤务', '[]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ","JC-2LEQHZFRGE","JC-6V4NHUV2V"]', 'STANDARD', 'SK121879', 2, 2, '[992000001]'),
  ('SK121882', '技防与消防管理', '[]', 'SKILL', NULL, '["JC-2QVS1CXL8B","JC-QXWYMK9Q2"]', 'STANDARD', 'SK121879', 2, 2, '[992000001]'),
  ('SK121883', '案场形象与礼宾', '[]', 'SKILL', NULL, '["JC-1X86MDS2EK","JC-SR1CV8DCK","JC-1CA30RK7L3"]', 'STANDARD', 'SK121879', 2, 2, '[992000001]');
COMMIT;
-- BATCH: 行业 BOSS-026 服务业 × 职位 店长（职位码: LI-D06OGVPNU）| 2026-11-29 | 编码区间 SK121884~SK121900 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建17词复用3词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121884', '门店经营目标管理', '["经营目标管理"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121885', '排班考勤与人员调度', '["排班考勤调度"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121886', '商品与服务质量巡检', '["质量巡检"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121887', '明码标价与价签管理', '["明码标价管理"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121888', '会员开发与维护', '["会员开发维护"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121889', '促销活动落地执行', '["促销落地"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121890', '现金与营收对账', '["现金营收对账"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121891', '顾客投诉处理与回访', '["投诉处理回访"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121892', '员工带训与绩效沟通', '["带训绩效沟通"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121893', '消防安全与应急演练', '["消防应急演练"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121894', '经营数据日报周报', '["经营日报周报"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121895', '社群与私域客户运营', '["社群私域运营"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121896', '异业合作与周边商户联动', '["异业合作联动"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121897', '食品安全或服务卫生自查', '["卫生自查"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('EXP121898', '有门店管理经验与业绩达标', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["店长一年以上","业绩预算达标"]}', '["LI-D06OGVPNU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121899', '服务纠纷先行赔付处理', '["先行赔付处理"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121900', '晨会夕会与目标宣导', '["晨会夕会宣导"]', 'SKILL', NULL, '["LI-D06OGVPNU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121888 会员开发与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121889 促销活动落地执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121890 现金与营收对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121892 员工带训与绩效沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121893 消防安全与应急演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121894 经营数据日报周报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121895 社群与私域客户运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121896 异业合作与周边商户联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121900 晨会夕会与目标宣导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 收银员（职位码: LI-2AA71LATPI）| 2026-11-29 | 编码区间 SK121901~SK121920 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121901', '现金收银与验钞', '["现金收银验钞"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121902', '移动支付与扫码收款', '["移动支付收款"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121903', '发票开具与红冲', '["发票开具红冲"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121904', '会员积分与储值卡操作', '["会员储值操作"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121905', '折扣优惠与活动核销', '["折扣活动核销"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121906', '日结对账与长短款处理', '["日结长短款"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121907', '收银小票与退换货单据', '["退换单据处理"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121908', '排队叫号与顾客分流', '["排队分流"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121909', '收银台卫生与票据整理', '["收银台整理"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121910', '错收漏收与赔付处理', '["错漏收赔付"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121911', '备用金申领与交接', '["备用金交接"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('TOL121912', '收银系统故障应急', '["收银系统应急"]', 'TOOL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121913', '顾客咨询与指引', '["顾客咨询指引"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121914', '老年顾客支付协助', '["老年支付协助"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('EXP121915', '有收银经验与账实相符记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["收银一年以上","账实相符零差错"]}', '["LI-2AA71LATPI"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121916', '防抢防盗与尾箱管理', '["防抢防盗尾箱"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121917', '班次交接与款项移交', '["班次款项移交"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121918', '消费争议首响与记录', '["消费争议首响"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121919', '多业态收银流程切换', '["多业态收银切换"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121920', '节假日高峰收银组织', '["高峰收银组织"]', 'SKILL', NULL, '["LI-2AA71LATPI"]', 'LLM_GEN', 'SK121880', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121901 现金收银与验钞 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121902 移动支付与扫码收款 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121904 会员积分与储值卡操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121905 折扣优惠与活动核销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121906 日结对账与长短款处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121908 排队叫号与顾客分流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121909 收银台卫生与票据整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121911 备用金申领与交接 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121912 收银系统故障应急 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121916 防抢防盗与尾箱管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121917 班次交接与款项移交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121919 多业态收银流程切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121920 节假日高峰收银组织 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 服务员（职位码: 51-1V1A3ASQU）| 2026-11-29 | 编码区间 SK121921~SK121939 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121921', '顾客迎接与引位', '["迎接引位"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121922', '点单记录与复述确认', '["点单复述确认"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121923', '餐水递送与桌面服务', '["递送桌面服务"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121924', '结账引导与支付协助', '["结账支付协助"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121925', '顾客投诉受理与上报', '["投诉受理上报"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121926', '用餐环境整理与翻台', '["环境整理翻台"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121927', '明码标价与菜单告知', '["明码标价告知"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121928', '过敏与忌口询问提醒', '["过敏忌口提醒"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121929', '特殊人群照护服务', '["特殊人群照护"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121930', '高峰期多点协同', '["高峰多点协同"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121931', '服务用语与仪容仪态', '["服务用语仪态"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121932', '卫生清洁与餐具消毒', '["清洁餐具消毒"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121933', '促销信息与会员推荐', '["促销会员推荐"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('EXP121934', '有服务岗位经验与健康证', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["服务员一年以上","健康证有效"]}', '["51-1V1A3ASQU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]'),
  ('SK121935', '收台归位与备品补充', '["收台备品补充"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121936', '突发事件呼叫响应', '["突发事件响应"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121937', '多语言基本问候', '["多语言问候"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121938', '团队协作与补位意识', '["协作补位"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'LLM_GEN', 'SK121880', 3, 2, NULL),
  ('SK121939', '消费凭证与结算告知', '["结算凭证告知"]', 'SKILL', NULL, '["51-1V1A3ASQU"]', 'STANDARD', 'SK121880', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK121922 点单记录与复述确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121923 餐水递送与桌面服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121926 用餐环境整理与翻台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121928 过敏与忌口询问提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121930 高峰期多点协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121931 服务用语与仪容仪态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121932 卫生清洁与餐具消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121933 促销信息与会员推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121935 收台归位与备品补充 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121936 突发事件呼叫响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121937 多语言基本问候 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121938 团队协作与补位意识 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 保安员（职位码: LI-2CJYK6K6ZQ）| 2026-11-29 | 编码区间 SK121940~SK121959 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html [992000002] 保安员国家职业技能标准 全文 | 人社部职业技能鉴定中心 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020241218499693868026.pdf | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121940', '门岗值守与验证登记', '["门岗验证登记"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121941', '出入人员与物品查验', '["出入物品查验"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121942', '区域巡逻与打点记录', '["区域巡逻打点"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121943', '监控值机与异常研判', '["监控值机研判"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121944', '守护目标与重点部位守护', '["重点部位守护"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121945', '安全检查与违禁品识别', '["安全检查违禁品"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121946', '随身护卫基础要领', '["随身护卫要领"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121947', '突发事件先期处置', '["突发事件处置"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121948', '火警水警应急联动', '["火警水警联动"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121949', '聚集人群疏导与报警', '["人群疏导报警"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121950', '求助救助与失物招领', '["求助救助失物"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121951', '警情对接与移交', '["警情对接移交"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121952', '勤务记录与交班日志', '["勤务交班日志"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121953', '防护装备与器械使用', '["防护器械使用"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121954', '车辆道闸与停放引导', '["车辆道闸引导"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121955', '顾客问询与指引服务', '["问询指引服务"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121956', '安保方案与岗位须知学习', '["安保方案学习"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('EXP121957', '有保安员证与岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持保安员证","门岗巡逻一年以上"]}', '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121958', '夜间值守与打盹防控', '["夜间值守防控"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121959', '紧急集合与预案演练', '["紧急集合演练"]', 'SKILL', NULL, '["LI-2CJYK6K6ZQ"]', 'STANDARD', 'SK121881', 3, 2, '[992000001,992000002]');
COMMIT;
-- [REVIEW] SK121954 车辆道闸与停放引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121955 顾客问询与指引服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121958 夜间值守与打盹防控 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 秩序员（职位码: JC-2LEQHZFRGE）| 2026-11-29 | 编码区间 SK121960~SK121979 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121960', '小区出入口秩序管理', '["出入口秩序管理"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121961', '访客登记与放行标准', '["访客登记放行"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121962', '装修施工与出入管理', '["装修出入管理"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121963', '车辆秩序与消防通道管控', '["车辆通道管控"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121964', '非机动车停放治理', '["非机动车治理"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121965', '高空抛物巡视与宣传', '["高空抛物巡视"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121966', '异常人员识别与关注', '["异常人员识别"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121967', '邻里纠纷劝解与上报', '["邻里纠纷劝解"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121968', '电梯困人安抚与联动', '["电梯困人联动"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121969', '巡更打点与电子巡更', '["电子巡更打点"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121970', '对讲机规范与呼号纪律', '["对讲呼号纪律"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121971', '垃圾分类投放点值守', '["垃圾投放值守"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121972', '极端天气预警响应', '["极端天气响应"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121973', '业主求助与便民服务', '["业主求助便民"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('EXP121974', '有秩序维护经验与保安员证', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["秩序岗一年以上","持保安员证"]}', '["JC-2LEQHZFRGE"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121975', '消防器材点检配合', '["消防器材点检"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121976', '监控中心呼叫应答', '["监控呼叫应答"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121977', '节庆人流管控', '[]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121978', '装修噪音与投诉协调', '["噪音投诉协调"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121979', '交接班区域问题移交', '["交接区域移交"]', 'SKILL', NULL, '["JC-2LEQHZFRGE"]', 'LLM_GEN', 'SK121881', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121962 装修施工与出入管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121963 车辆秩序与消防通道管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121964 非机动车停放治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121965 高空抛物巡视与宣传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121968 电梯困人安抚与联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121971 垃圾分类投放点值守 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121972 极端天气预警响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121973 业主求助与便民服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121975 消防器材点检配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121976 监控中心呼叫应答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121977 节庆人流管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121978 装修噪音与投诉协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121979 交接班区域问题移交 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 安保队员（职位码: JC-6V4NHUV2V）| 2026-11-29 | 编码区间 SK121980~SK121999 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html [992000002] 保安员国家职业技能标准 全文 | 人社部职业技能鉴定中心 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020241218499693868026.pdf | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121980', '队列队形与军姿训练', '["队列军姿训练"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001,992000002]'),
  ('SK121981', '集体巡逻与队形展开', '["集体巡逻队形"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121982', '交接班仪式与装备清点', '["交接装备清点"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001,992000002]'),
  ('SK121983', '大型活动安保站位', '["活动安保站位"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121984', '人群控制与分流引导', '["人群控制分流"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121985', '突发事件小组协同', '["小组协同处置"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121986', '体能训练与器械训练', '["体能器械训练"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001,992000002]'),
  ('SK121987', '消防演练与水带操作', '["消防水带操作"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121988', '防暴叉盾牌棍使用', '["防暴器械使用"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121989', '门岗轮换与岗位纪律', '["门岗轮换纪律"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121990', '宿舍内务与备勤制度', '["内务备勤制度"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001,992000002]'),
  ('SK121991', '拾金不昧与好人好事登记', '["拾金不昧登记"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121992', '紧急集合与拉动检验', '["紧急集合拉动"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001,992000002]'),
  ('SK121993', '车辆指挥手势操', '["车辆指挥手势"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('EXP121994', '有集体安保勤务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["安保队一年以上","大型活动保障经验"]}', '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK121995', '军体拳与基本功展示', '["军体拳展示"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121996', '警报信号与响应流程', '["警报响应流程"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001,992000002]'),
  ('SK121997', '监控联动与对讲指挥', '["监控对讲指挥"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121998', '队员互助与临时替岗', '["互助替岗"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK121999', '安保服务记录规范填写', '["勤务记录填写"]', 'SKILL', NULL, '["JC-6V4NHUV2V"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]');
COMMIT;
-- [REVIEW] SK121987 消防演练与水带操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121991 拾金不昧与好人好事登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121993 车辆指挥手势操 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121995 军体拳与基本功展示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121997 监控联动与对讲指挥 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121998 队员互助与临时替岗 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 保安部保安员（职位码: JC-1DVYHRU5MD）| 2026-11-29 | 编码区间 SK122000~SK122019 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122000', '部门内务与制度执行', '["部门内务制度"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK122001', '钥匙与对讲装备管理', '["钥匙装备管理"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122002', '监控录像调阅与留存', '["录像调阅留存"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122003', '消防联动报警确认', '["消防联动确认"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122004', '区域巡检与隐患上报', '["巡检隐患上报"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK122005', '装修押金与出入证办理', '["出入证办理"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122006', '贵重物品暂存与登记', '["贵重物品暂存"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122007', '停车场纠纷与剐蹭处理', '["停车场纠纷处理"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122008', '醉酒滋事与报警协助', '["醉酒滋事处置"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK122009', '外来施工人员管理', '["施工人员管理"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122010', '安防设施巡检报修', '["安防设施报修"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122011', '安保台账与月度总结', '["安保台账总结"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122012', '门岗礼仪与形象规范', '["门岗礼仪形象"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('EXP122013', '有保安部内勤与外勤复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["保安部一年以上","内外勤复合"]}', '["JC-1DVYHRU5MD"]', 'STANDARD', 'SK121881', 3, 2, '[992000001]'),
  ('SK122014', '停电停水应急值守', '["停电停水值守"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122015', '访客车辆预约放行', '["访客车辆放行"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122016', '消防控制室配合值守', '["消控配合值守"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122017', '失物招领与监控比对', '["失物监控比对"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122018', '犬只宠物伤人预防劝导', '["宠物伤人劝导"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL),
  ('SK122019', '台风暴雨前加固巡查', '["台风加固巡查"]', 'SKILL', NULL, '["JC-1DVYHRU5MD"]', 'LLM_GEN', 'SK121881', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122001 钥匙与对讲装备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122002 监控录像调阅与留存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122003 消防联动报警确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122005 装修押金与出入证办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122006 贵重物品暂存与登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122007 停车场纠纷与剐蹭处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122009 外来施工人员管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122010 安防设施巡检报修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122011 安保台账与月度总结 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122012 门岗礼仪与形象规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122014 停电停水应急值守 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122015 访客车辆预约放行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122016 消防控制室配合值守 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122017 失物招领与监控比对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122018 犬只宠物伤人预防劝导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122019 台风暴雨前加固巡查 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 消控员（职位码: JC-2QVS1CXL8B）| 2026-11-29 | 编码区间 SK122020~SK122039 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html [992000002] 保安员国家职业技能标准 全文 | 人社部职业技能鉴定中心 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020241218499693868026.pdf | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122020', '消防控制室24小时值守', '["消控室值守"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'STANDARD', 'SK121882', 3, 2, '[992000001,992000002]'),
  ('TOL122021', '火灾报警控制器操作', '["报警控制器操作"]', 'TOOL', NULL, '["JC-2QVS1CXL8B"]', 'STANDARD', 'SK121882', 3, 2, '[992000001]'),
  ('SK122022', '火警确认与初期处置流程', '["火警确认处置"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'STANDARD', 'SK121882', 3, 2, '[992000001,992000002]'),
  ('SK122023', '误报复位与记录', '["误报复位记录"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122024', '联动设备状态巡检', '["联动设备巡检"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'STANDARD', 'SK121882', 3, 2, '[992000001,992000002]'),
  ('SK122025', '消控室交接班记录', '["消控交接班记录"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122026', '应急广播与疏散指令播发', '["应急广播疏散"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'STANDARD', 'SK121882', 3, 2, '[992000001,992000002]'),
  ('TOL122027', '消防水泵与风机手动启停', '["水泵风机启停"]', 'TOOL', NULL, '["JC-2QVS1CXL8B"]', 'STANDARD', 'SK121882', 3, 2, '[992000001,992000002]'),
  ('SK122028', '消防值班日志填写', '["消防值班日志"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122029', '维保单位到场配合', '["维保到场配合"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122030', '消防检查与年检迎检', '["年检迎检配合"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122031', '持证上岗与继续教育', '["持证继续教育"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'STANDARD', 'SK121882', 3, 2, '[992000001]'),
  ('SK122032', '监控与消控双屏值守', '["双屏值守"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122033', '故障停用系统报备', '["故障停用报备"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('EXP122034', '有消防设施操作员证', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持消防设施操作员证","消控值班一年以上"]}', '["JC-2QVS1CXL8B"]', 'STANDARD', 'SK121882', 3, 2, '[992000001]'),
  ('SK122035', '吸烟与动火作业巡查', '["动火作业巡查"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122036', '消防控制室档案管理', '["消控档案管理"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122037', '夜间警情复核', '[]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122038', '与秩序岗的联动呼叫', '["秩序岗联动呼叫"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122039', '断电应急与UPS切换', '["断电UPS切换"]', 'SKILL', NULL, '["JC-2QVS1CXL8B"]', 'LLM_GEN', 'SK121882', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122023 误报复位与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122025 消控室交接班记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122028 消防值班日志填写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122029 维保单位到场配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122030 消防检查与年检迎检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122032 监控与消控双屏值守 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122033 故障停用系统报备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122035 吸烟与动火作业巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122036 消防控制室档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122037 夜间警情复核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122038 与秩序岗的联动呼叫 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122039 断电应急与UPS切换 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 环保安防科长（职位码: JC-QXWYMK9Q2）| 2026-11-29 | 编码区间 SK122040~SK122059 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122040', '安保制度体系与排班管理', '["安保制度排班"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'STANDARD', 'SK121882', 3, 2, '[992000001]'),
  ('SK122041', '环境卫生标准与检查考核', '["环卫检查考核"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122042', '保安队员培训与考核', '["队员培训考核"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'STANDARD', 'SK121882', 3, 2, '[992000001]'),
  ('SK122043', '突发事件应急预案编制', '["应急预案编制"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'STANDARD', 'SK121882', 3, 2, '[992000001]'),
  ('SK122044', '消防器材年检与换药', '["器材年检换药"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122045', '安防设备采购与验收', '["安防设备验收"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122046', '监控点位规划与盲区治理', '["监控盲区治理"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122047', '垃圾分类与清运监督', '["垃圾分类清运监督"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122048', '四害消杀外包监督', '["消杀外包监督"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122049', '安保费用预算与控制', '["安保预算控制"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122050', '警企联动与辖区派出所对接', '["警企联动对接"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'STANDARD', 'SK121882', 3, 2, '[992000001]'),
  ('SK122051', '消防演练组织与评估', '["消防演练评估"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122052', '月度安全工作报告', '["月度安全报告"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122053', '保洁绿化外包考核', '[]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('EXP122054', '有安保管理科长经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["安保管理两年以上","持中级以上保安员证"]}', '["JC-QXWYMK9Q2"]', 'STANDARD', 'SK121882', 3, 2, '[992000001]'),
  ('SK122055', '极端天气防汛防台组织', '["防汛防台组织"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('TOL122056', '门禁道闸系统维护', '["门禁道闸维护"]', 'TOOL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122057', '员工宿舍与备勤管理', '["宿舍备勤管理"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122058', '危化品与动火作业审批', '["动火审批管理"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'LLM_GEN', 'SK121882', 3, 2, NULL),
  ('SK122059', '影像证据留存规范', '["影像证据留存"]', 'SKILL', NULL, '["JC-QXWYMK9Q2"]', 'STANDARD', 'SK121882', 3, 2, '[992000001]');
COMMIT;
-- [REVIEW] SK122041 环境卫生标准与检查考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122044 消防器材年检与换药 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122045 安防设备采购与验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122046 监控点位规划与盲区治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122047 垃圾分类与清运监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122048 四害消杀外包监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122049 安保费用预算与控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122051 消防演练组织与评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122052 月度安全工作报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122053 保洁绿化外包考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122055 极端天气防汛防台组织 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL122056 门禁道闸系统维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122057 员工宿舍与备勤管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122058 危化品与动火作业审批 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 形象保安（职位码: JC-1X86MDS2EK）| 2026-11-29 | 编码区间 SK122060~EXP122079 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html [992000002] 保安员国家职业技能标准 全文 | 人社部职业技能鉴定中心 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020241218499693868026.pdf [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122060', '迎宾站姿与敬礼规范', '["迎宾站姿敬礼"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122061', '门童迎送与开门服务', '["迎送开门服务"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122062', '访客引导与电梯陪同', '["引导电梯陪同"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122063', '仪容仪表与着装标准', '["仪容着装标准"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001,992000002]'),
  ('SK122064', '代客泊车引导与交钥匙', '["代客泊车引导"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122065', '雨伞接送与遮阳服务', '["雨伞接送服务"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122066', '高档客户识别与礼遇', '["客户识别礼遇"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122067', '门岗异常情况优雅处置', '["异常优雅处置"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122068', '出入车辆指挥手势', '["出入车辆手势"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122069', '与前台礼宾的信息配合', '["礼宾信息配合"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122070', '失物登记与归还流程', '["失物登记归还"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122071', '形象岗交接与区域整备', '["形象岗交接整备"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('EXP122072', '有形象岗或金钥匙配合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["形象岗一年以上","高端物业经验"]}', '["JC-1X86MDS2EK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122073', '投诉首响与礼貌安抚', '["投诉礼貌安抚"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'STANDARD', 'SK121883', 3, 2, '[992000003]'),
  ('SK122074', '儿童与老人出入关照', '["儿童老人关照"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122075', '大型活动迎宾列队', '["活动迎宾列队"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122076', '安防耳麦与后台呼应', '["耳麦后台呼应"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122077', '停车费代收与票据', '["停车代收票据"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122078', '非开放区域礼貌拦阻', '["礼貌拦阻引导"]', 'SKILL', NULL, '["JC-1X86MDS2EK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('EXP122079', '有保安员证与形象达标记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持保安员证","形象考核达标"]}', '["JC-1X86MDS2EK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]');
COMMIT;
-- [REVIEW] SK122061 门童迎送与开门服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122062 访客引导与电梯陪同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122064 代客泊车引导与交钥匙 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122065 雨伞接送与遮阳服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122066 高档客户识别与礼遇 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122068 出入车辆指挥手势 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122069 与前台礼宾的信息配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122070 失物登记与归还流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122071 形象岗交接与区域整备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122074 儿童与老人出入关照 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122076 安防耳麦与后台呼应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122077 停车费代收与票据 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 案场秩序维护员（职位码: JC-SR1CV8DCK）| 2026-11-29 | 编码区间 SK122080~SK122099 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122080', '案场开放迎客动线管控', '["案场动线管控"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122081', '看房客户排队与叫号秩序', '["看房排队叫号"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122082', '样板间限流与人数控制', '["样板间限流"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122083', '水牌展架与物料摆放', '["水牌物料摆放"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122084', '沙盘区与洽谈区秩序', '["沙盘洽谈秩序"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122085', '竞踩与可疑人员识别', '["竞踩人员识别"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122086', '客户纠纷与冲突劝导', '["客户冲突劝导"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122087', '车辆引导与VIP车位预留', '["VIP车位引导"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122088', '儿童看护提示与安全警示', '["儿童安全警示"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122089', '开盘活动人流组织', '["开盘人流组织"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122090', '收场闭馆与安全检查', '["闭馆安全检查"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122091', '夜间案场看护与巡逻', '["夜间看护巡逻"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122092', '监控配合与影像取证', '["监控影像取证"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122093', '销售团队秩序配合', '["销售秩序配合"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('EXP122094', '有案场安保经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["案场安保半年以上","开盘保障经验"]}', '["JC-SR1CV8DCK"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122095', '雨雪天防滑与地垫管理', '["雨雪防滑地垫"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122096', '样板间拖鞋与鞋套管理', '["鞋套管理"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122097', '蜜蜂拉客与飞单阻拦', '["飞单阻拦处置"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122098', '突发医疗呼救与AED', '["医疗呼救AED"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122099', '对讲与案场总控呼应', '["案场总控呼应"]', 'SKILL', NULL, '["JC-SR1CV8DCK"]', 'LLM_GEN', 'SK121883', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK122081 看房客户排队与叫号秩序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122082 样板间限流与人数控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122083 水牌展架与物料摆放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122084 沙盘区与洽谈区秩序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122087 车辆引导与VIP车位预留 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122088 儿童看护提示与安全警示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122090 收场闭馆与安全检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122093 销售团队秩序配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122095 雨雪天防滑与地垫管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122096 样板间拖鞋与鞋套管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122097 蜜蜂拉客与飞单阻拦 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122098 突发医疗呼救与AED | LLM_GEN 待人工补充来源
-- [REVIEW] SK122099 对讲与案场总控呼应 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 秩序形象岗(华樾尊府案场)（职位码: JC-1CA30RK7L3）| 2026-11-29 | 编码区间 SK122100~SK122119 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html [992000002] 保安员国家职业技能标准 全文 | 人社部职业技能鉴定中心 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020241218499693868026.pdf | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122100', '高端案场迎宾礼仪', '["高端迎宾礼仪"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122101', '水牌与导视动线讲解', '["水牌动线讲解"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122102', '茶水与毛巾递送配合', '["茶水毛巾递送"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122103', '贵宾到访预知与列队迎候', '["贵宾列队迎候"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122104', '样板间动线引导与人数管控', '["样板间引导管控"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122105', '客户车辆迎送与关门服务', '["车辆迎送关门"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122106', '投诉与竞踩的礼貌应对', '["竞踩礼貌应对"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122107', '园林水系安全巡视', '["水系安全巡视"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122108', '安防监控与销售顾问联动', '["销售顾问联动"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('EXP122109', '有高端案场形象岗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["高端案场半年以上","形象礼仪考核优"]}', '["JC-1CA30RK7L3"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('TOL122110', '入口闸机与预约核销', '["闸机预约核销"]', 'TOOL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122111', '雨天送伞与车辆接驳', '["雨天送伞接驳"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122112', '突发停电与应急照明', '["停电应急照明"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122113', '案场消防与疏散常识', '["案场消防疏散"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'STANDARD', 'SK121883', 3, 2, '[992000001,992000002]'),
  ('SK122114', '交接班水牌位置复位', '["水牌复位交接"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122115', '异常人员与蜜蜂识别上报', '["异常识别上报"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122116', '礼品发放秩序维护', '["礼品发放秩序"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122117', '儿童看护提示与游乐区安全', '["游乐区安全"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122118', '夜间闭场安防巡查', '["闭场安防巡查"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122119', '团队早操与形象晨检', '["早操形象晨检"]', 'SKILL', NULL, '["JC-1CA30RK7L3"]', 'STANDARD', 'SK121883', 3, 2, '[992000001,992000002]');
COMMIT;
-- [REVIEW] SK122101 水牌与导视动线讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122102 茶水与毛巾递送配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122103 贵宾到访预知与列队迎候 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122104 样板间动线引导与人数管控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122105 客户车辆迎送与关门服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122107 园林水系安全巡视 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122108 安防监控与销售顾问联动 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL122110 入口闸机与预约核销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122111 雨天送伞与车辆接驳 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122112 突发停电与应急照明 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122114 交接班水牌位置复位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122116 礼品发放秩序维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122117 儿童看护提示与游乐区安全 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 秩序形象岗(瑞麓府案场)（职位码: JC-XTV44BAB4）| 2026-11-29 | 编码区间 SK122120~SK122139 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122120', '园林式案场游线引导', '["园林游线引导"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122121', '样板间与工法展示区秩序', '["工法展示区秩序"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122122', '水系与景观池安全看护', '["景观池看护"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122123', '登高看房与楼梯防护', '["登高楼梯防护"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122124', '客户湿滑提醒与扶助', '["湿滑提醒扶助"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122125', '车辆停放与园林车位引导', '["园林车位引导"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122126', '夜间照明与景观灯巡检', '["景观灯巡检"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122127', '蚊虫高发期消杀提示', '["消杀提示配合"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('EXP122128', '有洋房别墅案场经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["洋房别墅案场半年以上","游线讲解合格"]}', '["JC-XTV44BAB4"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122129', '入口迎宾与预约登记', '["迎宾预约登记"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122130', '样板间鞋套与防护提示', '["样板间防护提示"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122131', '儿童戏水劝阻与看护', '["戏水劝阻看护"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122132', '突发受伤与保险报案协助', '["受伤报案协助"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122133', '开盘与暖场活动秩序', '["暖场活动秩序"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122134', '对讲分区与总控联动', '["分区总控联动"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122135', '竞品踩盘识别与上报', '["踩盘识别上报"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122136', '雨季排水与防滑垫检查', '["排水防垫检查"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122137', '客户遗留物品保管归还', '["遗留物品保管"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122138', '消防通道与围挡完好检查', '["围挡完好检查"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122139', '形象岗轮岗与吃饭轮替纪律', '["轮岗轮替纪律"]', 'SKILL', NULL, '["JC-XTV44BAB4"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]');
COMMIT;
-- [REVIEW] SK122120 园林式案场游线引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122121 样板间与工法展示区秩序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122122 水系与景观池安全看护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122123 登高看房与楼梯防护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122124 客户湿滑提醒与扶助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122125 车辆停放与园林车位引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122126 夜间照明与景观灯巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122127 蚊虫高发期消杀提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122130 样板间鞋套与防护提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122131 儿童戏水劝阻与看护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122132 突发受伤与保险报案协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122134 对讲分区与总控联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122136 雨季排水与防滑垫检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122137 客户遗留物品保管归还 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-026 服务业 × 职位 秩序形象岗(珑璟台案场)（职位码: JC-WDVEIEOX1）| 2026-11-29 | 编码区间 SK122140~SK122159 | 来源清单 [992000001] 保安员国家职业技能标准(2019年版) 人社厅发[2019]60号 | 人社部办公厅 公安部办公厅 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/t20211227_431376.html [992000002] 保安员国家职业技能标准 全文 | 人社部职业技能鉴定中心 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020241218499693868026.pdf | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK122140', '夜间案场安防值守', '["夜间安防值守"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122141', '施工围挡与出入口管控', '["围挡出入口管控"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122142', '高层样板间电梯引导', '["高层电梯引导"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122143', '看房高峰错峰调度', '["高峰错峰调度"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122144', '水牌与灯光氛围检查', '["水牌灯光检查"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122145', '贵重物料与沙盘模型看护', '["沙盘模型看护"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122146', '可疑徘徊人员盘查上报', '["徘徊盘查上报"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122147', '代客叫车与网约车引导', '["代客叫车引导"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('EXP122148', '有高层综合体案场经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["综合体案场半年以上","夜班值守经验"]}', '["JC-WDVEIEOX1"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122149', '暴雨台风前围挡加固', '["台风围挡加固"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122150', '监控盲区与临时补位', '["盲区临时补位"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122151', '客户下车雨伞迎候', '["下车雨伞迎候"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122152', '开盘摇号区秩序与警戒', '["摇号区警戒"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'STANDARD', 'SK121883', 3, 2, '[992000001]'),
  ('SK122153', '与物业前介的交接配合', '["物业前介交接"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122154', '对讲机充电与夜班装备', '["夜班装备管理"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122155', '消防疏散通道畅通检查', '["疏散通道检查"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'STANDARD', 'SK121883', 3, 2, '[992000001,992000002]'),
  ('SK122156', '儿童电梯与扶梯安全提示', '["电梯扶梯提示"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122157', '赠品礼品台秩序维护', '["礼品台秩序"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122158', '闭场电源与门锁确认', '["闭场电源门锁"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'LLM_GEN', 'SK121883', 3, 2, NULL),
  ('SK122159', '形象晨检与着装风纪', '["晨检着装风纪"]', 'SKILL', NULL, '["JC-WDVEIEOX1"]', 'STANDARD', 'SK121883', 3, 2, '[992000001,992000002]');
COMMIT;
-- [REVIEW] SK122142 高层样板间电梯引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122143 看房高峰错峰调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122144 水牌与灯光氛围检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122145 贵重物料与沙盘模型看护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122147 代客叫车与网约车引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122149 暴雨台风前围挡加固 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122151 客户下车雨伞迎候 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122153 与物业前介的交接配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122154 对讲机充电与夜班装备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122156 儿童电梯与扶梯安全提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122157 赠品礼品台秩序维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK122158 闭场电源与门锁确认 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100008] BOSS-026 服务业 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-026_服务业.sql
-- BATCH: 行业 BOSS-026 服务业 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420116~EXP420129 | 来源清单 [998100008] | 覆盖: 14条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420116', '连锁门店业绩管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续 2 个季度以上达成门店业绩目标并完成拆解"}', '["LI-D06OGVPNU"]', 'MINED', 'SK121880', 3, 2, '[998100008]'),
  ('EXP420117', '移动收银设备操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作 2 种以上移动收银设备并账实相符"}', '["LI-2AA71LATPI"]', 'MINED', 'SK121880', 3, 2, '[998100008]'),
  ('EXP420118', '客诉现场处置经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立处置 30 起以上现场客诉且无升级"}', '["51-1V1A3ASQU"]', 'MINED', 'SK121880', 3, 2, '[998100008]'),
  ('EXP420119', '门岗出入登记经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行 3 个月以上门岗出入登记与核放"}', '["LI-2CJYK6K6ZQ"]', 'MINED', 'SK121881', 3, 2, '[998100008]'),
  ('EXP420120', '监控值机经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立值机 3 个月以上并能规范处置告警"}', '["JC-2LEQHZFRGE"]', 'MINED', 'SK121881', 3, 2, '[998100008]'),
  ('EXP420121', '大型活动安保执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与 10 场以上大型活动的安保勤务执行"}', '["JC-6V4NHUV2V"]', 'MINED', 'SK121881', 3, 2, '[998100008]'),
  ('EXP420122', '消防器材点检经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 5 个以上区域消防器材的点检与换补"}', '["JC-1DVYHRU5MD"]', 'MINED', 'SK121881', 3, 2, '[998100008]'),
  ('EXP420123', '火灾报警系统处置经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 20 次以上火警信息的确认与处置"}', '["JC-2QVS1CXL8B"]', 'MINED', 'SK121882', 3, 2, '[998100008]'),
  ('EXP420124', '安保班组排班经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 15 人以上安保班组的排班与考勤管理"}', '["JC-QXWYMK9Q2"]', 'MINED', 'SK121882', 3, 2, '[998100008]'),
  ('EXP420125', '案场访客引导经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"累计接待引导 1000 组以上案场访客"}', '["JC-1X86MDS2EK"]', 'MINED', 'SK121883', 3, 2, '[998100008]'),
  ('EXP420126', '案场开放活动保障经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"参与 10 场以上案场开放活动的秩序保障"}', '["JC-SR1CV8DCK"]', 'MINED', 'SK121883', 3, 2, '[998100008]'),
  ('EXP420127', '高端案场礼仪服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在高端案场从事礼仪服务 6 个月以上无投诉"}', '["JC-1CA30RK7L3"]', 'MINED', 'SK121883', 3, 2, '[998100008]'),
  ('EXP420128', '别墅案场巡逻经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行 3 个月以上别墅案场巡逻与记录"}', '["JC-XTV44BAB4"]', 'MINED', 'SK121883', 3, 2, '[998100008]'),
  ('EXP420129', '综合体高峰疏导经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立执行 10 次以上综合体人流高峰疏导"}', '["JC-WDVEIEOX1"]', 'MINED', 'SK121883', 3, 2, '[998100008]');
COMMIT;
-- [REVIEW] EXP420116 连锁门店业绩管理经验 待人工复核
-- [REVIEW] EXP420117 移动收银设备操作经验 待人工复核
-- [REVIEW] EXP420118 客诉现场处置经验 待人工复核
-- [REVIEW] EXP420119 门岗出入登记经验 待人工复核
-- [REVIEW] EXP420120 监控值机经验 待人工复核
-- [REVIEW] EXP420121 大型活动安保执行经验 待人工复核
-- [REVIEW] EXP420122 消防器材点检经验 待人工复核
-- [REVIEW] EXP420123 火灾报警系统处置经验 待人工复核
-- [REVIEW] EXP420124 安保班组排班经验 待人工复核
-- [REVIEW] EXP420125 案场访客引导经验 待人工复核
-- [REVIEW] EXP420126 案场开放活动保障经验 待人工复核
-- [REVIEW] EXP420127 高端案场礼仪服务经验 待人工复核
-- [REVIEW] EXP420128 别墅案场巡逻经验 待人工复核
-- [REVIEW] EXP420129 综合体高峰疏导经验 待人工复核
