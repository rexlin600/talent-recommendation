-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-068 广告·传媒·文化·体育 技能树 | 2026-11-29 | N8 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK180001~SK210000
-- =============================================================
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK181283~SK181287 | 来源清单 | 覆盖: 5个(根+域) | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181283', '广告传媒文化体育行业技能域', '[]', 'SKILL', NULL, '["JC-109DO3TU46", "JC-193LBZ73KK", "JC-12F99XRTIU"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK181284', '内容与全媒体技能域', '[]', 'SKILL', NULL, '["JC-109DO3TU46", "JC-18BI7DLOCN", "JC-109YKNDL10"]', 'LLM_GEN', 'SK181283', 2, 2, NULL),
  ('SK181285', '广告投放与媒介技能域', '[]', 'SKILL', NULL, '["JC-193LBZ73KK", "JC-1K8QQ44N7T", "JC-18FP635KDI"]', 'LLM_GEN', 'SK181283', 2, 2, NULL),
  ('SK181286', '公关活动与品牌策划技能域', '[]', 'SKILL', NULL, '["JC-12F99XRTIU", "JC-1JOIRVFOCI", "JC-11WM98GLNF"]', 'LLM_GEN', 'SK181283', 2, 2, NULL),
  ('SK181287', '视听制作技能域', '[]', 'SKILL', NULL, '["JC-18AOPCHT42", "JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181283', 2, 2, NULL)
COMMIT;
-- [REVIEW] SK181283 广告传媒文化体育行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181284 内容与全媒体技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181285 广告投放与媒介技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181286 公关活动与品牌策划技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181287 视听制作技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 全媒体专员（职位码: JC-109DO3TU46）| 2026-11-29 | 编码区间 SK181288~TOL181299 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181288', '稿件撰写与改写', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181289', '多平台分发管理', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181290', '内容日历维护', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181291', '配图与封面制作', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('MED181292', '标题优化技巧', '[]', 'METHOD', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181293', '版权与转载合规', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181294', '读者评论互动维护', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181295', '内容合规自查', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('EXP181296', '有全媒体运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明全媒体或多平台运营经验"}', '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181297', '采编素材整理', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181298', '直播预告与回顾输出', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('TOL181299', '排版工具使用', '[]', 'TOOL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181288 稿件撰写与改写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181289 多平台分发管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181290 内容日历维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181291 配图与封面制作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181292 标题优化技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181293 版权与转载合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181294 读者评论互动维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181295 内容合规自查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181296 有全媒体运营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181297 采编素材整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181298 直播预告与回顾输出 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181299 排版工具使用 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 全媒体编辑（职位码: JC-18BI7DLOCN）| 2026-11-29 | 编码区间 SK181300~SK181309 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181300', '事实核查与纠错', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181301', '三审三校流程执行', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181302', '图片版权审核', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181303', '采访提纲拟定', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181304', '受访者沟通约访', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('EXP181305', '有编辑或采编经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明编辑记者或采编经验"}', '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181306', '数据新闻图表解读', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181307', '短视频脚本编审', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181308', '评论留言精选回复', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181309', '栏目定位与改版建议', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181300 事实核查与纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181301 三审三校流程执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181302 图片版权审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181303 采访提纲拟定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181304 受访者沟通约访 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181305 有编辑或采编经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181306 数据新闻图表解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181307 短视频脚本编审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181308 评论留言精选回复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181309 栏目定位与改版建议 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 新媒体运营专员（职位码: JC-109YKNDL10）| 2026-11-29 | 编码区间 SK181310~SK181321 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181310', '粉丝增长策略', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181311', '评论区互动维护', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181312', '活动贴文策划', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181313', '数据日报与涨粉分析', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181314', '投放素材需求提报', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181315', '达人合作对接', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('EXP181316', '有新媒体运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明新媒体或双微一抖运营经验"}', '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181317', '直播预告与切片分发', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181318', '企业号蓝V认证事务', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181319', '用户画像梳理', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181320', '转化路径埋点确认', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181321', '平台活动报名参与', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181310 粉丝增长策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181311 评论区互动维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181312 活动贴文策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181313 数据日报与涨粉分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181314 投放素材需求提报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181315 达人合作对接 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181316 有新媒体运营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181317 直播预告与切片分发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181318 企业号蓝V认证事务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181319 用户画像梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181320 转化路径埋点确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181321 平台活动报名参与 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 新媒体内容运营（职位码: JC-1DP6PDZP15）| 2026-11-29 | 编码区间 MED181322~SK181330 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新9+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED181322', '爆款内容拆解', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181323', '账号人设定位', '[]', 'SKILL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181324', '用户留言洞察汇总', '[]', 'SKILL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('EXP181325', '有内容运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明内容运营或账号运营经验"}', '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('TOL181326', 'AI辅助创作工具使用', '[]', 'TOOL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('MED181327', '封面图 A/B 测试', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181328', '连载栏目运营', '[]', 'SKILL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181329', '创作者激励活动执行', '[]', 'SKILL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181330', '负面舆情上报', '[]', 'SKILL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL)
COMMIT;
-- [REVIEW] MED181322 爆款内容拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181323 账号人设定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181324 用户留言洞察汇总 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181325 有内容运营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181326 AI辅助创作工具使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181327 封面图 A/B 测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181328 连载栏目运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181329 创作者激励活动执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181330 负面舆情上报 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 新媒体主管（职位码: JC-1A8ZSK5FCV）| 2026-11-29 | 编码区间 SK181331~SK181344 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181331', '新媒体矩阵规划', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181332', '团队排期与审稿', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181333', '内容质量标准制定', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181334', '数据目标与复盘机制', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181335', '达人资源库建设', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181336', '危机舆情应对', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181337', '预算与投放协同', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('EXP181338', '有团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明新媒体团队管理经验"}', '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181339', 'KPI拆解与考核', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181340', '跨部门需求评审', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181341', '内容风控把关', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181342', '年度内容规划', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181343', '代运营供应商管理', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181344', '新媒体预算管理', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181331 新媒体矩阵规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181332 团队排期与审稿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181333 内容质量标准制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181334 数据目标与复盘机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181335 达人资源库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181336 危机舆情应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181337 预算与投放协同 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181338 有团队管理经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181339 KPI拆解与考核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181340 跨部门需求评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181341 内容风控把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181342 年度内容规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181343 代运营供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181344 新媒体预算管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 广告投放运营（职位码: JC-193LBZ73KK）| 2026-11-29 | 编码区间 SK181345~SK181364 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181345', '广告账户搭建', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181346', '定向人群包配置', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181347', '出价与预算调控', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181348', '投放素材测试迭代', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181349', '消耗与成本监控', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181350', 'ROI效果分析', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181351', '落地页优化建议', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181352', '投放日报周报', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181353', '账户违规预警处理', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181354', '创意标签与定向优化', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181355', '再营销策略配置', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181356', '竞品投放观察', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('EXP181357', '有信息流投放经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明信息流或效果广告投放经验"}', '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181358', '归因口径核对', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181359', '素材衰减预警换图', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181360', '渠道组合策略', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181361', '账户结构梳理重构', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181362', '投放合规资质准备', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181363', 'API报表拉取核对', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181364', '假期值守排班', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181345 广告账户搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181346 定向人群包配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181347 出价与预算调控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181348 投放素材测试迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181349 消耗与成本监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181350 ROI效果分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181351 落地页优化建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181352 投放日报周报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181353 账户违规预警处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181354 创意标签与定向优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181355 再营销策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181356 竞品投放观察 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181357 有信息流投放经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181358 归因口径核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181359 素材衰减预警换图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181360 渠道组合策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181361 账户结构梳理重构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181362 投放合规资质准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181363 API报表拉取核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181364 假期值守排班 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 广告运营（职位码: JC-1K8QQ44N7T）| 2026-11-29 | 编码区间 SK181365~SK181384 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181365', '广告位排期管理', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181366', '广告主需求对接', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181367', '素材上线审核', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181368', '曝光与点击监控', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181369', '排期冲突协调', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181370', '广告填充率优化', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181371', '流量分配策略', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181372', '异常流量排查', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181373', '广告数据日报', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181374', '售前方案支持', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181375', '行业客户案例整理', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181376', '广告合规自查', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('EXP181377', '有广告运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明广告平台或媒体运营经验"}', '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181378', '品牌客户档期维护', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('TOL181379', 'SaaS投放工具操作', '[]', 'TOOL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181380', '结算数据核对', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181381', '广告效果结案报告', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181382', '库存预估与售卖建议', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181383', '广告主续单跟进', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181384', '投放排期变更单管理', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181365 广告位排期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181366 广告主需求对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181367 素材上线审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181368 曝光与点击监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181369 排期冲突协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181370 广告填充率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181371 流量分配策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181372 异常流量排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181373 广告数据日报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181374 售前方案支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181375 行业客户案例整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181376 广告合规自查 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181377 有广告运营经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181378 品牌客户档期维护 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181379 SaaS投放工具操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181380 结算数据核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181381 广告效果结案报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181382 库存预估与售卖建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181383 广告主续单跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181384 投放排期变更单管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 媒介运营专员（职位码: JC-18FP635KDI）| 2026-11-29 | 编码区间 SK181385~SK181402 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181385', '媒介资源调研采购', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181386', '媒介排期表制作', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181387', '刊例价谈判', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181388', '投放执行跟进', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181389', '监测报告核对', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181390', '供应商结算核对', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181391', '媒介简报输出', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181392', '竞品媒介动态监测', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181393', '新媒介形式测试', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181394', '媒介组合建议', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181395', '素材物料送审', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181396', 'CPM与CPA口径解释', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181397', '第三方监测码部署核对', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('EXP181398', '有媒介执行经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明媒介购买或媒介执行经验"}', '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181399', 'KOL档期管理', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181400', '媒介比稿支持', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181401', '跨区域媒介协调', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181402', '投放素材归档', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181385 媒介资源调研采购 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181386 媒介排期表制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181387 刊例价谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181388 投放执行跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181389 监测报告核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181390 供应商结算核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181391 媒介简报输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181392 竞品媒介动态监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181393 新媒介形式测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181394 媒介组合建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181395 素材物料送审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181396 CPM与CPA口径解释 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181397 第三方监测码部署核对 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181398 有媒介执行经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181399 KOL档期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181400 媒介比稿支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181401 跨区域媒介协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181402 投放素材归档 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 媒介营销经理（职位码: JC-1ESDEORN4H）| 2026-11-29 | 编码区间 SK181403~MED181419 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181403', '媒介策略制定', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181404', '媒介预算分配', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181405', '大客户提案', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181406', '跨媒介整合传播', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181407', '供应商比价谈判', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181408', '团队任务管理', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181409', '效果归因复盘', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181410', '品牌安全审核', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181411', '年度框架协议谈判', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('EXP181412', '有媒介策略经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明媒介策划或采买策略经验"}', '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181413', '行业媒介趋势研判', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181414', '案例库与比稿素材', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181415', '跨部门预算协同', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181416', '新渠道试点评估', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181417', '结算争议处理', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181418', '代理公司比稿评审', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('MED181419', '媒介团队例会主持', '[]', 'METHOD', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181403 媒介策略制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181404 媒介预算分配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181405 大客户提案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181406 跨媒介整合传播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181407 供应商比价谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181408 团队任务管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181409 效果归因复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181410 品牌安全审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181411 年度框架协议谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181412 有媒介策略经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181413 行业媒介趋势研判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181414 案例库与比稿素材 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181415 跨部门预算协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181416 新渠道试点评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181417 结算争议处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181418 代理公司比稿评审 | LLM_GEN 待人工补充来源
-- [REVIEW] MED181419 媒介团队例会主持 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 公关策划（职位码: JC-12F99XRTIU）| 2026-11-29 | 编码区间 SK181420~SK181436 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181420', '传播方案策划', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181421', '媒体资源对接', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181422', '舆情监测研判', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181423', 'KOL与媒体邀约', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181424', '发言人与QAM准备', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181425', '传播效果评估', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181426', '品牌活动执行', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181427', '媒体采访协调', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181428', '稿件分发与转载跟踪', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('EXP181429', '有公关策划经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明公关传播或媒体策划经验"}', '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181430', '企业社会责任传播', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181431', '危机预案演练', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181432', '媒体资料包准备', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181433', '奖项申报材料组织', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181434', '跨部门信息核实', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181435', '媒体关系库维护', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181436', '传播排期表制定', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181420 传播方案策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181421 媒体资源对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181422 舆情监测研判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181423 KOL与媒体邀约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181424 发言人与QAM准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181425 传播效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181426 品牌活动执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181427 媒体采访协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181428 稿件分发与转载跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181429 有公关策划经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181430 企业社会责任传播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181431 危机预案演练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181432 媒体资料包准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181433 奖项申报材料组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181434 跨部门信息核实 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181435 媒体关系库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181436 传播排期表制定 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 活动策划专员（职位码: JC-1JOIRVFOCI）| 2026-11-29 | 编码区间 SK181437~SK181454 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181437', '活动预算编制', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181438', '供应商询价比价', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181439', '现场执行排期', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181440', '物料设计跟进', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181441', '活动邀约与报名管理', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181442', '现场布置验收', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181443', '活动复盘报告', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181444', '嘉宾接待流程', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181445', '应急预案制定', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181446', '活动数据统计', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('EXP181447', '有活动执行经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明活动策划执行经验"}', '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181448', '直播活动执行配合', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181449', '展台搭建对接', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181450', '活动摄影摄像安排', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181451', '赞助商权益落实', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181452', '会后新闻稿输出', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181453', '活动安全管理检查', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181454', '观众满意度调研', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181437 活动预算编制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181438 供应商询价比价 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181439 现场执行排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181440 物料设计跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181441 活动邀约与报名管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181442 现场布置验收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181443 活动复盘报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181444 嘉宾接待流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181445 应急预案制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181446 活动数据统计 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181447 有活动执行经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181448 直播活动执行配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181449 展台搭建对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181450 活动摄影摄像安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181451 赞助商权益落实 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181452 会后新闻稿输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181453 活动安全管理检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181454 观众满意度调研 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 品牌策划经理（职位码: JC-11WM98GLNF）| 2026-11-29 | 编码区间 SK181455~SK181470 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181455', '品牌定位与价值梳理', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181456', '年度传播规划', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181457', '市场调研与洞察', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181458', '品牌视觉规范管理', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181459', 'campaign创意统筹', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181460', '媒介策略协同', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181461', '竞品品牌监测', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181462', '发布会策划执行', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('EXP181463', '有品牌策划经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明品牌策划或整合营销经验"}', '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181464', '品牌联名合作评估', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181465', '内部品牌宣导培训', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181466', '品牌资产库管理', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181467', '代言人与IP合作管理', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181468', '用户调研访谈组织', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181469', '品牌健康度跟踪', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181470', '包装文案合规审核', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181455 品牌定位与价值梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181456 年度传播规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181457 市场调研与洞察 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181458 品牌视觉规范管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181459 campaign创意统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181460 媒介策略协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181461 竞品品牌监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181462 发布会策划执行 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181463 有品牌策划经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181464 品牌联名合作评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181465 内部品牌宣导培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181466 品牌资产库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181467 代言人与IP合作管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181468 用户调研访谈组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181469 品牌健康度跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181470 包装文案合规审核 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 摄像师（职位码: JC-18AOPCHT42）| 2026-11-29 | 编码区间 SK181471~SK181490 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181471', '机位布置与运镜设计', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181472', '灯光布光调整', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181473', '白平衡与曝光控制', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181474', '景别与构图运用', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181475', '跟焦与稳定器操作', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181476', '收音与调音配合', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181477', '多机位拍摄协调', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181478', '素材备份与转码', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181479', '拍摄脚本与分镜执行', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181480', '现场记录与补拍判断', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181481', '器材保养与装箱', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181482', '绿幕与实拍结合', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('EXP181483', '有商业拍摄经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明商业广告或活动拍摄经验"}', '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181484', '人物专访布光', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181485', '运动镜头拍摄', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('TOL181486', '航拍器操作', '[]', 'TOOL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181487', '拍摄许可与场地踩点', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181488', '素材场记单整理', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181489', '拍摄通告单执行', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181490', '设备租赁比价', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181471 机位布置与运镜设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181472 灯光布光调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181473 白平衡与曝光控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181474 景别与构图运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181475 跟焦与稳定器操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181476 收音与调音配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181477 多机位拍摄协调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181478 素材备份与转码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181479 拍摄脚本与分镜执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181480 现场记录与补拍判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181481 器材保养与装箱 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181482 绿幕与实拍结合 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181483 有商业拍摄经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181484 人物专访布光 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181485 运动镜头拍摄 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181486 航拍器操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181487 拍摄许可与场地踩点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181488 素材场记单整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181489 拍摄通告单执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181490 设备租赁比价 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 素材剪辑师（职位码: JC-13CGIZ3RQ1）| 2026-11-29 | 编码区间 SK181491~SK181508 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK181491', '剪辑节奏把控', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181492', '调色与统一风格', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181493', '字幕与花字制作', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181494', '音效与配乐铺点', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181495', '粗剪精剪流程', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181496', '多版本成片输出', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181497', '素材管理与工程整理', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181498', '转场与特效运用', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181499', '片头片尾包装', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181500', '审片意见修改', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('EXP181501', '有剪辑工作经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明短视频或广告剪辑经验"}', '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181502', '横竖屏多规格适配', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181503', '口播削词与卡点', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('TOL181504', 'AI粗剪工具辅助', '[]', 'TOOL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181505', '封面图截选建议', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181506', '版权音乐素材合规使用', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181507', '多语言字幕适配', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181508', '成片交付规范管理', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL)
COMMIT;
-- [REVIEW] SK181491 剪辑节奏把控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181492 调色与统一风格 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181493 字幕与花字制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181494 音效与配乐铺点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181495 粗剪精剪流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181496 多版本成片输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181497 素材管理与工程整理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181498 转场与特效运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181499 片头片尾包装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181500 审片意见修改 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181501 有剪辑工作经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181502 横竖屏多规格适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181503 口播削词与卡点 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL181504 AI粗剪工具辅助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181505 封面图截选建议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181506 版权音乐素材合规使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181507 多语言字幕适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181508 成片交付规范管理 | LLM_GEN 待人工补充来源
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值

-- =============================================================

-- 行业 BOSS-068 广告·传媒·文化·体育 技能树 | 2026-11-29 | N8 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK180001~SK210000

-- =============================================================

-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK181283~SK181287 | 来源清单 | 覆盖: 5个(根+域) | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK181284', '内容与全媒体技能域', '[]', 'SKILL', NULL, '["JC-109DO3TU46", "JC-18BI7DLOCN", "JC-109YKNDL10"]', 'LLM_GEN', 'SK181283', 2, 2, NULL),
  ('SK181285', '广告投放与媒介技能域', '[]', 'SKILL', NULL, '["JC-193LBZ73KK", "JC-1K8QQ44N7T", "JC-18FP635KDI"]', 'LLM_GEN', 'SK181283', 2, 2, NULL),


  ('SK181287', '视听制作技能域', '[]', 'SKILL', NULL, '["JC-18AOPCHT42", "JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181283', 2, 2, NULL)
COMMIT;


-- [REVIEW] SK181284 内容与全媒体技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181285 广告投放与媒介技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181286 公关活动与品牌策划技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181287 视听制作技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 全媒体专员（职位码: JC-109DO3TU46）| 2026-11-29 | 编码区间 SK181288~TOL181299 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181288', '稿件撰写与改写', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181289', '多平台分发管理', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181290', '内容日历维护', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181291', '配图与封面制作', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),


  ('SK181293', '版权与转载合规', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181294', '读者评论互动维护', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),


  ('EXP181296', '有全媒体运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明全媒体或多平台运营经验"}', '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181297', '采编素材整理', '[]', 'SKILL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),


  ('TOL181299', '排版工具使用', '[]', 'TOOL', NULL, '["JC-109DO3TU46"]', 'LLM_GEN', 'SK181284', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK181289 多平台分发管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181290 内容日历维护 | LLM_GEN 待人工补充来源


-- [REVIEW] MED181292 标题优化技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181293 版权与转载合规 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181295 内容合规自查 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181296 有全媒体运营经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181297 采编素材整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181298 直播预告与回顾输出 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL181299 排版工具使用 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 全媒体编辑（职位码: JC-18BI7DLOCN）| 2026-11-29 | 编码区间 SK181300~SK181309 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181300', '事实核查与纠错', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181301', '三审三校流程执行', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181302', '图片版权审核', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181303', '采访提纲拟定', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181304', '受访者沟通约访', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181306', '数据新闻图表解读', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181307', '短视频脚本编审', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181308', '评论留言精选回复', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181309', '栏目定位与改版建议', '[]', 'SKILL', NULL, '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK181301 三审三校流程执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181302 图片版权审核 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181304 受访者沟通约访 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181305 有编辑或采编经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181307 短视频脚本编审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181308 评论留言精选回复 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 新媒体运营专员（职位码: JC-109YKNDL10）| 2026-11-29 | 编码区间 SK181310~SK181321 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181310', '粉丝增长策略', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181311', '评论区互动维护', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181312', '活动贴文策划', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181313', '数据日报与涨粉分析', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181314', '投放素材需求提报', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181315', '达人合作对接', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('EXP181316', '有新媒体运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明新媒体或双微一抖运营经验"}', '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181317', '直播预告与切片分发', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181318', '企业号蓝V认证事务', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181319', '用户画像梳理', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181320', '转化路径埋点确认', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181321', '平台活动报名参与', '[]', 'SKILL', NULL, '["JC-109YKNDL10"]', 'LLM_GEN', 'SK181284', 3, 2, NULL)

COMMIT;


-- [REVIEW] SK181311 评论区互动维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181312 活动贴文策划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181314 投放素材需求提报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181315 达人合作对接 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181317 直播预告与切片分发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181318 企业号蓝V认证事务 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181320 转化路径埋点确认 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181321 平台活动报名参与 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('MED181322', '爆款内容拆解', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181323', '账号人设定位', '[]', 'SKILL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181324', '用户留言洞察汇总', '[]', 'SKILL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('TOL181326', 'AI辅助创作工具使用', '[]', 'TOOL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('MED181327', '封面图 A/B 测试', '[]', 'METHOD', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181328', '连载栏目运营', '[]', 'SKILL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181329', '创作者激励活动执行', '[]', 'SKILL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181330', '负面舆情上报', '[]', 'SKILL', NULL, '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL)

COMMIT;

-- [REVIEW] MED181322 爆款内容拆解 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181323 账号人设定位 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181324 用户留言洞察汇总 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181325 有内容运营经验 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL181326 AI辅助创作工具使用 | LLM_GEN 待人工补充来源

-- [REVIEW] MED181327 封面图 A/B 测试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181328 连载栏目运营 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181329 创作者激励活动执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181330 负面舆情上报 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 新媒体主管（职位码: JC-1A8ZSK5FCV）| 2026-11-29 | 编码区间 SK181331~SK181344 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK181331', '新媒体矩阵规划', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181332', '团队排期与审稿', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),


  ('SK181334', '数据目标与复盘机制', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181335', '达人资源库建设', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),


  ('SK181337', '预算与投放协同', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('SK181339', 'KPI拆解与考核', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181340', '跨部门需求评审', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181341', '内容风控把关', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181342', '年度内容规划', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181343', '代运营供应商管理', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),

  ('SK181344', '新媒体预算管理', '[]', 'SKILL', NULL, '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181331 新媒体矩阵规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181332 团队排期与审稿 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181333 内容质量标准制定 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181334 数据目标与复盘机制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181335 达人资源库建设 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181336 危机舆情应对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181337 预算与投放协同 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181338 有团队管理经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181339 KPI拆解与考核 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181341 内容风控把关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181342 年度内容规划 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181344 新媒体预算管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 广告投放运营（职位码: JC-193LBZ73KK）| 2026-11-29 | 编码区间 SK181345~SK181364 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注


INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)


  ('SK181345', '广告账户搭建', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181346', '定向人群包配置', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181348', '投放素材测试迭代', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181349', '消耗与成本监控', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181351', '落地页优化建议', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181352', '投放日报周报', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181354', '创意标签与定向优化', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181355', '再营销策略配置', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181356', '竞品投放观察', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('EXP181357', '有信息流投放经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明信息流或效果广告投放经验"}', '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181358', '归因口径核对', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181359', '素材衰减预警换图', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181360', '渠道组合策略', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181361', '账户结构梳理重构', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181362', '投放合规资质准备', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181363', 'API报表拉取核对', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181364', '假期值守排班', '[]', 'SKILL', NULL, '["JC-193LBZ73KK"]', 'LLM_GEN', 'SK181285', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181345 广告账户搭建 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181346 定向人群包配置 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181347 出价与预算调控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181348 投放素材测试迭代 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181349 消耗与成本监控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181350 ROI效果分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181351 落地页优化建议 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181352 投放日报周报 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181353 账户违规预警处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181354 创意标签与定向优化 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181356 竞品投放观察 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP181357 有信息流投放经验 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181359 素材衰减预警换图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181360 渠道组合策略 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181362 投放合规资质准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181363 API报表拉取核对 | LLM_GEN 待人工补充来源


-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 广告运营（职位码: JC-1K8QQ44N7T）| 2026-11-29 | 编码区间 SK181365~SK181384 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;


  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES


  ('SK181366', '广告主需求对接', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181367', '素材上线审核', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181369', '排期冲突协调', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181370', '广告填充率优化', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181372', '异常流量排查', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181373', '广告数据日报', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181375', '行业客户案例整理', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181376', '广告合规自查', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181378', '品牌客户档期维护', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('TOL181379', 'SaaS投放工具操作', '[]', 'TOOL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181380', '结算数据核对', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181381', '广告效果结案报告', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181382', '库存预估与售卖建议', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181383', '广告主续单跟进', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181384', '投放排期变更单管理', '[]', 'SKILL', NULL, '["JC-1K8QQ44N7T"]', 'LLM_GEN', 'SK181285', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181365 广告位排期管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181366 广告主需求对接 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181367 素材上线审核 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181368 曝光与点击监控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181369 排期冲突协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181370 广告填充率优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181371 流量分配策略 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181372 异常流量排查 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181373 广告数据日报 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181374 售前方案支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181375 行业客户案例整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181376 广告合规自查 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181377 有广告运营经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181378 品牌客户档期维护 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL181379 SaaS投放工具操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181380 结算数据核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181381 广告效果结案报告 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181382 库存预估与售卖建议 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181383 广告主续单跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181384 投放排期变更单管理 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK181385', '媒介资源调研采购', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181387', '刊例价谈判', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181388', '投放执行跟进', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181390', '供应商结算核对', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181391', '媒介简报输出', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181393', '新媒介形式测试', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181394', '媒介组合建议', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181396', 'CPM与CPA口径解释', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181397', '第三方监测码部署核对', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181399', 'KOL档期管理', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181400', '媒介比稿支持', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181402', '投放素材归档', '[]', 'SKILL', NULL, '["JC-18FP635KDI"]', 'LLM_GEN', 'SK181285', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK181386 媒介排期表制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181387 刊例价谈判 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181389 监测报告核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181390 供应商结算核对 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181391 媒介简报输出 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181392 竞品媒介动态监测 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181393 新媒介形式测试 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181394 媒介组合建议 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181395 素材物料送审 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181396 CPM与CPA口径解释 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181397 第三方监测码部署核对 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181398 有媒介执行经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181399 KOL档期管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181400 媒介比稿支持 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181401 跨区域媒介协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181402 投放素材归档 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 媒介营销经理（职位码: JC-1ESDEORN4H）| 2026-11-29 | 编码区间 SK181403~MED181419 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181403', '媒介策略制定', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181404', '媒介预算分配', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181405', '大客户提案', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181406', '跨媒介整合传播', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181407', '供应商比价谈判', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181408', '团队任务管理', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181409', '效果归因复盘', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),

  ('SK181410', '品牌安全审核', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181411', '年度框架协议谈判', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181413', '行业媒介趋势研判', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181414', '案例库与比稿素材', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('SK181416', '新渠道试点评估', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),
  ('SK181417', '结算争议处理', '[]', 'SKILL', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL),


  ('MED181419', '媒介团队例会主持', '[]', 'METHOD', NULL, '["JC-1ESDEORN4H"]', 'LLM_GEN', 'SK181285', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK181404 媒介预算分配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181405 大客户提案 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181407 供应商比价谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181408 团队任务管理 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181410 品牌安全审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181411 年度框架协议谈判 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181413 行业媒介趋势研判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181414 案例库与比稿素材 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181416 新渠道试点评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181417 结算争议处理 | LLM_GEN 待人工补充来源


-- [REVIEW] MED181419 媒介团队例会主持 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 公关策划（职位码: JC-12F99XRTIU）| 2026-11-29 | 编码区间 SK181420~SK181436 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK181420', '传播方案策划', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181421', '媒体资源对接', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181422', '舆情监测研判', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181423', 'KOL与媒体邀约', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181424', '发言人与QAM准备', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181425', '传播效果评估', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181426', '品牌活动执行', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181427', '媒体采访协调', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181428', '稿件分发与转载跟踪', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('EXP181429', '有公关策划经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明公关传播或媒体策划经验"}', '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181430', '企业社会责任传播', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181431', '危机预案演练', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181432', '媒体资料包准备', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181433', '奖项申报材料组织', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181434', '跨部门信息核实', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181435', '媒体关系库维护', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181436', '传播排期表制定', '[]', 'SKILL', NULL, '["JC-12F99XRTIU"]', 'LLM_GEN', 'SK181286', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181420 传播方案策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181421 媒体资源对接 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181423 KOL与媒体邀约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181424 发言人与QAM准备 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181426 品牌活动执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181427 媒体采访协调 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP181429 有公关策划经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181430 企业社会责任传播 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181432 媒体资料包准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181433 奖项申报材料组织 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181435 媒体关系库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181436 传播排期表制定 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK181437', '活动预算编制', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),


  ('SK181439', '现场执行排期', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181440', '物料设计跟进', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181441', '活动邀约与报名管理', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181442', '现场布置验收', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181443', '活动复盘报告', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181444', '嘉宾接待流程', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181445', '应急预案制定', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181446', '活动数据统计', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181448', '直播活动执行配合', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181449', '展台搭建对接', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181450', '活动摄影摄像安排', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181451', '赞助商权益落实', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181452', '会后新闻稿输出', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181453', '活动安全管理检查', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181454', '观众满意度调研', '[]', 'SKILL', NULL, '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181437 活动预算编制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181438 供应商询价比价 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181439 现场执行排期 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181440 物料设计跟进 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181441 活动邀约与报名管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181442 现场布置验收 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181443 活动复盘报告 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181444 嘉宾接待流程 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181445 应急预案制定 | LLM_GEN 待人工补充来源


-- [REVIEW] EXP181447 有活动执行经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181448 直播活动执行配合 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181450 活动摄影摄像安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181451 赞助商权益落实 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181453 活动安全管理检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181454 观众满意度调研 | LLM_GEN 待人工补充来源


START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK181455', '品牌定位与价值梳理', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),


  ('SK181457', '市场调研与洞察', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181458', '品牌视觉规范管理', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),


  ('SK181460', '媒介策略协同', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181461', '竞品品牌监测', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),


  ('EXP181463', '有品牌策划经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明品牌策划或整合营销经验"}', '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('SK181464', '品牌联名合作评估', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),


  ('SK181466', '品牌资产库管理', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181467', '代言人与IP合作管理', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181468', '用户调研访谈组织', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181469', '品牌健康度跟踪', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),

  ('SK181470', '包装文案合规审核', '[]', 'SKILL', NULL, '["JC-11WM98GLNF"]', 'LLM_GEN', 'SK181286', 3, 2, NULL)

COMMIT;

-- [REVIEW] SK181455 品牌定位与价值梳理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181456 年度传播规划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181457 市场调研与洞察 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181458 品牌视觉规范管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181459 campaign创意统筹 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181460 媒介策略协同 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181461 竞品品牌监测 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181462 发布会策划执行 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181463 有品牌策划经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181464 品牌联名合作评估 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181465 内部品牌宣导培训 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181466 品牌资产库管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181467 代言人与IP合作管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181468 用户调研访谈组织 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181469 品牌健康度跟踪 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181470 包装文案合规审核 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 摄像师（职位码: JC-18AOPCHT42）| 2026-11-29 | 编码区间 SK181471~SK181490 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;
INSERT INTO kb_skill


VALUES
  ('SK181471', '机位布置与运镜设计', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181473', '白平衡与曝光控制', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181474', '景别与构图运用', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181476', '收音与调音配合', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181477', '多机位拍摄协调', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181479', '拍摄脚本与分镜执行', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181480', '现场记录与补拍判断', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181482', '绿幕与实拍结合', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('EXP181483', '有商业拍摄经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明商业广告或活动拍摄经验"}', '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181485', '运动镜头拍摄', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('TOL181486', '航拍器操作', '[]', 'TOOL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181488', '素材场记单整理', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181489', '拍摄通告单执行', '[]', 'SKILL', NULL, '["JC-18AOPCHT42"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


COMMIT;
-- [REVIEW] SK181471 机位布置与运镜设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181472 灯光布光调整 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181473 白平衡与曝光控制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181474 景别与构图运用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181475 跟焦与稳定器操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181476 收音与调音配合 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181477 多机位拍摄协调 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181478 素材备份与转码 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181479 拍摄脚本与分镜执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181480 现场记录与补拍判断 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181481 器材保养与装箱 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181482 绿幕与实拍结合 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181483 有商业拍摄经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181484 人物专访布光 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181485 运动镜头拍摄 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL181486 航拍器操作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181487 拍摄许可与场地踩点 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181488 素材场记单整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181489 拍摄通告单执行 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181490 设备租赁比价 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-068 广告·传媒·文化·体育 × 职位 素材剪辑师（职位码: JC-13CGIZ3RQ1）| 2026-11-29 | 编码区间 SK181491~SK181508 | 来源清单 [994000011] 中华人民共和国广告法 | 全国人大常委会 | https://www.samr.gov.cn/ [994000012] 网络信息内容生态治理规定 | 国家互联网信息办公室 | http://www.cac.gov.cn/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES


  ('SK181492', '调色与统一风格', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181493', '字幕与花字制作', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181495', '粗剪精剪流程', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181496', '多版本成片输出', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181498', '转场与特效运用', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181499', '片头片尾包装', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181502', '横竖屏多规格适配', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181503', '口播削词与卡点', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181505', '封面图截选建议', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),
  ('SK181506', '版权音乐素材合规使用', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL),


  ('SK181508', '成片交付规范管理', '[]', 'SKILL', NULL, '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL)
COMMIT;


-- [REVIEW] SK181492 调色与统一风格 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181493 字幕与花字制作 | LLM_GEN 待人工补充来源


-- [REVIEW] SK181495 粗剪精剪流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK181496 多版本成片输出 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181497 素材管理与工程整理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181498 转场与特效运用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181499 片头片尾包装 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181500 审片意见修改 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP181501 有剪辑工作经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181502 横竖屏多规格适配 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181503 口播削词与卡点 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL181504 AI粗剪工具辅助 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181505 封面图截选建议 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181506 版权音乐素材合规使用 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181507 多语言字幕适配 | LLM_GEN 待人工补充来源

-- [REVIEW] SK181508 成片交付规范管理 | LLM_GEN 待人工补充来源


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP181305', '有编辑或采编经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明编辑记者或采编经验"}', '["JC-18BI7DLOCN"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('EXP181325', '有内容运营经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明内容运营或账号运营经验"}', '["JC-1DP6PDZP15"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('EXP181338', '有团队管理经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明新媒体团队管理经验"}', '["JC-1A8ZSK5FCV"]', 'LLM_GEN', 'SK181284', 3, 2, NULL),
  ('EXP181447', '有活动执行经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明活动策划执行经验"}', '["JC-1JOIRVFOCI"]', 'LLM_GEN', 'SK181286', 3, 2, NULL),
  ('EXP181501', '有剪辑工作经验', '[]', 'EXPERIENCE', '{"auto_apply": false, "rule": "任职要求注明短视频或广告剪辑经验"}', '["JC-13CGIZ3RQ1"]', 'LLM_GEN', 'SK181287', 3, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 5 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
