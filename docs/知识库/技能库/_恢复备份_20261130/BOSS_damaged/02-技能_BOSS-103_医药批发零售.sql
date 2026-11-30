-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-103 医药批发零售 技能树 | 2026-11-29 | N7 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+
-- =============================================================
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK152125~SK152130 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152125', '医药批发零售行业技能域', '["医药流通行业","医药零售行业"]', 'SKILL', NULL, '["JC-2CGHT9DDMI","JC-2LN899RPMD","JC-MDV85WF25"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK152126', '药学服务与门店技能域', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI","JC-MDV85WF25"]', 'LLM_GEN', 'SK152125', 2, 2, NULL),
  ('SK152127', '零售运营技能域', '[]', 'SKILL', NULL, '["JC-2LN899RPMD","JC-1X7VXUKN4F","JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152125', 2, 2, NULL),
  ('SK152128', '质量与采购技能域', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL","JC-9AQOEEV7U","JC-11FURWL1ME"]', 'LLM_GEN', 'SK152125', 2, 2, NULL),
  ('SK152129', '医药推广技能域', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI","JC-KSP94LYEL","JC-21GGLZETOA"]', 'LLM_GEN', 'SK152125', 2, 2, NULL),
  ('SK152130', '医院服务与配送技能域', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152125', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK152125 医药批发零售行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152126 药学服务与门店技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152127 零售运营技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152128 质量与采购技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152129 医药推广技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152130 医院服务与配送技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 门店执业药师（职位码: JC-2CGHT9DDMI）| 2026-11-29 | 编码区间 SK152131~EXP152154 | 来源清单 [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 25条(新24+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152131', '处方药服务', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152126', 3, 2, NULL),
  ('SK152132', '处方审核与调配', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'MINED', 'SK152131', 4, 2, '[993000007]'),
  ('SK152133', '处方药销售登记', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL),
  ('SK152134', '处方登记与留档', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'MINED', 'SK152131', 4, 2, '[993000024]'),
  ('SK152135', '处方药与非处方药分类执行', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL),
  ('SK152136', '处方药销售合规监督', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL),
  ('SK152137', '中药饮片调配与审核', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL),
  ('SK152138', '慢病与健康管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152126', 3, 2, NULL),
  ('SK152139', '慢病顾客建档管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('SK152140', '血压血糖检测服务', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('SK152141', '慢病用药提醒与复购管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('SK152142', '特殊人群用药咨询', '["孕妇儿童老人用药"]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('SK152143', '顾客健康档案维护', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('SK152144', '药学服务记录填写', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('SK152145', '门店药品质量日常管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152126', 3, 2, NULL),
  ('SK152146', '药品分类陈列管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'MINED', 'SK152145', 4, 2, '[993000024]'),
  ('SK152147', '药品效期与储存条件管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'MINED', 'SK152145', 4, 2, '[993000024]'),
  ('SK152148', '温湿度记录与调控', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152145', 4, 2, NULL),
  ('SK152149', '近效期药品检查', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152145', 4, 2, NULL),
  ('SK152150', '药品拆零销售规范', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152145', 4, 2, NULL),
  ('SK152151', '医保门店药品销售操作', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL),
  ('SK152152', '顾客投诉药学问题处理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('SK152153', '药学知识更新学习', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('EXP152154', '有驻店药学服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担驻店药学服务一年以上且无重大差错"}', '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152131 处方药服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152133 处方药销售登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152135 处方药与非处方药分类执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152136 处方药销售合规监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152137 中药饮片调配与审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152138 慢病与健康管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152139 慢病顾客建档管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152140 血压血糖检测服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152141 慢病用药提醒与复购管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152142 特殊人群用药咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152143 顾客健康档案维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152144 药学服务记录填写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152145 门店药品质量日常管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152148 温湿度记录与调控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152149 近效期药品检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152150 药品拆零销售规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152151 医保门店药品销售操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152152 顾客投诉药学问题处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152153 药学知识更新学习 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152154 有驻店药学服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 连锁药房店长（职位码: JC-2LN899RPMD）| 2026-11-29 | 编码区间 SK152155~EXP152174 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ [993000026] 药品网络销售监督管理办法 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152155', '药房门店运营', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),
  ('SK152156', '门店商品结构优化', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),
  ('SK152157', '门店陈列与动线管理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),
  ('SK152158', '门店库存与盘点管理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),
  ('SK152159', '门店损耗与毛利管理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),
  ('SK152160', '门店卫生与安全管理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),
  ('SK152161', '门店证照与资质管理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),
  ('SK152162', '门店GSP合规自查', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'MINED', 'SK152155', 4, 2, '[993000024]'),
  ('SK152163', '药监检查接待配合', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),
  ('SK152164', '线上线下融合运营', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'MINED', 'SK152155', 4, 2, '[993000026]'),
  ('SK152165', '区域连锁标准落地', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),
  ('SK152166', '会员与团队', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),
  ('SK152167', '会员运营与客情维护', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152166', 4, 2, NULL),
  ('SK152168', '会员数据分析与营销', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152166', 4, 2, NULL),
  ('SK152169', '促销活动策划执行', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152166', 4, 2, NULL),
  ('SK152170', '店员排班与培训', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152166', 4, 2, NULL),
  ('SK152171', '顾客纠纷处理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152166', 4, 2, NULL),
  ('SK152172', '竞对商圈调研', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),
  ('SK152173', '耗材与设备采购申请', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),
  ('EXP152174', '有药房门店管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"担任门店店长管理岗位一年以上且门店业绩达标"}', '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152155 药房门店运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152156 门店商品结构优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152157 门店陈列与动线管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152158 门店库存与盘点管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152159 门店损耗与毛利管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152160 门店卫生与安全管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152161 门店证照与资质管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152163 药监检查接待配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152165 区域连锁标准落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152166 会员与团队 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152167 会员运营与客情维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152168 会员数据分析与营销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152169 促销活动策划执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152170 店员排班与培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152171 顾客纠纷处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152172 竞对商圈调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152173 耗材与设备采购申请 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152174 有药房门店管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 驻店药师（职位码: JC-MDV85WF25）| 2026-11-29 | 编码区间 SK152175~EXP152194 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152175', '调剂与咨询', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152126', 3, 2, NULL),
  ('SK152176', '药品调剂与复核', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),
  ('SK152177', '用药咨询与交代', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),
  ('SK152178', '处方药凭方销售执行', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'MINED', 'SK152175', 4, 2, '[993000024]'),
  ('SK152179', '药品拆零与分装', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),
  ('SK152180', '中药饮片调剂', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),
  ('SK152181', '用药错误防范', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),
  ('SK152182', '处方收集与登记管理', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),
  ('SK152183', '促销活动药学合规审核', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),
  ('SK152184', '门店质量事务', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152126', 3, 2, NULL),
  ('SK152185', '门店药品养护检查', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),
  ('SK152186', '温湿度与冷链记录管理', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),
  ('SK152187', '近效期与滞销药品处理', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),
  ('SK152188', '药品储存设备管理', '["阴凉柜冷藏柜管理"]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),
  ('SK152189', '药品陈列检查', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),
  ('SK152190', '药品召回执行', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),
  ('SK152191', '首营品种资料管理', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),
  ('SK152192', '医保目录药品核对', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),
  ('SK152193', '特殊疾病顾客随访', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),
  ('EXP152194', '有门店药学服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成门店调剂与咨询岗位满一年"}', '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152175 调剂与咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152176 药品调剂与复核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152177 用药咨询与交代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152179 药品拆零与分装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152180 中药饮片调剂 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152181 用药错误防范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152182 处方收集与登记管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152183 促销活动药学合规审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152184 门店质量事务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152185 门店药品养护检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152186 温湿度与冷链记录管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152187 近效期与滞销药品处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152188 药品储存设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152189 药品陈列检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152190 药品召回执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152191 首营品种资料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152192 医保目录药品核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152193 特殊疾病顾客随访 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152194 有门店药学服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 药房营业员（职位码: JC-1X7VXUKN4F）| 2026-11-29 | 编码区间 SK152195~EXP152212 | 来源清单 [993000026] 药品网络销售监督管理办法 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新18+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152195', '销售服务', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),
  ('SK152196', '顾客接待与需求询问', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL),
  ('SK152197', '药品推荐与关联销售', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL),
  ('SK152198', '会员开卡与积分管理', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL),
  ('SK152199', '顾客投诉初步处理', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL),
  ('SK152200', '处方药销售流程执行', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL),
  ('SK152201', '商品知识学习应用', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL),
  ('SK152202', '门店日常', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),
  ('SK152203', '商品上架与补货', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),
  ('SK152204', '标价签与促销标识维护', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),
  ('SK152205', '门店清洁与整理', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),
  ('SK152206', '库存盘点配合', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),
  ('SK152207', '效期商品检查', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),
  ('SK152208', '防损与安全管理', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),
  ('SK152209', '活动物料布置', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),
  ('SK152210', '线上订单拣货打包', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'MINED', 'SK152202', 4, 2, '[993000026]'),
  ('SK152211', '外卖平台订单处理', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),
  ('EXP152212', '有零售门店销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"从事零售门店销售半年以上且熟悉收银与盘点流程"}', '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152195 销售服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152196 顾客接待与需求询问 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152197 药品推荐与关联销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152198 会员开卡与积分管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152199 顾客投诉初步处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152200 处方药销售流程执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152201 商品知识学习应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152202 门店日常 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152203 商品上架与补货 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152204 标价签与促销标识维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152205 门店清洁与整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152206 库存盘点配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152207 效期商品检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152208 防损与安全管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152209 活动物料布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152211 外卖平台订单处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152212 有零售门店销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 质量管理执业药师（职位码: JC-AQBKGHYJL）| 2026-11-29 | 编码区间 SK152213~EXP152235 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ [993000026] 药品网络销售监督管理办法 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152213', 'GSP体系', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),
  ('SK152214', 'GSP质量体系建立', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'MINED', 'SK152213', 4, 2, '[993000024]'),
  ('SK152215', '质量制度与操作规程编写', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),
  ('SK152216', 'GSP内审与自检', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),
  ('SK152217', '质量档案管理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),
  ('SK152218', '质量目标与考核制定', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),
  ('SK152219', '人员培训与继续教育管理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),
  ('SK152220', '医疗器械经营质量协同', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),
  ('SK152221', '门店质量监督', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),
  ('SK152222', '门店质量巡查', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152221', 4, 2, NULL),
  ('SK152223', '药品收货与验收管理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'MINED', 'SK152221', 4, 2, '[993000024]'),
  ('SK152224', '药品储存养护监督', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152221', 4, 2, NULL),
  ('SK152225', '冷链药品质量管理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152221', 4, 2, NULL),
  ('SK152226', '温湿度监测系统管理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152221', 4, 2, NULL),
  ('SK152227', '特殊管理药品质量监督', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'MINED', 'SK152221', 4, 2, '[993000007]'),
  ('SK152228', '不合格品与召回管理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),
  ('SK152229', '偏差与不合格品处理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152228', 4, 2, NULL),
  ('SK152230', '药品召回组织', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152228', 4, 2, NULL),
  ('SK152231', '质量投诉与召回调查', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152228', 4, 2, NULL),
  ('SK152232', '首营企业与首营品种审核', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'MINED', 'SK152221', 4, 2, '[993000024]'),
  ('SK152233', '药监飞行检查应对', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),
  ('SK152234', '网售药品质量审核', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'MINED', 'SK152213', 4, 2, '[993000026]'),
  ('EXP152235', '有GSP体系或质量管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过一次GSP认证或飞行检查并顺利通过"}', '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152213 GSP体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152215 质量制度与操作规程编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152216 GSP内审与自检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152217 质量档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152218 质量目标与考核制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152219 人员培训与继续教育管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152220 医疗器械经营质量协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152221 门店质量监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152222 门店质量巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152224 药品储存养护监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152225 冷链药品质量管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152226 温湿度监测系统管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152228 不合格品与召回管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152229 偏差与不合格品处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152230 药品召回组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152231 质量投诉与召回调查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152233 药监飞行检查应对 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152235 有GSP体系或质量管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 药品采购（职位码: JC-9AQOEEV7U）| 2026-11-29 | 编码区间 SK152236~EXP152254 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152236', '采购执行', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),
  ('SK152237', '药品采购计划制定', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('SK152238', '采购订单执行与跟踪', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('SK152239', '到货验收协调', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('SK152240', '退换货与破损处理', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('SK152241', '应急采购执行', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('SK152242', '采购数据报表', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('SK152243', '新品引进评估', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('SK152244', '供应商与计划', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),
  ('SK152245', '供应商档案与资质审核', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'MINED', 'SK152244', 4, 2, '[993000024]'),
  ('SK152246', '首营品种采购合规审核', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'MINED', 'SK152244', 4, 2, '[993000024]'),
  ('SK152247', '集采中选品种进货管理', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152244', 4, 2, NULL),
  ('SK152248', '两票制票据合规审查', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152244', 4, 2, NULL),
  ('SK152249', '库存周转与补货计划', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152244', 4, 2, NULL),
  ('SK152250', '价格与毛利分析', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152244', 4, 2, NULL),
  ('SK152251', '市场紧缺品种监测', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152244', 4, 2, NULL),
  ('SK152252', '效期与批量平衡策略', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152244', 4, 2, NULL),
  ('SK152253', '与销售端联动调拨', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('EXP152254', '有药品采购经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立负责药品采购一年以上且未发生资质事故"}', '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152236 采购执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152237 药品采购计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152238 采购订单执行与跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152239 到货验收协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152240 退换货与破损处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152241 应急采购执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152242 采购数据报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152243 新品引进评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152244 供应商与计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152247 集采中选品种进货管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152248 两票制票据合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152249 库存周转与补货计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152250 价格与毛利分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152251 市场紧缺品种监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152252 效期与批量平衡策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152253 与销售端联动调拨 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152254 有药品采购经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 医药保管员（职位码: JC-11FURWL1ME）| 2026-11-29 | 编码区间 SK152255~EXP152276 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152255', '仓储作业', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),
  ('SK152256', '药品入库验收操作', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'MINED', 'SK152255', 4, 2, '[993000024]'),
  ('SK152257', '药品分类分区储存', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),
  ('SK152258', '出库复核与发运', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),
  ('SK152259', '冷链收发货操作', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),
  ('SK152260', '库存盘点与账货核对', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),
  ('SK152261', '药品堆码与搬运规范', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),
  ('SK152262', '退货药品管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),
  ('SK152263', '药品追溯码扫码操作', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),
  ('SK152264', '单据与台账管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),
  ('SK152265', '养护与安全管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),
  ('SK152266', '药品养护检查与记录', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152267', '温湿度记录与设备调控', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152268', '近效期药品催销管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152269', '不合格品隔离与报损', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152270', '特殊管理药品双人双锁管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'MINED', 'SK152265', 4, 2, '[993000007]'),
  ('SK152271', '仓储设施设备维护', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152272', '仓库安全与消防管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152273', '待验与退货区管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152274', '异常天气应急保障', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152275', '5S与仓库整洁管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('EXP152276', '有仓储保管与养护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理药品仓库或库区一年以上且账货相符"}', '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152255 仓储作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152257 药品分类分区储存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152258 出库复核与发运 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152259 冷链收发货操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152260 库存盘点与账货核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152261 药品堆码与搬运规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152262 退货药品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152263 药品追溯码扫码操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152264 单据与台账管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152265 养护与安全管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152266 药品养护检查与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152267 温湿度记录与设备调控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152268 近效期药品催销管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152269 不合格品隔离与报损 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152271 仓储设施设备维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152272 仓库安全与消防管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152273 待验与退货区管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152274 异常天气应急保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152275 5S与仓库整洁管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152276 有仓储保管与养护经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 医药零售连锁地区经理（职位码: JC-13WDCXMFH7）| 2026-11-29 | 编码区间 SK152277~EXP152298 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ [993000026] 药品网络销售监督管理办法 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152277', '区域管理', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),
  ('SK152278', '区域业绩目标分解', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152279', '门店巡检与督导', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152280', '店长培养与考核', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152281', '区域商品与库存调配', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152282', '新店选址与开业筹备', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152283', '亏损门店改善方案', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152284', '区域销售数据分析', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152285', '区域预算与费用管理', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152286', '团队招聘与培训组织', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152287', '门店证照变更办理', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152288', '门店标准化执行监督', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),
  ('SK152289', '业绩提升', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),
  ('SK152290', '区域营销活动统筹', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),
  ('SK152291', '区域会员增长策略', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),
  ('SK152292', '区域GSP合规检查', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'MINED', 'SK152289', 4, 2, '[993000024]'),
  ('SK152293', '医保政策落地执行', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),
  ('SK152294', 'O2O与私域运营推进', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'MINED', 'SK152289', 4, 2, '[993000026]'),
  ('SK152295', '竞争对手与商圈分析', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),
  ('SK152296', '大客户与企事业团单开发', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),
  ('SK152297', '慢病管理体系推广', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),
  ('EXP152298', '有医药零售区域管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理五家以上门店两年且区域整体盈利"}', '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152277 区域管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152278 区域业绩目标分解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152279 门店巡检与督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152280 店长培养与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152281 区域商品与库存调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152282 新店选址与开业筹备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152283 亏损门店改善方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152284 区域销售数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152285 区域预算与费用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152286 团队招聘与培训组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152287 门店证照变更办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152288 门店标准化执行监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152289 业绩提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152290 区域营销活动统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152291 区域会员增长策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152293 医保政策落地执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152295 竞争对手与商圈分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152296 大客户与企事业团单开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152297 慢病管理体系推广 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152298 有医药零售区域管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 药店招商加盟经理（职位码: JC-2FTCTV4AXM）| 2026-11-29 | 编码区间 SK152299~SK152319 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152299', '招商加盟', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),
  ('SK152300', '加盟商开发与筛选', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),
  ('SK152301', '加盟政策与费用体系设计', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),
  ('SK152302', '加盟洽谈与签约', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),
  ('SK152303', '行业展会招商', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),
  ('SK152304', '招商线索管理', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),
  ('SK152305', '竞品加盟政策分析', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),
  ('EXP152306', '有加盟招商经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度签约加盟门店十家以上且存活率达标"}', '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),
  ('SK152307', '加盟支持', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),
  ('SK152308', '加盟店选址评估支持', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),
  ('SK152309', '开业筹备与带教', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),
  ('SK152310', '加盟店营运督导', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),
  ('SK152311', '加盟合同管理', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),
  ('SK152312', '品牌授权与合规宣传', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),
  ('SK152313', '加盟商培训体系', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),
  ('SK152314', '加盟供货与配货管理', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),
  ('SK152315', '加盟店GSP合规指导', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'MINED', 'SK152307', 4, 2, '[993000024]'),
  ('SK152316', '加盟续约与纠纷处理', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),
  ('SK152317', '加盟商满意度管理', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),
  ('SK152318', '加盟店业绩数据分析', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),
  ('SK152319', '新零售赋能方案推广', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152299 招商加盟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152300 加盟商开发与筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152301 加盟政策与费用体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152302 加盟洽谈与签约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152303 行业展会招商 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152304 招商线索管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152305 竞品加盟政策分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152306 有加盟招商经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152307 加盟支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152308 加盟店选址评估支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152309 开业筹备与带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152310 加盟店营运督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152311 加盟合同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152312 品牌授权与合规宣传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152313 加盟商培训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152314 加盟供货与配货管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152316 加盟续约与纠纷处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152317 加盟商满意度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152318 加盟店业绩数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152319 新零售赋能方案推广 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 医药销售代表（职位码: JC-16ZFXB3OI）| 2026-11-29 | 编码区间 SK152320~EXP152340 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152320', '医院终端销售', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152321', '临床医生拜访与学术沟通', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152322', '药剂科与采购对接', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152323', '医院进院流程推动', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152324', '科室会议与学术活动执行', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152325', '目标科室与目标医生管理', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152326', '区域医院开发计划', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152327', '销售指标与达成管理', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152328', '集采后市场应对', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152329', '医保与物价信息跟进', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152330', '客户管理', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152331', '处方数据与流向管理', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),
  ('SK152332', '临床需求与不良反应反馈', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),
  ('SK152333', '竞品动态收集', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),
  ('SK152334', '合规费用申请与核销', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),
  ('SK152335', '学术资料合规使用', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'MINED', 'SK152330', 4, 2, '[993000001]'),
  ('SK152336', '院内安全性与疗效信息传递', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),
  ('SK152337', '团队协作与资源申请', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),
  ('SK152338', '展会与城市学术会议支持', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),
  ('SK152339', '患者教育与公益项目配合', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),
  ('EXP152340', '有医药代表经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续两年完成区域销售指标"}', '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152320 医院终端销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152321 临床医生拜访与学术沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152322 药剂科与采购对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152323 医院进院流程推动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152324 科室会议与学术活动执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152325 目标科室与目标医生管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152326 区域医院开发计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152327 销售指标与达成管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152328 集采后市场应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152329 医保与物价信息跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152330 客户管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152331 处方数据与流向管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152332 临床需求与不良反应反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152333 竞品动态收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152334 合规费用申请与核销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152336 院内安全性与疗效信息传递 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152337 团队协作与资源申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152338 展会与城市学术会议支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152339 患者教育与公益项目配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152340 有医药代表经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 学术推广经理（职位码: JC-KSP94LYEL）| 2026-11-29 | 编码区间 SK152341~EXP152360 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152341', '学术推广策略', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152342', '学术推广策略制定', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152343', '区域学术会议规划', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152344', '讲者与KOL管理', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152345', '临床研究进展跟踪', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152346', '指南与共识传播', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152347', '品牌策略协同', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152348', '省级学会与论坛合作', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152349', '真实世界证据整理传播', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152350', '推广执行', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152351', '学术课件与资料制作', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'MINED', 'SK152350', 4, 2, '[993000001]'),
  ('SK152352', '医学问题与解答话术', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),
  ('SK152353', '学术项目预算管理', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),
  ('SK152354', '销售团队学术培训', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),
  ('SK152355', '病例收集与分享会', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),
  ('SK152356', '线上学术直播运营', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),
  ('SK152357', '学术合规审查', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'MINED', 'SK152350', 4, 2, '[993000001]'),
  ('SK152358', '竞品学术动态监测', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152359', '跨部门医学与销售协同', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),
  ('EXP152360', '有学术推广管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理区域学术推广计划一年以上"}', '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152341 学术推广策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152342 学术推广策略制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152343 区域学术会议规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152344 讲者与KOL管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152345 临床研究进展跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152346 指南与共识传播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152347 品牌策略协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152348 省级学会与论坛合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152349 真实世界证据整理传播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152350 推广执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152352 医学问题与解答话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152353 学术项目预算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152354 销售团队学术培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152355 病例收集与分享会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152356 线上学术直播运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152358 竞品学术动态监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152359 跨部门医学与销售协同 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152360 有学术推广管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 地区学术推广经理（职位码: JC-21GGLZETOA）| 2026-11-29 | 编码区间 SK152361~EXP152382 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152361', '地区学术执行', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152362', '地区学术推广计划落地', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152363', '城市会议与科室会执行', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152364', '地区讲者网络建设', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152365', '地区学术预算执行', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152366', '医院学术活动报备', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152367', '地区会议供应商管理', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152368', '学术活动合规执行', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'MINED', 'SK152361', 4, 2, '[993000001]'),
  ('SK152369', '地区客户学术需求调研', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152370', '展台与卫星会执行', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152371', '病例比赛与项目组织', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152372', '数字化推广工具应用', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152373', '团队带教', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152374', '代表协访与辅导', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152373', 4, 2, NULL),
  ('SK152375', '学术考核指标管理', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152373', 4, 2, NULL),
  ('SK152376', '地区医学信息传递', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152373', 4, 2, NULL),
  ('SK152377', '团队学术能力培训', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152373', 4, 2, NULL),
  ('SK152378', '学术资料库存与合规管理', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152379', '区域推广数据复盘', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152380', '跨区域经验分享', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152373', 4, 2, NULL),
  ('SK152381', '医学部与市场部对接', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('EXP152382', '有地区学术推广经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成年度地区学术计划并带教代表三人以上"}', '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152361 地区学术执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152362 地区学术推广计划落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152363 城市会议与科室会执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152364 地区讲者网络建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152365 地区学术预算执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152366 医院学术活动报备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152367 地区会议供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152369 地区客户学术需求调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152370 展台与卫星会执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152371 病例比赛与项目组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152372 数字化推广工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152373 团队带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152374 代表协访与辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152375 学术考核指标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152376 地区医学信息传递 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152377 团队学术能力培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152378 学术资料库存与合规管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152379 区域推广数据复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152380 跨区域经验分享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152381 医学部与市场部对接 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152382 有地区学术推广经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 学术推广专员（职位码: JC-8MP83C4BG）| 2026-11-29 | 编码区间 SK152383~EXP152404 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152383', '一线推广', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152384', '科室会组织与执行', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),
  ('SK152385', '医生拜访与信息传递', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),
  ('SK152386', '学术幻灯讲解', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),
  ('SK152387', '会议签到与执行记录', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),
  ('SK152388', '试点医院学术活动支持', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),
  ('SK152389', '市场活动执行反馈', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),
  ('SK152390', '数字化工具会议执行', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),
  ('SK152391', '患者教育活动协助', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),
  ('SK152392', '药店店员教育支持', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),
  ('SK152393', '学术支持', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152394', '文献资料分发合规', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152395', '客户学术档案维护', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152396', '区域推广物料管理', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152397', '学术问题收集与上报', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152398', '活动预算执行与核销', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152399', '学术竞品信息记录', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152400', '咨询与医学信息转接', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152401', '团队例会与复盘', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152402', '试用期推广考核配合', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152403', '合规推广自我审查', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'MINED', 'SK152393', 4, 2, '[993000001]'),
  ('EXP152404', '有学术推广执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"组织科室会或城市会二十场以上"}', '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152383 一线推广 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152384 科室会组织与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152385 医生拜访与信息传递 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152386 学术幻灯讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152387 会议签到与执行记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152388 试点医院学术活动支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152389 市场活动执行反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152390 数字化工具会议执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152391 患者教育活动协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152392 药店店员教育支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152393 学术支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152394 文献资料分发合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152395 客户学术档案维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152396 区域推广物料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152397 学术问题收集与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152398 活动预算执行与核销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152399 学术竞品信息记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152400 咨询与医学信息转接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152401 团队例会与复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152402 试用期推广考核配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152404 有学术推广执行经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 医院销售部业务员（职位码: JC-4KAMED654）| 2026-11-29 | 编码区间 SK152405~EXP152426 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152405', '商务与配送', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152406', '医院订单处理与配送跟踪', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('SK152407', '医院托收与回款对账', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('SK152408', '药品配送票据交接', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('SK152409', '医院药库收货协调', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('SK152410', '缺货与急配处理', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('SK152411', '近效期与破损退换', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('SK152412', '冷链配送交接', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('SK152413', '药品追溯码采集回传', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('SK152414', '月度对账与结算', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('SK152415', '配送异常与投诉处理', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('SK152416', '医院服务', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152417', '医院库存与效期对接', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),
  ('SK152418', '医院采购对接维护', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),
  ('SK152419', '交接单据与台账管理', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),
  ('SK152420', '两票制与票据合规', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),
  ('SK152421', '医院紧急用药保障', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),
  ('SK152422', '品规目录维护', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),
  ('SK152423', '客户满意度维护', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),
  ('SK152424', '与上游厂商协调', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),
  ('SK152425', '仓储与运输节点协调', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('EXP152426', '有医院商业配送经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"服务医院配送业务一年以上且回款准时率达标"}', '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152405 商务与配送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152406 医院订单处理与配送跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152407 医院托收与回款对账 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152408 药品配送票据交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152409 医院药库收货协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152410 缺货与急配处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152411 近效期与破损退换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152412 冷链配送交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152413 药品追溯码采集回传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152414 月度对账与结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152415 配送异常与投诉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152416 医院服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152417 医院库存与效期对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152418 医院采购对接维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152419 交接单据与台账管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152420 两票制与票据合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152421 医院紧急用药保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152422 品规目录维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152423 客户满意度维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152424 与上游厂商协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152425 仓储与运输节点协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152426 有医院商业配送经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 SPD辅助药师（职位码: JC-2FFGBURUG8）| 2026-11-29 | 编码区间 SK152427~EXP152448 | 来源清单 [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152427', '医院药事服务', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152130', 3, 2, NULL),
  ('SK152428', '医院药品目录与供应对接', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),
  ('SK152429', '住院医嘱调剂协助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),
  ('SK152430', '静配中心辅助操作', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),
  ('SK152431', '病区备用药检查', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),
  ('SK152432', '药品配送至病区核对', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),
  ('SK152433', '麻精药品台账协助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'MINED', 'SK152427', 4, 2, '[993000007]'),
  ('SK152434', '退药与退货处理', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),
  ('SK152435', '用药咨询辅助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),
  ('SK152436', '标签与效期贴签核对', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),
  ('SK152437', '应急药品保障', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),
  ('SK152438', '药品供应管理', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152130', 3, 2, NULL),
  ('SK152439', '药品效期与库存巡查', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),
  ('SK152440', '药品冷链验收协助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),
  ('SK152441', '库存报表与盘点', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),
  ('SK152442', '药品信息与说明书查询', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),
  ('SK152443', '医院药品养护记录', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),
  ('SK152444', '药品质量反馈与召回协助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),
  ('SK152445', '信息化系统操作', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),
  ('SK152446', '医保结算辅助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),
  ('SK152447', '与药剂科沟通协调', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),
  ('EXP152448', '有医院药学或SPD服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在医院药房或SPD岗位服务满一年"}', '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152427 医院药事服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152428 医院药品目录与供应对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152429 住院医嘱调剂协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152430 静配中心辅助操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152431 病区备用药检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152432 药品配送至病区核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152434 退药与退货处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152435 用药咨询辅助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152436 标签与效期贴签核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152437 应急药品保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152438 药品供应管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152439 药品效期与库存巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152440 药品冷链验收协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152441 库存报表与盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152442 药品信息与说明书查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152443 医院药品养护记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152444 药品质量反馈与召回协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152445 信息化系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152446 医保结算辅助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152447 与药剂科沟通协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152448 有医院药学或SPD服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 药品销售（职位码: JC-1JRXEU976G）| 2026-11-29 | 编码区间 SK152449~EXP152466 | 来源清单 | 覆盖: 22条(新18+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK152449', '终端销售', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152450', '终端药店拜访', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),
  ('SK152451', '诊所与门诊开发', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),
  ('SK152452', '陈列与店员教育', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),
  ('SK152453', '促销政策落地', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),
  ('SK152454', '新品铺货', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),
  ('SK152455', '铺货率与陈列达标检查', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),
  ('SK152456', '阶段促销谈判', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),
  ('SK152457', '销售渠道维护', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152458', '渠道进销存管理', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),
  ('SK152459', '终端订单与回款', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),
  ('SK152460', '客户库存与效期提醒', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),
  ('SK152461', '退换货协调', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),
  ('SK152462', '首营资料收集', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),
  ('SK152463', '私域客户维护', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),
  ('SK152464', '销售报表与目标管理', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),
  ('SK152465', '团队协作与信息分享', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),
  ('EXP152466', '有OTC或终端销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责终端客户五十家以上且连续两个季度达成目标"}', '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK152449 终端销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152450 终端药店拜访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152451 诊所与门诊开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152452 陈列与店员教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152453 促销政策落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152454 新品铺货 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152455 铺货率与陈列达标检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152456 阶段促销谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152457 销售渠道维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152458 渠道进销存管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152459 终端订单与回款 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152460 客户库存与效期提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152461 退换货协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152462 首营资料收集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152463 私域客户维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152464 销售报表与目标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152465 团队协作与信息分享 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152466 有OTC或终端销售经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+医药批发零售JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-103 医药批发零售 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480063~EXP480070 | 来源清单 [998300001] | 覆盖: 药学服务门店/零售运营/质量采购/医药推广/医院配送 5 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP152276/EXP152306 无行业限定通用词已列违规清单
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480063', '有处方审核与慢病用药指导经验', '["慢病用药指导经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成处方审核并开展慢病用药指导满1年"}', '["JC-2CGHT9DDMI","JC-MDV85WF25"]', 'MINED', 'SK152126', 3, 2, '[998300001]'),
  ('EXP480064', '有药店医保结算与进销存管理经验', '["药店医保结算经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作医保结算与门店进销存管理满1年且账实相符"}', '["JC-2LN899RPMD","JC-1X7VXUKN4F"]', 'MINED', 'SK152127', 3, 2, '[998300001]'),
  ('EXP480065', '有药品效期与近效期预警管理经验', '["药品效期管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"建立效期预警机制并实现近效期品种零过期损失满1年"}', '["JC-11FURWL1ME","JC-9AQOEEV7U"]', 'MINED', 'SK152128', 3, 2, '[998300001]'),
  ('EXP480066', '有供应商审计与首营品种管理经验', '["供应商审计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成5家以上供应商审计与首营品种资料审核"}', '["JC-9AQOEEV7U","JC-AQBKGHYJL"]', 'MINED', 'SK152128', 3, 2, '[998300001]'),
  ('EXP480067', '有医院集采品种配送协同经验', '["集采配送协同经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"承接医院集采品种配送并保障及时率达标满1年"}', '["JC-2FFGBURUG8","JC-4KAMED654"]', 'MINED', 'SK152130', 3, 2, '[998300001]'),
  ('EXP480068', '有药店会员运营与复购提升经验', '["药店会员运营经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营会员体系满1年且会员复购率提升可量化"}', '["JC-13WDCXMFH7","JC-2LN899RPMD"]', 'MINED', 'SK152127', 3, 2, '[998300001]'),
  ('EXP480069', '有临床特药推广与患者随访经验', '["特药推广随访经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责临床特药终端推广并建立患者随访档案满1年"}', '["JC-16ZFXB3OI","JC-KSP94LYEL"]', 'MINED', 'SK152129', 3, 2, '[998300001]'),
  ('EXP480070', '有连锁门店标准化督导与稽核经验', '["门店督导稽核经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"督导10家以上连锁门店标准化落地并完成稽核闭环"}', '["JC-13WDCXMFH7"]', 'MINED', 'SK152127', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480063 有处方审核与慢病用药指导经验 待人工复核
-- [REVIEW] EXP480064 有药店医保结算与进销存管理经验 待人工复核
-- [REVIEW] EXP480065 有药品效期与近效期预警管理经验 待人工复核
-- [REVIEW] EXP480066 有供应商审计与首营品种管理经验 待人工复核
-- [REVIEW] EXP480067 有医院集采品种配送协同经验 待人工复核
-- [REVIEW] EXP480068 有药店会员运营与复购提升经验 待人工复核
-- [REVIEW] EXP480069 有临床特药推广与患者随访经验 待人工复核
-- [REVIEW] EXP480070 有连锁门店标准化督导与稽核经验 待人工复核
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-103 医药批发零售 技能树 | 2026-11-29 | N7 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+

-- =============================================================

-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK152125~SK152130 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK152126', '药学服务与门店技能域', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI","JC-MDV85WF25"]', 'LLM_GEN', 'SK152125', 2, 2, NULL),
  ('SK152127', '零售运营技能域', '[]', 'SKILL', NULL, '["JC-2LN899RPMD","JC-1X7VXUKN4F","JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152125', 2, 2, NULL),


  ('SK152129', '医药推广技能域', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI","JC-KSP94LYEL","JC-21GGLZETOA"]', 'LLM_GEN', 'SK152125', 2, 2, NULL),
  ('SK152130', '医院服务与配送技能域', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152125', 2, 2, NULL);


-- [REVIEW] SK152125 医药批发零售行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152126 药学服务与门店技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152127 零售运营技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152128 质量与采购技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152129 医药推广技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152130 医院服务与配送技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 门店执业药师（职位码: JC-2CGHT9DDMI）| 2026-11-29 | 编码区间 SK152131~EXP152154 | 来源清单 [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 25条(新24+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152131', '处方药服务', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152126', 3, 2, NULL),

  ('SK152132', '处方审核与调配', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'MINED', 'SK152131', 4, 2, '[993000007]'),

  ('SK152133', '处方药销售登记', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL),


  ('SK152135', '处方药与非处方药分类执行', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL),
  ('SK152136', '处方药销售合规监督', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL),


  ('SK152138', '慢病与健康管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152126', 3, 2, NULL),
  ('SK152139', '慢病顾客建档管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),


  ('SK152141', '慢病用药提醒与复购管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('SK152142', '特殊人群用药咨询', '["孕妇儿童老人用药"]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),


  ('SK152144', '药学服务记录填写', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('SK152145', '门店药品质量日常管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152126', 3, 2, NULL),


  ('SK152147', '药品效期与储存条件管理', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'MINED', 'SK152145', 4, 2, '[993000024]'),
  ('SK152148', '温湿度记录与调控', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152145', 4, 2, NULL),


  ('SK152150', '药品拆零销售规范', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152145', 4, 2, NULL),
  ('SK152151', '医保门店药品销售操作', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL),


  ('SK152153', '药学知识更新学习', '[]', 'SKILL', NULL, '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152138', 4, 2, NULL),
  ('EXP152154', '有驻店药学服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立承担驻店药学服务一年以上且无重大差错"}', '["JC-2CGHT9DDMI"]', 'LLM_GEN', 'SK152131', 4, 2, NULL);


-- [REVIEW] SK152131 处方药服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152133 处方药销售登记 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152136 处方药销售合规监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152137 中药饮片调配与审核 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152139 慢病顾客建档管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152140 血压血糖检测服务 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152142 特殊人群用药咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152143 顾客健康档案维护 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152145 门店药品质量日常管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152148 温湿度记录与调控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152149 近效期药品检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152150 药品拆零销售规范 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152151 医保门店药品销售操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152152 顾客投诉药学问题处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152153 药学知识更新学习 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152154 有驻店药学服务经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 连锁药房店长（职位码: JC-2LN899RPMD）| 2026-11-29 | 编码区间 SK152155~EXP152174 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ [993000026] 药品网络销售监督管理办法 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152155', '药房门店运营', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),

  ('SK152156', '门店商品结构优化', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),

  ('SK152157', '门店陈列与动线管理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),

  ('SK152158', '门店库存与盘点管理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),

  ('SK152159', '门店损耗与毛利管理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),

  ('SK152160', '门店卫生与安全管理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),

  ('SK152161', '门店证照与资质管理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),

  ('SK152162', '门店GSP合规自查', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'MINED', 'SK152155', 4, 2, '[993000024]'),

  ('SK152163', '药监检查接待配合', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),

  ('SK152164', '线上线下融合运营', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'MINED', 'SK152155', 4, 2, '[993000026]'),

  ('SK152165', '区域连锁标准落地', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),

  ('SK152166', '会员与团队', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),

  ('SK152167', '会员运营与客情维护', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152166', 4, 2, NULL),

  ('SK152168', '会员数据分析与营销', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152166', 4, 2, NULL),

  ('SK152169', '促销活动策划执行', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152166', 4, 2, NULL),


  ('SK152171', '顾客纠纷处理', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152166', 4, 2, NULL),
  ('SK152172', '竞对商圈调研', '[]', 'SKILL', NULL, '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL),


  ('EXP152174', '有药房门店管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"担任门店店长管理岗位一年以上且门店业绩达标"}', '["JC-2LN899RPMD"]', 'LLM_GEN', 'SK152155', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK152156 门店商品结构优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152157 门店陈列与动线管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152159 门店损耗与毛利管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152160 门店卫生与安全管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152163 药监检查接待配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152165 区域连锁标准落地 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152167 会员运营与客情维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152168 会员数据分析与营销 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152170 店员排班与培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152171 顾客纠纷处理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152173 耗材与设备采购申请 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152174 有药房门店管理经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK152175', '调剂与咨询', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152126', 3, 2, NULL),

  ('SK152176', '药品调剂与复核', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),

  ('SK152177', '用药咨询与交代', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),

  ('SK152178', '处方药凭方销售执行', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'MINED', 'SK152175', 4, 2, '[993000024]'),

  ('SK152179', '药品拆零与分装', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),

  ('SK152180', '中药饮片调剂', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),

  ('SK152181', '用药错误防范', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),

  ('SK152182', '处方收集与登记管理', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),

  ('SK152183', '促销活动药学合规审核', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),

  ('SK152184', '门店质量事务', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152126', 3, 2, NULL),

  ('SK152185', '门店药品养护检查', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),

  ('SK152186', '温湿度与冷链记录管理', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),

  ('SK152187', '近效期与滞销药品处理', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),

  ('SK152188', '药品储存设备管理', '["阴凉柜冷藏柜管理"]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),

  ('SK152189', '药品陈列检查', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),

  ('SK152190', '药品召回执行', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),

  ('SK152191', '首营品种资料管理', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),

  ('SK152192', '医保目录药品核对', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152184', 4, 2, NULL),

  ('SK152193', '特殊疾病顾客随访', '[]', 'SKILL', NULL, '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL),

  ('EXP152194', '有门店药学服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成门店调剂与咨询岗位满一年"}', '["JC-MDV85WF25"]', 'LLM_GEN', 'SK152175', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152175 调剂与咨询 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152176 药品调剂与复核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152177 用药咨询与交代 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152179 药品拆零与分装 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152181 用药错误防范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152182 处方收集与登记管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152184 门店质量事务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152185 门店药品养护检查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152187 近效期与滞销药品处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152188 药品储存设备管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152190 药品召回执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152191 首营品种资料管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152193 特殊疾病顾客随访 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152194 有门店药学服务经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK152195', '销售服务', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),


  ('SK152197', '药品推荐与关联销售', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL),
  ('SK152198', '会员开卡与积分管理', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL),


  ('SK152200', '处方药销售流程执行', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL),
  ('SK152201', '商品知识学习应用', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL),


  ('SK152203', '商品上架与补货', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),
  ('SK152204', '标价签与促销标识维护', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),

  ('SK152205', '门店清洁与整理', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),

  ('SK152206', '库存盘点配合', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),

  ('SK152207', '效期商品检查', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),

  ('SK152208', '防损与安全管理', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),

  ('SK152209', '活动物料布置', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),

  ('SK152210', '线上订单拣货打包', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'MINED', 'SK152202', 4, 2, '[993000026]'),

  ('SK152211', '外卖平台订单处理', '[]', 'SKILL', NULL, '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152202', 4, 2, NULL),

  ('EXP152212', '有零售门店销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"从事零售门店销售半年以上且熟悉收银与盘点流程"}', '["JC-1X7VXUKN4F"]', 'LLM_GEN', 'SK152195', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152195 销售服务 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152196 顾客接待与需求询问 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152197 药品推荐与关联销售 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152198 会员开卡与积分管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152199 顾客投诉初步处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152200 处方药销售流程执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152201 商品知识学习应用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152202 门店日常 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152203 商品上架与补货 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152204 标价签与促销标识维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152205 门店清洁与整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152206 库存盘点配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152207 效期商品检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152208 防损与安全管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152209 活动物料布置 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152211 外卖平台订单处理 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 质量管理执业药师（职位码: JC-AQBKGHYJL）| 2026-11-29 | 编码区间 SK152213~EXP152235 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ [993000026] 药品网络销售监督管理办法 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK152214', 'GSP质量体系建立', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'MINED', 'SK152213', 4, 2, '[993000024]'),
  ('SK152215', '质量制度与操作规程编写', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),


  ('SK152217', '质量档案管理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),
  ('SK152218', '质量目标与考核制定', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),


  ('SK152220', '医疗器械经营质量协同', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),
  ('SK152221', '门店质量监督', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),


  ('SK152223', '药品收货与验收管理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'MINED', 'SK152221', 4, 2, '[993000024]'),
  ('SK152224', '药品储存养护监督', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152221', 4, 2, NULL),


  ('SK152226', '温湿度监测系统管理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152221', 4, 2, NULL),
  ('SK152227', '特殊管理药品质量监督', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'MINED', 'SK152221', 4, 2, '[993000007]'),


  ('SK152229', '偏差与不合格品处理', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152228', 4, 2, NULL),
  ('SK152230', '药品召回组织', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152228', 4, 2, NULL),


  ('SK152232', '首营企业与首营品种审核', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'MINED', 'SK152221', 4, 2, '[993000024]'),
  ('SK152233', '药监飞行检查应对', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL),

  ('SK152234', '网售药品质量审核', '[]', 'SKILL', NULL, '["JC-AQBKGHYJL"]', 'MINED', 'SK152213', 4, 2, '[993000026]'),

  ('EXP152235', '有GSP体系或质量管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过一次GSP认证或飞行检查并顺利通过"}', '["JC-AQBKGHYJL"]', 'LLM_GEN', 'SK152213', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152213 GSP体系 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152215 质量制度与操作规程编写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152216 GSP内审与自检 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152217 质量档案管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152218 质量目标与考核制定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152219 人员培训与继续教育管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152220 医疗器械经营质量协同 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152221 门店质量监督 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152222 门店质量巡查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152224 药品储存养护监督 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152225 冷链药品质量管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152226 温湿度监测系统管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152228 不合格品与召回管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152229 偏差与不合格品处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152230 药品召回组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152231 质量投诉与召回调查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152233 药监飞行检查应对 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152235 有GSP体系或质量管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 药品采购（职位码: JC-9AQOEEV7U）| 2026-11-29 | 编码区间 SK152236~EXP152254 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注

START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK152237', '药品采购计划制定', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('SK152238', '采购订单执行与跟踪', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),


  ('SK152240', '退换货与破损处理', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('SK152241', '应急采购执行', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),


  ('SK152243', '新品引进评估', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),
  ('SK152244', '供应商与计划', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),


  ('SK152246', '首营品种采购合规审核', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'MINED', 'SK152244', 4, 2, '[993000024]'),
  ('SK152247', '集采中选品种进货管理', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152244', 4, 2, NULL),


  ('SK152249', '库存周转与补货计划', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152244', 4, 2, NULL),
  ('SK152250', '价格与毛利分析', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152244', 4, 2, NULL),


  ('SK152252', '效期与批量平衡策略', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152244', 4, 2, NULL),
  ('SK152253', '与销售端联动调拨', '[]', 'SKILL', NULL, '["JC-9AQOEEV7U"]', 'LLM_GEN', 'SK152236', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK152236 采购执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152238 采购订单执行与跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152239 到货验收协调 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152241 应急采购执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152242 采购数据报表 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152244 供应商与计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152247 集采中选品种进货管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152249 库存周转与补货计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152250 价格与毛利分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152251 市场紧缺品种监测 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152252 效期与批量平衡策略 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152253 与销售端联动调拨 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152254 有药品采购经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 医药保管员（职位码: JC-11FURWL1ME）| 2026-11-29 | 编码区间 SK152255~EXP152276 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152255', '仓储作业', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),

  ('SK152256', '药品入库验收操作', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'MINED', 'SK152255', 4, 2, '[993000024]'),

  ('SK152257', '药品分类分区储存', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),

  ('SK152258', '出库复核与发运', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),

  ('SK152259', '冷链收发货操作', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),

  ('SK152260', '库存盘点与账货核对', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),

  ('SK152261', '药品堆码与搬运规范', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),

  ('SK152262', '退货药品管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),

  ('SK152263', '药品追溯码扫码操作', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),

  ('SK152264', '单据与台账管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),

  ('SK152265', '养护与安全管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152128', 3, 2, NULL),

  ('SK152266', '药品养护检查与记录', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),

  ('SK152267', '温湿度记录与设备调控', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),

  ('SK152268', '近效期药品催销管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152269', '不合格品隔离与报损', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),


  ('SK152271', '仓储设施设备维护', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152272', '仓库安全与消防管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),


  ('SK152274', '异常天气应急保障', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),
  ('SK152275', '5S与仓库整洁管理', '[]', 'SKILL', NULL, '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152265', 4, 2, NULL),


-- [REVIEW] SK152255 仓储作业 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152257 药品分类分区储存 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152259 冷链收发货操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152260 库存盘点与账货核对 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152262 退货药品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152263 药品追溯码扫码操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152265 养护与安全管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152266 药品养护检查与记录 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152268 近效期药品催销管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152269 不合格品隔离与报损 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152272 仓库安全与消防管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152273 待验与退货区管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152275 5S与仓库整洁管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152276 有仓储保管与养护经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 医药零售连锁地区经理（职位码: JC-13WDCXMFH7）| 2026-11-29 | 编码区间 SK152277~EXP152298 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ [993000026] 药品网络销售监督管理办法 | 国家市场监督管理总局 | https://www.samr.gov.cn/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152277', '区域管理', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),

  ('SK152278', '区域业绩目标分解', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152279', '门店巡检与督导', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152280', '店长培养与考核', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152281', '区域商品与库存调配', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152282', '新店选址与开业筹备', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152283', '亏损门店改善方案', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152284', '区域销售数据分析', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152285', '区域预算与费用管理', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152286', '团队招聘与培训组织', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152287', '门店证照变更办理', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152288', '门店标准化执行监督', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152277', 4, 2, NULL),

  ('SK152289', '业绩提升', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),

  ('SK152290', '区域营销活动统筹', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),

  ('SK152291', '区域会员增长策略', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),

  ('SK152292', '区域GSP合规检查', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'MINED', 'SK152289', 4, 2, '[993000024]'),

  ('SK152293', '医保政策落地执行', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),

  ('SK152294', 'O2O与私域运营推进', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'MINED', 'SK152289', 4, 2, '[993000026]'),


  ('SK152296', '大客户与企事业团单开发', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),
  ('SK152297', '慢病管理体系推广', '[]', 'SKILL', NULL, '["JC-13WDCXMFH7"]', 'LLM_GEN', 'SK152289', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK152277 区域管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152279 门店巡检与督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152280 店长培养与考核 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152282 新店选址与开业筹备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152283 亏损门店改善方案 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152285 区域预算与费用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152286 团队招聘与培训组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152288 门店标准化执行监督 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152289 业绩提升 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152291 区域会员增长策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152293 医保政策落地执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152296 大客户与企事业团单开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152297 慢病管理体系推广 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 药店招商加盟经理（职位码: JC-2FTCTV4AXM）| 2026-11-29 | 编码区间 SK152299~SK152319 | 来源清单 [993000024] 药品经营质量管理规范 | 国家药监局 | https://www.nmpa.gov.cn/xxgk/fgwj/ | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK152300', '加盟商开发与筛选', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),

  ('SK152301', '加盟政策与费用体系设计', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),

  ('SK152302', '加盟洽谈与签约', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),

  ('SK152303', '行业展会招商', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),

  ('SK152304', '招商线索管理', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),

  ('SK152305', '竞品加盟政策分析', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL),

  ('SK152307', '加盟支持', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152127', 3, 2, NULL),

  ('SK152308', '加盟店选址评估支持', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),

  ('SK152309', '开业筹备与带教', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),

  ('SK152310', '加盟店营运督导', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),

  ('SK152311', '加盟合同管理', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),

  ('SK152312', '品牌授权与合规宣传', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),

  ('SK152313', '加盟商培训体系', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),

  ('SK152314', '加盟供货与配货管理', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),

  ('SK152315', '加盟店GSP合规指导', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'MINED', 'SK152307', 4, 2, '[993000024]'),

  ('SK152316', '加盟续约与纠纷处理', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),

  ('SK152317', '加盟商满意度管理', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),

  ('SK152318', '加盟店业绩数据分析', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL),

  ('SK152319', '新零售赋能方案推广', '[]', 'SKILL', NULL, '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152307', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152299 招商加盟 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152300 加盟商开发与筛选 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152301 加盟政策与费用体系设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152302 加盟洽谈与签约 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152303 行业展会招商 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152304 招商线索管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152305 竞品加盟政策分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152306 有加盟招商经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152308 加盟店选址评估支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152309 开业筹备与带教 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152311 加盟合同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152312 品牌授权与合规宣传 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152314 加盟供货与配货管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152316 加盟续约与纠纷处理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152318 加盟店业绩数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152319 新零售赋能方案推广 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK152320', '医院终端销售', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),


  ('SK152322', '药剂科与采购对接', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152323', '医院进院流程推动', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),


  ('SK152325', '目标科室与目标医生管理', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152326', '区域医院开发计划', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),


  ('SK152328', '集采后市场应对', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),
  ('SK152329', '医保与物价信息跟进', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL),


  ('SK152331', '处方数据与流向管理', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),
  ('SK152332', '临床需求与不良反应反馈', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),


  ('SK152334', '合规费用申请与核销', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),

  ('SK152335', '学术资料合规使用', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'MINED', 'SK152330', 4, 2, '[993000001]'),

  ('SK152336', '院内安全性与疗效信息传递', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),

  ('SK152337', '团队协作与资源申请', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),

  ('SK152338', '展会与城市学术会议支持', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),

  ('SK152339', '患者教育与公益项目配合', '[]', 'SKILL', NULL, '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152330', 4, 2, NULL),

  ('EXP152340', '有医药代表经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"连续两年完成区域销售指标"}', '["JC-16ZFXB3OI"]', 'LLM_GEN', 'SK152320', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152320 医院终端销售 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152321 临床医生拜访与学术沟通 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152322 药剂科与采购对接 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152323 医院进院流程推动 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152324 科室会议与学术活动执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152325 目标科室与目标医生管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152326 区域医院开发计划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152327 销售指标与达成管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152328 集采后市场应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152329 医保与物价信息跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152330 客户管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152331 处方数据与流向管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152332 临床需求与不良反应反馈 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152333 竞品动态收集 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152334 合规费用申请与核销 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152336 院内安全性与疗效信息传递 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152337 团队协作与资源申请 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152338 展会与城市学术会议支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152339 患者教育与公益项目配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152340 有医药代表经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK152341', '学术推广策略', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),


  ('SK152343', '区域学术会议规划', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152344', '讲者与KOL管理', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),


  ('SK152346', '指南与共识传播', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152347', '品牌策略协同', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),


  ('SK152349', '真实世界证据整理传播', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152350', '推广执行', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),


  ('SK152352', '医学问题与解答话术', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),
  ('SK152353', '学术项目预算管理', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),


  ('SK152355', '病例收集与分享会', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),
  ('SK152356', '线上学术直播运营', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),


  ('SK152358', '竞品学术动态监测', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152341', 4, 2, NULL),
  ('SK152359', '跨部门医学与销售协同', '[]', 'SKILL', NULL, '["JC-KSP94LYEL"]', 'LLM_GEN', 'SK152350', 4, 2, NULL),


COMMIT;
-- [REVIEW] SK152341 学术推广策略 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152343 区域学术会议规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152344 讲者与KOL管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152345 临床研究进展跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152346 指南与共识传播 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152347 品牌策略协同 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152348 省级学会与论坛合作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152349 真实世界证据整理传播 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152350 推广执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152352 医学问题与解答话术 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152353 学术项目预算管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152354 销售团队学术培训 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152355 病例收集与分享会 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152356 线上学术直播运营 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152358 竞品学术动态监测 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152359 跨部门医学与销售协同 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152360 有学术推广管理经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 地区学术推广经理（职位码: JC-21GGLZETOA）| 2026-11-29 | 编码区间 SK152361~EXP152382 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152361', '地区学术执行', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),

  ('SK152362', '地区学术推广计划落地', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),

  ('SK152363', '城市会议与科室会执行', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),

  ('SK152364', '地区讲者网络建设', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),

  ('SK152365', '地区学术预算执行', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),

  ('SK152366', '医院学术活动报备', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152367', '地区会议供应商管理', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),


  ('SK152369', '地区客户学术需求调研', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152370', '展台与卫星会执行', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),


  ('SK152372', '数字化推广工具应用', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152373', '团队带教', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),


  ('SK152375', '学术考核指标管理', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152373', 4, 2, NULL),
  ('SK152376', '地区医学信息传递', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152373', 4, 2, NULL),


  ('SK152378', '学术资料库存与合规管理', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('SK152379', '区域推广数据复盘', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),


  ('SK152381', '医学部与市场部对接', '[]', 'SKILL', NULL, '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL),
  ('EXP152382', '有地区学术推广经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成年度地区学术计划并带教代表三人以上"}', '["JC-21GGLZETOA"]', 'LLM_GEN', 'SK152361', 4, 2, NULL);


-- [REVIEW] SK152361 地区学术执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152362 地区学术推广计划落地 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152364 地区讲者网络建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152365 地区学术预算执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152367 地区会议供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152369 地区客户学术需求调研 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152371 病例比赛与项目组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152372 数字化推广工具应用 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152374 代表协访与辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152375 学术考核指标管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152376 地区医学信息传递 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152377 团队学术能力培训 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152378 学术资料库存与合规管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152379 区域推广数据复盘 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152380 跨区域经验分享 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152381 医学部与市场部对接 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152382 有地区学术推广经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 学术推广专员（职位码: JC-8MP83C4BG）| 2026-11-29 | 编码区间 SK152383~EXP152404 | 来源清单 [993000001] 中华人民共和国药品管理法(2019修订) | 全国人大常委会 | https://www.nmpa.gov.cn/directory/web/nmpa/zhuanti/zt2022/ztypglf/index.html | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152383', '一线推广', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),

  ('SK152384', '科室会组织与执行', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),

  ('SK152385', '医生拜访与信息传递', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),

  ('SK152386', '学术幻灯讲解', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),

  ('SK152387', '会议签到与执行记录', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),

  ('SK152388', '试点医院学术活动支持', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),

  ('SK152389', '市场活动执行反馈', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),

  ('SK152390', '数字化工具会议执行', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),

  ('SK152391', '患者教育活动协助', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),

  ('SK152392', '药店店员教育支持', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL),

  ('SK152393', '学术支持', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),

  ('SK152394', '文献资料分发合规', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),

  ('SK152395', '客户学术档案维护', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),

  ('SK152396', '区域推广物料管理', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),


  ('SK152398', '活动预算执行与核销', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152399', '学术竞品信息记录', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),


  ('SK152401', '团队例会与复盘', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),
  ('SK152402', '试用期推广考核配合', '[]', 'SKILL', NULL, '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152393', 4, 2, NULL),


  ('EXP152404', '有学术推广执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"组织科室会或城市会二十场以上"}', '["JC-8MP83C4BG"]', 'LLM_GEN', 'SK152383', 4, 2, NULL);
COMMIT;


-- [REVIEW] SK152384 科室会组织与执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152385 医生拜访与信息传递 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152387 会议签到与执行记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152388 试点医院学术活动支持 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152390 数字化工具会议执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152391 患者教育活动协助 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152393 学术支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152394 文献资料分发合规 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152396 区域推广物料管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152397 学术问题收集与上报 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152399 学术竞品信息记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152400 咨询与医学信息转接 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152402 试用期推广考核配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152404 有学术推广执行经验 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 医院销售部业务员（职位码: JC-4KAMED654）| 2026-11-29 | 编码区间 SK152405~EXP152426 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK152405', '商务与配送', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),

  ('SK152406', '医院订单处理与配送跟踪', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),

  ('SK152407', '医院托收与回款对账', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),

  ('SK152408', '药品配送票据交接', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),

  ('SK152409', '医院药库收货协调', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),

  ('SK152410', '缺货与急配处理', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),

  ('SK152411', '近效期与破损退换', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),

  ('SK152412', '冷链配送交接', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),

  ('SK152413', '药品追溯码采集回传', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),

  ('SK152414', '月度对账与结算', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),

  ('SK152415', '配送异常与投诉处理', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),

  ('SK152416', '医院服务', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),

  ('SK152417', '医院库存与效期对接', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),

  ('SK152418', '医院采购对接维护', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),

  ('SK152419', '交接单据与台账管理', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),

  ('SK152420', '两票制与票据合规', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),

  ('SK152421', '医院紧急用药保障', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),

  ('SK152422', '品规目录维护', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),

  ('SK152423', '客户满意度维护', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152416', 4, 2, NULL),


  ('SK152425', '仓储与运输节点协调', '[]', 'SKILL', NULL, '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL),
  ('EXP152426', '有医院商业配送经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"服务医院配送业务一年以上且回款准时率达标"}', '["JC-4KAMED654"]', 'LLM_GEN', 'SK152405', 4, 2, NULL);


-- [REVIEW] SK152405 商务与配送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152406 医院订单处理与配送跟踪 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152408 药品配送票据交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152409 医院药库收货协调 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152411 近效期与破损退换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152412 冷链配送交接 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152414 月度对账与结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152415 配送异常与投诉处理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152417 医院库存与效期对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152418 医院采购对接维护 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152420 两票制与票据合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152421 医院紧急用药保障 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152423 客户满意度维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152424 与上游厂商协调 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP152426 有医院商业配送经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-103 医药批发零售 × 职位 SPD辅助药师（职位码: JC-2FFGBURUG8）| 2026-11-29 | 编码区间 SK152427~EXP152448 | 来源清单 [993000007] 处方管理办法 | 原卫生部令第53号 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK152427', '医院药事服务', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152130', 3, 2, NULL),
  ('SK152428', '医院药品目录与供应对接', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),

  ('SK152429', '住院医嘱调剂协助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),

  ('SK152430', '静配中心辅助操作', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),

  ('SK152431', '病区备用药检查', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),

  ('SK152432', '药品配送至病区核对', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),

  ('SK152433', '麻精药品台账协助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'MINED', 'SK152427', 4, 2, '[993000007]'),

  ('SK152434', '退药与退货处理', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),

  ('SK152435', '用药咨询辅助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),

  ('SK152436', '标签与效期贴签核对', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),

  ('SK152437', '应急药品保障', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),

  ('SK152438', '药品供应管理', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152130', 3, 2, NULL),

  ('SK152439', '药品效期与库存巡查', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),

  ('SK152440', '药品冷链验收协助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),

  ('SK152441', '库存报表与盘点', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),

  ('SK152442', '药品信息与说明书查询', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),

  ('SK152443', '医院药品养护记录', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),

  ('SK152444', '药品质量反馈与召回协助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),

  ('SK152445', '信息化系统操作', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),

  ('SK152446', '医保结算辅助', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152438', 4, 2, NULL),

  ('SK152447', '与药剂科沟通协调', '[]', 'SKILL', NULL, '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL),

  ('EXP152448', '有医院药学或SPD服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"在医院药房或SPD岗位服务满一年"}', '["JC-2FFGBURUG8"]', 'LLM_GEN', 'SK152427', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152427 医院药事服务 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152428 医院药品目录与供应对接 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152429 住院医嘱调剂协助 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152430 静配中心辅助操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152431 病区备用药检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152432 药品配送至病区核对 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152435 用药咨询辅助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152436 标签与效期贴签核对 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152438 药品供应管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152439 药品效期与库存巡查 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152441 库存报表与盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152442 药品信息与说明书查询 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152444 药品质量反馈与召回协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK152445 信息化系统操作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK152447 与药剂科沟通协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP152448 有医院药学或SPD服务经验 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK152449', '终端销售', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),


  ('SK152451', '诊所与门诊开发', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),
  ('SK152452', '陈列与店员教育', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),


  ('SK152454', '新品铺货', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),
  ('SK152455', '铺货率与陈列达标检查', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),


  ('SK152457', '销售渠道维护', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152129', 3, 2, NULL),
  ('SK152458', '渠道进销存管理', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),


  ('SK152460', '客户库存与效期提醒', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),
  ('SK152461', '退换货协调', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),

  ('SK152462', '首营资料收集', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),

  ('SK152463', '私域客户维护', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),

  ('SK152464', '销售报表与目标管理', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL),

  ('SK152465', '团队协作与信息分享', '[]', 'SKILL', NULL, '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152457', 4, 2, NULL),

  ('EXP152466', '有OTC或终端销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责终端客户五十家以上且连续两个季度达成目标"}', '["JC-1JRXEU976G"]', 'LLM_GEN', 'SK152449', 4, 2, NULL);

COMMIT;

-- [REVIEW] SK152449 终端销售 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152450 终端药店拜访 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152451 诊所与门诊开发 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152452 陈列与店员教育 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152453 促销政策落地 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152454 新品铺货 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152455 铺货率与陈列达标检查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152456 阶段促销谈判 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152457 销售渠道维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152458 渠道进销存管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152459 终端订单与回款 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152460 客户库存与效期提醒 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152461 退换货协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152462 首营资料收集 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152463 私域客户维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152464 销售报表与目标管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK152465 团队协作与信息分享 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP152466 有OTC或终端销售经验 | LLM_GEN 待人工补充来源

-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+医药批发零售JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/

-- BATCH: 行业 BOSS-103 医药批发零售 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480063~EXP480070 | 来源清单 [998300001] | 覆盖: 药学服务门店/零售运营/质量采购/医药推广/医院配送 5 域新增 8 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量 EXP152276/EXP152306 无行业限定通用词已列违规清单

START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('EXP480064', '有药店医保结算与进销存管理经验', '["药店医保结算经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作医保结算与门店进销存管理满1年且账实相符"}', '["JC-2LN899RPMD","JC-1X7VXUKN4F"]', 'MINED', 'SK152127', 3, 2, '[998300001]'),
  ('EXP480065', '有药品效期与近效期预警管理经验', '["药品效期管理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"建立效期预警机制并实现近效期品种零过期损失满1年"}', '["JC-11FURWL1ME","JC-9AQOEEV7U"]', 'MINED', 'SK152128', 3, 2, '[998300001]'),


  ('EXP480067', '有医院集采品种配送协同经验', '["集采配送协同经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"承接医院集采品种配送并保障及时率达标满1年"}', '["JC-2FFGBURUG8","JC-4KAMED654"]', 'MINED', 'SK152130', 3, 2, '[998300001]'),
  ('EXP480068', '有药店会员运营与复购提升经验', '["药店会员运营经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营会员体系满1年且会员复购率提升可量化"}', '["JC-13WDCXMFH7","JC-2LN899RPMD"]', 'MINED', 'SK152127', 3, 2, '[998300001]'),


  ('EXP480070', '有连锁门店标准化督导与稽核经验', '["门店督导稽核经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"督导10家以上连锁门店标准化落地并完成稽核闭环"}', '["JC-13WDCXMFH7"]', 'MINED', 'SK152127', 3, 2, '[998300001]');
COMMIT;


-- [REVIEW] EXP480064 有药店医保结算与进销存管理经验 待人工复核
-- [REVIEW] EXP480065 有药品效期与近效期预警管理经验 待人工复核


-- [REVIEW] EXP480067 有医院集采品种配送协同经验 待人工复核
-- [REVIEW] EXP480068 有药店会员运营与复购提升经验 待人工复核


-- [REVIEW] EXP480070 有连锁门店标准化督导与稽核经验 待人工复核

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
  ('EXP152276', '有仓储保管与养护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立管理药品仓库或库区一年以上且账货相符"}', '["JC-11FURWL1ME"]', 'LLM_GEN', 'SK152255', 4, 2, NULL),
  ('EXP152306', '有加盟招商经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"年度签约加盟门店十家以上且存活率达标"}', '["JC-2FTCTV4AXM"]', 'LLM_GEN', 'SK152299', 4, 2, NULL);
-- [改名修正] 2026-11-30 修复波：本树 2 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
