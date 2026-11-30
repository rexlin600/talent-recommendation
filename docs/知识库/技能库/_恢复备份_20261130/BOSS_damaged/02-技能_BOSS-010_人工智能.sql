-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-010 人工智能 技能树 | 2026-11-29 | N3 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前文件命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK045001~SK060000 
-- =============================================================
-- BATCH: 行业 BOSS-010 人工智能 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK045354 | 来源清单 | 覆盖: 行业根+6个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045354', '人工智能行业技能域', '[]', 'SKILL', NULL, '["JC-13WW8ZC6OV","JC-12Q997TQUZ","JC-NZE4T1EKD"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK045355', '机器学习与算法研究技能域', '[]', 'SKILL', NULL, '["JC-13WW8ZC6OV","JC-12Q997TQUZ","JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045354', 2, 2, NULL),
  ('SK045356', '自然语言与大模型技能域', '[]', 'SKILL', NULL, '["JC-1GZ5E9XMBT","JC-14TRPM9FTU","JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045354', 2, 2, NULL),
  ('SK045357', '计算机视觉与语音技能域', '[]', 'SKILL', NULL, '["JC-23LEVGF3YY","JC-1EXQS1PXMK","JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045354', 2, 2, NULL),
  ('SK045358', '大模型基础设施技能域', '[]', 'SKILL', NULL, '["JC-120PCFH6BH","JC-10WVH4DC9H","JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045354', 2, 2, NULL),
  ('SK045359', '具身智能与机器人技能域', '[]', 'SKILL', NULL, '["JC-1X4D6J2004","JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'LLM_GEN', 'SK045354', 2, 2, NULL),
  ('SK045360', 'AI应用与解决方案技能域', '[]', 'SKILL', NULL, '["JC-14UUAT4LDT","JC-N8QXVGJGP","JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045354', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK045354 人工智能行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045355 机器学习与算法研究技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045356 自然语言与大模型技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045357 计算机视觉与语音技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045358 大模型基础设施技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045359 具身智能与机器人技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045360 AI应用与解决方案技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 机器学习算法工程师（职位码: JC-13WW8ZC6OV）| 2026-11-29 | 编码区间 SK045361~SK045377 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 24条(新17+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045361', '机器学习理论', '["统计学习理论"]', 'SKILL', NULL, '["JC-13WW8ZC6OV","JC-12Q997TQUZ","JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('TOL045362', 'scikit-learn 机器学习库', '["sklearn"]', 'TOOL', NULL, '["JC-13WW8ZC6OV"]', 'MINED', 'SK045355', 3, 2, '[980000009]'),
  ('MED045363', '过拟合与正则化', '["正则化"]', 'METHOD', NULL, '["JC-13WW8ZC6OV","JC-12Q997TQUZ","JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045366', '实验管理与复现', '["实验记录"]', 'METHOD', NULL, '["JC-13WW8ZC6OV","JC-12Q997TQUZ","JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('TOL045367', 'Jupyter 笔记本', '["Jupyter"]', 'TOOL', NULL, '["JC-13WW8ZC6OV","JC-12Q997TQUZ","JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045368', '机器学习流水线', '["ML Pipeline"]', 'METHOD', NULL, '["JC-13WW8ZC6OV","JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('SK045369', 'GPU 训练基础', '["GPU训练"]', 'SKILL', NULL, '["JC-13WW8ZC6OV","JC-12Q997TQUZ","JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045934', '模型版本管理', '["模型管理"]', 'METHOD', NULL, '["JC-13WW8ZC6OV","JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045370', '线性模型', '["逻辑回归"]', 'METHOD', NULL, '["JC-13WW8ZC6OV"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('TOL045371', '树模型', '["XGBoost","LightGBM"]', 'TOOL', NULL, '["JC-13WW8ZC6OV"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045372', '支持向量机', '["SVM"]', 'METHOD', NULL, '["JC-13WW8ZC6OV"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045935', '聚类分析', '["K-Means"]', 'METHOD', NULL, '["JC-13WW8ZC6OV"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045373', '降维方法', '["PCA"]', 'METHOD', NULL, '["JC-13WW8ZC6OV"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045374', '集成学习', '["Boosting"]', 'METHOD', NULL, '["JC-13WW8ZC6OV"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045375', '时间序列模型', '[]', 'METHOD', NULL, '["JC-13WW8ZC6OV"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045376', '特征筛选', '["特征选择"]', 'METHOD', NULL, '["JC-13WW8ZC6OV"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('SK045377', '业务指标理解', '[]', 'SKILL', NULL, '["JC-13WW8ZC6OV"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045361 机器学习理论 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045363 过拟合与正则化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045366 实验管理与复现 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045367 Jupyter 笔记本 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045368 机器学习流水线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045369 GPU 训练基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045934 模型版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045370 线性模型 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045371 树模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045372 支持向量机 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045935 聚类分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045373 降维方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045374 集成学习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045375 时间序列模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045376 特征筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045377 业务指标理解 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 AI算法研究员（职位码: JC-12Q997TQUZ）| 2026-11-29 | 编码区间 SK045364~MED045384 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045364', '深度学习理论', '["神经网络理论"]', 'SKILL', NULL, '["JC-12Q997TQUZ","JC-NZE4T1EKD","JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045365', '优化算法', '["Adam优化器"]', 'METHOD', NULL, '["JC-12Q997TQUZ","JC-NZE4T1EKD","JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('SK045378', '生成模型', '["GAN","VAE"]', 'SKILL', NULL, '["JC-12Q997TQUZ"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045379', '自监督学习', '["对比学习"]', 'METHOD', NULL, '["JC-12Q997TQUZ"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('SK045380', '图神经网络', '["GNN"]', 'SKILL', NULL, '["JC-12Q997TQUZ"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045936', '科研写作', '["论文写作"]', 'METHOD', NULL, '["JC-12Q997TQUZ"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045381', '基准评测设计', '["Benchmark设计"]', 'METHOD', NULL, '["JC-12Q997TQUZ"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045382', '前沿技术追踪', '["技术调研"]', 'METHOD', NULL, '["JC-12Q997TQUZ"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('SK045383', '开源社区协作', '["开源贡献"]', 'SKILL', NULL, '["JC-12Q997TQUZ"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045384', '神经网络架构搜索', '["NAS"]', 'METHOD', NULL, '["JC-12Q997TQUZ"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045364 深度学习理论 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045365 优化算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045378 生成模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045379 自监督学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045380 图神经网络 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045936 科研写作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045381 基准评测设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045382 前沿技术追踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045383 开源社区协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045384 神经网络架构搜索 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 强化学习算法工程师（职位码: JC-NZE4T1EKD）| 2026-11-29 | 编码区间 SK045385~TOL045394 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045385', '马尔可夫决策过程', '["MDP"]', 'SKILL', NULL, '["JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045386', '值函数方法', '["Q-Learning"]', 'METHOD', NULL, '["JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045387', '策略梯度', '["Policy Gradient"]', 'METHOD', NULL, '["JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045388', 'Actor-Critic 算法', '["PPO","A3C"]', 'METHOD', NULL, '["JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045389', '离线强化学习', '["Offline RL"]', 'METHOD', NULL, '["JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045390', '多智能体强化学习', '["MARL"]', 'METHOD', NULL, '["JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045391', '奖励函数设计', '["Reward Design"]', 'METHOD', NULL, '["JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('TOL045392', '仿真环境接口', '["Gym"]', 'TOOL', NULL, '["JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045393', '模仿学习', '["Imitation Learning"]', 'METHOD', NULL, '["JC-NZE4T1EKD","JC-1Y2ITY6BJG"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('TOL045394', '强化学习训练框架', '["RLlib"]', 'TOOL', NULL, '["JC-NZE4T1EKD"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045385 马尔可夫决策过程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045386 值函数方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045387 策略梯度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045388 Actor-Critic 算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045389 离线强化学习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045390 多智能体强化学习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045391 奖励函数设计 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045392 仿真环境接口 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045393 模仿学习 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045394 强化学习训练框架 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 分布式深度学习优化工程师（职位码: JC-100326FENP）| 2026-11-29 | 编码区间 MED045395~MED045403 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 24条(新9+复用15) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045395', '数据并行', '["Data Parallel"]', 'METHOD', NULL, '["JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045396', '模型并行', '["Tensor Parallel"]', 'METHOD', NULL, '["JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045397', '混合精度训练', '["AMP"]', 'METHOD', NULL, '["JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045398', '梯度累积与裁剪', '[]', 'METHOD', NULL, '["JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045399', '集合通信优化', '["NCCL"]', 'METHOD', NULL, '["JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045400', '显存优化', '["ZeRO"]', 'METHOD', NULL, '["JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045401', '训练任务调度', '["分布式调度"]', 'METHOD', NULL, '["JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045402', '断点续训', '["Checkpoint恢复"]', 'METHOD', NULL, '["JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045403', '参数服务器架构', '["Parameter Server"]', 'METHOD', NULL, '["JC-100326FENP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045395 数据并行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045396 模型并行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045397 混合精度训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045398 梯度累积与裁剪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045399 集合通信优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045400 显存优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045401 训练任务调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045402 断点续训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045403 参数服务器架构 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 NLP算法工程师（职位码: JC-1GZ5E9XMBT）| 2026-11-29 | 编码区间 SK045937~MED045615 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 21条(新14+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045937', 'Transformer 架构', '["注意力机制"]', 'SKILL', NULL, '["JC-1GZ5E9XMBT","JC-14TRPM9FTU","JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('SK045404', '词向量与嵌入', '["Embedding"]', 'SKILL', NULL, '["JC-1GZ5E9XMBT","JC-14TRPM9FTU","JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('SK045938', '预训练语言模型', '["BERT","GPT"]', 'SKILL', NULL, '["JC-1GZ5E9XMBT","JC-14TRPM9FTU","JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('TOL045405', 'Hugging Face 生态', '["Transformers库"]', 'TOOL', NULL, '["JC-1GZ5E9XMBT","JC-14TRPM9FTU","JC-12QL7ULKRX"]', 'MINED', 'SK045356', 3, 2, '[980000010]'),
  ('MED045941', '命名实体识别', '["NER"]', 'METHOD', NULL, '["JC-1GZ5E9XMBT"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045942', '机器翻译', '[]', 'METHOD', NULL, '["JC-1GZ5E9XMBT"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('SK045408', '问答系统', '["QA系统"]', 'SKILL', NULL, '["JC-1GZ5E9XMBT"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('SK045409', '对话系统', '["任务型对话"]', 'SKILL', NULL, '["JC-1GZ5E9XMBT"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045943', '语料构建', '["语料标注规范"]', 'METHOD', NULL, '["JC-1GZ5E9XMBT"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045410', '搜索排序基础', '[]', 'METHOD', NULL, '["JC-1GZ5E9XMBT","JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045612', '低资源NLP', '["小语种处理"]', 'METHOD', NULL, '["JC-1GZ5E9XMBT"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045613', '多语言NLP', '[]', 'METHOD', NULL, '["JC-1GZ5E9XMBT"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045614', '结构化预测', '[]', 'METHOD', NULL, '["JC-1GZ5E9XMBT"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045615', 'NLP 应用落地调优', '[]', 'METHOD', NULL, '["JC-1GZ5E9XMBT"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045937 Transformer 架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045404 词向量与嵌入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045938 预训练语言模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045941 命名实体识别 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045942 机器翻译 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045408 问答系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045409 对话系统 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045943 语料构建 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045410 搜索排序基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045612 低资源NLP | LLM_GEN 待人工补充来源
-- [REVIEW] MED045613 多语言NLP | LLM_GEN 待人工补充来源
-- [REVIEW] MED045614 结构化预测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045615 NLP 应用落地调优 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 大模型算法工程师（职位码: JC-14TRPM9FTU）| 2026-11-29 | 编码区间 MED045939~MED045417 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045939', '大模型微调', '["SFT","LoRA微调"]', 'METHOD', NULL, '["JC-14TRPM9FTU","JC-12QL7ULKRX","JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045406', '提示工程', '["Prompt Engineering"]', 'METHOD', NULL, '["JC-14TRPM9FTU","JC-12QL7ULKRX","JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045407', '模型量化压缩', '["量化蒸馏"]', 'METHOD', NULL, '["JC-14TRPM9FTU","JC-1O4S8GTB59","JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045940', '检索增强生成', '["RAG"]', 'METHOD', NULL, '["JC-14TRPM9FTU","JC-12QL7ULKRX","JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045411', '预训练工程', '["预训练流程"]', 'METHOD', NULL, '["JC-14TRPM9FTU"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045944', '人类反馈强化学习', '["RLHF","DPO"]', 'METHOD', NULL, '["JC-14TRPM9FTU"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045412', '长上下文扩展', '["长文本建模"]', 'METHOD', NULL, '["JC-14TRPM9FTU"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045413', '推理解码策略', '["解码采样"]', 'METHOD', NULL, '["JC-14TRPM9FTU"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045414', '安全对齐', '["价值对齐"]', 'METHOD', NULL, '["JC-14TRPM9FTU"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('SK045415', '混合专家模型', '["MoE","稀疏专家"]', 'SKILL', NULL, '["JC-14TRPM9FTU"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045416', 'Tokenizer 训练', '["词表构建"]', 'METHOD', NULL, '["JC-14TRPM9FTU"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045417', '红队测试', '["安全评测"]', 'METHOD', NULL, '["JC-14TRPM9FTU"]', 'LLM_GEN', 'SK045356', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045939 大模型微调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045406 提示工程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045407 模型量化压缩 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045940 检索增强生成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045411 预训练工程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045944 人类反馈强化学习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045412 长上下文扩展 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045413 推理解码策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045414 安全对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045415 混合专家模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045416 Tokenizer 训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045417 红队测试 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 大模型应用研发工程师（职位码: JC-12QL7ULKRX）| 2026-11-29 | 编码区间 MED045418~MED045617 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045418', 'Agent 开发', '["智能体框架"]', 'METHOD', NULL, '["JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('TOL045945', 'LangChain 开发', '["LangChain"]', 'TOOL', NULL, '["JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('TOL045946', '向量数据库应用', '["Milvus","FAISS"]', 'TOOL', NULL, '["JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045419', '多轮对话管理', '["对话状态跟踪"]', 'METHOD', NULL, '["JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045947', '应用编排', '["工作流编排"]', 'METHOD', NULL, '["JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045420', '应用效果评估', '["应用评测"]', 'METHOD', NULL, '["JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045421', 'Token 成本优化', '[]', 'METHOD', NULL, '["JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045422', '私有化部署交付', '[]', 'METHOD', NULL, '["JC-12QL7ULKRX","JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045616', 'RAG 调优', '["检索优化"]', 'METHOD', NULL, '["JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045617', '插件生态开发', '["插件开发"]', 'METHOD', NULL, '["JC-12QL7ULKRX"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045418 Agent 开发 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045945 LangChain 开发 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045946 向量数据库应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045419 多轮对话管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045947 应用编排 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045420 应用效果评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045421 Token 成本优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045422 私有化部署交付 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045616 RAG 调优 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045617 插件生态开发 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 AIGC算法工程师（职位码: JC-1O4S8GTB59）| 2026-11-29 | 编码区间 SK045948~MED045619 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045948', '扩散模型', '["Diffusion Model"]', 'SKILL', NULL, '["JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045423', '文生图', '["图像生成"]', 'METHOD', NULL, '["JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045949', '文生视频', '["视频生成"]', 'METHOD', NULL, '["JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045950', '语音合成', '["TTS合成"]', 'METHOD', NULL, '["JC-1O4S8GTB59","JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045424', '数字人生成', '[]', 'METHOD', NULL, '["JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045425', '指令图像编辑', '["Inpainting编辑"]', 'METHOD', NULL, '["JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045426', 'AIGC 模型微调', '[]', 'METHOD', NULL, '["JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045427', '生成质量评估', '["图像质量评价"]', 'METHOD', NULL, '["JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045618', '三维内容生成', '["3D生成"]', 'METHOD', NULL, '["JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045619', '生成一致性控制', '["角色一致性"]', 'METHOD', NULL, '["JC-1O4S8GTB59"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045948 扩散模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045423 文生图 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045949 文生视频 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045950 语音合成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045424 数字人生成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045425 指令图像编辑 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045426 AIGC 模型微调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045427 生成质量评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045618 三维内容生成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045619 生成一致性控制 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 多模态算法工程师（职位码: JC-1U0ANOJB4B）| 2026-11-29 | 编码区间 MED045951~MED045976 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045951', '图文对齐', '["跨模态检索"]', 'METHOD', NULL, '["JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('SK045952', '视觉语言模型', '["VLM"]', 'SKILL', NULL, '["JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045953', '图文对比预训练', '["CLIP"]', 'METHOD', NULL, '["JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045428', '音视频理解', '[]', 'METHOD', NULL, '["JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045429', '多模态大模型训练', '[]', 'METHOD', NULL, '["JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045954', '视频理解', '["视频表征"]', 'METHOD', NULL, '["JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045430', '文档理解', '["无OCR解析"]', 'METHOD', NULL, '["JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045431', '跨模态生成', '["统一生成模型"]', 'METHOD', NULL, '["JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045432', '多模态评测', '["多模态基准"]', 'METHOD', NULL, '["JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045356', 3, 2, NULL),
  ('MED045976', '视觉问答', '["VQA"]', 'METHOD', NULL, '["JC-1U0ANOJB4B"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045951 图文对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045952 视觉语言模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045953 图文对比预训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045428 音视频理解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045429 多模态大模型训练 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045954 视频理解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045430 文档理解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045431 跨模态生成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045432 多模态评测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045976 视觉问答 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 计算机视觉工程师（职位码: JC-23LEVGF3YY）| 2026-11-29 | 编码区间 MED045433~SK045620 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045433', '图像处理基础', '["滤波变换"]', 'METHOD', NULL, '["JC-23LEVGF3YY","JC-1EXQS1PXMK","JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('TOL045955', 'OpenCV 应用', '["OpenCV"]', 'TOOL', NULL, '["JC-23LEVGF3YY","JC-1EXQS1PXMK","JC-1MA1QDRSEK"]', 'MINED', 'SK045357', 3, 2, '[980000011]'),
  ('SK045434', '卷积神经网络', '["CNN"]', 'SKILL', NULL, '["JC-23LEVGF3YY","JC-1EXQS1PXMK","JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045956', '图像分割', '["语义分割","实例分割"]', 'METHOD', NULL, '["JC-23LEVGF3YY","JC-1EXQS1PXMK","JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045435', '数据增强', '[]', 'METHOD', NULL, '["JC-23LEVGF3YY","JC-1EXQS1PXMK","JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045436', '检测评测指标', '["mAP"]', 'METHOD', NULL, '["JC-23LEVGF3YY","JC-1EXQS1PXMK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045437', '模型轻量化', '["剪枝压缩"]', 'METHOD', NULL, '["JC-23LEVGF3YY","JC-1EXQS1PXMK","JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045438', '视觉模型训练调优', '[]', 'METHOD', NULL, '["JC-23LEVGF3YY","JC-1EXQS1PXMK","JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045957', '多目标跟踪', '["目标跟踪"]', 'METHOD', NULL, '["JC-23LEVGF3YY"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045439', '姿态估计', '[]', 'METHOD', NULL, '["JC-23LEVGF3YY"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045440', '图像检索', '["以图搜图"]', 'METHOD', NULL, '["JC-23LEVGF3YY"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045441', '小样本学习', '["Few-Shot"]', 'METHOD', NULL, '["JC-23LEVGF3YY"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045442', '视频结构化', '["视频分析"]', 'METHOD', NULL, '["JC-23LEVGF3YY"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045443', '工业视觉检测', '["缺陷检测"]', 'METHOD', NULL, '["JC-23LEVGF3YY"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('SK045620', '相机与成像基础', '["成像原理"]', 'SKILL', NULL, '["JC-23LEVGF3YY"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045433 图像处理基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045434 卷积神经网络 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045956 图像分割 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045435 数据增强 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045436 检测评测指标 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045437 模型轻量化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045438 视觉模型训练调优 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045957 多目标跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045439 姿态估计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045440 图像检索 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045441 小样本学习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045442 视频结构化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045443 工业视觉检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045620 相机与成像基础 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 图像算法工程师（职位码: JC-1EXQS1PXMK）| 2026-11-29 | 编码区间 MED045444~MED045621 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新9+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045444', '图像修复', '[]', 'METHOD', NULL, '["JC-1EXQS1PXMK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045445', '风格迁移', '[]', 'METHOD', NULL, '["JC-1EXQS1PXMK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045446', '高动态范围处理', '["HDR"]', 'METHOD', NULL, '["JC-1EXQS1PXMK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045447', '色彩校正', '[]', 'METHOD', NULL, '["JC-1EXQS1PXMK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045448', '图像配准', '[]', 'METHOD', NULL, '["JC-1EXQS1PXMK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045449', '频域处理', '["傅里叶分析"]', 'METHOD', NULL, '["JC-1EXQS1PXMK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045450', '传统图像算法', '["经典CV"]', 'METHOD', NULL, '["JC-1EXQS1PXMK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045451', '医学图像处理', '["医学影像"]', 'METHOD', NULL, '["JC-1EXQS1PXMK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045621', '图像压缩编码', '["编解码"]', 'METHOD', NULL, '["JC-1EXQS1PXMK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045444 图像修复 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045445 风格迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045446 高动态范围处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045447 色彩校正 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045448 图像配准 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045449 频域处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045450 传统图像算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045451 医学图像处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045621 图像压缩编码 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 视觉算法研究员（职位码: JC-1MA1QDRSEK）| 2026-11-29 | 编码区间 SK045452~MED045623 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新9+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045452', '视觉Transformer', '["ViT"]', 'SKILL', NULL, '["JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045453', '自监督视觉预训练', '[]', 'METHOD', NULL, '["JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('SK045454', '神经辐射场', '["NeRF"]', 'SKILL', NULL, '["JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('SK045958', '三维重建', '["3D视觉"]', 'SKILL', NULL, '["JC-1MA1QDRSEK","JC-1X4D6J2004"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045455', '视觉定位', '[]', 'METHOD', NULL, '["JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045456', '多任务学习', '["MTL"]', 'METHOD', NULL, '["JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045457', '视觉评测体系', '[]', 'METHOD', NULL, '["JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('SK045622', '视觉基础模型', '[]', 'SKILL', NULL, '["JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045623', '数据中心化AI', '["数据为中心"]', 'METHOD', NULL, '["JC-1MA1QDRSEK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045452 视觉Transformer | LLM_GEN 待人工补充来源
-- [REVIEW] MED045453 自监督视觉预训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045454 神经辐射场 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045958 三维重建 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045455 视觉定位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045456 多任务学习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045457 视觉评测体系 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045622 视觉基础模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045623 数据中心化AI | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 语音识别算法工程师（职位码: JC-1YT1M1MDAI）| 2026-11-29 | 编码区间 MED045458~MED045632 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045458', '语音信号处理', '["声学特征","MFCC"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045459', '自动语音识别', '["ASR"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045460', '声学建模', '["CTC建模"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045461', '语言模型融合', '[]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045959', '说话人识别', '["声纹识别"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045960', '语音唤醒', '["KWS"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045462', '端到端语音识别', '[]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045961', '语音降噪', '["音频增强"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045463', '口型同步生成', '["唇形生成"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045357', 3, 2, NULL),
  ('MED045624', '语音识别评测', '["WER评测"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045625', '多语种语音识别', '[]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045626', '语音翻译', '["同声传译模型"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045627', '流式识别', '["流式ASR"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045628', '热词定制', '[]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045629', '端侧语音方案', '["离线语音"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045630', '回声消除', '["3A处理"]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('SK045631', '语音大模型', '[]', 'SKILL', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045632', '语音语料建设', '[]', 'METHOD', NULL, '["JC-1YT1M1MDAI"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045458 语音信号处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045459 自动语音识别 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045460 声学建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045461 语言模型融合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045959 说话人识别 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045960 语音唤醒 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045462 端到端语音识别 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045961 语音降噪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045463 口型同步生成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045624 语音识别评测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045625 多语种语音识别 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045626 语音翻译 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045627 流式识别 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045628 热词定制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045629 端侧语音方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045630 回声消除 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045631 语音大模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045632 语音语料建设 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 大模型Infra工程师（职位码: JC-120PCFH6BH）| 2026-11-29 | 编码区间 TOL045962~MED045636 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL045962', 'CUDA 编程', '["CUDA"]', 'TOOL', NULL, '["JC-120PCFH6BH","JC-10WVH4DC9H","JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045464', '算子优化', '["高性能计算"]', 'METHOD', NULL, '["JC-120PCFH6BH","JC-10WVH4DC9H","JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('SK045465', '分布式存储使用', '["对象存储"]', 'SKILL', NULL, '["JC-120PCFH6BH","JC-10WVH4DC9H","JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045466', 'GPU 资源监控', '["GPU监控"]', 'METHOD', NULL, '["JC-120PCFH6BH","JC-10WVH4DC9H","JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('TOL045467', '训练框架架构', '["Megatron","DeepSpeed"]', 'TOOL', NULL, '["JC-120PCFH6BH"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045468', 'KV Cache 优化', '[]', 'METHOD', NULL, '["JC-120PCFH6BH","JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('TOL045469', '编译优化', '["Triton","TVM"]', 'TOOL', NULL, '["JC-120PCFH6BH","JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045470', 'RDMA 网络调优', '["高性能网络"]', 'METHOD', NULL, '["JC-120PCFH6BH","JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045471', '集群资源调度', '[]', 'METHOD', NULL, '["JC-120PCFH6BH","JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045472', '数据加载管线', '[]', 'METHOD', NULL, '["JC-120PCFH6BH","JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045473', '硬件故障诊断', '[]', 'METHOD', NULL, '["JC-120PCFH6BH","JC-11XNWTU14E"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045474', '算力利用率优化', '["MFU提升"]', 'METHOD', NULL, '["JC-120PCFH6BH"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045963', '基础设施即代码', '["IaC"]', 'METHOD', NULL, '["JC-120PCFH6BH","JC-11XNWTU14E"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('TOL045475', 'Python 基础设施开发', '["Go语言"]', 'TOOL', NULL, '["JC-120PCFH6BH","JC-10WVH4DC9H","JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045633', '集群性能调参', '[]', 'METHOD', NULL, '["JC-120PCFH6BH"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045634', '网络拓扑规划', '["组网设计"]', 'METHOD', NULL, '["JC-120PCFH6BH","JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045635', '训练稳定性治理', '["loss spike治理"]', 'METHOD', NULL, '["JC-120PCFH6BH"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045636', '温控与功耗管理', '[]', 'METHOD', NULL, '["JC-120PCFH6BH","JC-11XNWTU14E"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL045962 CUDA 编程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045464 算子优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045465 分布式存储使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045466 GPU 资源监控 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045467 训练框架架构 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045468 KV Cache 优化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045469 编译优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045470 RDMA 网络调优 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045471 集群资源调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045472 数据加载管线 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045473 硬件故障诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045474 算力利用率优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045963 基础设施即代码 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045475 Python 基础设施开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045633 集群性能调参 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045634 网络拓扑规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045635 训练稳定性治理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045636 温控与功耗管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 大模型推理平台工程师（职位码: JC-10WVH4DC9H）| 2026-11-29 | 编码区间 TOL045476~MED045639 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL045476', '推理框架', '["vLLM","TensorRT-LLM"]', 'TOOL', NULL, '["JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('SK045477', '推理服务化架构', '[]', 'SKILL', NULL, '["JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045478', '动态批处理', '["Continuous Batching"]', 'METHOD', NULL, '["JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045479', '多卡推理', '["张量并行推理"]', 'METHOD', NULL, '["JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045480', '模型量化部署', '[]', 'METHOD', NULL, '["JC-10WVH4DC9H","JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045964', '弹性伸缩', '["自动扩缩容"]', 'METHOD', NULL, '["JC-10WVH4DC9H","JC-11XNWTU14E"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045481', '推理路由网关', '[]', 'METHOD', NULL, '["JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045482', '多租户隔离', '[]', 'METHOD', NULL, '["JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045483', '推理性能压测', '["吞吐测试"]', 'METHOD', NULL, '["JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045637', '容量摸底', '["压测规范"]', 'METHOD', NULL, '["JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045638', '服务降级限流', '[]', 'METHOD', NULL, '["JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045639', '推理结果缓存', '[]', 'METHOD', NULL, '["JC-10WVH4DC9H"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL045476 推理框架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045477 推理服务化架构 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045478 动态批处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045479 多卡推理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045480 模型量化部署 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045964 弹性伸缩 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045481 推理路由网关 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045482 多租户隔离 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045483 推理性能压测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045637 容量摸底 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045638 服务降级限流 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045639 推理结果缓存 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 大模型系统工程师（职位码: JC-10TZ8HTH2B）| 2026-11-29 | 编码区间 SK045484~MED045640 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 21条(新10+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045484', '训练平台设计', '[]', 'SKILL', NULL, '["JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045485', '数据流水线管理', '[]', 'METHOD', NULL, '["JC-10TZ8HTH2B","JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045965', '可观测性建设', '["观测体系"]', 'METHOD', NULL, '["JC-10TZ8HTH2B","JC-11XNWTU14E"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('SK045486', '集群网络架构', '["RoCE","InfiniBand"]', 'SKILL', NULL, '["JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045487', '存储分层', '["冷热分层"]', 'METHOD', NULL, '["JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045488', '资源配额管理', '["配额计费"]', 'METHOD', NULL, '["JC-10TZ8HTH2B","JC-11XNWTU14E"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045966', '多集群管理', '[]', 'METHOD', NULL, '["JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045489', 'SLA 保障', '[]', 'METHOD', NULL, '["JC-10TZ8HTH2B","JC-11XNWTU14E"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045490', '硬件选型评估', '["GPU选型"]', 'METHOD', NULL, '["JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045640', '机房协同', '["数据中心协同"]', 'METHOD', NULL, '["JC-10TZ8HTH2B"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045484 训练平台设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045485 数据流水线管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045965 可观测性建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045486 集群网络架构 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045487 存储分层 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045488 资源配额管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045966 多集群管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045489 SLA 保障 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045490 硬件选型评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045640 机房协同 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 大模型数据工程师（职位码: JC-14I7RB2GWK）| 2026-11-29 | 编码区间 MED045491~MED045700 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045491', '语料采集', '["数据抓取"]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045492', '数据清洗规则', '["质量过滤"]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045493', '去重算法', '["MinHash"]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045494', '数据配比策略', '["配比实验"]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045495', '安全数据过滤', '["毒性过滤"]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045496', '多语言语料处理', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045497', '数据版权合规', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045498', '合成数据生成', '["数据合成"]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045499', '数据集版本管理', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045641', '网页语料处理', '["通用语料"]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045642', '代码语料处理', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045643', '数据抓取合规', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045644', '语料质量分级', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045645', '清洗算法', '["去噪算法"]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045646', '语种识别', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045647', '敏感数据脱敏', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045648', '指令数据生产', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045649', '数据回流闭环', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045700', '多模态语料处理', '[]', 'METHOD', NULL, '["JC-14I7RB2GWK","JC-13J5G610PP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045491 语料采集 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045492 数据清洗规则 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045493 去重算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045494 数据配比策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045495 安全数据过滤 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045496 多语言语料处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045497 数据版权合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045498 合成数据生成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045499 数据集版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045641 网页语料处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045642 代码语料处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045643 数据抓取合规 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045644 语料质量分级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045645 清洗算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045646 语种识别 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045647 敏感数据脱敏 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045648 指令数据生产 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045649 数据回流闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045700 多模态语料处理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 标注算法工程师（职位码: JC-1DYGTRMV13）| 2026-11-29 | 编码区间 TOL045500~MED045702 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 21条(新18+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('TOL045500', '标注平台开发', '["标注系统"]', 'TOOL', NULL, '["JC-1DYGTRMV13","JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045501', '预标注算法', '["智能预标注"]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045502', '标注质量控制', '["质检抽样"]', 'METHOD', NULL, '["JC-1DYGTRMV13","JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045503', '一致性评估', '["Kappa一致性"]', 'METHOD', NULL, '["JC-1DYGTRMV13","JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045504', '主动学习采样', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045505', '标注规范制定', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13","JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045506', '众包标注管理', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045507', '半自动标注', '["人机协同"]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045508', '标注成本优化', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045650', '标注质检模型', '["AI质检"]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045651', '错误模式分析', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045977', '标注进度管理', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045652', '交叉标注流程', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045653', '标注交付验收', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045654', '红队安全标注', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045655', '长文本标注', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13","JC-13J5G610PP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045701', '标注验收报告', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045702', '抽样标准制定', '[]', 'METHOD', NULL, '["JC-1DYGTRMV13"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] TOL045500 标注平台开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045501 预标注算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045502 标注质量控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045503 一致性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045504 主动学习采样 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045505 标注规范制定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045506 众包标注管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045507 半自动标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045508 标注成本优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045650 标注质检模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045651 错误模式分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045977 标注进度管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045652 交叉标注流程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045653 标注交付验收 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045654 红队安全标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045655 长文本标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045701 标注验收报告 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045702 抽样标准制定 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 多模态数据标注（职位码: JC-13J5G610PP）| 2026-11-29 | 编码区间 MED045509~MED045660 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 22条(新15+复用7) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045509', '图文配对标注', '[]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045510', '对话偏好标注', '["RLHF标注"]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045511', '图像框选标注', '["拉框标注"]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045512', '视频时序标注', '[]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045513', '文本审核标注', '[]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045514', '点云标注', '["3D标注"]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045515', '语音转写标注', '[]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('TOL045967', '标注工具操作', '[]', 'TOOL', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045516', '多模态质检', '[]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045517', '标注需求拆解', '[]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045656', '属性打标', '[]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045657', '描述撰写标注', '[]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045658', '难例判定', '["边界案例"]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045659', '标注保密管理', '["数据安全"]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045660', '标注工作量统计', '[]', 'METHOD', NULL, '["JC-13J5G610PP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045509 图文配对标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045510 对话偏好标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045511 图像框选标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045512 视频时序标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045513 文本审核标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045514 点云标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045515 语音转写标注 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045967 标注工具操作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045516 多模态质检 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045517 标注需求拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045656 属性打标 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045657 描述撰写标注 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045658 难例判定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045659 标注保密管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045660 标注工作量统计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 模型部署工程师（职位码: JC-1XJSGILG2Y）| 2026-11-29 | 编码区间 MED045518~MED045665 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045518', '移动端推理', '[]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045519', '边缘推理部署', '[]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045520', '模型热更新', '[]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045521', '推理效果验证', '["推理AB"]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045522', '部署回滚', '[]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045523', '推理基准测试', '[]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045524', '国产芯片适配', '["硬件适配"]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045661', '模型加密保护', '[]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045662', '端云协同', '[]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045663', '部署手册编写', '[]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045664', '版本兼容管理', '[]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045665', '推理调优', '[]', 'METHOD', NULL, '["JC-1XJSGILG2Y"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045518 移动端推理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045519 边缘推理部署 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045520 模型热更新 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045521 推理效果验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045522 部署回滚 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045523 推理基准测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045524 国产芯片适配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045661 模型加密保护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045662 端云协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045663 部署手册编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045664 版本兼容管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045665 推理调优 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 AI运维工程师（职位码: JC-11XNWTU14E）| 2026-11-29 | 编码区间 MED045525~MED045670 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 21条(新9+复用12) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045525', '训练任务运维', '["作业运维"]', 'METHOD', NULL, '["JC-11XNWTU14E"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045526', '故障自愈', '["自动化处置"]', 'METHOD', NULL, '["JC-11XNWTU14E"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045527', '算力成本核算', '["成本分摊"]', 'METHOD', NULL, '["JC-11XNWTU14E"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045528', '告警策略治理', '[]', 'METHOD', NULL, '["JC-11XNWTU14E"]', 'LLM_GEN', 'SK045358', 3, 2, NULL),
  ('MED045666', 'GPU 故障处理', '[]', 'METHOD', NULL, '["JC-11XNWTU14E"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045667', '驱动固件管理', '[]', 'METHOD', NULL, '["JC-11XNWTU14E"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045668', '算力租用管理', '[]', 'METHOD', NULL, '["JC-11XNWTU14E"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045669', '拓扑感知调度', '[]', 'METHOD', NULL, '["JC-11XNWTU14E"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045670', '运维自动化脚本', '[]', 'METHOD', NULL, '["JC-11XNWTU14E"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045525 训练任务运维 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045526 故障自愈 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045527 算力成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045528 告警策略治理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045666 GPU 故障处理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045667 驱动固件管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045668 算力租用管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045669 拓扑感知调度 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045670 运维自动化脚本 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 SLAM算法工程师（职位码: JC-1X4D6J2004）| 2026-11-29 | 编码区间 SK045529~MED045671 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045529', '机器人学基础', '["运动学基础"]', 'SKILL', NULL, '["JC-1X4D6J2004","JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('TOL045968', 'ROS 开发', '["ROS"]', 'TOOL', NULL, '["JC-1X4D6J2004","JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'MINED', 'SK045359', 3, 2, '[980000012]'),
  ('MED045969', '多传感器融合', '[]', 'METHOD', NULL, '["JC-1X4D6J2004","JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('TOL045531', '仿真测试环境', '["Gazebo仿真"]', 'TOOL', NULL, '["JC-1X4D6J2004","JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045532', '真机验证', '[]', 'METHOD', NULL, '["JC-1X4D6J2004","JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045533', '嵌入式部署', '["嵌入式移植"]', 'METHOD', NULL, '["JC-1X4D6J2004","JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('SK045534', '具身智能认知', '[]', 'SKILL', NULL, '["JC-1X4D6J2004","JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045535', '特征提取与匹配', '["特征点"]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045536', '视觉里程计', '["VO"]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045970', '回环检测', '["Loop Closure"]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045537', '后端图优化', '[]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045538', '建图方法', '["稠密建图"]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045539', '多源定位融合', '[]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045540', '激光SLAM', '["LiDAR SLAM"]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045971', '视觉惯性里程计', '["VIO"]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045972', '传感器标定', '["内外参标定"]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045541', '轨迹精度评测', '[]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045671', '地图管理更新', '[]', 'METHOD', NULL, '["JC-1X4D6J2004"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045529 机器人学基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045969 多传感器融合 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL045531 仿真测试环境 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045532 真机验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045533 嵌入式部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045534 具身智能认知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045535 特征提取与匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045536 视觉里程计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045970 回环检测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045537 后端图优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045538 建图方法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045539 多源定位融合 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045540 激光SLAM | LLM_GEN 待人工补充来源
-- [REVIEW] MED045971 视觉惯性里程计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045972 传感器标定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045541 轨迹精度评测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045671 地图管理更新 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 具身智能算法工程师（职位码: JC-1Y2ITY6BJG）| 2026-11-29 | 编码区间 SK045530~MED045673 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK045530', '控制理论基础', '["经典控制"]', 'SKILL', NULL, '["JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('SK045973', 'VLA 模型', '["视觉语言动作模型"]', 'SKILL', NULL, '["JC-1Y2ITY6BJG"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045542', '操作技能学习', '["操作策略"]', 'METHOD', NULL, '["JC-1Y2ITY6BJG"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045543', '任务规划分解', '[]', 'METHOD', NULL, '["JC-1Y2ITY6BJG"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045544', '域随机化', '["Sim2Real"]', 'METHOD', NULL, '["JC-1Y2ITY6BJG"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045545', '灵巧手控制', '[]', 'METHOD', NULL, '["JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045546', '移动导航规划', '[]', 'METHOD', NULL, '["JC-1Y2ITY6BJG"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045547', '人机协作安全', '[]', 'METHOD', NULL, '["JC-1Y2ITY6BJG","JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045548', '遥操作数据采集', '[]', 'METHOD', NULL, '["JC-1Y2ITY6BJG"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045549', '具身评测基准', '[]', 'METHOD', NULL, '["JC-1Y2ITY6BJG"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045672', '抓取算法', '[]', 'METHOD', NULL, '["JC-1Y2ITY6BJG"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045673', '双臂协同操作', '[]', 'METHOD', NULL, '["JC-1Y2ITY6BJG"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK045530 控制理论基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045973 VLA 模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045542 操作技能学习 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045543 任务规划分解 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045544 域随机化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045545 灵巧手控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045546 移动导航规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045547 人机协作安全 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045548 遥操作数据采集 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045549 具身评测基准 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045672 抓取算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045673 双臂协同操作 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 机器人控制算法工程师（职位码: JC-101RLDIN4J）| 2026-11-29 | 编码区间 MED045974~MED045557 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新10+复用10) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045974', '运动控制算法', '["伺服控制"]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045550', '轨迹规划', '["路径规划"]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045551', '力控与柔顺控制', '[]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045552', '平衡控制', '["动态平衡"]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045975', '机械臂控制', '[]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045553', '步态控制', '["足式步态"]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045554', '底盘控制', '[]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045555', '模型预测控制', '["MPC"]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045556', '硬件在环测试', '["HIL"]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL),
  ('MED045557', 'PID 参数整定', '[]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK045359', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045974 运动控制算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045550 轨迹规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045551 力控与柔顺控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045552 平衡控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045975 机械臂控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045553 步态控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045554 底盘控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045555 模型预测控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045556 硬件在环测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045557 PID 参数整定 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 推荐算法工程师（职位码: JC-14UUAT4LDT）| 2026-11-29 | 编码区间 MED045558~MED045675 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045558', '业务问题建模', '[]', 'METHOD', NULL, '["JC-14UUAT4LDT","JC-N8QXVGJGP","JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045559', '数据探索分析', '["EDA"]', 'METHOD', NULL, '["JC-14UUAT4LDT","JC-N8QXVGJGP","JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045564', '召回策略', '["多路召回"]', 'METHOD', NULL, '["JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045565', '精排模型', '["粗排精排"]', 'METHOD', NULL, '["JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045566', '重排策略', '[]', 'METHOD', NULL, '["JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045567', '向量检索召回', '[]', 'METHOD', NULL, '["JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045568', '实时特征服务', '[]', 'METHOD', NULL, '["JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045569', '推荐离线评测', '[]', 'METHOD', NULL, '["JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045570', '多样性与探索', '[]', 'METHOD', NULL, '["JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045571', '序列推荐', '["行为序列建模"]', 'METHOD', NULL, '["JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045674', '推荐场景建模', '[]', 'METHOD', NULL, '["JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045675', '推荐工程落地', '[]', 'METHOD', NULL, '["JC-14UUAT4LDT"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045558 业务问题建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045559 数据探索分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045564 召回策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045565 精排模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045566 重排策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045567 向量检索召回 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045568 实时特征服务 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045569 推荐离线评测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045570 多样性与探索 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045571 序列推荐 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045674 推荐场景建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045675 推荐工程落地 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 风控算法工程师（职位码: JC-N8QXVGJGP）| 2026-11-29 | 编码区间 MED045572~MED045680 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045572', '反欺诈模型', '["欺诈识别"]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045573', '信用评分卡', '["评分卡建模"]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045574', '设备指纹', '[]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045575', '关系图谱风控', '["图风控"]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045576', '规则引擎策略', '[]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045577', '模型可解释性', '["SHAP"]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045578', '风控策略调优', '["阈值调优"]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045579', '资产质量监控', '[]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045580', '黑产对抗', '["黑灰产治理"]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045581', '实时决策引擎', '[]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045676', '反洗钱模型', '["AML"]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045677', '账户安全防护', '[]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045678', '营销反作弊', '["活动风控"]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045679', '风控报表体系', '[]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045680', '模型监控预警', '[]', 'METHOD', NULL, '["JC-N8QXVGJGP"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045572 反欺诈模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045573 信用评分卡 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045574 设备指纹 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045575 关系图谱风控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045576 规则引擎策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045577 模型可解释性 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045578 风控策略调优 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045579 资产质量监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045580 黑产对抗 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045581 实时决策引擎 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045676 反洗钱模型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045677 账户安全防护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045678 营销反作弊 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045679 风控报表体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045680 模型监控预警 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 AI解决方案工程师（职位码: JC-1ZH7USXARR）| 2026-11-29 | 编码区间 MED045560~MED045686 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045560', '客户需求调研', '[]', 'METHOD', NULL, '["JC-1ZH7USXARR","JC-12V12TOZ8V","JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045561', '项目交付管理', '[]', 'METHOD', NULL, '["JC-1ZH7USXARR","JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('SK045562', '行业知识储备', '[]', 'SKILL', NULL, '["JC-1ZH7USXARR","JC-12V12TOZ8V","JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('SK045563', '跨团队协同推进', '[]', 'SKILL', NULL, '["JC-1ZH7USXARR","JC-12V12TOZ8V","JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045582', 'POC 设计', '["概念验证"]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045583', '方案报价', '[]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045584', '售前演示', '["Demo演示"]', 'METHOD', NULL, '["JC-1ZH7USXARR","JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045585', '方案沉淀', '["行业方案库"]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045586', '交付验收标准', '[]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045587', '客户成功跟进', '[]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045588', '技术白皮书撰写', '[]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045589', '生态合作', '["伙伴生态"]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045681', '需求可行性评估', '[]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045682', '解决方案架构', '[]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045683', '投标文件编制', '[]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045684', '样机联调', '["联调测试"]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045685', '客户赋能培训', '[]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045686', '续约管理', '["增购续约"]', 'METHOD', NULL, '["JC-1ZH7USXARR"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045560 客户需求调研 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045561 项目交付管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045562 行业知识储备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK045563 跨团队协同推进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045582 POC 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045583 方案报价 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045584 售前演示 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045585 方案沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045586 交付验收标准 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045587 客户成功跟进 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045588 技术白皮书撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045589 生态合作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045681 需求可行性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045682 解决方案架构 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045683 投标文件编制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045684 样机联调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045685 客户赋能培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045686 续约管理 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 大模型解决方案工程师（职位码: JC-12V12TOZ8V）| 2026-11-29 | 编码区间 MED045590~MED045689 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新11+复用9) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045590', '企业场景梳理', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045591', '算力预算测算', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045592', '数据安全方案', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045593', '效果指标承诺', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045594', '知识库建设方案', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045595', '智能体方案设计', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045596', '模型服务定价', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045597', '运维支持方案', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045687', '场景ROI测算', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045688', '供应商管理', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045689', '内部赋能培训', '[]', 'METHOD', NULL, '["JC-12V12TOZ8V"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045590 企业场景梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045591 算力预算测算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045592 数据安全方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045593 效果指标承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045594 知识库建设方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045595 智能体方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045596 模型服务定价 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045597 运维支持方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045687 场景ROI测算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045688 供应商管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045689 内部赋能培训 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 AI产品经理（职位码: JC-1FHQAUD53S）| 2026-11-29 | 编码区间 MED045598~MED045692 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 20条(新9+复用11) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045598', '竞品功能分析', '[]', 'METHOD', NULL, '["JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045599', '数据闭环设计', '["数据飞轮"]', 'METHOD', NULL, '["JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045600', 'AI 效果评测', '[]', 'METHOD', NULL, '["JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045601', '用户反馈分析', '[]', 'METHOD', NULL, '["JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045602', '版本路线图', '["Roadmap"]', 'METHOD', NULL, '["JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045603', '产品文档撰写', '["PRD"]', 'METHOD', NULL, '["JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045690', '需求优先级管理', '[]', 'METHOD', NULL, '["JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045691', '竞品定价分析', '[]', 'METHOD', NULL, '["JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045692', '产品合规评估', '[]', 'METHOD', NULL, '["JC-1FHQAUD53S"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045598 竞品功能分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045599 数据闭环设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045600 AI 效果评测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045601 用户反馈分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045602 版本路线图 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045603 产品文档撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045690 需求优先级管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045691 竞品定价分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045692 产品合规评估 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职位 AI产品专员（职位码: JC-1D5RK5OLRM）| 2026-11-29 | 编码区间 MED045604~MED045699 | 来源清单 [980000008] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html [980000009] scikit-learn 官方文档 | scikit-learn developers | https://scikit-learn.org/stable/ [980000010] Hugging Face 官方文档 | Hugging Face | https://huggingface.co/docs [980000011] OpenCV 官方文档 | OpenCV | https://docs.opencv.org/ [980000012] ROS 官方文档 | Open Robotics | http://wiki.ros.org/ | 覆盖: 21条(新15+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('MED045604', '体验报告撰写', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045605', '用户调研执行', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045606', '功能验收测试', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045607', 'A/B 实验执行', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045608', '客服话术梳理', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045609', '产品培训材料', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045610', '竞品动态监控', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045611', '产品运营支持', '["内容运营支持"]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045360', 3, 2, NULL),
  ('MED045693', '素材归档', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045694', '用户反馈分类', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045695', '内部答疑支持', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045696', '测试账号管理', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045697', '数据表格整理', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045698', '流程文档维护', '[]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045355', 3, 2, NULL),
  ('MED045699', '定期汇报', '["日报周报"]', 'METHOD', NULL, '["JC-1D5RK5OLRM"]', 'LLM_GEN', 'SK045355', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED045604 体验报告撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045605 用户调研执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045606 功能验收测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045607 A/B 实验执行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045608 客服话术梳理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045609 产品培训材料 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045610 竞品动态监控 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045611 产品运营支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045693 素材归档 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045694 用户反馈分类 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045695 内部答疑支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045696 测试账号管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045697 数据表格整理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045698 流程文档维护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED045699 定期汇报 | LLM_GEN 待人工补充来源

-- 来源登记: [998000010] BOSS直聘人工智能行业树职位JD经验语料 | 本仓库 | file:docs/知识库/技能库/BOSS/
-- BATCH: 行业 BOSS-010 人工智能 × 经验标签补建 | 2026-11-30 | 编码区间 EXP210094~EXP210123 | 新增 30 条 | 来源清单 [998000010] | 覆盖: 30 个职位各1条行业限定L2(带行业/场景限定) | 缺口: 每职位3-8条目标留待后续波次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP210094', '大模型分布式训练优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖大模型分布式训练优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-100326FENP"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210095', '机器人控制算法开发落地经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖机器人控制算法开发落地核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-101RLDIN4J"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210096', '大模型训练系统研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖大模型训练系统研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-10TZ8HTH2B"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210097', '大模型推理服务优化经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖大模型推理服务优化核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-10WVH4DC9H"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210098', 'AI平台运维与GPU集群管理经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖AI平台运维与GPU集群管理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-11XNWTU14E"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210099', '大模型Infra系统建设经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖大模型Infra系统建设核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-120PCFH6BH"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210100', 'AI算法研究与论文复现经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖AI算法研究与论文复现核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12Q997TQUZ"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210101', '大模型应用研发与落地经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖大模型应用研发与落地核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12QL7ULKRX"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210102', '大模型行业解决方案交付经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖大模型行业解决方案交付核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-12V12TOZ8V"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210103', '多模态数据标注与质检经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖多模态数据标注与质检核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-13J5G610PP"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210104', '机器学习模型工程化落地经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖机器学习模型工程化落地核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-13WW8ZC6OV"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210105', '大模型数据清洗与治理经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖大模型数据清洗与治理核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-14I7RB2GWK"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210106', '大模型算法训练与评测经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖大模型算法训练与评测核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-14TRPM9FTU"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210107', '视频推荐算法迭代经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖视频推荐算法迭代核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-14UUAT4LDT"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210108', 'AI产品需求与落地推进经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖AI产品需求与落地推进核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1D5RK5OLRM"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210109', '标注算法与数据闭环建设经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖标注算法与数据闭环建设核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1DYGTRMV13"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210110', '计算机视觉算法研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖计算机视觉算法研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1EXQS1PXMK"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210111', 'AI产品策略运营经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖AI产品策略运营核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1FHQAUD53S"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210112', 'NLP算法研发与应用经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖NLP算法研发与应用核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1GZ5E9XMBT"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210113', '视觉算法研究与落地经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖视觉算法研究与落地核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1MA1QDRSEK"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210114', 'AIGC内容生成算法应用经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖AIGC内容生成算法应用核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1O4S8GTB59"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210115', '多模态算法研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖多模态算法研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1U0ANOJB4B"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210116', 'SLAM算法开发与部署经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖SLAM算法开发与部署核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1X4D6J2004"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210117', '模型部署与服务化上线经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖模型部署与服务化上线核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1XJSGILG2Y"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210118', '具身智能算法研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖具身智能算法研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1Y2ITY6BJG"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210119', '语音识别算法研发经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖语音识别算法研发核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1YT1M1MDAI"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210120', 'AI解决方案架构设计经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖AI解决方案架构设计核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-1ZH7USXARR"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210121', '计算机视觉工程落地经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖计算机视觉工程落地核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-23LEVGF3YY"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210122', '风控算法建模与迭代经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖风控算法建模与迭代核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-N8QXVGJGP"]', 'MINED', NULL, 1, 2, '[998000010]'),
  ('EXP210123', '强化学习算法研究经验', '[]', 'EXPERIENCE', '{"scope":"任职于人工智能行业相关职位","evidence_criteria":["简历任职记录覆盖强化学习算法研究核心职责","持续时间满足区间要求"],"exclusions":["实习/培训不计入"],"auto_apply":false}', '["JC-NZE4T1EKD"]', 'MINED', NULL, 1, 2, '[998000010]');
COMMIT;
-- [REVIEW] EXP210094 大模型分布式训练优化经验 待人工复核
-- [REVIEW] EXP210095 机器人控制算法开发落地经验 待人工复核
-- [REVIEW] EXP210096 大模型训练系统研发经验 待人工复核
-- [REVIEW] EXP210097 大模型推理服务优化经验 待人工复核
-- [REVIEW] EXP210098 AI平台运维与GPU集群管理经验 待人工复核
-- [REVIEW] EXP210099 大模型Infra系统建设经验 待人工复核
-- [REVIEW] EXP210100 AI算法研究与论文复现经验 待人工复核
-- [REVIEW] EXP210101 大模型应用研发与落地经验 待人工复核
-- [REVIEW] EXP210102 大模型行业解决方案交付经验 待人工复核
-- [REVIEW] EXP210103 多模态数据标注与质检经验 待人工复核
-- [REVIEW] EXP210104 机器学习模型工程化落地经验 待人工复核
-- [REVIEW] EXP210105 大模型数据清洗与治理经验 待人工复核
-- [REVIEW] EXP210106 大模型算法训练与评测经验 待人工复核
-- [REVIEW] EXP210107 视频推荐算法迭代经验 待人工复核
-- [REVIEW] EXP210108 AI产品需求与落地推进经验 待人工复核
-- [REVIEW] EXP210109 标注算法与数据闭环建设经验 待人工复核
-- [REVIEW] EXP210110 计算机视觉算法研发经验 待人工复核
-- [REVIEW] EXP210111 AI产品策略运营经验 待人工复核
-- [REVIEW] EXP210112 NLP算法研发与应用经验 待人工复核
-- [REVIEW] EXP210113 视觉算法研究与落地经验 待人工复核
-- [REVIEW] EXP210114 AIGC内容生成算法应用经验 待人工复核
-- [REVIEW] EXP210115 多模态算法研发经验 待人工复核
-- [REVIEW] EXP210116 SLAM算法开发与部署经验 待人工复核
-- [REVIEW] EXP210117 模型部署与服务化上线经验 待人工复核
-- [REVIEW] EXP210118 具身智能算法研发经验 待人工复核
-- [REVIEW] EXP210119 语音识别算法研发经验 待人工复核
-- [REVIEW] EXP210120 AI解决方案架构设计经验 待人工复核
-- [REVIEW] EXP210121 计算机视觉工程落地经验 待人工复核
-- [REVIEW] EXP210122 风控算法建模与迭代经验 待人工复核
-- [REVIEW] EXP210123 强化学习算法研究经验 待人工复核
