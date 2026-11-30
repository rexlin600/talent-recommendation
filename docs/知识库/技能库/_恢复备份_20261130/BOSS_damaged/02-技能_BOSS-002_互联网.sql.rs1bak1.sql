-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-002 互联网 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 12222 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-002 | 国标等价: GB-642、GB-643
-- =============================================================
-- BATCH: 行业 BOSS-002 互联网 × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK017043~SK017043 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017043', '互联网行业技能域', '["互联网平台技能"]', 'SKILL', NULL, '["产品","运营","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK017043 互联网行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 社区与内容平台产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK017044~SK017138 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 社区形态/创作者生态/互动体系/内容分发产品约90词，口径对齐 CNNIC 网络社区业务分类 | 缺口: 电商直播带货细节归 BOSS-003，本批聚焦社区内容平台
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017044', '社区与内容平台产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017043', 2, 2, NULL),
  ('SK017045', '社区形态与板块', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017044', 3, 2, NULL),
  ('SK017046', '兴趣社区规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017047', '圈子运营产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017048', '话题广场设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017049', '超话产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017050', '贴吧式楼层结构', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017051', '论坛版块治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017052', '问答社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017053', '悬赏问答机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017054', '答主认证体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017055', '经验分享社区', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017056', '攻略社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017057', '同城社区设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017058', '校园社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017059', '职场社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017060', '垂直行业社区', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017061', '匿名社区机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017062', '树洞产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017063', '树洞审核机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017064', '动态流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017065', '好友动态隐私', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017066', '时间线排序策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017067', '热度排序算法配置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017068', '置顶加精规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017069', '沉贴降权规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017045', 4, 2, NULL),
  ('SK017070', '创作者生态产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017044', 3, 2, NULL),
  ('SK017071', '创作者入驻审核', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017072', '实名认证链路', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017073', '创作者等级体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017074', '创作分规则设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017075', '原创声明体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017076', '版权保护产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017077', '创作者学院', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017078', '创作灵感中心', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017079', '选题热点榜', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017080', '创作素材库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017081', '数据看板产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017082', '收益账单产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017083', '激励计划设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017084', '流量扶持产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017085', '现金激励规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017086', '任务奖励体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017087', '签约管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017088', 'MCN 机构后台', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017089', '活跃激励策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017090', '断更召回策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017091', '粉丝互动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017092', '粉丝群产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017093', '专属粉丝标识', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017094', '粉丝亲密度体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017070', 4, 2, NULL),
  ('SK017095', '互动与氛围体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017044', 3, 2, NULL),
  ('SK017096', '点赞体系设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017097', '点踩反馈设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017098', '评论楼中楼设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017099', '弹幕互动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017100', '打赏礼物产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017101', '充电产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017102', '收藏夹产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017103', '稍后再看设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017104', '分享链路设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017105', '海报生成分享', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017106', '一键三连机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017107', '互动任务体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017108', '弹幕礼仪规范', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017109', '评论区氛围治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017110', '引战言论处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017111', '控评行为识别', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017112', '反串黑处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017113', '粉丝攻击治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017114', '社区公约设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017115', '违规积分体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017116', '封禁申诉流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017117', '信用分产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017118', '小黑屋公示', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017119', '用户仲裁产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017095', 4, 2, NULL),
  ('SK017120', '内容分发产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017044', 3, 2, NULL),
  ('SK017121', '关注流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017122', '推荐流产品策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017123', '同城流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017124', '精选流运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017125', '双列卡片设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017126', '单列沉浸设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017127', '搜索发现产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017128', '标签频道产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017129', '分类导航设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017130', '热榜产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017131', '热榜计算规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017132', '榜单防刷', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017133', '推送订阅产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017134', '栏目订阅体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017135', '日抛内容产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017136', '专题策划产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017137', '话题活动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL),
  ('SK017138', '节点活动运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017120', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK017044 社区与内容平台产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017045 社区形态与板块 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017046 兴趣社区规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017047 圈子运营产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017048 话题广场设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017049 超话产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017050 贴吧式楼层结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017051 论坛版块治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017052 问答社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017053 悬赏问答机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017054 答主认证体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017055 经验分享社区 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017056 攻略社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017057 同城社区设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017058 校园社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017059 职场社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017060 垂直行业社区 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017061 匿名社区机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017062 树洞产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017063 树洞审核机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017064 动态流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017065 好友动态隐私 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017066 时间线排序策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017067 热度排序算法配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017068 置顶加精规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017069 沉贴降权规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017070 创作者生态产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017071 创作者入驻审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017072 实名认证链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017073 创作者等级体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017074 创作分规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017075 原创声明体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017076 版权保护产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017077 创作者学院 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017078 创作灵感中心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017079 选题热点榜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017080 创作素材库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017081 数据看板产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017082 收益账单产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017083 激励计划设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017084 流量扶持产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017085 现金激励规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017086 任务奖励体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017087 签约管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017088 MCN 机构后台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017089 活跃激励策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017090 断更召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017091 粉丝互动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017092 粉丝群产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017093 专属粉丝标识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017094 粉丝亲密度体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017095 互动与氛围体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017096 点赞体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017097 点踩反馈设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017098 评论楼中楼设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017099 弹幕互动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017100 打赏礼物产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017101 充电产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017102 收藏夹产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017103 稍后再看设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017104 分享链路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017105 海报生成分享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017106 一键三连机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017107 互动任务体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017108 弹幕礼仪规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017109 评论区氛围治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017110 引战言论处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017111 控评行为识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017112 反串黑处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017113 粉丝攻击治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017114 社区公约设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017115 违规积分体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017116 封禁申诉流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017117 信用分产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017118 小黑屋公示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017119 用户仲裁产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017120 内容分发产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017121 关注流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017122 推荐流产品策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017123 同城流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017124 精选流运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017125 双列卡片设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017126 单列沉浸设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017127 搜索发现产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017128 标签频道产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017129 分类导航设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017130 热榜产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017131 热榜计算规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017132 榜单防刷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017133 推送订阅产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017134 栏目订阅体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017135 日抛内容产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017136 专题策划产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017137 话题活动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017138 节点活动运营 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 IM 与社交关系链 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK017139~SK017207 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 即时通信/关系链/社交玩法约80词，口径对齐 CNNIC 即时通信业务 | 缺口: IM 服务端技术归平台技术格，本批聚焦产品层
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017139', 'IM 与社交关系链', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017043', 2, 2, NULL),
  ('SK017140', '即时通信产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017139', 3, 2, NULL),
  ('SK017141', '单聊产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017142', '群聊产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017143', '群成员管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017144', '群主转让规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017145', '群公告体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017146', '禁言管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017147', '消息撤回规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017148', '消息已读回执', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017149', '消息免打扰', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017150', '消息置顶聊天', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017151', '特别关注提示', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017152', '消息漫游产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017153', '表情包体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017154', '表情商城运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017155', '自定义表情审核', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017156', '语音消息产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017157', '视频通话产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017158', '通话挂断率优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017159', '文件传输产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017160', '大文件传输限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017161', '传输断点续传', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017162', '消息记录云同步', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017163', '聊天记录迁移', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017164', '多端消息同步', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017165', '临时会话设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017166', '陌生人聊天限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017167', '附近的人产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017168', '摇一摇玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017169', '漂流瓶设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017170', '定位共享产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017171', '实时位置共享', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017172', '消息回执风控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017173', '群发助手限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017174', '外链分享安全', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017175', '小程序卡片消息', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017176', '图文消息卡片', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017140', 4, 2, NULL),
  ('SK017177', '关系链与社交玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017139', 3, 2, NULL),
  ('SK017178', '好友申请规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017179', '好友验证产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017180', '通讯录匹配授权', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017181', '可能认识的人', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017182', '好友推荐算法策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017183', '二度人脉产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017184', '社交关系链导出', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017185', '好友分组管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017186', '备注名体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017187', '拉黑解除规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017188', '黑名单产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017189', '好友互动标识', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017190', '亲密关系产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017191', '情侣空间设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017192', '情侣任务玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017193', '友情互标体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017194', '社交破冰玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017195', '匿名提问产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017196', '语音房产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017197', '派对房玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017198', '连麦PK产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017199', '房主管理工具', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017200', '房间氛围管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017201', '礼物打赏体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017202', '匹配社交产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017203', '兴趣匹配玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017204', '三分钟约会设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017205', '魂系社交产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017206', '实名社交策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL),
  ('SK017207', '隐私边界设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017177', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK017139 IM 与社交关系链 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017140 即时通信产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017141 单聊产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017142 群聊产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017143 群成员管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017144 群主转让规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017145 群公告体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017146 禁言管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017147 消息撤回规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017148 消息已读回执 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017149 消息免打扰 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017150 消息置顶聊天 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017151 特别关注提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017152 消息漫游产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017153 表情包体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017154 表情商城运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017155 自定义表情审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017156 语音消息产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017157 视频通话产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017158 通话挂断率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017159 文件传输产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017160 大文件传输限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017161 传输断点续传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017162 消息记录云同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017163 聊天记录迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017164 多端消息同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017165 临时会话设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017166 陌生人聊天限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017167 附近的人产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017168 摇一摇玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017169 漂流瓶设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017170 定位共享产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017171 实时位置共享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017172 消息回执风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017173 群发助手限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017174 外链分享安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017175 小程序卡片消息 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017176 图文消息卡片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017177 关系链与社交玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017178 好友申请规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017179 好友验证产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017180 通讯录匹配授权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017181 可能认识的人 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017182 好友推荐算法策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017183 二度人脉产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017184 社交关系链导出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017185 好友分组管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017186 备注名体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017187 拉黑解除规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017188 黑名单产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017189 好友互动标识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017190 亲密关系产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017191 情侣空间设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017192 情侣任务玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017193 友情互标体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017194 社交破冰玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017195 匿名提问产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017196 语音房产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017197 派对房玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017198 连麦PK产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017199 房主管理工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017200 房间氛围管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017201 礼物打赏体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017202 匹配社交产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017203 兴趣匹配玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017204 三分钟约会设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017205 魂系社交产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017206 实名社交策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017207 隐私边界设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 支付与钱包产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK017208~SK017277 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 收银支付/钱包账户/分账清结算约70词，口径对齐 CNNIC 网络支付业务 | 缺口: 底层支付网关与通道对接归金融行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017208', '支付与钱包产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017043', 2, 2, NULL),
  ('SK017209', '收银与支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017208', 3, 2, NULL),
  ('SK017210', '收银台产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017211', '聚合支付页面', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017212', '支付方式排序', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017213', '免密支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017214', '指纹面容支付', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017215', '小额免密额度', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017216', '扫码支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017217', '付款码产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017218', '二维码收款产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017219', '经营收款码', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017220', '语音播报设备', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017221', '收款音响对接', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017222', '条码支付风控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017223', '限额策略设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017224', '支付失败挽留', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017225', '支付渠道路由', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017226', '支付成功率监控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017227', '支付掉单排查', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017228', '收银分期产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017229', '先享后付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017230', '自动续费产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017231', '续费扣款提醒', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017232', '扣款失败重试', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017233', '解约代扣流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017209', 4, 2, NULL),
  ('SK017234', '钱包与账户体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017208', 3, 2, NULL),
  ('SK017235', '钱包账户体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017236', '余额产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017237', '零钱理财产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017238', '余额明细账单', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017239', '冻结资金管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017240', '提现产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017241', '提现手续费策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017242', '提现到账时效', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017243', '银行卡绑定管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017244', '快捷支付签约', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017245', '换卡解绑流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017246', '实名升级流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017247', '红包产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017248', '拼手气红包', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017249', '专属红包封面', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017250', '转账产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017251', '转账备注体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017252', '延时到账产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017253', '亲属卡产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017254', '亲情账户设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017255', '企业账户产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017256', '对公账户校验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017257', '员工子账户', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017258', '权限分级产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017234', 4, 2, NULL),
  ('SK017259', '分账与清结算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017208', 3, 2, NULL),
  ('SK017260', '平台分账产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017261', '多方分账规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017262', '实时分账方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017263', '担保交易产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017264', '确认收货打款', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017265', '售后资金冻结', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017266', '分账明细报表', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017267', '清算对账文件', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017268', '差错账处理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017269', '备付金存管', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017270', '支付牌照合规', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017271', '断直连改造', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017272', '退款资金链路', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017273', '原路退回规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017274', '退票处理流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017275', '手续费发票', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017276', '账单导出产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL),
  ('SK017277', '商户对账平台', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017259', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK017208 支付与钱包产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017209 收银与支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017210 收银台产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017211 聚合支付页面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017212 支付方式排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017213 免密支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017214 指纹面容支付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017215 小额免密额度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017216 扫码支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017217 付款码产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017218 二维码收款产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017219 经营收款码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017220 语音播报设备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017221 收款音响对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017222 条码支付风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017223 限额策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017224 支付失败挽留 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017225 支付渠道路由 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017226 支付成功率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017227 支付掉单排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017228 收银分期产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017229 先享后付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017230 自动续费产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017231 续费扣款提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017232 扣款失败重试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017233 解约代扣流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017234 钱包与账户体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017235 钱包账户体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017236 余额产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017237 零钱理财产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017238 余额明细账单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017239 冻结资金管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017240 提现产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017241 提现手续费策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017242 提现到账时效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017243 银行卡绑定管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017244 快捷支付签约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017245 换卡解绑流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017246 实名升级流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017247 红包产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017248 拼手气红包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017249 专属红包封面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017250 转账产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017251 转账备注体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017252 延时到账产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017253 亲属卡产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017254 亲情账户设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017255 企业账户产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017256 对公账户校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017257 员工子账户 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017258 权限分级产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017259 分账与清结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017260 平台分账产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017261 多方分账规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017262 实时分账方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017263 担保交易产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017264 确认收货打款 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017265 售后资金冻结 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017266 分账明细报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017267 清算对账文件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017268 差错账处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017269 备付金存管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017270 支付牌照合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017271 断直连改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017272 退款资金链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017273 原路退回规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017274 退票处理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017275 手续费发票 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017276 账单导出产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017277 商户对账平台 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 地图与位置服务产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK017278~SK017328 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 地图数据/导航出行/位置开放服务约70词 | 缺口: 网约车运力运营归 BOSS-005 生活服务文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017278', '地图与位置服务产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017043', 2, 2, NULL),
  ('SK017279', '地图数据与导航', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017278', 3, 2, NULL),
  ('SK017280', 'POI 数据采集', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017281', 'POI 名称标准化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017282', '地址清洗入库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017283', '门址库建设', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017284', 'POI 变更巡检', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017285', '地图渲染引擎', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017286', '矢量地图切图', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017287', '离线地图包', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017288', '地图标注产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017289', '用户报错纠错', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017290', '报错审核流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017291', '交通事件上报', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017292', '路线规划产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017293', '多方案路权比较', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017294', '躲避拥堵策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017295', '限行限号规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017296', '路况染色渲染', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017297', '实时路况计算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017298', '语音导航体验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017299', '电子狗播报', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017300', '车道级引导', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017301', '高精地图数据', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017302', '室内地图建设', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017303', '停车场找车功能', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017304', '公交地铁查询', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017305', '换乘方案优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017306', '末班车提醒', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017307', '骑行路线规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017308', '步行导航优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017309', '打车入口聚合', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017279', 4, 2, NULL),
  ('SK017310', '位置开放服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017278', 3, 2, NULL),
  ('SK017311', '逆地理编码服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017312', '地理编码接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017313', 'POI 搜索接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017314', '周边搜索接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017315', '行政区划接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017316', '轨迹纠偏服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017317', '围栏服务设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017318', '电子围栏告警', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017319', '距离计算服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017320', '定位服务接入', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017321', '混合定位策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017322', '室内定位方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017323', '地图 SDK 封装', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017324', '配额管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017325', '地图密钥管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017326', '调用统计报表', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL),
  ('SK017327', '个性化地图样式', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017328', '地图图层自定义', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017310', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK017278 地图与位置服务产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017279 地图数据与导航 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017280 POI 数据采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017281 POI 名称标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017282 地址清洗入库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017283 门址库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017284 POI 变更巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017285 地图渲染引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017286 矢量地图切图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017287 离线地图包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017288 地图标注产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017289 用户报错纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017290 报错审核流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017291 交通事件上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017292 路线规划产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017293 多方案路权比较 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017294 躲避拥堵策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017295 限行限号规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017296 路况染色渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017297 实时路况计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017298 语音导航体验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017299 电子狗播报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017300 车道级引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017301 高精地图数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017302 室内地图建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017303 停车场找车功能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017304 公交地铁查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017305 换乘方案优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017306 末班车提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017307 骑行路线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017308 步行导航优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017309 打车入口聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017310 位置开放服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017311 逆地理编码服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017312 地理编码接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017313 POI 搜索接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017314 周边搜索接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017315 行政区划接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017316 轨迹纠偏服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017317 围栏服务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017318 电子围栏告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017319 距离计算服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017320 定位服务接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017321 混合定位策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017322 室内定位方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017323 地图 SDK 封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017324 配额管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017325 地图密钥管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017326 调用统计报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017327 个性化地图样式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017328 地图图层自定义 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 客户端产品形态研发 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK017329~SK017416 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 浏览器/输入法/网盘/播放器/应用商店约80词 | 缺口: 通用移动端工程归 BOSS-001 移动格，本批聚焦产品形态化研发
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017329', '客户端产品形态研发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017043', 2, 2, NULL),
  ('SK017330', '浏览器与输入工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017329', 3, 2, NULL),
  ('SK017331', '浏览器内核适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017332', '标签页管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017333', '书签同步体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017334', '阅读模式产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017335', '网页翻译产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017336', '夜间模式渲染', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017337', '广告拦截规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017338', '网页视频嗅探', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017339', '下载管理器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017340', '多线程下载加速', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017341', '浏览器扩展商店', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017342', '插件审核规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017343', '隐私无痕模式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017344', '搜索引擎切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017345', '网址安全检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017346', '钓鱼拦截规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017347', '网址云安全', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017348', '浏览器首页信息流', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017349', '输入法引擎词库', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017350', '拼音云输入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017351', '语音输入产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017352', '手写输入识别', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017353', '词库个性化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017354', '候选词排序策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017355', '剪贴板管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017356', '剪贴板隐私保护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017357', '键盘皮肤商城', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017358', '皮肤审核上架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017359', '输入法联想安全', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017360', '敏感词候选过滤', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017330', 4, 2, NULL),
  ('SK017361', '云盘与工具类', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017329', 3, 2, NULL),
  ('SK017362', '网盘上传分片', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017363', '秒传去重技术', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017364', '离线下载集群', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017365', '分享链接产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017366', '提取码机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017367', '分享限速策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017368', '会员加速产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017369', '在线解压服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017370', '相册自动备份', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017371', '照片时间线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017372', '重复照片清理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017373', '视频转码播放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017374', '笔记同步产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017375', '文档在线预览', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017376', '笔记分享协作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017377', '回收站找回', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017378', '设备管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017379', '异地登录提醒', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017380', '屏幕录制产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017381', '截图标注工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017382', '长截图拼接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017383', 'OCR 取词功能', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017384', '文档扫描去阴影', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017385', '水印相机产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017361', 4, 2, NULL),
  ('SK017386', '应用商店与播放器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017329', 3, 2, NULL),
  ('SK017387', '应用上架审核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017388', '审核驳回标准', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017389', '开发者资质核验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017390', '软件著作权核验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017391', '应用加固检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017392', '病毒扫描引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017393', '爬虫行为检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017394', '静默下载拦截', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017395', '诱导下载识别', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017396', '版本升级推送', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017397', '停用应用下架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017398', '榜单算法运营', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017399', '首发资源排期', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017400', '预约新游产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017401', '福利礼包发放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017402', '评分评价体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017403', '开发者回复管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017404', '商店搜索排序', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017405', '视频播放器内核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017406', '软硬解码切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017407', '倍速播放产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017408', '投屏协议支持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017409', '画中画适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017410', '弹幕渲染引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017411', '字幕加载适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017412', '音轨切换产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017413', '片头片尾跳过', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017414', '清晰度自适应', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017415', '卡顿率优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL),
  ('SK017416', '起播耗时优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017386', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK017329 客户端产品形态研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017330 浏览器与输入工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017331 浏览器内核适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017332 标签页管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017333 书签同步体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017334 阅读模式产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017335 网页翻译产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017336 夜间模式渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017337 广告拦截规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017338 网页视频嗅探 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017339 下载管理器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017340 多线程下载加速 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017341 浏览器扩展商店 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017342 插件审核规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017343 隐私无痕模式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017344 搜索引擎切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017345 网址安全检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017346 钓鱼拦截规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017347 网址云安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017348 浏览器首页信息流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017349 输入法引擎词库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017350 拼音云输入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017351 语音输入产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017352 手写输入识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017353 词库个性化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017354 候选词排序策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017355 剪贴板管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017356 剪贴板隐私保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017357 键盘皮肤商城 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017358 皮肤审核上架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017359 输入法联想安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017360 敏感词候选过滤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017361 云盘与工具类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017362 网盘上传分片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017363 秒传去重技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017364 离线下载集群 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017365 分享链接产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017366 提取码机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017367 分享限速策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017368 会员加速产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017369 在线解压服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017370 相册自动备份 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017371 照片时间线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017372 重复照片清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017373 视频转码播放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017374 笔记同步产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017375 文档在线预览 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017376 笔记分享协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017377 回收站找回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017378 设备管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017379 异地登录提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017380 屏幕录制产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017381 截图标注工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017382 长截图拼接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017383 OCR 取词功能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017384 文档扫描去阴影 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017385 水印相机产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017386 应用商店与播放器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017387 应用上架审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017388 审核驳回标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017389 开发者资质核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017390 软件著作权核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017391 应用加固检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017392 病毒扫描引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017393 爬虫行为检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017394 静默下载拦截 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017395 诱导下载识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017396 版本升级推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017397 停用应用下架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017398 榜单算法运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017399 首发资源排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017400 预约新游产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017401 福利礼包发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017402 评分评价体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017403 开发者回复管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017404 商店搜索排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017405 视频播放器内核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017406 软硬解码切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017407 倍速播放产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017408 投屏协议支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017409 画中画适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017410 弹幕渲染引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017411 字幕加载适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017412 音轨切换产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017413 片头片尾跳过 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017414 清晰度自适应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017415 卡顿率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017416 起播耗时优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 内容安全与审核运营 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK017417~SK017486 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 机审人审/标准建设/质检培训/舆情配合约90词 | 缺口: AI 识别技术归 BOSS-010，本批聚焦审核运营体系
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017417', '内容安全与审核运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017043', 2, 2, NULL),
  ('SK017418', '机审人审协同', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017417', 3, 2, NULL),
  ('SK017419', '机审策略配置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017420', '拦截阈值调优', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017421', '人审队列分流', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017422', '优先级排序规则', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017423', '申诉复审流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017424', '复审仲裁机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017425', '抽样质检制度', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017426', '审核一致性校对', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017427', '差错率统计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017428', '漏审复盘机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017429', '误伤率监控', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017430', '标准答案库', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017431', '灰度放量策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017432', '新标试点评估', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017433', '紧急下线流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017434', '批量删除操作', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017435', '关键词库维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017436', '变体词识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017437', '拼音变体拆解', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017438', '形近字变体', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017439', '谐音词库更新', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017440', '图片变体识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017441', '二维码识别处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017442', '联系方式引流识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017418', 4, 2, NULL),
  ('SK017443', '标准与专项审核', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017417', 3, 2, NULL),
  ('SK017444', '审核标准撰写', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017445', '案例库更新维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017446', '涉政专项标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017447', '色情低俗标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017448', '赌博诈骗标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017449', '侵权盗版标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017450', '未成年人专项', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017451', '网络暴力专项', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017452', '自残自杀干预', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017453', '极端主义排查', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017454', '谣言治理流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017455', '辟谣标记产品', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017456', '导流广告治理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017457', '黑灰产识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017458', '养号行为识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017459', '水军刷量识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017460', '薅羊毛行为处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017461', '外挂作弊处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017462', '直播巡查排班', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017463', '连麦突发处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017464', '回放复审机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017465', '截图取证规范', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017466', '证据链留存', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017467', '封禁公示管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017443', 4, 2, NULL),
  ('SK017468', '审核团队管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017417', 3, 2, NULL),
  ('SK017469', '审核排班管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017470', '夜班值守安排', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017471', '审核产能测算', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017472', '人效指标管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017473', '单量压力预警', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017474', '外包审核管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017475', '保密协议签署', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017476', '审核员培训体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017477', '上岗考核认证', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017478', '案例考试题库', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017479', '心理疏导机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017480', '轮岗减压机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017481', '审核质量红线', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017482', '重大差错追责', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017483', '质量巡检抽查', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017484', '标准答疑机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017485', '疑难工单升级', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL),
  ('SK017486', '审核工具迭代', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017468', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK017417 内容安全与审核运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017418 机审人审协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017419 机审策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017420 拦截阈值调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017421 人审队列分流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017422 优先级排序规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017423 申诉复审流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017424 复审仲裁机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017425 抽样质检制度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017426 审核一致性校对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017427 差错率统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017428 漏审复盘机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017429 误伤率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017430 标准答案库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017431 灰度放量策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017432 新标试点评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017433 紧急下线流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017434 批量删除操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017435 关键词库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017436 变体词识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017437 拼音变体拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017438 形近字变体 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017439 谐音词库更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017440 图片变体识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017441 二维码识别处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017442 联系方式引流识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017443 标准与专项审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017444 审核标准撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017445 案例库更新维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017446 涉政专项标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017447 色情低俗标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017448 赌博诈骗标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017449 侵权盗版标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017450 未成年人专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017451 网络暴力专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017452 自残自杀干预 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017453 极端主义排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017454 谣言治理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017455 辟谣标记产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017456 导流广告治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017457 黑灰产识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017458 养号行为识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017459 水军刷量识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017460 薅羊毛行为处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017461 外挂作弊处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017462 直播巡查排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017463 连麦突发处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017464 回放复审机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017465 截图取证规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017466 证据链留存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017467 封禁公示管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017468 审核团队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017469 审核排班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017470 夜班值守安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017471 审核产能测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017472 人效指标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017473 单量压力预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017474 外包审核管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017475 保密协议签署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017476 审核员培训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017477 上岗考核认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017478 案例考试题库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017479 心理疏导机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017480 轮岗减压机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017481 审核质量红线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017482 重大差错追责 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017483 质量巡检抽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017484 标准答疑机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017485 疑难工单升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017486 审核工具迭代 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 增长与商业化平台运营 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK017487~SK017556 | 来源清单
-- [910000096] 互联网营销师国家职业技能标准（2021年版） | 人力资源社会保障部等三部委 | https://hbsc.org.cn/uploads/allimg/20220126/1-2201261031455T.pdf | 覆盖: 用户增长/拉新裂变/商业化变现运营约80词 | 缺口: 广告投放技术归 BOSS-015 广告营销文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017487', '增长与商业化平台运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017043', 2, 2, NULL),
  ('SK017488', '用户增长运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017487', 3, 2, NULL),
  ('SK017489', '增长目标拆解', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017490', '北极星增长指标', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017491', 'AARRR 策略落地', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017492', '渠道包归因管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017493', '邀请裂变设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017494', '老带新奖励', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017495', '分享海报生成', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017496', '助力砍价链路', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017497', '拼团裂变玩法', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017498', '抽奖裂变设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017499', '任务宝运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017500', '社群裂变工具', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017501', '地推获客管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017502', '校园渠道运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017503', '异地拓展策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017504', '新客礼金发放', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017505', '首单转化优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017506', '激活成本核算', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017507', '注册转化优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017508', '一键登录优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017509', '验证码体验优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017510', '注册风控平衡', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017511', '设备指纹对抗', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017512', '虚拟号段拦截', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017488', 4, 2, NULL),
  ('SK017513', '商业化变现运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017487', 3, 2, NULL),
  ('SK017514', '开屏广告运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017515', '信息流广告填充', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017516', '激励视频场景', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017517', '插屏场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017518', 'Banner 运营位', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017519', '弹窗运营策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017520', '会员免广告策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017521', '广告体验平衡', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017522', '填充率提升', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017523', 'eCPM 优化运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017524', '流量分层运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017525', '广告位热力分析', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017526', '电商佣金运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017527', 'CPS 选品运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017528', '直播带货分成', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017529', '知识付费运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017530', '打赏分成体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017531', '增值服务设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017532', '会员付费转化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017533', '订阅续费运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017534', '会员拉新活动', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017535', '老会员续费提醒', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017536', '会员权益盘点', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017537', '付费习惯培养', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017513', 4, 2, NULL),
  ('SK017538', '留存与促活', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017487', 3, 2, NULL),
  ('SK017539', '次日留存优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017540', '7日留存策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017541', '30日留存维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017542', '习惯养成设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017543', '每日任务体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017544', '连续打卡奖励', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017545', '断签挽留策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017546', 'push 拉活策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017547', '短信召回模板', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017548', '微信模板消息', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017549', '弹窗召回策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017550', '桌面快捷方式', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017551', '使用时长运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017552', '夜间时段运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017553', '午休场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017554', '通勤场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017555', '节假日活跃运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL),
  ('SK017556', '竞品用户回流', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK017538', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK017487 增长与商业化平台运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017488 用户增长运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017489 增长目标拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017490 北极星增长指标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017491 AARRR 策略落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017492 渠道包归因管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017493 邀请裂变设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017494 老带新奖励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017495 分享海报生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017496 助力砍价链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017497 拼团裂变玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017498 抽奖裂变设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017499 任务宝运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017500 社群裂变工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017501 地推获客管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017502 校园渠道运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017503 异地拓展策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017504 新客礼金发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017505 首单转化优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017506 激活成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017507 注册转化优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017508 一键登录优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017509 验证码体验优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017510 注册风控平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017511 设备指纹对抗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017512 虚拟号段拦截 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017513 商业化变现运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017514 开屏广告运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017515 信息流广告填充 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017516 激励视频场景 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017517 插屏场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017518 Banner 运营位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017519 弹窗运营策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017520 会员免广告策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017521 广告体验平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017522 填充率提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017523 eCPM 优化运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017524 流量分层运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017525 广告位热力分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017526 电商佣金运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017527 CPS 选品运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017528 直播带货分成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017529 知识付费运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017530 打赏分成体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017531 增值服务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017532 会员付费转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017533 订阅续费运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017534 会员拉新活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017535 老会员续费提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017536 会员权益盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017537 付费习惯培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017538 留存与促活 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017539 次日留存优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017540 7日留存策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017541 30日留存维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017542 习惯养成设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017543 每日任务体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017544 连续打卡奖励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017545 断签挽留策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017546 push 拉活策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017547 短信召回模板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017548 微信模板消息 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017549 弹窗召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017550 桌面快捷方式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017551 使用时长运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017552 夜间时段运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017553 午休场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017554 通勤场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017555 节假日活跃运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017556 竞品用户回流 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 开放平台与开发者生态 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK017557~SK017595 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: API 开放/开发者服务/应用市场治理约70词 | 缺口: 支付开放接口细节归金融行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017557', '开放平台与开发者生态', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017043', 2, 2, NULL),
  ('SK017558', '开放能力与API治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017557', 3, 2, NULL),
  ('SK017559', '开放 API 设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017560', '接口鉴权体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017561', '签名算法规范', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017562', '调用频率限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017563', '配额申请流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017564', '沙箱环境维护', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017565', '接口文档中心', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017566', '示例代码库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017567', 'SDK 版本管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017568', 'API 变更公告', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017569', '废弃接口下线', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017570', '兼容性承诺', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017571', '回调通知机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017572', '重推补偿机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017573', '幂等通知设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017574', '签名验签排障', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017575', '白名单管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017576', 'IP 限制策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017558', 4, 2, NULL),
  ('SK017577', '开发者运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017557', 3, 2, NULL),
  ('SK017578', '开发者注册认证', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017579', '企业开发者核验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017580', '开发者信用分', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017581', '违规应用处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017582', '开发者激励计划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017583', '创收分成规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017584', '开发者社区运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017585', '技术问答运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017586', '案例征集活动', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017587', '开发者大会', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017588', '技术沙龙组织', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017589', 'API 使用培训', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017590', '工单支持体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017591', '技术支持排班', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017592', '疑难问题升级', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017593', 'SLA 响应承诺', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017594', '满意度回访', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL),
  ('SK017595', '生态伙伴分级', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK017577', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK017557 开放平台与开发者生态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017558 开放能力与API治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017559 开放 API 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017560 接口鉴权体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017561 签名算法规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017562 调用频率限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017563 配额申请流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017564 沙箱环境维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017565 接口文档中心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017566 示例代码库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017567 SDK 版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017568 API 变更公告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017569 废弃接口下线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017570 兼容性承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017571 回调通知机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017572 重推补偿机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017573 幂等通知设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017574 签名验签排障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017575 白名单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017576 IP 限制策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017577 开发者运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017578 开发者注册认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017579 企业开发者核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017580 开发者信用分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017581 违规应用处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017582 开发者激励计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017583 创收分成规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017584 开发者社区运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017585 技术问答运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017586 案例征集活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017587 开发者大会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017588 技术沙龙组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017589 API 使用培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017590 工单支持体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017591 技术支持排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017592 疑难问题升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017593 SLA 响应承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017594 满意度回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017595 生态伙伴分级 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 平台技术支撑 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK017596~SK017665 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 直播链路/IM通道/推送体系/搜索服务约80词 | 缺口: 云原生与容器细节归 BOSS-011 云计算文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017596', '平台技术支撑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017043', 2, 2, NULL),
  ('SK017597', '直播技术链路', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017596', 3, 2, NULL),
  ('SK017598', '推流端优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017599', '弱网推流策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017600', '断流重连机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017601', '拉流播放调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017602', '转码集群调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017603', '多码率转码', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017604', '录制存储链路', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017605', '直播截图审核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017606', '时移回看服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017607', '连麦混流服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017608', '低延时直播', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017609', '超低延时方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017610', '万人观礼房间', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017611', '房间心跳维持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017612', '进出房权限', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017613', '麦位管理服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017614', '跨房PK联动', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017615', '直播状态同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017616', '卡顿率监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017617', '首帧耗时优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017618', '播放成功率', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017619', '边缘节点调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017620', '带宽成本控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017621', '直播监控大盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017597', 4, 2, NULL),
  ('SK017622', 'IM 服务与推送', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017596', 3, 2, NULL),
  ('SK017623', '长连接网关维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017624', '连接保活策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017625', '心跳智能调节', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017626', '消息投递队列', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017627', '离线消息存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017628', '消息漫游存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017629', '消息顺序保障', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017630', '群消息写扩散', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017631', '大群读扩散', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017632', '消息已读服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017633', '消息多端同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017634', '消息加密传输', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017635', '推送通道聚合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017636', '厂商通道适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017637', '推送到达率', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017638', '角标同步策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017639', '推送去重合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017640', '推送限频策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017641', '智能推送时机', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017642', '静默时段策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017643', '推送点击归因', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017644', '在线推送优先', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017645', '离线唤醒机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017646', '设备长连接维持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017622', 4, 2, NULL),
  ('SK017647', '搜索服务工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017596', 3, 2, NULL),
  ('SK017648', '索引构建管线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017649', '增量索引更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017650', '分片副本策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017651', '查询理解服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017652', '纠错建议服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017653', '下拉联想服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017654', '搜索结果融合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017655', '个性化搜索服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017656', '位置感知搜索', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017657', '图文混排检索', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017658', '结果去重策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017659', '时效性加权', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017660', '搜索质量评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017661', '人工评测机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017662', '搜索满意度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017663', '无结果治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017664', '搜索转化监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL),
  ('SK017665', 'A/B 实验迭代', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017647', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK017596 平台技术支撑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017597 直播技术链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017598 推流端优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017599 弱网推流策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017600 断流重连机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017601 拉流播放调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017602 转码集群调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017603 多码率转码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017604 录制存储链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017605 直播截图审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017606 时移回看服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017607 连麦混流服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017608 低延时直播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017609 超低延时方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017610 万人观礼房间 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017611 房间心跳维持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017612 进出房权限 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017613 麦位管理服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017614 跨房PK联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017615 直播状态同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017616 卡顿率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017617 首帧耗时优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017618 播放成功率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017619 边缘节点调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017620 带宽成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017621 直播监控大盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017622 IM 服务与推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017623 长连接网关维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017624 连接保活策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017625 心跳智能调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017626 消息投递队列 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017627 离线消息存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017628 消息漫游存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017629 消息顺序保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017630 群消息写扩散 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017631 大群读扩散 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017632 消息已读服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017633 消息多端同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017634 消息加密传输 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017635 推送通道聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017636 厂商通道适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017637 推送到达率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017638 角标同步策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017639 推送去重合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017640 推送限频策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017641 智能推送时机 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017642 静默时段策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017643 推送点击归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017644 在线推送优先 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017645 离线唤醒机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017646 设备长连接维持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017647 搜索服务工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017648 索引构建管线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017649 增量索引更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017650 分片副本策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017651 查询理解服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017652 纠错建议服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017653 下拉联想服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017654 搜索结果融合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017655 个性化搜索服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017656 位置感知搜索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017657 图文混排检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017658 结果去重策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017659 时效性加权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017660 搜索质量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017661 人工评测机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017662 搜索满意度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017663 无结果治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017664 搜索转化监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017665 A/B 实验迭代 | LLM_GEN 待人工补充来源
