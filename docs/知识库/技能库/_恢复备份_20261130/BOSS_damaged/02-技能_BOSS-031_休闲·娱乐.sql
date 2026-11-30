-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-031 休闲·娱乐 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK123720~SK123725 | 来源清单 [992000018] 娱乐场所管理条例 国务院令第458号(2016修订) | 国务院 | https://zwgk.mct.gov.cn/zfxxgkml/zcfg/xzfg/202012/t20201214_919532.html | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123720', '休闲·娱乐技能域', '["休闲娱乐技能树"]', 'SKILL', NULL, '["LI-Q6PXEWJLA","JO-VFX70VDM2","LI-1RXSNNXX1K"]', 'STANDARD', NULL, 1, 2, '[992000018]'),
  ('SK123721', '影院与文化娱乐服务', '[]', 'SKILL', NULL, '["LI-Q6PXEWJLA","JO-VFX70VDM2"]', 'STANDARD', 'SK123720', 2, 2, '[992000018]'),
  ('SK123722', '演出舞台管理', '[]', 'SKILL', NULL, '["LI-1RXSNNXX1K","LI-1AB48FCZ04"]', 'STANDARD', 'SK123720', 2, 2, '[992000018]'),
  ('SK123723', '舞台灯光音响', '[]', 'SKILL', NULL, '["LI-5ZFA6JHKF","LI-CCR8453OJ","LI-2RL4LHLKVG"]', 'STANDARD', 'SK123720', 2, 2, '[992000018]'),
  ('SK123724', '会所与活动服务', '[]', 'SKILL', NULL, '["JC-WGHT78F8X","JC-1T79FBQPFU"]', 'STANDARD', 'SK123720', 2, 2, '[992000018]'),
  ('SK123725', '活动会议策划', '[]', 'SKILL', NULL, '["LI-27TSRJ6K2Z","LI-RO582GQWY"]', 'STANDARD', 'SK123720', 2, 2, '[992000018]');
