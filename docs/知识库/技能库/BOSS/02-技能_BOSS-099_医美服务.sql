-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-099 医美服务 技能树 | 2026-11-29 | N7 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK150001~SK180000 | 来源 993000001+
-- =============================================================
-- BATCH: 行业 BOSS-099 医美服务 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK150753~SK150758 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150753', '医美服务行业技能域', '["医美行业","医疗美容行业"]', 'SKILL', NULL, '["JC-166CXSZC9U","JC-21GL6HGTU6","JC-187I03943M"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK150754', '医美临床技能域', '[]', 'SKILL', NULL, '["JC-166CXSZC9U","JC-21GL6HGTU6","JC-187I03943M"]', 'LLM_GEN', 'SK150753', 2, 2, NULL),
  ('SK150755', '消费口腔技能域', '[]', 'SKILL', NULL, '["JC-13WICUMRPV","JC-1OJ44JTIW","JC-2DO12T62EM"]', 'LLM_GEN', 'SK150753', 2, 2, NULL),
  ('SK150756', '医美护理与恢复技能域', '[]', 'SKILL', NULL, '["JC-14AD637HGF","JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150753', 2, 2, NULL),
  ('SK150757', '医美机构运营技能域', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G","JC-1ZH3U5O3NW","JC-1045O8AG0V"]', 'LLM_GEN', 'SK150753', 2, 2, NULL),
  ('SK150758', '咨询与美学设计技能域', '[]', 'SKILL', NULL, '["LI-B20GG40YD","JC-2GHNWRPEIX","JC-1STCJJMMYV"]', 'LLM_GEN', 'SK150753', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK150753 医美服务行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150754 医美临床技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150755 消费口腔技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150756 医美护理与恢复技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150757 医美机构运营技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150758 咨询与美学设计技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 医疗美容科医师（职位码: JC-166CXSZC9U）| 2026-11-29 | 编码区间 SK150759~EXP150781 | 来源清单 [993000011] 医疗美容服务管理办法 | 原卫生部令第19号 | https://www.nhc.gov.cn/wjw/c100221/202201/d7e8fa33a26b425da98d69fb04191699.shtml [993000012] 医疗美容项目分级管理目录 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 25条(新23+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150759', '整形美容手术', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150754', 3, 2, NULL),
  ('SK150760', '重睑成形术', '["双眼皮手术"]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150759', 4, 2, NULL),
  ('SK150761', '隆鼻与鼻整形术', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150759', 4, 2, NULL),
  ('SK150762', '眼袋整复术', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150759', 4, 2, NULL),
  ('SK150763', '面部吸脂与体型雕塑', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150759', 4, 2, NULL),
  ('SK150764', '隆乳术与乳房整形', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150759', 4, 2, NULL),
  ('SK150765', '埋线提升技术', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150759', 4, 2, NULL),
  ('SK150766', '瘢痕修复与整形', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150759', 4, 2, NULL),
  ('SK150767', '自体脂肪填充技术', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150759', 4, 2, NULL),
  ('SK150768', '毛发移植技术', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150759', 4, 2, NULL),
  ('SK150769', '微创注射与光电治疗', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150754', 3, 2, NULL),
  ('SK150770', '肉毒素注射技术', '["除皱瘦脸注射"]', 'SKILL', NULL, '["JC-166CXSZC9U","JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150769', 4, 2, NULL),
  ('SK150771', '玻尿酸填充注射', '["透明质酸填充"]', 'SKILL', NULL, '["JC-166CXSZC9U","JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150769', 4, 2, NULL),
  ('SK150772', '激光美容治疗', '["光子嫩肤"]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150769', 4, 2, NULL),
  ('SK150773', '射频与超声紧肤治疗', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150769', 4, 2, NULL),
  ('SK150774', '冷冻与化学剥脱治疗', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150769', 4, 2, NULL),
  ('SK150775', '医美安全与合规', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150754', 3, 2, NULL),
  ('SK150776', '医美手术适应证评估', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150775', 4, 2, NULL),
  ('SK150777', '医美知情同意与期望管理', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'MINED', 'SK150775', 4, 2, '[993000011]'),
  ('SK150778', '医美项目分级管理执行', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'MINED', 'SK150775', 4, 2, '[993000012]'),
  ('SK150779', '医美术前检查与禁忌筛查', '[]', 'SKILL', NULL, '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150775', 4, 2, NULL),
  ('SK150780', '医美并发症识别与处理', '["血管栓塞急救"]', 'SKILL', NULL, '["JC-166CXSZC9U","JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150775', 4, 2, NULL),
  ('EXP150781', '有三级或四级医美项目主刀经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主刀完成三级或四级美容外科项目二十例以上"}', '["JC-166CXSZC9U"]', 'LLM_GEN', 'SK150759', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150759 整形美容手术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150760 重睑成形术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150761 隆鼻与鼻整形术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150762 眼袋整复术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150763 面部吸脂与体型雕塑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150764 隆乳术与乳房整形 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150765 埋线提升技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150766 瘢痕修复与整形 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150767 自体脂肪填充技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150768 毛发移植技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150769 微创注射与光电治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150770 肉毒素注射技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150771 玻尿酸填充注射 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150772 激光美容治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150773 射频与超声紧肤治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150774 冷冻与化学剥脱治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150775 医美安全与合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150776 医美手术适应证评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150779 医美术前检查与禁忌筛查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150780 医美并发症识别与处理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150781 有三级或四级医美项目主刀经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 美容皮肤科医生（职位码: JC-21GL6HGTU6）| 2026-11-29 | 编码区间 SK150782~EXP150799 | 来源清单 [993000011] 医疗美容服务管理办法 | 原卫生部令第19号 | https://www.nhc.gov.cn/wjw/c100221/202201/d7e8fa33a26b425da98d69fb04191699.shtml | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150782', '皮肤美容治疗', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150754', 3, 2, NULL),
  ('SK150783', '痤疮与痘印综合治疗', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150782', 4, 2, NULL),
  ('SK150784', '色素性皮肤病诊疗', '["黄褐斑雀斑治疗"]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150782', 4, 2, NULL),
  ('SK150785', '敏感肌与屏障修复治疗', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150782', 4, 2, NULL),
  ('SK150786', '痤疮瘢痕与点阵激光治疗', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150782', 4, 2, NULL),
  ('SK150787', '毛发疾病与脱发治疗', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150782', 4, 2, NULL),
  ('SK150788', '果酸与化学焕肤', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150782', 4, 2, NULL),
  ('SK150789', '皮肤外科小手术', '["皮肤肿物切除"]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150782', 4, 2, NULL),
  ('SK150790', '光电与注射美容', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150754', 3, 2, NULL),
  ('SK150791', '水光针治疗技术', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150790', 4, 2, NULL),
  ('SK150792', '光子嫩肤操作', '["IPL治疗"]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150790', 4, 2, NULL),
  ('SK150793', '点阵激光操作', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150790', 4, 2, NULL),
  ('SK150794', '皮秒激光治疗', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150790', 4, 2, NULL),
  ('SK150795', '射频美容治疗', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150790', 4, 2, NULL),
  ('SK150796', '医美皮肤评估与方案设计', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150782', 4, 2, NULL),
  ('SK150797', '医美治疗记录与随访', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6"]', 'MINED', 'SK150782', 4, 2, '[993000011]'),
  ('SK150798', '皮肤镜检查', '[]', 'SKILL', NULL, '["JC-21GL6HGTU6","JC-187I03943M"]', 'LLM_GEN', 'SK150782', 4, 2, NULL),
  ('EXP150799', '有皮肤美容光电治疗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立操作两种以上光电设备并累计治疗五百人次"}', '["JC-21GL6HGTU6"]', 'LLM_GEN', 'SK150790', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150782 皮肤美容治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150783 痤疮与痘印综合治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150784 色素性皮肤病诊疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150785 敏感肌与屏障修复治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150786 痤疮瘢痕与点阵激光治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150787 毛发疾病与脱发治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150788 果酸与化学焕肤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150789 皮肤外科小手术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150790 光电与注射美容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150791 水光针治疗技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150792 光子嫩肤操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150793 点阵激光操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150794 皮秒激光治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150795 射频美容治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150796 医美皮肤评估与方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150798 皮肤镜检查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150799 有皮肤美容光电治疗经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 皮肤科医师（职位码: JC-187I03943M）| 2026-11-29 | 编码区间 SK150800~EXP150819 | 来源清单 [993000013] 化妆品监督管理条例 | 国务院令第727号 | https://www.gov.cn/zhengce/ | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150800', '皮肤病诊疗', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150754', 3, 2, NULL),
  ('SK150801', '常见皮肤病诊断治疗', '["湿疹皮炎银屑病"]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL),
  ('SK150802', '荨麻疹与过敏性疾病诊疗', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL),
  ('SK150803', '银屑病系统治疗管理', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL),
  ('SK150804', '大疱性疾病诊治', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL),
  ('SK150805', '皮肤肿瘤与痣评估', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL),
  ('SK150806', '真菌性皮肤病诊治', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL),
  ('SK150807', '性传播疾病诊治', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL),
  ('SK150808', '皮肤病长期随访管理', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL),
  ('SK150809', '皮肤检查与治疗技术', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150754', 3, 2, NULL),
  ('SK150810', '皮肤组织活检操作', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150809', 4, 2, NULL),
  ('SK150811', '过敏原检测解读', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150809', 4, 2, NULL),
  ('SK150812', '光动力治疗应用', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150809', 4, 2, NULL),
  ('SK150813', '紫外线治疗应用', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150809', 4, 2, NULL),
  ('SK150814', '糖皮质激素皮肤科合理应用', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150809', 4, 2, NULL),
  ('SK150815', '皮肤科急诊处理', '["重症药疹处理"]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150809', 4, 2, NULL),
  ('SK150816', '患者皮肤护理教育', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL),
  ('SK150817', '化妆品不良反应识别', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'MINED', 'SK150809', 4, 2, '[993000013]'),
  ('SK150818', '皮肤病病历书写', '[]', 'SKILL', NULL, '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL),
  ('EXP150819', '有皮肤科独立门诊经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立出皮肤科门诊一年以上且日均接诊二十人次以上"}', '["JC-187I03943M"]', 'LLM_GEN', 'SK150800', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150800 皮肤病诊疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150801 常见皮肤病诊断治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150802 荨麻疹与过敏性疾病诊疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150803 银屑病系统治疗管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150804 大疱性疾病诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150805 皮肤肿瘤与痣评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150806 真菌性皮肤病诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150807 性传播疾病诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150808 皮肤病长期随访管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150809 皮肤检查与治疗技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150810 皮肤组织活检操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150811 过敏原检测解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150812 光动力治疗应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150813 紫外线治疗应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150814 糖皮质激素皮肤科合理应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150815 皮肤科急诊处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150816 患者皮肤护理教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150818 皮肤病病历书写 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150819 有皮肤科独立门诊经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 口腔种植医师（职位码: JC-13WICUMRPV）| 2026-11-29 | 编码区间 SK150820~EXP150842 | 来源清单 | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150820', '种植外科', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150755', 3, 2, NULL),
  ('SK150821', '种植术前评估与影像判读', '["CBCT判读"]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('SK150822', '种植体植入手术', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('SK150823', '骨增量与骨移植技术', '["GBR骨粉"]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('SK150824', '上颌窦提升术', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('SK150825', '即刻种植技术', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('SK150826', '种植二期手术与愈合基台', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('SK150827', '微创拔牙技术', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('SK150828', '牙周治疗基础', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('SK150829', '拔牙与牙槽外科', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('SK150830', '种植修复', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150755', 3, 2, NULL),
  ('SK150831', '种植上部修复取模', '["印模技术"]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150830', 4, 2, NULL),
  ('SK150832', '种植咬合设计与调合', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150830', 4, 2, NULL),
  ('SK150833', '数字化导板种植', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150830', 4, 2, NULL),
  ('SK150834', '种植方案与修复设计', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150830', 4, 2, NULL),
  ('SK150835', '材料粘接技术', '["粘接修复"]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150830', 4, 2, NULL),
  ('SK150836', '种植并发症处理', '["种植体周围炎"]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('SK150837', '口腔诊疗通用技术', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150755', 3, 2, NULL),
  ('SK150838', '种植患者全身评估', '["系统病筛查"]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150837', 4, 2, NULL),
  ('SK150839', '局部麻醉技术', '[]', 'SKILL', NULL, '["JC-13WICUMRPV","JC-1OJ44JTIW","JC-2DO12T62EM"]', 'LLM_GEN', 'SK150837', 4, 2, NULL),
  ('SK150840', '口腔诊疗知情同意', '[]', 'SKILL', NULL, '["JC-13WICUMRPV","JC-1OJ44JTIW","JC-2DO12T62EM"]', 'LLM_GEN', 'SK150837', 4, 2, NULL),
  ('SK150841', '种植术后医嘱与随访', '[]', 'SKILL', NULL, '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150820', 4, 2, NULL),
  ('EXP150842', '有独立完成种植修复全流程经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成种植体植入到上部修复全流程三十例以上"}', '["JC-13WICUMRPV"]', 'LLM_GEN', 'SK150830', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150820 种植外科 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150821 种植术前评估与影像判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150822 种植体植入手术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150823 骨增量与骨移植技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150824 上颌窦提升术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150825 即刻种植技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150826 种植二期手术与愈合基台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150827 微创拔牙技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150828 牙周治疗基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150829 拔牙与牙槽外科 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150830 种植修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150831 种植上部修复取模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150832 种植咬合设计与调合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150833 数字化导板种植 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150834 种植方案与修复设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150835 材料粘接技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150836 种植并发症处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150837 口腔诊疗通用技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150838 种植患者全身评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150839 局部麻醉技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150840 口腔诊疗知情同意 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150841 种植术后医嘱与随访 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150842 有独立完成种植修复全流程经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 正畸医生（职位码: JC-1OJ44JTIW）| 2026-11-29 | 编码区间 SK150843~EXP150861 | 来源清单 | 覆盖: 22条(新19+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150843', '正畸诊断设计', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150755', 3, 2, NULL),
  ('SK150844', '正畸病例分析与诊断', '["头影测量"]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150843', 4, 2, NULL),
  ('SK150845', '正畸方案设计', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150843', 4, 2, NULL),
  ('SK150846', '正畸-正颌联合方案', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150843', 4, 2, NULL),
  ('SK150847', '正畸牙周风险评估', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150843', 4, 2, NULL),
  ('SK150848', '正畸治疗技术', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150755', 3, 2, NULL),
  ('SK150849', '固定矫治技术', '["托槽矫治"]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL),
  ('SK150850', '隐形矫治技术', '["无托槽隐形矫治"]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL),
  ('SK150851', '早期矫治与生长改良', '["儿童早期矫治"]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL),
  ('SK150852', '正畸支抗技术', '["微种植钉支抗"]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL),
  ('SK150853', '保持器设计与佩戴指导', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL),
  ('SK150854', '正畸弓丝弯制', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL),
  ('SK150855', '正畸附件粘接', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL),
  ('SK150856', '正畸复诊调整与跟踪', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL),
  ('SK150857', '正畸并发症处理', '["牙根吸收脱矿处理"]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL),
  ('SK150858', '正畸材料选择与管理', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL),
  ('SK150859', '口腔影像学检查判读', '["曲面断层判读"]', 'SKILL', NULL, '["JC-1OJ44JTIW","JC-2DO12T62EM"]', 'LLM_GEN', 'SK150843', 4, 2, NULL),
  ('SK150860', '儿童口腔行为诱导', '[]', 'SKILL', NULL, '["JC-1OJ44JTIW","JC-2DO12T62EM"]', 'LLM_GEN', 'SK150843', 4, 2, NULL),
  ('EXP150861', '有全程完成正畸病例经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成从诊断到保持的全疗程正畸病例二十例以上"}', '["JC-1OJ44JTIW"]', 'LLM_GEN', 'SK150848', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150843 正畸诊断设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150844 正畸病例分析与诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150845 正畸方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150846 正畸-正颌联合方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150847 正畸牙周风险评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150848 正畸治疗技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150849 固定矫治技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150850 隐形矫治技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150851 早期矫治与生长改良 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150852 正畸支抗技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150853 保持器设计与佩戴指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150854 正畸弓丝弯制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150855 正畸附件粘接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150856 正畸复诊调整与跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150857 正畸并发症处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150858 正畸材料选择与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150859 口腔影像学检查判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150860 儿童口腔行为诱导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150861 有全程完成正畸病例经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 口腔科主治医师（职位码: JC-2DO12T62EM）| 2026-11-29 | 编码区间 SK150862~EXP150878 | 来源清单 | 覆盖: 22条(新17+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150862', '口腔综合诊疗', '[]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150755', 3, 2, NULL),
  ('SK150863', '龋病充填治疗', '["补牙"]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('SK150864', '根管治疗技术', '["牙体牙髓治疗"]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('SK150865', '牙周系统治疗', '[]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('SK150866', '儿童牙病治疗', '[]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('SK150867', '口腔黏膜病诊治', '[]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('SK150868', '牙列缺损固定修复', '["冠桥修复"]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('SK150869', '活动义齿修复', '[]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('SK150870', '全口义齿修复', '[]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('SK150871', '牙美白与贴面美学修复', '[]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('SK150872', '口腔预防与洁治', '["洗牙涂氟"]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('SK150873', '口腔外科与急诊', '[]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150755', 3, 2, NULL),
  ('SK150874', '复杂牙拔除', '["阻生齿拔除"]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150873', 4, 2, NULL),
  ('SK150875', '口腔颌面外伤处理', '[]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150873', 4, 2, NULL),
  ('SK150876', '口腔急诊处理', '["急性牙痛处置"]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150873', 4, 2, NULL),
  ('SK150877', '口腔门诊病历书写', '[]', 'SKILL', NULL, '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL),
  ('EXP150878', '有口腔全科诊疗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成口腔全科各亚类诊疗且累计门诊病例一千例以上"}', '["JC-2DO12T62EM"]', 'LLM_GEN', 'SK150862', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150862 口腔综合诊疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150863 龋病充填治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150864 根管治疗技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150865 牙周系统治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150866 儿童牙病治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150867 口腔黏膜病诊治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150868 牙列缺损固定修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150869 活动义齿修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150870 全口义齿修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150871 牙美白与贴面美学修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150872 口腔预防与洁治 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150873 口腔外科与急诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150874 复杂牙拔除 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150875 口腔颌面外伤处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150876 口腔急诊处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150877 口腔门诊病历书写 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150878 有口腔全科诊疗经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 医美护士（职位码: JC-14AD637HGF）| 2026-11-29 | 编码区间 SK150879~EXP150898 | 来源清单 [993000011] 医疗美容服务管理办法 | 原卫生部令第19号 | https://www.nhc.gov.cn/wjw/c100221/202201/d7e8fa33a26b425da98d69fb04191699.shtml | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150879', '医美护理操作', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150756', 3, 2, NULL),
  ('SK150880', '医美术前准备与核对', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150879', 4, 2, NULL),
  ('SK150881', '激光治疗护理配合', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150879', 4, 2, NULL),
  ('SK150882', '注射治疗护理配合', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150879', 4, 2, NULL),
  ('SK150883', '皮肤检测仪操作', '["VISIA检测"]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150879', 4, 2, NULL),
  ('SK150884', '面部清洁与导入护理', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150879', 4, 2, NULL),
  ('SK150885', '医美用药核对与配置', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150879', 4, 2, NULL),
  ('SK150886', '医美设备清洁与消毒', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'MINED', 'SK150879', 4, 2, '[993000011]'),
  ('SK150887', '术后恢复护理', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150756', 3, 2, NULL),
  ('SK150888', '术后冷敷与舒缓护理', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150887', 4, 2, NULL),
  ('SK150889', '医美术后皮肤修复指导', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150887', 4, 2, NULL),
  ('SK150890', '医美治疗后不良反应观察', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150887', 4, 2, NULL),
  ('SK150891', '医美换药与拆线配合', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150887', 4, 2, NULL),
  ('SK150892', '吸脂术后塑身衣指导', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150887', 4, 2, NULL),
  ('SK150893', '鼻整形术后护理', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150887', 4, 2, NULL),
  ('SK150894', '眼部整形术后护理', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150887', 4, 2, NULL),
  ('SK150895', '术后随访与回访管理', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150887', 4, 2, NULL),
  ('SK150896', '医美顾客档案管理', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150879', 4, 2, NULL),
  ('SK150897', '顾客隐私保护', '[]', 'SKILL', NULL, '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150879', 4, 2, NULL),
  ('EXP150898', '有医美手术护理配合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"配合美容外科或皮肤美容治疗累计三百人次以上"}', '["JC-14AD637HGF"]', 'LLM_GEN', 'SK150879', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150879 医美护理操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150880 医美术前准备与核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150881 激光治疗护理配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150882 注射治疗护理配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150883 皮肤检测仪操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150884 面部清洁与导入护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150885 医美用药核对与配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150887 术后恢复护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150888 术后冷敷与舒缓护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150889 医美术后皮肤修复指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150890 医美治疗后不良反应观察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150891 医美换药与拆线配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150892 吸脂术后塑身衣指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150893 鼻整形术后护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150894 眼部整形术后护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150895 术后随访与回访管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150896 医美顾客档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150897 顾客隐私保护 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150898 有医美手术护理配合经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 口腔护士（职位码: JC-1D94EPQ2MB）| 2026-11-29 | 编码区间 SK150899~EXP150918 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ | 覆盖: 22条(新20+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150899', '口腔椅旁配合', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150755', 3, 2, NULL),
  ('SK150900', '口腔四手操作配合', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL),
  ('SK150901', '种植手术椅旁配合', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL),
  ('SK150902', '正畸治疗椅旁配合', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL),
  ('SK150903', '口腔材料调拌技术', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL),
  ('SK150904', '印模材料调制', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL),
  ('SK150905', '口腔X光拍片配合', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL),
  ('SK150906', '拔牙术后护理指导', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL),
  ('SK150907', '术后疼痛与出血观察', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL),
  ('SK150908', '口腔消毒与门诊支持', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150755', 3, 2, NULL),
  ('SK150909', '口腔器械消毒与灭菌', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'MINED', 'SK150908', 4, 2, '[993000009]'),
  ('SK150910', '器械养护与设备日检', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150908', 4, 2, NULL),
  ('SK150911', '诊疗环境清洁消毒', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150908', 4, 2, NULL),
  ('SK150912', '急救药品与设备检查', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150908', 4, 2, NULL),
  ('SK150913', '口腔诊所耗材管理', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150908', 4, 2, NULL),
  ('SK150914', '口腔门诊预约与随访', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150908', 4, 2, NULL),
  ('SK150915', '口腔门诊病历资料整理', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150908', 4, 2, NULL),
  ('SK150916', '患者口腔健康宣教', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL),
  ('SK150917', '儿童就诊行为引导', '[]', 'SKILL', NULL, '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL),
  ('EXP150918', '有口腔四手操作与消毒经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成四手操作配合一年以上并负责器械消毒管理"}', '["JC-1D94EPQ2MB"]', 'LLM_GEN', 'SK150899', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150899 口腔椅旁配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150900 口腔四手操作配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150901 种植手术椅旁配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150902 正畸治疗椅旁配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150903 口腔材料调拌技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150904 印模材料调制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150905 口腔X光拍片配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150906 拔牙术后护理指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150907 术后疼痛与出血观察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150908 口腔消毒与门诊支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150910 器械养护与设备日检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150911 诊疗环境清洁消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150912 急救药品与设备检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150913 口腔诊所耗材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150914 口腔门诊预约与随访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150915 口腔门诊病历资料整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150916 患者口腔健康宣教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150917 儿童就诊行为引导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150918 有口腔四手操作与消毒经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 门诊前台护士（职位码: JC-24BFYTR9DR）| 2026-11-29 | 编码区间 SK150919~EXP150940 | 来源清单 | 覆盖: 23条(新22+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150919', '前台接待服务', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150756', 3, 2, NULL),
  ('SK150920', '门诊导诊与分诊', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150919', 4, 2, NULL),
  ('SK150921', '顾客接待与咨询分流', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150919', 4, 2, NULL),
  ('SK150922', '挂号收费引导', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150919', 4, 2, NULL),
  ('SK150923', '收银与结算操作', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150919', 4, 2, NULL),
  ('SK150924', '会员系统操作', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150919', 4, 2, NULL),
  ('SK150925', '顾客信息登记与隐私保护', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150919', 4, 2, NULL),
  ('SK150926', '礼仪与服务标准执行', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150919', 4, 2, NULL),
  ('SK150927', '预约与秩序管理', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150756', 3, 2, NULL),
  ('SK150928', '电话与网络预约管理', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150927', 4, 2, NULL),
  ('SK150929', '候诊秩序与叫号管理', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150927', 4, 2, NULL),
  ('SK150930', '术后顾客回访', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150927', 4, 2, NULL),
  ('SK150931', '交接班与日报', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150927', 4, 2, NULL),
  ('SK150932', '门店支持', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150756', 3, 2, NULL),
  ('SK150933', '医美项目价目咨询', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150932', 4, 2, NULL),
  ('SK150934', '前台投诉初步安抚', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150932', 4, 2, NULL),
  ('SK150935', '门店库存与物资领用', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150932', 4, 2, NULL),
  ('SK150936', '门店卫生与环境维护', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150932', 4, 2, NULL),
  ('SK150937', '活动物料与海报布置', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150932', 4, 2, NULL),
  ('SK150938', '异常事件上报', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150932', 4, 2, NULL),
  ('SK150939', '急救流程配合', '[]', 'SKILL', NULL, '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150932', 4, 2, NULL),
  ('EXP150940', '有前台接待与客户服务经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"从事医疗或服务行业前台接待一年以上"}', '["JC-24BFYTR9DR"]', 'LLM_GEN', 'SK150919', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150919 前台接待服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150920 门诊导诊与分诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150921 顾客接待与咨询分流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150922 挂号收费引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150923 收银与结算操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150924 会员系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150925 顾客信息登记与隐私保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150926 礼仪与服务标准执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150927 预约与秩序管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150928 电话与网络预约管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150929 候诊秩序与叫号管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150930 术后顾客回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150931 交接班与日报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150932 门店支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150933 医美项目价目咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150934 前台投诉初步安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150935 门店库存与物资领用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150936 门店卫生与环境维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150937 活动物料与海报布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150938 异常事件上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150939 急救流程配合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150940 有前台接待与客户服务经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 口腔门诊综合经理（职位码: JC-1MGWL0OE0G）| 2026-11-29 | 编码区间 SK150941~EXP150961 | 来源清单 [993000009] 医院感染管理办法 | 原卫生部 | https://www.nhc.gov.cn/wjw/c100221/ [993000011] 医疗美容服务管理办法 | 原卫生部令第19号 | https://www.nhc.gov.cn/wjw/c100221/202201/d7e8fa33a26b425da98d69fb04191699.shtml | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150941', '门诊经营管理', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150757', 3, 2, NULL),
  ('SK150942', '口腔门诊运营管理', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('SK150943', '门诊业绩目标与预算管理', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('SK150944', '医生排班与人力调配', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('SK150945', '门诊数据报表分析', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('SK150946', '口腔新店筹建支持', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('SK150947', '老客户维护与转介绍机制', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('SK150948', '客户流失分析与挽回', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('SK150949', '质量合规与供应链', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150757', 3, 2, NULL),
  ('SK150950', '感染控制制度落实', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'MINED', 'SK150949', 4, 2, '[993000009]'),
  ('SK150951', '医疗质量与安全管理', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150949', 4, 2, NULL),
  ('SK150952', '医疗纠纷预防与处理', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150949', 4, 2, NULL),
  ('SK150953', '医疗广告合规审查', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'MINED', 'SK150949', 4, 2, '[993000011]'),
  ('SK150954', '牙椅与设备采购管理', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150949', 4, 2, NULL),
  ('SK150955', '供应商与耗材议价', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150949', 4, 2, NULL),
  ('SK150956', '口腔门诊收费与定价管理', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150949', 4, 2, NULL),
  ('SK150957', '门诊市场活动策划', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('SK150958', '团队培训与绩效考核', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('SK150959', '转诊与异业合作管理', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('SK150960', '门店标准化SOP建设', '[]', 'SKILL', NULL, '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL),
  ('EXP150961', '有门诊或诊所经营管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责门诊或诊所整体经营两年以上并实现业绩增长"}', '["JC-1MGWL0OE0G"]', 'LLM_GEN', 'SK150941', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150941 门诊经营管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150942 口腔门诊运营管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150943 门诊业绩目标与预算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150944 医生排班与人力调配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150945 门诊数据报表分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150946 口腔新店筹建支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150947 老客户维护与转介绍机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150948 客户流失分析与挽回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150949 质量合规与供应链 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150951 医疗质量与安全管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150952 医疗纠纷预防与处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150954 牙椅与设备采购管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150955 供应商与耗材议价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150956 口腔门诊收费与定价管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150957 门诊市场活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150958 团队培训与绩效考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150959 转诊与异业合作管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150960 门店标准化SOP建设 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150961 有门诊或诊所经营管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 医美客户经理（职位码: JC-1ZH3U5O3NW）| 2026-11-29 | 编码区间 SK150962~EXP150981 | 来源清单 [993000011] 医疗美容服务管理办法 | 原卫生部令第19号 | https://www.nhc.gov.cn/wjw/c100221/202201/d7e8fa33a26b425da98d69fb04191699.shtml | 覆盖: 23条(新20+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150962', '客户开发与维护', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150757', 3, 2, NULL),
  ('SK150963', '医美客户开发与维护', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150962', 4, 2, NULL),
  ('SK150964', '客户消费心理分析', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150962', 4, 2, NULL),
  ('SK150965', '会员体系运营', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150962', 4, 2, NULL),
  ('SK150966', '客户生日与节点营销', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150962', 4, 2, NULL),
  ('SK150967', '老带新转介绍激励', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150962', 4, 2, NULL),
  ('SK150968', '私域社群运营', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150962', 4, 2, NULL),
  ('SK150969', '客户分层管理', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150962', 4, 2, NULL),
  ('SK150970', '医美服务转化', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150757', 3, 2, NULL),
  ('SK150971', '医美项目方案讲解', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150970', 4, 2, NULL),
  ('SK150972', '医美套餐设计与促销', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150970', 4, 2, NULL),
  ('SK150973', '医美分期与付款引导', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150970', 4, 2, NULL),
  ('SK150974', '客户档案与消费记录管理', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150970', 4, 2, NULL),
  ('SK150975', '跨部门服务协调', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150970', 4, 2, NULL),
  ('SK150976', '售后与风险管理', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150757', 3, 2, NULL),
  ('SK150977', '医美纠纷初步处理', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150976', 4, 2, NULL),
  ('SK150978', '客户投诉升级处理', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150976', 4, 2, NULL),
  ('SK150979', '医美术后关怀服务', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150976', 4, 2, NULL),
  ('SK150980', '医美合规宣传边界把握', '[]', 'SKILL', NULL, '["JC-1ZH3U5O3NW"]', 'MINED', 'SK150976', 4, 2, '[993000011]'),
  ('EXP150981', '有医美或高端服务客户管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"管理会员客户两百人以上并保持年度复购率达标"}', '["JC-1ZH3U5O3NW"]', 'LLM_GEN', 'SK150962', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150962 客户开发与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150963 医美客户开发与维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150964 客户消费心理分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150965 会员体系运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150966 客户生日与节点营销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150967 老带新转介绍激励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150968 私域社群运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150969 客户分层管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150970 医美服务转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150971 医美项目方案讲解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150972 医美套餐设计与促销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150973 医美分期与付款引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150974 客户档案与消费记录管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150975 跨部门服务协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150976 售后与风险管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150977 医美纠纷初步处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150978 客户投诉升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150979 医美术后关怀服务 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP150981 有医美或高端服务客户管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 医美销售经理（职位码: JC-1045O8AG0V）| 2026-11-29 | 编码区间 SK150982~EXP151002 | 来源清单 [993000011] 医疗美容服务管理办法 | 原卫生部令第19号 | https://www.nhc.gov.cn/wjw/c100221/202201/d7e8fa33a26b425da98d69fb04191699.shtml | 覆盖: 22条(新21+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK150982', '渠道拓展', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150757', 3, 2, NULL),
  ('SK150983', '医美渠道拓展与管理', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150982', 4, 2, NULL),
  ('SK150984', '渠道合作商谈判', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150982', 4, 2, NULL),
  ('SK150985', '异业联盟合作', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150982', 4, 2, NULL),
  ('SK150986', '医美机构客户拜访', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150982', 4, 2, NULL),
  ('SK150987', '行业展会与拓客', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150982', 4, 2, NULL),
  ('SK150988', '渠道价格与返点政策设计', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150982', 4, 2, NULL),
  ('SK150989', '渠道冲突与串货处理', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150982', 4, 2, NULL),
  ('SK150990', '销售管理', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150757', 3, 2, NULL),
  ('SK150991', '销售目标分解与追踪', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK150992', '销售团队组建与培训', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK150993', '业绩数据分析和复盘', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK150994', '客户资源分配管理', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK150995', '回款与账期管理', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK150996', '医美市场活动执行', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK150997', '大客户方案定制', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK150998', '渠道商务合同管理', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK150999', '销售话术与培训体系', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK151000', 'CRM系统使用', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK151001', '医美合规营销管理', '[]', 'SKILL', NULL, '["JC-1045O8AG0V"]', 'MINED', 'SK150990', 4, 2, '[993000011]'),
  ('EXP151002', '有医美或消费医疗销售管理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"带销售团队完成年度业绩目标两年以上"}', '["JC-1045O8AG0V"]', 'LLM_GEN', 'SK150990', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK150982 渠道拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150983 医美渠道拓展与管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150984 渠道合作商谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150985 异业联盟合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150986 医美机构客户拜访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150987 行业展会与拓客 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150988 渠道价格与返点政策设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150989 渠道冲突与串货处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150990 销售管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150991 销售目标分解与追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150992 销售团队组建与培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150993 业绩数据分析和复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150994 客户资源分配管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150995 回款与账期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150996 医美市场活动执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150997 大客户方案定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150998 渠道商务合同管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK150999 销售话术与培训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151000 CRM系统使用 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151002 有医美或消费医疗销售管理经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 口腔KA大客户销售经理（职位码: JC-2AGVJWL5BF）| 2026-11-29 | 编码区间 SK151003~EXP151025 | 来源清单 | 覆盖: 23条(新23+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151003', '口腔KA客户开发', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK150757', 3, 2, NULL),
  ('SK151004', '口腔连锁客户开发', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151003', 4, 2, NULL),
  ('SK151005', '客户年度框架协议谈判', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151003', 4, 2, NULL),
  ('SK151006', '新客户资质审核', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151003', 4, 2, NULL),
  ('SK151007', '客户档案与拜访计划', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151003', 4, 2, NULL),
  ('SK151008', '客户临床需求分析', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151003', 4, 2, NULL),
  ('SK151009', '投标与商务', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK150757', 3, 2, NULL),
  ('SK151010', '大客户采购流程管理', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151009', 4, 2, NULL),
  ('SK151011', '口腔设备与耗材投标', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151009', 4, 2, NULL),
  ('SK151012', '招投标文件撰写', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151009', 4, 2, NULL),
  ('SK151013', '学术会议支持客户', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151009', 4, 2, NULL),
  ('SK151014', '口腔产品演示与培训', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151009', 4, 2, NULL),
  ('SK151015', '交付与服务', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK150757', 3, 2, NULL),
  ('SK151016', '库存与配送协调', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151015', 4, 2, NULL),
  ('SK151017', '售后问题协调处理', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151015', 4, 2, NULL),
  ('SK151018', '回款与合同风险管理', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151015', 4, 2, NULL),
  ('SK151019', '内部报价与审批协调', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151015', 4, 2, NULL),
  ('SK151020', '行业政策与集采跟踪', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151009', 4, 2, NULL),
  ('SK151021', '展会与市场推广支持', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151003', 4, 2, NULL),
  ('SK151022', '竞品价格与策略分析', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151009', 4, 2, NULL),
  ('SK151023', '季度销售预测', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK150990', 4, 2, NULL),
  ('SK151024', '团队资源协同', '[]', 'SKILL', NULL, '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151015', 4, 2, NULL),
  ('EXP151025', '有口腔或医疗渠道大客户销售经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"服务连锁口腔或医疗机构大客户三年以上并保持续约"}', '["JC-2AGVJWL5BF"]', 'LLM_GEN', 'SK151003', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151003 口腔KA客户开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151004 口腔连锁客户开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151005 客户年度框架协议谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151006 新客户资质审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151007 客户档案与拜访计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151008 客户临床需求分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151009 投标与商务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151010 大客户采购流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151011 口腔设备与耗材投标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151012 招投标文件撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151013 学术会议支持客户 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151014 口腔产品演示与培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151015 交付与服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151016 库存与配送协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151017 售后问题协调处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151018 回款与合同风险管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151019 内部报价与审批协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151020 行业政策与集采跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151021 展会与市场推广支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151022 竞品价格与策略分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151023 季度销售预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151024 团队资源协同 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151025 有口腔或医疗渠道大客户销售经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 美容顾问（职位码: LI-B20GG40YD）| 2026-11-29 | 编码区间 SK151026~EXP151045 | 来源清单 [993000011] 医疗美容服务管理办法 | 原卫生部令第19号 | https://www.nhc.gov.cn/wjw/c100221/202201/d7e8fa33a26b425da98d69fb04191699.shtml | 覆盖: 21条(新20+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151026', '美学咨询设计', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK150758', 3, 2, NULL),
  ('SK151027', '顾客美学分析与设计', '["面部美学评估"]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151026', 4, 2, NULL),
  ('SK151028', '皮肤状态分析与方案定制', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151026', 4, 2, NULL),
  ('SK151029', '医美项目组合推荐', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151026', 4, 2, NULL),
  ('SK151030', '医美项目价格解释', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151026', 4, 2, NULL),
  ('SK151031', '术前顾客心理疏导', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151026', 4, 2, NULL),
  ('SK151032', '医美风险如实告知', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'MINED', 'SK151026', 4, 2, '[993000011]'),
  ('SK151033', '案例照片管理合规', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'MINED', 'SK151026', 4, 2, '[993000011]'),
  ('SK151034', '客户服务转化', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK150758', 3, 2, NULL),
  ('SK151035', '顾客需求挖掘', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151034', 4, 2, NULL),
  ('SK151036', '现场咨询转化技巧', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151034', 4, 2, NULL),
  ('SK151037', '客户异议与疑虑处理', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151034', 4, 2, NULL),
  ('SK151038', '术后效果管理与复购引导', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151034', 4, 2, NULL),
  ('SK151039', '到店体验动线引导', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151034', 4, 2, NULL),
  ('SK151040', '客户流失预警跟进', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151034', 4, 2, NULL),
  ('SK151041', '咨询记录与CRM维护', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151034', 4, 2, NULL),
  ('SK151042', '团队协作接诊流程', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151034', 4, 2, NULL),
  ('SK151043', '竞品项目对比知识', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151026', 4, 2, NULL),
  ('SK151044', '医美行业知识更新', '[]', 'SKILL', NULL, '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151026', 4, 2, NULL),
  ('EXP151045', '有医美咨询高转化经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"月度咨询到店转化率持续高于团队均值且连续半年"}', '["LI-B20GG40YD"]', 'LLM_GEN', 'SK151034', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151026 美学咨询设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151027 顾客美学分析与设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151028 皮肤状态分析与方案定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151029 医美项目组合推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151030 医美项目价格解释 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151031 术前顾客心理疏导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151034 客户服务转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151035 顾客需求挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151036 现场咨询转化技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151037 客户异议与疑虑处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151038 术后效果管理与复购引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151039 到店体验动线引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151040 客户流失预警跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151041 咨询记录与CRM维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151042 团队协作接诊流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151043 竞品项目对比知识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151044 医美行业知识更新 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151045 有医美咨询高转化经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 美容产品培训讲师（职位码: JC-2GHNWRPEIX）| 2026-11-29 | 编码区间 SK151046~EXP151067 | 来源清单 [993000011] 医疗美容服务管理办法 | 原卫生部令第19号 | https://www.nhc.gov.cn/wjw/c100221/202201/d7e8fa33a26b425da98d69fb04191699.shtml | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151046', '培训开发', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK150758', 3, 2, NULL),
  ('SK151047', '美容产品知识培训设计', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151046', 4, 2, NULL),
  ('SK151048', '培训课程开发', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151046', 4, 2, NULL),
  ('SK151049', '培训效果评估', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151046', 4, 2, NULL),
  ('SK151050', '操作SOP手册编写', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151046', 4, 2, NULL),
  ('SK151051', '线上培训课程制作', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151046', 4, 2, NULL),
  ('SK151052', '培训教材与案例库建设', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151046', 4, 2, NULL),
  ('SK151053', '考核题库建设', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151046', 4, 2, NULL),
  ('SK151054', '专业授课', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK150758', 3, 2, NULL),
  ('SK151055', '皮肤生物学基础授课', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151056', '医美设备原理培训', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151057', '治疗操作培训与考核', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151058', '产品演示会主持', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151059', '客户单位外派培训', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151060', '新员工带教', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151061', '演讲与表达能力', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151062', 'PPT课件制作', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151063', '培训现场组织', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151064', '学员问题答疑体系', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151065', '行业新技术学习转化', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL),
  ('SK151066', '培训合规与广告边界', '[]', 'SKILL', NULL, '["JC-2GHNWRPEIX"]', 'MINED', 'SK151046', 4, 2, '[993000011]'),
  ('EXP151067', '有医美或美业培训授课经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"累计授课五十场以上且学员满意度评分优秀"}', '["JC-2GHNWRPEIX"]', 'LLM_GEN', 'SK151054', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151046 培训开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151047 美容产品知识培训设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151048 培训课程开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151049 培训效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151050 操作SOP手册编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151051 线上培训课程制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151052 培训教材与案例库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151053 考核题库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151054 专业授课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151055 皮肤生物学基础授课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151056 医美设备原理培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151057 治疗操作培训与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151058 产品演示会主持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151059 客户单位外派培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151060 新员工带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151061 演讲与表达能力 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151062 PPT课件制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151063 培训现场组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151064 学员问题答疑体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151065 行业新技术学习转化 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151067 有医美或美业培训授课经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-099 医美服务 × 职位 医学美容技术教师（职位码: JC-1STCJJMMYV）| 2026-11-29 | 编码区间 SK151068~EXP151089 | 来源清单 | 覆盖: 22条(新22+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK151068', '课程教学', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK150758', 3, 2, NULL),
  ('SK151069', '医学美容技术课程教学', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151070', '美容护肤技术实训指导', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151071', '医美美容仪器操作教学', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151072', '皮肤护理方案教学', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151073', '医学美容解剖基础授课', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151074', '教案与课程标准编写', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151075', '课堂管理与教学创新', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151076', '教学信息化工具应用', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151077', '教学质量评价改进', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151078', '实训与学生管理', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK150758', 3, 2, NULL),
  ('SK151079', '实训室设备管理', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151078', 4, 2, NULL),
  ('SK151080', '学生技能考核组织', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151078', 4, 2, NULL),
  ('SK151081', '实操安全与卫生管理', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151078', 4, 2, NULL),
  ('SK151082', '校企合作实训安排', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151078', 4, 2, NULL),
  ('SK151083', '学生实习指导', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151078', 4, 2, NULL),
  ('SK151084', '学生就业指导', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151078', 4, 2, NULL),
  ('SK151085', '职业素养与伦理教育', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151086', '岗位技能标准对接教学', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151087', '美容行业趋势融入教学', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('SK151088', '教研活动参与', '[]', 'SKILL', NULL, '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL),
  ('EXP151089', '有美容教学或培训经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"承担医学美容相关课程教学两个学期以上"}', '["JC-1STCJJMMYV"]', 'LLM_GEN', 'SK151068', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK151068 课程教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151069 医学美容技术课程教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151070 美容护肤技术实训指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151071 医美美容仪器操作教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151072 皮肤护理方案教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151073 医学美容解剖基础授课 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151074 教案与课程标准编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151075 课堂管理与教学创新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151076 教学信息化工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151077 教学质量评价改进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151078 实训与学生管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151079 实训室设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151080 学生技能考核组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151081 实操安全与卫生管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151082 校企合作实训安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151083 学生实习指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151084 学生就业指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151085 职业素养与伦理教育 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151086 岗位技能标准对接教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151087 美容行业趋势融入教学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK151088 教研活动参与 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP151089 有美容教学或培训经验 | LLM_GEN 待人工补充来源
-- 来源登记: [998300001] R4分片存量树EXPERIENCE词条回挂与JD常识补建（L1码表159条裁定+医美服务JD抽样） | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-099 医美服务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP480029~EXP480038 | 来源清单 [998300001] | 覆盖: 医美临床/消费口腔/护理恢复/机构运营/咨询美学设计 5 域新增 10 条 L2（行业限定，L1 经 11 文件关联回挂） | 缺口: 存量词条全部带行业限定词，无违规通用词
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP480029', '有注射类微整形项目操作经验', '["微整形注射经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成100例以上注射类医美项目且无严重并发症"}', '["JC-166CXSZC9U","JC-21GL6HGTU6"]', 'MINED', 'SK150754', 3, 2, '[998300001]'),
  ('EXP480030', '有医美术前评估与知情同意管理经验', '["医美术前评估经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成医美术前评估与知情同意签署流程满1年"}', '["JC-166CXSZC9U","JC-13WICUMRPV"]', 'MINED', 'SK150754', 3, 2, '[998300001]'),
  ('EXP480031', '有种植导板设计与数字化种植经验', '["数字化种植经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成20例以上数字化导板辅助种植修复"}', '["JC-13WICUMRPV"]', 'MINED', 'SK150755', 3, 2, '[998300001]'),
  ('EXP480032', '有隐形正畸方案设计与复访管理经验', '["隐形正畸经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"全程管理30例以上隐形正畸病例并按期复访"}', '["JC-1OJ44JTIW"]', 'MINED', 'SK150755', 3, 2, '[998300001]'),
  ('EXP480033', '有医美术后恢复随访与并发症处置经验', '["医美术后随访经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责术后随访体系运行满1年并独立处置常见并发症"}', '["JC-14AD637HGF","JC-166CXSZC9U"]', 'MINED', 'SK150756', 3, 2, '[998300001]'),
  ('EXP480034', '有口腔器械消毒灭菌与院感防控经验', '["口腔院感防控经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责口腔器械消毒灭菌流程满1年且院感检查零缺陷"}', '["JC-1D94EPQ2MB"]', 'MINED', 'SK150756', 3, 2, '[998300001]'),
  ('EXP480035', '有医美机构获客转化运营经验', '["医美获客运营经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"运营医美获客渠道满1年且到店转化率达标"}', '["JC-1045O8AG0V","LI-B20GG40YD"]', 'MINED', 'SK150757', 3, 2, '[998300001]'),
  ('EXP480036', '有医疗美容广告合规与资质管理经验', '["医美广告合规经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导医美机构广告与执业资质合规管理满1年且无行政处罚"}', '["JC-1MGWL0OE0G"]', 'MINED', 'SK150757', 3, 2, '[998300001]'),
  ('EXP480037', '有美学设计与方案定制经验', '["美学设计经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立输出美学设计方案并促成签约50例以上"}', '["LI-B20GG40YD"]', 'MINED', 'SK150758', 3, 2, '[998300001]'),
  ('EXP480038', '有医美客户投诉处理与客诉预防经验', '["医美客诉处理经验"]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立处理医美客户投诉30起以上并建立预防机制"}', '["JC-1ZH3U5O3NW","LI-B20GG40YD"]', 'MINED', 'SK150757', 3, 2, '[998300001]');
COMMIT;
-- [REVIEW] EXP480029 有注射类微整形项目操作经验 待人工复核
-- [REVIEW] EXP480030 有医美术前评估与知情同意管理经验 待人工复核
-- [REVIEW] EXP480031 有种植导板设计与数字化种植经验 待人工复核
-- [REVIEW] EXP480032 有隐形正畸方案设计与复访管理经验 待人工复核
-- [REVIEW] EXP480033 有医美术后恢复随访与并发症处置经验 待人工复核
-- [REVIEW] EXP480034 有口腔器械消毒灭菌与院感防控经验 待人工复核
-- [REVIEW] EXP480035 有医美机构获客转化运营经验 待人工复核
-- [REVIEW] EXP480036 有医疗美容广告合规与资质管理经验 待人工复核
-- [REVIEW] EXP480037 有美学设计与方案定制经验 待人工复核
-- [REVIEW] EXP480038 有医美客户投诉处理与客诉预防经验 待人工复核
