-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-002 互联网 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 12222 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-002 | 国标等价: GB-642、GB-643
-- =============================================================
-- BATCH: 行业 BOSS-002 互联网 × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016420~SK016420 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016420', '互联网行业技能域', '["互联网平台技能"]', 'SKILL', NULL, '["产品","运营","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK016420 互联网行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 社区与内容平台产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016421~SK016515 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 社区形态/创作者生态/互动体系/内容分发产品约90词，口径对齐 CNNIC 网络社区业务分类 | 缺口: 电商直播带货细节归 BOSS-003，本批聚焦社区内容平台
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016421', '社区与内容平台产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016420', 2, 2, NULL),
  ('SK016422', '社区形态与板块', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016421', 3, 2, NULL),
  ('SK016423', '兴趣社区规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016424', '圈子运营产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016425', '话题广场设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016426', '超话产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016427', '贴吧式楼层结构', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016428', '论坛版块治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016429', '问答社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016430', '悬赏问答机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016431', '答主认证体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016432', '经验分享社区', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016433', '攻略社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016434', '同城社区设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016435', '校园社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016436', '职场社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016437', '垂直行业社区', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016438', '匿名社区机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016439', '树洞产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016440', '树洞审核机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016441', '动态流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016442', '好友动态隐私', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016443', '时间线排序策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016444', '热度排序算法配置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016445', '置顶加精规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016446', '沉贴降权规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016422', 4, 2, NULL),
  ('SK016447', '创作者生态产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016421', 3, 2, NULL),
  ('SK016448', '创作者入驻审核', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016449', '实名认证链路', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016450', '创作者等级体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016451', '创作分规则设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016452', '原创声明体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016453', '版权保护产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016454', '创作者学院', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016455', '创作灵感中心', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016456', '选题热点榜', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016457', '创作素材库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016458', '数据看板产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016459', '收益账单产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016460', '激励计划设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016461', '流量扶持产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016462', '现金激励规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016463', '任务奖励体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016464', '签约管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016465', 'MCN 机构后台', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016466', '活跃激励策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016467', '断更召回策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016468', '粉丝互动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016469', '粉丝群产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016470', '专属粉丝标识', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016471', '粉丝亲密度体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016447', 4, 2, NULL),
  ('SK016472', '互动与氛围体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016421', 3, 2, NULL),
  ('SK016473', '点赞体系设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016474', '点踩反馈设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016475', '评论楼中楼设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016476', '弹幕互动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016477', '打赏礼物产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016478', '充电产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016479', '收藏夹产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016480', '稍后再看设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016481', '分享链路设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016482', '海报生成分享', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016483', '一键三连机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016484', '互动任务体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016485', '弹幕礼仪规范', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016486', '评论区氛围治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016487', '引战言论处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016488', '控评行为识别', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016489', '反串黑处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016490', '粉丝攻击治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016491', '社区公约设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016492', '违规积分体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016493', '封禁申诉流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016494', '信用分产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016495', '小黑屋公示', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016496', '用户仲裁产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016472', 4, 2, NULL),
  ('SK016497', '内容分发产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016421', 3, 2, NULL),
  ('SK016498', '关注流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016499', '推荐流产品策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016500', '同城流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016501', '精选流运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016502', '双列卡片设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016503', '单列沉浸设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016504', '搜索发现产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016505', '标签频道产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016506', '分类导航设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016507', '热榜产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016508', '热榜计算规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016509', '榜单防刷', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016510', '推送订阅产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016511', '栏目订阅体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016512', '日抛内容产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016513', '专题策划产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016514', '话题活动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL),
  ('SK016515', '节点活动运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016497', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016421 社区与内容平台产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016422 社区形态与板块 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016423 兴趣社区规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016424 圈子运营产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016425 话题广场设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016426 超话产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016427 贴吧式楼层结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016428 论坛版块治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016429 问答社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016430 悬赏问答机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016431 答主认证体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016432 经验分享社区 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016433 攻略社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016434 同城社区设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016435 校园社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016436 职场社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016437 垂直行业社区 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016438 匿名社区机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016439 树洞产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016440 树洞审核机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016441 动态流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016442 好友动态隐私 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016443 时间线排序策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016444 热度排序算法配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016445 置顶加精规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016446 沉贴降权规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016447 创作者生态产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016448 创作者入驻审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016449 实名认证链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016450 创作者等级体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016451 创作分规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016452 原创声明体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016453 版权保护产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016454 创作者学院 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016455 创作灵感中心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016456 选题热点榜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016457 创作素材库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016458 数据看板产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016459 收益账单产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016460 激励计划设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016461 流量扶持产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016462 现金激励规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016463 任务奖励体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016464 签约管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016465 MCN 机构后台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016466 活跃激励策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016467 断更召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016468 粉丝互动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016469 粉丝群产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016470 专属粉丝标识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016471 粉丝亲密度体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016472 互动与氛围体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016473 点赞体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016474 点踩反馈设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016475 评论楼中楼设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016476 弹幕互动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016477 打赏礼物产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016478 充电产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016479 收藏夹产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016480 稍后再看设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016481 分享链路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016482 海报生成分享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016483 一键三连机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016484 互动任务体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016485 弹幕礼仪规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016486 评论区氛围治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016487 引战言论处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016488 控评行为识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016489 反串黑处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016490 粉丝攻击治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016491 社区公约设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016492 违规积分体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016493 封禁申诉流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016494 信用分产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016495 小黑屋公示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016496 用户仲裁产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016497 内容分发产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016498 关注流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016499 推荐流产品策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016500 同城流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016501 精选流运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016502 双列卡片设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016503 单列沉浸设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016504 搜索发现产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016505 标签频道产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016506 分类导航设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016507 热榜产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016508 热榜计算规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016509 榜单防刷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016510 推送订阅产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016511 栏目订阅体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016512 日抛内容产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016513 专题策划产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016514 话题活动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016515 节点活动运营 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 IM 与社交关系链 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016516~SK016584 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 即时通信/关系链/社交玩法约80词，口径对齐 CNNIC 即时通信业务 | 缺口: IM 服务端技术归平台技术格，本批聚焦产品层
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016516', 'IM 与社交关系链', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016420', 2, 2, NULL),
  ('SK016517', '即时通信产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016516', 3, 2, NULL),
  ('SK016518', '单聊产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016519', '群聊产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016520', '群成员管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016521', '群主转让规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016522', '群公告体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016523', '禁言管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016524', '消息撤回规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016525', '消息已读回执', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016526', '消息免打扰', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016527', '消息置顶聊天', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016528', '特别关注提示', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016529', '消息漫游产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016530', '表情包体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016531', '表情商城运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016532', '自定义表情审核', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016533', '语音消息产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016534', '视频通话产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016535', '通话挂断率优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016536', '文件传输产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016537', '大文件传输限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016538', '传输断点续传', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016539', '消息记录云同步', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016540', '聊天记录迁移', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016541', '多端消息同步', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016542', '临时会话设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016543', '陌生人聊天限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016544', '附近的人产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016545', '摇一摇玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016546', '漂流瓶设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016547', '定位共享产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016548', '实时位置共享', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016549', '消息回执风控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016550', '群发助手限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016551', '外链分享安全', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016552', '小程序卡片消息', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016553', '图文消息卡片', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016517', 4, 2, NULL),
  ('SK016554', '关系链与社交玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016516', 3, 2, NULL),
  ('SK016555', '好友申请规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016556', '好友验证产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016557', '通讯录匹配授权', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016558', '可能认识的人', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016559', '好友推荐算法策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016560', '二度人脉产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016561', '社交关系链导出', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016562', '好友分组管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016563', '备注名体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016564', '拉黑解除规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016565', '黑名单产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016566', '好友互动标识', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016567', '亲密关系产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016568', '情侣空间设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016569', '情侣任务玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016570', '友情互标体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016571', '社交破冰玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016572', '匿名提问产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016573', '语音房产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016574', '派对房玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016575', '连麦PK产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016576', '房主管理工具', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016577', '房间氛围管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016578', '礼物打赏体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016579', '匹配社交产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016580', '兴趣匹配玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016581', '三分钟约会设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016582', '魂系社交产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016583', '实名社交策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL),
  ('SK016584', '隐私边界设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016554', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016516 IM 与社交关系链 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016517 即时通信产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016518 单聊产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016519 群聊产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016520 群成员管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016521 群主转让规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016522 群公告体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016523 禁言管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016524 消息撤回规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016525 消息已读回执 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016526 消息免打扰 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016527 消息置顶聊天 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016528 特别关注提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016529 消息漫游产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016530 表情包体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016531 表情商城运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016532 自定义表情审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016533 语音消息产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016534 视频通话产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016535 通话挂断率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016536 文件传输产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016537 大文件传输限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016538 传输断点续传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016539 消息记录云同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016540 聊天记录迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016541 多端消息同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016542 临时会话设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016543 陌生人聊天限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016544 附近的人产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016545 摇一摇玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016546 漂流瓶设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016547 定位共享产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016548 实时位置共享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016549 消息回执风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016550 群发助手限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016551 外链分享安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016552 小程序卡片消息 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016553 图文消息卡片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016554 关系链与社交玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016555 好友申请规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016556 好友验证产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016557 通讯录匹配授权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016558 可能认识的人 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016559 好友推荐算法策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016560 二度人脉产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016561 社交关系链导出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016562 好友分组管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016563 备注名体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016564 拉黑解除规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016565 黑名单产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016566 好友互动标识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016567 亲密关系产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016568 情侣空间设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016569 情侣任务玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016570 友情互标体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016571 社交破冰玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016572 匿名提问产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016573 语音房产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016574 派对房玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016575 连麦PK产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016576 房主管理工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016577 房间氛围管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016578 礼物打赏体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016579 匹配社交产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016580 兴趣匹配玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016581 三分钟约会设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016582 魂系社交产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016583 实名社交策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016584 隐私边界设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 支付与钱包产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016585~SK016654 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 收银支付/钱包账户/分账清结算约70词，口径对齐 CNNIC 网络支付业务 | 缺口: 底层支付网关与通道对接归金融行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016585', '支付与钱包产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016420', 2, 2, NULL),
  ('SK016586', '收银与支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016585', 3, 2, NULL),
  ('SK016587', '收银台产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016588', '聚合支付页面', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016589', '支付方式排序', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016590', '免密支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016591', '指纹面容支付', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016592', '小额免密额度', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016593', '扫码支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016594', '付款码产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016595', '二维码收款产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016596', '经营收款码', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016597', '语音播报设备', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016598', '收款音响对接', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016599', '条码支付风控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016600', '限额策略设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016601', '支付失败挽留', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016602', '支付渠道路由', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016603', '支付成功率监控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016604', '支付掉单排查', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016605', '收银分期产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016606', '先享后付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016607', '自动续费产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016608', '续费扣款提醒', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016609', '扣款失败重试', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016610', '解约代扣流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016586', 4, 2, NULL),
  ('SK016611', '钱包与账户体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016585', 3, 2, NULL),
  ('SK016612', '钱包账户体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016613', '余额产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016614', '零钱理财产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016615', '余额明细账单', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016616', '冻结资金管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016617', '提现产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016618', '提现手续费策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016619', '提现到账时效', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016620', '银行卡绑定管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016621', '快捷支付签约', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016622', '换卡解绑流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016623', '实名升级流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016624', '红包产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016625', '拼手气红包', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016626', '专属红包封面', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016627', '转账产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016628', '转账备注体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016629', '延时到账产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016630', '亲属卡产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016631', '亲情账户设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016632', '企业账户产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016633', '对公账户校验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016634', '员工子账户', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016635', '权限分级产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016611', 4, 2, NULL),
  ('SK016636', '分账与清结算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016585', 3, 2, NULL),
  ('SK016637', '平台分账产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016638', '多方分账规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016639', '实时分账方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016640', '担保交易产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016641', '确认收货打款', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016642', '售后资金冻结', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016643', '分账明细报表', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016644', '清算对账文件', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016645', '差错账处理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016646', '备付金存管', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016647', '支付牌照合规', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016648', '断直连改造', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016649', '退款资金链路', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016650', '原路退回规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016651', '退票处理流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016652', '手续费发票', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016653', '账单导出产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL),
  ('SK016654', '商户对账平台', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016636', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016585 支付与钱包产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016586 收银与支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016587 收银台产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016588 聚合支付页面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016589 支付方式排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016590 免密支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016591 指纹面容支付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016592 小额免密额度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016593 扫码支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016594 付款码产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016595 二维码收款产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016596 经营收款码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016597 语音播报设备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016598 收款音响对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016599 条码支付风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016600 限额策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016601 支付失败挽留 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016602 支付渠道路由 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016603 支付成功率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016604 支付掉单排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016605 收银分期产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016606 先享后付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016607 自动续费产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016608 续费扣款提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016609 扣款失败重试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016610 解约代扣流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016611 钱包与账户体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016612 钱包账户体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016613 余额产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016614 零钱理财产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016615 余额明细账单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016616 冻结资金管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016617 提现产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016618 提现手续费策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016619 提现到账时效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016620 银行卡绑定管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016621 快捷支付签约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016622 换卡解绑流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016623 实名升级流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016624 红包产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016625 拼手气红包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016626 专属红包封面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016627 转账产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016628 转账备注体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016629 延时到账产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016630 亲属卡产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016631 亲情账户设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016632 企业账户产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016633 对公账户校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016634 员工子账户 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016635 权限分级产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016636 分账与清结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016637 平台分账产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016638 多方分账规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016639 实时分账方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016640 担保交易产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016641 确认收货打款 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016642 售后资金冻结 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016643 分账明细报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016644 清算对账文件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016645 差错账处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016646 备付金存管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016647 支付牌照合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016648 断直连改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016649 退款资金链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016650 原路退回规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016651 退票处理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016652 手续费发票 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016653 账单导出产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016654 商户对账平台 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 地图与位置服务产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016655~SK016705 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 地图数据/导航出行/位置开放服务约70词 | 缺口: 网约车运力运营归 BOSS-005 生活服务文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016655', '地图与位置服务产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016420', 2, 2, NULL),
  ('SK016656', '地图数据与导航', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016655', 3, 2, NULL),
  ('SK016657', 'POI 数据采集', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016658', 'POI 名称标准化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016659', '地址清洗入库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016660', '门址库建设', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016661', 'POI 变更巡检', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016662', '地图渲染引擎', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016663', '矢量地图切图', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016664', '离线地图包', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016665', '地图标注产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016666', '用户报错纠错', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016667', '报错审核流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016668', '交通事件上报', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016669', '路线规划产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016670', '多方案路权比较', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016671', '躲避拥堵策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016672', '限行限号规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016673', '路况染色渲染', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016674', '实时路况计算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016675', '语音导航体验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016676', '电子狗播报', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016677', '车道级引导', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016678', '高精地图数据', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016679', '室内地图建设', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016680', '停车场找车功能', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016681', '公交地铁查询', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016682', '换乘方案优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016683', '末班车提醒', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016684', '骑行路线规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016685', '步行导航优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016686', '打车入口聚合', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016656', 4, 2, NULL),
  ('SK016687', '位置开放服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016655', 3, 2, NULL),
  ('SK016688', '逆地理编码服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016689', '地理编码接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016690', 'POI 搜索接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016691', '周边搜索接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016692', '行政区划接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016693', '轨迹纠偏服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016694', '围栏服务设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016695', '电子围栏告警', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016696', '距离计算服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016697', '定位服务接入', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016698', '混合定位策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016699', '室内定位方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016700', '地图 SDK 封装', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016701', '配额管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016702', '地图密钥管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016703', '调用统计报表', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL),
  ('SK016704', '个性化地图样式', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016705', '地图图层自定义', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016687', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016655 地图与位置服务产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016656 地图数据与导航 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016657 POI 数据采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016658 POI 名称标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016659 地址清洗入库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016660 门址库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016661 POI 变更巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016662 地图渲染引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016663 矢量地图切图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016664 离线地图包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016665 地图标注产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016666 用户报错纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016667 报错审核流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016668 交通事件上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016669 路线规划产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016670 多方案路权比较 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016671 躲避拥堵策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016672 限行限号规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016673 路况染色渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016674 实时路况计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016675 语音导航体验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016676 电子狗播报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016677 车道级引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016678 高精地图数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016679 室内地图建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016680 停车场找车功能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016681 公交地铁查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016682 换乘方案优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016683 末班车提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016684 骑行路线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016685 步行导航优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016686 打车入口聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016687 位置开放服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016688 逆地理编码服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016689 地理编码接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016690 POI 搜索接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016691 周边搜索接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016692 行政区划接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016693 轨迹纠偏服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016694 围栏服务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016695 电子围栏告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016696 距离计算服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016697 定位服务接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016698 混合定位策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016699 室内定位方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016700 地图 SDK 封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016701 配额管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016702 地图密钥管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016703 调用统计报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016704 个性化地图样式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016705 地图图层自定义 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 客户端产品形态研发 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016706~SK016793 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 浏览器/输入法/网盘/播放器/应用商店约80词 | 缺口: 通用移动端工程归 BOSS-001 移动格，本批聚焦产品形态化研发
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016706', '客户端产品形态研发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016420', 2, 2, NULL),
  ('SK016707', '浏览器与输入工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016706', 3, 2, NULL),
  ('SK016708', '浏览器内核适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016709', '标签页管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016710', '书签同步体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016711', '阅读模式产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016712', '网页翻译产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016713', '夜间模式渲染', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016714', '广告拦截规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016715', '网页视频嗅探', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016716', '下载管理器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016717', '多线程下载加速', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016718', '浏览器扩展商店', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016719', '插件审核规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016720', '隐私无痕模式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016721', '搜索引擎切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016722', '网址安全检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016723', '钓鱼拦截规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016724', '网址云安全', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016725', '浏览器首页信息流', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016726', '输入法引擎词库', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016727', '拼音云输入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016728', '语音输入产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016729', '手写输入识别', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016730', '词库个性化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016731', '候选词排序策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016732', '剪贴板管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016733', '剪贴板隐私保护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016734', '键盘皮肤商城', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016735', '皮肤审核上架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016736', '输入法联想安全', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016737', '敏感词候选过滤', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016707', 4, 2, NULL),
  ('SK016738', '云盘与工具类', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016706', 3, 2, NULL),
  ('SK016739', '网盘上传分片', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016740', '秒传去重技术', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016741', '离线下载集群', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016742', '分享链接产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016743', '提取码机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016744', '分享限速策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016745', '会员加速产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016746', '在线解压服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016747', '相册自动备份', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016748', '照片时间线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016749', '重复照片清理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016750', '视频转码播放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016751', '笔记同步产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016752', '文档在线预览', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016753', '笔记分享协作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016754', '回收站找回', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016755', '设备管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016756', '异地登录提醒', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016757', '屏幕录制产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016758', '截图标注工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016759', '长截图拼接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016760', 'OCR 取词功能', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016761', '文档扫描去阴影', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016762', '水印相机产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016738', 4, 2, NULL),
  ('SK016763', '应用商店与播放器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016706', 3, 2, NULL),
  ('SK016764', '应用上架审核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016765', '审核驳回标准', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016766', '开发者资质核验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016767', '软件著作权核验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016768', '应用加固检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016769', '病毒扫描引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016770', '爬虫行为检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016771', '静默下载拦截', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016772', '诱导下载识别', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016773', '版本升级推送', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016774', '停用应用下架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016775', '榜单算法运营', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016776', '首发资源排期', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016777', '预约新游产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016778', '福利礼包发放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016779', '评分评价体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016780', '开发者回复管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016781', '商店搜索排序', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016782', '视频播放器内核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016783', '软硬解码切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016784', '倍速播放产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016785', '投屏协议支持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016786', '画中画适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016787', '弹幕渲染引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016788', '字幕加载适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016789', '音轨切换产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016790', '片头片尾跳过', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016791', '清晰度自适应', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016792', '卡顿率优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL),
  ('SK016793', '起播耗时优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016763', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016706 客户端产品形态研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016707 浏览器与输入工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016708 浏览器内核适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016709 标签页管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016710 书签同步体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016711 阅读模式产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016712 网页翻译产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016713 夜间模式渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016714 广告拦截规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016715 网页视频嗅探 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016716 下载管理器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016717 多线程下载加速 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016718 浏览器扩展商店 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016719 插件审核规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016720 隐私无痕模式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016721 搜索引擎切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016722 网址安全检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016723 钓鱼拦截规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016724 网址云安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016725 浏览器首页信息流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016726 输入法引擎词库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016727 拼音云输入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016728 语音输入产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016729 手写输入识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016730 词库个性化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016731 候选词排序策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016732 剪贴板管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016733 剪贴板隐私保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016734 键盘皮肤商城 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016735 皮肤审核上架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016736 输入法联想安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016737 敏感词候选过滤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016738 云盘与工具类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016739 网盘上传分片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016740 秒传去重技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016741 离线下载集群 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016742 分享链接产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016743 提取码机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016744 分享限速策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016745 会员加速产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016746 在线解压服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016747 相册自动备份 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016748 照片时间线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016749 重复照片清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016750 视频转码播放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016751 笔记同步产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016752 文档在线预览 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016753 笔记分享协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016754 回收站找回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016755 设备管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016756 异地登录提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016757 屏幕录制产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016758 截图标注工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016759 长截图拼接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016760 OCR 取词功能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016761 文档扫描去阴影 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016762 水印相机产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016763 应用商店与播放器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016764 应用上架审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016765 审核驳回标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016766 开发者资质核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016767 软件著作权核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016768 应用加固检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016769 病毒扫描引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016770 爬虫行为检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016771 静默下载拦截 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016772 诱导下载识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016773 版本升级推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016774 停用应用下架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016775 榜单算法运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016776 首发资源排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016777 预约新游产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016778 福利礼包发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016779 评分评价体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016780 开发者回复管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016781 商店搜索排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016782 视频播放器内核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016783 软硬解码切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016784 倍速播放产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016785 投屏协议支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016786 画中画适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016787 弹幕渲染引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016788 字幕加载适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016789 音轨切换产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016790 片头片尾跳过 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016791 清晰度自适应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016792 卡顿率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016793 起播耗时优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 内容安全与审核运营 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016794~SK016863 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 机审人审/标准建设/质检培训/舆情配合约90词 | 缺口: AI 识别技术归 BOSS-010，本批聚焦审核运营体系
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016794', '内容安全与审核运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016420', 2, 2, NULL),
  ('SK016795', '机审人审协同', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016794', 3, 2, NULL),
  ('SK016796', '机审策略配置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016797', '拦截阈值调优', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016798', '人审队列分流', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016799', '优先级排序规则', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016800', '申诉复审流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016801', '复审仲裁机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016802', '抽样质检制度', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016803', '审核一致性校对', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016804', '差错率统计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016805', '漏审复盘机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016806', '误伤率监控', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016807', '标准答案库', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016808', '灰度放量策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016809', '新标试点评估', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016810', '紧急下线流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016811', '批量删除操作', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016812', '关键词库维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016813', '变体词识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016814', '拼音变体拆解', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016815', '形近字变体', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016816', '谐音词库更新', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016817', '图片变体识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016818', '二维码识别处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016819', '联系方式引流识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016795', 4, 2, NULL),
  ('SK016820', '标准与专项审核', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016794', 3, 2, NULL),
  ('SK016821', '审核标准撰写', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016822', '案例库更新维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016823', '涉政专项标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016824', '色情低俗标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016825', '赌博诈骗标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016826', '侵权盗版标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016827', '未成年人专项', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016828', '网络暴力专项', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016829', '自残自杀干预', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016830', '极端主义排查', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016831', '谣言治理流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016832', '辟谣标记产品', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016833', '导流广告治理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016834', '黑灰产识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016835', '养号行为识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016836', '水军刷量识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016837', '薅羊毛行为处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016838', '外挂作弊处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016839', '直播巡查排班', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016840', '连麦突发处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016841', '回放复审机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016842', '截图取证规范', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016843', '证据链留存', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016844', '封禁公示管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016820', 4, 2, NULL),
  ('SK016845', '审核团队管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016794', 3, 2, NULL),
  ('SK016846', '审核排班管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016847', '夜班值守安排', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016848', '审核产能测算', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016849', '人效指标管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016850', '单量压力预警', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016851', '外包审核管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016852', '保密协议签署', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016853', '审核员培训体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016854', '上岗考核认证', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016855', '案例考试题库', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016856', '心理疏导机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016857', '轮岗减压机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016858', '审核质量红线', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016859', '重大差错追责', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016860', '质量巡检抽查', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016861', '标准答疑机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016862', '疑难工单升级', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL),
  ('SK016863', '审核工具迭代', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016845', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016794 内容安全与审核运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016795 机审人审协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016796 机审策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016797 拦截阈值调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016798 人审队列分流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016799 优先级排序规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016800 申诉复审流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016801 复审仲裁机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016802 抽样质检制度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016803 审核一致性校对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016804 差错率统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016805 漏审复盘机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016806 误伤率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016807 标准答案库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016808 灰度放量策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016809 新标试点评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016810 紧急下线流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016811 批量删除操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016812 关键词库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016813 变体词识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016814 拼音变体拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016815 形近字变体 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016816 谐音词库更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016817 图片变体识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016818 二维码识别处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016819 联系方式引流识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016820 标准与专项审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016821 审核标准撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016822 案例库更新维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016823 涉政专项标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016824 色情低俗标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016825 赌博诈骗标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016826 侵权盗版标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016827 未成年人专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016828 网络暴力专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016829 自残自杀干预 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016830 极端主义排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016831 谣言治理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016832 辟谣标记产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016833 导流广告治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016834 黑灰产识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016835 养号行为识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016836 水军刷量识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016837 薅羊毛行为处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016838 外挂作弊处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016839 直播巡查排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016840 连麦突发处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016841 回放复审机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016842 截图取证规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016843 证据链留存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016844 封禁公示管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016845 审核团队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016846 审核排班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016847 夜班值守安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016848 审核产能测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016849 人效指标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016850 单量压力预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016851 外包审核管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016852 保密协议签署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016853 审核员培训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016854 上岗考核认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016855 案例考试题库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016856 心理疏导机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016857 轮岗减压机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016858 审核质量红线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016859 重大差错追责 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016860 质量巡检抽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016861 标准答疑机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016862 疑难工单升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016863 审核工具迭代 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 增长与商业化平台运营 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016864~SK016933 | 来源清单
-- [910000096] 互联网营销师国家职业技能标准（2021年版） | 人力资源社会保障部等三部委 | https://hbsc.org.cn/uploads/allimg/20220126/1-2201261031455T.pdf | 覆盖: 用户增长/拉新裂变/商业化变现运营约80词 | 缺口: 广告投放技术归 BOSS-015 广告营销文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016864', '增长与商业化平台运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016420', 2, 2, NULL),
  ('SK016865', '用户增长运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016864', 3, 2, NULL),
  ('SK016866', '增长目标拆解', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016867', '北极星增长指标', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016868', 'AARRR 策略落地', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016869', '渠道包归因管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016870', '邀请裂变设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016871', '老带新奖励', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016872', '分享海报生成', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016873', '助力砍价链路', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016874', '拼团裂变玩法', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016875', '抽奖裂变设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016876', '任务宝运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016877', '社群裂变工具', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016878', '地推获客管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016879', '校园渠道运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016880', '异地拓展策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016881', '新客礼金发放', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016882', '首单转化优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016883', '激活成本核算', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016884', '注册转化优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016885', '一键登录优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016886', '验证码体验优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016887', '注册风控平衡', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016888', '设备指纹对抗', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016889', '虚拟号段拦截', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016865', 4, 2, NULL),
  ('SK016890', '商业化变现运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016864', 3, 2, NULL),
  ('SK016891', '开屏广告运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016892', '信息流广告填充', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016893', '激励视频场景', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016894', '插屏场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016895', 'Banner 运营位', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016896', '弹窗运营策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016897', '会员免广告策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016898', '广告体验平衡', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016899', '填充率提升', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016900', 'eCPM 优化运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016901', '流量分层运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016902', '广告位热力分析', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016903', '电商佣金运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016904', 'CPS 选品运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016905', '直播带货分成', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016906', '知识付费运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016907', '打赏分成体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016908', '增值服务设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016909', '会员付费转化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016910', '订阅续费运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016911', '会员拉新活动', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016912', '老会员续费提醒', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016913', '会员权益盘点', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016914', '付费习惯培养', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016890', 4, 2, NULL),
  ('SK016915', '留存与促活', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016864', 3, 2, NULL),
  ('SK016916', '次日留存优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016917', '7日留存策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016918', '30日留存维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016919', '习惯养成设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016920', '每日任务体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016921', '连续打卡奖励', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016922', '断签挽留策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016923', 'push 拉活策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016924', '短信召回模板', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016925', '微信模板消息', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016926', '弹窗召回策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016927', '桌面快捷方式', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016928', '使用时长运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016929', '夜间时段运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016930', '午休场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016931', '通勤场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016932', '节假日活跃运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL),
  ('SK016933', '竞品用户回流', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016915', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016864 增长与商业化平台运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016865 用户增长运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016866 增长目标拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016867 北极星增长指标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016868 AARRR 策略落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016869 渠道包归因管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016870 邀请裂变设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016871 老带新奖励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016872 分享海报生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016873 助力砍价链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016874 拼团裂变玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016875 抽奖裂变设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016876 任务宝运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016877 社群裂变工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016878 地推获客管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016879 校园渠道运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016880 异地拓展策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016881 新客礼金发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016882 首单转化优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016883 激活成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016884 注册转化优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016885 一键登录优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016886 验证码体验优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016887 注册风控平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016888 设备指纹对抗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016889 虚拟号段拦截 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016890 商业化变现运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016891 开屏广告运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016892 信息流广告填充 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016893 激励视频场景 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016894 插屏场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016895 Banner 运营位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016896 弹窗运营策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016897 会员免广告策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016898 广告体验平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016899 填充率提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016900 eCPM 优化运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016901 流量分层运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016902 广告位热力分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016903 电商佣金运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016904 CPS 选品运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016905 直播带货分成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016906 知识付费运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016907 打赏分成体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016908 增值服务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016909 会员付费转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016910 订阅续费运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016911 会员拉新活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016912 老会员续费提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016913 会员权益盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016914 付费习惯培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016915 留存与促活 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016916 次日留存优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016917 7日留存策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016918 30日留存维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016919 习惯养成设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016920 每日任务体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016921 连续打卡奖励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016922 断签挽留策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016923 push 拉活策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016924 短信召回模板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016925 微信模板消息 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016926 弹窗召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016927 桌面快捷方式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016928 使用时长运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016929 夜间时段运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016930 午休场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016931 通勤场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016932 节假日活跃运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016933 竞品用户回流 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 开放平台与开发者生态 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016934~SK016972 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: API 开放/开发者服务/应用市场治理约70词 | 缺口: 支付开放接口细节归金融行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016934', '开放平台与开发者生态', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016420', 2, 2, NULL),
  ('SK016935', '开放能力与API治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016934', 3, 2, NULL),
  ('SK016936', '开放 API 设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016937', '接口鉴权体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016938', '签名算法规范', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016939', '调用频率限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016940', '配额申请流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016941', '沙箱环境维护', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016942', '接口文档中心', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016943', '示例代码库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016944', 'SDK 版本管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016945', 'API 变更公告', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016946', '废弃接口下线', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016947', '兼容性承诺', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016948', '回调通知机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016949', '重推补偿机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016950', '幂等通知设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016951', '签名验签排障', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016952', '白名单管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016953', 'IP 限制策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016935', 4, 2, NULL),
  ('SK016954', '开发者运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016934', 3, 2, NULL),
  ('SK016955', '开发者注册认证', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016956', '企业开发者核验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016957', '开发者信用分', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016958', '违规应用处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016959', '开发者激励计划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016960', '创收分成规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016961', '开发者社区运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016962', '技术问答运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016963', '案例征集活动', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016964', '开发者大会', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016965', '技术沙龙组织', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016966', 'API 使用培训', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016967', '工单支持体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016968', '技术支持排班', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016969', '疑难问题升级', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016970', 'SLA 响应承诺', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016971', '满意度回访', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL),
  ('SK016972', '生态伙伴分级', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016954', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016934 开放平台与开发者生态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016935 开放能力与API治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016936 开放 API 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016937 接口鉴权体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016938 签名算法规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016939 调用频率限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016940 配额申请流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016941 沙箱环境维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016942 接口文档中心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016943 示例代码库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016944 SDK 版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016945 API 变更公告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016946 废弃接口下线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016947 兼容性承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016948 回调通知机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016949 重推补偿机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016950 幂等通知设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016951 签名验签排障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016952 白名单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016953 IP 限制策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016954 开发者运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016955 开发者注册认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016956 企业开发者核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016957 开发者信用分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016958 违规应用处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016959 开发者激励计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016960 创收分成规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016961 开发者社区运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016962 技术问答运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016963 案例征集活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016964 开发者大会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016965 技术沙龙组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016966 API 使用培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016967 工单支持体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016968 技术支持排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016969 疑难问题升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016970 SLA 响应承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016971 满意度回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016972 生态伙伴分级 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 平台技术支撑 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016973~SK017042 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 直播链路/IM通道/推送体系/搜索服务约80词 | 缺口: 云原生与容器细节归 BOSS-011 云计算文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016973', '平台技术支撑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016420', 2, 2, NULL),
  ('SK016974', '直播技术链路', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016973', 3, 2, NULL),
  ('SK016975', '推流端优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016976', '弱网推流策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016977', '断流重连机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016978', '拉流播放调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016979', '转码集群调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016980', '多码率转码', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016981', '录制存储链路', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016982', '直播截图审核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016983', '时移回看服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016984', '连麦混流服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016985', '低延时直播', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016986', '超低延时方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016987', '万人观礼房间', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016988', '房间心跳维持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016989', '进出房权限', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016990', '麦位管理服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016991', '跨房PK联动', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016992', '直播状态同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016993', '卡顿率监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016994', '首帧耗时优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016995', '播放成功率', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016996', '边缘节点调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016997', '带宽成本控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016998', '直播监控大盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016974', 4, 2, NULL),
  ('SK016999', 'IM 服务与推送', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016973', 3, 2, NULL),
  ('SK017000', '长连接网关维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017001', '连接保活策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017002', '心跳智能调节', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017003', '消息投递队列', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017004', '离线消息存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017005', '消息漫游存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017006', '消息顺序保障', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017007', '群消息写扩散', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017008', '大群读扩散', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017009', '消息已读服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017010', '消息多端同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017011', '消息加密传输', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017012', '推送通道聚合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017013', '厂商通道适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017014', '推送到达率', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017015', '角标同步策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017016', '推送去重合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017017', '推送限频策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017018', '智能推送时机', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017019', '静默时段策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017020', '推送点击归因', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017021', '在线推送优先', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017022', '离线唤醒机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK017023', '设备长连接维持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016999', 4, 2, NULL),
  ('SK017024', '搜索服务工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016973', 3, 2, NULL),
  ('SK017025', '索引构建管线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017026', '增量索引更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017027', '分片副本策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017028', '查询理解服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017029', '纠错建议服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017030', '下拉联想服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017031', '搜索结果融合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017032', '个性化搜索服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017033', '位置感知搜索', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017034', '图文混排检索', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017035', '结果去重策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017036', '时效性加权', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017037', '搜索质量评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017038', '人工评测机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017039', '搜索满意度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017040', '无结果治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017041', '搜索转化监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL),
  ('SK017042', 'A/B 实验迭代', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK017024', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016973 平台技术支撑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016974 直播技术链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016975 推流端优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016976 弱网推流策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016977 断流重连机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016978 拉流播放调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016979 转码集群调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016980 多码率转码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016981 录制存储链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016982 直播截图审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016983 时移回看服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016984 连麦混流服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016985 低延时直播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016986 超低延时方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016987 万人观礼房间 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016988 房间心跳维持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016989 进出房权限 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016990 麦位管理服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016991 跨房PK联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016992 直播状态同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016993 卡顿率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016994 首帧耗时优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016995 播放成功率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016996 边缘节点调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016997 带宽成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016998 直播监控大盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016999 IM 服务与推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017000 长连接网关维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017001 连接保活策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017002 心跳智能调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017003 消息投递队列 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017004 离线消息存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017005 消息漫游存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017006 消息顺序保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017007 群消息写扩散 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017008 大群读扩散 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017009 消息已读服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017010 消息多端同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017011 消息加密传输 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017012 推送通道聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017013 厂商通道适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017014 推送到达率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017015 角标同步策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017016 推送去重合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017017 推送限频策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017018 智能推送时机 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017019 静默时段策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017020 推送点击归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017021 在线推送优先 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017022 离线唤醒机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017023 设备长连接维持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017024 搜索服务工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017025 索引构建管线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017026 增量索引更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017027 分片副本策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017028 查询理解服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017029 纠错建议服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017030 下拉联想服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017031 搜索结果融合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017032 个性化搜索服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017033 位置感知搜索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017034 图文混排检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017035 结果去重策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017036 时效性加权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017037 搜索质量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017038 人工评测机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017039 搜索满意度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017040 无结果治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017041 搜索转化监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK017042 A/B 实验迭代 | LLM_GEN 待人工补充来源
