-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-008 游戏 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 28796 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-008 | 国标等价: GB-6422
-- =============================================================
-- BATCH: 行业 BOSS-008 游戏 × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007124~SK007124 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007124', '游戏行业技能域', '["游戏产业技能"]', 'SKILL', NULL, '["研发/技术","设计","运营"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK007124 游戏行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 Unity 客户端开发 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007125~SK007248 | 来源清单
-- [910000104] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html | 覆盖: 引擎核心与场景/渲染与Shader/UI与资源/热更与性能约110词，术语对齐 Unity 官方手册 | 缺口: Unity 商业版license与云服务细节留后续批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007125', 'Unity 客户端开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007126', '引擎核心与场景组织', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007125', 3, 2, '[910000104]'),
  ('SK007127', 'GameObject 组件化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007128', 'Prefab 预制体管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007129', '变体预制体', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007130', '场景加载策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007131', '加法场景加载', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007132', '对象池实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007133', '生命周期函数', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007134', '协程使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007135', 'Unity Job System', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007136', 'Burst 编译优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007137', 'ECS 架构实践', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007138', 'DOTS 技术栈', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007139', '物理碰撞配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007140', '刚体参数调校', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007141', '射线检测应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007142', '触发器事件', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007143', '物理关节使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007144', '布料模拟配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007145', '地形系统编辑', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007146', 'Navigation 寻路烘焙', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007147', 'NavMesh 动态障碍', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007148', 'AStar 自实现寻路', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007149', '寻路网格优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007150', '场景分层管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007126', 4, 2, '[910000104]'),
  ('SK007151', '渲染与美术资源管线', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007125', 3, 2, '[910000104]'),
  ('SK007152', 'URP 渲染管线', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007153', 'HDRP 管线选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007154', '内置管线兼容', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007155', 'Shader Graph 编辑', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007156', 'HLSL Shader 编写', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007157', '光照贴图烘焙', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007158', '实时光照配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007159', '全局光照调校', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007160', '后处理栈配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007161', '体积光效果', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007162', '描边渲染实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007163', '卡通渲染风格', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007164', '贴图压缩格式', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007165', 'Mipmap 策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007166', '纹理图集合并', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007167', '法线贴图应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007168', '材质参数优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007169', 'RenderTexture 使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007170', '相机栈管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007171', '渲染队列排序', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007172', '透明排序问题', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007173', 'GPU Instancing', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007174', 'SRP Batcher 适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007175', '合批策略调优', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007151', 4, 2, '[910000104]'),
  ('SK007176', 'UI 系统与交互', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007125', 3, 2, '[910000104]'),
  ('SK007177', 'UGUI 布局系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007178', 'Canvas 分割优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007179', '锚点适配方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007180', '安全区适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007181', '富文本应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007182', 'TMPro 字体方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007183', '滚动列表优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007184', '无限循环列表', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007185', '列表虚拟化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007186', '界面层级管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007187', '弹窗管理器', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007188', '红点系统设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007189', '新手引导框架', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007190', '摇杆控件实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007191', '拖拽交互实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007192', '输入事件系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007193', '新旧输入系统迁移', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007194', '手柄输入适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007195', '多分辨率适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007196', '横竖屏切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007197', 'UI 动效制作', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007198', 'DOTween 动画', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007199', '界面转场封装', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007176', 4, 2, '[910000104]'),
  ('SK007200', '游戏系统与数据', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007125', 3, 2, NULL),
  ('SK007201', '存档系统设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007202', '本地加密存储', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007203', '云端存档接口', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007204', '配置表加载', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007205', '配置表校验工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007206', 'Excel 导表流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007207', '多语言框架', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007208', '本地化文本管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007209', '时区与活动计时', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007210', '随机数系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007211', '权重抽取实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007212', '十连抽逻辑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007213', '背包系统实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007214', '装备栏位管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007215', '堆叠规则实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007216', '背包扩容逻辑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007217', '邮件系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007218', '公告系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007219', '任务系统实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007220', '成就系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007221', '签到系统实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007222', '商店系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007223', '货币管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL),
  ('SK007224', '充值接口对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007200', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007225', '性能优化与热更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007125', 3, 2, NULL),
  ('SK007226', '内存占用分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007227', 'Profiler 性能分析', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007228', '帧率监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007229', '卡顿定位', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007230', 'GC 优化策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007231', '资源引用计数', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007232', '资源卸载时机', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007233', 'AssetBundle 打包', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007234', 'AB 增量更新', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007235', 'Addressables 系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007236', '资源加密', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007237', 'Lua 热更新方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007238', 'xLua 集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007239', 'toLua 绑定', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007240', 'HybridCLR 热更', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007241', '热更版本管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007242', '强更引导策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007243', '包体瘦身', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007244', '引擎裁剪', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007245', 'IL2CPP 打包', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007246', 'Android 构建配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007247', 'iOS 构建配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL),
  ('SK007248', 'XCode 签名打包', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007225', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007125 Unity 客户端开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007200 游戏系统与数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007201 存档系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007202 本地加密存储 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007203 云端存档接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007204 配置表加载 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007205 配置表校验工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007206 Excel 导表流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007207 多语言框架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007208 本地化文本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007209 时区与活动计时 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007210 随机数系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007211 权重抽取实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007212 十连抽逻辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007213 背包系统实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007214 装备栏位管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007215 堆叠规则实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007216 背包扩容逻辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007217 邮件系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007218 公告系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007219 任务系统实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007220 成就系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007221 签到系统实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007222 商店系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007223 货币管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007224 充值接口对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007225 性能优化与热更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007226 内存占用分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007227 Profiler 性能分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007228 帧率监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007229 卡顿定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007230 GC 优化策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007231 资源引用计数 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007232 资源卸载时机 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007233 AssetBundle 打包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007234 AB 增量更新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007235 Addressables 系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007236 资源加密 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007237 Lua 热更新方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007238 xLua 集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007239 toLua 绑定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007240 HybridCLR 热更 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007241 热更版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007242 强更引导策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007243 包体瘦身 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007244 引擎裁剪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007245 IL2CPP 打包 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007246 Android 构建配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007247 iOS 构建配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007248 XCode 签名打包 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 Unreal 引擎开发 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007249~SK007306 | 来源清单
-- [910000105] Unreal Engine 官方文档 | Epic Games | https://dev.epicgames.com/documentation/zh-cn/unreal-engine | 覆盖: 蓝图与C++/渲染与材质/GC 与网络同步约90词，术语对齐 Epic 官方文档 | 缺口: UE 影视虚拟制片方向留数字内容行业
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007249', 'Unreal 引擎开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007250', '蓝图与 C++ 开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007249', 3, 2, '[910000105]'),
  ('SK007251', '蓝图可视化编程', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007252', '蓝图函数库', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007253', '蓝图宏使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007254', '蓝图接口通信', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007255', '事件分发器', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007256', 'C++ 类暴露蓝图', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007257', 'UCLASS 反射机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007258', 'UPROPERTY 序列化', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007259', 'UFUNCTION 暴露', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007260', '智能指针使用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007261', '垃圾回收机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007262', '模块编译配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007263', 'Build.cs 配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007264', '插件开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007265', 'Slate UI 框架', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007266', 'UMG 界面开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007267', '控件蓝图', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007268', '动画蓝图状态机', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007250', 4, 2, '[910000105]'),
  ('SK007269', '渲染与材质系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007249', 3, 2, '[910000105]'),
  ('SK007270', 'PBR 材质制作', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007271', '材质节点连线', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007272', '材质实例应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007273', '贴花系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007274', '延迟渲染管线', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007275', 'Lumen 全局光照', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007276', 'Nanite 虚拟几何', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007277', '虚拟阴影贴图', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007278', '光线追踪配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007279', '后处理材质', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007280', '粒子系统 Niagara', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007281', 'Niagara 模块定制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007282', '粒子发射器配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007283', 'GPU 粒子模拟', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007284', '材质层混合', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007285', '程序化纹理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007286', '地形材质混合', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007287', '植被系统配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007269', 4, 2, '[910000105]'),
  ('SK007288', '游戏框架与网络', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007249', 3, 2, '[910000105]'),
  ('SK007289', 'GameMode 框架', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007290', 'PlayerController 结构', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007291', 'Pawn 角色控制', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007292', 'Character 移动组件', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007293', 'Actor 生成管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007294', '关卡流送', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007295', 'World Partition 分区', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007296', '网络同步属性', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007297', 'RPC 调用规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007298', '客户端预测', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007299', '服务器回滚验证', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007300', '帧同步适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007301', 'Replication 图配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007302', '网络角色权限', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007303', 'DS 专用服务器构建', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007304', 'Listen Server 模式', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007305', '会话管理接口', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]'),
  ('SK007306', '在线子系统接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'MINED', 'SK007288', 4, 2, '[910000105]');
COMMIT;
-- [REVIEW] SK007249 Unreal 引擎开发 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 客户端通用与跨平台 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007307~SK007349 | 来源清单
-- [910000104] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html | 覆盖: 跨引擎通用客户端能力/小游戏与云游戏约80词 | 缺口: 引擎内部细节归引擎格子，本批聚焦跨端与平台适配
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007307', '客户端通用与跨平台', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007308', '跨平台与小游戏', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007307', 3, 2, NULL),
  ('SK007309', 'Cocos Creator 开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007310', 'Cocos 场景搭建', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007311', '小游戏分包加载', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007312', '小游戏开放数据域', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007313', '抖音小游戏开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007314', 'H5 游戏开发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007315', 'WebGL 渲染适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007316', '页游移植适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007317', '跨引擎资源规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007318', '机型性能分级', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007319', '低端机降级方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007320', '云游戏串流适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007321', '指令流输入适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007322', '云游戏延迟优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007323', 'TV 端游戏适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007324', '手柄映射配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007325', '模拟器适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007326', '防外挂客户端加固', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007327', '加速器兼容适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007328', '录屏直播兼容', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007329', '包体合规审查', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007330', '渠道 SDK 接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007331', '渠道登录对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007308', 4, 2, NULL),
  ('SK007332', '研发效能与工具链', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007307', 3, 2, NULL),
  ('SK007333', '资源规范检查工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007334', '自动化打包流水线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007335', '出包平台建设', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007336', '符号表管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007337', '崩溃上报接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007338', '性能面板自研', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007339', 'GM 命令系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007340', '调试面板工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007341', '数值自测工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007342', '战斗校验工具', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007343', '录像回放系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007344', '日志埋点规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007345', 'SDK 统一封装', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007346', '多渠道打包架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007347', '版本号管理规范', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007348', '灰度包分发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL),
  ('SK007349', '内测分发平台', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007332', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007307 客户端通用与跨平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007308 跨平台与小游戏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007309 Cocos Creator 开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007310 Cocos 场景搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007311 小游戏分包加载 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007312 小游戏开放数据域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007313 抖音小游戏开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007314 H5 游戏开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007315 WebGL 渲染适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007316 页游移植适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007317 跨引擎资源规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007318 机型性能分级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007319 低端机降级方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007320 云游戏串流适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007321 指令流输入适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007322 云游戏延迟优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007323 TV 端游戏适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007324 手柄映射配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007325 模拟器适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007326 防外挂客户端加固 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007327 加速器兼容适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007328 录屏直播兼容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007329 包体合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007330 渠道 SDK 接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007331 渠道登录对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007332 研发效能与工具链 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007333 资源规范检查工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007334 自动化打包流水线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007335 出包平台建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007336 符号表管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007337 崩溃上报接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007338 性能面板自研 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007339 GM 命令系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007340 调试面板工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007341 数值自测工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007342 战斗校验工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007343 录像回放系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007344 日志埋点规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007345 SDK 统一封装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007346 多渠道打包架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007347 版本号管理规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007348 灰度包分发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007349 内测分发平台 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 游戏服务器开发 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007350~SK007435 | 来源清单
-- [910000104] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html | 覆盖: 架构与同步/玩法服务/数据与付费/网关运维约110词 | 缺口: 通用后端中间件已由批次A与 BOSS-001 覆盖，本批聚焦游戏专用服务端
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007350', '游戏服务器开发业务域', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007351', '同步与网络架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007350', 3, 2, NULL),
  ('SK007352', '帧同步架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007353', '确定性帧同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007354', '帧锁定同步', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007355', '乐观帧方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007356', '状态同步架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007357', 'AOI 兴趣管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007358', '视野同步优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007359', '插值平滑处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007360', '回包补偿机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007361', '逻辑服架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007362', '网关服设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007363', '会话服设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007364', '场景服管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007365', '跨服架构', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007366', '世界服设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007367', '分线分流策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007368', '合服数据迁移', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007369', '开服扩容方案', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007370', '压力承压测算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007371', 'TCP KCP 选型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007372', '可靠 UDP 应用', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007373', '弱网对抗优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007374', '外挂协议加密', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007351', 4, 2, NULL),
  ('SK007375', '玩法与战斗服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007350', 3, 2, NULL),
  ('SK007376', '战斗服务器实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007377', '技能释放判定', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007378', '伤害计算公式', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007379', '命中判定规则', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007380', '碰撞判定服务端', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007381', 'Buff 系统实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007382', '状态机管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007383', '技能 CD 管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007384', '仇恨列表机制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007385', '掉落归属判定', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007386', '怪物 AI 服务端', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007387', '寻路服务端计算', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007388', '聊天服务实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007389', '敏感词过滤服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007390', '组队系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007391', '匹配算法实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007392', 'ELO 评分匹配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007393', '段位结算服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007394', '排行榜服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007395', '赛季重置逻辑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007396', '公会系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007397', '帮战玩法服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007398', '公会仓储管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007399', '师徒系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007400', '交易行服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007401', '摆摊系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007402', '拍卖行逻辑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007403', '好友系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007404', '仇人系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007405', '结婚系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007375', 4, 2, NULL),
  ('SK007406', '数据与商业化服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007350', 3, 2, NULL),
  ('SK007407', '角色数据存档', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007408', '数据库分服设计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007409', 'Redis 缓存角色', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007410', '数据落地策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007411', '定时回档备份', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007412', '回档应急操作', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007413', '日志流水入库', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007414', '行为日志埋点', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007415', '付费订单校验', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007416', '充值回调验签', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007417', '补单流程处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007418', '对账系统', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007419', '货币产出回收', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007420', '通胀预警', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007421', '钻石水晶管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007422', '礼包定价逻辑', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007423', '首充双倍实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007424', '月卡签到实现', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007425', '战令系统服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007426', '限时活动服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007427', '节日活动配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007428', '活动补偿发放', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007429', '公告推送服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007430', '防沉迷接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007431', '实名认证服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007432', '未成年人付费限制', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007433', '在线时长统计', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007434', '健康系统告警', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL),
  ('SK007435', '审核数据上报', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK007406', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007350 游戏服务器开发业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007351 同步与网络架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007352 帧同步架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007353 确定性帧同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007354 帧锁定同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007355 乐观帧方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007356 状态同步架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007357 AOI 兴趣管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007358 视野同步优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007359 插值平滑处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007360 回包补偿机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007361 逻辑服架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007362 网关服设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007363 会话服设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007364 场景服管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007365 跨服架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007366 世界服设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007367 分线分流策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007368 合服数据迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007369 开服扩容方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007370 压力承压测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007371 TCP KCP 选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007372 可靠 UDP 应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007373 弱网对抗优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007374 外挂协议加密 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007375 玩法与战斗服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007376 战斗服务器实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007377 技能释放判定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007378 伤害计算公式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007379 命中判定规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007380 碰撞判定服务端 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007381 Buff 系统实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007382 状态机管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007383 技能 CD 管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007384 仇恨列表机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007385 掉落归属判定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007386 怪物 AI 服务端 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007387 寻路服务端计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007388 聊天服务实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007389 敏感词过滤服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007390 组队系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007391 匹配算法实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007392 ELO 评分匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007393 段位结算服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007394 排行榜服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007395 赛季重置逻辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007396 公会系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007397 帮战玩法服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007398 公会仓储管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007399 师徒系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007400 交易行服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007401 摆摊系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007402 拍卖行逻辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007403 好友系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007404 仇人系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007405 结婚系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007406 数据与商业化服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007407 角色数据存档 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007408 数据库分服设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007409 Redis 缓存角色 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007410 数据落地策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007411 定时回档备份 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007412 回档应急操作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007413 日志流水入库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007414 行为日志埋点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007415 付费订单校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007416 充值回调验签 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007417 补单流程处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007418 对账系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007419 货币产出回收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007420 通胀预警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007421 钻石水晶管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007422 礼包定价逻辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007423 首充双倍实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007424 月卡签到实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007425 战令系统服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007426 限时活动服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007427 节日活动配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007428 活动补偿发放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007429 公告推送服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007430 防沉迷接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007431 实名认证服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007432 未成年人付费限制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007433 在线时长统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007434 健康系统告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007435 审核数据上报 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 游戏美术 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007436~SK007527 | 来源清单
-- [910000105] Unreal Engine 官方文档 | Epic Games | https://dev.epicgames.com/documentation/zh-cn/unreal-engine | 覆盖: 原画/建模/动画/特效/TechArt 约110词 | 缺口: 影视级 CG 与建模理论留数字内容行业
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007436', '游戏美术业务域', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007437', '原画与概念设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007436', 3, 2, NULL),
  ('SK007438', '角色原画设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007439', '三视图绘制', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007440', '角色服装设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007441', '道具原画设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007442', '场景概念图', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007443', '氛围图绘制', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007444', '载具原画设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007445', '怪物设定设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007446', '皮肤主题设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007447', '风格探索稿', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007448', '色彩规范制定', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007449', '世界观视觉演绎', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007450', 'UI 视觉稿设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007451', '图标绘制规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007452', '头像绘制', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007453', '立绘精修', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007454', '宣传画绘制', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007455', 'KV 主视觉设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007437', 4, 2, NULL),
  ('SK007456', '建模与贴图', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007436', 3, 2, NULL),
  ('SK007457', '角色高模雕刻', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007458', '拓扑低模重建', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007459', 'UV 拆分展开', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007460', 'PBR 贴图绘制', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007461', 'Substance 材质制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007462', '手绘贴图风格', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007463', '场景建模', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007464', '模块化场景搭建', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007465', '道具建模', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007466', '载具建模', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007467', '硬表面建模', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007468', '生物解剖建模', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007469', '面数预算控制', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007470', 'LOD 层级制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007471', '碰撞体制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007472', '蒙皮权重绘制', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007473', '表情绑定系统', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007474', 'BlendShape 制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007475', '头发毛发制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007476', '毛发卡片方案', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007477', '穿模问题修复', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007478', '模型格式导出', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007479', '资产入库规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007456', 4, 2, NULL),
  ('SK007480', '动画与特效', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007436', 3, 2, NULL),
  ('SK007481', '角色动作制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007482', '战斗动作设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007483', '待机动画设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007484', '跑动循环动画', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007485', '受击死亡动画', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007486', '连招动画衔接', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007487', '动作融合优化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007488', '动画状态机配置', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007489', 'IK 脚印贴合', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007490', '面部动画制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007491', '表情捕捉处理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007492', '口型同步动画', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007493', '动作捕捉采集', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007494', '动捕数据清理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007495', '动捕重定向', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007496', '技能特效设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007497', '刀光特效', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007498', '打击感特效', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007499', '爆点特效制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007500', '粒子材质设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007501', '序列帧特效', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007502', '场景氛围特效', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007503', '天气系统特效', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007504', '技能特效性能优化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007480', 4, 2, NULL),
  ('SK007505', '技术美术与管线', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007436', 3, 2, NULL),
  ('SK007506', '渲染效果还原', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007507', '美术规范制定', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007508', '资源预算制定', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007509', '面数贴图规范', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007510', '命名规范管理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007511', '资产命名检查', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007512', 'Shader 效果开发', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007513', '风格化渲染方案', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007514', '角色渲染方案', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007515', '皮肤透光效果', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007516', '眼睛渲染方案', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007517', '头发高光方案', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007518', '批量处理脚本', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007519', 'DCC 工具插件', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007520', '资产自动检查', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007521', '导入导出自动化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007522', '性能问题定位', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007523', '贴图合并优化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007524', '骨骼精简优化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007525', '动画压缩优化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007526', '特效消耗优化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL),
  ('SK007527', 'DrawCall 优化配合', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007505', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007436 游戏美术业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007437 原画与概念设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007438 角色原画设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007439 三视图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007440 角色服装设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007441 道具原画设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007442 场景概念图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007443 氛围图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007444 载具原画设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007445 怪物设定设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007446 皮肤主题设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007447 风格探索稿 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007448 色彩规范制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007449 世界观视觉演绎 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007450 UI 视觉稿设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007451 图标绘制规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007452 头像绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007453 立绘精修 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007454 宣传画绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007455 KV 主视觉设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007456 建模与贴图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007457 角色高模雕刻 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007458 拓扑低模重建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007459 UV 拆分展开 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007460 PBR 贴图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007461 Substance 材质制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007462 手绘贴图风格 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007463 场景建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007464 模块化场景搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007465 道具建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007466 载具建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007467 硬表面建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007468 生物解剖建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007469 面数预算控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007470 LOD 层级制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007471 碰撞体制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007472 蒙皮权重绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007473 表情绑定系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007474 BlendShape 制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007475 头发毛发制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007476 毛发卡片方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007477 穿模问题修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007478 模型格式导出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007479 资产入库规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007480 动画与特效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007481 角色动作制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007482 战斗动作设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007483 待机动画设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007484 跑动循环动画 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007485 受击死亡动画 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007486 连招动画衔接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007487 动作融合优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007488 动画状态机配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007489 IK 脚印贴合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007490 面部动画制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007491 表情捕捉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007492 口型同步动画 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007493 动作捕捉采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007494 动捕数据清理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007495 动捕重定向 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007496 技能特效设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007497 刀光特效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007498 打击感特效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007499 爆点特效制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007500 粒子材质设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007501 序列帧特效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007502 场景氛围特效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007503 天气系统特效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007504 技能特效性能优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007505 技术美术与管线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007506 渲染效果还原 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007507 美术规范制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007508 资源预算制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007509 面数贴图规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007510 命名规范管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007511 资产命名检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007512 Shader 效果开发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007513 风格化渲染方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007514 角色渲染方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007515 皮肤透光效果 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007516 眼睛渲染方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007517 头发高光方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007518 批量处理脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007519 DCC 工具插件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007520 资产自动检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007521 导入导出自动化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007522 性能问题定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007523 贴图合并优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007524 骨骼精简优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007525 动画压缩优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007526 特效消耗优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007527 DrawCall 优化配合 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 玩法与系统策划 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007528~SK007632 | 来源清单
-- [910000103] 电子竞技员国家职业技能标准（2020年版） | 人力资源社会保障部 | https://www.waizi.org.cn/bz/101653.html | 覆盖: 核心玩法/战斗/系统/经济与社交系统设计约110词 | 缺口: 单机叙事向设计细节留后续批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007528', '玩法与系统策划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007529', '核心玩法与循环设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007528', 3, 2, NULL),
  ('SK007530', '玩法节奏规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007531', '心流曲线设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007532', '难度曲线设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007533', '新手体验设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007534', '前期留存设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007535', '多巴胺节奏点', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007536', '成长线设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007537', '养成深度规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007538', '广度与深度平衡', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007539', '玩法融合创新', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007540', '品类对标分析', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007541', '立项市场分析', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007542', '用户画像分析', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007543', '品类市场容量', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007544', '差异化卖点提炼', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007545', 'Demo 玩法验证', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007546', '核心玩法评审', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007547', '爽点设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007548', '挫折感调节', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007549', '钩子设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007550', '单局节奏设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007551', '回合节奏控制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007552', '操作深度设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007529', 4, 2, NULL),
  ('SK007553', '战斗与数值设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007528', 3, 2, NULL),
  ('SK007554', '战斗规则设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007555', '技能机制设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007556', '伤害公式设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007557', '攻防公式设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007558', '属性成长公式', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007559', '战力计算模型', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007560', '数值曲线搭建', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007561', '经验曲线设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007562', '金币产出曲线', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007563', '装备成长数值', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007564', '强化成功概率', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007565', '保底机制设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007566', '抽卡概率设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007567', '概率公示合规', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007568', '期望价值测算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007569', '付费深度设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007570', '性价比阶梯设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007571', '战力膨胀控制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007572', 'PVP 平衡性调整', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007573', '职业平衡设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007574', '克制关系设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007575', '胜率监控调平', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007576', 'BanPick 机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007577', '段位晋升规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007578', 'PVE 关卡数值', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007579', '怪物强度曲线', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007580', '首领机制设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007581', '小怪波次设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007582', '疲劳值设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007583', '体力恢复规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007553', 4, 2, NULL),
  ('SK007584', '系统与社交设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007528', 3, 2, NULL),
  ('SK007585', '任务系统设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007586', '主线任务编排', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007587', '支线任务设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007588', '日常任务设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007589', '周常任务设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007590', '成就体系设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007591', '引导系统设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007592', '强引导流程', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007593', '弱引导策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007594', '功能解锁节奏', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007595', '背包规则设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007596', '装备规则设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007597', '商城规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007598', '礼包设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007599', '限时商店设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007600', '兑换商店设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007601', '好友系统设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007602', '聊天频道设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007603', '组队系统设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007604', '公会职位权限', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007605', '公会福利设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007606', '师徒系统设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007607', '结婚系统设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007608', '仇人系统设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007609', '举报机制设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007610', '仲裁系统设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007611', '交易规则设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007612', '拍卖行规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007613', '摆摊规则设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007584', 4, 2, NULL),
  ('SK007614', 'IP 与世界观', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007528', 3, 2, NULL),
  ('SK007615', '世界观架构', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007616', '种族势力设定', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007617', '编年史梳理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007618', '地图地理设定', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007619', '角色背景故事', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007620', '角色关系网络', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007621', '角色人设包装', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007622', '台词文案风格', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007623', '术语表维护', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007624', '本地化文案适配', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007625', '梗文化运用', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007626', '彩蛋设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007627', '联动 IP 评估', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007628', 'IP 授权对接', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007629', '联动内容设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007630', '版本主题包装', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007631', '赛季叙事设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL),
  ('SK007632', '资料片规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007614', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007528 玩法与系统策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007529 核心玩法与循环设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007530 玩法节奏规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007531 心流曲线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007532 难度曲线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007533 新手体验设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007534 前期留存设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007535 多巴胺节奏点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007536 成长线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007537 养成深度规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007538 广度与深度平衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007539 玩法融合创新 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007540 品类对标分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007541 立项市场分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007542 用户画像分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007543 品类市场容量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007544 差异化卖点提炼 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007545 Demo 玩法验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007546 核心玩法评审 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007547 爽点设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007548 挫折感调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007549 钩子设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007550 单局节奏设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007551 回合节奏控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007552 操作深度设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007553 战斗与数值设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007554 战斗规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007555 技能机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007556 伤害公式设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007557 攻防公式设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007558 属性成长公式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007559 战力计算模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007560 数值曲线搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007561 经验曲线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007562 金币产出曲线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007563 装备成长数值 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007564 强化成功概率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007565 保底机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007566 抽卡概率设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007567 概率公示合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007568 期望价值测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007569 付费深度设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007570 性价比阶梯设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007571 战力膨胀控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007572 PVP 平衡性调整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007573 职业平衡设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007574 克制关系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007575 胜率监控调平 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007576 BanPick 机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007577 段位晋升规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007578 PVE 关卡数值 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007579 怪物强度曲线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007580 首领机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007581 小怪波次设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007582 疲劳值设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007583 体力恢复规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007584 系统与社交设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007585 任务系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007586 主线任务编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007587 支线任务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007588 日常任务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007589 周常任务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007590 成就体系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007591 引导系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007592 强引导流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007593 弱引导策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007594 功能解锁节奏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007595 背包规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007596 装备规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007597 商城规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007598 礼包设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007599 限时商店设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007600 兑换商店设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007601 好友系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007602 聊天频道设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007603 组队系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007604 公会职位权限 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007605 公会福利设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007606 师徒系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007607 结婚系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007608 仇人系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007609 举报机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007610 仲裁系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007611 交易规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007612 拍卖行规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007613 摆摊规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007614 IP 与世界观 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007615 世界观架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007616 种族势力设定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007617 编年史梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007618 地图地理设定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007619 角色背景故事 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007620 角色关系网络 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007621 角色人设包装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007622 台词文案风格 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007623 术语表维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007624 本地化文案适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007625 梗文化运用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007626 彩蛋设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007627 联动 IP 评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007628 IP 授权对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007629 联动内容设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007630 版本主题包装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007631 赛季叙事设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007632 资料片规划 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 关卡与内容策划 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007633~SK007682 | 来源清单
-- [910000104] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html | 覆盖: 关卡设计/白盒验证/副本与活动策划约80词 | 缺口: 开放世界生态模拟留后续批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007633', '关卡与内容策划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007634', '关卡设计方法', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007633', 3, 2, NULL),
  ('SK007635', '关卡流程图设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007636', '关卡白盒搭建', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007637', '灰盒验证迭代', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007638', '关卡节奏控制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007639', '引导动线设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007640', '视锥引导技巧', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007641', '捷径与支路设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007642', '关卡难度分级', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007643', '检查点设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007644', '死亡惩罚设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007645', '关卡奖励摆放', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007646', '隐藏要素设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007647', 'Boss 战设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007648', '阶段机制设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007649', '狂暴机制设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007650', '关卡机关设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007651', '解谜要素设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007652', '环境叙事布置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007653', '怪物配置摆点', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007654', '波次编排', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007655', 'AI 行为配置', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007656', '巡逻路线设定', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007657', '仇恨范围设定', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007658', '关卡性能预算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007634', 4, 2, NULL),
  ('SK007659', '副本与活动策划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007633', 3, 2, NULL),
  ('SK007660', '副本玩法设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007661', '组队副本机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007662', '爬塔玩法设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007663', 'Roguelike 模式设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007664', '限时挑战设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007665', '竞速玩法设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007666', '活跃活动策划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007667', '节日活动设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007668', '版本活动编排', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007669', '运营活动配合', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007670', '活动奖励设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007671', '签到活动设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007672', '充值活动设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007673', '消耗活动设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007674', '排名活动设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007675', '兑换活动设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007676', '社交裂变活动', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007677', '赛季内容规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007678', '通行证奖励设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007679', '赛季皮肤规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007680', '赛季任务设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007681', '段位继承规则', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL),
  ('SK007682', '赛季结算文案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK007659', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007633 关卡与内容策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007634 关卡设计方法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007635 关卡流程图设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007636 关卡白盒搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007637 灰盒验证迭代 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007638 关卡节奏控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007639 引导动线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007640 视锥引导技巧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007641 捷径与支路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007642 关卡难度分级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007643 检查点设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007644 死亡惩罚设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007645 关卡奖励摆放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007646 隐藏要素设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007647 Boss 战设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007648 阶段机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007649 狂暴机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007650 关卡机关设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007651 解谜要素设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007652 环境叙事布置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007653 怪物配置摆点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007654 波次编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007655 AI 行为配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007656 巡逻路线设定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007657 仇恨范围设定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007658 关卡性能预算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007659 副本与活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007660 副本玩法设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007661 组队副本机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007662 爬塔玩法设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007663 Roguelike 模式设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007664 限时挑战设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007665 竞速玩法设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007666 活跃活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007667 节日活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007668 版本活动编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007669 运营活动配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007670 活动奖励设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007671 签到活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007672 充值活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007673 消耗活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007674 排名活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007675 兑换活动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007676 社交裂变活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007677 赛季内容规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007678 通行证奖励设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007679 赛季皮肤规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007680 赛季任务设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007681 段位继承规则 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007682 赛季结算文案 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 游戏测试与QA | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007683~SK007750 | 来源清单
-- [910000104] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html | 覆盖: 功能测试/数值验证/兼容与性能/安全测试约90词 | 缺口: 自动化框架细节归互联网QA格，本批聚焦游戏专用测试
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007683', '游戏测试与QA', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007684', '功能与玩法测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007683', 3, 2, NULL),
  ('SK007685', '玩法功能测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007686', '新手流程测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007687', '战斗功能测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007688', '技能效果测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007689', 'Buff 叠加测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007690', '伤害数值验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007691', '掉落验证测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007692', '背包边界测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007693', '交易流程测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007694', '邮件附件测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007695', '组队流程测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007696', '公会功能测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007697', '聊天屏蔽测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007698', '好友交互测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007699', '充值流程测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007700', '订单异常测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007701', '月卡发放测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007702', '活动逻辑测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007703', '活动边界时间测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007704', '补偿发放测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007705', '赛季切换测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007706', '段位结算测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007707', '防沉迷拦截测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007708', '实名流程测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007684', 4, 2, NULL),
  ('SK007709', '数值与协议测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007683', 3, 2, NULL),
  ('SK007710', '数值全量验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007711', '成长曲线核对', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007712', '产出回收校验', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007713', '期望值模拟', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007714', '批量模拟脚本', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007715', '概率抽样验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007716', '协议一致性测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007717', '帧同步一致性验证', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007718', '断线重连测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007719', '弱网表现测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007720', '多端同步测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007721', '战斗回放校验', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007722', '变速齿轮检测', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007723', '内存修改检测', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007724', '协议重放攻击测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007725', '刷钻漏洞排查', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007726', '复制漏洞排查', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007727', '越权请求测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007728', '炸服演练测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007729', '合服回归测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007730', '跨服玩法测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007731', '版本回归策略', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL),
  ('SK007732', '冒烟用例维护', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007709', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007733', '兼容性能与体验测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007683', 3, 2, NULL),
  ('SK007734', '机型兼容测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007735', '低端机帧率测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007736', '发热耗电测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007737', '包体大小测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007738', '加载时长测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007739', '闪退崩溃排查', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007740', '卡顿场景定位', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007741', '多开兼容测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007742', '模拟器兼容测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007743', '系统版本兼容', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007744', '云游戏体验测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007745', '新手体验走查', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007746', '主观体验评测', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007747', '评分体验问卷', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007748', '竞品体验对比', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007749', '本地化 QA', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL),
  ('SK007750', '多语言显示测试', '[]', 'SKILL', NULL, '["研发/技术","质量/工艺"]', 'LLM_GEN', 'SK007733', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007683 游戏测试与QA | LLM_GEN 待人工补充来源
-- [REVIEW] SK007684 功能与玩法测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007685 玩法功能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007686 新手流程测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007687 战斗功能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007688 技能效果测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007689 Buff 叠加测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007690 伤害数值验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007691 掉落验证测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007692 背包边界测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007693 交易流程测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007694 邮件附件测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007695 组队流程测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007696 公会功能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007697 聊天屏蔽测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007698 好友交互测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007699 充值流程测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007700 订单异常测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007701 月卡发放测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007702 活动逻辑测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007703 活动边界时间测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007704 补偿发放测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007705 赛季切换测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007706 段位结算测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007707 防沉迷拦截测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007708 实名流程测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007709 数值与协议测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007710 数值全量验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007711 成长曲线核对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007712 产出回收校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007713 期望值模拟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007714 批量模拟脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007715 概率抽样验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007716 协议一致性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007717 帧同步一致性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007718 断线重连测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007719 弱网表现测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007720 多端同步测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007721 战斗回放校验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007722 变速齿轮检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007723 内存修改检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007724 协议重放攻击测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007725 刷钻漏洞排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007726 复制漏洞排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007727 越权请求测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007728 炸服演练测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007729 合服回归测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007730 跨服玩法测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007731 版本回归策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007732 冒烟用例维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007733 兼容性能与体验测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007734 机型兼容测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007735 低端机帧率测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007736 发热耗电测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007737 包体大小测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007738 加载时长测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007739 闪退崩溃排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007740 卡顿场景定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007741 多开兼容测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007742 模拟器兼容测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007743 系统版本兼容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007744 云游戏体验测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007745 新手体验走查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007746 主观体验评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007747 评分体验问卷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007748 竞品体验对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007749 本地化 QA | LLM_GEN 待人工补充来源
-- [REVIEW] SK007750 多语言显示测试 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 游戏音频 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007751~SK007795 | 来源清单
-- [910000104] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html | 覆盖: 音频设计/配音制作/技术实现约60词 | 缺口: 音乐版权采购法务细节归治理格
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007751', '游戏音频', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007752', '音频设计与制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007751', 3, 2, NULL),
  ('SK007753', '音效设计制作', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007754', '技能音效设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007755', '打击音效层次', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007756', 'UI 音效设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007757', '环境音效设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007758', '脚步声设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007759', '背景音乐作曲', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007760', '战斗音乐编曲', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007761', '场景氛围音乐', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007762', '情绪音乐段落', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007763', '动态音乐分层', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007764', '音乐横竖过渡', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007765', '角色配音导演', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007766', '配音演员统筹', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007767', '台词录音监棚', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007768', '配音返工管理', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007769', '音色选型试音', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007770', '情绪演绎指导', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007771', '怪物音效设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007772', '呼喊语音设计', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007773', '骨骼动画音效同步', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007774', '脚步材质区分', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007775', '语音字幕配合', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007776', '静音模式适配', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007752', 4, 2, NULL),
  ('SK007777', '音频工程实现', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007751', 3, 2, NULL),
  ('SK007778', '音频中间件使用', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007779', 'Wwise 事件配置', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007780', 'FMOD 集成', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007781', '音频总线混音', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007782', '混音压限配置', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007783', '响度标准化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007784', '3D 空间音频', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007785', '衰减曲线配置', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007786', '遮挡声学模拟', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007787', '混响区域设置', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007788', '音频内存预算', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007789', '音频加载流式', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007790', '音频格式压缩', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007791', '语音转码适配', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007792', '声道兼容适配', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007793', '蓝牙延迟适配', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007794', '静音检测优化', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL),
  ('SK007795', '音频性能监控', '[]', 'SKILL', NULL, '["设计"]', 'LLM_GEN', 'SK007777', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007751 游戏音频 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007752 音频设计与制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007753 音效设计制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007754 技能音效设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007755 打击音效层次 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007756 UI 音效设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007757 环境音效设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007758 脚步声设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007759 背景音乐作曲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007760 战斗音乐编曲 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007761 场景氛围音乐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007762 情绪音乐段落 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007763 动态音乐分层 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007764 音乐横竖过渡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007765 角色配音导演 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007766 配音演员统筹 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007767 台词录音监棚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007768 配音返工管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007769 音色选型试音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007770 情绪演绎指导 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007771 怪物音效设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007772 呼喊语音设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007773 骨骼动画音效同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007774 脚步材质区分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007775 语音字幕配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007776 静音模式适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007777 音频工程实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007778 音频中间件使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007779 Wwise 事件配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007780 FMOD 集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007781 音频总线混音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007782 混音压限配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007783 响度标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007784 3D 空间音频 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007785 衰减曲线配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007786 遮挡声学模拟 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007787 混响区域设置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007788 音频内存预算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007789 音频加载流式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007790 音频格式压缩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007791 语音转码适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007792 声道兼容适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007793 蓝牙延迟适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007794 静音检测优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007795 音频性能监控 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 游戏发行与运营 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007796~SK007890 | 来源清单
-- [910000096] 互联网营销师国家职业技能标准（2021年版） | 人力资源社会保障部等三部委 | https://hbsc.org.cn/uploads/allimg/20220126/1-2201261031455T.pdf | 覆盖: 买量投放/商店运营/版本运营/社区与直播约110词 | 缺口: 海外发行业务细节留出海专题批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007796', '游戏发行与运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007797', '买量与市场投放', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007796', 3, 2, '[910000096]'),
  ('SK007798', '买量投放策略', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007799', '素材创意策划', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007800', '买量素材脚本', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007801', '真人素材拍摄', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007802', '素材消耗分析', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007803', '爆款素材复制', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007804', '投放渠道管理', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007805', '安卓渠道联运', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007806', 'iOS 端投放', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007807', '硬广代理投放', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007808', 'KOL 投放', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007809', '游戏主播合作', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007810', '预约转化运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007811', '预下载活动', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007812', '首发冲榜策略', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007813', '榜单排名维护', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007814', '自然量监控', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007815', '买量成本核算', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007816', 'LTV 预估模型', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007817', '回收周期测算', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007818', 'ROI 监控大盘', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007819', '渠道对账', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007820', '素材审核合规', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007821', '版号资质检查', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007797', 4, 2, '[910000096]'),
  ('SK007822', '商店与版本运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007796', 3, 2, NULL),
  ('SK007823', '商店页面优化', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007824', '商店素材轮换', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007825', '商店评分维护', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007826', '好评引导策略', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007827', '差评回复话术', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007828', '更新公告撰写', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007829', '版本更新节奏', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007830', '内容前瞻运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007831', '体验服管理', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007832', '删档测试运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007833', '不计费删档测试', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007834', '计费不删档测试', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007835', '公测排期规划', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007836', '开服活动策划', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007837', '新服流水监控', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007838', '开服爆满应急', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007839', '合服规划', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007840', '老玩家回流活动', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007841', '回归奖励设计', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007842', '流失预警运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007843', '大R维护策略', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007844', 'VIP 客服对接', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007845', '玩家分层运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007846', '付费习惯分析', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007822', 4, 2, NULL),
  ('SK007847', '社区与内容运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007796', 3, 2, '[910000096]'),
  ('SK007848', '官方社区运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007849', '贴吧运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007850', 'Q群运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007851', 'Discord 社区运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007852', 'TapTap 运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007853', '好游快爆运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007854', '玩家 FAQ 维护', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007855', '攻略内容审核', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007856', 'UGC 征集活动', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007857', '同人创作激励', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007858', '二创版权边界', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007859', '官方账号人设', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007860', '版本爆料节奏', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007861', '悬念营销策划', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007862', '周年庆活动运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007863', '线下玩家见面会', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007864', '玩家共创计划', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007865', '调研问卷投放', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007866', '直播运营策略', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007867', '游戏内嵌直播', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007868', '主播开包合作', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007869', '赛事直播配合', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007870', '短视频账号运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007871', '爆款剪辑投放', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'MINED', 'SK007847', 4, 2, '[910000096]'),
  ('SK007872', '客服与游戏内运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007796', 3, 2, NULL),
  ('SK007873', '游戏客服工单', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007874', '盗号申诉处理', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007875', '误封申诉复核', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007876', '充值未到账处理', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007877', '退款争议处理', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007878', '外挂举报处置', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007879', '玩家冲突调解', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007880', '游戏内 GM 巡查', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007881', '异常数据监控', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007882', '工作室识别', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007883', '刷金行为处置', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007884', '漏洞紧急回滚', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007885', '停服维护公告', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007886', '补偿方案制定', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007887', '舆情预警监控', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007888', '炸服应急响应', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007889', '全服邮件运营', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL),
  ('SK007890', '限时补偿发放', '[]', 'SKILL', NULL, '["运营","市场/品牌"]', 'LLM_GEN', 'SK007872', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007796 游戏发行与运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007822 商店与版本运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007823 商店页面优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007824 商店素材轮换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007825 商店评分维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007826 好评引导策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007827 差评回复话术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007828 更新公告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007829 版本更新节奏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007830 内容前瞻运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007831 体验服管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007832 删档测试运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007833 不计费删档测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007834 计费不删档测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007835 公测排期规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007836 开服活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007837 新服流水监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007838 开服爆满应急 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007839 合服规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007840 老玩家回流活动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007841 回归奖励设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007842 流失预警运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007843 大R维护策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007844 VIP 客服对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007845 玩家分层运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007846 付费习惯分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007872 客服与游戏内运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007873 游戏客服工单 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007874 盗号申诉处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007875 误封申诉复核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007876 充值未到账处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007877 退款争议处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007878 外挂举报处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007879 玩家冲突调解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007880 游戏内 GM 巡查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007881 异常数据监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007882 工作室识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007883 刷金行为处置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007884 漏洞紧急回滚 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007885 停服维护公告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007886 补偿方案制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007887 舆情预警监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007888 炸服应急响应 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007889 全服邮件运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007890 限时补偿发放 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 电竞与赛事运营 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007891~SK007945 | 来源清单
-- [910000103] 电子竞技员国家职业技能标准（2020年版） | 人力资源社会保障部 | https://www.waizi.org.cn/bz/101653.html | 覆盖: 赛事体系/俱乐部与选手/直播与内容约80词，口径对齐电子竞技员国标 | 缺口: 线下场馆运营细节留体育行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007891', '电竞与赛事运营', '[]', 'SKILL', NULL, '["运营"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007892', '赛事体系与执行', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007891', 3, 2, '[910000103]'),
  ('SK007893', '赛事体系设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007894', '赛制赛程编排', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007895', '循环赛制设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007896', '淘汰赛制设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007897', '双败赛制规则', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007898', '积分联赛设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007899', '海选赛组织', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007900', '线上赛执行', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007901', '线下赛执行', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007902', '赛前检查流程', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007903', '设备调试清单', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007904', '网络保障方案', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007905', '裁判规则制定', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007906', '判罚标准执行', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007907', '争议判罚复议', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007908', '反假赛调查', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007909', 'OB 导播切换', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007910', '赛事镜头设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007911', '赛事包装设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007912', '赛事数据大屏', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007913', '冠军竞猜活动', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007914', '赛事竞猜合规', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007915', '门票销售运营', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007916', '赛事赞助权益', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007892', 4, 2, '[910000103]'),
  ('SK007917', '俱乐部与选手管理', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007891', 3, 2, '[910000103]'),
  ('SK007918', '选手招募试训', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007919', '选手合同签订', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007920', '转会规则执行', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007921', '选手日常训练', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007922', '训练赛安排', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007923', '复盘分析会', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007924', '版本适应训练', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007925', '英雄池管理', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007926', '选手直播安排', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007927', '选手人设包装', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007928', '二队梯队建设', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007929', '青训体系搭建', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007930', '教练组配置', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007931', '数据分析师配置', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007932', '战术体系研发', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007917', 4, 2, '[910000103]'),
  ('SK007933', '电竞内容与解说', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007891', 3, 2, '[910000103]'),
  ('SK007934', '解说词库建设', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]'),
  ('SK007935', '解说临场应变', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]'),
  ('SK007936', '嘉宾解说搭配', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]'),
  ('SK007937', '复盘节目制作', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]'),
  ('SK007938', '赛事集锦剪辑', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]'),
  ('SK007939', '高光时刻包装', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]'),
  ('SK007940', '选手专访策划', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007941', '纪录片策划', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]'),
  ('SK007942', '赛事宣传片', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]'),
  ('SK007943', '赛事海报设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]'),
  ('SK007944', '赛程图表设计', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]'),
  ('SK007945', '数据战报撰写', '[]', 'SKILL', NULL, '["运营"]', 'MINED', 'SK007933', 4, 2, '[910000103]');
COMMIT;
-- [REVIEW] SK007891 电竞与赛事运营 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职能 游戏合规与政策 | 2026-11-29 | 行业码: BOSS-008、GB-6422 | 编码区间 SK007946~SK007979 | 来源清单
-- [910000096] 互联网营销师国家职业技能标准（2021年版） | 人力资源社会保障部等三部委 | https://hbsc.org.cn/uploads/allimg/20220126/1-2201261031455T.pdf | 覆盖: 版号/防沉迷/内容审查/出海合规约60词 | 缺口: 跨国数据合规细节留信息安全行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007946', '游戏合规与政策', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007124', 2, 2, NULL),
  ('SK007947', '版号与资质', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007946', 3, 2, NULL),
  ('SK007948', '版号申报流程', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007949', '游戏名称合规', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007950', '运营资质办理', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007951', 'ICP 证维护', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007952', '文网文资质', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007953', '出版署沟通', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007954', '出版署沟通流程', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007955', '变更报审流程', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007956', '测试资质边界', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007957', '删档测试合规', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007958', '跨境发行资质', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007959', '平台分成协议', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007960', '独家代理协议', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007947', 4, 2, NULL),
  ('SK007961', '未成年人保护与内容', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007946', 3, 2, NULL),
  ('SK007962', '防沉迷系统落实', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007963', '实名认证对接', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007964', '未成年人退款处理', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007965', '消费限额执行', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007966', '时长管控执行', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007967', '宵禁拦截验证', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007968', '适龄提示落实', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007969', '内容审查自查', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007970', '涉政敏感排查', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007971', '色情低俗排查', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007972', '赌博机制规避', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007973', '开箱概率公示', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007974', '随机抽取合规', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007975', '保护伞机制设计', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007976', '家长监护平台', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007977', '举报处理流程', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007978', '整改响应配合', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL),
  ('SK007979', '黑名单词库维护', '[]', 'SKILL', NULL, '["法务/合规"]', 'LLM_GEN', 'SK007961', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007946 游戏合规与政策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007947 版号与资质 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007948 版号申报流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007949 游戏名称合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007950 运营资质办理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007951 ICP 证维护 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007952 文网文资质 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007953 出版署沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007954 出版署沟通流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007955 变更报审流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007956 测试资质边界 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007957 删档测试合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007958 跨境发行资质 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007959 平台分成协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007960 独家代理协议 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007961 未成年人保护与内容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007962 防沉迷系统落实 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007963 实名认证对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007964 未成年人退款处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007965 消费限额执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007966 时长管控执行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007967 宵禁拦截验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007968 适龄提示落实 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007969 内容审查自查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007970 涉政敏感排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007971 色情低俗排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007972 赌博机制规避 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007973 开箱概率公示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007974 随机抽取合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007975 保护伞机制设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007976 家长监护平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007977 举报处理流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007978 整改响应配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007979 黑名单词库维护 | LLM_GEN 待人工补充来源
