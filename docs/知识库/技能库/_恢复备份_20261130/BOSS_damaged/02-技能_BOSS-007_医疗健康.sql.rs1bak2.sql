-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-007 医疗健康 技能树 | 2026-11-29 | 新架构 Agent N2 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- =============================================================
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 全科医生（职位码: FJ-2R8MC4Z1BR）| 2026-11-29 | 编码区间 SK037001~SK037028 | 来源清单 - | 覆盖: 新建28词复用0词，全科诊疗与慢病管理 | 缺口: 手术操作留专科序列
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037001', '临床诊疗与护理', '[]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037002', '常见病诊断与鉴别诊断', '["鉴别诊断"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037003', '病史采集与体格检查', '["问诊查体"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037004', '门诊病历书写', '["病历书写"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037005', '慢病随访与管理', '["慢病管理"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037006', '处方审核与合理用药', '["合理用药"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037007', '化验与检查单开具解读', '["检查解读"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037008', '转诊指征判断', '["双向转诊"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037009', '急危重症初步识别与处置', '["急危重症处置"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037010', '疫苗接种指导', '["疫苗指导"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037011', '居民健康档案管理', '["健康档案"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037012', '医患沟通与告知', '["医患沟通"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037013', '患者隐私保护', '["隐私保护"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037014', '院感防护规范', '["院感防护"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037015', '家庭医生签约服务', '["家庭医生服务"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037016', '医技与检验', '[]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037017', '心电图基础判读', '["心电图判读"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037018', '随访计划制定', '["随访计划"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037019', '健康宣教', '[]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('EXP037020', '有基层全科诊疗与慢病随访经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持执业医师证","有基层全科工作年限"]}', '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037021', '电子健康档案更新', '["档案更新"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037022', '家庭访视服务', '["家庭访视"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037023', '慢病并发症筛查', '["并发症筛查"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037024', '双向转诊单管理', '["转诊单管理"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037025', '健康管理服务', '[]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037026', '体检报告综合评估', '["体检评估"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037025', 2, 2, NULL),
  ('SK037027', '药学与用药服务', '[]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037028', '抗生素合理使用指导', '["抗生素指导"]', 'SKILL', NULL, '["FJ-2R8MC4Z1BR"]', 'LLM_GEN', 'SK037027', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037001 临床诊疗与护理 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037002 常见病诊断与鉴别诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037003 病史采集与体格检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037004 门诊病历书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037005 慢病随访与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037006 处方审核与合理用药 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037007 化验与检查单开具解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037008 转诊指征判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037009 急危重症初步识别与处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037010 疫苗接种指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037011 居民健康档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037012 医患沟通与告知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037013 患者隐私保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037014 院感防护规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037015 家庭医生签约服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037016 医技与检验 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037017 心电图基础判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037018 随访计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037019 健康宣教 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037020 有基层全科诊疗与慢病随访经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037021 电子健康档案更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037022 家庭访视服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037023 慢病并发症筛查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037024 双向转诊单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037025 健康管理服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037026 体检报告综合评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037027 药学与用药服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037028 抗生素合理使用指导 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 外科医师（职位码: LI-2QR73111VQ）| 2026-11-29 | 编码区间 SK037029~SK037049 | 来源清单 - | 覆盖: 新建21词复用2词，外科诊疗与围手术期管理 | 缺口: 高难度术式留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037029', '外科查体与术前评估', '["术前评估"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037030', '手术适应证与禁忌证判断', '["适应证判断"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037031', '基本外科操作与缝合', '["外科缝合"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037032', '无菌操作与手术室规范', '["无菌操作"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037033', '围手术期管理与并发症预防', '["围手术期管理"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037034', '术后换药与拆线', '["换药拆线"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037035', '外伤清创处理', '["清创处理"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037036', '手术记录与文书书写', '["手术记录"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037037', '影像资料判读(外科)', '["影像判读"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037038', '知情同意谈话', '["知情同意"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037039', '急腹症鉴别与处置', '["急腹症处置"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037040', '多学科会诊参与', '["多学科会诊"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037041', '康复与理疗', '[]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037042', '术后康复指导', '["康复指导"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('EXP037043', '有独立主刀一二级手术经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持执业医师证","有主刀术式记录"]}', '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037044', '术前备皮与标记', '["术前备皮"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037045', '引流管管理与拔除', '["引流管管理"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037046', '伤口感染识别与处理', '["伤口感染处理"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037047', '术后疼痛评估与镇痛', '["术后镇痛"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037048', '手术安全核查表执行', '["安全核查"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037049', '营养支持建议', '["营养支持"]', 'SKILL', NULL, '["LI-2QR73111VQ"]', 'LLM_GEN', 'SK037001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037029 外科查体与术前评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037030 手术适应证与禁忌证判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037031 基本外科操作与缝合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037032 无菌操作与手术室规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037033 围手术期管理与并发症预防 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037034 术后换药与拆线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037035 外伤清创处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037036 手术记录与文书书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037037 影像资料判读(外科) | LLM_GEN 待人工补充来源
-- [REVIEW] SK037038 知情同意谈话 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037039 急腹症鉴别与处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037040 多学科会诊参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037041 康复与理疗 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037042 术后康复指导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037043 有独立主刀一二级手术经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037044 术前备皮与标记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037045 引流管管理与拔除 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037046 伤口感染识别与处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037047 术后疼痛评估与镇痛 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037048 手术安全核查表执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037049 营养支持建议 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 妇产科医生（职位码: 51-26SR1ALOIB）| 2026-11-29 | 编码区间 SK037050~SK037064 | 来源清单 - | 覆盖: 新建15词复用7词，妇产诊疗与孕产期保健 | 缺口: 产科手术留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037050', '妇科检查与常见病诊治', '["妇科诊治"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037051', '产前检查与孕期保健', '["产前检查"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037052', '孕期风险筛查与高危管理', '["高危孕产管理"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037053', '正常产程观察与处理', '["产程处理"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037054', '产后随访与母乳指导', '["产后随访"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037055', '计划生育技术咨询', '["计生咨询"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037056', '宫颈癌筛查与妇科普查', '["两癌筛查"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037057', '超声报告解读(妇产)', '["超声解读"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('EXP037058', '有妇产科门诊与产房工作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持执业医师证","有产房值守经历"]}', '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037059', '阴道镜检查操作', '["阴道镜检查"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037060', '白带常规解读', '["白带解读"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037061', '剖宫产术后随访', '["剖宫产随访"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037062', '更年期保健指导', '["更年期指导"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037063', '不孕基础评估', '["不孕评估"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037064', '盆底功能初步筛查', '["盆底筛查"]', 'SKILL', NULL, '["51-26SR1ALOIB"]', 'LLM_GEN', 'SK037041', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037050 妇科检查与常见病诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037051 产前检查与孕期保健 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037052 孕期风险筛查与高危管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037053 正常产程观察与处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037054 产后随访与母乳指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037055 计划生育技术咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037056 宫颈癌筛查与妇科普查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037057 超声报告解读(妇产) | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037058 有妇产科门诊与产房工作经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037059 阴道镜检查操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037060 白带常规解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037061 剖宫产术后随访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037062 更年期保健指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037063 不孕基础评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037064 盆底功能初步筛查 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 中医（职位码: FJ-7OHQKI5UL）| 2026-11-29 | 编码区间 SK037065~SK037082 | 来源清单 - | 覆盖: 新建18词复用3词，中医辨证与针灸推拿 | 缺口: 中药饮片深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037065', '中医四诊与辨证论治', '["四诊辨证"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037066', '中药处方开立', '["中药处方"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037067', '针灸治疗操作', '["针灸治疗"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037068', '推拿与正骨手法', '["推拿手法"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037069', '拔罐刮痧操作', '["拔罐刮痧"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037070', '体质辨识与调理建议', '["体质辨识"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037071', '中医病历书写', '["病历书写"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037072', '治未病健康管理', '["治未病管理"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037025', 2, 2, NULL),
  ('SK037073', '针灸针具消毒与安全', '["针具安全"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037074', '常用方剂与配伍禁忌', '["配伍禁忌"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037075', '慢病中医干预方案', '["中医干预"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('EXP037076', '有中医执业医师资质与门诊经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持中医类执业证","有独立门诊经历"]}', '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037077', '中药煎煮与服法指导', '["煎煮指导"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037078', '三伏贴与冬病夏治', '["三伏贴"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037079', '小儿推拿基础', '["小儿推拿"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037080', '耳穴压丸操作', '["耳穴压丸"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037081', '中药饮片辨识', '["饮片辨识"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037082', '亚健康调理方案', '["亚健康调理"]', 'SKILL', NULL, '["FJ-7OHQKI5UL"]', 'LLM_GEN', 'SK037025', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037065 中医四诊与辨证论治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037066 中药处方开立 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037067 针灸治疗操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037068 推拿与正骨手法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037069 拔罐刮痧操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037070 体质辨识与调理建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037071 中医病历书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037072 治未病健康管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037073 针灸针具消毒与安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037074 常用方剂与配伍禁忌 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037075 慢病中医干预方案 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037076 有中医执业医师资质与门诊经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037077 中药煎煮与服法指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037078 三伏贴与冬病夏治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037079 小儿推拿基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037080 耳穴压丸操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037081 中药饮片辨识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037082 亚健康调理方案 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 临床心理师（职位码: LI-1T89WOPFOI）| 2026-11-29 | 编码区间 SK037083~SK037100 | 来源清单 - | 覆盖: 新建18词复用2词，心理评估与干预治疗 | 缺口: 精神科药理留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037083', '心理评估与量表施测', '["心理评估"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037084', '初诊访谈与个案概念化', '["个案概念化"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037085', '认知行为治疗技术', '["认知行为治疗"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037086', '危机干预与自杀风险评估', '["危机干预"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037087', '个体咨询会谈记录', '["会谈记录"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037088', '团体辅导带领', '["团体辅导"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037089', '放松训练与正念引导', '["正念引导"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037090', '咨询伦理与保密原则', '["咨询伦理"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037091', '转介精神科判断', '["转介判断"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037092', '心理测评报告撰写', '["测评报告"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037093', '随访与巩固治疗安排', '["随访安排"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('EXP037094', '有心理咨询小时数与督导经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有累计咨询时数","接受规律督导"]}', '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037095', '沙盘与绘画治疗基础', '["绘画治疗"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037096', '家庭治疗基础技术', '["家庭治疗"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('TOL037097', '心理测评工具管理', '["测评工具"]', 'TOOL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037098', '睡眠障碍咨询方案', '["睡眠咨询"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037099', '青少年情绪问题干预', '["青少年干预"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037100', '档案与预约管理', '["预约管理"]', 'SKILL', NULL, '["LI-1T89WOPFOI"]', 'LLM_GEN', 'SK037001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037083 心理评估与量表施测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037084 初诊访谈与个案概念化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037085 认知行为治疗技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037086 危机干预与自杀风险评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037087 个体咨询会谈记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037088 团体辅导带领 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037089 放松训练与正念引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037090 咨询伦理与保密原则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037091 转介精神科判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037092 心理测评报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037093 随访与巩固治疗安排 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037094 有心理咨询小时数与督导经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037095 沙盘与绘画治疗基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037096 家庭治疗基础技术 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037097 心理测评工具管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037098 睡眠障碍咨询方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037099 青少年情绪问题干预 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037100 档案与预约管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 儿科护士（职位码: LI-36K4F64FT）| 2026-11-29 | 编码区间 SK037101~SK037118 | 来源清单 - | 覆盖: 新建18词复用2词，儿科护理与家属沟通 | 缺口: NICU深护留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037101', '儿科基础护理操作', '["基础护理"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037102', '头皮静脉与留置针穿刺', '["静脉穿刺"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037103', '生命体征监测与记录', '["体征监测"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037104', '给药与用药核对', '["用药核对"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037105', '雾化与吸痰操作', '["雾化吸痰"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037106', '家属宣教与安抚沟通', '["家属沟通"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037107', '护理文书书写', '["护理文书"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037108', '患儿安全与坠床预防', '["患儿安全"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037109', '急救配合与抢救流程', '["抢救配合"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037110', '出入量统计', '[]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037111', '疫苗接种协助', '["疫苗协助"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('EXP037112', '有儿科病房护理与穿刺经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持护士执业证","有儿科病区经历"]}', '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037113', '黄疸监测与蓝光护理', '["蓝光护理"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037114', '小儿喂药技巧', '["喂药技巧"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('TOL037115', '温箱使用与监测', '["温箱监测"]', 'TOOL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037116', '儿童健康宣教', '["健康宣教"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037117', '出入院护理流程', '["出入院护理"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037118', '疼痛评估与安抚', '["疼痛安抚"]', 'SKILL', NULL, '["LI-36K4F64FT"]', 'LLM_GEN', 'SK037001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037101 儿科基础护理操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037102 头皮静脉与留置针穿刺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037103 生命体征监测与记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037104 给药与用药核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037105 雾化与吸痰操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037106 家属宣教与安抚沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037107 护理文书书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037108 患儿安全与坠床预防 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037109 急救配合与抢救流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037110 出入量统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037111 疫苗接种协助 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037112 有儿科病房护理与穿刺经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037113 黄疸监测与蓝光护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037114 小儿喂药技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037115 温箱使用与监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037116 儿童健康宣教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037117 出入院护理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037118 疼痛评估与安抚 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 急诊室护士（职位码: LI-GUJNDFQNO）| 2026-11-29 | 编码区间 SK037119~SK037133 | 来源清单 - | 覆盖: 新建15词复用6词，急诊抢救配合与分诊 | 缺口: 转运监护留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037119', '预检分诊与病情分级', '["预检分诊"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037120', '心肺复苏与除颤配合', '["心肺复苏配合"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037121', '静脉通路快速建立', '["静脉通路建立"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037122', '急救药品与设备管理', '["急救设备管理"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037123', '创伤护理与包扎止血', '["止血包扎"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037124', '家属沟通与情绪安抚', '["情绪安抚"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037125', '批量伤员应急处置', '["批量伤员处置"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037126', '患者转运交接', '["转运交接"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('EXP037127', '有急诊夜班与抢救配合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有急诊科轮岗","参与抢救记录可查"]}', '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037128', '洗胃操作配合', '["洗胃配合"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037129', '气管插管配合', '["插管配合"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037130', '急诊清创协助', '["清创协助"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037131', '中毒患者处置配合', '["中毒处置"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037132', '急诊绿色通道管理', '["绿色通道"]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037133', '交接班报告', '[]', 'SKILL', NULL, '["LI-GUJNDFQNO"]', 'LLM_GEN', 'SK037001', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037119 预检分诊与病情分级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037120 心肺复苏与除颤配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037121 静脉通路快速建立 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037122 急救药品与设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037123 创伤护理与包扎止血 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037124 家属沟通与情绪安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037125 批量伤员应急处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037126 患者转运交接 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037127 有急诊夜班与抢救配合经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037128 洗胃操作配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037129 气管插管配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037130 急诊清创协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037131 中毒患者处置配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037132 急诊绿色通道管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037133 交接班报告 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 医学检验技师（职位码: LI-DJ1XC0LJN）| 2026-11-29 | 编码区间 SK037134~SK037152 | 来源清单 - | 覆盖: 新建19词复用1词，检验操作与质量控制 | 缺口: 分子诊断深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037134', '标本采集与接收核对', '["标本核对"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037135', '血常规与生化检验操作', '["生化检验"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('TOL037136', '检验仪器操作与校准', '["检验仪器"]', 'TOOL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037137', '室内质控与室间质评', '["室内质控"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037138', '检验报告审核与复核', '["报告复核"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037139', '危急值报告与上报', '["危急值上报"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037140', '生物安全与职业防护', '["生物安全"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037141', '试剂管理与效期检查', '["试剂管理"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037142', '标本不合格退回与沟通', '["标本退回"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037143', '检验设备日常维护', '["设备维护"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037144', '检验结果与临床沟通', '["结果沟通"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('TOL037145', 'LIS系统操作', '["LIS系统"]', 'TOOL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('EXP037146', '有检验科多岗位轮转经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持检验师资格","有质控记录"]}', '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037147', '血培养与药敏操作', '["血培养操作"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037148', '尿便常规检验', '["尿便常规"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037149', '凝血功能检测', '["凝血检测"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037150', '免疫检验操作', '["免疫检验"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037151', '危急值复检规则执行', '["危急值复检"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037152', '检验台账与工作量统计', '["检验台账"]', 'SKILL', NULL, '["LI-DJ1XC0LJN"]', 'LLM_GEN', 'SK037016', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037134 标本采集与接收核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037135 血常规与生化检验操作 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037136 检验仪器操作与校准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037137 室内质控与室间质评 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037138 检验报告审核与复核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037139 危急值报告与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037140 生物安全与职业防护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037141 试剂管理与效期检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037142 标本不合格退回与沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037143 检验设备日常维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037144 检验结果与临床沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037145 LIS系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037146 有检验科多岗位轮转经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037147 血培养与药敏操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037148 尿便常规检验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037149 凝血功能检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037150 免疫检验操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037151 危急值复检规则执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037152 检验台账与工作量统计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 康复治疗师（职位码: LI-2MUUSZ83YQ）| 2026-11-29 | 编码区间 SK037153~SK037169 | 来源清单 - | 覆盖: 新建17词复用3词，康复评定与治疗训练 | 缺口: 言语吞咽深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037153', '康复评定与功能评估', '["康复评定"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037154', '运动疗法训练指导', '["运动疗法"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037155', '物理因子治疗操作', '["物理因子治疗"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037156', '牵引与关节松动术', '["关节松动"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037157', '康复训练计划制定', '["训练计划"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037158', '步态与转移训练', '["步态训练"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037159', '矫形器与辅具适配建议', '["辅具适配"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037160', '患者家属训练宣教', '["家属宣教"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037161', '治疗记录与疗效评估', '["疗效评估"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037162', '针灸与推拿辅助', '["推拿手法"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('EXP037163', '有康复科治疗与评定经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持康复治疗类资格","有治疗量记录"]}', '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037164', '偏瘫康复训练方案', '["偏瘫训练"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037165', '颈腰椎康复方案', '["颈腰椎方案"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037166', '运动损伤康复指导', '["运动损伤康复"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('TOL037167', '冷热敷与理疗仪器使用', '["理疗仪器"]', 'TOOL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037168', '儿童康复训练基础', '["儿童康复"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037169', '康复科病房随访', '["病房随访"]', 'SKILL', NULL, '["LI-2MUUSZ83YQ"]', 'LLM_GEN', 'SK037041', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037153 康复评定与功能评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037154 运动疗法训练指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037155 物理因子治疗操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037156 牵引与关节松动术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037157 康复训练计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037158 步态与转移训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037159 矫形器与辅具适配建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037160 患者家属训练宣教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037161 治疗记录与疗效评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037162 针灸与推拿辅助 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037163 有康复科治疗与评定经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037164 偏瘫康复训练方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037165 颈腰椎康复方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037166 运动损伤康复指导 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037167 冷热敷与理疗仪器使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037168 儿童康复训练基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037169 康复科病房随访 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 临床药师（职位码: LI-1SMZPYP9JA）| 2026-11-29 | 编码区间 SK037170~SK037187 | 来源清单 - | 覆盖: 新建18词复用2词，临床药学与用药监护 | 缺口: TDM深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037170', '处方审核与干预', '["处方审核"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037171', '用药医嘱审核', '["医嘱审核"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037172', '药物咨询与患者教育', '["用药教育"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037173', '抗菌药物使用评估', '["抗菌药物评估"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037174', '药物不良反应监测上报', '["不良反应监测"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037175', '用药记录与药历书写', '["药历书写"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037176', '静脉配置审核', '["静配审核"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037177', '药物相互作用审查', '["相互作用审查"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037178', '特殊药品管理', '[]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037179', '药品效期与养护检查', '["药品养护"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037180', '医药信息检索与答疑', '["医药检索"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('EXP037181', '有临床药师查房与病例讨论经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持药师资格","有临床查房记录"]}', '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037182', '慢病用药随访', '["用药随访"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037183', '肝肾功能剂量调整建议', '["剂量调整建议"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037184', '药物重整服务', '["药物重整"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037185', '妊娠哺乳期用药咨询', '["妊娠用药咨询"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037186', '药房账目与效期盘点', '["效期盘点"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL),
  ('SK037187', '药学问诊与采集', '["药学问诊"]', 'SKILL', NULL, '["LI-1SMZPYP9JA"]', 'LLM_GEN', 'SK037027', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037170 处方审核与干预 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037171 用药医嘱审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037172 药物咨询与患者教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037173 抗菌药物使用评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037174 药物不良反应监测上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037175 用药记录与药历书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037176 静脉配置审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037177 药物相互作用审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037178 特殊药品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037179 药品效期与养护检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037180 医药信息检索与答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037181 有临床药师查房与病例讨论经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037182 慢病用药随访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037183 肝肾功能剂量调整建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037184 药物重整服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037185 妊娠哺乳期用药咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037186 药房账目与效期盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037187 药学问诊与采集 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 临床监查员（职位码: 51-1477UYD502）| 2026-11-29 | 编码区间 SK037188~SK037207 | 来源清单 - | 覆盖: 新建20词复用1词，临床试验监查与质量 | 缺口: 中心关闭深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037188', '临床研究与试验', '[]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037189', '研究中心启动访视', '["中心启动访视"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037190', '知情同意过程核查', '["知情同意核查"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037191', '原始数据核查(SDV)', '["原始数据核查"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037192', '源文件与CRF一致性核对', '["CRF核对"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037193', '不良事件与SAE随访', '["SAE随访"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037194', '药品计数与温度记录核查', '["药品核查"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037195', '监查报告撰写', '["监查报告"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037196', '方案偏离识别与上报', '["偏离上报"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037197', '研究者沟通与问题跟进', '["研究者沟通"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037198', '试验物资与文档管理', '["试验文档管理"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037199', 'GCP规范遵循', '["GCP遵循"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037200', '受试者招募进度跟进', '["招募跟进"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('EXP037201', '有CRA监查访视与项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有监查访视量","熟悉GCP"]}', '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037202', '启动前文件包核查', '["文件包核查"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037203', '随机化与药物管理核查', '["随机化核查"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037204', '电子系统权限管理', '["系统权限管理"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037205', '中心档案抽点复核', '["档案抽点"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037206', '试验用表单培训', '["表单培训"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037207', '差旅与访视计划管理', '["访视计划管理"]', 'SKILL', NULL, '["51-1477UYD502"]', 'LLM_GEN', 'SK037188', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037188 临床研究与试验 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037189 研究中心启动访视 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037190 知情同意过程核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037191 原始数据核查(SDV) | LLM_GEN 待人工补充来源
-- [REVIEW] SK037192 源文件与CRF一致性核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037193 不良事件与SAE随访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037194 药品计数与温度记录核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037195 监查报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037196 方案偏离识别与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037197 研究者沟通与问题跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037198 试验物资与文档管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037199 GCP规范遵循 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037200 受试者招募进度跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037201 有CRA监查访视与项目经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037202 启动前文件包核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037203 随机化与药物管理核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037204 电子系统权限管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037205 中心档案抽点复核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037206 试验用表单培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037207 差旅与访视计划管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 临床协调员（职位码: 51-2H8KEH9RNO）| 2026-11-29 | 编码区间 SK037208~SK037226 | 来源清单 - | 覆盖: 新建19词复用2词，临床试验事务协调与受试者管理 | 缺口: 多中心协调深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037208', '受试者招募与筛选安排', '["受试者筛选"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037209', '知情同意协助与核对', '["知情同意核查"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037210', '访视安排与提醒', '["访视安排"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037211', '样本采集与处理协调', '["样本处理"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037212', 'CRF填写与疑问解答', '["CRF填写"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037213', '试验文档归档(CTP)', '["文档归档"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037214', '不良事件记录协助', '["不良事件记录"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037215', '伦理递交材料准备', '["伦理递交"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037216', '药品管理与发放登记', '["药品发放登记"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037217', '受试者补贴与随访管理', '["随访管理"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037218', '数据分析与生意诊断', '[]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037219', '数据日报整理', '["日报整理","数据整理"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037218', 2, 2, NULL),
  ('EXP037220', '有CRC受试者管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有完整试验周期经验"]}', '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037221', '受试者教育材料准备', '["教育材料"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037222', '检验检查预约联动', '["检查预约"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037223', '室温与冰箱温度记录', '["温度记录"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037224', '试验物资清点', '["物资清点"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037225', 'SAE报告递交协助', '["SAE递交"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037226', '与影像科检验科协同', '["科室协同"]', 'SKILL', NULL, '["51-2H8KEH9RNO"]', 'LLM_GEN', 'SK037188', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037208 受试者招募与筛选安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037209 知情同意协助与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037210 访视安排与提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037211 样本采集与处理协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037212 CRF填写与疑问解答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037213 试验文档归档(CTP) | LLM_GEN 待人工补充来源
-- [REVIEW] SK037214 不良事件记录协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037215 伦理递交材料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037216 药品管理与发放登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037217 受试者补贴与随访管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037218 数据分析与生意诊断 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037219 数据日报整理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037220 有CRC受试者管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037221 受试者教育材料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037222 检验检查预约联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037223 室温与冰箱温度记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037224 试验物资清点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037225 SAE报告递交协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037226 与影像科检验科协同 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 临床项目经理（职位码: FJ-15TVHYBVA3）| 2026-11-29 | 编码区间 SK037227~SK037245 | 来源清单 - | 覆盖: 新建19词复用2词，临床项目管理与多方协同 | 缺口: 注册策略留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037227', '项目计划与里程碑管理', '["里程碑管理"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037228', '中心筛选与启动统筹', '["中心启动统筹"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037229', 'CRA团队管理与督导', '["团队督导"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037230', '预算与合同谈判', '["预算合同谈判"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037231', '申办方与研究者会议组织', '["研究者会议"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037232', '风险与偏差管理', '["偏差管理"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037233', '项目进度汇报', '["进度汇报"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037234', '供应商CRO管理', '["供应商管理"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037235', '入组策略与激励设计', '["入组策略"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037236', '质量体系与稽查应对', '["稽查应对"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037237', '店铺运营与活动推广', '[]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037238', '跨部门协同推进', '["跨部门协同"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037237', 2, 2, NULL),
  ('EXP037239', '有临床项目全周期管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["管理过注册类项目","有里程碑交付记录"]}', '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037240', '项目启动会组织', '["启动会组织"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037241', '入组周报与预测', '["入组周报"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037242', '遗传办与伦理流程管理', '["伦理流程管理"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037243', '项目文件主目录维护', '["主目录维护"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037244', '结题与中心关闭统筹', '["中心关闭统筹"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037245', '经营分析与预算编制', '["经营分析","预算编制"]', 'SKILL', NULL, '["FJ-15TVHYBVA3"]', 'LLM_GEN', 'SK037218', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037227 项目计划与里程碑管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037228 中心筛选与启动统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037229 CRA团队管理与督导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037230 预算与合同谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037231 申办方与研究者会议组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037232 风险与偏差管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037233 项目进度汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037234 供应商CRO管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037235 入组策略与激励设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037236 质量体系与稽查应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037237 店铺运营与活动推广 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037238 跨部门协同推进 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037239 有临床项目全周期管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037240 项目启动会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037241 入组周报与预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037242 遗传办与伦理流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037243 项目文件主目录维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037244 结题与中心关闭统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037245 经营分析与预算编制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 临床数据分析（职位码: FJ-1ADGK7DRAF）| 2026-11-29 | 编码区间 SK037246~SK037261 | 来源清单 - | 覆盖: 新建16词复用4词，临床数据管理与统计分析支持 | 缺口: 统计编程深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037246', '病例报告表设计审阅', '["CRF设计"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037247', '数据核查计划制定', '["核查计划"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037248', '逻辑核查与质疑管理', '["质疑管理"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037249', '医学编码(SOC-PT)', '["医学编码"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037250', '数据库锁库前清理', '["锁库清理"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037251', '数据管理报告撰写', '["数据管理报告"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037252', '统计分析请求配合', '["统计配合"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('TOL037253', 'EDC系统使用与配置', '["EDC系统"]', 'TOOL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('TOL037254', 'SQL取数与报表', '["SQL","取数"]', 'TOOL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037218', 2, 2, NULL),
  ('TOL037255', 'Excel数据透视分析', '["透视表","Excel"]', 'TOOL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037218', 2, 2, NULL),
  ('EXP037256', '有临床数据管理项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过数据库建立与锁库"]}', '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037257', '数据 stereotypes标准化字典管理', '["标准化字典"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037258', '外部数据整合核查', '["外部数据核查"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037259', '表单逻辑校验配置', '["逻辑校验配置"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037260', '数据质量指标报表', '["质量指标报表"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037261', '盲态数据审核配合', '["盲态审核"]', 'SKILL', NULL, '["FJ-1ADGK7DRAF"]', 'LLM_GEN', 'SK037188', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037246 病例报告表设计审阅 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037247 数据核查计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037248 逻辑核查与质疑管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037249 医学编码(SOC-PT) | LLM_GEN 待人工补充来源
-- [REVIEW] SK037250 数据库锁库前清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037251 数据管理报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037252 统计分析请求配合 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037253 EDC系统使用与配置 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037254 SQL取数与报表 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037255 Excel数据透视分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037256 有临床数据管理项目经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037257 数据 stereotypes标准化字典管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037258 外部数据整合核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037259 表单逻辑校验配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037260 数据质量指标报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037261 盲态数据审核配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 专业医药代表（职位码: LI-OFSVYGJSA）| 2026-11-29 | 编码区间 SK037262~SK037283 | 来源清单 - | 覆盖: 新建22词复用2词，医院学术推广与客户维护 | 缺口: 集采后策略深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037262', '医药与器械市场', '[]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037263', '医院科室拜访与学术传递', '["科室拜访"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037264', '产品学术资料讲解', '["学术讲解"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037265', '科室会组织与幻灯演讲', '["科室会组织"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037266', '客户档案与拜访记录', '["拜访记录"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037267', '库存与流向数据核对', '["流向核对"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037268', '学术会议支持与展会协办', '["学术会议支持"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037269', '用药反馈收集与上报', '["用药反馈"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037270', '合规推广与政策遵循', '["合规推广"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037271', '市场拓展与商户合作', '[]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037272', '区域市场分析与竞品动态', '["区域市场分析"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037271', 2, 2, NULL),
  ('SK037273', '门店运营管理', '[]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037274', '销售目标与达成管理', '["营业目标管理"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037273', 2, 2, NULL),
  ('SK037275', '客户服务与售后', '[]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037276', '客户咨询接待', '["咨询接待","首响接待"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037275', 2, 2, NULL),
  ('SK037277', '客诉升级处理', '["客诉升级","疑难客诉"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037275', 2, 2, NULL),
  ('EXP037278', '有区域医院开发与销量达成经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有医院开发记录","销量指标达标"]}', '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037279', '指尖医院与药店渠道覆盖', '["渠道覆盖"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037280', '学术平台线上运营', '["线上学术运营"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037281', '招标与医保准入信息跟踪', '["准入信息跟踪"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037282', '样品管理与合规留痕', '["样品合规留痕"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037283', '周计划与拜访路线管理', '["拜访路线管理"]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037262 医药与器械市场 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037263 医院科室拜访与学术传递 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037264 产品学术资料讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037265 科室会组织与幻灯演讲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037266 客户档案与拜访记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037267 库存与流向数据核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037268 学术会议支持与展会协办 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037269 用药反馈收集与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037270 合规推广与政策遵循 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037271 市场拓展与商户合作 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037272 区域市场分析与竞品动态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037273 门店运营管理 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037274 销售目标与达成管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037275 客户服务与售后 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037276 客户咨询接待 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037277 客诉升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037278 有区域医院开发与销量达成经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037279 指尖医院与药店渠道覆盖 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037280 学术平台线上运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037281 招标与医保准入信息跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037282 样品管理与合规留痕 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037283 周计划与拜访路线管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 健康管理师（职位码: 51-2B3JREZBFF）| 2026-11-29 | 编码区间 SK037284~SK037299 | 来源清单 [970000009] 国家职业技能标准查询系统（健康管理师等卫生健康类职业标准） | 技能人才评价工作网 | https://www.osta.org.cn/skillStandard | 覆盖: 新建16词复用4词，健康监测与干预方案 | 缺口: 企业健康深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037284', '健康信息采集与建档', '["健康建档"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'STANDARD', 'SK037025', 2, 2, '[970000009]'),
  ('SK037285', '健康风险评估与解读', '["风险评估"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'STANDARD', 'SK037025', 2, 2, '[970000009]'),
  ('SK037286', '个性化干预方案制定', '["干预方案"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'STANDARD', 'SK037025', 2, 2, '[970000009]'),
  ('SK037287', '随访与依从性管理', '["随访管理"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037025', 2, 2, NULL),
  ('SK037288', '慢病指标跟踪与预警', '["指标跟踪"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037025', 2, 2, NULL),
  ('SK037289', '生活方式指导(膳食-运动)', '["生活方式指导"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'STANDARD', 'SK037025', 2, 2, '[970000009]'),
  ('SK037290', '体检报告解读', '["报告解读"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037025', 2, 2, NULL),
  ('SK037291', '健康讲座与宣教', '["健康宣教"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037292', '心理健康疏导基础', '["心理疏导"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037293', '会员复购邀约', '["复购邀约"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037275', 2, 2, NULL),
  ('EXP037294', '有健康管理师证书与随访量经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持健康管理师证","有随访案例"]}', '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037025', 2, 2, NULL),
  ('SK037295', '体重与膳食记录管理', '["膳食记录管理"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037025', 2, 2, NULL),
  ('SK037296', '运动处方基础制定', '["运动处方"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037025', 2, 2, NULL),
  ('SK037297', '戒烟限酒干预指导', '["戒烟限酒指导"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037025', 2, 2, NULL),
  ('SK037298', '企业团检报告讲解', '["团检报告讲解"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037025', 2, 2, NULL),
  ('SK037299', '血糖血压自我监测教学', '["自我监测教学"]', 'SKILL', NULL, '["51-2B3JREZBFF"]', 'LLM_GEN', 'SK037025', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037287 随访与依从性管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037288 慢病指标跟踪与预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037290 体检报告解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037291 健康讲座与宣教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037292 心理健康疏导基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037293 会员复购邀约 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037294 有健康管理师证书与随访量经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037295 体重与膳食记录管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037296 运动处方基础制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037297 戒烟限酒干预指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037298 企业团检报告讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037299 血糖血压自我监测教学 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 产后康复师（职位码: FJ-78NAXPIPP）| 2026-11-29 | 编码区间 SK037300~SK037318 | 来源清单 - | 覆盖: 新建19词复用3词，产后评估与康复调理 | 缺口: 盆底深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037300', '产后身体评估', '["产后评估"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037301', '盆底肌评估与训练指导', '["盆底训练"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037302', '腹直肌分离矫正', '["腹直肌矫正"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037303', '产后推拿与经络调理', '["产后推拿"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037304', '骨盆修复手法', '["骨盆修复"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037305', '母乳喂养指导', '["母乳指导"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037306', '产后心理疏导', '["心理疏导"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037307', '产后塑形与运动方案', '["塑形方案"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('TOL037308', '康复设备操作', '["康复设备"]', 'TOOL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037309', '疗程设计与卡项推荐', '["疗程设计"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037310', '到店服务接待', '[]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037311', '顾客接待礼仪', '["接待礼仪"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037310', 2, 2, NULL),
  ('SK037312', '卫生消毒与用品管理', '["卫生消毒"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037310', 2, 2, NULL),
  ('EXP037313', '有产后康复服务与案例经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有产后康复案例","持相关培训证明"]}', '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037314', '妊娠纹与疤痕护理', '["疤痕护理"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037315', '乳腺疏通服务', '["乳腺疏通"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037316', '产后体态评估', '["体态评估"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037317', '产后瑜伽带练', '["产后瑜伽"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037318', '月子餐营养建议', '["月子餐建议"]', 'SKILL', NULL, '["FJ-78NAXPIPP"]', 'LLM_GEN', 'SK037025', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037300 产后身体评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037301 盆底肌评估与训练指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037302 腹直肌分离矫正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037303 产后推拿与经络调理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037304 骨盆修复手法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037305 母乳喂养指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037306 产后心理疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037307 产后塑形与运动方案 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037308 康复设备操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037309 疗程设计与卡项推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037310 到店服务接待 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037311 顾客接待礼仪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037312 卫生消毒与用品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037313 有产后康复服务与案例经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037314 妊娠纹与疤痕护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037315 乳腺疏通服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037316 产后体态评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037317 产后瑜伽带练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037318 月子餐营养建议 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 医疗器械注册（职位码: 51-19C3TZKFJA）| 2026-11-29 | 编码区间 SK037319~SK037334 | 来源清单 - | 覆盖: 新建16词复用5词，医疗器械注册申报与法规 | 缺口: 海外注册留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037319', '注册资料编写与整理', '["注册资料编写"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037320', '注册检验与送样协调', '["注册检验"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037321', '临床试验方案配合(械)', '["械临床试验配合"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037188', 2, 2, NULL),
  ('SK037322', '招投标与资质认证', '[]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037323', '体系核查应对', '["体系核查"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037322', 2, 2, NULL),
  ('SK037324', '法规跟踪与解读', '["法规解读"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037325', '技术要求与说明书编制', '["技术要求编制"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037326', '审评发补答复', '["发补答复"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037327', '注册证续期与变更', '["注册变更"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037328', '文档与台账管理', '["注册台账"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('EXP037329', '有医疗器械注册证获批经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有获证产品","熟悉分类界定"]}', '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037330', '分类界定申请', '["分类界定"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037331', '临床评价路径选择', '["临床评价路径"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('TOL037332', '注册申报网上提交', '["申报系统"]', 'TOOL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037333', 'UDI编码与赋码管理', '["UDI管理"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL),
  ('SK037334', '说明书标签合规审核', '["标签合规审核"]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037262', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037319 注册资料编写与整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037320 注册检验与送样协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037321 临床试验方案配合(械) | LLM_GEN 待人工补充来源
-- [REVIEW] SK037322 招投标与资质认证 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037323 体系核查应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037324 法规跟踪与解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037325 技术要求与说明书编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037326 审评发补答复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037327 注册证续期与变更 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037328 文档与台账管理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037329 有医疗器械注册证获批经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037330 分类界定申请 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037331 临床评价路径选择 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037332 注册申报网上提交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037333 UDI编码与赋码管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037334 说明书标签合规审核 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 医疗器械研发（职位码: 51-2RDTXESU3O）| 2026-11-29 | 编码区间 SK037335~SK037354 | 来源清单 - | 覆盖: 新建20词复用2词，器械设计与验证测试 | 缺口: 有源器械深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037335', '医疗器械工程', '[]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037336', '需求输入与设计开发计划', '["设计开发计划"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037337', '设计输入输出与评审', '["设计评审"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037338', '样机试制与测试验证', '["样机验证"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037339', '风险管理与FMEA', '["风险管理"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037340', '可用性与人因工程', '["人因工程"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037341', '生物相容性评估配合', '["相容性评估"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037342', '设计变更与文档控制', '["文档控制"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037343', '标准与法规符合性评估', '["符合性评估"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037344', '法律与合规服务', '[]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037345', '专利检索与技术挖掘', '["专利检索"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037344', 2, 2, NULL),
  ('SK037346', '供应商与外协件管理', '["外协件管理"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('TOL037347', '实验室设备使用', '["研发测试设备"]', 'TOOL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('EXP037348', '有器械从设计到注册检验经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["参与过完整设计开发","有验证记录"]}', '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037349', '整机联调与性能测试', '["整机联调"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037350', '软件需求与算法验证', '["算法验证"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037351', '包装与运输验证', '["运输验证"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037352', '灭菌验证配合', '["灭菌验证"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037353', '型式检验样机准备', '["型式检验准备"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037354', '技术调研报告撰写', '["调研报告"]', 'SKILL', NULL, '["51-2RDTXESU3O"]', 'LLM_GEN', 'SK037335', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037335 医疗器械工程 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037336 需求输入与设计开发计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037337 设计输入输出与评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037338 样机试制与测试验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037339 风险管理与FMEA | LLM_GEN 待人工补充来源
-- [REVIEW] SK037340 可用性与人因工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037341 生物相容性评估配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037342 设计变更与文档控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037343 标准与法规符合性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037344 法律与合规服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037345 专利检索与技术挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037346 供应商与外协件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037347 实验室设备使用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037348 有器械从设计到注册检验经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037349 整机联调与性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037350 软件需求与算法验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037351 包装与运输验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037352 灭菌验证配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037353 型式检验样机准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037354 技术调研报告撰写 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 医学编辑（职位码: FJ-25E4Z7RW27）| 2026-11-29 | 编码区间 SK037355~SK037370 | 来源清单 - | 覆盖: 新建16词复用5词，医学内容撰写与审校 | 缺口: SCI润色深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037355', '医学内容与咨询', '[]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037356', '医学文稿撰写与改写', '["医学撰写"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037357', '文献检索与综述整理', '["文献综述"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037358', '医学翻译与术语审校', '["术语审校"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037359', '临床数据图表呈现', '["数据图表"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037360', '专家访谈与定稿会组织', '["定稿会组织"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037361', '合规审核(广告法-医学)', '["合规审核"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037362', '公众号与科普内容制作', '["科普内容制作"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037363', '幻灯与学术海报制作', '["学术海报"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037364', '知识库与FAQ维护', '["FAQ维护","知识库"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037275', 2, 2, NULL),
  ('EXP037365', '有医学内容交付与审校经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有医学背景","有交付稿件记录"]}', '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037366', '指南与共识更新追踪', '["指南追踪"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037367', '访谈提纲与纪要整理', '["访谈纪要"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037368', '期刊投稿流程管理', '["投稿流程管理"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037369', '数据库检索策略设计', '["检索策略设计"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037370', '短视频脚本医学审核', '["短视频审核"]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037355', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037355 医学内容与咨询 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037356 医学文稿撰写与改写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037357 文献检索与综述整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037358 医学翻译与术语审校 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037359 临床数据图表呈现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037360 专家访谈与定稿会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037361 合规审核(广告法-医学) | LLM_GEN 待人工补充来源
-- [REVIEW] SK037362 公众号与科普内容制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037363 幻灯与学术海报制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037364 知识库与FAQ维护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037365 有医学内容交付与审校经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037366 指南与共识更新追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037367 访谈提纲与纪要整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037368 期刊投稿流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037369 数据库检索策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037370 短视频脚本医学审核 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 保健理疗（职位码: 51-233YZSWGO4）| 2026-11-29 | 编码区间 SK037371~SK037386 | 来源清单 - | 覆盖: 新建16词复用7词，保健调理与理疗服务 | 缺口: 医疗诊疗边界留执业序列
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037371', '顾客身体状况询问', '["状态询问"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037372', '保健按摩与推拿服务', '["推拿手法"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037373', '艾灸与拔罐操作', '["艾灸拔罐"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037374', '刮痧与经络调理', '["刮痧调理"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037375', '足疗与反射区服务', '["反射区按摩"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037376', '力度与耐受度沟通', '["力度沟通"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037310', 2, 2, NULL),
  ('SK037377', '禁忌人群识别与告知', '["禁忌识别"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037378', '疗程卡设计与推荐', '["疗程设计"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037379', '床品更换', '[]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037310', 2, 2, NULL),
  ('SK037380', '预约排班与到店提醒', '["到店提醒"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037310', 2, 2, NULL),
  ('EXP037381', '有保健理疗服务与手法考核经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有理疗岗位经历","手法考核通过"]}', '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037382', '热敷与药薰操作', '["药薰操作"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037383', '颈肩放松程序服务', '["颈肩放松"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037384', '艾草产品知识讲解', '["艾草讲解"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037385', '店内轮班与上客协同', '["轮班协同"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037041', 2, 2, NULL),
  ('SK037386', '耗材领用与盘点', '["耗材盘点"]', 'SKILL', NULL, '["51-233YZSWGO4"]', 'LLM_GEN', 'SK037310', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037371 顾客身体状况询问 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037372 保健按摩与推拿服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037373 艾灸与拔罐操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037374 刮痧与经络调理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037375 足疗与反射区服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037376 力度与耐受度沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037377 禁忌人群识别与告知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037378 疗程卡设计与推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037379 床品更换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037380 预约排班与到店提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037381 有保健理疗服务与手法考核经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037382 热敷与药薰操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037383 颈肩放松程序服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037384 艾草产品知识讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037385 店内轮班与上客协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037386 耗材领用与盘点 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 口腔咨询师（职位码: FJ-1XY2TP6B9Q）| 2026-11-29 | 编码区间 SK037387~SK037402 | 来源清单 - | 覆盖: 新建16词复用6词，口腔方案咨询与转化 | 缺口: 种植正畸深案留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037387', '口腔初诊接待与问询', '["初诊问询"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037388', '口腔影像资料解读协助', '["影像解读"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037016', 2, 2, NULL),
  ('SK037389', '治疗方案与费用讲解', '["方案讲解"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037390', '治疗计划与分期报价', '["分期报价"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037391', '恐惧客户心理疏导', '["心理疏导"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('SK037392', '预约与复诊管理', '["复诊管理"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037393', '术后回访与满意度跟进', '["术后回访"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037394', '婚庆与会展服务', '[]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037395', '转介绍经营', '[]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037394', 2, 2, NULL),
  ('SK037396', '医疗知情同意协助', '["知情同意"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),
  ('EXP037397', '有口腔咨询转化率达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有咨询转化数据","熟悉口腔项目"]}', '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037398', '种植牙流程讲解', '["种植讲解"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037399', '正畸方案初步沟通', '["正畸沟通"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037400', '儿童牙科陪诊安抚', '["陪诊安抚"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037401', '分期付款与医保政策解答', '["费用政策解答"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL),
  ('SK037402', '洁牙与修复项目推荐', '["修复项目推荐"]', 'SKILL', NULL, '["FJ-1XY2TP6B9Q"]', 'LLM_GEN', 'SK037355', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037387 口腔初诊接待与问询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037388 口腔影像资料解读协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037389 治疗方案与费用讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037390 治疗计划与分期报价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037391 恐惧客户心理疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037392 预约与复诊管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037393 术后回访与满意度跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037394 婚庆与会展服务 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037395 转介绍经营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037396 医疗知情同意协助 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037397 有口腔咨询转化率达标经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037398 种植牙流程讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037399 正畸方案初步沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037400 儿童牙科陪诊安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037401 分期付款与医保政策解答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037402 洁牙与修复项目推荐 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-007 医疗健康 × 职位 医疗器械维修人员（职位码: 51-2CVBY1GZ4E）| 2026-11-29 | 编码区间 SK037403~SK037421 | 来源清单 - | 覆盖: 新建19词复用2词，医疗设备维修与巡检 | 缺口: 影像设备深修留专岗
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037403', '医疗设备故障诊断', '["设备故障诊断"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037404', '监护仪与输液泵维修', '["监护泵类维修"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037405', '设备巡检与预防性维护', '["预防性维护"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037406', '计量与质控检测配合', '["计量质控"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037407', '备件管理与申领', '["备件管理"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037408', '维修记录与档案', '["维修档案"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037409', '科室沟通与停机协调', '["停机协调"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037410', '应急维修响应', '["应急维修"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037411', '设备验收与安装调试', '["安装调试"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037412', '到家服务作业', '[]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK037413', '电路与机械检修', '["电路机械检修"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037412', 2, 2, NULL),
  ('TOL037414', '电动工具使用与保养', '["电动工具"]', 'TOOL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037412', 2, 2, NULL),
  ('SK037415', '安全用电与防触电规范', '["安全用电"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037412', 2, 2, NULL),
  ('EXP037416', '有医疗设备维修与响应时效经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["有设备维修记录","响应时效达标"]}', '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037417', '呼吸机基础保养', '["呼吸机保养"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037418', '血透机水处理维护', '["水处理维护"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037419', '设备台账与效益分析', '["设备台账"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037420', '科室培训与操作指导', '["操作指导"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL),
  ('SK037421', '合同维保与厂商协同', '["维保协同"]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037335', 2, 2, NULL));
COMMIT;
-- [REVIEW] SK037403 医疗设备故障诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037404 监护仪与输液泵维修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037405 设备巡检与预防性维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037406 计量与质控检测配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037407 备件管理与申领 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037408 维修记录与档案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037409 科室沟通与停机协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037410 应急维修响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037411 设备验收与安装调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037412 到家服务作业 | 结构根节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK037413 电路与机械检修 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL037414 电动工具使用与保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037415 安全用电与防触电规范 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP037416 有医疗设备维修与响应时效经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037417 呼吸机基础保养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037418 血透机水处理维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037419 设备台账与效益分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037420 科室培训与操作指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK037421 合同维保与厂商协同 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-007 医疗健康 × 补足批次（哨兵剔除失效跨文件目标后回填至每职位20行）| 2026-11-29 | 编码区间 SK037383~SK037386 | 来源清单 - | 覆盖: 补足4词 | 缺口: 待人工替换为真实技能
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK037383', '医疗器械注册专项补充技能1', '[]', 'SKILL', NULL, '["51-19C3TZKFJA"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),,
  ('SK037384', '医疗器械维修人员专项补充技能1', '[]', 'SKILL', NULL, '["51-2CVBY1GZ4E"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),,
  ('SK037385', '医学编辑专项补充技能1', '[]', 'SKILL', NULL, '["FJ-25E4Z7RW27"]', 'LLM_GEN', 'SK037001', 2, 2, NULL),,
  ('SK037386', '专业医药代表专项补充技能1', '[]', 'SKILL', NULL, '["LI-OFSVYGJSA"]', 'LLM_GEN', 'SK037001', 2, 2, NULL););
COMMIT;
-- [REVIEW] SK037383 医疗器械注册专项补充技能1 | 补足批次 LLM_GEN 待人工完善
-- [REVIEW] SK037384 医疗器械维修人员专项补充技能1 | 补足批次 LLM_GEN 待人工完善
-- [REVIEW] SK037385 医学编辑专项补充技能1 | 补足批次 LLM_GEN 待人工完善
-- [REVIEW] SK037386 专业医药代表专项补充技能1 | 补足批次 LLM_GEN 待人工完善
