-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-072 广播·影视 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK182225~SK182229 | 来源清单 | 覆盖: 5个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182225', '广播影视行业技能域', '[]', 'SKILL', NULL, '["JC-1395Z5GAK", "JC-11ABY0KDW8", "JC-2OQ7NKC90V"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK182226', '编导策划技能域', '[]', 'SKILL', NULL, '["JC-1395Z5GAK", "JC-13TZ55BCED", "JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182225', 2, 2, NULL),
  ('SK182227', '拍摄剪辑技能域', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8", "JC-2JSQ9L3W5M", "JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182225', 2, 2, NULL),
  ('SK182228', '影视制作与后期技能域', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V", "JC-11SKJLCNV8", "JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182225', 2, 2, NULL),
  ('SK182229', '直播与主播技能域', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4", "JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182225', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK182225 广播影视行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182226 编导策划技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182227 拍摄剪辑技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182228 影视制作与后期技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182229 直播与主播技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 新媒体编导（职位码: JC-1395Z5GAK）| 2026-11-29 | 编码区间 SK182230~SK182245 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182230', '短视频脚本创作', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182231', '选题会组织', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182232', '拍摄执行脚本输出', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182233', '演员与素人调度', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182234', '成片审看与修改意见', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182235', '数据反馈选题优化', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182236', '系列栏目结构设计', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182237', '口播稿撰写', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182238', '外景探店脚本', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182239', '剪辑沟通与卡点要求', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('EXP182240', '有编导经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明短视频编导或内容策划经验"}', '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182241', '剧情类脚本结构设计', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182242', '留人钩子开头设计', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182243', '评论区互动引导设计', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182244', '拍摄场地踩点', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182245', '成本与时长平衡把控', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182230 短视频脚本创作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182231 选题会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182232 拍摄执行脚本输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182233 演员与素人调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182234 成片审看与修改意见 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182235 数据反馈选题优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182236 系列栏目结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182237 口播稿撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182238 外景探店脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182239 剪辑沟通与卡点要求 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182240 有编导经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182241 剧情类脚本结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182242 留人钩子开头设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182243 评论区互动引导设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182244 拍摄场地踩点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182245 成本与时长平衡把控 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 编导助理（职位码: JC-13TZ55BCED）| 2026-11-29 | 编码区间 SK182246~SK182264 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182246', '选题资料收集整理', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182247', '脚本初稿撰写', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182248', '拍摄通告单整理', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182249', '现场场记与打板', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182250', '物料道具准备', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182251', '艺人对接与提醒', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182252', '会议纪要与进度跟进', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182253', '数据回收整理', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182254', '外联沟通协调', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182255', '样片初审记录', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182256', '字幕校对初核', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182257', '设备清单核对借还', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182258', '拍摄许可与报备协助', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('EXP182259', '有编导助理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明编导助理或剧组场记经验"}', '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182260', '复盘会议材料准备', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182261', '分镜稿誊清与归档', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182262', '群通知与日程提醒', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182263', '观众留言整理反馈', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182264', '影视资料检索', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182246 选题资料收集整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182247 脚本初稿撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182248 拍摄通告单整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182249 现场场记与打板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182250 物料道具准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182251 艺人对接与提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182252 会议纪要与进度跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182253 数据回收整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182254 外联沟通协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182255 样片初审记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182256 字幕校对初核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182257 设备清单核对借还 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182258 拍摄许可与报备协助 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182259 有编导助理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182260 复盘会议材料准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182261 分镜稿誊清与归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182262 群通知与日程提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182263 观众留言整理反馈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182264 影视资料检索 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 编导主管（职位码: JC-1URLAHHK3U）| 2026-11-29 | 编码区间 SK182265~SK182277 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182265', '栏目整体规划', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182266', '团队任务分派审稿', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182267', '成片终审把关', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182268', '账号数据目标管理', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182269', 'MCN与达人合作管理', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182270', '拍摄预算审批', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182271', '爆款方法论沉淀', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182272', '人才培养与带教', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182273', '商务内容边界把控', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182274', '平台规则与审核红线培训', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('EXP182275', '有编导团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明编导团队管理或内容负责人经验"}', '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182276', '内容排期与库存管理', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182277', '低效栏目汰换决策', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182265 栏目整体规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182266 团队任务分派审稿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182267 成片终审把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182268 账号数据目标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182269 MCN与达人合作管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182270 拍摄预算审批 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182271 爆款方法论沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182272 人才培养与带教 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182273 商务内容边界把控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182274 平台规则与审核红线培训 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182275 有编导团队管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182276 内容排期与库存管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182277 低效栏目汰换决策 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 文旅视频编导（职位码: JC-2KMTLMXBJI）| 2026-11-29 | 编码区间 SK182278~SK182295 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182278', '文旅目的地脚本创作', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182279', '景点行程踩点', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182280', '人文历史资料梳理', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182281', '出镜口播稿撰写', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182282', '季节与光线选景规划', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182283', '民宿餐饮合作探店', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182284', '剧情化 travel vlog 结构', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182285', '口播词与字幕初稿', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182286', '无人机镜头需求规划', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182287', '地方文旅对接沟通', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182288', '观众种草转化设计', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182289', '评论区攻略补充回复', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('EXP182290', '有文旅内容经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明文旅视频或探店编导经验"}', '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182291', '小众玩法挖掘选题', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182292', '四季同点位复拍规划', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182293', '安全告知与免责提示植入', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182294', '多平台分发版本规划', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182295', '合作品牌露出平衡', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182278 文旅目的地脚本创作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182279 景点行程踩点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182280 人文历史资料梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182281 出镜口播稿撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182282 季节与光线选景规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182283 民宿餐饮合作探店 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182284 剧情化 travel vlog 结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182285 口播词与字幕初稿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182286 无人机镜头需求规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182287 地方文旅对接沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182288 观众种草转化设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182289 评论区攻略补充回复 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182290 有文旅内容经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182291 小众玩法挖掘选题 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182292 四季同点位复拍规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182293 安全告知与免责提示植入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182294 多平台分发版本规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182295 合作品牌露出平衡 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 信息流编导（职位码: JC-2FED2XDLYN）| 2026-11-29 | 编码区间 SK182296~SK182314 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182296', '投放脚本创作', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182297', '卖点痛点前置结构', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182298', '多版本口播稿批量产出', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182299', '素材钩子开头设计', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182300', '转化组件植入设计', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182301', '投后数据看板分析', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182302', '高消耗素材拆解复制', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182303', '演员自述与剧情类测试', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182304', '落地页信息一致性核对', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182305', '合规词与违禁词规避', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('MED182306', 'AB测试变量控制', '[]', 'METHOD', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182307', '竞品素材监测拆解', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182308', '翻拍成本控制', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('EXP182309', '有信息流编导经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明信息流广告编导经验"}', '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182310', '口播演员选角与试镜', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182311', '淡旺季素材储备排期', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182312', '素材衰减预警与补拍', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182313', '行业资质与平台审核应对', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182314', '单条成本与转化核算', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182296 投放脚本创作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182297 卖点痛点前置结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182298 多版本口播稿批量产出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182299 素材钩子开头设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182300 转化组件植入设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182301 投后数据看板分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182302 高消耗素材拆解复制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182303 演员自述与剧情类测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182304 落地页信息一致性核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182305 合规词与违禁词规避 | LLM_GEN 待人工补充来源
-- [REVIEW] MED182306 AB测试变量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182307 竞品素材监测拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182308 翻拍成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182309 有信息流编导经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182310 口播演员选角与试镜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182311 淡旺季素材储备排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182312 素材衰减预警与补拍 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182313 行业资质与平台审核应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182314 单条成本与转化核算 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 二手车短视频编导（职位码: JC-23QUIZH4QI）| 2026-11-29 | 编码区间 SK182315~SK182334 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182315', '二手车内容选题策划', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182316', '车况讲解脚本创作', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182317', '收车验车知识转化内容', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182318', '砍价剧情设计', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182319', '车商人设包装', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182320', '实拍看车动线脚本', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182321', '检测过程可视化呈现', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182322', '价格悬念与留资钩子', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182323', '评论区车型咨询回复', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182324', '平台规则与广告合规', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182325', '车型知识库积累', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182326', '直播预告切片联动', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182327', '粉丝画像与本地化运营', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182328', '成交案例故事化', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('EXP182329', '有汽车内容经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明汽车或二手车内容经验"}', '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182330', '过户流程科普选题', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182331', '事故车避坑系列设计', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182332', '门店到店转化路径埋点', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182333', '同行爆款拆解借鉴', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182334', '雨雪天拍摄替代方案', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182315 二手车内容选题策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182316 车况讲解脚本创作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182317 收车验车知识转化内容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182318 砍价剧情设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182319 车商人设包装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182320 实拍看车动线脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182321 检测过程可视化呈现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182322 价格悬念与留资钩子 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182323 评论区车型咨询回复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182324 平台规则与广告合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182325 车型知识库积累 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182326 直播预告切片联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182327 粉丝画像与本地化运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182328 成交案例故事化 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182329 有汽车内容经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182330 过户流程科普选题 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182331 事故车避坑系列设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182332 门店到店转化路径埋点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182333 同行爆款拆解借鉴 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182334 雨雪天拍摄替代方案 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 剪辑助理（职位码: JC-11ABY0KDW8）| 2026-11-29 | 编码区间 SK182335~TOL182354 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182335', '素材整理与归档', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182336', '粗剪执行', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182337', '字幕打轴', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182338', '音画同步检查', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182339', '转码与代理文件生成', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182340', '成片输出与命名规范', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182341', '工程文件整理移交', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182342', '剪辑意见记录跟进', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182343', '素材补拍需求整理', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182344', '音乐音效素材库检索', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182345', '转场与简单特效套用', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182346', '封面截图截选', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182347', '多版本版本号管理', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182348', '导出规格与平台适配', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182349', '有剪辑助理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明剪辑助理或后期实习经验"}', '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182350', '字体版权确认', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182351', '渲染任务排队管理', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182352', '备份盘与存储管理', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182353', '审片室设备调试配合', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('TOL182354', '剪辑软件基础操作', '[]', 'TOOL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182335 素材整理与归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182336 粗剪执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182337 字幕打轴 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182338 音画同步检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182339 转码与代理文件生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182340 成片输出与命名规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182341 工程文件整理移交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182342 剪辑意见记录跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182343 素材补拍需求整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182344 音乐音效素材库检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182345 转场与简单特效套用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182346 封面截图截选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182347 多版本版本号管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182348 导出规格与平台适配 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182349 有剪辑助理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182350 字体版权确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182351 渲染任务排队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182352 备份盘与存储管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182353 审片室设备调试配合 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182354 剪辑软件基础操作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 信息流剪辑师（职位码: JC-2JSQ9L3W5M）| 2026-11-29 | 编码区间 SK182355~SK182369 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182355', '信息流素材快剪', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182356', '批量套版剪辑', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182357', '多规格竖屏横屏适配', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182358', '高消耗素材结构拆解', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182359', '音效点缀与情绪节奏', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182360', '落地页一致性核对', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182361', '素材测试版本批量输出', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182362', '合规词规避字幕审校', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182363', '素材命名与归档规范', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182364', '与编导快速对稿', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182365', '翻拍素材二次创作', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182366', '有信息流剪辑经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明信息流或电商剪辑经验"}', '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182367', '单日产出量要求达成', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "岗位注明日产出条数考核"}', '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182368', '音乐版权合规使用', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182369', '成片质量自检清单执行', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182355 信息流素材快剪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182356 批量套版剪辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182357 多规格竖屏横屏适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182358 高消耗素材结构拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182359 音效点缀与情绪节奏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182360 落地页一致性核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182361 素材测试版本批量输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182362 合规词规避字幕审校 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182363 素材命名与归档规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182364 与编导快速对稿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182365 翻拍素材二次创作 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182366 有信息流剪辑经验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182367 单日产出量要求达成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182368 音乐版权合规使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182369 成片质量自检清单执行 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 短视频拍摄剪辑师（职位码: JC-1UTLDUJ70J）| 2026-11-29 | 编码区间 SK182370~SK182379 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182370', '拍摄脚本理解执行', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182371', '一镜到底与手持稳定', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182372', '多机位素材对齐', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182373', '背景音乐选曲卡点', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182374', '成片多平台适配输出', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182375', '有拍摄剪辑一体经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明单人完成拍摄加剪辑经验"}', '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182376', '稳定器与滑轨使用', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182377', '室内外光线应对', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182378', '出镜人物引导摆姿', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182379', '设备清单与保养', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182370 拍摄脚本理解执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182371 一镜到底与手持稳定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182372 多机位素材对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182373 背景音乐选曲卡点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182374 成片多平台适配输出 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182375 有拍摄剪辑一体经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182376 稳定器与滑轨使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182377 室内外光线应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182378 出镜人物引导摆姿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182379 设备清单与保养 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 视频拍摄剪辑师（职位码: JC-2KALZS2P8R）| 2026-11-29 | 编码区间 SK182380~SK182384 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新5+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182380', '客户需求脚本沟通', '[]', 'SKILL', NULL, '["JC-2KALZS2P8R"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182381', '采访与访谈拍摄布光', '[]', 'SKILL', NULL, '["JC-2KALZS2P8R"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182382', '产品特写与微距拍摄', '[]', 'SKILL', NULL, '["JC-2KALZS2P8R"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182383', '有商业视频经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明商业宣传视频制作经验"}', '["JC-2KALZS2P8R"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182384', '运动镜头稳定器操作', '[]', 'SKILL', NULL, '["JC-2KALZS2P8R"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182380 客户需求脚本沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182381 采访与访谈拍摄布光 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182382 产品特写与微距拍摄 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182383 有商业视频经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182384 运动镜头稳定器操作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 摄影摄像岗（职位码: JC-1NFVOKVF5X）| 2026-11-29 | 编码区间 SK182385~SK182400 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182385', '相机与镜头选用', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182386', '构图与光线运用', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182387', '人物肖像布光', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182388', '活动跟拍记录', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182389', '产品静物拍摄', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182390', '抓拍与瞬间预判', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182391', 'RAW处理与调色', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182392', '精修修图交付', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182393', '照片版权与水印管理', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182394', '拍摄方案与镜单制定', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182395', '有摄影摄像经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明商业摄影或摄像经验"}', '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182396', '影棚灯光设备操作', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182397', '外拍车与外拍电源准备', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182398', '模特引导与配合', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182399', '存储卡管理与双备份', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182400', '拍摄道具搭配建议', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182385 相机与镜头选用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182386 构图与光线运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182387 人物肖像布光 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182388 活动跟拍记录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182389 产品静物拍摄 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182390 抓拍与瞬间预判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182391 RAW处理与调色 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182392 精修修图交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182393 照片版权与水印管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182394 拍摄方案与镜单制定 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182395 有摄影摄像经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182396 影棚灯光设备操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182397 外拍车与外拍电源准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182398 模特引导与配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182399 存储卡管理与双备份 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182400 拍摄道具搭配建议 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 海外短剧剪辑师（职位码: JC-2ILZERCGGL）| 2026-11-29 | 编码区间 SK182401~EXP182415 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182401', '短剧节奏快剪', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182402', '付费卡点安排', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182403', '多语言字幕制作', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182404', '本土化梗与字幕适配', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182405', '素材分级与内容合规', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182406', '集与集钩子衔接', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182407', '画幅与平台规格适配', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182408', '翻译字幕时间轴校准', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182409', '海外平台审核规则熟悉', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182410', '有海外短剧剪辑经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明海外短剧或出海内容剪辑经验"}', '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182411', '跨时区审片沟通', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182412', '敏感画面替代镜头处理', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182413', '双语片名与封面制作', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182414', '本地流行音乐替换方案', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182415', '产出效率与集数要求达成', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "岗位注明周产出集数考核"}', '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182401 短剧节奏快剪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182402 付费卡点安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182403 多语言字幕制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182404 本土化梗与字幕适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182405 素材分级与内容合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182406 集与集钩子衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182407 画幅与平台规格适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182408 翻译字幕时间轴校准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182409 海外平台审核规则熟悉 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182410 有海外短剧剪辑经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182411 跨时区审片沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182412 敏感画面替代镜头处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182413 双语片名与封面制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182414 本地流行音乐替换方案 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182415 产出效率与集数要求达成 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 三维动画师（职位码: JC-2OQ7NKC90V）| 2026-11-29 | 编码区间 SK182416~TOL182433 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182416', '骨骼绑定与蒙皮', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182417', '角色与物体动画制作', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182418', '粒子与动力学模拟', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182419', '渲染参数与分层输出', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182420', '摄像机动画与运镜', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182421', '场景资产搭建', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182422', '动画曲线与关键帧打磨', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182423', '材质球与UV展开', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182424', '参考与分镜对齐执行', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182425', '资产库建设维护', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182426', '优化减面与LOD处理', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182427', '实拍合成对接准备', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('EXP182428', '有三维动画经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明三维动画或CG制作经验"}', '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182429', '毛发与布料解算', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182430', '三视图与原画还原', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182431', '渲染错误排查修复', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182432', '版本与工程路径管理', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('TOL182433', '软件插件二次开发应用', '[]', 'TOOL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182416 骨骼绑定与蒙皮 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182417 角色与物体动画制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182418 粒子与动力学模拟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182419 渲染参数与分层输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182420 摄像机动画与运镜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182421 场景资产搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182422 动画曲线与关键帧打磨 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182423 材质球与UV展开 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182424 参考与分镜对齐执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182425 资产库建设维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182426 优化减面与LOD处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182427 实拍合成对接准备 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182428 有三维动画经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182429 毛发与布料解算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182430 三视图与原画还原 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182431 渲染错误排查修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182432 版本与工程路径管理 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL182433 软件插件二次开发应用 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 特效师（职位码: JC-11SKJLCNV8）| 2026-11-29 | 编码区间 SK182434~SK182453 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182434', 'Houdini特效解算', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182435', '烟火水流体模拟', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182436', '破碎与刚体动力学', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182437', '绿幕抠像与合成', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182438', '镜头跟踪与反求', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182439', '光效与氛围合成', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182440', '多通道合成与调色衔接', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182441', '实拍素材颗粒匹配', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182442', '特效镜头预演', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182443', '分层渲染整合', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182444', '穿帮修复与清理', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182445', '数字绘景扩展', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182446', '解算参数与缓存管理', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182447', '导演审片意见迭代', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('EXP182448', '有影视特效经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明影视特效或合成经验"}', '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182449', '威亚擦除与rig removal', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182450', '规模与真实感参考采集', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182451', '特效资产复用库', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182452', '渲染农场提交与排队', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182453', '合成节点树规范管理', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182434 Houdini特效解算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182435 烟火水流体模拟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182436 破碎与刚体动力学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182437 绿幕抠像与合成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182438 镜头跟踪与反求 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182439 光效与氛围合成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182440 多通道合成与调色衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182441 实拍素材颗粒匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182442 特效镜头预演 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182443 分层渲染整合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182444 穿帮修复与清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182445 数字绘景扩展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182446 解算参数与缓存管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182447 导演审片意见迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182448 有影视特效经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182449 威亚擦除与rig removal | LLM_GEN 待人工补充来源
-- [REVIEW] SK182450 规模与真实感参考采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182451 特效资产复用库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182452 渲染农场提交与排队 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182453 合成节点树规范管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 影视制作师（职位码: JC-7YGWDM6AH）| 2026-11-29 | 编码区间 SK182454~SK182471 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182454', '影片整体后期流程管理', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182455', '混音与声画对位', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182456', '字幕与包装制作', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182457', '成片技术审看', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182458', '播出规格与封装交付', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182459', '素材核对与版本管理', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182460', '审查修改意见执行', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182461', '音效与配乐版权确认', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182462', '片头片尾与演职员表制作', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182463', '多平台转码输出', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182464', '存档与母版管理', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182465', '审片会组织记录', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('EXP182466', '有影视后期制作经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明影视后期或成片制作经验"}', '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182467', 'HDR与SDR双版本制作', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182468', '降噪与画质增强处理', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182469', '字幕双语与合规校对', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182470', '制作周期与节点把控', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182471', '外包环节质量验收', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182454 影片整体后期流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182455 混音与声画对位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182456 字幕与包装制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182457 成片技术审看 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182458 播出规格与封装交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182459 素材核对与版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182460 审查修改意见执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182461 音效与配乐版权确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182462 片头片尾与演职员表制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182463 多平台转码输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182464 存档与母版管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182465 审片会组织记录 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182466 有影视后期制作经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182467 HDR与SDR双版本制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182468 降噪与画质增强处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182469 字幕双语与合规校对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182470 制作周期与节点把控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182471 外包环节质量验收 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 影视项目经理（职位码: JC-2LTZOIWU18）| 2026-11-29 | 编码区间 SK182472~SK182491 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182472', '项目立项与预算编制', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182473', '拍摄周期与排期管理', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182474', '剧组人员招募统筹', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182475', '场地与设备租赁管理', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182476', '分账与结算管理', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182477', '风险评估与预案', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182478', '甲方需求对齐与汇报', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182479', '摄制组现场协调', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182480', '后期制作排期', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182481', '成片交付与验收', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182482', '合同与法务配合', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182483', '物料与服化道预算控制', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182484', '跨团队进度例会', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182485', '差旅与吃住行安排', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('EXP182486', '有影视项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明影视制片或项目管理经验"}', '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182487', '保险与拍摄许可办理', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182488', '景地踩点与勘景报告', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182489', '超支预警与成本纠偏', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182490', '素材与硬盘交接清单', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182491', '舆情与上映节点配合', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182472 项目立项与预算编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182473 拍摄周期与排期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182474 剧组人员招募统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182475 场地与设备租赁管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182476 分账与结算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182477 风险评估与预案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182478 甲方需求对齐与汇报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182479 摄制组现场协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182480 后期制作排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182481 成片交付与验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182482 合同与法务配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182483 物料与服化道预算控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182484 跨团队进度例会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182485 差旅与吃住行安排 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182486 有影视项目管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182487 保险与拍摄许可办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182488 景地踩点与勘景报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182489 超支预警与成本纠偏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182490 素材与硬盘交接清单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182491 舆情与上映节点配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 新媒体主播（职位码: JC-1HK4K7S5U4）| 2026-11-29 | 编码区间 SK182492~SK182510 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182492', '直播话术设计', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182493', '镜头表现力训练', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182494', '弹幕互动与点名答疑', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182495', '控场与节奏把握', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182496', '留人与憋单话术', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182497', '产品讲解与卖点演示', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182498', '直播复盘数据提升', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182499', '违规词规避与合规直播', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182500', '灯光美颜与设备调试', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182501', '短视频引流预告拍摄', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182502', '粉丝群运营维护', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182503', '活动专场气氛调动', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182504', '突发状况冷场救场', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('EXP182505', '有直播带货或出镜经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明直播出镜或带货经验"}', '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182506', '投流与自然流配合理解', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182507', '售后问题直播应对口径', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182508', '排班与场次时长达标', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182509', '竞品直播间调研', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182510', '福袋与优惠券机制运用', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182492 直播话术设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182493 镜头表现力训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182494 弹幕互动与点名答疑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182495 控场与节奏把握 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182496 留人与憋单话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182497 产品讲解与卖点演示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182498 直播复盘数据提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182499 违规词规避与合规直播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182500 灯光美颜与设备调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182501 短视频引流预告拍摄 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182502 粉丝群运营维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182503 活动专场气氛调动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182504 突发状况冷场救场 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182505 有直播带货或出镜经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182506 投流与自然流配合理解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182507 售后问题直播应对口径 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182508 排班与场次时长达标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182509 竞品直播间调研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182510 福袋与优惠券机制运用 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 主播运营（职位码: JC-2K3XTANKV0）| 2026-11-29 | 编码区间 SK182511~SK182530 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK182511', '主播招募与试播评估', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182512', '直播排期与时段优化', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182513', '话术脚本与排品配合', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182514', '直播数据复盘输出', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182515', '投流计划协同', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182516', '违禁词培训与巡播纠偏', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182517', '主播形象与包装建议', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182518', '粉丝群与私域联动', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182519', '场控与气氛组管理', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182520', '主播激励与佣金核算', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182521', '竞品直播间监测', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182522', '货盘结构与组货建议', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182523', '退换货问题协同处理', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182524', '直播设备与场地保障', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('EXP182525', '有主播运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明直播运营或主播管理经验"}', '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182526', '新人主播成长计划', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182527', '大促节点排班作战表', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182528', '舆情与差评预警处理', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182529', '平台活动报名与玩法配置', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182530', '切片分发与二创授权管理', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK182511 主播招募与试播评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182512 直播排期与时段优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182513 话术脚本与排品配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182514 直播数据复盘输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182515 投流计划协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182516 违禁词培训与巡播纠偏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182517 主播形象与包装建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182518 粉丝群与私域联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182519 场控与气氛组管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182520 主播激励与佣金核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182521 竞品直播间监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182522 货盘结构与组货建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182523 退换货问题协同处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182524 直播设备与场地保障 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182525 有主播运营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182526 新人主播成长计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182527 大促节点排班作战表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182528 舆情与差评预警处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182529 平台活动报名与玩法配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182530 切片分发与二创授权管理 | LLM_GEN 待人工补充来源
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-072 广播·影视 技能树 | 2026-11-29 | N8 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK180001~SK210000

-- =============================================================

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK182225~SK182229 | 来源清单 | 覆盖: 5个(根+域) | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK182226', '编导策划技能域', '[]', 'SKILL', NULL, '["JC-1395Z5GAK", "JC-13TZ55BCED", "JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182225', 2, 2, NULL),
  ('SK182227', '拍摄剪辑技能域', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8", "JC-2JSQ9L3W5M", "JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182225', 2, 2, NULL),


  ('SK182229', '直播与主播技能域', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4", "JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182225', 2, 2, NULL)
COMMIT;


-- [REVIEW] SK182226 编导策划技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182227 拍摄剪辑技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182228 影视制作与后期技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182229 直播与主播技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 新媒体编导（职位码: JC-1395Z5GAK）| 2026-11-29 | 编码区间 SK182230~SK182245 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182230', '短视频脚本创作', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182231', '选题会组织', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182232', '拍摄执行脚本输出', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182233', '演员与素人调度', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182235', '数据反馈选题优化', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182236', '系列栏目结构设计', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182238', '外景探店脚本', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182239', '剪辑沟通与卡点要求', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182242', '留人钩子开头设计', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182243', '评论区互动引导设计', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182245', '成本与时长平衡把控', '[]', 'SKILL', NULL, '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK182231 选题会组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182232 拍摄执行脚本输出 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182234 成片审看与修改意见 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182235 数据反馈选题优化 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182237 口播稿撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182238 外景探店脚本 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182239 剪辑沟通与卡点要求 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182240 有编导经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182241 剧情类脚本结构设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182242 留人钩子开头设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182243 评论区互动引导设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182244 拍摄场地踩点 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182245 成本与时长平衡把控 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 编导助理（职位码: JC-13TZ55BCED）| 2026-11-29 | 编码区间 SK182246~SK182264 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182246', '选题资料收集整理', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182247', '脚本初稿撰写', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182248', '拍摄通告单整理', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182249', '现场场记与打板', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182250', '物料道具准备', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182251', '艺人对接与提醒', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182252', '会议纪要与进度跟进', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182253', '数据回收整理', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182254', '外联沟通协调', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182255', '样片初审记录', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182257', '设备清单核对借还', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182258', '拍摄许可与报备协助', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182261', '分镜稿誊清与归档', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182262', '群通知与日程提醒', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182264', '影视资料检索', '[]', 'SKILL', NULL, '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK182247 脚本初稿撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182248 拍摄通告单整理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182250 物料道具准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182251 艺人对接与提醒 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182253 数据回收整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182254 外联沟通协调 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182256 字幕校对初核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182257 设备清单核对借还 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182259 有编导助理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182260 复盘会议材料准备 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182262 群通知与日程提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182263 观众留言整理反馈 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182264 影视资料检索 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 编导主管（职位码: JC-1URLAHHK3U）| 2026-11-29 | 编码区间 SK182265~SK182277 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新13+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182265', '栏目整体规划', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182266', '团队任务分派审稿', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182267', '成片终审把关', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182268', '账号数据目标管理', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182269', 'MCN与达人合作管理', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182270', '拍摄预算审批', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182271', '爆款方法论沉淀', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182272', '人才培养与带教', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182273', '商务内容边界把控', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182274', '平台规则与审核红线培训', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('EXP182275', '有编导团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明编导团队管理或内容负责人经验"}', '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182276', '内容排期与库存管理', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182277', '低效栏目汰换决策', '[]', 'SKILL', NULL, '["JC-1URLAHHK3U"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182265 栏目整体规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182266 团队任务分派审稿 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182267 成片终审把关 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182268 账号数据目标管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182269 MCN与达人合作管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182271 爆款方法论沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182272 人才培养与带教 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182274 平台规则与审核红线培训 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182275 有编导团队管理经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182277 低效栏目汰换决策 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 文旅视频编导（职位码: JC-2KMTLMXBJI）| 2026-11-29 | 编码区间 SK182278~SK182295 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK182278', '文旅目的地脚本创作', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182279', '景点行程踩点', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182281', '出镜口播稿撰写', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182282', '季节与光线选景规划', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182284', '剧情化 travel vlog 结构', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182285', '口播词与字幕初稿', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182286', '无人机镜头需求规划', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182287', '地方文旅对接沟通', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182288', '观众种草转化设计', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182289', '评论区攻略补充回复', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('EXP182290', '有文旅内容经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明文旅视频或探店编导经验"}', '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182291', '小众玩法挖掘选题', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182292', '四季同点位复拍规划', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182293', '安全告知与免责提示植入', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182294', '多平台分发版本规划', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182295', '合作品牌露出平衡', '[]', 'SKILL', NULL, '["JC-2KMTLMXBJI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182278 文旅目的地脚本创作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182279 景点行程踩点 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182280 人文历史资料梳理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182281 出镜口播稿撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182282 季节与光线选景规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182283 民宿餐饮合作探店 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182284 剧情化 travel vlog 结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182285 口播词与字幕初稿 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182287 地方文旅对接沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182288 观众种草转化设计 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182290 有文旅内容经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182291 小众玩法挖掘选题 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182293 安全告知与免责提示植入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182294 多平台分发版本规划 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-072 广播·影视 × 职位 信息流编导（职位码: JC-2FED2XDLYN）| 2026-11-29 | 编码区间 SK182296~SK182314 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK182297', '卖点痛点前置结构', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182298', '多版本口播稿批量产出', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182300', '转化组件植入设计', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182301', '投后数据看板分析', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182303', '演员自述与剧情类测试', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182304', '落地页信息一致性核对', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('MED182306', 'AB测试变量控制', '[]', 'METHOD', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182307', '竞品素材监测拆解', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182308', '翻拍成本控制', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('EXP182309', '有信息流编导经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明信息流广告编导经验"}', '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182310', '口播演员选角与试镜', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182311', '淡旺季素材储备排期', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182312', '素材衰减预警与补拍', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182313', '行业资质与平台审核应对', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182314', '单条成本与转化核算', '[]', 'SKILL', NULL, '["JC-2FED2XDLYN"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182296 投放脚本创作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182297 卖点痛点前置结构 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182298 多版本口播稿批量产出 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182299 素材钩子开头设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182300 转化组件植入设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182301 投后数据看板分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182302 高消耗素材拆解复制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182303 演员自述与剧情类测试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182304 落地页信息一致性核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182305 合规词与违禁词规避 | LLM_GEN 待人工补充来源

-- [REVIEW] MED182306 AB测试变量控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182307 竞品素材监测拆解 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182308 翻拍成本控制 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182309 有信息流编导经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182310 口播演员选角与试镜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182311 淡旺季素材储备排期 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182313 行业资质与平台审核应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182314 单条成本与转化核算 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK182315', '二手车内容选题策划', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182317', '收车验车知识转化内容', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182318', '砍价剧情设计', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182320', '实拍看车动线脚本', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182321', '检测过程可视化呈现', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182323', '评论区车型咨询回复', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182324', '平台规则与广告合规', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182326', '直播预告切片联动', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182327', '粉丝画像与本地化运营', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('EXP182329', '有汽车内容经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明汽车或二手车内容经验"}', '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182330', '过户流程科普选题', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),


  ('SK182332', '门店到店转化路径埋点', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('SK182333', '同行爆款拆解借鉴', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),

  ('SK182334', '雨雪天拍摄替代方案', '[]', 'SKILL', NULL, '["JC-23QUIZH4QI"]', 'LLM_GEN', 'SK182226', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182315 二手车内容选题策划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182316 车况讲解脚本创作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182317 收车验车知识转化内容 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182318 砍价剧情设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182319 车商人设包装 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182320 实拍看车动线脚本 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182321 检测过程可视化呈现 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182322 价格悬念与留资钩子 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182323 评论区车型咨询回复 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182324 平台规则与广告合规 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182325 车型知识库积累 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182326 直播预告切片联动 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182327 粉丝画像与本地化运营 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182328 成交案例故事化 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182329 有汽车内容经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182330 过户流程科普选题 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182331 事故车避坑系列设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182332 门店到店转化路径埋点 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182333 同行爆款拆解借鉴 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182334 雨雪天拍摄替代方案 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 剪辑助理（职位码: JC-11ABY0KDW8）| 2026-11-29 | 编码区间 SK182335~TOL182354 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill


VALUES
  ('SK182335', '素材整理与归档', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182337', '字幕打轴', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182338', '音画同步检查', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182340', '成片输出与命名规范', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182341', '工程文件整理移交', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182343', '素材补拍需求整理', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182344', '音乐音效素材库检索', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182346', '封面截图截选', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182347', '多版本版本号管理', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182350', '字体版权确认', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182351', '渲染任务排队管理', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182353', '审片室设备调试配合', '[]', 'SKILL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('TOL182354', '剪辑软件基础操作', '[]', 'TOOL', NULL, '["JC-11ABY0KDW8"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)


-- [REVIEW] SK182335 素材整理与归档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182336 粗剪执行 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182338 音画同步检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182339 转码与代理文件生成 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182341 工程文件整理移交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182342 剪辑意见记录跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182343 素材补拍需求整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182344 音乐音效素材库检索 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182345 转场与简单特效套用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182346 封面截图截选 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182347 多版本版本号管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182348 导出规格与平台适配 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182349 有剪辑助理经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182350 字体版权确认 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182351 渲染任务排队管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182352 备份盘与存储管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182353 审片室设备调试配合 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL182354 剪辑软件基础操作 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 信息流剪辑师（职位码: JC-2JSQ9L3W5M）| 2026-11-29 | 编码区间 SK182355~SK182369 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182355', '信息流素材快剪', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182356', '批量套版剪辑', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182357', '多规格竖屏横屏适配', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182358', '高消耗素材结构拆解', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182359', '音效点缀与情绪节奏', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182360', '落地页一致性核对', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182361', '素材测试版本批量输出', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182362', '合规词规避字幕审校', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182363', '素材命名与归档规范', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182365', '翻拍素材二次创作', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182366', '有信息流剪辑经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明信息流或电商剪辑经验"}', '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182368', '音乐版权合规使用', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182369', '成片质量自检清单执行', '[]', 'SKILL', NULL, '["JC-2JSQ9L3W5M"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)


-- [REVIEW] SK182355 信息流素材快剪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182356 批量套版剪辑 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182358 高消耗素材结构拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182359 音效点缀与情绪节奏 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182361 素材测试版本批量输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182362 合规词规避字幕审校 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182364 与编导快速对稿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182365 翻拍素材二次创作 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182367 单日产出量要求达成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182368 音乐版权合规使用 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-072 广播·影视 × 职位 短视频拍摄剪辑师（职位码: JC-1UTLDUJ70J）| 2026-11-29 | 编码区间 SK182370~SK182379 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK182371', '一镜到底与手持稳定', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182372', '多机位素材对齐', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182373', '背景音乐选曲卡点', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182374', '成片多平台适配输出', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182376', '稳定器与滑轨使用', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182377', '室内外光线应对', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182378', '出镜人物引导摆姿', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182379', '设备清单与保养', '[]', 'SKILL', NULL, '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182370 拍摄脚本理解执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182371 一镜到底与手持稳定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182372 多机位素材对齐 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182373 背景音乐选曲卡点 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182374 成片多平台适配输出 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182375 有拍摄剪辑一体经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182376 稳定器与滑轨使用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182377 室内外光线应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182378 出镜人物引导摆姿 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182379 设备清单与保养 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 视频拍摄剪辑师（职位码: JC-2KALZS2P8R）| 2026-11-29 | 编码区间 SK182380~SK182384 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新5+复用15) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182380', '客户需求脚本沟通', '[]', 'SKILL', NULL, '["JC-2KALZS2P8R"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182381', '采访与访谈拍摄布光', '[]', 'SKILL', NULL, '["JC-2KALZS2P8R"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182382', '产品特写与微距拍摄', '[]', 'SKILL', NULL, '["JC-2KALZS2P8R"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182383', '有商业视频经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明商业宣传视频制作经验"}', '["JC-2KALZS2P8R"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK182380 客户需求脚本沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182382 产品特写与微距拍摄 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182383 有商业视频经验 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-072 广播·影视 × 职位 摄影摄像岗（职位码: JC-1NFVOKVF5X）| 2026-11-29 | 编码区间 SK182385~SK182400 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK182386', '构图与光线运用', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182387', '人物肖像布光', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182389', '产品静物拍摄', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182390', '抓拍与瞬间预判', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182392', '精修修图交付', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182393', '照片版权与水印管理', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182394', '拍摄方案与镜单制定', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182396', '影棚灯光设备操作', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182397', '外拍车与外拍电源准备', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182398', '模特引导与配合', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182399', '存储卡管理与双备份', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182400', '拍摄道具搭配建议', '[]', 'SKILL', NULL, '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182385 相机与镜头选用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182386 构图与光线运用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182387 人物肖像布光 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182388 活动跟拍记录 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182389 产品静物拍摄 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182390 抓拍与瞬间预判 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182391 RAW处理与调色 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182392 精修修图交付 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182393 照片版权与水印管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182394 拍摄方案与镜单制定 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182395 有摄影摄像经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182396 影棚灯光设备操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182397 外拍车与外拍电源准备 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182398 模特引导与配合 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182400 拍摄道具搭配建议 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 海外短剧剪辑师（职位码: JC-2ILZERCGGL）| 2026-11-29 | 编码区间 SK182401~EXP182415 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK182401', '短剧节奏快剪', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182402', '付费卡点安排', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182404', '本土化梗与字幕适配', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('SK182405', '素材分级与内容合规', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),


  ('SK182407', '画幅与平台规格适配', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182408', '翻译字幕时间轴校准', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182409', '海外平台审核规则熟悉', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('EXP182410', '有海外短剧剪辑经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明海外短剧或出海内容剪辑经验"}', '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182411', '跨时区审片沟通', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182412', '敏感画面替代镜头处理', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182413', '双语片名与封面制作', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('SK182414', '本地流行音乐替换方案', '[]', 'SKILL', NULL, '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),

  ('EXP182415', '产出效率与集数要求达成', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "岗位注明周产出集数考核"}', '["JC-2ILZERCGGL"]', 'LLM_GEN', 'SK182227', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182401 短剧节奏快剪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182402 付费卡点安排 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182403 多语言字幕制作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182404 本土化梗与字幕适配 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182405 素材分级与内容合规 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182406 集与集钩子衔接 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182407 画幅与平台规格适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182408 翻译字幕时间轴校准 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182410 有海外短剧剪辑经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182411 跨时区审片沟通 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182413 双语片名与封面制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182414 本地流行音乐替换方案 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182415 产出效率与集数要求达成 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 三维动画师（职位码: JC-2OQ7NKC90V）| 2026-11-29 | 编码区间 SK182416~TOL182433 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182416', '骨骼绑定与蒙皮', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182417', '角色与物体动画制作', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182418', '粒子与动力学模拟', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182419', '渲染参数与分层输出', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182420', '摄像机动画与运镜', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182422', '动画曲线与关键帧打磨', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182423', '材质球与UV展开', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182425', '资产库建设维护', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182426', '优化减面与LOD处理', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('EXP182428', '有三维动画经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明三维动画或CG制作经验"}', '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182429', '毛发与布料解算', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182431', '渲染错误排查修复', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182432', '版本与工程路径管理', '[]', 'SKILL', NULL, '["JC-2OQ7NKC90V"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK182416 骨骼绑定与蒙皮 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182418 粒子与动力学模拟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182419 渲染参数与分层输出 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182421 场景资产搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182422 动画曲线与关键帧打磨 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182424 参考与分镜对齐执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182425 资产库建设维护 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182426 优化减面与LOD处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182427 实拍合成对接准备 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182428 有三维动画经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182429 毛发与布料解算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182430 三视图与原画还原 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182431 渲染错误排查修复 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182432 版本与工程路径管理 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL182433 软件插件二次开发应用 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 特效师（职位码: JC-11SKJLCNV8）| 2026-11-29 | 编码区间 SK182434~SK182453 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182434', 'Houdini特效解算', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182435', '烟火水流体模拟', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182436', '破碎与刚体动力学', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182437', '绿幕抠像与合成', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182438', '镜头跟踪与反求', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182439', '光效与氛围合成', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182440', '多通道合成与调色衔接', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182441', '实拍素材颗粒匹配', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182442', '特效镜头预演', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182444', '穿帮修复与清理', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182445', '数字绘景扩展', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182447', '导演审片意见迭代', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('EXP182448', '有影视特效经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明影视特效或合成经验"}', '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182450', '规模与真实感参考采集', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182451', '特效资产复用库', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182453', '合成节点树规范管理', '[]', 'SKILL', NULL, '["JC-11SKJLCNV8"]', 'LLM_GEN', 'SK182228', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK182435 烟火水流体模拟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182436 破碎与刚体动力学 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182438 镜头跟踪与反求 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182439 光效与氛围合成 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182441 实拍素材颗粒匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182442 特效镜头预演 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182443 分层渲染整合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182444 穿帮修复与清理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182445 数字绘景扩展 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182446 解算参数与缓存管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182447 导演审片意见迭代 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP182448 有影视特效经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182449 威亚擦除与rig removal | LLM_GEN 待人工补充来源

-- [REVIEW] SK182450 规模与真实感参考采集 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182451 特效资产复用库 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182452 渲染农场提交与排队 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182453 合成节点树规范管理 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 影视制作师（职位码: JC-7YGWDM6AH）| 2026-11-29 | 编码区间 SK182454~SK182471 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182454', '影片整体后期流程管理', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182455', '混音与声画对位', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182456', '字幕与包装制作', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182457', '成片技术审看', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182458', '播出规格与封装交付', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182460', '审查修改意见执行', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182461', '音效与配乐版权确认', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182463', '多平台转码输出', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182464', '存档与母版管理', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182467', 'HDR与SDR双版本制作', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182468', '降噪与画质增强处理', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182470', '制作周期与节点把控', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182471', '外包环节质量验收', '[]', 'SKILL', NULL, '["JC-7YGWDM6AH"]', 'LLM_GEN', 'SK182228', 3, 2, NULL)


-- [REVIEW] SK182454 影片整体后期流程管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182455 混音与声画对位 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182457 成片技术审看 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182458 播出规格与封装交付 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182460 审查修改意见执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182461 音效与配乐版权确认 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182463 多平台转码输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182464 存档与母版管理 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182466 有影视后期制作经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182467 HDR与SDR双版本制作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182468 降噪与画质增强处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182469 字幕双语与合规校对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182470 制作周期与节点把控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182471 外包环节质量验收 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-072 广播·影视 × 职位 影视项目经理（职位码: JC-2LTZOIWU18）| 2026-11-29 | 编码区间 SK182472~SK182491 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182472', '项目立项与预算编制', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182473', '拍摄周期与排期管理', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182474', '剧组人员招募统筹', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182475', '场地与设备租赁管理', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182476', '分账与结算管理', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182477', '风险评估与预案', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182478', '甲方需求对齐与汇报', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182479', '摄制组现场协调', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182480', '后期制作排期', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182481', '成片交付与验收', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182482', '合同与法务配合', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182483', '物料与服化道预算控制', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182484', '跨团队进度例会', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('SK182485', '差旅与吃住行安排', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),

  ('EXP182486', '有影视项目管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明影视制片或项目管理经验"}', '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182488', '景地踩点与勘景报告', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),
  ('SK182489', '超支预警与成本纠偏', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL),


  ('SK182491', '舆情与上映节点配合', '[]', 'SKILL', NULL, '["JC-2LTZOIWU18"]', 'LLM_GEN', 'SK182228', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK182473 拍摄周期与排期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182474 剧组人员招募统筹 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182476 分账与结算管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182477 风险评估与预案 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182479 摄制组现场协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182480 后期制作排期 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182482 合同与法务配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182483 物料与服化道预算控制 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182485 差旅与吃住行安排 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182486 有影视项目管理经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182488 景地踩点与勘景报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182489 超支预警与成本纠偏 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182491 舆情与上映节点配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-072 广播·影视 × 职位 新媒体主播（职位码: JC-1HK4K7S5U4）| 2026-11-29 | 编码区间 SK182492~SK182510 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK182492', '直播话术设计', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182493', '镜头表现力训练', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182494', '弹幕互动与点名答疑', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182495', '控场与节奏把握', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182496', '留人与憋单话术', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182497', '产品讲解与卖点演示', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182498', '直播复盘数据提升', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182499', '违规词规避与合规直播', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182500', '灯光美颜与设备调试', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182501', '短视频引流预告拍摄', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182502', '粉丝群运营维护', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182503', '活动专场气氛调动', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182504', '突发状况冷场救场', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182506', '投流与自然流配合理解', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182507', '售后问题直播应对口径', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182508', '排班与场次时长达标', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182509', '竞品直播间调研', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182510', '福袋与优惠券机制运用', '[]', 'SKILL', NULL, '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182492 直播话术设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182493 镜头表现力训练 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182494 弹幕互动与点名答疑 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182495 控场与节奏把握 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182496 留人与憋单话术 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182497 产品讲解与卖点演示 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182499 违规词规避与合规直播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182500 灯光美颜与设备调试 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182502 粉丝群运营维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182503 活动专场气氛调动 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP182505 有直播带货或出镜经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182506 投流与自然流配合理解 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182508 排班与场次时长达标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182509 竞品直播间调研 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-072 广播·影视 × 职位 主播运营（职位码: JC-2K3XTANKV0）| 2026-11-29 | 编码区间 SK182511~SK182530 | 来源清单 [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ [994000015] 广播电视管理条例 | 国务院 | http://www.nrta.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK182512', '直播排期与时段优化', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182513', '话术脚本与排品配合', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),


  ('SK182515', '投流计划协同', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),
  ('SK182516', '违禁词培训与巡播纠偏', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),


  ('SK182518', '粉丝群与私域联动', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182519', '场控与气氛组管理', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182520', '主播激励与佣金核算', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182521', '竞品直播间监测', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182522', '货盘结构与组货建议', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182523', '退换货问题协同处理', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182524', '直播设备与场地保障', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('EXP182525', '有主播运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明直播运营或主播管理经验"}', '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182526', '新人主播成长计划', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182527', '大促节点排班作战表', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182528', '舆情与差评预警处理', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182529', '平台活动报名与玩法配置', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL),

  ('SK182530', '切片分发与二创授权管理', '[]', 'SKILL', NULL, '["JC-2K3XTANKV0"]', 'LLM_GEN', 'SK182229', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK182511 主播招募与试播评估 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182512 直播排期与时段优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182513 话术脚本与排品配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182514 直播数据复盘输出 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182515 投流计划协同 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182516 违禁词培训与巡播纠偏 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182517 主播形象与包装建议 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182518 粉丝群与私域联动 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182519 场控与气氛组管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182520 主播激励与佣金核算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK182521 竞品直播间监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182522 货盘结构与组货建议 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182524 直播设备与场地保障 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP182525 有主播运营经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182527 大促节点排班作战表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK182528 舆情与差评预警处理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK182530 切片分发与二创授权管理 | LLM_GEN 待人工补充来源

-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
  ('EXP182240', '有编导经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明短视频编导或内容策划经验"}', '["JC-1395Z5GAK"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('EXP182259', '有编导助理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明编导助理或剧组场记经验"}', '["JC-13TZ55BCED"]', 'LLM_GEN', 'SK182226', 3, 2, NULL),
  ('EXP182375', '有拍摄剪辑一体经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明单人完成拍摄加剪辑经验"}', '["JC-1UTLDUJ70J"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182395', '有摄影摄像经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明商业摄影或摄像经验"}', '["JC-1NFVOKVF5X"]', 'LLM_GEN', 'SK182227', 3, 2, NULL),
  ('EXP182505', '有直播带货或出镜经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明直播出镜或带货经验"}', '["JC-1HK4K7S5U4"]', 'LLM_GEN', 'SK182229', 3, 2, NULL);
COMMIT;
