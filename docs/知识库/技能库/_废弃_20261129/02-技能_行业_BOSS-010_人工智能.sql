-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- =============================================================
-- 行业 BOSS-010 人工智能 技能树 | 2026-11-29 | 由 G1 行业×职能矩阵 Agent G1 构建
-- 结构：行业根节点(1) × 职能格(2) × 技能域(3) × 叶子技能(4)；已对主索引 27524 词条查重，命中即跳过不重复建词
-- 行业码: BOSS-010 | 国标等价: GB-65
-- =============================================================
-- BATCH: 行业 BOSS-010 人工智能 × 职能 行业根节点 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006201~SK006201 | 来源清单 | 覆盖: 行业技能树根节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006201', '人工智能行业技能域', '["AI行业技能"]', 'SKILL', NULL, '["数据/算法","研发/技术","产品"]', 'LLM_GEN', NULL, 1, 2, NULL);
COMMIT;
-- [REVIEW] SK006201 人工智能行业技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 机器学习工程 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006202~SK006320 | 来源清单
-- [910000098] 人工智能训练师国家职业技能标准（2021年版） | 人力资源社会保障部 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020211227626977039770.pdf | 覆盖: 学习范式与算法本体/模型评估与选择/优化与正则/经典业务建模约130词 | 缺口: 概率图模型推导级细节与学术前沿留后续批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006202', '机器学习工程业务域', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK006203', '学习范式与建模基础', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006202', 3, 2, NULL),
  ('SK006204', '监督学习建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006205', '无监督学习建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006206', '弱监督学习', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006207', '在线学习', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006208', '增量学习', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006209', '迁移学习方案', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006210', '序贯建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006211', '回归任务建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006212', '分类任务建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006213', '排序任务建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006214', '异常检测建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006215', '时序预测建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006216', '生存分析建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006217', '因果推断建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006218', '倾向得分匹配', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006219', '双重机器学习', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006220', 'Uplift 建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006221', '中介效应分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006222', '因果图构建', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006203', 4, 2, NULL),
  ('SK006223', '经典算法本体', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006202', 3, 2, NULL),
  ('SK006224', '逻辑回归调参', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006225', '决策树剪枝', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006226', '随机森林调参', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006227', '梯度提升树调参', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006228', 'XGBoost 实战', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006229', 'LightGBM 实战', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006230', 'AdaBoost 理解', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006231', 'K近邻调优', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006232', '支持向量机调参', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006233', '核方法选择', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006234', 'KMeans 聚类', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006235', '层次聚类', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006236', 'DBSCAN 聚类', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006237', '主成分分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006238', '因子分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006239', '线性判别分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006240', '独立成分分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006241', 't-SNE 可视化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006242', 'UMAP 降维', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006243', '自编码器降维', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006244', '隐马尔可夫模型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006245', '条件随机场', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006246', '最大熵模型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006247', '马尔可夫决策过程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006248', 'Q学习实现', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006249', '策略梯度入门', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006223', 4, 2, NULL),
  ('SK006250', '优化与正则化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006202', 3, 2, NULL),
  ('SK006251', '梯度下降变体选择', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006252', '学习率调度策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006253', 'Adam 优化器调参', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006254', 'SGD 动量调参', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006255', '权重衰减配置', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006256', '早停策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006257', 'Dropout 应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006258', '批归一化配置', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006259', '层归一化使用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006260', '数据增强策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006261', '标签平滑', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006262', '梯度裁剪', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006263', '损失函数选型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006264', '焦点损失应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006265', '对比损失设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006266', 'Triplet 损失', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006267', 'Stacking 融合', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006268', 'Blending 融合', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006269', '快照集成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006270', '测试时增强', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006271', '超参网格搜索', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006272', '贝叶斯优化调参', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006250', 4, 2, NULL),
  ('SK006273', '模型评估与业务校准', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006202', 3, 2, NULL),
  ('SK006274', '精确率召回率权衡', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006275', 'F1 调优', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006276', 'AUC 评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006277', 'PR 曲线分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006278', '概率校准', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006279', '等渗回归校准', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006280', '温度缩放', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006281', '业务代价敏感评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006282', '阈值策略选型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006283', '多分类评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006284', '回归评估指标', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006285', 'MAE MSE 对比', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006286', '分位数损失评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006287', '排序评估指标', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006288', 'NDCG 计算', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006289', 'MAP 评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006290', '基线模型对齐', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006291', '消融实验设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006292', '误差分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006293', '模型偏见检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006294', '公平性度量', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006295', '稳定性评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006273', 4, 2, NULL),
  ('SK006296', '业务算法落地', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006202', 3, 2, NULL),
  ('SK006297', '搜索排序模型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006298', '广告价值预估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006299', '用户流失预测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006300', '信用评分卡建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006301', '反欺诈规则挖掘', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006302', '销量预测模型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006303', '库存需求预测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006304', '动态定价算法', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006305', '拼车派单算法', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006306', '骑手调度算法', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006307', '路径规划优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006308', '仓储拣货优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006309', '缺陷分拣算法', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006310', '设备故障预测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006311', '能耗优化算法', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006312', '睡眠分期算法', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006313', '心电分类算法', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006314', '服药提醒策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006315', '内容质量分模型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006316', '低质内容识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006317', '标题党识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006318', '虚假流量识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006319', '异常账号检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL),
  ('SK006320', '关系网络挖掘', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006296', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006202 机器学习工程业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006203 学习范式与建模基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006204 监督学习建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006205 无监督学习建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006206 弱监督学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006207 在线学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006208 增量学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006209 迁移学习方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006210 序贯建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006211 回归任务建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006212 分类任务建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006213 排序任务建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006214 异常检测建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006215 时序预测建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006216 生存分析建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006217 因果推断建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006218 倾向得分匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006219 双重机器学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006220 Uplift 建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006221 中介效应分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006222 因果图构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006223 经典算法本体 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006224 逻辑回归调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006225 决策树剪枝 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006226 随机森林调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006227 梯度提升树调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006228 XGBoost 实战 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006229 LightGBM 实战 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006230 AdaBoost 理解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006231 K近邻调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006232 支持向量机调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006233 核方法选择 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006234 KMeans 聚类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006235 层次聚类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006236 DBSCAN 聚类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006237 主成分分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006238 因子分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006239 线性判别分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006240 独立成分分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006241 t-SNE 可视化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006242 UMAP 降维 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006243 自编码器降维 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006244 隐马尔可夫模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006245 条件随机场 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006246 最大熵模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006247 马尔可夫决策过程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006248 Q学习实现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006249 策略梯度入门 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006250 优化与正则化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006251 梯度下降变体选择 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006252 学习率调度策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006253 Adam 优化器调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006254 SGD 动量调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006255 权重衰减配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006256 早停策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006257 Dropout 应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006258 批归一化配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006259 层归一化使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006260 数据增强策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006261 标签平滑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006262 梯度裁剪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006263 损失函数选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006264 焦点损失应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006265 对比损失设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006266 Triplet 损失 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006267 Stacking 融合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006268 Blending 融合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006269 快照集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006270 测试时增强 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006271 超参网格搜索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006272 贝叶斯优化调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006273 模型评估与业务校准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006274 精确率召回率权衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006275 F1 调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006276 AUC 评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006277 PR 曲线分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006278 概率校准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006279 等渗回归校准 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006280 温度缩放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006281 业务代价敏感评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006282 阈值策略选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006283 多分类评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006284 回归评估指标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006285 MAE MSE 对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006286 分位数损失评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006287 排序评估指标 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006288 NDCG 计算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006289 MAP 评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006290 基线模型对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006291 消融实验设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006292 误差分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006293 模型偏见检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006294 公平性度量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006295 稳定性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006296 业务算法落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006297 搜索排序模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006298 广告价值预估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006299 用户流失预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006300 信用评分卡建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006301 反欺诈规则挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006302 销量预测模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006303 库存需求预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006304 动态定价算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006305 拼车派单算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006306 骑手调度算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006307 路径规划优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006308 仓储拣货优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006309 缺陷分拣算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006310 设备故障预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006311 能耗优化算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006312 睡眠分期算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006313 心电分类算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006314 服药提醒策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006315 内容质量分模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006316 低质内容识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006317 标题党识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006318 虚假流量识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006319 异常账号检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006320 关系网络挖掘 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 深度学习与大模型研发 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006321~SK006490 | 来源清单
-- [910000101] Hugging Face Transformers 文档 | Hugging Face | https://huggingface.co/docs/transformers/index
-- [910000102] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html | 覆盖: 网络架构与注意力/预训练与微调/训练并行与显存优化/大模型对齐与评测约150词 | 缺口: 多模态理论文献级细节留后续批次，本批聚焦工程研发口径
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006321', '深度学习与大模型研发', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK006322', '网络架构与机制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006321', 3, 2, NULL),
  ('SK006323', '卷积网络设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006324', '感受野分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006325', '残差连接应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006326', '空洞卷积使用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006327', '深度可分离卷积', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006328', '反卷积上采样', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006329', '循环网络结构', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006330', 'LSTM 门控机制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006331', 'GRU 应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006332', '双向循环结构', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006333', '序列到序列架构', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006334', '编码器解码器范式', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006335', '自注意力机制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006336', '多头注意力设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006337', '因果注意力掩码', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006338', '稀疏注意力', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006339', '线性注意力变体', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006340', '位置编码方案', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006341', '旋转位置编码', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006342', '相对位置编码', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006343', 'MoE 混合专家', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006344', '门控网络设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006345', '专家负载均衡', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006346', 'Transformer 变体选型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006347', '图神经网络入门', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006348', '消息传递机制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006349', '图卷积应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006350', '图池化策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006351', '动态图建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006352', '知识图谱嵌入', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006353', '神经辐射场入门', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006354', '扩散模型原理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006355', '去噪扩散训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006356', '流模型理解', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006357', '自回归生成建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006358', 'VAE 变分推断', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006322', 4, 2, NULL),
  ('SK006359', '预训练与表示学习', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006321', 3, 2, NULL),
  ('SK006360', '掩码语言建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006361', '下一句预测任务', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006362', '自回归预训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006363', '前缀语言建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006364', '去噪自编码预训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006365', '对比预训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006366', '图文对比预训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006367', '掩码图像建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006368', '视频预训练任务', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006369', '音频预训练任务', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006370', '词向量训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006371', '上下文词向量', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006372', '句向量表征', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006373', '段落向量表征', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006374', '跨语言表征', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006375', '领域自适应预训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006376', '继续预训练流程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006377', '语料配比设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006378', '分词器训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006379', 'BPE 词表构建', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006380', '词表扩充实践', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006381', '特殊标记设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006382', 'tokenizer 兼容处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006383', '模型检查点管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006359', 4, 2, NULL),
  ('SK006384', '微调与对齐训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006321', 3, 2, NULL),
  ('SK006385', 'QLoRA 微调', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006386', 'Adapter 微调', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006387', 'Prefix Tuning', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006388', 'Prompt Tuning', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006389', '指令数据构造', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006390', '自指令生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006391', '指令数据清洗', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006392', '多轮指令数据', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006393', '监督微调流程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006394', '灾难性遗忘缓解', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006395', 'RLHF 流程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006396', '偏好数据标注', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006397', 'PPO 训练实践', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006398', 'DPO 训练实践', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006399', 'GRPO 策略优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006400', '安全对齐数据', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006401', '拒绝样本构造', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006402', '越狱测试评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006403', '红队测试', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006404', '价值观对齐评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006405', '中文对齐评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006406', '领域微调方案', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006407', '法律语料微调', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006408', '医疗语料微调', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006409', '金融语料微调', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006410', '教育语料微调', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006411', '客服语料微调', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006384', 4, 2, NULL),
  ('SK006412', '训练工程与算力优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006321', 3, 2, NULL),
  ('SK006413', '数据并行训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006414', '张量并行训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006415', '流水线并行训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006416', '序列并行训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006417', 'ZeRO 优化器分片', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006418', '梯度检查点', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006419', 'BF16 训练配置', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006420', '梯度累积策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006421', '动态损失缩放', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006422', '通信量优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006423', '拓扑感知并行', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006424', '显存占用分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006425', '激活显存优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006426', '优化器状态卸载', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006427', 'CPU offload 策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006428', 'NVLink 通信调优', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006429', 'NCCL 调参', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006430', '断点续训机制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006431', '弹性训练容错', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006432', '训练任务编排', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006433', '训练吞吐测算', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006434', 'MFU 利用率分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006435', '训练稳定性排查', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006436', 'loss 尖刺处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006437', '梯度爆炸定位', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006438', '数值溢出排查', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006439', '随机种子管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006440', '训练曲线解读', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006441', '收敛性判断', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006412', 4, 2, NULL),
  ('SK006442', '推理部署与压缩', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006321', 3, 2, NULL),
  ('SK006443', '推理服务框架选型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006444', '静态批处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006445', '动态批处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006446', '连续批处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006447', 'KV 缓存管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006448', 'PagedAttention 应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006449', '模型量化部署', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006450', 'INT8 量化实践', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006451', 'INT4 量化实践', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006452', 'GPTQ 量化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006453', 'AWQ 量化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006454', 'SmoothQuant 量化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006455', '知识蒸馏压缩', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006456', '结构化剪枝', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006457', '非结构化剪枝', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006458', '低秩分解压缩', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006459', '投机解码', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006460', '推理吞吐压测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006461', '首字延迟优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006462', '生成速度优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006463', '长上下文推理优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006464', '上下文窗口扩展', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006465', '位置插值扩展', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006466', '显存池化调度', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006467', '多实例部署', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006468', '推理成本核算', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006469', '端侧推理部署', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006470', 'NPU 适配优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006471', '移动端推理框架', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006442', 4, 2, NULL),
  ('SK006472', '大模型评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006321', 3, 2, NULL),
  ('SK006473', '评测基准选型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006474', '通用能力评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006475', '数学能力评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006476', '代码能力评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006477', '长文本评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006478', '多语言评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006479', '幻觉率评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006480', '指令遵循评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006481', '安全评测集', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006482', '鲁棒性评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006483', '一致性评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006484', '人类偏好评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006485', '自动化评测脚本', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006486', 'LLM 当裁判评测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006487', '人工评测流程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006488', '评测集防污染', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006489', '胜率对比评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL),
  ('SK006490', '评测报告撰写', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006472', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006321 深度学习与大模型研发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006322 网络架构与机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006323 卷积网络设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006324 感受野分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006325 残差连接应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006326 空洞卷积使用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006327 深度可分离卷积 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006328 反卷积上采样 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006329 循环网络结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006330 LSTM 门控机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006331 GRU 应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006332 双向循环结构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006333 序列到序列架构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006334 编码器解码器范式 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006335 自注意力机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006336 多头注意力设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006337 因果注意力掩码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006338 稀疏注意力 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006339 线性注意力变体 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006340 位置编码方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006341 旋转位置编码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006342 相对位置编码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006343 MoE 混合专家 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006344 门控网络设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006345 专家负载均衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006346 Transformer 变体选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006347 图神经网络入门 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006348 消息传递机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006349 图卷积应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006350 图池化策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006351 动态图建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006352 知识图谱嵌入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006353 神经辐射场入门 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006354 扩散模型原理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006355 去噪扩散训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006356 流模型理解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006357 自回归生成建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006358 VAE 变分推断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006359 预训练与表示学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006360 掩码语言建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006361 下一句预测任务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006362 自回归预训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006363 前缀语言建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006364 去噪自编码预训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006365 对比预训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006366 图文对比预训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006367 掩码图像建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006368 视频预训练任务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006369 音频预训练任务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006370 词向量训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006371 上下文词向量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006372 句向量表征 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006373 段落向量表征 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006374 跨语言表征 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006375 领域自适应预训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006376 继续预训练流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006377 语料配比设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006378 分词器训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006379 BPE 词表构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006380 词表扩充实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006381 特殊标记设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006382 tokenizer 兼容处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006383 模型检查点管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006384 微调与对齐训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006385 QLoRA 微调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006386 Adapter 微调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006387 Prefix Tuning | LLM_GEN 待人工补充来源
-- [REVIEW] SK006388 Prompt Tuning | LLM_GEN 待人工补充来源
-- [REVIEW] SK006389 指令数据构造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006390 自指令生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006391 指令数据清洗 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006392 多轮指令数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006393 监督微调流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006394 灾难性遗忘缓解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006395 RLHF 流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006396 偏好数据标注 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006397 PPO 训练实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006398 DPO 训练实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006399 GRPO 策略优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006400 安全对齐数据 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006401 拒绝样本构造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006402 越狱测试评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006403 红队测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006404 价值观对齐评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006405 中文对齐评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006406 领域微调方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006407 法律语料微调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006408 医疗语料微调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006409 金融语料微调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006410 教育语料微调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006411 客服语料微调 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006412 训练工程与算力优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006413 数据并行训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006414 张量并行训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006415 流水线并行训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006416 序列并行训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006417 ZeRO 优化器分片 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006418 梯度检查点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006419 BF16 训练配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006420 梯度累积策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006421 动态损失缩放 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006422 通信量优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006423 拓扑感知并行 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006424 显存占用分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006425 激活显存优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006426 优化器状态卸载 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006427 CPU offload 策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006428 NVLink 通信调优 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006429 NCCL 调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006430 断点续训机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006431 弹性训练容错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006432 训练任务编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006433 训练吞吐测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006434 MFU 利用率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006435 训练稳定性排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006436 loss 尖刺处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006437 梯度爆炸定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006438 数值溢出排查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006439 随机种子管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006440 训练曲线解读 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006441 收敛性判断 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006442 推理部署与压缩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006443 推理服务框架选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006444 静态批处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006445 动态批处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006446 连续批处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006447 KV 缓存管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006448 PagedAttention 应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006449 模型量化部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006450 INT8 量化实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006451 INT4 量化实践 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006452 GPTQ 量化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006453 AWQ 量化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006454 SmoothQuant 量化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006455 知识蒸馏压缩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006456 结构化剪枝 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006457 非结构化剪枝 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006458 低秩分解压缩 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006459 投机解码 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006460 推理吞吐压测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006461 首字延迟优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006462 生成速度优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006463 长上下文推理优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006464 上下文窗口扩展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006465 位置插值扩展 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006466 显存池化调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006467 多实例部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006468 推理成本核算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006469 端侧推理部署 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006470 NPU 适配优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006471 移动端推理框架 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006472 大模型评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006473 评测基准选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006474 通用能力评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006475 数学能力评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006476 代码能力评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006477 长文本评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006478 多语言评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006479 幻觉率评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006480 指令遵循评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006481 安全评测集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006482 鲁棒性评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006483 一致性评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006484 人类偏好评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006485 自动化评测脚本 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006486 LLM 当裁判评测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006487 人工评测流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006488 评测集防污染 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006489 胜率对比评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006490 评测报告撰写 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 自然语言处理 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006491~SK006574 | 来源清单
-- [910000101] Hugging Face Transformers 文档 | Hugging Face | https://huggingface.co/docs/transformers/index | 覆盖: 文本理解与生成任务/信息抽取/对话与知识工程约120词 | 缺口: 机器翻译学术前沿与小语种资源留后续批次
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006491', '自然语言处理业务域', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK006492', '文本理解任务', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006491', 3, 2, NULL),
  ('SK006493', '文本分类落地', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006494', '情感分析建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006495', '细粒度情感分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006496', '方面级情感抽取', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006497', '意图分类模型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006498', '关键词抽取', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006499', '短语挖掘', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006500', '新词发现', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006501', '语义匹配模型', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006502', '段落排序', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006503', '阅读理解建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006504', '抽取式问答', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006505', '完形填空任务', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006506', '指代消解', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006507', '嵌套实体识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006508', '词性标注', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006509', '句法分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006510', '依存句法应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006511', '语义角色标注', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006512', '成分句法分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006513', '文本纠错', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006514', '拼写检查', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006515', '语法纠错', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006516', '敏感词识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006517', '文本反垃圾', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006518', '辱骂检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006519', '标题党检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006492', 4, 2, NULL),
  ('SK006520', '信息抽取与知识工程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006491', 3, 2, NULL),
  ('SK006521', '实体抽取标注', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006522', '关系抽取建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006523', '事件抽取建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006524', '属性抽取', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006525', '槽位填充', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006526', '表格理解', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006527', '文档信息抽取', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006528', '票据识别抽取', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006529', '合同要素抽取', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006530', '简历解析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006531', '舆情要素抽取', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006532', '商品属性抽取', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006533', '知识图谱建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006534', '本体设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006535', '实体对齐', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006536', '实体链接', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006537', '关系推理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006538', '图谱补全', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006539', '图谱查询语言', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006540', '图谱可视化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006541', '图谱问答', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006542', '事理图谱构建', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006543', '常识知识库', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006544', '行业知识库构建', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006520', 4, 2, NULL),
  ('SK006545', '文本生成与对话系统', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006491', 3, 2, NULL),
  ('SK006546', '抽取式摘要', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006547', '生成式摘要', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006548', '长文摘要分段', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006549', '标题生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006550', '文案生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006551', '报告自动生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006552', '商品文案生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006553', '营销文案生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006554', 'SEO 文案生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006555', '邮件生成助手', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006556', '公文写作辅助', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006557', '对话管理设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006558', '对话状态跟踪', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006559', '槽位管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006560', '多轮对话策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006561', '任务型对话系统', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006562', '闲聊机器人', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006563', '知识库问答', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006564', '表格问答', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006565', '多跳问答', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006566', '混合检索问答', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006567', '回答置信度评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006568', '拒答策略设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006569', '风格控制生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006570', '长度控制生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006571', '格式约束输出', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006572', 'JSON 结构化输出', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006573', '函数调用生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL),
  ('SK006574', '代码生成辅助', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006545', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006491 自然语言处理业务域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006492 文本理解任务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006493 文本分类落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006494 情感分析建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006495 细粒度情感分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006496 方面级情感抽取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006497 意图分类模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006498 关键词抽取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006499 短语挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006500 新词发现 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006501 语义匹配模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006502 段落排序 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006503 阅读理解建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006504 抽取式问答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006505 完形填空任务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006506 指代消解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006507 嵌套实体识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006508 词性标注 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006509 句法分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006510 依存句法应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006511 语义角色标注 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006512 成分句法分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006513 文本纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006514 拼写检查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006515 语法纠错 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006516 敏感词识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006517 文本反垃圾 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006518 辱骂检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006519 标题党检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006520 信息抽取与知识工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006521 实体抽取标注 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006522 关系抽取建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006523 事件抽取建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006524 属性抽取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006525 槽位填充 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006526 表格理解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006527 文档信息抽取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006528 票据识别抽取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006529 合同要素抽取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006530 简历解析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006531 舆情要素抽取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006532 商品属性抽取 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006533 知识图谱建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006534 本体设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006535 实体对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006536 实体链接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006537 关系推理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006538 图谱补全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006539 图谱查询语言 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006540 图谱可视化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006541 图谱问答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006542 事理图谱构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006543 常识知识库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006544 行业知识库构建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006545 文本生成与对话系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006546 抽取式摘要 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006547 生成式摘要 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006548 长文摘要分段 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006549 标题生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006550 文案生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006551 报告自动生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006552 商品文案生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006553 营销文案生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006554 SEO 文案生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006555 邮件生成助手 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006556 公文写作辅助 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006557 对话管理设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006558 对话状态跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006559 槽位管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006560 多轮对话策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006561 任务型对话系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006562 闲聊机器人 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006563 知识库问答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006564 表格问答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006565 多跳问答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006566 混合检索问答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006567 回答置信度评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006568 拒答策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006569 风格控制生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006570 长度控制生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006571 格式约束输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006572 JSON 结构化输出 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006573 函数调用生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006574 代码生成辅助 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 计算机视觉 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006575~SK006654 | 来源清单
-- [910000102] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html | 覆盖: 检测分割识别/图像生成/视频理解/行业视觉应用约120词 | 缺口: 医学影像与遥感专业细分留医疗等行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006575', '计算机视觉', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK006576', '检测与分割', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006575', 3, 2, NULL),
  ('SK006577', '目标检测建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006578', '小目标检测优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006579', '密集目标检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006580', '旋转框检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006581', '3D 目标检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006582', '点云目标检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006583', '语义分割建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006584', '实例分割建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006585', '全景分割应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006586', '图像抠图', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006587', '边缘检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006588', '显著性检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006589', '变化检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006590', '缺陷检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006591', '表面瑕疵检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006592', '异物检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006593', '安全帽检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006594', '区域入侵检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006595', '火焰烟雾检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006596', '违停识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006597', '车流统计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006598', '人流密度估计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006599', '姿态估计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006576', 4, 2, NULL),
  ('SK006600', '识别与检索', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006575', 3, 2, NULL),
  ('SK006601', '图像分类落地', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006602', '细粒度分类', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006603', 'Logo 识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006604', '地标识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006605', '菜品识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006606', '植物识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006607', '人脸检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006608', '人脸比对', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006609', '人脸活体检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006610', '人脸聚类', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006611', '行人重识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006612', '人体属性识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006613', '车牌识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006614', '票据 OCR', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006615', '通用文字识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006616', '手写文字识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006617', '表格文字还原', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006618', '版面分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006619', '条码识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006620', '二维码解析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006621', '印章识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006622', '签名核验', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006623', '图像哈希检索', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL),
  ('SK006624', '以图搜图工程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006600', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006625', '视频与生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006575', 3, 2, NULL),
  ('SK006626', '视频分类', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006627', '视频摘要', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006628', '精彩片段识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006629', '镜头边界检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006630', '视频目标跟踪', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006631', '多目标跟踪', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006632', '视频行为识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006633', '动作检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006634', '视频质检', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006635', '慢动作生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006636', '视频插帧', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006637', '视频超分辨率', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006638', '图像去噪', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006639', '图像修复', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006640', '图像增强', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006641', '低光增强', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006642', '去雾去雨', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006643', '超分辨率重建', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006644', '图生图应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006645', '可控文生图', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006646', 'LoRA 风格训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006647', '图像局部重绘', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006648', '扩图应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006649', '文生视频应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006650', '图生视频应用', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006651', '数字人驱动', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006652', '口型同步', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006653', '表情迁移', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL),
  ('SK006654', '动作迁移', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006625', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006575 计算机视觉 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006576 检测与分割 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006577 目标检测建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006578 小目标检测优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006579 密集目标检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006580 旋转框检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006581 3D 目标检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006582 点云目标检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006583 语义分割建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006584 实例分割建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006585 全景分割应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006586 图像抠图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006587 边缘检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006588 显著性检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006589 变化检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006590 缺陷检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006591 表面瑕疵检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006592 异物检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006593 安全帽检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006594 区域入侵检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006595 火焰烟雾检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006596 违停识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006597 车流统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006598 人流密度估计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006599 姿态估计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006600 识别与检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006601 图像分类落地 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006602 细粒度分类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006603 Logo 识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006604 地标识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006605 菜品识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006606 植物识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006607 人脸检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006608 人脸比对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006609 人脸活体检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006610 人脸聚类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006611 行人重识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006612 人体属性识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006613 车牌识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006614 票据 OCR | LLM_GEN 待人工补充来源
-- [REVIEW] SK006615 通用文字识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006616 手写文字识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006617 表格文字还原 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006618 版面分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006619 条码识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006620 二维码解析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006621 印章识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006622 签名核验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006623 图像哈希检索 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006624 以图搜图工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006625 视频与生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006626 视频分类 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006627 视频摘要 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006628 精彩片段识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006629 镜头边界检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006630 视频目标跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006631 多目标跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006632 视频行为识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006633 动作检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006634 视频质检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006635 慢动作生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006636 视频插帧 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006637 视频超分辨率 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006638 图像去噪 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006639 图像修复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006640 图像增强 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006641 低光增强 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006642 去雾去雨 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006643 超分辨率重建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006644 图生图应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006645 可控文生图 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006646 LoRA 风格训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006647 图像局部重绘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006648 扩图应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006649 文生视频应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006650 图生视频应用 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006651 数字人驱动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006652 口型同步 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006653 表情迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006654 动作迁移 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 语音智能 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006655~SK006704 | 来源清单
-- [910000098] 人工智能训练师国家职业技能标准（2021年版） | 人力资源社会保障部 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020211227626977039770.pdf | 覆盖: 识别合成唤醒/语音翻译/声纹与通话分析约90词 | 缺口: 音频编解码底层归通信行业文件，本批聚焦语音 AI 能力
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006655', '语音智能', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK006656', '语音识别工程', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006655', 3, 2, NULL),
  ('SK006657', '流式语音识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006658', '离线语音转写', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006659', '端点检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006660', '热词优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006661', '方言识别适配', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006662', '中英混说识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006663', '会议转写', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006664', '庭审转写', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006665', '医疗语音录入', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006666', '客服通话转写', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006667', '语音质检转写', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006668', '识别错误率评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006669', '转写文本规整', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006670', '标点恢复', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006671', '数字规整化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006672', '说话人分离', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006673', '说话人日志', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006656', 4, 2, NULL),
  ('SK006674', '语音合成与交互', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006655', 3, 2, NULL),
  ('SK006675', '语音合成建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006676', '个性化音色定制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006677', '情感语音合成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006678', '多语种合成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006679', '朗读韵律控制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006680', '语速语调调节', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006681', '数字人配音', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006682', '短视频配音', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006683', '客服机器人语音', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006684', '外呼机器人语音', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006685', '语音提示音设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006686', '语音唤醒词', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006687', '免唤醒交互', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006688', '打断处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006689', '降噪前端处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006690', '回声消除联动', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006691', '全双工对话', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006674', 4, 2, NULL),
  ('SK006692', '声纹与语音分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006655', 3, 2, NULL),
  ('SK006693', '声纹注册', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006694', '声纹比对', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006695', '声纹防欺诈', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006696', '话者年龄估计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006697', '性别识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006698', '情绪语音识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006699', '通话意图识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006700', '坐席话术合规检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006701', '沉默率分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006702', '语速分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006703', '插话率分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL),
  ('SK006704', '通话摘要生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006692', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006655 语音智能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006656 语音识别工程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006657 流式语音识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006658 离线语音转写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006659 端点检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006660 热词优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006661 方言识别适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006662 中英混说识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006663 会议转写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006664 庭审转写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006665 医疗语音录入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006666 客服通话转写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006667 语音质检转写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006668 识别错误率评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006669 转写文本规整 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006670 标点恢复 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006671 数字规整化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006672 说话人分离 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006673 说话人日志 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006674 语音合成与交互 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006675 语音合成建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006676 个性化音色定制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006677 情感语音合成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006678 多语种合成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006679 朗读韵律控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006680 语速语调调节 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006681 数字人配音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006682 短视频配音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006683 客服机器人语音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006684 外呼机器人语音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006685 语音提示音设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006686 语音唤醒词 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006687 免唤醒交互 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006688 打断处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006689 降噪前端处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006690 回声消除联动 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006691 全双工对话 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006692 声纹与语音分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006693 声纹注册 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006694 声纹比对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006695 声纹防欺诈 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006696 话者年龄估计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006697 性别识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006698 情绪语音识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006699 通话意图识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006700 坐席话术合规检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006701 沉默率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006702 语速分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006703 插话率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006704 通话摘要生成 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 AI 基础设施与MLOps | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006705~SK006771 | 来源清单
-- [910000102] PyTorch 官方文档 | PyTorch Foundation | https://pytorch.org/docs/stable/index.html | 覆盖: 算力与集群/训练平台/特征与样本平台/模型仓库与流水线约110词 | 缺口: 通用容器编排细节归 BOSS-011 云计算文件，本批聚焦 AI 平台层
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006705', 'AI 基础设施与MLOps', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK006706', '算力与集群管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006705', 3, 2, NULL),
  ('SK006707', 'GPU 资源池化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006708', '显卡分时调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006709', 'vGPU 切分', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006710', 'RDMA 网络配置', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006711', '参数面网络优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006712', '存储带宽评估', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006713', '算力利用率度量', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006714', '空闲算力回收', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006715', '训练任务排队策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006716', '优先级抢占调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006717', '多租户配额', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006718', '算力成本分摊', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006719', '国产算力适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006720', '昇腾迁移适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006721', '海光生态适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006722', '寒武纪适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006723', '算子开发适配', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006724', '异构集群纳管', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006725', '故障卡巡检', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006726', '掉卡检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006727', '显卡温度监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006728', 'ECC 错误处理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006729', '机房液冷配合', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006730', '功率封顶策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006706', 4, 2, NULL),
  ('SK006731', '训练与特征平台', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006705', 3, 2, NULL),
  ('SK006732', '一站式训练平台', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006733', '实验管理平台', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006734', '超参搜索服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006735', '分布式训练接入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006736', '训练作业监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006737', '可视化调参', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006738', '在线特征服务', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006739', '特征复用目录', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006740', '特征权限管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006741', '特征监控告警', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006742', '样本仓库', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006743', '标注平台对接', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006744', '数据版本管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006745', '数据集血缘', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006746', '数据集巡检', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006747', '训练数据准入', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006748', '数据合规审查', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006731', 4, 2, NULL),
  ('SK006749', 'MLOps 与模型资产', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006705', 3, 2, NULL),
  ('SK006750', '模型仓库管理', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006751', '模型版本对比', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006752', '模型卡撰写', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006753', '模型上线流水线', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006754', '灰度发布模型', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006755', '模型AB切换', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006756', '模型性能监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006757', '数据漂移告警', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006758', '概念漂移检测', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006759', '预测分布监控', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006760', '推理服务编排', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006761', '多模型级联', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006762', '模型路由网关', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006763', '请求限流策略', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006764', '缓存命中优化', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006765', 'GPU 推理调度', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006766', 'CI/CD 模型集成', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006767', '自动重训触发', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006768', '评估门禁', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006769', '模型退役流程', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006770', '资产盘点报表', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL),
  ('SK006771', '审计追踪日志', '[]', 'SKILL', NULL, '["研发/技术"]', 'LLM_GEN', 'SK006749', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006705 AI 基础设施与MLOps | LLM_GEN 待人工补充来源
-- [REVIEW] SK006706 算力与集群管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006707 GPU 资源池化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006708 显卡分时调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006709 vGPU 切分 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006710 RDMA 网络配置 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006711 参数面网络优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006712 存储带宽评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006713 算力利用率度量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006714 空闲算力回收 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006715 训练任务排队策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006716 优先级抢占调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006717 多租户配额 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006718 算力成本分摊 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006719 国产算力适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006720 昇腾迁移适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006721 海光生态适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006722 寒武纪适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006723 算子开发适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006724 异构集群纳管 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006725 故障卡巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006726 掉卡检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006727 显卡温度监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006728 ECC 错误处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006729 机房液冷配合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006730 功率封顶策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006731 训练与特征平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006732 一站式训练平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006733 实验管理平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006734 超参搜索服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006735 分布式训练接入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006736 训练作业监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006737 可视化调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006738 在线特征服务 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006739 特征复用目录 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006740 特征权限管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006741 特征监控告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006742 样本仓库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006743 标注平台对接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006744 数据版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006745 数据集血缘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006746 数据集巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006747 训练数据准入 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006748 数据合规审查 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006749 MLOps 与模型资产 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006750 模型仓库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006751 模型版本对比 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006752 模型卡撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006753 模型上线流水线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006754 灰度发布模型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006755 模型AB切换 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006756 模型性能监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006757 数据漂移告警 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006758 概念漂移检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006759 预测分布监控 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006760 推理服务编排 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006761 多模型级联 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006762 模型路由网关 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006763 请求限流策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006764 缓存命中优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006765 GPU 推理调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006766 CI/CD 模型集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006767 自动重训触发 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006768 评估门禁 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006769 模型退役流程 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006770 资产盘点报表 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006771 审计追踪日志 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 AI 数据服务与标注 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006772~SK006839 | 来源清单
-- [910000098] 人工智能训练师国家职业技能标准（2021年版） | 人力资源社会保障部 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020211227626977039770.pdf | 覆盖: 采集与标注规范/质检与交付/众包管理约90词，流程对齐人工智能训练师国标数据标注员工种 | 缺口: 地图测绘等专业标注留对应行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006772', 'AI 数据服务与标注', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK006773', '数据采集与处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006772', 3, 2, '[910000098]'),
  ('SK006774', '数据采集方案', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006775', '采集设备选型', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006776', '采集场景脚本', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006777', '知情同意管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006778', '样本均衡设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006779', '采集环境覆盖', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006780', '原始数据清洗', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006781', '重复数据剔除', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006782', '无效样本过滤', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006783', '数据脱敏处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006784', '格式统一转换', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006785', '元信息登记', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006786', '语料采集管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006787', '对话语料清洗', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006788', '语料质量评级', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006789', '语料脱敏规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006790', '个人信息的去标识', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006773', 4, 2, '[910000098]'),
  ('SK006791', '标注规范设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006772', 3, 2, '[910000098]'),
  ('SK006792', '标注规则编写', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006793', '标注类别体系', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006794', '边界案例界定', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006795', '标注示例库', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006796', '负样本定义', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006797', '标注难度分级', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006798', '图像框选规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006799', '多边形描边规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006800', '关键点标注规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006801', '文本实体标注规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006802', '关系标注规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006803', '对话意图标注规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006804', '语音转写标注规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006805', '音段切分规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006806', '视频跟踪标注规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006807', '3D 点云标注规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006808', '连续帧关联规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006809', '问答对构造规范', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006791', 4, 2, '[910000098]'),
  ('SK006810', '标注质检与交付', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006772', 3, 2, '[910000098]'),
  ('SK006811', '标注质检抽样', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006812', '双标一致性检验', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006813', '仲裁判定流程', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006814', '交叉互检机制', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006815', '质检通过率统计', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006816', '标注进度跟踪', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006817', '工时效率统计', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006818', '人效成本核算', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006819', '交付验收标准', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006820', '验收报告撰写', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006821', '问题数据回炉', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006822', '预标注模型辅助', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006823', '机标人校流程', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006824', '自动质检脚本', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006825', '标注工具选型', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006826', '标注平台配置', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006827', '插件脚本定制', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006810', 4, 2, '[910000098]'),
  ('SK006828', '标注团队与众包管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006772', 3, 2, '[910000098]'),
  ('SK006829', '标注员培训考核', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]'),
  ('SK006830', '上岗认证管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]'),
  ('SK006831', '标注团队分组', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]'),
  ('SK006832', '项目排班管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]'),
  ('SK006833', '众包任务拆分', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]'),
  ('SK006834', '众包平台运营', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]'),
  ('SK006835', '众包质量控制', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]'),
  ('SK006836', '作弊行为识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]'),
  ('SK006837', '计件薪酬核算', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]'),
  ('SK006838', '产能预估', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]'),
  ('SK006839', '标注需求沟通', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006828', 4, 2, '[910000098]');
COMMIT;
-- [REVIEW] SK006772 AI 数据服务与标注 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 智能训练与系统调优 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006840~SK006898 | 来源清单
-- [910000098] 人工智能训练师国家职业技能标准（2021年版） | 人力资源社会保障部 | http://114.255.111.180/xxgk2020/fdzdgknr/rcrs_4225/jnrc/202112/W020211227626977039770.pdf | 覆盖: 业务分析/参数配置/训练执行/性能跟踪/系统运维约100词，对齐人工智能训练师国标主工种 | 缺口: 底层算法研发归算法格子，本批聚焦训练师岗位的落地调优口径
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006840', '智能训练与系统调优', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK006841', '业务分析与需求转化', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006840', 3, 2, '[910000098]'),
  ('SK006842', '智能需求梳理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006843', '业务流程拆解', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006844', '可行性评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006845', '数据现状盘点', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006846', '指标定义对齐', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006847', '效果预期管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006848', '行业方案调研', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006849', '竞品能力对比', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006850', '落地路径规划', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006851', '投入产出测算', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006852', '试点方案设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006853', '推广策略制定', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006841', 4, 2, '[910000098]'),
  ('SK006854', '算法参数设置与训练执行', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006840', 3, 2, '[910000098]'),
  ('SK006855', '参数配置管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006856', '超参数调整', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006857', '训练数据准备', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006858', '数据集切分配置', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006859', '训练任务启动', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006860', '训练过程监控', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006861', '中断续训操作', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006862', '训练日志分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006863', '过拟合识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006864', '欠拟合调整', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006865', '验证集指标跟踪', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006866', '模型选型对比', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006867', '模型融合配置', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006868', '阈值调优', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006869', '误报漏报权衡', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006870', '场景化调参', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006871', 'Badcase 归因', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006872', '迭代优化记录', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006854', 4, 2, '[910000098]'),
  ('SK006873', '性能测试与效果跟踪', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006840', 3, 2, '[910000098]'),
  ('SK006874', '效果验收测试', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006875', '线上效果监控', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006876', '指标看板维护', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006877', '周期效果报告', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006878', '用户反馈收集', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006879', 'badcase 标注回流', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006880', '样本回流机制', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006881', '定期重训评估', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006882', '模型退化预警', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006883', '版本效果对比', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006884', 'A/B 验证组织', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006885', '业务方汇报', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006873', 4, 2, '[910000098]'),
  ('SK006886', '智能系统运维业务域', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006840', 3, 2, '[910000098]'),
  ('SK006887', '模型服务巡检', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]'),
  ('SK006888', '服务可用性保障', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]'),
  ('SK006889', '异常告警处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]');
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006890', '降级预案执行', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]'),
  ('SK006891', '容量水位跟踪', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]'),
  ('SK006892', '故障工单处理', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]'),
  ('SK006893', '服务配置变更', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]'),
  ('SK006894', '接口联调支持', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]'),
  ('SK006895', '日志排查分析', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]'),
  ('SK006896', '升级发布验证', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]'),
  ('SK006897', '回滚操作执行', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]'),
  ('SK006898', '运维文档维护', '[]', 'SKILL', NULL, '["数据/算法"]', 'MINED', 'SK006886', 4, 2, '[910000098]');
COMMIT;
-- [REVIEW] SK006840 智能训练与系统调优 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 AI 产品管理 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006899~SK006956 | 来源清单
-- [910000100] Artificial Intelligence Index Report | Stanford HAI | https://aiindex.stanford.edu/report/ | 覆盖: AI 产品规划/能力包装/效果与体验权衡/落地推进约100词 | 缺口: 通用产品方法论已由 BOSS-001 产品格覆盖，本批聚焦 AI 特有产品问题
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006899', 'AI 产品管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK006900', 'AI 产品规划', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006899', 3, 2, NULL),
  ('SK006901', 'AI 能力盘点', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006902', '技术可行性评估', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006903', '数据可行性评估', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006904', '模型选型评估', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006905', '自研与采购决策', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006906', '成本收益测算', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006907', 'AI 场景挖掘', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006908', '高频场景优先级', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006909', '痛点技术匹配', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006910', '竞品 AI 功能拆解', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006911', '行业 AI 案例研究', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006912', '技术成熟度评估', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006913', '产品 Roadmap 制定', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006914', 'MVP 验证设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006915', '灰度开放策略', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006916', '商业化模式设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006917', '按调用量计费', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006918', '订阅制 AI 功能', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006900', 4, 2, NULL),
  ('SK006919', '效果与体验设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006899', 3, 2, NULL),
  ('SK006920', '准确率体验权衡', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006921', '置信度展示设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006922', '不确定交互设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006923', '兜底策略设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006924', '人工接管机制', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006925', '纠错反馈闭环', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006926', '用户预期管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006927', '能力边界声明', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006928', '示例引导设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006929', '空态与失败态设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006930', '响应时长体验', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006931', '生成等待动效', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006932', '可解释性设计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006933', '依据引用展示', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006934', '风险提示规范', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006935', '内容标识规范', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006936', '水印标识方案', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006937', '举报纠错入口', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006919', 4, 2, NULL),
  ('SK006938', '落地与增长', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006899', 3, 2, NULL),
  ('SK006939', '埋点效果分析', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006940', '采纳率分析', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006941', '修正率统计', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006942', '留存影响评估', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006943', '提示词模板库', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006944', '场景模板运营', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006945', '用户教育内容', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006946', '帮助文档编写', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006947', '最佳实践案例', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006948', '客户反馈归纳', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006949', '需求池迭代管理', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006950', '版本发布节奏', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006951', 'AI 功能合规评估', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006952', '隐私影响评估', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006953', '数据授权链路', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006954', '模型能力宣传审核', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006955', '夸大宣传规避', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL),
  ('SK006956', '行业展会演示', '[]', 'SKILL', NULL, '["产品"]', 'LLM_GEN', 'SK006938', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006899 AI 产品管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006900 AI 产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006901 AI 能力盘点 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006902 技术可行性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006903 数据可行性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006904 模型选型评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006905 自研与采购决策 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006906 成本收益测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006907 AI 场景挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006908 高频场景优先级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006909 痛点技术匹配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006910 竞品 AI 功能拆解 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006911 行业 AI 案例研究 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006912 技术成熟度评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006913 产品 Roadmap 制定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006914 MVP 验证设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006915 灰度开放策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006916 商业化模式设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006917 按调用量计费 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006918 订阅制 AI 功能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006919 效果与体验设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006920 准确率体验权衡 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006921 置信度展示设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006922 不确定交互设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006923 兜底策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006924 人工接管机制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006925 纠错反馈闭环 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006926 用户预期管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006927 能力边界声明 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006928 示例引导设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006929 空态与失败态设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006930 响应时长体验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006931 生成等待动效 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006932 可解释性设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006933 依据引用展示 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006934 风险提示规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006935 内容标识规范 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006936 水印标识方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006937 举报纠错入口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006938 落地与增长 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006939 埋点效果分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006940 采纳率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006941 修正率统计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006942 留存影响评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006943 提示词模板库 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006944 场景模板运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006945 用户教育内容 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006946 帮助文档编写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006947 最佳实践案例 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006948 客户反馈归纳 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006949 需求池迭代管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006950 版本发布节奏 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006951 AI 功能合规评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006952 隐私影响评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006953 数据授权链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006954 模型能力宣传审核 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006955 夸大宣传规避 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006956 行业展会演示 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 AI 解决方案与交付 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK006957~SK007003 | 来源清单
-- [910000100] Artificial Intelligence Index Report | Stanford HAI | https://aiindex.stanford.edu/report/ | 覆盖: 售前方案/PoC 验证/交付实施/客户成功约90词 | 缺口: 行业定制方案细节留对应行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK006957', 'AI 解决方案与交付', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK006958', '售前与方案设计', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006957', 3, 2, NULL),
  ('SK006959', 'AI 方案架构设计', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006960', '技术方案书撰写', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006961', '方案报价测算', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006962', '竞品方案应对', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006963', '标书技术应答', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006964', '讲标演示准备', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006965', 'Demo 演示制作', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006966', '高管汇报沟通', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006967', '技术交流主持', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006968', '数据可用性评估', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006969', '算力需求估算', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006970', '实施周期承诺', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006971', '风险条款识别', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006972', '合同技术附件', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006973', '验收标准约定', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006958', 4, 2, NULL),
  ('SK006974', 'PoC 与交付实施', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006957', 3, 2, NULL),
  ('SK006975', 'PoC 目标定义', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006976', 'PoC 数据准备', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006977', 'PoC 评测口径', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006978', 'PoC 结果报告', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006979', '基线对比实验', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006980', '成功阈值谈判', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006981', '项目实施计划', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006982', '联调对接推进', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006983', '数据接入实施', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006984', '私有化部署交付', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006985', '环境适配调试', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006986', '性能调优交付', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006987', '压测验收支持', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006988', '培训赋能交付', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006989', '运维交接', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006990', '文档移交', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006991', '初验终验组织', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006974', 4, 2, NULL),
  ('SK006992', '客户成功与续约', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006957', 3, 2, NULL),
  ('SK006993', '使用深度巡检', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL),
  ('SK006994', '效果周期复盘', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL),
  ('SK006995', 'badcase 治理', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL),
  ('SK006996', '新场景挖掘', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL),
  ('SK006997', '扩容商机识别', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL),
  ('SK006998', '续约谈判支持', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL),
  ('SK006999', '价值量化报告', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL),
  ('SK007000', '标杆案例打磨', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL),
  ('SK007001', '客户答谢运营', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL),
  ('SK007002', '投诉升级处理', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL),
  ('SK007003', '技术顾问咨询', '[]', 'SKILL', NULL, '["销售","客户成功/售后"]', 'LLM_GEN', 'SK006992', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK006957 AI 解决方案与交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006958 售前与方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006959 AI 方案架构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006960 技术方案书撰写 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006961 方案报价测算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006962 竞品方案应对 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006963 标书技术应答 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006964 讲标演示准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006965 Demo 演示制作 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006966 高管汇报沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006967 技术交流主持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006968 数据可用性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006969 算力需求估算 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006970 实施周期承诺 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006971 风险条款识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006972 合同技术附件 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006973 验收标准约定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006974 PoC 与交付实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006975 PoC 目标定义 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006976 PoC 数据准备 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006977 PoC 评测口径 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006978 PoC 结果报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006979 基线对比实验 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006980 成功阈值谈判 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006981 项目实施计划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006982 联调对接推进 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006983 数据接入实施 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006984 私有化部署交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006985 环境适配调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006986 性能调优交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006987 压测验收支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006988 培训赋能交付 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006989 运维交接 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006990 文档移交 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006991 初验终验组织 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006992 客户成功与续约 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006993 使用深度巡检 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006994 效果周期复盘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006995 badcase 治理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006996 新场景挖掘 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006997 扩容商机识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006998 续约谈判支持 | LLM_GEN 待人工补充来源
-- [REVIEW] SK006999 价值量化报告 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007000 标杆案例打磨 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007001 客户答谢运营 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007002 投诉升级处理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007003 技术顾问咨询 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 自动驾驶与机器人智能 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK007004~SK007085 | 来源清单
-- [910000100] Artificial Intelligence Index Report | Stanford HAI | https://aiindex.stanford.edu/report/ | 覆盖: 感知融合/预测规控/仿真数据闭环/机器人智能约110词 | 缺口: 车规硬件与整车测试归汽车行业文件，本批聚焦智能算法侧
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007004', '自动驾驶与机器人智能', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK007005', '感知与多传感器融合', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007004', 3, 2, NULL),
  ('SK007006', '相机标定', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007007', '激光雷达标定', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007008', '多传感器外参标定', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007009', '时间同步对齐', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007010', '点云去地面', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007011', '点云聚类分割', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007012', '障碍物检测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007013', '红绿灯识别', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007014', '占用栅格预测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007015', '目标跟踪关联', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007016', '轨迹平滑滤波', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007017', '传感器融合策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007018', '前融合方案', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007019', '后融合方案', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007020', 'BEV 感知方案', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007021', '恶劣天气感知', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007022', '夜间感知优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007023', '隧道场景适配', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007024', '传感器失效降级', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007025', '感知冗余设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007005', 4, 2, NULL),
  ('SK007026', '预测与规划控制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007004', 3, 2, NULL),
  ('SK007027', '轨迹预测建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007028', '意图预测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007029', '交互博弈建模', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007030', '行为决策逻辑', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007031', '速度规划优化', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007032', '换道决策策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007033', '无保护左转策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007034', '窄路会车策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007035', '借道行驶逻辑', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007036', '泊车规划', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007037', '代客泊车方案', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007038', '横纵向控制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007039', '模型预测控制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007040', '纯跟踪算法', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007041', 'PID 控制调参', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007042', '规划控制仿真验证', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007043', '安全冗余设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007044', '最小风险策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007045', '接管策略设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007046', '远程接管平台', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007047', 'OTA 升级验证', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007048', '法规接口适配', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007026', 4, 2, NULL),
  ('SK007049', '数据闭环与仿真', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007004', 3, 2, NULL),
  ('SK007050', '影子模式采集', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007051', 'Corner Case 筛选', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007052', '自动标注流水线', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007053', '场景库建设', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL);
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007054', '场景切片管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007055', '难例挖掘策略', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007056', '仿真平台搭建', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007057', '场景泛化生成', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007058', '动力学仿真', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007059', '极端场景构造', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007060', '仿真回归测试', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007061', '实车数据回传', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007062', '数据脱敏回传', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007063', '云端训练管线', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007064', '版本迭代管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007065', '灰度车队验证', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007066', '数据闭环度量', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007049', 4, 2, NULL),
  ('SK007067', '机器人与具身智能', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007004', 3, 2, NULL),
  ('SK007068', 'SLAM 建图定位', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007069', '路径导航避障', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007070', '机械臂运动规划', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007071', '抓取位姿估计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007072', '力控装配调试', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007073', '视觉伺服控制', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007074', '多机调度算法', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007075', '仓储机器人调度', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007076', '配送机器人路径', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007077', '清洁机器人覆盖', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007078', '人机协作安全', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007079', '协作区域监测', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007080', '具身策略学习', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007081', '模仿学习训练', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007082', '强化学习训练仿真', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007083', 'sim2real 迁移', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007084', '技能库管理', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL),
  ('SK007085', '任务编排设计', '[]', 'SKILL', NULL, '["数据/算法"]', 'LLM_GEN', 'SK007067', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK007004 自动驾驶与机器人智能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007005 感知与多传感器融合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007006 相机标定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007007 激光雷达标定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007008 多传感器外参标定 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007009 时间同步对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007010 点云去地面 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007011 点云聚类分割 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007012 障碍物检测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007013 红绿灯识别 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007014 占用栅格预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007015 目标跟踪关联 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007016 轨迹平滑滤波 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007017 传感器融合策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007018 前融合方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007019 后融合方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007020 BEV 感知方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007021 恶劣天气感知 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007022 夜间感知优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007023 隧道场景适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007024 传感器失效降级 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007025 感知冗余设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007026 预测与规划控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007027 轨迹预测建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007028 意图预测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007029 交互博弈建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007030 行为决策逻辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007031 速度规划优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007032 换道决策策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007033 无保护左转策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007034 窄路会车策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007035 借道行驶逻辑 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007036 泊车规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007037 代客泊车方案 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007038 横纵向控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007039 模型预测控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007040 纯跟踪算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007041 PID 控制调参 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007042 规划控制仿真验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007043 安全冗余设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007044 最小风险策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007045 接管策略设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007046 远程接管平台 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007047 OTA 升级验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007048 法规接口适配 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007049 数据闭环与仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007050 影子模式采集 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007051 Corner Case 筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007052 自动标注流水线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007053 场景库建设 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007054 场景切片管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007055 难例挖掘策略 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007056 仿真平台搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007057 场景泛化生成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007058 动力学仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007059 极端场景构造 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007060 仿真回归测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007061 实车数据回传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007062 数据脱敏回传 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007063 云端训练管线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007064 版本迭代管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007065 灰度车队验证 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007066 数据闭环度量 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007067 机器人与具身智能 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007068 SLAM 建图定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007069 路径导航避障 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007070 机械臂运动规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007071 抓取位姿估计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007072 力控装配调试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007073 视觉伺服控制 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007074 多机调度算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007075 仓储机器人调度 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007076 配送机器人路径 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007077 清洁机器人覆盖 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007078 人机协作安全 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007079 协作区域监测 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007080 具身策略学习 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007081 模仿学习训练 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007082 强化学习训练仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007083 sim2real 迁移 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007084 技能库管理 | LLM_GEN 待人工补充来源
-- [REVIEW] SK007085 任务编排设计 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-010 人工智能 × 职能 AI 治理与合规 | 2026-11-29 | 行业码: BOSS-010、GB-65 | 编码区间 SK007086~SK007123 | 来源清单
-- [910000099] 生成式人工智能服务管理暂行办法 | 国家网信办等七部门 | https://www.cac.gov.cn/2023-07/13/c_1690898327029107.htm | 覆盖: 备案与评估/内容安全/伦理与公平/知识产权约80词，口径对齐生成式 AI 管理办法 | 缺口: 医疗 AI 审批细节留医疗行业文件
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK007086', 'AI 治理与合规', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'LLM_GEN', 'SK006201', 2, 2, NULL),
  ('SK007087', '备案与安全评估', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007086', 3, 2, '[910000099]'),
  ('SK007088', '算法备案申报', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007089', '备案信息变更', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007090', '深度合成备案', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007091', '安全自评估报告', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007092', '评估测试用例', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007093', '生成内容标识落实', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007094', '显式水印标识', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007095', '隐式元数据标识', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007096', '训练数据来源说明', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007097', '数据来源承诺', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007098', '语料合规审查', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007099', '境外模型接入评估', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007087', 4, 2, '[910000099]'),
  ('SK007100', '伦理与公平', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007086', 3, 2, '[910000099]'),
  ('SK007101', '伦理审查流程', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007102', '伦理委员会运作', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007103', '公平性评估', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007104', '算法歧视排查', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007105', '弱势群体保护', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007106', '无障碍合规', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007107', '算法透明度说明', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007108', '可解释性报告', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007109', '用户申诉通道', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007110', '人工复核机制', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007111', '算法停止机制', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007112', '影响评估模板', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007100', 4, 2, '[910000099]'),
  ('SK007113', '知识产权与数据合规', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007086', 3, 2, '[910000099]'),
  ('SK007114', '模型许可协议', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007113', 4, 2, '[910000099]'),
  ('SK007115', '训练数据授权链路', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007113', 4, 2, '[910000099]'),
  ('SK007116', '爬取数据合规边界', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007113', 4, 2, '[910000099]'),
  ('SK007117', '生成物权属分析', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007113', 4, 2, '[910000099]'),
  ('SK007118', '风格模仿侵权评估', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007113', 4, 2, '[910000099]'),
  ('SK007119', '技术秘密保护', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007113', 4, 2, '[910000099]'),
  ('SK007120', '数据共享协议', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007113', 4, 2, '[910000099]'),
  ('SK007121', '出境安全评估', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007113', 4, 2, '[910000099]'),
  ('SK007122', '跨境模型服务合规', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007113', 4, 2, '[910000099]'),
  ('SK007123', '供应商数据审计', '[]', 'SKILL', NULL, '["法务/合规","研发/技术"]', 'MINED', 'SK007113', 4, 2, '[910000099]');
COMMIT;
-- [REVIEW] SK007086 AI 治理与合规 | LLM_GEN 待人工补充来源
