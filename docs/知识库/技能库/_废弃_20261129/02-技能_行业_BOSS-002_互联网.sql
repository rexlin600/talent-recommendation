-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-002 互联网 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 30393 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-002 | 国标等价: GB-642、GB-643
-- =============================================================
-- BATCH: 行业 BOSS-002 互联网 × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK008603~SK008603 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008603', '互联网行业技能域', '["互联网平台技能"]', 'SKILL', NULL, '["产品","运营","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK008603 互联网行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 社区与内容平台产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK008604~SK008698 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 社区形态/创作者生态/互动体系/内容分发产品约90词，口径对齐 CNNIC 网络社区业务分类 | 缺口: 电商直播带货细节归 BOSS-003，本批聚焦社区内容平台
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008604', '社区与内容平台产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008603', 2, 2, NULL),
  ('SK008605', '社区形态与板块', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008604', 3, 2, NULL),
  ('SK008606', '兴趣社区规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008607', '圈子运营产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008608', '话题广场设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008609', '超话产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008610', '贴吧式楼层结构', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008611', '论坛版块治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008612', '问答社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008613', '悬赏问答机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008614', '答主认证体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008615', '经验分享社区', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008616', '攻略社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008617', '同城社区设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008618', '校园社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008619', '职场社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008620', '垂直行业社区', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008621', '匿名社区机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008622', '树洞产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008623', '树洞审核机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008624', '动态流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008625', '好友动态隐私', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008626', '时间线排序策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008627', '热度排序算法配置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008628', '置顶加精规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008629', '沉贴降权规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008605', 4, 2, NULL),
  ('SK008630', '创作者生态产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008604', 3, 2, NULL),
  ('SK008631', '创作者入驻审核', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008632', '实名认证链路', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008633', '创作者等级体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008634', '创作分规则设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008635', '原创声明体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008636', '版权保护产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008637', '创作者学院', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008638', '创作灵感中心', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008639', '选题热点榜', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008640', '创作素材库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008641', '数据看板产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008642', '收益账单产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008643', '激励计划设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008644', '流量扶持产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008645', '现金激励规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008646', '任务奖励体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008647', '签约管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008648', 'MCN 机构后台', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008649', '活跃激励策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008650', '断更召回策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008651', '粉丝互动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008652', '粉丝群产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008653', '专属粉丝标识', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008654', '粉丝亲密度体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008630', 4, 2, NULL),
  ('SK008655', '互动与氛围体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008604', 3, 2, NULL),
  ('SK008656', '点赞体系设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008657', '点踩反馈设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008658', '评论楼中楼设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008659', '弹幕互动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008660', '打赏礼物产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008661', '充电产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008662', '收藏夹产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008663', '稍后再看设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008664', '分享链路设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008665', '海报生成分享', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008666', '一键三连机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008667', '互动任务体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008668', '弹幕礼仪规范', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008669', '评论区氛围治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008670', '引战言论处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008671', '控评行为识别', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008672', '反串黑处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008673', '粉丝攻击治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008674', '社区公约设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008675', '违规积分体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008676', '封禁申诉流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008677', '信用分产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008678', '小黑屋公示', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008679', '用户仲裁产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008655', 4, 2, NULL),
  ('SK008680', '内容分发产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008604', 3, 2, NULL),
  ('SK008681', '关注流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008682', '推荐流产品策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008683', '同城流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008684', '精选流运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008685', '双列卡片设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008686', '单列沉浸设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008687', '搜索发现产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008688', '标签频道产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008689', '分类导航设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008690', '热榜产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008691', '热榜计算规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008692', '榜单防刷', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008693', '推送订阅产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008694', '栏目订阅体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008695', '日抛内容产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008696', '专题策划产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008697', '话题活动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL),
  ('SK008698', '节点活动运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008680', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK008604 社区与内容平台产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008605 社区形态与板块 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008606 兴趣社区规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008607 圈子运营产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008608 话题广场设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008609 超话产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008610 贴吧式楼层结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008611 论坛版块治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008612 问答社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008613 悬赏问答机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008614 答主认证体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008615 经验分享社区 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008616 攻略社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008617 同城社区设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008618 校园社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008619 职场社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008620 垂直行业社区 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008621 匿名社区机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008622 树洞产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008623 树洞审核机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008624 动态流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008625 好友动态隐私 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008626 时间线排序策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008627 热度排序算法配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008628 置顶加精规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008629 沉贴降权规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008630 创作者生态产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008631 创作者入驻审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008632 实名认证链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008633 创作者等级体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008634 创作分规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008635 原创声明体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008636 版权保护产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008637 创作者学院 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008638 创作灵感中心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008639 选题热点榜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008640 创作素材库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008641 数据看板产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008642 收益账单产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008643 激励计划设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008644 流量扶持产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008645 现金激励规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008646 任务奖励体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008647 签约管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008648 MCN 机构后台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008649 活跃激励策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008650 断更召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008651 粉丝互动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008652 粉丝群产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008653 专属粉丝标识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008654 粉丝亲密度体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008655 互动与氛围体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008656 点赞体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008657 点踩反馈设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008658 评论楼中楼设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008659 弹幕互动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008660 打赏礼物产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008661 充电产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008662 收藏夹产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008663 稍后再看设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008664 分享链路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008665 海报生成分享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008666 一键三连机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008667 互动任务体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008668 弹幕礼仪规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008669 评论区氛围治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008670 引战言论处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008671 控评行为识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008672 反串黑处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008673 粉丝攻击治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008674 社区公约设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008675 违规积分体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008676 封禁申诉流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008677 信用分产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008678 小黑屋公示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008679 用户仲裁产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008680 内容分发产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008681 关注流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008682 推荐流产品策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008683 同城流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008684 精选流运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008685 双列卡片设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008686 单列沉浸设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008687 搜索发现产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008688 标签频道产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008689 分类导航设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008690 热榜产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008691 热榜计算规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008692 榜单防刷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008693 推送订阅产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008694 栏目订阅体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008695 日抛内容产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008696 专题策划产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008697 话题活动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008698 节点活动运营 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 IM 与社交关系链 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK008699~SK008767 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 即时通信/关系链/社交玩法约80词，口径对齐 CNNIC 即时通信业务 | 缺口: IM 服务端技术归平台技术格，本批聚焦产品层
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008699', 'IM 与社交关系链', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008603', 2, 2, NULL),
  ('SK008700', '即时通信产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008699', 3, 2, NULL),
  ('SK008701', '单聊产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008702', '群聊产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008703', '群成员管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008704', '群主转让规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008705', '群公告体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008706', '禁言管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008707', '消息撤回规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008708', '消息已读回执', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008709', '消息免打扰', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008710', '消息置顶聊天', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008711', '特别关注提示', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008712', '消息漫游产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008713', '表情包体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008714', '表情商城运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008715', '自定义表情审核', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008716', '语音消息产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008717', '视频通话产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008718', '通话挂断率优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008719', '文件传输产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008720', '大文件传输限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008721', '传输断点续传', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008722', '消息记录云同步', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008723', '聊天记录迁移', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008724', '多端消息同步', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008725', '临时会话设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008726', '陌生人聊天限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008727', '附近的人产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008728', '摇一摇玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008729', '漂流瓶设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008730', '定位共享产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008731', '实时位置共享', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008732', '消息回执风控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008733', '群发助手限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008734', '外链分享安全', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008735', '小程序卡片消息', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008736', '图文消息卡片', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008700', 4, 2, NULL),
  ('SK008737', '关系链与社交玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008699', 3, 2, NULL),
  ('SK008738', '好友申请规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008739', '好友验证产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008740', '通讯录匹配授权', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008741', '可能认识的人', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008742', '好友推荐算法策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008743', '二度人脉产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008744', '社交关系链导出', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008745', '好友分组管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008746', '备注名体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008747', '拉黑解除规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008748', '黑名单产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008749', '好友互动标识', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008750', '亲密关系产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008751', '情侣空间设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008752', '情侣任务玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008753', '友情互标体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008754', '社交破冰玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008755', '匿名提问产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008756', '语音房产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008757', '派对房玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008758', '连麦PK产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008759', '房主管理工具', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008760', '房间氛围管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008761', '礼物打赏体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008762', '匹配社交产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008763', '兴趣匹配玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008764', '三分钟约会设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008765', '魂系社交产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008766', '实名社交策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL),
  ('SK008767', '隐私边界设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008737', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK008699 IM 与社交关系链 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008700 即时通信产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008701 单聊产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008702 群聊产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008703 群成员管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008704 群主转让规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008705 群公告体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008706 禁言管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008707 消息撤回规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008708 消息已读回执 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008709 消息免打扰 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008710 消息置顶聊天 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008711 特别关注提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008712 消息漫游产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008713 表情包体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008714 表情商城运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008715 自定义表情审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008716 语音消息产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008717 视频通话产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008718 通话挂断率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008719 文件传输产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008720 大文件传输限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008721 传输断点续传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008722 消息记录云同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008723 聊天记录迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008724 多端消息同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008725 临时会话设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008726 陌生人聊天限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008727 附近的人产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008728 摇一摇玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008729 漂流瓶设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008730 定位共享产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008731 实时位置共享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008732 消息回执风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008733 群发助手限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008734 外链分享安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008735 小程序卡片消息 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008736 图文消息卡片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008737 关系链与社交玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008738 好友申请规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008739 好友验证产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008740 通讯录匹配授权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008741 可能认识的人 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008742 好友推荐算法策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008743 二度人脉产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008744 社交关系链导出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008745 好友分组管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008746 备注名体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008747 拉黑解除规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008748 黑名单产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008749 好友互动标识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008750 亲密关系产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008751 情侣空间设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008752 情侣任务玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008753 友情互标体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008754 社交破冰玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008755 匿名提问产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008756 语音房产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008757 派对房玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008758 连麦PK产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008759 房主管理工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008760 房间氛围管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008761 礼物打赏体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008762 匹配社交产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008763 兴趣匹配玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008764 三分钟约会设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008765 魂系社交产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008766 实名社交策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008767 隐私边界设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 支付与钱包产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK008768~SK008837 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 收银支付/钱包账户/分账清结算约70词，口径对齐 CNNIC 网络支付业务 | 缺口: 底层支付网关与通道对接归金融行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008768', '支付与钱包产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008603', 2, 2, NULL),
  ('SK008769', '收银与支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008768', 3, 2, NULL),
  ('SK008770', '收银台产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008771', '聚合支付页面', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008772', '支付方式排序', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008773', '免密支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008774', '指纹面容支付', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008775', '小额免密额度', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008776', '扫码支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008777', '付款码产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008778', '二维码收款产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008779', '经营收款码', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008780', '语音播报设备', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008781', '收款音响对接', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008782', '条码支付风控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008783', '限额策略设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008784', '支付失败挽留', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008785', '支付渠道路由', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008786', '支付成功率监控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008787', '支付掉单排查', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008788', '收银分期产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008789', '先享后付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008790', '自动续费产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008791', '续费扣款提醒', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008792', '扣款失败重试', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008793', '解约代扣流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008769', 4, 2, NULL),
  ('SK008794', '钱包与账户体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008768', 3, 2, NULL),
  ('SK008795', '钱包账户体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008796', '余额产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008797', '零钱理财产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008798', '余额明细账单', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008799', '冻结资金管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008800', '提现产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008801', '提现手续费策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008802', '提现到账时效', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008803', '银行卡绑定管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008804', '快捷支付签约', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008805', '换卡解绑流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008806', '实名升级流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008807', '红包产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008808', '拼手气红包', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008809', '专属红包封面', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008810', '转账产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008811', '转账备注体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008812', '延时到账产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008813', '亲属卡产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008814', '亲情账户设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008815', '企业账户产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008816', '对公账户校验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008817', '员工子账户', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008818', '权限分级产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008794', 4, 2, NULL),
  ('SK008819', '分账与清结算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008768', 3, 2, NULL),
  ('SK008820', '平台分账产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008821', '多方分账规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008822', '实时分账方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008823', '担保交易产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008824', '确认收货打款', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008825', '售后资金冻结', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008826', '分账明细报表', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008827', '清算对账文件', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008828', '差错账处理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008829', '备付金存管', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008830', '支付牌照合规', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008831', '断直连改造', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008832', '退款资金链路', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008833', '原路退回规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008834', '退票处理流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008835', '手续费发票', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008836', '账单导出产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL),
  ('SK008837', '商户对账平台', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008819', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK008768 支付与钱包产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008769 收银与支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008770 收银台产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008771 聚合支付页面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008772 支付方式排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008773 免密支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008774 指纹面容支付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008775 小额免密额度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008776 扫码支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008777 付款码产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008778 二维码收款产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008779 经营收款码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008780 语音播报设备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008781 收款音响对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008782 条码支付风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008783 限额策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008784 支付失败挽留 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008785 支付渠道路由 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008786 支付成功率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008787 支付掉单排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008788 收银分期产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008789 先享后付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008790 自动续费产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008791 续费扣款提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008792 扣款失败重试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008793 解约代扣流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008794 钱包与账户体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008795 钱包账户体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008796 余额产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008797 零钱理财产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008798 余额明细账单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008799 冻结资金管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008800 提现产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008801 提现手续费策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008802 提现到账时效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008803 银行卡绑定管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008804 快捷支付签约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008805 换卡解绑流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008806 实名升级流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008807 红包产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008808 拼手气红包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008809 专属红包封面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008810 转账产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008811 转账备注体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008812 延时到账产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008813 亲属卡产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008814 亲情账户设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008815 企业账户产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008816 对公账户校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008817 员工子账户 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008818 权限分级产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008819 分账与清结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008820 平台分账产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008821 多方分账规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008822 实时分账方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008823 担保交易产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008824 确认收货打款 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008825 售后资金冻结 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008826 分账明细报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008827 清算对账文件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008828 差错账处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008829 备付金存管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008830 支付牌照合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008831 断直连改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008832 退款资金链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008833 原路退回规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008834 退票处理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008835 手续费发票 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008836 账单导出产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008837 商户对账平台 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 地图与位置服务产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK008838~SK008888 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 地图数据/导航出行/位置开放服务约70词 | 缺口: 网约车运力运营归 BOSS-005 生活服务文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008838', '地图与位置服务产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008603', 2, 2, NULL),
  ('SK008839', '地图数据与导航', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008838', 3, 2, NULL),
  ('SK008840', 'POI 数据采集', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008841', 'POI 名称标准化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008842', '地址清洗入库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008843', '门址库建设', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008844', 'POI 变更巡检', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008845', '地图渲染引擎', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008846', '矢量地图切图', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008847', '离线地图包', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008848', '地图标注产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008849', '用户报错纠错', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008850', '报错审核流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008851', '交通事件上报', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008852', '路线规划产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008853', '多方案路权比较', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008854', '躲避拥堵策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008855', '限行限号规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008856', '路况染色渲染', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008857', '实时路况计算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008858', '语音导航体验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008859', '电子狗播报', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008860', '车道级引导', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008861', '高精地图数据', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008862', '室内地图建设', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008863', '停车场找车功能', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008864', '公交地铁查询', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008865', '换乘方案优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008866', '末班车提醒', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008867', '骑行路线规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008868', '步行导航优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008869', '打车入口聚合', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008839', 4, 2, NULL),
  ('SK008870', '位置开放服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008838', 3, 2, NULL),
  ('SK008871', '逆地理编码服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008872', '地理编码接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008873', 'POI 搜索接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008874', '周边搜索接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008875', '行政区划接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008876', '轨迹纠偏服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008877', '围栏服务设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008878', '电子围栏告警', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008879', '距离计算服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008880', '定位服务接入', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008881', '混合定位策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008882', '室内定位方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008883', '地图 SDK 封装', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008884', '配额管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008885', '地图密钥管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008886', '调用统计报表', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL),
  ('SK008887', '个性化地图样式', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008888', '地图图层自定义', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008870', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK008838 地图与位置服务产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008839 地图数据与导航 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008840 POI 数据采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008841 POI 名称标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008842 地址清洗入库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008843 门址库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008844 POI 变更巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008845 地图渲染引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008846 矢量地图切图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008847 离线地图包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008848 地图标注产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008849 用户报错纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008850 报错审核流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008851 交通事件上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008852 路线规划产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008853 多方案路权比较 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008854 躲避拥堵策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008855 限行限号规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008856 路况染色渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008857 实时路况计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008858 语音导航体验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008859 电子狗播报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008860 车道级引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008861 高精地图数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008862 室内地图建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008863 停车场找车功能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008864 公交地铁查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008865 换乘方案优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008866 末班车提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008867 骑行路线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008868 步行导航优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008869 打车入口聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008870 位置开放服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008871 逆地理编码服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008872 地理编码接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008873 POI 搜索接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008874 周边搜索接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008875 行政区划接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008876 轨迹纠偏服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008877 围栏服务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008878 电子围栏告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008879 距离计算服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008880 定位服务接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008881 混合定位策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008882 室内定位方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008883 地图 SDK 封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008884 配额管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008885 地图密钥管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008886 调用统计报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008887 个性化地图样式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008888 地图图层自定义 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 客户端产品形态研发 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK008889~SK008976 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 浏览器/输入法/网盘/播放器/应用商店约80词 | 缺口: 通用移动端工程归 BOSS-001 移动格，本批聚焦产品形态化研发
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008889', '客户端产品形态研发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008603', 2, 2, NULL),
  ('SK008890', '浏览器与输入工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008889', 3, 2, NULL),
  ('SK008891', '浏览器内核适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008892', '标签页管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008893', '书签同步体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008894', '阅读模式产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008895', '网页翻译产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008896', '夜间模式渲染', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008897', '广告拦截规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008898', '网页视频嗅探', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008899', '下载管理器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008900', '多线程下载加速', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008901', '浏览器扩展商店', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008902', '插件审核规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008903', '隐私无痕模式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008904', '搜索引擎切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008905', '网址安全检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008906', '钓鱼拦截规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008907', '网址云安全', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008908', '浏览器首页信息流', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008909', '输入法引擎词库', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008910', '拼音云输入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008911', '语音输入产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008912', '手写输入识别', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008913', '词库个性化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008914', '候选词排序策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008915', '剪贴板管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008916', '剪贴板隐私保护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008917', '键盘皮肤商城', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008918', '皮肤审核上架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008919', '输入法联想安全', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008920', '敏感词候选过滤', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008890', 4, 2, NULL),
  ('SK008921', '云盘与工具类', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008889', 3, 2, NULL),
  ('SK008922', '网盘上传分片', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008923', '秒传去重技术', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008924', '离线下载集群', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008925', '分享链接产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008926', '提取码机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008927', '分享限速策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008928', '会员加速产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008929', '在线解压服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008930', '相册自动备份', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008931', '照片时间线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008932', '重复照片清理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008933', '视频转码播放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008934', '笔记同步产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008935', '文档在线预览', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008936', '笔记分享协作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008937', '回收站找回', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008938', '设备管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008939', '异地登录提醒', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008940', '屏幕录制产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008941', '截图标注工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008942', '长截图拼接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008943', 'OCR 取词功能', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008944', '文档扫描去阴影', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008945', '水印相机产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008921', 4, 2, NULL),
  ('SK008946', '应用商店与播放器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008889', 3, 2, NULL),
  ('SK008947', '应用上架审核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008948', '审核驳回标准', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008949', '开发者资质核验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008950', '软件著作权核验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008951', '应用加固检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008952', '病毒扫描引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008953', '爬虫行为检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008954', '静默下载拦截', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008955', '诱导下载识别', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008956', '版本升级推送', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008957', '停用应用下架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008958', '榜单算法运营', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008959', '首发资源排期', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008960', '预约新游产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008961', '福利礼包发放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008962', '评分评价体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008963', '开发者回复管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008964', '商店搜索排序', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008965', '视频播放器内核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008966', '软硬解码切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008967', '倍速播放产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008968', '投屏协议支持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008969', '画中画适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008970', '弹幕渲染引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008971', '字幕加载适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008972', '音轨切换产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008973', '片头片尾跳过', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008974', '清晰度自适应', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008975', '卡顿率优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL),
  ('SK008976', '起播耗时优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008946', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK008889 客户端产品形态研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008890 浏览器与输入工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008891 浏览器内核适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008892 标签页管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008893 书签同步体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008894 阅读模式产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008895 网页翻译产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008896 夜间模式渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008897 广告拦截规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008898 网页视频嗅探 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008899 下载管理器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008900 多线程下载加速 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008901 浏览器扩展商店 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008902 插件审核规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008903 隐私无痕模式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008904 搜索引擎切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008905 网址安全检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008906 钓鱼拦截规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008907 网址云安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008908 浏览器首页信息流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008909 输入法引擎词库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008910 拼音云输入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008911 语音输入产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008912 手写输入识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008913 词库个性化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008914 候选词排序策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008915 剪贴板管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008916 剪贴板隐私保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008917 键盘皮肤商城 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008918 皮肤审核上架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008919 输入法联想安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008920 敏感词候选过滤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008921 云盘与工具类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008922 网盘上传分片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008923 秒传去重技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008924 离线下载集群 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008925 分享链接产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008926 提取码机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008927 分享限速策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008928 会员加速产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008929 在线解压服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008930 相册自动备份 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008931 照片时间线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008932 重复照片清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008933 视频转码播放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008934 笔记同步产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008935 文档在线预览 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008936 笔记分享协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008937 回收站找回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008938 设备管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008939 异地登录提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008940 屏幕录制产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008941 截图标注工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008942 长截图拼接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008943 OCR 取词功能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008944 文档扫描去阴影 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008945 水印相机产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008946 应用商店与播放器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008947 应用上架审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008948 审核驳回标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008949 开发者资质核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008950 软件著作权核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008951 应用加固检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008952 病毒扫描引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008953 爬虫行为检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008954 静默下载拦截 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008955 诱导下载识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008956 版本升级推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008957 停用应用下架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008958 榜单算法运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008959 首发资源排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008960 预约新游产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008961 福利礼包发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008962 评分评价体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008963 开发者回复管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008964 商店搜索排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008965 视频播放器内核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008966 软硬解码切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008967 倍速播放产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008968 投屏协议支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008969 画中画适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008970 弹幕渲染引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008971 字幕加载适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008972 音轨切换产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008973 片头片尾跳过 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008974 清晰度自适应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008975 卡顿率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008976 起播耗时优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 内容安全与审核运营 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK008977~SK009045 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 机审人审/标准建设/质检培训/舆情配合约90词 | 缺口: AI 识别技术归 BOSS-010，本批聚焦审核运营体系
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK008977', '内容安全与审核运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008603', 2, 2, NULL),
  ('SK008978', '机审人审协同', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008977', 3, 2, NULL),
  ('SK008979', '机审策略配置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008980', '拦截阈值调优', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008981', '人审队列分流', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008982', '优先级排序规则', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008983', '申诉复审流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008984', '复审仲裁机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008985', '抽样质检制度', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008986', '审核一致性校对', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008987', '差错率统计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008988', '漏审复盘机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008989', '误伤率监控', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008990', '标准答案库', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008991', '新标试点评估', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008992', '紧急下线流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008993', '批量删除操作', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008994', '关键词库维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008995', '变体词识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008996', '拼音变体拆解', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008997', '形近字变体', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008998', '谐音词库更新', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK008999', '图片变体识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK009000', '二维码识别处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK009001', '联系方式引流识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008978', 4, 2, NULL),
  ('SK009002', '标准与专项审核', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008977', 3, 2, NULL),
  ('SK009003', '审核标准撰写', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009004', '案例库更新维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009005', '涉政专项标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009006', '色情低俗标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009007', '赌博诈骗标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009008', '侵权盗版标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009009', '未成年人专项', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009010', '网络暴力专项', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009011', '自残自杀干预', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009012', '极端主义排查', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009013', '谣言治理流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009014', '辟谣标记产品', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009015', '导流广告治理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009016', '黑灰产识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009017', '养号行为识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009018', '水军刷量识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009019', '薅羊毛行为处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009020', '外挂作弊处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009021', '直播巡查排班', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009022', '连麦突发处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009023', '回放复审机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009024', '截图取证规范', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009025', '证据链留存', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL),
  ('SK009026', '封禁公示管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009002', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009027', '审核团队管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008977', 3, 2, NULL),
  ('SK009028', '审核排班管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009029', '夜班值守安排', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009030', '审核产能测算', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009031', '人效指标管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009032', '单量压力预警', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009033', '外包审核管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009034', '保密协议签署', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009035', '审核员培训体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009036', '上岗考核认证', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009037', '案例考试题库', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009038', '心理疏导机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009039', '轮岗减压机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009040', '审核质量红线', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009041', '重大差错追责', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009042', '质量巡检抽查', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009043', '标准答疑机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009044', '疑难工单升级', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL),
  ('SK009045', '审核工具迭代', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009027', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK008977 内容安全与审核运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008978 机审人审协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008979 机审策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008980 拦截阈值调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008981 人审队列分流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008982 优先级排序规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008983 申诉复审流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008984 复审仲裁机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008985 抽样质检制度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008986 审核一致性校对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008987 差错率统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008988 漏审复盘机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008989 误伤率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008990 标准答案库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008991 新标试点评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008992 紧急下线流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008993 批量删除操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008994 关键词库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008995 变体词识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008996 拼音变体拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008997 形近字变体 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008998 谐音词库更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK008999 图片变体识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009000 二维码识别处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009001 联系方式引流识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009002 标准与专项审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009003 审核标准撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009004 案例库更新维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009005 涉政专项标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009006 色情低俗标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009007 赌博诈骗标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009008 侵权盗版标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009009 未成年人专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009010 网络暴力专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009011 自残自杀干预 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009012 极端主义排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009013 谣言治理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009014 辟谣标记产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009015 导流广告治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009016 黑灰产识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009017 养号行为识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009018 水军刷量识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009019 薅羊毛行为处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009020 外挂作弊处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009021 直播巡查排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009022 连麦突发处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009023 回放复审机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009024 截图取证规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009025 证据链留存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009026 封禁公示管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009027 审核团队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009028 审核排班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009029 夜班值守安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009030 审核产能测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009031 人效指标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009032 单量压力预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009033 外包审核管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009034 保密协议签署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009035 审核员培训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009036 上岗考核认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009037 案例考试题库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009038 心理疏导机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009039 轮岗减压机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009040 审核质量红线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009041 重大差错追责 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009042 质量巡检抽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009043 标准答疑机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009044 疑难工单升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009045 审核工具迭代 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 增长与商业化平台运营 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK009046~SK009114 | 来源清单
-- [910000096] 互联网营销师国家职业技能标准（2021年版） | 人力资源社会保障部等三部委 | https://hbsc.org.cn/uploads/allimg/20220126/1-2201261031455T.pdf | 覆盖: 用户增长/拉新裂变/商业化变现运营约80词 | 缺口: 广告投放技术归 BOSS-015 广告营销文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009046', '增长与商业化平台运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK008603', 2, 2, NULL),
  ('SK009047', '用户增长运营业务域', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009046', 3, 2, NULL),
  ('SK009048', '增长目标拆解', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009049', '北极星增长指标', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009050', 'AARRR 策略落地', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009051', '渠道包归因管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009052', '邀请裂变设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009053', '老带新奖励', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009054', '分享海报生成', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009055', '助力砍价链路', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009056', '拼团裂变玩法', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009057', '抽奖裂变设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009058', '任务宝运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009059', '社群裂变工具', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009060', '地推获客管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009061', '校园渠道运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009062', '异地拓展策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009063', '新客礼金发放', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009064', '首单转化优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009065', '激活成本核算', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009066', '注册转化优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009067', '一键登录优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009068', '验证码体验优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009069', '注册风控平衡', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009070', '设备指纹对抗', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009071', '虚拟号段拦截', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009047', 4, 2, NULL),
  ('SK009072', '商业化变现运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009046', 3, 2, NULL),
  ('SK009073', '开屏广告运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009074', '信息流广告填充', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009075', '激励视频场景', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009076', '插屏场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009077', 'Banner 运营位', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009078', '弹窗运营策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009079', '会员免广告策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009080', '广告体验平衡', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009081', '填充率提升', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009082', 'eCPM 优化运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009083', '流量分层运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009084', '广告位热力分析', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009085', '电商佣金运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009086', 'CPS 选品运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009087', '直播带货分成', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009088', '知识付费运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009089', '打赏分成体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009090', '会员付费转化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009091', '订阅续费运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009092', '会员拉新活动', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009093', '老会员续费提醒', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009094', '会员权益盘点', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL),
  ('SK009095', '付费习惯培养', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009072', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009096', '留存与促活', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009046', 3, 2, NULL),
  ('SK009097', '次日留存优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009098', '7日留存策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009099', '30日留存维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009100', '习惯养成设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009101', '每日任务体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009102', '连续打卡奖励', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009103', '断签挽留策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009104', 'push 拉活策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009105', '短信召回模板', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009106', '微信模板消息', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009107', '弹窗召回策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009108', '桌面快捷方式', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009109', '使用时长运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009110', '夜间时段运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009111', '午休场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009112', '通勤场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009113', '节假日活跃运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL),
  ('SK009114', '竞品用户回流', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK009096', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK009046 增长与商业化平台运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009047 用户增长运营业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009048 增长目标拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009049 北极星增长指标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009050 AARRR 策略落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009051 渠道包归因管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009052 邀请裂变设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009053 老带新奖励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009054 分享海报生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009055 助力砍价链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009056 拼团裂变玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009057 抽奖裂变设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009058 任务宝运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009059 社群裂变工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009060 地推获客管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009061 校园渠道运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009062 异地拓展策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009063 新客礼金发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009064 首单转化优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009065 激活成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009066 注册转化优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009067 一键登录优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009068 验证码体验优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009069 注册风控平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009070 设备指纹对抗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009071 虚拟号段拦截 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009072 商业化变现运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009073 开屏广告运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009074 信息流广告填充 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009075 激励视频场景 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009076 插屏场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009077 Banner 运营位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009078 弹窗运营策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009079 会员免广告策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009080 广告体验平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009081 填充率提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009082 eCPM 优化运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009083 流量分层运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009084 广告位热力分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009085 电商佣金运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009086 CPS 选品运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009087 直播带货分成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009088 知识付费运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009089 打赏分成体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009090 会员付费转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009091 订阅续费运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009092 会员拉新活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009093 老会员续费提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009094 会员权益盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009095 付费习惯培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009096 留存与促活 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009097 次日留存优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009098 7日留存策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009099 30日留存维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009100 习惯养成设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009101 每日任务体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009102 连续打卡奖励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009103 断签挽留策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009104 push 拉活策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009105 短信召回模板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009106 微信模板消息 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009107 弹窗召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009108 桌面快捷方式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009109 使用时长运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009110 夜间时段运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009111 午休场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009112 通勤场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009113 节假日活跃运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009114 竞品用户回流 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 开放平台与开发者生态 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK009115~SK009152 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: API 开放/开发者服务/应用市场治理约70词 | 缺口: 支付开放接口细节归金融行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009115', '开放平台与开发者生态', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK008603', 2, 2, NULL),
  ('SK009116', '开放能力与API治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009115', 3, 2, NULL),
  ('SK009117', '开放 API 设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009118', '接口鉴权体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009119', '签名算法规范', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009120', '调用频率限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009121', '配额申请流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009122', '沙箱环境维护', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009123', '接口文档中心', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009124', '示例代码库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009125', 'SDK 版本管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009126', 'API 变更公告', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009127', '废弃接口下线', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009128', '兼容性承诺', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009129', '回调通知机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009130', '重推补偿机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009131', '幂等通知设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009132', '签名验签排障', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009133', '白名单管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009134', 'IP 限制策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009116', 4, 2, NULL),
  ('SK009135', '开发者运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009115', 3, 2, NULL),
  ('SK009136', '开发者注册认证', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009137', '企业开发者核验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009138', '开发者信用分', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009139', '违规应用处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009140', '开发者激励计划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009141', '创收分成规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009142', '开发者社区运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009143', '技术问答运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009144', '案例征集活动', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009145', '开发者大会', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009146', '技术沙龙组织', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009147', 'API 使用培训', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009148', '工单支持体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009149', '技术支持排班', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009150', '疑难问题升级', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009151', 'SLA 响应承诺', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL),
  ('SK009152', '生态伙伴分级', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK009135', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK009115 开放平台与开发者生态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009116 开放能力与API治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009117 开放 API 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009118 接口鉴权体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009119 签名算法规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009120 调用频率限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009121 配额申请流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009122 沙箱环境维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009123 接口文档中心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009124 示例代码库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009125 SDK 版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009126 API 变更公告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009127 废弃接口下线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009128 兼容性承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009129 回调通知机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009130 重推补偿机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009131 幂等通知设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009132 签名验签排障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009133 白名单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009134 IP 限制策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009135 开发者运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009136 开发者注册认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009137 企业开发者核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009138 开发者信用分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009139 违规应用处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009140 开发者激励计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009141 创收分成规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009142 开发者社区运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009143 技术问答运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009144 案例征集活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009145 开发者大会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009146 技术沙龙组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009147 API 使用培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009148 工单支持体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009149 技术支持排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009150 疑难问题升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009151 SLA 响应承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009152 生态伙伴分级 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 平台技术支撑 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK009153~SK009222 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 直播链路/IM通道/推送体系/搜索服务约80词 | 缺口: 云原生与容器细节归 BOSS-011 云计算文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009153', '平台技术支撑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK008603', 2, 2, NULL),
  ('SK009154', '直播技术链路', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009153', 3, 2, NULL),
  ('SK009155', '推流端优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009156', '弱网推流策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009157', '断流重连机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009158', '拉流播放调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009159', '转码集群调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009160', '多码率转码', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009161', '录制存储链路', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009162', '直播截图审核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009163', '时移回看服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009164', '连麦混流服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009165', '低延时直播', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009166', '超低延时方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009167', '万人观礼房间', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009168', '房间心跳维持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009169', '进出房权限', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009170', '麦位管理服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009171', '跨房PK联动', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009172', '直播状态同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009173', '卡顿率监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009174', '首帧耗时优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009175', '播放成功率', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009176', '边缘节点调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009177', '带宽成本控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009178', '直播监控大盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009154', 4, 2, NULL),
  ('SK009179', 'IM 服务与推送', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009153', 3, 2, NULL),
  ('SK009180', '长连接网关维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009181', '连接保活策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009182', '心跳智能调节', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009183', '消息投递队列', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009184', '离线消息存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009185', '消息漫游存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009186', '消息顺序保障', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009187', '群消息写扩散', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009188', '大群读扩散', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009189', '消息已读服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009190', '消息多端同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009191', '消息加密传输', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009192', '推送通道聚合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009193', '厂商通道适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009194', '推送到达率', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009195', '角标同步策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009196', '推送去重合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009197', '推送限频策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009198', '智能推送时机', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009199', '静默时段策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009200', '推送点击归因', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009201', '在线推送优先', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009202', '离线唤醒机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK009203', '设备长连接维持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009179', 4, 2, NULL),
  ('SK009204', '搜索服务工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009153', 3, 2, NULL),
  ('SK009205', '索引构建管线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009206', '增量索引更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009207', '分片副本策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009208', '查询理解服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009209', '纠错建议服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009210', '下拉联想服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009211', '搜索结果融合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009212', '个性化搜索服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009213', '位置感知搜索', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009214', '图文混排检索', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009215', '结果去重策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009216', '时效性加权', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009217', '搜索质量评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009218', '人工评测机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009219', '搜索满意度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009220', '无结果治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009221', '搜索转化监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL),
  ('SK009222', 'A/B 实验迭代', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK009204', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK009153 平台技术支撑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009154 直播技术链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009155 推流端优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009156 弱网推流策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009157 断流重连机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009158 拉流播放调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009159 转码集群调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009160 多码率转码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009161 录制存储链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009162 直播截图审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009163 时移回看服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009164 连麦混流服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009165 低延时直播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009166 超低延时方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009167 万人观礼房间 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009168 房间心跳维持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009169 进出房权限 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009170 麦位管理服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009171 跨房PK联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009172 直播状态同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009173 卡顿率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009174 首帧耗时优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009175 播放成功率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009176 边缘节点调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009177 带宽成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009178 直播监控大盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009179 IM 服务与推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009180 长连接网关维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009181 连接保活策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009182 心跳智能调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009183 消息投递队列 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009184 离线消息存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009185 消息漫游存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009186 消息顺序保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009187 群消息写扩散 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009188 大群读扩散 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009189 消息已读服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009190 消息多端同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009191 消息加密传输 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009192 推送通道聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009193 厂商通道适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009194 推送到达率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009195 角标同步策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009196 推送去重合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009197 推送限频策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009198 智能推送时机 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009199 静默时段策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009200 推送点击归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009201 在线推送优先 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009202 离线唤醒机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009203 设备长连接维持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009204 搜索服务工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009205 索引构建管线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009206 增量索引更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009207 分片副本策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009208 查询理解服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009209 纠错建议服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009210 下拉联想服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009211 搜索结果融合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009212 个性化搜索服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009213 位置感知搜索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009214 图文混排检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009215 结果去重策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009216 时效性加权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009217 搜索质量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009218 人工评测机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009219 搜索满意度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009220 无结果治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009221 搜索转化监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK009222 A/B 实验迭代 | LLM_GEN 待人工补充来源