COMMIT;
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 放映员（职位码: LI-Q6PXEWJLA）| 2026-11-29 | 编码区间 SK123726~SK123745 | 来源清单 [992000018] 娱乐场所管理条例 国务院令第458号(2016修订) | 国务院 | https://zwgk.mct.gov.cn/zfxxgkml/zcfg/xzfg/202012/t20201214_919532.html [992000020] 公共场所卫生管理条例 | 国务院 | https://flk.npc.gov.cn [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123726', '放映机开关机与巡检', '["放映机巡检"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123727', '影片密钥下载与排期导入', '["密钥排期导入"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('TOL123728', 'TMS系统排片操作', '["TMS排片操作"]', 'TOOL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123729', '放映质量与画面声音巡查', '["放映质量巡查"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123730', '3D设备与眼镜清洁发放', '["3D设备眼镜管理"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000020]'),
  ('SK123731', '放映故障应急与手动续播', '["放映故障续播"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('TOL123732', '氙灯与激光光源更换记录', '["光源更换记录"]', 'TOOL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123733', '影厅温度与新风调节', '["影厅温度新风"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000020]'),
  ('SK123734', '场次切换与跑片时间控制', '["场次切换控制"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123735', '放映日志与场次记录', '["放映日志记录"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('EXP123736', '有放映员经验与持证', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["放映一年以上","特种设备或放映培训证"]}', '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123737', '消防通道与影厅安全巡查', '["影厅安全巡查"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123738', '观众投诉与突发疏散配合', '["突发疏散配合"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('TOL123739', '售票系统与场次核对', '["售票场次核对"]', 'TOOL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('TOL123740', '爆米花机与卖品设备操作', '["卖品设备操作"]', 'TOOL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000003]'),
  ('SK123741', '卫生消毒与3D镜消毒记录', '["3D镜消毒记录"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000020]'),
  ('SK123742', '深夜场次与锁门检查', '["深夜锁门检查"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123743', '设备耗材领用与报修', '["设备耗材报修"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123744', '新片测试与声画校准', '["新片声画校准"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123745', '与票务值机的场次联动', '["票务值机联动"]', 'SKILL', NULL, '["LI-Q6PXEWJLA"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]');
COMMIT;
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 文化、体育和娱乐服务（职位码: JO-VFX70VDM2）| 2026-11-29 | 编码区间 SK123746~SK123765 | 来源清单 [992000018] 娱乐场所管理条例 国务院令第458号(2016修订) | 国务院 | https://zwgk.mct.gov.cn/zfxxgkml/zcfg/xzfg/202012/t20201214_919532.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000020] 公共场所卫生管理条例 | 国务院 | https://flk.npc.gov.cn | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123746', '文体娱场所接待与服务', '["文体娱接待服务"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000018,992000003]'),
  ('SK123747', '文体娱安全与秩序巡查', '["安全秩序巡查"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123748', '活动场地布置与撤收', '["场地布置撤收"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123749', '顾客引导与咨询解答', '["顾客引导咨询"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000003]'),
  ('SK123750', '卫生清洁与消毒执行', '["清洁消毒执行"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000020]'),
  ('SK123751', '设备设施日常点检', '["设施日常点检"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123752', '票务与会员卡核销协助', '["票务核销协助"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000003]'),
  ('SK123753', '安全应急预案与疏散常识', '["应急预案疏散"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('EXP123754', '有文体娱服务综合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["文体娱服务一年以上","多岗位轮岗"]}', '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000018,992000003]'),
  ('SK123755', '未成年人入场与时段合规提醒', '["未成年人合规提醒"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123756', '噪声控制与邻里协调', '["噪声控制协调"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123757', '投诉受理与现场安抚', '["投诉现场安抚"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000003]'),
  ('SK123758', '失物招领与遗留物品', '["失物遗留物品"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000003]'),
  ('SK123759', '卖品销售与库存盘点', '["卖品库存盘点"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000003]'),
  ('SK123760', '场地预订与排期协助', '["场地预订排期"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000003]'),
  ('SK123761', '消防器材与应急照明检查', '["应急照明检查"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000018]'),
  ('SK123762', '保洁标准与洗手间巡查', '["洗手间巡查"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000020]'),
  ('SK123763', '团建与包场活动配合', '["团建包场配合"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000003]'),
  ('SK123764', '晨会例会与服务点评', '["晨会服务点评"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'LLM_GEN', 'SK123721', 3, 2, NULL),
  ('SK123765', '夜间闭店与安全断电', '["闭店安全断电"]', 'SKILL', NULL, '["JO-VFX70VDM2"]', 'STANDARD', 'SK123721', 3, 2, '[992000018,992000003]');
COMMIT;
-- [REVIEW] SK123764 晨会例会与服务点评 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 舞台监督（职位码: LI-1RXSNNXX1K）| 2026-11-29 | 编码区间 SK123766~SK123784 | 来源清单 [992000019] 营业性演出管理条例 | 国务院 | https://flk.npc.gov.cn | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123766', '演出流程与cue表执行', '["演出cue表执行"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123767', '彩排调度与走台管理', '["彩排走台管理"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('TOL123768', '舞台机械与吊杆操作监督', '["舞台机械监督"]', 'TOOL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123769', '演出安全与应急停止', '["演出应急停止"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123770', '演员候场与催场管理', '["演员催场管理"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123771', '道具上下场与换景指挥', '["道具换景指挥"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123772', '演出事故预防与风险清单', '["事故风险清单"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123773', '装台与拆台进度管理', '["装台拆台进度"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123774', '技术会议与演出通告单', '["技术会议通告单"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('EXP123775', '有舞台监督经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["舞台监督两年以上","五十场以上执行"]}', '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123776', '场记与演出日志', '["场记演出日志"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123777', '巡演转场与运输协调', '["巡演转场协调"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123778', '剧场消防与用电安全', '["剧场消防用电"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123779', '与主办方的沟通确认', '["主办方沟通确认"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123780', '观众席与安全门巡查', '["观众席安全巡查"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123781', '临时改动的现场决策', '["现场决策"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123782', '录制直播的技术配合', '["录制直播配合"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123783', '催场广播与延误应对', '["延误应对"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123784', '团队复盘与技术总结', '["团队技术总结"]', 'SKILL', NULL, '["LI-1RXSNNXX1K"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]');
COMMIT;
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 舞台总监（职位码: LI-1AB48FCZ04）| 2026-11-29 | 编码区间 SK123785~SK123804 | 来源清单 [992000019] 营业性演出管理条例 | 国务院 | https://flk.npc.gov.cn [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123785', '演出项目统筹与预算', '["演出统筹预算"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123786', '剧场档期与演出排期', '["剧场档期排期"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123787', '演出质量与艺术效果把控', '["艺术效果把控"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123788', '舞台安全体系与责任制', '["舞台安全责任"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123789', '票务与上座率运营', '["票务上座率运营"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000003]'),
  ('SK123790', '演出报批与内容合规', '["演出报批合规"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123791', '主创团队与艺员协调', '["主创艺员协调"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123792', '宣传推广与渠道配合', '["宣传渠道配合"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000003]'),
  ('EXP123793', '有舞台总监或演出管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["演出管理三年以上","大中型演出经验"]}', '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123794', '巡演城市与场地评估', '["巡演场地评估"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123795', '赞助植入与商务配合', '["赞助商务配合"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000003]'),
  ('SK123796', '重大事故预案与演练组织', '["事故预案演练"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123797', '演出复盘与财务核算', '["演出财务核算"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123798', '剧场关系与场租谈判', '["场租谈判"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000003]'),
  ('SK123799', '衍生品与二次销售', '["衍生品二次销售"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000003]'),
  ('SK123800', '观众投诉与舆情应对', '["观众舆情应对"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000003]'),
  ('SK123801', '新剧场验收与技术对接', '["新剧场验收对接"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123802', '驻场演出与成本模型', '["驻场成本模型"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123803', '团队能力建设与培训', '["团队能力培训"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]'),
  ('SK123804', '文化演艺政策学习', '["演艺政策学习"]', 'SKILL', NULL, '["LI-1AB48FCZ04"]', 'STANDARD', 'SK123722', 3, 2, '[992000019]');
COMMIT;
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 灯光技术员（职位码: LI-5ZFA6JHKF）| 2026-11-29 | 编码区间 TOL123805~SK123824 | 来源清单 [992000019] 营业性演出管理条例 | 国务院 | https://flk.npc.gov.cn | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL123805', '调光台操作与cue编程', '["调光台编程"]', 'TOOL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123806', '舞台灯具安装对光', '["灯具安装对光"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123807', '灯位图与走线规范', '["灯位走线规范"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('TOL123808', 'DMX信号与控台联调', '["DMX控台联调"]', 'TOOL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123809', '灯光现场排练配合', '["排练现场配合"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123810', '灯具故障排查与换泡', '["灯具故障换泡"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123811', '用电负荷与线缆安全', '["用电负荷安全"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123812', '追光操作与演员跟随', '["追光跟随操作"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123813', '电脑摇头灯编程', '["摇头灯编程"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('EXP123814', '有灯光技术员经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["灯光技术两年以上","剧场或演出经验"]}', '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123815', '高空作业与马道安全', '["马道高空安全"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123816', '色纸与滤片更换管理', '["色纸滤片管理"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123817', '灯光耗材与备件清单', '["灯光备件清单"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123818', '演出中突发断电应对', '["断电应急应对"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123819', '与舞美的效果对接', '["舞美效果对接"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123820', '租赁灯具点验与归还', '["租赁点验归还"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123821', '技术文档与灯位图归档', '["灯位图归档"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123822', '彩排记录与cue表更新', '["cue表更新"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123823', '新设备与控台学习', '["新设备学习"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123824', '防火阻燃与线缆敷设', '["线缆敷设阻燃"]', 'SKILL', NULL, '["LI-5ZFA6JHKF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]');
COMMIT;
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 灯光技术总监（职位码: LI-CCR8453OJ）| 2026-11-29 | 编码区间 SK123825~SK123843 | 来源清单 [992000019] 营业性演出管理条例 | 国务院 | https://flk.npc.gov.cn | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123825', '灯光技术体系与标准制定', '["灯光技术标准"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123826', '多项目灯光技术统筹', '["多项目技术统筹"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123827', '灯光团队培训与考核', '["灯光团队考核"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123828', '设备采购与供应商管理', '["设备采购供应商"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123829', '重大演出技术方案审定', '["技术方案审定"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123830', '灯光用电与剧场电力协调', '["剧场电力协调"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123831', '技术事故复盘与整改', '["事故复盘整改"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('EXP123832', '有灯光总监经验与大项目案例', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["灯光总监三年以上","大型演出案例"]}', '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123833', '预算编制与成本控制', '["预算成本控制"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123834', '新技术引进与试点', '["新技术引进试点"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123835', '巡演技术手册输出', '["巡演技术手册"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123836', '跨部门与舞美音响协同', '["舞美音响协同"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123837', '安全培训与高空作业管理', '["高空作业管理"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123838', '灯光损耗与库存管理', '["灯光库存管理"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123839', '演出技术风险评估', '["技术风险评估"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123840', '客户与导演需求转化', '["导演需求转化"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123841', '租赁市场行情与议价', '["租赁行情议价"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123842', '应急抢修与技术支援', '["应急技术支援"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123843', '月度技术报告与复盘', '["月度技术报告"]', 'SKILL', NULL, '["LI-CCR8453OJ"]', 'LLM_GEN', 'SK123723', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK123843 月度技术报告与复盘 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 灯光设计师（职位码: LI-2RL4LHLKVG）| 2026-11-29 | 编码区间 SK123844~SK123863 | 来源清单 [992000019] 营业性演出管理条例 | 国务院 | https://flk.npc.gov.cn [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123844', '灯光设计理念与视觉方案', '["灯光视觉方案"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123845', '剧本与音乐的光色解读', '["剧本光色解读"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123846', '灯光效果图与预演模拟', '["灯光预演模拟"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123847', '色温光比与氛围营造', '["色温光比营造"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123848', '灯具选型与光位规划', '["灯具选型光位"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123849', '与导演舞美的创作沟通', '["导演舞美沟通"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123850', '演出灯光cue设计与编程', '["灯光cue设计"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('EXP123851', '有灯光设计经验与作品', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["灯光设计三年以上","有署名作品"]}', '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123852', '不同剧种灯光风格把握', '["剧种风格把握"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123853', '活动婚宴宴会灯光设计', '["宴会灯光设计"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123854', '改造剧场灯光适配方案', '["剧场适配方案"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123855', '预算内方案与替代设计', '["预算替代设计"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123856', '设计交底与技术监督', '["设计交底监督"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123857', '演出复盘与设计迭代', '["设计复盘迭代"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123858', '行业展会与新品研究', '["展会新品研究"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'LLM_GEN', 'SK123723', 3, 2, NULL),
  ('SK123859', '环保节能与LED方案', '["节能LED方案"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123860', '设计报价与合同配合', '["设计报价合同"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000003]'),
  ('SK123861', '秀场发布会灯光风格', '["秀场灯光风格"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123862', '客户提案与讲标', '["客户提案讲标"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'STANDARD', 'SK123723', 3, 2, '[992000003]'),
  ('SK123863', '作品集与案例整理', '["作品集整理"]', 'SKILL', NULL, '["LI-2RL4LHLKVG"]', 'LLM_GEN', 'SK123723', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK123858 行业展会与新品研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123863 作品集与案例整理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 灯光顾问（职位码: LI-2H6F52R4EF）| 2026-11-29 | 编码区间 SK123864~SK123881 | 来源清单 [992000019] 营业性演出管理条例 | 国务院 | https://flk.npc.gov.cn [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123864', '场馆灯光系统诊断评估', '["场馆灯光诊断"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123865', '灯光改造方案与投资建议', '["改造投资建议"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123866', '灯光设备选型咨询', '["设备选型咨询"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123867', '灯光验收与培训交付', '["验收培训交付"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123868', '节能与运维成本测算', '["节能运维测算"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123869', '业主需求与预算平衡', '["业主预算平衡"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000003]'),
  ('EXP123870', '有灯光顾问咨询经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["灯光顾问两年以上","改造项目案例"]}', '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123871', '剧场与演播厅标准对照', '["剧场标准对照"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123872', '招标技术文件编制', '["招标文件编制"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('TOL123873', '智能化灯光控制建议', '["智能控制建议"]', 'TOOL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123874', '验收测试与效果确认', '["验收效果确认"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123875', '行业趋势与竞品方案', '["趋势竞品方案"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'LLM_GEN', 'SK123723', 3, 2, NULL),
  ('SK123876', '项目里程碑与交付管理', '["里程碑交付管理"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123877', '客户关系与复购咨询', '["复购咨询"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000003]'),
  ('SK123878', '多方案比选与决策支持', '["多方案比选"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123879', '灯光顾问报告撰写', '["顾问报告撰写"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123880', '安全合规与验收标准解读', '["合规标准解读"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123881', '跨界场景灯光应用建议', '["跨界场景建议"]', 'SKILL', NULL, '["LI-2H6F52R4EF"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]');
COMMIT;
-- [REVIEW] SK123875 行业趋势与竞品方案 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 灯光专家（职位码: LI-6WBFYT0V4）| 2026-11-29 | 编码区间 SK123882~SK123901 | 来源清单 [992000019] 营业性演出管理条例 | 国务院 | https://flk.npc.gov.cn [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123882', '大型演出灯光总体设计', '["大型演出总设计"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123883', '开闭幕式与晚会灯光统筹', '["开闭幕式统筹"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123884', '灯光前沿技术与创新应用', '["前沿创新应用"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123885', '跨界多媒体与灯光融合', '["多媒体灯光融合"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123886', '行业灯光标准与规范参与', '["行业标准参与"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123887', '疑难现场技术攻关', '["现场技术攻关"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('EXP123888', '有灯光专家级经验与奖项', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["灯光十五年经验","行业奖项或代表作"]}', '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123889', '专家评审与方案论证', '["专家方案论证"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123890', '高校与行业授课分享', '["行业授课分享"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123891', '重大活动保障指挥', '["重大活动指挥"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123892', '灯光专利与论文输出', '["专利论文输出"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'LLM_GEN', 'SK123723', 3, 2, NULL),
  ('SK123893', '国际项目与技术交流', '["国际技术交流"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123894', '灾难备份与双保障方案', '["双保障方案"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123895', '团队大师工作室建设', '["大师工作室建设"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123896', '设备厂商联合研发', '["厂商联合研发"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123897', '艺术与技术平衡把控', '["艺术技术平衡"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123898', '项目风险与保底预案', '["风险保底预案"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123899', '行业白皮书与趋势报告', '["趋势报告"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123900', '青年人才传帮带体系', '["人才传帮带"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000019]'),
  ('SK123901', '客户高层沟通与信任维护', '["高层信任维护"]', 'SKILL', NULL, '["LI-6WBFYT0V4"]', 'STANDARD', 'SK123723', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123892 灯光专利与论文输出 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 会所服务员（职位码: JC-WGHT78F8X）| 2026-11-29 | 编码区间 SK123902~SK123921 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000018] 娱乐场所管理条例 国务院令第458号(2016修订) | 国务院 | https://zwgk.mct.gov.cn/zfxxgkml/zcfg/xzfg/202012/t20201214_919532.html [992000020] 公共场所卫生管理条例 | 国务院 | https://flk.npc.gov.cn | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123902', '会所迎宾与接待礼仪', '["迎宾接待礼仪"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123903', '包房预订与房态管理', '["包房预订房态"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123904', '茶水果盘与出品服务', '["茶水果盘服务"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123905', '酒水推介与开瓶服务', '["酒水推介开瓶"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123906', '房内设备使用讲解', '["房内设备讲解"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000018]'),
  ('TOL123907', '音控点歌与灯光模式调节', '["点歌灯光调节"]', 'TOOL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000018]'),
  ('SK123908', '客用品补充与房间巡房', '["客用品巡房"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123909', '卫生清洁与杯具消毒', '["清洁杯具消毒"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000020]'),
  ('SK123910', '消费告知与买单协助', '["消费买单协助"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123911', '醉酒客人与安全提醒', '["醉酒安全提醒"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000018]'),
  ('SK123912', '未成年人禁入核查', '["未成年人禁入"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000018]'),
  ('SK123913', '顾客遗留物品登记归还', '["遗留登记归还"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('EXP123914', '有会所或KTV服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["会所服务一年以上","服务话术达标"]}', '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123915', '包房卫生轮转与备品申领', '["包房备品申领"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123916', '客诉首响与升级转达', '["客诉升级转达"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123917', '消防通道与应急疏散常识', '["消防疏散常识"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000018]'),
  ('SK123918', '夜场高峰与翻房节奏', '["高峰翻房节奏"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'LLM_GEN', 'SK123724', 3, 2, NULL),
  ('SK123919', '会员维护与熟客偏好', '["会员熟客偏好"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123920', '噪音时段与营业规范配合', '["营业规范配合"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000018]'),
  ('SK123921', '交接班房费与物品核对', '["房费物品核对"]', 'SKILL', NULL, '["JC-WGHT78F8X"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]');
COMMIT;
-- [REVIEW] SK123918 夜场高峰与翻房节奏 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 活动管家（职位码: JC-1T79FBQPFU）| 2026-11-29 | 编码区间 SK123922~SK123941 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000018] 娱乐场所管理条例 国务院令第458号(2016修订) | 国务院 | https://zwgk.mct.gov.cn/zfxxgkml/zcfg/xzfg/202012/t20201214_919532.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123922', '活动需求确认与清单管理', '["需求清单管理"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123923', '活动场地与档期协调', '["场地档期协调"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123924', '活动物资与设备调度', '["物资设备调度"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123925', '供应商联络与到场管理', '["供应商到场管理"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123926', '活动当天流程跟进', '["当天流程跟进"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123927', '宾客接待与动线引导', '["宾客动线引导"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123928', '活动安全与应急常识', '["活动应急常识"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000018]'),
  ('SK123929', '活动收尾与物资清点归还', '["收尾清点归还"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('EXP123930', '有活动管家经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["活动管家一年以上","百人以上活动经验"]}', '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123931', '客户预算与费用提醒', '["预算费用提醒"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123932', '社群通知与出席确认', '["社群出席确认"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123933', '餐饮茶歇与场地衔接', '["茶歇场地衔接"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123934', '儿童与老人宾客照看安排', '["儿童老人照看"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123935', '活动摄影摄像协调', '["摄影摄像协调"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123936', '活动复盘与客户回访', '["活动复盘回访"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123937', '临时加项与费用确认', '["临时加项确认"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123938', '会员权益与生日会执行', '["生日会执行"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000003]'),
  ('SK123939', '噪音与物业报备配合', '["物业报备配合"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000018]'),
  ('SK123940', '应急医药与安全点检查', '["医药安全点检"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'STANDARD', 'SK123724', 3, 2, '[992000018]'),
  ('SK123941', '多活动并行时间管理', '["多活动时间管理"]', 'SKILL', NULL, '["JC-1T79FBQPFU"]', 'LLM_GEN', 'SK123724', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK123941 多活动并行时间管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 活动策划师（职位码: LI-27TSRJ6K2Z）| 2026-11-29 | 编码区间 SK123942~SK123959 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000018] 娱乐场所管理条例 国务院令第458号(2016修订) | 国务院 | https://zwgk.mct.gov.cn/zfxxgkml/zcfg/xzfg/202012/t20201214_919532.html | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123942', '活动策划方案与创意提报', '["策划创意提报"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123943', '活动预算编制与报价', '["预算编制报价"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123944', '活动流程设计与执行手册', '["流程执行手册"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123945', '活动招商与赞助方案', '["招商赞助方案"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123946', '场地勘测与供应商比价', '["勘测供应商比价"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123947', '活动宣传与传播排期', '["宣传传播排期"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123948', '现场执行总控与调度', '["现场总控调度"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123949', '活动安全预案与报批', '["安全预案报批"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000018]'),
  ('SK123950', '活动效果评估与复盘', '["效果评估复盘"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('EXP123951', '有活动策划经验与案例', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["活动策划两年以上","有代表案例"]}', '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123952', '互动环节与物料创意', '["互动物料创意"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123953', '嘉宾邀约与接待规格', '["嘉宾邀约接待"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123954', '活动数据与传播效果分析', '["传播数据分析"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123955', '应急天气与备选方案', '["天气备选方案"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123956', '供应商合同与结算管理', '["供应商结算管理"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123957', '社群预热与报名管理', '["社群报名管理"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123958', '活动成本控制与核算', '["成本控制核算"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123959', '年度活动日历规划', '["年度活动日历"]', 'SKILL', NULL, '["LI-27TSRJ6K2Z"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]');
COMMIT;
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 职位 会议策划与制作人（职位码: LI-RO582GQWY）| 2026-11-29 | 编码区间 SK123960~SK123979 | 来源清单 [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000019] 营业性演出管理条例 | 国务院 | https://flk.npc.gov.cn [992000018] 娱乐场所管理条例 国务院令第458号(2016修订) | 国务院 | https://zwgk.mct.gov.cn/zfxxgkml/zcfg/xzfg/202012/t20201214_919532.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123960', '会议目标与议程设计', '["会议议程设计"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123961', '会场选址与踩点评估', '["会场选址踩点"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123962', '会议预算与成本控制', '["会议预算控制"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123963', '嘉宾邀请与行程安排', '["嘉宾行程安排"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123964', '会议物料与主视觉设计', '["物料主视觉设计"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123965', '会场搭建与AV设备统筹', '["AV设备统筹"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000019]'),
  ('SK123966', '会议签到与接待动线', '["签到接待动线"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123967', '同声传译与多语言支持', '["同传支持"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123968', '直播推流与线上会务', '["直播线上会务"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123969', '会议安全与应急预案', '["会议安全预案"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000018]'),
  ('EXP123970', '有会议策划制作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["会议策划两年以上","千人级会议经验"]}', '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123971', '演讲嘉宾管理与彩排', '["嘉宾管理彩排"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123972', '会议纪要与成果输出', '["纪要成果输出"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123973', '供应商合同与结算', '["供应商合同结算"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123974', '茶歇用餐与住宿统筹', '["茶歇住宿统筹"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123975', '会场突发与医疗应急', '["会场医疗应急"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000018]'),
  ('SK123976', '会后复盘与客户汇报', '["会后客户汇报"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123977', '会展政策与报批流程', '["会展报批流程"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000018]'),
  ('TOL123978', '虚拟会议平台操作', '["虚拟会议平台"]', 'TOOL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]'),
  ('SK123979', '会议品牌与年度系列规划', '["会议品牌规划"]', 'SKILL', NULL, '["LI-RO582GQWY"]', 'STANDARD', 'SK123725', 3, 2, '[992000003]');
COMMIT;

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100013] BOSS-031 休闲·娱乐 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-031_休闲·娱乐.sql
-- BATCH: 行业 BOSS-031 休闲·娱乐 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420190~EXP420202 | 来源清单 [998100013] | 覆盖: 13条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420190', '数字放映设备操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作 2 种以上数字放映设备并处理常见故障"}', '["LI-Q6PXEWJLA"]', 'MINED', 'SK123721', 3, 2, '[998100013]'),
  ('EXP420191', '场馆巡场管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责场馆巡场与突发处置 6 个月以上"}', '["JO-VFX70VDM2"]', 'MINED', 'SK123721', 3, 2, '[998100013]'),
  ('EXP420192', '彩排走场调度经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 20 场以上彩排走场的现场调度"}', '["LI-1RXSNNXX1K"]', 'MINED', 'SK123722', 3, 2, '[998100013]'),
  ('EXP420193', '演出预算控制经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 5 个以上演出项目预算并控制在目标内"}', '["LI-1AB48FCZ04"]', 'MINED', 'SK123722', 3, 2, '[998100013]'),
  ('EXP420194', '舞台灯光编程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 30 场以上舞台灯光控台编程"}', '["LI-5ZFA6JHKF"]', 'MINED', 'SK123723', 3, 2, '[998100013]'),
  ('EXP420195', '灯光团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 10 人以上灯光团队完成 20 场以上演出"}', '["LI-CCR8453OJ"]', 'MINED', 'SK123723', 3, 2, '[998100013]'),
  ('EXP420196', '演出灯光设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 20 台以上演出的灯光设计方案"}', '["LI-2RL4LHLKVG"]', 'MINED', 'SK123723', 3, 2, '[998100013]'),
  ('EXP420197', '灯光方案评审经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 10 个以上灯光方案的评审与优化"}', '["LI-2H6F52R4EF"]', 'MINED', 'SK123723', 3, 2, '[998100013]'),
  ('EXP420198', '大型晚会灯光执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行 5 台以上大型晚会的灯光现场执行"}', '["LI-6WBFYT0V4"]', 'MINED', 'SK123723', 3, 2, '[998100013]'),
  ('EXP420199', '会所宾客接待经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"累计接待会所宾客 1000 人次以上无投诉"}', '["JC-WGHT78F8X"]', 'MINED', 'SK123724', 3, 2, '[998100013]'),
  ('EXP420200', '活动现场管家服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"驻场服务 30 场以上活动的管家式服务"}', '["JC-1T79FBQPFU"]', 'MINED', 'SK123724', 3, 2, '[998100013]'),
  ('EXP420201', '商业活动落地执行经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"落地执行 30 场以上商业活动的现场执行"}', '["LI-27TSRJ6K2Z"]', 'MINED', 'SK123725', 3, 2, '[998100013]'),
  ('EXP420202', '年会全案制作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导 10 场以上企业年会的全案策划制作"}', '["LI-RO582GQWY"]', 'MINED', 'SK123725', 3, 2, '[998100013]');
COMMIT;
-- [REVIEW] EXP420190 数字放映设备操作经验 待人工复核
-- [REVIEW] EXP420191 场馆巡场管理经验 待人工复核
-- [REVIEW] EXP420192 彩排走场调度经验 待人工复核
-- [REVIEW] EXP420193 演出预算控制经验 待人工复核
-- [REVIEW] EXP420194 舞台灯光编程经验 待人工复核
-- [REVIEW] EXP420195 灯光团队管理经验 待人工复核
-- [REVIEW] EXP420196 演出灯光设计经验 待人工复核
-- [REVIEW] EXP420197 灯光方案评审经验 待人工复核
-- [REVIEW] EXP420198 大型晚会灯光执行经验 待人工复核
-- [REVIEW] EXP420199 会所宾客接待经验 待人工复核
-- [REVIEW] EXP420200 活动现场管家服务经验 待人工复核
-- [REVIEW] EXP420201 商业活动落地执行经验 待人工复核
-- [REVIEW] EXP420202 年会全案制作经验 待人工复核
