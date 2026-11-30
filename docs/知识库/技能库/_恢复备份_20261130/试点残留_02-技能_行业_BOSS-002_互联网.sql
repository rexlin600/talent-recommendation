-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-002 互联网 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 12222 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-002 | 国标等价: GB-642、GB-643
-- =============================================================
-- BATCH: 行业 BOSS-002 互联网 × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK015797~SK015797 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015797', '互联网行业技能域', '["互联网平台技能"]', 'SKILL', NULL, '["产品","运营","研发/技术"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK015797 互联网行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 社区与内容平台产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK015798~SK015892 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 社区形态/创作者生态/互动体系/内容分发产品约90词，口径对齐 CNNIC 网络社区业务分类 | 缺口: 电商直播带货细节归 BOSS-003，本批聚焦社区内容平台
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015798', '社区与内容平台产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015797', 2, 2, NULL),
  ('SK015799', '社区形态与板块', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015798', 3, 2, NULL),
  ('SK015800', '兴趣社区规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015801', '圈子运营产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015802', '话题广场设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015803', '超话产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015804', '贴吧式楼层结构', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015805', '论坛版块治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015806', '问答社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015807', '悬赏问答机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015808', '答主认证体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015809', '经验分享社区', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015810', '攻略社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015811', '同城社区设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015812', '校园社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015813', '职场社区产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015814', '垂直行业社区', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015815', '匿名社区机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015816', '树洞产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015817', '树洞审核机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015818', '动态流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015819', '好友动态隐私', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015820', '时间线排序策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015821', '热度排序算法配置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015822', '置顶加精规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015823', '沉贴降权规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015799', 4, 2, NULL),
  ('SK015824', '创作者生态产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015798', 3, 2, NULL),
  ('SK015825', '创作者入驻审核', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015826', '实名认证链路', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015827', '创作者等级体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015828', '创作分规则设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015829', '原创声明体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015830', '版权保护产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015831', '创作者学院', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015832', '创作灵感中心', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015833', '选题热点榜', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015834', '创作素材库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015835', '数据看板产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015836', '收益账单产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015837', '激励计划设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015838', '流量扶持产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015839', '现金激励规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015840', '任务奖励体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015841', '签约管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015842', 'MCN 机构后台', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015843', '活跃激励策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015844', '断更召回策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015845', '粉丝互动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015846', '粉丝群产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015847', '专属粉丝标识', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015848', '粉丝亲密度体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015824', 4, 2, NULL),
  ('SK015849', '互动与氛围体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015798', 3, 2, NULL),
  ('SK015850', '点赞体系设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015851', '点踩反馈设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015852', '评论楼中楼设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015853', '弹幕互动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015854', '打赏礼物产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015855', '充电产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015856', '收藏夹产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015857', '稍后再看设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015858', '分享链路设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015859', '海报生成分享', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015860', '一键三连机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015861', '互动任务体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015862', '弹幕礼仪规范', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015863', '评论区氛围治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015864', '引战言论处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015865', '控评行为识别', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015866', '反串黑处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015867', '粉丝攻击治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015868', '社区公约设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015869', '违规积分体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015870', '封禁申诉流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015871', '信用分产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015872', '小黑屋公示', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015873', '用户仲裁产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015849', 4, 2, NULL),
  ('SK015874', '内容分发产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015798', 3, 2, NULL),
  ('SK015875', '关注流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015876', '推荐流产品策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015877', '同城流产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015878', '精选流运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015879', '双列卡片设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015880', '单列沉浸设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015881', '搜索发现产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015882', '标签频道产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015883', '分类导航设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015884', '热榜产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015885', '热榜计算规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015886', '榜单防刷', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015887', '推送订阅产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015888', '栏目订阅体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015889', '日抛内容产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015890', '专题策划产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015891', '话题活动产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL),
  ('SK015892', '节点活动运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015874', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK015798 社区与内容平台产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015799 社区形态与板块 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015800 兴趣社区规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015801 圈子运营产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015802 话题广场设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015803 超话产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015804 贴吧式楼层结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015805 论坛版块治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015806 问答社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015807 悬赏问答机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015808 答主认证体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015809 经验分享社区 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015810 攻略社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015811 同城社区设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015812 校园社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015813 职场社区产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015814 垂直行业社区 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015815 匿名社区机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015816 树洞产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015817 树洞审核机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015818 动态流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015819 好友动态隐私 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015820 时间线排序策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015821 热度排序算法配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015822 置顶加精规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015823 沉贴降权规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015824 创作者生态产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015825 创作者入驻审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015826 实名认证链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015827 创作者等级体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015828 创作分规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015829 原创声明体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015830 版权保护产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015831 创作者学院 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015832 创作灵感中心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015833 选题热点榜 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015834 创作素材库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015835 数据看板产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015836 收益账单产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015837 激励计划设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015838 流量扶持产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015839 现金激励规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015840 任务奖励体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015841 签约管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015842 MCN 机构后台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015843 活跃激励策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015844 断更召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015845 粉丝互动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015846 粉丝群产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015847 专属粉丝标识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015848 粉丝亲密度体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015849 互动与氛围体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015850 点赞体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015851 点踩反馈设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015852 评论楼中楼设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015853 弹幕互动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015854 打赏礼物产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015855 充电产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015856 收藏夹产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015857 稍后再看设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015858 分享链路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015859 海报生成分享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015860 一键三连机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015861 互动任务体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015862 弹幕礼仪规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015863 评论区氛围治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015864 引战言论处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015865 控评行为识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015866 反串黑处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015867 粉丝攻击治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015868 社区公约设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015869 违规积分体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015870 封禁申诉流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015871 信用分产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015872 小黑屋公示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015873 用户仲裁产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015874 内容分发产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015875 关注流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015876 推荐流产品策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015877 同城流产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015878 精选流运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015879 双列卡片设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015880 单列沉浸设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015881 搜索发现产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015882 标签频道产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015883 分类导航设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015884 热榜产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015885 热榜计算规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015886 榜单防刷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015887 推送订阅产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015888 栏目订阅体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015889 日抛内容产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015890 专题策划产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015891 话题活动产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015892 节点活动运营 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 IM 与社交关系链 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK015893~SK015961 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 即时通信/关系链/社交玩法约80词，口径对齐 CNNIC 即时通信业务 | 缺口: IM 服务端技术归平台技术格，本批聚焦产品层
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015893', 'IM 与社交关系链', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015797', 2, 2, NULL),
  ('SK015894', '即时通信产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015893', 3, 2, NULL),
  ('SK015895', '单聊产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015896', '群聊产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015897', '群成员管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015898', '群主转让规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015899', '群公告体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015900', '禁言管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015901', '消息撤回规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015902', '消息已读回执', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015903', '消息免打扰', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015904', '消息置顶聊天', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015905', '特别关注提示', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015906', '消息漫游产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015907', '表情包体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015908', '表情商城运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015909', '自定义表情审核', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015910', '语音消息产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015911', '视频通话产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015912', '通话挂断率优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015913', '文件传输产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015914', '大文件传输限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015915', '传输断点续传', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015916', '消息记录云同步', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015917', '聊天记录迁移', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015918', '多端消息同步', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015919', '临时会话设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015920', '陌生人聊天限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015921', '附近的人产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015922', '摇一摇玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015923', '漂流瓶设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015924', '定位共享产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015925', '实时位置共享', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015926', '消息回执风控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015927', '群发助手限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015928', '外链分享安全', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015929', '小程序卡片消息', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015930', '图文消息卡片', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015894', 4, 2, NULL),
  ('SK015931', '关系链与社交玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015893', 3, 2, NULL),
  ('SK015932', '好友申请规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015933', '好友验证产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015934', '通讯录匹配授权', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015935', '可能认识的人', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015936', '好友推荐算法策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015937', '二度人脉产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015938', '社交关系链导出', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015939', '好友分组管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015940', '备注名体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015941', '拉黑解除规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015942', '黑名单产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015943', '好友互动标识', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015944', '亲密关系产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015945', '情侣空间设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015946', '情侣任务玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015947', '友情互标体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015948', '社交破冰玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015949', '匿名提问产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015950', '语音房产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015951', '派对房玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015952', '连麦PK产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015953', '房主管理工具', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015954', '房间氛围管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015955', '礼物打赏体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015956', '匹配社交产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015957', '兴趣匹配玩法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015958', '三分钟约会设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015959', '魂系社交产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015960', '实名社交策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL),
  ('SK015961', '隐私边界设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015931', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK015893 IM 与社交关系链 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015894 即时通信产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015895 单聊产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015896 群聊产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015897 群成员管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015898 群主转让规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015899 群公告体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015900 禁言管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015901 消息撤回规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015902 消息已读回执 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015903 消息免打扰 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015904 消息置顶聊天 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015905 特别关注提示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015906 消息漫游产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015907 表情包体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015908 表情商城运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015909 自定义表情审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015910 语音消息产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015911 视频通话产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015912 通话挂断率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015913 文件传输产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015914 大文件传输限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015915 传输断点续传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015916 消息记录云同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015917 聊天记录迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015918 多端消息同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015919 临时会话设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015920 陌生人聊天限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015921 附近的人产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015922 摇一摇玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015923 漂流瓶设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015924 定位共享产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015925 实时位置共享 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015926 消息回执风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015927 群发助手限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015928 外链分享安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015929 小程序卡片消息 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015930 图文消息卡片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015931 关系链与社交玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015932 好友申请规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015933 好友验证产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015934 通讯录匹配授权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015935 可能认识的人 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015936 好友推荐算法策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015937 二度人脉产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015938 社交关系链导出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015939 好友分组管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015940 备注名体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015941 拉黑解除规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015942 黑名单产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015943 好友互动标识 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015944 亲密关系产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015945 情侣空间设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015946 情侣任务玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015947 友情互标体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015948 社交破冰玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015949 匿名提问产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015950 语音房产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015951 派对房玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015952 连麦PK产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015953 房主管理工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015954 房间氛围管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015955 礼物打赏体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015956 匹配社交产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015957 兴趣匹配玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015958 三分钟约会设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015959 魂系社交产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015960 实名社交策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015961 隐私边界设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 支付与钱包产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK015962~SK016031 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 收银支付/钱包账户/分账清结算约70词，口径对齐 CNNIC 网络支付业务 | 缺口: 底层支付网关与通道对接归金融行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK015962', '支付与钱包产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015797', 2, 2, NULL),
  ('SK015963', '收银与支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015962', 3, 2, NULL),
  ('SK015964', '收银台产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015965', '聚合支付页面', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015966', '支付方式排序', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015967', '免密支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015968', '指纹面容支付', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015969', '小额免密额度', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015970', '扫码支付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015971', '付款码产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015972', '二维码收款产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015973', '经营收款码', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015974', '语音播报设备', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015975', '收款音响对接', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015976', '条码支付风控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015977', '限额策略设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015978', '支付失败挽留', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015979', '支付渠道路由', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015980', '支付成功率监控', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015981', '支付掉单排查', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015982', '收银分期产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015983', '先享后付产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015984', '自动续费产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015985', '续费扣款提醒', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015986', '扣款失败重试', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015987', '解约代扣流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015963', 4, 2, NULL),
  ('SK015988', '钱包与账户体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015962', 3, 2, NULL),
  ('SK015989', '钱包账户体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK015990', '余额产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK015991', '零钱理财产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK015992', '余额明细账单', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK015993', '冻结资金管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK015994', '提现产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK015995', '提现手续费策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK015996', '提现到账时效', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK015997', '银行卡绑定管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK015998', '快捷支付签约', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK015999', '换卡解绑流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016000', '实名升级流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016001', '红包产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016002', '拼手气红包', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016003', '专属红包封面', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016004', '转账产品设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016005', '转账备注体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016006', '延时到账产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016007', '亲属卡产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016008', '亲情账户设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016009', '企业账户产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016010', '对公账户校验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016011', '员工子账户', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016012', '权限分级产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015988', 4, 2, NULL),
  ('SK016013', '分账与清结算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015962', 3, 2, NULL),
  ('SK016014', '平台分账产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016015', '多方分账规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016016', '实时分账方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016017', '担保交易产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016018', '确认收货打款', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016019', '售后资金冻结', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016020', '分账明细报表', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016021', '清算对账文件', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016022', '差错账处理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016023', '备付金存管', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016024', '支付牌照合规', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016025', '断直连改造', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016026', '退款资金链路', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016027', '原路退回规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016028', '退票处理流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016029', '手续费发票', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016030', '账单导出产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL),
  ('SK016031', '商户对账平台', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016013', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK015962 支付与钱包产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015963 收银与支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015964 收银台产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015965 聚合支付页面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015966 支付方式排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015967 免密支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015968 指纹面容支付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015969 小额免密额度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015970 扫码支付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015971 付款码产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015972 二维码收款产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015973 经营收款码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015974 语音播报设备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015975 收款音响对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015976 条码支付风控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015977 限额策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015978 支付失败挽留 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015979 支付渠道路由 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015980 支付成功率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015981 支付掉单排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015982 收银分期产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015983 先享后付产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015984 自动续费产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015985 续费扣款提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015986 扣款失败重试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015987 解约代扣流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015988 钱包与账户体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015989 钱包账户体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015990 余额产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015991 零钱理财产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015992 余额明细账单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015993 冻结资金管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015994 提现产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015995 提现手续费策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015996 提现到账时效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015997 银行卡绑定管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015998 快捷支付签约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK015999 换卡解绑流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016000 实名升级流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016001 红包产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016002 拼手气红包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016003 专属红包封面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016004 转账产品设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016005 转账备注体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016006 延时到账产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016007 亲属卡产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016008 亲情账户设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016009 企业账户产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016010 对公账户校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016011 员工子账户 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016012 权限分级产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016013 分账与清结算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016014 平台分账产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016015 多方分账规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016016 实时分账方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016017 担保交易产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016018 确认收货打款 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016019 售后资金冻结 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016020 分账明细报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016021 清算对账文件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016022 差错账处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016023 备付金存管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016024 支付牌照合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016025 断直连改造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016026 退款资金链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016027 原路退回规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016028 退票处理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016029 手续费发票 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016030 账单导出产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016031 商户对账平台 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 地图与位置服务产品 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016032~SK016082 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 地图数据/导航出行/位置开放服务约70词 | 缺口: 网约车运力运营归 BOSS-005 生活服务文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016032', '地图与位置服务产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015797', 2, 2, NULL),
  ('SK016033', '地图数据与导航', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016032', 3, 2, NULL),
  ('SK016034', 'POI 数据采集', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016035', 'POI 名称标准化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016036', '地址清洗入库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016037', '门址库建设', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016038', 'POI 变更巡检', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016039', '地图渲染引擎', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016040', '矢量地图切图', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016041', '离线地图包', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016042', '地图标注产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016043', '用户报错纠错', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016044', '报错审核流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016045', '交通事件上报', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016046', '路线规划产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016047', '多方案路权比较', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016048', '躲避拥堵策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016049', '限行限号规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016050', '路况染色渲染', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016051', '实时路况计算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016052', '语音导航体验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016053', '电子狗播报', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016054', '车道级引导', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016055', '高精地图数据', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016056', '室内地图建设', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016057', '停车场找车功能', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016058', '公交地铁查询', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016059', '换乘方案优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016060', '末班车提醒', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016061', '骑行路线规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016062', '步行导航优化', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016063', '打车入口聚合', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016033', 4, 2, NULL),
  ('SK016064', '位置开放服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016032', 3, 2, NULL),
  ('SK016065', '逆地理编码服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016066', '地理编码接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016067', 'POI 搜索接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016068', '周边搜索接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016069', '行政区划接口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016070', '轨迹纠偏服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016071', '围栏服务设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016072', '电子围栏告警', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016073', '距离计算服务', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016074', '定位服务接入', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016075', '混合定位策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016076', '室内定位方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016077', '地图 SDK 封装', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016078', '配额管理产品', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016079', '地图密钥管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016080', '调用统计报表', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL),
  ('SK016081', '个性化地图样式', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016082', '地图图层自定义', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016064', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016032 地图与位置服务产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016033 地图数据与导航 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016034 POI 数据采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016035 POI 名称标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016036 地址清洗入库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016037 门址库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016038 POI 变更巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016039 地图渲染引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016040 矢量地图切图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016041 离线地图包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016042 地图标注产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016043 用户报错纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016044 报错审核流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016045 交通事件上报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016046 路线规划产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016047 多方案路权比较 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016048 躲避拥堵策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016049 限行限号规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016050 路况染色渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016051 实时路况计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016052 语音导航体验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016053 电子狗播报 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016054 车道级引导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016055 高精地图数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016056 室内地图建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016057 停车场找车功能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016058 公交地铁查询 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016059 换乘方案优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016060 末班车提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016061 骑行路线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016062 步行导航优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016063 打车入口聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016064 位置开放服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016065 逆地理编码服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016066 地理编码接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016067 POI 搜索接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016068 周边搜索接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016069 行政区划接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016070 轨迹纠偏服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016071 围栏服务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016072 电子围栏告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016073 距离计算服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016074 定位服务接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016075 混合定位策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016076 室内定位方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016077 地图 SDK 封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016078 配额管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016079 地图密钥管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016080 调用统计报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016081 个性化地图样式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016082 地图图层自定义 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 客户端产品形态研发 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016083~SK016170 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 浏览器/输入法/网盘/播放器/应用商店约80词 | 缺口: 通用移动端工程归 BOSS-001 移动格，本批聚焦产品形态化研发
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016083', '客户端产品形态研发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK015797', 2, 2, NULL),
  ('SK016084', '浏览器与输入工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016083', 3, 2, NULL),
  ('SK016085', '浏览器内核适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016086', '标签页管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016087', '书签同步体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016088', '阅读模式产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016089', '网页翻译产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016090', '夜间模式渲染', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016091', '广告拦截规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016092', '网页视频嗅探', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016093', '下载管理器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016094', '多线程下载加速', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016095', '浏览器扩展商店', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016096', '插件审核规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016097', '隐私无痕模式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016098', '搜索引擎切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016099', '网址安全检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016100', '钓鱼拦截规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016101', '网址云安全', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016102', '浏览器首页信息流', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016103', '输入法引擎词库', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016104', '拼音云输入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016105', '语音输入产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016106', '手写输入识别', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016107', '词库个性化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016108', '候选词排序策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016109', '剪贴板管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016110', '剪贴板隐私保护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016111', '键盘皮肤商城', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016112', '皮肤审核上架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016113', '输入法联想安全', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016114', '敏感词候选过滤', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016084', 4, 2, NULL),
  ('SK016115', '云盘与工具类', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016083', 3, 2, NULL),
  ('SK016116', '网盘上传分片', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016117', '秒传去重技术', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016118', '离线下载集群', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016119', '分享链接产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016120', '提取码机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016121', '分享限速策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016122', '会员加速产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016123', '在线解压服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016124', '相册自动备份', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016125', '照片时间线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016126', '重复照片清理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016127', '视频转码播放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016128', '笔记同步产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016129', '文档在线预览', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016130', '笔记分享协作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016131', '回收站找回', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016132', '设备管理产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016133', '异地登录提醒', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016134', '屏幕录制产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016135', '截图标注工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016136', '长截图拼接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016137', 'OCR 取词功能', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016138', '文档扫描去阴影', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016139', '水印相机产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016115', 4, 2, NULL),
  ('SK016140', '应用商店与播放器', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016083', 3, 2, NULL),
  ('SK016141', '应用上架审核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016142', '审核驳回标准', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016143', '开发者资质核验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016144', '软件著作权核验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016145', '应用加固检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016146', '病毒扫描引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016147', '爬虫行为检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016148', '静默下载拦截', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016149', '诱导下载识别', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016150', '版本升级推送', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016151', '停用应用下架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016152', '榜单算法运营', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016153', '首发资源排期', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016154', '预约新游产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016155', '福利礼包发放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016156', '评分评价体系', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016157', '开发者回复管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016158', '商店搜索排序', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016159', '视频播放器内核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016160', '软硬解码切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016161', '倍速播放产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016162', '投屏协议支持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016163', '画中画适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016164', '弹幕渲染引擎', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016165', '字幕加载适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016166', '音轨切换产品', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016167', '片头片尾跳过', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016168', '清晰度自适应', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016169', '卡顿率优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL),
  ('SK016170', '起播耗时优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016140', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016083 客户端产品形态研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016084 浏览器与输入工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016085 浏览器内核适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016086 标签页管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016087 书签同步体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016088 阅读模式产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016089 网页翻译产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016090 夜间模式渲染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016091 广告拦截规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016092 网页视频嗅探 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016093 下载管理器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016094 多线程下载加速 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016095 浏览器扩展商店 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016096 插件审核规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016097 隐私无痕模式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016098 搜索引擎切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016099 网址安全检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016100 钓鱼拦截规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016101 网址云安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016102 浏览器首页信息流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016103 输入法引擎词库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016104 拼音云输入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016105 语音输入产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016106 手写输入识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016107 词库个性化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016108 候选词排序策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016109 剪贴板管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016110 剪贴板隐私保护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016111 键盘皮肤商城 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016112 皮肤审核上架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016113 输入法联想安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016114 敏感词候选过滤 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016115 云盘与工具类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016116 网盘上传分片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016117 秒传去重技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016118 离线下载集群 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016119 分享链接产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016120 提取码机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016121 分享限速策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016122 会员加速产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016123 在线解压服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016124 相册自动备份 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016125 照片时间线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016126 重复照片清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016127 视频转码播放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016128 笔记同步产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016129 文档在线预览 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016130 笔记分享协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016131 回收站找回 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016132 设备管理产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016133 异地登录提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016134 屏幕录制产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016135 截图标注工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016136 长截图拼接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016137 OCR 取词功能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016138 文档扫描去阴影 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016139 水印相机产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016140 应用商店与播放器 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016141 应用上架审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016142 审核驳回标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016143 开发者资质核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016144 软件著作权核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016145 应用加固检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016146 病毒扫描引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016147 爬虫行为检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016148 静默下载拦截 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016149 诱导下载识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016150 版本升级推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016151 停用应用下架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016152 榜单算法运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016153 首发资源排期 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016154 预约新游产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016155 福利礼包发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016156 评分评价体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016157 开发者回复管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016158 商店搜索排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016159 视频播放器内核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016160 软硬解码切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016161 倍速播放产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016162 投屏协议支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016163 画中画适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016164 弹幕渲染引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016165 字幕加载适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016166 音轨切换产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016167 片头片尾跳过 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016168 清晰度自适应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016169 卡顿率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016170 起播耗时优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 内容安全与审核运营 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016171~SK016240 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 机审人审/标准建设/质检培训/舆情配合约90词 | 缺口: AI 识别技术归 BOSS-010，本批聚焦审核运营体系
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016171', '内容安全与审核运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK015797', 2, 2, NULL),
  ('SK016172', '机审人审协同', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016171', 3, 2, NULL),
  ('SK016173', '机审策略配置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016174', '拦截阈值调优', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016175', '人审队列分流', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016176', '优先级排序规则', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016177', '申诉复审流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016178', '复审仲裁机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016179', '抽样质检制度', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016180', '审核一致性校对', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016181', '差错率统计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016182', '漏审复盘机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016183', '误伤率监控', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016184', '标准答案库', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016185', '灰度放量策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016186', '新标试点评估', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016187', '紧急下线流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016188', '批量删除操作', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016189', '关键词库维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016190', '变体词识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016191', '拼音变体拆解', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016192', '形近字变体', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016193', '谐音词库更新', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016194', '图片变体识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016195', '二维码识别处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016196', '联系方式引流识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016172', 4, 2, NULL),
  ('SK016197', '标准与专项审核', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016171', 3, 2, NULL),
  ('SK016198', '审核标准撰写', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016199', '案例库更新维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016200', '涉政专项标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016201', '色情低俗标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016202', '赌博诈骗标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016203', '侵权盗版标准', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016204', '未成年人专项', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016205', '网络暴力专项', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016206', '自残自杀干预', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016207', '极端主义排查', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016208', '谣言治理流程', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016209', '辟谣标记产品', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016210', '导流广告治理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016211', '黑灰产识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016212', '养号行为识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016213', '水军刷量识别', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016214', '薅羊毛行为处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016215', '外挂作弊处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016216', '直播巡查排班', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016217', '连麦突发处置', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016218', '回放复审机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016219', '截图取证规范', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016220', '证据链留存', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016221', '封禁公示管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016197', 4, 2, NULL),
  ('SK016222', '审核团队管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016171', 3, 2, NULL),
  ('SK016223', '审核排班管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016224', '夜班值守安排', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016225', '审核产能测算', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016226', '人效指标管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016227', '单量压力预警', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016228', '外包审核管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016229', '保密协议签署', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016230', '审核员培训体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016231', '上岗考核认证', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016232', '案例考试题库', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016233', '心理疏导机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016234', '轮岗减压机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016235', '审核质量红线', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016236', '重大差错追责', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016237', '质量巡检抽查', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016238', '标准答疑机制', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016239', '疑难工单升级', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL),
  ('SK016240', '审核工具迭代', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016222', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016171 内容安全与审核运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016172 机审人审协同 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016173 机审策略配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016174 拦截阈值调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016175 人审队列分流 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016176 优先级排序规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016177 申诉复审流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016178 复审仲裁机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016179 抽样质检制度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016180 审核一致性校对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016181 差错率统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016182 漏审复盘机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016183 误伤率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016184 标准答案库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016185 灰度放量策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016186 新标试点评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016187 紧急下线流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016188 批量删除操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016189 关键词库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016190 变体词识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016191 拼音变体拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016192 形近字变体 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016193 谐音词库更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016194 图片变体识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016195 二维码识别处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016196 联系方式引流识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016197 标准与专项审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016198 审核标准撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016199 案例库更新维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016200 涉政专项标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016201 色情低俗标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016202 赌博诈骗标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016203 侵权盗版标准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016204 未成年人专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016205 网络暴力专项 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016206 自残自杀干预 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016207 极端主义排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016208 谣言治理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016209 辟谣标记产品 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016210 导流广告治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016211 黑灰产识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016212 养号行为识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016213 水军刷量识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016214 薅羊毛行为处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016215 外挂作弊处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016216 直播巡查排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016217 连麦突发处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016218 回放复审机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016219 截图取证规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016220 证据链留存 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016221 封禁公示管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016222 审核团队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016223 审核排班管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016224 夜班值守安排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016225 审核产能测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016226 人效指标管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016227 单量压力预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016228 外包审核管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016229 保密协议签署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016230 审核员培训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016231 上岗考核认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016232 案例考试题库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016233 心理疏导机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016234 轮岗减压机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016235 审核质量红线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016236 重大差错追责 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016237 质量巡检抽查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016238 标准答疑机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016239 疑难工单升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016240 审核工具迭代 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 增长与商业化平台运营 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016241~SK016310 | 来源清单
-- [910000096] 互联网营销师国家职业技能标准（2021年版） | 人力资源社会保障部等三部委 | https://hbsc.org.cn/uploads/allimg/20220126/1-2201261031455T.pdf | 覆盖: 用户增长/拉新裂变/商业化变现运营约80词 | 缺口: 广告投放技术归 BOSS-015 广告营销文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016241', '增长与商业化平台运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK015797', 2, 2, NULL),
  ('SK016242', '用户增长运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016241', 3, 2, NULL),
  ('SK016243', '增长目标拆解', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016244', '北极星增长指标', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016245', 'AARRR 策略落地', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016246', '渠道包归因管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016247', '邀请裂变设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016248', '老带新奖励', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016249', '分享海报生成', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016250', '助力砍价链路', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016251', '拼团裂变玩法', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016252', '抽奖裂变设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016253', '任务宝运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016254', '社群裂变工具', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016255', '地推获客管理', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016256', '校园渠道运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016257', '异地拓展策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016258', '新客礼金发放', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016259', '首单转化优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016260', '激活成本核算', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016261', '注册转化优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016262', '一键登录优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016263', '验证码体验优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016264', '注册风控平衡', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016265', '设备指纹对抗', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016266', '虚拟号段拦截', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016242', 4, 2, NULL),
  ('SK016267', '商业化变现运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016241', 3, 2, NULL),
  ('SK016268', '开屏广告运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016269', '信息流广告填充', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016270', '激励视频场景', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016271', '插屏场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016272', 'Banner 运营位', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016273', '弹窗运营策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016274', '会员免广告策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016275', '广告体验平衡', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016276', '填充率提升', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016277', 'eCPM 优化运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016278', '流量分层运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016279', '广告位热力分析', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016280', '电商佣金运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016281', 'CPS 选品运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016282', '直播带货分成', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016283', '知识付费运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016284', '打赏分成体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016285', '增值服务设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016286', '会员付费转化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016287', '订阅续费运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016288', '会员拉新活动', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016289', '老会员续费提醒', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016290', '会员权益盘点', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016291', '付费习惯培养', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016267', 4, 2, NULL),
  ('SK016292', '留存与促活', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016241', 3, 2, NULL),
  ('SK016293', '次日留存优化', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016294', '7日留存策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016295', '30日留存维护', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016296', '习惯养成设计', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016297', '每日任务体系', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016298', '连续打卡奖励', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016299', '断签挽留策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016300', 'push 拉活策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016301', '短信召回模板', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016302', '微信模板消息', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016303', '弹窗召回策略', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016304', '桌面快捷方式', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016305', '使用时长运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016306', '夜间时段运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016307', '午休场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016308', '通勤场景运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016309', '节假日活跃运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL),
  ('SK016310', '竞品用户回流', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK016292', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016241 增长与商业化平台运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016242 用户增长运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016243 增长目标拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016244 北极星增长指标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016245 AARRR 策略落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016246 渠道包归因管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016247 邀请裂变设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016248 老带新奖励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016249 分享海报生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016250 助力砍价链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016251 拼团裂变玩法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016252 抽奖裂变设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016253 任务宝运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016254 社群裂变工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016255 地推获客管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016256 校园渠道运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016257 异地拓展策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016258 新客礼金发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016259 首单转化优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016260 激活成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016261 注册转化优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016262 一键登录优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016263 验证码体验优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016264 注册风控平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016265 设备指纹对抗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016266 虚拟号段拦截 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016267 商业化变现运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016268 开屏广告运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016269 信息流广告填充 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016270 激励视频场景 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016271 插屏场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016272 Banner 运营位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016273 弹窗运营策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016274 会员免广告策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016275 广告体验平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016276 填充率提升 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016277 eCPM 优化运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016278 流量分层运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016279 广告位热力分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016280 电商佣金运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016281 CPS 选品运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016282 直播带货分成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016283 知识付费运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016284 打赏分成体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016285 增值服务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016286 会员付费转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016287 订阅续费运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016288 会员拉新活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016289 老会员续费提醒 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016290 会员权益盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016291 付费习惯培养 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016292 留存与促活 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016293 次日留存优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016294 7日留存策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016295 30日留存维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016296 习惯养成设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016297 每日任务体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016298 连续打卡奖励 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016299 断签挽留策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016300 push 拉活策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016301 短信召回模板 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016302 微信模板消息 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016303 弹窗召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016304 桌面快捷方式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016305 使用时长运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016306 夜间时段运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016307 午休场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016308 通勤场景运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016309 节假日活跃运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016310 竞品用户回流 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 开放平台与开发者生态 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016311~SK016349 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: API 开放/开发者服务/应用市场治理约70词 | 缺口: 支付开放接口细节归金融行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016311', '开放平台与开发者生态', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK015797', 2, 2, NULL),
  ('SK016312', '开放能力与API治理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016311', 3, 2, NULL),
  ('SK016313', '开放 API 设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016314', '接口鉴权体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016315', '签名算法规范', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016316', '调用频率限制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016317', '配额申请流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016318', '沙箱环境维护', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016319', '接口文档中心', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016320', '示例代码库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016321', 'SDK 版本管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016322', 'API 变更公告', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016323', '废弃接口下线', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016324', '兼容性承诺', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016325', '回调通知机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016326', '重推补偿机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016327', '幂等通知设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016328', '签名验签排障', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016329', '白名单管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016330', 'IP 限制策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016312', 4, 2, NULL),
  ('SK016331', '开发者运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016311', 3, 2, NULL),
  ('SK016332', '开发者注册认证', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016333', '企业开发者核验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016334', '开发者信用分', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016335', '违规应用处置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016336', '开发者激励计划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016337', '创收分成规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016338', '开发者社区运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016339', '技术问答运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016340', '案例征集活动', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016341', '开发者大会', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016342', '技术沙龙组织', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016343', 'API 使用培训', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016344', '工单支持体系', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016345', '技术支持排班', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016346', '疑难问题升级', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016347', 'SLA 响应承诺', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016348', '满意度回访', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL),
  ('SK016349', '生态伙伴分级', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK016331', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016311 开放平台与开发者生态 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016312 开放能力与API治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016313 开放 API 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016314 接口鉴权体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016315 签名算法规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016316 调用频率限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016317 配额申请流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016318 沙箱环境维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016319 接口文档中心 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016320 示例代码库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016321 SDK 版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016322 API 变更公告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016323 废弃接口下线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016324 兼容性承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016325 回调通知机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016326 重推补偿机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016327 幂等通知设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016328 签名验签排障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016329 白名单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016330 IP 限制策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016331 开发者运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016332 开发者注册认证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016333 企业开发者核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016334 开发者信用分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016335 违规应用处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016336 开发者激励计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016337 创收分成规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016338 开发者社区运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016339 技术问答运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016340 案例征集活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016341 开发者大会 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016342 技术沙龙组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016343 API 使用培训 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016344 工单支持体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016345 技术支持排班 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016346 疑难问题升级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016347 SLA 响应承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016348 满意度回访 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016349 生态伙伴分级 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-002 互联网 × 职能 平台技术支撑 | 2026-11-29 | 行业码: BOSS-002、GB-642、GB-643 | 编码区间 SK016350~SK016419 | 来源清单
-- [910000092] 第56次中国互联网络发展状况统计报告 | 中国互联网络信息中心 | https://www.cnnic.net.cn/NMediaFile/2025/0730/MAIN1753846666507QEK67ZS9DH.pdf | 覆盖: 直播链路/IM通道/推送体系/搜索服务约80词 | 缺口: 云原生与容器细节归 BOSS-011 云计算文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016350', '平台技术支撑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK015797', 2, 2, NULL),
  ('SK016351', '直播技术链路', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016350', 3, 2, NULL),
  ('SK016352', '推流端优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016353', '弱网推流策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016354', '断流重连机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016355', '拉流播放调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016356', '转码集群调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016357', '多码率转码', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016358', '录制存储链路', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016359', '直播截图审核', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016360', '时移回看服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016361', '连麦混流服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016362', '低延时直播', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016363', '超低延时方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016364', '万人观礼房间', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016365', '房间心跳维持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016366', '进出房权限', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016367', '麦位管理服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016368', '跨房PK联动', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016369', '直播状态同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016370', '卡顿率监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016371', '首帧耗时优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016372', '播放成功率', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016373', '边缘节点调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016374', '带宽成本控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016375', '直播监控大盘', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016351', 4, 2, NULL),
  ('SK016376', 'IM 服务与推送', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016350', 3, 2, NULL),
  ('SK016377', '长连接网关维护', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016378', '连接保活策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016379', '心跳智能调节', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016380', '消息投递队列', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016381', '离线消息存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016382', '消息漫游存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016383', '消息顺序保障', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016384', '群消息写扩散', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016385', '大群读扩散', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016386', '消息已读服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016387', '消息多端同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016388', '消息加密传输', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016389', '推送通道聚合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016390', '厂商通道适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016391', '推送到达率', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016392', '角标同步策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016393', '推送去重合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016394', '推送限频策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016395', '智能推送时机', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016396', '静默时段策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016397', '推送点击归因', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016398', '在线推送优先', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016399', '离线唤醒机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK016400', '设备长连接维持', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016376', 4, 2, NULL),
  ('SK016401', '搜索服务工程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016350', 3, 2, NULL),
  ('SK016402', '索引构建管线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016403', '增量索引更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016404', '分片副本策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016405', '查询理解服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016406', '纠错建议服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016407', '下拉联想服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016408', '搜索结果融合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016409', '个性化搜索服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016410', '位置感知搜索', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016411', '图文混排检索', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016412', '结果去重策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016413', '时效性加权', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016414', '搜索质量评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016415', '人工评测机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016416', '搜索满意度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016417', '无结果治理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016418', '搜索转化监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL),
  ('SK016419', 'A/B 实验迭代', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK016401', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK016350 平台技术支撑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016351 直播技术链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016352 推流端优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016353 弱网推流策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016354 断流重连机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016355 拉流播放调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016356 转码集群调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016357 多码率转码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016358 录制存储链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016359 直播截图审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016360 时移回看服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016361 连麦混流服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016362 低延时直播 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016363 超低延时方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016364 万人观礼房间 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016365 房间心跳维持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016366 进出房权限 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016367 麦位管理服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016368 跨房PK联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016369 直播状态同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016370 卡顿率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016371 首帧耗时优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016372 播放成功率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016373 边缘节点调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016374 带宽成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016375 直播监控大盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016376 IM 服务与推送 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016377 长连接网关维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016378 连接保活策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016379 心跳智能调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016380 消息投递队列 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016381 离线消息存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016382 消息漫游存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016383 消息顺序保障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016384 群消息写扩散 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016385 大群读扩散 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016386 消息已读服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016387 消息多端同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016388 消息加密传输 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016389 推送通道聚合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016390 厂商通道适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016391 推送到达率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016392 角标同步策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016393 推送去重合并 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016394 推送限频策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016395 智能推送时机 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016396 静默时段策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016397 推送点击归因 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016398 在线推送优先 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016399 离线唤醒机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016400 设备长连接维持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016401 搜索服务工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016402 索引构建管线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016403 增量索引更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016404 分片副本策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016405 查询理解服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016406 纠错建议服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016407 下拉联想服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016408 搜索结果融合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016409 个性化搜索服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016410 位置感知搜索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016411 图文混排检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016412 结果去重策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016413 时效性加权 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016414 搜索质量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016415 人工评测机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016416 搜索满意度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016417 无结果治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016418 搜索转化监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK016419 A/B 实验迭代 | LLM_GEN 待人工补充来源
