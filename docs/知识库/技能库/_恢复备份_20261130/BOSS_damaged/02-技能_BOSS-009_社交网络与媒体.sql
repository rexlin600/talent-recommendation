-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-009 社交网络与媒体 技能树 | 2026-11-29 | N3 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK045001~SK060000 
-- =============================================================
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK046203 | 来源清单 | 覆盖: 行业根+3个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046203', '社交网络与媒体行业技能域', '[]', 'SKILL', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN","JC-10VF8KD6OY"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK046204', '用户运营与增长技能域', '[]', 'SKILL', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN","JC-10VF8KD6OY"]', 'LLM_GEN', 'SK046203', 2, 2, NULL),
  ('SK046205', '内容与新媒体技能域', '[]', 'SKILL', NULL, '["JC-1CR5VH3XAJ","JC-12ZG6NGQFH","JC-109YKNDL10"]', 'LLM_GEN', 'SK046203', 2, 2, NULL),
  ('SK046206', '直播技能域', '[]', 'SKILL', NULL, '["JC-1LUHNAFXMH","JC-1K7RH9BRAV","JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046203', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK046203 社交网络与媒体行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046204 用户运营与增长技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046205 内容与新媒体技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046206 直播技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 用户运营（职位码: JC-1VFQOMXKJ2）| 2026-11-29 | 编码区间 MED046207~MED046389 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046207', '留存促活', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN","JC-10VF8KD6OY"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046209', '用户画像应用', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN","JC-18G1UQI3PH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046210', '用户调研', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN","JC-18G1UQI3PH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046211', '用户反馈处理', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN","JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046213', '运营复盘', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN","JC-10VF8KD6OY"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('SK046214', '跨职能协作', '[]', 'SKILL', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN","JC-10VF8KD6OY"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046215', '用户成长体系', '["等级体系"]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046216', '新手期运营', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046217', '流失召回', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2","JC-10VF8KD6OY"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046218', '标签体系运营', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046219', '社群活动策划', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2","JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046220', '触达文案', '["推送文案"]', 'METHOD', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN","JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046388', '满意度回访', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046389', '分层触达策略', '[]', 'METHOD', NULL, '["JC-1VFQOMXKJ2","JC-167K4NQVKN"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046207 留存促活 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046209 用户画像应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046210 用户调研 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046211 用户反馈处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046213 运营复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046214 跨职能协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046215 用户成长体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046216 新手期运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046217 流失召回 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046218 标签体系运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046219 社群活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046220 触达文案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046388 满意度回访 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046389 分层触达策略 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 用户运营专家（职位码: JC-167K4NQVKN）| 2026-11-29 | 编码区间 MED046221~MED046226 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 22条(新6+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046221', '运营策略制定', '[]', 'METHOD', NULL, '["JC-167K4NQVKN"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('SK046222', '团队辅导', '[]', 'SKILL', NULL, '["JC-167K4NQVKN"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046223', '流程SOP沉淀', '[]', 'METHOD', NULL, '["JC-167K4NQVKN","JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046224', '项目管理推进', '[]', 'METHOD', NULL, '["JC-167K4NQVKN","JC-18G1UQI3PH","JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046225', '预算费用管控', '[]', 'METHOD', NULL, '["JC-167K4NQVKN","JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046226', '年度运营规划', '[]', 'METHOD', NULL, '["JC-167K4NQVKN","JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046221 运营策略制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046222 团队辅导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046223 流程SOP沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046224 项目管理推进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046225 预算费用管控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046226 年度运营规划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 用户增长（职位码: JC-10VF8KD6OY）| 2026-11-29 | 编码区间 MED046208~MED046393 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046208', '拉新策略', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY","JC-18G1UQI3PH","JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046227', '增长模型', '["AARRR"]', 'METHOD', NULL, '["JC-10VF8KD6OY","JC-18G1UQI3PH","JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046228', '病毒裂变机制', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY","JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046229', '渠道投放协同', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY","JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046230', '增长实验', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY","JC-18G1UQI3PH","JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046231', '邀请机制', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY","JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046232', '新用户激活', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY","JC-18G1UQI3PH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046233', '跨端增长', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY","JC-18G1UQI3PH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046390', '增长渠道拓展', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046391', '病毒系数优化', '["K因子"]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046392', '增长预算分配', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046393', '增长团队协同', '[]', 'METHOD', NULL, '["JC-10VF8KD6OY"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046208 拉新策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046227 增长模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046228 病毒裂变机制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046229 渠道投放协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046230 增长实验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046231 邀请机制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046232 新用户激活 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046233 跨端增长 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046390 增长渠道拓展 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046391 病毒系数优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046392 增长预算分配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046393 增长团队协同 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 用户增长产品经理（职位码: JC-18G1UQI3PH）| 2026-11-29 | 编码区间 MED046234~MED046397 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046234', '埋点需求', '[]', 'METHOD', NULL, '["JC-18G1UQI3PH","JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('TOL046235', '实验平台应用', '[]', 'TOOL', NULL, '["JC-18G1UQI3PH","JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046236', '用户旅程设计', '[]', 'METHOD', NULL, '["JC-18G1UQI3PH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046237', '增长工具评估', '[]', 'METHOD', NULL, '["JC-18G1UQI3PH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046394', '增长需求优先级', '[]', 'METHOD', NULL, '["JC-18G1UQI3PH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('TOL046395', '数据分析工具应用', '[]', 'TOOL', NULL, '["JC-18G1UQI3PH","JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046396', '增长产品设计', '[]', 'METHOD', NULL, '["JC-18G1UQI3PH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046397', '实验结论落地', '[]', 'METHOD', NULL, '["JC-18G1UQI3PH","JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046234 埋点需求 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046235 实验平台应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046236 用户旅程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046237 增长工具评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046394 增长需求优先级 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046395 数据分析工具应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046396 增长产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046397 实验结论落地 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 会员运营专员（职位码: JC-12QDWYRN7D）| 2026-11-29 | 编码区间 MED046238~MED046398 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046238', '付费会员运营', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046239', '积分商城运营', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046240', '权益配置', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046241', '会员数据分析', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046242', '续费策略', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046243', '会员活动策划', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046244', '储值卡券运营', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046245', '会员生命周期运营', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046246', '高价值会员维护', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046251', '复购提升', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D","JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046252', '会员日运营', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D","JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046398', '会员权益成本核算', '[]', 'METHOD', NULL, '["JC-12QDWYRN7D"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046238 付费会员运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046239 积分商城运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046240 权益配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046241 会员数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046242 续费策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046243 会员活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046244 储值卡券运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046245 会员生命周期运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046246 高价值会员维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046251 复购提升 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046252 会员日运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046398 会员权益成本核算 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 私域运营经理（职位码: JC-1A1BP88O75）| 2026-11-29 | 编码区间 TOL046212~MED046253 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 22条(新6+复用16) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL046212', '私域工具使用', '["企微运营"]', 'TOOL', NULL, '["JC-1A1BP88O75"]', 'MINED', 'SK046204', 3, 2, '[980000020]'),
  ('SK046247', '私域流量池', '[]', 'SKILL', NULL, '["JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046248', '社群SOP', '[]', 'METHOD', NULL, '["JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046249', '一对一私聊转化', '[]', 'METHOD', NULL, '["JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046250', '渠道活码追踪', '[]', 'METHOD', NULL, '["JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046253', '私域复盘', '[]', 'METHOD', NULL, '["JC-1A1BP88O75"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046247 私域流量池 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046248 社群SOP | LLM_GEN 待人工补充来源
-- [REVIEW] MED046249 一对一私聊转化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046250 渠道活码追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046253 私域复盘 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 用户增长数据分析（职位码: JC-11KFYI1BO5）| 2026-11-29 | 编码区间 MED046254~MED046400 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 22条(新8+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046254', '增长指标体系', '[]', 'METHOD', NULL, '["JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046255', '渠道归因', '[]', 'METHOD', NULL, '["JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046256', '留存预测', '[]', 'METHOD', NULL, '["JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046257', 'LTV 建模', '[]', 'METHOD', NULL, '["JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046258', '用户路径分析', '[]', 'METHOD', NULL, '["JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046259', '报表自动化', '[]', 'METHOD', NULL, '["JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046399', '增长数据周报', '[]', 'METHOD', NULL, '["JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046400', '多维归因分析', '[]', 'METHOD', NULL, '["JC-11KFYI1BO5"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046254 增长指标体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046255 渠道归因 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046256 留存预测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046257 LTV 建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046258 用户路径分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046259 报表自动化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046399 增长数据周报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046400 多维归因分析 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 社区内容运营（职位码: JC-1CR5VH3XAJ）| 2026-11-29 | 编码区间 MED046260~MED046403 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046260', '热点追踪', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ","JC-12ZG6NGQFH","JC-109YKNDL10"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046262', '互动维护', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ","JC-12ZG6NGQFH","JC-109YKNDL10"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046263', '内容版权合规', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ","JC-12ZG6NGQFH","JC-12SVMIU61S"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046265', '封面与排版', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ","JC-109YKNDL10","JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('SK046266', '社区氛围建设', '[]', 'SKILL', NULL, '["JC-1CR5VH3XAJ"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046267', '话题运营', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ","JC-12ZG6NGQFH","JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046268', '版规制定', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046269', '评论管理', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ","JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046270', '社区活动', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046271', 'KOC 培养', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ","JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046272', '负反馈处理', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ","JC-14574J73FL","JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046401', '版本变更管理', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046402', '惩罚申诉处理', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046403', '社区数据健康度', '[]', 'METHOD', NULL, '["JC-1CR5VH3XAJ"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046260 热点追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046262 互动维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046263 内容版权合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046265 封面与排版 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046266 社区氛围建设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046267 话题运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046268 版规制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046269 评论管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046270 社区活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046271 KOC 培养 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046272 负反馈处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046401 版本变更管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046402 惩罚申诉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046403 社区数据健康度 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 短篇内容运营（职位码: JC-12ZG6NGQFH）| 2026-11-29 | 编码区间 SK046261~MED046282 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046261', '平台规则认知', '[]', 'SKILL', NULL, '["JC-12ZG6NGQFH","JC-109YKNDL10","JC-1DP6PDZP15"]', 'MINED', 'SK046205', 3, 2, '[980000021]'),
  ('MED046264', '标题打磨', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH","JC-109YKNDL10","JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046273', '短篇策划', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046274', '完读率优化', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046275', '章节节奏控制', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046276', '付费章节设计', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046277', '免费与付费策略', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046278', '书评维护', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046279', '追更运营', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046280', '排行榜运营', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046281', '类目运营', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH","JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046282', '作者合作', '[]', 'METHOD', NULL, '["JC-12ZG6NGQFH","JC-1DLVJHHPBG","JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046264 标题打磨 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046273 短篇策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046274 完读率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046275 章节节奏控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046276 付费章节设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046277 免费与付费策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046278 书评维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046279 追更运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046280 排行榜运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046281 类目运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046282 作者合作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 新媒体运营专员（职位码: JC-109YKNDL10）| 2026-11-29 | 编码区间 MED046283~MED046405 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046283', '账号定位', '[]', 'METHOD', NULL, '["JC-109YKNDL10","JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046284', '粉丝互动', '[]', 'METHOD', NULL, '["JC-109YKNDL10","JC-1DP6PDZP15","JC-12SVMIU61S"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046285', '官方活动参与', '[]', 'METHOD', NULL, '["JC-109YKNDL10","JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046286', '后台数据分析', '[]', 'METHOD', NULL, '["JC-109YKNDL10","JC-1DP6PDZP15","JC-12SVMIU61S"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046287', '脚本撰写', '[]', 'METHOD', NULL, '["JC-109YKNDL10","JC-12SVMIU61S","JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046288', '私信运营', '[]', 'METHOD', NULL, '["JC-109YKNDL10","JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046289', '账号矩阵', '[]', 'METHOD', NULL, '["JC-109YKNDL10","JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046290', '内容合规自检', '[]', 'METHOD', NULL, '["JC-109YKNDL10","JC-1DP6PDZP15","JC-12SVMIU61S"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046404', '粉丝增长分析', '[]', 'METHOD', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046405', '平台活动复盘', '[]', 'METHOD', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046283 账号定位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046284 粉丝互动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046285 官方活动参与 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046286 后台数据分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046287 脚本撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046288 私信运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046289 账号矩阵 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046290 内容合规自检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046404 粉丝增长分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046405 平台活动复盘 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 新媒体内容运营（职位码: JC-1DP6PDZP15）| 2026-11-29 | 编码区间 MED046291~MED046299 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 31条(新9+复用22) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046291', '图文策划', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046292', '长图文排版', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046293', '条漫策划', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046294', '系列栏目运营', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15","JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046295', '转载授权管理', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046296', '多平台分发', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15","JC-12SVMIU61S","JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046297', '粉丝画像分析', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15","JC-12SVMIU61S"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046298', '品牌调性把控', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15","JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046299', '舆情响应', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15","JC-14574J73FL","JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046291 图文策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046292 长图文排版 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046293 条漫策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046294 系列栏目运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046295 转载授权管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046296 多平台分发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046297 粉丝画像分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046298 品牌调性把控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046299 舆情响应 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 短视频内容策划（职位码: JC-12SVMIU61S）| 2026-11-29 | 编码区间 MED046300~MED046308 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046300', '短视频脚本', '["脚本结构"]', 'METHOD', NULL, '["JC-12SVMIU61S"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046301', '黄金三秒钩子', '[]', 'METHOD', NULL, '["JC-12SVMIU61S"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046302', '分镜设计', '[]', 'METHOD', NULL, '["JC-12SVMIU61S","JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046303', '拍摄执行', '[]', 'METHOD', NULL, '["JC-12SVMIU61S","JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046304', '剪辑节奏', '[]', 'METHOD', NULL, '["JC-12SVMIU61S","JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046305', '字幕包装', '[]', 'METHOD', NULL, '["JC-12SVMIU61S","JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046306', '选题库建设', '[]', 'METHOD', NULL, '["JC-12SVMIU61S"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046307', '数据驱动选题', '[]', 'METHOD', NULL, '["JC-12SVMIU61S"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046308', '竖屏叙事', '[]', 'METHOD', NULL, '["JC-12SVMIU61S"]', 'LLM_GEN', 'SK046205', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046300 短视频脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046301 黄金三秒钩子 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046302 分镜设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046303 拍摄执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046304 剪辑节奏 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046305 字幕包装 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046306 选题库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046307 数据驱动选题 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046308 竖屏叙事 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 财经内容运营（职位码: JC-1DLVJHHPBG）| 2026-11-29 | 编码区间 MED046309~MED046423 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046309', '财经资讯编排', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046310', '盘面解读', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046311', '财经合规审核', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046312', '数据图表新闻', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046313', '财经栏目运营', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046314', '专家约稿', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046315', '快讯时效管理', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046316', '投资者教育', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046317', '财经活动策划', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046318', '合规表述规范', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046406', '财经用户分层', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046407', '付费专栏运营', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046408', '行情提醒推送', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046409', '财经直播配合', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG","JC-1LUHNAFXMH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046410', '券商合作内容', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046411', '研报解读', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046423', '财经内容风控', '[]', 'METHOD', NULL, '["JC-1DLVJHHPBG"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046309 财经资讯编排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046310 盘面解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046311 财经合规审核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046312 数据图表新闻 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046313 财经栏目运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046314 专家约稿 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046315 快讯时效管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046316 投资者教育 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046317 财经活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046318 合规表述规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046406 财经用户分层 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046407 付费专栏运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046408 行情提醒推送 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046409 财经直播配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046410 券商合作内容 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046411 研报解读 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046423 财经内容风控 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 泛资讯运营经理（职位码: JC-14574J73FL）| 2026-11-29 | 编码区间 MED046319~MED046328 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046319', '资讯分发策略', '[]', 'METHOD', NULL, '["JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046320', '内容池管理', '[]', 'METHOD', NULL, '["JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('SK046321', '推荐机制认知', '[]', 'SKILL', NULL, '["JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046322', '时效性运营', '[]', 'METHOD', NULL, '["JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046323', '地域资讯运营', '[]', 'METHOD', NULL, '["JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046324', '垂类深耕', '[]', 'METHOD', NULL, '["JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046325', '问答社区运营', '[]', 'METHOD', NULL, '["JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046326', '热点聚合', '[]', 'METHOD', NULL, '["JC-14574J73FL","JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046327', '作者扶持', '[]', 'METHOD', NULL, '["JC-14574J73FL"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046328', '内容安全策略', '[]', 'METHOD', NULL, '["JC-14574J73FL","JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046319 资讯分发策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046320 内容池管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046321 推荐机制认知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046322 时效性运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046323 地域资讯运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046324 垂类深耕 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046325 问答社区运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046326 热点聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046327 作者扶持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046328 内容安全策略 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 热点治理策略经理（职位码: JC-159WDMX910）| 2026-11-29 | 编码区间 MED046329~MED046338 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046329', '热点识别策略', '[]', 'METHOD', NULL, '["JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046330', '谣言治理', '[]', 'METHOD', NULL, '["JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046331', '低质内容治理', '[]', 'METHOD', NULL, '["JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046332', '治理标准制定', '[]', 'METHOD', NULL, '["JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046333', '策略上线评估', '[]', 'METHOD', NULL, '["JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046334', '机器审核协同', '[]', 'METHOD', NULL, '["JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046335', '人工复核机制', '[]', 'METHOD', NULL, '["JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046336', '治理数据指标', '[]', 'METHOD', NULL, '["JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046337', '跨部门治理协同', '[]', 'METHOD', NULL, '["JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046338', '风险分级', '[]', 'METHOD', NULL, '["JC-159WDMX910"]', 'LLM_GEN', 'SK046205', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046329 热点识别策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046330 谣言治理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046331 低质内容治理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046332 治理标准制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046333 策略上线评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046334 机器审核协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046335 人工复核机制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046336 治理数据指标 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046337 跨部门治理协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046338 风险分级 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 品牌短视频摄制专员（职位码: JC-119YRUX26K）| 2026-11-29 | 编码区间 SK046339~MED046347 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 23条(新9+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046339', '品牌宣传片', '[]', 'SKILL', NULL, '["JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('SK046340', '产品视频制作', '[]', 'SKILL', NULL, '["JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046341', '拍摄企划', '[]', 'METHOD', NULL, '["JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046342', '灯光布景', '[]', 'METHOD', NULL, '["JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046343', '运镜技巧', '[]', 'METHOD', NULL, '["JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046344', '后期调色', '[]', 'METHOD', NULL, '["JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046345', '配音配乐选择', '[]', 'METHOD', NULL, '["JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046346', '素材库管理', '[]', 'METHOD', NULL, '["JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL),
  ('MED046347', '版权素材采购', '[]', 'METHOD', NULL, '["JC-119YRUX26K"]', 'LLM_GEN', 'SK046205', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046339 品牌宣传片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK046340 产品视频制作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046341 拍摄企划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046342 灯光布景 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046343 运镜技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046344 后期调色 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046345 配音配乐选择 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046346 素材库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046347 版权素材采购 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 直播运营专员（职位码: JC-1LUHNAFXMH）| 2026-11-29 | 编码区间 MED046348~MED046419 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046348', '直播脚本策划', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH","JC-1K7RH9BRAV","JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046349', '直播间搭建', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH","JC-1K7RH9BRAV","JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046351', '互动玩法', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH","JC-1K7RH9BRAV","JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046352', '投流投放', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH","JC-1K7RH9BRAV","JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046353', '违规处理', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH","JC-1K7RH9BRAV","JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046354', '直播预热', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH","JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046355', '场控执行', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046356', '商品上架配合', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046357', '优惠券设置', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046358', '直播间评论引导', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('TOL046359', '中控操作', '[]', 'TOOL', NULL, '["JC-1LUHNAFXMH"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046360', '设备调试', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH","JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046361', '临场应变处理', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH","JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046412', '直播选品配合', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH","JC-1K7RH9BRAV"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046413', '话术提醒配合', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046414', '直播节奏卡点', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046415', '售后联动处理', '[]', 'METHOD', NULL, '["JC-1LUHNAFXMH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046419', '粉丝运营配合', '[]', 'METHOD', NULL, '["JC-19N1F2HKLX","JC-1LUHNAFXMH"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046348 直播脚本策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046349 直播间搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046351 互动玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046352 投流投放 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046353 违规处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046354 直播预热 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046355 场控执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046356 商品上架配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046357 优惠券设置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046358 直播间评论引导 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL046359 中控操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046360 设备调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046361 临场应变处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046412 直播选品配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046413 话术提醒配合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046414 直播节奏卡点 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046415 售后联动处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046419 粉丝运营配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 直播运营经理（职位码: JC-1K7RH9BRAV）| 2026-11-29 | 编码区间 MED046350~MED046417 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 21条(新13+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046350', '主播管理', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV","JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046362', '直播体系搭建', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV","JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046363', '团队建设', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046364', '主播孵化', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV","JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046365', '直播招商', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV","JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046366', '投入产出分析', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV","JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046367', '直播间装修策略', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046368', '数据看板搭建', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV","JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046369', '跨平台直播策略', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV","JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046370', '大型直播统筹', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV","JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046371', '供应链协同', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046416', '直播间矩阵', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046417', '平台生态合作', '[]', 'METHOD', NULL, '["JC-1K7RH9BRAV"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046350 主播管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046362 直播体系搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046363 团队建设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046364 主播孵化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046365 直播招商 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046366 投入产出分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046367 直播间装修策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046368 数据看板搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046369 跨平台直播策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046370 大型直播统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046371 供应链协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046416 直播间矩阵 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046417 平台生态合作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 直播主播专员（职位码: JC-19N1F2HKLX）| 2026-11-29 | 编码区间 SK046372~MED046422 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK046372', '镜头表现力', '[]', 'SKILL', NULL, '["JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046373', '口播话术', '[]', 'METHOD', NULL, '["JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046374', '才艺展示', '[]', 'METHOD', NULL, '["JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046375', '粉丝群维护', '[]', 'METHOD', NULL, '["JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046376', '人设形象管理', '[]', 'METHOD', NULL, '["JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046377', '声音训练', '[]', 'METHOD', NULL, '["JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046418', '试播练习', '[]', 'METHOD', NULL, '["JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046420', '语音语调训练', '[]', 'METHOD', NULL, '["JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046421', '个人IP建设', '[]', 'METHOD', NULL, '["JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046204', 3, 2, NULL),
  ('MED046422', '商品知识学习', '[]', 'METHOD', NULL, '["JC-19N1F2HKLX"]', 'LLM_GEN', 'SK046204', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK046372 镜头表现力 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046373 口播话术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046374 才艺展示 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046375 粉丝群维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046376 人设形象管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046377 声音训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046418 试播练习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046420 语音语调训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046421 个人IP建设 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046422 商品知识学习 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 职位 视频直播运营高级专员（职位码: JC-2B7B9QDSEA）| 2026-11-29 | 编码区间 MED046378~MED046387 | 来源清单 [980000020] 微信开放文档 | 腾讯微信 | https://developers.weixin.qq.com/doc/ [980000021] 抖音创作服务平台 | 抖音 | https://creator.douyin.com/ | 覆盖: 23条(新10+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED046378', '直播策略规划', '[]', 'METHOD', NULL, '["JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046379', '直播技术方案', '[]', 'METHOD', NULL, '["JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046380', '多直播间管理', '[]', 'METHOD', NULL, '["JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046381', '虚拟直播技术', '[]', 'METHOD', NULL, '["JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046382', '直播数据体系', '[]', 'METHOD', NULL, '["JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046383', '大促直播统筹', '[]', 'METHOD', NULL, '["JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046384', '达人直播合作', '[]', 'METHOD', NULL, '["JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046385', '直播间转化优化', '[]', 'METHOD', NULL, '["JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046386', '直播内容审核', '[]', 'METHOD', NULL, '["JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL),
  ('MED046387', '复盘体系建设', '[]', 'METHOD', NULL, '["JC-2B7B9QDSEA"]', 'LLM_GEN', 'SK046206', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED046378 直播策略规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046379 直播技术方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046380 多直播间管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046381 虚拟直播技术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046382 直播数据体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046383 大促直播统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046384 达人直播合作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046385 直播间转化优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046386 直播内容审核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED046387 复盘体系建设 | LLM_GEN 待人工补充来源

-- 来源登记: [998000009] BOSS直聘社交网络与媒体行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-009 社交网络与媒体 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210074~EXP210093 | 新增 20 条 | 来源清单 [998000009] | 覆盖: 20 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210074', '新媒体账号运营与涨粉经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖新媒体账号运营与涨粉核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-109YKNDL10"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210075', '社交平台用户增长与裂变经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖社交平台用户增长与裂变核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-10VF8KD6OY"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210076', '品牌短视频摄制与成片交付经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖品牌短视频摄制与成片交付核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-119YRUX26K"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210077', '抖音用户增长数据分析经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖抖音用户增长数据分析核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-11KFYI1BO5"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210078', '社交平台会员运营与召回经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖社交平台会员运营与召回核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12QDWYRN7D"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210079', '短视频内容策划与选题经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖短视频内容策划与选题核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12SVMIU61S"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210080', '短图文内容生产与运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖短图文内容生产与运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12ZG6NGQFH"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210081', '泛资讯内容运营与热点运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖泛资讯内容运营与热点运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-14574J73FL"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210082', '内容热点治理与策略运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖内容热点治理与策略运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-159WDMX910"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210083', '社交用户分层运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖社交用户分层运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-167K4NQVKN"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210084', '用户增长产品设计与实验经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖用户增长产品设计与实验核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-18G1UQI3PH"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210085', '直播主播运营与直播带货经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖直播主播运营与直播带货核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-19N1F2HKLX"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210086', '私域社群运营与转化经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖私域社群运营与转化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1A1BP88O75"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210087', '社区内容生态运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖社区内容生态运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1CR5VH3XAJ"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210088', '财经内容生产与合规审核经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖财经内容生产与合规审核核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1DLVJHHPBG"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210089', '新媒体内容运营与分发经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖新媒体内容运营与分发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1DP6PDZP15"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210090', '直播间运营与流量转化经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖直播间运营与流量转化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1K7RH9BRAV"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210091', '直播运营与场控执行经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖直播运营与场控执行核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1LUHNAFXMH"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210092', '社交平台用户运营体系搭建经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖社交平台用户运营体系搭建核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1VFQOMXKJ2"]', 'MINED', NULL, 1, 2, '[998000009]'),
  ('EXP210093', '视频直播运营与活动策划经验', '[]', 'EXPERIENCE', '{"scope":"任职于社交网络与媒体行业相关职位","evidence_criteria":["简历任职记录覆盖视频直播运营与活动策划核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-2B7B9QDSEA"]', 'MINED', NULL, 1, 2, '[998000009]');
COMMIT;
-- [REVIEW] EXP210074 新媒体账号运营与涨粉经验 待人工复核
-- [REVIEW] EXP210075 社交平台用户增长与裂变经验 待人工复核
-- [REVIEW] EXP210076 品牌短视频摄制与成片交付经验 待人工复核
-- [REVIEW] EXP210077 抖音用户增长数据分析经验 待人工复核
-- [REVIEW] EXP210078 社交平台会员运营与召回经验 待人工复核
-- [REVIEW] EXP210079 短视频内容策划与选题经验 待人工复核
-- [REVIEW] EXP210080 短图文内容生产与运营经验 待人工复核
-- [REVIEW] EXP210081 泛资讯内容运营与热点运营经验 待人工复核
-- [REVIEW] EXP210082 内容热点治理与策略运营经验 待人工复核
-- [REVIEW] EXP210083 社交用户分层运营经验 待人工复核
-- [REVIEW] EXP210084 用户增长产品设计与实验经验 待人工复核
-- [REVIEW] EXP210085 直播主播运营与直播带货经验 待人工复核
-- [REVIEW] EXP210086 私域社群运营与转化经验 待人工复核
-- [REVIEW] EXP210087 社区内容生态运营经验 待人工复核
-- [REVIEW] EXP210088 财经内容生产与合规审核经验 待人工复核
-- [REVIEW] EXP210089 新媒体内容运营与分发经验 待人工复核
-- [REVIEW] EXP210090 直播间运营与流量转化经验 待人工复核
-- [REVIEW] EXP210091 直播运营与场控执行经验 待人工复核
-- [REVIEW] EXP210092 社交平台用户运营体系搭建经验 待人工复核
-- [REVIEW] EXP210093 视频直播运营与活动策划经验 待人工复核
