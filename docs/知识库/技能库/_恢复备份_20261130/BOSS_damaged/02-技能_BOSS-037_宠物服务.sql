-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-037 宠物服务 技能树 | 2026-11-29 | 新架构 Agent N6 按职位驱动抽取
-- 结构：抽取单元=04具体职位，每职位独立批次；job_families_json=04职位码数组；跨职位共享概念共用 SK 码
-- 号段 SK120001~SK150000 | 本地来源 992000001+ | 概念全局去重（主索引/前行业命中即复用）
-- =============================================================
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK121640~SK121644 | 来源清单 - | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121640', '宠物服务技能域', '["宠物服务技能树"]', 'SKILL', NULL, '["51-2F0I5POC21","LI-1JXQZ5YZT9","LI-29PJLZ5P3Q"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK121641', '宠物门店与洗护', '[]', 'SKILL', NULL, '["51-2F0I5POC21","LI-1JXQZ5YZT9","LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121640', 2, 2, NULL),
  ('SK121642', '宠物诊疗', '[]', 'SKILL', NULL, '["LI-18SOQ27MKK","IN-LXQDY3RRB","JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121640', 2, 2, NULL),
  ('SK121643', '住院与护理', '[]', 'SKILL', NULL, '["LI-AFY9OPQMV","JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121640', 2, 2, NULL),
  ('SK121644', '医技检验与药剂', '[]', 'SKILL', NULL, '["LI-2OAIBS0NAB","JC-154VGNWU35","LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121640', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK121640 宠物服务技能域 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121641 宠物门店与洗护 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121642 宠物诊疗 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121643 住院与护理 | 结构节点 LLM_GEN 待人工补充来源
-- [REVIEW] SK121644 医技检验与药剂 | 结构节点 LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 宠物服务（职位码: 51-2F0I5POC21）| 2026-11-29 | 编码区间 MED121645~EXP121817 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED121645', '犬猫洗澡与吹干造型', '["洗护造型"]', 'METHOD', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121646', '修剪指甲与清耳清肛', '["指甲清耳护理"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121647', '宠物店寄养管理', '["寄养管理"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121648', '寄养宠物喂养与活动', '["寄养喂养"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121649', '宠物健康观察与上报', '["健康观察上报"]', 'SKILL', NULL, '["51-2F0I5POC21","LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121650', '活体销售与售后告知', '["活体销售售后"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121651', '犬猫品种与性格知识', '["品种性格知识"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121652', '店内消毒与防疫管理', '["店内消毒防疫"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121653', '宠物咬伤抓伤防范', '["咬伤抓伤防范"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121654', '会员档案与驱虫疫苗提醒', '["疫苗驱虫提醒"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121655', '与宠物医院的转诊衔接', '["转诊衔接"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121656', '上门喂养与代遛服务', '["上门喂养"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121657', '宠物摄影与日常记录', '["宠物摄影记录"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('EXP121658', '有宠物门店经验与有效健康证', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["宠物门店一年以上","健康证有效"]}', '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121813', '宠物交通安全与车内防护', '["交通安全防护"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121814', '寄养纠纷与免责告知', '["寄养免责告知"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121815', '宠物保险与医疗卡推荐', '["宠物保险推荐"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121816', '店内婴幼儿与儿童顾客安全', '["店内儿童安全"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('EXP121817', '有洗护与寄养双岗复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["洗护寄养复合一年以上","零寄养事故"]}', '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED121645 犬猫洗澡与吹干造型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121646 修剪指甲与清耳清肛 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121647 宠物店寄养管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121648 寄养宠物喂养与活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121649 宠物健康观察与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121650 活体销售与售后告知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121651 犬猫品种与性格知识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121652 店内消毒与防疫管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121653 宠物咬伤抓伤防范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121654 会员档案与驱虫疫苗提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121655 与宠物医院的转诊衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121656 上门喂养与代遛服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121657 宠物摄影与日常记录 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121658 有宠物门店经验与有效健康证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121813 宠物交通安全与车内防护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121814 寄养纠纷与免责告知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121815 宠物保险与医疗卡推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121816 店内婴幼儿与儿童顾客安全 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121817 有洗护与寄养双岗复合经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 遛狗服务人员（职位码: LI-1JXQZ5YZT9）| 2026-11-29 | 编码区间 SK121659~EXP121824 | 来源清单 - | 覆盖: 新建21词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121659', '牵绳控制与随行管理', '["牵绳随行管理"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121660', '多犬同时遛放管理', '["多犬遛放"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121661', '犬只冲突预防与隔离', '["犬只冲突预防"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121662', '排便清理与公德维护', '["排便清理"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121663', '恶劣天气与高温遛狗调整', '["天气遛狗调整"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121664', '犬只中暑识别与急救', '["犬中暑急救"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121665', '遛狗路线规划与安全评估', '["遛狗路线规划"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('TOL121666', '项圈胸背与牵引装备使用', '["牵引装备使用"]', 'TOOL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121667', '犬只跑失寻找与召回', '["跑失召回"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121668', '入户取犬与交还确认', '["取犬交还确认"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121669', '遛后清洁与脚掌检查', '["遛后清洁检查"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121670', '客户犬只习性交接', '["习性交接"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121671', '老人犬幼犬慢速遛放', '["老幼犬遛放"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('EXP121672', '有遛狗服务经验与无事故记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["遛狗服务半年以上","无犬只事故"]}', '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121818', '牵引爆冲纠正与随行练习', '["爆冲纠正"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121819', '雨季泥泞与积雪路线调整', '["雨雪路线调整"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121820', '犬只体检观察与异常反馈', '["体检异常反馈"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121821', '饮水补给与途中休息', '["饮水补给休息"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('TOL121822', '宠物定位器与智能项圈使用', '["定位器使用"]', 'TOOL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121823', '与物业邻居的关系协调', '["邻居关系协调"]', 'SKILL', NULL, '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('EXP121824', '有批量代遛与路线多点经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["日均十只以上","多点路线经验"]}', '["LI-1JXQZ5YZT9"]', 'LLM_GEN', 'SK121641', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121659 牵绳控制与随行管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121660 多犬同时遛放管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121661 犬只冲突预防与隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121662 排便清理与公德维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121663 恶劣天气与高温遛狗调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121664 犬只中暑识别与急救 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121665 遛狗路线规划与安全评估 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121666 项圈胸背与牵引装备使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121667 犬只跑失寻找与召回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121668 入户取犬与交还确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121669 遛后清洁与脚掌检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121670 客户犬只习性交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121671 老人犬幼犬慢速遛放 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121672 有遛狗服务经验与无事故记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121818 牵引爆冲纠正与随行练习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121819 雨季泥泞与积雪路线调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121820 犬只体检观察与异常反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121821 饮水补给与途中休息 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121822 宠物定位器与智能项圈使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121823 与物业邻居的关系协调 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121824 有批量代遛与路线多点经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 犬只训练员（职位码: LI-29PJLZ5P3Q）| 2026-11-29 | 编码区间 MED121673~EXP121830 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED121673', '服从训练与口令建立', '["服从口令训练"]', 'METHOD', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121674', '定点排便训练', '[]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121675', '社会化训练与脱敏', '["社会化脱敏"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121676', '扑人吠叫等行为矫正', '["行为矫正"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121677', '护食与资源占有矫正', '["护食矫正"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121678', '召回与拒食训练', '["召回拒食训练"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121679', '敏捷与嗅闻游戏训练', '["敏捷嗅闻训练"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121680', '训练奖励与正强化运用', '["正强化运用"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121681', '寄养训练计划与进度反馈', '["训练进度反馈"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121682', '主人教学与家庭延续训练', '["主人教学延续"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121683', '攻击性行为评估与转介', '["攻击行为评估"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121684', '幼犬启蒙与基础社会化', '["幼犬启蒙"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121685', '训练安全与防咬措施', '["训练防咬措施"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('EXP121686', '有训犬经验与赛事或认证经历', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["训犬两年以上","有赛事或认证经历"]}', '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121825', '衔取与飞盘训练', '["衔取飞盘训练"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121826', '笼内安静训练', '[]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121827', '乘车适应与晕车脱敏', '["乘车脱敏"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121828', '训练日志与视频对比', '["训练日志视频"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('SK121829', '训练场地安全围栏检查', '["场地围栏检查"]', 'SKILL', NULL, '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL),
  ('EXP121830', '有寄养式训练与毕业考核经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["寄训带教一年以上","毕业考核合格率达标"]}', '["LI-29PJLZ5P3Q"]', 'LLM_GEN', 'SK121641', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED121673 服从训练与口令建立 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121674 定点排便训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121675 社会化训练与脱敏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121676 扑人吠叫等行为矫正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121677 护食与资源占有矫正 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121678 召回与拒食训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121679 敏捷与嗅闻游戏训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121680 训练奖励与正强化运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121681 寄养训练计划与进度反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121682 主人教学与家庭延续训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121683 攻击性行为评估与转介 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121684 幼犬启蒙与基础社会化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121685 训练安全与防咬措施 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121686 有训犬经验与赛事或认证经历 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121825 衔取与飞盘训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121826 笼内安静训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121827 乘车适应与晕车脱敏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121828 训练日志与视频对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121829 训练场地安全围栏检查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121830 有寄养式训练与毕业考核经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 兽医（职位码: LI-18SOQ27MKK）| 2026-11-29 | 编码区间 SK121687~EXP121834 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121687', '接诊问诊与病史采集', '["接诊问诊"]', 'SKILL', NULL, '["LI-18SOQ27MKK","JC-2LPPGKMF43","JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121688', '听诊触诊与基础体检', '["听诊触诊体检"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121689', '犬猫常见病诊断', '["常见病诊断"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121690', '化验单与影像判读', '["化验影像判读"]', 'SKILL', NULL, '["LI-18SOQ27MKK","LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121691', '处方用药与剂量计算', '["处方用药剂量"]', 'SKILL', NULL, '["LI-18SOQ27MKK","JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('MED121692', '输液与皮下注射操作', '["输液注射操作"]', 'METHOD', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121693', '疫苗接种与免疫程序', '["疫苗接种程序"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121694', '驱虫方案制定', '[]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121695', '绝育等常规手术参与', '["常规手术参与"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121696', '病历书写与归档', '["病历书写归档"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121697', '宠物主人沟通与医嘱交代', '["医嘱交代沟通"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121698', '危重病例识别与转诊', '["危重识别转诊"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121699', '传染病隔离与上报', '["传染病隔离上报"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121700', '安乐死沟通与人文关怀', '["安乐死沟通"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('EXP121701', '有执业兽医资格与门诊经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["持执业兽医资格证","门诊两年以上"]}', '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121831', '影像与检验的诊前开单', '["诊前开单"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121832', '慢性病长期随访方案', '["慢病随访方案"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121833', '体重体况评分记录', '["体况评分记录"]', 'SKILL', NULL, '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('EXP121834', '有大型连锁医院轮岗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["连锁医院轮岗一年","多科室轮转"]}', '["LI-18SOQ27MKK"]', 'LLM_GEN', 'SK121642', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121687 接诊问诊与病史采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121688 听诊触诊与基础体检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121689 犬猫常见病诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121690 化验单与影像判读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121691 处方用药与剂量计算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED121692 输液与皮下注射操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121693 疫苗接种与免疫程序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121694 驱虫方案制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121695 绝育等常规手术参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121696 病历书写与归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121697 宠物主人沟通与医嘱交代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121698 危重病例识别与转诊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121699 传染病隔离与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121700 安乐死沟通与人文关怀 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121701 有执业兽医资格与门诊经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121831 影像与检验的诊前开单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121832 慢性病长期随访方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121833 体重体况评分记录 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121834 有大型连锁医院轮岗经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 兽医（职位码: IN-LXQDY3RRB）| 2026-11-29 | 编码区间 SK121702~EXP121840 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121702', '异宠水族接诊检查', '["异宠水族接诊"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121703', '爬宠龟鸟饲养咨询', '["爬宠龟鸟咨询"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121704', '异宠麻醉与保定方案', '["异宠麻醉保定"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121705', '水族水质与疾病诊断', '["水族疾病诊断"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121706', '啮齿兔类牙科与消化病', '["啮齿兔类疾病"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121707', '鸟类撞伤与羽虱处理', '["鸟类伤病处理"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121708', '异宠营养与环境布置建议', '["异宠环境建议"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121709', '野生动物救护配合', '["野生动物救护"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121710', '异宠用药剂量换算', '["异宠剂量换算"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121711', '异宠影像与内窥检查', '["异宠影像检查"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121712', '濒死抢救与缓和医疗', '["缓和医疗"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121713', '客户教育与人畜共患病提示', '["人畜共患提示"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121714', '病例研究与专科进修', '["专科进修"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('EXP121715', '有异宠或水族专科诊疗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["异宠专科两年以上","特种诊疗案例"]}', '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121835', '羽毛与喙部检查', '["羽毛喙部检查"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121836', '爬宠蜕皮与代谢性骨病', '["代谢性骨病诊疗"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121837', '观赏鱼寄生虫处理', '[]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121838', '异宠运输与应激管理', '["异宠应激管理"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121839', '两栖爬行加温与UVB指导', '["加温UVB指导"]', 'SKILL', NULL, '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('EXP121840', '有异宠饲养与诊疗双背景', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["异宠饲养三年以上","专科诊疗一年以上"]}', '["IN-LXQDY3RRB"]', 'LLM_GEN', 'SK121642', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121702 异宠水族接诊检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121703 爬宠龟鸟饲养咨询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121704 异宠麻醉与保定方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121705 水族水质与疾病诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121706 啮齿兔类牙科与消化病 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121707 鸟类撞伤与羽虱处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121708 异宠营养与环境布置建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121709 野生动物救护配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121710 异宠用药剂量换算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121711 异宠影像与内窥检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121712 濒死抢救与缓和医疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121713 客户教育与人畜共患病提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121714 病例研究与专科进修 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121715 有异宠或水族专科诊疗经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121835 羽毛与喙部检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121836 爬宠蜕皮与代谢性骨病 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121837 观赏鱼寄生虫处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121838 异宠运输与应激管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121839 两栖爬行加温与UVB指导 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121840 有异宠饲养与诊疗双背景 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 执业兽医师（职位码: JC-2LPPGKMF43）| 2026-11-29 | 编码区间 MED121716~EXP121844 | 来源清单 - | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED121716', '软组织手术主刀', '[]', 'METHOD', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121717', '术前评估与麻醉方案审定', '["麻醉方案审定"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121718', '骨科基础与骨折固定', '["骨科骨折固定"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121719', '剖腹产与急诊手术', '["急诊剖腹产手术"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121720', '术后医嘱与复诊安排', '["术后医嘱复诊"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121721', '疑难病例会诊主导', '["疑难会诊主导"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121722', '处方权管理与药械合规', '["处方药械合规"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121723', '兽医师团队分工与带教', '["医师团队带教"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121724', '医疗质量与事故防范', '["医疗质量防范"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121725', '客户纠纷与医疗告知', '["医疗告知纠纷"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121726', '住院查房与病例讨论', '["住院查房讨论"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121727', '诊疗规范与医院制度执行', '["诊疗规范执行"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121728', '继续教育与学术会议', '["继续教育学术"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('EXP121729', '有手术量与主刀例数记录', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["主刀五百例以上","执业兽医师资格"]}', '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121841', '微创与腔镜基础参与', '["微创腔镜参与"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121842', '术前谈话与知情同意', '["术前知情同意"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121843', '手术排程与耗材预算', '["手术排程预算"]', 'SKILL', NULL, '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('EXP121844', '有教学医院或转诊中心经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["转诊中心一年以上","疑难手术参与"]}', '["JC-2LPPGKMF43"]', 'LLM_GEN', 'SK121642', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED121716 软组织手术主刀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121717 术前评估与麻醉方案审定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121718 骨科基础与骨折固定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121719 剖腹产与急诊手术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121720 术后医嘱与复诊安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121721 疑难病例会诊主导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121722 处方权管理与药械合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121723 兽医师团队分工与带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121724 医疗质量与事故防范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121725 客户纠纷与医疗告知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121726 住院查房与病例讨论 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121727 诊疗规范与医院制度执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121728 继续教育与学术会议 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121729 有手术量与主刀例数记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121841 微创与腔镜基础参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121842 术前谈话与知情同意 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121843 手术排程与耗材预算 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121844 有教学医院或转诊中心经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 兽医师（职位码: JC-2IJQSYAOER）| 2026-11-29 | 编码区间 SK121730~EXP121848 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121730', '病房查房与医嘱执行', '["病房查房医嘱"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121731', '住院病例病情评估', '["住院病情评估"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121732', '多科室协作诊疗', '[]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121733', '兽医公共卫生与人畜共患防控', '["公共卫生防控"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121734', '检疫证明与合规出证', '["检疫证明出证"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121735', '中兽医与针灸辅助治疗', '["中兽医针灸辅助"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121736', '老年动物慢病管理', '["老年慢病管理"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121737', '营养处方与体重管理', '["营养体重管理"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('MED121738', '牙科洁治与拔牙操作', '["牙科洁治拔牙"]', 'METHOD', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121739', '眼科耳道常见处置', '["眼科耳道处置"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121740', '皮肤病诊断与药浴方案', '["皮肤病药浴方案"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121741', '医院排班与门诊调度参与', '["门诊调度参与"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121742', '急救绿色通道启动', '["急救通道启动"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121743', '死亡动物无害化处理合规', '["无害化处理合规"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('EXP121744', '有兽医师资格与综合诊疗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["兽医师资格","综合诊疗三年以上"]}', '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121845', '中兽医辨证基础', '["中兽医辨证"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121846', '康复理疗与电针配合', '["康复理疗电针"]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('SK121847', '住院病历质控', '[]', 'SKILL', NULL, '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL),
  ('EXP121848', '有中西医结合诊疗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["中西医结合两年以上","针灸案例五十例以上"]}', '["JC-2IJQSYAOER"]', 'LLM_GEN', 'SK121642', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121730 病房查房与医嘱执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121731 住院病例病情评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121732 多科室协作诊疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121733 兽医公共卫生与人畜共患防控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121734 检疫证明与合规出证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121735 中兽医与针灸辅助治疗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121736 老年动物慢病管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121737 营养处方与体重管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED121738 牙科洁治与拔牙操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121739 眼科耳道常见处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121740 皮肤病诊断与药浴方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121741 医院排班与门诊调度参与 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121742 急救绿色通道启动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121743 死亡动物无害化处理合规 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121744 有兽医师资格与综合诊疗经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121845 中兽医辨证基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121846 康复理疗与电针配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121847 住院病历质控 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121848 有中西医结合诊疗经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 兽医助理（职位码: LI-AFY9OPQMV）| 2026-11-29 | 编码区间 MED121745~EXP121855 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED121745', '动物保定操作', '[]', 'METHOD', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121746', '住院宠物喂食喂药', '["喂食喂药"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121747', '住院笼位清洁与消毒', '["笼位清洁消毒"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121748', '术前备皮与器械准备', '["术前备皮准备"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121749', '术后苏醒看护', '[]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121750', '体温脉搏呼吸记录', '["体征记录"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121751', '导尿与粪便采集协助', '["导尿采样协助"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121752', '住院宠物遛放与活动', '["住院遛放"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121753', '伤口换药与拆线协助', '["伤口换药拆线"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121754', '危重宠物特别护理', '["危重特别护理"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121755', '住院费用清单与出院交代', '["出院交代"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121756', '传染病例单独护理', '["传染单独护理"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('EXP121757', '有兽医助理经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["兽医助理一年以上","保定技能熟练"]}', '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('TOL121849', '保定装备与口套使用', '["保定装备使用"]', 'TOOL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121850', '输液陪伴与呼叫响应', '["输液陪伴响应"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121851', '住院宠物标识与拍照留档', '["住院标识留档"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121852', '病区通风与温湿度管理', '["病区温湿度管理"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121853', '康复牵引与辅助行走', '["康复辅助行走"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121854', '住院宠物应激减负措施', '["应激减负措施"]', 'SKILL', NULL, '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('EXP121855', '有ICU夜班与单独值守经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["ICU夜班半年以上","单独值守经历"]}', '["LI-AFY9OPQMV"]', 'LLM_GEN', 'SK121643', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED121745 动物保定操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121746 住院宠物喂食喂药 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121747 住院笼位清洁与消毒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121748 术前备皮与器械准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121749 术后苏醒看护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121750 体温脉搏呼吸记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121751 导尿与粪便采集协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121752 住院宠物遛放与活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121753 伤口换药与拆线协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121754 危重宠物特别护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121755 住院费用清单与出院交代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121756 传染病例单独护理 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121757 有兽医助理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121849 保定装备与口套使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121850 输液陪伴与呼叫响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121851 住院宠物标识与拍照留档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121852 病区通风与温湿度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121853 康复牵引与辅助行走 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121854 住院宠物应激减负措施 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121855 有ICU夜班与单独值守经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 兽医助理（职位码: JC-16MMX3DPTG）| 2026-11-29 | 编码区间 SK121758~EXP121861 | 来源清单 - | 覆盖: 新建19词复用1词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121758', '前台接待与挂号', '["前台挂号"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121759', '就诊叫号与候诊安抚', '["候诊安抚"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121760', '收费结算与开单', '["收费结算开单"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121761', '住院登记与物品寄存', '["住院登记寄存"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121762', '宠物用品柜台销售', '["柜台销售"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121763', '电话问诊筛选与转接', '["电话问诊筛选"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121764', '复诊提醒与回访', '["复诊提醒回访"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121765', '病历档案管理', '[]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121766', '诊室间传递与器械递送', '["诊室传递递送"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121767', '洗美预约与排程', '["洗美预约排程"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121768', '医患纠纷首响', '[]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('TOL121769', '宠物医院信息系统操作', '["医院信息系统操作"]', 'TOOL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('EXP121770', '有宠物医院前台复合经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["医院前台一年以上","收银无差错"]}', '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121856', '会员储值与套餐推销', '["储值套餐推销"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121857', '投诉升级与院办转介', '["投诉升级转介"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121858', '候诊区秩序与宠物冲突处理', '["候诊冲突处理"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121859', '处方药购买登记合规', '["处方药登记合规"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('SK121860', '月度业绩与客单统计', '["业绩客单统计"]', 'SKILL', NULL, '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL),
  ('EXP121861', '有前台转化率达标经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["前台转化率达标","储值业绩有记录"]}', '["JC-16MMX3DPTG"]', 'LLM_GEN', 'SK121643', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121758 前台接待与挂号 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121759 就诊叫号与候诊安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121760 收费结算与开单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121761 住院登记与物品寄存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121762 宠物用品柜台销售 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121763 电话问诊筛选与转接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121764 复诊提醒与回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121765 病历档案管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121766 诊室间传递与器械递送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121767 洗美预约与排程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121768 医患纠纷首响 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121769 宠物医院信息系统操作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121770 有宠物医院前台复合经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121856 会员储值与套餐推销 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121857 投诉升级与院办转介 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121858 候诊区秩序与宠物冲突处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121859 处方药购买登记合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121860 月度业绩与客单统计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121861 有前台转化率达标经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 兽医技术员（职位码: LI-2OAIBS0NAB）| 2026-11-29 | 编码区间 MED121771~EXP121866 | 来源清单 - | 覆盖: 新建18词复用2词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED121771', '血液生化检验操作', '["血生化检验"]', 'METHOD', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('MED121772', '血涂片与镜检', '["血涂片镜检"]', 'METHOD', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121773', '粪检尿检与寄生虫检查', '["粪尿寄生虫检查"]', 'SKILL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('MED121774', 'X光摆位与拍摄', '["X光摆位拍摄"]', 'METHOD', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121775', 'B超检查协助', '["B超协助"]', 'SKILL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121776', '麻醉诱导与监护记录', '["麻醉监护记录"]', 'SKILL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('TOL121777', '呼吸麻醉机操作', '[]', 'TOOL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('TOL121778', '输液泵与监护仪使用', '["输液泵监护仪"]', 'TOOL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121779', '检验试剂与耗材管理', '["试剂耗材管理"]', 'SKILL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121780', '样本采集与前处理', '["样本采集处理"]', 'SKILL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121781', '设备校准与质控', '["设备校准质控"]', 'SKILL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('MED121782', '细胞学采样染色', '[]', 'METHOD', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('EXP121783', '有兽医化验影像技术经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["医技岗位一年以上","独立完成化验"]}', '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121862', 'CT与DR操作辅助', '["CT DR辅助"]', 'SKILL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121863', '造影检查准备', '[]', 'SKILL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121864', '麻醉前禁食禁水核查', '["禁食禁水核查"]', 'SKILL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121865', '检验危急值复检规范', '["危急值复检规范"]', 'SKILL', NULL, '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('EXP121866', '有影像专职与夜班急诊经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["影像专职半年以上","夜班急诊经历"]}', '["LI-2OAIBS0NAB"]', 'LLM_GEN', 'SK121644', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED121771 血液生化检验操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED121772 血涂片与镜检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121773 粪检尿检与寄生虫检查 | LLM_GEN 待人工补充来源
-- [REVIEW] MED121774 X光摆位与拍摄 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121775 B超检查协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121776 麻醉诱导与监护记录 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121777 呼吸麻醉机操作 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121778 输液泵与监护仪使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121779 检验试剂与耗材管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121780 样本采集与前处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121781 设备校准与质控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED121782 细胞学采样染色 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121783 有兽医化验影像技术经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121862 CT与DR操作辅助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121863 造影检查准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121864 麻醉前禁食禁水核查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121865 检验危急值复检规范 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121866 有影像专职与夜班急诊经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 兽医助理技术员（职位码: JC-154VGNWU35）| 2026-11-29 | 编码区间 SK121784~EXP121871 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121784', '药剂配制与分装', '["药剂配制分装"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121785', '器械清洗与高压灭菌', '["器械清洗灭菌"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121786', '手术包准备与无菌操作', '["手术包无菌准备"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121787', '药品库存与效期管理', '["药品库存效期"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121788', '疫苗冷藏与登记', '["疫苗冷藏登记"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121789', '实验室器皿清洗与灭菌', '["器皿清洗灭菌"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121790', '采样标签与送检登记', '["采样送检登记"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('TOL121791', '血常规与三分类仪器使用', '["血常规仪器使用"]', 'TOOL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121792', '医疗废物分类处置', '["医疗废物处置"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121793', '急救药品检查补充', '["急救药品检查"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121794', '耗材领用与登记', '["耗材领用登记"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121795', 'X光暗室与洗片协助', '["暗室洗片协助"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121796', '病房用品消毒轮换', '["病房用品消毒"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121797', '协助保定与称重', '["保定称重协助"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('EXP121798', '有助理技术员经验与无菌意识', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["助理技术员半年以上","无菌操作合格"]}', '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121867', '冰箱温度与疫苗效期巡检', '["冰箱效期巡检"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121868', '器械润滑与保养登记', '["器械润滑保养"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121869', '手术衣巾敷料折叠备包', '["敷料折叠备包"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121870', '病理样本固定与邮寄', '["病理样本邮寄"]', 'SKILL', NULL, '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('EXP121871', '有手术室助理与独立备台经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["手术室助理一年以上","独立备台经验"]}', '["JC-154VGNWU35"]', 'LLM_GEN', 'SK121644', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121784 药剂配制与分装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121785 器械清洗与高压灭菌 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121786 手术包准备与无菌操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121787 药品库存与效期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121788 疫苗冷藏与登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121789 实验室器皿清洗与灭菌 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121790 采样标签与送检登记 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121791 血常规与三分类仪器使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121792 医疗废物分类处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121793 急救药品检查补充 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121794 耗材领用与登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121795 X光暗室与洗片协助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121796 病房用品消毒轮换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121797 协助保定与称重 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121798 有助理技术员经验与无菌意识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121867 冰箱温度与疫苗效期巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121868 器械润滑与保养登记 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121869 手术衣巾敷料折叠备包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121870 病理样本固定与邮寄 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121871 有手术室助理与独立备台经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 兽医护理师（职位码: LI-5Z8YNG7Z1）| 2026-11-29 | 编码区间 SK121799~EXP121877 | 来源清单 - | 覆盖: 新建20词复用0词，见职位域树 | 缺口: 门店个性化流程细节留人工复核
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121799', 'ICU重症护理', '[]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121800', '输液速度与药物泵入监控', '["输液药物监控"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121801', '导尿管与氧舱护理', '["导尿氧舱护理"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121802', '压疮与卧床护理', '["压疮卧床护理"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121803', '鼻饲管喂养护理', '["鼻饲管护理"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121804', '术后疼痛评估与上报', '["疼痛评估上报"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121805', '护理记录单书写', '["护理记录书写"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121806', '护理交接班', '[]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121807', '住院宠物营养方案执行', '["营养方案执行"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121808', '急救配合与除颤监护', '["急救除颤配合"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121809', '幼年老弱宠物特别照护', '["幼老特别照护"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121810', '护理组排班与质控', '["护理组排班质控"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121811', '宠物主人住院探视安排', '["探视安排"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('EXP121812', '有护理师经验与住院管理经历', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["护理三年以上","住院管理经历"]}', '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121872', '输液外渗与皮下水肿处置', '["输液外渗处置"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('TOL121873', '氧舱操作与参数调节', '["氧舱操作调节"]', 'TOOL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121874', '住院宠物行为观察与安抚', '["行为观察安抚"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121875', '护理不良事件登记与复盘', '["不良事件复盘"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('SK121876', '带教新护士与操作考核', '["新护士带教考核"]', 'SKILL', NULL, '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL),
  ('EXP121877', '有护理质控与团队带教经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rules":["质控一年以上","带教三人以上"]}', '["LI-5Z8YNG7Z1"]', 'LLM_GEN', 'SK121644', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121799 ICU重症护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121800 输液速度与药物泵入监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121801 导尿管与氧舱护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121802 压疮与卧床护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121803 鼻饲管喂养护理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121804 术后疼痛评估与上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121805 护理记录单书写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121806 护理交接班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121807 住院宠物营养方案执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121808 急救配合与除颤监护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121809 幼年老弱宠物特别照护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121810 护理组排班与质控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121811 宠物主人住院探视安排 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121812 有护理师经验与住院管理经历 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121872 输液外渗与皮下水肿处置 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL121873 氧舱操作与参数调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121874 住院宠物行为观察与安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121875 护理不良事件登记与复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK121876 带教新护士与操作考核 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP121877 有护理质控与团队带教经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-037 宠物服务 × 职位 宠物服务（职位码: 51-2F0I5POC21）修正批次 | 2026-11-29 | 编码区间 SK121878~SK121878 | 来源清单 - | 覆盖: 跨文件配对去重后补1词至20关联 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK121878', '寄养监控查看与视频反馈', '["寄养视频反馈"]', 'SKILL', NULL, '["51-2F0I5POC21"]', 'LLM_GEN', 'SK121641', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK121878 寄养监控查看与视频反馈 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100019] BOSS-037 宠物服务 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-037_宠物服务.sql
-- BATCH: 行业 BOSS-037 宠物服务 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420278~EXP420289 | 来源清单 [998100019] | 覆盖: 12条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位3条L2经验标签, 达到配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420278', '犬猫洗护造型经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 300 只以上犬猫洗护与造型"}', '["51-2F0I5POC21"]', 'MINED', 'SK121641', 3, 2, '[998100019]'),
  ('EXP420279', '遛狗服务路线规划经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"执行 500 次以上遛狗服务并零事故"}', '["LI-1JXQZ5YZT9"]', 'MINED', 'SK121641', 3, 2, '[998100019]'),
  ('EXP420280', '幼犬社会化训练经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 50 只以上幼犬社会化训练并通过考核"}', '["LI-29PJLZ5P3Q"]', 'MINED', 'SK121641', 3, 2, '[998100019]'),
  ('EXP420281', '小动物软组织手术经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主刀 100 例以上小动物软组织手术"}', '["IN-LXQDY3RRB"]', 'MINED', 'SK121642', 3, 2, '[998100019]'),
  ('EXP420282', '犬猫疫苗接种经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 1000 例以上犬猫疫苗接种与记录"}', '["LI-18SOQ27MKK"]', 'MINED', 'SK121642', 3, 2, '[998100019]'),
  ('EXP420283', '骨科内固定手术经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主刀 30 例以上小动物骨科内固定手术"}', '["JC-2LPPGKMF43"]', 'MINED', 'SK121642', 3, 2, '[998100019]'),
  ('EXP420284', '中兽医针灸诊疗经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 200 例以上中兽医针灸诊疗"}', '["JC-2IJQSYAOER"]', 'MINED', 'SK121642', 3, 2, '[998100019]'),
  ('EXP420285', '住院部输液监护经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立监护 200 例以上住院动物输液"}', '["LI-AFY9OPQMV"]', 'MINED', 'SK121643', 3, 2, '[998100019]'),
  ('EXP420286', '宠物医院候诊疏导经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责候诊疏导 6 个月以上且无纠纷升级"}', '["JC-16MMX3DPTG"]', 'MINED', 'SK121643', 3, 2, '[998100019]'),
  ('EXP420287', '血液生化检验操作经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 500 例以上血液生化检验"}', '["LI-2OAIBS0NAB"]', 'MINED', 'SK121644', 3, 2, '[998100019]'),
  ('EXP420288', 'DR 摆位拍摄经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 500 例以上 DR 摆位拍摄"}', '["JC-154VGNWU35"]', 'MINED', 'SK121644', 3, 2, '[998100019]'),
  ('EXP420289', '住院动物护理记录经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"负责 100 例以上住院动物护理记录完整"}', '["LI-5Z8YNG7Z1"]', 'MINED', 'SK121643', 3, 2, '[998100019]');
COMMIT;
-- [REVIEW] EXP420278 犬猫洗护造型经验 待人工复核
-- [REVIEW] EXP420279 遛狗服务路线规划经验 待人工复核
-- [REVIEW] EXP420280 幼犬社会化训练经验 待人工复核
-- [REVIEW] EXP420281 小动物软组织手术经验 待人工复核
-- [REVIEW] EXP420282 犬猫疫苗接种经验 待人工复核
-- [REVIEW] EXP420283 骨科内固定手术经验 待人工复核
-- [REVIEW] EXP420284 中兽医针灸诊疗经验 待人工复核
-- [REVIEW] EXP420285 住院部输液监护经验 待人工复核
-- [REVIEW] EXP420286 宠物医院候诊疏导经验 待人工复核
-- [REVIEW] EXP420287 血液生化检验操作经验 待人工复核
-- [REVIEW] EXP420288 DR 摆位拍摄经验 待人工复核
-- [REVIEW] EXP420289 住院动物护理记录经验 待人工复核
