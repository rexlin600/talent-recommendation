-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-038 回收·维修 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK123177~SK123183 | 来源清单 [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf | 覆盖: 行业根+6个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123177', '回收·维修技能域', '["回收维修技能树"]', 'SKILL', NULL, '["LI-18IVX1ZUKK","JC-2NJH98VNEM","LI-1NYP2W9D6S"]', 'STANDARD', NULL, 1, 2, '[992000012]'),
  ('SK123178', '家电与电子产品维修', '[]', 'SKILL', NULL, '["LI-18IVX1ZUKK","JC-2NJH98VNEM"]', 'STANDARD', 'SK123177', 2, 2, '[992000012]'),
  ('SK123179', '电脑与数码维修', '[]', 'SKILL', NULL, '["LI-1NYP2W9D6S","LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123177', 2, 2, '[992000012]'),
  ('SK123180', '综合维修技术', '[]', 'SKILL', NULL, '["LI-NZUH25ZKW","JB-IVSVP01P","IN-2KX3FRV5WM"]', 'STANDARD', 'SK123177', 2, 2, '[992000012]'),
  ('SK123181', '建筑与设施维修', '[]', 'SKILL', NULL, '["LI-2DO1TJQRJB","JC-159RTPXKDO"]', 'STANDARD', 'SK123177', 2, 2, '[992000012]'),
  ('SK123182', '维修服务接待', '[]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123177', 2, 2, '[992000012]'),
  ('SK123183', '资源回收', '[]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123177', 2, 2, '[992000012]');
COMMIT;
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 电子设备维修工（职位码: LI-18IVX1ZUKK）| 2026-11-29 | 编码区间 TOL123184~SK123202 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL123184', '万用表与示波器检测', '["万用表示波检测"]', 'TOOL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('MED123185', '电路板焊接与换件', '["电路板焊接换件"]', 'METHOD', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123186', '电源板与主板故障判断', '["电源主板判断"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123187', '拆装与整机装配规范', '["拆装装配规范"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123188', '维修工单与故障描述', '["维修工单记录"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123189', '维修报价与配件费用', '["维修报价配件"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123190', '维修后测试与老化验证', '["维修测试老化"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123191', '返修率控制与质量回访', '["返修率回访"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123192', '静电防护与工作台规范', '["静电防护规范"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123193', '元器件采购与真伪鉴别', '["元器件真伪鉴别"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'LLM_GEN', 'SK123178', 3, 2, NULL),
  ('EXP123194', '有电子维修经验与资质', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["电子维修两年以上","持电工或维修证"]}', '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123195', '维修工具与耗材管理', '["工具耗材管理"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123196', '客户沟通与修后须知', '["修后须知沟通"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123197', '上门维修与现场作业安全', '["上门作业安全"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123198', '废弃元件与旧件处置', '["旧件处置"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000014]'),
  ('SK123199', '维修档案与保修凭证', '["保修凭证档案"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123200', '疑难故障分析与研究', '["疑难故障分析"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123201', '维修车间5S与安全用电', '["车间安全用电"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123202', '明码标价与先议价后维修', '["明码标价议价"]', 'SKILL', NULL, '["LI-18IVX1ZUKK"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]');
COMMIT;
-- [REVIEW] SK123193 元器件采购与真伪鉴别 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 产品维修技术员（职位码: JC-2NJH98VNEM）| 2026-11-29 | 编码区间 SK123203~SK123220 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123203', '产品故障复现与诊断', '["故障复现诊断"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123204', '拆机与装配记录', '["拆机装配记录"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123205', '固件升级与软件调试', '["固件升级调试"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123206', '配件更换与适配验证', '["配件更换验证"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123207', '维修数据统计与月报', '["维修数据月报"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'LLM_GEN', 'SK123178', 3, 2, NULL),
  ('SK123208', '与研发的质量反馈', '["质量反馈研发"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'LLM_GEN', 'SK123178', 3, 2, NULL),
  ('SK123209', '维修工艺文件执行', '["工艺文件执行"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123210', '客退品分析与分类', '["客退品分析"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('EXP123211', '有产品维修技术员经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["维修技术员一年以上","一次修复率达标"]}', '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123212', '防静电手环与接地检查', '["防静电接地检查"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123213', '维修间物料定置管理', '["物料定置管理"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123214', '维修看板与进度更新', '["维修看板进度"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'LLM_GEN', 'SK123178', 3, 2, NULL),
  ('SK123215', '客户催修与进度答复', '["催修进度答复"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123216', '维修耗材与辅料申领', '["耗材辅料申领"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123217', '试机与客户当面验收', '["当面试机验收"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123218', '包装与运输防护', '["包装运输防护"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000012]'),
  ('SK123219', '安全操作与工伤预防', '["安全工伤预防"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]'),
  ('SK123220', '维修知识库与案例沉淀', '["知识库案例沉淀"]', 'SKILL', NULL, '["JC-2NJH98VNEM"]', 'STANDARD', 'SK123178', 3, 2, '[992000013]');
COMMIT;
-- [REVIEW] SK123207 维修数据统计与月报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123208 与研发的质量反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123214 维修看板与进度更新 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 电脑维修专家（职位码: LI-1NYP2W9D6S）| 2026-11-29 | 编码区间 MED123221~SK123240 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED123221', '主板级维修与芯片级焊接', '["芯片级焊接维修"]', 'METHOD', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123222', '硬盘数据恢复', '[]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123223', '系统重装与数据迁移', '["系统重装迁移"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123224', '笔记本拆机与换屏换轴', '["换屏换轴维修"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123225', '台式机装配与升级配置', '["装配升级配置"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123226', '网络故障与路由调试', '["网络路由调试"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123227', '除尘清灰与散热改造', '["除尘散热改造"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123228', '电脑维修报价与配件渠道', '["维修报价渠道"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123229', '企业客户批量维护协议', '["企业维护协议"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123230', '数据安全与客户隐私保护', '["数据隐私保护"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('EXP123231', '有电脑维修专家经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["电脑维修三年以上","芯片级维修案例"]}', '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('TOL123232', '维修工单系统使用', '["工单系统使用"]', 'TOOL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123233', '外设打印机复印机维修', '["外设打印维修"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123234', '装机方案与客户预算', '["装机方案预算"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123235', '二手电脑检测与估价', '["二手电脑估价"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000014]'),
  ('SK123236', '上门服务与远程协助', '["上门远程协助"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123237', '维修争议与数据丢失防范', '["数据丢失防范"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123238', '新旧配件明示与告知', '["新旧配件告知"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123239', '保修期限与保修凭证', '["保修期限凭证"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123240', '维修技术文档与教程沉淀', '["技术文档沉淀"]', 'SKILL', NULL, '["LI-1NYP2W9D6S"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]');
COMMIT;
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 电脑维修技术员（职位码: LI-1XKYYSDMFZ）| 2026-11-29 | 编码区间 SK123241~SK123260 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123241', '硬件诊断卡与最小系统法', '["诊断最小系统法"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123242', '内存硬盘与电源替换测试', '["替换测试"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123243', '系统安装与驱动配置', '["系统驱动配置"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123244', '病毒查杀与系统优化', '["病毒查杀优化"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123245', '外设连接与驱动安装', '["外设驱动安装"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123246', '维修接单与故障登记', '["接单故障登记"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123247', '客户取机通知与交付', '["取机通知交付"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123248', '维修台卫生与工具归位', '["维修台卫生归位"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'LLM_GEN', 'SK123179', 3, 2, NULL),
  ('SK123249', '配件库存与防静电袋管理', '["配件库存管理"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('EXP123250', '有电脑维修技术员经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["电脑维修员一年以上","常见故障独立处理"]}', '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123251', '显示器与屏幕检测', '["显示器屏幕检测"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123252', '打印机卡纸与硒鼓更换', '["打印机硒鼓更换"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123253', '客户数据备份提醒', '["数据备份提醒"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123254', '二手配件与新件区分标签', '["新旧件标签"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123255', '上门取送机与包装', '["上门取送包装"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123256', '维修进度看板更新', '["维修看板更新"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'LLM_GEN', 'SK123179', 3, 2, NULL),
  ('SK123257', '学习新平台与硬件资讯', '["新平台学习"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]'),
  ('SK123258', '夜间值守与紧急抢修', '["夜间紧急抢修"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'LLM_GEN', 'SK123179', 3, 2, NULL),
  ('SK123259', '维修费用预估与确认', '["费用预估确认"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000012]'),
  ('SK123260', '设备除尘与保养建议', '["除尘保养建议"]', 'SKILL', NULL, '["LI-1XKYYSDMFZ"]', 'STANDARD', 'SK123179', 3, 2, '[992000013]');
COMMIT;
-- [REVIEW] SK123248 维修台卫生与工具归位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123256 维修进度看板更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123258 夜间值守与紧急抢修 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 维修工程师（职位码: LI-NZUH25ZKW）| 2026-11-29 | 编码区间 SK123261~SK123280 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123261', '复杂故障诊断与排故方案', '["复杂故障排故"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123262', '维修工艺与标准制定', '["维修工艺制定"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123263', '维修质量检验与放行', '["质量检验放行"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123264', '维修技术培训与带徒', '["技术培训带徒"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('TOL123265', '维修设备与仪器选型', '["设备仪器选型"]', 'TOOL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123266', '备件计划与安全库存', '["备件安全库存"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123267', '维修成本与工时核算', '["成本工时核算"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123268', '跨班组维修协调', '["跨班组协调"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'LLM_GEN', 'SK123180', 3, 2, NULL),
  ('SK123269', '疑难件与厂家技术对接', '["厂家技术对接"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('EXP123270', '有维修工程师经验与职称', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["维修工程师三年以上","有职称或认证"]}', '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123271', '设备巡检与预防性维护计划', '["预防性维护计划"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123272', '维修文档与图纸管理', '["文档图纸管理"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123273', '维修投诉技术鉴定', '["投诉技术鉴定"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123274', '安全生产与特种作业证管理', '["特种作业证管理"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123275', '大修项目与工期管理', '["大修工期管理"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123276', '维修数据与KPI分析', '["维修KPI分析"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'LLM_GEN', 'SK123180', 3, 2, NULL),
  ('SK123277', '新品导入与维修性评估', '["维修性评估"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123278', '绿色维修与废料分类', '["绿色维修废料分类"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000014]'),
  ('SK123279', '客户技术方案与报价评审', '["方案报价评审"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123280', '值班待命与应急处置', '["值班应急处置"]', 'SKILL', NULL, '["LI-NZUH25ZKW"]', 'LLM_GEN', 'SK123180', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK123268 跨班组维修协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123276 维修数据与KPI分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123280 值班待命与应急处置 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 维修工（职位码: JB-IVSVP01P）| 2026-11-29 | 编码区间 SK123281~SK123299 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123281', '常见故障判断与初步排查', '["常见故障排查"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('TOL123282', '手工工具与电动工具使用', '["工具电动工具使用"]', 'TOOL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123283', '润滑紧固与更换易损件', '["润滑紧固换件"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123284', '维修记录与完工确认', '["维修完工确认"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123285', '维修现场清理与还原', '["现场清理还原"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123286', '报修响应与工单流转', '["报响工单流转"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123287', '维修材料领用登记', '["材料领用登记"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123288', '高空与有限空间作业安全', '["高空有限空间安全"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('EXP123289', '有综合维修工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["维修工两年以上","多工种经验"]}', '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123290', '管道疏通与阀门更换', '["管道阀门更换"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123291', '门窗五金与锁具维修', '["门窗锁具维修"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123292', '灯具插座与开关更换', '["灯具插座更换"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123293', '油漆墙面小修补', '["油漆墙面修补"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123294', '水泵与水箱简单维护', '["水泵水箱维护"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123295', '防护用品与劳保穿戴', '["劳保用品穿戴"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123296', '业主沟通与文明施工', '["文明施工沟通"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123297', '夜间应急维修值班', '["夜间应急值班"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'LLM_GEN', 'SK123180', 3, 2, NULL),
  ('SK123298', '维修后使用指导', '[]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123299', '废旧物料回收上交', '["废旧物料上交"]', 'SKILL', NULL, '["JB-IVSVP01P"]', 'STANDARD', 'SK123180', 3, 2, '[992000014]');
COMMIT;
-- [REVIEW] SK123297 夜间应急维修值班 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 维修、维护与安装（职位码: IN-2KX3FRV5WM）| 2026-11-29 | 编码区间 SK123300~SK123319 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123300', '设备安装调试与验收', '["安装调试验收"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123301', '按图施工与安装规范', '["按图施工规范"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123302', '定期巡检与保养计划执行', '["巡检保养执行"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123303', '故障应急抢修', '[]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123304', '客户现场服务礼仪', '["现场服务礼仪"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123305', '安装工具与辅材管理', '["安装辅材管理"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123306', '安装验收单与客户签字', '["验收单签字"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('EXP123307', '有安装维修维护复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["安装维修两年以上","多设备类型经验"]}', '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123308', '家电安装与移机', '["家电安装移机"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123309', '弱电与网络布线安装', '["弱电网络布线"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123310', '维修配件真伪与质量把关', '["配件质量把关"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123311', '作业安全交底与防护', '["安全交底防护"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123312', '多客户排程与路线优化', '["排程路线优化"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123313', '客户培训与使用讲解', '["客户培训讲解"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123314', '旧设备拆除与回收交接收', '["旧设备回收交接"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000014]'),
  ('TOL123315', '工单系统与完工照片', '["工单完工照片"]', 'TOOL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123316', '夜班与周末值班轮换', '["夜班周末值班"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'LLM_GEN', 'SK123180', 3, 2, NULL),
  ('SK123317', '维修耗材报价与结算', '["耗材报价结算"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123318', '服务质量回访与差评整改', '["回访差评整改"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123319', '个人防护与职业健康', '["职业健康防护"]', 'SKILL', NULL, '["IN-2KX3FRV5WM"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]');
COMMIT;
-- [REVIEW] SK123316 夜班与周末值班轮换 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 建筑设施维修人员（职位码: LI-2DO1TJQRJB）| 2026-11-29 | 编码区间 SK123320~SK123339 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123320', '给排水管道检修与堵漏', '["给排水检修堵漏"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123321', '电路照明与配电箱维护', '["电路配电维护"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('TOL123322', '门禁道闸与监控小修', '["门禁监控小修"]', 'TOOL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123323', '屋面防水与渗漏排查', '["屋面防水排查"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123324', '电梯配合与困人应急', '["电梯困人应急"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123325', '公共区域设施巡检', '["公共设施巡检"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123326', '维修材料与备件台账', '["材料备件台账"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000012]'),
  ('SK123327', '维修工单与业主签字', '["工单业主签字"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000012]'),
  ('SK123328', '季节性设施检查与防护', '["季节设施检查"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('EXP123329', '有建筑设施维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["设施维修两年以上","水电机电复合"]}', '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123330', '消防设施月检配合', '["消防月检配合"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123331', '二次供水与水箱清洗配合', '["水箱清洗配合"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123332', '高空作业证与外窗作业', '["高空外窗作业"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123333', '维修外包单位监督', '["外包维修监督"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000012]'),
  ('TOL123334', '应急发电与切换操作', '["应急发电切换"]', 'TOOL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123335', '装修验收与水电交底', '["装修水电交底"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123336', '工具与梯具安全检查', '["梯具安全检查"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123337', '业主报修接待与派单', '["报修接待派单"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000012]'),
  ('SK123338', '维修回访与满意度', '["维修回访满意度"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000012]'),
  ('SK123339', '废弃物与旧件清运', '["旧件清运"]', 'SKILL', NULL, '["LI-2DO1TJQRJB"]', 'STANDARD', 'SK123181', 3, 2, '[992000014]');
COMMIT;
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 综合维修技工（职位码: JC-RY847QV63）| 2026-11-29 | 编码区间 SK123340~SK123358 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123340', '水电木瓦油综合维修', '["水电木瓦油维修"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123341', '空调移机加氟清洗', '["空调移机加氟"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123342', '热水器与燃气具检查', '["热水器燃气具检查"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123343', '下水疏通与简单改管', '["下水疏通改管"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123344', '维修工单与耗材记录', '["工单耗材记录"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123345', '客户家成品保护', '["成品保护"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('EXP123346', '有综合维修技工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["综合维修两年以上","持低压电工证"]}', '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('TOL123347', '电动工具保养与更换碳刷', '["电动工具保养"]', 'TOOL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123348', '入户服务礼仪与鞋套', '["入户礼仪鞋套"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123349', '配件明码标价与告知', '["配件明码标价"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123350', '维修拍照与完工反馈', '["维修拍照反馈"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123351', '雨季防汛与应急排水', '["防汛应急排水"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123352', '高处作业与登高梯安全', '["登高梯安全"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123353', '旧件与废料分类处理', '["旧件废料分类"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000014]'),
  ('SK123354', '夜间报修应急出动', '["夜间应急出动"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'LLM_GEN', 'SK123180', 3, 2, NULL),
  ('SK123355', '客户培训与安全用能提示', '["安全用能提示"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123356', '备件包与常备耗材', '["备件常备耗材"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123357', '维修质量自检与复验', '["质量自检复验"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123358', '季度设施普查参与', '["季度设施普查"]', 'SKILL', NULL, '["JC-RY847QV63"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]');
COMMIT;
-- [REVIEW] SK123354 夜间报修应急出动 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 工程维修工（职位码: JC-159RTPXKDO）| 2026-11-29 | 编码区间 SK123359~SK123378 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123359', '工程部交接班与巡楼', '["交接班巡楼"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123360', '强电间与配电巡检记录', '["强电配电巡检"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123361', '给排水系统与泵房巡检', '["泵房给排水巡检"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123362', '空调机组与新风维护', '["空调新风维护"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123363', '消防联动测试配合', '[]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123364', '维修工单与能耗记录', '["工单能耗记录"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000012]'),
  ('SK123365', '动火作业与审批流程', '["动火审批流程"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123366', '二次装修水电监管', '["装修水电监管"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('EXP123367', '有工程维修工经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["工程维修两年以上","持有效操作证"]}', '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('TOL123368', '发电机组与UPS巡检', '["发电机UPS巡检"]', 'TOOL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123369', '照明与公共能耗管理', '["照明能耗管理"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123370', '设备房出入与钥匙管理', '["设备房钥匙管理"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123371', '维修外包与监理配合', '["外包监理配合"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000012]'),
  ('SK123372', '应急预案演练参与', '["应急演练参与"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123373', '维修材料出入库登记', '["材料出入库登记"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000012]'),
  ('SK123374', '业主投诉的技术响应', '["投诉技术响应"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000012]'),
  ('SK123375', '设备档案与图纸更新', '["设备档案图纸"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123376', '高空外墙与擦窗机配合', '["擦窗机配合"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000013]'),
  ('SK123377', '报废设备拆除与回收登记', '["报废回收登记"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'STANDARD', 'SK123181', 3, 2, '[992000014]'),
  ('SK123378', '值班室清洁与工装管理', '["值班工装管理"]', 'SKILL', NULL, '["JC-159RTPXKDO"]', 'LLM_GEN', 'SK123181', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK123378 值班室清洁与工装管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 维修服务接待员（职位码: LI-2K3MURIOXM）| 2026-11-29 | 编码区间 SK123379~SK123395 | 来源清单 [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html | 覆盖: 新建17词复用3词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123379', '维修来电接待与故障预判', '["来电故障预判"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123380', '维修取送件与预检登记', '["取送件预检登记"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123381', '维修报价传达与确认', '["报价传达确认"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123382', '维修进度查询与催办', '["进度查询催办"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123383', '取机交付与保修说明', '["取机保修说明"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123384', '维修台账与档案管理', '["维修台账档案"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123385', '客户投诉受理与转办', '["投诉受理转办"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000003]'),
  ('SK123386', '旧机折价与以旧换新咨询', '["以旧换新咨询"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000014]'),
  ('EXP123387', '有维修接待经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["维修接待一年以上","接待零投诉"]}', '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123388', '维修配件价格公示维护', '["配件价格公示"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123389', '客户财物与数据交代', '["财物数据交代"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123390', '维修票据开具与登记', '["维修票据开具"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123391', '门店陈列与物料更新', '["门店物料更新"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'LLM_GEN', 'SK123182', 3, 2, NULL),
  ('SK123392', '收银与定金登记', '["收银定金登记"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000003]'),
  ('SK123393', '维修保险与延保推荐', '["延保推荐"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'STANDARD', 'SK123182', 3, 2, '[992000012]'),
  ('SK123394', '夜间与节假日值守安排', '["节假日值守安排"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'LLM_GEN', 'SK123182', 3, 2, NULL),
  ('SK123395', '店内安全与消防常识', '["店内消防常识"]', 'SKILL', NULL, '["LI-2K3MURIOXM"]', 'LLM_GEN', 'SK123182', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK123391 门店陈列与物料更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123394 夜间与节假日值守安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK123395 店内安全与消防常识 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 [残疾人友好岗位]资源回收管理岗助理（职位码: JC-1BIH8Z0XS6）| 2026-11-29 | 编码区间 SK123396~SK123415 | 来源清单 [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123396', '可回收物分类与计量', '["可回收分类计量"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123397', '回收站点台账与日报', '["站点台账日报"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123398', '回收价格与称重公示', '["回收价格公示"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123399', '旧家电登记与评估', '["旧家电登记评估"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123400', '回收物流与转运协调', '["回收转运协调"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123401', '暂存站点安全与消防', '["暂存站点消防"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123402', '回收数据统计与上报', '["回收数据上报"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123403', '居民宣传与社区回收活动', '["社区回收宣传"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('EXP123404', '有资源回收岗位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["回收岗一年以上","台账准确率达标"]}', '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123405', '危险品与禁收物识别', '["禁收物识别"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('TOL123406', '称重设备校准与维护', '["称重设备维护"]', 'TOOL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123407', '货款结算与票据管理', '["货款票据管理"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123408', '旧衣旧书等品类分拣', '["旧衣旧书分拣"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123409', '废旧电池与电子废弃物专项', '["电子废弃物专项"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123410', '回收企业资质与合规告知', '["资质合规告知"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123411', '场地卫生与堆码整齐', '["场地堆码整齐"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123412', '投诉与纠纷初步调解', '["纠纷初步调解"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000003]'),
  ('SK123413', '回收积分与返现活动执行', '["积分返现执行"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000003]'),
  ('SK123414', '夜间与雨天场地防护', '["雨天场地防护"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000014]'),
  ('SK123415', '无障碍与助残服务配合', '["助残服务配合"]', 'SKILL', NULL, '["JC-1BIH8Z0XS6"]', 'STANDARD', 'SK123183', 3, 2, '[992000003]');
COMMIT;
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 服务维修工（职位码: JC-1AEUBB3P75）| 2026-11-29 | 编码区间 SK123416~SK123434 | 来源清单 [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf [992000014] 再生资源回收管理办法(2019修正) | 商务部等 | https://www.waizi.org.cn/doc/87851.html [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000003] 消费者权益保护法实施条例 国务院令第778号 | 国务院 | http://www.gov.cn/zhengce/content/202403/content_6940158.htm | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123416', '上门预约与时间窗管理', '["上门时间窗管理"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123417', '入户亮证与鞋套规范', '["入户亮证鞋套"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123418', '上门工具包与备件准备', '["工具包备件准备"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123419', '现场维修收费与开单', '["现场收费开单"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123420', '旧件展示与回收告知', '["旧件回收告知"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000014]'),
  ('SK123421', '安全用电与试机交付', '["安全试机交付"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123422', '家电安装与移机服务', '["安装移机服务"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123423', '平台派单与路线安排', '["平台派单路线"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123424', '维修照片上传与完工反馈', '["照片完工反馈"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123425', '客户讲解与保养提示', '["客户保养提示"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123426', '收费争议现场解释', '["收费争议解释"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000003]'),
  ('EXP123427', '有上门维修服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["上门维修一年以上","平台好评达标"]}', '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123428', '安装辅材与加长管收费告知', '["辅材收费告知"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123429', '雨雪天上门安全防护', '["雨雪上门防护"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123430', '高层作业与窗边安全', '["窗边作业安全"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123431', '维修工具损耗与领用', '["工具损耗领用"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123432', '客户爽约与改约处理', '["爽约改约处理"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123433', '夜间紧急上门响应', '["夜间上门响应"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123434', '个人健康与上岗体检', '["上岗体检"]', 'SKILL', NULL, '["JC-1AEUBB3P75"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]');
COMMIT;
-- BATCH: 行业 BOSS-038 回收·维修 × 职位 维修技师（职位码: JC-Y9VRBHK66）| 2026-11-29 | 编码区间 SK123435~SK123453 | 来源清单 [992000013] 家用电器产品维修工国家职业技能标准(2020年版) 人社厅发[2020]113号 | 人社部办公厅 | https://www.waizi.org.cn/bz/101651.html [992000012] 家电维修服务业管理办法 商务部令2012年第7号 | 商务部 | https://www.mofcom.gov.cn/dl/file/20211203231180.pdf | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK123435', '高难度维修件攻关', '["高难度件攻关"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123436', '维修班组管理与排产', '["班组管理排产"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123437', '青年技工带徒与晋级', '["带徒晋级"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123438', '维修工艺卡编制执行', '["工艺卡编制"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123439', '返修件分析与纠正措施', '["返修分析纠正"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123440', '设备点检与润滑管理', '["点检润滑管理"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123441', '备件消耗与定额管理', '["备件定额管理"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('TOL123442', '计量器具与仪表校验', '["计量器具校验"]', 'TOOL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123443', '技能比武与练兵组织', '["技能比武组织"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123444', '维修质量抽检与放行', '["质量抽检放行"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('EXP123445', '有维修技师资格与班组经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["技师资格","班组管理两年以上"]}', '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123446', '精益改善与合理化建议', '["精益改善建议"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123447', '应急处置与抢修指挥', '["抢修指挥"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123448', '设备台账与履历管理', '["设备台账履历"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123449', '维修能耗与成本分析', '["能耗成本分析"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123450', '外协维修与验收把关', '["外协验收把关"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000012]'),
  ('SK123451', '安全生产与隐患排查', '["隐患排查治理"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]'),
  ('SK123452', '班组交接班与生产衔接', '["交接班衔接"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'LLM_GEN', 'SK123180', 3, 2, NULL),
  ('SK123453', '新技术新工艺学习导入', '["新技术导入"]', 'SKILL', NULL, '["JC-Y9VRBHK66"]', 'STANDARD', 'SK123180', 3, 2, '[992000013]');
COMMIT;
-- [REVIEW] SK123452 班组交接班与生产衔接 | LLM_GEN 待人工补充来源
-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100020] BOSS-038 回收·维修 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-038_回收·维修.sql
-- BATCH: 行业 BOSS-038 回收·维修 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420290~EXP420303 | 来源清单 [998100020] | 覆盖: 14条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420290', '电路板元件级维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 500 块以上电路板的元件级维修"}', '["LI-18IVX1ZUKK"]', 'MINED', 'SK123178', 3, 2, '[998100020]'),
  ('EXP420291', '小家电故障诊断经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立诊断 1000 台以上小家电故障"}', '["JC-2NJH98VNEM"]', 'MINED', 'SK123178', 3, 2, '[998100020]'),
  ('EXP420292', '笔记本主板维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 300 块以上笔记本主板维修"}', '["LI-1NYP2W9D6S"]', 'MINED', 'SK123179', 3, 2, '[998100020]'),
  ('EXP420293', '手机换屏维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 1000 台以上手机换屏维修"}', '["LI-1XKYYSDMFZ"]', 'MINED', 'SK123179', 3, 2, '[998100020]'),
  ('EXP420294', '设备预防性维护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"编制并执行 20 台以上设备预防性维护计划"}', '["LI-NZUH25ZKW"]', 'MINED', 'SK123180', 3, 2, '[998100020]'),
  ('EXP420295', '水电维修入户经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 500 单以上入户水电维修"}', '["JB-IVSVP01P"]', 'MINED', 'SK123180', 3, 2, '[998100020]'),
  ('EXP420296', '空调移机安装经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 200 台以上空调移机与安装"}', '["IN-2KX3FRV5WM"]', 'MINED', 'SK123180', 3, 2, '[998100020]'),
  ('EXP420297', '卫浴管道疏通经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 300 单以上卫浴管道疏通与修复"}', '["LI-2DO1TJQRJB"]', 'MINED', 'SK123181', 3, 2, '[998100020]'),
  ('EXP420298', '门窗五金维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 500 处以上门窗五金维修更换"}', '["JC-RY847QV63"]', 'MINED', 'SK123180', 3, 2, '[998100020]'),
  ('EXP420299', '消防管线维修经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 50 处以上消防管线维修并通过验收"}', '["JC-159RTPXKDO"]', 'MINED', 'SK123181', 3, 2, '[998100020]'),
  ('EXP420300', '维修工单派单经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"日均派单 30 单以上且准时率达标"}', '["LI-2K3MURIOXM"]', 'MINED', 'SK123182', 3, 2, '[998100020]'),
  ('EXP420301', '二手家电回收评估经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"评估 500 台以上二手家电并定价回收"}', '["JC-1BIH8Z0XS6"]', 'MINED', 'SK123183', 3, 2, '[998100020]'),
  ('EXP420302', '家电上门检测报价经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 800 单以上上门检测与报价"}', '["JC-1AEUBB3P75"]', 'MINED', 'SK123180', 3, 2, '[998100020]'),
  ('EXP420303', '维修班组派工管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理 10 人以上维修班组派工 1 年以上"}', '["JC-Y9VRBHK66"]', 'MINED', 'SK123180', 3, 2, '[998100020]');
COMMIT;
-- [REVIEW] EXP420290 电路板元件级维修经验 待人工复核
-- [REVIEW] EXP420291 小家电故障诊断经验 待人工复核
-- [REVIEW] EXP420292 笔记本主板维修经验 待人工复核
-- [REVIEW] EXP420293 手机换屏维修经验 待人工复核
-- [REVIEW] EXP420294 设备预防性维护经验 待人工复核
-- [REVIEW] EXP420295 水电维修入户经验 待人工复核
-- [REVIEW] EXP420296 空调移机安装经验 待人工复核
-- [REVIEW] EXP420297 卫浴管道疏通经验 待人工复核
-- [REVIEW] EXP420298 门窗五金维修经验 待人工复核
-- [REVIEW] EXP420299 消防管线维修经验 待人工复核
-- [REVIEW] EXP420300 维修工单派单经验 待人工复核
-- [REVIEW] EXP420301 二手家电回收评估经验 待人工复核
-- [REVIEW] EXP420302 家电上门检测报价经验 待人工复核
-- [REVIEW] EXP420303 维修班组派工管理经验 待人工复核
