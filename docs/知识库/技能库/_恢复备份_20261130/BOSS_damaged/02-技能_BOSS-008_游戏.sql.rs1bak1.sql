-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-008 游戏 技能树 | 2026-11-29 | N3 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK045001~SK060000 
-- =============================================================
-- BATCH: 行业 BOSS-008 游戏 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK045001 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045001', '游戏行业技能域', '[]', 'SKILL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK045002', '游戏策划技能域', '[]', 'SKILL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045001', 2, 2, NULL),
  ('SK045003', '游戏研发与质量技能域', '[]', 'SKILL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045001', 2, 2, NULL),
  ('SK045004', '游戏美术与音频技能域', '[]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045001', 2, 2, NULL),
  ('SK045005', '游戏运营与发行技能域', '[]', 'SKILL', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045001', 2, 2, NULL),
  ('SK045006', '电竞与用户服务技能域', '[]', 'SKILL', NULL, '["JC-1OWZIPSNMN","JC-1JO4CLXJZ9","JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045001', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK045001 游戏行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045002 游戏策划技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045003 游戏研发与质量技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045004 游戏美术与音频技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045005 游戏运营与发行技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045006 电竞与用户服务技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏系统策划（职位码: JC-18389NEEPC）| 2026-11-29 | 编码区间 SK045007~MED045024 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045007', '游戏系统设计', '["系统玩法设计"]', 'SKILL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045008', '玩法原型验证', '["玩法原型"]', 'SKILL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045009', '策划需求文档撰写', '["策划案","PRD撰写"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('TOL045010', 'Axure 原型工具', '["Axure RP"]', 'TOOL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045011', '流程图绘制', '["流程建模"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('TOL045012', '思维导图工具', '["XMind","脑图"]', 'TOOL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045013', '用户调研方法', '["玩家访谈","问卷调研"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045014', '游戏数据分析基础', '["数据敏感度"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED047261', '版本迭代管理', '["版本规划"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045015', '游戏体验拆解', '["游戏拆解报告"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045016', '配置表设计与校验', '["配置表"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-JI20GX19E","JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('EXP045017', '项目实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整参与1款以上已上线项目的策划全流程"}', '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045018', '养成系统设计', '["成长线设计"]', 'SKILL', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045019', '任务系统设计', '["任务链设计"]', 'SKILL', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045020', '背包与物品系统设计', '["物品系统"]', 'SKILL', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045021', '社交系统设计', '["公会系统","好友系统"]', 'SKILL', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045022', '战斗规则设计', '["战斗系统规则"]', 'SKILL', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045023', '界面需求转化', '["UI需求文档"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045024', '系统白皮书撰写', '["系统设计文档"]', 'METHOD', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045007 游戏系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045008 玩法原型验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045009 策划需求文档撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045010 Axure 原型工具 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045011 流程图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045012 思维导图工具 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045013 用户调研方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045014 游戏数据分析基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047261 版本迭代管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045015 游戏体验拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045016 配置表设计与校验 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP045017 项目实战经验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045018 养成系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045019 任务系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045020 背包与物品系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045021 社交系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045022 战斗规则设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045023 界面需求转化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045024 系统白皮书撰写 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 休闲游戏策划（职位码: JC-1JW9W7B212）| 2026-11-29 | 编码区间 SK045025~MED045030 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新6+复用14) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045025', '休闲玩法设计', '["超休闲玩法"]', 'SKILL', NULL, '["JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045026', '广告点位设计', '["激励视频点位"]', 'METHOD', NULL, '["JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045027', '内购点设计', '["内购设计"]', 'METHOD', NULL, '["JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045028', '玩法融合设计', '["玩法混搭"]', 'SKILL', NULL, '["JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045029', '难度曲线设计', '["难度曲线"]', 'METHOD', NULL, '["JC-1JW9W7B212","JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045030', '短周期版本迭代', '["小步快跑迭代"]', 'METHOD', NULL, '["JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045025 休闲玩法设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045026 广告点位设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045027 内购点设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045028 玩法融合设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045029 难度曲线设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045030 短周期版本迭代 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 数值策划（职位码: JC-JI20GX19E）| 2026-11-29 | 编码区间 MED045031~TOL045040 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045031', '数值模型搭建', '[]', 'METHOD', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('TOL045032', 'Excel 数值建模', '["Excel函数","数值表格"]', 'TOOL', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045033', '战斗数值公式设计', '["伤害公式"]', 'METHOD', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045034', '经济系统数值设计', '["经济体系"]', 'METHOD', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045035', '养成线数值规划', '["养成数值"]', 'METHOD', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045036', '概率与随机设计', '["概率模型"]', 'METHOD', NULL, '["JC-JI20GX19E","JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045037', '付费深度设计', '["付费曲线"]', 'METHOD', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045038', '数值模拟验证', '["数值仿真"]', 'METHOD', NULL, '["JC-JI20GX19E","JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045039', '数值平衡调优', '["数值调平"]', 'METHOD', NULL, '["JC-JI20GX19E","JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('TOL045040', 'Python 辅助脚本', '["Python"]', 'TOOL', NULL, '["JC-JI20GX19E","JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045031 数值模型搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045032 Excel 数值建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045033 战斗数值公式设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045034 经济系统数值设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045035 养成线数值规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045036 概率与随机设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045037 付费深度设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045038 数值模拟验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045039 数值平衡调优 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045040 Python 辅助脚本 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 关卡策划（职位码: JC-2RQWS47XSG）| 2026-11-29 | 编码区间 MED045041~TOL045047 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新8+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045041', '关卡流程设计', '["关卡结构"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045042', '关卡白盒搭建', '["白盒关卡"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045043', '关卡节奏设计', '["节奏控制"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED047262', '新手引导设计', '["引导流程"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045044', '怪物与AI配置', '["怪物配置"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045045', '触发器与脚本事件', '["关卡脚本事件"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045046', '关卡验收测试', '["关卡走查"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('TOL045047', '地图编辑器使用', '["编辑器关卡制作"]', 'TOOL', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045041 关卡流程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045042 关卡白盒搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045043 关卡节奏设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047262 新手引导设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045044 怪物与AI配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045045 触发器与脚本事件 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045046 关卡验收测试 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045047 地图编辑器使用 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏客户端开发（职位码: JC-2OPI0R0YPL）| 2026-11-29 | 编码区间 TOL045048~MED045221 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新23+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL045048', 'C++ 编程', '["C++开发"]', 'TOOL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045049', 'C# 编程', '["C#开发"]', 'TOOL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045050', 'Lua 脚本', '["Lua"]', 'TOOL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045051', 'Git 版本管理', '["Git","版本控制"]', 'TOOL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045052', '数据结构与算法', '["算法基础"]', 'SKILL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045053', '多线程编程', '["并发编程"]', 'SKILL', NULL, '["JC-2OPI0R0YPL","JC-27KQPUW59Y","JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED047263', '代码评审', '["Code Review"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045054', '性能分析方法', '["性能调优"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045055', '调试与问题定位', '["Debug"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045056', '研发流程协作', '["敏捷开发协作"]', 'SKILL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045057', 'Unity 引擎开发', '["Unity3D"]', 'TOOL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('TOL045058', 'UGUI 界面开发', '["Unity UI"]', 'TOOL', NULL, '["JC-2OPI0R0YPL"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('TOL045059', 'Unity 动画系统', '["Animator"]', 'TOOL', NULL, '["JC-2OPI0R0YPL"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('TOL045060', 'Unity 物理系统', '[]', 'TOOL', NULL, '["JC-2OPI0R0YPL"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('SK045061', '特效系统接入', '["粒子特效接入"]', 'SKILL', NULL, '["JC-2OPI0R0YPL","JC-1901VY4II2"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045062', 'AssetBundle 资源管理', '["资源包管理"]', 'TOOL', NULL, '["JC-2OPI0R0YPL"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('MED045063', '帧率优化', '["渲染优化"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045064', '热更新方案', '["HybridCLR","xLua热更"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045065', '移动端适配', '["安卓iOS适配"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045066', '操作手感调优', '["输入手感"]', 'METHOD', NULL, '["JC-2OPI0R0YPL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045067', '内存优化', '["内存管理优化"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045181', '动画状态机', '[]', 'METHOD', NULL, '["JC-2CZ26EOS7Y","JC-2OPI0R0YPL"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045221', '音频功能集成', '["音频集成"]', 'METHOD', NULL, '["JC-1NKCE90XAI","JC-2OPI0R0YPL"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL045048 C++ 编程 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045049 C# 编程 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045050 Lua 脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045051 Git 版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045052 数据结构与算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045053 多线程编程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047263 代码评审 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045054 性能分析方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045055 调试与问题定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045056 研发流程协作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045061 特效系统接入 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045063 帧率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045064 热更新方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045065 移动端适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045066 操作手感调优 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045067 内存优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045181 动画状态机 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045221 音频功能集成 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 Unity引擎开发（职位码: JC-2G9TPP97D3）| 2026-11-29 | 编码区间 TOL045068~MED045101 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新10+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL045068', 'SRP 渲染管线', '["URP"]', 'TOOL', NULL, '["JC-2G9TPP97D3","JC-10IYUR6TOA","JC-1901VY4II2"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('TOL045069', 'Shader 编写', '["HLSL","ShaderLab"]', 'TOOL', NULL, '["JC-2G9TPP97D3","JC-10IYUR6TOA","JC-1901VY4II2"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045070', '图形接口编程', '["OpenGL","Metal","Vulkan"]', 'TOOL', NULL, '["JC-2G9TPP97D3","JC-27KQPUW59Y","JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045071', '编辑器扩展开发', '["Editor扩展"]', 'TOOL', NULL, '["JC-2G9TPP97D3"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('TOL045072', 'DOTS 与 ECS', '["ECS架构"]', 'TOOL', NULL, '["JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('TOL045073', 'Addressables 资源管线', '[]', 'TOOL', NULL, '["JC-2G9TPP97D3"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('TOL045074', 'IL2CPP 打包与裁剪', '[]', 'TOOL', NULL, '["JC-2G9TPP97D3"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('SK045075', '平台原生桥接', '["iOS安卓桥接"]', 'SKILL', NULL, '["JC-2G9TPP97D3"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045076', 'Unity Profiler 剖析', '[]', 'TOOL', NULL, '["JC-2G9TPP97D3","JC-2PO6UR4IB"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),
  ('MED045101', 'GPU 优化', '["Shader优化"]', 'METHOD', NULL, '["JC-10IYUR6TOA","JC-2G9TPP97D3"]', 'LLM_GEN', 'SK045003', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL045069 Shader 编写 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045070 图形接口编程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045075 平台原生桥接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045101 GPU 优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏引擎开发（职位码: JC-27KQPUW59Y）| 2026-11-29 | 编码区间 SK045077~MED045084 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045077', '引擎架构设计', '[]', 'SKILL', NULL, '["JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045078', '渲染管线开发', '["实时渲染管线"]', 'SKILL', NULL, '["JC-27KQPUW59Y","JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045079', '跨平台编译构建', '["CMake"]', 'TOOL', NULL, '["JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045080', '线性代数与图形数学', '["线性代数"]', 'SKILL', NULL, '["JC-27KQPUW59Y","JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045081', '计算机图形学', '[]', 'SKILL', NULL, '["JC-27KQPUW59Y","JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045082', '模块化引擎架构', '["组件化架构"]', 'METHOD', NULL, '["JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045083', '引擎工具链开发', '["引擎工具"]', 'SKILL', NULL, '["JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045084', '平台抽象层设计', '["HAL设计"]', 'METHOD', NULL, '["JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045077 引擎架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045078 渲染管线开发 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045079 跨平台编译构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045080 线性代数与图形数学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045081 计算机图形学 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045082 模块化引擎架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045083 引擎工具链开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045084 平台抽象层设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏服务器开发（职位码: JC-2QVMCWODVF）| 2026-11-29 | 编码区间 SK045085~TOL045094 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045085', '游戏服务器架构', '["分布式游戏架构"]', 'SKILL', NULL, '["JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045086', '网络同步技术', '["帧同步","状态同步"]', 'SKILL', NULL, '["JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045087', 'TCP 与 UDP 编程', '["Socket编程"]', 'SKILL', NULL, '["JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045088', '协议设计与序列化', '["Protobuf"]', 'TOOL', NULL, '["JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045089', 'MySQL 数据库开发', '["MySQL"]', 'TOOL', NULL, '["JC-2QVMCWODVF","JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045090', 'Redis 缓存应用', '["Redis"]', 'TOOL', NULL, '["JC-2QVMCWODVF","JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045091', '服务器压测', '["压力测试"]', 'METHOD', NULL, '["JC-2QVMCWODVF","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045092', '高可用与容灾', '["负载均衡"]', 'METHOD', NULL, '["JC-2QVMCWODVF","JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045093', '外挂对抗与安全', '["反外挂"]', 'METHOD', NULL, '["JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045094', 'Linux 服务器部署', '["Linux"]', 'TOOL', NULL, '["JC-2QVMCWODVF","JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045085 游戏服务器架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045086 网络同步技术 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045087 TCP 与 UDP 编程 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045088 协议设计与序列化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045089 MySQL 数据库开发 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045090 Redis 缓存应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045091 服务器压测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045092 高可用与容灾 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045093 外挂对抗与安全 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045094 Linux 服务器部署 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏图形算法（职位码: JC-10IYUR6TOA）| 2026-11-29 | 编码区间 SK045095~SK045102 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新7+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045095', '实时渲染算法', '["渲染算法"]', 'SKILL', NULL, '["JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045096', 'PBR 光照模型', '["物理渲染"]', 'METHOD', NULL, '["JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045097', '阴影算法', '["软阴影"]', 'METHOD', NULL, '["JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045098', '抗锯齿技术', '["TAA","FXAA"]', 'METHOD', NULL, '["JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045099', '后处理特效', '["Post-Processing"]', 'METHOD', NULL, '["JC-10IYUR6TOA","JC-1901VY4II2"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045100', 'LOD 与剔除优化', '["遮挡剔除"]', 'METHOD', NULL, '["JC-10IYUR6TOA","JC-1901VY4II2"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045102', '移动端 GPU 架构', '["Tile-Based渲染"]', 'SKILL', NULL, '["JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045095 实时渲染算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045096 PBR 光照模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045097 阴影算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045098 抗锯齿技术 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045099 后处理特效 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045100 LOD 与剔除优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045102 移动端 GPU 架构 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏数值优化算法（职位码: JC-17B91WFZJ）| 2026-11-29 | 编码区间 SK045103~SK045314 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045103', '机器学习基础', '["机器学习"]', 'SKILL', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045104', '强化学习应用', '["RL训练"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045105', '平衡性自动求解', '["自动平衡算法"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045106', '蒙特卡洛仿真', '["仿真模拟"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045107', '统计与概率分析', '["概率统计"]', 'SKILL', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045108', '进化算法', '["遗传算法"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045109', '玩法数值逆向拆解', '["数值拆解"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045309', '博弈论基础', '["博弈分析"]', 'SKILL', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045310', '群体智能算法', '["粒子群优化"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED047275', '回归分析', '[]', 'METHOD', NULL, '["JC-17B91WFZJ","JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045311', '时间序列预测', '[]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045312', '运筹优化', '["线性规划"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('TOL045313', 'Matplotlib 可视化', '["数据可视化"]', 'TOOL', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045314', '分布式计算基础', '["Spark应用"]', 'SKILL', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045103 机器学习基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045104 强化学习应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045105 平衡性自动求解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045106 蒙特卡洛仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045107 统计与概率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045108 进化算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045109 玩法数值逆向拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045309 博弈论基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045310 群体智能算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047275 回归分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045311 时间序列预测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045312 运筹优化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045313 Matplotlib 可视化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045314 分布式计算基础 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏运维开发（职位码: JC-12UBP3OJLD）| 2026-11-29 | 编码区间 TOL045110~MED045319 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新13+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL045110', 'Shell 脚本', '["Shell"]', 'TOOL', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045111', 'Docker 容器', '["Docker"]', 'TOOL', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045112', 'Kubernetes 编排', '["K8s"]', 'TOOL', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045113', 'CI/CD 流水线', '["Jenkins","GitLab CI"]', 'METHOD', NULL, '["JC-12UBP3OJLD","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045114', '监控告警体系', '["Prometheus","Grafana"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045115', '云平台使用', '["公有云"]', 'TOOL', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045116', '自动化运维', '["Ansible"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045117', '故障演练', '["容灾演练"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('TOL045315', 'Nginx 配置', '["Nginx"]', 'TOOL', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045316', '备份与恢复', '["数据备份"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045317', '发布与回滚', '["回滚预案"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045318', '资源成本优化', '["降本增效"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045319', '值班与应急响应', '["OnCall"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL045110 Shell 脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045111 Docker 容器 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045112 Kubernetes 编排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045113 CI/CD 流水线 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045114 监控告警体系 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045115 云平台使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045116 自动化运维 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045117 故障演练 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045315 Nginx 配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045316 备份与恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045317 发布与回滚 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045318 资源成本优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045319 值班与应急响应 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏测试（职位码: JC-143SY8OCOL）| 2026-11-29 | 编码区间 MED047264~MED045327 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED047264', '测试用例设计', '["用例编写"]', 'METHOD', NULL, '["JC-143SY8OCOL","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED047265', '功能测试', '["黑盒测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045118', '缺陷管理', '["Bug管理","Jira"]', 'METHOD', NULL, '["JC-143SY8OCOL","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED047266', '兼容性测试', '["机型适配测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045119', '弱网测试', '["网络异常测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045120', '冒烟测试', '[]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045121', '测试报告撰写', '["质量报告"]', 'METHOD', NULL, '["JC-143SY8OCOL","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045122', '体验测试', '["玩家视角测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED047276', '测试计划制定', '["测试方案"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045320', '国际化测试', '["多语言测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045321', '支付流程测试', '["付费测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045322', '客户端更新测试', '["热更测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045323', '账号系统测试', '[]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045324', '数据兼容测试', '["存档兼容"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045325', '测试设备管理', '["机型库维护"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045326', '缺陷根因分析', '[]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045327', '版本准入测试', '["提测验收"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED047264 测试用例设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047265 功能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045118 缺陷管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047266 兼容性测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045119 弱网测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045120 冒烟测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045121 测试报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045122 体验测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047276 测试计划制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045320 国际化测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045321 支付流程测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045322 客户端更新测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045323 账号系统测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045324 数据兼容测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045325 测试设备管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045326 缺陷根因分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045327 版本准入测试 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏测试开发（职位码: JC-2PO6UR4IB）| 2026-11-29 | 编码区间 TOL045123~MED045130 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新8+复用17) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL045123', 'UI 自动化框架', '["自动化测试"]', 'TOOL', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045124', '性能测试', '["客户端性能"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045125', '帧率采集与监控', '["性能监控"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('SK045126', '测试工具开发', '["测试脚本"]', 'SKILL', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045127', '持续集成测试', '["CI测试"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045128', '崩溃分析', '["Crash分析"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045129', '外挂对抗测试', '["安全测试"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),
  ('MED045130', '灰度验证', '["灰度发布验证"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL045123 UI 自动化框架 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045124 性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045125 帧率采集与监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045126 测试工具开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045127 持续集成测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045128 崩溃分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045129 外挂对抗测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045130 灰度验证 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 角色原画设计师（职位码: JC-1XXY36261）| 2026-11-29 | 编码区间 SK045131~SK045159 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045131', '色彩理论', '["配色方法"]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045132', '构图与透视', '["绘画基础"]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('TOL045133', 'Photoshop 数字绘画', '["Photoshop","PS绘画"]', 'TOOL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045134', '审美与风格把控', '["美术鉴赏"]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045135', '资源命名与交付规范', '["美术规范"]', 'METHOD', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045136', '美术需求拆解', '[]', 'METHOD', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045137', '美术资产版本管理', '["资产库管理"]', 'METHOD', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045138', '参考素材与情绪板', '["情绪板"]', 'METHOD', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('TOL045139', 'AI 辅助美术工具', '["AIGC绘画","Stable Diffusion"]', 'TOOL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045140', '团队协作沟通', '["美术协作"]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045141', '角色概念设计', '["角色设计"]', 'SKILL', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045142', '人物解剖结构', '["人体结构"]', 'SKILL', NULL, '["JC-1XXY36261","JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045143', '角色三视图', '[]', 'METHOD', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045144', '服装与材质表现', '["服饰设计"]', 'SKILL', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045145', '风格化设计', '["风格统一"]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045146', '表情与情绪表达', '["表情设计"]', 'SKILL', NULL, '["JC-1XXY36261","JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('TOL045147', 'Procreate 板绘', '["Procreate"]', 'TOOL', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045148', '武器道具设计', '["道具设计"]', 'SKILL', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045149', '动态草图', '["动作草图"]', 'SKILL', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045159', '载具设计', '[]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045131 色彩理论 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045132 构图与透视 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045133 Photoshop 数字绘画 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045134 审美与风格把控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045135 资源命名与交付规范 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045136 美术需求拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045137 美术资产版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045138 参考素材与情绪板 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045139 AI 辅助美术工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045140 团队协作沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045141 角色概念设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045142 人物解剖结构 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045143 角色三视图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045144 服装与材质表现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045145 风格化设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045146 表情与情绪表达 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045147 Procreate 板绘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045148 武器道具设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045149 动态草图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045159 载具设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 场景原画设计师（职位码: JC-1E40YAVBMY）| 2026-11-29 | 编码区间 SK045151~MED045160 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045151', '场景概念设计', '[]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045152', '建筑元素设计', '[]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045153', '自然元素设计', '["地形植被"]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045154', '氛围图绘制', '["气氛图"]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045155', '光影氛围表达', '[]', 'SKILL', NULL, '["JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045156', '世界观视觉转化', '[]', 'METHOD', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045157', '场景平面布局', '["场景动线"]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045158', '装饰纹样绘制', '["纹样设计"]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045160', '环境叙事设计', '["场景叙事"]', 'METHOD', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045151 场景概念设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045152 建筑元素设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045153 自然元素设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045154 氛围图绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045155 光影氛围表达 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045156 世界观视觉转化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045157 场景平面布局 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045158 装饰纹样绘制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045160 环境叙事设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 3D场景设计师（职位码: JC-AQAQ916T8）| 2026-11-29 | 编码区间 TOL045150~SK045330 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新13+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL045150', ' Blender 建模', '["Blender"]', 'TOOL', NULL, '["JC-AQAQ916T8"]', 'MINED', 'SK045004', 3, 2, '[980000002]'),
  ('TOL045161', 'Maya 建模', '["Maya"]', 'TOOL', NULL, '["JC-AQAQ916T8"]', 'MINED', 'SK045004', 3, 2, '[980000003]'),
  ('TOL045162', 'ZBrush 高模雕刻', '["ZBrush"]', 'TOOL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045163', '次世代建模流程', '[]', 'METHOD', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045164', '拓扑优化', '["重拓扑"]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045165', '法线烘焙', '["贴图烘焙"]', 'METHOD', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045166', 'PBR 材质制作', '["Substance Painter"]', 'METHOD', NULL, '["JC-AQAQ916T8","JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045167', 'UV 展开', '[]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045168', '场景拼搭', '["场景组装"]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045169', '面数与贴图预算', '["资源预算"]', 'METHOD', NULL, '["JC-AQAQ916T8","JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045328', '硬表面建模', '["机械建模"]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045329', '地形雕刻', '[]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045330', '植被与地形材质', '["地形材质"]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL045162 ZBrush 高模雕刻 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045163 次世代建模流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045164 拓扑优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045165 法线烘焙 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045166 PBR 材质制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045167 UV 展开 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045168 场景拼搭 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045169 面数与贴图预算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045328 硬表面建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045329 地形雕刻 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045330 植被与地形材质 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 技术美术师（职位码: JC-1901VY4II2）| 2026-11-29 | 编码区间 SK045170~MED045177 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045170', '渲染管线配置', '[]', 'SKILL', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045171', '灯光烘焙', '["光照贴图"]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045172', 'DrawCall 优化', '[]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045173', '美术工具开发', '["DCC工具链"]', 'SKILL', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045174', '材质球调试', '[]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045175', '粒子特效优化', '[]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045176', '移动端画质分级', '["画质分级"]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045177', '图集打包与压缩', '["纹理压缩"]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045170 渲染管线配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045171 灯光烘焙 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045172 DrawCall 优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045173 美术工具开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045174 材质球调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045175 粒子特效优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045176 移动端画质分级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045177 图集打包与压缩 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏动画师（职位码: JC-2CZ26EOS7Y）| 2026-11-29 | 编码区间 SK045178~SK045334 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新13+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045178', '关键帧动画', '[]', 'SKILL', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045179', '骨骼绑定', '["Rigging"]', 'SKILL', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045180', '动捕数据处理', '["动捕清理"]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045182', '打击感调优', '["动作手感"]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('TOL045183', 'Spine 2D 动画', '["龙骨动画"]', 'TOOL', NULL, '["JC-2CZ26EOS7Y"]', 'MINED', 'SK045004', 3, 2, '[980000004]'),
  ('MED045184', '动画融合与过渡', '[]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045185', '角色动画表演', '["肢体语言"]', 'SKILL', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045186', '面部表情动画', '[]', 'SKILL', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045187', '循环动画制作', '["待机动画"]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045331', '相机运镜动画', '["运镜"]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045332', '物理动画模拟', '["布料模拟"]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045333', '动画重定向', '[]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('SK045334', '游戏内过场动画', '["Cutscene"]', 'SKILL', NULL, '["JC-2CZ26EOS7Y","JC-25BRUL7368"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045178 关键帧动画 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045179 骨骼绑定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045180 动捕数据处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045182 打击感调优 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045184 动画融合与过渡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045185 角色动画表演 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045186 面部表情动画 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045187 循环动画制作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045331 相机运镜动画 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045332 物理动画模拟 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045333 动画重定向 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045334 游戏内过场动画 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏GUI视觉设计（职位码: JC-1Y8AJBSFJ4）| 2026-11-29 | 编码区间 MED045188~SK045195 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045188', '切图与标注', '["资源切图"]', 'METHOD', NULL, '["JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045189', '九宫格与界面适配', '["分辨率适配"]', 'METHOD', NULL, '["JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045190', '主题皮肤设计', '["换装UI"]', 'SKILL', NULL, '["JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('TOL045191', 'Figma 界面工具', '["Figma","Sketch"]', 'TOOL', NULL, '["JC-1Y8AJBSFJ4","JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045192', '字体与排版', '["字体设计"]', 'SKILL', NULL, '["JC-1Y8AJBSFJ4","JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045193', 'UI 动效', '["界面动效"]', 'SKILL', NULL, '["JC-1Y8AJBSFJ4","JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045194', '浮层与弹窗规范', '[]', 'METHOD', NULL, '["JC-1Y8AJBSFJ4","JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045195', '皮肤质感绘制', '[]', 'SKILL', NULL, '["JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045188 切图与标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045189 九宫格与界面适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045190 主题皮肤设计 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045191 Figma 界面工具 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045192 字体与排版 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045193 UI 动效 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045194 浮层与弹窗规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045195 皮肤质感绘制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏交互设计（职位码: JC-2EBI8N0EWA）| 2026-11-29 | 编码区间 MED045196~MED045339 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045196', '交互原型制作', '[]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045197', '操作流程设计', '["人机交互流程"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045198', '操作反馈设计', '["反馈机制"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045199', '信息层级设计', '["信息架构"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045200', '新手引导交互', '["引导交互"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045201', '手势交互设计', '["手势操作"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045202', '战斗界面交互', '["战斗HUD"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED047267', '多端交互适配', '["跨端适配"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045203', '手柄与焦点交互', '["手柄交互"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045335', '多语言界面适配', '["界面国际化"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045336', '弹窗优先级策略', '[]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045337', '数据驱动交互优化', '["埋点驱动优化"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045338', '跨端输入适配', '["键鼠适配"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045339', '无障碍与适老化设计', '[]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045196 交互原型制作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045197 操作流程设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045198 操作反馈设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045199 信息层级设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045200 新手引导交互 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045201 手势交互设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045202 战斗界面交互 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047267 多端交互适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045203 手柄与焦点交互 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045335 多语言界面适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045336 弹窗优先级策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045337 数据驱动交互优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045338 跨端输入适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045339 无障碍与适老化设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏视频设计（职位码: JC-25BRUL7368）| 2026-11-29 | 编码区间 TOL045204~MED045213 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL045204', 'After Effects 特效合成', '["AE"]', 'TOOL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('TOL045205', 'Premiere 视频剪辑', '["Pr剪辑"]', 'TOOL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045206', '视频包装', '[]', 'SKILL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045207', 'CG 宣传片制作', '["游戏CG"]', 'SKILL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045208', 'MG 动画', '["图形动画"]', 'SKILL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045209', '买量素材视频', '["投放素材"]', 'SKILL', NULL, '["JC-25BRUL7368","JC-1LYQ4METUJ","JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045210', '竖屏短视频适配', '["短视频模板"]', 'METHOD', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045211', '实机录制', '["录屏剪辑"]', 'METHOD', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045212', '品牌视觉延展', '["KV延展"]', 'SKILL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045213', '卡点与字幕节奏', '["卡点剪辑"]', 'METHOD', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL045204 After Effects 特效合成 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045205 Premiere 视频剪辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045206 视频包装 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045207 CG 宣传片制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045208 MG 动画 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045209 买量素材视频 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045210 竖屏短视频适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045211 实机录制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045212 品牌视觉延展 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045213 卡点与字幕节奏 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 音频设计师（职位码: JC-1NKCE90XAI）| 2026-11-29 | 编码区间 SK045214~MED045345 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045214', '音效设计', '["SFX制作"]', 'SKILL', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045215', '音乐制作', '["游戏配乐"]', 'SKILL', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('TOL045216', 'FMOD 音频中间件', '["FMOD"]', 'TOOL', NULL, '["JC-1NKCE90XAI"]', 'MINED', 'SK045004', 3, 2, '[980000005]'),
  ('TOL045217', 'Wwise 音频中间件', '["Wwise"]', 'TOOL', NULL, '["JC-1NKCE90XAI"]', 'MINED', 'SK045004', 3, 2, '[980000006]'),
  ('SK045218', '音频混音', '["混音"]', 'SKILL', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045219', '环境声设计', '["氛围声"]', 'SKILL', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045220', '配音处理', '["语音处理"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('SK045222', '交互音效', '["UI音效"]', 'SKILL', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045223', '动态音乐', '["互动音乐"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),
  ('MED045340', '音频资源管理', '["音频资产"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045341', '空间音频', '["3D音效"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045342', '音频性能优化', '["音频压缩"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045343', '真机听感验证', '["实机音频验证"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045344', '配音导演协调', '["录音协调"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045345', '音乐版权合规', '["音频版权"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045214 音效设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045215 音乐制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045218 音频混音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045219 环境声设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045220 配音处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045222 交互音效 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045223 动态音乐 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045340 音频资源管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045341 空间音频 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045342 音频性能优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045343 真机听感验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045344 配音导演协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045345 音乐版权合规 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏活动运营（职位码: JC-1LYQ4METUJ）| 2026-11-29 | 编码区间 MED045224~MED045239 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045224', '用户增长方法', '["拉新留存促活"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045225', 'A/B 测试', '["AB实验"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED047268', '数据埋点设计', '["埋点方案"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('SK045226', '运营文案撰写', '["文案输出"]', 'SKILL', NULL, '["JC-1LYQ4METUJ","JC-7JFFSMZH6","JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('TOL045227', 'SQL 查询', '["SQL"]', 'TOOL', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('TOL045228', 'Excel 数据透视', '["数据透视表"]', 'TOOL', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045229', '版本发布协同', '["版本运营"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045230', '节日活动策划', '["节日活动"]', 'METHOD', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045231', '活动排期管理', '["活动日历"]', 'METHOD', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('SK045232', '运营玩法设计', '[]', 'SKILL', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045233', '奖励发放配置', '["奖励投放"]', 'METHOD', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045234', '活动效果复盘', '["活动复盘"]', 'METHOD', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('SK045235', '资源协调推进', '["跨部门资源协调"]', 'SKILL', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045236', '主播联动活动', '["直播联动"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045237', '赛事联动活动', '["电竞赛事联动"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045238', '周年庆运营', '[]', 'METHOD', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045239', '外观与皮肤运营', '["外观运营"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045224 用户增长方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045225 A/B 测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047268 数据埋点设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045226 运营文案撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045227 SQL 查询 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045228 Excel 数据透视 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045229 版本发布协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045230 节日活动策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045231 活动排期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045232 运营玩法设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045233 奖励发放配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045234 活动效果复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045235 资源协调推进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045236 主播联动活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045237 赛事联动活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045238 周年庆运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045239 外观与皮肤运营 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏商业化运营（职位码: JC-2A4KNOHUBD）| 2026-11-29 | 编码区间 MED045240~MED045284 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新11+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045240', '付费点设计', '["付费设计"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045241', '首充月卡设计', '[]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045242', '卡池概率设计', '["抽卡设计"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045243', '商城运营', '["内购商城"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED047269', '定价策略', '["价格带设计"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045244', '付费转化分析', '["付费率分析"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045245', 'ARPU 与 LTV 分析', '["ARPPU"]', 'METHOD', NULL, '["JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('SK045246', '大R用户运营', '["大R维护"]', 'SKILL', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045247', '战令与订阅设计', '["通行证设计"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045248', '折扣与返利活动', '[]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045284', '玩家画像构建', '["用户画像"]', 'METHOD', NULL, '["JC-1OWZIPSNMN","JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045006', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045240 付费点设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045241 首充月卡设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045242 卡池概率设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045243 商城运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047269 定价策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045244 付费转化分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045245 ARPU 与 LTV 分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045246 大R用户运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045247 战令与订阅设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045248 折扣与返利活动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045284 玩家画像构建 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏发行运营（职位码: JC-7JFFSMZH6）| 2026-11-29 | 编码区间 SK045249~MED045257 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045249', '海外发行', '["出海发行"]', 'SKILL', NULL, '["JC-7JFFSMZH6","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED047270', '应用商店优化', '["ASO"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045250', '渠道包管理', '["渠道对接"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045251', '本地化运营', '[]', 'METHOD', NULL, '["JC-7JFFSMZH6","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045252', '预约与预热运营', '["预约转化"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045253', '上线节奏规划', '["上线排期"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045254', '买量协同', '["投放协同"]', 'METHOD', NULL, '["JC-7JFFSMZH6","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045255', '评分与口碑管理', '["口碑维护"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045256', '合规申报', '["版号合规"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045257', '公关传播', '["媒体公关"]', 'METHOD', NULL, '["JC-7JFFSMZH6","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045249 海外发行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047270 应用商店优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045250 渠道包管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045251 本地化运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045252 预约与预热运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045253 上线节奏规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045254 买量协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045255 评分与口碑管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045256 合规申报 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045257 公关传播 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏短剧新媒体运营（职位码: JC-2N2NZJSZOW）| 2026-11-29 | 编码区间 SK045258~MED045267 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045258', '短剧剧本策划', '["短剧脚本"]', 'SKILL', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045259', '内容排期规划', '["内容日历"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045260', '短视频账号运营', '["抖音号运营"]', 'METHOD', NULL, '["JC-2N2NZJSZOW","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045261', '直播切片二创', '["切片分发"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045262', '挂载转化设计', '["导流组件"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045263', '达人合作分发', '["达人分发"]', 'METHOD', NULL, '["JC-2N2NZJSZOW","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045264', '热点捕捉借势', '["热点运营"]', 'METHOD', NULL, '["JC-2N2NZJSZOW","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045265', '评论区运营', '["评论维护"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045266', '转化链路设计', '["导流链路"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045267', '短剧数据复盘', '["内容数据复盘"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045258 短剧剧本策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045259 内容排期规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045260 短视频账号运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045261 直播切片二创 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045262 挂载转化设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045263 达人合作分发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045264 热点捕捉借势 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045265 评论区运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045266 转化链路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045267 短剧数据复盘 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏海外市场营销（职位码: JC-1BJ7BKPR1X）| 2026-11-29 | 编码区间 SK045268~MED045286 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 29条(新11+复用18) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045268', '海外社媒运营', '["社媒平台运营"]', 'SKILL', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045269', '网红营销', '["KOL合作"]', 'METHOD', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045270', '游戏展会推广', '["线下展会"]', 'METHOD', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('SK045271', '营销文案本地化', '["本地化文案"]', 'SKILL', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045272', '投放素材需求管理', '["素材需求"]', 'METHOD', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045273', '海外主播合作', '["主播合作"]', 'METHOD', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('SK045274', '海外社区运营', '[]', 'SKILL', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045275', '海外市场调研', '[]', 'METHOD', NULL, '["JC-1BJ7BKPR1X","JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045276', '商店页素材策划', '["商店素材"]', 'METHOD', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('SK045277', '跨文化沟通', '[]', 'SKILL', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),
  ('MED045286', '海外用户调研', '["全球调研"]', 'METHOD', NULL, '["JC-1OWZIPSNMN","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045268 海外社媒运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045269 网红营销 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045270 游戏展会推广 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045271 营销文案本地化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045272 投放素材需求管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045273 海外主播合作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045274 海外社区运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045275 海外市场调研 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045276 商店页素材策划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045277 跨文化沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045286 海外用户调研 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏用户研究（职位码: JC-1OWZIPSNMN）| 2026-11-29 | 编码区间 SK045278~MED045285 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新10+复用13) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045278', '电竞产业认知', '["电竞行业理解"]', 'SKILL', NULL, '["JC-1OWZIPSNMN","JC-1JO4CLXJZ9","JC-2HZDUU4JEL"]', 'MINED', 'SK045006', 3, 2, '[980000007]'),
  ('SK045279', '赛事体系认知', '["赛制基础"]', 'SKILL', NULL, '["JC-1OWZIPSNMN","JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('SK045280', '直播平台运营基础', '["直播运营基础"]', 'SKILL', NULL, '["JC-1OWZIPSNMN","JC-1JO4CLXJZ9","JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045281', '弹幕与互动管理', '["直播互动管理"]', 'METHOD', NULL, '["JC-1OWZIPSNMN","JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045282', '客服工单管理', '["工单系统"]', 'METHOD', NULL, '["JC-1OWZIPSNMN","JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045283', '舆情监控处理', '["舆情处理"]', 'METHOD', NULL, '["JC-1OWZIPSNMN","JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED047271', '问卷设计', '["问卷调研"]', 'METHOD', NULL, '["JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED047272', '深度访谈', '["用户访谈"]', 'METHOD', NULL, '["JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED047273', '焦点小组', '["焦点小组讨论"]', 'METHOD', NULL, '["JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045285', '调研项目管理', '["研究排期"]', 'METHOD', NULL, '["JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045006', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045279 赛事体系认知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045280 直播平台运营基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045281 弹幕与互动管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045282 客服工单管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045283 舆情监控处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047271 问卷设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047272 深度访谈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047273 焦点小组 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045285 调研项目管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 赛事运营经理（职位码: JC-1JO4CLXJZ9）| 2026-11-29 | 编码区间 MED045287~MED045349 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新16+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045287', '赛事方案策划', '["赛事策划"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045288', '赛程编排', '["赛程设计"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045289', '赛事直播执行', '["直播执行"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045290', '选手管理与接待', '["选手管理"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045291', '赞助权益执行', '["赞助执行"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045292', '线下赛事运营', '["场馆运营"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045293', '线上赛事运营', '[]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045294', '赛事数据统计', '[]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045295', '转播协作', '["导播协作"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045296', '赛事商业化', '["赛事招商"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045297', '赛事版权管理', '[]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045298', '比赛监督与合规', '["反假赛管理"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045346', '赛事宣传物料', '["赛事物料"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045347', '赛事票务运营', '[]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045348', '选手注册与转会', '[]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045349', '赛事应急预案', '["现场应急"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045287 赛事方案策划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045288 赛程编排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045289 赛事直播执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045290 选手管理与接待 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045291 赞助权益执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045292 线下赛事运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045293 线上赛事运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045294 赛事数据统计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045295 转播协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045296 赛事商业化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045297 赛事版权管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045298 比赛监督与合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045346 赛事宣传物料 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045347 赛事票务运营 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045348 选手注册与转会 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045349 赛事应急预案 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏客服主管（职位码: JC-2HZDUU4JEL）| 2026-11-29 | 编码区间 SK045299~MED045353 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新15+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045299', '客服团队管理', '["团队排班"]', 'SKILL', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045300', '客服话术管理', '["话术库"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045301', '工单流转规则', '[]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045302', '玩家情绪安抚', '["危机安抚"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045303', '举报与外挂处理', '["举报处理"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED047274', '客服质检', '["质检评分"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045304', 'FAQ 知识库维护', '["知识库维护"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045305', '多渠道客服', '["在线客服"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045306', 'VIP 玩家服务', '[]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045307', '服务流程优化', '["SLA管理"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045308', '智能客服配置', '["客服机器人"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),
  ('MED045350', '客服培训体系', '["新人带教"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045351', '客服绩效考核', '[]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045352', '多语言客服', '["外语客服"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),
  ('MED045353', '客服满意度调研', '["满意度分析"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045299 客服团队管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045300 客服话术管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045301 工单流转规则 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045302 玩家情绪安抚 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045303 举报与外挂处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED047274 客服质检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045304 FAQ 知识库维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045305 多渠道客服 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045306 VIP 玩家服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045307 服务流程优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045308 智能客服配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045350 客服培训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045351 客服绩效考核 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045352 多语言客服 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045353 客服满意度调研 | LLM_GEN 待人工补充来源
-- kb_skill 技能词表批量数据，由词表构建 Agent 追加

SET NAMES utf8mb4;

-- =============================================================

-- 行业 BOSS-008 游戏 技能树 | 2026-11-29 | N3 按职位驱动抽取

-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接

-- job_families_json=04职位码数组 | 号段 SK045001~SK060000 

-- =============================================================

-- BATCH: 行业 BOSS-008 游戏 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK045001 | 来源清单 | 覆盖: 行业根+5个职位域节点 | 缺口: 无

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045001', '游戏行业技能域', '[]', 'SKILL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', NULL, 1, 2, NULL),

  ('SK045002', '游戏策划技能域', '[]', 'SKILL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045001', 2, 2, NULL),

  ('SK045003', '游戏研发与质量技能域', '[]', 'SKILL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045001', 2, 2, NULL),

  ('SK045004', '游戏美术与音频技能域', '[]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045001', 2, 2, NULL),

  ('SK045005', '游戏运营与发行技能域', '[]', 'SKILL', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045001', 2, 2, NULL),

  ('SK045006', '电竞与用户服务技能域', '[]', 'SKILL', NULL, '["JC-1OWZIPSNMN","JC-1JO4CLXJZ9","JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045001', 2, 2, NULL);

COMMIT;

-- [REVIEW] SK045001 游戏行业技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045002 游戏策划技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045003 游戏研发与质量技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045004 游戏美术与音频技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045005 游戏运营与发行技能域 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045006 电竞与用户服务技能域 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏系统策划（职位码: JC-18389NEEPC）| 2026-11-29 | 编码区间 SK045007~MED045024 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045007', '游戏系统设计', '["系统玩法设计"]', 'SKILL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045008', '玩法原型验证', '["玩法原型"]', 'SKILL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045009', '策划需求文档撰写', '["策划案","PRD撰写"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('TOL045010', 'Axure 原型工具', '["Axure RP"]', 'TOOL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045011', '流程图绘制', '["流程建模"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('TOL045012', '思维导图工具', '["XMind","脑图"]', 'TOOL', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045013', '用户调研方法', '["玩家访谈","问卷调研"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045014', '游戏数据分析基础', '["数据敏感度"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED047261', '版本迭代管理', '["版本规划"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045015', '游戏体验拆解', '["游戏拆解报告"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045016', '配置表设计与校验', '["配置表"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-JI20GX19E","JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045018', '养成系统设计', '["成长线设计"]', 'SKILL', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045019', '任务系统设计', '["任务链设计"]', 'SKILL', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045020', '背包与物品系统设计', '["物品系统"]', 'SKILL', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045021', '社交系统设计', '["公会系统","好友系统"]', 'SKILL', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045022', '战斗规则设计', '["战斗系统规则"]', 'SKILL', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045023', '界面需求转化', '["UI需求文档"]', 'METHOD', NULL, '["JC-18389NEEPC","JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045024', '系统白皮书撰写', '["系统设计文档"]', 'METHOD', NULL, '["JC-18389NEEPC"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045007 游戏系统设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045008 玩法原型验证 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045009 策划需求文档撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045010 Axure 原型工具 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045011 流程图绘制 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045012 思维导图工具 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045013 用户调研方法 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045014 游戏数据分析基础 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047261 版本迭代管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045015 游戏体验拆解 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045016 配置表设计与校验 | LLM_GEN 待人工补充来源

-- [REVIEW] EXP045017 项目实战经验 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045018 养成系统设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045019 任务系统设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045020 背包与物品系统设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045021 社交系统设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045022 战斗规则设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045023 界面需求转化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045024 系统白皮书撰写 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 休闲游戏策划（职位码: JC-1JW9W7B212）| 2026-11-29 | 编码区间 SK045025~MED045030 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新6+复用14) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045025', '休闲玩法设计', '["超休闲玩法"]', 'SKILL', NULL, '["JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045026', '广告点位设计', '["激励视频点位"]', 'METHOD', NULL, '["JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045027', '内购点设计', '["内购设计"]', 'METHOD', NULL, '["JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045028', '玩法融合设计', '["玩法混搭"]', 'SKILL', NULL, '["JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045029', '难度曲线设计', '["难度曲线"]', 'METHOD', NULL, '["JC-1JW9W7B212","JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045030', '短周期版本迭代', '["小步快跑迭代"]', 'METHOD', NULL, '["JC-1JW9W7B212"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045025 休闲玩法设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045026 广告点位设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045027 内购点设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045028 玩法融合设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045029 难度曲线设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045030 短周期版本迭代 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 数值策划（职位码: JC-JI20GX19E）| 2026-11-29 | 编码区间 MED045031~TOL045040 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED045031', '数值模型搭建', '[]', 'METHOD', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('TOL045032', 'Excel 数值建模', '["Excel函数","数值表格"]', 'TOOL', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045033', '战斗数值公式设计', '["伤害公式"]', 'METHOD', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045034', '经济系统数值设计', '["经济体系"]', 'METHOD', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045035', '养成线数值规划', '["养成数值"]', 'METHOD', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045036', '概率与随机设计', '["概率模型"]', 'METHOD', NULL, '["JC-JI20GX19E","JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045037', '付费深度设计', '["付费曲线"]', 'METHOD', NULL, '["JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045038', '数值模拟验证', '["数值仿真"]', 'METHOD', NULL, '["JC-JI20GX19E","JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045039', '数值平衡调优', '["数值调平"]', 'METHOD', NULL, '["JC-JI20GX19E","JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('TOL045040', 'Python 辅助脚本', '["Python"]', 'TOOL', NULL, '["JC-JI20GX19E","JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] MED045031 数值模型搭建 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045032 Excel 数值建模 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045033 战斗数值公式设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045034 经济系统数值设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045035 养成线数值规划 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045036 概率与随机设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045037 付费深度设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045038 数值模拟验证 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045039 数值平衡调优 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045040 Python 辅助脚本 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 关卡策划（职位码: JC-2RQWS47XSG）| 2026-11-29 | 编码区间 MED045041~TOL045047 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新8+复用15) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED045041', '关卡流程设计', '["关卡结构"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045042', '关卡白盒搭建', '["白盒关卡"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045043', '关卡节奏设计', '["节奏控制"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED047262', '新手引导设计', '["引导流程"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045044', '怪物与AI配置', '["怪物配置"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045045', '触发器与脚本事件', '["关卡脚本事件"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045046', '关卡验收测试', '["关卡走查"]', 'METHOD', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('TOL045047', '地图编辑器使用', '["编辑器关卡制作"]', 'TOOL', NULL, '["JC-2RQWS47XSG"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] MED045041 关卡流程设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045042 关卡白盒搭建 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045043 关卡节奏设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047262 新手引导设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045044 怪物与AI配置 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045045 触发器与脚本事件 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045046 关卡验收测试 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045047 地图编辑器使用 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏客户端开发（职位码: JC-2OPI0R0YPL）| 2026-11-29 | 编码区间 TOL045048~MED045221 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 24条(新23+复用1) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('TOL045048', 'C++ 编程', '["C++开发"]', 'TOOL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045049', 'C# 编程', '["C#开发"]', 'TOOL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045050', 'Lua 脚本', '["Lua"]', 'TOOL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045051', 'Git 版本管理', '["Git","版本控制"]', 'TOOL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045052', '数据结构与算法', '["算法基础"]', 'SKILL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045053', '多线程编程', '["并发编程"]', 'SKILL', NULL, '["JC-2OPI0R0YPL","JC-27KQPUW59Y","JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED047263', '代码评审', '["Code Review"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045054', '性能分析方法', '["性能调优"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045055', '调试与问题定位', '["Debug"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045056', '研发流程协作', '["敏捷开发协作"]', 'SKILL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045057', 'Unity 引擎开发', '["Unity3D"]', 'TOOL', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('TOL045058', 'UGUI 界面开发', '["Unity UI"]', 'TOOL', NULL, '["JC-2OPI0R0YPL"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('TOL045059', 'Unity 动画系统', '["Animator"]', 'TOOL', NULL, '["JC-2OPI0R0YPL"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('TOL045060', 'Unity 物理系统', '[]', 'TOOL', NULL, '["JC-2OPI0R0YPL"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('SK045061', '特效系统接入', '["粒子特效接入"]', 'SKILL', NULL, '["JC-2OPI0R0YPL","JC-1901VY4II2"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045062', 'AssetBundle 资源管理', '["资源包管理"]', 'TOOL', NULL, '["JC-2OPI0R0YPL"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('MED045063', '帧率优化', '["渲染优化"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045064', '热更新方案', '["HybridCLR","xLua热更"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045065', '移动端适配', '["安卓iOS适配"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045066', '操作手感调优', '["输入手感"]', 'METHOD', NULL, '["JC-2OPI0R0YPL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045067', '内存优化', '["内存管理优化"]', 'METHOD', NULL, '["JC-2OPI0R0YPL","JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045181', '动画状态机', '[]', 'METHOD', NULL, '["JC-2CZ26EOS7Y","JC-2OPI0R0YPL"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045221', '音频功能集成', '["音频集成"]', 'METHOD', NULL, '["JC-1NKCE90XAI","JC-2OPI0R0YPL"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);

COMMIT;

-- [REVIEW] TOL045048 C++ 编程 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045049 C# 编程 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045050 Lua 脚本 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045051 Git 版本管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045052 数据结构与算法 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045053 多线程编程 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047263 代码评审 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045054 性能分析方法 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045055 调试与问题定位 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045056 研发流程协作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045061 特效系统接入 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045063 帧率优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045064 热更新方案 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045065 移动端适配 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045066 操作手感调优 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045067 内存优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045181 动画状态机 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045221 音频功能集成 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 Unity引擎开发（职位码: JC-2G9TPP97D3）| 2026-11-29 | 编码区间 TOL045068~MED045101 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新10+复用15) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('TOL045068', 'SRP 渲染管线', '["URP"]', 'TOOL', NULL, '["JC-2G9TPP97D3","JC-10IYUR6TOA","JC-1901VY4II2"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('TOL045069', 'Shader 编写', '["HLSL","ShaderLab"]', 'TOOL', NULL, '["JC-2G9TPP97D3","JC-10IYUR6TOA","JC-1901VY4II2"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045070', '图形接口编程', '["OpenGL","Metal","Vulkan"]', 'TOOL', NULL, '["JC-2G9TPP97D3","JC-27KQPUW59Y","JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045071', '编辑器扩展开发', '["Editor扩展"]', 'TOOL', NULL, '["JC-2G9TPP97D3"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('TOL045072', 'DOTS 与 ECS', '["ECS架构"]', 'TOOL', NULL, '["JC-2G9TPP97D3","JC-27KQPUW59Y"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('TOL045073', 'Addressables 资源管线', '[]', 'TOOL', NULL, '["JC-2G9TPP97D3"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('TOL045074', 'IL2CPP 打包与裁剪', '[]', 'TOOL', NULL, '["JC-2G9TPP97D3"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('SK045075', '平台原生桥接', '["iOS安卓桥接"]', 'SKILL', NULL, '["JC-2G9TPP97D3"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045076', 'Unity Profiler 剖析', '[]', 'TOOL', NULL, '["JC-2G9TPP97D3","JC-2PO6UR4IB"]', 'MINED', 'SK045003', 3, 2, '[980000001]'),

  ('MED045101', 'GPU 优化', '["Shader优化"]', 'METHOD', NULL, '["JC-10IYUR6TOA","JC-2G9TPP97D3"]', 'LLM_GEN', 'SK045003', 3, 2, NULL);

COMMIT;

-- [REVIEW] TOL045069 Shader 编写 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045070 图形接口编程 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045075 平台原生桥接 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045101 GPU 优化 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏引擎开发（职位码: JC-27KQPUW59Y）| 2026-11-29 | 编码区间 SK045077~MED045084 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045077', '引擎架构设计', '[]', 'SKILL', NULL, '["JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045078', '渲染管线开发', '["实时渲染管线"]', 'SKILL', NULL, '["JC-27KQPUW59Y","JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045079', '跨平台编译构建', '["CMake"]', 'TOOL', NULL, '["JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045080', '线性代数与图形数学', '["线性代数"]', 'SKILL', NULL, '["JC-27KQPUW59Y","JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045081', '计算机图形学', '[]', 'SKILL', NULL, '["JC-27KQPUW59Y","JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045082', '模块化引擎架构', '["组件化架构"]', 'METHOD', NULL, '["JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045083', '引擎工具链开发', '["引擎工具"]', 'SKILL', NULL, '["JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045084', '平台抽象层设计', '["HAL设计"]', 'METHOD', NULL, '["JC-27KQPUW59Y"]', 'LLM_GEN', 'SK045003', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045077 引擎架构设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045078 渲染管线开发 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045079 跨平台编译构建 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045080 线性代数与图形数学 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045081 计算机图形学 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045082 模块化引擎架构 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045083 引擎工具链开发 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045084 平台抽象层设计 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏服务器开发（职位码: JC-2QVMCWODVF）| 2026-11-29 | 编码区间 SK045085~TOL045094 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045085', '游戏服务器架构', '["分布式游戏架构"]', 'SKILL', NULL, '["JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045086', '网络同步技术', '["帧同步","状态同步"]', 'SKILL', NULL, '["JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045087', 'TCP 与 UDP 编程', '["Socket编程"]', 'SKILL', NULL, '["JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045088', '协议设计与序列化', '["Protobuf"]', 'TOOL', NULL, '["JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045089', 'MySQL 数据库开发', '["MySQL"]', 'TOOL', NULL, '["JC-2QVMCWODVF","JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045090', 'Redis 缓存应用', '["Redis"]', 'TOOL', NULL, '["JC-2QVMCWODVF","JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045091', '服务器压测', '["压力测试"]', 'METHOD', NULL, '["JC-2QVMCWODVF","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045092', '高可用与容灾', '["负载均衡"]', 'METHOD', NULL, '["JC-2QVMCWODVF","JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045093', '外挂对抗与安全', '["反外挂"]', 'METHOD', NULL, '["JC-2QVMCWODVF"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045094', 'Linux 服务器部署', '["Linux"]', 'TOOL', NULL, '["JC-2QVMCWODVF","JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045085 游戏服务器架构 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045086 网络同步技术 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045087 TCP 与 UDP 编程 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045088 协议设计与序列化 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045089 MySQL 数据库开发 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045090 Redis 缓存应用 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045091 服务器压测 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045092 高可用与容灾 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045093 外挂对抗与安全 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045094 Linux 服务器部署 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏图形算法（职位码: JC-10IYUR6TOA）| 2026-11-29 | 编码区间 SK045095~SK045102 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新7+复用15) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045095', '实时渲染算法', '["渲染算法"]', 'SKILL', NULL, '["JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045096', 'PBR 光照模型', '["物理渲染"]', 'METHOD', NULL, '["JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045097', '阴影算法', '["软阴影"]', 'METHOD', NULL, '["JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045098', '抗锯齿技术', '["TAA","FXAA"]', 'METHOD', NULL, '["JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045099', '后处理特效', '["Post-Processing"]', 'METHOD', NULL, '["JC-10IYUR6TOA","JC-1901VY4II2"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045100', 'LOD 与剔除优化', '["遮挡剔除"]', 'METHOD', NULL, '["JC-10IYUR6TOA","JC-1901VY4II2"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045102', '移动端 GPU 架构', '["Tile-Based渲染"]', 'SKILL', NULL, '["JC-10IYUR6TOA"]', 'LLM_GEN', 'SK045003', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045095 实时渲染算法 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045096 PBR 光照模型 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045097 阴影算法 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045098 抗锯齿技术 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045099 后处理特效 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045100 LOD 与剔除优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045102 移动端 GPU 架构 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏数值优化算法（职位码: JC-17B91WFZJ）| 2026-11-29 | 编码区间 SK045103~SK045314 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045103', '机器学习基础', '["机器学习"]', 'SKILL', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045104', '强化学习应用', '["RL训练"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045105', '平衡性自动求解', '["自动平衡算法"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045106', '蒙特卡洛仿真', '["仿真模拟"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045107', '统计与概率分析', '["概率统计"]', 'SKILL', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045108', '进化算法', '["遗传算法"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045109', '玩法数值逆向拆解', '["数值拆解"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045309', '博弈论基础', '["博弈分析"]', 'SKILL', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045310', '群体智能算法', '["粒子群优化"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED047275', '回归分析', '[]', 'METHOD', NULL, '["JC-17B91WFZJ","JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045311', '时间序列预测', '[]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045312', '运筹优化', '["线性规划"]', 'METHOD', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('TOL045313', 'Matplotlib 可视化', '["数据可视化"]', 'TOOL', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045314', '分布式计算基础', '["Spark应用"]', 'SKILL', NULL, '["JC-17B91WFZJ"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045103 机器学习基础 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045104 强化学习应用 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045105 平衡性自动求解 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045106 蒙特卡洛仿真 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045107 统计与概率分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045108 进化算法 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045109 玩法数值逆向拆解 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045309 博弈论基础 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045310 群体智能算法 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047275 回归分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045311 时间序列预测 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045312 运筹优化 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045313 Matplotlib 可视化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045314 分布式计算基础 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏运维开发（职位码: JC-12UBP3OJLD）| 2026-11-29 | 编码区间 TOL045110~MED045319 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新13+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('TOL045110', 'Shell 脚本', '["Shell"]', 'TOOL', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045111', 'Docker 容器', '["Docker"]', 'TOOL', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045112', 'Kubernetes 编排', '["K8s"]', 'TOOL', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045113', 'CI/CD 流水线', '["Jenkins","GitLab CI"]', 'METHOD', NULL, '["JC-12UBP3OJLD","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045114', '监控告警体系', '["Prometheus","Grafana"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045115', '云平台使用', '["公有云"]', 'TOOL', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045116', '自动化运维', '["Ansible"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045117', '故障演练', '["容灾演练"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('TOL045315', 'Nginx 配置', '["Nginx"]', 'TOOL', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045316', '备份与恢复', '["数据备份"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045317', '发布与回滚', '["回滚预案"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045318', '资源成本优化', '["降本增效"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045319', '值班与应急响应', '["OnCall"]', 'METHOD', NULL, '["JC-12UBP3OJLD"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] TOL045110 Shell 脚本 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045111 Docker 容器 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045112 Kubernetes 编排 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045113 CI/CD 流水线 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045114 监控告警体系 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045115 云平台使用 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045116 自动化运维 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045117 故障演练 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045315 Nginx 配置 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045316 备份与恢复 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045317 发布与回滚 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045318 资源成本优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045319 值班与应急响应 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏测试（职位码: JC-143SY8OCOL）| 2026-11-29 | 编码区间 MED047264~MED045327 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED047264', '测试用例设计', '["用例编写"]', 'METHOD', NULL, '["JC-143SY8OCOL","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED047265', '功能测试', '["黑盒测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045118', '缺陷管理', '["Bug管理","Jira"]', 'METHOD', NULL, '["JC-143SY8OCOL","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED047266', '兼容性测试', '["机型适配测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045119', '弱网测试', '["网络异常测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045120', '冒烟测试', '[]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045121', '测试报告撰写', '["质量报告"]', 'METHOD', NULL, '["JC-143SY8OCOL","JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045122', '体验测试', '["玩家视角测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED047276', '测试计划制定', '["测试方案"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045320', '国际化测试', '["多语言测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045321', '支付流程测试', '["付费测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045322', '客户端更新测试', '["热更测试"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045323', '账号系统测试', '[]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045324', '数据兼容测试', '["存档兼容"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045325', '测试设备管理', '["机型库维护"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045326', '缺陷根因分析', '[]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045327', '版本准入测试', '["提测验收"]', 'METHOD', NULL, '["JC-143SY8OCOL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] MED047264 测试用例设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047265 功能测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045118 缺陷管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047266 兼容性测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045119 弱网测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045120 冒烟测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045121 测试报告撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045122 体验测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047276 测试计划制定 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045320 国际化测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045321 支付流程测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045322 客户端更新测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045323 账号系统测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045324 数据兼容测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045325 测试设备管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045326 缺陷根因分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045327 版本准入测试 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏测试开发（职位码: JC-2PO6UR4IB）| 2026-11-29 | 编码区间 TOL045123~MED045130 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 25条(新8+复用17) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('TOL045123', 'UI 自动化框架', '["自动化测试"]', 'TOOL', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045124', '性能测试', '["客户端性能"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045125', '帧率采集与监控', '["性能监控"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('SK045126', '测试工具开发', '["测试脚本"]', 'SKILL', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045127', '持续集成测试', '["CI测试"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045128', '崩溃分析', '["Crash分析"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045129', '外挂对抗测试', '["安全测试"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL),

  ('MED045130', '灰度验证', '["灰度发布验证"]', 'METHOD', NULL, '["JC-2PO6UR4IB"]', 'LLM_GEN', 'SK045003', 3, 2, NULL);

COMMIT;

-- [REVIEW] TOL045123 UI 自动化框架 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045124 性能测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045125 帧率采集与监控 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045126 测试工具开发 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045127 持续集成测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045128 崩溃分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045129 外挂对抗测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045130 灰度验证 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 角色原画设计师（职位码: JC-1XXY36261）| 2026-11-29 | 编码区间 SK045131~SK045159 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新20+复用0) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045131', '色彩理论', '["配色方法"]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045132', '构图与透视', '["绘画基础"]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('TOL045133', 'Photoshop 数字绘画', '["Photoshop","PS绘画"]', 'TOOL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045134', '审美与风格把控', '["美术鉴赏"]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045135', '资源命名与交付规范', '["美术规范"]', 'METHOD', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045136', '美术需求拆解', '[]', 'METHOD', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045137', '美术资产版本管理', '["资产库管理"]', 'METHOD', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045138', '参考素材与情绪板', '["情绪板"]', 'METHOD', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('TOL045139', 'AI 辅助美术工具', '["AIGC绘画","Stable Diffusion"]', 'TOOL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045140', '团队协作沟通', '["美术协作"]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045141', '角色概念设计', '["角色设计"]', 'SKILL', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045142', '人物解剖结构', '["人体结构"]', 'SKILL', NULL, '["JC-1XXY36261","JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045143', '角色三视图', '[]', 'METHOD', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045144', '服装与材质表现', '["服饰设计"]', 'SKILL', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045145', '风格化设计', '["风格统一"]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045146', '表情与情绪表达', '["表情设计"]', 'SKILL', NULL, '["JC-1XXY36261","JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('TOL045147', 'Procreate 板绘', '["Procreate"]', 'TOOL', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045148', '武器道具设计', '["道具设计"]', 'SKILL', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045149', '动态草图', '["动作草图"]', 'SKILL', NULL, '["JC-1XXY36261"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045159', '载具设计', '[]', 'SKILL', NULL, '["JC-1XXY36261","JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045131 色彩理论 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045132 构图与透视 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045133 Photoshop 数字绘画 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045134 审美与风格把控 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045135 资源命名与交付规范 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045136 美术需求拆解 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045137 美术资产版本管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045138 参考素材与情绪板 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045139 AI 辅助美术工具 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045140 团队协作沟通 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045141 角色概念设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045142 人物解剖结构 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045143 角色三视图 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045144 服装与材质表现 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045145 风格化设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045146 表情与情绪表达 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045147 Procreate 板绘 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045148 武器道具设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045149 动态草图 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045159 载具设计 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 场景原画设计师（职位码: JC-1E40YAVBMY）| 2026-11-29 | 编码区间 SK045151~MED045160 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045151', '场景概念设计', '[]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045152', '建筑元素设计', '[]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045153', '自然元素设计', '["地形植被"]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045154', '氛围图绘制', '["气氛图"]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045155', '光影氛围表达', '[]', 'SKILL', NULL, '["JC-1E40YAVBMY","JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045156', '世界观视觉转化', '[]', 'METHOD', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045157', '场景平面布局', '["场景动线"]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045158', '装饰纹样绘制', '["纹样设计"]', 'SKILL', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045160', '环境叙事设计', '["场景叙事"]', 'METHOD', NULL, '["JC-1E40YAVBMY"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045151 场景概念设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045152 建筑元素设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045153 自然元素设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045154 氛围图绘制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045155 光影氛围表达 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045156 世界观视觉转化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045157 场景平面布局 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045158 装饰纹样绘制 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045160 环境叙事设计 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 3D场景设计师（职位码: JC-AQAQ916T8）| 2026-11-29 | 编码区间 TOL045150~SK045330 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新13+复用9) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('TOL045150', ' Blender 建模', '["Blender"]', 'TOOL', NULL, '["JC-AQAQ916T8"]', 'MINED', 'SK045004', 3, 2, '[980000002]'),

  ('TOL045161', 'Maya 建模', '["Maya"]', 'TOOL', NULL, '["JC-AQAQ916T8"]', 'MINED', 'SK045004', 3, 2, '[980000003]'),

  ('TOL045162', 'ZBrush 高模雕刻', '["ZBrush"]', 'TOOL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045163', '次世代建模流程', '[]', 'METHOD', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045164', '拓扑优化', '["重拓扑"]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045165', '法线烘焙', '["贴图烘焙"]', 'METHOD', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045166', 'PBR 材质制作', '["Substance Painter"]', 'METHOD', NULL, '["JC-AQAQ916T8","JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045167', 'UV 展开', '[]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045168', '场景拼搭', '["场景组装"]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045169', '面数与贴图预算', '["资源预算"]', 'METHOD', NULL, '["JC-AQAQ916T8","JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045328', '硬表面建模', '["机械建模"]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045329', '地形雕刻', '[]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045330', '植被与地形材质', '["地形材质"]', 'SKILL', NULL, '["JC-AQAQ916T8"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] TOL045162 ZBrush 高模雕刻 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045163 次世代建模流程 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045164 拓扑优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045165 法线烘焙 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045166 PBR 材质制作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045167 UV 展开 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045168 场景拼搭 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045169 面数与贴图预算 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045328 硬表面建模 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045329 地形雕刻 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045330 植被与地形材质 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 技术美术师（职位码: JC-1901VY4II2）| 2026-11-29 | 编码区间 SK045170~MED045177 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新8+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045170', '渲染管线配置', '[]', 'SKILL', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045171', '灯光烘焙', '["光照贴图"]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045172', 'DrawCall 优化', '[]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045173', '美术工具开发', '["DCC工具链"]', 'SKILL', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045174', '材质球调试', '[]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045175', '粒子特效优化', '[]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045176', '移动端画质分级', '["画质分级"]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045177', '图集打包与压缩', '["纹理压缩"]', 'METHOD', NULL, '["JC-1901VY4II2"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045170 渲染管线配置 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045171 灯光烘焙 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045172 DrawCall 优化 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045173 美术工具开发 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045174 材质球调试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045175 粒子特效优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045176 移动端画质分级 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045177 图集打包与压缩 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏动画师（职位码: JC-2CZ26EOS7Y）| 2026-11-29 | 编码区间 SK045178~SK045334 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新13+复用9) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045178', '关键帧动画', '[]', 'SKILL', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045179', '骨骼绑定', '["Rigging"]', 'SKILL', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045180', '动捕数据处理', '["动捕清理"]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045182', '打击感调优', '["动作手感"]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('TOL045183', 'Spine 2D 动画', '["龙骨动画"]', 'TOOL', NULL, '["JC-2CZ26EOS7Y"]', 'MINED', 'SK045004', 3, 2, '[980000004]'),

  ('MED045184', '动画融合与过渡', '[]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045185', '角色动画表演', '["肢体语言"]', 'SKILL', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045186', '面部表情动画', '[]', 'SKILL', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045187', '循环动画制作', '["待机动画"]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045331', '相机运镜动画', '["运镜"]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045332', '物理动画模拟', '["布料模拟"]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045333', '动画重定向', '[]', 'METHOD', NULL, '["JC-2CZ26EOS7Y"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('SK045334', '游戏内过场动画', '["Cutscene"]', 'SKILL', NULL, '["JC-2CZ26EOS7Y","JC-25BRUL7368"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045178 关键帧动画 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045179 骨骼绑定 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045180 动捕数据处理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045182 打击感调优 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045184 动画融合与过渡 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045185 角色动画表演 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045186 面部表情动画 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045187 循环动画制作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045331 相机运镜动画 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045332 物理动画模拟 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045333 动画重定向 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045334 游戏内过场动画 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏GUI视觉设计（职位码: JC-1Y8AJBSFJ4）| 2026-11-29 | 编码区间 MED045188~SK045195 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 20条(新8+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED045188', '切图与标注', '["资源切图"]', 'METHOD', NULL, '["JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045189', '九宫格与界面适配', '["分辨率适配"]', 'METHOD', NULL, '["JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045190', '主题皮肤设计', '["换装UI"]', 'SKILL', NULL, '["JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('TOL045191', 'Figma 界面工具', '["Figma","Sketch"]', 'TOOL', NULL, '["JC-1Y8AJBSFJ4","JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045192', '字体与排版', '["字体设计"]', 'SKILL', NULL, '["JC-1Y8AJBSFJ4","JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045193', 'UI 动效', '["界面动效"]', 'SKILL', NULL, '["JC-1Y8AJBSFJ4","JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045194', '浮层与弹窗规范', '[]', 'METHOD', NULL, '["JC-1Y8AJBSFJ4","JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045195', '皮肤质感绘制', '[]', 'SKILL', NULL, '["JC-1Y8AJBSFJ4"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);

COMMIT;

-- [REVIEW] MED045188 切图与标注 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045189 九宫格与界面适配 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045190 主题皮肤设计 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045191 Figma 界面工具 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045192 字体与排版 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045193 UI 动效 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045194 浮层与弹窗规范 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045195 皮肤质感绘制 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏交互设计（职位码: JC-2EBI8N0EWA）| 2026-11-29 | 编码区间 MED045196~MED045339 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED045196', '交互原型制作', '[]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045197', '操作流程设计', '["人机交互流程"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045198', '操作反馈设计', '["反馈机制"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045199', '信息层级设计', '["信息架构"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045200', '新手引导交互', '["引导交互"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045201', '手势交互设计', '["手势操作"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045202', '战斗界面交互', '["战斗HUD"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED047267', '多端交互适配', '["跨端适配"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045203', '手柄与焦点交互', '["手柄交互"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045335', '多语言界面适配', '["界面国际化"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045336', '弹窗优先级策略', '[]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045337', '数据驱动交互优化', '["埋点驱动优化"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045338', '跨端输入适配', '["键鼠适配"]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045339', '无障碍与适老化设计', '[]', 'METHOD', NULL, '["JC-2EBI8N0EWA"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] MED045196 交互原型制作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045197 操作流程设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045198 操作反馈设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045199 信息层级设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045200 新手引导交互 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045201 手势交互设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045202 战斗界面交互 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047267 多端交互适配 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045203 手柄与焦点交互 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045335 多语言界面适配 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045336 弹窗优先级策略 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045337 数据驱动交互优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045338 跨端输入适配 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045339 无障碍与适老化设计 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏视频设计（职位码: JC-25BRUL7368）| 2026-11-29 | 编码区间 TOL045204~MED045213 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新10+复用12) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('TOL045204', 'After Effects 特效合成', '["AE"]', 'TOOL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('TOL045205', 'Premiere 视频剪辑', '["Pr剪辑"]', 'TOOL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045206', '视频包装', '[]', 'SKILL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045207', 'CG 宣传片制作', '["游戏CG"]', 'SKILL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045208', 'MG 动画', '["图形动画"]', 'SKILL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045209', '买量素材视频', '["投放素材"]', 'SKILL', NULL, '["JC-25BRUL7368","JC-1LYQ4METUJ","JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045210', '竖屏短视频适配', '["短视频模板"]', 'METHOD', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045211', '实机录制', '["录屏剪辑"]', 'METHOD', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045212', '品牌视觉延展', '["KV延展"]', 'SKILL', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045213', '卡点与字幕节奏', '["卡点剪辑"]', 'METHOD', NULL, '["JC-25BRUL7368"]', 'LLM_GEN', 'SK045004', 3, 2, NULL);

COMMIT;

-- [REVIEW] TOL045204 After Effects 特效合成 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045205 Premiere 视频剪辑 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045206 视频包装 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045207 CG 宣传片制作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045208 MG 动画 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045209 买量素材视频 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045210 竖屏短视频适配 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045211 实机录制 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045212 品牌视觉延展 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045213 卡点与字幕节奏 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 音频设计师（职位码: JC-1NKCE90XAI）| 2026-11-29 | 编码区间 SK045214~MED045345 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045214', '音效设计', '["SFX制作"]', 'SKILL', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045215', '音乐制作', '["游戏配乐"]', 'SKILL', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('TOL045216', 'FMOD 音频中间件', '["FMOD"]', 'TOOL', NULL, '["JC-1NKCE90XAI"]', 'MINED', 'SK045004', 3, 2, '[980000005]'),

  ('TOL045217', 'Wwise 音频中间件', '["Wwise"]', 'TOOL', NULL, '["JC-1NKCE90XAI"]', 'MINED', 'SK045004', 3, 2, '[980000006]'),

  ('SK045218', '音频混音', '["混音"]', 'SKILL', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045219', '环境声设计', '["氛围声"]', 'SKILL', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045220', '配音处理', '["语音处理"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('SK045222', '交互音效', '["UI音效"]', 'SKILL', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045223', '动态音乐', '["互动音乐"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045004', 3, 2, NULL),

  ('MED045340', '音频资源管理', '["音频资产"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045341', '空间音频', '["3D音效"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045342', '音频性能优化', '["音频压缩"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045343', '真机听感验证', '["实机音频验证"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045344', '配音导演协调', '["录音协调"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045345', '音乐版权合规', '["音频版权"]', 'METHOD', NULL, '["JC-1NKCE90XAI"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045214 音效设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045215 音乐制作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045218 音频混音 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045219 环境声设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045220 配音处理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045222 交互音效 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045223 动态音乐 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045340 音频资源管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045341 空间音频 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045342 音频性能优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045343 真机听感验证 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045344 配音导演协调 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045345 音乐版权合规 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏活动运营（职位码: JC-1LYQ4METUJ）| 2026-11-29 | 编码区间 MED045224~MED045239 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新17+复用4) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED045224', '用户增长方法', '["拉新留存促活"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045225', 'A/B 测试', '["AB实验"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED047268', '数据埋点设计', '["埋点方案"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('SK045226', '运营文案撰写', '["文案输出"]', 'SKILL', NULL, '["JC-1LYQ4METUJ","JC-7JFFSMZH6","JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('TOL045227', 'SQL 查询', '["SQL"]', 'TOOL', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('TOL045228', 'Excel 数据透视', '["数据透视表"]', 'TOOL', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045229', '版本发布协同', '["版本运营"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045230', '节日活动策划', '["节日活动"]', 'METHOD', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045231', '活动排期管理', '["活动日历"]', 'METHOD', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('SK045232', '运营玩法设计', '[]', 'SKILL', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045233', '奖励发放配置', '["奖励投放"]', 'METHOD', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045234', '活动效果复盘', '["活动复盘"]', 'METHOD', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('SK045235', '资源协调推进', '["跨部门资源协调"]', 'SKILL', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045236', '主播联动活动', '["直播联动"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045237', '赛事联动活动', '["电竞赛事联动"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045238', '周年庆运营', '[]', 'METHOD', NULL, '["JC-1LYQ4METUJ"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045239', '外观与皮肤运营', '["外观运营"]', 'METHOD', NULL, '["JC-1LYQ4METUJ","JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL);

COMMIT;

-- [REVIEW] MED045224 用户增长方法 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045225 A/B 测试 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047268 数据埋点设计 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045226 运营文案撰写 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045227 SQL 查询 | LLM_GEN 待人工补充来源

-- [REVIEW] TOL045228 Excel 数据透视 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045229 版本发布协同 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045230 节日活动策划 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045231 活动排期管理 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045232 运营玩法设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045233 奖励发放配置 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045234 活动效果复盘 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045235 资源协调推进 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045236 主播联动活动 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045237 赛事联动活动 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045238 周年庆运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045239 外观与皮肤运营 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏商业化运营（职位码: JC-2A4KNOHUBD）| 2026-11-29 | 编码区间 MED045240~MED045284 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新11+复用10) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED045240', '付费点设计', '["付费设计"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045241', '首充月卡设计', '[]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045242', '卡池概率设计', '["抽卡设计"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045243', '商城运营', '["内购商城"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED047269', '定价策略', '["价格带设计"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045244', '付费转化分析', '["付费率分析"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045245', 'ARPU 与 LTV 分析', '["ARPPU"]', 'METHOD', NULL, '["JC-2A4KNOHUBD","JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('SK045246', '大R用户运营', '["大R维护"]', 'SKILL', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045247', '战令与订阅设计', '["通行证设计"]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045248', '折扣与返利活动', '[]', 'METHOD', NULL, '["JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045284', '玩家画像构建', '["用户画像"]', 'METHOD', NULL, '["JC-1OWZIPSNMN","JC-2A4KNOHUBD"]', 'LLM_GEN', 'SK045006', 3, 2, NULL);

COMMIT;

-- [REVIEW] MED045240 付费点设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045241 首充月卡设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045242 卡池概率设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045243 商城运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047269 定价策略 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045244 付费转化分析 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045245 ARPU 与 LTV 分析 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045246 大R用户运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045247 战令与订阅设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045248 折扣与返利活动 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045284 玩家画像构建 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏发行运营（职位码: JC-7JFFSMZH6）| 2026-11-29 | 编码区间 SK045249~MED045257 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045249', '海外发行', '["出海发行"]', 'SKILL', NULL, '["JC-7JFFSMZH6","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED047270', '应用商店优化', '["ASO"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045250', '渠道包管理', '["渠道对接"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045251', '本地化运营', '[]', 'METHOD', NULL, '["JC-7JFFSMZH6","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045252', '预约与预热运营', '["预约转化"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045253', '上线节奏规划', '["上线排期"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045254', '买量协同', '["投放协同"]', 'METHOD', NULL, '["JC-7JFFSMZH6","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045255', '评分与口碑管理', '["口碑维护"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045256', '合规申报', '["版号合规"]', 'METHOD', NULL, '["JC-7JFFSMZH6"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045257', '公关传播', '["媒体公关"]', 'METHOD', NULL, '["JC-7JFFSMZH6","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045249 海外发行 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047270 应用商店优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045250 渠道包管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045251 本地化运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045252 预约与预热运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045253 上线节奏规划 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045254 买量协同 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045255 评分与口碑管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045256 合规申报 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045257 公关传播 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏短剧新媒体运营（职位码: JC-2N2NZJSZOW）| 2026-11-29 | 编码区间 SK045258~MED045267 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045258', '短剧剧本策划', '["短剧脚本"]', 'SKILL', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045259', '内容排期规划', '["内容日历"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045260', '短视频账号运营', '["抖音号运营"]', 'METHOD', NULL, '["JC-2N2NZJSZOW","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045261', '直播切片二创', '["切片分发"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045262', '挂载转化设计', '["导流组件"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045263', '达人合作分发', '["达人分发"]', 'METHOD', NULL, '["JC-2N2NZJSZOW","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045264', '热点捕捉借势', '["热点运营"]', 'METHOD', NULL, '["JC-2N2NZJSZOW","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045265', '评论区运营', '["评论维护"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045266', '转化链路设计', '["导流链路"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045267', '短剧数据复盘', '["内容数据复盘"]', 'METHOD', NULL, '["JC-2N2NZJSZOW"]', 'LLM_GEN', 'SK045005', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045258 短剧剧本策划 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045259 内容排期规划 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045260 短视频账号运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045261 直播切片二创 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045262 挂载转化设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045263 达人合作分发 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045264 热点捕捉借势 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045265 评论区运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045266 转化链路设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045267 短剧数据复盘 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏海外市场营销（职位码: JC-1BJ7BKPR1X）| 2026-11-29 | 编码区间 SK045268~MED045286 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 29条(新11+复用18) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045268', '海外社媒运营', '["社媒平台运营"]', 'SKILL', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045269', '网红营销', '["KOL合作"]', 'METHOD', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045270', '游戏展会推广', '["线下展会"]', 'METHOD', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('SK045271', '营销文案本地化', '["本地化文案"]', 'SKILL', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045272', '投放素材需求管理', '["素材需求"]', 'METHOD', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045273', '海外主播合作', '["主播合作"]', 'METHOD', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('SK045274', '海外社区运营', '[]', 'SKILL', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045275', '海外市场调研', '[]', 'METHOD', NULL, '["JC-1BJ7BKPR1X","JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045276', '商店页素材策划', '["商店素材"]', 'METHOD', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('SK045277', '跨文化沟通', '[]', 'SKILL', NULL, '["JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045005', 3, 2, NULL),

  ('MED045286', '海外用户调研', '["全球调研"]', 'METHOD', NULL, '["JC-1OWZIPSNMN","JC-1BJ7BKPR1X"]', 'LLM_GEN', 'SK045006', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045268 海外社媒运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045269 网红营销 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045270 游戏展会推广 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045271 营销文案本地化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045272 投放素材需求管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045273 海外主播合作 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045274 海外社区运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045275 海外市场调研 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045276 商店页素材策划 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045277 跨文化沟通 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045286 海外用户调研 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏用户研究（职位码: JC-1OWZIPSNMN）| 2026-11-29 | 编码区间 SK045278~MED045285 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 23条(新10+复用13) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045278', '电竞产业认知', '["电竞行业理解"]', 'SKILL', NULL, '["JC-1OWZIPSNMN","JC-1JO4CLXJZ9","JC-2HZDUU4JEL"]', 'MINED', 'SK045006', 3, 2, '[980000007]'),

  ('SK045279', '赛事体系认知', '["赛制基础"]', 'SKILL', NULL, '["JC-1OWZIPSNMN","JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('SK045280', '直播平台运营基础', '["直播运营基础"]', 'SKILL', NULL, '["JC-1OWZIPSNMN","JC-1JO4CLXJZ9","JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045281', '弹幕与互动管理', '["直播互动管理"]', 'METHOD', NULL, '["JC-1OWZIPSNMN","JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045282', '客服工单管理', '["工单系统"]', 'METHOD', NULL, '["JC-1OWZIPSNMN","JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045283', '舆情监控处理', '["舆情处理"]', 'METHOD', NULL, '["JC-1OWZIPSNMN","JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED047271', '问卷设计', '["问卷调研"]', 'METHOD', NULL, '["JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED047272', '深度访谈', '["用户访谈"]', 'METHOD', NULL, '["JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED047273', '焦点小组', '["焦点小组讨论"]', 'METHOD', NULL, '["JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045285', '调研项目管理', '["研究排期"]', 'METHOD', NULL, '["JC-1OWZIPSNMN"]', 'LLM_GEN', 'SK045006', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045279 赛事体系认知 | LLM_GEN 待人工补充来源

-- [REVIEW] SK045280 直播平台运营基础 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045281 弹幕与互动管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045282 客服工单管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045283 舆情监控处理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047271 问卷设计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047272 深度访谈 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047273 焦点小组 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045285 调研项目管理 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 赛事运营经理（职位码: JC-1JO4CLXJZ9）| 2026-11-29 | 编码区间 MED045287~MED045349 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新16+复用6) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('MED045287', '赛事方案策划', '["赛事策划"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045288', '赛程编排', '["赛程设计"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045289', '赛事直播执行', '["直播执行"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045290', '选手管理与接待', '["选手管理"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045291', '赞助权益执行', '["赞助执行"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045292', '线下赛事运营', '["场馆运营"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045293', '线上赛事运营', '[]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045294', '赛事数据统计', '[]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045295', '转播协作', '["导播协作"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045296', '赛事商业化', '["赛事招商"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045297', '赛事版权管理', '[]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045298', '比赛监督与合规', '["反假赛管理"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045346', '赛事宣传物料', '["赛事物料"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045347', '赛事票务运营', '[]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045348', '选手注册与转会', '[]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045349', '赛事应急预案', '["现场应急"]', 'METHOD', NULL, '["JC-1JO4CLXJZ9"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] MED045287 赛事方案策划 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045288 赛程编排 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045289 赛事直播执行 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045290 选手管理与接待 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045291 赞助权益执行 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045292 线下赛事运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045293 线上赛事运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045294 赛事数据统计 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045295 转播协作 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045296 赛事商业化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045297 赛事版权管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045298 比赛监督与合规 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045346 赛事宣传物料 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045347 赛事票务运营 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045348 选手注册与转会 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045349 赛事应急预案 | LLM_GEN 待人工补充来源

-- BATCH: 行业 BOSS-008 游戏 × 职位 游戏客服主管（职位码: JC-2HZDUU4JEL）| 2026-11-29 | 编码区间 SK045299~MED045353 | 来源清单 [980000001] Unity 官方手册 | Unity Technologies | https://docs.unity3d.com/Manual/index.html [980000002] Blender 官方手册 | Blender Foundation | https://docs.blender.org/manual/en/latest/ [980000003] Autodesk Maya 帮助 | Autodesk | https://help.autodesk.com/ [980000004] Spine 官方文档 | Esoteric Software | http://esotericsoftware.com/ [980000005] FMOD 官方文档 | FMOD | https://www.fmod.com/docs [980000006] Wwise 官方文档 | Audiokinetic | https://www.audiokinetic.com/zh/library/ [980000007] 技能人才评价工作网 | 人力资源和社会保障部 | https://www.osta.org.cn/ | 覆盖: 22条(新15+复用7) | 缺口: 见树内标注

START TRANSACTION;

INSERT INTO kb_skill

  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)

VALUES

  ('SK045299', '客服团队管理', '["团队排班"]', 'SKILL', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045300', '客服话术管理', '["话术库"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045301', '工单流转规则', '[]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045302', '玩家情绪安抚', '["危机安抚"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045303', '举报与外挂处理', '["举报处理"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED047274', '客服质检', '["质检评分"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045304', 'FAQ 知识库维护', '["知识库维护"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045305', '多渠道客服', '["在线客服"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045306', 'VIP 玩家服务', '[]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045307', '服务流程优化', '["SLA管理"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045308', '智能客服配置', '["客服机器人"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045006', 3, 2, NULL),

  ('MED045350', '客服培训体系', '["新人带教"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045351', '客服绩效考核', '[]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045352', '多语言客服', '["外语客服"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL),

  ('MED045353', '客服满意度调研', '["满意度分析"]', 'METHOD', NULL, '["JC-2HZDUU4JEL"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);

COMMIT;

-- [REVIEW] SK045299 客服团队管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045300 客服话术管理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045301 工单流转规则 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045302 玩家情绪安抚 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045303 举报与外挂处理 | LLM_GEN 待人工补充来源

-- [REVIEW] MED047274 客服质检 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045304 FAQ 知识库维护 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045305 多渠道客服 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045306 VIP 玩家服务 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045307 服务流程优化 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045308 智能客服配置 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045350 客服培训体系 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045351 客服绩效考核 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045352 多语言客服 | LLM_GEN 待人工补充来源

-- [REVIEW] MED045353 客服满意度调研 | LLM_GEN 待人工补充来源


-- BATCH: 行业 改名修正 | 2026-11-30 | 修复波第5步违规通用词统一改名 | 本批为战役层授权的唯一「改写」例外：违规通用词按第3步⑥命名约束改名（码不变，仅 concept_name 替换），原行已删除，新行如下 | 覆盖: 违规改名 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP045017', '项目实战经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整参与1款以上已上线项目的策划全流程"}', '["JC-18389NEEPC","JC-1JW9W7B212","JC-JI20GX19E"]', 'LLM_GEN', 'SK045002', 3, 2, NULL);
COMMIT;
-- [改名修正] 2026-11-30 修复波：本树 1 条违规通用词已按建议限定名改名（码/别名/关联不变），清单见修复波验收记录。
